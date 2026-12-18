extends "res://scripts/landmarks/shared.gd"
## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, the streets of Śródmieście:
## MDM and Plac Zbawiciela's colonnades, Nowy Świat and Bracka, Foksal, Świętokrzyska,
## Marszałkowska, Nowogrodzka, Próżna and Plac Grzybowski, the modernism collection, the hotels and
const MDM_SOUTH := Vector2(-413.9, 1565.2)
const MDM_A := Vector2(0.349, 0.937)
const MDM_STONE := Color("#e6dfcc")
const MDM_ROOF := Color("#7f7b74")
const MDM_SLATE := Color("#63646a")
const MDM_SILVER_ROOF := Color("#969797")
const MDM_RED_ROOF := Color("#7d3b36")
const MDM_COPPER := Color("#5f8f7d")
const MDM_BLOCKS := {
	Vector2(-617.9, 1175.1): ["north_approach", 29.6, MDM_SLATE],
	Vector2(-515.9, 1169.6): ["northeast_gate", 29.9, MDM_SLATE],
	Vector2(-601.8, 1182.7): ["northwest_gate", 30.2, MDM_SLATE],
	Vector2(-631.1, 1210.1): ["piękna_wing", 24.2, MDM_ROOF],
	Vector2(-467.3, 1295.8): ["east_square", 30.4, MDM_RED_ROOF],
	Vector2(-711.5, 1285.1): ["koszykowa_wing", 24.6, MDM_ROOF],
	Vector2(-598.6, 1337.6): ["west_square", 29.5, MDM_SLATE],
	Vector2(-438.6, 1315.5): ["east_return", 28.2, MDM_SILVER_ROOF],
	Vector2(-457.5, 1381.1): ["southeast_gate", 26.7, MDM_SLATE],
	Vector2(-587.8, 1379.4): ["west_return", 25.7, MDM_SLATE],
	Vector2(-498.5, 1396.5): ["hotel", 27.9, MDM_SLATE],
	Vector2(-582.9, 1402.9): ["west_elbow", 26.3, MDM_ROOF],
	Vector2(-431.6, 1473.6): ["east_marszalkowska", 27.2, MDM_SLATE],
	Vector2(-499.7, 1429.6): ["west_marszalkowska", 27.7, MDM_SLATE],
	Vector2(-510.7, 1400.0): ["west_gallery", 12.5, MDM_ROOF],
	Vector2(-542.8, 1426.8): ["warynskiego", 28.4, MDM_ROOF],
	Vector2(-549.3, 1516.3): ["warynskiego_return", 22.6, MDM_ROOF],
	Vector2(-542.2, 1534.0): ["nowowiejska", 22.5, MDM_ROOF],
	Vector2(-517.8, 1568.4): ["zbawiciela_west", 23.7, MDM_ROOF],
	Vector2(-367.0, 1574.0): ["zbawiciela_east", 25.4, MDM_ROOF],
}
## Piękna 28/34 meets the NE gateway. This range is visible in the 3D survey but is
## absent from both map inputs. Its street line continues from the mapped pavilion.
const MDM_PIEKNA_NORTH := [
	Vector2(-513.4, 1168.7), Vector2(-437.8, 1140.7), Vector2(-442.0, 1128.7),
	Vector2(-469.6, 1138.8), Vector2(-470.6, 1137.6), Vector2(-483.0, 1142.2),
	Vector2(-482.6, 1144.0), Vector2(-517.7, 1156.5),
]
## LoD2 replaces complete runs by bounding-box centre. The L-shaped runs, courtyard roofs
## and overlapping OSM rings have some centres just off their street footprints.
const MDM_RUN_CENTRES := [
	Vector2(-464.2, 1250.5), Vector2(-608.7, 1289.1), Vector2(-612.6, 1288.6),
	Vector2(-610.6, 1404.3), Vector2(-520.9, 1404.2), Vector2(-518.5, 1414.3),
	Vector2(-541.2, 1400.3), Vector2(-424.8, 1429.1), Vector2(-502.6, 1585.8),
]


func _find_mdm() -> void:
	var zone: Array = []
	var blocks: Dictionary = {}
	for bld: Dictionary in data["buildings"]:
		var p: Array = bld["p"]
		if p.size() < 6:
			continue
		var at := Vector2(p[0], p[1])
		if at != Vector2(-499.2, 1190.0) and at != Vector2(-502.2, 1193.9) and not MDM_BLOCKS.has(at):
			continue
		var ring := _pts(p)
		zone.append(ring)
		var centre := _centre(ring)
		if not Geometry2D.is_point_in_polygon(centre, ring):
			zone.append(_mdm_centre_box(centre, 0.7))
		# A low part shares the NE block's first node; it is covered by the replacement too.
		if MDM_BLOCKS.has(at) and float(bld["h"]) >= 10.0:
			blocks[at] = _simplify(ring, 0.55)
	if blocks.is_empty():
		return
	if blocks.has(Vector2(-515.9, 1169.6)):
		zone.append(PackedVector2Array(MDM_PIEKNA_NORTH))
	for at: Vector2 in MDM_RUN_CENTRES:
		zone.append(_mdm_centre_box(at, 1.1))
	for at: Vector2 in MDM_CANDELABRAS:
		zone.append(_mdm_centre_box(at, 3.3))
	_add_site("mdm", zone)
	sites[-1]["blocks"] = blocks
	if blocks.has(Vector2(-601.8, 1182.7)):
		sites[-1]["replaces_photo_front"] = "b271"  # Marszałkowska 53, the NW gateway


func _mdm_centre_box(at: Vector2, half: float) -> PackedVector2Array:
	return PackedVector2Array([
		at + Vector2(-half, -half), at + Vector2(half, -half),
		at + Vector2(half, half), at + Vector2(-half, half),
	])


const MDM_TRIM := Color("#ece4d0")
const MDM_PIER := Color("#d3c39a")
const MDM_SAND := Color("#cdb98d")
const MDM_FRAME := Color("#554c42")
const MDM_GLASS := Color("#7894aa")
const MDM_WARM_GLASS := Color("#a98d72")
const MDM_SPANDREL := Color("#c5b49a")
const MDM_RAIL := Color("#323637")
const MDM_ARCADE_LIGHT := Color("#ffe2b7")
const MDM_SOFFIT_GLOW := Color("#c39b6c")
const MDM_SHOP_SHARE := 0.90
## Existing stone material, with the MDM courtyard grid selected by the UV2.x fraction.
const MDM_COURT_GRID := M_STONE + 0.125
const MDM_COURT_BAY := 3.2

enum MdmBase { STOREFRONT, ARCHES, PORTICO, LOBBY }
enum MdmWindows { STONE_BAYS, PAIRED, CASEMENTS }

## Edges of each simplified ring, in kit_front_out order. Each face gives the upper-storey
## bay rhythm, tall rows, shop openings, and the base and window treatments.
const MDM_STREETS := {
	"north_approach": {
		2: [[1.2, 1, 1, 1, 1, 1, 1, 1.2], 6, 4, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Marszałkowska north section
		3: [[1.25, 1, 1, 1.14, 1, 1, 1.14, 1, 1, 1.14, 1, 1, 1.14, 1, 1, 1.14, 1, 1, -0.5, 1.25], 6, 12, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Marszałkowska long section
		5: [[1.2, 1, 1, 1.2], 6, 2, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Marszałkowska by Piękna
	},
	"northwest_gate": {
		0: [[1.0, 1.35, 1.35, 1.0], 6, 3, MdmBase.STOREFRONT, MdmWindows.CASEMENTS],  # Marszałkowska entrance side
		3: [[0.9, 1.35, 1.35, 1.35, 0.9], 6, 3, MdmBase.ARCHES, MdmWindows.CASEMENTS],  # northwest gateway square front
		7: [[1, 1, -0.45, 1, 1.23, 1.23, 1, -0.5, 1, 1], 6, 4, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Piękna north-facing elevation
	},
	"northeast_gate": {
		2: [[0.85, 1.35, 1.35, 1.35, 0.85], 6, 3, MdmBase.ARCHES, MdmWindows.CASEMENTS],  # northeast gateway square front
		6: [[0.85, 1.25, 1.25, 0.85], 6, 3, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Marszałkowska west face
	},
	"piekna_north": {
		0: [[1.2, 1, 1, 1, 1.2, 1, 1, 1.2, 1, 1, 1.2, 1, 1, 1.2, 1, 1, 1.2, 1, 1, 1.2, 1, 1.2], 6, 10, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Piękna 28/34
		1: [[1, 1.1, 1], 6, 0, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Piękna 28/34 east end
	},
	"piękna_wing": {
		1: [[1.2, 1, 1, 1.18, 1, 1, 1.18, 1, 1, 1.18, 1, 1, 1.18, 1, 1, 1.18, 1, 1, 1.18, 1, 1.2], 5, 9, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Koszykowa north frontage
		2: [[1.25, 1, 1, 1.25], 5, 2, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Piękna–Koszykowa west end
		3: [[1.25, 1, 1, 1, 1.2, 1, 1, 1.2, 1, 1, 1.2, 1, 1, 1.2, 1, 1, 1.2, 1, 1, 1.2, 1, 1.25], 5, 8, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Piękna south frontage
	},
	"koszykowa_wing": {
		0: [[1, 1.2, 1.2, 1], 5, 1, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Koszykowa 53 end return
		1: [[1.2, 1, 1, 1, 1.2], 5, 2, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Koszykowa 53 west section
		3: [[1.2, 1, 1, 1, 1.15, 1, 1, 1.15, 1, 1, 1.15, 1, 1, 1.15, 1, 1.2], 5, 6, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Koszykowa 53 main frontage
		4: [[1, 1.1, 1], 5, 0, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Koszykowa 53 short return
	},
	"east_square": {
		2: [[1.1, 1, 1, 0.95, 1, 1.08, 1, 1.03, 1, 1.03, 1, 1.08, 1, 1, 1.1], 5, 14, MdmBase.STOREFRONT, MdmWindows.PAIRED],  # Plac Konstytucji east long face
		4: [[1.15, 1.3, 1.15], 5, 2, MdmBase.STOREFRONT, MdmWindows.CASEMENTS],  # east long block north pavilion front
		0: [[1.1, 1.3], 5, 1, MdmBase.STOREFRONT, MdmWindows.CASEMENTS],  # east long block south pavilion front
		5: [[1, 1.2, 1.15, 1.2, 1], 5, 2, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # east long block Piękna return
		11: [[1, 1.15, 1.15, 1.15, 1], 5, 2, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # east long block south return
	},
	"west_square": {
		8: [[1.02, 1, 1, 1.1, 1, 1, 1.05], 5, 6, MdmBase.PORTICO, MdmWindows.PAIRED],  # Plac Konstytucji west long face, north run
		9: [[1.05, 1, 1, 1.1, 1, 1.03, 1, 1, 1.05], 5, 9, MdmBase.PORTICO, MdmWindows.PAIRED],  # Plac Konstytucji west long face, south portico
		6: [[1.1, 1.3, 1.1], 5, 2, MdmBase.STOREFRONT, MdmWindows.CASEMENTS],  # west long block north pavilion front
		11: [[1.15, 1.25, 1.15], 5, 2, MdmBase.STOREFRONT, MdmWindows.CASEMENTS],  # west long block south pavilion front
		5: [[1, 1.13, 1.2, 1.13, 1], 5, 2, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # west long block Koszykowa return
		12: [[1, 1.15, 1.2, 1.15, 1], 5, 2, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # west long block Śniadeckich return
	},
	"east_return": {
		0: [[1.15, 1, 1, 1.1, 1, 1.15], 5, 4, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # east return north of Koszykowa
		21: [[1.2, 1, 1, 1, 1.08, 1, 1, 1.2], 5, 5, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # east return south of Koszykowa
		8: [[1.1, 1, 1.1], 5, 1, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # east return along Koszykowa
	},
	"west_return": {
		0: [[1.2, 1, 1, 1.15, 1, 1.2], 5, 3, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # west return Waryńskiego end
		13: [[1.25, 1, 1, 1.05, 1, 1, 1.25], 5, 4, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # west return square frontage
		9: [[1, 1.25, 1.25, 1], 5, 1, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # west return short Śniadeckich face
	},
	"west_elbow": {
		1: [[1.2, 1, 1, 1, 1.2], 5, 2, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # west elbow Waryńskiego street return
		5: [[1, 1.17, 1, 1.17, 1], 5, 2, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # west elbow diagonal on Śniadeckich
		6: [[1.2, 1, 1, 1, 1.05, 1, 1, 1.2], 5, 3, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # west elbow toward square
	},
	"hotel": {
		9: [[0.85, 1.35, 1.35, 1.35, 1.35, 1.35, 1.35, 0.85], 5, 7, MdmBase.LOBBY, MdmWindows.CASEMENTS],  # Hotel MDM square front
		10: [[1.1, 1.45, 1.45, 1.1], 5, 3, MdmBase.STOREFRONT, MdmWindows.CASEMENTS],  # Hotel MDM Marszałkowska return
		6: [[1.1, 1.25], 5, 1, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Hotel MDM Waryńskiego corner
		4: [[1, 1], 5, 1, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Hotel MDM Waryńskiego seam
		3: [[1.18, 1, 1, 1.18], 5, 2, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Hotel MDM Waryńskiego return
	},
	"southeast_gate": {
		2: [[0.92, 1.36, 1.36, 1.36, 1.36, 1.36, 0.92], 5, 6, MdmBase.STOREFRONT, MdmWindows.CASEMENTS],  # SE gate square front
		1: [[1, 1.35, 1.35, 1], 5, 3, MdmBase.STOREFRONT, MdmWindows.CASEMENTS],  # SE gate Marszałkowska return
		3: [[1, 1.25, 1.25, 1], 5, 2, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # SE gate east end
	},
	"west_marszalkowska": {
		2: [[1.12, 1, 1, 1, 1.05, 1, 1, 1, 1, 1, 1.08, 1, 1, 1.12], 4, 14, MdmBase.PORTICO, MdmWindows.PAIRED],  # Marszałkowska west colonnade
		5: [[1.12, 1.38, 1.12], 5, 2, MdmBase.STOREFRONT, MdmWindows.CASEMENTS],  # Marszałkowska west south pavilion
		6: [[1.15, 1.35, 1.35, 1.15], 5, 1, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Marszałkowska west end toward Zbawiciela
	},
	"east_marszalkowska": {
		5: [[1.12, 1, 1, 1, 1.05, 1, 1, 1, 1, 1, 1.07, 1, 1, 1.12], 4, 14, MdmBase.PORTICO, MdmWindows.PAIRED],  # Marszałkowska east colonnade
		0: [[1.12, 1.36, 1.12], 5, 2, MdmBase.STOREFRONT, MdmWindows.CASEMENTS],  # Marszałkowska east south pavilion
		8: [[1.15, 1.35, 1.35, 1.15], 5, 1, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Marszałkowska east end toward Zbawiciela
	},
	"warynskiego": {
		5: [[1.25, 1, 1, 1, 1.15, 1, 1, 1, 1.22, 1, 1, 1, 1.18, 1, 1, 1, 1.25], 6, 8, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Waryńskiego west face
		7: [[1, 1.2], 6, 1, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Waryńskiego street end
	},
	"warynskiego_return": {
		5: [[1.18, 1, 1, 1, 1, 1.18], 5, 2, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Waryńskiego return
		7: [[1, 1.2], 5, 0, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Waryńskiego small return
		4: [[1, 1.2, 1], 5, 1, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Nowowiejska at Waryńskiego
	},
	"nowowiejska": {
		10: [[1.15, 1, 1, 1.15, 1.15, 1, 1, 1.15], 5, 3, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Nowowiejska north frontage
	},
	"zbawiciela_west": {
		0: [[1.22, 1, 1, 1, 1.22, 1, 1, 1, 1.15, 1, 1.18], 4, 6, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Nowowiejska south
		1: [[1.18, 1, 1.18], 4, 2, MdmBase.ARCHES, MdmWindows.STONE_BAYS],  # Eastern end behind the terrace
		9: [[1.15, 1, 1.15], 5, 1, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Nowowiejska west end
	},
	"zbawiciela_east": {
		0: [[1.2, 1, 1, 1, 1.2], 4, 3, MdmBase.ARCHES, MdmWindows.STONE_BAYS],  # Wyzwolenia return
		7: [[1.2, 1, 1, 1, 1.2], 4, 4, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Marszałkowska by the church
		11: [[1, 1.1, 1], 4, 0, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Roundabout middle, recess lit by the terrace
		12: [[1, 1.12, 1], 4, 0, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Roundabout north
		13: [[1, 1.18], 4, 0, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Short part of the sweep
	},
}

## Actual balcony positions as (bay, tall row), numbered from zero in the street view.
const MDM_BALCONIES := {
	"east_square": {2: [Vector2i(1, 3), Vector2i(4, 2), Vector2i(7, 3), Vector2i(10, 2), Vector2i(13, 3)]},
	"west_square": {8: [Vector2i(1, 3), Vector2i(4, 2), Vector2i(6, 3)],
		9: [Vector2i(0, 2), Vector2i(2, 3), Vector2i(4, 2), Vector2i(6, 3), Vector2i(8, 2)]},
	"west_marszalkowska": {5: [Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 2), Vector2i(2, 1)]},
	"east_marszalkowska": {0: [Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 2), Vector2i(2, 1)]},
}
const MDM_RED := Color(1.0, 0.16, 0.12)
const MDM_ORANGE := Color(1.0, 0.45, 0.05)
const MDM_SILVER := Color(0.88, 0.92, 0.97)
const MDM_ARCADE_DEPTH := 2.9
const MDM_BAND := 9.5
## Word, anchor, outward direction, height above ground, width and colour.
const MDM_SIGNS := [
	["MDM", Vector2(-512.0, 1388.5), -MDM_A, 30.7, 8.0, MDM_RED],
	["BYDŁO", Vector2(-527.0, 1394.5), -MDM_A, 30.6, 12.0, MDM_SILVER],
	["XIAOMY", Vector2(-447.0, 1366.0), -MDM_A, 28.9, 11.0, MDM_ORANGE],
	["HOTEL MDM", Vector2(-509.8, 1382.2), -MDM_A, 5.9, 5.2, MDM_RED],
]


func _build_mdm(site: Dictionary) -> void:
	var blocks: Dictionary = site["blocks"]
	for at: Vector2 in MDM_BLOCKS:
		if not blocks.has(at):
			continue
		var row: Array = MDM_BLOCKS[at]
		var ring: PackedVector2Array = blocks[at]
		_mdm_block(row[0], ring, float(row[1]), row[2])
	if blocks.has(Vector2(-515.9, 1169.6)):
		_mdm_block("piekna_north", PackedVector2Array(MDM_PIEKNA_NORTH), 29.4, MDM_SLATE)
	for s: Array in MDM_SIGNS:
		var at: Vector2 = s[1]
		var d: Vector2 = s[2]
		var k: float = float(s[4]) / Neon.length_of(s[0])
		signs.append([s[0], Vector3(at.x, map.terrain_height(at.x, at.y) + float(s[3]), at.y), Vector3(d.x, 0.0, d.y), k, s[5]])


func _mdm_block(block: String, ring: PackedVector2Array, h: float, roof: Color) -> void:
	_g = _ground_under(ring)
	var g := _g
	var arcade := -1
	var ground := ring
	var depth := 1.8 if block == "west_square" else MDM_ARCADE_DEPTH
	if block in ["east_marszalkowska", "west_marszalkowska", "west_square"]:
		var facing_east := Vector2(MDM_A.y, -MDM_A.x)
		var front := -facing_east if block == "east_marszalkowska" else facing_east
		var longest := 0.0
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			if _out(ring, a, b).dot(front) > 0.92 and a.distance_to(b) > longest:
				arcade = i
				longest = a.distance_to(b)
		if arcade >= 0:
			var next := (arcade + 1) % ring.size()
			var inward := -_out(ring, ring[arcade], ring[next]) * depth
			ground = ring.duplicate()
			ground[arcade] += inward
			ground[next] += inward
			_mode = M_LAMP
			_soffit(PackedVector2Array([ring[arcade], ring[next], ground[next], ground[arcade]]), g + 5.8, MDM_SOFFIT_GLOW)
	_mode = M_STONE
	var streets: Dictionary = MDM_STREETS.get(block, {})
	var wall := MDM_PIER if block == "west_gallery" else MDM_STONE
	if arcade >= 0:
		_mdm_shell(ground, g - 0.8, g + 5.8, streets, MDM_SAND)
	_mdm_shell(ring, g + (5.8 if arcade >= 0 else -0.8), g + h, streets, wall)
	_cap(ring, g + h, roof)
	_collide(ground)
	_mdm_roofs(block, ring, h, roof)
	_g = g
	_mdm_elevations(block, ring, streets, h, arcade, depth)


## Emit the original walls with a centred window grid UV on the courtyard runs.
func _mdm_shell(ring: PackedVector2Array, bottom: float, top: float, streets: Dictionary, street_wall: Color) -> void:
	var run := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := a.distance_to(b)
		var street: bool = streets.has(i)
		var uv_origin := run
		_mode = M_STONE
		if not street and width >= 2.4:
			var bays := maxi(1, roundi(width / MDM_COURT_BAY))
			# An even bay index at each end keeps the two-window flat grouping local to the wall.
			var first_bay := 2 * (1 + posmod(hash(a), 251))
			uv_origin = first_bay * MDM_COURT_BAY + (bays * MDM_COURT_BAY - width) * 0.5
			_mode = MDM_COURT_GRID
		_wall(a, b, bottom, top, _out(ring, a, b), street_wall if street else MDM_STONE, uv_origin)
		run += width
	_mode = M_STONE


## The upper rings are clipped to their own footprints. The narrow pavilions and the raised
## end bays cap the block's own walls; the central decks and the open courts stay visible.
func _mdm_roofs(block: String, ring: PackedVector2Array, h: float, roof: Color) -> void:
	var top := _g + h
	var raised := roof.lightened(0.06)
	match block:
		"east_square":
			_mdm_roof_step(ring, Vector2(-494.2, 1194.2), Vector2(7.5, 12.0), top, 1.65, raised)
			_mdm_roof_step(ring, Vector2(-459.9, 1287.2), Vector2(7.5, 12.0), top, 2.0, raised)
			_mdm_attached_mass([Vector2(-487.8, 1203.4), Vector2(-481.0, 1200.8),
				Vector2(-451.6, 1282.4), Vector2(-458.4, 1285.0)], 11.8, MDM_ROOF)
		"west_square":
			_mdm_roof_step(ring, Vector2(-623.4, 1241.8), Vector2(7.7, 13.0), top, 1.65, raised)
			_mdm_roof_step(ring, Vector2(-586.7, 1334.0), Vector2(7.6, 13.0), top, 1.9, raised)
			_mdm_attached_mass([Vector2(-629.4, 1251.2), Vector2(-623.1, 1248.8),
				Vector2(-595.3, 1325.2), Vector2(-603.5, 1328.3)], 11.5, MDM_ROOF)
		"northeast_gate", "northwest_gate":
			_mdm_setback(ring, top, 1.7, 2.1, raised)
			var c := _centre(ring) - MDM_A * 4.2
			_mdm_roof_step(ring, c, Vector2(2.0, 12.0), top + 1.55, 0.7, MDM_COPPER, 1.8)
		"north_approach", "piękna_wing", "koszykowa_wing", "piekna_north":
			_mdm_setback(ring, top, 1.35, 0.85, raised)
		"east_return":
			_mdm_roof_step(ring, Vector2(-432.7, 1314.3), Vector2(7.5, 13.0), top, 1.2, raised)
		"hotel":
			_mdm_setback(ring, top, 1.05, 1.25, MDM_SLATE.darkened(0.16))
			_mdm_roof_step(ring, Vector2(-502.8, 1389.6), Vector2(9.7, 6.5), top + 1.25, 1.15, MDM_COPPER)
			_mdm_roof_step(ring, Vector2(-536.1, 1401.0), Vector2(6.2, 7.6), top + 1.25, 0.85, raised)
			_mdm_hotel_court()
		"southeast_gate":
			_mdm_setback(ring, top, 1.25, 1.2, raised)
			_mdm_roof_step(ring, Vector2(-459.1, 1373.1), Vector2(7.0, 5.5), top + 1.2, 0.7, raised)
		"east_marszalkowska":
			_mdm_roof_step(ring, Vector2(-449.0, 1389.5), Vector2(7.0, 7.1), top, 1.4, raised)
			_mdm_roof_step(ring, Vector2(-423.2, 1461.8), Vector2(7.0, 9.0), top, 1.1, raised)
			_mdm_attached_mass([Vector2(-439.8, 1393.2), Vector2(-437.0, 1392.2),
				Vector2(-409.8, 1465.0), Vector2(-412.6, 1466.0)], 8.9, MDM_ROOF)
		"west_marszalkowska":
			_mdm_roof_step(ring, Vector2(-502.0, 1408.9), Vector2(8.0, 8.0), top, 1.35, raised)
			_mdm_roof_step(ring, Vector2(-470.6, 1479.9), Vector2(8.0, 10.0), top, 1.6, raised)
		"west_return":
			_mdm_roof_step(ring, Vector2(-602.2, 1352.0), Vector2(9.0, 10.0), top, 2.3, raised)
		"west_elbow", "warynskiego", "nowowiejska", "zbawiciela_west", "zbawiciela_east":
			_mdm_setback(ring, top, 1.1, 1.35, raised)


func _mdm_roof_step(ring: PackedVector2Array, at: Vector2, half: Vector2, bottom: float,
		height: float, roof: Color, inset := 0.45) -> void:
	_o = at
	_a = MDM_A
	_b = Vector2(-MDM_A.y, MDM_A.x)
	var clip := _rect(0.0, 0.0, half.x, half.y)
	var inside := _largest(Geometry2D.offset_polygon(ring, -inset, Geometry2D.JOIN_MITER))
	for piece: PackedVector2Array in Geometry2D.intersect_polygons(inside, clip):
		if absf(_area(piece)) > 3.0:
			_prism(piece, bottom, bottom + height, MDM_TRIM, roof, M_STONE)
			if height >= 1.55:
				_mdm_attic_level(piece, bottom, height)


func _mdm_setback(ring: PackedVector2Array, bottom: float, inset: float, height: float, roof: Color) -> void:
	for piece: PackedVector2Array in Geometry2D.offset_polygon(ring, -inset, Geometry2D.JOIN_MITER):
		if absf(_area(piece)) > 8.0:
			_prism(piece, bottom, bottom + height, MDM_TRIM, roof, M_STONE)


func _mdm_attached_mass(points: Array[Vector2], height: float, roof: Color) -> void:
	var ring := PackedVector2Array(points)
	_mdm_shell(ring, _g - 0.65, _g + height, {}, MDM_STONE)
	_cap(ring, _g + height, roof)
	_collide(ring)


func _mdm_hotel_court() -> void:
	_o = Vector2(-518.7, 1414.2)
	_a = MDM_A
	_b = Vector2(-MDM_A.y, MDM_A.x)
	var body := _rect(0.0, 0.0, 9.5, 8.5)
	_mdm_shell(body, _g - 0.75, _g + 11.8, {}, MDM_STONE)
	_frustum(body, _g + 11.8, _rect(0.0, 0.0, 3.6, 0.6), _g + 14.1, MDM_SILVER_ROOF, MDM_SILVER_ROOF)
	_collide(body)
	_o = Vector2(-542.7, 1404.5)
	_a = Vector2(-0.082, 0.997)
	_b = Vector2(-_a.y, _a.x)
	_lbox(0.0, 0.0, 10.5, 2.0, _g - 0.4, _g + 1.1, MDM_PIER)


## Dress the surveyed street elevations with the measured bays and shopfronts.
func _mdm_elevations(block: String, ring: PackedVector2Array, streets: Dictionary, h: float, arcade: int, depth: float) -> void:
	var profile := "hotel_grid" if block == "hotel" else "flats_warm"
	for i in ring.size():
		if not streets.has(i):
			continue
		var p0 := ring[i]
		var p1 := ring[(i + 1) % ring.size()]
		if p0.distance_to(p1) < 5.0:
			continue
		kit_front_out(p0, p1, _out(ring, p0, p1))
		kit_night(profile, h)
		kit_flat(5.4)  # Profile: flats_warm for housing, hotel_grid for the hotel.
		# The west colonnade returns into this inner end. The exposed Nowowiejska fronts belong here.
		var colonnade_back := block == "zbawiciela_west" and i == 1
		_mdm_street(streets[i], h, depth if i == arcade else 0.0,
			MDM_BALCONIES.get(block, {}).get(i, []), colonnade_back)
		for shop: Array in Neon.MDM_SHOPS.get(block, []):
			if int(shop[0]) != i:
				continue
			var at := _w(_front_w * float(shop[1]), 0.12)
			var word: String = shop[4]
			signs.append([word, Vector3(at.x, _g + float(shop[3]), at.y), Vector3(_b.x, 0.0, _b.y),
				float(shop[2]) / Neon.length_of(word), shop[6]])
		kit_face(0.0)


func _mdm_street(plan: Array, h: float, depth: float, balconies: Array, colonnade_back: bool) -> void:
	var w := _front_w
	var rhythm: Array = plan[0]
	var rows := int(plan[1])
	var shops := int(plan[2])
	var base := int(plan[3])
	var look := int(plan[4])
	var wing := base == MdmBase.PORTICO and depth > 2.0
	var course := 6.2 if wing else MDM_BAND
	var ground := _g
	var roof := ground + h
	var start := ground + (7.8 if wing else 10.4)
	var pane_h := minf(1.88, (roof - start - 3.0) / (rows * 1.55))
	var floor := (roof - start - 3.3) / rows
	var attic_y := roof - 2.05
	var cols := kit_rhythm(0.70, w - 0.70, rhythm)
	var total := 0.0
	for n in rhythm:
		total += absf(float(n))
	var unit := (w - 1.4) / total
	var hw := clampf(unit * 0.30, 0.40, 1.10)
	var main := look == MdmWindows.PAIRED or base != MdmBase.STOREFRONT
	_mdm_shop_level(base, shops, course, depth, main, colonnade_back)
	kit_face(0.0)

	match look:
		MdmWindows.CASEMENTS:
			if base in [MdmBase.LOBBY, MdmBase.ARCHES]:
				kit_face(0.054)
				var u := 0.70
				for width: float in rhythm:
					kit_lesenes(u - 0.19, u + 0.19, ground + course + 0.1, roof - 0.91, 1, MDM_PIER, 0.37)
					u += absf(width) * unit
				kit_lesenes(u - 0.19, u + 0.19, ground + course + 0.1, roof - 0.91, 1, MDM_PIER, 0.37)
				kit_face(0.0)
			if base == MdmBase.LOBBY:
				hw *= 0.79
				pane_h = minf(floor * 0.79, 2.21)
			for j in rows:
				var y := start + j * floor
				if j == 0:
					var bars := Bars.TEE if base == MdmBase.LOBBY else Bars.NONE
					kit_casements(cols, [y], pane_h, hw, MDM_FRAME, MDM_GLASS, bars, false)
				else:
					kit_panes(cols, [y], hw * 1.64, pane_h, MDM_GLASS)
				kit_shade(0.65, w - 0.65, y - 0.14, 0.13, MDM_STONE)
			kit_panes(cols, [attic_y], hw * 1.39, 0.85, MDM_GLASS)
		MdmWindows.PAIRED, MdmWindows.STONE_BAYS:
			# Map the existing monument window cells onto the measured wall bays. Each
			# panel uses two triangles for the repeated upper rows, with real kit glazing
			# on the paired fronts' first and attic rows and at selected secondary axes.
			var paired := look == MdmWindows.PAIRED
			var half := clampf(unit * 0.27, 0.57, 1.17)
			var first := start + (floor if paired else 0.0)
			var bottom := first - floor * 0.22
			var fields := rows - 1 if paired else rows + 1
			var top := minf(bottom + float(fields) * floor, roof - 0.8)
			var ty := (top - bottom) * 3.6 / floor
			var u := 0.70
			var col := 0
			for n in rhythm:
				var span := absf(float(n)) * unit
				if float(n) > 0.0:
					var middle := u + span * 0.5
					var panel_w := minf(half * 2.0 + 0.34, span - 0.13) if paired else span - 0.13
					var shade := MDM_SPANDREL if paired else MDM_STONE
					var a := _w(middle - panel_w * 0.5, 0.061)
					var b := _w(middle + panel_w * 0.5, 0.061)
					var tx := float(1 + col % (2 if paired else 3)) * 2.3
					var sx := 4.598 if paired else 2.299
					_mode = M_MONUMENT
					_quad(Vector3(a.x, bottom, a.y), Vector3(b.x, bottom, b.y),
						Vector3(b.x, top, b.y), Vector3(a.x, top, a.y), Vector3(_b.x, 0.0, _b.y), shade,
						Vector2(tx, 0.0), Vector2(tx + sx, 0.0), Vector2(tx + sx, ty), Vector2(tx, ty))
					_mode = M_STONE
					if paired:
						var pair := [middle - half * 0.49, middle + half * 0.49]
						kit_panes(pair, [start], half * 0.76, pane_h, MDM_GLASS, 0.097)
						kit_panes(pair, [attic_y], half * 0.67, 0.86, MDM_GLASS, 0.097)
					elif col % 7 == 2:
						kit_panes([middle], [start + 0.05], panel_w * 0.40, floor * 0.59, MDM_GLASS, 0.096)
					col += 1
				u += span
			kit_face(0.09 if paired else 0.06)
			kit_shade(0.65, w - 0.65, start - 0.13, 0.13, MDM_STONE)
			kit_face(0.0)
	for pair: Vector2i in balconies:
		if pair.x < cols.size() and pair.y < rows:
			var u := float(cols[pair.x])
			var y := start + pair.y * floor - 0.15
			var span := minf(unit * 0.46, 1.31)
			kit_balcony_run(u - span, u + span, y, Rail.SCREEN, MDM_RAIL, MDM_TRIM, 0.65)
	if main and (w > 36.0 or base == MdmBase.ARCHES):
		kit_cornice(0.70, w - 0.70, roof - 0.48, MDM_TRIM, 0.44, 0.64)
		if base == MdmBase.ARCHES or base == MdmBase.LOBBY:
			kit_attic(0.78, w - 0.78, roof - 0.08, MDM_PIER, 0.54, Attic.WALL)
		else:
			kit_ledge(0.78, w - 0.78, roof - 0.08, 0.54, MDM_PIER, 0.16)
	elif w > 18.0:
		kit_ledge(0.70, w - 0.70, roof - 0.48, 0.44, MDM_TRIM, 0.59)
	else:
		kit_shade(0.80, w - 0.80, roof - 0.28, 0.55, MDM_STONE)


## Keep the stone courses and arcade piers. Light the glazing and the underside of each opening.
func _mdm_shop_level(base: int, shops: int, course: float, depth: float, main: bool,
		colonnade_back: bool) -> void:
	var w := _front_w
	var g := _g
	# This backing is part of the exterior stone wall. Large recesses keep their door wall at the signed inset.
	_mode = M_STONE
	var surface := 0.10 if depth <= 0.0 else 0.04
	_wall(_w(0.31, surface), _w(w - 0.31, surface), g - 0.35 if depth <= 0.0 else g + 5.8, g + course, _b, MDM_SAND)
	kit_face(surface + 0.025)
	var groove_bottom := g + (6.05 if depth > 0.0 else 0.35)
	var spacing := 1.08 if main else 2.65
	var groove_top := g + course - 0.39
	if groove_top > groove_bottom + 0.5:
		kit_joints(0.38, w - 0.38, groove_bottom, groove_top, w * 2.0, spacing, MDM_SAND)
	if main:
		kit_ledge(0.48, w - 0.48, g + course - 0.27, 0.28, MDM_TRIM, 0.30)
	else:
		kit_face(surface + 0.065)
		kit_shade(0.45, w - 0.45, g + course - 0.08, 0.21, MDM_PIER)
	var profile := _night
	kit_night("retail_podium")
	var bays := maxi(1, shops)
	var span := (w - 1.20) / bays
	var shop_cols := _spread(0.60, w - 0.60, bays)
	var shop_h := 5.13 if depth > 0.0 else 6.10
	kit_face(0.15 - depth)
	match base:
		MdmBase.STOREFRONT:
			if colonnade_back:
				kit_panes(shop_cols, [g + 0.27], span * 0.70, 4.35, MDM_WARM_GLASS, 0.075)
				kit_shade(0.45, w - 0.45, g + 4.79, 0.15, MDM_SAND)
			else:
				# Twin panes in wide bays break up the long glass fronts at driving distance.
				var step := span * 0.5 if span > 5.5 else span
				kit_shop_band(0.6, w - 0.6, g + 0.27, g + shop_h, step, MDM_GLASS, MDM_SHOP_SHARE)
				kit_shade(0.45, w - 0.45, g + shop_h + 0.40, 0.34, MDM_FRAME)
		MdmBase.ARCHES:
			for u: float in shop_cols:
				var arch := minf(span * 0.31, 1.48)
				kit_face(0.15)
				kit_gateway(u, g + 0.19, 3.75, arch, MDM_PIER)
				kit_face(0.225)
				kit_lobby(u - arch * 0.86, u + arch * 0.86, 3.88, MDM_GLASS, false, true)
				_mdm_arcade_fixture(u, 0.28, g + 4.5, arch * 0.46, 0.0)
		MdmBase.PORTICO:
			if depth <= 0.0:
				# The shallow run keeps its painted recess and front stone pier line.
				kit_arcade(0.6, w - 0.6, g + 0.13, g + 5.77, shops, MDM_PIER, MDM_STONE,
					MDM_GLASS, false, true, true)
				var opening := (w - 2.0) / bays
				for j in bays:
					var u := 1.0 + opening * (float(j) + 0.5)
					_mdm_arcade_fixture(u, 0.30, g + 5.06, minf(opening * 0.27, 0.8), 0.0)
			else:
				for u: float in shop_cols:
					kit_lobby(u - span * 0.44, u + span * 0.44, shop_h, MDM_GLASS, false, true)
					_mdm_arcade_fixture(u, -depth * 0.43, g + 5.8, minf(span * 0.33, 1.25), depth)
		MdmBase.LOBBY:
			for j in shops:
				var u := float(shop_cols[j])
				kit_lobby(u - span * 0.41, u + span * 0.41, shop_h, MDM_GLASS, false, true)
			kit_shade(0.45, w - 0.45, g + shop_h + 0.17, 0.15, MDM_SAND)
	kit_face(0.17)
	if depth <= 2.0 and shops > 0 and (main or w > 18.0):
		# Keep the separate mezzanine above the new shop glass on the square fronts.
		kit_night("public_dark" if base in [MdmBase.STOREFRONT, MdmBase.LOBBY] or depth > 0.0 else "retail_podium")
		var mezzanine_cols := shop_cols if main else shop_cols.slice(0, shops, 2)
		kit_panes(mezzanine_cols, [g + 7.0], minf(span * 0.45, 1.7), 1.02, MDM_GLASS)
	if depth > 0.0:
		for j in range(1, shops):
			var u := 0.60 + span * j
			var half := 0.50 if depth > 2.0 else 0.38
			kit_face(0.025)
			kit_wall(u - half, u + half, g - 0.5, g + 5.8, MDM_PIER)
			_collide(_rect(u, -0.37, half, 0.40))
			if depth > 2.0:
				kit_lesenes(u - half, u + half, g + 0.23, g + 5.6, 2, MDM_TRIM, 0.31)
		kit_face(0.16)
		kit_ledge(0.49, w - 0.49, g + 5.77, 0.36, MDM_TRIM, 0.29)
	kit_night(profile)


## A pendant and a lit header, visible below the lip even from above street level.
func _mdm_arcade_fixture(u: float, v: float, head: float, half: float, depth: float) -> void:
	if depth > 0.0:
		_kquad(u - half, u + half, head - 0.54, head, 0.18 - depth, MDM_SOFFIT_GLOW, M_LAMP)
	else:
		_kquad(u - half, u + half, head - 0.19, head, v, MDM_SOFFIT_GLOW, M_LAMP)
	_kquad(u - 0.15, u + 0.15, head - 0.56, head - 0.31, v + 0.04, MDM_ARCADE_LIGHT, M_LAMP)
	_kquad(u - 0.035, u + 0.035, head - 0.32, head, v + 0.07, MDM_FRAME)


func _mdm_attic_level(ring: PackedVector2Array, bottom: float, height: float) -> void:
	var edge := 0
	var most := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(b) >= 6.5:
			var w := kit_front_out(a, b, _out(ring, a, b))
			kit_night("flats_warm")
			var cols := _spread(0.6, w - 0.6, clampi(roundi(w / 4.8), 2, 4))
			kit_panes(cols, [bottom + 0.23], 0.75, minf(height - 0.54, 0.92), MDM_GLASS)
			if w > most:
				edge = i
				most = w
	if most > 7.0:
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		kit_front_out(a, b, _out(ring, a, b))
		for u: float in [0.67, most - 0.67]:
			_pinnacle(u, -0.43, 0.31, bottom + height, 0.57, MDM_TRIM)


# --- The de Gaulle statue by Rondo de Gaulle'a (F's photo, 2026-11-01) ---------------------------

## Jean Cardot's marching general (a copy of the Paris one, unveiled 15 May 2005) in front of the
## Party House, north-west of its north wing, where the lawn's curved cut-out is mapped. OSM has
## no 3D parts for it, so it is built by hand like Sigismund's Column (spec
## docs/design/gaulle-and-food-hype.md G1, from F's photo): curved granite steps with cobbled
## rings between them, a low granite cone, the tall dark granite plinth (its long side along the
## walk) and the general in dark bronze, 3.3 m, walking west in his long coat and kepi.
const GAULLE := Vector2(-171.0, 273.0)
const GAULLE_WALK := Vector2(-1.0, 0.0)
const GAULLE_STEP := Color("#b3b5b6")
const GAULLE_COBBLE := Color("#76777a")
const GAULLE_CONE := Color("#77777a")
const GAULLE_GRANITE := Color("#4c4d51")
const GAULLE_BRONZE := Color("#4a463d")
const GAULLE_PLINTH_H := 4.2
func _find_gaulle() -> void:
	_add_site("gaulle", [_circle(GAULLE, 4.4, 16)])


func _build_gaulle(_site: Dictionary) -> void:
	var c := GAULLE
	_g = _ground_under(_circle(c, 6.0, 8))
	var g := _g
	# The rings, outside in: three steps up, a cobbled band, one more step, a cobbled band.
	var rings := [[8.0, 0.15, GAULLE_STEP], [7.6, 0.3, GAULLE_STEP], [7.2, 0.45, GAULLE_STEP], [6.8, 0.47, GAULLE_COBBLE],
			[5.9, 0.62, GAULLE_STEP], [5.5, 0.64, GAULLE_COBBLE]]
	for r: Array in rings:
		var col: Color = r[2]
		_prism(_circle(c, float(r[0]), 32), g - 0.3, g + float(r[1]), col.darkened(0.06), col, M_STONE, M_STONE)
	# The low cone, cobbled on top.
	_mode = M_STONE
	_frustum(_circle(c, 4.4, 24), g + 0.64, _circle(c, 3.2, 24), g + 1.1, GAULLE_CONE, GAULLE_COBBLE.darkened(0.1))
	# The plinth in the walk's frame (u along the walk, v to his left), a faint joint at a third.
	_o = c
	_a = GAULLE_WALK
	_b = Vector2(-_a.y, _a.x)
	var top := g + 1.1 + GAULLE_PLINTH_H
	_lbox(0.0, 0.0, 1.35, 0.9, g + 1.0, g + 2.45, GAULLE_GRANITE, M_STONE, GAULLE_GRANITE)
	_lbox(0.0, 0.0, 1.33, 0.88, g + 2.45, top, GAULLE_GRANITE.lightened(0.03), M_STONE, GAULLE_GRANITE.darkened(0.05))
	_gaulle_figure(top, 3.3)
	_collide(_circle(c, 4.4, 16))


## The general, `h` m tall from his soles at `y`, in the frame _o/_a/_b (u forward): legs apart
## in mid-stride, the coat to the knee, the near arm forward, the other back, the kepi.
func _gaulle_figure(y: float, h: float) -> void:
	var k := h / 3.3
	var bz := GAULLE_BRONZE
	var none := Color(0, 0, 0, 0)
	# Legs: the front foot ahead, the back one pushing off; a shoe each.
	for side: float in [1.0, -1.0]:
		var hip := _w(0.0, 0.14 * side)
		var foot := _w(0.5 * side * k, 0.15 * side)
		var lift := 0.0 if side > 0.0 else 0.08 * k
		_beam(Vector3(hip.x, y + 1.62 * k, hip.y), Vector3(foot.x, y + lift + 0.08 * k, foot.y), 0.24 * k, bz)
		var toe := _w((0.5 * side + 0.16) * k, 0.15 * side)
		_beam(Vector3(foot.x, y + lift + 0.06 * k, foot.y), Vector3(toe.x, y + 0.06 * k, toe.y), 0.15 * k, bz.darkened(0.1))
	# The long coat: a flared skirt, the body, the shoulders.
	_mode = M_STONE
	_frustum(_rect(0.0, 0.0, 0.34 * k, 0.33 * k), y + 1.0 * k, _rect(0.0, 0.0, 0.23 * k, 0.27 * k), y + 1.75 * k, bz)
	_prism(_rect(0.0, 0.0, 0.2 * k, 0.27 * k), y + 1.75 * k, y + 2.5 * k, bz, none, M_STONE)
	_frustum(_rect(0.0, 0.0, 0.2 * k, 0.29 * k), y + 2.5 * k, _rect(0.0, 0.0, 0.14 * k, 0.18 * k), y + 2.66 * k, bz, bz)
	# Arms swing against the legs: the right forward, the left back, from the shoulders.
	for side: float in [1.0, -1.0]:
		var sh := _w(0.0, 0.31 * side * k)
		var hand := _w(-0.32 * side * k, 0.36 * side * k)
		_beam(Vector3(sh.x, y + 2.55 * k, sh.y), Vector3(hand.x, y + 1.72 * k, hand.y), 0.13 * k, bz)
	# The neck, the head and the kepi with its peak forward.
	_prism(_rect(0.0, 0.0, 0.06 * k, 0.06 * k), y + 2.62 * k, y + 2.72 * k, bz, none, M_STONE)
	_prism(_rect(0.02 * k, 0.0, 0.11 * k, 0.1 * k), y + 2.72 * k, y + 2.98 * k, bz, none, M_STONE)
	_prism(_circle(_w(0.0, 0.0), 0.12 * k, 8), y + 2.98 * k, y + 3.16 * k, bz.darkened(0.08), bz.darkened(0.12), M_STONE, M_STONE)
	_prism(_rect(0.15 * k, 0.0, 0.07 * k, 0.1 * k), y + 2.98 * k, y + 3.0 * k, bz.darkened(0.15), bz.darkened(0.15), M_STONE, M_STONE)


# --- Dom Partii, today Centrum Bankowo-Finansowe (F's photos, 2026-11-01 and 2026-11-11) ---------

## The Party House (1948-1952, Nowy Świat 6/12, today Centrum Bankowo-Finansowe), modelled whole
## from F's photos (2026-11-11: the front from the plaza, the corner from Rondo de Gaulle'a, Nowy
## Świat's Street View, the courtyard by night; spec docs/landmarks/specs/dom_partii.md). A ring of
## white stone round a courtyard, every rectangle from the mapped parts (centrum.json):
## - two side wings 14.2 m deep (along Nowy Świat and along the back) to LoD2's 30 m, a storey over
##   the middle bodies, so from the avenue their ends read as corner towers: a ledge at every
##   storey, three windows a storey on the towers' fronts, pairs of windows between, an attic of
##   small square windows under a cornice, shop windows on the street side's ground floor and
##   portals with lamps on the courtyard's;
## - two middle bodies (the front on Al. Jerozolimskie, 2 m back from the towers, and the back) on
##   an open colonnade 6.6 m high (OSM's min_height): five bays between square piers, two glass
##   lobbies (OSM's 7.6 m parts), the middle bay open through to the courtyard; over them a pilaster
##   grid, a row of tall French windows, three rows of paired windows and a frieze of small square
##   ones under the cornice; a long balcony with an iron railing over the front colonnade;
## - the courtyard: pale granite slabs with a dark key border, the wavy fountain round the mapped
##   pool (a granite rim lit underneath by a warm strip at night, five jets), planters;
## - terraced wing decks and recessed centre roofs, with mechanical clusters behind the coping.
##   The parody boards are ŻUBR on the north-west tower, ROBUR on the north-east tower and
##   WISTULA on the front body.
## The car drives through the colonnade into the courtyard (the piers, the lobbies, the wings and
## the fountain's rim collide). Frame: u east along the front from the north-west corner, v south
## into the block.
const DOM_NW := Vector2(-161.1, 294.6)     # the outline's north-west corner
const DOM_A := Vector2(0.95898, -0.28346)  # along the front (Al. Jerozolimskie's side)
const DOM_LEN := 75.5                      # the front (u)
const DOM_DEPTH := 90.6                    # Nowy Świat's front (v)
const DOM_WING := 14.2                     # the side wings: u 0..14.2 and 61.3..75.5
const DOM_BODY_V := [Vector2(2.0, 16.4), Vector2(74.2, 88.4)]  # the middle bodies (v)
const DOM_GF := 6.6                        # the ground floor (OSM min_height of the bodies)
const DOM_STOREY := 3.8
const DOM_WING_EAVE := 28.8                # five storeys and the attic
const DOM_WING_TOP := 30.0                 # the wings' parapet crest and the boards' datum
const DOM_BODY_EAVE := 25.0                # four storeys and the frieze
const DOM_BODY_TOP := 26.0                 # the centre parapet crest, a storey under the wings
const DOM_PIERS := [24.3, 33.3, 42.3, 51.2]  # the colonnade's square piers (u)
const DOM_LOBBIES := [Vector2(25.0, 32.5), Vector2(43.0, 50.5)]  # the glass lobbies (u), OSM parts
const DOM_FOUNTAIN_UV := Vector2(37.7, 45.2)  # the mapped pool's middle, its long axis along v
const DOM_LEDGE := Color("#f4f1ea")
const DOM_SHADE := Color("#cfcbc1")
const DOM_ROOF := Color("#8e9091")
const DOM_GLASS := Color("#36414b")
const DOM_LOBBY := Color("#4a5a63")
const DOM_IRON := Color("#55595e")
const DOM_DOOR := Color("#2c2b2a")
const DOM_PAVING := Color("#cfcbc2")
const DOM_KEY := Color("#8c8983")
const DOM_FIELD := Color("#bfbab0")
const DOM_GRANITE := Color("#c9c6bf")
const DOM_POOL := Color("#3f6670")
const DOM_JET := Color("#e6f4f8")
const DOM_LED := Color("#f6dc9a")
const DOM_HALO := Color("#d8cdb0")
const DOM_LAMP := Color("#f3e2b0")
const DOM_LEAF := Color("#3f6a3a")
const DOM_BOARD := Color("#f2f2ee")
const DOM_SIGN := Color(0.95, 0.97, 1.0)
const DOM_ZUBR := Color(0.86, 0.13, 0.2)
const DOM_WISTULA := Color(0.22, 0.3, 0.62)
const DOM_NAVY := Color(0.14, 0.18, 0.36)
const DOM_SOFFIT := Color("#a9a59c")
const DOM_TABLE := Color("#3b3a38")
const DOM_CHAIR := Color("#c9a24a")
const DOM_TERRACE := 0.75                  # the arcade's terrace over the plaza: five steps
const DOM_STEPS := Vector2(21.0, 53.0)     # the steps' span (u), between the two stone drums
const DOM_TERRACE_V := -6.5                # the terrace's edge (v), in front of the towers' fronts
const DOM_LOGGIAS := [Vector2(DOM_WING, 24.3), Vector2(51.2, DOM_LEN - DOM_WING)]  # the deep end bays (u)
const DOM_LOGGIA_BACK := 9.0               # their back wall (v)


func _find_dom_partii() -> void:
	var outline := _landmark("Centrum Bankowo-Finansowe")
	if outline.size() < 3:
		return
	_add_site("dom_partii", [_largest(Geometry2D.offset_polygon(outline, 0.5, Geometry2D.JOIN_MITER))])
	# The front's terrace and steps (`_dp_arcade`) stay clear of the plaza's mapped trees.
	var a := DOM_A.normalized()
	var b := Vector2(-a.y, a.x)
	var t := PackedVector2Array()
	for q: Vector2 in [Vector2(-1.0, DOM_TERRACE_V - 3.0), Vector2(DOM_LEN + 1.0, DOM_TERRACE_V - 3.0),
			Vector2(DOM_LEN + 1.0, DOM_BODY_V[0].x), Vector2(-1.0, DOM_BODY_V[0].x)]:
		t.append(DOM_NW + a * q.x + b * q.y)
	tree_free.append([t, 0.0, _box_of([t])])


## Evenly spaced bay middles from a to b, `n` bays, each giving `per` windows `gap` apart.
func _dp_cols(a: float, b: float, n: int, per: int, gap: float) -> Array:
	var out := []
	for c: float in _spread(a, b, n):
		for k in per:
			out.append(c + (k - (per - 1) * 0.5) * gap)
	return out


## Panes on the local face p0→p1 (u, v) facing `out` (local): at `cols` (metres from p0), sills
## `rows` over the ground, each w × h and `proud` out. The upper sills use cool office rows.
## Straight quads, not `_wall`s: there are some 1,700, and `_wall`'s coplanar cut is quadratic
## in a site's walls.
func _dp_panes(p0: Vector2, p1: Vector2, out: Vector2, cols: Array, rows: Array, w: float, h: float, col: Color,
		proud := 0.05) -> void:
	var a := _wl(p0)
	var d := (_wl(p1) - a).normalized()
	var o := (_a * out.x + _b * out.y).normalized()
	var n := Vector3(o.x, 0.0, o.y)
	var keep := _mode
	var profile := _night
	var offices := float(rows[0]) >= DOM_GF
	if offices:
		kit_night("office_rows", _night_top)  # Profile: office_rows above the warm arcade.
	for t: float in cols:
		var q0 := a + d * (t - w * 0.5) + o * proud
		var q1 := a + d * (t + w * 0.5) + o * proud
		for s: float in rows:
			var y0 := _g + s
			_mode = _lit(t + p0.x * 7.0 + p0.y * 3.0, y0)
			if offices:
				var pane := unpack_pane(_mode)
				# Retain the shared floor ranks while fewer of them clear the evening threshold.
				_mode = pack_pane(1, sqrt(pane.y), pane.z)
			_quad(Vector3(q0.x, y0, q0.y), Vector3(q1.x, y0, q1.y), Vector3(q1.x, y0 + h, q1.y), Vector3(q0.x, y0 + h, q0.y), n, col,
					Vector2(t, s), Vector2(t + w, s), Vector2(t + w, s + h), Vector2(t, s + h), s + h)
	_mode = keep
	_night = profile


## A pier `w` wide and `proud` out of the local face p0→p1 at t (metres from p0), from y0 to y1
## over the ground: its front and its two sides.
func _dp_strip(p0: Vector2, p1: Vector2, out: Vector2, t: float, w: float, proud: float, y0: float, y1: float,
		col: Color) -> void:
	var a := _wl(p0)
	var d := (_wl(p1) - a).normalized()
	var o := (_a * out.x + _b * out.y).normalized()
	var b0 := a + d * (t - w * 0.5)
	var b1 := a + d * (t + w * 0.5)
	var f0 := b0 + o * proud
	var f1 := b1 + o * proud
	var ya := _g + y0
	var yb := _g + y1
	var side := col.darkened(0.07)
	_quad(Vector3(f0.x, ya, f0.y), Vector3(f1.x, ya, f1.y), Vector3(f1.x, yb, f1.y), Vector3(f0.x, yb, f0.y), Vector3(o.x, 0.0, o.y), col,
			Vector2(t, y0), Vector2(t + w, y0), Vector2(t + w, y1), Vector2(t, y1), y1)
	_quad(Vector3(b0.x, ya, b0.y), Vector3(f0.x, ya, f0.y), Vector3(f0.x, yb, f0.y), Vector3(b0.x, yb, b0.y), Vector3(-d.x, 0.0, -d.y), side,
			Vector2(0, y0), Vector2(proud, y0), Vector2(proud, y1), Vector2(0, y1), y1)
	_quad(Vector3(f1.x, ya, f1.y), Vector3(b1.x, ya, b1.y), Vector3(b1.x, yb, b1.y), Vector3(f1.x, yb, f1.y), Vector3(d.x, 0.0, d.y), side,
			Vector2(0, y0), Vector2(proud, y0), Vector2(proud, y1), Vector2(0, y1), y1)


## A ledge along the local face p0→p1: its front `proud` out from y0 to y1 over the ground, and
## its top.
func _dp_ledge(p0: Vector2, p1: Vector2, out: Vector2, proud: float, y0: float, y1: float, col: Color) -> void:
	var a := _wl(p0)
	var b := _wl(p1)
	var o := (_a * out.x + _b * out.y).normalized()
	var fa := a + o * proud
	var fb := b + o * proud
	var ya := _g + y0
	var yb := _g + y1
	var run := a.distance_to(b)
	_quad(Vector3(fa.x, ya, fa.y), Vector3(fb.x, ya, fb.y), Vector3(fb.x, yb, fb.y), Vector3(fa.x, yb, fa.y), Vector3(o.x, 0.0, o.y),
			col.darkened(0.05), Vector2(0, y0), Vector2(run, y0), Vector2(run, y1), Vector2(0, y1), y1)
	_quad(Vector3(a.x, yb, a.y), Vector3(b.x, yb, b.y), Vector3(fb.x, yb, fb.y), Vector3(fa.x, yb, fa.y), Vector3.UP, col)


## A storey ledge round a whole wing (walls and top), `proud` out, y0..y1 over the ground.
func _dp_ring_ledge(r: Rect2, proud: float, y0: float, y1: float, col: Color) -> void:
	var ring := _lrect(r)
	var grown := _lrect(r, proud)
	_band(ring, proud, _g + y0, _g + y1, col.darkened(0.05))
	_strip(ring, grown, _g + y1, col)


## A café table with two chairs at (u, v) on the floor y (absolute).
func _dp_table(u: float, v: float, y: float) -> void:
	_lbox(u, v, 0.05, 0.05, y, y + 0.72, DOM_TABLE, M_STONE)
	_lbox(u, v, 0.38, 0.38, y + 0.72, y + 0.77, DOM_TABLE, M_STONE)
	for s: float in [-1.0, 1.0]:
		_lbox(u + s * 0.72, v, 0.22, 0.22, y + 0.2, y + 0.46, DOM_CHAIR, M_STONE)
		_lbox(u + s * 0.92, v, 0.03, 0.22, y + 0.46, y + 0.95, DOM_CHAIR, M_STONE)
	_dp_guests(u, v, y)


## F (2026-11-21, teaser 4: "some sitting at the Zamieszanie tables, some with dogs"): most chairs
## taken, the guests leaning in over the table, and a dog lying by one table in three. Picked by
## the table's place (the same guests every bake), boxes in the landmark's own mesh (+0 draw calls).
func _dp_guests(u: float, v: float, y: float) -> void:
	var h := absf(fposmod(sin(u * 12.9898 + v * 78.233) * 43758.5453, 1.0))
	var shirts := [Color("#f2efe8"), Color("#2f6fb5"), Color("#e0b23a"), Color("#3b8f5a"), Color("#e57aa0"),
			Color("#d8432f"), Color("#5aa9c9"), Color("#2b2c2f"), Color("#c96b2c"), Color("#7a4fa8")]
	var legs := [Color("#2b3a55"), Color("#3a3a3d"), Color("#c9b38c"), Color("#5a6a7a")]
	var skins := [Color("#e9c4a6"), Color("#d8a684"), Color("#b98262"), Color("#f0d2b8")]
	var hairs := [Color("#3a2a20"), Color("#1e1a18"), Color("#d9c27a"), Color("#8a5a3a")]
	var k := 0
	for s: float in [-1.0, 1.0]:
		k += 1
		var r := fposmod(h * (7.0 + k * 3.0), 1.0)
		if r > 0.78:
			continue  # an empty chair
		var shirt: Color = shirts[int(r * 97.0) % shirts.size()]
		var leg: Color = legs[int(r * 53.0) % legs.size()]
		var skin: Color = skins[int(r * 31.0) % skins.size()]
		var hair: Color = hairs[int(r * 71.0) % hairs.size()]
		for side: float in [-0.09, 0.09]:
			_lbox(u + s * 0.48, v + side, 0.05, 0.06, y, y + 0.46, leg, M_STONE)
		_lbox(u + s * 0.6, v, 0.16, 0.15, y + 0.46, y + 0.6, leg, M_STONE)
		_lbox(u + s * 0.77, v, 0.11, 0.19, y + 0.6, y + 1.14, shirt, M_STONE)
		for side: float in [-0.19, 0.19]:
			_lbox(u + s * 0.7, v + side, 0.045, 0.045, y + 0.8, y + 1.1, shirt, M_STONE)
			_lbox(u + s * 0.54, v + side * 0.8, 0.14, 0.04, y + 0.77, y + 0.83, skin, M_STONE)
		_lbox(u + s * 0.75, v, 0.1, 0.1, y + 1.17, y + 1.39, skin, M_STONE)
		_lbox(u + s * 0.78, v, 0.105, 0.105, y + 1.36, y + 1.43, hair, M_STONE)
	if h < 0.36:
		# A dog lying by the table, its head up towards the guests.
		var dogs := [Color("#c9a26a"), Color("#2b2522"), Color("#8a5a3a"), Color("#e8e2d6")]
		var dc: Color = dogs[int(h * 40.0) % dogs.size()]
		var du := u + (0.35 if h < 0.18 else -0.35)
		var dv := v - 0.72
		var f := 1.0 if h < 0.18 else -1.0
		_lbox(du, dv, 0.3, 0.12, y, y + 0.24, dc, M_STONE)
		_lbox(du - f * 0.36, dv, 0.09, 0.08, y + 0.14, y + 0.36, dc, M_STONE)
		_lbox(du - f * 0.44, dv, 0.06, 0.05, y + 0.18, y + 0.28, dc.darkened(0.25), M_STONE)
		_lbox(du + f * 0.34, dv, 0.1, 0.03, y + 0.16, y + 0.2, dc, M_STONE)


## F (2026-11-21, teaser 4, his photos of the courtyard at night): the courtyard lives. Rows of
## deckchairs either side of the fountain, most taken, facing a low stage with a screen and a
## row of blue lights before the far body's middle bay (the summer bar's events; its parody name
## OLDTWICE in neon over it), and people standing about in twos and threes. Boxes and beams in
## the landmark's mesh (+0 draw calls), the same guests every bake (picked by place).
func _dp_courtyard_life(y: float) -> void:
	var shirts := [Color("#f2efe8"), Color("#2f6fb5"), Color("#e0b23a"), Color("#3b8f5a"), Color("#e57aa0"),
			Color("#d8432f"), Color("#5aa9c9"), Color("#2b2c2f"), Color("#c96b2c"), Color("#7a4fa8")]
	var legs := [Color("#2b3a55"), Color("#3a3a3d"), Color("#c9b38c"), Color("#5a6a7a")]
	var skins := [Color("#e9c4a6"), Color("#d8a684"), Color("#b98262"), Color("#f0d2b8")]
	var slings := [Color("#e8742a"), Color("#26365a"), Color("#e8742a"), Color("#d9d6cf")]
	var frame_c := Color("#c9a26a")
	var up := Vector3.UP
	# The stage before the far body (v ~ 70), its screen and blue lights, and the bar's neon.
	var su := DOM_FOUNTAIN_UV.x
	_lbox(su, 70.2, 4.5, 1.6, y, y + 0.6, Color("#1e1f22"), M_STONE)
	_lbox(su, 71.5, 1.6, 0.12, y + 0.6, y + 4.2, Color("#26292e"), M_STONE)
	_mode = M_LAMP
	for k in 9:
		_lbox(su - 4.0 + k, 68.55, 0.18, 0.05, y + 0.35, y + 0.5, Color(0.35, 0.45, 1.0), M_LAMP)
	_mode = M_STONE
	var mid := _w(su, DOM_BODY_V[1].x - 0.3)
	signs.append(["OLDTWICE", Vector3(mid.x, y + 6.4, mid.y), Vector3(_b.x, 0.0, _b.y), 5.0 / Neon.length_of("OLDTWICE"), Color(0.55, 0.62, 1.0)])
	# The deckchairs: rows either side of the fountain, facing the stage (+v).
	var n := 0
	for side: float in [-1.0, 1.0]:
		for row in 7:
			for col in 3:
				var u := su + side * (7.5 + col * 2.4 + (row % 2) * 0.6)
				var v := 26.0 + row * 5.4
				var h := absf(fposmod(sin(u * 12.9898 + v * 78.233) * 43758.5453, 1.0))
				if h > 0.86:
					continue
				n += 1
				var f := func(du: float, dy: float, dv: float) -> Vector3:
					var q := _w(u + du, v + dv)
					return Vector3(q.x, y + dy, q.y)
				var sl: Color = slings[int(h * 37.0) % slings.size()]
				for x: float in [-0.3, 0.3]:
					_beam(f.call(x, 0.0, -0.55), f.call(x, 0.95, 0.15), 0.06, frame_c)
				_beam(f.call(0.0, 0.92, 0.12), f.call(0.0, 0.3, -0.45), 0.58, sl)
				if h > 0.7:
					continue  # an empty chair
				var shirt: Color = shirts[int(h * 97.0) % shirts.size()]
				var leg: Color = legs[int(h * 53.0) % legs.size()]
				var skin: Color = skins[int(h * 31.0) % skins.size()]
				_beam(f.call(0.0, 0.5, -0.25), f.call(0.0, 1.0, 0.08), 0.44, shirt)
				_lbox(u, v + 0.12, 0.12, 0.12, y + 1.05, y + 1.3, skin, M_STONE)
				for x: float in [-0.11, 0.11]:
					_beam(f.call(x, 0.45, -0.25), f.call(x, 0.5, -0.78), 0.16, leg)
					_beam(f.call(x, 0.5, -0.78), f.call(x, 0.05, -1.0), 0.13, leg)
	# People standing in twos and threes between the rows and by the stage.
	var groups := [Vector2(su - 3.5, 30.0), Vector2(su + 3.5, 38.0), Vector2(su - 3.0, 58.5), Vector2(su + 3.2, 62.0),
			Vector2(su - 9.0, 66.0), Vector2(su + 9.5, 66.5), Vector2(su - 16.0, 24.0), Vector2(su + 16.5, 47.0)]
	for gi in groups.size():
		var gc: Vector2 = groups[gi]
		for j in 2 + gi % 2:
			var a := TAU * j / (2.0 + gi % 2) + gi
			var pu := gc.x + cos(a) * 0.55
			var pv := gc.y + sin(a) * 0.55
			var h := absf(fposmod(sin(pu * 7.13 + pv * 3.77) * 43758.5453, 1.0))
			var shirt: Color = shirts[int(h * 97.0) % shirts.size()]
			var leg: Color = legs[int(h * 53.0) % legs.size()]
			var skin: Color = skins[int(h * 31.0) % skins.size()]
			_lbox(pu, pv, 0.16, 0.1, y, y + 0.86, leg, M_STONE)
			_lbox(pu, pv, 0.21, 0.13, y + 0.86, y + 1.48, shirt, M_STONE)
			_lbox(pu, pv, 0.11, 0.11, y + 1.5, y + 1.75, skin, M_STONE)
	print("dom_partii: %d deckchairs in the courtyard" % n)


## A clipped ball tree in a square granite planter at (u, v) on the floor y (the towers' fronts).
func _dp_topiary(u: float, v: float, y: float) -> void:
	_lbox(u, v, 0.5, 0.5, y, y + 0.8, DOM_GRANITE, M_STONE, DOM_SHADE)
	_lbox(u, v, 0.04, 0.04, y + 0.8, y + 2.0, DOM_DOOR, M_STONE)
	var c := _w(u, v)
	_frustum(_circle(c, 0.15, 6), y + 1.85, _circle(c, 0.62, 6), y + 2.3, DOM_LEAF)
	_frustum(_circle(c, 0.62, 6), y + 2.3, _circle(c, 0.18, 6), y + 2.85, DOM_LEAF.lightened(0.08), DOM_LEAF.lightened(0.12))


## The front's ground floor from F's photos (2026-11-19: the front from the plaza, the terrace at
## dusk, the corner from the statue): the colonnade stands on a stone terrace five steps over the
## plaza, edged by a low wall that ends in two round drums by the steps; the two glass bays are
## cafés (parodies: SZARLOTKA and the cocktail bar's neon Z, ZAMIESZAJ), the two end bays deep
## loggias whose back walls hold a beer bar (CUDA NA PATYKU) and a door; the middle bay goes
## through to the courtyard down steps. A dark soffit with lamps, lanterns on the piers, café
## tables in the loggias and along the terrace, planters, and clipped ball trees before the
## towers' stone-panelled ground floors. The terrace collides: cars stay on the plaza.
func _dp_arcade(g: float, pave: float) -> void:
	var tt := g + DOM_TERRACE
	var foot := g - 4.5
	var u0 := DOM_WING
	var u1 := DOM_LEN - DOM_WING
	var body: Vector2 = DOM_BODY_V[0]
	_mode = M_STONE
	# The terrace and the arcade's floor: one slab from the plaza's edge into the courtyard's mouth.
	var terrace := Rect2(-0.3, DOM_TERRACE_V, DOM_LEN + 0.6, body.x - DOM_TERRACE_V)
	_prism(_lrect(terrace), foot, tt, DOM_SHADE, DOM_PAVING, M_STONE, M_STONE)
	var deck := Rect2(u0, body.x, u1 - u0, body.y - body.x)
	_prism(_lrect(deck), foot, tt, DOM_SHADE, DOM_FIELD.darkened(0.12), M_STONE, M_STONE)
	_collide(_lrect(terrace))
	_collide(_lrect(deck))
	# The low wall on the terrace's edge either side of the steps, ending in the round drums.
	var lip := DOM_TERRACE_V + 0.2
	for span: Vector2 in [Vector2(-0.3, DOM_STEPS.x - 1.5), Vector2(DOM_STEPS.y + 1.5, DOM_LEN + 0.3)]:
		_lbox((span.x + span.y) * 0.5, lip, (span.y - span.x) * 0.5, 0.2, tt - 0.05, tt + 0.4, DOM_LEDGE, M_STONE, DOM_STONE)
	for du: float in [DOM_STEPS.x - 1.5, DOM_STEPS.y + 1.5]:
		var c := _w(du, DOM_TERRACE_V + 1.2)
		_prism(_circle(c, 1.5, 12), foot, tt + 0.55, DOM_LEDGE, DOM_STONE, M_STONE, M_STONE)
		_collide(_circle(c, 1.5, 8))
	# The steps down to the plaza, five of 15 cm, each 40 cm deep.
	for k in 5:
		var d := 0.4 * (5 - k)
		var top := g + DOM_TERRACE * (k + 1) / 6.0
		_prism(_lrect(Rect2(DOM_STEPS.x, DOM_TERRACE_V - d, DOM_STEPS.y - DOM_STEPS.x, d)), foot, top,
				DOM_SHADE, DOM_PAVING.darkened(0.03 * (k % 2)), M_STONE, M_STONE)
	_collide(_lrect(Rect2(DOM_STEPS.x, DOM_TERRACE_V - 2.0, DOM_STEPS.y - DOM_STEPS.x, 2.0)))
	# The middle bay's steps down into the courtyard (when the courtyard is lower).
	var drop := tt - pave
	if drop > 0.2:
		var n := clampi(roundi(drop / 0.15), 2, 8)
		for k in n:
			var d := 0.4 * (n - k)
			_prism(_lrect(Rect2(DOM_PIERS[1] + 0.7, body.y, DOM_PIERS[2] - DOM_PIERS[1] - 1.4, d)), pave - 0.3,
					tt - drop * (n - k) / (n + 1.0), DOM_SHADE, DOM_PAVING, M_STONE, M_STONE)
	# The soffit: the bodies' undersides, shaded, with a lamp in each bay (warm at night).
	for bv: Vector2 in DOM_BODY_V:
		var r := _lrect(Rect2(u0, bv.x, u1 - u0, bv.y - bv.x))
		var y := g + DOM_GF - 0.01
		_quad(Vector3(r[0].x, y, r[0].y), Vector3(r[1].x, y, r[1].y), Vector3(r[2].x, y, r[2].y), Vector3(r[3].x, y, r[3].y),
				Vector3.DOWN, DOM_SOFFIT)
	_mode = M_LAMP
	var bays := [u0] + DOM_PIERS + [u1]
	for k in bays.size() - 1:
		var mu := (float(bays[k]) + float(bays[k + 1])) * 0.5
		for lv: float in [body.x + 2.5, body.x + 7.0]:
			var c := _rect(mu, lv, 0.4, 0.4)
			var y := g + DOM_GF - 0.04
			_quad(Vector3(c[0].x, y, c[0].y), Vector3(c[1].x, y, c[1].y), Vector3(c[2].x, y, c[2].y), Vector3(c[3].x, y, c[3].y),
					Vector3.DOWN, DOM_LAMP)
	# A lantern on each pier's plaza face.
	for pu: float in DOM_PIERS:
		_lbox(pu, body.x - 0.05, 0.14, 0.1, g + 3.3, g + 3.85, DOM_LAMP, M_LAMP, DOM_IRON)
	_mode = M_STONE
	# The cafés: mullions on the glass, the signs, planters before them.
	var front_v := body.x + 1.6
	for i in DOM_LOBBIES.size():
		var lb: Vector2 = DOM_LOBBIES[i]
		var p0 := Vector2(lb.x, front_v)
		var p1 := Vector2(lb.y, front_v)
		var w := lb.y - lb.x
		for k in range(0, 4):
			_dp_strip(p0, p1, Vector2(0.0, -1.0), w * k / 3.0, 0.14, 0.06, DOM_TERRACE, DOM_GF, DOM_IRON)
		_dp_strip(p0, p1, Vector2(0.0, -1.0), w * 0.5, w, 0.06, DOM_TERRACE + 2.9, DOM_TERRACE + 3.0, DOM_IRON)
		for pu: float in [lb.x + 1.0, lb.y - 1.0]:
			_lbox(pu, body.x + 0.9, 0.45, 0.45, tt, tt + 0.7, DOM_GRANITE, M_STONE, DOM_SHADE)
			var c := _w(pu, body.x + 0.9)
			_frustum(_circle(c, 0.6, 6), tt + 0.7, _circle(c, 0.1, 6), tt + 2.4, DOM_LEAF, DOM_LEAF)
		var mid := _w((lb.x + lb.y) * 0.5, front_v)
		var out := Vector3(-_b.x, 0.0, -_b.y)
		if i == 0:
			# The cocktail bar: its tall neon Z behind the glass, the name over it.
			signs.append(["Z", Vector3(mid.x, tt + 1.2, mid.y), out, 0.95, DOM_SIGN])
			signs.append(["ZAMIESZAJ", Vector3(mid.x, g + DOM_GF - 1.55, mid.y), out, 5.6 / Neon.length_of("ZAMIESZAJ"), DOM_SIGN])
		else:
			signs.append(["SZARLOTKA", Vector3(mid.x, g + DOM_GF - 1.55, mid.y), out, 6.0 / Neon.length_of("SZARLOTKA"),
					Color(1.0, 0.82, 0.55)])
	# The loggias: a back wall with a door and two windows, a lantern each side; tables.
	for i in DOM_LOGGIAS.size():
		var lg: Vector2 = DOM_LOGGIAS[i]
		var span := Rect2(lg.x, DOM_LOGGIA_BACK, lg.y - lg.x, body.y - DOM_LOGGIA_BACK)
		_prism(_lrect(span), tt - 0.1, g + DOM_GF, DOM_STONE.darkened(0.06), Color(0, 0, 0, 0), M_STONE)
		var p0 := Vector2(lg.x, DOM_LOGGIA_BACK)
		var p1 := Vector2(lg.y, DOM_LOGGIA_BACK)
		var w := lg.y - lg.x
		_dp_panes(p0, p1, Vector2(0.0, -1.0), [w * 0.5], [DOM_TERRACE], 1.8, 2.9, DOM_DOOR, 0.05)
		_dp_panes(p0, p1, Vector2(0.0, -1.0), [w * 0.2, w * 0.8], [DOM_TERRACE + 0.5], 1.6, 2.6, DOM_LOBBY, 0.05)
		_mode = M_LAMP
		for s: float in [-1.6, 1.6]:
			_dp_strip(p0, p1, Vector2(0.0, -1.0), w * 0.5 + s, 0.22, 0.25, DOM_TERRACE + 2.3, DOM_TERRACE + 2.8, DOM_LAMP)
		_mode = M_STONE
		if i == 1:
			# Its name hangs in the bay's mouth, under the balcony, where the plaza sees it.
			var mid := _w(lg.x + w * 0.5, body.x - 0.3)
			signs.append(["CUDA NA PATYKU", Vector3(mid.x, g + DOM_GF - 1.45, mid.y), Vector3(-_b.x, 0.0, -_b.y),
					8.0 / Neon.length_of("CUDA NA PATYKU"), Color(1.0, 0.68, 0.22)])
		for tu: float in [lg.x + w * 0.27, lg.x + w * 0.73]:
			for tv: float in [body.x + 1.6, body.x + 4.6]:
				_dp_table(tu, tv, tt)
	# Café tables along the terrace before the arcade, leaving the steps' middle free.
	for tu: float in [16.5, 20.0, 23.5, 27.0, 30.5, 45.0, 48.5, 52.0, 55.5, 59.0]:
		_dp_table(tu, body.x - 2.2, tt)
	# Clipped ball trees before the towers.
	for tu: float in [2.2, 5.5, 8.8, 12.1, DOM_LEN - 12.1, DOM_LEN - 8.8, DOM_LEN - 5.5, DOM_LEN - 2.2]:
		_dp_topiary(tu, -1.3, tt)


## Wing shoulders lift the roofs behind the two ends while keeping the sign bases at 30 m.
## The Nowy Świat wing carries the long duct, the escarpment wing has separated plant groups.
func _dp_wing_roof(r: Rect2, g: float, west: bool) -> void:
	var deck := g + DOM_WING_EAVE + 0.58
	var shoulder := g + DOM_WING_TOP - 0.13
	var u := r.get_center().x
	kit_roof_parapet(r, g + DOM_WING_EAVE + 0.5, deck, g + DOM_WING_TOP,
			DOM_STONE, PAL_PALE_CONCRETE)
	_cap(_lrect(r), deck, DOM_ROOF.darkened(0.12))
	for v: float in [DOM_WING * 0.5, DOM_DEPTH - DOM_WING * 0.5]:
		_lbox(u, v, DOM_WING * 0.5 - 0.85, DOM_WING * 0.5 - 0.85,
				deck, shoulder, PAL_ROOF_DARK, M_STONE, PAL_ROOF_PALE)

	if west:
		_lbox(u + 2.8, 43.0, 0.63, 23.0, deck, deck + 0.46, PAL_GREY_STONE, M_STONE, PAL_ROOF_PALE)
		for v: float in [18.4, 36.7, 52.3, 67.9]:
			_lbox(u + 2.8, v, 1.15, 1.05, deck, deck + 0.82, PAL_GREY_STONE, M_STONE, PAL_PALE_CONCRETE)
		_lbox(u + 2.2, 9.6, 1.85, 2.15, shoulder, shoulder + 1.65, DOM_SHADE, M_STONE, PAL_ROOF_PALE)
		_lbox(u - 2.7, 11.0, 1.4, 1.4, shoulder, shoulder + 0.92, PAL_GREY_STONE, M_STONE, PAL_PALE_CONCRETE)
		_lbox(u + 1.8, 81.1, 1.9, 2.0, shoulder, shoulder + 1.48, DOM_SHADE, M_STONE, PAL_ROOF_PALE)
	else:
		# The original ROBUR board stands on a curb that meets its existing datum.
		_lbox(u, 1.2, 5.8, 0.22, shoulder, g + DOM_WING_TOP, PAL_GREY_STONE)
		for v: float in [7.2, 80.8]:
			_lbox(u - 2.0, v, 1.85, 2.0, shoulder, shoulder + 1.72, DOM_SHADE, M_STONE, PAL_ROOF_PALE)
			_lbox(u + 2.3, v + 2.6, 1.35, 1.6, shoulder, shoulder + 1.05, PAL_GREY_STONE, M_STONE, PAL_PALE_CONCRETE)
			_lbox(u - 1.9, v + 4.0, 1.0, 0.75, shoulder, shoulder + 0.76, PAL_GREY_STONE, M_STONE, PAL_ROOF_PALE)
		for v: float in [19.3, 26.6, 64.5, 71.0]:
			_lbox(u - 1.5, v, 0.62, 0.92, deck, deck + 0.72, PAL_GREY_STONE, M_STONE, PAL_ROOF_PALE)


## Most of the avenue bar's equipment lines the court half of the deck, behind WISTULA.
## The rear deck stays open between the small service groups at its wing junctions.
func _dp_body_roof(r: Rect2, g: float, avenue: bool) -> void:
	var deck := g + DOM_BODY_EAVE + 0.53
	kit_roof_parapet(r, g + DOM_BODY_EAVE + 0.45, deck, g + DOM_BODY_TOP,
			DOM_STONE, PAL_PALE_CONCRETE)
	_cap(_lrect(r), deck, DOM_ROOF.darkened(0.23))
	if avenue:
		# A low rail on three feet reaches the original WISTULA letter bases.
		var rail_v := r.position.y + 0.96
		for offset: float in [-4.2, 0.0, 4.2]:
			_lbox(DOM_LEN * 0.5 + offset, rail_v, 0.11, 0.15,
					deck, g + DOM_BODY_TOP - 0.1, PAL_ROOF_DARK)
		_lbox(DOM_LEN * 0.5, rail_v, 5.4, 0.08, g + DOM_BODY_TOP - 0.1, g + DOM_BODY_TOP, PAL_ROOF_DARK)
		_lbox(28.0, 11.9, 2.5, 2.0, deck, deck + 1.86, PAL_GREY_STONE, M_STONE, PAL_ROOF_PALE)
		_lbox(34.2, 12.7, 2.9, 1.7, deck, deck + 1.20, PAL_GREY_STONE, M_STONE, PAL_PALE_CONCRETE)
		_lbox(41.5, 12.2, 3.3, 2.2, deck, deck + 2.05, PAL_GREY_STONE, M_STONE, PAL_ROOF_PALE)
		_lbox(47.2, 13.1, 1.55, 1.55, deck, deck + 0.92, PAL_GREY_STONE, M_STONE, PAL_PALE_CONCRETE)
		_lbox(53.0, 11.8, 2.65, 2.15, deck, deck + 1.93, PAL_GREY_STONE, M_STONE, PAL_ROOF_PALE)
		for u: float in [19.5, 22.1, 57.5]:
			_lbox(u, 10.6, 0.8, 1.05, deck, deck + 0.76, PAL_GREY_STONE, M_STONE, PAL_PALE_CONCRETE)
	else:
		for u: float in [19.3, 55.2]:
			_lbox(u, r.position.y + 5.5, 1.35, 1.45, deck, deck + 1.05, PAL_GREY_STONE, M_STONE, PAL_ROOF_PALE)
			_lbox(u + 2.8, r.position.y + 6.0, 0.58, 0.9, deck, deck + 0.58, PAL_GREY_STONE, M_STONE, PAL_PALE_CONCRETE)


func _build_dom_partii(_site: Dictionary) -> void:
	_o = DOM_NW
	_a = DOM_A.normalized()
	_b = Vector2(-_a.y, _a.x)
	# The ground floor's level: the plaza before the front's middle (the east side falls ~3 m to
	# the escarpment, so the walls reach down past it).
	var front := _w(DOM_LEN * 0.5, -1.0)
	_g = map.terrain_height(front.x, front.y)
	var g := _g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	var foot := g - 4.5
	var wings := [Rect2(0.0, 0.0, DOM_WING, DOM_DEPTH), Rect2(DOM_LEN - DOM_WING, 0.0, DOM_WING, DOM_DEPTH)]
	var u0 := DOM_WING
	var u1 := DOM_LEN - DOM_WING
	var storeys := []   # the wings' window sills over the ground
	for k in 5:
		storeys.append(DOM_GF + DOM_STOREY * k + 0.85)
	var body_rows := [DOM_GF + DOM_STOREY + 0.9, DOM_GF + DOM_STOREY * 2.0 + 0.9, DOM_GF + DOM_STOREY * 3.0 + 0.9]
	var attic := [DOM_GF + DOM_STOREY * 5.0 + 1.2]
	var frieze := [DOM_GF + DOM_STOREY * 4.0 + 1.25]

	# --- the side wings -------------------------------------------------------------------
	for r: Rect2 in wings:
		var west := r.position.x < 1.0
		var outer_u := 0.0 if west else DOM_LEN
		var inner_u := DOM_WING if west else DOM_LEN - DOM_WING
		var o_out := Vector2(-1.0, 0.0) if west else Vector2(1.0, 0.0)
		var o_in := -o_out
		# The long street face (Nowy Świat's, or the back's): tower zones of three windows at both
		# ends, twenty bays of paired windows between, shop windows on the ground floor there.
		var s0 := Vector2(outer_u, 0.0)
		var s1 := Vector2(outer_u, DOM_DEPTH)
		var cols := [2.9, 7.1, 11.3]
		for c: float in [2.9, 7.1, 11.3]:
			cols.append(DOM_DEPTH - c)
		cols.append_array(_dp_cols(DOM_WING, DOM_DEPTH - DOM_WING, 20, 2, 1.45))
		_dp_panes(s0, s1, o_out, cols, storeys, 1.15, 2.3, DOM_GLASS)
		_dp_panes(s0, s1, o_out, cols, attic, 0.75, 0.75, DOM_GLASS)
		_dp_panes(s0, s1, o_out, _spread(DOM_WING, DOM_DEPTH - DOM_WING, 20), [1.0], 2.3, 4.2, DOM_LOBBY)
		# The towers' fronts (north and south): three windows a storey, the attic's five.
		for v: float in [0.0, DOM_DEPTH]:
			var f0 := Vector2(r.position.x, v)
			var f1 := Vector2(r.position.x + DOM_WING, v)
			var fo := Vector2(0.0, -1.0) if v < 1.0 else Vector2(0.0, 1.0)
			_dp_panes(f0, f1, fo, [2.9, 7.1, 11.3], storeys, 1.3, 2.3, DOM_GLASS)
			_dp_panes(f0, f1, fo, _spread(0.0, DOM_WING, 5), attic, 0.75, 0.75, DOM_GLASS)
			if v > 1.0:
				_dp_panes(f0, f1, fo, [7.1], [0.0], 2.4, 3.2, DOM_DOOR, 0.12)
			else:
				# The plaza's towers have no door: their ground floor is big stone panels, four
				# across and two high (F's photos, 2026-11-19).
				for k in range(1, 4):
					_dp_strip(f0, f1, fo, DOM_WING * k / 4.0, 0.1, 0.03, 0.9, DOM_GF - 0.35, DOM_SHADE)
				_dp_strip(f0, f1, fo, DOM_WING * 0.5, DOM_WING - 0.2, 0.03, DOM_GF * 0.5 + 0.2, DOM_GF * 0.5 + 0.3, DOM_SHADE)
		# The courtyard face: eighteen bays of paired windows; on the ground floor a portal in every
		# third bay (a dark door in a stone frame, a lamp each side), a window in the rest.
		var c0 := Vector2(inner_u, DOM_BODY_V[0].y)
		var c1 := Vector2(inner_u, DOM_BODY_V[1].x)
		var span := DOM_BODY_V[1].x - DOM_BODY_V[0].y
		_dp_panes(c0, c1, o_in, _dp_cols(0.0, span, 18, 2, 1.45), storeys, 1.15, 2.3, DOM_GLASS)
		_dp_panes(c0, c1, o_in, _dp_cols(0.0, span, 18, 2, 1.45), attic, 0.75, 0.75, DOM_GLASS)
		var bays := _spread(0.0, span, 18)
		var doors := []
		var wins := []
		for k in bays.size():
			if k % 3 == 1:
				doors.append(bays[k])
			else:
				wins.append(bays[k])
		_dp_panes(c0, c1, o_in, wins, [1.2], 1.6, 3.4, DOM_GLASS)
		_dp_panes(c0, c1, o_in, doors, [0.0], 1.9, 3.7, DOM_DOOR, 0.12)
		for t: float in doors:
			for side: float in [-1.0, 1.0]:
				_dp_strip(c0, c1, o_in, t + side * 1.2, 0.4, 0.16, 0.0, 4.2, DOM_LEDGE)
				_mode = M_LAMP
				_dp_strip(c0, c1, o_in, t + side * 1.75, 0.22, 0.3, 3.0, 3.5, DOM_LAMP)
				_mode = M_STONE
		# The mass, a darker plinth, the ledges, the cornice, the parapet and the roof.
		_prism(_lrect(r), foot, g + DOM_WING_EAVE, DOM_STONE, none, M_STONE)
		_band(_lrect(r), 0.08, foot, g + 0.9, DOM_SHADE)
		_dp_ring_ledge(r, 0.4, DOM_GF - 0.35, DOM_GF, DOM_LEDGE)
		for k in range(1, 6):
			var y := DOM_GF + DOM_STOREY * k
			_dp_ring_ledge(r, 0.22, y - 0.25, y, DOM_LEDGE)
		_prism(_lrect(r, 0.6), g + DOM_WING_EAVE, g + DOM_WING_EAVE + 0.5, DOM_LEDGE, DOM_LEDGE, M_STONE, M_STONE)
		_dp_wing_roof(r, g, west)
		_collide(_lrect(r))

	# --- the middle bodies ----------------------------------------------------------------
	for i in DOM_BODY_V.size():
		var bv: Vector2 = DOM_BODY_V[i]
		var r := Rect2(u0, bv.x, u1 - u0, bv.y - bv.x)
		var street_v := bv.x if i == 0 else bv.y
		var court_v := bv.y if i == 0 else bv.x
		var s_out := Vector2(0.0, -1.0) if i == 0 else Vector2(0.0, 1.0)
		for face: Array in [[street_v, s_out], [court_v, -s_out]]:
			var v: float = face[0]
			var o: Vector2 = face[1]
			var p0 := Vector2(u0, v)
			var p1 := Vector2(u1, v)
			var w := u1 - u0
			# The first row's French windows, one a bay; three rows of pairs; the frieze's squares.
			_dp_panes(p0, p1, o, _spread(0.0, w, 15), [DOM_GF + 0.35], 1.5, 3.0, DOM_GLASS)
			_dp_panes(p0, p1, o, _dp_cols(0.0, w, 15, 2, 1.5), body_rows, 0.95, 2.2, DOM_GLASS)
			_dp_panes(p0, p1, o, _dp_cols(0.0, w, 15, 2, 1.5), frieze, 0.7, 0.7, DOM_GLASS)
			# The pilaster grid between the bays, a ledge over the first row and under the frieze.
			for k in range(1, 15):
				_dp_strip(p0, p1, o, w * k / 15.0, 0.45, 0.12, DOM_GF + 0.3, DOM_GF + DOM_STOREY * 4.0, DOM_LEDGE)
			# (stopping short of the wings, whose own ledges at these heights reach 0.22 m out)
			var e0 := p0 + Vector2(0.25, 0.0)
			var e1 := p1 - Vector2(0.25, 0.0)
			_dp_ledge(e0, e1, o, 0.2, DOM_GF + DOM_STOREY - 0.2, DOM_GF + DOM_STOREY, DOM_LEDGE)
			_dp_ledge(e0, e1, o, 0.28, DOM_GF + DOM_STOREY * 4.0 - 0.3, DOM_GF + DOM_STOREY * 4.0, DOM_LEDGE)
			# The colonnade's piers on this face.
			var pv := v - o.y * 0.7
			for pu: float in DOM_PIERS:
				_lbox(pu, pv, 0.65, 0.65, g - 0.5, g + DOM_GF, DOM_STONE, M_STONE)
				_collide(_rect(pu, pv, 0.65, 0.65))
		# The mass over the colonnade, its cornice, parapet and roof.
		_prism(_lrect(r), g + DOM_GF, g + DOM_BODY_EAVE, DOM_STONE, none, M_STONE)
		_prism(_lrect(r, 0.6), g + DOM_BODY_EAVE, g + DOM_BODY_EAVE + 0.45, DOM_LEDGE, DOM_LEDGE, M_STONE, M_STONE)
		_dp_body_roof(r, g, i == 0)
		# The glass lobbies, lit from inside at night.
		for lb: Vector2 in DOM_LOBBIES:
			var lr := Rect2(lb.x, bv.x + 1.6, lb.y - lb.x, bv.y - bv.x - 3.2)
			_prism(_lrect(lr), g - 0.3, g + DOM_GF, DOM_LOBBY, none, M_PAVILION)
			_collide(_lrect(lr))
	# The balcony over the front colonnade: a stone slab and an iron railing.
	var bal := Rect2(u0 + 0.3, DOM_BODY_V[0].x - 0.85, u1 - u0 - 0.6, 0.85)
	_prism(_lrect(bal), g + DOM_GF, g + DOM_GF + 0.25, DOM_LEDGE, DOM_LEDGE, M_STONE, M_STONE)
	_prism(_lrect(Rect2(bal.position.x, bal.position.y, bal.size.x, 0.06)), g + DOM_GF + 0.25, g + DOM_GF + 1.25,
			DOM_IRON, DOM_IRON, M_STONE, M_STONE)

	# --- the courtyard ----------------------------------------------------------------------
	# Pale slabs over the colonnades and the courtyard at its highest ground, a dark key border
	# and a lighter field in the courtyard.
	var yard := Rect2(u0, DOM_BODY_V[0].x, u1 - u0, DOM_BODY_V[1].y - DOM_BODY_V[0].x)
	var court := Rect2(u0, DOM_BODY_V[0].y, u1 - u0, DOM_BODY_V[1].x - DOM_BODY_V[0].y)
	var top := g
	for k in 30:
		var q := _w(u0 + (k % 6 + 0.5) / 6.0 * (u1 - u0), yard.position.y + (k / 6 + 0.5) / 5.0 * yard.size.y)
		top = maxf(top, map.terrain_height(q.x, q.y))
	var pave := top + 0.06
	_prism(_lrect(yard), g - 0.6, pave, DOM_SHADE, DOM_PAVING, M_STONE, M_STONE)
	_cap(_lrect(court, -1.6), pave + 0.035, DOM_KEY)
	_cap(_lrect(court, -2.4), pave + 0.07, DOM_FIELD)
	# The fountain: a rounded long pool whose sides swing in one wave (the photos), round the
	# mapped one; its granite rim, the water, the warm strip under the rim, five jets.
	var pool := PackedVector2Array()
	for k in 40:
		var t := TAU * k / 40.0
		var c := cos(t)
		var s := sin(t)
		var y := 10.0 * signf(s) * pow(absf(s), 0.5)
		var x := 3.6 * signf(c) * pow(absf(c), 0.5) + 0.9 * sin(PI * y / 10.0)
		pool.append(_w(DOM_FOUNTAIN_UV.x + x, DOM_FOUNTAIN_UV.y + y))
	if Geometry2D.is_polygon_clockwise(pool):
		pool.reverse()
	# The rim's outer edge: each point pushed 0.5 m out along its corner's bisector (the same
	# count as the pool's, so the top strip pairs them).
	var rim := PackedVector2Array()
	for k in pool.size():
		var p0 := pool[(k + pool.size() - 1) % pool.size()]
		var p1 := pool[k]
		var p2 := pool[(k + 1) % pool.size()]
		var n := (_out(pool, p0, p1) + _out(pool, p1, p2)).normalized()
		rim.append(p1 + n * 0.5)
	var ground := pave + 0.07
	_prism(rim, ground - 0.1, ground + 0.6, DOM_GRANITE, none, M_STONE)
	_strip(pool, rim, ground + 0.6, DOM_GRANITE.lightened(0.08))
	for k in pool.size():
		var a := pool[k]
		var b := pool[(k + 1) % pool.size()]
		_wall(a, b, ground + 0.4, ground + 0.6, -_out(pool, a, b), DOM_GRANITE.darkened(0.08))
	_cap(pool, ground + 0.4, DOM_POOL)
	# The warm strip under the rim and its light on the slabs (a pale warm ring by day, aglow
	# at night, as F's night photo).
	_band(rim, 0.06, ground, ground + 0.18, DOM_LED, M_LAMP)
	var halo := PackedVector2Array()
	for k in rim.size():
		halo.append(rim[k] + (rim[k] - pool[k]).normalized() * 0.75)
	_mode = M_LAMP
	_strip(rim, halo, ground + 0.03, DOM_HALO)
	_mode = M_STONE
	for j: Vector2 in [Vector2(0.0, 3.0), Vector2(-5.0, 4.0), Vector2(5.0, 4.0), Vector2(-2.5, 2.2), Vector2(2.5, 2.2)]:
		var p := _w(DOM_FOUNTAIN_UV.x + 0.9 * sin(PI * j.x / 10.0), DOM_FOUNTAIN_UV.y + j.x)
		_beam(Vector3(p.x, ground + 0.4, p.y), Vector3(p.x, ground + 0.4 + j.y, p.y), 0.24 if j.y > 3.0 else 0.16, DOM_JET, true, M_LAMP)
	_collide(rim)
	# Planters with clipped shrubs by the colonnades' courtyard mouths.
	_mode = M_STONE
	for pl: Vector2 in [Vector2(20.0, 19.5), Vector2(55.5, 19.5), Vector2(20.0, 71.1), Vector2(55.5, 71.1)]:
		_lbox(pl.x, pl.y, 0.6, 0.6, pave - 0.1, pave + 0.75, DOM_GRANITE, M_STONE, DOM_SHADE)
		var c := _w(pl.x, pl.y)
		_frustum(_circle(c, 0.55, 6), pave + 0.75, _circle(c, 0.08, 6), pave + 2.3, DOM_LEAF, DOM_LEAF)

	_dp_courtyard_life(pave + 0.07)
	_dp_arcade(g, pave)

	# --- the roof signs (parodies) ------------------------------------------------------------
	var wing_top := g + DOM_WING_TOP
	# PEPEO ŻUBR in red letters on a white board over the Nowy Świat tower, on its plaza and
	# street fronts (F, 2026-11-20: "make Bank Pekao": the bank's white board with the red bison
	# stands on this tower, his Street View photos).
	# F 2026-11-21: "Bank Pepeo" was too big; "maybe only Żubr", smaller, as his phone shot.
	var top_sign := "ŻUBR"
	var k_r := 1.4
	var r_len := Neon.length_of(top_sign) * k_r
	var r_h := Neon.ROW_H * Neon.PIXEL * k_r
	_lbox(r_len * 0.5 + 2.5, 0.35, r_len * 0.5 + 0.4, 0.1, wing_top, wing_top + r_h + 0.9, DOM_BOARD, M_STONE, DOM_SHADE)
	_lbox(0.35, r_len * 0.5 + 2.5, 0.1, r_len * 0.5 + 0.4, wing_top, wing_top + r_h + 0.9, DOM_BOARD, M_STONE, DOM_SHADE)
	for f: Array in [[_a, -_b], [_b, -_a]]:
		var along: Vector2 = f[0]
		var o: Vector2 = f[1]
		var mid := DOM_NW + along * (r_len * 0.5 + 2.5) - o * 0.6
		signs.append([top_sign, Vector3(mid.x, wing_top + 0.45, mid.y), Vector3(o.x, 0.0, o.y), k_r, DOM_ZUBR])
	# ROBUR (the oak in Latin) in navy letters on a white board over the north-east tower's front.
	var bu := DOM_LEN - DOM_WING * 0.5
	_lbox(bu, 1.2, 6.0, 0.25, wing_top, wing_top + 3.4, DOM_BOARD, M_STONE, DOM_SHADE)
	var k_z := minf(1.5, 10.6 / Neon.length_of("ROBUR"))
	var zp := _w(bu, 0.9)
	signs.append(["ROBUR", Vector3(zp.x, wing_top + 0.5, zp.y), Vector3(-_b.x, 0.0, -_b.y), k_z, DOM_NAVY])
	# WISTULA in letters on the front body's roof.
	var k_w := 11.0 / Neon.length_of("WISTULA")
	var wp := _w(DOM_LEN * 0.5, DOM_BODY_V[0].x + 1.2)
	signs.append(["WISTULA", Vector3(wp.x, g + DOM_BODY_TOP, wp.y), Vector3(-_b.x, 0.0, -_b.y), k_w, DOM_WISTULA])


# --- Nowy Świat 4A, the glass corner south of Dom Partii (F's night photo, 2026-11-26) -----------

## The office block at Nowy Świat 4A (OpenStreetMap's "Nowy Świat 2.0"), modelled whole from F's
## night photo from Rondo de Gaulle'a, Street View (2026-08) and the 3D Tiles render: a 78 m wedge
## along the lane south of Dom Partii, its west end rounded onto Nowy Świat. From the mapped parts:
## - a recessed glass lobby 6.6 m high (OSM's min_height of the overhang) on slim round columns,
##   lit pink-violet at night (the photo; M_PAVILION + 0.375, SOWA CLUB's tone): PRZEGRYWKI, the
##   board-game and arcade bar (the Zagrywki parody, F's "zGrywki"; storefronts.gd's venue stands
##   at this corner);
## - a copper-brown fascia and soffit over it (Street View), then four storeys of silvery glass
##   lit cool white at night (to OSM's 20.8 m) with dark frame bands at every floor and vertical fins every 1.6 m that glow
##   white at night (the photo's lit fins);
## - a white band with the flag's red stripe under it (20.8-22.3 m) wearing the tenant's sign as a
##   parody: PGR (the state farm, for the arms group's three letters), then the set-back glass top
##   storey to 24.6 m behind a glass rail;
## - on the roof a white plant box and, at the rounded end, an 11 m white pole with the Polish
##   flag caught mid-wave (a fixed ripple in the city mesh: no extra draw call).
const NS4A_STOREY := 3.55
const NS4A_LOBBY := 6.6
const NS4A_FASCIA := 7.4
const NS4A_GLASS_TOP := 20.8
const NS4A_BAND_RED := 21.25
const NS4A_BAND_TOP := 22.3
const NS4A_TOP := 24.6
const NS4A_FIN_STEP := 1.6
const NS4A_LOBBY_GLASS := Color("#3f3a62")
const NS4A_COPPER := Color("#8a4a2f")
const NS4A_TOP_GLASS := Color("#5d7277")
const NS4A_FRAME := Color("#2a2c30")
const NS4A_FIN := Color("#d3dadd")
const NS4A_WHITE := Color("#f1f1ee")
const NS4A_RED := Color("#d4213d")
const NS4A_ROOF := Color("#8f9294")
const NS4A_RAIL := Color("#c6d3d7")
const NS4A_SIGN := Color(0.14, 0.17, 0.28)


func _find_ns4a() -> void:
	var outline := _landmark("Nowy Świat 2.0")
	if outline.size() < 3:
		return
	# The overhang (OSM's part from 6.6 m) stands up to 1.6 m proud of the outline: the zone takes it.
	_add_site("ns4a", [_largest(Geometry2D.offset_polygon(outline, 1.8, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "ns4a":
		sites[-1]["ring"] = _simplify(outline, 0.25)


func _build_ns4a(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	var g := _g
	var lobby := _largest(Geometry2D.offset_polygon(ring, -1.0, Geometry2D.JOIN_MITER))
	var fascia := _largest(Geometry2D.offset_polygon(ring, 0.5, Geometry2D.JOIN_MITER))
	var body := _largest(Geometry2D.offset_polygon(ring, 0.3, Geometry2D.JOIN_MITER))
	var top := _largest(Geometry2D.offset_polygon(ring, -1.6, Geometry2D.JOIN_MITER))
	# The lobby: violet-lit glass behind the columns, the copper fascia and its soffit over it.
	_prism(lobby, g - 0.5, g + NS4A_LOBBY, NS4A_LOBBY_GLASS, Color(0, 0, 0, 0), M_PAVILION + 0.375)
	_prism(fascia, g + NS4A_LOBBY, g + NS4A_FASCIA, NS4A_COPPER, Color(0, 0, 0, 0), M_STONE)
	_soffit(fascia, g + NS4A_LOBBY, NS4A_COPPER.darkened(0.25))
	var cols := _ns4a_along(_largest(Geometry2D.offset_polygon(ring, -0.3, Geometry2D.JOIN_MITER)), 9.0)
	for c: Vector2 in cols:
		_prism(_circle(c, 0.32, 8), g - 0.3, g + NS4A_LOBBY, NS4A_FRAME.lightened(0.5), Color(0, 0, 0, 0), M_STONE)
	# Four storeys of glass, lit cool white floor to ceiling at night as in the photo (M_PAVILION +
	# 0.5, Varso's crown's tone), a dark frame band at every floor, the fins in front of the glass.
	_prism(body, g + NS4A_FASCIA, g + NS4A_GLASS_TOP, NS4A_GLASS, Color(0, 0, 0, 0), M_PAVILION + 0.5)
	for k in 4:
		var y := g + NS4A_FASCIA + k * NS4A_STOREY
		_band(ring, 0.6, y - 0.05, y + 0.42, NS4A_FRAME)
	var fins := _largest(Geometry2D.offset_polygon(ring, 0.42, Geometry2D.JOIN_MITER))
	_mode = M_LAMP
	for i in fins.size():
		var a := fins[i]
		var b := fins[(i + 1) % fins.size()]
		var length := a.distance_to(b)
		if length < 0.3:
			continue
		var e := (b - a) / length
		var o := _out(fins, a, b)
		var n := maxi(1, roundi(length / NS4A_FIN_STEP))
		for k in n:
			var c := a + e * length * (k + 0.5) / n
			var p0 := c - e * 0.15
			var p1 := c + e * 0.15
			_quad(Vector3(p0.x, g + NS4A_FASCIA, p0.y), Vector3(p1.x, g + NS4A_FASCIA, p1.y),
					Vector3(p1.x, g + NS4A_GLASS_TOP, p1.y), Vector3(p0.x, g + NS4A_GLASS_TOP, p0.y),
					Vector3(o.x, 0.0, o.y), NS4A_FIN)
	_mode = M_STONE
	# The flag-coloured band, the terrace round the top storey, its glass rail, the top storey.
	_band(ring, 0.6, g + NS4A_GLASS_TOP, g + NS4A_BAND_RED, NS4A_RED)
	var deck := _largest(Geometry2D.offset_polygon(ring, 0.6, Geometry2D.JOIN_MITER))
	_prism(deck, g + NS4A_BAND_RED, g + NS4A_BAND_TOP, NS4A_WHITE, Color("#b8bbbe"), M_STONE, M_STONE)
	_parapet(_largest(Geometry2D.offset_polygon(ring, 0.45, Geometry2D.JOIN_MITER)), g + NS4A_BAND_TOP, 1.0, NS4A_RAIL)
	_prism(top, g + NS4A_BAND_TOP, g + NS4A_TOP, NS4A_TOP_GLASS, NS4A_ROOF, M_GLASS, M_STONE)
	_parapet(top, g + NS4A_TOP, 0.5, NS4A_WHITE)
	# The roof: the white plant box and the flagpole near the rounded end (the long axis from it).
	var west := Vector2.ZERO
	var east := Vector2.ZERO
	for q in ring:
		if q.x < west.x or west == Vector2.ZERO:
			west = q
		if q.x > east.x or east == Vector2.ZERO:
			east = q
	_o = _centre(top)
	_a = (east - west).normalized()
	_b = Vector2(-_a.y, _a.x)
	var lw := _local(west)
	_lbox(lw.x + 16.0, 0.0, 5.0, 2.6, g + NS4A_TOP, g + NS4A_TOP + 3.2, NS4A_WHITE, M_STONE, Color("#dcdcd8"))
	var pole := _w(lw.x + 6.5, 0.0)
	var pole_top := g + NS4A_TOP + 11.0
	_beam(Vector3(pole.x, g + NS4A_TOP, pole.y), Vector3(pole.x, pole_top + 0.3, pole.y), 0.18, NS4A_WHITE)
	_ns4a_flag(Vector3(pole.x, pole_top, pole.y), Vector3(_a.x, 0.0, _a.y), 2.7, 1.7)
	_collide(lobby)
	# PGR on the white band's north face near the rounded corner (the photo's sign).
	var best := INF
	var at := Vector2.ZERO
	var face := Vector2.ZERO
	for i in deck.size():
		var a := deck[i]
		var b := deck[(i + 1) % deck.size()]
		var o := _out(deck, a, b)
		var mid := (a + b) * 0.5
		var d := mid.distance_to(west + _a * 9.0)
		if o.dot(-_b if _b.y > 0.0 else _b) > 0.8 and a.distance_to(b) > 2.0 and d < best:
			best = d
			at = mid
			face = o
	if best < 12.0:
		var k_s := 0.42
		signs.append(["PGR", Vector3(at.x, g + NS4A_BAND_RED + 0.06, at.y), Vector3(face.x, 0.0, face.y), k_s, NS4A_SIGN])


## Points every `step` m round a ring (the lobby's columns).
func _ns4a_along(ring: PackedVector2Array, step: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var carry := step * 0.5
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var length := a.distance_to(b)
		var t := carry
		while t < length:
			out.append(a.lerp(b, t / length))
			t += step
		carry = t - length
	return out


## The Polish flag on its pole, caught mid-wave: `top` the pole's top (the hoist's upper corner),
## `fly` the way it streams (level, unit), `w` × `h` m; six strips that swing in and out of the
## plane, white over red, both faces drawn.
func _ns4a_flag(top: Vector3, fly: Vector3, w: float, h: float) -> void:
	var side := Vector3.UP.cross(fly).normalized()
	var n := 6
	for k in n:
		var t0 := float(k) / n
		var t1 := float(k + 1) / n
		var s0 := side * sin(t0 * TAU * 1.1) * 0.28 * t0
		var s1 := side * sin(t1 * TAU * 1.1) * 0.28 * t1
		var d0 := Vector3.DOWN * 0.18 * t0 * t0
		var d1 := Vector3.DOWN * 0.18 * t1 * t1
		var a0 := top + fly * w * t0 + s0 + d0
		var a1 := top + fly * w * t1 + s1 + d1
		var nrm := (a1 - a0).cross(Vector3.UP).normalized()
		for half in 2:
			var col := NS4A_WHITE if half == 0 else NS4A_RED
			var y0 := -h * 0.5 * half
			var y1 := y0 - h * 0.5
			var p0 := a0 + Vector3.UP * y0
			var p1 := a1 + Vector3.UP * y0
			var p2 := a1 + Vector3.UP * y1
			var p3 := a0 + Vector3.UP * y1
			_quad(p0, p1, p2, p3, nrm, col)
			_quad(p1, p0, p3, p2, -nrm, col)


# --- The Bridge and Grzybowska 77 (F's photos, 2026-11-06) -----------------------------------

## The Bridge (Plac Europejski, by Towarowa; spec docs/landmarks/specs/bridge.md), rebuilt from
## F's nine photos (2026-11-06): a 174 m glass shaft whose faces fold along long diagonal seams
## into big triangular facets, each tilted a little so it catches the sky differently; the south
## end steps down to 149 m with a dark notched crown block (149-168 m) set in over it; the bank's
## blue name on the top of the long faces as a parody, ERZATZ; a 12 m glazed atrium lobby set
## back under the tower, its soffit timber, leaning concrete columns along the street faces.
## The tower's frame: u along the long west face from its north end to the south, v across to
## the east (metres from the west face's north corner).
const BR_O := Vector2(-2778.8, 80.8)
const BR_U := Vector2(0.2095, 0.9778)
const BR_TOP := 174.0      ## the north part's roof (OSM's 174 m)
const BR_STEP := 149.0     ## the south part's glass top (F's aerial: 25 m under the roof)
const BR_CROWN := 168.0    ## the dark crown block's top
const BR_CUT := 30.0       ## u of the step: the south 13 m of the tower is the low part
const BR_LOBBY := 12.0     ## the atrium's height; the facets start over it
const BR_GLASS := Color("#34506f")  # dark navy like its Rondo neighbours (F, 2026-11-17)
const BR_SEAM := Color("#1e252c")
const BR_DARK := Color("#24282c")
const BR_ROOF := Color("#646b70")
const BR_LOBBY_GLASS := Color("#9a8c76")  # warm: the timber slats behind the atrium's glass
const BR_TIMBER := Color("#b0824e")
const BR_CONCRETE := Color("#5e6266")
const BR_SIGN := Color(0.2, 0.55, 1.0)  # the bank's blue
## The folds, from F's aerial and the street photos: seams as polylines in (s, t), s along a face
## from its north (or west) end, t up the tower's 174 m. They start and end beyond a face's edge
## or on another seam, so each splits the face into whole facets.
const BR_FOLDS_LONG := [
	[Vector2(0.07, 1.03), Vector2(0.25, 0.51), Vector2(0.28, -0.03)],
	[Vector2(0.72, 0.88), Vector2(0.48, 0.48), Vector2(0.29, 0.02)],
	[Vector2(0.48, 0.50), Vector2(0.48, 0.09)],
	[Vector2(0.26, 0.04), Vector2(0.70, 0.18), Vector2(1.03, 0.18)],
	[Vector2(0.86, 0.47), Vector2(1.03, 0.22)],
]
const BR_FOLDS_SHORT := [
	[Vector2(0.12, 1.03), Vector2(0.88, 0.32), Vector2(1.03, 0.26)],
	[Vector2(-0.03, 0.40), Vector2(0.55, 0.12), Vector2(0.60, -0.03)],
]
## The facets' shading: a colour step and a turn of the normal (degrees about the vertical).
const BR_SHADE := [[0.0, 0.0], [0.13, 11.0], [-0.11, -9.0], [0.07, 15.0], [-0.06, -13.0]]


func _find_bridge() -> void:
	var outline := _landmark("The Bridge")
	if outline.size() >= 3:
		_add_site("bridge", [outline])
		if not sites.is_empty() and sites[-1]["key"] == "bridge":
			sites[-1]["raw"] = outline
	var g77 := _landmark("Bellona")
	if g77.size() >= 3:
		_add_site("grzybowska77", [g77])
		if not sites.is_empty() and sites[-1]["key"] == "grzybowska77":
			sites[-1]["raw"] = g77


func _br_u(p: Vector2) -> float:
	return (p - BR_O).dot(BR_U)


func _build_bridge(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["raw"]
	var ring := _simplify(raw, 1.6)
	_g = _ground_under(raw)
	var g := _g
	var v := Vector2(BR_U.y, -BR_U.x)
	var big := 200.0
	var north_half := PackedVector2Array([BR_O - BR_U * big - v * big, BR_O + BR_U * BR_CUT - v * big,
			BR_O + BR_U * BR_CUT + v * big, BR_O - BR_U * big + v * big])
	var south_half := PackedVector2Array([BR_O + BR_U * BR_CUT - v * big, BR_O + BR_U * big - v * big,
			BR_O + BR_U * big + v * big, BR_O + BR_U * BR_CUT + v * big])
	var north := _largest(Geometry2D.intersect_polygons(ring, north_half))
	var south := _largest(Geometry2D.intersect_polygons(ring, south_half))
	var longest := 0.0
	for i in ring.size():
		longest = maxf(longest, ring[i].distance_to(ring[(i + 1) % ring.size()]))
	# The shaft: every face of the outline, faceted along its folds.
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var l := a.distance_to(b)
		if l < 0.5:
			continue
		var folds: Array = []
		if l >= longest * 0.6:
			folds = BR_FOLDS_LONG
		elif l >= 12.0:
			folds = BR_FOLDS_SHORT
		_br_face(ring, a, b, g, folds)
	# The step's inner face: the north part's glass from the low part's top to the roof.
	_mode = M_SKIN + float(S_FINS) / 16.0
	for i in north.size():
		var a := north[i]
		var b := north[(i + 1) % north.size()]
		if absf(_br_u(a) - BR_CUT) < 0.05 and absf(_br_u(b) - BR_CUT) < 0.05:
			_wall(a, b, g + BR_STEP, g + BR_TOP, _out(north, a, b), BR_GLASS)
	# Roofs: the north part's flat top with a plant box; the low part's ledge and its dark crown.
	_mode = M_STONE
	_cap(north, g + BR_TOP, BR_ROOF)
	_no_roof = true
	_prism(_square(_centre(north), 3.0), g + BR_TOP, g + BR_TOP + 3.0, BR_ROOF.darkened(0.15), BR_ROOF, M_STONE, M_STONE)
	_no_roof = false
	if south.size() >= 3:
		_cap(south, g + BR_STEP, BR_ROOF)
		var box := _largest(Geometry2D.offset_polygon(south, -0.9))
		if box.size() >= 3:
			_prism(box, g + BR_STEP, g + BR_CROWN, BR_DARK, BR_DARK.lightened(0.1), M_SKIN + float(S_DARK) / 16.0, M_STONE)
	_br_lobby(ring, g)
	_br_sign(north, g)
	_aviation(north, func(_q: Vector2) -> float: return g + BR_TOP)
	_collide(raw)
	pocket_rings.append(raw)


## One face a→b of the shaft, from the lobby's top to its roof (the step where it crosses BR_CUT),
## split along `folds` into facets, each a shade lighter or darker and turned a few degrees; dark
## seams over the folds.
func _br_face(ring: PackedVector2Array, a: Vector2, b: Vector2, g: float, folds: Array) -> void:
	var l := a.distance_to(b)
	var e := (b - a) / l
	var out := _out(ring, a, b)
	var ua := _br_u(a)
	var ub := _br_u(b)
	# s runs from the face's north end (smaller u); for a face across the tower (u nearly the
	# same at both ends), from its west end.
	var flip := ua > ub + 0.5 if absf(ua - ub) > 0.5 else (a.x > b.x)
	var top_at := func(x: float) -> float:
		var q := a + e * x
		return BR_TOP if _br_u(q) < BR_CUT else BR_STEP
	var y0 := BR_LOBBY
	var face := PackedVector2Array()
	face.append(Vector2(0.0, y0))
	face.append(Vector2(l, y0))
	var ta: float = top_at.call(0.02)
	var tb: float = top_at.call(l - 0.02)
	face.append(Vector2(l, tb))
	if absf(ta - tb) > 0.1:
		var xc := clampf((BR_CUT - ua) / (ub - ua) * l, 0.0, l)
		face.append(Vector2(xc, tb))
		face.append(Vector2(xc, ta))
	face.append(Vector2(0.0, ta))
	var pieces: Array = [face]
	var face_cw := Geometry2D.is_polygon_clockwise(face)
	var seams: Array = []
	for f: Array in folds:
		var pts: Array[Vector2] = []
		for q: Vector2 in f:
			var x := (1.0 - q.x) * l if flip else q.x * l
			pts.append(Vector2(x, q.y * BR_TOP))
		seams.append(pts)
		for k in range(pts.size() - 1):
			var p0: Vector2 = pts[k]
			var p1: Vector2 = pts[k + 1]
			var d := (p1 - p0).normalized()
			var nn := Vector2(-d.y, d.x) * 0.04
			p0 -= d * 0.3
			p1 += d * 0.3
			var strip := PackedVector2Array([p0 - nn, p1 - nn, p1 + nn, p0 + nn])
			var next: Array = []
			for pc: PackedVector2Array in pieces:
				# A seam ending inside a facet cuts a hole (the other winding): not a facet.
				for r in Geometry2D.clip_polygons(pc, strip):
					if r.size() >= 3 and Geometry2D.is_polygon_clockwise(r) == face_cw:
						next.append(r)
			pieces = next
	var keep := _mode
	_mode = M_SKIN + float(S_FINS) / 16.0
	var nv := Vector3(out.x, 0.0, out.y)
	for pc: PackedVector2Array in pieces:
		var c := _centre(pc)
		var hsh := fposmod(sin(c.x * 0.731 + c.y * 0.173 + a.x * 0.01) * 43758.5453, 1.0)
		var sh: Array = BR_SHADE[int(hsh * BR_SHADE.size()) % BR_SHADE.size()] if folds.size() > 0 else BR_SHADE[0]
		var col := BR_GLASS.lightened(float(sh[0])) if float(sh[0]) >= 0.0 else BR_GLASS.darkened(-float(sh[0]))
		var n := nv.rotated(Vector3.UP, deg_to_rad(float(sh[1])))
		var idx := Geometry2D.triangulate_polygon(pc)
		for t in range(0, idx.size() - 2, 3):
			var q0 := pc[idx[t]]
			var q1 := pc[idx[t + 1]]
			var q2 := pc[idx[t + 2]]
			var w0 := a + e * q0.x
			var w1 := a + e * q1.x
			var w2 := a + e * q2.x
			var top := maxf(ta, tb)
			_tri(Vector3(w0.x, g + q0.y, w0.y), Vector3(w1.x, g + q1.y, w1.y), Vector3(w2.x, g + q2.y, w2.y), n, col,
					Vector2(q0.x, q0.y), Vector2(q1.x, q1.y), Vector2(q2.x, q2.y), top)
	# The seams: dark mullion-thick lines 0.1 to 0.35 m proud, clipped to the face's top.
	_mode = M_STONE
	for si in seams.size():
		var pts: Array = seams[si]
		# Each seam, and each leg of one, a little prouder than the last: where two meet their beams
		# never share a plane.
		for k in range(pts.size() - 1):
			var proud := 0.1 + 0.05 * si + 0.025 * k
			var p0: Vector2 = pts[k]
			var p1: Vector2 = pts[k + 1]
			var lim0: float = top_at.call(clampf(p0.x, 0.02, l - 0.02))
			var lim1: float = top_at.call(clampf(p1.x, 0.02, l - 0.02))
			p0 = Vector2(clampf(p0.x, 0.0, l), clampf(p0.y, y0, lim0))
			p1 = Vector2(clampf(p1.x, 0.0, l), clampf(p1.y, y0, lim1))
			if p0.distance_to(p1) < 0.5:
				continue
			var w0 := a + e * p0.x + out * proud
			var w1 := a + e * p1.x + out * proud
			_beam(Vector3(w0.x, g + p0.y, w0.y), Vector3(w1.x, g + p1.y, w1.y), 0.5, BR_SEAM, false)
	_mode = keep


## The atrium: warm glass set 1.6 m back under the tower (the timber slats show through), the
## timber soffit, and leaning concrete columns in V pairs every 9 m along the faces.
func _br_lobby(ring: PackedVector2Array, g: float) -> void:
	var inner := _largest(Geometry2D.offset_polygon(ring, -1.6))
	if inner.size() < 3:
		return
	_prism(inner, g - 0.4, g + BR_LOBBY, BR_LOBBY_GLASS, Color(0, 0, 0, 0), M_PAVILION)
	_soffit(ring, g + BR_LOBBY, BR_TIMBER)
	var keep := _mode
	_mode = M_STONE
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var l := a.distance_to(b)
		if l < 10.0:
			continue
		var e := (b - a) / l
		var o := _out(ring, a, b)
		var n := floori(l / 9.0)
		var pad := (l - (n - 1) * 9.0) * 0.5
		for k in n:
			var p := a + e * (pad + 9.0 * k) - o * 0.8
			var lean := e * (2.2 if k % 2 == 0 else -2.2)
			_beam(Vector3(p.x - lean.x, g - 0.2, p.y - lean.y), Vector3(p.x + lean.x, g + BR_LOBBY, p.y + lean.y), 0.8, BR_CONCRETE)
	_mode = keep


## ERZATZ, the bank's parody (the tower's new tenant, F 2026-11-06), in blue at the top of the two long faces of the north part
## (F's aerial: high on the long face, over the north end), 4 m under the roof.
func _br_sign(north: PackedVector2Array, g: float) -> void:
	var v := Vector2(BR_U.y, -BR_U.x)
	for i in north.size():
		var a := north[i]
		var b := north[(i + 1) % north.size()]
		var l := a.distance_to(b)
		var o := _out(north, a, b)
		if l < 20.0 or absf(o.dot(v)) < 0.8:
			continue
		var mid := (a + b) * 0.5 + o * 0.15
		var k := 0.62 * l / Neon.length_of(BR_WORD)
		var base_y := g + BR_TOP - 4.0 - Neon.ROW_H * Neon.PIXEL * k
		signs.append([BR_WORD, Vector3(mid.x, base_y, mid.y), Vector3(o.x, 0.0, o.y), k, BR_SIGN])


const BR_WORD := "ERZATZ"


## Grzybowska 77 (spec docs/landmarks/specs/bridge.md, part 2), from F's photos: a post-war office
## block in warm tan brick over a pale stone ground floor of square piers (dark glazing and brown
## spandrels between them), a stone band with a long balcony and a black rail over the street,
## four storeys of windows in stone frames, a stone cornice, a set-back pale attic storey and roof
## plant. The wall it shares with The Bridge has no windows.
const G77_GROUND := 5.6
const G77_FLOOR := 3.35
const G77_TOP := 19.4      ## the cornice (G77_GROUND + 4 storeys)
const G77_ATTIC := 3.0
const G77_BRICK := Color("#b08a6a")
const G77_STONE := Color("#d9d2c3")
const G77_PANE := Color("#4a5560")
const G77_SPANDREL := Color("#7a5038")
const G77_ROOF := Color("#8f9396")
const G77_RAIL := Color("#25282a")
const G77_BAY := 3.3


func _build_bellona(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["raw"]
	var ring := _simplify(raw, 0.8)
	_g = _ground_under(raw)
	var g := _g
	var none := Color(0, 0, 0, 0)
	_mode = M_STONE
	var tower := _landmark("The Bridge")
	var shared := PackedVector2Array()
	if tower.size() >= 3:
		shared = _largest(Geometry2D.offset_polygon(tower, 1.5))
	# Windows and piers first (proud of the walls), then the walls.
	_g77_ground(ring, g, shared)
	for k in 4:
		var y0 := G77_GROUND + 0.6 + G77_FLOOR * k + 0.85
		_g77_windows(ring, g, y0, y0 + 1.85, shared)
	_prism(ring, g - 0.4, g + G77_GROUND, G77_STONE.darkened(0.25), none, M_STONE)
	_prism(ring, g + G77_GROUND, g + G77_GROUND + 0.6, G77_STONE, none, M_STONE)
	_prism(ring, g + G77_GROUND + 0.6, g + G77_TOP, G77_BRICK, none, M_STONE)
	var cornice := _largest(Geometry2D.offset_polygon(ring, 0.35, Geometry2D.JOIN_MITER))
	_prism(cornice, g + G77_TOP, g + G77_TOP + 0.7, G77_STONE, G77_ROOF, M_STONE, M_STONE)
	_g77_balcony(ring, g, shared)
	# The attic, 2 m back, pale, a row of small windows; roof plant on it.
	var attic := _largest(Geometry2D.offset_polygon(ring, -2.0))
	if attic.size() >= 3:
		var ay := G77_TOP + 0.7
		_g77_windows(attic, g, ay + 0.8, ay + 2.2, PackedVector2Array())
		_prism(attic, g + ay, g + ay + G77_ATTIC, G77_STONE.darkened(0.05), G77_ROOF, M_STONE, M_STONE)
		_parapet(ring, g + ay, 0.9, G77_STONE)
		var c := _centre(attic)
		_no_roof = true
		for d: Vector2 in [Vector2(-6.0, 3.0), Vector2(5.0, -4.0)]:
			_prism(_square(c + d, 1.8), g + ay + G77_ATTIC, g + ay + G77_ATTIC + 1.6, G77_ROOF.darkened(0.2), G77_ROOF, M_STONE, M_STONE)
		_no_roof = false
	_collide(raw)
	pocket_rings.append(raw)


## Stone-framed windows on every face not shared with the tower: a pale frame 0.04 m proud, the
## pane (curtain-wall glass, lit at night) 0.08 m proud, one per bay.
func _g77_windows(ring: PackedVector2Array, g: float, y0: float, y1: float, shared: PackedVector2Array) -> void:
	var keep := _mode
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var l := a.distance_to(b)
		var n := floori((l - 1.0) / G77_BAY)
		if n < 1:
			continue
		var e := (b - a) / l
		var o := _out(ring, a, b)
		var pad := (l - n * G77_BAY) * 0.5 + G77_BAY * 0.5
		for k in n:
			var p := a + e * (pad + k * G77_BAY)
			if shared.size() >= 3 and Geometry2D.is_point_in_polygon(p, shared):
				continue
			_mode = M_STONE
			_wall(p - e * 0.95 + o * 0.04, p + e * 0.95 + o * 0.04, g + y0 - 0.25, g + y1 + 0.25, o, G77_STONE)
			_mode = M_GLASS
			_wall(p - e * 0.7 + o * 0.08, p + e * 0.7 + o * 0.08, g + y0, g + y1, o, G77_PANE)
	_mode = keep


## The ground floor: square stone piers 0.9 m wide, 0.4 m proud, one per bay; between them dark
## glazing over a brown spandrel.
func _g77_ground(ring: PackedVector2Array, g: float, shared: PackedVector2Array) -> void:
	var keep := _mode
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var l := a.distance_to(b)
		var n := floori(l / G77_BAY)
		if n < 1:
			continue
		var e := (b - a) / l
		var o := _out(ring, a, b)
		var pad := (l - n * G77_BAY) * 0.5
		for k in n + 1:
			var p := a + e * (pad + k * G77_BAY)
			if shared.size() >= 3 and Geometry2D.is_point_in_polygon(p, shared):
				continue
			var pier := PackedVector2Array([p - e * 0.45, p + e * 0.45, p + e * 0.45 + o * 0.4, p - e * 0.45 + o * 0.4])
			_prism(pier, g - 0.4, g + G77_GROUND, G77_STONE, G77_STONE, M_STONE, M_STONE)
			if k < n:
				var m := p + e * G77_BAY * 0.5 + o * 0.06
				_mode = M_STONE
				_wall(m - e * 1.15, m + e * 1.15, g + 0.6, g + 1.5, o, G77_SPANDREL)
				_mode = M_GLASS
				_wall(m - e * 1.15, m + e * 1.15, g + 1.5, g + G77_GROUND - 0.4, o, G77_PANE)
	_mode = keep


## The long balcony over the ground floor on the street face (F's photo from Towarowa): a stone
## slab 1.1 m deep along the longest face, a black rail on its edge.
func _g77_balcony(ring: PackedVector2Array, g: float, shared: PackedVector2Array) -> void:
	var best := -1
	var longest := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var mid := (a + b) * 0.5
		if shared.size() >= 3 and Geometry2D.is_point_in_polygon(mid, shared):
			continue
		if a.distance_to(b) > longest:
			longest = a.distance_to(b)
			best = i
	if best < 0:
		return
	var a := ring[best]
	var b := ring[(best + 1) % ring.size()]
	var e := (b - a) / longest
	var o := _out(ring, a, b)
	var p0 := a + e * 0.6
	var p1 := b - e * 0.6
	var y := g + G77_GROUND + 0.6
	_prism(PackedVector2Array([p0, p1, p1 + o * 1.1, p0 + o * 1.1]), y - 0.25, y, G77_STONE, G77_STONE, M_STONE, M_STONE)
	var r0 := p0 + o * 1.05
	var r1 := p1 + o * 1.05
	_beam(Vector3(r0.x, y + 1.0, r0.y), Vector3(r1.x, y + 1.0, r1.y), 0.08, G77_RAIL, false)
	var steps := floori(longest / 1.6)
	for k in steps + 1:
		var p := p0.lerp(p1, float(k) / float(steps)) + o * 1.05
		_beam(Vector3(p.x, y, p.y), Vector3(p.x, y + 1.0, p.y), 0.05, G77_RAIL, false)


# --- Plac Piłsudskiego, part 2 (2026-10-31) ---------------------------------------------------

## Hotel Metropol, Marszałkowska 99a (F's four photos, 2026-11-07: "rebuild this metropol"). Before: the
## map's plain extrusion with the parody name METROPOLKA floating on an edge's middle. Now: the mapped
## parts rebuilt whole. The slab's long faces take the S_SLAB loggia skin in cream (a balustrade and a dark
## recess on every floor, as in the photos), the ends and the courtyard wings stay plain plaster; the ground
## floor on the street side is dark glazing under a cream canopy with a lit strip; the roof structures stay
## the map's; and the name stands on the roof over the east face as a white light box with green letters
## (the parody METROPOLKA), facing Marszałkowska. A site with no card, so it is not on the picking grid.
const MP_WALL := Color("#d9cfb9")
const MP_END := Color("#c9bfa9")
const MP_ROOF := Color("#7b7a76")
const MP_PLANT := Color("#a9a8a2")
const MP_GLASS := Color("#2f3a42")
const MP_CREAM := Color("#e6dfcf")
## The light box: M_LAMP glows its colour x2.4 at night, so a light grey reads as a lit white panel
## without blooming over the green letters (#f2f2ee blew out and the letters went pale).
const MP_BOX := Color("#a8aca6")
const MP_GREEN := Color(0.18, 1.0, 0.36)
## How far the light box's bottom stands over the main roof (clear of the 2 m roof structures).
const MP_SIGN_LIFT := 2.4


func _build_metropol_sign(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["outline"]
	var g := _ground_under(outline)
	_g = g
	var hull: PackedVector2Array = site["hull"]
	var parts := _parts_in(hull, func(_b: Dictionary) -> bool: return true)
	var skin := M_SKIN + float(S_SLAB) / 16.0
	var main_top := 0.0
	var main: PackedVector2Array
	var main_area := 0.0
	for bld in parts:
		var ring := _simplify(_pts(bld["p"]), 0.4)
		if ring.size() < 3:
			continue
		var h := float(bld["h"])
		var mh := float(bld["mh"])
		if mh >= 20.0:
			# A roof structure (lift and plant rooms): plain, from the main roof up.
			_prism(ring, g + mh, g + h, MP_PLANT, MP_ROOF, M_STONE, M_STONE)
			continue
		if h < 12.0:
			if mh < 0.5 and str(bld.get("c", "")).to_upper() == "#5D6768":
				# The ground floor the slab stands on (mapped 3.5 m, dark): glazing.
				_prism(ring, g - 0.4, g + h, MP_GLASS, MP_ROOF, M_GLASS, M_STONE)
			else:
				_prism(ring, g - 0.4, g + h, MP_END, MP_ROOF, M_STONE, M_STONE)
			continue
		var y0 := g + mh if mh > 0.5 else g - 0.4
		var area := absf(_area(ring))
		if area > main_area:
			main_area = area
			main = ring
			main_top = h
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var long_face := a.distance_to(b) >= 7.0
			_mode = skin if long_face else M_STONE
			_wall(a, b, y0, g + h, _out(ring, a, b), MP_WALL if long_face else MP_END)
		_mode = M_STONE
		_cap(ring, g + h, MP_ROOF)
	_mode = M_STONE
	if main.size() < 3:
		return
	var top := g + main_top
	# The street side: dark glazing and a canopy with a lit strip along the main block's outermost
	# long faces (the ones on the street line, not the courtyard's), and the name over the middle one.
	# The street line: the mapped outline's longest edge (Marszałkowska's side).
	var ref_i := 0
	var ref_len := 0.0
	for i in outline.size():
		var l := outline[i].distance_to(outline[(i + 1) % outline.size()])
		if l > ref_len:
			ref_len = l
			ref_i = i
	var ref_out := _out(outline, outline[ref_i], outline[(ref_i + 1) % outline.size()])
	var max_proj := -INF
	for i in main.size():
		var a := main[i]
		var b := main[(i + 1) % main.size()]
		if _out(main, a, b).dot(ref_out) > 0.9 and a.distance_to(b) >= 8.0:
			max_proj = maxf(max_proj, ((a + b) * 0.5).dot(ref_out))
	var faces: Array[int] = []
	for i in main.size():
		var a := main[i]
		var b := main[(i + 1) % main.size()]
		var o := _out(main, a, b)
		var el := a.distance_to(b)
		if el < 8.0 or o.dot(ref_out) < 0.9 or ((a + b) * 0.5).dot(ref_out) < max_proj - 3.0:
			continue
		faces.append(i)
		_mode = M_GLASS
		_wall(a + o * 0.12, b + o * 0.12, g, g + 4.5, o, MP_GLASS)
		_mode = M_STONE
		var d := (b - a) / el
		var slab := PackedVector2Array([a, b, b + o * 1.8, a + o * 1.8])
		if Geometry2D.is_polygon_clockwise(slab) != Geometry2D.is_polygon_clockwise(main):
			slab.reverse()
		_prism(slab, g + 4.5, g + 4.85, MP_CREAM, MP_CREAM, M_STONE, M_STONE)
		var strip := PackedVector2Array([a + o * 0.2, b + o * 0.2, b + o * 0.3, a + o * 0.3])
		if Geometry2D.is_polygon_clockwise(strip) != Geometry2D.is_polygon_clockwise(main):
			strip.reverse()
		_prism(strip, g + 4.3, g + 4.5, Color("#fff1d0"), Color("#fff1d0"), M_LAMP, M_LAMP)
	# The name: a white light box on the roof edge over the middle street face, green letters.
	if not faces.is_empty():
		var mi := faces[faces.size() / 2]
		var e0 := main[mi]
		var e1 := main[(mi + 1) % main.size()]
		var out := _out(main, e0, e1)
		_b = out
		_a = Vector2(-out.y, out.x)
		_o = (e0 + e1) * 0.5
		var width := minf(e0.distance_to(e1) + 4.0, 20.0)
		var k := (width - 1.5) / Neon.length_of("METROPOLKA")
		var th := Neon.ROW_H * Neon.PIXEL * k
		var board_h := th * 1.5
		# On two posts over the roof structures (up to 2 m above the main roof) and flush with the face.
		# The box is a light box (M_LAMP): white by day, lit from inside at night, so the green
		# letters stand on a white panel as in F's photos and never float on the dark (2026-11-19:
		# in M_STONE it went as dark as the roof at night and only the letters showed).
		var base := top + MP_SIGN_LIFT
		_lbox(0.0, 0.2, width * 0.5, 0.25, base, base + board_h, MP_BOX, M_LAMP, Color("#e6e6e0"))
		for pu: float in [-width * 0.35, width * 0.35]:
			_lbox(pu, 0.0, 0.2, 0.2, top, base, MP_PLANT, M_STONE, MP_PLANT)
		# A landmark sign's point is the middle of the letters' BOTTOM edge (map_builder
		# _build_landmark_signs adds half their height and 0.4 m out): the letters' row (th tall)
		# sits in the box's middle, 0.03 m in front of its face (0.45 m out).
		var c := _w(0.0, 0.08)
		signs.append(["METROPOLKA", Vector3(c.x, base + (board_h - th) * 0.5, c.y), Vector3(out.x, 0.0, out.y), k, MP_GREEN])
	_collide(_simplify(outline, 0.3))
	_mode = M_STONE


## LORETKA's summer terrace (F, 2026-11-01; the real rooftop bar's: a deck, greenery, low
## seats, cocktails, pink neon). Colours: the deck's wood, the planters and their shrubs, the
## poufs, the tables, the parasols, the bar's counter and its pink strip, the lift's housing,
## the string lights' poles and bulbs.
const LOR_DECK := Color("#8a6a4c")
const LOR_PLANTER := Color("#3d3b38")
const LOR_GREEN := Color("#4f7a3a")
const LOR_POUF := Color("#e9dccb")
const LOR_TABLE := Color("#f2efe8")
const LOR_PARASOL := Color("#ff9fd6")
const LOR_COUNTER := Color("#2b2a2c")
const LOR_STRIP := Color("#ff6fc0")
const LOR_HOUSING := Color("#e6e1d6")
const LOR_POLE := Color("#202022")
const LOR_BULB := Color("#ffd08a")


## LORETKA in bubblegum pink on HOTEL PIURE's roof (the rooftop bar's neon), on its long fronts,
## and (F, 2026-11-01) its summer terrace on the roof: a wooden deck, planters of shrubs on its
## three open edges, eight low tables with a pouf each side, four pink parasols, the bar's
## counter with a pink strip, the lift's housing behind it, and string lights on six poles. Out
## of the roof grid (the crowd stands on the hotel's roof height, not the poufs).
func _build_loretka(_site: Dictionary) -> void:
	var outline := _landmark(LOR_NAME)
	var g := _ground_under(outline)
	var top := 0.0
	for bld in _parts_in(outline, func(_b: Dictionary) -> bool: return true):
		top = maxf(top, float(bld["h"]))
	if top < 15.0:
		return
	_crown_signs(outline, g + top + 2.2, "LORETKA", Color(1.0, 0.45, 0.78), 0.0, 0.45)
	var plan := loretka_plan(data)
	if plan.is_empty():
		return
	_o = plan["o"]
	_a = plan["a"]
	_b = plan["b"]
	var y := g + float(plan["h"])
	var u0: float = plan["u0"]
	var u1: float = plan["u1"]
	var v0: float = plan["v0"]
	var v1: float = plan["v1"]
	var none := Color(0, 0, 0, 0)
	var keep_roof := _no_roof
	_no_roof = true
	var d := y + 0.12  # the deck's top
	_lbox((u0 + u1) * 0.5, (v0 + v1) * 0.5, (u1 - u0) * 0.5, (v1 - v0) * 0.5, y, d, LOR_DECK.darkened(0.2), M_STONE, LOR_DECK)
	# Planters on the deck's open edges (the front, the back, the west end), shrubs on top.
	var runs := [[u0 + 0.45, v0 + 0.4, u1 - 2.2, v0 + 0.4], [u0 + 0.45, v1 - 0.4, u1 - 2.2, v1 - 0.4],
			[u0 + 0.4, v0 + 1.4, u0 + 0.4, v1 - 1.4]]
	for r: Array in runs:
		var along_u := absf(float(r[2]) - float(r[0])) > 0.1
		var length := absf(float(r[2]) - float(r[0])) if along_u else absf(float(r[3]) - float(r[1]))
		var pieces := maxi(1, roundi(length / 6.0))
		var step := length / pieces
		for k in pieces:
			var cu := float(r[0]) + (step * (k + 0.5) if along_u else 0.0)
			var cv := float(r[1]) + (0.0 if along_u else step * (k + 0.5))
			var hu := step * 0.5 - 0.3 if along_u else 0.35
			var hv := 0.35 if along_u else step * 0.5 - 0.3
			_lbox(cu, cv, hu, hv, d, d + 0.55, LOR_PLANTER, M_STONE, LOR_PLANTER.darkened(0.2))
			_lbox(cu, cv, hu - 0.08, hv - 0.08, d + 0.55, d + 1.05, LOR_GREEN, M_STONE, LOR_GREEN.lightened(0.08))
	# The tables (a pedestal and a top) and their poufs.
	for t: Vector2 in plan["tables"]:
		_lbox(t.x, t.y, 0.1, 0.1, d, d + 0.42, LOR_POLE, M_STONE, none)
		_lbox(t.x, t.y, 0.38, 0.38, d + 0.42, d + 0.48, LOR_TABLE, M_STONE, LOR_TABLE)
		for side: float in [-1.0, 1.0]:
			_lbox(t.x + side * 0.8, t.y, 0.24, 0.24, d, d + 0.36, LOR_POUF.darkened(0.08), M_STONE, LOR_POUF)
	# Four parasols over the middle of each pair of tables: a pole and a low pink cone.
	var tabs: Array = plan["tables"]
	for k in range(0, tabs.size(), 2):
		var m: Vector2 = (tabs[k] + tabs[k + 1]) * 0.5
		var w := _w(m.x, m.y)
		_beam(Vector3(w.x, d, w.y), Vector3(w.x, d + 2.55, w.y), 0.07, LOR_POLE)
		_mode = M_STONE
		_frustum(_circle(w, 1.7, 8), d + 2.2, _circle(w, 0.12, 8), d + 2.6, LOR_PARASOL.darkened(0.1), LOR_PARASOL)
	# The bar: a counter across the deck's east end with a pink strip on its front, the lift's
	# housing behind it (white render, a dark door).
	var bu := u1 - 1.6
	_lbox(bu, (v0 + v1) * 0.5, 0.4, (v1 - v0) * 0.5 - 2.0, d, d + 1.05, LOR_COUNTER, M_STONE, LOR_COUNTER.lightened(0.15))
	_mode = M_LAMP
	_lbox(bu - 0.44, (v0 + v1) * 0.5, 0.04, (v1 - v0) * 0.5 - 2.3, d + 0.75, d + 0.9, LOR_STRIP, M_LAMP, LOR_STRIP)
	_mode = M_STONE
	_lbox(u1 + 2.0, (v0 + v1) * 0.5, 2.0, 2.4, y, y + 3.1, LOR_HOUSING, M_STONE, LOR_HOUSING.darkened(0.1))
	_lbox(u1 - 0.02, (v0 + v1) * 0.5, 0.04, 0.6, d, d + 2.2, LOR_COUNTER, M_STONE, none)
	# String lights: three poles each side, a wire zig-zagging across between them, warm bulbs.
	var ps: Array = []
	for k in 3:
		var u := lerpf(u0 + 1.2, u1 - 2.6, float(k) / 2.0)
		ps.append([_w(u, v0 + 1.0), _w(u, v1 - 1.0)])
	for pr: Array in ps:
		for q: Vector2 in pr:
			_beam(Vector3(q.x, d, q.y), Vector3(q.x, d + 3.0, q.y), 0.06, LOR_POLE)
	var wires: Array = []
	for k in 2:
		wires.append([ps[k][0], ps[k + 1][1]])
		wires.append([ps[k][1], ps[k + 1][0]])
	for wr: Array in wires:
		var p0: Vector2 = wr[0]
		var p1: Vector2 = wr[1]
		var a3 := Vector3(p0.x, d + 2.95, p0.y)
		var b3 := Vector3(p1.x, d + 2.95, p1.y)
		_beam(a3, b3, 0.025, LOR_POLE, false)
		for j in range(1, 6):
			var q := a3.lerp(b3, j / 6.0) + Vector3(0, -0.12, 0)
			_mode = M_LAMP
			_prism(PackedVector2Array([Vector2(q.x - 0.06, q.z - 0.06), Vector2(q.x + 0.06, q.z - 0.06),
					Vector2(q.x + 0.06, q.z + 0.06), Vector2(q.x - 0.06, q.z + 0.06)]), q.y - 0.06, q.y + 0.1,
					LOR_BULB, LOR_BULB, M_LAMP, M_LAMP)
	_mode = M_STONE
	_no_roof = keep_roof
const L26_DECK := Color("#6f5b4b")
const L26_DECK_TOP := Color("#7d6754")
const L26_GLASS := Color("#cfe2e6")
const L26_STEEL := Color("#c9ccd0")
const L26_GLOW := Color("#ff7a2e")    ## the railing's foot strip and the lanterns: orange at night
const L26_LANTERN := Color("#ff9446")
const L26_RED := Color("#ff4a32")     ## the drum's light band (red at night, copper by day)
const L26_WHITE := Color("#c4c8cb")   ## the fascia: a step under white, so it does not blaze at night
const L26_DRUM_GLASS := Color("#34485f")
const L26_CANVAS := Color("#f3f1ea")
const L26_WOOD := Color("#b08a5e")
const L26_BIRCH := Color("#e9e5dc")
const L26_LEAVES := Color("#8db35a")
const L26_COPPER := Color(1.0, 0.62, 0.32)


func _build_level26_club(_site: Dictionary) -> void:
	var plan := level26_plan(data)
	if plan.is_empty():
		return
	var g := _ground_under(plan["outline"])
	var gd := _ground_under(plan["drum"])
	var c: Vector2 = plan["centre"]
	var r: float = plan["r"]
	var deck: PackedVector2Array = plan["deck"]
	var y0 := g + float(plan["roof_h"])
	var y := g + float(plan["deck_h"])
	var top := gd + float(plan["drum_h"])
	var lay: Dictionary = plan["layout"]
	var keep_roof := _no_roof
	var keep := _mode
	_no_roof = true
	_mode = M_STONE
	# The deck: timber tiles on the mapped roof.
	_prism(deck, y0, y, L26_DECK, L26_DECK_TOP, M_STONE, M_STONE)
	# The drum: dark glass, the light band, the white fascia; the mast on its roof.
	var n := 36
	var ring := _circle(c, r + 0.12, n)
	var fas := _circle(c, r + 0.3, n)
	for k in n:
		var a := ring[k]
		var b := ring[(k + 1) % n]
		var out := ((a + b) * 0.5 - c).normalized()
		_mode = M_GLASS
		_wall(a, b, y, top - 1.3, out, L26_DRUM_GLASS, float(k) * a.distance_to(b))
		_mode = M_LAMP
		_wall(a, b, top - 1.3, top - 0.8, out, L26_RED)
	_prism(fas, top - 0.8, top + 1.0, L26_WHITE, Color(0, 0, 0, 0), M_STONE, M_STONE)
	var fas_in := _circle(c, r - 0.15, n)
	for k in n:
		var a := fas_in[k]
		var b := fas_in[(k + 1) % n]
		_wall(b, a, top - 0.1, top + 1.0, (c - (a + b) * 0.5).normalized(), Color("#3d4247"))
	_cap_holes(fas, [fas_in], top + 1.0, Color("#3d4247"))  # a dark coping: a pale top blazed at night
	_mode = M_STONE
	var mast := c + (c - (lay["dj"] as Vector2)).normalized() * (r * 0.35)
	for s in 8:
		var col := Color("#d8382c") if s % 2 == 0 else Color("#f2f2ef")
		_beam(Vector3(mast.x, top + 1.3 * s, mast.y), Vector3(mast.x, top + 1.3 * (s + 1), mast.y), 0.32 - 0.02 * s, col)
	_prism(_square(mast, 0.12), top + 10.4, top + 10.65, Color("#ff3020"), Color("#ff3020"), M_LAMP, M_LAMP)
	# The glass railing on the outer edges: posts every 2 m, glass both sides, a steel top rail,
	# the orange strip at its foot.
	for e: Array in plan["rail"]:
		var a: Vector2 = e[0]
		var b: Vector2 = e[1]
		var o: Vector2 = e[2]
		var el := a.distance_to(b)
		if el < 0.05:
			continue
		var pa := a - o * 0.15
		var pb := b - o * 0.15
		_wall(pa, pb, y, y + 1.25, o, L26_GLASS)
		_wall(pb, pa, y, y + 1.25, -o, L26_GLASS.darkened(0.12))
		_mode = M_LAMP
		_wall(pa - o * 0.03, pb - o * 0.03, y, y + 0.14, -o, L26_GLOW)
		_wall(pa + o * 0.03, pb + o * 0.03, y, y + 0.14, o, L26_GLOW)
		_mode = M_STONE
		_beam(Vector3(pa.x, y + 1.28, pa.y), Vector3(pb.x, y + 1.28, pb.y), 0.07, L26_STEEL)
		var steps := maxi(int(el / 2.0), 1)
		for s in steps + 1:
			if s == steps and el < 0.6:
				break
			var p := pa.lerp(pb, float(s) / float(steps))
			_prism(_square(p, 0.045), y, y + 1.28, L26_STEEL, Color(0, 0, 0, 0), M_STONE)
	# The bar along the drum: a dark counter in an arc with a lit front, the lit shelves behind.
	var bar_t: float = lay["bar_t"]
	for j in 6:
		var t0 := bar_t + (float(j) - 3.0) * 0.075
		var t1 := t0 + 0.075
		var a := c + Vector2.from_angle(t0) * (r + 1.9)
		var b := c + Vector2.from_angle(t1) * (r + 1.9)
		var i0 := c + Vector2.from_angle(t0) * (r + 1.3)
		var i1 := c + Vector2.from_angle(t1) * (r + 1.3)
		_prism(PackedVector2Array([i0, a, b, i1]), y, y + 1.1, Color("#3a2b22"), Color("#e8e2d6"), M_STONE, M_STONE)
		var o := ((a + b) * 0.5 - c).normalized()
		_mode = M_LAMP
		_wall(a + o * 0.02, b + o * 0.02, y + 0.15, y + 0.3, o, L26_GLOW)
		var s0 := c + Vector2.from_angle(t0) * (r + 0.2)
		var s1 := c + Vector2.from_angle(t1) * (r + 0.2)
		_wall(s0, s1, y + 1.0, y + 2.3, o, Color("#ffb35c"))
		_mode = M_STONE
	# The DJ's stage in the round end: a low platform, the desk with its lit front, speakers on
	# stands, the aluminium truss over it with coloured heads.
	_o = lay["dj"]
	_a = lay["dj_face"]
	_b = Vector2(-_a.y, _a.x)
	_lbox(-0.3, 0.0, 1.5, 2.6, y, y + 0.3, Color("#232326"), M_STONE, Color("#2c2c30"))
	_lbox(0.4, 0.0, 0.35, 1.0, y + 0.3, y + 1.3, Color("#18181b"), M_STONE, Color("#2a2a2e"))
	_lbox(0.76, 0.0, 0.02, 0.9, y + 0.45, y + 1.15, L26_GLOW, M_LAMP)
	for v: float in [-2.3, 2.3]:
		_lbox(-1.4, v, 0.17, 0.17, y + 0.3, y + 4.2, L26_STEEL, M_STONE)
		_lbox(0.6, v, 0.17, 0.17, y + 0.3, y + 4.2, L26_STEEL, M_STONE)
		_lbox(-0.4, v, 1.17, 0.17, y + 4.2, y + 4.5, L26_STEEL, M_STONE)
		_lbox(0.9, v * 1.15, 0.3, 0.3, y + 0.3, y + 1.9, Color("#161618"), M_STONE)
	_lbox(-1.4, 0.0, 0.17, 2.47, y + 4.2, y + 4.5, L26_STEEL, M_STONE)
	_lbox(0.6, 0.0, 0.17, 2.47, y + 4.2, y + 4.5, L26_STEEL, M_STONE)
	var heads := [Color("#ff3fb4"), Color("#4fd8ff"), Color("#ffb04a"), Color("#a35cff"), Color("#ff3fb4")]
	for h in heads.size():
		_lbox(0.6, -1.8 + 0.9 * float(h), 0.14, 0.14, y + 3.85, y + 4.2, heads[h], M_LAMP)
	# The lounge: white deck chairs on wooden frames round white cube tables with a candle.
	for gr: Array in lay["groups"]:
		var p: Vector2 = gr[0]
		_prism(_square(p, 0.28), y, y + 0.48, L26_CANVAS, L26_CANVAS, M_STONE, M_STONE)
		_prism(_square(p, 0.06), y + 0.48, y + 0.6, Color("#ffd27a"), Color("#ffd27a"), M_LAMP, M_LAMP)
	for st: Array in lay["seats"]:
		_l26_deckchair(st[0], st[1], y)
	# Birches in white planters along the railing.
	var bk := 0
	for bp: Vector2 in lay["birches"]:
		_prism(_square(bp, 0.45), y, y + 0.8, Color("#f2f1ec"), Color("#4a3a2c"), M_STONE, M_STONE)
		var h := 3.3 + 0.35 * float(bk % 3)
		_beam(Vector3(bp.x, y + 0.75, bp.y), Vector3(bp.x + 0.1, y + h, bp.y + 0.05), 0.12, L26_BIRCH)
		_frustum(_circle(bp, 0.95, 7), y + 1.5, _circle(bp, 0.45, 7), y + h + 0.3, L26_LEAVES.darkened(0.05 * float(bk % 3)),
				L26_LEAVES.lightened(0.08))
		bk += 1
	# The festoon strings from the drum's fascia to posts at the railing, the lanterns under them.
	var lk := 0
	for pp: Vector2 in lay["posts"]:
		_prism(_square(pp, 0.05), y, y + 3.0, Color("#3a3b3e"), Color(0, 0, 0, 0), M_STONE)
		var d := (pp - c).normalized()
		var from := c + d * (r + 0.32)
		var p0 := Vector3(from.x, top - 0.5, from.y)
		var p1 := Vector3(pp.x, y + 3.0, pp.y)
		_pow_festoon(p0, p1, 0.5, 6)
		for t: float in [0.38, 0.68]:
			var at := p0.lerp(p1, t) - Vector3.UP * 0.5 * 4.0 * t * (1.0 - t)
			var drop := 0.5 + 0.35 * float(lk % 3)
			_beam(at, at - Vector3.UP * drop, 0.02, POW_DARK, false)
			var lc := Vector2(at.x, at.z)
			var ly := at.y - drop
			var rad := 0.28 + 0.06 * float(lk % 2)
			_prism(_circle(lc, rad, 6), ly - rad * 1.6, ly, L26_LANTERN, L26_LANTERN, M_LAMP, M_LAMP)
			_prism(_circle(lc, rad * 0.6, 6), ly - rad * 1.6 - 0.12, ly - rad * 1.6, L26_LANTERN, L26_LANTERN, M_LAMP, M_LAMP)
			lk += 1
	# The name in copper on the fascia, facing the deck's round end and the other way.
	var dj_dir := -(lay["dj_face"] as Vector2)
	for d: Vector2 in [dj_dir, -dj_dir]:
		var kk := 7.0 / Neon.length_of("LEVEL 26")
		var sy := top + 0.1 - Neon.ROW_H * Neon.PIXEL * kk * 0.5
		var at := c + d * (r + 0.36)
		signs.append(["LEVEL 26", Vector3(at.x, sy, at.y), Vector3(d.x, 0.0, d.y), kk, L26_COPPER])
	_mode = keep
	_no_roof = keep_roof


## A deck chair: a white canvas sling between two wooden side rails, the foot on the deck and the
## back raised, its sitter facing `face`.
func _l26_deckchair(p: Vector2, face: Vector2, y: float) -> void:
	var s := Vector2(-face.y, face.x) * 0.27
	var foot := p + face * 0.5
	var mid := p
	var back := p - face * 0.45
	var v := func(q: Vector2, h: float) -> Vector3:
		return Vector3(q.x, y + h, q.y)
	_two_sided(v.call(foot - s, 0.32), v.call(foot + s, 0.32), v.call(mid + s, 0.2), v.call(mid - s, 0.2), L26_CANVAS)
	_two_sided(v.call(mid - s, 0.2), v.call(mid + s, 0.2), v.call(back + s, 0.82), v.call(back - s, 0.82), L26_CANVAS)
	for side: float in [-1.0, 1.0]:
		var q := s * side * 1.12
		_beam(v.call(foot + face * 0.12 + q, 0.0), v.call(back - face * 0.08 + q, 0.88), 0.05, L26_WOOD)
		_beam(v.call(back - face * 0.35 + q, 0.0), v.call(mid + q, 0.36), 0.05, L26_WOOD)


## Plac Zbawiciela's arcade fronts, clockwise around each block with the masonry to the left.
## Counts follow the surveyed runs, so a curve keeps its pitch across the mapped chords.
const ZBP_ARCADES := [
	[
		[2, true, [Vector2(-459.9, 1545.9), Vector2(-460.8, 1553.5)]],
		[5, true, [Vector2(-460.8, 1553.5), Vector2(-479.1, 1552.2)]],
	],
	[
		[5, true, [Vector2(-479.9, 1570.3), Vector2(-461.0, 1570.9)]],
		[10, false, [Vector2(-461.0, 1570.9), Vector2(-460.9, 1576.2), Vector2(-457.3, 1587.6),
			Vector2(-451.1, 1596.1), Vector2(-444.3, 1601.8), Vector2(-439.1, 1604.2)]],
		[1, true, [Vector2(-439.1, 1604.2), Vector2(-441.2, 1608.7)]],
	],
	[
		[4, true, [Vector2(-352.0, 1556.8), Vector2(-367.0, 1556.5)]],
		[6, false, [Vector2(-367.0, 1556.5), ZBP_PLAN_C_FACE[0], ZBP_PLAN_C_FACE[1],
			Vector2(-373.1, 1536.0)]],
	],
	[
		# No street-end bay on Marszałkowska: its kerb lane runs within a car's width of the
		# surveyed corner (-392.5, 1604.4), so the arcade starts at the sweep (check_drive, 2026-12-08).
		[9, false, [Vector2(-391.1, 1600.1), Vector2(-385.3, 1597.5), Vector2(-380.7, 1593.2),
			Vector2(-376.3, 1587.3), Vector2(-373.8, 1581.0), Vector2(-372.0, 1571.4)]],
		[4, true, [Vector2(-372.0, 1571.4), Vector2(-356.0, 1572.3)]],
	],
]
const ZBP_ROOF_PARTS := [Vector2(-465.5, 1552.6), Vector2(-447.6, 1604.8), Vector2(-372.3, 1535.5)]
const ZBP_DEPTHS := [4.1, 4.25, 4.0, 4.3]
const ZBP_WALL_DEPTHS := [9.3, 12.1, 11.5]
const ZBP_WALL_HEIGHTS := [23.2, 22.4, 20.5]
const ZBP_WALL_ROOFS := [Color("#777d70"), Color("#814f49"), PAL_ROOF_GREY]
## The corner house's floor height over the terrace, and its windows per street face (the arcade's
## bays: the Marszałkowska return, then the square front).
const ZBP_HOUSE_STEP := 2.95
const ZBP_HOUSE_BAYS := [2, 5]
## The corner house's yard line, vertex for vertex with its arcade's back line (NE to SW): clear
## of Domańskich's south corner (-466.5, 1535.2) and of the gateway gap west of it.
const ZBP_HOUSE_YARD := [Vector2(-464.2, 1538.2), Vector2(-468.5, 1536.0), Vector2(-479.0, 1536.0)]
const ZBP_SOFFIT := 6.1
const ZBP_TOP := 7.6
const ZBP_FRAME := Color("#484038")
const ZBP_GLASS := Color("#817769")
const ZBP_LANTERN := Color("#ffc887")

enum ZbpElevation { CASEMENTS, ARCHES, BALCON, TENEMENT, PAVILION, GUARDED, COURSED }
## Street-facing LoD2 wall runs and their eaves. Endpoints put the street on the
## positive side of the kit frame. Adjacent courtyard walls and roof shapes stay in the city mesh.
## Each row gives endpoints, eave over grade, bay count, upper rows, and elevation type.
const ZBP_STREET_FRONTS := [
	# Nowowiejska north, between the existing MDM wing and its arcade.
	[Vector2(-510.0, 1550.0), Vector2(-494.4, 1550.7), 21.7, 5, 4, ZbpElevation.GUARDED],
	[Vector2(-494.4, 1550.7), Vector2(-486.0, 1551.1), 21.7, 3, 4, ZbpElevation.GUARDED],
	[Vector2(-486.1, 1550.5), Vector2(-485.5, 1537.9), 21.7, 4, 4, ZbpElevation.CASEMENTS],
	# Domańskich, including the small splayed bay at the Marszałkowska crossing.
	[Vector2(-440.9, 1525.7), Vector2(-447.6, 1507.4), 17.5, 5, 4, ZbpElevation.TENEMENT],
	[Vector2(-446.5, 1529.7), Vector2(-441.4, 1526.3), 17.5, 2, 4, ZbpElevation.TENEMENT],
	[Vector2(-453.5, 1537.4), Vector2(-446.5, 1529.7), 17.5, 3, 4, ZbpElevation.TENEMENT],
	[Vector2(-456.9, 1542.1), Vector2(-453.5, 1537.4), 17.7, 2, 4, ZbpElevation.TENEMENT],
	[Vector2(-466.5, 1535.2), Vector2(-456.9, 1542.1), 18.7, 3, 4, ZbpElevation.CASEMENTS],
	# Balcon, front and the early Marszałkowska / Mokotowska elevations.
	[Vector2(-430.7, 1481.3), Vector2(-418.2, 1516.2), 22.5, 10, 4, ZbpElevation.BALCON],
	[Vector2(-418.2, 1516.2), Vector2(-403.9, 1516.8), 22.5, 4, 4, ZbpElevation.BALCON],
	[Vector2(-403.9, 1516.8), Vector2(-391.6, 1487.9), 22.1, 8, 4, ZbpElevation.BALCON],
	# Pre-war tenement north of Plan C. Horizontal courses continue around the splay.
	[Vector2(-377.5, 1501.4), Vector2(-385.2, 1519.4), 35.0, 5, 7, ZbpElevation.PAVILION],
	[Vector2(-385.2, 1519.4), Vector2(-386.5, 1522.8), 35.0, 1, 7, ZbpElevation.PAVILION],
	[Vector2(-386.5, 1522.8), Vector2(-382.1, 1526.2), 35.0, 1, 7, ZbpElevation.PAVILION],
	[Vector2(-382.1, 1526.2), Vector2(-375.6, 1532.1), 35.0, 2, 7, ZbpElevation.PAVILION],
	[Vector2(-375.6, 1532.1), Vector2(-372.4, 1536.3), 35.0, 1, 7, ZbpElevation.PAVILION],
	# Both Wyzwolenia connecting wings and the pilastered Marszałkowska south return.
	[Vector2(-347.9, 1551.0), Vector2(-324.1, 1552.0), 18.4, 7, 4, ZbpElevation.ARCHES],
	[Vector2(-325.6, 1582.0), Vector2(-348.9, 1581.1), 18.9, 7, 4, ZbpElevation.ARCHES],
	[Vector2(-380.3, 1619.8), Vector2(-375.8, 1618.2), 22.8, 1, 5, ZbpElevation.CASEMENTS],
	[Vector2(-375.8, 1618.2), Vector2(-363.9, 1651.2), 22.8, 9, 5, ZbpElevation.CASEMENTS],
	# Mokotowska 15 on the other side of the church.
	[Vector2(-452.9, 1622.6), Vector2(-451.1, 1618.5), 18.5, 1, 4, ZbpElevation.COURSED],
	[Vector2(-451.1, 1618.5), Vector2(-458.6, 1615.5), 18.5, 2, 4, ZbpElevation.COURSED],
	[Vector2(-463.0, 1648.0), Vector2(-452.4, 1622.8), 19.1, 8, 4, ZbpElevation.COURSED],
]


## The mapped parts replace the old solid roof records. The new southeast terrace is just
## outside the retained MDM east wall, and the missing backing blocks fit behind the other runs.
func _find_zbawiciela_plac() -> void:
	var zone: Array[PackedVector2Array] = []
	for bld: Dictionary in data["buildings"]:
		if str(bld.get("kind", "")) != "roof":
			continue
		var ring := _pts(bld["p"])
		if not ring.is_empty() and ring[0] in ZBP_ROOF_PARTS:
			zone.append(ring)
			zone.append(Geometry2D.convex_hull(ring))
	if zone.is_empty():
		return
	_add_site("zbawiciela_plac", zone)
	var extent: Array[PackedVector2Array] = zone.duplicate()
	for i in ZBP_ARCADES.size():
		var front := _zbp_front_points(ZBP_ARCADES[i])
		var depth: float = ZBP_WALL_DEPTHS[i] if i < ZBP_WALL_DEPTHS.size() else ZBP_DEPTHS[i]
		extent.append(_zbp_strip(front, _zbp_offset(front, depth)))
		if i == 0:
			extent.append(PackedVector2Array(ZBP_HOUSE_YARD))
	for plan: Array in ZBP_STREET_FRONTS:
		extent.append(PackedVector2Array([plan[0], plan[1]]))
	sites[-1]["box"] = _box_of(extent)
	sites[-1]["replaces_photo_fronts"] = ["b6873", "b409"]


## Join the street return and the sweep at their common corner.
func _zbp_front_points(runs: Array) -> PackedVector2Array:
	var front := PackedVector2Array()
	for run: Array in runs:
		var points := PackedVector2Array(run[2])
		front.append_array(points if front.is_empty() else points.slice(1))
	return front


## Offset an open frontage inward with mitred joints for continuous cornices and coping.
func _zbp_offset(path: PackedVector2Array, depth: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	var before := path[0].direction_to(path[1])
	for i in path.size():
		var after := path[i].direction_to(path[i + 1]) if i + 1 < path.size() else before
		var bisector := (before + after).orthogonal() * -1.0
		result.append(path[i] + bisector * (depth / (1.0 + before.dot(after))))
		before = after
	return result


## Close a terrace or wall footprint between two corresponding open paths.
func _zbp_strip(front: PackedVector2Array, back: PackedVector2Array) -> PackedVector2Array:
	var ring := front.duplicate()
	var inner := back.duplicate()
	inner.reverse()
	ring.append_array(inner)
	return ring


## The roof, outer supports, and recessed glazing share one street line.
func _build_zbawiciela_plac(_site: Dictionary) -> void:
	for i in ZBP_ARCADES.size():
		var runs: Array = ZBP_ARCADES[i]
		var front := _zbp_front_points(runs)
		var back := _zbp_offset(front, ZBP_DEPTHS[i])
		var terrace := _zbp_strip(front, back)
		_g = _ground_under(terrace)
		if i == 2:
			var fascia: Vector2 = (ZBP_PLAN_C_FACE[0] + ZBP_PLAN_C_FACE[1]) * 0.5
			_g = map.terrain_height(fascia.x, fascia.y)
		var top := _g + ZBP_TOP
		var ceiling := _g + ZBP_SOFFIT
		_prism(terrace, ceiling, top - 0.28, PAL_CREAM_STONE, PAL_WARM_GRANITE, M_STONE, M_STONE)
		kit_ledge_ring(terrace, ceiling + 0.15, 0.22, PAL_SANDSTONE, 0.09)
		kit_cornice_ring(terrace, top - 0.28, PAL_WHITE_STONE, 0.28, 0.31)
		_mode = M_STONE_LIT
		_soffit(terrace, ceiling - 0.03, Color("#c9ad7e"))
		_mode = M_STONE
		_zbp_terrace_rail(front, top)
		if i < ZBP_WALL_DEPTHS.size():
			_zbp_backing(i, front, back, top)
		else:
			var lining := _zbp_strip(back, _zbp_offset(front, ZBP_DEPTHS[i] + 0.10))
			_prism(lining, _g - 0.22, ceiling + 0.04, PAL_CREAM_STONE, Color.TRANSPARENT, M_STONE)
		var start := 0
		var column_line := _zbp_offset(front, 0.72)
		for j in runs.size():
			var run: Array = runs[j]
			var end := start + (run[2] as Array).size() - 1
			_zbp_bays(column_line.slice(start, end + 1), int(run[0]), bool(run[1]),
					j == 0, back.slice(start, end + 1), i == 2 and j == 1, i == 3 and j == 1)
			start = end
	for plan: Array in ZBP_STREET_FRONTS:
		_zbp_street_front(plan)


## Open stone railing, with continuous stone courses and a row of narrow balusters.
func _zbp_terrace_rail(front: PackedVector2Array, top: float) -> void:
	var posts := _zbp_offset(front, 0.16)
	var col := PAL_PALE_CONCRETE
	var sill := _zbp_strip(_zbp_offset(front, 0.0), _zbp_offset(front, 0.33))
	var coping := _zbp_strip(_zbp_offset(front, 0.02), _zbp_offset(front, 0.30))
	_prism(sill, top - 0.03, top + 0.18, col.darkened(0.12), col, M_STONE, M_STONE)
	_prism(coping, top + 0.73, top + 0.88, col, col, M_STONE, M_STONE)
	for i in posts.size() - 1:
		var a := posts[i]
		var b := posts[i + 1]
		var out := a.direction_to(b).orthogonal()
		var width := kit_front_out(a, b, out)
		var count := maxi(1, roundi(width / 0.56))
		for k in count:
			var u := width * (k + 0.5) / count
			if k % 7 == 3:
				_kbox(u - 0.17, u + 0.17, -0.12, 0.12, top + 0.17, top + 0.74, col)
			else:
				_kquad(u - 0.10, u + 0.10, top + 0.17, top + 0.74, 0.0, col)


## Redress the missing upper walls over the arcade with pitched bay groups and a belt course.
## The existing east backing already has its upper courses in the paired MDM site.
func _zbp_backing(index: int, front: PackedVector2Array, back: PackedVector2Array, top: float) -> void:
	var body := _zbp_body(index, front, back)
	var roof := _g + float(ZBP_WALL_HEIGHTS[index])
	var col := PAL_CREAM_STONE
	_prism(body, _g - 0.45, roof, col, ZBP_WALL_ROOFS[index], M_STONE, M_STONE)
	_collide(body)
	_prism(_ring_out(body, 0.18), roof - 0.48, roof - 0.09, PAL_WHITE_STONE, Color.TRANSPARENT, M_STONE)
	if index < 2:
		# the corner house's cornice band (frieze to slab) stays clear of the yard windows
		var band := top + ZBP_HOUSE_STEP * 4.0 + 0.25 if index == 0 else INF
		_zbp_yard_faces(body, back.size() - 1, roof, band - 0.45, band + 0.4)
	if index == 0:
		_zbp_corner_house(body, back, top, roof)
		return
	for i in back.size() - 1:
		var a := back[i]
		var b := back[i + 1]
		var w := kit_front_out(a, b, a.direction_to(b).orthogonal())
		_kquad(0.025, w - 0.025, top + 6.40, top + 6.68, 0.061, MDM_TRIM)
		kit_flat(5.7)
		kit_night("flats_warm", roof - _g)
		var plan_c := index == 2 and i >= 2
		var columns := maxi(1, roundi(w / (3.65 if plan_c else 3.05)))
		var floors := 3 if index == 2 else 4
		var cols := _spread(0.0, w, columns)
		var pair_w := minf(0.72, w / columns * 0.23)
		for f in floors:
			var y := top + float([0.94, 3.74, 7.15, 10.1][f])
			if f == 0 and plan_c:
				for u: float in cols:
					var glass_w := minf(w / columns * 0.8, 2.55)
					_zbp_glazing(u, y - 0.08, y + 2.12, glass_w, true, false)
					_kquad(u - glass_w * 0.33, u - 0.16, y + 0.12, y + 0.53, 0.18, ZBP_FRAME)
					_kquad(u + 0.23, u + glass_w * 0.30, y + 0.12, y + 0.36, 0.18, ZBP_FRAME)
			elif f == 0 or (index == 1 and f == 1):
				kit_casements(cols, [y], 2.04, pair_w, MDM_FRAME, MDM_GLASS, Bars.TEE, false)
			else:
				kit_panes(cols, [y], pair_w * (1.87 if f == 1 else 1.55),
						1.89 if f == 1 else 1.55, MDM_GLASS)
				kit_shade(0.11, w - 0.11, y - 0.07, 0.12, MDM_TRIM)
		if not plan_c and w >= 1.2:
			kit_face(0.15)
			kit_lesenes(0.16, w - 0.16, top + 0.36, roof - 0.60, 2, MDM_SAND, 0.23)


## A backing's plan: the arcade's back line and a line `ZBP_WALL_DEPTHS` behind it, except the
## northwest corner house, whose 3D Tiles top view (2026-12-11) shows a near-square block about
## 19 x 17 m reaching back to Kamienica Domańskich's courtyard: its yard line is `ZBP_HOUSE_YARD`.
func _zbp_body(index: int, front: PackedVector2Array, back: PackedVector2Array) -> PackedVector2Array:
	if index == 0:
		return _zbp_strip(back, PackedVector2Array(ZBP_HOUSE_YARD))
	return _zbp_strip(back, _zbp_offset(front, ZBP_WALL_DEPTHS[index]))


## The northwest corner house over the arcade (MDM, Nowowiejska / Marszałkowska): four floors
## and an attic over the terrace, one window over each arcade bay so the rows sit on the column
## rhythm (Street View 2026-07, 3D Tiles 2026-12-11). The two lower rows carry cornice hoods, the
## upper two plain surrounds; a main cornice under the attic and pilaster strips at the corners.
func _zbp_corner_house(body: PackedVector2Array, back: PackedVector2Array, top: float, roof: float) -> void:
	var cornice := top + ZBP_HOUSE_STEP * 4.0 + 0.25
	kit_cornice_ring(body, cornice, PAL_WHITE_STONE, 0.34, 0.42)
	for i in back.size() - 1:
		var a := back[i]
		var b := back[i + 1]
		var w := kit_front_out(a, b, a.direction_to(b).orthogonal())
		# one window per arcade bay; a back line with more edges than the table falls back to ~3 m bays
		var bays: int = ZBP_HOUSE_BAYS[i] if i < ZBP_HOUSE_BAYS.size() else maxi(1, roundi(w / 3.0))
		var cols: Array = []
		for k in bays:
			cols.append(w * (k + 0.5) / bays)
		kit_flat(w / bays * 2.0)
		kit_night("flats_warm", roof - _g)
		kit_face(0.0)
		var hw := 0.62 if w > 6.0 else 0.5
		if w > 6.0:
			kit_lesenes(0.0, w, top + 0.2, cornice - 0.4, 2, MDM_SAND.lightened(0.2), 0.45)
		for f in 4:
			var sill := top + 0.85 + ZBP_HOUSE_STEP * f
			var h := 2.05 if f == 0 else (1.8 if f == 1 else 1.62)
			var head := Head.HOOD if f < 2 else Head.NONE
			for u: float in cols:
				kit_tenement_window(u, sill, h, hw, MDM_FRAME, MDM_TRIM, head, MDM_GLASS, Bars.TEE)
		kit_ledge(0.0, w, top + 0.85 + ZBP_HOUSE_STEP * 2.0 - 0.42, 0.16, MDM_TRIM, 0.1)
		kit_casements(cols, [cornice + 0.95], 1.15, 0.5, MDM_FRAME, MDM_GLASS, Bars.MULLION, true, MDM_TRIM)


## The yard and end walls of the two western arcade backings (the northeast one stands in its
## block, out of sight): plain punched windows on every floor from the
## ground up, so the courtyard sides seen from the roundabout and the next streets are not blank.
## Edges 0 to `street_edges` - 1 of the ring are the street faces, dressed by the caller; no row
## crosses band_lo..band_hi (a cornice).
func _zbp_yard_faces(body: PackedVector2Array, street_edges: int, roof: float, band_lo: float, band_hi: float) -> void:
	var n := body.size()
	for i in range(street_edges, n):
		var a := body[i]
		var b := body[(i + 1) % n]
		if a.distance_to(b) < 2.6:
			continue
		var w := kit_front_out(a, b, _out(body, a, b))
		kit_face(0.0)
		kit_night("flats_warm", roof - _g)
		var count := maxi(1, floori(w / 3.6))
		var cols: Array = []
		for k in count:
			cols.append(w * (k + 0.5) / count)
		kit_flat(6.8)
		var rows: Array = []
		var sill := _g + 1.2
		while sill + 1.5 < roof - 1.0:
			if sill - 0.1 > band_hi or sill + 1.6 < band_lo:
				rows.append(sill)
			sill += ZBP_HOUSE_STEP
		kit_casements(cols, rows, 1.45, 0.55, MDM_FRAME, MDM_GLASS, Bars.MULLION, false)


## Replace the street skin while leaving the surveyed city volume underneath. The short
## masonry bands pick up the arcade datum, and each house keeps its own eave and storey count.
func _zbp_street_front(plan: Array) -> void:
	var a: Vector2 = plan[0]
	var b: Vector2 = plan[1]
	var w := kit_front(a, b)
	_g = _ground_under(PackedVector2Array([a, a.lerp(b, 0.5), b]))
	var roof := _g + float(plan[2])
	var bays: int = plan[3]
	var rows: int = plan[4]
	var style: int = plan[5]
	var tower := style == ZbpElevation.PAVILION
	var glazed := style == ZbpElevation.BALCON
	var classical := tower or style == ZbpElevation.TENEMENT
	var arched := style in [ZbpElevation.ARCHES, ZbpElevation.BALCON]
	var guarded := style == ZbpElevation.GUARDED
	var coursed := style == ZbpElevation.COURSED or glazed
	var trim := MDM_TRIM
	var shade := MDM_SAND if not classical and not glazed else PAL_WARM_GRANITE.lightened(0.16)
	var stone := PAL_CREAM_STONE if not classical else MDM_STONE
	var belt := _g + (6.48 if tower else 5.45)
	var crown := roof - (4.10 if glazed else (2.26 if tower else 0.55))
	var face := 0.17
	_kquad(0.015, w - 0.015, _g - 0.43, belt, face, shade)
	_kquad(0.015, w - 0.015, belt, crown, face, stone)
	if style == ZbpElevation.COURSED or (guarded and bays > 3):
		for level in [1.38, 2.76, 4.14]:
			_kquad(0.12, w - 0.12, _g + level, _g + level + 0.08, face + 0.03, shade.darkened(0.18))
	kit_face(face)
	_kquad(0.035, w - 0.035, belt - 0.3, belt + 0.03, face + 0.06, trim)
	kit_ledge(0.18, w - 0.18, crown - 0.20, 0.28, trim, 0.23)
	var span := (w - 0.48) / bays
	var cols := _spread(0.24, w - 0.24, bays)
	for col in bays:
		var u: float = cols[col]
		var half := minf(1.42, span * 0.36)
		var gateway := guarded and bays == 3 and col == 2
		if span >= 2.05 and (gateway or (arched and (glazed or col % 3 == 0))):
			kit_gateway(u, _g + 0.22, belt - _g - half - 0.64, half, trim)
		var top := belt - (1.47 if gateway or arched else 0.77)
		var foot := _g + (0.24 if col % 3 == 1 else 0.55)
		_kquad(u - half, u + half, foot, top, face + 0.095, ZBP_FRAME)
		_kquad(u - half + 0.11, u + half - 0.11, foot + 0.12, top - 0.10,
				face + 0.125, ZBP_GLASS, M_PAVILION + 0.75)
		_kquad(u - half + 0.11, u + half - 0.11, top - 0.76, top - 0.64,
				face + 0.155, ZBP_FRAME)
		if coursed or guarded:
			_kquad(u - 0.04, u + 0.04, foot + 0.13, top - 0.11, face + 0.187, ZBP_FRAME)

	kit_face(face)
	kit_night("flats_warm", roof - _g)
	kit_flat(span * 2.0)
	var step := (crown - belt - 0.20) / rows
	var half := minf(0.83, span * 0.285)
	var top_rows: Array[float] = []
	for j in rows:
		var sill := belt + 0.61 + step * j
		if (j == 0 and (classical or coursed)) or (glazed and j == 1) or guarded:
			kit_casements(cols, [sill], step * 0.72, half, MDM_FRAME, MDM_GLASS, Bars.MULLION, false)
		else:
			top_rows.append(sill)
		kit_shade(0.18, w - 0.18, sill - 0.12, 0.13, trim)
		if guarded:
			for u: float in cols:
				_kquad(u - half - 0.04, u + half + 0.04, sill + 0.08, sill + 0.15, face + 0.18, MDM_RAIL)
	kit_panes(cols, top_rows, half * 1.86, step * 0.58, MDM_GLASS, 0.056)
	if glazed:
		kit_face(face + 0.116)
		kit_lesenes(0.04, w - 0.04, belt + 0.27, crown - 0.27, bays + 1, MDM_TRIM, 0.42)
		_kquad(0.16, w - 0.16, belt + 0.35, belt + 0.50, face + 0.075, MDM_TRIM)
	if glazed or tower:
		var copper := Color("#637974") if glazed else Color("#838f7a")
		_kquad(0.05, w - 0.05, crown, roof - 0.05, face - 0.04, copper)
		kit_face(face - 0.04)
		var crown_cols := _spread(0.15, w - 0.15, bays * (2 if glazed else 1))
		var crown_rows: Array = [crown + 0.43, crown + 2.38] if glazed else [crown + 0.53]
		if glazed:
			kit_night("office_rows", roof - _g)
		kit_panes(crown_cols, crown_rows, span * (0.43 if glazed else 0.52),
				1.34 if glazed else 1.49, Color("#45635e"), 0.07)
		kit_shade(0.08, w - 0.08, roof - 0.10, 0.19, copper.darkened(0.18))
	if tower:
		var ledge := belt + step * 0.19
		if w > 5.0:
			kit_face(face + 0.116)
			kit_lesenes(0.10, w - 0.10, belt + 0.4, crown - 0.37, bays + 1, MDM_TRIM, 0.33)
		kit_face(face + 0.13)
		kit_balcony_run(0.27, w - 0.27, ledge, Rail.SCREEN, MDM_RAIL, trim, 0.69)
		for j in [2, 4]:
			var u: float = cols[bays >> 1]
			var extent := span * 0.42
			kit_balcony_run(u - extent, u + extent, ledge + j * step, Rail.SCREEN, MDM_RAIL, trim, 0.64)
	elif glazed:
		kit_face(face + 0.12)
		kit_balcony_run(0.25, w - 0.25, crown - 0.20, Rail.SCREEN, MDM_RAIL, trim, 0.60)


## Keep the surveyed pitch continuous through curved sections by sampling along each run.
func _zbp_bays(line: PackedVector2Array, count: int, arched: bool, first: bool,
		back: PackedVector2Array, bar: bool, existing_return: bool) -> void:
	var street := Curve2D.new()
	var wall := Curve2D.new()
	for k in line.size():
		street.add_point(line[k])
		wall.add_point(back[k])
	var span := street.get_baked_length()
	var depth_line := wall.get_baked_length()
	var ceiling := _g + ZBP_SOFFIT
	var margin := 0.28
	var pitch := (span - 2.0 * margin) / count
	for k in count + 1:
		# Adjacent runs meet on one corner support.
		if k == 0 and not first:
			continue
		var u := margin + pitch * k
		var p := street.sample_baked(u)
		var dir := street.sample_baked(u - 0.15).direction_to(street.sample_baked(u + 0.15))
		kit_front_out(p - dir, p + dir, dir.orthogonal())
		var y0 := minf(_g, map.terrain_height(p.x, p.y)) - 0.21
		kit_column(1.0, 0.0, y0, ceiling, PAL_WHITE_STONE, 0.51, Order.TUSCAN)
		_collide(_rect(1.0, 0.0, 0.62, 0.62))
		if k % 2 == 0:
			_kquad(0.73, 1.27, y0 + 0.31, y0 + 0.39, -0.60, Color("#795138"), M_LAMP)

	for k in count:
		var start := street.sample_baked(margin + pitch * k)
		var end := street.sample_baked(margin + pitch * (k + 1))
		var n := start.direction_to(end).orthogonal()
		var width := kit_front_out(start, end, n)
		if arched:
			_zbp_spandrel(width, ceiling)
		var u := width * 0.5
		_kquad(u - 0.045, u + 0.045, ceiling - 0.26, ceiling + 0.03, -0.72, ZBP_FRAME)
		_kquad(u - 0.19, u + 0.19, ceiling - 0.55, ceiling - 0.25, -0.72, ZBP_LANTERN, M_LAMP)

		# Follow the wall tangent behind the columns. The existing southeast street ends
		# keep their MDM shopfronts where the new run starts to turn away from the block.
		if existing_return:
			continue
		var at := depth_line * (k + 0.5) / count
		var on_wall := wall.sample_baked(at)
		var along := wall.sample_baked(at - 0.15).direction_to(wall.sample_baked(at + 0.15))
		kit_front_out(on_wall - 2.0 * along, on_wall + 2.0 * along, along.orthogonal())
		var is_door := bar and k == count - 2
		var shop_w := minf(depth_line / count - 0.36, 2.82)
		_zbp_glazing(2.0, _g + (0.18 if is_door else 0.52), _g + (3.85 if is_door else 4.38),
				shop_w, is_door or k % 4 != 1, is_door)


## A round arch between two free-standing supports, with a shallow masonry reveal.
func _zbp_spandrel(width: float, ceiling: float) -> void:
	var half := (width - 0.88) * 0.5
	var rise := minf(half, 1.38)
	var spring := ceiling - rise - 0.16
	for i in 4:
		var a := PI * i / 4.0
		var b := PI * (i + 1) / 4.0
		var u0 := width * 0.5 - half * cos(a)
		var u1 := width * 0.5 - half * cos(b)
		var y0 := spring + rise * sin(a)
		var y1 := spring + rise * sin(b)
		_ktri(u0, y0, u1, y1, u0, ceiling, 0.28, PAL_WHITE_STONE)
		_ktri(u1, y1, u1, ceiling, u0, ceiling, 0.28, PAL_WHITE_STONE)
		var lip0 := Vector2(u0 - 0.17 * cos(a), minf(ceiling - 0.025, y0 + 0.17 * sin(a)))
		var lip1 := Vector2(u1 - 0.17 * cos(b), minf(ceiling - 0.025, y1 + 0.17 * sin(b)))
		_ktri(u0, y0, u1, y1, lip0.x, lip0.y, 0.34, MDM_TRIM)
		_ktri(u1, y1, lip1.x, lip1.y, lip0.x, lip0.y, 0.34, MDM_TRIM)
		var from := _w(u0, 0.28)
		var to := _w(u1, 0.28)
		var depth := _b * 0.46
		_two_sided(Vector3(from.x, y0, from.y), Vector3(to.x, y1, to.y),
				Vector3(to.x - depth.x, y1, to.y - depth.y), Vector3(from.x - depth.x, y0, from.y - depth.y),
				PAL_CREAM_STONE.darkened(0.11))


## Lit glass secured to the back wall, with a clear transom and a distinct entrance leaf.
func _zbp_glazing(u: float, y0: float, y1: float, width: float, lit: bool, door: bool) -> void:
	var hw := width * 0.5
	var pane := M_PAVILION + 0.75 if lit else pack_pane(1, 0.96, 0.65)
	_kquad(u - hw, u + hw, y0, y1, 0.12, ZBP_FRAME)
	_kquad(u - hw + 0.12, u + hw - 0.12, y0 + 0.12, y1 - 0.12, 0.15, ZBP_GLASS, pane)
	_kquad(u - 0.055, u + 0.055, y0 + 0.12, y1 - 0.12, 0.18, ZBP_FRAME)
	_kquad(u - hw + 0.12, u + hw - 0.12, y1 - 0.68, y1 - 0.56, 0.18, ZBP_FRAME)
	if door:
		_kquad(u - 0.20, u - 0.06, y0 + 0.94, y0 + 1.10, 0.21, PAL_WARM_GRANITE)


# --- Pawilony (Nowy Świat 22/28, 2026-10-31) -------------------------------------------------

## The Pawilony: the maze of tiny one-storey bar pavilions behind the gate at Nowy Świat 22/28
## (docs/landmarks/specs/pawilony.md). OpenStreetMap maps them as two strips named "Pawilony za
## Nowym Światem"; each strip is cut along its length into pavilions 3.4-5.6 m wide and
## 2.7-3.6 m tall (seeded by position, the same every run), the 12 m west strip into two rows
## back to back. Each pavilion: its own patched colour, a flat tar roof with an eave over the
## front, a fascia, a dark door, a lit window or a closed shutter; a small neon word on most
## fronts, warm bulbs under the others' eaves; PAWILONY over the gate on Nowy Świat.
const PAW_OSM := "Pawilony za Nowym Światem"
const PAW_WALLS := ["#b84a3a", "#d9a441", "#3f6e8c", "#5d8a5a", "#e5ddcc", "#7a5a8c", "#c96f4a", "#4a4f55"]
## Roofs: tar paper, grey felt, rusty sheet, mossy felt, so from above the strip is a patchwork.
const PAW_ROOFS := ["#3b3a38", "#5f5d57", "#7a5f4c", "#4f5c50", "#6e6a64"]
const PAW_PLINTH := Color("#2c2c2c")
const PAW_DOOR := Color("#1f2124")
const PAW_SHUTTER := Color("#8e9196")
const PAW_GLASS := Color(1.0, 0.82, 0.55)
const PAW_BULB := Color(1.0, 0.86, 0.55)
const PAW_MIN_W := 3.4
const PAW_MAX_W := 5.6
const PAW_MIN_H := 2.7
const PAW_MAX_H := 3.6
const PAW_ROW := 8.0          # a strip wider than this is two rows back to back
const PAW_EAVE := 0.3
const PAW_WORDS := ["PIWO", "BAR", "SHOTY", "KLUB", "DISCO", "KARAOKE", "OTWARTE"]
const PAW_TUBES := [Color(1.0, 0.1, 0.55), Color(0.1, 0.9, 1.0), Color(0.62, 0.25, 1.0),
		Color(1.0, 0.72, 0.12), Color(0.2, 1.0, 0.45)]
const PAW_SIGN_K := 0.4       # a word's scale: 0.88 m tall (less on a narrow front)
## The gate: the tenement's front on Nowy Świat where the passage goes in (the footpath through
## it), its outward normal (west, to the street), the sign's height and scale.
const PAW_GATE := Vector2(-285.0, 111.5)
const PAW_GATE_OUT := Vector2(-0.94, 0.34)
const PAW_GATE_UP := 5.5   # over the ground floor's shop signs (the tenement has a KEBAB 24H)
const PAW_GATE_K := 0.55


func _find_pawilony() -> void:
	var strips: Array = []
	for l in data.get("landmarks", []):
		if l["name"] == PAW_OSM:
			var q := _pts(l["p"])
			if q.size() >= 3:
				strips.append(q)
	if strips.is_empty():
		return
	_add_site("pawilony", strips)
	if not sites.is_empty() and sites[-1]["key"] == "pawilony":
		sites[-1]["strips"] = strips


## A seeded 0..1 from a strip, a pavilion and a salt (the same every run and every sector).
func _paw_rand(strip: int, unit: int, salt: int) -> float:
	var x := sin(float(unit) * 12.9898 + float(strip) * 78.233 + float(salt) * 37.719) * 43758.5453
	return x - floorf(x)


func _build_pawilony(site: Dictionary) -> void:
	var strips: Array = site["strips"]
	for k in strips.size():
		var poly: PackedVector2Array = strips[k]
		# The strip's frame: u along its longest edge, v across.
		var longest := 0.0
		for i in poly.size():
			var e := poly[(i + 1) % poly.size()] - poly[i]
			if e.length() > longest:
				longest = e.length()
				_a = e.normalized()
		_b = Vector2(-_a.y, _a.x)
		_o = _centre(poly)
		var lo := Vector2(INF, INF)
		var hi := -lo
		for q in poly:
			lo = lo.min(_local(q))
			hi = hi.max(_local(q))
		# Rows: [v of the back, v of the front, which way the front faces (+1: +v)].
		var rows: Array = []
		if hi.y - lo.y > PAW_ROW:
			var mid := (lo.y + hi.y) * 0.5
			rows.append([mid, lo.y, -1.0])
			rows.append([mid, hi.y, 1.0])
		else:
			# One row: its front to the north (the footpath along the south-east strip).
			var s := -1.0 if _b.y > 0.0 else 1.0
			rows.append([hi.y if s < 0.0 else lo.y, lo.y if s < 0.0 else hi.y, s])
		for r in rows.size():
			_paw_row(k * 2 + r, lo.x, hi.x, rows[r][0], rows[r][1], rows[r][2])
		_collide(poly)
	# The gate's sign on Nowy Świat.
	var gy: float = map.terrain_height(PAW_GATE.x, PAW_GATE.y) + PAW_GATE_UP
	signs.append(["PAWILONY", Vector3(PAW_GATE.x, gy, PAW_GATE.y), Vector3(PAW_GATE_OUT.x, 0.0, PAW_GATE_OUT.y),
			PAW_GATE_K, Color(1.0, 0.92, 0.8)])


## One row of pavilions from u0 to u1, back at v = vb, front at v = vf facing `side` (+-v).
func _paw_row(strip: int, u0: float, u1: float, vb: float, vf: float, side: float) -> void:
	var cuts: Array[float] = [u0]
	var u := u0
	var n := 0
	while true:
		var w := lerpf(PAW_MIN_W, PAW_MAX_W, _paw_rand(strip, n, 1))
		if u1 - (u + w) < PAW_MIN_W:
			break
		u += w
		cuts.append(u)
		n += 1
	cuts.append(u1)
	var out := _b * side
	var n3 := Vector3(out.x, 0.0, out.y)
	for i in cuts.size() - 1:
		var a := cuts[i]
		var b := cuts[i + 1]
		var plan := PackedVector2Array([_w(a, vb), _w(b, vb), _w(b, vf), _w(a, vf)])
		var g := _ground_under(plan)
		_g = g
		var top := g + lerpf(PAW_MIN_H, PAW_MAX_H, _paw_rand(strip, i, 2))
		var wall := Color(PAW_WALLS[int(_paw_rand(strip, i, 3) * PAW_WALLS.size()) % PAW_WALLS.size()])
		var roof := Color(PAW_ROOFS[int(_paw_rand(strip, i, 10) * PAW_ROOFS.size()) % PAW_ROOFS.size()])
		var none := Color(0, 0, 0, 0)
		_prism(plan, g - 0.3, g, PAW_PLINTH, none, M_STONE)
		_prism(plan, g, top, wall, roof, M_STONE, M_STONE)
		# The eave over the front.
		var eave := PackedVector2Array([_w(a, vf), _w(b, vf), _w(b, vf + side * PAW_EAVE), _w(a, vf + side * PAW_EAVE)])
		_prism(eave, top - 0.12, top + 0.05, roof.darkened(0.15), roof.lightened(0.05), M_STONE, M_STONE)
		# The fascia, then the door and the window (or shutter) below it, a little proud of the wall.
		var f := vf + side * 0.09
		var p := vf + side * 0.05
		# A bar with a sign has its fascia lit (a light box), the others a plain board.
		var signed := _paw_rand(strip, i, 7) < 0.67
		_mode = M_PAVILION if signed else M_STONE
		_wall(_w(a + 0.2, f), _w(b - 0.2, f), top - 0.52, top - 0.14, out,
				wall.lerp(Color.WHITE, 0.45) if signed else wall.darkened(0.25))
		_mode = M_STONE
		var left := _paw_rand(strip, i, 4) < 0.5
		var d0 := a + 0.5 if left else b - 1.5
		_wall(_w(d0, p), _w(d0 + 1.0, p), g, g + 2.0, out, PAW_DOOR)
		var ww := minf(lerpf(1.4, 2.4, _paw_rand(strip, i, 5)), (b - a) - 2.6)
		var w0 := d0 + 1.4 if left else d0 - 0.4 - ww
		var lit := _paw_rand(strip, i, 6) < 0.7
		_mode = M_PAVILION if lit else M_STONE
		_wall(_w(w0, p), _w(w0 + ww, p), g + 0.9, g + 2.0, out, PAW_GLASS if lit else PAW_SHUTTER)
		_mode = M_STONE
		# A neon word on most fronts, standing on the eave's front edge (under the eave the
		# game's camera, 30-40 degrees down, can't see it), warm bulbs under the others' eaves.
		var mid := (a + b) * 0.5
		if signed:
			var word: String = PAW_WORDS[int(_paw_rand(strip, i, 8) * PAW_WORDS.size()) % PAW_WORDS.size()]
			var tube: Color = PAW_TUBES[int(_paw_rand(strip, i, 9) * PAW_TUBES.size()) % PAW_TUBES.size()]
			var k := minf(PAW_SIGN_K, (b - a - 0.4) / Neon.length_of(word))
			var at := _w(mid, vf + side * (PAW_EAVE + 0.02 - 0.4))
			signs.append([word, Vector3(at.x, top + 0.05, at.y), n3, k, tube])
			# The sign's board behind it, so from behind the word isn't seen backwards.
			var half := Neon.length_of(word) * k * 0.5
			var board := PackedVector2Array([_w(mid - half, vf + side * 0.05), _w(mid + half, vf + side * 0.05),
					_w(mid + half, vf + side * PAW_EAVE), _w(mid - half, vf + side * PAW_EAVE)])
			_prism(board, top + 0.05, top + 0.05 + Neon.ROW_H * Neon.PIXEL * k, PAW_DOOR, PAW_DOOR, M_STONE, M_STONE)
		else:
			_mode = M_LAMP
			for t: float in [0.25, 0.5, 0.75]:
				var c := lerpf(a, b, t)
				_prism(_rect(c, vf + side * 0.17, 0.08, 0.08), top - 0.28, top - 0.12, PAW_BULB, PAW_BULB, M_LAMP, M_LAMP)
			_mode = M_STONE


# --- PIJANA CZEREŚNIA (F's photos, 2026-11-08) -----------------------------------------------

## The cherry-liqueur kiosk in the park by Emilii Plater (OSM "Pijana Wiśnia"), from F's photos
## and a Commons shot: a dark octagonal glass pavilion on a low plinth, a shallow glazed roof under
## a barrel-like brown drum with two darker bands, the red cherry cartouche on the drum, painted
## front windows (a man in a flat cap with his dog, a woman with cherries), bottle shelves in the
## side bays, a timber deck in front with dark X-braced railings and planters, and string lights.
## The name is the parody PIJANA CZEREŚNIA (cherry, not sour cherry: the same drunk fruit).
## Frame: _o the outline's middle, _b out of the front (the path side, east), _a along it.
const PIJ_OSM := "Pijana Wiśnia"
const PIJ_FRONT := Vector2(0.98, 0.2)
const PIJ_R := 5.3             # the octagon's corner radius (about 10 m across the flats)
const PIJ_KNEE := 0.9          # the dark knee wall's height over the floor
const PIJ_WALL := 3.1          # the glass wall's top over the floor
const PIJ_FASCIA := 0.45
const PIJ_DRUM_R := 3.9
const PIJ_DRUM_H := 2.9
const PIJ_DECK_V0 := 3.3
const PIJ_DECK_V1 := 8.2
const PIJ_DECK_U := 6.4
const PIJ_DARK := Color("#1f1a1c")
const PIJ_PLINTH := Color("#4a4744")
const PIJ_GLASS := Color("#2e3c3e")
const PIJ_ROOF := Color("#5c554c")
const PIJ_BARREL := Color("#523a2e")
const PIJ_BAND := Color("#2f221c")
const PIJ_WOOD := Color("#6b5238")
const PIJ_CHERRY := Color("#c3202b")
const PIJ_LEAF := Color("#4f7a2c")
const PIJ_CREAM := Color("#e7d9b6")
const PIJ_SKIN := Color("#d9a47a")
const PIJ_FUR := Color("#b8641c")
const PIJ_HAIR := Color("#8a3b1f")
const PIJ_CYAN := Color(0.35, 0.8, 1.0)
const PIJ_CREAM_T := Color(1.0, 0.93, 0.78)
const PIJ_WORD_A := "PIJANA"
const PIJ_WORD_B := "CZEREŚNIA"


func _find_pijana() -> void:
	var q := _landmark(PIJ_OSM)
	if q.size() < 3:
		return
	_add_site("pijana", [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "pijana":
		sites[-1]["outline"] = _simplify(q, 0.4)


## The octagon (or any even n-gon) of corner radius r in the local plan; face k faces angle k*TAU/n.
func _pij_poly(r: float, n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in n:
		var a := TAU * (k + 0.5) / n
		out.append(_w(r * cos(a), r * sin(a)))
	return out


## A world point on octagon face k: `s` along the face, `d` out of it (the apothem is the zero).
func _pij_pt(k: int, s: float, d: float) -> Vector2:
	var th := k * PI / 4.0
	var n := Vector2(cos(th), sin(th))
	var t := Vector2(-sin(th), cos(th))
	var l := n * (PIJ_R * cos(PI / 8.0) + d) + t * s
	return _w(l.x, l.y)


## A thin painted panel on octagon face k, from s0 to s1 and y0 to y1, `proud` m out of the glass.
func _pij_panel(k: int, s0: float, s1: float, y0: float, y1: float, col: Color, proud := 0.04, mode := M_STONE) -> void:
	var poly := PackedVector2Array([_pij_pt(k, s0, 0.0), _pij_pt(k, s1, 0.0), _pij_pt(k, s1, proud), _pij_pt(k, s0, proud)])
	_prism(poly, y0, y1, col, Color(0, 0, 0, 0), mode)


func _build_pijana(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["outline"]
	_pav_frame(outline, Vector2(-PIJ_FRONT.y, PIJ_FRONT.x), PIJ_FRONT)
	var none := Color(0, 0, 0, 0)
	var foot := _pij_poly(PIJ_R + 0.6, 8)
	var g := _ground_under(foot)
	var top := g
	for q in _pij_poly(PIJ_R + 6.0, 8):
		top = maxf(top, map.terrain_height(q.x, q.y))
	var f := minf(top, g + 0.6) + 0.25   # the floor, a little over the park's ground
	_g = f
	_mode = M_STONE
	var ap := PIJ_R * cos(PI / 8.0)
	# The plinth and the dark knee wall, the glass wall lit warm at night, the corner posts.
	_prism(foot, g - 0.5, f, PIJ_PLINTH, PIJ_PLINTH.darkened(0.05), M_STONE, M_STONE)
	var shell := _pij_poly(PIJ_R, 8)
	_prism(shell, f, f + PIJ_KNEE, PIJ_DARK, none, M_STONE)
	var glass := _pij_poly(PIJ_R - 0.04, 8)
	_prism(glass, f + PIJ_KNEE, f + PIJ_WALL, PIJ_GLASS.lightened(0.12), none, M_PAVILION)
	_mullions(glass, f + PIJ_KNEE, f + PIJ_WALL, 1.4, 0.05, PIJ_DARK)
	for v in shell:
		var l := _local(v)
		_ubox(l.x - 0.11, l.x + 0.11, l.y - 0.11, l.y + 0.11, f, f + PIJ_WALL + PIJ_FASCIA, PIJ_DARK)
	# The fascia ring with the chalk-blue name, a shallow glazed roof and the drum on it.
	var fascia := _pij_poly(PIJ_R + 0.14, 8)
	_prism(fascia, f + PIJ_WALL, f + PIJ_WALL + PIJ_FASCIA, PIJ_DARK, PIJ_DARK.lightened(0.05), M_STONE, M_STONE)
	_mode = M_STONE
	var ry := f + PIJ_WALL + PIJ_FASCIA
	_pyramid(_pij_poly(PIJ_R + 0.3, 8), ry, ry + 1.1, PIJ_ROOF)
	var d0 := ry + 0.3
	var drum := _pij_poly(PIJ_DRUM_R, 16)
	_prism(drum, d0, d0 + PIJ_DRUM_H, PIJ_BARREL, PIJ_BAND, M_STONE, M_STONE)
	for by: float in [0.5, 2.0]:
		_prism(_pij_poly(PIJ_DRUM_R + 0.1, 16), d0 + by, d0 + by + 0.22, PIJ_BAND, none, M_STONE)
	_prism(_pij_poly(PIJ_DRUM_R - 0.3, 16), d0 + PIJ_DRUM_H, d0 + PIJ_DRUM_H + 0.25, PIJ_BAND, PIJ_BAND.lightened(0.08), M_STONE, M_STONE)
	_ubox(-1.4, -0.2, -2.2, -1.2, d0 + PIJ_DRUM_H + 0.25, d0 + PIJ_DRUM_H + 0.95, Color("#9a9fa3"))   # the air handler
	# The red cherry cartouche on the drum's front: PIJANA over CZEREŚNIA, a pair of cherries below.
	var py := d0 + 0.7
	_ubox(-1.75, 1.75, 3.5, 3.9, py, py + 1.65, PIJ_CHERRY, M_STONE, PIJ_CHERRY.darkened(0.1))
	_ubox(-1.6, 1.6, 3.9, 3.94, py + 0.08, py + 1.57, PIJ_CHERRY.lightened(0.12))
	_usign(PIJ_WORD_A, 0.0, 3.97, py + 1.0, _b, 2.6, 0.48, PIJ_CREAM_T)
	_usign(PIJ_WORD_B, 0.0, 3.97, py + 0.45, _b, 3.0, 0.45, PIJ_CREAM_T)
	_ubox(-0.9, 0.9, 3.92, 3.99, py + 0.02, py + 0.3, PIJ_LEAF)
	for cu: float in [-0.35, 0.35]:
		_ubox(cu - 0.17, cu + 0.17, 3.9, 4.2, py - 0.3, py + 0.04, PIJ_CHERRY.lightened(0.05), M_LAMP)
	_usign(PIJ_WORD_B, 0.0, ap + 0.18, f + PIJ_WALL + 0.06, _b, 3.0, 0.33, PIJ_CYAN)
	# The painted front windows (k = 2 faces the front): the man in a flat cap with his dog, the
	# woman with cherries, the door between them; the flanking faces hold the bottle shelves.
	_pij_panel(2, -1.95, -0.65, f + 0.2, f + 2.9, PIJ_DARK.lightened(0.06), 0.06)
	_pij_panel(2, -1.4, -1.0, f + 0.5, f + 2.0, PIJ_CREAM, 0.10)     # his coat
	_pij_panel(2, -1.35, -1.05, f + 2.0, f + 2.35, PIJ_SKIN, 0.11)   # head
	_pij_panel(2, -1.45, -0.95, f + 2.35, f + 2.5, Color("#a8896a"), 0.11)   # flat cap
	_pij_panel(2, -0.9, -0.68, f + 0.5, f + 1.4, PIJ_FUR, 0.11)      # the dog
	_pij_panel(2, -0.95, -0.7, f + 1.4, f + 1.7, PIJ_FUR.darkened(0.15), 0.11)
	_pij_panel(2, 0.65, 1.95, f + 0.2, f + 2.9, PIJ_DARK.lightened(0.06), 0.06)
	_pij_panel(2, 0.7, 1.9, f + 0.25, f + 0.7, PIJ_LEAF, 0.10)       # leaves
	_pij_panel(2, 0.95, 1.55, f + 0.7, f + 1.8, PIJ_CREAM, 0.11)     # her dress
	_pij_panel(2, 1.05, 1.45, f + 1.8, f + 2.2, PIJ_SKIN, 0.11)
	_pij_panel(2, 0.95, 1.55, f + 2.2, f + 2.55, PIJ_HAIR, 0.11)
	_pij_panel(2, 1.1, 1.4, f + 1.25, f + 1.6, PIJ_CHERRY, 0.14, M_LAMP)   # the cherries
	_pij_panel(2, -0.45, 0.45, f + 0.1, f + 2.6, PIJ_DARK, 0.08)   # the door frame
	_pij_panel(2, 0.3, 0.36, f + 1.1, f + 1.6, Color("#c9c9c9"), 0.11)
	for k: int in [1, 3]:
		for sy: float in [1.35, 2.05]:
			_pij_panel(k, -1.3, 1.3, f + sy, f + sy + 0.06, PIJ_DARK, 0.05)
			for i in 6:
				var s := -1.1 + i * 0.44
				_pij_panel(k, s, s + 0.14, f + sy + 0.06, f + sy + 0.42, PIJ_CHERRY if i % 2 == 0 else PIJ_BAND, 0.06)
	# The timber deck in front, its dark X-braced rail with planters, two posts of string lights.
	var dk := _urect(-PIJ_DECK_U, PIJ_DECK_U, PIJ_DECK_V0, PIJ_DECK_V1)
	_prism(dk, g - 0.5, f, PIJ_WOOD.darkened(0.15), PIJ_WOOD, M_STONE, M_STONE)
	_ubox(-0.95, 0.95, PIJ_DECK_V1, PIJ_DECK_V1 + 0.6, g - 0.5, f - 0.17, PIJ_WOOD, M_STONE, PIJ_WOOD)
	var runs: Array = []   # rail runs as [u0, v0, u1, v1]
	runs.append([-PIJ_DECK_U, PIJ_DECK_V1, -0.95, PIJ_DECK_V1])
	runs.append([0.95, PIJ_DECK_V1, PIJ_DECK_U, PIJ_DECK_V1])
	runs.append([-PIJ_DECK_U, PIJ_DECK_V0 + 0.2, -PIJ_DECK_U, PIJ_DECK_V1])
	runs.append([PIJ_DECK_U, PIJ_DECK_V0 + 0.2, PIJ_DECK_U, PIJ_DECK_V1])
	var planter := 0
	for r: Array in runs:
		var a := Vector2(r[0], r[1])
		var b := Vector2(r[2], r[3])
		var len := a.distance_to(b)
		var n := maxi(2, roundi(len / 0.9))
		for i in n + 1:
			var c := a.lerp(b, float(i) / n)
			_ubox(c.x - 0.05, c.x + 0.05, c.y - 0.05, c.y + 0.05, f, f + 1.05, PIJ_DARK)
		var mid := (a + b) * 0.5
		var hu := maxf(absf(b.x - a.x) * 0.5, 0.04)
		var hv := maxf(absf(b.y - a.y) * 0.5, 0.04)
		for ry2: float in [0.12, 0.55, 1.0]:
			_ubox(mid.x - hu, mid.x + hu, mid.y - hv, mid.y + hv, f + ry2, f + ry2 + 0.07, PIJ_DARK)
		for i in n:
			var c2 := a.lerp(b, (i + 0.5) / n)
			planter += 1
			if planter % 2 == 0:
				_ubox(c2.x - 0.3, c2.x + 0.3, c2.y - 0.16, c2.y + 0.16, f + 1.05, f + 1.3, PIJ_BAND, M_STONE, PIJ_CHERRY)
	# String lights: two black posts at the deck's front corners and a sagging line of warm lamps.
	for pu: float in [-PIJ_DECK_U + 0.1, PIJ_DECK_U - 0.1]:
		_ubox(pu - 0.06, pu + 0.06, PIJ_DECK_V1 - 0.16, PIJ_DECK_V1 - 0.04, f, f + 3.6, PIJ_DARK)
	var wy := f + 3.6
	_ubox(-PIJ_DECK_U + 0.1, PIJ_DECK_U - 0.1, PIJ_DECK_V1 - 0.12, PIJ_DECK_V1 - 0.08, wy - 0.05, wy, PIJ_DARK)
	var nl := 14
	for i in nl + 1:
		var t := float(i) / nl
		var lu := lerpf(-PIJ_DECK_U + 0.1, PIJ_DECK_U - 0.1, t)
		var ly := wy - 0.1 - 0.5 * sin(t * PI)
		_ubox(lu - 0.015, lu + 0.015, PIJ_DECK_V1 - 0.115, PIJ_DECK_V1 - 0.085, ly + 0.1, wy - 0.05, PIJ_DARK)
		_prism(_rect(lu, PIJ_DECK_V1 - 0.1, 0.06, 0.06), ly, ly + 0.12, Color(1.0, 0.85, 0.5), Color(1.0, 0.85, 0.5), M_LAMP, M_LAMP)
	_collide(_pij_poly(PIJ_R + 0.3, 8))
	_collide(dk)


# --- Aleje 2 and the two houses between the culture centre and No. 6 --------------------------
# Local coordinates follow the avenue, with the west datum on the adjoining No. 6 parcel.
const ALEJE2_STONE := Color("#b5aa94")
const ALEJE2_PLASTER := Color("#dddcd1")
const ALEJE2_GREY := Color("#9c9589")
const ALEJE2_TRIM := Color("#e6e4db")
const ALEJE2_FRAME := Color("#272b2f")
const ALEJE2_GLASS := Color("#3d5265")
const ALEJE2_ROOF := Color("#505257")
const ALEJE2_BLUE_ROOF := Color("#647786")
const ALEJE2_CLEAR := Color(0, 0, 0, 0)
const ALEJE2_RECESS := 1.36
const ALEJE4_LOGGIA := 1.42
const ALEJE4_ENTRY := 1.23
const ALEJE4_PUB_HALF := 1.45
const ALEJE4_PUB_GOLD := Color("#ffcf8c")
const ALEJE4A_GALLERY := 1.30


func _find_aleje2() -> void:
	_aleje6_frame()
	var slab := _outline_at(_w(126.0, 8.0))
	var podium := _outline_at(_w(131.0, 16.5))
	_add_site("aleje2", [slab, podium])
	var white_front := _outline_at(_w(84.0, 9.0))
	var white_back := _outline_at(_w(84.0, 3.5))
	# The vertex means of the U-shaped OSM returns fall in their shallow rear notches.
	_add_site("aleje4", [white_front, white_back, Geometry2D.convex_hull(white_back)])
	# The umbrellas and stair occupy the avenue terrace beyond the mapped wall.
	sites[-1]["box"] = _box_of([white_front, white_back, _lrect(Rect2(69.7, 13.37, 15.0, 4.1))])
	var grey_front := _outline_at(_w(58.0, 9.0))
	var grey_back := _outline_at(_w(58.0, 2.0))
	_add_site("aleje4a", [grey_front, grey_back, Geometry2D.convex_hull(grey_back)])


func _build_aleje2(_site: Dictionary) -> PackedVector2Array:
	_aleje6_frame()
	var podium := _lpoly([[98.19, 2.2], [141.6, 2.96], [141.6, -2.88], [162.16, -2.63],
			[161.87, 18.74], [98.08, 17.56]])
	var slab := _lpoly([[98.2, 2.21], [141.65, 2.98], [141.65, -2.85], [154.24, -2.7],
			[153.99, 14.91], [98.1, 13.53]])
	var floor := _ground_under(podium)
	_g = floor
	var roof := floor + 24.35
	var deck := floor + 6.65
	kit_front_out(slab[5], slab[4], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	var cols := kit_rhythm(0.36, _front_w - 0.28,
			[1.12, 1, 1.08, 1, 1.12, 1, 1.1, 1, 1.08, 1, 1.08, 1, 1.08, -0.72])
	var recesses: Array[Vector2] = [
		Vector2(cols[5] - 1.60, cols[5] + 1.60), Vector2(cols[11] - 1.60, cols[11] + 1.60)]
	var shaft := _aleje_front_recesses(slab, recesses, ALEJE2_RECESS)
	_prism(podium, floor - 0.65, deck, ALEJE2_STONE.darkened(0.16), ALEJE2_ROOF, M_STONE, M_STONE)
	_prism(shaft, deck, roof, ALEJE2_STONE, ALEJE2_ROOF, M_STONE, M_STONE)
	_collide(podium)
	kit_ledge_ring(slab, roof - 0.28, 0.28, ALEJE2_STONE.lightened(0.13), 0.21)
	_aleje2_roof(roof)
	_aleje2_slab_facades(slab, floor, roof, cols, recesses)
	_aleje2_podium(podium, floor, deck)
	_aleje2_smolna(slab, floor, roof)
	return podium


func _aleje2_roof(y: float) -> void:
	_aleje6_frame()
	for r: Rect2 in [Rect2(99.2, 3.05, 16.9, 9.15), Rect2(116.42, 3.32, 13.4, 9.12),
			Rect2(130.25, 3.62, 10.4, 9.12), Rect2(142.35, -1.73, 10.67, 14.72)]:
		var upper := r.position.x >= 142.0
		_prism(_lrect(r), y, y + (1.88 if upper else 1.18), ALEJE2_ROOF.lightened(0.16),
				ALEJE2_ROOF.darkened(0.10), M_STONE, M_STONE)
	var stair := _lpoly([[145.0, 0.0], [151.95, 0.0], [151.95, 6.95], [149.95, 6.95],
			[149.95, 9.05], [145.0, 9.05]])
	_prism(stair, y + 1.88, y + 2.68, ALEJE2_STONE, ALEJE2_ROOF, M_STONE, M_STONE)
	for flue: Vector2 in [Vector2(105.2, 5.8), Vector2(111.0, 8.5), Vector2(120.7, 5.8),
			Vector2(127.2, 8.5), Vector2(135.9, 5.8), Vector2(147.0, 11.0)]:
		kit_chimney(flue.x, flue.y, y + (1.88 if flue.x > 142.0 else 1.18),
				0.55, ALEJE2_ROOF.lightened(0.22), 0.53)
	for run: Vector3 in [Vector3(106.65, 11.29, 12.4), Vector3(131.41, 11.76, 11.5)]:
		_aleje_house_dormer(run.x, run.y, run.z, y + 1.25, 8, ALEJE2_ROOF)
	for u: float in [114.75, 118.7, 122.5]:
		_aleje_house_dormer(u, 11.35, 1.70, y + 1.25, 1, ALEJE2_ROOF)


## Return a body with its straight avenue edge indented at the given openings.
func _aleje_front_recesses(block: PackedVector2Array, openings: Array[Vector2], depth: float) -> PackedVector2Array:
	var west := block[-1]
	var east := block[-2]
	kit_front_out(west, east, Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	var ring := block.slice(0, block.size() - 1)
	for i in range(openings.size() - 1, -1, -1):
		var span := openings[i]
		ring.append_array(PackedVector2Array([
			_w(span.y, 0.0), _w(span.y, -depth), _w(span.x, -depth), _w(span.x, 0.0)]))
	ring.append(west)
	return ring


## The reveal walls close the sides of a loggia. Its front needs only the slab and the open rail.
func _aleje_loggia_rail(u: float, hw: float, y: float, lip: float, rail: Color, slab: Color) -> void:
	var back := _face
	var left := u - hw
	var right := u + hw
	kit_ledge(left, right, y - 0.15, 0.15, slab, lip - back)
	var posts := roundi((right - left) / 0.46)
	for i in posts + 1:
		var x := lerpf(left + 0.03, right - 0.03, float(i) / posts)
		_kquad(x - 0.024, x + 0.024, y, y + 0.98, lip, rail)
	_kquad(left, right, y + 0.92, y + 0.99, lip + 0.03, rail)


func _build_aleje4(_site: Dictionary) -> PackedVector2Array:
	_aleje6_frame()
	var block := _lpoly([[69.64, -5.48], [80.32, -5.05], [80.32, -0.04], [82.1, 1.36],
			[85.65, 1.45], [87.51, 0.43], [87.83, -4.8], [98.19, -4.39], [98.2, 13.54],
			[69.74, 13.36]])
	var floor := _ground_under(block)
	_g = floor
	var eave := floor + 22.0
	var rear_eave := floor + 12.65
	var upper := _lpoly([[69.68, 2.20], [81.96, 2.29], [82.1, 1.36], [85.65, 1.45],
			[85.83, 2.36], [98.19, 2.48], [98.2, 13.54], [69.74, 13.36]])
	kit_front_out(block[9], block[8], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	var cols := kit_rhythm(0.28, _front_w - 0.28, [1.3, 1, 1.05, 1, 1.05, 1, 1.3])
	var entry := _aleje_front_recesses(block, [
		Vector2(cols[2] - ALEJE4_PUB_HALF, cols[2] + ALEJE4_PUB_HALF),
		Vector2(cols[3] - 1.24, cols[3] + 1.24)], ALEJE4_ENTRY)
	var loggias: Array[Vector2] = [
		Vector2(cols[0] - 1.83, cols[0] + 1.83), Vector2(cols[6] - 1.83, cols[6] + 1.83)]
	var lower := _aleje_front_recesses(block, loggias, ALEJE4_LOGGIA)
	var house := _aleje_front_recesses(upper, loggias, ALEJE4_LOGGIA)
	_prism(entry, floor - 0.62, floor + 3.2, ALEJE2_PLASTER, ALEJE2_CLEAR, M_STONE)
	# Cap the ground floor where the upper walls step back into the end loggias.
	for span: Vector2 in loggias:
		_cap(PackedVector2Array([_w(span.x, 0.0), _w(span.y, 0.0),
				_w(span.y, -ALEJE4_LOGGIA), _w(span.x, -ALEJE4_LOGGIA)]),
				floor + 3.2, ALEJE2_PLASTER.darkened(0.12))
	_prism(lower, floor + 3.2, rear_eave, ALEJE2_PLASTER, ALEJE2_ROOF, M_STONE, M_STONE)
	_prism(house, rear_eave, eave, ALEJE2_PLASTER, ALEJE2_ROOF, M_STONE, M_STONE)
	_collide(entry)
	kit_ledge_ring(upper, eave - 0.16, 0.16, ALEJE2_PLASTER.darkened(0.18), 0.1)
	_aleje4_roof(eave, rear_eave)
	_aleje4_smolna(block, upper, floor, rear_eave, eave)
	_aleje4_south(block, floor, eave, cols)
	return block


func _aleje4_roof(y: float, rear_eave: float) -> void:
	_aleje6_frame()
	var roof := _lrect(Rect2(69.77, 2.2, 28.35, 11.21))
	_frustum(roof, y, _lrect(Rect2(70.73, 5.0, 26.54, 4.65)), y + 2.48, ALEJE2_BLUE_ROOF,
			ALEJE2_BLUE_ROOF.darkened(0.14))
	for r: Rect2 in [Rect2(69.80, -5.04, 10.25, 7.24), Rect2(88.07, -4.39, 9.95, 6.69)]:
		_frustum(_lrect(r), rear_eave, _lrect(r.grow(-1.22)), rear_eave + 1.32,
				Color("#685e59"), ALEJE2_BLUE_ROOF.darkened(0.08))
	var stair := _lrect(Rect2(82.2, 1.50, 3.36, 3.75))
	_prism(stair, y, y + 1.1, ALEJE2_PLASTER, ALEJE2_CLEAR, M_STONE, M_STONE)
	_hip(83.88, 3.375, 1.68, 1.875, y + 1.1, 1.89, ALEJE2_BLUE_ROOF)
	for run: Vector3 in [Vector3(72.06, 3.9, 2), Vector3(83.81, 17.1, 10), Vector3(95.83, 3.8, 2)]:
		_aleje_house_dormer(run.x, 11.53, run.y, y + 0.88, int(run.z), ALEJE2_BLUE_ROOF)


func _build_aleje4a(_site: Dictionary) -> PackedVector2Array:
	_aleje6_frame()
	var block := _lpoly([[49.48, -5.94], [54.84, -5.78], [54.77, -1.87], [64.64, -1.78],
			[64.64, -5.51], [69.64, -5.48], [69.74, 13.36], [49.60, 13.56]])
	var floor := _ground_under(block)
	_g = floor
	var eave := floor + 21.15
	var gallery_floor := floor + 17.87
	kit_front_out(block[7], block[6], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	var cols := kit_rhythm(0.48, _front_w - 0.48, [1.25, 0.94, 0.95, 0.94, 1.25])
	var gallery := Vector2(cols[1] - 1.50, cols[3] + 1.50)
	var crown := _aleje_front_recesses(block, [gallery], ALEJE4A_GALLERY)
	_prism(block, floor - 0.62, gallery_floor, ALEJE2_GREY, ALEJE2_ROOF, M_STONE, M_STONE)
	_prism(crown, gallery_floor, eave, ALEJE2_GREY, ALEJE2_ROOF, M_STONE, M_STONE)
	_collide(block)
	kit_ledge_ring(block, eave - 0.24, 0.24, ALEJE2_GREY.darkened(0.26), 0.13)
	_aleje4a_roof(eave)
	_aleje4a_smolna(block, floor, eave)
	_aleje4a_south(block, floor, eave, cols, gallery, gallery_floor)
	return block


func _aleje4a_roof(y: float) -> void:
	_aleje6_frame()
	_frustum(_lrect(Rect2(49.61, 3.08, 20.08, 10.43)), y,
			_lrect(Rect2(50.65, 4.85, 17.8, 3.65)), y + 2.58, ALEJE2_ROOF, ALEJE2_ROOF.darkened(0.14))
	_hip(52.19, -0.63, 2.45, 4.97, y, 1.55, ALEJE2_ROOF.darkened(0.08))
	_hip(67.15, -0.52, 2.42, 4.62, y, 1.55, ALEJE2_ROOF.darkened(0.08))
	_frustum(_lrect(Rect2(54.85, -1.75, 9.8, 4.65)), y,
			_lrect(Rect2(55.58, -0.35, 8.43, 2.19)), y + 1.35, Color("#6f5555"), ALEJE2_ROOF)
	for u: float in [52.4, 67.75]:
		kit_chimney(u, 6.35, y + 2.58, 0.51, ALEJE2_GREY.darkened(0.29), 0.55)
	for u: float in [51.72, 54.82, 57.92, 61.04, 64.19, 67.3]:
		_aleje_house_dormer(u, 11.62, 1.27, y + 0.72, 1, ALEJE2_ROOF)


func _aleje2_slab_facades(slab: PackedVector2Array, floor: float, roof: float, cols: Array[float],
		recesses: Array[Vector2]) -> void:
	var rows := [floor + 8.05, floor + 11.35, floor + 14.65, floor + 17.95, floor + 21.25]
	kit_front_out(slab[5], slab[4], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	kit_flat(6.0, true)  # Profile: flats_warm
	kit_night("flats_warm")
	for span: Vector2 in [Vector2(0.12, recesses[0].x), Vector2(recesses[0].y, recesses[1].x),
			Vector2(recesses[1].y, _front_w - 0.14)]:
		kit_joints(span.x + 0.02, span.y - 0.02, floor + 6.88, roof - 0.33, 1.62, 0.82, ALEJE2_STONE)
		kit_ledge(span.x, span.y, floor + 7.2, 0.115, ALEJE2_STONE.darkened(0.11), 0.09)
		for y: float in [floor + 10.69, floor + 13.97, floor + 17.27, floor + 20.55]:
			_kquad(span.x, span.y, y, y + 0.115, 0.09, ALEJE2_STONE.darkened(0.11))
	for index in cols.size():
		var u := cols[index]
		if index in [5, 11]:
			kit_face(-ALEJE2_RECESS)
			kit_casements([u], rows, 2.14, 1.13, ALEJE2_TRIM, ALEJE2_GLASS, Bars.THIRDS, false)
			for y: float in rows:
				var lip := -0.18 if y == rows[0] else 0.10
				_aleje_loggia_rail(u, 1.57, y - 0.15, lip, ALEJE2_FRAME, ALEJE2_STONE.darkened(0.18))
			_kbox(u - 1.62, u + 1.62, -ALEJE2_RECESS - 0.04, 0.12, roof - 0.48, roof - 0.05, ALEJE2_STONE)
			continue
		kit_face(0.04)
		kit_casements([u], rows, 1.53, 1.20, ALEJE2_TRIM, ALEJE2_GLASS, Bars.THIRDS)
		if index in [1, 3, 7, 9]:
			for y: float in rows.slice(1):
				kit_balcony_run(u - 1.38, u + 1.38, y - 0.32, Rail.SCREEN, ALEJE2_FRAME,
						ALEJE2_STONE.darkened(0.15), 0.83, ALEJE2_STONE)
	kit_face(0.045)
	kit_shade(0.08, _front_w - 0.08, roof - 0.38, 0.28, ALEJE2_STONE)

	kit_front_out(slab[4], slab[3], ALEJE6_A)
	kit_flat(6.0, true)
	kit_night("flats_warm")
	kit_joints(0.12, _front_w - 0.12, floor + 6.86, roof - 0.35, 1.55, 0.81, ALEJE2_STONE)
	kit_face(0.04)
	var east_cols := kit_rhythm(0.08, _front_w - 0.08, [-0.62, 1.02, 1.1, 1.05, 1, -0.38])
	kit_casements(east_cols, rows, 1.52, 1.13, ALEJE2_TRIM, ALEJE2_GLASS, Bars.THIRDS)
	kit_face(0.0)
	for y: float in [floor + 7.2, floor + 10.69, floor + 13.97, floor + 17.27, floor + 20.55]:
		kit_ledge(0.06, _front_w - 0.06, y, 0.11, ALEJE2_STONE.darkened(0.12), 0.08)
	kit_face(0.045)
	kit_shade(0.08, _front_w - 0.08, roof - 0.38, 0.28, ALEJE2_STONE)


func _aleje2_podium(podium: PackedVector2Array, floor: float, deck: float) -> void:
	var colours: Array[Color] = [Color("#3856a4"), Color("#50a792"), Color("#c34851"),
			Color("#dc844b"), Color("#dbc16a")]
	var glass := Color("#0c1014")
	var frame := Color("#22272c")
	var lit_leaf: Array[Vector2i] = [Vector2i.ZERO]
	var head := deck - 1.47
	var south := Vector2(-ALEJE6_A.y, ALEJE6_A.x)
	var out: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, -south, ALEJE6_A, south, -ALEJE6_A]
	for face: int in [4, 3, 2, 5]:
		if face == 2:
			kit_front_out(podium[3], podium[3].lerp(podium[2], 0.37), out[face])
		elif face == 5:
			kit_front_out(podium[5], podium[5].lerp(podium[0], 0.26), out[face])
		else:
			kit_front_out(podium[face], podium[(face + 1) % podium.size()], out[face])
		var bays := 16 if face == 4 else (6 if face == 3 else (2 if face == 2 else 1))
		var plinth := maxf(floor + 0.21, _ground_under(PackedVector2Array([_w(0, 0), _w(_front_w, 0)])) + 0.12)
		var transom := deck - 3.80
		kit_curtain_grid(0.035, _front_w - 0.035, [plinth, transom],
				bays, glass, frame, [], M_PAVILION, 0.44, 0.22, false, M_STONE)
		kit_curtain_grid(0.035, _front_w - 0.035, [transom, head],
				bays, glass, frame, [], M_PAVILION, 0.44, 0.22, false, M_STEEL)
		# The podium prism already supplies the deck and closes the returns.
		_kquad(0.025, _front_w - 0.025, head, deck - 0.04, 0.12, ALEJE2_STONE)
		_kquad(0.03, _front_w - 0.03, deck - 0.04, deck + 0.08, 0.15, frame)
		if face in [4, 3]:
			var bay := (_front_w - 0.07) / bays
			var doors := [4, 10, 13] if face == 4 else [2]
			for column: int in doors:
				var u := 0.035 + (column + 0.5) * bay
				var hw := bay * 0.37
				var low := plinth + 0.14
				kit_face(0.075)
				kit_curtain_grid(u - hw, u + hw, [low, transom - 0.12], 2, glass, frame,
						lit_leaf, M_PAVILION, 0.15, 0.20, false, M_STONE)
				_kquad(u - 0.28, u + 0.28, low + 0.91, low + 0.99, 0.16, ALEJE2_TRIM.darkened(0.34))
			if face == 4:
				var foyer := 0.035 + 7.5 * bay
				kit_face(0.055)
				kit_curtain_grid(foyer - 0.76, foyer + 0.76, [plinth + 0.66, plinth + 1.94], 1,
						glass, frame, lit_leaf)
				var poster_bays: Array[int] = [0, 1, 2, 5, 6, 8, 11, 14]
				for i in poster_bays.size():
					var u := 0.035 + (poster_bays[i] + 0.5) * bay
					_aleje2_exhibition_poster(u, plinth + 0.75, i, frame)
				kit_face(0.105)
				kit_letters("SPOKO", 0.035 + 3.5 * bay, plinth + 1.02, 0.66,
						Color("#fff0d2"), M_LAMP)
			# The rail follows the deck edge and turns the corner with the glazing.
			var posts := ceili(_front_w / 2.35)
			for y: float in [deck + 0.31, deck + 0.62, deck + 0.99]:
				_kquad(0.04, _front_w - 0.04, y - 0.046, y, -0.18, frame)
			for i in posts + 1:
				var u := lerpf(0.08, _front_w - 0.08, float(i) / posts)
				_kquad(u - 0.04, u + 0.04, deck, deck + 0.99, -0.215, frame)
		if face in [4, 3, 2]:
			var segments := 18 if face == 4 else (5 if face == 3 else 2)
			var span := _front_w / float(segments)
			kit_face(0.075)
			for k in segments:
				var x := k * span
				kit_edge_line(Vector2(x + 0.03, head + 0.08),
						Vector2(x + span - 0.03, head + 0.08), colours[(k + face) % colours.size()], 0.105)
			kit_face(0.17)
			if face == 4:
				kit_letters("DOM KULTURY ŚRÓDMIEŚCIE", _front_w * 0.56,
						head + 0.29, 0.84, frame)
			elif face == 3:
				kit_letters("DKŚ", _front_w * 0.44, head + 0.29, 0.84, frame)
		kit_face(0.0)


## Pale paper in slim frames. The original geometric prints read at the driving zoom.
func _aleje2_exhibition_poster(u: float, y: float, index: int, frame: Color) -> void:
	var paper: Array[Color] = [Color("#e8dec7"), Color("#bbb8c4"), Color("#d7c3a6")]
	var ink: Array[Color] = [Color("#547c87"), Color("#a5525c"), Color("#b67a43")]
	var swatch := index % paper.size()
	_kquad(u - 0.58, u + 0.58, y, y + 1.31, 0.085, frame)
	_kquad(u - 0.51, u + 0.51, y + 0.07, y + 1.24, 0.11, paper[swatch])
	var slant := -1.0 if index % 2 == 0 else 1.0
	var left := _w(u - 0.40, 0.135)
	var right := _w(u + 0.40, 0.135)
	var peak := _w(u + slant * 0.22, 0.135)
	var uv := Vector2(-1.0, -1.0)
	_tri(Vector3(left.x, y + 0.23, left.y), Vector3(right.x, y + 0.38, right.y),
			Vector3(peak.x, y + 1.12, peak.y), Vector3(_b.x, 0.0, _b.y), ink[swatch],
			uv, uv, uv, -1.0, false)


func _aleje2_smolna(slab: PackedVector2Array, floor: float, roof: float) -> void:
	var north := Vector2(ALEJE6_A.y, -ALEJE6_A.x)
	var rows := [floor + 1.78, floor + 5.08, floor + 8.37, floor + 11.67, floor + 14.97,
			floor + 18.27, floor + 21.57]
	kit_front_out(slab[1], slab[0], north)
	kit_flat(6.0, true)
	kit_night("flats_warm")
	kit_joints(0.08, _front_w - 0.08, floor + 6.76, roof - 0.32, 4.15, 3.30, ALEJE2_STONE)
	var group := kit_rhythm(0.24, _front_w - 0.24, [-0.55, 1.2, 1.16, 1.14, -0.72,
			1.15, 1.15, 1.14, -0.8, 1.13, 1.2, 1.16, -0.36])
	var piers := [group[2] + 2.32, group[5] + 2.32]
	kit_panes(group, rows.slice(1), 1.8, 1.44, ALEJE2_GLASS, 0.095)
	kit_panes([group[1], group[2], group[3], group[4], group[5], group[7], group[8]],
			[rows[0]], 1.73, 1.25, ALEJE2_GLASS, 0.095)
	for u: float in piers:
		_kbox(u - 1.22, u + 1.22, -0.07, 0.69, floor - 0.3, roof - 0.40, ALEJE2_STONE)
	kit_face(0.72)
	kit_stair_strip(piers[1], floor + 4.2, roof - 0.85, 0.32, ALEJE2_TRIM,
			Color("#d7e8ff"), 3.25, true)
	for door: float in [group[0], piers[1], group[6]]:
		var pier_entry := is_equal_approx(door, piers[1])
		var face := 0.69 if pier_entry else 0.0
		var hw := 1.42 if pier_entry else 1.60
		var ground := _ground_under(PackedVector2Array([_w(door, 0.8), _w(door, 1.75)]))
		var sill := ground + 0.94
		kit_face(face)
		kit_door(door, sill, 2.33, 0.68, ALEJE2_STONE.lightened(0.1), Color("#51443f"))
		var lip := 1.15 if pier_entry else 0.94
		var stone := ALEJE2_STONE.darkened(0.23)
		_kbox(door - hw, door + hw, -0.04, lip, ground - 0.36, sill, stone)
		# The flight occupies one end of the landing, leaving the basement grille exposed.
		var step_left := door - hw
		var step_right := step_left + (1.38 if pier_entry else 1.07)
		for step in 3:
			var tread := lip + 0.78 - 0.26 * step
			_kbox(step_left, step_right, tread - 0.27, tread, ground - 0.16,
					ground + 0.235 * (step + 1), stone)
		var grille := Color("#24282a")
		var left := step_right + 0.13
		var right := door + hw - 0.22
		_kquad(left, right, ground + 0.12, sill - 0.16, lip + 0.035, grille)
		for division in 4:
			var u := lerpf(left, right, float(division + 1) / 5.0)
			_kquad(u - 0.018, u + 0.018, ground + 0.12, sill - 0.16, lip + 0.065, grille.lightened(0.15))
		_collide(PackedVector2Array([_w(door - hw, 0.0), _w(door - hw, lip + 0.78),
			_w(step_right, lip + 0.78), _w(step_right, lip),
			_w(door + hw, lip), _w(door + hw, 0.0)]), false)
	kit_face(0.0)
	kit_ledge(0.05, _front_w - 0.05, floor + 3.75, 0.25, ALEJE2_STONE.darkened(0.2), 0.09)
	for edge: int in [1, 2]:
		kit_front_out(slab[edge], slab[edge + 1], -ALEJE6_A if edge == 1 else north)
		kit_panes(kit_rhythm(0.15, _front_w - 0.15, [1, 1, -0.65]), rows.slice(2),
				1.35, 1.43, ALEJE2_GLASS, 0.075)


func _aleje4_south(block: PackedVector2Array, floor: float, eave: float, cols: Array[float]) -> void:
	kit_front_out(block[9], block[8], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	kit_flat(6.0, true)  # Profile: flats_warm
	kit_night("flats_warm")
	var rail := Color("#42474b")
	var rows := [floor + 4.05, floor + 7.13, floor + 10.21, floor + 13.29, floor + 16.37, floor + 19.45]
	kit_face(-ALEJE4_LOGGIA)
	for u: float in [cols.front(), cols.back()]:
		kit_casements([u], rows, 2.26, 1.25, ALEJE2_TRIM, ALEJE2_GLASS, Bars.THIRDS, false)
		for y: float in rows:
			_aleje_loggia_rail(u, 1.80, y - 0.18, 0.15, rail, ALEJE2_PLASTER.darkened(0.12))
		_kbox(u - 1.86, u + 1.86, -ALEJE4_LOGGIA - 0.05, 0.08, eave - 0.34, eave - 0.04,
				ALEJE2_PLASTER)
	kit_face(0.0)
	kit_casements(cols.slice(1, -1), rows, 1.56, 0.98, ALEJE2_TRIM, ALEJE2_GLASS, Bars.MULLION)
	for u: float in cols.slice(1, -1):
		kit_balcony_run(u - 1.14, u + 1.14, rows[0] - 0.17, Rail.PICKETS, rail, ALEJE2_PLASTER, 0.54)
	kit_balcony_run(cols[2] - 1.33, cols[4] + 1.33, rows[-1] - 0.26, Rail.PICKETS,
			rail, ALEJE2_PLASTER, 1.02, ALEJE2_PLASTER)
	kit_casements([cols[0], cols[1], cols[4], cols[5], cols[6]], [floor + 1.54], 1.49, 1.03,
			ALEJE2_TRIM, ALEJE2_GLASS, Bars.THIRDS)
	kit_shade(0.1, _front_w - 0.1, eave - 0.04, 0.18, ALEJE2_PLASTER)
	kit_ledge(0.03, _front_w - 0.03, floor + 3.2, 0.27, ALEJE2_PLASTER.darkened(0.18), 0.13)
	_aleje4_lobby(cols[3], floor)
	_aleje4_pub(cols[2], floor)
	_aleje4_pub_terrace(cols[0], cols[1], cols[2])


## The lobby transom is wider than its paired doors, with the address on the glass.
func _aleje4_lobby(u: float, floor: float) -> void:
	var ground := _ground_under(_rect(u, -0.45, 1.18, 0.70))
	var frame := Color("#353d40")
	var glass := Color("#7d888b")
	var transom_base := floor + 1.97
	var transom_top := floor + 2.65
	var sign_y := floor + 2.24
	kit_face(-ALEJE4_ENTRY)
	kit_curtain_grid(u - 1.21, u + 1.21, [ground + 0.08, floor + 0.73, transom_base], 1,
			glass, frame, [Vector2i(0, 1)], M_PAVILION, 0.13, 0.12)
	kit_curtain_grid(u - 1.21, u + 1.21, [transom_base, transom_top], 1,
			Color("#cfcdc3"), frame, [Vector2i.ZERO], M_PAVILION + 0.90625, 0.13, 0.12)
	kit_curtain_grid(u - 1.21, u + 1.21, [transom_top, floor + 3.19], 1,
			glass, frame, [Vector2i.ZERO], M_PAVILION, 0.13, 0.12)
	_kquad(u - 0.036, u + 0.036, ground + 0.08, transom_base, -ALEJE4_ENTRY + 0.085, frame)
	_kquad(u - 0.19, u + 0.19, floor + 1.03, floor + 1.08, -ALEJE4_ENTRY + 0.12, Color("#b5ac8f"))
	kit_face(-ALEJE4_ENTRY + 0.052)
	kit_letters("SMOLNA 11", u, sign_y, 0.26, Color("#49443e"))
	kit_face(0.0)


## An awning of black slats above the pub recess, with the sign on its fascia.
func _aleje4_pub(u: float, floor: float) -> void:
	var grade := _ground_under(_rect(u, 0.35, ALEJE4_PUB_HALF, 1.50))
	var roof_head := floor + 2.31
	var dark := Color("#293139")
	var span := ALEJE4_PUB_HALF + 0.14
	_kquad(u - ALEJE4_PUB_HALF, u + ALEJE4_PUB_HALF, roof_head - 0.04, floor + 3.2,
			0.0, ALEJE2_PLASTER)
	kit_casement(u, roof_head + 0.13, 0.57, 1.04, ALEJE2_TRIM, ALEJE2_GLASS, Bars.THIRDS)
	for slat in 6:
		var back := 0.08 + slat * 0.18
		var front := back + 0.18
		var top := roof_head - slat * 0.06
		_cap(_rect(u, (back + front) * 0.5, span, 0.09), top, dark.lightened(slat * 0.015))
		_kquad(u - span, u + span, top - 0.06, top, front, dark.darkened(0.30))
	var lip := 1.16
	var sign_top := roof_head - 0.36
	var sign_base := sign_top - 0.38
	_kquad(u - span, u + span, sign_base, sign_top, lip, Color("#201d1a"))
	for y: float in [sign_base + 0.023, sign_top - 0.023]:
		_kquad(u - span + 0.026, u + span - 0.026, y - 0.014, y + 0.014, lip + 0.025, Color("#b48d57"))
	kit_face(lip + 0.022)
	kit_letters("SZMARAGD PUB", u, sign_base + 0.055, 0.267, ALEJE4_PUB_GOLD, M_LAMP)
	kit_edge_line(Vector2(u - 0.19, sign_base - 0.055), Vector2(u + 0.19, sign_base - 0.055),
			Color("#ffe2bc"), 0.052)
	kit_face(-ALEJE4_ENTRY)
	kit_door(u, grade + 0.10, sign_base - grade - 0.15, 0.83, Color("#302b24"), Color("#303638"))
	kit_face(0.0)
	_aleje4_pub_steps(u, grade)


## The outer landing is raised locally so the descent stays visible above the shared pavement.
func _aleje4_pub_steps(u: float, grade: float) -> void:
	var half := ALEJE4_PUB_HALF - 0.06
	var tread := Color("#6d6159")
	var nose := Color("#9a8a7d")
	var rise := 0.075
	var bottom := -ALEJE4_ENTRY + 0.03
	var v := bottom
	for step in 5:
		var length := 0.48 if step < 4 else 0.57
		var y := grade + 0.10 + step * rise
		_cap(_rect(u, v + 0.045, half, 0.045), y, nose)
		var start := v + 0.09
		var end := v + length
		_cap(_rect(u, (start + end) * 0.5, half, (end - start) * 0.5), y, tread)
		if step > 0:
			_wall(_w(u + half, v), _w(u - half, v), y - rise, y, -_b, tread.darkened(0.30))
		v += length
	var near_left := _w(u - half, v + 1.15)
	var near_right := _w(u + half, v + 1.15)
	var a := Vector3(near_left.x, map.terrain_height(near_left.x, near_left.y) + 0.09, near_left.y)
	var b := Vector3(near_right.x, map.terrain_height(near_right.x, near_right.y) + 0.09, near_right.y)
	var c := _aleje4_point(u + half, v, grade + 0.10 + 4 * rise)
	var d := _aleje4_point(u - half, v, grade + 0.10 + 4 * rise)
	_quad(a, b, c, d, (b - a).cross(d - a).normalized(), Color("#746e67"))


## One lean terrace assembly on the western half of the avenue facade.
func _aleje4_pub_terrace(west: float, next: float, u: float) -> void:
	var was_roof := _no_roof
	_no_roof = true
	var canvas := Color("#f2ece0")
	for umbrella: float in [west + 0.23, next - 0.15]:
		var v := 2.23
		var ground := _ground_under(_rect(umbrella, v, 0.1, 0.1))
		var ring := _rect(umbrella, v, 1.51, 1.45)
		_beam(_aleje4_point(umbrella, v, ground), _aleje4_point(umbrella, v, ground + 2.63),
				0.085, PAL_TIMBER, false)
		_pyramid(ring, ground + 2.22, ground + 2.69, canvas)
		for edge in ring.size():
			var a := ring[edge]
			var b := ring[(edge + 1) % ring.size()]
			_wall(a, b, ground + 2.08, ground + 2.22, _out(ring, a, b), canvas.darkened(0.12))
	var plant := u + 1.89
	var planter := _rect(plant, 0.87, 0.43, 1.15)
	var soil := _ground_under(planter) + 0.86
	_prism(planter, soil - 1.03, soil, Color("#8a5140"), Color("#554338"), M_STONE, M_STONE)
	for row in 5:
		var y := soil - 0.13 - 0.14 * row
		_kquad(plant - 0.43, plant + 0.43, y, y + 0.018, 2.044, Color("#bea692"))
		_wall(_w(plant - 0.454, 2.02), _w(plant - 0.454, 0.05), y, y + 0.018, -_a,
				Color("#b49d89"))
		if row > 0:
			var joint := plant + (0.10 if row % 2 == 0 else -0.10)
			_kquad(joint - 0.009, joint + 0.009, y + 0.018, y + 0.14, 2.044, Color("#bea692"))
	_collide_span(planter, soil - 1.03, soil)
	var base := _circle(_w(plant, 0.82), 0.38, 7)
	var crown := _circle(_w(plant - 0.10, 0.78), 0.71, 7)
	var tip := _circle(_w(plant - 0.22, 0.74), 0.40, 7)
	_frustum(base, soil, crown, soil + 0.62, Color("#385035"), Color.TRANSPARENT)
	_frustum(crown, soil + 0.62, tip, soil + 1.40, Color("#516b44"), Color.TRANSPARENT)
	_pyramid(tip, soil + 1.40, soil + 1.69, Color("#668258"))
	for chair: float in [u + 1.94, u + 2.65]:
		_aleje4_pub_chair(chair, 2.72)
	var board := u - 1.91
	var y := _ground_under(_rect(board, 2.06, 0.29, 0.22))
	var top := y + 0.82
	_two_sided(_aleje4_point(board - 0.30, 2.29, y), _aleje4_point(board + 0.30, 2.29, y),
			_aleje4_point(board + 0.30, 2.07, top), _aleje4_point(board - 0.30, 2.07, top), PAL_OAK)
	_two_sided(_aleje4_point(board - 0.26, 2.272, y + 0.12), _aleje4_point(board + 0.26, 2.272, y + 0.12),
			_aleje4_point(board + 0.26, 2.103, top - 0.04), _aleje4_point(board - 0.26, 2.103, top - 0.04),
			Color("#282c2b"))
	for row in 3:
		var line := top - 0.20 - row * 0.13
		_kquad(board - 0.19, board + 0.17 - row * 0.035, line, line + 0.016, 2.166 + row * 0.035, canvas)
	_no_roof = was_roof


## Three stripes of canvas on an X-shaped timber frame.
func _aleje4_pub_chair(u: float, v: float) -> void:
	var y := _ground_under(_rect(u, v, 0.30, 0.49))
	var wood := Color("#ac784c")
	for side: float in [u - 0.31, u + 0.31]:
		_two_sided(_aleje4_point(side, v + 0.44, y), _aleje4_point(side, v + 0.51, y),
				_aleje4_point(side, v - 0.48, y + 0.94), _aleje4_point(side, v - 0.55, y + 0.88), wood)
		_two_sided(_aleje4_point(side, v - 0.50, y), _aleje4_point(side, v - 0.42, y),
				_aleje4_point(side, v + 0.44, y + 0.47), _aleje4_point(side, v + 0.41, y + 0.53), wood)
	for stripe in 3:
		var a := u - 0.27 + stripe * 0.18
		var b := a + 0.18
		var cloth := Color("#ece1c4") if stripe == 1 else Color("#6d2f35")
		_two_sided(_aleje4_point(a, v + 0.41, y + 0.47), _aleje4_point(b, v + 0.41, y + 0.47),
				_aleje4_point(b, v - 0.03, y + 0.28), _aleje4_point(a, v - 0.03, y + 0.28), cloth)
		_two_sided(_aleje4_point(a, v - 0.03, y + 0.28), _aleje4_point(b, v - 0.03, y + 0.28),
				_aleje4_point(b, v - 0.49, y + 0.87), _aleje4_point(a, v - 0.49, y + 0.87), cloth)


func _aleje4_point(u: float, v: float, y: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


func _aleje4_smolna(block: PackedVector2Array, upper: PackedVector2Array, floor: float,
		rear_eave: float, eave: float) -> void:
	var north := Vector2(ALEJE6_A.y, -ALEJE6_A.x)
	var rows := [floor + 4.65, floor + 7.72, floor + 10.80]
	for edge: int in [0, 1, 2, 4, 5, 6]:
		var a := block[edge]
		var b := block[edge + 1]
		kit_front_out(a, b, _out(block, a, b))
		kit_flat(6.0, true)
		kit_night("flats_warm")
		if edge == 0 or edge == 6:
			kit_panes(kit_rhythm(0.72, _front_w - 0.72, [1.12, 1, 1.12]), rows, 1.76, 1.30,
					ALEJE2_GLASS, 0.077)
			var ground := _ground_under(PackedVector2Array([a, b]))
			kit_curtain_grid(0.60, _front_w - 0.60, [ground + 0.24, ground + 2.25, ground + 2.98],
					3 if edge == 0 else 2, Color("#283944"), ALEJE2_FRAME, [], M_PAVILION, 0.20, 0.13)
			kit_ledge(0.16, _front_w - 0.16, ground + 3.03, 0.35, ALEJE2_GREY.lightened(0.12), 0.11)
		elif edge in [1, 5]:
			kit_panes([_front_w * 0.52], rows, 1.02, 1.28, ALEJE2_GLASS, 0.077)
	for edge: int in [0, 4]:
		kit_front_out(upper[edge], upper[edge + 1], north)
		kit_flat(6.0, true)
		kit_night("flats_warm")
		kit_panes(kit_rhythm(0.66, _front_w - 0.66, [1.12, 1, 1.12]),
				[floor + 14.04, floor + 17.12, floor + 20.2], 1.65, 1.29, ALEJE2_GLASS, 0.077)
	kit_front_out(block[3], block[4], north)
	kit_stair_strip(_front_w * 0.5, floor + 3.35, rear_eave, 0.40,
			ALEJE2_TRIM, Color("#d7e8ff"), 3.05, true)
	kit_stair_strip(_front_w * 0.5, rear_eave + 0.035, eave + 0.94, 0.40,
			ALEJE2_TRIM, Color("#d7e8ff"), 3.05, true)
	var ground := _ground_under(PackedVector2Array([block[3], block[4]]))
	var gate := Color("#303136")
	var mid := _front_w * 0.5
	kit_gateway(mid, ground + 0.10, 2.68, 0.94, ALEJE2_PLASTER.darkened(0.16), false)
	kit_face(0.09)
	kit_curtain_grid(mid - 0.80, mid + 0.80, [ground + 0.28, ground + 2.56], 2,
			Color("#272e33"), gate, [], M_PAVILION, 0.11, 0.19)
	for k in range(-7, 8):
		var u := mid + k * 0.15
		_kquad(u - 0.023, u + 0.023, ground + 0.11, ground + 2.48, 0.23, gate)
	for y: float in [ground + 0.18, ground + 1.13, ground + 2.43]:
		_kquad(mid - 1.12, mid + 1.12, y, y + 0.065, 0.255, gate)


func _aleje4a_south(block: PackedVector2Array, floor: float, eave: float, cols: Array[float],
		gallery: Vector2, gallery_floor: float) -> void:
	kit_front_out(block[7], block[6], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	kit_flat(6.0, true)  # Profile: flats_warm
	kit_night("flats_warm")
	var rows := [floor + 4.2, floor + 7.1, floor + 10.0, floor + 12.9, floor + 15.8, floor + 18.7]
	var rail := Color("#4b4d4b")
	kit_joints(0.1, _front_w - 0.1, floor + 3.51, gallery_floor - 0.10, 1.64, 0.74, ALEJE2_GREY)
	kit_face(0.038)
	kit_casements([cols[0], cols[4]], rows, 1.53, 1.24, ALEJE2_TRIM, ALEJE2_GLASS, Bars.THIRDS)
	kit_casements(cols.slice(1, 4), rows.slice(0, -1), 1.78, 0.91, ALEJE2_TRIM, ALEJE2_GLASS, Bars.MULLION, false)
	for c: int in [1, 2, 3]:
		for n in range(rows.size() - 1):
			var u := cols[c]
			kit_balcony_run(u - 1.19, u + 1.19, rows[n] - 0.32, Rail.SOLID if n % 3 == 1 else Rail.SCREEN,
					rail, ALEJE2_GREY.darkened(0.19), 0.77, ALEJE2_GREY)
	kit_face(-ALEJE4A_GALLERY)
	kit_casements(cols.slice(1, 4), [gallery_floor + 0.38], 1.95, 0.91,
			ALEJE2_TRIM, ALEJE2_GLASS, Bars.MULLION, false)
	kit_balcony_run(gallery.x + 0.045, gallery.y - 0.045, gallery_floor + 0.075,
			Rail.PICKETS, rail, ALEJE2_GREY.darkened(0.24), ALEJE4A_GALLERY - 0.13)
	_kbox(gallery.x - 0.025, gallery.y + 0.025, -ALEJE4A_GALLERY - 0.035, 0.11,
			eave - 0.31, eave - 0.035, ALEJE2_GREY.darkened(0.14))
	kit_face(0.0)
	kit_shade(0.08, _front_w - 0.08, eave - 0.24, 0.21, ALEJE2_GREY)
	var g := _ground_under(PackedVector2Array([block[7], block[6]]))
	kit_curtain_grid(0.18, _front_w - 0.18, [g + 0.32, g + 2.61], 7,
			Color("#303840"), ALEJE2_FRAME, [], M_PAVILION, 0.32)
	kit_ledge(0.04, _front_w - 0.04, g + 2.61, 0.67, ALEJE2_FRAME, 0.32)
	_g = g
	kit_lobby(cols[1] - 0.47, cols[1] + 0.47, 2.23, Color("#ffe2bd"))
	kit_face(0.15)
	kit_door(cols[3] + 0.28, g + 0.13, 2.37, 0.59, Color("#433c3c"), Color("#72473e"))


func _aleje4a_smolna(block: PackedVector2Array, floor: float, eave: float) -> void:
	var rows := [floor + 4.2, floor + 7.1, floor + 10.0, floor + 12.9, floor + 15.8, floor + 18.7]
	for edge: int in 5:
		var a := block[edge]
		var b := block[edge + 1]
		kit_front_out(a, b, _out(block, a, b))
		kit_flat(6.0, true)
		kit_night("flats_warm")
		if edge in [1, 3]:
			continue
		var g := _ground_under(PackedVector2Array([a, b]))
		if edge == 2:
			kit_panes([_front_w * 0.23, _front_w * 0.75], rows, 1.65, 1.40, ALEJE2_GLASS)
			kit_stair_strip(_front_w * 0.5, floor + 3.37, eave - 0.64, 0.37,
					ALEJE2_TRIM, Color("#d7e8ff"), 2.90, true)
			var u := _front_w * 0.5
			kit_door(u, g + 0.35, 2.32, 0.61, ALEJE2_GREY.lightened(0.13), Color("#453b37"))
			_kbox(u - 0.88, u + 0.88, -0.03, 0.48, g - 0.22, g + 0.35, ALEJE2_GREY.darkened(0.19))
			_kbox(u - 0.88, u + 0.88, 0.45, 0.78, g - 0.15, g + 0.17, ALEJE2_GREY.darkened(0.19))
		else:
			kit_panes([_front_w * 0.48], rows, 1.84, 1.51, ALEJE2_GLASS)
			for y: float in rows:
				kit_balcony_run(_front_w * 0.13, _front_w * 0.86, y - 0.26, Rail.SCREEN,
						Color("#4f5355"), ALEJE2_GREY.darkened(0.2), 0.76, ALEJE2_GREY)
			var left := 0.12
			var right := _front_w - 0.12
			var front := 1.65
			var shop_ground := _ground_under(PackedVector2Array([_w(left, front), _w(right, front)]))
			var head := shop_ground + 3.13
			_kbox(left, right, -0.05, front, shop_ground - 0.44, head, ALEJE2_GREY.darkened(0.15))
			kit_face(front)
			kit_curtain_grid(left + 0.19, right - 0.19, [shop_ground + 0.19, head - 0.25], 2,
					Color("#28343d"), Color("#493d39"), [], M_PAVILION, 0.20)
			kit_ledge(left - 0.06, right + 0.06, head - 0.26, 0.32, ALEJE2_GREY.darkened(0.30), 0.13)
			_collide(PackedVector2Array([_w(left, 0.0), _w(left, front), _w(right, front), _w(right, 0.0)]),
					false)


func _aleje_house_dormer(u: float, v: float, width: float, y: float, panes: int, roof: Color) -> void:
	_aleje6_frame()
	var dormer := _rect(u, v, width * 0.5, 0.72)
	_prism(dormer, y - 0.34, y + 0.97, roof.darkened(0.2), roof, M_STONE, M_STONE)
	kit_front_out(dormer[3], dormer[2], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	kit_ribbon(0.20, _front_w - 0.20, y + 0.085, 0.67, (_front_w - 0.4) / panes,
			ALEJE2_TRIM.darkened(0.1), ALEJE2_GLASS)


# --- SOWA CLUB and the Aleje 6 end block ----------------------------------------------------
# The OSM commercial ring encloses both sites. The seam follows the western LoD2 wall of No. 6.
const ALEJE6_O := Vector2(-78.3, 150.6)
const ALEJE6_A := Vector2(0.929, -0.370)
const ALEJE6_SEAM := 36.85
const SOWA_HALL := Rect2(0.0, 0.0, 23.0, 16.67)
const SOWA_UPPER := Rect2(0.0, 6.4, 23.0, 10.27)
const SOWA_REAR := Rect2(7.0, -5.4, 16.0, 5.4)
const SOWA_LINK := Rect2(23.0, -5.4, ALEJE6_SEAM - 23.0, 22.7)
const SOWA_ANNEX := Rect2(-6.6, 3.96, 6.6, 12.71)
const SOWA_ENTRY := Rect2(-6.6, 3.96, 6.6, 5.7)
const SOWA_STONE := Color("#a5a096")
const SOWA_CREAM := Color("#d6d3c9")
const SOWA_GREEN := Color("#526f61")
const SOWA_REAR_ROOF := Color("#617970")
const SOWA_DARK_ROOF := Color("#4b4d53")
const SOWA_GLASS := Color("#4b687a")
const SOWA_FRAME := Color("#21292e")
const ALEJE6_WALL := Color("#d6d2c6")
const ALEJE6_ROOF := Color("#535357")
const ALEJE6_TOP := 26.3
const ALEJE6_EAVE := 24.95
const SOWA_PINK := Color("#e23cf5")
const SOWA_RED := Color("#ff441e")
const SOWA_BLUE := Color("#428eff")
const SOWA_TUBE := Color("#9ccaff")
const ALEJE6_FRAME := Color("#f2efe6")
const ALEJE6_RAIL := Color("#51585d")
const ALEJE6_GLASS := Color("#5f7181")
const ALEJE6_STREET_STONE := Color("#aeada7")
const ALEJE6_CLUB_BLACK := Color("#202127")
const ALEJE6_CLUB_BLUE := Color("#123f93")
const ALEJE6_CLUB_RED := Color("#cb262d")
const ALEJE6_DOOR_U := 6.2
## How far past the door's apron the pavement wordmark is cast, onto the lawn.
const ALEJE6_CAST := 3.6


func _aleje6_frame() -> void:
	_o = ALEJE6_O
	_a = ALEJE6_A.normalized()
	_b = Vector2(-_a.y, _a.x)


func _find_sowa() -> void:
	var outline := _outline_at(Vector2(-55.2, 145.6))
	if outline.is_empty():
		return
	var annex := _outline_at(Vector2(-77.55, 161.4))
	_aleje6_frame()
	var west := Geometry2D.intersect_polygons(outline, _lrect(Rect2(-10, -10, ALEJE6_SEAM + 10, 35)))
	if not annex.is_empty():
		west.append(annex)
	_add_site("sowa", west)
	_find_jerozolimskie6(outline)


func _find_jerozolimskie6(outline: PackedVector2Array) -> void:
	var east := Geometry2D.intersect_polygons(outline, _lrect(Rect2(ALEJE6_SEAM, -10, 20, 35)))
	_add_site("jerozolimskie6", east)


func _build_sowa(_site: Dictionary) -> void:
	_aleje6_frame()
	var hall := _lrect(SOWA_HALL)
	var upper := _lrect(SOWA_UPPER)
	var rear := _lrect(SOWA_REAR)
	var annex := _lrect(SOWA_ANNEX)
	var entry := _lrect(SOWA_ENTRY)
	var link := _lrect(SOWA_LINK)
	var f := _ground_under(hall)
	var a := _ground_under(annex)
	var l := _ground_under(link)
	_prism(hall, f - 0.55, f + 3.65, SOWA_STONE, SOWA_STONE, M_STONE, M_STONE)
	_prism(hall, f + 3.65, f + 7.9, SOWA_CREAM, SOWA_REAR_ROOF, M_STONE, M_STONE)
	_prism(rear, _ground_under(rear) - 0.55, f + 7.9, SOWA_CREAM, SOWA_REAR_ROOF, M_STONE, M_STONE)
	_prism(upper, f + 7.9, f + 9.55, SOWA_CREAM, SOWA_GREEN, M_STONE, M_STONE)
	_prism(annex, a - 0.55, a + 3.85, SOWA_CREAM, SOWA_DARK_ROOF, M_STONE, M_STONE)
	_prism(entry, a + 3.85, a + 8.5, SOWA_CREAM, SOWA_CREAM.darkened(0.2), M_STONE, M_STONE)
	# The dark retaining stone also keeps the existing curb lamp's wash below the glass.
	_prism(link, l - 0.55, l + 2.8, Color("#827e73"), Color(0, 0, 0, 0), M_STONE, M_STONE)
	_prism(link, l + 2.8, l + 5.45, SOWA_CREAM, SOWA_DARK_ROOF, M_STONE, M_STONE)
	_lbox(29.9, 13.3, 6.9, 3.95, l + 5.45, l + 5.8, SOWA_STONE, M_STONE, SOWA_GREEN)
	_collide(_lpoly([[ALEJE6_SEAM, -5.4], [7.0, -5.4], [7.0, 0.0], [0.0, 0.0], [0.0, 3.96],
			[-6.6, 3.96], [-6.6, 16.67], [23.0, 16.67], [23.0, 17.3], [ALEJE6_SEAM, 17.3]]), false)
	kit_ledge_ring(hall, f + 0.75, 0.22, SOWA_STONE.darkened(0.24), 0.045)
	_sowa_hall(hall, upper, f)
	_sowa_entrance(annex, entry, a)
	_sowa_link(link, l)
	_sowa_roofs_and_plinth(f, l)


func _build_jerozolimskie6(_site: Dictionary) -> void:
	_aleje6_frame()
	var block := _lpoly([[ALEJE6_SEAM, -1.7], [49.43, -1.7], [49.65, 13.62], [ALEJE6_SEAM, 13.62]])
	var podium := _lpoly([[ALEJE6_SEAM, -5.4], [49.42, -5.9], [49.65, 17.38], [ALEJE6_SEAM, 17.3]])
	var g := _ground_under(block)
	var p := _ground_under(podium)
	_g = g
	_prism(podium, p - 0.55, g + 3.2, ALEJE6_WALL, ALEJE6_ROOF, M_STONE, M_STONE)
	var keep := _mode
	_mode = M_STONE
	for i in block.size():
		var a := block[i]
		var b := block[(i + 1) % block.size()]
		if i == 2:
			kit_flood(FLOOD_RED)
		_wall(a, b, g + 3.2, g + ALEJE6_EAVE, _out(block, a, b),
				ALEJE6_STREET_STONE if i == 2 else ALEJE6_WALL)
		_flood = false
	_mode = keep
	# Sample the grade halfway along each street wall. The west edge meets the link.
	_collide(PackedVector2Array([podium[0], podium[0].lerp(podium[1], 0.5), podium[1],
			podium[2], podium[2].lerp(podium[3], 0.5), podium[3]]), false)
	_aleje6_facade(block, podium, g, p)
	_aleje6_roof(block, g)


func _sowa_hall(hall: PackedVector2Array, upper: PackedVector2Array, f: float) -> void:
	var west := -ALEJE6_A
	var south := Vector2(-ALEJE6_A.y, ALEJE6_A.x)
	_g = f
	kit_front_out(hall[2], hall[3], south)
	kit_flat(0.0)  # Profile: glass_lantern
	kit_night("glass_lantern")
	var transom := f + 6.59
	var sill := f + 3.76
	var cuts := [f + 3.76, transom, f + 9.42]
	var mullions := Color("#13191d")
	# Fourteen full bays, with a narrow final pane where the hall meets the link.
	kit_curtain_grid(0.0, 22.28, cuts, 14, SOWA_GLASS, mullions, [], M_CLUB_GLASS, 0.22, 0.24, true)
	kit_curtain_grid(22.28, 23.0, cuts, 1, SOWA_GLASS, mullions, [], M_CLUB_GLASS, 0.22, 0.24, true)
	kit_curtain_grid(0.0, 23.0, [f + 2.1, f + 3.65], 13, SOWA_GLASS.darkened(0.3),
			SOWA_FRAME, [], M_CLUB_GLASS, 0.084, 0.11, true)
	kit_shade(0.0, 23.0, f + 3.72, 0.07, SOWA_STONE)
	kit_edge_line(Vector2(0, f + 9.48), Vector2(23, f + 9.48), SOWA_PINK, 0.19)
	# Night photo 2020-06-22: the neon frames the glazing as two rectangles (roof, sill and three posts).
	kit_edge_line(Vector2(0, sill), Vector2(23, sill), SOWA_PINK, 0.14)
	kit_edge_line(Vector2(0, transom), Vector2(23, transom), SOWA_PINK.darkened(0.2), 0.09, M_NIGHT_LAMP)
	kit_scalloped_line(0.22, 22.78, f + 9.21, 12, SOWA_PINK)
	for u: float in [0.08, 11.14, 22.92]:
		# The posts stop short of the two rails: lines crossing at one depth flicker.
		kit_edge_line(Vector2(u, sill + 0.07), Vector2(u, f + 9.385), SOWA_PINK, 0.14)
	# Stand the word above the west quarter, on an open rail above the roof.
	_kbox(0.38, 5.73, -0.47, -0.35, f + 10.91, f + 11.02, SOWA_FRAME)
	for u: float in [0.63, 3.05, 5.48]:
		_kbox(u - 0.035, u + 0.035, -0.48, -0.36, f + 9.55, f + 11.68, SOWA_FRAME)
	kit_face(-0.32)
	kit_letters("SOWA", 3.05, f + 11.02, 1.61, SOWA_RED, M_LAMP, true)
	_kquad(5.64, 11.27, f + 10.93, f + 12.49, -0.35, Color("#111421"), M_NIGHT_LAMP)
	kit_letters("CLUB", 8.45, f + 11.02, 1.44, SOWA_BLUE, M_NIGHT_LAMP)
	kit_front_out(upper[0], upper[3], west)
	kit_curtain_grid(0.0, _front_w, [f + 3.76, f + 6.15, f + 9.42], 7, SOWA_GLASS, SOWA_FRAME,
			[], M_CLUB_GLASS, 0.084, 0.11, true)
	_sowa_return_edges(sill, f + 9.48)
	_kbox(5.15, 9.8, -0.28, -0.17, f + 9.93, f + 10.04, SOWA_FRAME)
	for u: float in [5.3, 9.65]:
		_kbox(u - 0.035, u + 0.035, -0.28, -0.17, f + 9.55, f + 10.53, SOWA_FRAME)
	kit_face(-0.14)
	kit_letters("CLUB", 7.48, f + 10.05, 1.14, Color("#edf4ff"), M_LAMP + 0.5)
	kit_front_out(upper[1], upper[2], ALEJE6_A)
	kit_curtain_grid(0.0, _front_w, [f + 5.85, f + 7.4, f + 9.42], 6, SOWA_GLASS, SOWA_FRAME,
			[], M_CLUB_GLASS, 0.084, 0.11, true)
	_sowa_return_edges(f + 5.85, f + 9.48)
	# The north shoulder is solid below the roof strip.
	kit_front_out(upper[0], upper[1], -south)
	kit_edge_line(Vector2(0.04, f + 9.48), Vector2(_front_w - 0.04, f + 9.48),
			SOWA_PINK, 0.14, M_NIGHT_LAMP)


func _sowa_return_edges(sill: float, eave: float) -> void:
	kit_edge_line(Vector2(0, eave), Vector2(_front_w, eave), SOWA_PINK, 0.19)
	kit_edge_line(Vector2(0, sill), Vector2(_front_w, sill), SOWA_PINK, 0.14, M_NIGHT_LAMP)
	for u: float in [0.075, _front_w - 0.075]:
		kit_edge_line(Vector2(u, sill + 0.073), Vector2(u, eave - 0.098),
				SOWA_PINK, 0.14, M_NIGHT_LAMP)


func _sowa_entrance(annex: PackedVector2Array, entry: PackedVector2Array, a: float) -> void:
	_g = a
	kit_front_out(annex[0], annex[3], -ALEJE6_A)
	kit_door(3.1, a + 0.1, 2.7, 1.15, SOWA_FRAME, SOWA_GLASS.darkened(0.32))
	kit_canopy(3.1, a + 2.94, 2.44, 1.64, SOWA_CREAM, SOWA_CREAM)
	# The short rail starts beyond the door swing on the lawn side of the approach.
	var rail_ground := _ground_under(PackedVector2Array([_w(4.95, 1.28), _w(7.85, 1.28)]))
	for u: float in [4.95, 6.4, 7.85]:
		_kbox(u - 0.027, u + 0.027, 1.245, 1.315, rail_ground - 0.18, rail_ground + 0.86, SOWA_FRAME)
	for y: float in [rail_ground + 0.42, rail_ground + 0.88]:
		_kbox(4.89, 7.91, 1.25, 1.31, y - 0.03, y + 0.03, SOWA_FRAME)
	kit_curtain_grid(5.76, _front_w, [a + 0.72, a + 1.86, a + 3.0], 5,
			SOWA_GLASS.darkened(0.35), SOWA_FRAME)
	kit_shade(5.76, _front_w, a + 3.18, 0.15, SOWA_STONE)
	_kbox(0.35, 5.5, -0.25, -0.12, a + 8.74, a + 9.62, Color("#263441"))
	for u: float in [0.53, 5.3]:
		_kbox(u - 0.035, u + 0.035, -0.23, -0.15, a + 8.5, a + 9.55, SOWA_FRAME)
	kit_face(-0.09)
	kit_letters("CITY 25", 2.92, a + 8.93, 0.52, Color("#e7ae97"))
	kit_front_out(annex[2], annex[3], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	kit_curtain_grid(0.0, _front_w, [a + 0.72, a + 1.86, a + 3.0], 4,
			SOWA_GLASS.darkened(0.35), SOWA_FRAME)
	# The tower's sign faces the approach. The old small daytime plate stays on its lawn return.
	kit_front_out(entry[2], entry[3], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	_kquad(0.42, 6.18, a + 8.42, a + 10.06, 0.04, Color("#111421"), M_NIGHT_LAMP)
	kit_face(0.04)
	kit_letters("RESTAURANT", 3.3, a + 9.56, 0.42, SOWA_PINK, M_NIGHT_LAMP)
	kit_letters("CITY", 2.42, a + 8.56, 0.86, SOWA_TUBE, M_NIGHT_LAMP)
	kit_letters("25", 4.81, a + 8.56, 0.86, SOWA_RED, M_NIGHT_LAMP)
	kit_face(0.0)
	kit_edge_line(Vector2(0.44, a + 8.35), Vector2(6.16, a + 8.35), SOWA_PINK, 0.13, M_NIGHT_LAMP)
	for u: float in [0.48, 6.12]:
		kit_edge_line(Vector2(u, a + 4.0), Vector2(u, a + 8.27), SOWA_PINK, 0.11, M_NIGHT_LAMP)
	kit_letters("GRILL", 2.06, a + 7.55, 0.37, SOWA_RED, M_NIGHT_LAMP)
	kit_letters("BAR", 4.56, a + 7.14, 0.37, Color("#6bf1a4"), M_NIGHT_LAMP)
	kit_letters("MENU", 1.97, a + 6.85, 0.34, Color("#ffc975"), M_NIGHT_LAMP)
	_kquad(2.08, 4.52, a + 5.16, a + 6.47, 0.04, Color("#171d80"), M_NIGHT_LAMP)
	kit_face(0.035)
	kit_letters("PEPSZI", 3.3, a + 5.58, 0.4, SOWA_TUBE, M_NIGHT_LAMP)


func _sowa_link(link: PackedVector2Array, l: float) -> void:
	_g = l
	var south := Vector2(-ALEJE6_A.y, ALEJE6_A.x)
	kit_front_out(link[2], link[3], south)
	kit_curtain_grid(0.0, _front_w, [l + 2.8, l + 5.3], 8, SOWA_GLASS.darkened(0.28),
			SOWA_FRAME, [], M_CLUB_GLASS, 0.084, 0.11, true)
	kit_ledge(0.0, _front_w, l + 2.48, 0.23, SOWA_STONE, 0.15)
	var door := _front_w - 3.05
	kit_edge_line(Vector2(0.04, l + 5.3), Vector2(_front_w - 0.04, l + 5.3), SOWA_PINK, 0.16)
	kit_edge_line(Vector2(0.04, l + 2.8), Vector2(door - 1.16, l + 2.8), SOWA_PINK, 0.16)
	kit_edge_line(Vector2(door + 1.16, l + 2.8), Vector2(_front_w - 0.04, l + 2.8), SOWA_PINK, 0.16)
	for u: float in [0.075, _front_w - 0.075]:
		kit_edge_line(Vector2(u, l + 2.89), Vector2(u, l + 5.21), SOWA_PINK, 0.13, M_NIGHT_LAMP)
	var approach := _w(door, 0.3)
	var grade: float = map.terrain_height(approach.x, approach.y)
	kit_door(door, grade + 0.045, 2.62, 0.91, SOWA_FRAME, SOWA_GLASS.darkened(0.48))
	kit_raked_lattice_canopy(door - 0.65, grade + 2.82, 2.64, 2.95, Color("#516173"), SOWA_TUBE)
	# The diagonal sign is mounted to the front rib with a narrow raked fascia.
	kit_face(2.89)
	kit_edge_line(Vector2(door - 3.43, grade + 5.12), Vector2(door + 3.79, grade + 3.17),
			Color("#111421"), 0.73, M_NIGHT_LAMP)
	kit_face(3.02)
	kit_letters("SOWA", door - 2.19, grade + 4.45, 0.57, SOWA_RED, M_NIGHT_LAMP, false, -0.27)
	kit_letters("NIGHT CLUB", door + 1.43, grade + 3.47, 0.55, SOWA_BLUE, M_NIGHT_LAMP, false, -0.27)
	kit_face(0.055)
	var base := grade + 0.78
	kit_edge_line(Vector2(0.25, base), Vector2(door - 1.03, base), SOWA_PINK, 0.17, M_NIGHT_LAMP)
	kit_edge_line(Vector2(door + 1.03, base), Vector2(_front_w - 0.2, base), SOWA_PINK, 0.17, M_NIGHT_LAMP)
	kit_front_out(link[0], link[1], -south)
	var cols := kit_rhythm(1.0, 11.8, [1, 1, 1, -0.6, 1, 1, 1])
	kit_casements(cols, [l + 2.65], 1.44, 0.53, SOWA_FRAME, SOWA_GLASS.darkened(0.22),
			Bars.THIRDS, true, SOWA_STONE)
	kit_door(12.65, l + 0.1, 2.09, 0.62, SOWA_STONE, Color("#77796b"))
	kit_shade(0.0, _front_w, l + 5.42, 0.22, SOWA_CREAM)


func _sowa_roofs_and_plinth(f: float, l: float) -> void:
	_aleje6_frame()
	var coping := Color("#a9ae9e")
	# Low perimeter coping follows the two roof steps.
	for r: Rect2 in [Rect2(0.18, 6.62, 22.64, 9.82), Rect2(7.3, -5.14, 15.47, 11.26)]:
		var y := f + (9.55 if r.position.y > 0.0 else 7.9)
		_lbox(r.get_center().x, r.position.y, r.size.x * 0.5, 0.13, y, y + 0.31, coping)
		_lbox(r.get_center().x, r.end.y, r.size.x * 0.5, 0.13, y, y + 0.31, coping)
		for u: float in [r.position.x, r.end.x]:
			_lbox(u, r.get_center().y, 0.13, r.size.y * 0.5 - 0.13, y, y + 0.31, coping)
	var duct_wall := Color("#aaa99b")
	var duct_top := Color("#ced0c3")
	var duct := _lpoly([[2.96, 8.0], [16.8, 8.0], [16.8, 15.85], [16.16, 15.85],
			[16.16, 8.64], [3.6, 8.64], [3.6, 9.96], [2.96, 9.96]])
	_prism(duct, f + 9.55, f + 10.08, duct_wall, duct_top, M_STONE, M_STONE)
	var return_duct := _lpoly([[4.08, 10.04], [4.72, 10.04], [4.72, 11.52], [16.27, 11.52],
			[16.27, 12.16], [4.08, 12.16]])
	_prism(return_duct, f + 9.55, f + 9.95, duct_wall, duct_top, M_STONE, M_STONE)
	_lbox(3.55, 9.92, 1.04, 0.79, f + 9.55, f + 10.33, SOWA_CREAM)
	for u: float in [3.13, 3.93]:
		for v: float in [9.58, 10.26]:
			_lbox(u, v, 0.19, 0.18, f + 10.33, f + 10.56, SOWA_FRAME)
	_lbox(16.48, 15.54, 0.69, 0.5, f + 9.55, f + 10.22, SOWA_CREAM)
	for u: float in [16.13, 16.83]:
		_lbox(u, 15.55, 0.15, 0.22, f + 10.22, f + 10.43, SOWA_FRAME)
	_lbox(27.7, -2.3, 4.2, 1.4, l + 5.45, l + 5.64, Color("#586c77"))
	_lbox(32.45, 13.6, 0.27, 3.2, l + 5.8, l + 5.98, coping)
	_lbox(29.55, 16.85, 6.25, 0.12, l + 5.8, l + 6.0, coping)
	var bed := _lpoly([[0.9, 16.67], [22.9, 16.67], [20.7, 19.8], [3.7, 20.4]])
	var soil := _ground_under(bed)
	_prism(bed, soil - 0.45, soil + 0.7, SOWA_STONE, Color("#47563b"), M_STONE, M_STONE)
	_collide(PackedVector2Array([bed[1], bed[2], bed[3], bed[0]]), false)
	var previous_mode := _mode
	_mode = M_STONE
	_no_roof = true
	for i in 16:
		var u := 3.5 + float(i % 8) * 2.45 + (0.55 if i >= 8 else 0.0)
		var v := 17.39 if i < 8 else 18.86
		var crown := lerpf(1.22, 2.75, _hash01(u, v)) if i < 8 else lerpf(0.62, 1.65, _hash01(u, v))
		var col := Color("#40532f").lerp(Color("#64794a"), _hash01(v, u))
		var base := PackedVector2Array()
		var middle := PackedVector2Array()
		var top := PackedVector2Array()
		for j in 7:
			var angle := TAU * j / 7.0 + i * 0.5
			var offset := Vector2(cos(angle) * 1.47, sin(angle) * 1.02)
			base.append(_wl(Vector2(u, v) + offset * 0.68))
			middle.append(_wl(Vector2(u, v) + offset))
			top.append(_wl(Vector2(u + 0.1, v) + offset * 0.43))
		_frustum(base, soil + 0.67, middle, soil + 0.7 + crown * 0.42, col.darkened(0.12))
		_frustum(middle, soil + 0.7 + crown * 0.42, top, soil + 0.7 + crown, col, col.lightened(0.06))
	_no_roof = false
	_mode = previous_mode


func _aleje6_facade(block: PackedVector2Array, podium: PackedVector2Array, g: float, p: float) -> void:
	var south := Vector2(-ALEJE6_A.y, ALEJE6_A.x)
	var rows := [g + 4.45, g + 7.7, g + 10.95, g + 14.2, g + 17.45, g + 20.7]
	_g = g
	kit_front_out(block[0], block[3], -ALEJE6_A)
	kit_flat(0.0)  # Profile: office_rows
	kit_night("office_rows")
	kit_joints(0.0, _front_w, g + 3.25, g + 24.35, 1.12, 0.69, ALEJE6_WALL)
	kit_face(0.045)
	var cols := kit_rhythm(0.65, _front_w - 0.65, [1.15, 0.85, 1.15])
	kit_casements([cols[0], cols[2]], rows, 1.55, 1.12, ALEJE6_FRAME, ALEJE6_GLASS, Bars.THIRDS)
	for y: float in rows:
		kit_loggia(cols[1], y - 0.52, 2.34, 0.77, Rail.SCREEN, ALEJE6_RAIL, ALEJE6_WALL, ALEJE6_GLASS)
	kit_ledge(0, _front_w, g + 24.3, 0.3, ALEJE6_FRAME, 0.2)
	kit_shade(0, _front_w, g + 24.3, 0.28, ALEJE6_WALL)
	_kbox(0.24, _front_w - 0.24, -0.48, -0.11, g + 25.95, g + 27.85, ALEJE6_FRAME)
	kit_face(-0.08)
	kit_letters("JETLAG", _front_w / 2.0, g + 26.42, 1.03, Color("#365365"))
	kit_front_out(block[3], block[2], south)
	kit_flat(0.0)  # Profile: public_dark on the red-washed avenue face.
	kit_night("public_dark")
	kit_flood(FLOOD_RED)
	kit_joints(0.0, _front_w, g + 3.25, g + 24.35, 1.25, 0.69, ALEJE6_STREET_STONE)
	kit_face(0.045)
	cols = kit_rhythm(0.35, _front_w - 0.3, [1, 1.25, 1.1])
	for y: float in rows:
		for u: float in [cols[0], cols[1]]:
			kit_casement(u, y, 1.62, 0.95, ALEJE6_FRAME, ALEJE6_GLASS, Bars.MULLION, true, Color.TRANSPARENT, false)
		kit_loggia(cols[2], y - 0.55, 2.5, 1.27, Rail.SCREEN, ALEJE6_RAIL, ALEJE6_STREET_STONE,
				ALEJE6_GLASS.darkened(0.62), 0.8, false)
	kit_shade(0.08, _front_w - 0.08, g + ALEJE6_EAVE - 0.1, 0.35, ALEJE6_STREET_STONE)
	_flood = false
	kit_front_out(block[0], block[1], -south)
	kit_night("office_rows")
	kit_joints(0.0, _front_w, g + 3.25, g + 24.35, 1.25, 0.69, ALEJE6_WALL)
	kit_face(0.045)
	cols = kit_rhythm(0.25, _front_w - 0.15, [-0.65, 1.35, 1.15])
	kit_casements([cols[1]], rows, 1.53, 1.04, ALEJE6_FRAME, ALEJE6_GLASS, Bars.THIRDS)
	for y: float in rows:
		kit_loggia(cols[0], y - 0.62, 2.65, 1.44, Rail.SCREEN, ALEJE6_RAIL, ALEJE6_WALL, ALEJE6_GLASS)
		kit_balcony_run(cols[0] - 1.43, cols[0] + 1.43, y - 0.58, Rail.SCREEN,
				ALEJE6_RAIL, ALEJE6_WALL, 0.61)
	kit_front_out(podium[2], podium[3], south)
	_aleje6_club_entry(g + 3.2)
	kit_front_out(podium[0], podium[1], -south)
	_g = p
	var lobby := _front_w - 3.5
	kit_wall(lobby - 1.16, lobby + 1.16, p + 0.05, p + 2.8, ALEJE6_RAIL)
	for side: float in [-1.0, 1.0]:
		var leaf := lobby + side * 0.55
		kit_lobby(leaf - 0.51, leaf + 0.51, 2.75, Color("#8eabc6"))
	kit_ledge(lobby - 1.46, lobby + 1.46, p + 2.83, 0.22, ALEJE6_WALL, 0.3)
	kit_door(lobby + 2.1, p + 0.08, 2.09, 0.5, SOWA_STONE, Color("#77796b"))


func _aleje6_club_entry(top: float) -> void:
	var u := ALEJE6_DOOR_U
	var at := _w(u, 0.075)
	_g = map.terrain_height(at.x, at.y)
	var y := _g
	kit_flood(FLOOD_RED)
	_kquad(0.0, _front_w, y - 0.42, top, 0.035, ALEJE6_CLUB_BLACK)
	kit_ledge(0.0, _front_w, top - 0.42, 0.43, ALEJE6_CLUB_BLACK, 0.16)
	kit_face(0.045)
	var dark_glass := ALEJE6_GLASS.darkened(0.64)
	kit_curtain_grid(0.18, u - 1.47, [y + 0.24, y + 1.56, top - 0.49], 3, dark_glass, ALEJE6_CLUB_BLACK)
	kit_curtain_grid(u + 1.16, 10.43, [y + 0.28, y + 1.55], 2, dark_glass, ALEJE6_CLUB_BLACK)
	_kquad(u - 1.42, u - 0.86, y + 0.04, y + 1.99, 0.076, Color("#38363b"))
	_kquad(u - 0.77, u + 0.77, y + 0.045, top - 0.45, 0.08, ALEJE6_CLUB_BLUE)
	for leaf: float in [u - 0.37, u + 0.37]:
		_kquad(leaf - 0.268, leaf + 0.268, y + 1.05, y + 2.21, 0.106, Color("#293952"),
				M_PAVILION + 0.96875)
		_kquad(leaf - 0.13, leaf + 0.13, y + 0.94, y + 1.03, 0.107, Color("#a7afb6"), M_STEEL)
	kit_face(0.113)
	kit_letters("6", u + 0.4, y + 2.29, 0.29, Color("#ddebff"))
	kit_face(0.035)
	var zinc := Color("#a6acb3")
	kit_bent_duct(u + 0.95, y + 0.09, 0.76, top - y - 0.72, 0.127, zinc)
	kit_bent_duct(u - 1.8, top - 0.94, 0.75, 0.33, 0.082, zinc.darkened(0.15))
	for i in 2:
		var box := u + 2.32 + i * 1.08
		var h := top - 0.88 - i * 0.03
		_kbox(box - 0.35, box + 0.35, 0.055, 0.29, h - 0.25, h + 0.25, zinc)
		_kquad(box - 0.194, box + 0.194, h - 0.153, h + 0.153, 0.324, Color("#353739"))
		for k in 3:
			var grille := h + (k - 1) * 0.079
			_kquad(box - 0.19, box + 0.19, grille - 0.012, grille + 0.012, 0.353, zinc, M_STEEL)
	_aleje6_hello(11.13, y, top - 0.44)
	_flood = false
	_aleje6_projection(u)


func _aleje6_hello(u: float, y: float, top: float) -> void:
	var ink := Color("#2a1720")
	_kquad(u - 0.64, u + 0.64, y + 0.02, top, 0.073, ALEJE6_CLUB_RED)
	var shapes: Array = [
		[[0.51, 0.96], [0.75, 0.99], [0.87, 0.89], [0.76, 0.65], [0.54, 0.55], [0.69, 0.72], [0.71, 0.87]],
		[[0.16, 0.88], [0.34, 0.92], [0.45, 0.85], [0.32, 0.88], [0.22, 0.83]],
		[[0.5, 0.86], [0.63, 0.91], [0.7, 0.84], [0.61, 0.86], [0.53, 0.82]],
		[[0.45, 0.85], [0.42, 0.75], [0.52, 0.74], [0.49, 0.78]],
		[[0.28, 0.68], [0.43, 0.72], [0.57, 0.68], [0.49, 0.62], [0.34, 0.63]],
	]
	var normal := Vector3(_b.x, 0, _b.y)
	for shape: Array in shapes:
		var outline := PackedVector2Array()
		for q: Array in shape:
			outline.append(Vector2(u - 0.61 + q[0] * 1.22, lerpf(y, top, q[1])))
		var tris := Geometry2D.triangulate_polygon(outline)
		for i in range(0, tris.size(), 3):
			var points: Array[Vector3] = []
			for j in 3:
				var q := outline[tris[i + j]]
				var xz := _w(q.x, 0.103)
				points.append(Vector3(xz.x, q.y, xz.y))
			_tri(points[0], points[1], points[2], normal, ink, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, top - y)
	kit_face(0.07)
	kit_letters("HELLO", u, y + 0.52, 0.27, ink)


func _aleje6_projection(u: float) -> void:
	# Squared, slightly slanted strokes echo the pavement wordmark in the night reference. Cast
	# past the footway onto the lawn (F, 2026-12-14): under the door the queue hid it.
	var letters: Array = [
		[[[0, 1], [0, 0], [0.56, 0]]],
		[[[0, 1], [0, 0.13], [0.12, 0], [0.48, 0], [0.6, 0.13], [0.6, 1]]],
		[[[0.6, 1], [0.10, 1], [0, 0.86], [0, 0.60], [0.1, 0.5], [0.5, 0.5], [0.6, 0.4], [0.6, 0.14], [0.5, 0], [0, 0]]],
		[[[0, 1], [0.6, 1]], [[0.30, 0.94], [0.30, 0]]],
		[[[0.6, 1], [0, 1], [0, 0], [0.60, 0]], [[0.07, 0.5], [0.49, 0.5]]],
		[[[0, 0], [0, 1], [0.48, 1], [0.6, 0.85], [0.6, 0.65], [0.48, 0.49], [0.07, 0.49]], [[0.23, 0.43], [0.6, 0]]],
		[[[0, 0], [0, 1]], [[0.56, 1], [0.08, 0.50], [0.6, 0]]],
		[[[0, 0.47], [0, 0.84], [0.13, 1], [0.47, 1], [0.6, 0.84], [0.6, 0.16],
			[0.47, 0], [0.13, 0], [0, 0.16], [0, 0.47]]],
	]
	var white := Color("#b9cdc5")
	var green := Color("#7fad84")
	var left := u - 3.28
	for i in letters.size():
		for stroke: Array in letters[i]:
			var path := PackedVector2Array()
			for q: Array in stroke:
				path.append(Vector2(left + i * 0.83 + q[0] + q[1] * 0.16, ALEJE6_CAST + 2.10 - q[1] * 1.24))
			kit_paving_trace(path, 0.14, white)
	kit_paving_trace(PackedVector2Array([
		Vector2(left + 1.08, ALEJE6_CAST + 2.26), Vector2(left - 0.26, ALEJE6_CAST + 2.26), Vector2(left - 0.44, ALEJE6_CAST + 2.06),
		Vector2(left - 0.24, ALEJE6_CAST + 0.84), Vector2(left - 0.02, ALEJE6_CAST + 0.64), Vector2(left + 1.3, ALEJE6_CAST + 0.64),
	]), 0.091, green)
	kit_paving_trace(PackedVector2Array([
		Vector2(left + 5.29, ALEJE6_CAST + 0.64), Vector2(left + 6.77, ALEJE6_CAST + 0.64), Vector2(left + 6.95, ALEJE6_CAST + 0.84),
		Vector2(left + 6.75, ALEJE6_CAST + 2.06), Vector2(left + 6.53, ALEJE6_CAST + 2.26), Vector2(left + 5.1, ALEJE6_CAST + 2.26),
	]), 0.091, green)


func _aleje6_roof(block: PackedVector2Array, g: float) -> void:
	_aleje6_frame()
	var y := g + ALEJE6_TOP
	var deck := block.duplicate()
	var shoulder_depth := 3.03
	deck[2] = block[2].move_toward(block[1], shoulder_depth)
	deck[3] = block[3].move_toward(block[0], shoulder_depth)
	var eave := g + ALEJE6_EAVE
	var rise := y - eave
	var west := Vector3(-_a.x, 0.0, -_a.y)
	var east := Vector3(_a.x, 0.0, _a.y)
	var n := Vector3(_b.x * rise, shoulder_depth, _b.y * rise).normalized()
	var keep := _mode
	_mode = M_STONE
	for i: int in [0, 1, 3]:
		var j := (i + 1) % deck.size()
		_wall(deck[i], deck[j], eave, y, _out(deck, deck[i], deck[j]), ALEJE6_WALL)
	_cap(deck, y, ALEJE6_ROOF)
	var west_eave := Vector3(block[3].x, eave, block[3].y)
	var east_eave := Vector3(block[2].x, eave, block[2].y)
	var west_ridge := Vector3(deck[3].x, y, deck[3].y)
	var east_ridge := Vector3(deck[2].x, y, deck[2].y)
	_quad(west_eave, east_eave, east_ridge, west_ridge, n, ALEJE6_ROOF)
	_tri(west_eave, Vector3(deck[3].x, eave, deck[3].y), west_ridge, west, ALEJE6_WALL,
			Vector2(0.0, ALEJE6_EAVE), Vector2(shoulder_depth, ALEJE6_EAVE),
			Vector2(shoulder_depth, ALEJE6_TOP), ALEJE6_TOP)
	_tri(east_eave, Vector3(deck[2].x, eave, deck[2].y), east_ridge, east, ALEJE6_WALL,
			Vector2(0.0, ALEJE6_EAVE), Vector2(shoulder_depth, ALEJE6_EAVE),
			Vector2(shoulder_depth, ALEJE6_TOP), ALEJE6_TOP)
	# Two low dark roof openings, set into pale rims on the south-facing slope.
	for u: float in [42.6, 46.8]:
		for rim: bool in [true, false]:
			var half_width := 0.78 if rim else 0.64
			var start := 0.62 if rim else 0.72
			var end := 1.64 if rim else 1.52
			var offset := 0.03 if rim else 0.06
			var corners: Array[Vector3] = []
			for p: Vector2 in [Vector2(u - half_width, start), Vector2(u + half_width, start),
					Vector2(u + half_width, end), Vector2(u - half_width, end)]:
				var q := _w(p.x, 13.62 - p.y)
				corners.append(Vector3(q.x, eave + rise * p.y / shoulder_depth, q.y) + n * offset)
			_quad(corners[0], corners[1], corners[2], corners[3], n,
					Color("#a5a39b") if rim else Color("#30383e"))
	_mode = keep
	kit_ledge_ring(deck, y - 0.2, 0.2, ALEJE6_WALL, 0.08)
	for r: Rect2 in [Rect2(37.1, -1.42, 12.18, 11.76), Rect2(40.6, 0.8, 6.15, 1.85),
			Rect2(39.55, 9.08, 4.2, 1.56), Rect2(46.55, 6.15, 1.3, 1.1), Rect2(42.3, 4.02, 0.82, 0.89)]:
		if r.size.x > 10.0:
			for v: float in [r.position.y, r.end.y]:
				_lbox(r.get_center().x, v, r.size.x * 0.5, 0.12, y, y + 0.48, ALEJE6_WALL)
			for u: float in [r.position.x, r.end.x]:
				_lbox(u, r.get_center().y, 0.12, r.size.y * 0.5 - 0.12, y, y + 0.48, ALEJE6_WALL)
		else:
			_lbox(r.get_center().x, r.get_center().y, r.size.x * 0.5, r.size.y * 0.5,
					y, y + 0.37 + r.size.x * 0.1, Color("#79797a"))


# --- Ministerstwo Finansów (the landmarks lane, 2026-11-01, spec docs/landmarks/specs/mf.md) -----

## The Ministry of Finance, Świętokrzyska 12 (Stanisław Bieńkuński and Stanisław Rychłowski,
## 1953-1956; socialist realism with art déco, "Renaissance and Baroque palace principles" in
## pale pink-grey Suchedniów sandstone and terrazzo plaster; a monument since 2012). Its mapped
## outline is a comb: two wings reaching south to Świętokrzyska round a court with a round
## fountain, the 83 m central block with its entrance in the middle of the south face, the long
## north-west wing. The model lifts that outline (`_simplify`d) on a rusticated ground floor,
## three storeys of tall bays, a cornice, an attic parapet and a dark flat roof; the central
## entrance is a risalit with six pilasters, three doors, steps and a raised attic; each wing
## ends in a hipped-roof pavilion; the court's fountain is the map's own. Heights are the
## map's (17.5 m); the pavilions' roofs, the risalit's rise and the colours are a first pass
## for the Mac photo check.
const MF_TOP := 17.5
const MF_FACE_E := Vector2(-506.7, -409.1)   # the central block's south face, east end
const MF_FACE_W := Vector2(-586.1, -384.4)   # ... and west end
const MF_BARS := [[Vector2(-464.2, -336.0), Vector2(-497.5, -325.0)], [Vector2(-545.4, -310.1), Vector2(-578.8, -300.1)]]
const MF_BAR_DEPTH := 13.0
const MF_BASE := Color("#b9aca3")
const MF_LIGHT := Color("#e7ded8")
const MF_ROOF := Color("#6b716f")
const MF_GLASS := Color("#3b4650")
const MF_DOOR := Color("#34393d")
func _find_mf() -> void:
	var outline := _landmark("Ministerstwo Finansów")
	if outline.size() < 3:
		return
	_add_site("mf", [outline])
	if not sites.is_empty() and sites[-1]["key"] == "mf":
		sites[-1]["ring"] = _simplify(outline, 1.8)


func _build_mf(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	var g := _g
	var h := MF_TOP
	var none := Color(0, 0, 0, 0)
	# The central entrance's frame: u along the south face (east to west), +v out into the court.
	_o = (MF_FACE_E + MF_FACE_W) * 0.5
	_a = (MF_FACE_W - MF_FACE_E).normalized()
	_b = Vector2(_a.y, -_a.x)
	var porch := _rect(0.0, 1.2, 13.0, 3.0)
	# windows first (7 cm proud), so the walls behind them stay whole
	_bays(ring, 1.0, 4.1, 3.6, 1.4, MF_GLASS, porch)
	_bays(ring, 5.5, 14.0, 3.6, 1.7, MF_GLASS, porch)
	_mode = M_STONE
	_prism(ring, g - 0.6, g + 4.6, MF_BASE, none, M_STONE)
	_prism(ring, g + 4.6, g + h, MF_WALL, MF_ROOF, M_STONE, M_STONE)
	# the string course over the rusticated floor, the cornice and the attic parapet
	var course := _largest(Geometry2D.offset_polygon(ring, 0.15, Geometry2D.JOIN_MITER))
	_prism(course, g + 4.6, g + 5.0, MF_LIGHT, MF_LIGHT, M_STONE, M_STONE)
	var eave := _largest(Geometry2D.offset_polygon(ring, 0.45, Geometry2D.JOIN_MITER))
	_prism(eave, g + h - 2.3, g + h - 1.6, MF_LIGHT, MF_LIGHT, M_STONE, M_STONE)
	_parapet(ring, g + h, 1.1, MF_LIGHT)
	# the central risalit: rusticated below, six pilasters, three doors, a raised attic
	_lbox(0.0, 0.45, 12.0, 1.95, g - 0.6, g + 4.6, MF_BASE, M_STONE, none)
	_lbox(0.0, 0.45, 12.0, 1.95, g + 4.6, g + h + 2.0, MF_WALL, M_STONE, none)
	_lbox(0.0, 0.5, 12.5, 2.45, g + h + 2.0, g + h + 2.8, MF_LIGHT, M_STONE, MF_LIGHT)
	_mode = M_GLASS
	for u: float in [-9.0, -4.5, 0.0, 4.5, 9.0]:
		_wall(_w(u - 0.85, 2.43), _w(u + 0.85, 2.43), g + 5.5, g + 14.0, _b, MF_GLASS, 0.1)
	for u: float in [-9.0, 9.0]:
		_wall(_w(u - 0.7, 2.43), _w(u + 0.7, 2.43), g + 1.0, g + 4.1, _b, MF_GLASS, 0.1)
	_mode = M_STONE
	for u: float in [-4.5, 0.0, 4.5]:
		_wall(_w(u - 1.2, 2.43), _w(u + 1.2, 2.43), g + 0.4, g + 4.0, _b, MF_DOOR)
	for u: float in [-11.25, -6.75, -2.25, 2.25, 6.75, 11.25]:
		_lbox(u, 2.75, 0.45, 0.35, g + 4.6, g + h + 2.0, MF_LIGHT, M_STONE, MF_LIGHT)
	for k in 3:
		_lbox(0.0, 2.4 + (3 - k) * 0.5, 10.0, (3 - k) * 0.5, g - 0.6, g + 0.18 * (k + 1), MF_LIGHT, M_STONE, MF_LIGHT)
	# the wings' south pavilions: hipped dark roofs over the transverse bars
	for bar: Array in MF_BARS:
		var a: Vector2 = bar[0]
		var b: Vector2 = bar[1]
		var e := (b - a).normalized()
		_a = e
		_b = Vector2(e.y, -e.x)
		_o = (a + b) * 0.5 - _b * (MF_BAR_DEPTH * 0.5)
		_hip(0.0, 0.0, a.distance_to(b) * 0.5 - 0.7, MF_BAR_DEPTH * 0.5 - 0.7, g + h + 1.1, 3.4, MF_ROOF.lightened(0.15))
	_collide(ring)


# --- Dom pod Orłami (F's photo, 2026-11-02) --------------------------------------------------------

## Dom pod Orłami, Jasna 1 (Jan Heurich, 1912-17, rebuilt 1948-50; the national cooperative council
## sits there): six storeys in mottled sandstone at the corner of Jasna and Zgoda, its front over
## the square that Złota's linear park opened in 2026. F's photo from the square: the front of seven
## bays between two round corner towers, each tower stepping up in three drums over the cornice to a
## bronze eagle with spread wings; a tall ground floor with big windows and two portals, four floors
## of mullioned windows, an attic band with a round window in a carved panel by each tower and the
## name in metal letters in the middle (a parody here), a low pediment with a flagpole. Built over
## the OpenStreetMap outline (the front wing on Zgoda, the Jasna wing, the west wing); heights
## from the photo's proportions (the towers' centres 31 m apart).
## Frame: u along the front from the west tower (u < 0) to the Jasna corner, +v out of the front.
const ORLY_O := Vector2(-824.9, 48.35)
const ORLY_A := Vector2(0.93706, -0.34917)
const ORLY_FRONT := 4.3         # the front wall's v (the outline's front wavers from 3.2 to 4.4)
const ORLY_TOWER_U := 15.6      # the towers' centres at u = ±this, v = 0
const ORLY_TOWER_R := 3.7
const ORLY_GROUND := 7.0        # the ground floor's top (the string course)
const ORLY_FLOOR := 3.9         # the four upper floors
const ORLY_CORNICE := 24.0      # the main cornice
const ORLY_WALL := Color("#cdb48a")
const ORLY_BASE := Color("#b99d72")
const ORLY_LIGHT := Color("#ddcca8")
const ORLY_ROOF := Color("#77706a")
const ORLY_GLASS := Color("#353b42")
const ORLY_DOOR := Color("#3a332c")
const ORLY_BRONZE := Color("#5e5548")
const ORLY_LETTERS := Color(0.3, 0.28, 0.25)   # dark metal letters (signs are lit day and night: kept dark)
const ORLY_WORDS := ["KRAJOWA", "RADA SPÓŁDZIELNI ORŁÓW"]


func _find_orly() -> void:
	var q := _landmark("Dom pod Orłami")
	if q.size() < 3:
		return
	_add_site("orly", [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER)), Geometry2D.convex_hull(q)])
	if not sites.is_empty() and sites[-1]["key"] == "orly":
		sites[-1]["ring"] = _simplify(q, 0.3)


func _build_orly(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	var g := _g
	var none := Color(0, 0, 0, 0)
	_o = ORLY_O
	_a = ORLY_A
	_b = Vector2(-_a.y, _a.x)   # out of the front (Zgoda, the square)
	# The front between the towers is one plane (the outline wavers 1 m there): a slab to v
	# ORLY_FRONT with its windows drawn by hand, seven bays; the outline's own windows skip it.
	var slab := _rect(0.0, ORLY_FRONT - 1.0, 12.0, 1.0)
	var skip := _rect(0.0, ORLY_FRONT - 1.0, 12.2, 3.0)
	# Windows first (7 cm proud), so the walls behind them stay whole.
	_bays(ring, 1.0, 6.0, 3.5, 2.2, ORLY_GLASS, skip)
	for k in 4:
		var y0 := ORLY_GROUND + ORLY_FLOOR * k + 0.6
		_bays(ring, y0, y0 + 2.5, 3.5, 1.9, ORLY_GLASS, skip)
	_prism(ring, g - 0.6, g + ORLY_GROUND, ORLY_BASE, none, M_STONE)
	_prism(ring, g + ORLY_GROUND, g + ORLY_CORNICE, ORLY_WALL, none, M_STONE, M_STONE)
	# The string course over the ground floor and the cornice.
	var course := _largest(Geometry2D.offset_polygon(ring, 0.15, Geometry2D.JOIN_MITER))
	_prism(course, g + ORLY_GROUND - 0.1, g + ORLY_GROUND + 0.3, ORLY_LIGHT, ORLY_LIGHT, M_STONE, M_STONE)
	var eave := _largest(Geometry2D.offset_polygon(ring, 0.45, Geometry2D.JOIN_MITER))
	_prism(eave, g + ORLY_CORNICE - 0.5, g + ORLY_CORNICE, ORLY_LIGHT, ORLY_LIGHT, M_STONE, M_STONE)
	# The roof a little over the cornice's top (a cap over a cap at one height keeps no hole).
	_mode = M_STONE
	_cap(ring, g + ORLY_CORNICE + 0.08, ORLY_ROOF)
	_parapet(ring, g + ORLY_CORNICE, 0.6, ORLY_LIGHT)
	# The front slab: its windows, then its base, wall, string course and cornice.
	var front := ORLY_FRONT + 0.07
	_mode = M_GLASS
	for u: float in [-10.5, -7.0, 0.0, 7.0, 10.5]:
		_wall(_w(u - 1.15, front), _w(u + 1.15, front), g + 0.9, g + 6.2, _b, ORLY_GLASS, 10.5 + u)
	for k in 4:
		var y0 := g + ORLY_GROUND + ORLY_FLOOR * k + 0.6
		for j in 7:
			var u := -10.5 + 3.5 * j
			_wall(_w(u - 0.95, front), _w(u + 0.95, front), y0, y0 + 2.5, _b, ORLY_GLASS, 10.5 + u)
	_mode = M_STONE
	_prism(slab, g - 0.6, g + ORLY_GROUND, ORLY_BASE, none, M_STONE)
	_prism(slab, g + ORLY_GROUND, g + ORLY_CORNICE - 0.5, ORLY_WALL, ORLY_LIGHT, M_STONE, M_STONE)
	_lbox(0.0, ORLY_FRONT - 0.9, 12.05, 1.05, g + ORLY_GROUND - 0.1, g + ORLY_GROUND + 0.3, ORLY_LIGHT, M_STONE, ORLY_LIGHT)
	_lbox(0.0, ORLY_FRONT - 0.85, 12.1, 1.15, g + ORLY_CORNICE - 0.5, g + ORLY_CORNICE + 0.05, ORLY_LIGHT, M_STONE, ORLY_LIGHT)
	# Two portals with their stone frames between the ground floor's windows.
	for u: float in [-3.5, 3.5]:
		_lbox(u, ORLY_FRONT + 0.25, 1.55, 0.25, g, g + 5.4, ORLY_LIGHT, M_STONE, ORLY_LIGHT)
		_wall(_w(u - 1.0, ORLY_FRONT + 0.58), _w(u + 1.0, ORLY_FRONT + 0.58), g, g + 4.4, _b, ORLY_DOOR)
	# The pediment over the seven bays and its flagpole.
	_orly_pediment(g)
	# The attic: a round window in a carved panel by each tower.
	for u: float in [-10.5, 10.5]:
		_mode = M_STONE
		_wall(_w(u - 1.6, front), _w(u + 1.6, front), g + 21.95, g + 23.45, _b, ORLY_BASE.darkened(0.08))
		var c := _w(u, front + 0.03)
		_disc(Vector3(c.x, g + 22.7, c.y), Vector3(_b.x, 0, _b.y), 0.66, 10, ORLY_LIGHT)
		c = _w(u, front + 0.06)
		_disc(Vector3(c.x, g + 22.7, c.y), Vector3(_b.x, 0, _b.y), 0.5, 10, ORLY_GLASS)
	# The name in two rows of metal letters over the middle bays.
	for k in ORLY_WORDS.size():
		var word: String = ORLY_WORDS[k]
		var mid := _w(0.0, ORLY_FRONT + 0.12)
		var scale := 0.65 / (Neon.ROW_H * Neon.PIXEL)
		signs.append([word, Vector3(mid.x, g + 22.75 - k * 0.8, mid.y), Vector3(_b.x, 0.0, _b.y), scale, ORLY_LETTERS])
	# The corner towers: windows round their fronts, then three drums over the cornice and the eagle.
	for side: float in [-1.0, 1.0]:
		_orly_tower(Vector2(side * ORLY_TOWER_U, 0.0), side, g, ring)
	_collide(ring)


## Where a ray from `from` along `dir` leaves the outline (the tower's real wall), or 3.7 m out.
func _orly_wall_at(from: Vector2, dir: Vector2, ring: PackedVector2Array) -> Vector2:
	var best := from + dir * ORLY_TOWER_R
	var far := 0.0
	for i in ring.size():
		var hit: Variant = Geometry2D.segment_intersects_segment(from, from + dir * 8.0, ring[i], ring[(i + 1) % ring.size()])
		if hit != null and (hit as Vector2).distance_to(from) > far:
			far = (hit as Vector2).distance_to(from)
			best = hit
	return best


func _orly_pediment(g: float) -> void:
	_mode = M_STONE
	var hw := 11.0
	var y := g + ORLY_CORNICE
	var at := func(u: float, yy: float) -> Vector3:
		var p := _w(u, ORLY_FRONT + 0.36)
		return Vector3(p.x, yy, p.y)
	var n := Vector3(_b.x, 0.0, _b.y)
	_tri(at.call(-hw, y), at.call(hw, y), at.call(0.0, y + 1.7), n, ORLY_WALL, Vector2(0, y - g), Vector2(hw * 2.0, y - g),
			Vector2(hw, y + 1.7 - g), y + 1.7 - g)
	for side: float in [-1.0, 1.0]:
		var e: Vector3 = at.call(side * hw, y)
		var apex: Vector3 = at.call(0.0, y + 1.7)
		var back := Vector3(-_b.x, 0.0, -_b.y) * 6.0
		var slope := (Vector3(_a.x, 0.0, _a.y) * side * 1.7 + Vector3.UP * hw).normalized()
		_quad(e, e + back, apex + back, apex, slope, ORLY_ROOF)
	var top: Vector3 = at.call(0.0, y + 1.7)
	_prism(_circle(Vector2(top.x, top.z) - _b * 0.4, 0.07, 5), top.y, top.y + 6.5, Color("#d9d9d4"), Color("#d9d9d4"), M_STONE, M_STONE)


func _orly_tower(c: Vector2, side: float, g: float, ring: PackedVector2Array) -> void:
	var at := _w(c.x, c.y)
	var r := ORLY_TOWER_R
	# Windows on the tower's outer three-quarter: from the front round to the side street.
	_mode = M_GLASS
	for k in 4:
		var y0 := g + ORLY_GROUND + ORLY_FLOOR * k + 0.5
		for deg: float in [20.0, 50.0, 80.0]:
			var ang := deg_to_rad(deg)
			var dir := (_a * side * cos(ang) + _b * sin(ang)).normalized()
			var p := _orly_wall_at(at, dir, ring) + dir * 0.07
			var tan := Vector2(-dir.y, dir.x)
			_wall(p - tan * 0.55, p + tan * 0.55, y0, y0 + 2.7, dir, ORLY_GLASS, deg)
	_mode = M_STONE
	# The drums over the cornice, each smaller, with a light rim; the eagle's plinth.
	var steps := [[r, ORLY_CORNICE, ORLY_CORNICE + 1.2], [r * 0.82, ORLY_CORNICE + 1.2, ORLY_CORNICE + 2.1],
			[r * 0.62, ORLY_CORNICE + 2.1, ORLY_CORNICE + 2.8], [r * 0.34, ORLY_CORNICE + 2.8, ORLY_CORNICE + 3.4]]
	for s: Array in steps:
		_prism(_circle(at, float(s[0]), 14), g + float(s[1]), g + float(s[2]), ORLY_WALL.lightened(0.04), ORLY_LIGHT, M_STONE, M_STONE)
	# The bronze eagle: body, head, and wings spread along the front, raised at the tips.
	var y := g + ORLY_CORNICE + 3.4
	var body := _circle(at, 0.55, 6)
	_prism(body, y, y + 1.6, ORLY_BRONZE, ORLY_BRONZE, M_STONE, M_STONE)
	_prism(_circle(at + _b * 0.45, 0.28, 5), y + 1.6, y + 2.1, ORLY_BRONZE, ORLY_BRONZE, M_STONE, M_STONE)
	for w: float in [-1.0, 1.0]:
		var root := at + _a * w * 0.35
		var tip := at + _a * w * 2.7 - _b * 0.3
		var n := Vector3(_b.x, 0.0, _b.y)
		_quad(Vector3(root.x, y + 0.7, root.y), Vector3(tip.x, y + 1.8, tip.y), Vector3(tip.x, y + 2.7, tip.y),
				Vector3(root.x, y + 1.55, root.y), n, ORLY_BRONZE)


# --- Hotel Warszawa (the 1933 Prudential) -------------------------------------------------------

## City inventory item 4 (2026-11-02; spec docs/landmarks/specs/hotel_warszawa.md, from the Mac's
## photos and orthophoto in refs/hotel_warszawa). Marcin Weinfeld's stone tower on Plac
## Powstańców: a wide shaft of eight full-height pilasters and seven columns of small deep
## windows, a heavy cornice, a set-back two-storey crown with masts, a low two-storey base with a
## three-opening portal under the word WARSZAWA, and two six-storey wings flush with the front.
## Behind it a U of 25 m wings round a low glass-roofed hall. Local frame: u along the front
## (north, towards Świętokrzyska), v out of the front (east, onto the square); the shaft's front
## is v = 0, the outline's parts (centrum.json) give every rectangle below.
const HW_O := Vector2(-770.5, -190.0)
const HW_A := Vector2(-0.33035, -0.94386)   # along the front, south to north
const HW_SHAFT := Rect2(-10.5, -15.6, 21.7, 15.6)   # u0, v0, width, depth (part 3482)
const HW_CROWN := Rect2(-8.0, -14.4, 17.2, 13.0)    # the set-back crown box (part 3483)
const HW_WING_N := Rect2(11.2, -5.5, 6.1, 6.4)      # the front wings (parts 11860, 11865)
const HW_WING_S := Rect2(-16.5, -5.0, 6.0, 5.6)
const HW_COURT := Rect2(-8.6, -47.4, 11.8, 31.8)    # the low hall in the middle (part 11857)
const HW_BASE_TOP := 8.6     # the ground floor (5 m) and the low base storey
const HW_STOREY := 3.8
const HW_ROWS := 12          # the shaft's storeys over the base
const HW_CORNICE := 54.2     # HW_BASE_TOP + 12 storeys
const HW_CROWN_TOP := 66.2
const HW_BACK := 25.0
const HW_STONE := Color("#dccaa6")
const HW_PIER := Color("#ebdfc4")
const HW_SHADE := Color("#cdbd9e")
const HW_GLASS := Color("#5f7079")
const HW_DARK := Color("#3c3733")
const HW_COPPER := Color("#a5583f")
const HW_ROOF := Color("#55504a")
const HW_MEMBRANE := Color("#cfcbc4")
const HW_HALL_GLASS := Color("#7f9faf")
const HW_GLOW := Color("#dcc59a")    # the pilasters' and cornices' floodlight strips (M_LAMP)
const HW_LETTERS := Color(0.45, 0.43, 0.4)


func _find_hotel_warszawa() -> void:
	var q := _landmark("Hotel Warszawa")
	if q.size() < 3:
		return
	_add_site("hotel_warszawa", [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "hotel_warszawa":
		sites[-1]["ring"] = _simplify(q, 0.3)


## Punched windows on one local face: the face runs along u (dir 1) at v = `v` facing +v (or −v
## with out = −1), or along v at u = `v` facing ±u when `side`; `cols` centres, `rows` sill
## heights over the ground, each pane w × h, 7 cm proud.
func _hw_panes(side: bool, at: float, out: float, cols: Array, rows: Array, w: float, h: float, col: Color) -> void:
	var keep := _mode
	_mode = M_GLASS
	var n := _b * out if not side else _a * out
	for c: float in cols:
		for y0: float in rows:
			var p0: Vector2
			var p1: Vector2
			if side:
				p0 = _w(at + out * 0.07, c - w * 0.5)
				p1 = _w(at + out * 0.07, c + w * 0.5)
			else:
				p0 = _w(c - w * 0.5, at + out * 0.07)
				p1 = _w(c + w * 0.5, at + out * 0.07)
			_wall(p0, p1, _g + y0, _g + y0 + h, n, col, c * 3.0)
	_mode = keep


func _build_hotel_warszawa(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_o = HW_O
	_a = HW_A
	_b = Vector2(-_a.y, _a.x)   # east, onto the square
	_g = _ground_under(ring)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var s := HW_SHAFT
	var u0 := s.position.x
	var u1 := s.position.x + s.size.x
	var vb := s.position.y
	# Windows first (7 cm proud), so the walls behind them stay whole.
	var rows := []
	for r in HW_ROWS:
		rows.append(HW_BASE_TOP + 0.9 + HW_STOREY * r)
	var high := []   # the rows over the back wings' roofs (the side and back faces)
	for y: float in rows:
		if y > HW_BACK + 0.3:
			high.append(y)
	var front_cols := _spread(u0, u1, 7)
	_hw_panes(false, 0.0, 1.0, front_cols, rows, 1.4, 1.8, HW_GLASS)
	_hw_panes(false, 0.0, 1.0, front_cols, [5.7], 1.3, 1.6, HW_GLASS)   # the base storey's small row
	_hw_panes(false, vb, -1.0, front_cols, high, 1.4, 1.8, HW_GLASS)
	_hw_panes(true, u1, 1.0, _spread(vb, 0.0, 6), high, 1.4, 1.8, HW_GLASS)
	_hw_panes(true, u0, -1.0, _spread(vb, 0.0, 6), high, 1.4, 1.8, HW_GLASS)
	# The shaft.
	_prism(_lrect(s), g - 0.6, g + HW_CORNICE, HW_STONE, none, M_STONE)
	# The eight front pilasters (0.6 m wide, 0.3 m proud), base to cornice, each with a floodlight
	# strip down its face; the doubled strips at the corners on the sides.
	var pitch := s.size.x / 7.0
	for k in 8:
		var u := u0 + pitch * k
		_lbox(u, 0.2, 0.45, 0.2, g + HW_BASE_TOP - 3.6, g + HW_CORNICE, HW_PIER, M_STONE, HW_PIER)
		_hw_glow_strip(Vector2(u, 0.42), Vector2(0.0, 1.0), g + HW_BASE_TOP, g + HW_CORNICE - 0.4)
	for side: float in [-1.0, 1.0]:
		var uf := u1 if side > 0.0 else u0
		for k in 7:
			var v := vb + s.size.y * k / 6.0
			_lbox(uf + side * 0.15, v, 0.15, 0.3, g + HW_BACK, g + HW_CORNICE, HW_PIER, M_STONE, HW_PIER)
	# The string course over the base, the heavy cornice and its lit edge. F's look check
	# (2026-11-03): the cornice projects clearly, so it steps out twice (a fascia, then the slab
	# 1.5 m proud) over a dark shadow line under the slab.
	_prism(_lrect(s, 0.32), g + HW_BASE_TOP - 0.25, g + HW_BASE_TOP + 0.2, HW_SHADE, HW_SHADE, M_STONE, M_STONE)
	_hw_cornice(s, g + HW_CORNICE, 1.5, 1.6)
	_mode = M_LAMP
	_prism(_lrect(s, 1.58), g + HW_CORNICE + 1.35, g + HW_CORNICE + 1.55, HW_GLOW, none, M_LAMP)
	_mode = M_STONE
	# The crown: two storeys of five bays between six pilasters, an attic, the top cornice.
	var c := HW_CROWN
	var cy := HW_CORNICE + 1.6
	var crows := [cy + 1.0, cy + 4.8]
	var cc := _spread(c.position.x, c.position.x + c.size.x, 5)
	var cv := _spread(c.position.y, c.position.y + c.size.y, 4)
	_hw_panes(false, c.position.y + c.size.y, 1.0, cc, crows, 1.4, 1.9, HW_GLASS)
	_hw_panes(false, c.position.y, -1.0, cc, crows, 1.4, 1.9, HW_GLASS)
	_hw_panes(true, c.position.x + c.size.x, 1.0, cv, crows, 1.4, 1.9, HW_GLASS)
	_hw_panes(true, c.position.x, -1.0, cv, crows, 1.4, 1.9, HW_GLASS)
	_prism(_lrect(c), g + cy, g + HW_CROWN_TOP, HW_STONE, none, M_STONE)
	var cf := c.position.y + c.size.y
	for k in 6:
		var u := c.position.x + c.size.x * k / 5.0
		_lbox(u, cf + 0.12, 0.28, 0.12, g + cy, g + HW_CROWN_TOP, HW_PIER, M_STONE, HW_PIER)
		_hw_glow_strip(Vector2(u, cf + 0.31), Vector2(0.0, 1.0), g + cy + 0.3, g + HW_CROWN_TOP - 0.3)
	_hw_cornice(c, g + HW_CROWN_TOP, 1.1, 1.2)
	_prism(_lrect(c, 1.18), g + HW_CROWN_TOP + 0.95, g + HW_CROWN_TOP + 1.15, HW_GLOW, none, M_LAMP)
	_mode = M_STONE
	# The roof: the lift head, two white masts and the flagpole with the white-and-red flag.
	var top := g + HW_CROWN_TOP + 1.2
	_lbox(2.5, -9.0, 2.2, 1.8, top, top + 2.6, HW_SHADE, M_STONE, HW_ROOF)
	for m: Vector2 in [Vector2(-5.5, -4.0), Vector2(6.5, -12.0)]:
		var p := _w(m.x, m.y)
		_beam(Vector3(p.x, top, p.y), Vector3(p.x, top + 8.0, p.y), 0.22, Color("#e6e6e2"))
	var fp := _w(0.6, -2.6)
	_beam(Vector3(fp.x, top, fp.y), Vector3(fp.x, top + 6.5, fp.y), 0.12, Color("#e6e6e2"))
	_hw_flag(fp, top + 5.0, 2.4)
	# The two front wings, six storeys, one column of tall narrow windows by their outer edges.
	# F's look check (2026-11-03): the wings and the shaft stand on one stone base. The wings rise
	# to the back wings' height (one mass with them, no step), and a granite plinth, the ground
	# floor's stone band and its string course run unbroken across the whole front, wings and
	# shaft; each wing's top cornice turns the corner onto its side.
	var fu0 := HW_WING_S.position.x
	var fu1 := HW_WING_N.position.x + HW_WING_N.size.x
	var fv := 1.0
	_lbox((fu0 + fu1) * 0.5, fv * 0.5 - 0.05, (fu1 - fu0) * 0.5 + 0.15, fv * 0.5 + 0.05, g - 0.6, g + 0.9,
			Color("#b9b09f"), M_STONE, Color("#c4bba9"))
	for side: Array in [[fu0, -10.5], [11.2, fu1]]:
		# The ground floor's stone face over each wing up to the string course, flush with the
		# portal's frame, and the course itself, both carried across the joint into the shaft.
		var su0: float = side[0]
		var su1: float = side[1]
		_lbox((su0 + su1) * 0.5, fv * 0.5, (su1 - su0) * 0.5 + 0.6, fv * 0.5, g + 0.9, g + 5.2, HW_PIER, M_STONE, HW_SHADE)
	_lbox((fu0 + fu1) * 0.5, fv * 0.5 + 0.1, (fu1 - fu0) * 0.5 + 0.2, fv * 0.5 + 0.1, g + 5.2, g + 5.65, HW_SHADE,
			M_STONE, HW_SHADE.darkened(0.05))
	for w: Rect2 in [HW_WING_N, HW_WING_S]:
		var outer := w.position.x + w.size.x - 1.6 if w.position.x > 0.0 else w.position.x + 1.6
		var wf := w.position.y + w.size.y
		var tall := []
		for k in 4:
			tall.append(HW_BASE_TOP + 0.6 + HW_STOREY * k)
		_hw_panes(false, wf, 1.0, [outer], tall, 1.1, 2.6, HW_GLASS)
		_hw_panes(false, 1.0, 1.0, [outer], [1.4], 1.6, 3.0, HW_GLASS)   # on the base's stone face
		_prism(_lrect(w), g - 0.6, g + HW_BACK, HW_STONE, HW_MEMBRANE, M_STONE, M_STONE)
		_prism(_lrect(w, 0.35), g + HW_BACK - 0.7, g + HW_BACK, HW_PIER, none, M_STONE)
		_parapet(_lrect(w, 0.35), g + HW_BACK, 0.45, HW_SHADE)
	# The portal: a stone frame proud of the base with three openings, each in a darker reveal,
	# under a projecting cornice slab with its shadow line, WARSZAWA cut over it, a copper door
	# either side, the shop-tall ground-floor windows beyond (F's look check: refine the portal).
	var pf := 1.3
	_mode = M_STONE
	for op: Vector3 in [Vector3(0.4, 1.6, 4.2), Vector3(-3.0, 0.8, 3.5), Vector3(3.8, 0.8, 3.5)]:
		_wall(_w(op.x - op.y - 0.25, pf + 0.03), _w(op.x + op.y + 0.25, pf + 0.03), g, g + op.z + 0.25, _b, HW_SHADE.darkened(0.25))
		_wall(_w(op.x - op.y, pf + 0.07), _w(op.x + op.y, pf + 0.07), g, g + op.z, _b, HW_DARK)
	_lbox(0.4, pf * 0.5, 4.7, pf * 0.5, g - 0.6, g + 5.0, HW_PIER, M_STONE, HW_SHADE)
	_lbox(0.4, pf * 0.5 + 0.25, 5.1, pf * 0.5 + 0.25, g + 5.0, g + 5.5, HW_PIER, M_STONE, HW_SHADE)
	_wall(_w(-4.7, pf + 0.52), _w(5.5, pf + 0.52), g + 4.86, g + 5.0, _b, HW_DARK.lightened(0.15))
	# F's photos (2026-11-08): the end doors are tall copper-framed panels (about 2.3 m wide and 5 m
	# high, the 2018 restoration) around a dark glass door with a bronze handle, and the centre
	# opening holds a slim copper door with a lit slit.
	for d: float in [-6.6, 7.6]:
		_wall(_w(d - 1.15, 0.08), _w(d + 1.15, 0.08), g, g + 5.0, _b, HW_COPPER)
		_wall(_w(d - 0.7, 0.14), _w(d + 0.7, 0.14), g, g + 3.4, _b, HW_DARK)
		_wall(_w(d - 0.05, 0.17), _w(d + 0.05, 0.17), g + 0.9, g + 2.1, _b, HW_COPPER.lightened(0.3))
	_wall(_w(-0.2, pf + 0.1), _w(1.0, pf + 0.1), g, g + 3.9, _b, HW_COPPER)
	_mode = M_LAMP
	_wall(_w(0.3, pf + 0.13), _w(0.5, pf + 0.13), g + 0.6, g + 3.4, _b, HW_GLOW)
	_mode = M_STONE
	_hw_panes(false, 0.0, 1.0, [-8.9, 9.7], [0.9], 1.8, 3.4, HW_GLASS)
	var scale := 0.42 / (Neon.ROW_H * Neon.PIXEL)
	var mid := _w(0.4, pf + 0.1)
	signs.append(["WARSZAWA", Vector3(mid.x, g + 4.55, mid.y), Vector3(_b.x, 0.0, _b.y), scale, HW_LETTERS])
	# A granite step before the portal and three flagpoles on the square, north of it.
	_lbox(0.4, pf + 1.2, 6.0, 1.2, g - 0.3, g + 0.14, Color("#bdb6a8"), M_STONE, Color("#c9c2b3"))
	for k in 3:
		var p := _w(12.5 + 1.6 * k, 4.0)
		_beam(Vector3(p.x, g, p.y), Vector3(p.x, g + 9.0, p.y), 0.12, Color("#e6e6e2"))
		_hw_flag(p, g + 7.6, 1.25)
	# Behind: the U of 25 m wings (Świętokrzyska's, the west end, the south one) round the low hall.
	var back := PackedVector2Array()
	for q: Vector2 in [Vector2(-16.1, -5.0), Vector2(-10.5, -5.0), Vector2(-10.5, -15.6), Vector2(-8.6, -15.6),
			Vector2(-8.6, -47.4), Vector2(3.2, -47.4), Vector2(3.2, -15.6), Vector2(11.2, -15.6), Vector2(11.2, -5.5),
			Vector2(17.4, -5.5), Vector2(18.8, -54.4), Vector2(-16.1, -54.5)]:
		back.append(_w(q.x, q.y))
	var back_rows := []
	for k in 6:
		back_rows.append(3.6 + 3.6 * k)
	_hw_back_panes(back, back_rows)
	_prism(back, g - 0.6, g + HW_BACK, HW_STONE, HW_MEMBRANE, M_STONE, M_STONE)
	_parapet(back, g + HW_BACK, 0.5, HW_SHADE)
	for h: Vector2 in [Vector2(14.5, -20.0), Vector2(14.5, -32.0), Vector2(-12.5, -26.0), Vector2(-3.0, -51.0)]:
		var hp := _w(h.x, h.y)
		_prism(_circle(hp, 0.9, 8), g + HW_BACK, g + HW_BACK + 1.3, Color("#9a9a96"), Color("#7d7d79"), M_STONE, M_STONE)
	# The hall: low stone walls under a glass ridge roof.
	var ct := HW_COURT
	_prism(_lrect(ct), g - 0.6, g + 7.5, HW_SHADE, none, M_STONE)
	var cu0 := ct.position.x
	var cu1 := ct.position.x + ct.size.x
	var cm := (cu0 + cu1) * 0.5
	var v0 := ct.position.y
	var v1 := ct.position.y + ct.size.y
	for half: Array in [[cu0, cm], [cu1, cm]]:
		var ea: Vector2 = _w(half[0], v0)
		var eb: Vector2 = _w(half[0], v1)
		var ra: Vector2 = _w(half[1], v0)
		var rb: Vector2 = _w(half[1], v1)
		# The slope rises towards the ridge: its normal leans back the other way.
		var lean := -1.0 if half[0] < cm else 1.0
		var up := Vector3(_a.x * lean * 0.3, 1.0, _a.y * lean * 0.3).normalized()
		_mode = M_GLASS_ROOF
		_quad(Vector3(ea.x, g + 7.5, ea.y), Vector3(eb.x, g + 7.5, eb.y), Vector3(rb.x, g + 9.3, rb.y),
				Vector3(ra.x, g + 9.3, ra.y), up, HW_HALL_GLASS)
	# The hall roof's two gable ends.
	_mode = M_STONE
	for v: float in [v0, v1]:
		var l := _w(cu0, v)
		var r := _w(cu1, v)
		var m := _w(cm, v)
		var nv := -_b if v == v0 else _b
		_tri(Vector3(l.x, g + 7.5, l.y), Vector3(r.x, g + 7.5, r.y), Vector3(m.x, g + 9.3, m.y), Vector3(nv.x, 0.0, nv.y), HW_SHADE,
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_mode = M_STONE
	_collide(ring)


## A projecting stone cornice round a local rectangle at y: a fascia half out, then the slab
## `out` m proud and `h` tall, a dark shadow line under the slab's lip so it reads from the street.
func _hw_cornice(r: Rect2, y: float, out: float, h: float) -> void:
	var none := Color(0, 0, 0, 0)
	_prism(_lrect(r, out * 0.45), y, y + h * 0.4, HW_SHADE, none, M_STONE)
	_prism(_lrect(r, out), y + h * 0.4, y + h, HW_PIER, HW_SHADE, M_STONE, M_STONE)
	_prism(_lrect(r, out - 0.05), y + h * 0.4 - 0.18, y + h * 0.4, HW_DARK.lightened(0.2), none, M_STONE)
	_mode = M_STONE


## A floodlight strip (M_LAMP) down a pilaster's face: 0.3 m wide at local `at`, facing `out`.
func _hw_glow_strip(at: Vector2, out: Vector2, y0: float, y1: float) -> void:
	var keep := _mode
	_mode = M_LAMP
	var n := _a * out.x + _b * out.y
	var t := Vector2(-n.y, n.x)
	var c := _w(at.x, at.y)
	_wall(c - t * 0.15, c + t * 0.15, y0, y1, n, HW_GLOW)
	_mode = keep


## A small white-over-red flag off a pole at `p`, its top at `y`.
func _hw_flag(p: Vector2, y: float, flen: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var d := _a
	var n := Vector3(_b.x, 0.0, _b.y)
	var q := p + d * flen
	var h := flen * 0.32
	_quad(Vector3(p.x, y, p.y), Vector3(q.x, y, q.y), Vector3(q.x, y - h, q.y), Vector3(p.x, y - h, p.y), n, Color("#f2f2ee"))
	_quad(Vector3(p.x, y - h, p.y), Vector3(q.x, y - h, q.y), Vector3(q.x, y - 2.0 * h, q.y), Vector3(p.x, y - 2.0 * h, p.y), n,
			Color("#c8203a"))
	_mode = keep


## Rows of small windows round the back wings' ring, on every edge that faces the street or the
## hall (an edge against the shaft or a front wing is skipped; over the hall, from its roof up).
func _hw_back_panes(back: PackedVector2Array, rows: Array) -> void:
	var keep := _mode
	_mode = M_GLASS
	var hidden := [_lrect(HW_SHAFT, 0.5), _lrect(HW_WING_N, 0.5), _lrect(HW_WING_S, 0.5)]
	var hall := _lrect(HW_COURT, 0.5)
	var along := 0.0
	for i in back.size():
		var a := back[i]
		var b := back[(i + 1) % back.size()]
		var length := a.distance_to(b)
		var e := (b - a) / length
		var out := _out(back, a, b)
		var probe := (a + b) * 0.5 + out * 1.0
		var skip := false
		for r: PackedVector2Array in hidden:
			if Geometry2D.is_point_in_polygon(probe, r):
				skip = true
		var n := floori((length - 1.0) / 3.2)
		if skip or n < 1:
			along += length
			continue
		var over_hall := Geometry2D.is_point_in_polygon(probe, hall)
		var t0 := (length - n * 3.2) * 0.5 + 1.6
		for k in n:
			var p := a + e * (t0 + k * 3.2) + out * 0.07
			for y0: float in rows:
				if over_hall and y0 < 8.2:
					continue
				_wall(p - e * 0.65, p + e * 0.65, _g + y0, _g + y0 + 1.8, out, HW_GLASS, along + t0 + k * 3.2)
		along += length
	_mode = keep


# --- Cedet (the 1951 Central Department Store) --------------------------------------------------

## City inventory item 4 (2026-11-02; spec docs/landmarks/specs/cedet.md, from the Mac's photos and
## orthophoto in refs/cedet). Ihnatowicz and Romański's department store at Al. Jerozolimskie and
## Krucza, rebuilt in 2018: a tall open ground floor of granite piers and recessed shop glass, five
## storeys of continuous ribbon glass between cream rounded floor slabs, rounded street corners, a
## ribbed cream cornice, a set-back glass pavilion on the roof whose roof plate sweeps up into two
## wings at its ends, and the steel loop with its arrow on the avenue front (blue neon at night).
## Local frame: u along Jerozolimskie (west to east), v out of the front (south, onto the avenue);
## the corners are the mapped outline's (centrum.json "Cedet"), straightened.
const CD_O := Vector2(-480.85, 314.3)
const CD_A := Vector2(0.94992, -0.31249)
## The outline's corners (local); a third value rounds that corner to that radius.
const CD_RING := [Vector3(-36.0, 1.8, 11.0), Vector3(36.4, 0.9, 4.0), Vector3(32.2, -26.6, 0.0), Vector3(31.0, -28.6, 0.0),
		Vector3(16.0, -28.6, 0.0), Vector3(15.8, -40.3, 0.0), Vector3(19.5, -40.4, 0.0), Vector3(-2.4, -67.2, 0.0),
		Vector3(-26.3, -67.1, 0.0), Vector3(-30.1, -39.6, 0.0), Vector3(-16.6, -39.8, 0.0), Vector3(-16.0, -28.0, 0.0),
		Vector3(-31.0, -27.7, 0.0), Vector3(-32.3, -26.0, 0.0)]
## Heights (F's look check, 2026-11-03: 3.7 m glazed storeys over a taller ground floor; the LoD2
## eave is 26.7 m over the pavement, so 6.7 + 5 x 3.7 + the 1.5 m cornice meets it).
const CD_GROUND := 6.7       # the open ground floor's height
const CD_STOREY := 3.7       # five glazed department-store storeys
const CD_FLOORS := 5
const CD_CORNICE := 1.5
const CD_PIER_STEP := 7.2
## The crown (local u, v; LoD2: the roof storey to ~29.5 m, the wings' tips ~31.5 m at u +-30).
const CD_PAV := Rect2(-17.0, -25.6, 34.0, 25.0)    # the recessed pavilion's glass
const CD_PLATE_R := Rect2(-19.0, -27.4, 38.0, 28.6)  # its roof plate, 2 m over the glass
const CD_PAV_H := 2.9        # the pavilion's glass storey over the roof deck
const CD_PLATE_T := 0.45     # the plate's (and the wings') thickness
const CD_WING := 11.0        # each wing's reach beyond the plate (to u +-30)
const CD_WING_RISE := 2.4    # how far its tip sweeps up over the plate
const CD_SLAB := Color("#e6dfcf")
const CD_SLAB_SHADE := Color("#cfc8b8")
const CD_GLASS := Color("#2e4660")
const CD_SHOP := Color("#28303a")
const CD_FRAME := Color("#4a4742")
const CD_GRANITE := Color("#b9b2a4")
const CD_ROOF := Color("#6a6f76")
const CD_PAVILION := Color("#2a3340")
const CD_PLATE := Color("#d9d4c8")
const CD_UNDER := Color("#2f3033")   # the plate's and wings' undersides, in their own shadow
const CD_SHADOW := Color("#3e4248")  # the deck under the wings
const CD_PLANT := Color("#a9adb0")
const CD_LOOP := Color("#7a7264")    # muted metallic grey-bronze by day (F, 2026-11-03); blue neon at night


func _find_cedet() -> void:
	var q := _landmark("Cedet")
	if q.size() < 3:
		return
	_add_site("cedet", [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "cedet":
		sites[-1]["outline"] = q


## A ring from local corners, each Vector3(u, v, r) rounded to radius r (an arc of 6 pieces).
func _rounded_ring(corners: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := corners.size()
	for i in n:
		var c3: Vector3 = corners[i]
		var c := Vector2(c3.x, c3.y)
		if c3.z <= 0.0:
			out.append(_w(c.x, c.y))
			continue
		var p3: Vector3 = corners[(i - 1 + n) % n]
		var n3: Vector3 = corners[(i + 1) % n]
		var d1 := (Vector2(p3.x, p3.y) - c).normalized()
		var d2 := (Vector2(n3.x, n3.y) - c).normalized()
		var half := d1.angle_to(d2) * 0.5
		var t := c3.z / tan(absf(half))
		var centre := c + (d1 + d2).normalized() * c3.z / sin(absf(half))
		var a0 := c + d1 * t
		var a1 := c + d2 * t
		var ang0 := (a0 - centre).angle()
		var sweep := wrapf((a1 - centre).angle() - ang0, -PI, PI)
		for k in 7:
			var p := centre + Vector2.from_angle(ang0 + sweep * k / 6.0) * c3.z
			out.append(_w(p.x, p.y))
	return out


## The ring moved `d` metres out (in when negative), corner by corner (a mitre at each), so its
## corners stay matched with the ring's.
func _miter(ring: PackedVector2Array, d: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := ring.size()
	for i in n:
		var p := ring[(i - 1 + n) % n]
		var c := ring[i]
		var q := ring[(i + 1) % n]
		var n1 := _out(ring, p, c)
		var n2 := _out(ring, c, q)
		var m := (n1 + n2).normalized()
		var k := maxf(m.dot(n1), 0.35)
		out.append(c + m * d / k)
	return out


func _build_cedet(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["outline"]
	_o = CD_O
	_a = CD_A
	_b = Vector2(-_a.y, _a.x)   # south, onto the avenue
	var ring := _rounded_ring(CD_RING)
	_g = _ground_under(ring)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var top := CD_GROUND + CD_STOREY * CD_FLOORS
	# The ground floor: shop glass two metres back under the first slab, granite piers on the line.
	var shop := _miter(ring, -1.8)
	_prism(shop, g - 0.6, g + CD_GROUND, CD_SHOP, none, M_GLASS)
	_mode = M_STONE
	_strip(shop, ring, g + CD_GROUND - 0.02, CD_SLAB_SHADE, true)
	# Piers and bay mullions along the store's walls (the south wing's: the avenue, Krucza and the
	# east end), one every 7.2 m.
	var bays: Array[Vector3] = []   # x, z of a bay line and its edge's index
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var length := a.distance_to(b)
		if length < 6.0 or _local((a + b) * 0.5).y < -29.0:
			continue
		var e := (b - a) / length
		var o := _out(ring, a, b)
		var n := floori(length / CD_PIER_STEP)
		var t0 := (length - n * CD_PIER_STEP) * 0.5
		for k in n + 1:
			var p := a + e * (t0 + CD_PIER_STEP * k)
			var c := p - o * 0.55
			var pier := PackedVector2Array([c - e * 0.5 - o * 0.5, c + e * 0.5 - o * 0.5, c + e * 0.5 + o * 0.5, c - e * 0.5 + o * 0.5])
			_prism(pier, g - 0.6, g + CD_GROUND - 0.02, CD_GRANITE, none, M_STONE)
			# The mullion between bays over it, 0.3 m wide and 8 cm proud of the glass.
			_wall(p - e * 0.15 + o * 0.08, p + e * 0.15 + o * 0.08, g + CD_GROUND, g + top, o, CD_FRAME)
	# The glass storeys, then a cream rounded slab at every floor (0.35 m proud, 0.5 m tall).
	_prism(ring, g + CD_GROUND, g + top, CD_GLASS, none, M_GLASS)
	var lip := _miter(ring, 0.35)
	for k in CD_FLOORS:
		var y := g + CD_GROUND + CD_STOREY * k
		_prism(lip, y - 0.12, y + 0.4, CD_SLAB, none, M_STONE)
		_strip(ring, lip, y + 0.4, CD_SLAB)
		_strip(ring, lip, y - 0.12, CD_SLAB_SHADE, true)
	# The ribbed cornice and the roof.
	var crown := _miter(ring, 0.25)
	_prism(crown, g + top, g + top + CD_CORNICE, CD_SLAB, CD_ROOF, M_STONE, M_STONE)
	var roof := g + top + CD_CORNICE
	# The recessed pavilion (F, 2026-11-03): its dark glass storey 2 m back under a cream roof plate,
	# whose shaded soffit reads as the recess from the street.
	var pc := CD_PAV.get_center()
	var pav := _rect(pc.x, pc.y, CD_PAV.size.x * 0.5, CD_PAV.size.y * 0.5)
	_prism(pav, roof, roof + CD_PAV_H, CD_PAVILION, none, M_GLASS)
	var y_pl := roof + CD_PAV_H
	var r0 := CD_PLATE_R.position
	var r1 := CD_PLATE_R.end
	var plate := _rect(CD_PLATE_R.get_center().x, CD_PLATE_R.get_center().y, CD_PLATE_R.size.x * 0.5, CD_PLATE_R.size.y * 0.5)
	_prism(plate, y_pl, y_pl + CD_PLATE_T, CD_PLATE, CD_PLATE, M_STONE, M_STONE)
	_mode = M_STONE
	_strip(pav, plate, y_pl - 0.01, CD_UNDER, true)
	# The two wings: the plate's ends sweep up (flat at first, then steeper) to u +-30, open
	# underneath. Top, a dark underside and the tip's edge, in four pieces each.
	for side: float in [-1.0, 1.0]:
		var u_in := r1.x if side > 0.0 else r0.x
		var prev_u := u_in
		var prev_y := y_pl + CD_PLATE_T
		for k in range(1, 5):
			var t := float(k) / 4.0
			var u := u_in + side * CD_WING * t
			var y := y_pl + CD_PLATE_T + CD_WING_RISE * pow(t, 1.7)
			var ia := _w(prev_u, r0.y)
			var ib := _w(prev_u, r1.y)
			var oa := _w(u, r0.y)
			var ob := _w(u, r1.y)
			var slope := Vector2(u - prev_u, y - prev_y).normalized()
			var up := Vector3(-_a.x * slope.y * side, absf(slope.x), -_a.y * slope.y * side).normalized()
			var dt := CD_PLATE_T
			_quad(Vector3(ia.x, prev_y, ia.y), Vector3(ib.x, prev_y, ib.y), Vector3(ob.x, y, ob.y), Vector3(oa.x, y, oa.y), up, CD_PLATE)
			_quad(Vector3(ia.x, prev_y - dt, ia.y), Vector3(ib.x, prev_y - dt, ib.y), Vector3(ob.x, y - dt, ob.y),
					Vector3(oa.x, y - dt, oa.y), -up, CD_UNDER)
			# The wing's two long edges (front and back), so it has a thickness from the avenue.
			for e: int in 2:
				var vv := r1.y if e == 0 else r0.y
				var pa := _w(prev_u, vv)
				var pb := _w(u, vv)
				var n2 := _b if e == 0 else -_b
				_quad(Vector3(pa.x, prev_y - dt, pa.y), Vector3(pb.x, y - dt, pb.y), Vector3(pb.x, y, pb.y), Vector3(pa.x, prev_y, pa.y),
						Vector3(n2.x, 0.0, n2.y), CD_SLAB_SHADE)
			prev_u = u
			prev_y = y
		var ta := _w(prev_u, r0.y)
		var tb := _w(prev_u, r1.y)
		_quad(Vector3(ta.x, prev_y - CD_PLATE_T, ta.y), Vector3(tb.x, prev_y - CD_PLATE_T, tb.y), Vector3(tb.x, prev_y, tb.y),
				Vector3(ta.x, prev_y, ta.y), Vector3(_a.x * side, 0.0, _a.y * side), CD_PLATE)
		# The wing's shadow on the roof deck below it (the sun's from the south, so it falls a
		# little north), a shade that reads from the helicopter as well as from the street.
		var s0 := minf(u_in, prev_u)
		var s1 := maxf(u_in, prev_u)
		var sh := _rect((s0 + s1) * 0.5, (r0.y + r1.y) * 0.5 - 1.0, (s1 - s0) * 0.5, (r1.y - r0.y) * 0.5 - 0.6)
		_quad(Vector3(sh[0].x, roof + 0.06, sh[0].y), Vector3(sh[1].x, roof + 0.06, sh[1].y), Vector3(sh[2].x, roof + 0.06, sh[2].y),
				Vector3(sh[3].x, roof + 0.06, sh[3].y), Vector3.UP, CD_SHADOW)
	# Roof plant (LoD2: a screened box at the back of the pavilion to ~35 m; the orthophoto's fans
	# on the north wing).
	_lbox(0.0, -22.6, 14.0, 3.6, y_pl + CD_PLATE_T, roof + 8.3, CD_PLANT, M_STONE, Color("#8e9296"))
	for k in 6:
		var fp := _w(-16.0 + 3.2 * (k % 3), -50.0 - 3.2 * (k / 3))
		_prism(_circle(fp, 1.0, 8), roof, roof + 0.8, Color("#8e9298"), Color("#55595f"), M_STONE, M_STONE)
	# The loop on the avenue front: three coils of steel tube and an arrowhead pointing west, 35 m
	# across, over the second to fifth storeys: grey-bronze by day, blue neon at night (M_LAMP + 0.5).
	var lc := Vector2(4.0, 2.3)
	var yc := g + 15.8
	var span := 26.0
	var r := 4.5
	var prev := Vector3.ZERO
	for k in 49:
		var t := float(k) / 48.0
		var th := TAU * 3.0 * t
		# The coil leans in and out (0.6 m) so where it crosses itself the tubes pass, not merge.
		var p := _w(lc.x - span * 0.5 + span * t - r * cos(th), lc.y + 0.6 * cos(th))
		var cur := Vector3(p.x, yc + r * sin(th), p.y)
		if k > 0:
			_beam(prev, cur, 0.35, CD_LOOP, false, M_LAMP + 0.5)
		prev = cur
	for s: float in [-1.0, 1.0]:
		var dv := 1.2 + 0.2 * s   # the two barbs a little apart in depth: they meet at the tip
		var tip := _w(lc.x - span * 0.5 - r - 0.6, lc.y + dv)
		var back := _w(lc.x - span * 0.5 - r + 1.8, lc.y + dv)
		_beam(Vector3(tip.x, yc, tip.y), Vector3(back.x, yc + 1.9 * s, back.y), 0.35, CD_LOOP, false, M_LAMP + 0.5)
	_mode = M_STONE
	# Car collision on the mapped outline, but round the Krucza corner on the model's 11 m curve
	# (OSM barely rounds it: the car would stop 3.7 m short of the glass).
	var wedge := Geometry2D.clip_polygons(_rect(-33.0, -1.0, 9.0, 9.0), ring)
	var body := outline
	for wpoly: PackedVector2Array in wedge:
		var left := Geometry2D.clip_polygons(body, wpoly)
		if not left.is_empty():
			body = _largest(left)
	# Hand it to map_builder's slit/notch bridging too (pocket_rings, as `_collide_raw` does).
	_collide(body)
	pocket_rings.append(body)


# --- Bracka and Plac Trzech Krzyży: Vitkac, Jabłkowski's, the Sheraton (photo reports, 2026-11-03) ---

## Vitkac (Bracka 9): six storeys in a dark grey stone and metal skin with horizontal bands and big
## flush square windows, a fully glazed ground floor of shop windows, a set-back glass top storey
## with a planted terrace on the Bracka side; the long block's ends are rounded.
const VITKAC_GROUND := 5.0     # the shop-window storey's top
const VITKAC_FLOOR := 4.2      # the five storeys over it
const VITKAC_EAVE := 26.0      # the stone body's top (OSM: 26 m, the glass top to 31)
const VITKAC_TOP := 30.4       # the set-back glass storey's roof
const VITKAC_CORNER_R := 7.0   # the big curves of its corners
const VITKAC_BAND := Color("#5d5e61")
const VITKAC_BASE := Color("#3f4042")
const VITKAC_GLASS := Color("#2c3238")
const VITKAC_SHOP := Color("#c9b48c")   # warm-lit shop windows behind the glass
const VITKAC_TOP_GLASS := Color("#4a5a66")
const VITKAC_ROOF := Color("#6c6353")
## The Bracka front's two ends (game coords, from the outline): the terrace's trees stand along it.
const VITKAC_BRACKA := [Vector2(-358.7, 327.4), Vector2(-337.9, 391.8)]

## Dom Towarowy Braci Jabłkowskich (Bracka 25, 1914): the front on Bracka in warm ochre render over
## a two-storey base of round-arched shop windows in grey-brown stone, a balustraded balcony band,
## four storeys of tall windows with small relief panels, a cornice with the founders' cartouche,
## an attic storey; the entrance between two fat white Doric columns; a glazed atrium roof.
const JAB_FRONT_MID := Vector2(-579.2, 202.3)   # the middle of the Bracka front (the outline's edge)
const JAB_BASE_TOP := 8.4      # the two-storey base's top (the balcony band)
const JAB_FLOOR := 3.7         # the four storeys over it
const JAB_CORNICE := 24.6
const JAB_ATTIC := 28.2
const JAB_BAYS := 9
const JAB_DOOR := 4        # the middle bay: the entrance
const JAB_BASE := Color("#7d6b5a")
const JAB_TRIM := Color("#e8dcc2")
const JAB_GLASS := Color("#3a3f45")
const JAB_SHOP := Color("#d8c08a")
const JAB_COLUMN := Color("#f0ece2")
const JAB_ROOF := Color("#7d7468")
const JAB_ATRIUM := Color("#9fb3bd")
const JAB_GILT := Color("#c9a24a")

## Sheraton Grand Warsaw (Bolesława Prusa 2) as "Szeraton": seven storeys in white render, the two
## lower ones banded in grey, ribbon windows above, a set-back top storey under an overhanging flat
## roof; three wings run north from the Prusa block with low glass-roofed halls between them; at
## the Plac Trzech Krzyży corner a drum banded in glass and white, crowned by a steel ring frame
## that carries the name. Courts and the west wing from the mapped parts (7.6 m and 10.9 m).
const SHER_BODY := 21.6
const SHER_TOP := 24.6
const SHER_DRUM_C := Vector2(6.0, 681.0)
const SHER_DRUM_R := 6.8
const SHER_DRUM_H := 28.0
const SHER_COURTS := [
	[Vector2(30.4, 646.4), Vector2(32.5, 669.4), Vector2(55.2, 666.7), Vector2(53.2, 649.6), Vector2(49.7, 652.2),
			Vector2(47.1, 649.3), Vector2(43.8, 645.5), Vector2(49.5, 640.8)],
	[Vector2(74.1, 637.3), Vector2(75.6, 664.0), Vector2(95.5, 661.3), Vector2(93.2, 638.8), Vector2(90.3, 641.1),
			Vector2(84.2, 634.4)],
]
const SHER_COURT_H := 7.6
const SHER_WEST := [Vector2(-8.8, 662.0), Vector2(-9.4, 662.2), Vector2(-13.5, 654.8), Vector2(-15.3, 651.3),
		Vector2(-10.6, 649.8), Vector2(-4.0, 647.8), Vector2(-2.0, 651.5), Vector2(0.0, 655.0), Vector2(2.3, 658.8)]
const SHER_WEST_H := 10.9
const SHER_GREY := Color("#9a9c9e")
const SHER_GLASS := Color("#5e6a74")
const SHER_COURT_GLASS := Color("#a9bcc6")
const SHER_STEEL := Color("#b8bec4")
const SHER_ROOF := Color("#a8a9a6")


func _find_bracka() -> void:
	for pair: Array in [["vitkac", "Vitkac"], ["jablkowscy", "Dom Towarowy Braci Jabłkowskich"],
			["sheraton", "Sheraton Grand Warsaw"]]:
		var q := _landmark(pair[1])
		if q.size() < 3:
			continue
		var zone: Array = [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER))]
		if pair[0] == "sheraton":
			zone.append(_circle(SHER_DRUM_C, SHER_DRUM_R + 1.0, 12))
		_add_site(pair[0], zone)
		if not sites.is_empty() and sites[-1]["key"] == pair[0]:
			sites[-1]["ring"] = _simplify(q, 0.4)
			sites[-1]["raw"] = q  # the car's walls: the mapped outline, flush with the houses next door


func _build_vitkac(site: Dictionary) -> void:
	# F, 2026-11-20 ("Vitkac built bad, build it from photos, and the roof with the bar"; his
	# Street View from Al. Jerozolimskie, Apr 2026): a speckled dark granite block whose corners
	# are big curves, its storeys ribbons of dark glass wrapping round them between stone bands,
	# stone fins every few metres across the ribbons, a few big framed windows stacked at the
	# Jerozolimskie corner, a ground floor all shop glass, and on the roof a set-back glass storey
	# behind a glass balustrade, with the roof bar's terrace (parasols, sofas, planters) on the
	# Jerozolimskie end and small trees along Bracka.
	var raw: PackedVector2Array = site["ring"]
	_g = _ground_under(raw)
	var g := _g
	var none := Color(0, 0, 0, 0)
	# The rounded body: the outline pulled in and pushed out again with round joins, which turns
	# every convex corner into a curve of VITKAC_CORNER_R.
	var ring := raw
	var shrunk := Geometry2D.offset_polygon(raw, -VITKAC_CORNER_R, Geometry2D.JOIN_MITER)
	if not shrunk.is_empty():
		var rounded := Geometry2D.offset_polygon(_largest(shrunk), VITKAC_CORNER_R, Geometry2D.JOIN_ROUND)
		if not rounded.is_empty():
			ring = _simplify(_largest(rounded), 0.25)
	# The Jerozolimskie end: the ring's points facing north, for the corner windows and the bar.
	var north := Vector2(-0.30855, -0.95123)
	var c := _centre(ring)
	var far := c
	for q in ring:
		if (q - c).dot(north) > (far - c).dot(north):
			far = q
	# The ground floor: shop glass set 0.4 m back under the stone, warm shop windows on it, slim
	# dark mullions.
	var shop := _largest(Geometry2D.offset_polygon(ring, -0.4, Geometry2D.JOIN_ROUND))
	_prism(shop, g - 0.6, g + VITKAC_GROUND, VITKAC_GLASS, none, M_GLASS)
	# Bays on the simplified ring: on the round join's short, nearly straight pieces two neighbouring
	# bays overlapped in one plane (check_mesh_quality zfight at the Bracka corner).
	_bays(_simplify(shop, 0.4), 0.4, VITKAC_GROUND - 0.5, 4.0, 3.5, VITKAC_SHOP)
	_mullions(shop, g, g + VITKAC_GROUND, 2.0, 0.15, VITKAC_BASE)  # in front of the 0.07-proud shop windows (0.09 fought them)
	_soffit(ring, g + VITKAC_GROUND, VITKAC_BASE)
	# The stone body over it, and per storey a glass ribbon 2 m tall, a hair proud, with stone
	# fins across it every 3.6 m (the photos' panels).
	_prism(ring, g + VITKAC_GROUND, g + VITKAC_EAVE, VITKAC_WALL, none, M_STONE)
	for k in 5:
		var y0 := g + VITKAC_GROUND + VITKAC_FLOOR * k + 1.0
		_band(ring, 0.05, y0, y0 + 2.1, VITKAC_GLASS, M_GLASS)
		_bays(ring, y0 - g - 0.05, y0 - g + 2.15, 3.6, 0.45, VITKAC_WALL)
	# The big framed windows stacked by the Jerozolimskie corner: three storeys of one tall pane
	# each, in a lighter frame (the photo's right-hand bays).
	for side: float in [-1.0, 1.0]:
		var tangent := Vector2(-north.y, north.x) * side
		var at := far + tangent * 9.0
		var o := _nearest_out(ring, at)
		var p := _nearest_on(ring, at) + o * 0.12
		var e := Vector2(-o.y, o.x)
		for k in range(1, 4):
			var y0 := g + VITKAC_GROUND + VITKAC_FLOOR * k + 0.5
			_mode = M_STONE
			_wall(p - e * 2.6, p + e * 2.6, y0 - 0.2, y0 + 3.4, o, VITKAC_BAND)
			_mode = M_GLASS
			_wall(p - e * 2.3 + o * 0.03, p + e * 2.3 + o * 0.03, y0, y0 + 3.2, o, VITKAC_TOP_GLASS)
	_mode = M_STONE
	# The roof: the stone body's top, a parapet with a glass balustrade on it.
	_cap(ring, g + VITKAC_EAVE, VITKAC_ROOF)
	_parapet(ring, g + VITKAC_EAVE, 0.6, VITKAC_BAND)
	_mode = M_GLASS
	_band(_largest(Geometry2D.offset_polygon(ring, -0.15, Geometry2D.JOIN_ROUND)), 0.0, g + VITKAC_EAVE + 0.6,
			g + VITKAC_EAVE + 1.5, VITKAC_TOP_GLASS.lightened(0.25), M_GLASS)
	_mode = M_STONE
	# The set-back glass storey (the restaurant and bar), lit warm at night, its flat roof
	# overhanging a little.
	var top := _simplify(_largest(Geometry2D.offset_polygon(ring, -4.0, Geometry2D.JOIN_ROUND)), 0.4)
	if top.size() >= 3:
		_prism(top, g + VITKAC_EAVE, g + VITKAC_TOP, VITKAC_TOP_GLASS, none, M_PAVILION)
		_mullions(top, g + VITKAC_EAVE, g + VITKAC_TOP, 1.8, 0.05, VITKAC_BASE)
		var lid := _largest(Geometry2D.offset_polygon(top, 0.6, Geometry2D.JOIN_ROUND))
		_prism(lid, g + VITKAC_TOP, g + VITKAC_TOP + 0.45, VITKAC_BASE, VITKAC_ROOF.darkened(0.1), M_STONE, M_STONE)
	# The bar's terrace on the Jerozolimskie end, between the glass storey and the balustrade:
	# cream parasols over low tables, dark sofas, square planters.
	var deck := far - north * 2.2
	var tdir := Vector2(-north.y, north.x)
	for k in range(-3, 4):
		var q := deck + tdir * k * 3.4
		if not Geometry2D.is_point_in_polygon(q, ring) or (top.size() >= 3 and Geometry2D.is_point_in_polygon(q, top)):
			continue
		var y := g + VITKAC_EAVE
		_beam(Vector3(q.x, y, q.y), Vector3(q.x, y + 2.3, q.y), 0.08, VITKAC_BASE)
		_frustum(_circle(q, 1.4, 8), y + 2.2, _circle(q, 0.1, 8), y + 2.7, Color("#efe9dc"), Color("#efe9dc"))
		_prism(_circle(q, 0.4, 8), y, y + 0.7, Color("#3a3a3c"), Color("#d9d2c4"), M_STONE, M_STONE)
		var sofa := q + north * 1.0
		_prism(_rect_at(sofa, tdir, 1.9, 0.8), y, y + 0.45, Color("#2b2b2e"), Color("#3a3a3e"), M_STONE, M_STONE)
		if k % 2 == 0:
			var pl := q - tdir * 1.7
			_prism(_rect_at(pl, tdir, 0.8, 0.8), y, y + 0.7, VITKAC_BASE, Color("#4f3f2f"), M_STONE, M_STONE)
			_frustum(_circle(pl, 0.5, 6), y + 0.7, _circle(pl, 0.1, 6), y + 1.9, DOM_LEAF, DOM_LEAF)
	# The terrace's small trees along the Bracka side.
	var a: Vector2 = VITKAC_BRACKA[0]
	var b: Vector2 = VITKAC_BRACKA[1]
	var e2 := (b - a).normalized()
	var inward := -_out(raw, a, b)
	var length := a.distance_to(b)
	var t := 12.0
	while t < length - 8.0:
		_varso_tree(a + e2 * t + inward * 2.0, g + VITKAC_EAVE, 2.8, 0.9)
		t += 7.5
	# The name on the Bracka front, high up.
	var word := "VIPKAC"
	var out := _out(raw, a, b)
	var mid := (a + b) * 0.5 + out * 0.15
	var k2 := 9.0 / Neon.length_of(word)
	signs.append([word, Vector3(mid.x, g + VITKAC_EAVE - 3.6, mid.y), Vector3(out.x, 0.0, out.y), k2, Color(1.0, 0.92, 0.75)])
	_collide_raw(site)


## The outward normal of `ring`'s edge nearest to p.
func _nearest_out(ring: PackedVector2Array, p: Vector2) -> Vector2:
	var best := INF
	var o := Vector2.UP
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var q := Geometry2D.get_closest_point_to_segment(p, a, b)
		if q.distance_to(p) < best and a.distance_to(b) > 0.3:
			best = q.distance_to(p)
			o = _out(ring, a, b)
	return o


## The point of `ring`'s outline nearest to p.
func _nearest_on(ring: PackedVector2Array, p: Vector2) -> Vector2:
	var best := INF
	var r := p
	for i in ring.size():
		var q := Geometry2D.get_closest_point_to_segment(p, ring[i], ring[(i + 1) % ring.size()])
		if q.distance_to(p) < best:
			best = q.distance_to(p)
			r = q
	return r


## A rectangle `l` long along `dir` and `w` across, centred at c.
func _rect_at(c: Vector2, dir: Vector2, l: float, w: float) -> PackedVector2Array:
	var d := dir.normalized()
	var n := Vector2(-d.y, d.x)
	var hl := d * l * 0.5
	var hw := n * w * 0.5
	return PackedVector2Array([c - hl - hw, c + hl - hw, c + hl + hw, c - hl + hw])


func _build_jablkowscy(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	var g := _g
	var none := Color(0, 0, 0, 0)
	# The Bracka front: the ring's edge nearest JAB_FRONT_MID.
	var n := ring.size()
	var fi := 0
	var best := INF
	for i in n:
		var d := JAB_FRONT_MID.distance_to(Geometry2D.get_closest_point_to_segment(JAB_FRONT_MID, ring[i], ring[(i + 1) % n]))
		if ring[i].distance_to(ring[(i + 1) % n]) > 20.0 and d < best:
			best = d
			fi = i
	var fa := ring[fi]
	var fb := ring[(fi + 1) % n]
	var flen := fa.distance_to(fb)
	_o = fa
	_a = (fb - fa) / flen
	_b = _out(ring, fa, fb)
	var pitch := flen / JAB_BAYS
	var door := JAB_DOOR
	var skip := _rect(flen * 0.5, 0.0, flen * 0.5 + 0.3, 1.5)
	# The other fronts' windows first, then the mass: the stone base, the render, the cornice, the attic.
	_bays(ring, 1.0, 6.4, 4.0, 2.4, JAB_GLASS, skip)
	for k in 4:
		var y0 := JAB_BASE_TOP + JAB_FLOOR * k + 0.9
		_bays(ring, y0, y0 + 2.3, 2.8, 1.2, JAB_GLASS, skip)
	# The front's windows: in each bay two tall windows a floor, a relief panel under each pair.
	var front := 0.07
	_mode = M_GLASS
	for k in 4:
		var y0 := g + JAB_BASE_TOP + JAB_FLOOR * k + 0.9
		for j in JAB_BAYS:
			var u := (j + 0.5) * pitch
			for sd: float in [-1.0, 1.0]:
				var wu := u + sd * pitch * 0.23
				_wall(_w(wu - 0.6, front), _w(wu + 0.6, front), y0, y0 + 2.3, _b, JAB_GLASS, wu)
	_mode = M_STONE
	for k in 3:
		var y0 := g + JAB_BASE_TOP + JAB_FLOOR * (k + 1) + 0.15
		for j in JAB_BAYS:
			var u := (j + 0.5) * pitch
			_wall(_w(u - pitch * 0.36, 0.04), _w(u + pitch * 0.36, 0.04), y0, y0 + 0.55, _b, JAB_TRIM)
	# The base's round-arched shop windows (the middle bay is the entrance), a frame behind each.
	for j in JAB_BAYS:
		if j == door:
			continue
		var at := _w((j + 0.5) * pitch, 0.0)
		_arch_panel(at, _a, _b, pitch * 0.38 + 0.25, g + 0.4, g + 6.0, JAB_TRIM, 0.04, M_STONE)
		_arch_panel(at, _a, _b, pitch * 0.38, g + 0.6, g + 6.0, JAB_SHOP, 0.08, M_GLASS)
	_prism(ring, g - 0.6, g + JAB_BASE_TOP, JAB_BASE, none, M_STONE)
	_prism(ring, g + JAB_BASE_TOP, g + JAB_CORNICE, JAB_WALL, none, M_STONE)
	var eave := _largest(Geometry2D.offset_polygon(ring, 0.5, Geometry2D.JOIN_MITER))
	_prism(eave, g + JAB_CORNICE, g + JAB_CORNICE + 0.8, JAB_TRIM, JAB_TRIM.darkened(0.1), M_STONE, M_STONE)
	var attic := _largest(Geometry2D.offset_polygon(ring, -0.9, Geometry2D.JOIN_MITER))
	if attic.size() >= 3:
		_bays(attic, JAB_CORNICE + 1.3, JAB_ATTIC - 0.6, 2.8, 1.0, JAB_GLASS)
		_prism(attic, g + JAB_CORNICE + 0.8, g + JAB_ATTIC, JAB_WALL.lightened(0.06), JAB_ROOF, M_STONE, M_STONE)
	# The slim piers between the shop windows and the balcony band with its balustrade.
	for j in JAB_BAYS + 1:
		_lbox(j * pitch, 0.15, 0.28, 0.15, g - 0.6, g + JAB_BASE_TOP, JAB_BASE.lightened(0.08), M_STONE)
	_lbox(flen * 0.5, 0.45, flen * 0.5, 0.45, g + JAB_BASE_TOP - 0.1, g + JAB_BASE_TOP + 0.25, JAB_TRIM, M_STONE)
	for j in JAB_BAYS * 2 + 1:
		_lbox(j * pitch * 0.5, 0.8, 0.12, 0.12, g + JAB_BASE_TOP + 0.25, g + JAB_BASE_TOP + 1.05, JAB_TRIM, M_STONE)
	_lbox(flen * 0.5, 0.8, flen * 0.5, 0.15, g + JAB_BASE_TOP + 1.05, g + JAB_BASE_TOP + 1.2, JAB_TRIM, M_STONE)
	# The entrance: a dark door with a fanlight between two fat white Doric columns under a lintel.
	var du := (door + 0.5) * pitch
	_mode = M_GLASS
	_wall(_w(du - 1.3, 0.07), _w(du + 1.3, 0.07), g + 0.05, g + 3.8, _b, JAB_GLASS.darkened(0.2), du)
	_arch_panel(_w(du, 0.0), _a, _b, 1.3, g + 3.8, g + 4.6, JAB_SHOP, 0.07, M_GLASS)
	_mode = M_STONE
	for sd: float in [-1.0, 1.0]:
		_column(du + sd * 2.0, 0.75, 0.45, g - 0.2, g + 6.6, JAB_COLUMN)
	_lbox(du, 0.7, 2.8, 0.65, g + 6.6, g + 7.3, JAB_COLUMN, M_STONE)
	# The shop's name over the entrance (a generic word, no brand) and the cartouche on the cornice.
	var word := "DOM MODY"
	var at := _w(du, 1.4)
	signs.append([word, Vector3(at.x, g + 6.9, at.y), Vector3(_b.x, 0.0, _b.y), 4.2 / Neon.length_of(word), Color(1.0, 0.88, 0.62)])
	_lbox(flen * 0.5, 0.2, 1.1, 0.25, g + JAB_CORNICE + 0.8, g + JAB_CORNICE + 2.6, JAB_TRIM, M_STONE)
	var cart := _w(flen * 0.5, 0.47)
	_disc(Vector3(cart.x, g + JAB_CORNICE + 1.7, cart.y), Vector3(_b.x, 0.0, _b.y), 0.6, 8, JAB_GILT)
	# The atrium's glass roof in the middle of the block (the ortho's x -600..-575, z 200..220).
	_hip(16.0, -11.5, 7.0, 5.0, g + JAB_ATTIC, 1.6, JAB_ATRIUM)
	_collide_raw(site)


func _build_sheraton(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	var g := _g
	var none := Color(0, 0, 0, 0)
	# The tall body: the outline less the two low halls and the lower west wing.
	var body := ring
	var lows: Array[PackedVector2Array] = []
	for c: Array in SHER_COURTS:
		lows.append(PackedVector2Array(c))
	lows.append(PackedVector2Array(SHER_WEST))
	for low in lows:
		var grown := _largest(Geometry2D.offset_polygon(low, 0.2, Geometry2D.JOIN_MITER))
		var cut := Geometry2D.clip_polygons(body, grown)
		if not cut.is_empty():
			body = _largest(cut)
	body = _simplify(body, 0.5)
	# The ribbon windows of the five upper storeys and the grey bands of the two lower ones.
	for k in 5:
		var y := g + 8.2 + 2.7 * k
		_band(body, 0.07, y, y + 1.45, SHER_GLASS, M_GLASS)
	for k in 4:
		var y := g + 1.0 + 1.6 * k
		_band(body, 0.06, y, y + 0.7, SHER_GREY)
	_prism(body, g - 0.6, g + SHER_BODY, SHER_WHITE, none, M_STONE)
	_mode = M_STONE
	_cap(body, g + SHER_BODY, SHER_ROOF)
	# The set-back top storey under its overhanging flat roof.
	var top := _simplify(_largest(Geometry2D.offset_polygon(body, -1.4, Geometry2D.JOIN_MITER)), 0.5)
	if top.size() >= 3:
		_prism(top, g + SHER_BODY, g + SHER_TOP, SHER_GLASS.lightened(0.1), none, M_GLASS)
		var lid := _largest(Geometry2D.offset_polygon(top, 1.8, Geometry2D.JOIN_MITER))
		_prism(lid, g + SHER_TOP, g + SHER_TOP + 0.6, SHER_WHITE, SHER_ROOF, M_STONE, M_STONE)
	# The low halls between the wings under glass, and the west wing.
	for k in SHER_COURTS.size():
		var c := lows[k]
		_bays(c, 1.0, 5.6, 3.0, 2.2, SHER_GLASS)
		_prism(c, g - 0.6, g + SHER_COURT_H, SHER_WHITE, SHER_COURT_GLASS, M_STONE, M_STONE)
	var west := lows[lows.size() - 1]
	kit_night("hotel_grid")
	_bays(west, 1.2, 3.4, 3.0, 1.8, SHER_GLASS, PackedVector2Array(), M_PAVILION)
	_bays(west, 4.6, 6.6, 3.0, 1.8, SHER_GLASS, PackedVector2Array(), M_PANE)
	_bays(west, 7.8, 9.8, 3.0, 1.8, SHER_GLASS, PackedVector2Array(), M_PANE)
	_prism(west, g - 0.6, g + SHER_WEST_H, SHER_WHITE, SHER_ROOF, M_STONE, M_STONE)
	# The corner drum: bands of glass and white, its cap, then the steel ring frame with the name.
	var drum := _circle(SHER_DRUM_C, SHER_DRUM_R, 16)
	var y := g - 0.6
	var lv := 0
	while y < g + SHER_DRUM_H - 0.5:
		var glass := lv % 2 == 1
		var h := 2.0 if glass else 1.4
		var y1 := minf(y + h, g + SHER_DRUM_H)
		var mode := M_STONE
		if glass:
			mode = M_PAVILION if lv == 1 else M_GLASS
		_prism(drum, y, y1, SHER_GLASS if glass else SHER_WHITE, none, mode)
		y = y1
		lv += 1
	_mode = M_STONE
	_cap(drum, g + SHER_DRUM_H, SHER_ROOF)
	var hoop := _circle(SHER_DRUM_C, SHER_DRUM_R - 0.4, 16)
	for k in 8:
		_lbox_at(hoop[k * 2], 0.12, g + SHER_DRUM_H, g + SHER_DRUM_H + 4.2, SHER_STEEL)
	_parapet(hoop, g + SHER_DRUM_H + 3.4, 0.8, SHER_STEEL)
	var word := "SZERATON"
	for d: Vector2 in [Vector2(0, 1), Vector2(-1, 0)]:
		var at := SHER_DRUM_C + d * (SHER_DRUM_R - 0.3)
		signs.append([word, Vector3(at.x, g + SHER_DRUM_H + 0.5, at.y), Vector3(d.x, 0.0, d.y),
				8.0 / Neon.length_of(word), Color(1.0, 0.95, 0.85)])
	# Three flag poles on the Prusa side, by the drum.
	for k in 3:
		var p := SHER_DRUM_C + Vector2(10.0 + 3.0 * k, 9.0)
		_lbox_at(p, 0.08, g - 0.2, g + 9.0, SHER_STEEL)
		var cols := [Color("#f2efe8"), Color("#d6283a"), Color("#2a4d8f")]
		_mode = M_STONE
		_wall(p + Vector2(0.08, 0.0), p + Vector2(1.9, 0.0), g + 7.4, g + 8.7, Vector2(0, 1), cols[k])
	_collide_raw(site)
	_collide(drum)


# --- Świętokrzyska's big three: Poczta Główna and PAST-a (2026-11-03, from the Mac photo reports

## Poczta Główna, Świętokrzyska 31/33: the eight-storey block from Świętokrzyska back to the
## street behind, round a glazed central hall. The mass stays LoD2's (a kept skin in its pale
## salmon plaster, SKINS); the model adds what the photo shows from the street: the round corner
## tower at Jasna under a grey-silver dome and lantern, a colonnade of six white columns two
## storeys high before the glazed entrance under a red band with POCZTA (a parody of the
## operator's band), a recessed white window strip beside it, the tall arched windows of the
## corner's ground floor, a cornice under the top storey, and the hall's roof (LoD2's hip) glazed.
## Frame: u west along the Świętokrzyska face from its east end, +v out to the street.
const POCZTA_O := Vector2(-906.2, -164.7)
const POCZTA_AXIS := Vector2(-0.9493, 0.3146)
const POCZTA_FACE := 54.4                  # the straight face's length (u)
const POCZTA_DOME := Vector2(-0.5, -4.5)   # the corner tower's centre (u, v): ortho (-905, -159)
const POCZTA_ENTRY := 26.5                 # the colonnade's middle (u): on the hall's axis
const POCZTA_HALL := Rect2(11.5, -31.2, 30.5, 15.8)  # LoD2's hall (u, v), eaves ~8 m, ridge 13.2 m
const POCZTA_WALL := "#ecd2c2"   # F's look check (2026-11-03): pale warm stone with a pink cast
const POCZTA_ROOF := "#77706b"
const POCZTA_WHITE := Color("#f0ece4")
const POCZTA_RED := Color("#c0262d")
const POCZTA_SILVER := Color("#a7acb0")
const POCZTA_GLASS := Color("#3a454e")
const POCZTA_HALL_GLASS := Color("#7a8d98")
const POCZTA_SIGN := Color(1.0, 0.86, 0.35)


func _build_poczta(site: Dictionary) -> void:
	_o = POCZTA_O
	_a = POCZTA_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under((site["zone"] as Array)[0])
	var g := _g
	var wall := Color(POCZTA_WALL)
	var none := Color(0, 0, 0, 0)
	var e := POCZTA_ENTRY
	# the entrance (F's look check, 2026-11-03): a shallow recess in the front, framed by two
	# piers in the wall's stone, its back the dark glazing; the six columns stand in it, half in
	# the front's plane, under a white entablature flush with the front; over them the red band
	# with the name is a canopy reaching out over the pavement, white underneath
	_mode = M_GLASS
	_wall(_w(e + 8.6, 0.08), _w(e - 8.6, 0.08), g + 0.2, g + 8.2, _b, POCZTA_GLASS)
	_mode = M_STONE
	for sd: float in [-1.0, 1.0]:
		_lbox(e + sd * 9.25, 0.45, 0.65, 0.45, g - 0.4, g + 8.2, wall, M_STONE, wall.darkened(0.05))
	_lbox(e, 0.55, 8.6, 0.55, g - 0.4, g + 0.25, POCZTA_WHITE.darkened(0.12), M_STONE, POCZTA_WHITE.darkened(0.06))
	for k in 6:
		_column(e - 8.0 + k * 3.2, 0.55, 0.42, g + 0.25, g + 8.2, POCZTA_WHITE)
	_lbox(e, 0.5, 9.9, 0.5, g + 8.2, g + 9.0, POCZTA_WHITE, M_STONE, POCZTA_WHITE.darkened(0.05))
	_lbox(e, 1.5, 9.9, 1.5, g + 9.0, g + 10.4, POCZTA_RED, M_STONE, POCZTA_RED.darkened(0.25))
	_soffit(_rect(e, 1.5, 9.9, 1.5), g + 8.98, POCZTA_WHITE.darkened(0.08))
	var at := _w(e, 3.0)
	signs.append(["POCZTA", Vector3(at.x, g + 9.1, at.y), Vector3(_b.x, 0.0, _b.y), 0.55, POCZTA_SIGN])
	_collide(_rect(e, 0.55, 9.9, 0.55))
	# the recessed white window strip east of the entrance, from the pavement to the cornice
	var su := e - 12.0
	_lbox(su, 0.1, 1.1, 0.12, g - 0.2, g + 27.5, POCZTA_WHITE, M_STONE, POCZTA_WHITE)
	_mode = M_GLASS
	_wall(_w(su + 0.5, 0.26), _w(su - 0.5, 0.26), g + 3.6, g + 26.8, _b, POCZTA_GLASS)
	_mode = M_STONE
	# the corner's tall arched windows at street level, and the cornice under the top storey
	for u: float in [4.2, 7.8, 11.4]:
		_arch_win(_w(u, 0.0), -_a, _b, 1.05, g + 0.4, g + 4.4, POCZTA_GLASS)
	_lbox((4.5 + POCZTA_FACE - 0.5) * 0.5, 0.2, (POCZTA_FACE - 0.5 - 4.5) * 0.5, 0.45, g + 26.2, g + 26.7,
			POCZTA_WHITE.darkened(0.08), M_STONE, POCZTA_WHITE.darkened(0.12))
	# the corner tower: a drum from the ground (hidden in the mass below the roof) up past the
	# roof, a ring cornice, the dome in four bands, a lantern and its point
	var c := _w(POCZTA_DOME.x, POCZTA_DOME.y)
	_prism(_circle(c, 3.6, 14), g - 0.5, g + 33.0, wall, none, M_MONUMENT)
	_prism(_circle(c, 4.0, 14), g + 30.0, g + 30.6, POCZTA_WHITE, POCZTA_WHITE, M_STONE, M_STONE)
	_prism(_circle(c, 3.95, 14), g + 33.0, g + 33.6, POCZTA_WHITE, POCZTA_WHITE, M_STONE, M_STONE)
	var angles := [0.0, 0.45, 0.85, 1.2, 1.45]
	for k in 4:
		var a0: float = angles[k]
		var a1: float = angles[k + 1]
		_mode = M_STONE
		_frustum(_circle(c, 3.75 * cos(a0), 14), g + 33.6 + 4.0 * sin(a0),
				_circle(c, 3.75 * cos(a1), 14), g + 33.6 + 4.0 * sin(a1), POCZTA_SILVER,
				POCZTA_SILVER if k == 3 else none)
	var top := g + 33.6 + 4.0 * sin(1.45)
	_prism(_circle(c, 0.45, 8), top, top + 1.1, POCZTA_WHITE, POCZTA_SILVER, M_STONE, M_STONE)
	_frustum(_circle(c, 0.55, 8), top + 1.1, _circle(c, 0.08, 8), top + 1.8, POCZTA_SILVER, POCZTA_SILVER)
	# the central hall: LoD2's hipped roof glazed (a little over it), on walls hidden in LoD2's
	var hc := POCZTA_HALL.get_center()
	var hu := POCZTA_HALL.size.x * 0.5
	var hv := POCZTA_HALL.size.y * 0.5
	_prism(_rect(hc.x, hc.y, hu - 0.4, hv - 0.4), g - 0.5, g + 8.0, wall, none, M_STONE)
	_mode = M_GLASS_ROOF
	_frustum(_rect(hc.x, hc.y, hu + 0.3, hv + 0.3), g + 8.0, _rect(hc.x, hc.y, hu + 0.3 - (hv + 0.15), 0.15),
			g + 13.5, POCZTA_HALL_GLASS, POCZTA_HALL_GLASS)
	_mode = M_STONE


## PAST-a, Zielna 37/39 (1904-1908, the Swedish telephone company's exchange; in the Uprising the
## German strongpoint taken by the Kiliński Battalion on 20 August 1944). OpenStreetMap maps it as
## one 54 m block and LoD2 has no model of it, so this is a model on its outline: a grey base
## with the door, the Uprising plaque and nothing funny (warsaw-tone), the grey-brown tower of
## pilaster strips (M_MONUMENT) to a cornice, the top storey an open loggia of tall round arches
## (five on the long faces), a crenellated parapet like a castle's, and on the roof the gilt
## anchor sign; two long white-and-red banners hang on the Zielna face. Its lower wings north and
## south along Zielna stay LoD2's. Frame: u south along the Zielna face, +v out to the street.
const PASTA_O := Vector2(-1201.5, -267.9)
const PASTA_AXIS := Vector2(0.3543, 0.9353)
const PASTA_LOGGIA := 43.0   # the cornice under the loggia storey (over the ground)
const PASTA_TOP := 49.5      # the loggia's top, where the merlons start (~51.5 m with them)
const PASTA_BASE := Color("#5b534c")
const PASTA_TRIM := Color("#9c9083")
const PASTA_DARK := Color("#2b2826")
const PASTA_ROOF := Color("#5d5955")
const PASTA_STONE := Color("#ece7dc")
const PASTA_RED := Color("#c8303a")


func _find_pasta() -> void:
	var outline := _landmark("PAST-a")
	if outline.size() < 3:
		return
	_add_site("pasta", [outline])
	if not sites.is_empty() and sites[-1]["key"] == "pasta":
		sites[-1]["ring"] = _simplify(outline, 0.8)


func _build_pasta(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	var g := _g
	var none := Color(0, 0, 0, 0)
	# the loggia's arches first (they stand off the wall by cm, so the wall behind stays whole)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var l := a.distance_to(b)
		if l < 4.5:
			continue
		var n := clampi(roundi(l / 4.6), 1, 5)
		var e := (b - a) / l
		var out := _out(ring, a, b)
		var pitch := l / n
		var hw := minf(1.25, pitch * 0.3)
		for k in n:
			var p := a + e * (pitch * (k + 0.5))
			_arch_panel(p, e, out, hw + 0.3, g + PASTA_LOGGIA + 0.9, g + PASTA_TOP - 1.2 - hw, PASTA_TRIM, 0.04, M_STONE)
			_arch_panel(p, e, out, hw, g + PASTA_LOGGIA + 1.2, g + PASTA_TOP - 1.2 - hw, PASTA_DARK, 0.08, M_STONE)
	var base := _largest(Geometry2D.offset_polygon(ring, 0.3, Geometry2D.JOIN_MITER))
	_prism(base, g - 0.6, g + 4.2, PASTA_BASE, PASTA_BASE.lightened(0.05), M_STONE, M_STONE)
	_prism(ring, g + 4.2, g + PASTA_LOGGIA, PASTA_WALL, none, M_MONUMENT)
	var ledge := _largest(Geometry2D.offset_polygon(ring, 0.35, Geometry2D.JOIN_MITER))
	_prism(ledge, g + PASTA_LOGGIA, g + PASTA_LOGGIA + 0.6, PASTA_TRIM, PASTA_TRIM, M_STONE, M_STONE)
	_prism(ring, g + PASTA_LOGGIA + 0.6, g + PASTA_TOP, PASTA_WALL, PASTA_ROOF, M_STONE, M_STONE)
	_attic(ring, g + PASTA_TOP, 2.0, PASTA_WALL.lightened(0.04))
	_collide(ring)
	# the Zielna face: the door, the plaque, the banners (white on the viewer's left when hung)
	_o = PASTA_O
	_a = PASTA_AXIS.normalized()
	_b = Vector2(_a.y, -_a.x)
	_lbox(10.6, 0.3, 1.8, 0.08, g - 0.2, g + 4.0, PASTA_TRIM, M_STONE, PASTA_TRIM)
	_lbox(10.6, 0.35, 1.3, 0.08, g - 0.2, g + 3.5, PASTA_DARK, M_STONE, PASTA_DARK)
	_lbox(14.6, 0.33, 0.75, 0.05, g + 1.4, g + 2.4, PASTA_STONE, M_STONE, PASTA_STONE)
	for u: float in [4.5, 16.7]:
		_lbox(u + 0.45, 0.06, 0.45, 0.04, g + 12.0, g + 36.0, PASTA_STONE, M_STONE, PASTA_STONE)
		_lbox(u - 0.45, 0.06, 0.45, 0.04, g + 12.0, g + 36.0, PASTA_RED, M_STONE, PASTA_RED)
	# the gilt anchor on the roof, facing Zielna, on a low plinth
	var lc := _local(_centre(ring))
	var y0 := g + PASTA_TOP + 0.6
	_lbox(lc.x, lc.y, 0.8, 0.8, g + PASTA_TOP, y0, PASTA_BASE, M_STONE, PASTA_BASE.lightened(0.05))
	var pt := func(s: float, h: float, d: float) -> Vector3:
		var q := _w(lc.x + s, lc.y + d)
		return Vector3(q.x, y0 + h, q.y)
	var line := [[0.0, 0.1, 0.0, 4.2], [0.0, 4.2, 0.9, 4.2], [0.9, 4.2, 1.25, 3.75], [1.25, 3.75, 0.9, 3.3],
			[0.9, 3.3, 0.0, 3.3], [-1.45, 1.8, -1.0, 0.7], [-1.0, 0.7, 0.0, 0.3], [0.0, 0.3, 1.0, 0.7],
			[1.0, 0.7, 1.45, 1.8]]
	for k in line.size():
		var seg: Array = line[k]
		var d := 0.06 * (k % 2)  # every other stroke a little forward, so joints do not z-fight
		_beam(pt.call(seg[0], seg[1], d), pt.call(seg[2], seg[3], d), 0.28, KP_GOLD)


# --- Gmach Banku Gospodarstwa Krajowego (photo report, 2026-11-03) --------------------------------

## The BGK building, Al. Jerozolimskie 7 (Rudolf Świerczyński, 1928-31), next to Vitkac towards
## Nowy Świat, from the Mac photo gather (docs/landmarks/photo-reports/bgk.md: 8 Commons photos, the
## ortho, the OSM outline checked on it). OpenStreetMap leaves the outline unnamed (an 'office',
## 27.4 m): found by a point in it. A grey granite block: a darker 5.5 m base of grouped tall
## windows, four rusticated storeys of paired windows in stone bays, a string course, two smooth
## storeys, the heavy cornice at 26 m and a set-back attic of small windows; the two corner blocks
## (the Bracka end and the Nowy Świat corner) rise two storeys more, the east one with the relief
## frieze under its top; the gilded monogram over the middle of the Jerozolimskie front between two
## pilasters. On the roof the energy group's signs, as the parody PEGE (F, 2026-11-20).
## Frame: u along the Jerozolimskie front from its west end, +v out of it (north). Spec bgk.md.
const BGK_AT := Vector2(-262.0, 312.0)       # a point in the outline (OSM relation 71489)
const BGK_O := Vector2(-298.0, 301.0)        # the front's west end
const BGK_A := Vector2(0.95123, -0.30855)    # along the front, to (-229.6, 278.9)
const BGK_FRONT := 71.9
const BGK_BASE := 5.5
const BGK_FLOOR := 3.3
const BGK_STRING := 18.7     # the string course over the four rusticated storeys
const BGK_CORNICE := 25.6
const BGK_ATTIC := 29.0
const BGK_TOWER := 34.0      # the corner blocks
const BGK_STONE_DARK := Color("#78797a")
const BGK_BASE_COL := Color("#6b6d6e")
const BGK_FRIEZE := Color("#b3b0a6")
const BGK_WINDOW := Color("#4a3a36")   # dark brown frames and glass, seen together
const BGK_GILT := Color("#c8b070")
const BGK_ROOF := Color("#6f7173")
## Points in the two stray roof parts (min height 23.1 m) by the Bracka-Mysia corner.
const BGK_STRAY_PARTS := [Vector2(-289.0, 357.0), Vector2(-312.0, 364.0)]


func _find_bgk() -> void:
	var q := _tallest_at(BGK_AT)
	if q.size() < 3 or not Geometry2D.is_point_in_polygon(BGK_O.lerp(BGK_O + BGK_A * BGK_FRONT, 0.5) + Vector2(-BGK_A.y, BGK_A.x) * 3.0, q):
		return
	var zone: Array = [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER))]
	# F, 2026-11-20 ("two towers on Bracka between the bank and Vitkac, what is that?"): two small
	# OpenStreetMap parts mapped 23-27 m up at the Bracka-Mysia corner, which the city drew as
	# whole towers from the ground. The site replaces them (nothing is built there).
	for at: Vector2 in BGK_STRAY_PARTS:
		for bd in data.get("buildings", []):
			var part := _pts(bd["p"])
			if float(bd.get("mh", 0.0)) > 20.0 and part.size() >= 3 and Geometry2D.is_point_in_polygon(at, part):
				zone.append(_largest(Geometry2D.offset_polygon(part, 0.3, Geometry2D.JOIN_MITER)))
	_add_site("bgk", zone)
	if not sites.is_empty() and sites[-1]["key"] == "bgk":
		sites[-1]["ring"] = _simplify(q, 0.4)
		sites[-1]["raw"] = q


## Paired windows along a ring's walls: a bay every `step` metres holding two panes `w` wide,
## `gap` apart, from h0 to h1 over the ground, 7 cm proud (the BGK's stone bays).
func _pair_bays(ring: PackedVector2Array, h0: float, h1: float, step: float, w: float, gap: float, col: Color) -> void:
	var keep := _mode
	_mode = M_GLASS
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var length := a.distance_to(b)
		var n := floori((length - 1.0) / step)
		if n < 1:
			continue
		var e := (b - a) / length
		var out := _out(ring, a, b)
		var t0 := (length - n * step) * 0.5 + step * 0.5
		for k in n:
			for sd: float in [-1.0, 1.0]:
				var p := a + e * (t0 + k * step + sd * (gap + w) * 0.5) + out * 0.07
				_wall(p - e * w * 0.5, p + e * w * 0.5, _g + h0, _g + h1, out, col, t0 + k * step)
	_mode = keep


func _build_bgk(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	var g := _g
	var none := Color(0, 0, 0, 0)
	_o = BGK_O
	_a = BGK_A
	_b = Vector2(BGK_A.y, -BGK_A.x)   # out of the front, north
	# Windows first (7 cm proud): the base's grouped tall windows, four rusticated storeys and two
	# smooth ones of paired windows.
	_bays(ring, 0.9, BGK_BASE - 0.6, 3.9, 2.6, BGK_WINDOW)
	for k in 6:
		var y0 := BGK_BASE + BGK_FLOOR * k + 0.7 + (0.4 if k >= 4 else 0.0)
		_pair_bays(ring, y0, y0 + 2.0, 3.9, 1.1, 0.5, BGK_WINDOW)
	# The mass: the darker base, the stone, the string course, the cornice.
	_prism(ring, g - 0.6, g + BGK_BASE, BGK_BASE_COL, none, M_STONE)
	_prism(ring, g + BGK_BASE, g + BGK_CORNICE, BGK_STONE, none, M_STONE)
	_band(ring, 0.25, g + BGK_BASE - 0.3, g + BGK_BASE + 0.2, BGK_STONE_DARK)
	_band(ring, 0.3, g + BGK_STRING - 0.1, g + BGK_STRING + 0.5, BGK_STONE_DARK)
	var eave := _largest(Geometry2D.offset_polygon(ring, 0.6, Geometry2D.JOIN_MITER))
	_prism(eave, g + BGK_CORNICE, g + BGK_CORNICE + 0.9, BGK_STONE.lightened(0.05), BGK_ROOF, M_STONE, M_STONE)
	# The set-back attic storey of small square windows.
	var attic := _simplify(_largest(Geometry2D.offset_polygon(ring, -1.6, Geometry2D.JOIN_MITER)), 0.4)
	if attic.size() >= 3:
		_bays(attic, BGK_CORNICE + 1.5, BGK_CORNICE + 2.5, 3.9, 1.0, BGK_WINDOW)
		_prism(attic, g + BGK_CORNICE + 0.9, g + BGK_ATTIC, BGK_STONE.lightened(0.03), BGK_ROOF, M_STONE, M_STONE)
	# The two corner blocks, two storeys over the attic, cut from the outline less 1.2 m.
	var inner := _largest(Geometry2D.offset_polygon(ring, -1.2, Geometry2D.JOIN_MITER))
	var corners := [_rect(6.0, -9.0, 10.0, 11.0), _rect(66.0, -10.0, 12.0, 12.0)]
	for c in corners.size():
		var cut := Geometry2D.intersect_polygons(inner, corners[c])
		if cut.is_empty():
			continue
		var blk := _simplify(_largest(cut), 0.3)
		if blk.size() < 3:
			continue
		var top := BGK_TOWER - (1.0 if c == 0 else 0.0)
		_bays(blk, BGK_ATTIC + 0.8, BGK_ATTIC + 2.6, 3.9, 1.1, BGK_WINDOW)
		_prism(blk, g + BGK_CORNICE + 0.9, g + top, BGK_STONE, BGK_ROOF, M_STONE, M_STONE)
		_parapet(blk, g + top, 0.7, BGK_STONE_DARK)
		if c == 1:  # the relief frieze under the east block's top
			_band(blk, 0.15, g + top - 3.2, g + top - 1.0, BGK_FRIEZE)
	# The middle of the Jerozolimskie front: two pilasters, a tall window between, the gilded
	# monogram on the pier over it.
	var mu := BGK_FRONT * 0.5
	for sd: float in [-1.0, 1.0]:
		_lbox(mu + sd * 2.1, 0.3, 0.45, 0.3, g - 0.6, g + BGK_STRING, BGK_STONE.lightened(0.06), M_STONE)
	_mode = M_GLASS
	_wall(_w(mu - 1.2, 0.07), _w(mu + 1.2, 0.07), g + 0.4, g + 9.0, _b, BGK_WINDOW.darkened(0.1), mu)
	_mode = M_STONE
	var mono := _w(mu, 0.1)
	_disc(Vector3(mono.x, g + 11.2, mono.y), Vector3(_b.x, 0.0, _b.y), 1.0, 10, BGK_GILT)
	# The roof signs (F, 2026-11-20: "add some sign to the bank like real"; his Street View, Apr
	# 2026): the energy group's mark in blue italic capitals with its red and blue swoosh over
	# them on the Bracka corner block, its full name in blue along the attic beside it. As a
	# parody: PEGE, Polska Grupa Energiczna.
	var out3 := Vector3(_b.x, 0.0, _b.y)
	var blue := Color(0.16, 0.32, 0.72)
	var k_m := 7.5 / Neon.length_of("PEGE")
	var mp := _w(6.0, -0.4)
	var y_m := g + BGK_TOWER - 1.0
	signs.append(["PEGE", Vector3(mp.x, y_m + 0.3, mp.y), out3, k_m, blue])
	var arc_h := y_m + 0.3 + Neon.ROW_H * Neon.PIXEL * k_m + 0.4
	for band: Array in [[0.0, Color(0.86, 0.13, 0.2)], [0.45, blue]]:
		var prev := Vector3.INF
		for k in 9:
			var t := float(k) / 8.0
			var q := _w(6.0 - 4.2 + 8.4 * t, -0.5)
			var p3 := Vector3(q.x, arc_h + float(band[0]) + 1.3 * sin(PI * (0.15 + 0.8 * t)), q.y)
			if prev != Vector3.INF:
				_beam(prev, p3, 0.32, band[1], true, M_LAMP)
			# The swoosh's ends stand on slim posts from the roof (no floating sign): one post per end,
			# up to the upper band, through the lower band's end.
			if (k == 0 or k == 8) and float(band[0]) > 0.0:
				_beam(Vector3(p3.x, y_m - 0.4, p3.z), p3, 0.12, Color(0.18, 0.19, 0.21))
			prev = p3
	# The full name is wider than the neon atlas's row (ATLAS_W), so it is two words side by side,
	# laid out along the sign's own reading direction at one scale, 22 m in all.
	var k_n := 22.0 / Neon.length_of("POLSKA GRUPA ENERGICZNA")
	var np := _w(30.0, -1.7)
	var mid := Vector3(np.x, g + BGK_ATTIC + 0.1, np.y)
	var read := Neon.place("POLSKA GRUPA", mid, out3).basis.x.normalized()
	var half := 0.5 * k_n * Neon.length_of("POLSKA GRUPA ENERGICZNA")
	var w1 := k_n * Neon.length_of("POLSKA GRUPA")
	var w2 := k_n * Neon.length_of("ENERGICZNA")
	signs.append(["POLSKA GRUPA", mid - read * (half - 0.5 * w1), out3, k_n, blue])
	signs.append(["ENERGICZNA", mid + read * (half - 0.5 * w2), out3, k_n, blue])
	_collide_raw(site)


# --- Ufficio Primo, Wspólna 62 (spec docs/landmarks/specs/ufficio_primo.md, 2026-11-26) -------------

## The former Presidium of the Government office (Marek Leykam, 1952; offices since 2010-12): a stone
## cube, the same front on all four sides, rusticated all over, eight bays of paired narrow windows
## on six storeys, a deep cornice under a flat roof with the rotunda's drum in the middle, a tall
## bronze door between two bronze guardians on the north and east fronts. OpenStreetMap maps it 17.5 m
## high; the site replaces that block and builds the whole cube from its four corners.
const UP_AT := Vector2(-1026.8, 816.1)       # a point in the OSM outline
## The four corners (game x, z), north-west first, walked north, east, south, west.
const UP_RING := [Vector2(-1051.4, 810.7), Vector2(-1011.3, 796.1), Vector2(-996.7, 835.9), Vector2(-1036.9, 850.5)]
const UP_CORNICE := 22.9     # the cornice slab's foot; its top, the roof, is 1.1 m higher (a slab deep enough to throw a shadow band)
const UP_ROOF := 24.0
## The dome's slate-blue sheet under the white bubbles (3D Tiles orbit views in sun; a paler grey
## lost the bubbles' contrast, Fable's review 2026-11-26).
const UP_DOME := Color("#707785")


func _find_ufficio_primo() -> void:
	var q := _tallest_at(UP_AT)
	if q.size() < 3 or not Geometry2D.is_point_in_polygon(UP_AT, q):
		return
	_add_site("ufficio_primo", [_largest(Geometry2D.offset_polygon(q, 1.0, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "ufficio_primo":
		sites[-1]["ring"] = PackedVector2Array(UP_RING)


func _build_ufficio_primo(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	var g := _g
	var trim := UP_STONE.lightened(0.04)
	# cube: the prism from 0.8 m under the ground to the cornice's foot.
	_prism(ring, g - 0.8, g + UP_CORNICE, UP_STONE, Color(0, 0, 0, 0), M_STONE)
	# The ledges that run round the whole cube (one ring each, so no two overlap at a corner).
	kit_ledge_ring(ring, g, 0.9, UP_STONE.darkened(0.12), 0.12)                    # plinth
	kit_ledge_ring(ring, g + 5.2, 0.25, trim, 0.12)                                # ground_ledge
	kit_ledge_ring(ring, g + 8.6, 0.45, trim, 0.30)                                # string_course
	for y: float in [9.4, 13.4, 17.4]:
		kit_ledge_ring(ring, g + y, 0.15, trim, 0.08)                              # sill_bands
	kit_cornice_ring(ring, g + UP_CORNICE, trim, 1.1, 1.6)                         # cornice
	# The cornice's top is grey sheet metal, not stone (3D Tiles top view): a strip 4 cm over it.
	_strip(ring, _ring_out(ring, 1.6), g + UP_ROOF + 0.04, PAL_ROOF_PALE)
	# roof: the dark membrane inside the cornice slab and the pale parapet band (1.2 m, 0.3 m up).
	_cap(ring, g + UP_ROOF, PAL_ROOF_DARK)
	var inner := _ring_out(ring, -1.2)
	_prism(ring, g + UP_ROOF, g + UP_ROOF + 0.3, PAL_ROOF_PALE, Color(0, 0, 0, 0), M_STONE)
	_strip(inner, ring, g + UP_ROOF + 0.3, PAL_ROOF_PALE)
	for i in inner.size():
		var ia := inner[i]
		var ib := inner[(i + 1) % inner.size()]
		_wall(ia, ib, g + UP_ROOF, g + UP_ROOF + 0.3, -_out(inner, ia, ib), PAL_ROOF_PALE.darkened(0.1))
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		# kit_front's v is to the left of from→to: walk the edge so that is the way out.
		var left := Vector2(-(b - a).y, (b - a).x)
		var w := kit_front(a, b) if left.dot(out) > 0.0 else kit_front(b, a)
		_up_face(g, w, i < 2, trim)   # the north (0) and east (1) fronts have the door
		_up_roof_lights(g, w)
	_up_dome(g, _centre(ring))
	_collide_raw(site)


## roof_lights on the current face: 11 boxes 4.0 m long (across the edge, v) x 2.4 m x 0.5 m, a tan
## frame round a pale glass top inset 0.35 m, 2.7 m apart (nearly touching, the 3D Tiles top view),
## 1.6 m in from the parapet band; 11 is the most that clears the next face's at the corners.
func _up_roof_lights(g: float, w: float) -> void:
	for k in 11:
		var u := w * 0.5 + (k - 5) * 2.7
		_lbox(u, -3.6, 1.2, 2.0, g + UP_ROOF, g + UP_ROOF + 0.5, PAL_SANDSTONE, M_STONE)
		_cap(_rect(u, -3.6, 0.85, 1.65), g + UP_ROOF + 0.53, PAL_GLASS_PALE)


## The dome's profile: (radius, height over the drum's top) from the foot to the crown, a 7 m rise
## in five frustums (the orbit views: a clear cap over the roofline, not a pancake; Fable's review).
const UP_DOME_PROFILE := [Vector2(14.0, 0.0), Vector2(12.5, 1.9), Vector2(10.5, 3.7), Vector2(8.0, 5.25),
		Vector2(5.0, 6.4), Vector2(2.0, 7.0)]


## The height of the dome's surface over the drum's top at radius r (UP_DOME_PROFILE, linear between).
func _up_dome_y(r: float) -> float:
	for i in UP_DOME_PROFILE.size() - 1:
		var a: Vector2 = UP_DOME_PROFILE[i]
		var b: Vector2 = UP_DOME_PROFILE[i + 1]
		if r >= b.x:
			return lerpf(a.y, b.y, clampf((a.x - r) / (a.x - b.x), 0.0, 1.0))
	return 7.0


## drum, dome, bubbles: the pale drum 28 m across and 1.2 m tall with 24 pale vents, the slate dome
## in five frustums (UP_DOME_PROFILE), 71 white bubble skylights 2.1 m across (20 pairs at r 10, a
## staggered ring of 12 at r 7.2, a 1 + 6 + 12 cluster on top), from the 3D Tiles views.
## Ducts (optional in the spec) are left out.
func _up_dome(g: float, c: Vector2) -> void:
	var y0 := g + UP_ROOF
	_prism(_circle(c, 14.0, 16), y0, y0 + 1.2, PAL_PALE_CONCRETE, Color(0, 0, 0, 0), M_STONE)
	for k in 24:
		var ang := TAU * (k + 0.5) / 24.0
		var pa := c + Vector2.from_angle(ang - 0.036) * 13.93
		var pb := c + Vector2.from_angle(ang + 0.036) * 13.93
		_wall(pa, pb, y0 + 0.4, y0 + 0.9, Vector2.from_angle(ang), PAL_WHITE_STONE)  # pale vent boxes (top view)
	var yb := y0 + 1.2
	_mode = M_STONE
	for i in UP_DOME_PROFILE.size() - 1:
		var a: Vector2 = UP_DOME_PROFILE[i]
		var b: Vector2 = UP_DOME_PROFILE[i + 1]
		if i == UP_DOME_PROFILE.size() - 2:
			_frustum(_circle(c, a.x, 16), yb + a.y, _circle(c, b.x, 16), yb + b.y, UP_DOME, UP_DOME)
		else:
			_frustum(_circle(c, a.x, 16), yb + a.y, _circle(c, b.x, 16), yb + b.y, UP_DOME)
	var spots: Array[Vector2] = []
	for k in 20:
		var ang := TAU * k / 20.0
		var radial := Vector2.from_angle(ang)
		var tang := Vector2(-radial.y, radial.x)
		spots.append(c + radial * 10.0 + tang * 1.25)
		spots.append(c + radial * 10.0 - tang * 1.25)
	for k in 12:  # the second, staggered ring (the orbit views)
		spots.append(c + Vector2.from_angle(TAU * (k + 0.5) / 12.0) * 7.2)
	spots.append(c)
	for k in 6:
		spots.append(c + Vector2.from_angle(TAU * k / 6.0) * 2.3)
	for k in 12:
		spots.append(c + Vector2.from_angle(TAU * (k + 0.5) / 12.0) * 4.5)
	for p: Vector2 in spots:
		var y := yb + _up_dome_y(p.distance_to(c)) - 0.05
		_pyramid(_circle(p, 1.05, 6), y, y + 0.7, PAL_WHITE_STONE)   # a 6-sided low cone, 2.1 m across (top view): 6 triangles


## One face of Ufficio Primo in the frame kit_front has set: width `w`, v out. Parts as the spec's
## table: rustication, basement_lights, ground_windows, first_frames + first_pairs, tall_pairs,
## top_pairs, then (north and east) doors, door_frames, pedestals and guardians.
func _up_face(g: float, w: float, door: bool, trim: Color) -> void:
	# rustication: grooves 0.75 m to the string course, 1.0 m above it to the frieze.
	# Flat dark quads (two triangles a groove) instead of kit_bands' boxes (ten): 92 grooves a
	# face would take 3,700 triangles of the 4,200.
	_mode = M_STONE
	for band: Array in [[0.9, 8.6, 0.75], [8.6, 22.4, 1.0]]:
		var y := g + float(band[0]) + float(band[2])
		while y + 0.15 < g + float(band[1]):
			_wall(_w(0.05, 0.03), _w(w - 0.05, 0.03), y, y + 0.15, _b, UP_STONE.darkened(0.2))
			y += float(band[2])
	var bays := _spread(2.2, w - 2.2, 8)
	var open: Array = []
	for k in bays.size():
		if not (door and (k == 3 or k == 4)):
			open.append(bays[k])
	# basement_lights under each ground window (past the plinth's 0.12 proud).
	kit_panes(open, [g + 0.3], 0.9, 0.4, PAL_GLASS_DARK, 0.14)
	# ground_windows: one per bay, sill 1.5 m, pane 1.2 x 2.6 m.
	for u: float in open:
		kit_window(u, g + 1.5, 2.6, Win.SILL, trim, PAL_GLASS_DARK, 0.6)
	# first_frames: one raised stone frame round each pair (2.3 x 1.9 m, 0.10 proud), panes in front.
	for u: float in bays:
		kit_ledge(u - 1.15, u + 1.15, g + 6.15, 1.9, trim, 0.10)
	var pair := []
	for u: float in bays:
		pair.append(u - 0.6)
		pair.append(u + 0.6)
	kit_panes(pair, [g + 6.3], 0.8, 1.5, PAL_GLASS_DARK, 0.12)                 # first_pairs
	kit_panes(pair, [g + 9.6, g + 13.6, g + 17.6], 0.75, 2.4, PAL_GLASS_DARK)   # tall_pairs
	var top := []
	for u: float in bays:
		top.append(u - 0.5)
		top.append(u + 0.5)
	kit_panes(top, [g + 21.6], 0.6, 0.6, PAL_GLASS_DARK)                       # top_pairs
	if not door:
		return
	var m := w * 0.5
	# doors: the leaf 2.2 m wide (hw 1.1), 0.9 m up on the plinth, head under the frame's lintel.
	kit_door(m, g + 0.9, 3.8, 1.1, trim, PAL_BRONZE)
	# door_frames: a stone frame 0.4 m wide, 0.25 m proud, 3.0 x 5.0 m round the door.
	kit_ledge(m - 1.5, m - 1.1, g, 5.0, trim, 0.25)
	kit_ledge(m + 1.1, m + 1.5, g, 5.0, trim, 0.25)
	kit_ledge(m - 1.1, m + 1.1, g + 4.6, 0.4, trim, 0.25)
	# pedestals and guardians: 2.6 m out of the frame, 3.2 m each side of the middle.
	for sd: float in [-1.0, 1.0]:
		var pu := m + sd * 3.2
		_lbox(pu, 2.85, 0.45, 0.45, g, g + 1.2, UP_STONE.darkened(0.08))
		_kp_figure(pu, 2.85, g + 1.2, 2.2, PAL_BRONZE)


# --- Komuna Warszawa (docs/landmarks/specs/komuna_warszawa.md) ---------------------------------

const KOMUNA_ORIGIN := Vector2(-1279.0, 787.0)
const KOMUNA_AXIS := Vector2(0.946, -0.326)
const KOMUNA_BRICK := Color("#9d7060")
const KOMUNA_CONCRETE := Color("#c2bdb0")
const KOMUNA_ROOF := Color("#55585a")
const KOMUNA_FRAME := Color("#e8e8dd")
const KOMUNA_GLASS := Color("#6c7881")


func _find_komuna_warszawa() -> void:
	var school := _landmark("Komuna Warszawa")
	if school.size() < 3:
		return
	# The connected link and hall have separate OSM shells and LoD2 runs. Their mapped
	# rings also work when the prebuilt index carries only the named landmark outline.
	var link := PackedVector2Array([Vector2(-1300.1, 787.5), Vector2(-1297.1, 796.1),
			Vector2(-1302.2, 797.9), Vector2(-1305.7, 789.6)])
	var hall := PackedVector2Array([Vector2(-1297.1, 796.1), Vector2(-1293.2, 807.1),
			Vector2(-1314.6, 814.5), Vector2(-1318.5, 803.8), Vector2(-1302.2, 797.9)])
	_add_site("komuna_warszawa", [school, link, hall])


## Emilii Plater 31 has two offset classroom wings and a lower former gym to the west.
func _build_komuna_warszawa(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(KOMUNA_ORIGIN, KOMUNA_ORIGIN + KOMUNA_AXIS)
	var classrooms := _lpoly([[-20.1, -21.2], [-12.4, -21.2], [-12.4, -18.9],
		[-10.0, -18.9], [-10.0, -21.2], [-2.4, -21.2], [-2.4, -2.7],
		[19.7, -2.7], [19.7, 21.5], [12.0, 21.5], [12.0, 19.3], [9.7, 19.3],
		[9.7, 21.5], [1.9, 21.5], [1.9, 2.7], [-20.1, 2.7]])
	var eave := _g + 12.6
	for i in classrooms.size():
		var a := classrooms[i]
		var b := classrooms[(i + 1) % classrooms.size()]
		var along_wing := absf((b - a).dot(KOMUNA_AXIS)) < 0.35 and a.distance_to(b) > 6.0
		var wall := KOMUNA_CONCRETE if along_wing else KOMUNA_BRICK
		_wall(a, b, _g - 0.9, eave, _out(classrooms, a, b), wall)
	_cap(classrooms, eave, KOMUNA_ROOF)
	# The classroom ridges run across the flat connector, behind the end recesses.
	kit_front(KOMUNA_ORIGIN, KOMUNA_ORIGIN + Vector2(-KOMUNA_AXIS.y, KOMUNA_AXIS.x))
	_gable(-18.9, -2.7, 11.25, 8.85, eave, 1.2, KOMUNA_BRICK, KOMUNA_ROOF)
	_gable(19.3, 2.7, -10.8, 8.9, eave, 1.3, KOMUNA_BRICK, KOMUNA_ROOF)
	kit_front(KOMUNA_ORIGIN, KOMUNA_ORIGIN + KOMUNA_AXIS)

	var entry := _lrect(Rect2(19.7, -2.3, 1.65, 4.9))
	_prism(entry, _g - 0.9, _g + 5.4, KOMUNA_BRICK, KOMUNA_ROOF)
	var link: PackedVector2Array = site["zone"][1]
	var hall: PackedVector2Array = site["zone"][2]
	_prism(link, _g - 0.9, _g + 4.4, KOMUNA_CONCRETE, KOMUNA_ROOF)
	_komuna_hall(hall)
	for ring: PackedVector2Array in [classrooms, entry, link, hall]:
		_collide(ring)
	_komuna_classroom_bands(classrooms[15], classrooms[0], [-1.0, 2, 2, 2, -0.5, 2, 2, 1], false)
	_komuna_classroom_bands(classrooms[7], classrooms[8], [2, 2, -0.4, 2, 1], true)
	_komuna_end_panels(classrooms)
	for edge: int in [5, 6, 13, 14]:
		var next := (edge + 1) % classrooms.size()
		var width := kit_front_out(classrooms[edge], classrooms[next], _out(classrooms, classrooms[edge], classrooms[next]))
		kit_night("public_dark", 12.6)
		kit_panes(_spread(1.6, width - 1.6, 6), [_g + 2.0, _g + 5.35, _g + 8.8],
				1.85, 1.65, KOMUNA_GLASS)
	_komuna_entrance(entry)
	_komuna_garden_sign()


## The former gym has one roof plane, falling toward Nowogrodzka.
func _komuna_hall(ring: PackedVector2Array) -> void:
	var shoulder := _g + 5.8
	_prism(ring, _g - 0.9, shoulder, KOMUNA_BRICK, Color.TRANSPARENT)
	var pitch := 0.123
	var roof := PackedVector3Array()
	for p in ring:
		roof.append(Vector3(p.x, _g + 6.0 + (_local(p).y - 2.7) * pitch, p.y))
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var out := _out(ring, ring[i], ring[j])
		var a := Vector3(ring[i].x, shoulder, ring[i].y)
		var b := Vector3(ring[j].x, shoulder, ring[j].y)
		_quad(a, b, roof[j], roof[i], Vector3(out.x, 0.0, out.y), KOMUNA_BRICK)
	var normal := Vector3(-_b.x * pitch, 1.0, -_b.y * pitch).normalized()
	var uv := Vector2(-1, -1)
	var indices := Geometry2D.triangulate_polygon(ring)
	for i in range(0, indices.size(), 3):
		_tri(roof[indices[i]], roof[indices[i + 1]], roof[indices[i + 2]], normal,
				Color("#67635f"), uv, uv, uv, -1.0)
	var width := kit_front_out(ring[1], ring[2], _out(ring, ring[1], ring[2]))
	kit_night("public_dark", 7.4)
	for u in kit_rhythm(1.2, width - 0.8, [2, 2, -0.5, 2, 2]):
		kit_ribbon(u - 1.9, u + 1.9, _g + 4.65, 1.05, 0.93, KOMUNA_FRAME, KOMUNA_GLASS)
	var link_width := kit_front_out(ring[3], ring[4], _out(ring, ring[3], ring[4]))
	kit_night("public_dark", 7.4)
	kit_ribbon(0.85, link_width - 0.8, _g + 4.45, 0.9, 1.05, KOMUNA_FRAME, KOMUNA_GLASS)


## Concrete spandrels separate the classroom ribbons. Retain the wider banks seen from the street.
func _komuna_classroom_bands(a: Vector2, b: Vector2, rhythm: Array, entry_end: bool) -> void:
	var tangent := (b - a).normalized()
	var width := kit_front_out(a, b, Vector2(tangent.y, -tangent.x))
	kit_night("public_dark", 12.6)
	var banks := kit_rhythm(0.3, width - 0.3, rhythm)
	var total := 0.0
	for value: float in rhythm:
		total += absf(value)
	var bank := 0
	for value: float in rhythm:
		if value < 0.0:
			continue
		var u := banks[bank]
		var half := (width - 0.6) * value / total * 0.5 - 0.12
		for sill: float in [1.65, 5.35, 8.95]:
			if entry_end and sill < 2.0 and u + half > width - 5.3:
				continue
			var height := 1.85 if sill > 8.0 else 2.15
			kit_ribbon(u - half, u + half, _g + sill, height, 0.63, KOMUNA_FRAME, KOMUNA_GLASS)
			var transom := _g + sill + height * (0.3 if sill > 8.0 else 0.5)
			kit_face(0.062)
			kit_lesenes(u - half, u + half, transom - 0.055, transom + 0.055,
					1, KOMUNA_FRAME, half * 2.0)
			kit_face(0.0)
		bank += 1
	for height: float in [4.18, 7.9, 11.3]:
		kit_shade(0.24, width - 0.24, _g + height, 0.14, KOMUNA_CONCRETE)
	kit_ledge(0.24, width - 0.24, _g + 0.15, 0.42, KOMUNA_BRICK.darkened(0.24))


## The Nowogrodzka gable has two brick fields with poster panels and a narrow stair between.
func _komuna_end_panels(ring: PackedVector2Array) -> void:
	for edge: int in [0, 4]:
		var width := kit_front_out(ring[edge], ring[edge + 1], _out(ring, ring[edge], ring[edge + 1]))
		var axes := kit_rhythm(0.55, width - 0.55, [2, 2])
		for row in 3:
			var y := _g + 2.75 + row * 3.05
			var poster := [Color("#aa956b"), Color("#839eaf"), Color("#d0d8d3")][row] as Color
			kit_lesenes(axes[0] - 0.9, axes[0] + 0.9, y, y + 1.54, 1, poster, 1.8)
			kit_lesenes(axes[1] - 0.9, axes[1] + 0.9, y, y + 1.54, 1, poster.darkened(0.15), 1.8)
	for edge: int in [2, 10]:
		var width := kit_front_out(ring[edge], ring[edge + 1], _out(ring, ring[edge], ring[edge + 1]))
		kit_night("public_dark", 12.6)
		var axes := kit_rhythm(0.0, width, [-0.6, 0.55, -0.6])
		kit_stair_strip(axes[0], _g + 1.2, _g + 11.4, 0.43, KOMUNA_FRAME, KOMUNA_GLASS, 3.4)


func _komuna_entrance(ring: PackedVector2Array) -> void:
	var width := kit_front_out(ring[1], ring[2], _out(ring, ring[1], ring[2]))
	kit_night("public_dark", 5.4)
	var mid := width * 0.5
	var steel := Color("#475d52")
	kit_gateway(mid, _g + 0.1, 2.7, 1.65, steel, false)
	for u in kit_rhythm(mid - 1.62, mid + 1.62, [1, 1.25, 1]):
		kit_lobby(u - 0.44, u + 0.44, 2.62, Color("#a49373"), true)
	kit_canopy(mid, _g + 3.66, 2.25, 1.4, steel, KOMUNA_BRICK)


## One freestanding garden sign in the city's building mesh, behind the street boundary.
func _komuna_garden_sign() -> void:
	var at := Vector2(-1247.5, 764.0)
	var along := Vector2(-KOMUNA_AXIS.y, KOMUNA_AXIS.x)
	kit_front(at + along, at)
	var ground: float = map.terrain_height(at.x, at.y)
	var steel := Color("#303733")
	_no_roof = true
	for u: float in [-1.60, 3.60]:
		_lbox(u, -0.12, 0.06, 0.08, ground - 0.12, ground + 2.8, steel)
	kit_ledge(-1.70, 3.70, ground + 2.2, 0.09, steel, 0.035)
	kit_face(0.025)
	kit_letters("SCENA 31", 1.0, ground + 2.24, 0.92, Color("#f44c32"), M_LAMP)
	_no_roof = false


# --- Former Zoological Museum, Wilcza 64 (docs/landmarks/specs/muzeum_zoologii.md) -------------

const ZOOLOGII_ORIGIN := Vector2(-1016.0, 1112.0)
const ZOOLOGII_AXIS := Vector2(0.946, -0.326)
const ZOOLOGII_WALL := Color("#b7afa0")
const ZOOLOGII_ROOF := Color("#686c70")
const ZOOLOGII_ACCENT := Color("#59685d")
const ZOOLOGII_FRAME := Color("#e0dfd5")
const ZOOLOGII_GLASS := Color("#74828a")


## The Wilcza forecourt opens between two projections under the taller transverse roof.
func _build_muzeum_zoologii(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(ZOOLOGII_ORIGIN, ZOOLOGII_ORIGIN + ZOOLOGII_AXIS)
	var body := _lpoly([[-14.3, -12.3], [-7.1, -12.3], [-7.1, -4.5], [7.1, -4.5],
		[7.1, -12.4], [14.25, -12.4], [14.25, 12.2], [7.0, 12.2],
		[7.0, 4.1], [-6.7, 4.1], [-6.7, 12.2], [-7.5, 12.2], [-7.5, 13.5],
		[-10.2, 13.5], [-10.2, 12.2], [-13.75, 12.2], [-14.0, 4.1], [-14.2, -4.5]])
	var wing_shoulder := _g + 23.05
	_prism(body, _g - 1.0, wing_shoulder, ZOOLOGII_WALL, Color.TRANSPARENT)
	var rear := _lpoly([[-7.1, -12.3], [7.1, -12.4], [7.1, -4.5], [-7.1, -4.5]])
	_prism(rear, _g - 1.0, _g + 2.9, ZOOLOGII_WALL, Color.TRANSPARENT)
	_zoologii_roof_plane(rear, _g + 2.9, 1.9, Vector2(0.0, -0.3), ZOOLOGII_ROOF.darkened(0.26))

	var main_eave := _g + 26.9
	var main_roof := _lpoly([[-14.2, -4.5], [14.25, -4.5], [14.25, 4.1], [-14.0, 4.1]])
	_prism(main_roof, wing_shoulder, main_eave, ZOOLOGII_WALL, Color.TRANSPARENT)
	_frustum(main_roof, main_eave, _lrect(Rect2(-14.08, -0.23, 28.15, 0.2)),
			_g + 28.8, ZOOLOGII_ROOF, ZOOLOGII_ROOF)
	_lbox(-6.0, -0.4, 3.9, 1.25, _g + 27.9, _g + 30.1,
			Color("#737775"), M_STONE, Color("#7b868d"))

	var wing_roof := ZOOLOGII_ROOF.darkened(0.12)
	var west_north := _lpoly([[-14.3, -12.3], [-7.1, -12.3], [-7.1, -4.5], [-14.2, -4.5]])
	var west_south := _lpoly([[-14.0, 4.1], [-6.7, 4.1], [-6.7, 12.2], [-7.5, 12.2],
		[-7.5, 13.5], [-10.2, 13.5], [-10.2, 12.2], [-13.75, 12.2]])
	var east_north := _lrect(Rect2(7.1, -12.4, 7.15, 7.9))
	var east_south := _lrect(Rect2(7.0, 4.1, 7.25, 8.1))
	for ring: PackedVector2Array in [west_north, west_south]:
		_zoologii_roof_plane(ring, wing_shoulder, 20.72, Vector2(-0.38, 0.0), wing_roof)
	for ring: PackedVector2Array in [east_north, east_south]:
		_zoologii_roof_plane(ring, wing_shoulder, 20.60, Vector2(0.38, 0.0), wing_roof)
	_collide(body)
	kit_front(_w(-9.9, 0.85), _w(-2.1, 0.85))
	kit_night("public_dark", 30.1)
	kit_ribbon(0.22, 7.58, _g + 28.68, 1.0, 0.78, ZOOLOGII_FRAME.darkened(0.32), ZOOLOGII_GLASS)
	_zoologii_wilcza(body)
	_zoologii_party_wall(body)
	for edge: int in [0, 1, 2, 3, 4]:
		var width := kit_front_out(body[edge], body[edge + 1], _out(body, body[edge], body[edge + 1]))
		kit_night("public_dark", 26.9)
		kit_panes(_spread(1.45, width - 1.45, 4 if edge == 2 else 2),
				[_g + 6.45, _g + 10.35, _g + 14.25, _g + 18.15], 0.93, 1.85, ZOOLOGII_GLASS)


## Finish the shaped wing and rear infill walls up to their single roof planes.
func _zoologii_roof_plane(ring: PackedVector2Array, shoulder: float, height: float,
		gradient: Vector2, colour: Color) -> void:
	var roof := PackedVector3Array()
	for p in ring:
		roof.append(Vector3(p.x, _g + height + _local(p).dot(gradient), p.y))
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var out := _out(ring, ring[i], ring[j])
		var a := Vector3(ring[i].x, shoulder, ring[i].y)
		var b := Vector3(ring[j].x, shoulder, ring[j].y)
		_quad(a, b, roof[j], roof[i], Vector3(out.x, 0.0, out.y), ZOOLOGII_WALL)
	var rise := _a * gradient.x + _b * gradient.y
	var normal := Vector3(-rise.x, 1.0, -rise.y).normalized()
	var uv := Vector2(-1, -1)
	var indices := Geometry2D.triangulate_polygon(ring)
	for i in range(0, indices.size(), 3):
		_tri(roof[indices[i]], roof[indices[i + 1]], roof[indices[i + 2]], normal, colour, uv, uv, uv, -1.0)


## Four tall sash axes face Wilcza at the back of the forecourt. The wing ends are substantially blind.
func _zoologii_wilcza(body: PackedVector2Array) -> void:
	var width := kit_front_out(body[8], body[9], _out(body, body[8], body[9]))
	kit_night("public_dark", 26.9)
	var rows := [_g + 5.1, _g + 9.0, _g + 12.9, _g + 16.8]
	var axes := kit_rhythm(0.85, width - 0.85, [1, 1, 1, 1])
	kit_casements(axes, rows, 2.4, 0.62, ZOOLOGII_FRAME, ZOOLOGII_GLASS, Bars.TEE)
	for y: float in rows.slice(1):
		for u: float in axes:
			kit_lesenes(u - 0.53, u + 0.53, y - 0.68, y - 0.19, 1,
					ZOOLOGII_WALL.darkened(0.17), 1.06)
	kit_casements(axes, [_g + 22.6], 2.15, 0.56, ZOOLOGII_FRAME, ZOOLOGII_GLASS, Bars.CROSS)
	kit_ledge(0.15, width - 0.15, _g + 20.35, 0.27, ZOOLOGII_WALL.darkened(0.23), 0.18)
	kit_shade(0.16, width - 0.16, _g + 20.32, 0.28, ZOOLOGII_WALL)
	kit_shade(0.16, width - 0.16, _g + 26.64, 0.2, ZOOLOGII_WALL)
	_zoologii_entrance(width)
	for edge: int in [7, 9]:
		width = kit_front_out(body[edge], body[edge + 1], _out(body, body[edge], body[edge + 1]))
		kit_night("public_dark", 23.3)
		kit_casements(kit_rhythm(0.45, width - 0.45, [1, 1]), rows + [_g + 20.7],
				2.15, 0.55, ZOOLOGII_FRAME, ZOOLOGII_GLASS, Bars.CROSS)
		kit_ledge(0.18, width - 0.18, _g + 0.22, 0.55, ZOOLOGII_ACCENT)
		kit_shade(0.18, width - 0.18, _g + 4.2, 0.22, ZOOLOGII_WALL)
	for edge: int in [6, 14]:
		width = kit_front_out(body[edge], body[edge + 1], _out(body, body[edge], body[edge + 1]))
		kit_night("public_dark", 23.3)
		var rhythm := [0.65, -2.0] if edge == 6 else [-2.0, 0.65]
		kit_casements(kit_rhythm(0.25, width - 0.25, rhythm), [_g + 9.0, _g + 12.9, _g + 16.8],
				1.8, 0.29, ZOOLOGII_FRAME, ZOOLOGII_GLASS, Bars.MULLION)


## Mostly blind brickwork beside the east service lane, with two high vertical slit axes.
func _zoologii_party_wall(body: PackedVector2Array) -> void:
	var width := kit_front_out(body[5], body[6], _out(body, body[5], body[6]))
	kit_night("public_dark", 26.9)
	var axes := kit_rhythm(0.6, width - 0.6, [-1.8, 0.55, 0.55, -1.4])
	kit_casements(axes, [_g + 12.6, _g + 16.25], 1.9, 0.25,
			ZOOLOGII_FRAME.darkened(0.25), ZOOLOGII_GLASS, Bars.NONE, false)
	for u in kit_rhythm(0.95, width - 0.95, [0.5, 0.5, 0.5, -1.4, 0.6, 0.5]):
		kit_lesenes(u - 0.36, u + 0.36, _g + 20.2, _g + 22.0, 1,
				ZOOLOGII_WALL.darkened(0.18), 0.72)
	kit_shade(0.22, width - 0.22, _g + 20.11, 0.17, ZOOLOGII_WALL)


func _zoologii_entrance(width: float) -> void:
	var mid := width * 0.5
	kit_ledge(0.12, mid - 2.72, _g + 0.16, 0.65, ZOOLOGII_ACCENT)
	kit_ledge(mid + 2.72, width - 0.12, _g + 0.16, 0.65, ZOOLOGII_ACCENT)
	kit_flood(FLOOD_CREAM)
	kit_lesenes(mid - 2.65, mid + 2.65, _g + 0.18, _g + 4.85, 1,
			ZOOLOGII_WALL.darkened(0.20), 5.3)
	_flood = false
	kit_face(0.048)
	kit_gateway(mid, _g + 0.1, 3.0, 1.55, ZOOLOGII_ACCENT, false)
	for u: float in [mid - 1.02, mid, mid + 1.02]:
		kit_lobby(u - 0.42, u + 0.42, 2.85, Color("#a29171"))
	kit_canopy(mid, _g + 3.94, 2.57, 1.5, ZOOLOGII_ACCENT, ZOOLOGII_WALL)
	kit_face(0.14)
	kit_letters("ZBIORY", mid, _g + 3.28, 0.22, ZOOLOGII_FRAME)
	kit_letters("PRZYRODNICZE", mid, _g + 3.08, 0.16, ZOOLOGII_FRAME)


# --- Foksal 13 and 15 (F's photos, 2026-11-05; spec docs/landmarks/specs/foksal.md) ------------

## Two restored tenements on Foksal. The masses, courtyards and zinc mansards stay LoD2's, in a
## kept skin (cream plaster behind, zinc on the roofs); the street fronts are ours, from F's
## photos. Foksal 13: salmon brick framed in white stone, eleven bays (two in each end bay under
## a crested gable, seven between), a white rusticated ground floor round an arched gate with two
## atlantes, stone balconies on the first floor, iron ones above. Foksal 15 (west): ochre brick,
## cream stone, red window frames, arched top-floor windows, and a forward bay at its east end
## with stacked iron balconies under a small gable. Frames: u along the front from its west end,
## +v out to the street (north-north-west). LoD2's front walls stand 0.3 m behind the outline.
const FK13_W := Vector2(-184.2, 27.8)    # Foksal 13's front, west end
const FK13_E := Vector2(-160.2, 18.6)    # east end
const FK15_W := Vector2(-206.5, 38.3)    # Foksal 15's front, west end (the party wall with 17)
const FK15_J := Vector2(-188.6, 31.7)    # where its front steps out to the bay
const FK15_BW := Vector2(-189.3, 29.8)   # the bay's front, west end
const FK15_BE := Vector2(-184.2, 27.8)   # east end (Foksal 13's corner)
const FK13_EAVES := 22.4
const FK15_EAVES := 20.6
const FK_BRICK13 := Color("#dc9c7a")     # salmon brick (F's street photo)
const FK_WHITE := Color("#eeebe4")
const FK_BRICK15 := Color("#c39a72")     # ochre brick (F's close-up)
const FK_CREAM := Color("#e9dfc8")
const FK_RED := Color("#8c2b2b")         # Foksal 15's window frames
const FK_GLASS := Color("#3d4652")
const FK_IRON := Color("#3f4247")
const FK_GATE := Color("#2c2a2b")
const FK_PLASTER := "#e3d6bd"            # the kept skin: courtyard and back walls
const FK_ZINC := "#6f7882"               # the mansards


func _find_foksal() -> void:
	var zone: Array = []
	for at: Vector2 in [Vector2(-161.4, 60.1), Vector2(-187.7, 51.1)]:  # the address points of 13 and 15
		var q := _tallest_at(at)
		if q.size() < 3 or not Geometry2D.is_point_in_polygon(at, q):
			return
		zone.append(q)
	_add_site("foksal", zone)
	if not sites.is_empty() and sites[-1]["key"] == "foksal":
		sites[-1]["skin"] = {"mode": 0.37, "wall": Color(FK_PLASTER), "roof": Color(FK_ZINC), "steep": 0.3}


## The frame of a front from its west end `w` to `e`, +v out to the street.
func _fk_frame(w: Vector2, e: Vector2) -> float:
	_o = w
	_a = (e - w).normalized()
	_b = Vector2(_a.y, -_a.x)
	return w.distance_to(e)


## A window in the local frame: a stone surround proud of the wall at `v`, the glass 5 cm before it
## (a red frame between the two when `frame` is opaque), and a round head when `arched`.
func _fk_window(u: float, v: float, y0: float, h: float, hw: float, stone: Color, frame := Color(0, 0, 0, 0), arched := false) -> void:
	var at := _w(u, v)
	if arched:
		var spring := y0 + h - hw
		_arch_panel(at, _a, _b, hw + 0.24, y0 - 0.2, spring, stone, 0.04, M_STONE)
		if frame.a > 0.0:
			_arch_panel(at, _a, _b, hw + 0.08, y0 - 0.06, spring, frame, 0.09, M_STONE)
		_arch_panel(at, _a, _b, hw, y0, spring, FK_GLASS, 0.14, M_GLASS)
		return
	_lbox(u, v + 0.06, hw + 0.24, 0.06, y0 - 0.22, y0 + h + 0.24, stone, M_STONE, stone)
	var keep := _mode
	if frame.a > 0.0:
		_mode = M_STONE
		_wall(_w(u - hw - 0.08, v + 0.165), _w(u + hw + 0.08, v + 0.165), y0 - 0.08, y0 + h + 0.08, _b, frame)
	_mode = M_GLASS
	# each window its own column of the glass shader's lit rooms (one every 4.5 m of `run`)
	_wall(_w(u - hw, v + 0.21), _w(u + hw, v + 0.21), y0, y0 + h, _b, FK_GLASS, u * 2.0 + 0.2)
	_mode = keep


## A balcony on the local frame: a slab from the wall at `v` out `depth`, `hw` each side of `u`,
## its floor at `y`, and a railing round its front and sides (stone balusters or iron).
func _fk_balcony(u: float, v: float, hw: float, depth: float, y: float, rail: Color, slab: Color, rail_h := 1.0) -> void:
	_lbox(u, v + depth * 0.5, hw, depth * 0.5, y - 0.28, y, slab, M_STONE, slab)
	_lbox(u, v + depth - 0.07, hw, 0.07, y, y + rail_h, rail, M_STONE, rail)
	for sd: float in [-1.0, 1.0]:
		_lbox(u + sd * (hw - 0.07), v + (depth - 0.14) * 0.5, 0.07, (depth - 0.14) * 0.5, y, y + rail_h, rail, M_STONE, rail)
	for sd: float in [-0.6, 0.6]:  # two brackets under it
		_lbox(u + sd * hw, v + depth * 0.3, 0.12, depth * 0.3, y - 0.75, y - 0.28, slab.darkened(0.08), M_STONE, slab)


## A crested gable over an end bay: a stone face from the cornice up, a pointed crest, a finial
## and an attic window.
func _fk_gable(u: float, hw: float, v: float, y: float, h: float, stone: Color) -> void:
	_lbox(u, v + 0.25, hw, 0.25, y, y + h, stone, M_STONE, stone)
	_mode = M_STONE
	_pyramid(_rect(u, v + 0.25, hw, 0.25), y + h, y + h + hw * 0.7, stone.darkened(0.04))
	_lbox(u, v + 0.25, 0.14, 0.14, y + h + hw * 0.55, y + h + hw * 0.7 + 0.9, stone, M_STONE, stone)
	_arch_panel(_w(u, v + 0.5), _a, _b, 0.5, y + 0.4, y + h - 0.6, FK_GLASS, 0.05, M_GLASS)


func _build_foksal(site: Dictionary) -> void:
	_g = _ground_under((site["zone"] as Array)[0])
	var g := _g
	var none := Color(0, 0, 0, 0)
	_build_foksal13(g, none)
	_build_foksal15(g, none)


func _build_foksal13(g: float, none: Color) -> void:
	var length := _fk_frame(FK13_W, FK13_E)
	var top := g + FK13_EAVES
	var mid := length * 0.5
	var bay := 4.8   # each end bay's width
	var ground := 6.4
	# the brick between the end bays, the end bays 0.25 m forward
	_mode = M_STONE
	_wall(_w(bay, 0.0), _w(length - bay, 0.0), g + ground, top - 0.4, _b, FK_BRICK13, bay)
	for c: float in [bay * 0.5, length - bay * 0.5]:
		_lbox(c, 0.125, bay * 0.5, 0.125, g + ground, top - 0.4, FK_BRICK13, M_STONE, FK_BRICK13)
	# the white rusticated ground floor in four courses
	for k in 4:
		var y0 := g - 0.3 + (ground + 0.3) * k / 4.0
		var y1 := g - 0.3 + (ground + 0.3) * (k + 1) / 4.0
		_lbox(mid, 0.17, mid, 0.17, y0, y1, FK_WHITE.darkened(0.05 if k % 2 == 0 else 0.0), M_STONE, FK_WHITE)
	# string courses at every floor, the cornice's frieze and its ledge
	_lbox(mid, 0.3, mid + 0.1, 0.3, g + ground, g + ground + 0.45, FK_WHITE, M_STONE, FK_WHITE.darkened(0.04))
	for y: float in [10.55, 14.45, 18.35]:
		_lbox(mid, 0.33, mid, 0.08, g + y, g + y + 0.25, FK_WHITE, M_STONE, FK_WHITE)
	_lbox(mid, 0.38, mid + 0.1, 0.13, top - 0.4, top, FK_WHITE, M_STONE, FK_WHITE)
	_lbox(mid, 0.45, mid + 0.25, 0.45, top, top + 0.5, FK_WHITE.darkened(0.03), M_STONE, FK_WHITE.darkened(0.08))
	# the windows: eleven bays over four floors (two in each end bay, seven between), pediments on
	# the first floor
	var us: Array[float] = [1.4, 3.4]
	for k in 7:
		us.append(bay + 1.15 + k * 2.3)
	us.append(length - 3.4)
	us.append(length - 1.4)
	for f in 4:
		var y := g + 6.9 + f * 3.9
		for u: float in us:
			var v := 0.25 if (u < bay or u > length - bay) else 0.0
			_fk_window(u, v, y, 2.6, 0.62, FK_WHITE)
			if f == 0:
				_lbox(u, v + 0.15, 0.95, 0.15, y + 2.86, y + 3.3, FK_WHITE, M_STONE, FK_WHITE.darkened(0.05))
	# the ground floor's windows each side of the gate
	for u: float in [1.4, 3.4, 6.1, 8.5, length - 8.5, length - 6.1, length - 3.4, length - 1.4]:
		_fk_window(u, 0.34, g + 1.3, 3.0, 0.58, FK_WHITE.darkened(0.06))
	# the gate: a dark arched door in a white surround, an atlas each side carrying the balcony
	_arch_panel(_w(mid, 0.34), _a, _b, 1.75, g - 0.1, g + 3.5, FK_WHITE.darkened(0.1), 0.04, M_STONE)
	_arch_panel(_w(mid, 0.34), _a, _b, 1.35, g, g + 3.3, FK_GATE, 0.09, M_STONE)
	for sd: float in [-1.0, 1.0]:
		_lbox(mid + sd * 2.15, 0.5, 0.32, 0.16, g + 3.0, g + 5.7, FK_WHITE, M_STONE, FK_WHITE)
		_lbox(mid + sd * 2.15, 0.5, 0.2, 0.14, g + 5.7, g + 6.1, FK_WHITE.darkened(0.04), M_STONE, FK_WHITE)
	# balconies: stone on the first floor (both end bays, the middle), iron above
	for c: float in [bay * 0.5, mid, length - bay * 0.5]:
		var v := 0.0 if c == mid else 0.25
		_fk_balcony(c, v + 0.34 if c == mid else v, 2.3, 0.95, g + 6.9, FK_WHITE, FK_WHITE.darkened(0.04))
	for c: float in [bay * 0.5, length - bay * 0.5]:
		_fk_balcony(c, 0.25, 2.1, 0.8, g + 10.8, FK_IRON, FK_IRON.lightened(0.25), 0.9)
	for c: float in [bay * 0.5, mid, length - bay * 0.5]:
		_fk_balcony(c, 0.0 if c == mid else 0.25, 2.1, 0.8, g + 14.7, FK_IRON, FK_IRON.lightened(0.25), 0.9)
	# the crested gables over the end bays
	for c: float in [bay * 0.5, length - bay * 0.5]:
		_fk_gable(c, 2.0, 0.0, top + 0.5, 3.4, FK_WHITE)


func _build_foksal15(g: float, none: Color) -> void:
	var length := _fk_frame(FK15_W, FK15_J)
	var top := g + FK15_EAVES
	var mid := length * 0.5
	var ground := 5.6
	_mode = M_STONE
	_wall(_w(0.0, 0.0), _w(length, 0.0), g + ground, top - 0.4, _b, FK_BRICK15)
	for k in 3:
		var y0 := g - 0.3 + (ground + 0.3) * k / 3.0
		_lbox(mid, 0.14, mid, 0.14, y0, y0 + (ground + 0.3) / 3.0, FK_CREAM.darkened(0.06 if k % 2 == 0 else 0.0), M_STONE, FK_CREAM)
	_lbox(mid, 0.25, mid, 0.25, g + ground, g + ground + 0.4, FK_CREAM, M_STONE, FK_CREAM.darkened(0.04))
	for y: float in [9.35, 13.05]:
		_lbox(mid, 0.06, mid, 0.06, g + y, g + y + 0.22, FK_CREAM, M_STONE, FK_CREAM)
	_lbox(mid, 0.35, mid, 0.12, top - 0.4, top, FK_CREAM, M_STONE, FK_CREAM)
	_lbox(mid, 0.4, mid, 0.4, top, top + 0.45, FK_CREAM.darkened(0.04), M_STONE, FK_CREAM.darkened(0.08))
	# six bays: arched openings on the ground floor, framed windows over four floors (red frames,
	# the top floor's round-headed)
	for k in 6:
		var u := 1.85 + k * 3.1
		_fk_window(u, 0.28, g + 0.7, 3.4, 0.7, FK_CREAM.darkened(0.08), Color(0, 0, 0, 0), true)
		for f in 4:
			_fk_window(u, 0.0, g + 6.0 + f * 3.7, 2.5, 0.65, FK_CREAM, FK_RED, f == 3)
	for u: float in [1.85 + 3.1, 1.85 + 3.1 * 4.0]:
		_fk_balcony(u, 0.0, 1.3, 0.75, g + 13.4, FK_IRON, FK_IRON.lightened(0.25), 0.9)
	# the bay's west side, in brick over the stone
	var side := _fk_frame(FK15_J, FK15_BW)
	_b = Vector2(-_a.y, _a.x) if Vector2(-_a.y, _a.x).dot(FK15_W - FK15_J) > 0.0 else Vector2(_a.y, -_a.x)
	_lbox(side * 0.5, 0.07, side * 0.5, 0.07, g - 0.3, g + ground, FK_CREAM.darkened(0.04), M_STONE, FK_CREAM)
	_mode = M_STONE
	_wall(_w(0.0, 0.03), _w(side, 0.03), g + ground, top - 0.4, _b, FK_BRICK15)
	# the bay: two windows a floor, an iron balcony across it on three floors, a small gable
	var bl := _fk_frame(FK15_BW, FK15_BE)
	var bm := bl * 0.5
	var btop := top + 0.6
	_mode = M_STONE
	_wall(_w(0.0, 0.0), _w(bl, 0.0), g + ground, btop - 0.4, _b, FK_BRICK15)
	for k in 3:
		var y0 := g - 0.3 + (ground + 0.3) * k / 3.0
		_lbox(bm, 0.14, bm, 0.14, y0, y0 + (ground + 0.3) / 3.0, FK_CREAM.darkened(0.06 if k % 2 == 0 else 0.0), M_STONE, FK_CREAM)
	_lbox(bm, 0.25, bm, 0.25, g + ground, g + ground + 0.4, FK_CREAM, M_STONE, FK_CREAM.darkened(0.04))
	_lbox(bm, 0.35, bm, 0.12, btop - 0.4, btop, FK_CREAM, M_STONE, FK_CREAM)
	_lbox(bm, 0.4, bm, 0.4, btop, btop + 0.45, FK_CREAM.darkened(0.04), M_STONE, FK_CREAM.darkened(0.08))
	_fk_window(bm, 0.28, g + 0.7, 3.4, 0.9, FK_CREAM.darkened(0.08), Color(0, 0, 0, 0), true)
	for f in 4:
		for u: float in [bm - 1.25, bm + 1.25]:
			_fk_window(u, 0.0, g + 6.0 + f * 3.7, 2.5, 0.6, FK_CREAM, FK_RED, f >= 2)
		if f >= 1:
			_fk_balcony(bm, 0.0, bl * 0.5 - 0.3, 0.85, g + 6.0 + f * 3.7, FK_IRON, FK_IRON.lightened(0.25), 0.9)
	_fk_gable(bm, bl * 0.5 - 0.4, 0.0, btop + 0.45, 2.0, FK_CREAM)


# --- Al. Jerozolimskie, the south side between Emilii Plater and Poznańska (F's six photos, 2026-11-15; spec docs/landmarks/specs/jerozolimskie57.md) ---

## The row across from the Palace of Culture where Nowa Jerozolima was (no. 57): from the
## Poznańska end, the freshly restored red tenement under its steep orange tile roof, the plain
## white house with the big white wrap over its roof, the white house with the arched gate and the
## ornate one with the zinc mansard at the Emilii Plater corner (Centrum LIM stands beyond). The five
## OpenStreetMap outlines (116, 117, 849, 847, 848 of centrum.json) are cut into the four houses by
## the party walls read off the photos and built whole. Frame: u runs from the east end west along
## the front line, v out to the street (north-north-west). Arcade canopies, the building site's
## barriers and scaffold stand in front of the row.
const JR_E := Vector2(-1115.5, 581.2)      # the front line's east end
const JR_A := Vector2(-0.9447, 0.3296)     # along it, to the west
const JR_LEN := 148.7
const JR_CUT: Array[float] = [0.0, 26.2, 70.0, 104.3, 148.7]    # red | plain | arched | ornate
const JR_AT: Array[Vector2] = [Vector2(-1240.0, 642.0), Vector2(-1219.0, 635.0), Vector2(-1197.0, 615.0),
		Vector2(-1166.0, 604.0), Vector2(-1133.0, 596.0)]       # a point in each outline
const JR_DEPTH := 13.0                     # the front range's depth; behind it the plan stays lower
const JR_RED := Color("#a0463d")           # the restored tenement's red (photo 2, calmed)
const JR_RED_L := Color("#b9604f")
const JR_PLASTER := Color("#ddd8de")       # its upper floors: a pale lilac grey
const JR_WHITE := Color("#e7e6ec")         # the three white houses
const JR_BASE := Color("#c9c9cf")          # their rusticated ground floors
const JR_ZINC := Color("#5b5f64")
const JR_TILE := Color("#c4602f")          # the orange roof tile
const JR_GREEN := Color("#2d5846")         # the arcade canopies' painted steel
const JR_SCREEN := Color("#eef0f4")        # the white wrap
const JR_BOARD := Color("#b8975e")         # the hoarding boards
const JR_FRAME := Color("#5a4a34")         # the arched house's brown window frames


func _find_jerozolimskie57() -> void:
	var parts: Array[PackedVector2Array] = []
	var zone: Array = []
	for at: Vector2 in JR_AT:
		var q := _tallest_at(at)
		if q.size() < 3 or not Geometry2D.is_point_in_polygon(at, q):
			return
		parts.append(q)
		zone.append(q)
	kit_front(JR_E, JR_E + JR_A * JR_LEN)
	zone.append(_urect(-9.0, JR_LEN, 0.1, 5.0))   # the pavement strip with the canopies and the barriers
	_add_site("jerozolimskie57", zone)
	if not sites.is_empty() and sites[-1]["key"] == "jerozolimskie57":
		sites[-1]["parts"] = parts


## One house's plan: the outlines cut to its strip of the front, with a rim along the front line so the
## outline's small jogs leave no gap (v < 0 is inside).
func _jr_mass(parts: Array, u0: float, u1: float) -> PackedVector2Array:
	var cur := _urect(u0, u1, -2.5, 0.0)
	var box := _urect(u0, u1, -80.0, 0.0)
	for q: PackedVector2Array in parts:
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(q, box):
			if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece):
				continue
			cur = _largest(Geometry2D.merge_polygons(cur, piece))
	return cur


func _jr_axes(u0: float, u1: float, n: int) -> Array[float]:
	var out: Array[float] = []
	for i in n:
		out.append(u0 + (float(i) + 0.5) * (u1 - u0) / float(n))
	return out


## Plain panes on every wall that is neither the front nor a party wall: the sides and the yards.
func _jr_sides(mass: PackedVector2Array, g: float, rows: Array, trim: Color) -> void:
	var n := mass.size()
	for k in n:
		var p := mass[k]
		var q := mass[(k + 1) % n]
		kit_front(JR_E, JR_E + JR_A * JR_LEN)
		var lp := _local(p)
		var lq := _local(q)
		if absf(lp.y) < 0.3 and absf(lq.y) < 0.3:
			continue
		var party := false
		for cut: float in [JR_CUT[1], JR_CUT[2], JR_CUT[3]]:
			if absf(lp.x - cut) < 0.3 and absf(lq.x - cut) < 0.3:
				party = true
		if party:
			continue
		var le := kit_front(p, q) if Geometry2D.is_polygon_clockwise(mass) else kit_front(q, p)
		if le < 3.0:
			continue
		var m := maxi(1, floori(le / 4.6))
		var cs: Array = []
		for i in m:
			cs.append((float(i) + 0.5) * le / float(m))
		kit_panes(cs, rows, 1.3, 1.9, trim, 0.03)
		kit_panes(cs, rows, 1.05, 1.7, PAL_GLASS_DARK, 0.06)
	kit_front(JR_E, JR_E + JR_A * JR_LEN)


func _build_jerozolimskie57(site: Dictionary) -> void:
	var parts: Array = site["parts"]
	_mode = M_STONE
	_jr_red(parts)
	_jr_plain(parts)
	_jr_arched(parts)
	_jr_ornate(parts)
	_jr_street()


## The mass of a house: the whole plan to a lower flat roof, the front range up to its eaves in
## `layers` (pairs of [top above ground, colour] from the foot up). Returns the front range.
func _jr_body(mass: PackedVector2Array, g: float, u0: float, u1: float, eave: float, layers: Array,
		rear: Color) -> PackedVector2Array:
	var none := Color(0, 0, 0, 0)
	_prism(mass, g - 1.0, g + eave - 2.4, rear, PAL_ROOF_GRAVEL.darkened(0.1), M_STONE, M_STONE)
	var rng := _largest(Geometry2D.intersect_polygons(mass, _urect(u0, u1, -JR_DEPTH, 0.0)))
	var y0 := g - 1.0
	for layer: Array in layers:
		_prism(rng, y0, g + float(layer[0]), layer[1], none, M_STONE)
		y0 = g + float(layer[0])
	_collide(mass)
	pocket_rings.append(mass)
	return rng


# --- no. 57, the red tenement (photos 1, 2, 3) -----------------------------------------------------

func _jr_red(parts: Array) -> void:
	var u0: float = JR_CUT[0]
	var u1: float = JR_CUT[1]
	kit_front(JR_E, JR_E + JR_A * JR_LEN)
	var mass := _jr_mass(parts, u0, u1)
	var g := _ground_under(mass)
	_g = g
	var eave := 23.0
	var bay0 := 17.6      # the forward bay on the west side: red to the first balcony, plaster, red crown
	var none := Color(0, 0, 0, 0)
	_jr_body(mass, g, u0, bay0, eave, [[8.0, JR_RED], [18.0, JR_PLASTER], [eave, JR_RED]], JR_PLASTER)
	var bay := _urect(bay0, u1, -JR_DEPTH, 0.9)
	_prism(bay, g - 1.0, g + 8.0, JR_RED, none, M_STONE)
	_prism(bay, g + 8.0, g + 17.4, JR_PLASTER, none, M_STONE)
	_prism(bay, g + 17.4, g + eave + 0.9, JR_RED, JR_RED.darkened(0.1), M_STONE, M_STONE)
	_jr_sides(mass, g, [g + 3.0, g + 9.0], JR_PLASTER.lightened(0.05))
	# the roof: a hip over the range, a stepped gable at the east end, three zinc dormers
	_hip((u0 + bay0) * 0.5, -JR_DEPTH * 0.5, (bay0 - u0) * 0.5, JR_DEPTH * 0.5, g + eave, 9.5, JR_TILE)
	kit_front(_w(2.9, 0.0), _w(2.9, 1.0))
	_gable(0.05, -4.5, 0.0, 2.4, g + eave, 4.4, JR_PLASTER, JR_TILE, true)
	kit_front(JR_E, JR_E + JR_A * JR_LEN)
	for u: float in [8.6, 11.8, 15.0]:
		_kbox(u - 0.95, u + 0.95, -4.8, -2.0, g + eave + 2.3, g + eave + 5.0, JR_ZINC)
		kit_face(-2.0)
		kit_panes([u], [g + eave + 3.0], 1.1, 1.5, PAL_GLASS_DARK, 0.05)
		kit_face(0.0)
	# the lower floors: banded red, windows in lighter red frames, the gabled entrance
	var ground := _jr_axes(0.4, bay0 - 0.3, 6)
	for u: float in ground:
		if absf(u - 13.4) > 1.6:   # the entrance stands here
			kit_window(u, g + 1.0, 2.4, Win.SILL, JR_RED_L, PAL_GLASS_DARK, 0.62)
		kit_window(u, g + 4.5, 2.4, Win.SILL, JR_RED_L, PAL_GLASS_DARK, 0.62)
	kit_ledge(0.0, bay0, g + 7.4, 0.25, JR_RED_L, 0.1)
	for y: float in [8.9, 12.2, 15.5]:
		for u: float in ground:
			kit_window(u, g + y, 2.3, Win.SILL_HEAD, JR_RED, PAL_GLASS_DARK, 0.6)
	# the balconies: a red balustrade across the left part under the white floors and under the top
	# floor, two white iron ones between
	kit_balcony((u0 + bay0) * 0.5, g + 8.9, (bay0 - u0) * 0.5 - 0.3, Balcony.STONE, JR_RED, JR_RED, 1.1)
	kit_balcony((u0 + bay0) * 0.5, g + 18.6, (bay0 - u0) * 0.5 - 0.3, Balcony.STONE, JR_RED, JR_RED, 1.1)
	for y: float in [12.2, 15.5]:
		kit_balcony(5.8, g + y, 1.5, Balcony.IRON, PAL_ALUMINIUM, JR_RED, 0.9)
	# the top floor: red piers between tall windows
	for u: float in ground:
		kit_window(u, g + 18.6, 2.4, Win.PLAIN, JR_RED, PAL_GLASS_DARK, 0.65)
	for k in 7:
		kit_pilaster(0.2 + float(k) * (bay0 - 0.4) / 6.0, g + 17.5, g + eave, JR_RED, 0.5, 0.35)
	kit_cornice(0.0, bay0, g + eave, JR_RED, 0.45, 0.7)
	# the entrance: a carved red gable over an arched door
	kit_face(0.0)
	kit_door(13.4, g, 3.4, 1.2, JR_RED_L, PAL_DARK_DOOR, true)
	kit_pediment(13.4, 1.9, g + 3.95, 1.6, JR_RED_L, JR_TILE, 0.5)
	# the bay: three windows a floor, the big arch under it
	kit_face(0.9)
	var wb := _jr_axes(bay0 + 0.3, u1 - 0.3, 3)
	for u: float in wb:
		kit_window(u, g + 4.5, 2.4, Win.SILL, JR_RED_L, PAL_GLASS_DARK, 0.6)
		for y: float in [8.9, 12.2, 15.5]:
			kit_window(u, g + y, 2.3, Win.SILL_HEAD, JR_RED, PAL_GLASS_DARK, 0.6)
		kit_window(u, g + 18.6, 2.4, Win.PLAIN, JR_RED, PAL_GLASS_DARK, 0.6)
	kit_door((bay0 + u1) * 0.5, g, 3.2, 1.3, JR_RED_L, PAL_DARK_DOOR, true)
	kit_cornice(bay0, u1, g + eave + 0.9, JR_RED, 0.5, 0.6)
	kit_face(0.0)


# --- no. 59, the plain white house under its wrap (photos 1, 3, 5) --------------------------------

func _jr_plain(parts: Array) -> void:
	var u0: float = JR_CUT[1]
	var u1: float = JR_CUT[2]
	kit_front(JR_E, JR_E + JR_A * JR_LEN)
	var mass := _jr_mass(parts, u0, u1)
	var g := _ground_under(mass)
	_g = g
	var eave := 18.2
	_jr_body(mass, g, u0, u1, eave, [[5.2, JR_BASE], [eave, JR_WHITE]], JR_WHITE)
	_jr_sides(mass, g, [g + 3.0, g + 9.0], JR_WHITE.darkened(0.04))
	kit_ledge(u0, u1, g + 5.3, 0.35, JR_WHITE.lightened(0.05), 0.12)
	var gate := 42.4
	var axes: Array[float] = []
	for k in range(-5, 10):
		axes.append(gate + float(k) * 2.75)
	for u: float in axes:
		for y: float in [5.9, 9.2, 12.5]:
			if absf(u - gate) < 0.1 and y < 6.0:
				continue
			kit_window(u, g + y, 2.2, Win.SILL, JR_WHITE.lightened(0.05), PAL_GLASS_DARK, 0.55)
		kit_window(u, g + 15.7, 1.4, Win.PLAIN, JR_WHITE, PAL_GLASS_DARK, 0.5)
	# the arched gate with its iron balcony and the tall door over it
	kit_door(gate, g, 3.7, 1.3, JR_WHITE.lightened(0.05), PAL_DARK_DOOR, true)
	kit_window(gate, g + 5.9, 2.8, Win.SILL_HEAD, JR_WHITE.lightened(0.05), PAL_GLASS_DARK, 0.7)
	kit_balcony(gate, g + 5.9, 1.7, Balcony.IRON, PAL_IRON, JR_WHITE, 0.9)
	# the shops: dark glass between pilasters, east of the gate and west of it
	for u: float in [29.2, 33.6, 38.0, 47.8, 52.2, 56.6, 61.0, 65.4]:
		kit_shop_bay(u, g + 0.5, g + 4.0, 1.7, JR_WHITE.lightened(0.05), PAL_GLASS_DARK)
	kit_cornice(u0, u1, g + eave, JR_WHITE.lightened(0.04), 0.45, 0.8)
	kit_attic(u0, u1, g + eave, JR_WHITE, 0.9, Attic.WALL)
	# the wrap: a white screen behind the parapet, seams every 7 m
	_ubox(u0 + 0.5, u1 - 0.5, -3.2, -2.7, g + eave, g + eave + 10.4, JR_SCREEN, M_STONE, JR_SCREEN)
	for k in range(1, 6):
		var us := u0 + 0.5 + float(k) * (u1 - u0 - 1.0) / 6.0
		_ubox(us - 0.04, us + 0.04, -2.7, -2.64, g + eave, g + eave + 10.4, JR_SCREEN.darkened(0.08), M_STONE)


# --- the arched house (photos 4, 5, 6) -------------------------------------------------------------

func _jr_arched(parts: Array) -> void:
	var u0: float = JR_CUT[2]
	var u1: float = JR_CUT[3]
	kit_front(JR_E, JR_E + JR_A * JR_LEN)
	var mass := _jr_mass(parts, u0, u1)
	var g := _ground_under(mass)
	_g = g
	var eave := 22.4
	_jr_body(mass, g, u0, u1, eave, [[5.3, JR_BASE], [eave, JR_WHITE]], JR_WHITE)
	_jr_sides(mass, g, [g + 3.0, g + 9.0], JR_WHITE.darkened(0.04))
	kit_ledge(u0, u1, g + 5.4, 0.35, JR_WHITE.lightened(0.05), 0.12)
	var axes := _jr_axes(u0, u1, 7)
	var trim := JR_WHITE.lightened(0.05)
	for u: float in axes:
		kit_window(u, g + 5.9, 2.5, Win.SILL, trim, JR_FRAME, 0.85)
		kit_window(u, g + 9.3, 2.7, Win.ARCHED, trim, JR_FRAME, 0.85)
		kit_window(u, g + 12.9, 2.5, Win.SILL, trim, JR_FRAME, 0.85)
		kit_window(u, g + 16.3, 2.5, Win.SILL, trim, JR_FRAME, 0.85)
		kit_window(u, g + 19.7, 1.5, Win.PLAIN, trim, JR_FRAME, 0.7)
	for i: int in [0, 3, 6]:
		kit_balcony(axes[i], g + 5.9, 1.4, Balcony.STONE, trim, trim, 0.9)
	# the arched gate on the middle axis, the lounge's door and shop window beside it
	kit_door(axes[3], g, 3.7, 1.3, trim, PAL_DARK_DOOR, true)
	for i: int in [0, 1, 2, 4, 6]:
		kit_shop_bay(axes[i], g + 0.5, g + 4.0, 1.7, trim, PAL_GLASS_DARK)
	kit_door(axes[5], g + 0.3, 3.0, 0.8, trim, PAL_OAK)
	_usign("TUTAJ", axes[5], 0.14, g + 4.1, _b, 3.4, 0.55, Color("#e8892b"))
	kit_cornice(u0, u1, g + eave, trim, 0.5, 0.9)
	kit_attic(u0, u1, g + eave, JR_WHITE, 0.8, Attic.WALL)


# --- the ornate house at the Emilii Plater corner (photos 4, 5, 6) -------------------------------

func _jr_ornate(parts: Array) -> void:
	var u0: float = JR_CUT[3]
	var u1: float = JR_CUT[4]
	kit_front(JR_E, JR_E + JR_A * JR_LEN)
	var mass := _jr_mass(parts, u0, u1)
	var g := _ground_under(mass)
	_g = g
	var eave := 22.6
	_jr_body(mass, g, u0, u1, eave, [[5.4, JR_BASE], [eave, JR_WHITE]], JR_WHITE)
	_jr_sides(mass, g, [g + 3.0, g + 9.0], JR_WHITE.darkened(0.04))
	kit_ledge(u0, u1, g + 5.5, 0.4, JR_WHITE.lightened(0.06), 0.14)
	var axes := _jr_axes(u0, u1, 12)
	var trim := JR_WHITE.lightened(0.06)
	for u: float in axes:
		kit_window(u, g + 5.9, 2.5, Win.SILL, trim, PAL_GLASS_DARK, 0.62)
		kit_window(u, g + 9.3, 2.6, Win.PEDIMENT, trim, PAL_GLASS_DARK, 0.62)
		kit_window(u, g + 12.7, 2.7, Win.ARCHED, trim, PAL_GLASS_DARK, 0.62)
		kit_window(u, g + 16.1, 2.5, Win.SILL, trim, PAL_GLASS_DARK, 0.62)
		kit_window(u, g + 19.4, 2.2, Win.PLAIN, trim, PAL_GLASS_DARK, 0.62)
	# long stone balconies on the first floor, a small iron one on the third
	for i: int in [2, 9]:
		kit_balcony(axes[i], g + 5.9, 5.4, Balcony.STONE, trim, trim, 1.0)
	kit_balcony(axes[6], g + 12.7, 1.3, Balcony.IRON, PAL_IRON, trim, 0.8)
	for u: float in [u0 + 0.6, u1 - 0.6]:
		kit_pilaster(u, g + 5.5, g + eave, trim, 0.7, 0.14)
	# the shops under the canopy, the coffee house's glass and sign
	for i: int in range(1, 12, 2):
		kit_shop_bay(axes[i], g + 0.5, g + 4.0, 2.4, trim, PAL_GLASS_DARK)
	_usign("PARZYBUDA", (axes[3] + axes[8]) * 0.5, 0.14, g + 4.3, _b, 9.0, 0.7, Color("#d8b85a"))
	kit_cornice(u0, u1, g + eave, trim, 0.55, 1.0)
	# the zinc mansard over the range, big dormers, the raised box at the west end
	_mode = M_STONE
	_frustum(_urect(u0, u1, -JR_DEPTH, 0.0), g + eave + 0.5, _urect(u0 + 2.6, u1 - 2.6, -JR_DEPTH + 2.6, -2.6),
			g + eave + 4.4, JR_ZINC, JR_ZINC.darkened(0.06))
	_ubox(u0, u1, -JR_DEPTH, 0.0, g + eave, g + eave + 0.5, JR_ZINC, M_STONE)
	for k in 6:
		var u := u0 + 3.2 + float(k) * 6.2
		_kbox(u - 1.2, u + 1.2, -3.6, -1.1, g + eave + 1.5, g + eave + 4.0, JR_ZINC)
		kit_face(-1.1)
		kit_panes([u], [g + eave + 1.9], 1.5, 1.6, PAL_GLASS_DARK, 0.05)
		kit_face(0.0)
	_ubox(u1 - 9.2, u1 - 0.4, -JR_DEPTH + 0.8, -0.4, g + eave + 0.5, g + eave + 6.8, JR_ZINC, M_STONE, JR_ZINC.darkened(0.06))
	kit_face(-0.4)
	kit_panes([u1 - 4.8, u1 - 7.4, u1 - 2.2], [g + eave + 2.2], 1.6, 2.4, PAL_GLASS_DARK, 0.05)
	kit_face(0.0)


# --- the pavement: canopies, showcases, barriers, scaffold -------------------------------------

## A green steel arcade over the pavement from u0 to u1, 3 m deep, posts every 5 m, a deep front beam.
func _jr_canopy(u0: float, u1: float, g: float) -> void:
	_mode = M_STONE
	_ubox(u0, u1, 0.0, 3.2, g + 4.5, g + 4.75, JR_GREEN.darkened(0.15), M_STONE, JR_GREEN)
	_ubox(u0, u1, 3.0, 3.2, g + 4.0, g + 4.5, JR_GREEN, M_STONE)
	var n := maxi(2, roundi((u1 - u0) / 5.0))
	for i in n + 1:
		var u := u0 + 0.1 + (u1 - u0 - 0.2) * float(i) / float(n)
		_ubox(u - 0.09, u + 0.09, 3.0, 3.18, g, g + 4.0, JR_GREEN, M_STONE)
		if i < n:
			var um := u + (u1 - u0 - 0.2) / float(n) * 0.5
			_ubox(um - 0.05, um + 0.05, 0.1, 3.0, g + 4.2, g + 4.4, JR_GREEN, M_STONE)


## Lit ad showcases on the wall under a canopy: `cols` are the posters' colours (parodies, no text).
func _jr_showcases(u0: float, cols: Array, g: float) -> void:
	var w := 2.7
	for i in cols.size():
		var a := u0 + float(i) * (w + 0.25)
		_ubox(a, a + w, 0.0, 0.35, g + 0.7, g + 3.3, PAL_DARK_STEEL, M_STONE)
		_ubox(a + 0.15, a + w - 0.15, 0.35, 0.4, g + 0.85, g + 3.15, cols[i], M_LAMP)


func _jr_street() -> void:
	kit_front(JR_E, JR_E + JR_A * JR_LEN)
	var g := _ground_under(_urect(0.0, JR_LEN, -6.0, 0.0))
	_g = g
	_jr_canopy(50.5, 83.5, g)
	_jr_showcases(54.3, [Color("#2b8fa3"), Color("#d4542c"), Color("#7a5236"), Color("#3a5ca8")], g)
	_jr_canopy(110.7, 140.7, g)
	_jr_showcases(125.8, [Color("#e2662e"), Color("#c23a2f"), Color("#d8b92c")], g)
	# the building site at the red house: striped barriers on the pavement, a low scaffold on the wall
	_mode = M_STONE
	for i in 15:
		var a := -9.0 + float(i) * 2.4
		_ubox(a, a + 2.4, 3.2, 3.36, g, g + 1.15, PAL_SIGNAL_RED if i % 2 == 0 else Color("#f0eeea"), M_STONE, PAL_PALE_CONCRETE)
	for i in 12:
		var u := 0.8 + float(i) * 2.3
		_ubox(u - 0.05, u + 0.05, 1.15, 1.25, g, g + 4.2, PAL_DARK_STEEL, M_STONE)
	for y: float in [2.0, 4.0]:
		_ubox(0.6, 25.6, 1.15, 1.25, g + y, g + y + 0.1, PAL_DARK_STEEL, M_STONE)
	_ubox(0.6, 25.6, 0.3, 1.25, g + 4.0, g + 4.1, JR_BOARD, M_STONE, JR_BOARD)
	for u: float in [2.8, 8.4]:
		_ubox(u, u + 3.4, 0.4, 0.46, g + 0.3, g + 3.2, JR_BOARD, M_STONE)


# --- Warsaw modernism: Młotek, Kozia 9, Karowa 18a (F, 2026-11-03; docs/design/modernism-collection.md) ---

## A window on a wall's plane a→b: a white frame 4 cm proud, the glass 9 cm proud and 10 cm inside it
## (under 3 cm apart, _wall takes the two for one plane and cuts the glass away).
func _framed(a: Vector2, b: Vector2, y0: float, y1: float, out: Vector2, frame: Color, glass: Color,
		run := 0.0, glass_mode := M_GLASS) -> void:
	var keep := _mode
	var e := (b - a).normalized()
	_mode = M_STONE
	_wall(a + out * 0.04, b + out * 0.04, y0, y1, out, frame, run)
	_mode = glass_mode
	_wall(a + e * 0.1 + out * 0.09, b - e * 0.1 + out * 0.09, y0 + 0.1, y1 - 0.1, out, glass, run)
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


## Młotek, Smolna 8 (1964-76, Jan Bogusławski and Bohdan Gniewiewski), from the Mac photo gather
## (docs/landmarks/photo-reports/mlotek.md: 17 Commons photos and the GUGiK ortho). The slab of
## grey-brown roughcast with its strip windows, the balconies with yellow edges stacked up both
## ends, and on top the hammer's head: two storeys wider and 7.5 m longer than the slab, jutting
## out over the east end on a dark soffit, a glazed band round it, its end face leaning out. The
## concrete pergola stands at the east foot. Frame: u along the slab from its west end, v from
## the north side to the south side. Spec mlotek.md.
const ML_AT := Vector2(83.0, 32.0)
const ML_O := Vector2(63.36, 31.27)
const ML_A := Vector2(0.9252, -0.3794)
const ML_LEN := 35.5
const ML_WID := 17.1
const ML_GROUND := 3.0       # the ground storey
const ML_FLOOR := 2.8
const ML_FLOORS := 19
const ML_NECK := 56.2        # the slab's top, over the ground
const ML_NOTCH := 54.5       # the dark notch over the west balconies starts here
const ML_LEDGE := 57.0       # the head's underside
const ML_BAND := 58.0        # the glazed band's sill
const ML_BAND_TOP := 60.2
const ML_TOP := 62.8         # the head's roof, flat: photo 3 shows a straight top, LoD2's deck averages map height 67.8
const ML_JAW := 43.0         # the head's east end, in u (the ortho's roof length)
const ML_JAW_ROOT := 54.5    # the underside where it leaves the slab, a storey under the ledge (photos 3, 13)
const ML_HEAD := Color("#8a857c")
const ML_SOFFIT := Color("#4a4743")
const ML_YELLOW := Color("#d8bb45")
const ML_DARK := Color("#3a3d40")
const ML_RAIL := Color("#6e6b65")
const ML_FRAME := Color("#e8e8e4")
const ML_GLASS := Color("#2e3640")
const ML_BASE := Color("#8c8a86")
const ML_CONCRETE := Color("#7f7b74")
const ML_ROOF := Color("#6d6f72")
const ML_RIM := Color("#c8c6bf")
## The long faces' four strip windows and the column of single ones, in u.
const ML_STRIPS := [Vector2(5.3, 9.5), Vector2(9.9, 14.1), Vector2(14.5, 18.7), Vector2(19.1, 23.7), Vector2(25.7, 28.1)]


func _find_mlotek() -> void:
	var q := _tallest_at(ML_AT)
	if q.size() < 3 or not Geometry2D.is_point_in_polygon(ML_O + ML_A * 18.0 + Vector2(-ML_A.y, ML_A.x) * 8.0, q):
		return
	_add_site("mlotek", [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "mlotek":
		sites[-1]["ring"] = _simplify(q, 0.4)
		sites[-1]["raw"] = q


func _build_mlotek(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	var g := _g
	var none := Color(0, 0, 0, 0)
	_o = ML_O
	_a = ML_A
	_b = Vector2(-ML_A.y, ML_A.x)   # from the north side to the south side
	_mode = M_STONE
	# Profile: flats_warm. Paired strips share the light of one flat. Across the slab, each
	# face has its own pattern. Use the shared pavilion's warm and closed glass modes.
	for k in ML_FLOORS:
		var y := g + ML_GROUND + ML_FLOOR * k + 0.85
		for i in ML_STRIPS.size():
			var s: Vector2 = ML_STRIPS[i]
			var flat := floorf(i * 0.5)
			var south := M_PAVILION if _hash01(k, flat + 4.0) < 0.43 else M_PAVILION + 0.96875
			var north := M_PAVILION if _hash01(k, flat + 9.0) < 0.43 else M_PAVILION + 0.96875
			_framed(_w(s.x, ML_WID), _w(s.y, ML_WID), y, y + 1.5, _b, ML_FRAME, ML_GLASS, s.x + 4.5 * k, south)
			_framed(_w(s.x, 0.0), _w(s.y, 0.0), y, y + 1.5, -_b, ML_FRAME, ML_GLASS, s.x + 13.5 * k, north)
	# shaft: the slab, narrower behind the west balconies, the end walls behind both stacks.
	_lbox(19.25, ML_WID * 0.5, 13.75, ML_WID * 0.5, g - 0.8, g + ML_NECK, ML_WALL, M_STONE, ML_SOFFIT)
	_lbox(4.15, ML_WID * 0.5, 1.35, 6.35, g - 0.8, g + ML_NOTCH, ML_WALL, M_STONE, ML_SOFFIT)
	for v: float in [0.25, ML_WID - 0.25]:
		_lbox(34.25, v, 1.25, 0.25, g - 0.8, g + ML_NECK, ML_WALL, M_STONE, ML_SOFFIT)
	# base: the ground storey's lobby glass and the plinth on the south front.
	_framed(_w(8.0, ML_WID), _w(24.0, ML_WID), g + 0.6, g + ML_GROUND - 0.3, _b, ML_BASE, ML_GLASS, 8.0)
	_framed(_w(26.0, ML_WID), _w(30.0, ML_WID), g + 0.3, g + ML_GROUND - 0.3, _b, ML_BASE, ML_GLASS, 26.0)
	_band(_rect(19.25, ML_WID * 0.5, 13.75, ML_WID * 0.5), 0.12, g - 0.6, g + 0.6, ML_BASE)
	# balcony_strip: a slab with a yellow edge on every storey up both ends, a dark balustrade on
	# it, the glass doors behind.
	for k in ML_FLOORS + 1:
		var y := g + ML_GROUND + ML_FLOOR * k - 0.1
		if k == ML_FLOORS:
			continue
		_hang(_rect(34.0, ML_WID * 0.5, 1.5, 8.05), y - 0.6, y, ML_YELLOW, ML_CONCRETE, ML_SOFFIT)
		_hang(_rect(2.75, ML_WID * 0.5, 2.75, 7.5), y - 0.6, y, ML_YELLOW, ML_CONCRETE, ML_SOFFIT)
		_mode = M_STONE
		_wall(_w(ML_LEN, 0.5), _w(ML_LEN, ML_WID - 0.5), y + 0.1, y + 1.0, Vector2(_a), ML_RAIL, 0.0)
		_wall(_w(0.0, 1.0), _w(0.0, 16.0), y + 0.1, y + 1.0, -_a, ML_RAIL, 0.0)
		_wall(_w(0.0, 16.0), _w(5.5, 16.0), y + 0.1, y + 1.0, _b, ML_RAIL, 0.0)
		_wall(_w(0.0, 1.0), _w(5.5, 1.0), y + 0.1, y + 1.0, -_b, ML_RAIL, 0.0)
		_framed(_w(33.0, 1.0), _w(33.0, ML_WID - 1.0), y + 0.2, y + 2.3, _a, ML_FRAME, ML_GLASS, 0.0)
		if y + 2.3 < g + ML_NOTCH:
			_framed(_w(2.8, 2.6), _w(2.8, 14.5), y + 0.2, y + 2.3, -_a, ML_FRAME, ML_GLASS, 0.0)
	_build_mlotek_head(g, none)
	_build_mlotek_foot(g)
	_collide_raw(site)


## crown_slab, crown_glaze, roof_plant: the hammer's head on its dark neck, the underside sloping
## up from a storey below the ledge to the head's east end, the end face leaning out.
func _build_mlotek_head(g: float, none: Color) -> void:
	var v0 := -0.6
	var v1 := ML_WID + 0.6
	var u0 := -0.3
	var ue := ML_JAW - 0.9
	var tip := ML_JAW - 0.6
	# The neck: a dark recess between the slab and the head, a deep notch over the west balconies.
	_lbox(19.25, ML_WID * 0.5, 13.75, ML_WID * 0.5 - 0.9, g + ML_NECK, g + ML_LEDGE, ML_SOFFIT, M_STONE, ML_SOFFIT)
	_lbox(2.75, ML_WID * 0.5, 2.75, 6.0, g + ML_NOTCH, g + ML_LEDGE, ML_SOFFIT, M_STONE, ML_SOFFIT)
	# The ledge over the slab, and the jaw east of it.
	_hang(PackedVector2Array([_w(u0, v0), _w(35.5, v0), _w(35.5, v1), _w(u0, v1)]), g + ML_LEDGE, g + ML_BAND, ML_HEAD, ML_SOFFIT, ML_SOFFIT)
	_mode = M_STONE
	var yr := g + ML_JAW_ROOT
	var yt := g + ML_LEDGE
	var yb := g + ML_BAND
	for c: Array in [[v1, _b], [v0, -_b]]:
		var v: float = c[0]
		var n := Vector3(c[1].x, 0.0, c[1].y)
		var p0 := _w(35.5, v)
		var p1 := _w(tip, v)
		_quad(Vector3(p0.x, yr, p0.y), Vector3(p1.x, yt, p1.y), Vector3(p1.x, yb, p1.y), Vector3(p0.x, yb, p0.y), n, ML_HEAD)
	var j0 := _w(35.5, v0)
	var j1 := _w(35.5, v1)
	var t0 := _w(tip, v0)
	var t1 := _w(tip, v1)
	_quad(Vector3(j0.x, yr, j0.y), Vector3(j1.x, yr, j1.y), Vector3(t1.x, yt, t1.y), Vector3(t0.x, yt, t0.y),
			(Vector3(_a.x, 0.0, _a.y) * (yt - yr) + Vector3.DOWN * (tip - 35.5)).normalized(), ML_SOFFIT)
	_wall(t0, t1, yt, yb, _a, ML_HEAD, 0.0)
	_wall(_w(35.5, v1), _w(35.5, v0), yr, g + ML_LEDGE, -_a, ML_SOFFIT, 0.0)
	var over := PackedVector2Array([_w(35.5, v0), _w(tip, v0), _w(tip, v1), _w(35.5, v1)])
	_cap(over, yb, ML_SOFFIT)
	# The glazed band, 30 cm in: glass from the middle of the long faces round the east end, the
	# slit vents on the west half.
	var i0 := v0 + 0.3
	var i1 := v1 - 0.3
	_lbox((u0 + 0.3 + ue) * 0.5, (i0 + i1) * 0.5, (ue - u0 - 0.3) * 0.5, (i1 - i0) * 0.5, g + ML_BAND, g + ML_BAND_TOP, ML_SOFFIT, M_STONE, ML_SOFFIT)
	_framed(_w(19.0, i1), _w(ue, i1), g + ML_BAND + 0.1, g + ML_BAND_TOP - 0.1, _b, ML_FRAME, ML_GLASS, 0.0)
	_framed(_w(19.0, i0), _w(ue, i0), g + ML_BAND + 0.1, g + ML_BAND_TOP - 0.1, -_b, ML_FRAME, ML_GLASS, 0.0)
	_framed(_w(ue, i0), _w(ue, i1), g + ML_BAND + 0.1, g + ML_BAND_TOP - 0.1, _a, ML_FRAME, Color("#a9b4b8"), 0.0)
	for y: float in [ML_BAND + 0.5, ML_BAND + 1.3]:
		_mode = M_STONE
		_wall(_w(1.0, i1 + 0.06), _w(18.5, i1 + 0.06), g + y, g + y + 0.35, _b, ML_HEAD.darkened(0.25), 0.0)
	# The head: flat on top, its east end leaning out 1.5 m.
	var ub := ML_JAW - 1.0
	var ut := ML_JAW + 0.5
	var y0 := g + ML_BAND_TOP
	var y1 := g + ML_TOP
	_soffit(PackedVector2Array([_w(u0, v0), _w(ub, v0), _w(ub, v1), _w(u0, v1)]), y0, ML_SOFFIT)
	_mode = M_STONE
	_wall(_w(u0, v1), _w(u0, v0), y0, y1, -_a, ML_HEAD, 0.0)
	for c: Array in [[v1, _b], [v0, -_b]]:
		var v: float = c[0]
		var p0 := _w(u0, v)
		var p1 := _w(ub, v)
		var p2 := _w(ut, v)
		_quad(Vector3(p0.x, y0, p0.y), Vector3(p1.x, y0, p1.y), Vector3(p2.x, y1, p2.y), Vector3(p0.x, y1, p0.y), Vector3(c[1].x, 0.0, c[1].y), ML_HEAD)
	var e0 := _w(ub, v0)
	var e1 := _w(ub, v1)
	var e2 := _w(ut, v1)
	var e3 := _w(ut, v0)
	_quad(Vector3(e0.x, y0, e0.y), Vector3(e1.x, y0, e1.y), Vector3(e2.x, y1, e2.y), Vector3(e3.x, y1, e3.y),
			(Vector3(_a.x, 0.0, _a.y) * (y1 - y0) + Vector3.DOWN * (ut - ub)).normalized(), ML_HEAD.darkened(0.08))
	var top := PackedVector2Array([_w(u0, v0), _w(ut, v0), _w(ut, v1), _w(u0, v1)])
	# The roof: the pale rim, the raised middle, the plant.
	_rimmed(top, y1, ML_RIM, ML_ROOF)
	var deck := y1 + 0.05
	var mid := _rect(21.0, ML_WID * 0.5, 14.0, 5.6)
	_prism(mid, deck, deck + 0.35, ML_ROOF, none, M_STONE)
	_rimmed(mid, deck + 0.35, ML_RIM, ML_ROOF.lightened(0.08))
	for p: Vector3 in [Vector3(9.0, 6.0, 2.2), Vector3(17.0, 11.0, 1.6), Vector3(26.0, 6.5, 2.0), Vector3(33.0, 10.5, 1.6), Vector3(39.0, 8.5, 1.4)]:
		_lbox(p.x, p.y, 1.3, 1.3, deck - 0.05, deck + p.z, ML_BASE, M_STONE, ML_BASE)
	for p: Vector2 in [Vector2(40.5, 3.0), Vector2(0.8, 14.5)]:
		_lbox(p.x, p.y, 0.1, 0.1, deck - 0.05, deck + 3.0, ML_DARK, M_STONE, ML_DARK)


## canopy: the concrete pergola on pilotis at the east foot, slats between its beams.
func _build_mlotek_foot(g: float) -> void:
	var u0 := 36.0
	var u1 := 50.0
	var v0 := 1.5
	var v1 := 15.5
	var y0 := g + 3.1
	var y1 := g + 4.3
	_hang(_rect((u0 + u1) * 0.5, v1, (u1 - u0) * 0.5, 0.3), y0, y1, ML_CONCRETE, ML_CONCRETE.lightened(0.05), ML_SOFFIT)
	_hang(_rect((u0 + u1) * 0.5, v0, (u1 - u0) * 0.5, 0.3), y0, y1, ML_CONCRETE, ML_CONCRETE.lightened(0.05), ML_SOFFIT)
	_hang(_rect(u1, (v0 + v1) * 0.5, 0.3, (v1 - v0) * 0.5 - 0.3), y0, y1, ML_CONCRETE, ML_CONCRETE.lightened(0.05), ML_SOFFIT)
	for k in 9:
		_hang(_rect(u0 + 1.2 + k * 1.45, (v0 + v1) * 0.5, 0.09, (v1 - v0) * 0.5 - 0.3), y0 + 0.3, y1 - 0.15, ML_DARK, ML_DARK, ML_DARK)
	for p: Vector2 in [Vector2(u0 + 1.0, v0), Vector2(u0 + 1.0, v1), Vector2(u1 - 0.3, v0), Vector2(u1 - 0.3, v1), Vector2(43.0, v0), Vector2(43.0, v1)]:
		_lbox(p.x, p.y, 0.25, 0.25, g - 0.6, y0, ML_CONCRETE, M_STONE, ML_CONCRETE)


## Kozia 9 (1974-76, Jerzy Kuźmienko and Piotr Sembrat), from the Mac photo gather
## (docs/landmarks/photo-reports/kozia9.md). A slab of cream-grey roughcast that climbs a storey
## at a time from five floors at its north-west end to nine at its south-east end, ending in a
## round stair tower. Both long sides are saw-toothed in plan (the mapped outline's teeth): flat
## plates of plain wall, with every window turned sideways into the jogs between them. Frame: u
## along the slab from the low end, +v out of the south-west (car park) side. Spec kozia9.md.
const KZ_AT := Vector2(-805.0, -1174.0)
const KZ_O := Vector2(-832.7, -1189.3)
const KZ_A := Vector2(0.69, 0.724)
const KZ_FLOOR := 3.1
const KZ_CUTS := [-12.0, 16.0, 29.0, 42.0, 53.5, 80.0]    # the five sections, in u
const KZ_TOPS := [14.4, 17.5, 20.6, 23.7, 26.8]           # their roofs over the ground (LoD2)
const KZ_JOG := Vector2(0.93, -0.37)                      # the direction of a jog between two plates
const KZ_SHADE := Color("#8f897a")
const KZ_FRAME := Color("#eeeeea")
const KZ_GLASS := Color("#2e3640")
const KZ_ROOF := Color("#70716f")
const KZ_RIM := Color("#e0ded6")
const KZ_DOOR := Color("#8c5a32")
const KZ_GREY := Color("#8e8e8c")


func _find_kozia9() -> void:
	var q := _tallest_at(KZ_AT)
	if q.size() < 40:
		return
	_add_site("kozia9", [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "kozia9":
		sites[-1]["ring"] = _simplify(q, 0.15)
		sites[-1]["raw"] = q


func _build_kozia9(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	var g := _g
	_o = KZ_O
	_a = KZ_A
	_b = Vector2(-KZ_A.y, KZ_A.x)
	_mode = M_STONE
	for s in KZ_TOPS.size():
		var u0: float = KZ_CUTS[s]
		var u1: float = KZ_CUTS[s + 1]
		# Each section runs 5 cm into the next, taller one: their cut faces would meet back to back.
		var cut := Geometry2D.intersect_polygons(ring, _rect((u0 + u1) * 0.5 + 0.025, -10.0, (u1 - u0) * 0.5 + 0.025, 30.0))
		if cut.is_empty():
			continue
		var poly := _largest(cut)
		var top := float(KZ_TOPS[s])
		_kozia9_jogs(poly, top, g)
		_prism(poly, g - 0.8, g + top + 0.45, KZ_WALL, Color(0, 0, 0, 0), M_STONE, M_STONE)
		_rimmed(poly, g + top + 0.45, KZ_RIM, KZ_ROOF)
	# stair_tower: the round end, a storey over the tallest roof.
	var tower := _circle(_w(61.5, -4.5), 5.0, 14)
	_prism(tower, g - 0.8, g + 27.3, KZ_WALL.darkened(0.05), KZ_ROOF, M_STONE, M_STONE)
	# roof_plant: the lift head on the middle section, the dishes.
	for p: Vector3 in [Vector3(10.0, -6.5, 14.85), Vector3(33.0, -6.5, 20.65), Vector3(44.0, -6.5, 23.75), Vector3(51.5, -7.0, 23.75)]:
		_lbox(p.x, p.y, 2.2, 2.2, g + p.z, g + p.z + 2.2, KZ_WALL, M_STONE, KZ_ROOF)
	for p: Vector3 in [Vector3(24.0, -3.0, 17.5), Vector3(50.0, -3.0, 23.7)]:
		var c := _w(p.x, p.y)
		_mode = M_STONE
		_disc(Vector3(c.x, g + p.z + 1.3, c.y), Vector3(_b.x, 0.7, _b.y).normalized(), 0.7, 10, KZ_FRAME)
		_lbox(p.x, p.y, 0.06, 0.06, g + p.z, g + p.z + 1.3, KZ_SHADE, M_STONE, KZ_SHADE)
	# entrance: the two flat canopies, doors and steps on the car park side.
	for u: float in [27.0, 53.0]:
		_hang(_rect(u, 1.6, 2.4, 1.0), g + 2.7, g + 3.0, KZ_FRAME, Color("#d8d6cf"), KZ_SHADE)
		_lbox(u, 0.9, 1.2, 1.1, g - 0.5, g + 2.5, KZ_DOOR, M_STONE, KZ_SHADE)
		_lbox(u, 3.3, 1.8, 1.1, g - 0.5, g + 0.3, KZ_GREY, M_STONE, KZ_GREY)
	# garage_ramp: the retaining walls and the dark mouth by the tower.
	for v: float in [55.6, 61.2]:
		_lbox(v, 7.5, 0.2, 5.5, g - 0.5, g + 1.2, KZ_GREY, M_STONE, KZ_GREY.lightened(0.1))
	_lbox(58.4, 2.6, 2.6, 0.5, g - 0.5, g + 2.7, Color("#232527"), M_STONE, KZ_GREY)
	_hang(_rect(58.4, 3.6, 3.0, 1.5), g + 2.7, g + 3.0, KZ_GREY, KZ_GREY.lightened(0.1), KZ_SHADE)
	_collide_raw(site)


## window_strips, balcony_boxes: a window on every jog of the saw-tooth, a storey at a time, with
## the white sill that catches the light; on the deep jogs of the north-east side the staggered
## balcony boxes.
func _kozia9_jogs(poly: PackedVector2Array, top: float, g: float) -> void:
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var length := a.distance_to(b)
		var e := (b - a) / length
		if length < 0.7 or length > 4.0 or absf(e.dot(KZ_JOG)) < 0.9:
			continue
		var out := _out(poly, a, b)
		var m := (a + b) * 0.5
		# A jog over 2.6 m holds two bays.
		var spots: Array[Vector2] = [m]
		var w := minf(length - 0.25, 1.2) * 0.5
		if length > 2.6:
			spots = [m - e * length * 0.25, m + e * length * 0.25]
			w = 0.55
		var rows := floori((top - 2.0) / KZ_FLOOR)
		for k in rows:
			var y := g + 1.1 + KZ_FLOOR * k
			for c: Vector2 in spots:
				# Each jog its own stretch of the shader's room grid, or the block goes dark at night.
				_framed(c - e * w, c + e * w, y, y + 1.4, out, KZ_FRAME, KZ_GLASS, (float(i) + 0.5 * spots.find(c)) * 4.5 + float(k) * 13.5)
				_mode = M_STONE
				_hang(PackedVector2Array([c - e * (w + 0.1), c + e * (w + 0.1), c + e * (w + 0.1) + out * 0.5, c - e * (w + 0.1) + out * 0.5]),
						y - 0.14, y, KZ_FRAME, KZ_FRAME, KZ_SHADE)
				_hang(PackedVector2Array([c - e * (w + 0.1), c + e * (w + 0.1), c + e * (w + 0.1) + out * 0.35, c - e * (w + 0.1) + out * 0.35]),
						y + 1.4, y + 1.55, KZ_SHADE, KZ_SHADE, KZ_SHADE.darkened(0.2))
			if out.dot(_b) >= 0.0 or (k + i) % 2 == 0:
				continue
			var hw := 1.2 if length > 2.2 else 0.75
			var depth := 2.1 if length > 2.2 else 1.3
			var p := m + out * 0.05
			_hang(PackedVector2Array([p - e * hw, p + e * hw, p + e * hw + out * depth, p - e * hw + out * depth]),
					y - 1.45, y - 0.15, KZ_WALL, KZ_RIM, KZ_SHADE.darkened(0.3))


## Smolna 23, from the 2026 photographs of Aleje Jerozolimskie and Smolna.
## OSM part 12270. Keep a fixed copy so the finder works after the prebuilt index drops site_parts.
const SMOLNA23_BASE := [
	Vector2(-136.4, 188.1), Vector2(-111.5, 178.3), Vector2(-118.5, 162.2),
	Vector2(-132.5, 167.6), Vector2(-131.4, 170.4), Vector2(-137.0, 172.6),
	Vector2(-138.1, 169.8), Vector2(-142.5, 171.4),
]
const SMOLNA23_WALL := Color("#d4d3cc")
const SMOLNA23_TRIM := Color("#eeece3")
const SMOLNA23_ROOF := Color("#686a65")
const SMOLNA23_GLASS := Color("#3b4c58")
const SMOLNA23_GUARD := Color("#587480")
const SMOLNA23_FRAME := Color("#3a3d40")
const SMOLNA23_RAIL := Color("#24272a")
const SMOLNA23_FOOT := Color("#292d30")
const SMOLNA23_ZINC := Color("#85847e")
const SMOLNA23_IVORY := Color("#fff0d2")
const SMOLNA23_TOP := 24.1
const SMOLNA23_DECK := 19.6


func _find_smolna23() -> void:
	var base := PackedVector2Array(SMOLNA23_BASE)
	var outline := Geometry2D.convex_hull(base)
	outline.resize(outline.size() - 1)
	_add_site("smolna23", [outline])
	# The north balcony and penthouse slab project over the building line.
	sites[-1]["box"] = (sites[-1]["box"] as Rect2).grow(0.5)


func _build_smolna23(_site: Dictionary) -> void:
	var base := PackedVector2Array(SMOLNA23_BASE)
	# The upper front spans the short recess in the ground-floor footprint.
	var body := PackedVector2Array([base[0], base[1], base[2], base[7]])
	_g = _ground_under(base)
	_mode = M_STONE
	var g := _g
	var head := g + 4.75
	var deck := g + SMOLNA23_DECK
	_prism(base, g - 0.75, head, SMOLNA23_WALL, Color.TRANSPARENT, M_STONE)
	_prism(body, head, deck, SMOLNA23_WALL, SMOLNA23_ROOF, M_STONE, M_STONE)
	var recess_end := Geometry2D.get_closest_point_to_segment(base[3], body[2], body[3])
	var recess_start := Geometry2D.get_closest_point_to_segment(base[6], body[2], body[3])
	_soffit(PackedVector2Array([recess_end, base[4], base[5], recess_start]), head, SMOLNA23_FOOT)
	_smolna23_terrace(body, deck, g + SMOLNA23_TOP)
	_smolna23_avenue(body[0], body[1], g)
	_smolna23_north(body[2], body[3], base, head)
	_smolna23_end(body[1], body[2], g, true)
	_smolna23_end(body[3], body[0], g, false)
	_collide(base)


## The lower walkout has continuous glass guards. The zinc upper storey has two
## separate cantilevers on Smolna, with the longer one toward Nowy Świat.
func _smolna23_terrace(body: PackedVector2Array, deck: float, top: float) -> void:
	var lower := PackedVector2Array([
		body[0].move_toward(body[3], 0.90), body[1].move_toward(body[2], 0.90),
		body[2].move_toward(body[1], 1.45), body[3].move_toward(body[0], 1.45),
	])
	var upper := PackedVector2Array([
		lower[0].move_toward(lower[3], 0.85).move_toward(lower[1], 0.48),
		lower[1].move_toward(lower[2], 0.85), lower[2].move_toward(lower[1], 0.95),
		lower[3].move_toward(lower[0], 0.95).move_toward(lower[2], 0.48),
	])
	var step := deck + 2.10
	_prism(lower, deck, step, SMOLNA23_ZINC, SMOLNA23_ROOF, M_STONE, M_STONE)
	_prism(upper, step, top, SMOLNA23_ZINC, SMOLNA23_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(body, deck - 0.19, 0.19, SMOLNA23_TRIM, 0.16)
	kit_ledge_ring(upper, top - 0.14, 0.14, SMOLNA23_RAIL, 0.11)
	for i: int in [0, 2]:
		var w := kit_front(body[i], body[i + 1])
		kit_face(-0.52)
		kit_balcony_run(0.20, w - 0.20, deck + 0.055, Rail.GLASS,
			SMOLNA23_GUARD, SMOLNA23_TRIM, 0.50)
		var panels := roundi(w / 1.60)
		for j in range(1, panels):
			var u := w * float(j) / panels
			_kquad(u - 0.021, u + 0.021, deck + 0.10, deck + 1.02, 0.034, SMOLNA23_GUARD.darkened(0.23))
		w = kit_front(lower[i], lower[i + 1])
		kit_flat(6.0, true) # Profile: flats_warm.
		kit_night("flats_warm")
		kit_ribbon(0.55, w - 0.55, deck + 0.20, 1.69, 1.55, SMOLNA23_FRAME, SMOLNA23_GLASS)
		# Planters are visible through and above the glass along the avenue terrace.
		if i == 0:
			for u: float in [1.1, 6.9, 14.4, 21.8, 25.1]:
				_smolna23_planter(u, 0.39, deck, 0.38, 0.99)
	var w := kit_front(upper[2], upper[3])
	kit_flat(6.0, true) # Profile: flats_warm.
	kit_night("flats_warm")
	var bright_glass := SMOLNA23_GLASS.lightened(0.14)
	kit_ribbon(w * 0.075, w * 0.255, step + 0.14, 1.82, 1.32, SMOLNA23_FRAME, bright_glass)
	kit_ribbon(w * 0.35, w * 0.93, step + 0.14, 1.82, 1.47, SMOLNA23_FRAME, bright_glass)
	for span: Vector2 in [Vector2(0.05, 0.26), Vector2(0.51, 0.95)]:
		kit_balcony_run(w * span.x, w * span.y, step + 0.08, Rail.GLASS,
			SMOLNA23_GUARD, SMOLNA23_RAIL, 1.72, SMOLNA23_ZINC)
	w = kit_front(upper[0], upper[1])
	kit_flat(6.0, true) # Profile: flats_warm.
	kit_night("flats_warm")
	kit_ribbon(0.85, w - 0.85, step + 0.31, 1.70, 1.68, SMOLNA23_FRAME, bright_glass)
	_smolna23_roof_garden(upper, top)


## A shallow planter with a clipped shrub, kept in the landmark surface.
func _smolna23_planter(u: float, v: float, y: float, half_width: float, height: float) -> void:
	_lbox(u, v, half_width, 0.21, y, y + 0.30, Color("#666760"))
	_frustum(_rect(u, v, half_width * 0.87, 0.19), y + 0.27,
		_rect(u - half_width * 0.13, v + 0.03, half_width * 0.60, 0.12), y + height,
		Color("#556644"), Color("#6e7c52"))


func _smolna23_roof_garden(roof: PackedVector2Array, top: float) -> void:
	# Soil beds and a compact canopy are visible behind the screening on the east end.
	var w := kit_front(roof[1], roof[2])
	_lbox(w * 0.51, -2.5, w * 0.28, 2.1, top + 0.02, top + 0.68, SMOLNA23_FOOT)
	for i in 4:
		var y := top + 0.59 + i * 0.14
		_kquad(w * 0.15, w * 0.80, y, y + 0.065, -0.22, SMOLNA23_RAIL)
	for i in 5:
		var u := lerpf(w * 0.15, w * 0.80, float(i) / 4.0)
		_kquad(u - 0.034, u + 0.034, top + 0.06, top + 1.10, -0.26, SMOLNA23_RAIL)
	_lbox(w * 0.46, -8.0, w * 0.23, 2.0, top + 0.012, top + 0.07, Color("#867966"))
	for i: int in [0, 2]:
		w = kit_front(roof[i], roof[i + 1])
		for patch: Vector2 in [Vector2(0.13, 0.78), Vector2(0.38, 1.03), Vector2(0.76, 0.61)]:
			var u := w * (patch.x if i == 0 else 1.0 - patch.x)
			_smolna23_planter(u, -0.38, top + 0.015, 0.84, 0.50)
			# Leaves cross the coping and hang against the metal, with an irregular lower edge.
			for j in 3:
				var at := u + (j - 1) * 0.42
				var drop := patch.y * (0.63 + 0.18 * j)
				var leaves := Color("#556845").lightened(0.06 * j)
				_kquad(at - 0.19, at + 0.19, top - drop * 0.50, top + 0.17, 0.15, leaves)
				_ktri(at - 0.18, top - drop * 0.47, at + 0.17, top - drop * 0.47,
					at - 0.06, top - drop, 0.18, leaves)
	var trees := [Vector3(0.17, -1.55, 1.84), Vector3(0.40, -2.15, 2.14),
		Vector3(0.72, -3.8, 1.63), Vector3(0.54, -11.7, 1.74), Vector3(0.83, -11.3, 1.55)]
	for tree: Vector3 in trees:
		var u := w * tree.x
		_lbox(u, tree.y, 0.055, 0.055, top + 0.025, top + 0.74, Color("#635645"))
		_frustum(_rect(u, tree.y, 0.43, 0.43), top + 0.57,
			_rect(u + 0.11, tree.y + 0.06, 0.91, 0.74), top + tree.z * 0.72, Color("#566744"))
		_pyramid(_rect(u + 0.11, tree.y + 0.06, 0.91, 0.74), top + tree.z * 0.72,
			top + tree.z, Color("#718052"))


## Two shallow paired rails in the second/third and eighth/ninth axes.
func _smolna23_avenue(a: Vector2, b: Vector2, g: float) -> void:
	var w := kit_front(a, b)
	var head := g + 4.15
	var deck := g + SMOLNA23_DECK
	var rhythm := [1.15, 1.02, 0.94, 1.00, 0.91, 0.91, 1.00, 0.94, 1.02, 1.15]
	var cols := kit_rhythm(0.43, w - 0.43, rhythm)
	var rise := (deck - head) / 5.0
	_smolna23_stone_grid(w, cols, head, deck, rise)
	var sills: Array[float] = []
	var doors: Array[float] = []
	for i in 5:
		var floor := head + i * rise + 0.22
		sills.append(floor + 0.33)
		doors.append(floor + 0.09)
		for j: int in [1, 7]:
			kit_balcony_run(cols[j] - 0.84, cols[j + 1] + 0.84, floor, Rail.PICKETS,
				SMOLNA23_RAIL, SMOLNA23_FRAME, 0.50)
			if i > 0:
				kit_shade(cols[j] - 0.84, cols[j + 1] + 0.84, floor - 0.18, 0.23, SMOLNA23_WALL, 0.082)
	kit_flat(6.5, true) # Profile: flats_warm.
	kit_night("flats_warm")
	kit_casements([cols[0], cols[3], cols[4], cols[5], cols[6], cols[9]], sills, 2.05, 0.56,
		SMOLNA23_FRAME, SMOLNA23_GLASS, Bars.NONE, true, SMOLNA23_TRIM)
	kit_casements([cols[1], cols[2], cols[7], cols[8]], doors, 2.29, 0.56,
		SMOLNA23_FRAME, SMOLNA23_GLASS, Bars.NONE, false, SMOLNA23_TRIM)
	var at := a.lerp(b, 0.5)
	var foot: float = map.terrain_height(at.x, at.y)
	_smolna23_foot(0.24, w - 0.24, foot - 0.18, head, 12, [5, 6])
	kit_face(0.17)
	kit_letters("SMOLNA 23", w * 0.24, foot + 1.58, 0.90, SMOLNA23_IVORY, M_LAMP)
	kit_face(0.0)
	_kquad(w * 0.77, w - 0.27, foot + 0.16, head - 0.42, 0.164, Color("#29383b"))
	kit_face(0.153)
	kit_letters("LOKALE", w * 0.88, foot + 1.98, 0.45, Color("#d9d7cc"))
	kit_letters("NA SPRZEDAŻ", w * 0.88, foot + 1.26, 0.34, Color("#d9d7cc"))


## The north face has four rows: wide door, narrow door, four guarded
## single lights, narrow door, wide door. The lift is at the east end.
func _smolna23_north(a: Vector2, b: Vector2, base: PackedVector2Array, head: float) -> void:
	var w := kit_front(a, b)
	var deck := _g + SMOLNA23_DECK
	var cols := kit_rhythm(0.7, w - 0.7, [1.45, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.45])
	var rise := (deck - head) / 4.0
	_smolna23_stone_grid(w, cols, head, deck, rise)
	kit_flat(6.0, true) # Profile: flats_warm.
	kit_night("flats_warm")
	for i in 4:
		var floor := head + i * rise + 0.57
		for u: float in cols.slice(2, 6):
			kit_french_balcony(u, floor + 0.03, 2.53, 0.55, SMOLNA23_FRAME,
				SMOLNA23_RAIL, SMOLNA23_GLASS, SMOLNA23_TRIM)
		kit_casements([cols[0], cols[7]], [floor + 0.08], 2.49, 1.00,
			SMOLNA23_FRAME, SMOLNA23_GLASS, Bars.MULLION, false, SMOLNA23_TRIM)
		kit_casements([cols[1], cols[6]], [floor + 0.08], 2.49, 0.55,
			SMOLNA23_FRAME, SMOLNA23_GLASS, Bars.NONE, false, SMOLNA23_TRIM)
		for span: Vector2 in [Vector2(cols[0] - 1.23, cols[1] + 0.74), Vector2(cols[6] - 0.74, cols[7] + 1.23)]:
			kit_balcony_run(span.x, span.y, floor, Rail.PICKETS,
				SMOLNA23_RAIL, SMOLNA23_ZINC, 1.53)
			if i > 0:
				kit_shade(span.x, span.y, floor - 0.18, 0.23, SMOLNA23_WALL, 0.082)
			_smolna23_planter((span.x + span.y) * 0.5, 0.97, floor, 0.36, 1.73)
	kit_shade(0.74, w - 0.74, deck - 0.19, 0.11, SMOLNA23_WALL)
	w = kit_front(a, base[3])
	var at := a.lerp(base[3], 0.5)
	var foot: float = map.terrain_height(at.x, at.y)
	_kquad(0.06, 5.18, foot - 0.17, head - 0.04, 0.03, SMOLNA23_FOOT)
	_kquad(1.02, 4.23, foot - 0.12, foot + 2.76, 0.06, SMOLNA23_FRAME)
	_kquad(1.13, 4.12, foot - 0.10, foot + 2.65, 0.09, Color("#636663"))
	for i in 3:
		var u := 1.13 + (i + 1) * (4.12 - 1.13) / 4.0
		_kquad(u - 0.023, u + 0.023, foot - 0.10, foot + 2.65, 0.12, SMOLNA23_FRAME)
	_smolna23_foot(5.18, w - 0.09, foot - 0.18, head, 5, [2])
	w = kit_front(base[4], base[5])
	at = base[4].lerp(base[5], 0.5)
	_smolna23_foot(0.08, w - 0.08, map.terrain_height(at.x, at.y) - 0.18, head, 4, [0, 1])
	w = kit_front(base[6], b)
	at = base[6].lerp(b, 0.5)
	_smolna23_foot(0.08, w - 0.10, map.terrain_height(at.x, at.y) - 0.18, head, 2, [])


## A faint laid-stone grid behind the dressed openings, with broad piers at the rail stacks.
func _smolna23_stone_grid(w: float, cols: Array[float], head: float, deck: float, rise: float) -> void:
	var joint := SMOLNA23_WALL.darkened(0.13)
	kit_joints(0.73, w - 0.73, head, deck - 0.26, w, rise, SMOLNA23_WALL.lightened(0.16))
	for i in range(1, cols.size()):
		var u := (cols[i - 1] + cols[i]) * 0.5
		_kquad(u - 0.024, u + 0.024, head + 0.03, deck - 0.20, 0.03, joint)
	for edge: float in [0.05, w - 0.69]:
		_kquad(edge, edge + 0.64, head + 0.03, deck - 0.20, 0.03, SMOLNA23_WALL.darkened(0.065))
		for i in 24:
			var y := lerpf(head + 0.22, deck - 0.35, float(i) / 23.0)
			_kquad(edge, edge + 0.64, y, y + 0.032, 0.057, joint)


## Graphite shop frames and a few warm panes, with a slim head over the storefront.
func _smolna23_foot(start: float, stop: float, foot: float, head: float, bays: int, lit: Array[int]) -> void:
	_kquad(start, stop, foot, head, 0.03, SMOLNA23_FOOT)
	var bay := (stop - start) / float(bays)
	var base := _g
	_g = foot + 0.15
	for k in bays:
		var u := start + bay * k
		if k in lit:
			kit_lobby(u + 0.085, u + bay - 0.085, head - _g - 0.19, Color("#786f61"))
		else:
			_kquad(u + 0.085, u + bay - 0.085, foot + 0.23, head - 0.19, 0.063,
				SMOLNA23_GLASS, M_PAVILION + 0.96875)
	_g = base
	kit_ledge(start, stop, head - 0.06, 0.09, SMOLNA23_FOOT, 0.16)


## Both party walls stay blind. The pavilion side has two small slots in the pale panels.
func _smolna23_end(a: Vector2, b: Vector2, g: float, east: bool) -> void:
	var w := kit_front(a, b)
	var at := (a + b) * 0.5
	var foot: float = map.terrain_height(at.x, at.y)
	var head := g + 4.15
	var deck := g + SMOLNA23_DECK
	_kquad(0.03, w - 0.03, minf(foot - 0.35, g - 0.17), head, 0.030, Color("#bcbbb5"))
	_kquad(0.03, w - 0.03, head - 0.04, head + 0.035, 0.061, SMOLNA23_FOOT)
	kit_joints(0.04, w - 0.04, head + 0.12, deck - 0.22, 4.0, 3.4, SMOLNA23_WALL.lightened(0.14))
	var edge := 0.05 if east else w - 0.70
	_kquad(edge, edge + 0.64, head + 0.11, deck - 0.20, 0.052, SMOLNA23_WALL.darkened(0.06))
	for i in 24:
		var y := lerpf(head + 0.22, deck - 0.35, float(i) / 23.0)
		_kquad(edge, edge + 0.64, y, y + 0.033, 0.079, SMOLNA23_WALL.darkened(0.17))
	if east:
		for y: float in [g + 8.15, g + 14.9]:
			_kquad(w * 0.36, w * 0.44, y, y + 0.063, 0.055, SMOLNA23_FRAME)

## Smolna 38 (a pre-war tenement, the Smoła club's house), from F's own photos of 2026-11-08
## (refs/smolna38/: the street front by day, the gate, the club door at night). Four storeys: a
## grey rusticated ground floor with a deep gate, three cream-plaster floors with grey stone
## window surrounds, and over the gate a big fluted stone cartouche carrying a two-storey oriel
## and a third-floor balcony. The street front is detailed, the other faces plain. On the
## pavement the club's dressing: a plank awning, two black pop-up tents, steel crowd barriers and
## a "GUEST LIST" banner. Frame: origin at the front's west end on the outline, u along it to the
## east (25.08 m), +v out to Smolna. Spec smolna38.md.
const S38_AT := Vector2(-157.0, 135.0)
const S38_O := Vector2(-164.4, 158.1)
const S38_A := Vector2(0.94504, -0.32697)
const S38_LEN := 25.08
const S38_GATE_U := 15.0
const S38_GATE_HW := 1.6
const S38_GATE_H := 3.9
const S38_GROUND := 4.2        # the ground floor's top over the ground
const S38_FLOOR := 3.1
const S38_TOP := 14.2
const S38_AXES := [1.8, 5.1, 8.4, 11.7, 18.3, 21.6]   # the window axes either side of the bay
const S38_STONE := Color("#a8a49c")
const S38_STONE_L := Color("#b9b5ad")
const S38_PLINTH := Color("#7d7a74")
const S38_GROOVE := Color("#8a867f")
const S38_FRAME := Color("#ece9e2")
const S38_GLASS := Color("#2e3640")
const S38_ROOF := Color("#7a7874")
const S38_WOOD := Color("#35271c")
const S38_PLANK := Color("#8b6b46")
const S38_RED := Color("#d42a1c")
const S38_PIPE := Color("#7b3f2f")
const S38_IRON := Color("#2a2c2e")
const S38_BLUE := Color("#1c4fa0")
const S38_TENT := Color("#17171a")
const S38_STEEL := Color("#9fa2a6")
const S38_FONT := {
	"G": ["###", "#..", "#.#", "#.#", "###"], "U": ["#.#", "#.#", "#.#", "#.#", "###"],
	"E": ["###", "#..", "##.", "#..", "###"], "S": ["###", "#..", "###", "..#", "###"],
	"T": ["###", ".#.", ".#.", ".#.", ".#."], "L": ["#..", "#..", "#..", "#..", "###"],
	"I": ["###", ".#.", ".#.", ".#.", "###"], "3": ["###", "..#", "###", "..#", "###"],
	"8": ["###", "#.#", "###", "#.#", "###"],
	# THE TAPCZAN's umbrellas (KOLKA-KOLA).
	"K": ["#.#", "#.#", "##.", "#.#", "#.#"], "O": ["###", "#.#", "#.#", "#.#", "###"],
	"A": ["###", "#.#", "###", "#.#", "#.#"], "-": ["...", "...", "###", "...", "..."],
}
var _sm_run := 0.0


func _find_smolna38() -> void:
	var q := _tallest_at(S38_AT)
	if q.size() < 10:
		return
	_add_site("smolna38", [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "smolna38":
		# 0.35 m: the street front's two 0.2 m jogs (the OSM outline's) would bury the windows.
		sites[-1]["ring"] = _simplify(q, 0.35)
		sites[-1]["raw"] = q


func _build_smolna38(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	var g := _g
	_o = S38_O
	_a = S38_A.normalized()
	_b = Vector2(-_a.y, _a.x)
	_mode = M_STONE
	_sm_run = 0.0
	var none := Color(0, 0, 0, 0)
	# body: the ground floor with the gate notched out of it, the lintel course over the gate,
	# three plaster floors, the stepped cornice.
	var gated := _largest(Geometry2D.clip_polygons(ring, _rect(S38_GATE_U, -1.5, S38_GATE_HW, 2.5)))
	_prism(gated, g - 0.8, g + S38_GATE_H, S38_STONE, none, M_STONE, M_STONE)
	_prism(ring, g + S38_GATE_H, g + S38_GROUND, S38_STONE, none, M_STONE, M_STONE)
	_prism(ring, g + S38_GROUND, g + 13.55, S38_CREAM, none, M_STONE, M_STONE)
	_prism(_largest(Geometry2D.offset_polygon(ring, 0.15, Geometry2D.JOIN_MITER)), g + 13.35, g + 13.55, S38_STONE_L, none, M_STONE, M_STONE)
	_prism(_largest(Geometry2D.offset_polygon(ring, 0.4, Geometry2D.JOIN_MITER)), g + 13.55, g + S38_TOP, S38_STONE_L, S38_ROOF, M_STONE, M_STONE)
	for p: Vector2 in [Vector2(4.0, -6.0), Vector2(20.0, -6.0)]:
		_lbox(p.x, p.y, 0.5, 0.5, g + S38_TOP, g + S38_TOP + 1.8, Color("#8a5a48"), M_STONE, S38_ROOF)
	_sm_ground(g)
	_sm_upper(g)
	_sm_gate(g)
	_sm_cartouche(g)
	_sm_oriel(g)
	_sm_street(g)
	_collide_raw(site)


## rustication, plinth, ground windows: grooves every 0.45 m, the dark plinth with its basement
## windows, the flat splayed lintels, the cornice band, the number plate, the drainpipe.
func _sm_ground(g: float) -> void:
	_mode = M_STONE
	# plinth in two pieces, the gate between them
	var l0 := S38_GATE_U - S38_GATE_HW
	var r0 := S38_GATE_U + S38_GATE_HW
	_lbox(l0 * 0.5, 0.06, l0 * 0.5, 0.06, g - 0.5, g + 0.9, S38_PLINTH, M_STONE, S38_STONE_L)
	_lbox((r0 + S38_LEN) * 0.5, 0.06, (S38_LEN - r0) * 0.5, 0.06, g - 0.5, g + 0.9, S38_PLINTH, M_STONE, S38_STONE_L)
	# grooves: the stones' bed joints, broken round the windows and the gate
	for k in range(1, 8):
		var y := g + 0.9 + 0.45 * k
		var spans: Array[Vector2] = [Vector2(0.1, S38_LEN - 0.1)]
		var gaps: Array[Vector2] = []
		if y < g + S38_GATE_H + 0.05:
			gaps.append(Vector2(l0 - 0.05, r0 + 0.05))
		if y > g + 1.2 and y < g + 3.8:
			for u: float in S38_AXES:
				gaps.append(Vector2(u - 0.98, u + 0.98))
		for gp in gaps:
			var next: Array[Vector2] = []
			for s in spans:
				if gp.y <= s.x or gp.x >= s.y:
					next.append(s)
					continue
				if gp.x > s.x + 0.05:
					next.append(Vector2(s.x, gp.x))
				if gp.y < s.y - 0.05:
					next.append(Vector2(gp.y, s.y))
			spans = next
		for s in spans:
			_wall(_w(s.x, 0.04), _w(s.y, 0.04), y, y + 0.05, _b, S38_GROOVE, s.x)
	for u: float in S38_AXES:
		_sm_win(u, g + 1.35, g + 3.15, 0.0, 0.6)
		_sm_sill(u, g + 1.35, 0.0, 0.6)
		_sm_lintel(u, g + 3.2)
		_sm_win(u, g + 0.18, g + 0.66, 0.12, 0.35)
	# the cornice band over the ground floor
	_lbox(S38_LEN * 0.5, 0.17, S38_LEN * 0.5, 0.17, g + S38_GROUND, g + 4.55, S38_STONE_L, M_STONE, S38_STONE_L.lightened(0.08))
	# the blue number plate right of the gate
	_wall(_w(17.15, 0.08), _w(17.6, 0.08), g + 2.35, g + 2.65, _b, S38_BLUE, 17.15)
	_sm_text("38", 17.24, 0.12, g + 2.6, 0.04, 0.04, 0.17, S38_FRAME)
	# the red-brown drainpipe
	_lbox(24.2, 0.1, 0.07, 0.07, g - 0.3, g + 13.7, S38_PIPE, M_STONE, S38_PIPE)


## The three plaster floors: a window per axis with its grey surround and sill, the pediments
## on the first floor either side of the bay.
func _sm_upper(g: float) -> void:
	for f in 3:
		var fb := g + S38_GROUND + S38_FLOOR * f
		for u: float in S38_AXES:
			_sm_win(u, fb + 0.85, fb + 2.6, 0.0, 0.62)
			_sm_surround(u, fb + 0.85, fb + 2.6, 0.0, 0.62)
			_sm_sill(u, fb + 0.85, 0.0, 0.62)
			if f == 0 and (u == 11.7 or u == 18.3):
				_sm_pediment(u, fb + 2.85, 0.0)
	# the bay's door onto the balcony, third floor
	var y3 := g + S38_GROUND + S38_FLOOR * 2.0
	_sm_win(S38_GATE_U, y3 + 0.25, y3 + 2.5, 0.0, 0.5)
	_sm_surround(S38_GATE_U, y3 + 0.25, y3 + 2.5, 0.0, 0.5)


## The gate: the passage glows red (M_LAMP, lit after dark), the two dark leaves folded back on its sides.
func _sm_gate(g: float) -> void:
	var l0 := S38_GATE_U - S38_GATE_HW
	var r0 := S38_GATE_U + S38_GATE_HW
	_mode = M_LAMP
	_wall(_w(l0, -3.96), _w(r0, -3.96), g, g + S38_GATE_H, _b, S38_RED, 0.0)
	_wall(_w(l0 + 0.04, -3.96), _w(l0 + 0.04, 0.0), g, g + S38_GATE_H, _a, S38_RED.darkened(0.15), 0.0)
	_wall(_w(r0 - 0.04, -3.96), _w(r0 - 0.04, 0.0), g, g + S38_GATE_H, -_a, S38_RED.darkened(0.15), 0.0)
	_cap(_rect(S38_GATE_U, -2.0, S38_GATE_HW - 0.04, 2.0), g + 0.03, S38_RED.darkened(0.5))
	_mode = M_STONE
	for s: float in [-1.0, 1.0]:
		_lbox(S38_GATE_U + s * (S38_GATE_HW - 0.2), -0.9, 0.05, 0.8, g, g + 3.2, S38_WOOD, M_STONE, S38_WOOD.lightened(0.1))
	# plank awning under the cartouche, hung off the wall over the gate
	for k in 6:
		_lbox(S38_GATE_U, 0.4 + 0.3 * k, 1.9, 0.13, g + 3.0, g + 3.1, S38_PLANK.darkened(0.08 * float(k % 2)), M_STONE, S38_PLANK)


## The curved stone console: five stacked bowls, wide at the top, narrowing to the tip, fluted
## and garlanded, carrying the oriel.
func _sm_cartouche(g: float) -> void:
	_mode = M_STONE
	var hws := [1.75, 1.6, 1.35, 1.0, 0.6]
	var ps := [1.15, 1.05, 0.9, 0.7, 0.45]
	for i in 5:
		var hw: float = hws[i]
		var p: float = ps[i]
		var poly := PackedVector2Array()
		for c: Vector2 in [Vector2(-hw, 0.05), Vector2(hw, 0.05), Vector2(hw, 0.4 * p), Vector2(0.82 * hw, 0.8 * p),
				Vector2(0.5 * hw, p), Vector2(-0.5 * hw, p), Vector2(-0.82 * hw, 0.8 * p), Vector2(-hw, 0.4 * p)]:
			poly.append(_w(S38_GATE_U + c.x, c.y))
		var y1 := g + 4.55 - 0.2 * i
		_prism(poly, y1 - 0.2, y1, S38_STONE_L if i % 2 == 0 else S38_STONE, S38_STONE_L if i == 0 else Color(0, 0, 0, 0), M_STONE, M_STONE)
		if i == 4:
			_soffit(poly, y1 - 0.2, S38_STONE.darkened(0.2))
		if i < 3:
			var u := -0.45 * hw
			while u <= 0.451 * hw:
				_wall(_w(S38_GATE_U + u - 0.03, p + 0.04), _w(S38_GATE_U + u + 0.03, p + 0.04), y1 - 0.18, y1 - 0.02, _b, S38_GROOVE.darkened(0.1), u)
				u += 0.28
	# garlands: two lighter swags at the bowl's shoulders
	for s: float in [-1.0, 1.0]:
		_lbox(S38_GATE_U + s * 1.3, 0.75, 0.22, 0.18, g + 3.75, g + 4.25, S38_STONE_L.lightened(0.1), M_STONE, S38_STONE_L.lightened(0.15))


## The oriel on floors 1 and 2 and the third-floor balcony with its thin iron railing.
func _sm_oriel(g: float) -> void:
	_mode = M_STONE
	var y0 := g + 4.55
	var y1 := g + S38_GROUND + S38_FLOOR * 2.0
	_lbox(S38_GATE_U, 0.35, 1.7, 0.35, y0, y1, S38_STONE, M_STONE, S38_STONE)
	# rusticated piers either side of the windows
	for k in 13:
		var y := y0 + 0.2 + 0.45 * k
		if y + 0.05 >= y1:
			break
		_wall(_w(S38_GATE_U - 1.7, 0.74), _w(S38_GATE_U - 0.86, 0.74), y, y + 0.05, _b, S38_GROOVE, 0.0)
		_wall(_w(S38_GATE_U + 0.86, 0.74), _w(S38_GATE_U + 1.7, 0.74), y, y + 0.05, _b, S38_GROOVE, 0.0)
	for f in 2:
		var fb := g + S38_GROUND + S38_FLOOR * f
		_sm_win(S38_GATE_U, fb + 0.85, fb + 2.6, 0.7, 0.62)
		_sm_surround(S38_GATE_U, fb + 0.85, fb + 2.6, 0.7, 0.62)
		_sm_sill(S38_GATE_U, fb + 0.85, 0.7, 0.62)
	# balcony slab and railing
	_hang(_rect(S38_GATE_U, 0.6, 1.9, 0.6), y1, y1 + 0.2, S38_STONE_L, S38_STONE_L.lightened(0.1), S38_STONE.darkened(0.2))
	var ry := y1 + 0.2
	for k in 9:
		_lbox(S38_GATE_U - 1.8 + 0.45 * k, 1.12, 0.018, 0.018, ry, ry + 0.95, S38_IRON, M_STONE, S38_IRON)
	for s: float in [-1.0, 1.0]:
		for v: float in [0.35, 0.75]:
			_lbox(S38_GATE_U + s * 1.8, v, 0.018, 0.018, ry, ry + 0.95, S38_IRON, M_STONE, S38_IRON)
		_lbox(S38_GATE_U + s * 1.8, 0.62, 0.02, 0.52, ry + 0.93, ry + 1.0, S38_IRON, M_STONE, S38_IRON)
	_lbox(S38_GATE_U, 1.12, 1.82, 0.02, ry + 0.93, ry + 1.0, S38_IRON, M_STONE, S38_IRON)


## The club's dressing on the pavement: two black pop-up tents east of the gate, steel crowd
## barriers along their kerb side and one left of the gate carrying the "GUEST LIST" banner.
func _sm_street(g: float) -> void:
	_mode = M_STONE
	_sm_tent(19.6, 2.0, g, true, false)
	_sm_tent(22.7, 2.0, g, false, true)
	for u: float in [18.0, 20.1, 22.2]:
		_sm_barrier(u, u + 2.1, 3.85, g)
	_sm_barrier(10.1, 12.3, 1.1, g)
	_mode = M_STONE
	_wall(_w(10.15, 1.14), _w(12.25, 1.14), g + 0.25, g + 0.95, _b, S38_TENT, 10.15)
	_sm_text("GUEST LIST", 10.3, 1.19, g + 0.85, 0.05, 0.09, 0.19, Color("#f2f2ee"))


## A 3 x 3 m pop-up tent: four thin legs, a low black canopy with a valance, black curtains on
## the street side and on one end.
func _sm_tent(u: float, v: float, g: float, west_curtain: bool, east_curtain: bool) -> void:
	_mode = M_STONE
	for du: float in [-1.5, 1.5]:
		for dv: float in [-1.5, 1.5]:
			_lbox(u + du, v + dv, 0.035, 0.035, g - 0.05, g + 2.4, S38_STEEL, M_STONE, S38_STEEL)
	_prism(_rect(u, v, 1.6, 1.6), g + 2.15, g + 2.4, S38_TENT, Color(0, 0, 0, 0), M_STONE, M_STONE)
	_pyramid(_rect(u, v, 1.6, 1.6), g + 2.4, g + 2.9, S38_TENT.lightened(0.04))
	for s: float in [1.0, -1.0]:
		_wall(_w(u - 1.5, v + 1.56), _w(u + 1.5, v + 1.56), g + 0.15, g + 2.2, _b * s, S38_TENT, u)
	if west_curtain:
		for s: float in [1.0, -1.0]:
			_wall(_w(u - 1.56, v - 1.5), _w(u - 1.56, v + 1.5), g + 0.15, g + 2.2, _a * s, S38_TENT, u)
	if east_curtain:
		for s: float in [1.0, -1.0]:
			_wall(_w(u + 1.56, v - 1.5), _w(u + 1.56, v + 1.5), g + 0.15, g + 2.2, _a * s, S38_TENT, u)


## A steel crowd barrier: two posts, two rails and seven bars.
func _sm_barrier(u0: float, u1: float, v: float, g: float) -> void:
	_mode = M_STONE
	var m := (u0 + u1) * 0.5
	var hu := (u1 - u0) * 0.5
	for u: float in [u0 + 0.03, u1 - 0.03]:
		_lbox(u, v, 0.025, 0.025, g, g + 1.05, S38_STEEL, M_STONE, S38_STEEL)
	_lbox(m, v, hu, 0.018, g + 0.93, g + 1.02, S38_STEEL, M_STONE, S38_STEEL)
	_lbox(m, v, hu, 0.018, g + 0.15, g + 0.22, S38_STEEL, M_STONE, S38_STEEL)
	for k in 7:
		var u := u0 + 0.2 + float(k) * (u1 - u0 - 0.4) / 6.0
		for s: float in [1.0, -1.0]:
			_wall(_w(u - 0.012, v), _w(u + 0.012, v), g + 0.22, g + 0.93, _b * s, S38_STEEL.darkened(0.15), 0.0)


## Pixel lettering on the facade plane: `text` from u0, its top at ytop, one `px` x `py` quad per run of a 3 x 5 glyph.
func _sm_text(text: String, u0: float, v: float, ytop: float, px: float, py: float, pitch: float, col: Color) -> void:
	_mode = M_STONE
	for ci in text.length():
		var ch := text.substr(ci, 1)
		if ch == " " or not S38_FONT.has(ch):
			continue
		var rows: Array = S38_FONT[ch]
		for r in 5:
			var row: String = rows[r]
			var c := 0
			while c < 3:
				if row[c] != "#":
					c += 1
					continue
				var c1 := c
				while c1 + 1 < 3 and row[c1 + 1] == "#":
					c1 += 1
				var ua := u0 + float(ci) * pitch + float(c) * px
				var ub := u0 + float(ci) * pitch + float(c1 + 1) * px
				_wall(_w(ua, v), _w(ub, v), ytop - float(r + 1) * py, ytop - float(r) * py, _b, col, ua)
				c = c1 + 1


## A window on the plane at v: white frame and glass, a mullion cross; each its own stretch of the shader's room grid.
func _sm_win(u: float, y0: float, y1: float, v: float, hw: float) -> void:
	_sm_run += 7.3
	_framed(_w(u - hw, v), _w(u + hw, v), y0, y1, _b, S38_FRAME, S38_GLASS, _sm_run)
	_mode = M_STONE
	_wall(_w(u - 0.025, v + 0.13), _w(u + 0.025, v + 0.13), y0 + 0.1, y1 - 0.1, _b, S38_FRAME, _sm_run)
	var ym := y0 + (y1 - y0) * 0.65
	_wall(_w(u - hw + 0.1, v + 0.13), _w(u + hw - 0.1, v + 0.13), ym, ym + 0.05, _b, S38_FRAME, _sm_run)


## Grey stone jambs and a head round a window.
func _sm_surround(u: float, y0: float, y1: float, v: float, hw: float) -> void:
	_mode = M_STONE
	_wall(_w(u - hw - 0.22, v + 0.04), _w(u - hw, v + 0.04), y0, y1 + 0.25, _b, S38_STONE, u)
	_wall(_w(u + hw, v + 0.04), _w(u + hw + 0.22, v + 0.04), y0, y1 + 0.25, _b, S38_STONE, u)
	_wall(_w(u - hw - 0.22, v + 0.04), _w(u + hw + 0.22, v + 0.04), y1, y1 + 0.25, _b, S38_STONE, u)


func _sm_sill(u: float, y: float, v: float, hw: float) -> void:
	_lbox(u, v + 0.09, hw + 0.2, 0.09, y - 0.14, y, S38_STONE_L, M_STONE, S38_STONE_L.lightened(0.1))


## A flat lintel with splayed voussoirs over a ground-floor window.
func _sm_lintel(u: float, y: float) -> void:
	_mode = M_STONE
	var n := Vector3(_b.x, 0.0, _b.y)
	var pt := func(du: float, yy: float, v: float) -> Vector3:
		var p := _w(u + du, v)
		return Vector3(p.x, yy, p.y)
	_quad(pt.call(-0.7, y, 0.08), pt.call(0.7, y, 0.08), pt.call(0.98, y + 0.5, 0.08), pt.call(-0.98, y + 0.5, 0.08), n, S38_STONE_L)
	for k in 4:
		var xb: float = -0.42 + 0.28 * k
		var xt: float = -0.64 + 0.427 * k
		_quad(pt.call(xb - 0.015, y, 0.12), pt.call(xb + 0.015, y, 0.12), pt.call(xt + 0.015, y + 0.5, 0.12), pt.call(xt - 0.015, y + 0.5, 0.12), n, S38_GROOVE)


## A triangular pediment on its cornice over a window head.
func _sm_pediment(u: float, y: float, v: float) -> void:
	_lbox(u, v + 0.09, 1.15, 0.09, y, y + 0.12, S38_STONE_L, M_STONE, S38_STONE_L.lightened(0.1))
	_mode = M_STONE
	var pa := _w(u - 1.1, v + 0.1)
	var pb := _w(u + 1.1, v + 0.1)
	var pc := _w(u, v + 0.1)
	var uvn := Vector2(-1, -1)
	_tri(Vector3(pa.x, y + 0.12, pa.y), Vector3(pb.x, y + 0.12, pb.y), Vector3(pc.x, y + 0.65, pc.y), Vector3(_b.x, 0.0, _b.y), S38_STONE, uvn, uvn, uvn, -1.0)


## Karowa 18a (1978, Dąbrowski, Kuźmienko, Nowak, Sembrat), from the Mac photo gather
## (docs/landmarks/photo-reports/karowa18a.md; the street is on the south-east side, the report's
## "rear", as the road and the ortho show). Nine columns of splayed roughcast boxes two storeys
## tall hang out of an ochre wall, each column a storey off the next like a brick bond, with wide
## white windows between them: the sculpture the block is known for. The roofline drops a few
## metres along the street, and the dark tiled ground floor runs under it all. Frame: u along the
## street front from the uphill (south-west) end, +v out of it. Spec karowa18a.md.
const KR_AT := Vector2(-463.0, -952.0)
const KR_O := Vector2(-477.2, -935.2)
const KR_A := Vector2(0.8426, -0.5398)
const KR_LEN := 43.9
const KR_WALL_V := -1.0      # the wall behind the boxes
const KR_BOX_V := 1.0        # the boxes' fronts
const KR_REAR_V := -12.6
const KR_D := 7.4            # the first floor, map height: the floors run level down the slope
const KR_FLOOR := 2.95
const KR_COLS := [1.6, 5.9, 10.8, 15.3, 19.8, 24.3, 28.8, 33.3, 37.7]
const KR_HIGH := 26.7        # the box tops over the first floor, the uphill four columns
const KR_LOW := 23.6         # and the next five
const KR_END := 19.5         # the last bay
const KR_SHADE := Color("#94745a")
const KR_RECESS := Color("#8a6144")
const KR_FRAME := Color("#f0eee8")
const KR_GLASS := Color("#2e3640")
const KR_TILE := Color("#3f4448")
const KR_STONE := Color("#8c8a86")
const KR_ROOF := Color("#7a7873")
const KR_RIM := Color("#cfccc4")
const KR_WOOD := Color("#7a5534")


func _find_karowa18a() -> void:
	var q := _tallest_at(KR_AT)
	if q.size() < 20:
		return
	_add_site("karowa18a", [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "karowa18a":
		sites[-1]["ring"] = _simplify(q, 0.5)
		sites[-1]["raw"] = q


func _build_karowa18a(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	var g := _g
	var d := KR_D
	_o = KR_O
	_a = KR_A
	_b = Vector2(-KR_A.y, KR_A.x)
	_mode = M_STONE
	var mid := (KR_WALL_V + KR_REAR_V) * 0.5
	var hv := (KR_WALL_V - KR_REAR_V) * 0.5
	# windows: wide white windows between the columns, a storey at a time, and strips on the rear.
	for c in KR_COLS.size() - 1:
		var u := (float(KR_COLS[c]) + float(KR_COLS[c + 1])) * 0.5
		var rows := 8 if c < 3 else 7
		for k in rows:
			var y := d + 0.75 + KR_FLOOR * k
			_framed(_w(u - 0.9, KR_WALL_V), _w(u + 0.9, KR_WALL_V), y, y + 1.6, _b, KR_FRAME, KR_GLASS, u)
			_framed(_w(u - 1.0, KR_REAR_V), _w(u + 1.0, KR_REAR_V), y, y + 1.4, -_b, KR_FRAME, KR_GLASS, u)
	# slab: the wall in three steps down the street, the last bay coming forward to the boxes' line.
	var c4 := 22.0
	var c9 := 39.7
	var none := Color(0, 0, 0, 0)
	var high := _rect(c4 * 0.5, mid, c4 * 0.5, hv)
	var low := _rect((c4 + c9) * 0.5, mid, (c9 - c4) * 0.5, hv)
	_prism(high, d, d + KR_HIGH - 1.2, KR_SHADE, none, M_STONE)
	_rimmed(high, d + KR_HIGH - 1.2, KR_RIM, KR_ROOF)
	_prism(low, d, d + KR_LOW - 1.2, KR_SHADE, none, M_STONE)
	_rimmed(low, d + KR_LOW - 1.2, KR_RIM, KR_ROOF)
	var ev := (KR_BOX_V - 0.6 + KR_REAR_V) * 0.5
	var ehv := (KR_BOX_V - 0.6 - KR_REAR_V) * 0.5
	var last := _rect((c9 + KR_LEN) * 0.5, ev, (KR_LEN - c9) * 0.5, ehv)
	_prism(last, d, d + KR_END, KR_TAN, none, M_STONE)
	_rimmed(last, d + KR_END, KR_RIM, KR_ROOF)
	for k in 6:
		var y := d + 0.75 + KR_FLOOR * k
		_framed(_w(c9 + 0.5, KR_BOX_V - 0.6), _w(c9 + 1.7, KR_BOX_V - 0.6), y, y + 1.5, _b, KR_FRAME, KR_GLASS, c9)
		_framed(_w(c9 + 2.3, KR_BOX_V - 0.6), _w(c9 + 3.9, KR_BOX_V - 0.6), y, y + 1.5, _b, KR_FRAME, KR_GLASS, c9)
	# balcony_boxes: two storeys tall, the fronts narrower than the backs, the columns a storey
	# apart; between one box and the next the dark gap of the open balcony.
	for c in KR_COLS.size():
		var u := float(KR_COLS[c])
		var top := KR_HIGH if c < 4 else KR_LOW
		var y := d + top - (0.0 if c % 2 == 0 else KR_FLOOR)
		if c % 2 == 1:   # the odd columns' top box is one storey tall
			_kr_box(u, y, d + top, KR_ROOF)
		while y > d + 0.5:
			var y0 := maxf(y - KR_FLOOR * 2.0 + 0.85, d)
			_kr_box(u, y0, y, KR_ROOF if y > d + top - 0.1 else KR_TAN.darkened(0.12))
			y -= KR_FLOOR * 2.0
	# roof_plant: three stair heads on the roof, plant at the tall end.
	for u: float in [13.0, 25.0, 36.0]:
		var y := d + (KR_HIGH if u < c4 else KR_LOW) - 1.2
		var head := _rect(u, -6.0, 3.0, 3.0)
		_prism(head, y + 0.05, y + 1.8, KR_TAN, none, M_STONE)
		_rimmed(head, y + 1.8, KR_RIM, KR_ROOF.lightened(0.1))
	_lbox(5.0, -9.0, 1.4, 1.4, d + KR_HIGH - 1.2, d + KR_HIGH + 0.6, KR_ROOF, M_STONE, KR_ROOF)
	_kr_ground(g, d)
	_collide_raw(site)


## One box of a column, from y0 to y1.
func _kr_box(u: float, y0: float, y1: float, top: Color) -> void:
	var poly := PackedVector2Array([_w(u - 1.35, KR_WALL_V), _w(u + 1.35, KR_WALL_V), _w(u + 0.95, KR_BOX_V), _w(u - 0.95, KR_BOX_V)])
	_hang(poly, y0, y1, KR_TAN, top, KR_RECESS)


## garage_base, base_cladding, entrance: the dark tiled ground floor under the boxes, its shop
## windows, the passage and the two gates, the grey stone at the low end.
func _kr_ground(g: float, d: float) -> void:
	var v := -0.15
	_lbox(KR_LEN * 0.5, (v + KR_REAR_V) * 0.5, KR_LEN * 0.5, (v - KR_REAR_V) * 0.5, g - 0.8, d, KR_TILE, M_STONE, KR_TILE)
	_mode = M_STONE
	_wall(_w(39.7, v + 0.04), _w(KR_LEN, v + 0.04), g - 0.5, d, _b, KR_STONE, 0.0)
	for s: Vector2 in [Vector2(6.2, 7.9), Vector2(8.5, 10.2), Vector2(10.8, 12.5), Vector2(13.1, 14.8), Vector2(15.4, 17.1), Vector2(17.5, 19.1),
			Vector2(23.2, 24.9), Vector2(25.5, 27.2), Vector2(27.8, 29.5), Vector2(30.0, 31.7)]:
		_mode = M_STONE
		_wall(_w(s.x, v + 0.04), _w(s.y, v + 0.04), d - 2.8, d - 0.3, _b, KR_WOOD, s.x)
		_mode = M_PAVILION
		_wall(_w(s.x + 0.1, v + 0.09), _w(s.y - 0.1, v + 0.09), d - 2.7, d - 0.4, _b, Color("#8fa3ad"), s.x)
	for s: Vector3 in [Vector3(2.0, 5.6, 0.0), Vector3(19.5, 22.8, 0.0), Vector3(32.2, 36.0, 1.0), Vector3(36.7, 40.2, 0.0)]:
		_mode = M_STONE
		_wall(_w(s.x, v + 0.06), _w(s.y, v + 0.06), g - 0.5, d - 0.2, _b, KR_WOOD.darkened(0.3) if s.z > 0.0 else Color("#1f2224"), 0.0)


## Pałac Branickich on Miodowa (Tylman van Gameren's, then Fontana's rococo remodel, 1740s):
## the long south-west front, 59.8 m, of cream plaster with dusty-pink pilaster strips, a
## cornice, a stone attic balustrade crowded with statues, three scrolled dormers with
## oculi over the tile roof, and the central gate with its iron balcony. The mass stays
## LoD2's, in its skin (SKINS `branickich`). Spec docs/landmarks/specs/miodowa.md.
## Frame: origin at the front's south-west end on the outline, u along it towards the
## north-east (59.8 m), +v out of it to Miodowa (south-west).
const BRANICKICH := Vector2(-883.7, -1420.3)
const BRANICKICH_AXIS := Vector2(0.856, 0.5167)
const BRANICKICH_LEN := 59.8
const BRK_WALL := Color("#ecd7c2")
const BRK_PINK := Color("#d6a898")
const BRK_STONE := Color("#cfc7b6")
const BRK_DARK := Color("#34383b")
const BRK_COR := 10.4  # the cornice's underside above the ground (the photo: two storeys and a mezzanine)


func _build_branickich(_site: Dictionary) -> void:
	_o = BRANICKICH
	_a = BRANICKICH_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)  # (-0.517, 0.856): out of the front, to Miodowa
	var m := BRANICKICH_LEN * 0.5
	_g = map.terrain_height(_w(m, 1.0).x, _w(m, 1.0).y)
	var g := _g
	_mode = M_STONE
	# the plinth band, then a pilaster strip on every bay (7.1 m apart, in pairs at the pavilions)
	_lbox(m, 0.15, m, 0.15, g - 0.6, g + 0.9, BRK_STONE, M_STONE, BRK_STONE.lightened(0.05))
	for k in 9:
		var u := 3.5 + 7.1 * k
		_lbox(u, 0.2, 0.35, 0.2, g + 0.9, g + BRK_COR, BRK_PINK, M_STONE, BRK_PINK)
	# the cornice and the stone attic with its balustrade
	_lbox(m, 0.35, m + 0.1, 0.45, g + BRK_COR, g + BRK_COR + 0.8, BRK_WALL.lightened(0.04), M_STONE, BRK_WALL.lightened(0.04))
	_lbox(m, 0.0, m, 0.3, g + BRK_COR + 0.8, g + BRK_COR + 2.1, BRK_STONE, M_STONE, BRK_STONE.lightened(0.04))
	# statues on the balustrade, a plinth and a figure every 5.7 m
	for k in 10:
		var u := 2.9 + 5.7 * k
		_lbox(u, 0.0, 0.3, 0.3, g + BRK_COR + 2.1, g + BRK_COR + 2.7, BRK_STONE, M_STONE, BRK_STONE)
		_lbox(u, 0.0, 0.22, 0.2, g + BRK_COR + 2.7, g + BRK_COR + 4.2, BRK_STONE.lightened(0.06), M_STONE, BRK_STONE)
	# the three scrolled dormers: stepped tiers, an oculus, two cherubs
	for u: float in [9.0, m, BRANICKICH_LEN - 9.0]:
		_lbox(u, -0.4, 3.3, 0.6, g + BRK_COR + 2.1, g + BRK_COR + 3.9, BRK_STONE, M_STONE, BRK_STONE)
		_lbox(u, -0.4, 2.3, 0.6, g + BRK_COR + 3.9, g + BRK_COR + 5.5, BRK_STONE, M_STONE, BRK_STONE)
		_lbox(u, -0.4, 1.2, 0.6, g + BRK_COR + 5.5, g + BRK_COR + 6.4, BRK_STONE, M_STONE, BRK_STONE)
		var oc := _w(u, 0.25)
		_disc(Vector3(oc.x, g + BRK_COR + 4.5, oc.y), Vector3(_b.x, 0.0, _b.y), 0.7, 8, BRK_DARK)
		for sd: float in [-1.0, 1.0]:  # the scrolls and the cherubs
			_lbox(u + sd * 3.6, -0.2, 0.5, 0.5, g + BRK_COR + 2.1, g + BRK_COR + 3.3, BRK_STONE.lightened(0.05), M_STONE, BRK_STONE)
			_lbox(u + sd * 3.6, -0.2, 0.25, 0.25, g + BRK_COR + 3.3, g + BRK_COR + 4.5, BRK_STONE.lightened(0.08), M_STONE, BRK_STONE)
	# the gate: a dark door in a stone frame under an iron balcony on two brackets
	_mode = M_GLASS
	_wall(_w(m - 1.2, 0.5), _w(m + 1.2, 0.5), g + 0.9, g + 4.0, _b, BRK_DARK)
	_mode = M_STONE
	_lbox(m, 0.55, 1.7, 0.2, g + 0.9, g + 4.3, BRK_STONE, M_STONE, BRK_STONE)
	_lbox(m, 0.75, 1.9, 0.5, g + 4.3, g + 4.7, BRK_STONE, M_STONE, BRK_STONE)
	_lbox(m, 1.2, 1.9, 0.05, g + 4.7, g + 5.7, BRK_DARK, M_STONE, BRK_DARK)
	# the car meets the front's plinth
	_collide(_rect(m, 0.15, m, 0.2))


# --- Centrum Marszałkowska (F's photos, 2026-11-08): spec docs/landmarks/specs/cmarsz.md ----------

## The glass office on Marszałkowska 126/134 at Świętokrzyska (2017), from F's four photos
## (/mnt/project-files/pkin-surroundings/photos/N1-marszalkowska: the corner by day and by night,
## the straight front from the Palace's side, the aerial): a curtain wall of pale blue-green glass in
## tiers that step back towards the top, dense upright aluminium fins on every face, some of them a
## white LED line at night, a dark shop storey with the store's parody name, two office names on the
## top tier's edge (HEJ! for the recruiter, SPACJE for the shared offices). Massed from the map's
## OpenStreetMap parts (podium 8.9 m, a tier to 17.8 m, the main tier to 34 m, the corner block to
## 40 m); the 4 m posts of the arcade are left out.
const CM_OSM := "Centrum Marszałkowska"

const CM_GLASS := Color("#6f98a4")
const CM_SHOP := Color("#2f3a42")
const CM_FIN := Color("#c9d0d4")
const CM_LED := Color("#e6eef6")
const CM_ROOF := Color("#6f7477")
const CM_FIN_STEP := 1.35
const CM_STOREY := 3.7
const CM_FRONT := Vector2(-0.94, 0.34)     # west: Marszałkowska and the Palace
const CM_NORTH := Vector2(-0.34, -0.94)    # north: Świętokrzyska


func _find_cmarsz() -> void:
	var q := _landmark(CM_OSM)
	if q.size() < 3:
		return
	var parts := _parts_in(q, func(b: Dictionary) -> bool:
			return float(b["h"]) > float(b["mh"]) and absf(_area(_pts(b["p"]))) > 30.0)
	_add_site("cmarsz", [q, Geometry2D.convex_hull(q)])
	if not sites.is_empty() and sites[-1]["key"] == "cmarsz":
		sites[-1]["raw"] = q
		sites[-1]["parts"] = parts
		sites[-1]["quiet"] = true


func _build_cmarsz(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["raw"]
	_g = _ground_under(ring)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var top_y := g
	# The parts stack (each tier's foot is the one under it's top) but overlap a little in the map:
	# a tier starts no lower than the podium's top, and only a top no other tier stands on gets a
	# parapet (two walls or fins in one plane flicker).
	var podium := 0.0
	var feet: Array[float] = []
	for b: Dictionary in site["parts"]:
		if float(b["mh"]) < 0.5:
			podium = maxf(podium, float(b["h"]))
		else:
			feet.append(float(b["mh"]))
	for b: Dictionary in site["parts"]:
		var poly := _pts(b["p"])
		var y0 := g + maxf(float(b["mh"]), podium if float(b["mh"]) >= 0.5 else 0.0)
		var y1 := g + float(b["h"])
		if y1 <= y0 + 0.5:
			continue
		top_y = maxf(top_y, y1)
		if float(b["mh"]) < 0.5:
			if y1 < g + 6.0:
				continue  # a low piece (the arcade's posts): the podium's shop storey covers it
			# The podium: the dark shop storey, then the glass over it.
			_prism(poly, g - 0.4, g + 4.4, CM_SHOP, none, M_PAVILION)
			_prism(poly, g + 4.4, y1, CM_GLASS, CM_ROOF, M_GLASS, M_STONE)
			_mullions(poly, g + 4.6, y1 - 0.2, CM_FIN_STEP, 0.18, CM_FIN)
			_cm_leds(poly, g + 4.4, y1)
		else:
			_prism(poly, y0, y1, CM_GLASS, CM_ROOF, M_GLASS, M_STONE)
			_mullions(poly, y0 + 0.2, y1 - 0.2, CM_FIN_STEP, 0.18, CM_FIN)
			_cm_leds(poly, y0, y1)
		var covered := false
		for f in feet:
			covered = covered or absf(f - float(b["h"])) < 0.3
		if not covered:
			_prism(poly, y1, y1 + 0.6, CM_FIN, none, M_STONE)  # the parapet
	# The names: the store over the shop storey on the corner, the offices on the top tier.
	var i := _edge_facing(ring, CM_FRONT, 10.0)
	if i >= 0:
		var a := ring[i]
		var c := ring[(i + 1) % ring.size()]
		var o := _out(ring, a, c)
		var mid := (a + c) * 0.5 + o * 0.3
		var k := minf(0.35 * a.distance_to(c) / Neon.length_of("SEZON"), 1.4 / (Neon.ROW_H * Neon.PIXEL))
		signs.append(["SEZON", Vector3(mid.x, g + 5.0, mid.y), Vector3(o.x, 0.0, o.y), k, Color(0.3, 0.85, 1.0)])
		k = minf(0.3 * a.distance_to(c) / Neon.length_of("HEJ!"), 2.4 / (Neon.ROW_H * Neon.PIXEL))
		signs.append(["HEJ!", Vector3(mid.x, top_y + 0.7, mid.y), Vector3(o.x, 0.0, o.y), k, Color(0.25, 0.45, 1.0)])
	var j := _edge_facing(ring, CM_NORTH, 6.0)
	if j >= 0:
		var a := ring[j]
		var c := ring[(j + 1) % ring.size()]
		var o := _out(ring, a, c)
		var mid := (a + c) * 0.5 + o * 0.3
		var k := minf(0.7 * a.distance_to(c) / Neon.length_of("SPACJE"), 1.8 / (Neon.ROW_H * Neon.PIXEL))
		signs.append(["SPACJE", Vector3(mid.x, top_y + 0.7, mid.y), Vector3(o.x, 0.0, o.y), k, Color(0.95, 0.96, 1.0)])
	_collide(ring)


## The night photo's white LED lines: on every fourth fin a short lit stroke in each storey, the
## strokes of one storey two fins over from the one below, so the faces read as a staggered dash
## pattern rather than full-height stripes. M_LAMP glows only at night.
func _cm_leds(poly: PackedVector2Array, y0: float, y1: float) -> void:
	if y1 - y0 < 2.0:
		return
	_mode = M_LAMP
	var floors := maxi(1, floori((y1 - y0) / CM_STOREY))
	var h := (y1 - y0) / floors
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var len := a.distance_to(b)
		if len < 4.0:
			continue
		var o := _out(poly, a, b)
		var d := (b - a) / len
		var n := maxi(1, roundi(len / CM_FIN_STEP))
		for f in floors:
			var ya := y0 + f * h + 0.5
			var yb := ya + h * 0.55
			for k in range(1 + 2 * (f % 2), n, 4):
				var c := a + d * len * k / n + o * 0.26
				var p0 := c - d * 0.17
				var p1 := c + d * 0.17
				_quad(Vector3(p0.x, ya, p0.y), Vector3(p1.x, ya, p1.y), Vector3(p1.x, yb, p1.y),
						Vector3(p0.x, yb, p0.y), Vector3(o.x, 0.0, o.y), CM_LED)
	_mode = M_STONE


# --- Nowogrodzka 31 and the rooftop billboard (F's four photos and Google 3D views, 2026-11-07) -------

## The cream six-storey office block on the south side of Nowogrodzka between Marszałkowska and
## Parkingowa, across the street from the Novotel (OpenStreetMap buildings 445 and 444, LoD2 roof
## about 24 m over the pavement). A C in plan: the long front along Parkingowa (78.5 m, east), a
## wing at each end reaching west, the court between them open towards Marszałkowska 99 (the white
## balconied slab, its own site). F's photos: a long regular grid of square windows (five office
## floors and a row of small attic windows), thin floor bands and a projecting cornice, shops and
## bars on the ground floor (fairy lights, neon, violet glass), white "offices to let" banners. The
## end wall on Nowogrodzka faces the Novotel: its east 11 m bare with windows and a to-let banner,
## the rest under a huge dark ad banner from the second floor up (a cat-food advert; here the
## parody MRAU, whose slogan is the parody's own), and over that wall's roof edge stands a white
## billboard 38 m wide on a steel stand, lit at night by 15 lamps on arms along its top edge (the
## streaks of light in the night photos are the camera's, F says: no beams in the air).
## Frame: u along the Parkingowa front from Nowogrodzka (south), v east (out of that front); the
## end wall is u = 0, facing -u (north).
const N31_AT := Vector2(-699.8, 586.4)    # in OSM 445 (the north half)
const N31_AT2 := Vector2(-685.2, 625.9)   # in OSM 444 (the south half)
const N31_O := Vector2(-704.5, 556.2)
const N31_A := Vector2(0.3454, 0.9384)
const N31_LEN := 78.5        # the Parkingowa front
const N31_END := 36.8        # the end wall on Nowogrodzka
const N31_BARE := 11.2       # its east part, not under the ad banner
const N31_DEPTH := 12.9      # the slab between the wings
const N31_WING := 12.8       # the wings' depth
const N31_GROUND := 4.6      # the shops' storey
const N31_FLOOR := 3.1
const N31_TOP := 24.0        # LoD2: the roof over the Nowogrodzka pavement
const N31_BAYS := 29
const N31_END_BAYS := 14
const N31_PLAN := [Vector2(0.0, 0.0), Vector2(N31_LEN, 0.0), Vector2(N31_LEN, -N31_END), Vector2(N31_LEN - 13.8, -N31_END),
		Vector2(N31_LEN - 13.8, -N31_DEPTH), Vector2(N31_WING, -N31_DEPTH), Vector2(N31_WING, -N31_END), Vector2(0.0, -N31_END)]
const N31_WALL := Color("#dbd6c9")
const N31_BAND := Color("#efebe0")
const N31_FRAME := Color("#f1efe8")
const N31_GLASS := Color("#232b33")
const N31_BASE := Color("#7b756a")
const N31_FASCIA := Color("#4b4741")
const N31_ROOF := Color("#6d6f70")
const N31_STEEL := Color("#6b7075")
const N31_BANNER := Color("#2b2e33")
const N31_PANEL := Color("#c3c8cb")
const N31_ART := Color("#40444a")
const N31_LAMP := Color("#fff4dc")
const N31_FAIRY := Color("#ffd98a")
## The shop panes along the Parkingowa front, bay by bay from Nowogrodzka: 0 dark glass, 1 warm,
## 2 pink, 3 cool; then the end wall's, from the east corner.
const N31_SHOPS_E := [2, 1, 1, 0, 1, 2, 1, 3, 1, 1, 0, 1, 2, 1, 1, 3, 1, 0, 0, 1, 1, 2, 1, 3, 1, 1, 0, 1, 1]
const N31_SHOPS_N := [1, 1, 0, 1, 2, 0, 1, 1, 3, 1, 0, 2, 1, 1]
## The to-let banners on the Parkingowa front (bays i0..i1, the third floor).
const N31_TO_LET := [Vector2i(5, 8), Vector2i(19, 22)]


func _find_nowogrodzka31() -> void:
	var q := _tallest_at(N31_AT)
	var q2 := _tallest_at(N31_AT2)
	if q.size() < 8:
		return
	var zone: Array = [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER))]
	if q2.size() >= 4:
		zone.append(_largest(Geometry2D.offset_polygon(q2, 1.5, Geometry2D.JOIN_MITER)))
	_add_site("nowogrodzka31", zone)
	if not sites.is_empty() and sites[-1]["key"] == "nowogrodzka31":
		sites[-1]["ring"] = _simplify(q, 0.15)
		sites[-1]["raw"] = q
		sites[-1]["raw2"] = q2


## A shop pane on a wall a→b: dark glass, or lit from inside (warm, pink, cool).
func _n31_pane(a: Vector2, b: Vector2, y0: float, y1: float, out: Vector2, kind: int, run: float) -> void:
	var keep := _mode
	var e := (b - a).normalized()
	_mode = M_STONE
	_wall(a - e * 0.1 + out * 0.06, b + e * 0.1 + out * 0.06, y0 - 0.12, y1 + 0.12, out, N31_FRAME.darkened(0.25), run)
	_mode = [M_GLASS, M_PAVILION, M_PAVILION + 0.375, M_PAVILION + 0.5][kind]
	_wall(a + out * 0.1, b + out * 0.1, y0, y1, out, Color("#2c3a40") if kind == 0 else Color("#4a5560"), run)
	_mode = keep


## A small bulb on a string (fairy lights): a lit square 14 cm wide.
func _n31_bulb(c: Vector2, e: Vector2, y: float, out: Vector2, col: Color) -> void:
	var keep := _mode
	_mode = M_LAMP
	_wall(c - e * 0.07, c + e * 0.07, y, y + 0.14, out, col)
	_mode = keep


## A to-let banner on a wall a→b (white, a red strip under the writing), `proud` out of it.
func _n31_to_let(a: Vector2, b: Vector2, y0: float, out: Vector2) -> void:
	_mode = M_STONE
	_wall(a + out * 0.16, b + out * 0.16, y0, y0 + 2.6, out, Color("#f1efe9"))
	_wall(a + out * 0.2, b + out * 0.2, y0, y0 + 0.7, out, Color("#c8242c"))
	var mid := (a + b) * 0.5 + out * 0.2
	signs.append(["BIURA", Vector3(mid.x, y0 + 1.75, mid.y), Vector3(out.x, 0.0, out.y), 0.34, Color(0.8, 0.08, 0.1)])
	signs.append(["DO WYNAJĘCIA", Vector3(mid.x, y0 + 0.85, mid.y), Vector3(out.x, 0.0, out.y), 0.3, Color(0.8, 0.08, 0.1)])


func _build_nowogrodzka31(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["raw"]
	_g = _ground_under(raw)
	var g := _g
	var none := Color(0, 0, 0, 0)
	_o = N31_O
	_a = N31_A
	_b = Vector2(_a.y, -_a.x)   # east, out of the Parkingowa front
	var top := g + N31_TOP
	var out_e := _b              # the Parkingowa front
	var out_n := -_a             # the end wall, onto Nowogrodzka and the Novotel
	var plan := PackedVector2Array()
	for p: Vector2 in N31_PLAN:
		plan.append(_w(p.x, p.y))
	_mode = M_STONE
	# The ground falls about 1.3 m to the south end: the walls reach down past it.
	_prism(plan, g - 2.0, top + 0.3, N31_WALL, none, M_STONE, M_STONE)
	_rimmed(plan, top + 0.3, N31_BAND, N31_ROOF)
	# The shops' plinth and fascia on the two street faces.
	_wall(_w(0.0, 0.05), _w(N31_LEN, 0.05), g - 2.0, g + 0.55, out_e, N31_BASE)
	_wall(_w(-0.05, -N31_END), _w(-0.05, 0.0), g - 2.0, g + 0.55, out_n, N31_BASE)
	_hang(_rect(N31_LEN * 0.5, 0.2, N31_LEN * 0.5, 0.2), g + 4.0, g + N31_GROUND, N31_FASCIA, N31_BASE, N31_FASCIA)
	_hang(_rect(-0.2, -N31_END * 0.5, 0.2, N31_END * 0.5), g + 4.0, g + N31_GROUND, N31_FASCIA, N31_BASE, N31_FASCIA)
	# The floor bands (the slab edges) and the cornice on both street faces; the corner pieces
	# only touch, so no two faces share a plane.
	for k in range(0, 6):
		var yb := g + N31_GROUND + N31_FLOOR * k - 0.1
		_hang(_rect(N31_LEN * 0.5, 0.08, N31_LEN * 0.5, 0.08), yb, yb + 0.32, N31_BAND, N31_BAND, N31_WALL)
		_hang(_rect(-0.08, -N31_END * 0.5, 0.08, N31_END * 0.5), yb, yb + 0.32, N31_BAND, N31_BAND, N31_WALL)
	_hang(_rect(N31_LEN * 0.5, 0.32, N31_LEN * 0.5, 0.32), top - 1.05, top + 0.05, N31_BAND, N31_BAND, N31_WALL)
	_hang(_rect(-0.32, -N31_END * 0.5 + 0.32, 0.32, N31_END * 0.5 + 0.32), top - 1.05, top + 0.05, N31_BAND, N31_BAND, N31_WALL)
	# The Parkingowa front: 29 bays of square windows over the shops.
	var bw := N31_LEN / float(N31_BAYS)
	for i in N31_BAYS:
		var uc := bw * (float(i) + 0.5)
		var let := false
		for r: Vector2i in N31_TO_LET:
			if i >= r.x and i <= r.y:
				let = true
		for k in 5:
			if let and k == 2:
				continue   # under the banner
			var y := g + N31_GROUND + N31_FLOOR * k
			_framed(_w(uc - 0.65, 0.0), _w(uc + 0.65, 0.0), y + 0.85, y + 2.3, out_e, N31_FRAME, N31_GLASS, float(i) * 4.5 + float(k) * 13.5)
		var ya := g + N31_GROUND + N31_FLOOR * 5.0
		_framed(_w(uc - 0.5, 0.0), _w(uc + 0.5, 0.0), ya + 0.6, ya + 1.5, out_e, N31_FRAME, N31_GLASS, float(i) * 4.5 + 71.0)
		_n31_pane(_w(uc - 1.1, 0.0), _w(uc + 1.1, 0.0), g + 0.6, g + 3.9, out_e, int(N31_SHOPS_E[i]), float(i) * 3.1)
	for r: Vector2i in N31_TO_LET:
		_n31_to_let(_w(bw * float(r.x) + 0.2, 0.0), _w(bw * float(r.y + 1) - 0.2, 0.0), g + N31_GROUND + N31_FLOOR * 2.0 + 0.3, out_e)
	# The end wall: shops all along; windows on every floor over its bare east part (with a to-let
	# banner), only the first floor's under the ad banner's hem.
	var ew := N31_END / float(N31_END_BAYS)
	for i in N31_END_BAYS:
		var vc := -ew * (float(i) + 0.5)
		_n31_pane(_w(0.0, vc + 1.05), _w(0.0, vc - 1.05), g + 0.6, g + 3.9, out_n, int(N31_SHOPS_N[i]), 90.0 + float(i) * 3.1)
		var rows := 5 if vc > -N31_BARE else 1
		for k in rows:
			if rows == 5 and k == 2:
				continue
			var y := g + N31_GROUND + N31_FLOOR * k
			_framed(_w(0.0, vc + 0.65), _w(0.0, vc - 0.65), y + 0.85, y + 2.3, out_n, N31_FRAME, N31_GLASS, 130.0 + float(i) * 4.5 + float(k) * 13.5)
		if rows == 5:
			var ya := g + N31_GROUND + N31_FLOOR * 5.0
			_framed(_w(0.0, vc + 0.5), _w(0.0, vc - 0.5), ya + 0.6, ya + 1.5, out_n, N31_FRAME, N31_GLASS, 200.0 + float(i) * 4.5)
	_n31_to_let(_w(0.0, -0.4), _w(0.0, -N31_BARE + 0.3), g + N31_GROUND + N31_FLOOR * 2.0 + 0.3, out_n)
	_mode = M_STONE
	var hem := g + N31_GROUND + N31_FLOOR + 0.4
	var b0 := -N31_BARE - 0.4
	var b1 := -N31_END + 0.4
	_wall(_w(-0.3, b0), _w(-0.3, b1), hem, top + 0.3, out_n, N31_BANNER)
	_wall(_w(-0.34, b0), _w(-0.34, b1), hem, hem + 0.4, out_n, N31_BANNER.darkened(0.3))
	for v: float in [-17.6, -24.0, -30.4]:
		_wall(_w(-0.32, v + 0.04), _w(-0.32, v - 0.04), hem + 0.4, top + 0.3, out_n, N31_BANNER.lightened(0.1))
	var mid_v := (b0 + b1) * 0.5
	for s: Array in [["SZTUKA", 1.3, 9.8], ["UKŁADANIA", 1.3, 7.0], ["MISKI", 1.3, 4.2]]:
		var p := _w(-0.3, mid_v)
		signs.append([s[0], Vector3(p.x, hem + float(s[2]), p.y), Vector3(out_n.x, 0.0, out_n.y), float(s[1]), Color(0.96, 0.96, 0.93)])
	var small := _w(-0.3, mid_v)
	signs.append(["DLA KOTÓW", Vector3(small.x, hem + 3.0, small.y), Vector3(out_n.x, 0.0, out_n.y), 0.5, Color(0.9, 0.9, 0.88)])
	# The lamps under the banner's hem, throwing light up its face.
	for k in 11:
		var vv := b0 - 1.2 - float(k) * 2.2
		var lp := _w(-0.9, vv)
		var arm0 := _w(-0.1, vv)
		_beam(Vector3(arm0.x, hem - 0.15, arm0.y), Vector3(lp.x, hem - 0.35, lp.y), 0.06, N31_STEEL)
		_prism(_square(lp, 0.12), hem - 0.45, hem - 0.3, N31_LAMP, N31_LAMP, M_LAMP, M_LAMP)
	# Fairy lights along the fascias, the shop names in neon.
	for k in 14:
		_n31_bulb(_w(2.0 + float(k) * 1.6, 0.22), _a, g + 3.7 + 0.12 * float(k % 2), out_e, N31_FAIRY)
	for k in 16:
		_n31_bulb(_w(-0.22, -13.0 - float(k) * 1.4), _b, g + 3.7 + 0.12 * float(k % 2), out_n, N31_FAIRY)
	var restau := _w(30.0, 0.3)
	signs.append(["RESTAURACJA", Vector3(restau.x, g + 4.0, restau.y), Vector3(out_e.x, 0.0, out_e.y), 0.5, Color(1.0, 0.14, 0.1)])
	var bar := _w(-0.3, -5.0)
	signs.append(["BUM BAR", Vector3(bar.x, g + 4.0, bar.y), Vector3(out_n.x, 0.0, out_n.y), 0.5, Color(1.0, 0.72, 0.2)])
	# The roof: a lift head and vent boxes.
	_lbox(30.0, -6.0, 2.2, 2.0, top + 0.3, top + 3.0, N31_WALL.darkened(0.04), M_STONE, N31_ROOF)
	_lbox(52.0, -5.5, 1.6, 1.4, top + 0.3, top + 1.8, N31_STEEL.lightened(0.2), M_STONE, N31_ROOF)
	_lbox(8.0, -24.0, 1.2, 0.9, top + 0.3, top + 1.5, N31_STEEL.lightened(0.15), M_STONE, N31_ROOF)
	_n31_billboard(top)
	_collide(raw)
	pocket_rings.append(raw)
	var raw2: PackedVector2Array = site.get("raw2", PackedVector2Array())
	if raw2.size() >= 3:
		_collide(raw2)
		pocket_rings.append(raw2)


## The rooftop billboard over the end wall's roof edge, facing the Novotel: a white panel 38 m
## wide and 8.6 m tall on a steel base and raking stays, with the advert on it (the bowl of food
## on the east, the cat, the parody MRAU on the west), 15 lamps on arms along its top edge that
## light its face.
func _n31_billboard(top: float) -> void:
	var u := -0.5                # the panel's face, a little out over the cornice
	var v0 := 0.4
	var v1 := -38.0              # over Marszałkowska 99's roof at its west end
	var y0 := top + 0.9
	var y1 := y0 + 8.6
	var vm := (v0 + v1) * 0.5
	var hv := (v0 - v1) * 0.5
	_mode = M_STONE
	_lbox(u + 0.7, vm, 0.4, hv, top + 0.3, top + 1.0, N31_STEEL, M_STONE, N31_STEEL)   # the base beam
	for v: float in [0.0, -5.4, -10.8, -16.2, -21.6, -27.0, -32.4, -37.4]:
		var foot := _w(u + 3.0, v)
		var head := _w(u + 0.1, v)
		_beam(Vector3(foot.x, top + 0.3, foot.y), Vector3(head.x, y1 - 1.0, head.y), 0.16, N31_STEEL)
	_lbox(u, vm, 0.14, hv, y0, y1, N31_PANEL, M_LAMP, N31_STEEL)       # the white face, lit
	var fu := u - 0.2   # the art's plane
	_lbox(fu, vm, 0.07, hv - 0.6, y0 + 0.9, y1 - 0.7, N31_ART, M_LAMP, N31_ART)
	# The bowl of food with its steam, then the cat.
	_lbox(fu - 0.2, -9.0, 0.1, 2.3, y0 + 1.7, y0 + 2.5, Color("#6b7276"), M_LAMP, Color("#6b7276"))
	_lbox(fu - 0.3, -9.2, 0.1, 1.4, y0 + 2.5, y0 + 3.6, Color("#b2432b"), M_LAMP, Color("#b2432b"))
	for v: float in [-7.8, -9.0, -10.2]:
		_lbox(fu - 0.2, v, 0.06, 0.32, y0 + 3.8, y0 + 6.6, Color("#9aa0a4"), M_LAMP, Color("#9aa0a4"))
	_lbox(fu - 0.3, -17.0, 0.1, 1.5, y0 + 1.0, y0 + 4.6, Color("#9a7448"), M_LAMP, Color("#9a7448"))   # the cat's body
	_lbox(fu - 0.3, -17.0, 0.1, 1.0, y0 + 4.6, y0 + 6.1, Color("#a9804f"), M_LAMP, Color("#a9804f"))   # its head
	_pyramid(_rect(fu - 0.3, -16.3, 0.12, 0.3), y0 + 6.1, y0 + 7.3, Color("#9a7448"))
	_pyramid(_rect(fu - 0.3, -17.7, 0.12, 0.3), y0 + 6.1, y0 + 7.3, Color("#9a7448"))
	var mark := _w(fu - 0.4, -29.0)
	signs.append(["MRAU", Vector3(mark.x, y0 + 3.3, mark.y), Vector3(-_a.x, 0.0, -_a.y), 1.8, Color(0.97, 0.97, 0.95)])
	signs.append(["DLA KOTÓW", Vector3(mark.x, y0 + 2.0, mark.y), Vector3(-_a.x, 0.0, -_a.y), 0.5, Color(0.9, 0.9, 0.88)])
	# Fifteen lamps on arms along the top edge, lighting the face (the panel glows at night).
	for k in 15:
		var vv := v0 - 1.2 - float(k) * 2.55
		var root := _w(u - 0.1, vv)
		var head := _w(u - 1.7, vv)
		_beam(Vector3(root.x, y1 - 0.15, root.y), Vector3(head.x, y1 + 0.5, head.y), 0.07, N31_STEEL)
		_prism(_square(head, 0.2), y1 + 0.38, y1 + 0.82, N31_LAMP, N31_LAMP, M_LAMP, M_LAMP)


# --- Marszałkowska 99 (F's photos and Google 3D views, 2026-11-07) ------------------------------

## The white eight-storey slab along Marszałkowska between Nowogrodzka and Żurawia, behind
## Nowogrodzka 31's west wing (OpenStreetMap building 5505, LoD2 roof 27.3 m over the pavement).
## F's night photos show its narrow north end beside the ad banner, stacked with balconies; the 3D
## views its Marszałkowska front, a grid of windows and balconies over the shops, a yellow ad
## banner near the north end. Built in Nowogrodzka 31's frame (u south, v east): the slab is
## u 0..77, v -53.8 (the Marszałkowska front) to -40.3 (the court), with the stair tower's bump
## out into the court.
const M99_AT := Vector2(-738.2, 600.6)
const M99_V0 := -53.8
const M99_V1 := -40.3
const M99_LEN := 77.0
const M99_TOP := 27.3
const M99_GROUND := 4.5
const M99_FLOOR := 2.85
const M99_BAYS := 22
const M99_WALL := Color("#e6e4dc")
const M99_SLAB := Color("#d6d4cc")
const M99_RAIL := Color("#efefea")
const M99_GLASS := Color("#2b333b")
const M99_ROOF := Color("#77797a")


func _find_marszalkowska99() -> void:
	var q := _tallest_at(M99_AT)
	if q.size() < 8:
		return
	_add_site("marszalkowska99", [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "marszalkowska99":
		sites[-1]["ring"] = _simplify(q, 0.15)
		sites[-1]["raw"] = q


## A balcony: a slab 1.1 m deep on face `out` at c (plan), its solid parapet front and sides.
func _m99_balcony(c: Vector2, e: Vector2, out: Vector2, y: float, half: float) -> void:
	var p := PackedVector2Array([c - e * half, c + e * half, c + e * half + out * 1.1, c - e * half + out * 1.1])
	_hang(p, y - 0.18, y, M99_SLAB, M99_SLAB, M99_SLAB.darkened(0.15))
	var f := PackedVector2Array([c - e * half + out * 1.0, c + e * half + out * 1.0, c + e * half + out * 1.1, c - e * half + out * 1.1])
	_prism(f, y, y + 1.0, M99_RAIL, M99_RAIL, M_STONE, M_STONE)


func _build_marszalkowska99(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["raw"]
	_g = _ground_under(raw)
	var g := _g
	var none := Color(0, 0, 0, 0)
	_o = N31_O
	_a = N31_A
	_b = Vector2(_a.y, -_a.x)
	var top := g + M99_TOP
	var out_w := -_b    # Marszałkowska
	var out_c := _b     # the court
	var out_n := -_a    # Nowogrodzka
	_mode = M_STONE
	_prism(_rect(M99_LEN * 0.5, (M99_V0 + M99_V1) * 0.5, M99_LEN * 0.5, (M99_V1 - M99_V0) * 0.5), g - 1.0, top + 0.3, M99_WALL, none,
			M_STONE, M_STONE)
	_rimmed(_rect(M99_LEN * 0.5, (M99_V0 + M99_V1) * 0.5, M99_LEN * 0.5, (M99_V1 - M99_V0) * 0.5), top + 0.3, M99_RAIL, M99_ROOF)
	_lbox(40.45, -36.45, 1.85, 3.85, g - 1.0, top + 1.8, M99_WALL.darkened(0.04), M_STONE, M99_ROOF)   # the stair tower
	_lbox(20.0, -47.0, 2.4, 2.0, top + 0.3, top + 2.3, M99_WALL.darkened(0.05), M_STONE, M99_ROOF)
	_lbox(58.0, -47.0, 2.4, 2.0, top + 0.3, top + 2.3, M99_WALL.darkened(0.05), M_STONE, M99_ROOF)
	# The shops' dark base on the Marszałkowska front and the north end.
	_wall(_w(0.0, M99_V0 - 0.05), _w(M99_LEN, M99_V0 - 0.05), g - 1.0, g + 0.5, out_w, N31_BASE)
	_hang(_rect(M99_LEN * 0.5, M99_V0 - 0.25, M99_LEN * 0.5, 0.25), g + 3.9, g + M99_GROUND, N31_FASCIA, N31_BASE, N31_FASCIA)
	var bw := M99_LEN / float(M99_BAYS)
	var floors := floori((M99_TOP - M99_GROUND - 0.6) / M99_FLOOR)
	for i in M99_BAYS:
		var uc := bw * (float(i) + 0.5)
		_n31_pane(_w(uc + 1.3, M99_V0), _w(uc - 1.3, M99_V0), g + 0.6, g + 3.8, out_w, [1, 0, 1, 2, 1, 3, 0, 1][i % 8], 300.0 + float(i) * 3.1)
		for k in floors:
			var y := g + M99_GROUND + M99_FLOOR * float(k)
			# The Marszałkowska front: a window in every bay, a balcony in front of every other one.
			_framed(_w(uc + 0.7, M99_V0), _w(uc - 0.7, M99_V0), y + 0.8, y + 2.3, out_w, M99_RAIL, M99_GLASS, 400.0 + float(i) * 4.5 + float(k) * 13.5)
			if i % 2 == 1:
				_m99_balcony(_w(uc, M99_V0), _a, out_w, y + 0.2, 1.5)
			# The court side: plain windows.
			_framed(_w(uc - 0.65, M99_V1), _w(uc + 0.65, M99_V1), y + 0.85, y + 2.25, out_c, M99_RAIL, M99_GLASS, 700.0 + float(i) * 4.5 + float(k) * 13.5)
	# The north end on Nowogrodzka: two stacks of balconies (F's night photos).
	for vc: float in [-50.2, -43.9]:
		for k in floors:
			var y := g + M99_GROUND + M99_FLOOR * float(k)
			_framed(_w(0.0, vc - 0.7), _w(0.0, vc + 0.7), y + 0.8, y + 2.3, out_n, M99_RAIL, M99_GLASS, 900.0 + vc * 3.0 + float(k) * 13.5)
			_m99_balcony(_w(0.0, vc), _b, out_n, y + 0.2, 1.7)
	# The yellow ad banner on the Marszałkowska front by the north end.
	_mode = M_STONE
	_wall(_w(13.5, M99_V0 - 1.3), _w(3.0, M99_V0 - 1.3), g + M99_GROUND + 0.3, g + M99_GROUND + 2.0 * M99_FLOOR, out_w, Color("#e8c32a"))
	var ad := _w(8.25, M99_V0 - 1.3)
	signs.append(["PROMOCJA", Vector3(ad.x, g + M99_GROUND + 1.6, ad.y), Vector3(out_w.x, 0.0, out_w.y), 0.6, Color(0.12, 0.12, 0.14)])
	_collide_raw(site)


# --- Cyfrowy Parking Novotel, Nowogrodzka 27 (F's five photos, 2026-11-07) ----------------------

## The open-deck car park behind the hotel, an L of 36 x 44 m on Nowogrodzka and a 14 m wing running
## 87 m down Parkingowa (the OSM outline "parking", 30.7 m): a ground storey of shop glass, then
## eight decks whose concrete spandrels (1.75 m, a 3.45 m pitch) carry one painted mural round the
## corner: red swirls with orange patches and white roses at the Nowogrodzka end, turning green over
## teal and light blue down Parkingowa. The bar sits on the corner (parody names: KLUBOLEJNIA on
## Nowogrodzka, LEJALNIA drink bar on Parkingowa, blue neon, a red lit pier), then the dark entry
## with its red-and-white barrier and the blue P, the lit shops, and along the Nowogrodzka foot
## the poster boards. Beside it the blank corrugated wall of the next block carries a parody of the
## paint brand's wordmark (KOLORKI) and the mural's red head. Frame: u along the Parkingowa face
## from the corner (south), v out of it (west); the corner is the origin. Log docs/landmarks/cparking.md.
const CP_AT := Vector2(-660.0, 580.0)
const CP_O := Vector2(-682.5, 544.6)
const CP_A := Vector2(0.30148, 0.95354)
const CP_GH := 4.8            # the ground storey: shop glass 3.3 m under a 1.5 m fascia
const CP_PITCH := 3.45        # deck to deck
const CP_LEVELS := 8
const CP_BEAM := 0.65         # a spandrel hangs this far under its deck...
const CP_PARAPET := 1.1       # ...and stands this far over it (1.75 m together)
const CP_SETBACK := 5.0       # the lit core behind the open decks
const CP_WALL_A := Vector2(-648.6, 533.2)   # the next block's Nowogrodzka face (the corrugated wall)
const CP_WALL_B := Vector2(-627.1, 525.8)
const CP_WALL_H := 22.0
const CP_RED_D := Color("#9b3b36")
const CP_ORANGE := Color("#d98238")
const CP_ORANGE_L := Color("#e69b48")
const CP_WHITE := Color("#ece6d8")
const CP_GREEN := Color("#86b96a")
const CP_GREEN_L := Color("#a9cd74")
const CP_YELLOWG := Color("#cfd57c")
const CP_TEAL := Color("#4fa9a6")
const CP_BLUE := Color("#93c4d6")
const CP_CONC := Color("#bdb8ab")
const CP_FLOOR := Color("#9c9a92")
const CP_CORE := Color("#6d7573")
const CP_DARK := Color("#24282d")
const CP_NAVY := Color("#1f2f6b")
const CP_BLUE_NEON := Color(0.2, 0.5, 1.0)
const CP_POSTERS := [Color("#4b2f7a"), Color("#e08a2c"), Color("#1f2f66"), Color("#b83a7a"), Color("#2c8a8a"), Color("#2a2218"), Color("#e6e2d6")]


func _find_cparking() -> void:
	var q := _tallest_at(CP_AT)
	if q.size() < 5:
		return
	_add_site("cparking", [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "cparking":
		sites[-1]["ring"] = _simplify(q, 0.15)
		sites[-1]["raw"] = q


func _cp_hash(a: float, b: float) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)


## Which face an edge is: 0 Nowogrodzka, 1 Parkingowa, 2 the north block's east face, 3 the wing's
## south end, 4 the inner faces (the wing's east side and the step), mostly hidden by neighbours.
func _cp_face(a: Vector2, b: Vector2) -> int:
	var lm := _local((a + b) * 0.5)
	if lm.x < 1.5:
		return 0
	if lm.y > -1.5:
		return 1
	if lm.x > 86.0:
		return 3
	if lm.y < -30.0:
		return 2
	return 4


## The mural's colour at `pp` metres round the corner (the Nowogrodzka face counted from its far
## end, 0 to 35.8, then down Parkingowa) on deck `k` (0 lowest).
func _cp_mural(face: int, pp: float, k: int) -> Color:
	var h := _cp_hash(pp * 0.61, float(k) * 3.7 + float(face))
	var red := CP_RED if h < 0.62 else CP_RED_D
	var orange := CP_ORANGE if h < 0.7 else CP_ORANGE_L
	var u := pp - 35.8
	match face:
		0:
			if k == 0 and pp > 12.0:
				return orange
			if (k == 1 and pp > 27.0) or (k == 2 and pp > 32.0):
				return orange
			return red
		1:
			if u < 38.0:
				if k <= 2 or (k == 4 and u > 10.0 and u < 26.0) or (k == 7 and u > 24.0):
					return orange
				return red
			var d := (u - 40.0) / 7.0
			var g_edge := 7.4 - d
			if float(k) >= g_edge:
				return CP_YELLOWG if h > 0.9 else (CP_GREEN if h < 0.5 else CP_GREEN_L)
			if float(k) >= g_edge - 2.6:
				return CP_TEAL if h < 0.6 else CP_BLUE
			return orange if k <= 1 else red
		2:
			if k >= 4:
				return CP_GREEN if h < 0.55 else CP_GREEN_L
			return CP_TEAL if h < 0.6 else CP_BLUE
		3:
			return CP_TEAL if h < 0.55 else CP_BLUE
	return Color("#a9b4a5") if k >= 4 else Color("#9fb3b0")


## A wall in the local plan (u, v) facing the local direction `out`, `proud` metres off the line.
func _cp_lw(u0: float, v0: float, u1: float, v1: float, y0: float, y1: float, out: Vector2, col: Color, mode := M_STONE, proud := 0.0) -> void:
	var o := _a * out.x + _b * out.y
	var keep := _mode
	_mode = mode
	_wall(_w(u0, v0) + o * proud, _w(u1, v1) + o * proud, y0, y1, o, col)
	_mode = keep


func _build_cparking(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	var g := _g
	_o = CP_O
	_a = CP_A
	_b = Vector2(-CP_A.y, CP_A.x)  # out of the Parkingowa face
	var none := Color(0, 0, 0, 0)
	var f_top := g + CP_GH + CP_BEAM + CP_PITCH * (CP_LEVELS - 1)
	# The base, and behind the open decks the lit core.
	_prism(ring, g - 0.6, g + CP_GH, CP_CONC, none, M_STONE)
	var core := _largest(Geometry2D.offset_polygon(ring, -CP_SETBACK, Geometry2D.JOIN_MITER))
	if core.size() >= 3:
		_prism(core, g + CP_GH, f_top, CP_CORE, none, M_LAMP, M_STONE)
	var slab := _largest(Geometry2D.offset_polygon(ring, -0.35, Geometry2D.JOIN_MITER))
	_mode = M_STONE
	for k in CP_LEVELS:
		_cap(slab, g + CP_GH + CP_BEAM + CP_PITCH * k, CP_FLOOR if k < CP_LEVELS - 1 else Color("#8a8882"))
	# The spandrels, cell by cell, in the mural's colours; columns in the openings; the parapet tops.
	var roses := 0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 1.0:
			continue
		var e := (b - a) / ln
		var out := _out(ring, a, b)
		var face := _cp_face(a, b)
		var cell := 1.8 if face < 4 else 4.0
		var n := ceili(ln / cell)
		for k in CP_LEVELS:
			var f := g + CP_GH + CP_BEAM + CP_PITCH * k
			var y0 := f - CP_BEAM
			var y1 := f + CP_PARAPET
			var ym := y0 + 0.9
			for j in n:
				var p0 := a + e * (ln * float(j) / n)
				var p1 := a + e * (ln * float(j + 1) / n)
				var lm := _local((p0 + p1) * 0.5)
				var pp := lm.y + 35.8 if face == 0 else (35.8 + lm.x if face == 1 else (absf(lm.x) if face == 2 else lm.x))
				var base := _cp_mural(face, pp, k)
				var j1 := 0.92 + 0.12 * _cp_hash(pp, float(k) + 0.5)
				var j2 := 0.9 + 0.14 * _cp_hash(pp + 3.1, float(k) + 1.5)
				_mode = M_MEMBRANE + 0.5   # floodlit paint: bright at night
				if face == 4:
					_wall(p0, p1, y0, y1, out, Color(base.r * j1, base.g * j1, base.b * j1))
				else:
					_wall(p0, p1, y0, ym, out, Color(base.r * j1, base.g * j1, base.b * j1))
					_wall(p0, p1, ym, y1, out, Color(base.r * j2, base.g * j2, base.b * j2))
			# The parapet's top edge.
			_mode = M_STONE
			_cap(PackedVector2Array([a, b - e * 0.35, b - e * 0.35 - out * 0.35, a - out * 0.35]), y1, Color("#c9c4b6"))
			if face >= 4:
				continue
			# Columns in the opening above (not under the roof deck), 5.6 m apart.
			if k < CP_LEVELS - 1:
				var c := 0
				while 2.0 + 5.6 * c < ln - 1.0:
					var m := a + e * (2.0 + 5.6 * c)
					var lmm := _local(m)
					var ppm := lmm.y + 35.8 if face == 0 else 35.8 + lmm.x
					var warm := _cp_mural(face, ppm, k) == CP_ORANGE or _cp_hash(ppm, float(k) * 1.3) < 0.18
					_wall(m - e * 0.3 - out * 0.55, m + e * 0.3 - out * 0.55, f + CP_PARAPET, f + CP_PITCH - CP_BEAM, out,
							CP_ORANGE if warm and ppm < 60.0 else Color("#cfcabd"))
					c += 1
			# White roses on the red and orange: a ring of two discs, the second a darker swirl.
			var c2 := 0
			while 1.6 + 5.6 * c2 < ln - 1.0 and roses < 90:
				var h2 := _cp_hash(a.x * 0.37 + float(c2), float(k) * 2.9 + a.y * 0.11)
				var m2 := a + e * (1.6 + 5.6 * c2 + (h2 - 0.5) * 2.4)
				var lm2 := _local(m2)
				var pp2 := lm2.y + 35.8 if face == 0 else (35.8 + lm2.x if face == 1 else 99.0)
				var chance := 0.55 if pp2 < 82.0 else 0.0
				if face == 1 and pp2 > 82.0:
					chance = 0.12
				if h2 < chance and _cp_mural(face, pp2, k) in [CP_RED, CP_RED_D, CP_ORANGE, CP_ORANGE_L]:
					var r := 0.45 + 0.5 * _cp_hash(h2, float(k))
					var pos := m2 + out * 0.07
					var yc := f + 0.25 + 0.2 * (h2 - 0.3)
					_mode = M_MEMBRANE + 0.5
					_disc(Vector3(pos.x, yc, pos.y), Vector3(out.x, 0.0, out.y), r, 8, CP_WHITE)
					var pos2 := m2 + out * 0.15 + e * (r * 0.12)
					_disc(Vector3(pos2.x, yc + r * 0.1, pos2.y), Vector3(out.x, 0.0, out.y), r * 0.5, 6, CP_RED_D)
					roses += 1
				c2 += 1
	# The roof deck: two stair and lift heads and the lamp poles.
	_lbox(8.0, -9.0, 3.2, 2.6, f_top, f_top + 3.2, CP_CONC, M_STONE, Color("#77756f"))
	_lbox(76.0, -7.0, 2.6, 3.0, f_top, f_top + 3.2, CP_CONC, M_STONE, Color("#77756f"))
	for pole: Vector2 in [Vector2(14.0, -10.0), Vector2(32.0, -10.0), Vector2(14.0, -26.0), Vector2(32.0, -26.0), Vector2(56.0, -7.0), Vector2(70.0, -7.0)]:
		_lbox(pole.x, pole.y, 0.07, 0.07, f_top, f_top + 4.0, Color("#6e7378"), M_STONE)
		_lbox(pole.x, pole.y, 0.3, 0.3, f_top + 4.0, f_top + 4.2, Color(0.75, 0.68, 0.5), M_LAMP)
	_cp_ground(g)
	_cp_wall_panel(g)
	_collide_raw(site)


## The ground storey: the corner bar on both faces, the entry with its barrier, the shops down
## Parkingowa and the poster boards along Nowogrodzka.
func _cp_ground(g: float) -> void:
	var west := Vector2(0.0, 1.0)
	var north := Vector2(-1.0, 0.0)
	var glass := Color("#3b454d")
	var fascia := Color("#262a30")
	var cream := Color("#e4dccb")
	# Corner bar, Parkingowa side (LEJALNIA): glass between dark mullions, a blue tube under the fascia.
	_cp_lw(0.6, 0.0, 12.4, 0.0, g + 0.45, g + 3.3, west, glass, M_PAVILION, 0.12)
	for u: float in [3.5, 6.5, 9.5]:
		_cp_lw(u - 0.08, 0.0, u + 0.08, 0.0, g + 0.45, g + 3.3, west, CP_DARK, M_STONE, 0.17)
	_cp_lw(0.0, 0.0, 12.8, 0.0, g + 3.3, g + CP_GH, west, fascia, M_STONE, 0.18)
	_cp_lw(0.6, 0.0, 12.4, 0.0, g + 3.18, g + 3.3, west, CP_BLUE_NEON, M_LAMP + 0.5, 0.2)
	_cp_lw(0.6, 0.0, 12.4, 0.0, g + 0.38, g + 0.5, west, CP_BLUE_NEON, M_LAMP + 0.5, 0.2)
	var at := _w(6.4, 0.0) + _b * 0.2
	signs.append(["LEJALNIA", Vector3(at.x, g + 3.3, at.y), Vector3(_b.x, 0.0, _b.y), 0.7, CP_BLUE_NEON])
	var at2 := _w(6.4, 0.0) + _b * 0.2
	signs.append(["DRINK BAR", Vector3(at2.x, g + 2.55, at2.y), Vector3(_b.x, 0.0, _b.y), 0.3, CP_BLUE_NEON])
	# The same bar round the corner on Nowogrodzka (KLUBOLEJNIA).
	_cp_lw(0.0, -0.6, 0.0, -9.8, g + 0.45, g + 3.3, north, glass, M_PAVILION, 0.12)
	for v: float in [-3.5, -6.5]:
		_cp_lw(0.0, v - 0.08, 0.0, v + 0.08, g + 0.45, g + 3.3, north, CP_DARK, M_STONE, 0.17)
	_cp_lw(0.0, 0.0, 0.0, -10.2, g + 3.3, g + CP_GH, north, fascia, M_STONE, 0.18)
	_cp_lw(0.0, -0.6, 0.0, -9.8, g + 3.18, g + 3.3, north, CP_BLUE_NEON, M_LAMP + 0.5, 0.2)
	_cp_lw(0.0, -0.6, 0.0, -9.8, g + 0.38, g + 0.5, north, CP_BLUE_NEON, M_LAMP + 0.5, 0.2)
	var at3 := _w(0.0, -5.0) - _a * 0.2
	signs.append(["KLUBOLEJNIA", Vector3(at3.x, g + 3.35, at3.y), Vector3(-_a.x, 0.0, -_a.y), 0.45, CP_BLUE_NEON])
	# The piers: the cream one on the corner, one at each end, the right one lit red.
	_lbox(0.4, 0.0, 0.6, 0.6, g, g + CP_GH, cream, M_STONE)
	_lbox(0.0, -10.4, 0.5, 0.5, g, g + CP_GH, cream, M_STONE)
	_lbox(13.1, 0.0, 0.5, 0.5, g, g + 4.0, cream, M_STONE)
	_lbox(13.1, 0.55, 0.12, 0.12, g + 0.3, g + 3.5, Color(0.75, 0.1, 0.25), M_LAMP)
	# The entry: a dark mouth with a pink light, the barrier, its orange post, the blue P.
	_cp_lw(14.2, 0.0, 24.2, 0.0, g, g + 3.6, west, Color("#1b1c20"), M_STONE, 0.13)
	_cp_lw(14.2, 0.0, 24.2, 0.0, g + 3.55, g + 3.67, west, Color(1.0, 0.2, 0.62), M_LAMP, 0.15)
	_cp_lw(14.2, 0.0, 24.2, 0.0, g + 3.67, g + CP_GH, west, Color("#8d897f"), M_STONE, 0.14)
	for s in 9:
		_lbox(14.6 + 0.8 * s, 1.7, 0.4, 0.07, g + 1.1, g + 1.24, Color("#c23a32") if s % 2 == 0 else CP_WHITE, M_STONE)
	_lbox(14.0, 1.7, 0.2, 0.2, g, g + 1.25, CP_ORANGE, M_STONE)
	_lbox(22.2, 1.7, 0.1, 0.1, g, g + 1.2, Color("#6e7378"), M_STONE)
	_lbox(25.2, 2.4, 0.05, 0.05, g, g + 2.6, Color("#6e7378"), M_STONE)
	_lbox(25.2, 2.4, 0.36, 0.03, g + 2.15, g + 2.95, Color("#1d4fa0"), M_STONE)
	var pat := _w(25.2, 2.4) + _b * 0.04
	signs.append(["P", Vector3(pat.x, g + 2.2, pat.y), Vector3(_b.x, 0.0, _b.y), 0.3, Color(1, 1, 1)])
	# The shops down Parkingowa: three lit units, then a plain run with a roller door.
	var tones := [0.0, 0.5, 0.375]
	var boards := [Color("#d9cfa8"), Color("#bfc7cc"), Color("#c9a0b8")]
	for s in 3:
		var u0 := 25.5 + 12.2 * s
		_cp_lw(u0, 0.0, u0 + 11.4, 0.0, g + 0.5, g + 3.2, west, Color("#3b454d"), M_PAVILION + tones[s], 0.12)
		_cp_lw(u0, 0.0, u0 + 11.4, 0.0, g + 3.2, g + CP_GH, west, boards[s], M_STONE, 0.14)
		_cp_lw(u0 + 5.6, 0.0, u0 + 5.8, 0.0, g + 0.5, g + 3.2, west, CP_DARK, M_STONE, 0.17)
	_cp_lw(70.0, 0.0, 76.0, 0.0, g, g + 3.2, west, Color("#5b5f63"), M_STONE, 0.1)
	# The poster boards along the Nowogrodzka foot: 1.15 m sheets, a hand's gap between.
	var v := -11.0
	var p := 0
	while v > -35.4:
		_cp_lw(0.0, v, 0.0, v - 1.15, g + 0.8, g + 3.0, north, CP_POSTERS[p % CP_POSTERS.size()] if _cp_hash(float(p), 1.0) < 0.7 else CP_POSTERS[(p * 3) % CP_POSTERS.size()], M_STONE, 0.1)
		v -= 1.4
		p += 1


## The corrugated wall of the next block on Nowogrodzka, its parody wordmark and the mural's red
## head climbing it from the car park's side, and the posters along its foot.
func _cp_wall_panel(g: float) -> void:
	var a := CP_WALL_A
	var b := CP_WALL_B
	var ln := a.distance_to(b)
	var e := (b - a) / ln
	var out := Vector2(e.y, -e.x)
	var gw: float = map.terrain_height(a.x, a.y)
	var n := ceili(ln / 0.55)
	_mode = M_MEMBRANE + 0.5
	for j in n:
		var t0 := ln * float(j) / n
		var t1 := ln * float(j + 1) / n
		var tm := (t0 + t1) * 0.5
		var pa := a + e * t0 + out * 0.25
		var pb := a + e * t1 + out * 0.25
		var white := Color("#e6e8e9") if j % 2 == 0 else Color("#d8dbdc")
		var red := 0.0
		if tm < ln * 0.42:
			red = 15.0 * pow(1.0 - tm / (ln * 0.42), 0.55)
		if red > 0.5:
			var rc := Color("#c4472f") if j % 2 == 0 else Color("#a83a2c")
			_wall(pa, pb, gw, gw + red, out, rc)
			_wall(pa, pb, gw + red, gw + CP_WALL_H, out, white)
		else:
			_wall(pa, pb, gw, gw + CP_WALL_H, out, white)
	# Posters along the foot, continuing the car park's row.
	var t := 0.6
	var q := 0
	while t < ln - 1.2:
		var pa2 := a + e * t + out * 0.3
		var pb2 := a + e * (t + 1.15) + out * 0.3
		_wall(pa2, pb2, gw + 0.8, gw + 3.0, out, CP_POSTERS[(q * 2 + 1) % CP_POSTERS.size()])
		t += 1.4
		q += 1
	# The wordmark (KOLORKI) in navy pixels, a rainbow swoosh over it; read from the north, west on the right.
	var org := a + e * (ln * 0.94) + out * 0.28
	var base_y := gw + 8.6
	var px := 0.26
	var cursor := 0.0
	for ch in "KOLORKI":
		var rows: Array = Neon.FONT[ch]
		for gy in 7:
			var line: String = rows[gy]
			var gx := 0
			while gx < 5:
				if line[gx] == "#":
					var gx2 := gx
					while gx2 + 1 < 5 and line[gx2 + 1] == "#":
						gx2 += 1
					_wall(org - e * (cursor + gx * px), org - e * (cursor + (gx2 + 1) * px), base_y + (6 - gy) * px, base_y + (7 - gy) * px, out, CP_NAVY)
					gx = gx2 + 1
				else:
					gx += 1
		cursor += 6.0 * px
	var rainbow := [Color("#d94a3a"), Color("#e8963a"), Color("#e8d04a"), Color("#6fbf5a"), Color("#4a8fd0"), Color("#7a58b8")]
	for s in rainbow.size():
		var sx := 0.3 + s * 0.85
		var sy := base_y + 2.35 + sin(float(s) * 0.55) * 0.55
		_wall(org - e * sx, org - e * (sx + 0.7), sy, sy + 0.34, out, rainbow[s])


# --- Próżna and Plac Grzybowski (F's photos, 2026-11-08) ---------------------------------------

## Próżna, the one-way street of 1900s tenements between Plac Grzybowski and Marszałkowska, from F's
## photos (refs/prozna, docs/landmarks/photo-reports/prozna.md): the south side's two cream
## tenements (Próżna 9 and its neighbour: a rusticated ground floor of round arches over dark
## lattice glass, three floors of tall windows with pediment hoods and stone-balustrade balconies on
## the first, an attic of small arched windows, a heavy cornice), the two kerbs' graphite bollards
## every 4 m and the café planters. The road is granite setts and the pavements grey slabs
## (ground.gdshader PZ_*). The mass stays LoD2's, in its plaster; the north side's brick Próżna 14 is
## the photo front `b1399` (game/data/photo_fronts.json).
const PZ_LINE := [Vector2(-1371.1, -239.4), Vector2(-1361.0, -243.6), Vector2(-1279.1, -277.2),
		Vector2(-1217.2, -302.4), Vector2(-1215.1, -303.3), Vector2(-1208.1, -306.1)]
## The two south tenements' street fronts, east end to west end (the outside, the street, on the frame's +v).
const PZ_FRONTS := [[Vector2(-1317.9, -254.6), Vector2(-1356.3, -238.6), 11],
		[Vector2(-1281.8, -269.4), Vector2(-1317.9, -254.6), 10]]
const PZ_WALL := Color("#f1ecdf")       ## the 2013 restoration: near-white plaster (F-IMG_7533, 7534)
const PZ_BASE := Color("#e0d3b4")       ## the rusticated ground floor, buff
const PZ_TRIM := Color("#f2ecd8")       ## frames, hoods, balustrades
const PZ_GLOW := Color("#ffc36b")        ## the amber uplights under the hoods and balcony slabs (F-IMG_7534)
const PZ_GLASS := Color("#2b2522")      ## the dark lattice glazing of the arches (photo 3)
const PZ_PANE := Color("#35404a")
const PZ_ZINC := Color("#58595c")
const PZ_BOLLARD := Color("#3d3f43")    ## graphite posts with a pale cap (photos 1, 3)
const PZ_STOREY := 3.35   ## the photo front the street block measured put the eave at 17.7 m
const PZ_GF := 4.6
const PZ_ATTIC := 2.6


func _find_prozna() -> void:
	var one := _tallest_at(Vector2(-1334.0, -243.0))
	var two := _tallest_at(Vector2(-1300.0, -252.0))
	if one.size() >= 3 and two.size() >= 3:
		_add_site("prozna", [one, two])
		sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": PZ_WALL, "roof": PZ_ZINC}
		sites[-1]["quiet"] = true
	# The square's water garden, its terraces and benches: a small zone over the open ground.
	_add_site("plac_grzybowski", [PackedVector2Array([Vector2(-1436.0, -240.0), Vector2(-1392.0, -240.0),
			Vector2(-1392.0, -176.0), Vector2(-1436.0, -176.0)])])
	if not sites.is_empty() and sites[-1]["key"] == "plac_grzybowski":
		sites[-1]["quiet"] = true


## The point `dist` m along Próżna's centreline, with the street's direction there.
func _pz_at(dist: float) -> Array:
	var rest := dist
	for i in PZ_LINE.size() - 1:
		var a: Vector2 = PZ_LINE[i]
		var b: Vector2 = PZ_LINE[i + 1]
		var l := a.distance_to(b)
		if rest <= l:
			var d := (b - a) / l
			return [a + d * rest, d]
		rest -= l
	var last: Vector2 = PZ_LINE[PZ_LINE.size() - 1]
	return [last, Vector2.RIGHT]


func _build_prozna(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	for f: Array in PZ_FRONTS:
		_pz_front(f[0], f[1], int(f[2]))
	_pz_bollards()
	_pz_planters()


## One tenement front in the photos' order: a rusticated ground floor of round arches (three
## stepped boxes make each arch's head), a string course, three floors of tall windows, pediment
## hoods and balustraded balconies on the first, an attic of small arched windows, the cornice.
func _pz_front(from: Vector2, to: Vector2, bays: int) -> void:
	_o = from
	_a = (to - from).normalized()
	_b = Vector2(-_a.y, _a.x)  # out of the front, into the street
	var width := from.distance_to(to)
	var mid := width * 0.5
	var bay := width / bays
	var g := _ground_under(PackedVector2Array([from, to, from + _b * 4.0, to + _b * 4.0]))
	var top := PZ_GF + 3.0 * PZ_STOREY + PZ_ATTIC
	_lbox(mid, 0.1, mid, 0.14, g - 0.3, g + PZ_GF, PZ_BASE)
	_lbox(mid, 0.1, mid, 0.14, g + PZ_GF, g + top, PZ_WALL)
	_lbox(mid, 0.3, mid, 0.1, g + PZ_GF - 0.45, g + PZ_GF + 0.15, PZ_TRIM)
	for k in bays + 1:  # the piers of the arcade
		_lbox(k * bay, 0.26, 0.32, 0.12, g, g + PZ_GF - 0.5, PZ_BASE.lightened(0.05))
	for k in bays:
		var u := (k + 0.5) * bay
		var w := bay * 0.5 - 0.35
		_lbox(u, 0.24, w, 0.03, g + 0.25, g + PZ_GF - 1.1, PZ_GLASS, _lit(u, 1.0))
		_lbox(u, 0.24, w * 0.86, 0.03, g + PZ_GF - 1.1, g + PZ_GF - 0.8, PZ_GLASS)
		_lbox(u, 0.24, w * 0.55, 0.03, g + PZ_GF - 0.8, g + PZ_GF - 0.55, PZ_GLASS)
		_lbox(u, 0.2, w + 0.3, 0.05, g + PZ_GF - 0.55, g + PZ_GF - 0.4, PZ_TRIM)
		for i in 3:  # the upper floors
			var y := g + PZ_GF + 0.55 + i * PZ_STOREY
			_lbox(u, 0.22, 0.55, 0.03, y, y + 2.1, PZ_PANE, _lit(u, y))
			_lbox(u, 0.26, 0.78, 0.07, y - 0.15, y - 0.03, PZ_TRIM)  # the sill
			_lbox(u, 0.28, 0.72, 0.1, y + 2.1, y + 2.45, PZ_TRIM)    # the hood
		# the first floor's balcony on every third bay (F-IMG_7534): a slab on brackets, a balustrade, its
		# amber uplight at night (M_LAMP strip under the slab)
		var by := g + PZ_GF + 0.4
		if k % 3 == 1:
			_lbox(u, 0.7, bay * 0.4, 0.5, by - 0.28, by, PZ_TRIM)
			_lbox(u, 1.1, bay * 0.4, 0.05, by, by + 0.85, PZ_TRIM.darkened(0.04))
			_lbox(u - bay * 0.4, 0.7, 0.07, 0.4, by, by + 0.85, PZ_TRIM)
			_lbox(u + bay * 0.4, 0.7, 0.07, 0.4, by, by + 0.85, PZ_TRIM)
			_lbox(u, 0.5, bay * 0.36, 0.1, by - 0.36, by - 0.28, PZ_GLOW, M_LAMP)
		# the hoods' uplights on floors 1 and 2 (the lit window heads)
		for i in 2:
			var hy := g + PZ_GF + 0.55 + i * PZ_STOREY + 2.1
			_lbox(u, 0.3, 0.6, 0.06, hy - 0.06, hy + 0.04, PZ_GLOW, M_LAMP)
		# the attic's arched window
		var ay := g + PZ_GF + 3.0 * PZ_STOREY + 0.5
		_lbox(u, 0.22, 0.4, 0.03, ay, ay + 1.5, PZ_PANE, _lit(u, ay))
		_lbox(u, 0.22, 0.25, 0.03, ay + 1.5, ay + 1.8, PZ_PANE)
	for i in 3:  # the string courses between the floors
		var cy := g + PZ_GF + 0.45 + i * PZ_STOREY - 0.7
		_lbox(mid, 0.2, mid, 0.07, cy, cy + 0.22, PZ_TRIM)
	_lbox(mid, 0.55, mid + 0.25, 0.4, g + top - 0.85, g + top, PZ_TRIM)  # the cornice
	_lbox(mid, 0.2, mid, 0.06, g + top, g + top + 0.5, PZ_TRIM.darkened(0.06))


## Graphite bollards along both kerbs every 4 m, the first and last 12 m from the junctions.
func _pz_bollards() -> void:
	var total := 0.0
	for i in PZ_LINE.size() - 1:
		total += (PZ_LINE[i] as Vector2).distance_to(PZ_LINE[i + 1])
	var d := 14.0
	while d < total - 12.0:
		var at: Array = _pz_at(d)
		var c: Vector2 = at[0]
		var dir: Vector2 = at[1]
		var side := Vector2(-dir.y, dir.x)
		for sg: float in [-1.0, 1.0]:
			var p := c + side * sg * 3.75
			var y: float = map.terrain_height(p.x, p.y)
			_prism(_square(p, 0.09), y - 0.1, y + 0.9, PZ_BOLLARD, PZ_BOLLARD.lightened(0.5), M_STONE, M_STONE)
		d += 4.2


## Café planters: long black troughs with a clipped hedge in front of the north side's ground floors
## (Próżna 12, photo 4) and white pots at the south arcade's corner (photo 2).
func _pz_planters() -> void:
	for seg: Array in [[Vector2(-1318.0, -262.0), Vector2(-1304.0, -268.0)], [Vector2(-1356.0, -243.5), Vector2(-1346.0, -247.5)]]:
		var a: Vector2 = seg[0]
		var b: Vector2 = seg[1]
		var dir := (b - a).normalized()
		var side := Vector2(-dir.y, dir.x)
		var y: float = map.terrain_height(a.x, a.y)
		_prism(PackedVector2Array([a, b, b + side * 0.6, a + side * 0.6]), y - 0.1, y + 0.7, Color("#25272a"), Color("#4d7a3f"), M_STONE, M_STONE)


# --- Plac Grzybowski's water garden (Plac Grzybowski, 2013 refurbishment) ---------------------------

const PG_GRANITE := Color("#9c9a95")
const PG_DARK := Color("#46484b")
const PG_TIMBER := Color("#6a3a2a")      ## the decks and the benches' slats (photos D04, D01)
const PG_POND := Vector2(-1411.5, -215.5)


func _build_plac_grzybowski(_site: Dictionary) -> void:
	_g = map.terrain_height(PG_POND.x, PG_POND.y)
	var g := _g
	# The cascade (F's photos 7521, 7524): a field of square granite blocks at different heights stepping
	# down to the water west of the pond, a narrow rill along its edge.
	for i in 8:
		for j in 6:
			var bx := -1432.0 + i * 1.6
			var bz := -229.0 + j * 4.2
			var bh := 0.12 + 0.55 * fposmod(sin(float(i) * 12.9898 + float(j) * 78.233) * 43758.5, 1.0) + 0.08 * (7 - i)
			_prism(PackedVector2Array([Vector2(bx, bz), Vector2(bx + 1.45, bz), Vector2(bx + 1.45, bz + 3.8), Vector2(bx, bz + 3.8)]),
					g - 0.2, g + bh, PG_GRANITE.darkened(0.12), PG_GRANITE.darkened(0.04), M_STONE, M_STONE)
	_prism(PackedVector2Array([Vector2(-1433.0, -204.2), Vector2(-1419.0, -204.2), Vector2(-1419.0, -203.8), Vector2(-1433.0, -203.8)]),
			g + 0.0, g + 0.04, Color("#4a6a73"), Color("#4a6a73"), M_STONE, M_STONE)
	# The timber decks floating over the pond's edge, and the stepping stones.
	for r: Array in [[-1415.0, -226.0, 6.5, 1.1], [-1413.0, -223.0, 6.0, 1.1], [-1412.0, -219.0, 6.5, 1.1], [-1414.0, -208.0, 5.0, 1.0]]:
		var q := Vector2(r[0], r[1])
		_prism(PackedVector2Array([q, q + Vector2(r[2], 0), q + Vector2(r[2], r[3]), q + Vector2(0, r[3])]),
				g + 0.02, g + 0.14, PG_TIMBER, PG_TIMBER.lightened(0.08), M_STONE, M_STONE)
	# The memorial stone (1904 demonstration): a rough dark block on a low plinth by the walk.
	var ks := Vector2(-1424.0, -197.0)
	_prism(_square(ks, 0.9), g - 0.1, g + 0.25, PG_GRANITE, PG_GRANITE, M_STONE, M_STONE)
	_prism(PackedVector2Array([ks + Vector2(-0.6, -0.4), ks + Vector2(0.6, -0.5), ks + Vector2(0.7, 0.4), ks + Vector2(-0.5, 0.5)]),
			g + 0.25, g + 1.3, PG_DARK, PG_DARK.lightened(0.1), M_STONE, M_STONE)
	# Benches: timber slats on two grey end blocks, along the walk east of the water.
	for p: Vector2 in [Vector2(-1405.0, -228.0), Vector2(-1405.0, -222.0), Vector2(-1405.0, -210.0), Vector2(-1405.0, -204.0),
			Vector2(-1420.0, -190.0), Vector2(-1414.0, -190.0), Vector2(-1408.0, -190.0), Vector2(-1426.0, -236.0)]:
		var by: float = map.terrain_height(p.x, p.y)
		_prism(PackedVector2Array([p + Vector2(-0.45, -0.9), p + Vector2(0.45, -0.9), p + Vector2(0.45, 0.9), p + Vector2(-0.45, 0.9)]),
				by + 0.35, by + 0.5, PG_TIMBER, PG_TIMBER.lightened(0.1), M_STONE, M_STONE)
		for sy: float in [-0.75, 0.75]:
			_prism(PackedVector2Array([p + Vector2(-0.4, sy - 0.08), p + Vector2(0.4, sy - 0.08), p + Vector2(0.4, sy + 0.08), p + Vector2(-0.4, sy + 0.08)]),
					by, by + 0.35, PG_GRANITE, PG_GRANITE, M_STONE, M_STONE)
	# The planter wall (photo 7526): a long concave arc of low black granite along the road edge, meadow bed inside.
	var prev := Vector2(-1436.0, -171.0)
	for k in range(1, 13):
		var t := float(k) / 12.0
		var q := Vector2(-1436.0 + 40.0 * t, -171.0 - 16.0 * sin(t * PI) * 0.0 + 9.0 * (1.0 - cos(t * PI)) * 0.5 * 0.0 - 6.0 * sin(t * PI))
		var wy2: float = map.terrain_height(q.x, q.y)
		var dir := (q - prev).normalized()
		var nrm := Vector2(-dir.y, dir.x)
		_prism(PackedVector2Array([prev, q, q + nrm * 0.5, prev + nrm * 0.5]), wy2 - 0.1, wy2 + 0.55, Color("#2b2d30"), Color("#3a3d41"), M_STONE, M_STONE)
		prev = q
	# Lantern bollards along the walks: short square posts that glow at night (photo 7523).
	for q: Vector2 in [Vector2(-1426.0, -240.0), Vector2(-1426.0, -232.0), Vector2(-1426.0, -214.0), Vector2(-1426.0, -196.0),
			Vector2(-1400.0, -240.0), Vector2(-1400.0, -232.0), Vector2(-1400.0, -214.0), Vector2(-1400.0, -196.0), Vector2(-1413.0, -190.0), Vector2(-1405.0, -190.0)]:
		var ly: float = map.terrain_height(q.x, q.y)
		_prism(_square(q, 0.11), ly, ly + 0.7, Color("#3a3c40"), Color("#3a3c40"), M_STONE, M_STONE)
		_prism(_square(q, 0.09), ly + 0.7, ly + 0.9, Color("#ffd9a0"), Color("#ffd9a0"), M_LAMP, M_LAMP)
	# Rough granite block seats scattered on the paving (photos 7529, P05).
	for q: Vector2 in [Vector2(-1385.0, -214.0), Vector2(-1381.0, -208.0), Vector2(-1388.0, -204.0), Vector2(-1380.0, -222.0)]:
		var sy: float = map.terrain_height(q.x, q.y)
		_prism(PackedVector2Array([q + Vector2(-0.8, -0.5), q + Vector2(0.8, -0.4), q + Vector2(0.7, 0.5), q + Vector2(-0.7, 0.45)]),
				sy - 0.05, sy + 0.45, Color("#6f6a63"), Color("#7b756d"), M_STONE, M_STONE)
	# Charlotte Menora's corner (photo D08): the café under the white block on the square's east side, a
	# red awning and its name (the parody CHARLOTTA MENORKA) over the glass, tables under the trees.
	var out := Vector2(-0.93, 0.37)
	var along := Vector2(-0.37, -0.93)
	var at := Vector2(-1346.6, -216.0)
	var cy: float = map.terrain_height(at.x, at.y)
	var strip := PackedVector2Array([at - along * 4.5, at + along * 4.5, at + along * 4.5 + out * 1.6, at - along * 4.5 + out * 1.6])
	_prism(strip, cy + 3.1, cy + 3.4, Color("#b3262c"), Color("#c0332f"), M_STONE, M_STONE)
	for e: float in [-4.4, 4.4]:  # the awning's two posts
		var pp := at + along * e + out * 1.5
		var py: float = map.terrain_height(pp.x, pp.y)
		_prism(_square(pp, 0.06), py, cy + 3.1, Color("#2d2a28"), Color("#2d2a28"), M_STONE, M_STONE)
	var word := "CHARLOTTA MENORKA"
	var k := minf(0.85 * (9.0 - 0.5) / Neon.length_of(word), 0.6 * 0.9 / (Neon.ROW_H * Neon.PIXEL))
	var rh := Neon.ROW_H * Neon.PIXEL * k
	var sp := at + out * 0.25
	signs.append([word, Vector3(sp.x, cy + 3.6 + 0.45 - 0.5 * rh, sp.y), Vector3(out.x, 0.0, out.y), k, Color(1.0, 0.93, 0.85)])
	for t in 4:
		var tp := at + out * 3.2 + along * (t * 2.6 - 3.9)
		var ty: float = map.terrain_height(tp.x, tp.y)
		_prism(_square(tp, 0.4), ty + 0.72, ty + 0.78, Color("#2d2a28"), Color("#3b3733"), M_STONE, M_STONE)
		_prism(_square(tp, 0.07), ty, ty + 0.72, Color("#2d2a28"), Color("#2d2a28"), M_STONE, M_STONE)
		for q: Vector2 in [Vector2(0.65, 0.0), Vector2(-0.65, 0.0), Vector2(0.0, 0.65), Vector2(0.0, -0.65)]:
			_prism(_square(tp + q, 0.22), ty, ty + 0.5, Color("#c9a870"), Color("#d6b982"), M_STONE, M_STONE)


# --- Gmach Główny Politechniki Warszawskiej (Plac Politechniki) ---------------------------------

## The University of Technology's main building (1899-1901, Stefan Szyller), from F's five photos
## (refs/_f/warsaw-needed-photos/top-50/T20, 2026-11-13; spec docs/landmarks/specs/politechnika.md).
## The mass is LoD2's, in cream plaster (SKINS "politechnika"; the Great Hall's glass roof keeps its
## own colour). LoD2 already has the front pavilion's plan on Plac Politechniki (east-south-east):
## a flat middle 17.5 m wide between two rounded wings, all to the 22.8 m eave. Its face is ours:
## the middle bay stands 0.6 m proud in plain stone, its three tall arched windows over three arched
## doors between paired giant columns under an entablature, a balcony; over the eave an attic with
## the name's plaque, two urn-topped pylons and the sculpture group (a standing figure with a raised
## torch between two seated ones); three steps, the round basin and two tall lamp posts in front.
## The frame: v out of the flat face (LoD2's wall normal), u along it, from its middle.
const PW_MID := Vector2(-901.85, 1501.7)
const PW_OUT := Vector2(0.902, 0.431)
const PW_HALF := 8.75          ## half the flat middle's width (LoD2's wall, -898.1,1493.8 to -905.6,1509.6)
const PW_EAVE := 22.8          ## LoD2's eave over the ground there
const PW_WALL := Color("#ece6d8")
const PW_BASE := Color("#ddd6c6")
const PW_WHITE := Color("#f4f1e9")
const PW_GLASS := Color("#2c333a")
const PW_DOOR := Color("#5b3a2a")
const PW_STATUE := Color("#d3cec4")
const PW_LAMP := Color("#5a5048")      ## the dark stone of the lamp pillars
const PW_GLOBE := Color("#fbf3dc")     ## the white globes, lit at night


func _build_politechnika(_site: Dictionary) -> void:
	_b = PW_OUT.normalized()
	_a = Vector2(_b.y, -_b.x)
	_o = PW_MID
	_g = map.terrain_height(PW_MID.x, PW_MID.y)
	var g := _g
	var e := PW_EAVE
	var hw := PW_HALF
	# The middle bay, proud of LoD2's wall: plain stone over a rusticated base.
	var face := 0.6
	_lbox(0.0, face * 0.5, hw, face * 0.5, g - 0.5, g + e - 1.4, PW_WALL, M_STONE)
	_lbox(0.0, face * 0.5 + 0.02, hw + 0.02, face * 0.5 + 0.02, g - 0.5, g + 7.2, PW_BASE, M_STONE)
	_lbox(0.0, face * 0.5 + 0.1, hw + 0.1, face * 0.5 + 0.1, g + 7.0, g + 7.5, PW_WHITE, M_STONE, PW_WHITE)
	for u: float in [-4.4, 0.0, 4.4]:
		_arch_win(_w(u, face), -_a, _b, 1.35, g + 9.2, g + 16.2, PW_GLASS)
		_arch_win(_w(u, face + 0.04), -_a, _b, 1.15, g + 0.6, g + 4.4, PW_DOOR)
	for u: float in [-7.3, -6.5, -2.6, -1.8, 1.8, 2.6, 6.5, 7.3]:
		_column(u, face + 0.45, 0.36, g + 7.5, g + e - 2.2, PW_WHITE)
	# The entablature and the cornice over the columns, the balcony under the windows.
	_lbox(0.0, face * 0.5 + 0.45, hw + 0.4, face * 0.5 + 0.45, g + e - 2.2, g + e - 1.4, PW_WHITE, M_STONE, PW_WHITE)
	_lbox(0.0, face * 0.5 + 0.7, hw + 0.7, face * 0.5 + 0.7, g + e - 1.4, g + e - 0.4, PW_WHITE, M_STONE, PW_WHITE)
	_soffit(_rect(0.0, face * 0.5 + 0.7, hw + 0.7, face * 0.5 + 0.7), g + e - 1.4, PW_WHITE.darkened(0.15))
	_lbox(0.0, face + 0.45, 6.0, 0.45, g + 8.3, g + 8.8, PW_WHITE, M_STONE, PW_WHITE)
	# The attic over the middle, on the cornice: the name's plaque, its own cornice, two pylons
	# with urns, the sculpture group on a pedestal.
	_lbox(0.0, face - 1.0, hw - 0.4, 1.5, g + e - 0.4, g + e + 4.4, PW_WALL, M_STONE, PW_WHITE)
	_lbox(0.0, face + 0.52, 4.2, 0.03, g + e + 1.0, g + e + 2.8, PW_BASE.darkened(0.05), M_STONE)
	_lbox(0.0, face - 1.0, hw - 0.1, 1.8, g + e + 4.4, g + e + 5.0, PW_WHITE, M_STONE, PW_WHITE)
	for sd: float in [-1.0, 1.0]:
		var pu := sd * (hw - 1.2)
		_lbox(pu, face - 0.6, 1.1, 1.1, g + e + 5.0, g + e + 6.6, PW_WALL, M_STONE, PW_WHITE)
		_prism(_circle(_w(pu, face - 0.6), 0.55, 8), g + e + 6.6, g + e + 8.0, PW_WHITE, PW_WHITE, M_STONE, M_STONE)
	_lbox(0.0, face - 0.9, 3.2, 1.3, g + e + 5.0, g + e + 6.2, PW_WHITE, M_STONE, PW_WHITE)
	var fig := _w(0.0, face - 0.9)
	_prism(_circle(fig, 0.7, 6), g + e + 6.2, g + e + 10.6, PW_STATUE, PW_STATUE, M_STONE, M_STONE)
	_prism(_circle(fig, 0.42, 6), g + e + 10.6, g + e + 11.4, PW_STATUE, PW_STATUE, M_STONE, M_STONE)
	var sh := _w(0.35, face - 0.9)
	var hand := _w(0.8, face - 0.6)
	_beam(Vector3(sh.x, g + e + 10.2, sh.y), Vector3(hand.x, g + e + 13.2, hand.y), 0.28, PW_STATUE)
	for sd: float in [-1.0, 1.0]:
		_prism(_circle(_w(sd * 2.0, face - 0.7), 0.75, 6), g + e + 6.2, g + e + 8.4, PW_STATUE, PW_STATUE, M_STONE, M_STONE)
	# Three steps up to the doors, held by a low curved stone kerb with a ball at each end, and
	# the two dark stone pillars on the stair cheeks with their clusters of white globes.
	for k in 3:
		var d := 0.45 * (3 - k)
		_lbox(0.0, face + d * 0.5, hw - 0.4 - k * 0.4, d * 0.5, g - 0.4, g + 0.2 + k * 0.2,
				PW_BASE.darkened(0.1), M_STONE, PW_BASE.darkened(0.05))
	var kerb := PW_BASE.darkened(0.12)
	var n := 8
	for i in n:
		var t0 := PI * float(i) / float(n)
		var t1 := PI * float(i + 1) / float(n)
		var q := PackedVector2Array([
			_w(-cos(t0) * 6.6, face + sin(t0) * 4.6), _w(-cos(t1) * 6.6, face + sin(t1) * 4.6),
			_w(-cos(t1) * 6.2, face + sin(t1) * 4.25), _w(-cos(t0) * 6.2, face + sin(t0) * 4.25)])
		_prism(q, g - 0.3, g + 0.75, kerb, kerb.lightened(0.05), M_STONE, M_STONE)
	for sd: float in [-1.0, 1.0]:
		var bp := _w(sd * 6.4, face + 0.3)
		_lbox(sd * 6.4, face + 0.3, 0.3, 0.3, g - 0.3, g + 1.0, kerb, M_STONE, kerb)
		_prism(_circle(bp, 0.28, 6), g + 1.0, g + 1.5, kerb, kerb, M_STONE, M_STONE)
	for sd: float in [-1.0, 1.0]:
		var pu := sd * 2.2
		_lbox(pu, face + 1.0, 0.35, 0.35, g - 0.3, g + 4.6, PW_LAMP, M_STONE, PW_LAMP)
		_prism(_circle(_w(pu, face + 1.0), 0.75, 6), g + 4.6, g + 5.3, PW_GLOBE, PW_GLOBE, M_LAMP, M_LAMP)
		_prism(_circle(_w(pu, face + 1.0), 0.3, 6), g + 5.3, g + 6.0, PW_GLOBE, PW_GLOBE, M_LAMP, M_LAMP)
	_collide(_rect(0.0, face * 0.5, hw, face * 0.5))


# --- THE TAPCZAN, the craft-beer pub on Sienkiewicza 4 (F's photos, 2026-11-24) -------------------
# Spec docs/landmarks/specs/tapczan.md. A parody of the real pub's name (a "tapczan" is a sofa bed:
# the pub you end up sleeping on); the real name is in data/brand_denylist.json. The house is
# LoD2's and stays; this site dresses its street level and puts the summer terrace on the pavement.

## The front of Sienkiewicza 4 on the street (OpenStreetMap's outline, west corner to east), and
## where the pub's street level runs along it (u from the west corner, m).
const TPZ_FRONT_A := Vector2(-789.1, -46.2)
const TPZ_FRONT_B := Vector2(-763.1, -56.4)
const TPZ_U0 := 0.4
const TPZ_U1 := 12.8
## The terrace (pallet deck) on the pavement: u along the front, v out of it; the kerb of the
## carriageway stands at v ~6.5 (Sienkiewicza's centreline at v 10, 7 m wide).
const TPZ_DECK := Rect2(0.3, 2.0, 12.4, 4.1)
const TPZ_DECK_H := 0.16
const TPZ_GF := 4.3          # the street level's height (the ledge over the glazing)
const TPZ_CREAM := Color("#ece7db")    # the house's cream (SK4_CREAM)
const TPZ_LEDGE := Color("#f5f2ea")
const TPZ_STONE := Color("#8e8b84")
const TPZ_STONE_D := Color("#6f6c66")
const TPZ_FRAME := Color("#5c6166")
const TPZ_GLASS := Color("#2c3338")
const TPZ_VENT := Color("#c9ccce")
const TPZ_BLACK := Color("#18181a")
const TPZ_GOLD := Color("#c9a45a")
const TPZ_NEON := Color(1.0, 0.8, 0.42)
const TPZ_PINE := Color("#e2c591")
const TPZ_PINE_D := Color("#b99a66")
const TPZ_TABLE := Color("#8a6a48")
const TPZ_CHAIR := Color("#202124")
const TPZ_UMB := Color("#2a2b30")
const TPZ_LEAF := Color("#5f8f3a")
const TPZ_LEAF_D := Color("#467a2c")
const TPZ_HERB := Color("#6fae45")
## The two square umbrellas: centre u, v, half size, the canopy's rim and apex over the deck.
const TPZ_UMBRELLAS := [[3.4, 3.9, 1.9], [9.5, 3.9, 1.9]]
const TPZ_UMB_RIM := 2.35
const TPZ_UMB_APEX := 3.0
## The tables: two rows along the front, [u, v]; four chairs round each, folding, black.
const TPZ_TABLES := [[1.6, 3.0], [4.3, 3.0], [7.1, 3.0], [10.2, 3.0],
		[2.6, 4.7], [5.6, 4.7], [8.4, 4.7]]
## The parody on the umbrellas' valances (the real ones carry a cola maker's script).
const TPZ_UMB_WORD := "KOLKA-KOLA"


func _find_tapczan() -> void:
	var a := (TPZ_FRONT_B - TPZ_FRONT_A).normalized()
	var b := Vector2(-a.y, a.x)
	var at := func(u: float, v: float) -> Vector2: return TPZ_FRONT_A + a * u + b * v
	var zone := PackedVector2Array([at.call(-0.2, -0.7), at.call(13.2, -0.7), at.call(13.2, 6.4), at.call(-0.2, 6.4)])
	_add_site("tapczan", [zone])


## The frame on the front: u east along it from the west corner, v out to the street.
func _tpz_frame() -> void:
	_o = TPZ_FRONT_A
	_a = (TPZ_FRONT_B - TPZ_FRONT_A).normalized()
	_b = Vector2(-_a.y, _a.x)


## A thin bar between two points (a leg, a brace), drawn as a slim box: square section `r`.
func _tpz_bar(p0: Vector3, p1: Vector3, r: float, col: Color) -> void:
	var d := p1 - p0
	if d.length() < 0.01:
		return
	var side := d.cross(Vector3.UP)
	if side.length() < 0.001:
		side = Vector3(_a.x, 0.0, _a.y)
	side = side.normalized() * r
	var up := side.cross(d).normalized() * r
	var c := [p0 - side - up, p0 + side - up, p0 + side + up, p0 - side + up]
	var e := [p1 - side - up, p1 + side - up, p1 + side + up, p1 - side + up]
	_mode = M_STONE
	for k in 4:
		var q0: Vector3 = c[k]
		var q1: Vector3 = c[(k + 1) % 4]
		var mid := (q0 + q1) * 0.5 - p0
		var n := (mid - d * (mid.dot(d) / d.length_squared())).normalized()
		_quad(q0, q1, e[(k + 1) % 4], e[k], n, col)


## A rough carved stone panel on the wall (the Art Deco reliefs between the bays): a flat slab
## and a field of chiselled bumps in two greys, set from a seed so it stays put.
func _tpz_relief(u0: float, u1: float, y0: float, y1: float, seed: float) -> void:
	_ubox(u0, u1, 0.02, 0.1, y0, y1, TPZ_STONE, M_STONE, TPZ_STONE)
	var cols := maxi(2, roundi((u1 - u0) / 0.32))
	var rows := maxi(2, roundi((y1 - y0) / 0.3))
	var du := (u1 - u0 - 0.12) / cols
	var dy := (y1 - y0 - 0.12) / rows
	for i in cols:
		for j in rows:
			var h := fposmod(sin(seed * 7.1 + i * 12.9898 + j * 78.233) * 43758.5453, 1.0)
			if h < 0.3:
				continue
			var cu := u0 + 0.06 + (i + 0.5) * du + (h - 0.5) * 0.08
			var cy := y0 + 0.06 + (j + 0.5) * dy
			var col := TPZ_STONE_D if h > 0.7 else TPZ_STONE.lightened(0.08)
			_ubox(cu - du * 0.36, cu + du * 0.36, 0.1, 0.13 + 0.05 * h, cy - dy * 0.34, cy + dy * 0.34, col, M_STONE, col)


## One glazed bay of the street level: a grey frame, the glass (warm inside at night), a transom of
## louvred vents over it; `open` leaves the doors folded back on the dark bar inside.
func _tpz_bay(u0: float, u1: float, g: float, open: bool) -> void:
	var top := g + TPZ_GF - 0.35
	var tr := top - 0.75
	_ubox(u0, u1, -0.25, 0.02, g, top, TPZ_FRAME, M_STONE, TPZ_FRAME)   # the reveal and frame
	if open:
		_ubox(u0 + 0.1, u1 - 0.1, 0.02, 0.04, g + 0.02, tr - 0.08, Color("#1d1a18"), M_PAVILION)
		for s: float in [u0 + 0.22, u1 - 0.22]:   # the folded doors' edges
			_ubox(s - 0.08, s + 0.08, 0.02, 0.5, g + 0.02, tr - 0.08, TPZ_FRAME.darkened(0.2))
	else:
		_ubox(u0 + 0.1, u1 - 0.1, 0.02, 0.04, g + 0.08, tr - 0.08, TPZ_GLASS, M_PAVILION)
		var m := (u0 + u1) * 0.5
		_ubox(m - 0.04, m + 0.04, 0.04, 0.08, g + 0.08, tr - 0.08, TPZ_FRAME)
	_ubox(u0 + 0.05, u1 - 0.05, 0.02, 0.09, tr - 0.08, tr, TPZ_FRAME)   # the transom bar
	var vents := 2
	var vw := (u1 - u0 - 0.3) / vents
	for k in vents:
		var vu := u0 + 0.15 + vw * k
		_ubox(vu + 0.06, vu + vw - 0.06, 0.02, 0.05, tr + 0.08, top - 0.1, TPZ_VENT)
		for s in 4:
			var sy := tr + 0.14 + s * 0.12
			_ubox(vu + 0.1, vu + vw - 0.1, 0.05, 0.08, sy, sy + 0.04, TPZ_VENT.darkened(0.25))


## A black folding chair at (u, v), facing `face` (a local unit vector towards its table).
func _tpz_chair(u: float, v: float, face: Vector2, f: float) -> void:
	var fw := _a * face.x + _b * face.y
	var sd := Vector2(-fw.y, fw.x)
	var c := _w(u, v)
	var pt := func(s: float, t: float, y: float) -> Vector3:
		var p := c + sd * s + fw * t
		return Vector3(p.x, y, p.y)
	var seat_y := f + 0.45
	_mode = M_STONE
	var seat := PackedVector2Array([c + sd * -0.2 + fw * -0.19, c + sd * 0.2 + fw * -0.19, c + sd * 0.2 + fw * 0.2, c + sd * -0.2 + fw * 0.2])
	_prism(seat, seat_y - 0.03, seat_y, TPZ_CHAIR, TPZ_CHAIR.lightened(0.08), M_STONE, M_STONE)
	for s: float in [-0.18, 0.18]:
		_tpz_bar(pt.call(s, 0.2, f), pt.call(s, -0.24, seat_y + 0.42), 0.018, TPZ_CHAIR)   # back legs into the back
		_tpz_bar(pt.call(s, -0.18, f), pt.call(s, 0.16, seat_y), 0.016, TPZ_CHAIR)        # front legs, crossed
	var back := PackedVector2Array([c + sd * -0.19 + fw * -0.25, c + sd * 0.19 + fw * -0.25, c + sd * 0.19 + fw * -0.22, c + sd * -0.19 + fw * -0.22])
	_prism(back, seat_y + 0.2, seat_y + 0.4, TPZ_CHAIR, TPZ_CHAIR, M_STONE, M_STONE)


## A slatted folding table at (u, v) with its crossed legs and a pot of herbs.
func _tpz_table(u: float, v: float, f: float) -> void:
	var ty := f + 0.74
	for k in 4:
		var su := u - 0.33 + k * 0.22
		_ubox(su - 0.09, su + 0.09, v - 0.3, v + 0.3, ty - 0.035, ty, TPZ_TABLE, M_STONE, TPZ_TABLE.lightened(0.06))
	var leg := func(s: float, t: float, y: float) -> Vector3:
		var p := _w(u + s, v + t)
		return Vector3(p.x, y, p.y)
	for s: float in [-0.3, 0.3]:   # an X of legs on each end
		_tpz_bar(leg.call(s, -0.27, f), leg.call(s, 0.27, ty - 0.04), 0.022, TPZ_TABLE.darkened(0.15))
		_tpz_bar(leg.call(s, 0.27, f), leg.call(s, -0.27, ty - 0.04), 0.022, TPZ_TABLE.darkened(0.15))
	_ubox(u - 0.06, u + 0.06, v - 0.06, v + 0.06, ty, ty + 0.1, Color("#9a9b9d"))
	_ubox(u - 0.09, u + 0.09, v - 0.09, v + 0.09, ty + 0.1, ty + 0.2, TPZ_HERB, M_STONE, TPZ_HERB.lightened(0.1))
	for d: Vector2 in [Vector2(0, -0.62), Vector2(0, 0.62), Vector2(-0.58, 0), Vector2(0.58, 0)]:
		_tpz_chair(u + d.x, v + d.y, -d.normalized(), f)


## A square black market umbrella: the pole, the shallow four-sided canopy, its valance with the
## parody on the street side, and a cap.
func _tpz_umbrella(cu: float, cv: float, h: float, f: float) -> void:
	_ubox(cu - 0.04, cu + 0.04, cv - 0.04, cv + 0.04, f, f + TPZ_UMB_APEX + 0.15, Color("#3a3b3e"))
	_ubox(cu - 0.3, cu + 0.3, cv - 0.3, cv + 0.3, f, f + 0.06, Color("#3a3b3e"))   # the base plate
	var rim := f + TPZ_UMB_RIM
	_mode = M_STONE
	_pyramid(_urect(cu - h, cu + h, cv - h, cv + h), rim, f + TPZ_UMB_APEX, TPZ_UMB)
	_cap(_urect(cu - h + 0.02, cu + h - 0.02, cv - h + 0.02, cv + h - 0.02), rim - 0.01, TPZ_UMB.darkened(0.2))
	var drop := 0.26
	_ubox(cu - h, cu + h, cv + h - 0.02, cv + h, rim - drop, rim, TPZ_UMB)
	_ubox(cu - h, cu + h, cv - h, cv - h + 0.02, rim - drop, rim, TPZ_UMB)
	_ubox(cu - h, cu - h + 0.02, cv - h, cv + h, rim - drop, rim, TPZ_UMB)
	_ubox(cu + h - 0.02, cu + h, cv - h, cv + h, rim - drop, rim, TPZ_UMB)
	var pitch := 0.15
	var px := 0.045
	var w := TPZ_UMB_WORD.length() * pitch - (pitch - 3.0 * px)
	_sm_text(TPZ_UMB_WORD, cu - w * 0.5, cv + h + 0.012, rim - 0.04, px, 0.036, pitch, Color("#f4f4f2"))
	_ubox(cu - 0.07, cu + 0.07, cv - 0.07, cv + 0.07, f + TPZ_UMB_APEX + 0.1, f + TPZ_UMB_APEX + 0.22, TPZ_UMB)


## A crate of pine slats (the planters and the bench under its cushion).
func _tpz_crate(u0: float, u1: float, v0: float, v1: float, y0: float, y1: float) -> void:
	_ubox(u0, u1, v0, v1, y0, y1, TPZ_PINE, M_STONE, TPZ_PINE)
	var n := maxi(2, roundi((y1 - y0) / 0.15))
	for k in range(1, n):
		var y := y0 + (y1 - y0) * k / n
		_ubox(u0 - 0.01, u1 + 0.01, v0 - 0.01, v1 + 0.01, y - 0.012, y + 0.012, TPZ_PINE_D)


## A planter crate with its black liner and a small tree: a trunk and a few leafy clumps.
func _tpz_planter(cu: float, cv: float, f: float, tall: float) -> void:
	_tpz_crate(cu - 0.32, cu + 0.32, cv - 0.32, cv + 0.32, f, f + 0.75)
	_ubox(cu - 0.3, cu + 0.3, cv - 0.3, cv + 0.3, f + 0.75, f + 0.85, TPZ_BLACK, M_STONE, TPZ_BLACK.lightened(0.05))
	_ubox(cu - 0.035, cu + 0.035, cv - 0.035, cv + 0.035, f + 0.85, f + tall - 0.5, Color("#6b5a48"))
	var clumps := [[0.0, 0.0, 0.0, 0.42], [-0.28, 0.1, -0.35, 0.3], [0.26, -0.12, -0.25, 0.32], [0.05, 0.25, 0.3, 0.28]]
	for c: Array in clumps:
		var y: float = f + tall - 0.5 + float(c[2])
		var r: float = c[3]
		var col := TPZ_LEAF if float(c[0]) >= 0.0 else TPZ_LEAF_D
		_ubox(cu + c[0] - r, cu + c[0] + r, cv + c[1] - r, cv + c[1] + r, y - r * 0.6, y + r * 0.8, col, M_STONE, col.lightened(0.08))


func _build_tapczan(_site: Dictionary) -> void:
	_tpz_frame()
	var deck := _urect(TPZ_DECK.position.x, TPZ_DECK.end.x, TPZ_DECK.position.y, TPZ_DECK.end.y)
	var g := _ground_under(_urect(TPZ_U0, TPZ_U1, -0.3, TPZ_DECK.end.y))
	_g = g
	# The street level: cream render, a grey plinth, the ledge, the two glazed bays and the piers
	# with their carved stone panels (a stack of three on the west pier).
	_ubox(TPZ_U0, TPZ_U1, -0.3, 0.0, g - 0.3, g + TPZ_GF, TPZ_CREAM, M_STONE, TPZ_CREAM)
	_ubox(TPZ_U0 - 0.05, TPZ_U1 + 0.05, 0.0, 0.05, g - 0.3, g + 0.25, TPZ_STONE.lightened(0.1))
	_ubox(TPZ_U0 - 0.1, TPZ_U1 + 0.1, -0.3, 0.22, g + TPZ_GF - 0.05, g + TPZ_GF + 0.2, TPZ_LEDGE, M_STONE, TPZ_LEDGE)
	_ubox(TPZ_U0 - 0.1, TPZ_U1 + 0.1, -0.3, 0.12, g + TPZ_GF - 0.32, g + TPZ_GF - 0.05, TPZ_CREAM.darkened(0.04))
	for k in 3:
		_tpz_relief(0.55, 1.6, g + 1.0 + k * 1.05, g + 1.95 + k * 1.05, 3.0 + k)
	_tpz_bay(1.75, 5.25, g, false)
	_tpz_relief(5.45, 7.35, g + 0.35, g + 1.35, 9.0)
	_tpz_bay(7.55, 11.05, g, true)
	_tpz_relief(11.25, 12.6, g + 1.6, g + 2.55, 11.0)
	_tpz_relief(11.25, 12.6, g + 0.35, g + 1.2, 12.0)
	# The sign: a black square on the middle pier, a gold bottle-cap ring and the name in gold neon.
	var sy := g + 2.55
	_ubox(5.65, 7.15, 0.05, 0.2, sy, sy + 1.45, TPZ_BLACK, M_STONE, TPZ_BLACK)
	var ring := _w(6.4, 0.23)
	var nrm := Vector3(_b.x, 0.0, _b.y)
	_disc(Vector3(ring.x, sy + 0.72, ring.y), nrm, 0.62, 20, TPZ_GOLD)
	var inner := _w(6.4, 0.255)
	_disc(Vector3(inner.x, sy + 0.72, inner.y), nrm, 0.55, 20, TPZ_BLACK)
	for k in 20:   # the cap's crimp: little gold teeth round the ring
		var t := TAU * (k + 0.5) / 20.0
		_lbox(6.4 + cos(t) * 0.655, 0.22, 0.03, 0.02, sy + 0.72 + sin(t) * 0.655 - 0.03, sy + 0.72 + sin(t) * 0.655 + 0.03, TPZ_GOLD)
	_usign("THE", 6.4, 0.29, sy + 0.98, _b, 0.4, 0.13, TPZ_NEON)
	_usign("TAPCZAN", 6.4, 0.29, sy + 0.62, _b, 1.0, 0.26, TPZ_NEON)
	_usign("CRAFT BEER", 6.4, 0.29, sy + 0.42, _b, 0.6, 0.08, TPZ_NEON)
	# The terrace: a deck of pallets (the dark gaps at the foot, boards on top).
	var f := g + TPZ_DECK_H
	_prism(deck, g - 0.15, f - 0.04, TPZ_PINE_D.darkened(0.25), TPZ_PINE_D, M_STONE, M_STONE)
	var boards := int(TPZ_DECK.size.y / 0.2)
	for k in boards:
		var v := TPZ_DECK.position.y + (k + 0.5) * TPZ_DECK.size.y / boards
		var tone := TPZ_PINE.darkened(0.06 * fposmod(k * 0.37, 1.0))
		_ubox(TPZ_DECK.position.x + 0.02, TPZ_DECK.end.x - 0.02, v - 0.085, v + 0.085, f - 0.04, f, tone, M_STONE, tone)
	var blocks := int(TPZ_DECK.size.x / 1.2)
	for k in blocks + 1:   # the pallets' blocks along the kerb side
		var bu := TPZ_DECK.position.x + 0.1 + k * (TPZ_DECK.size.x - 0.2) / blocks
		_ubox(bu - 0.08, bu + 0.08, TPZ_DECK.end.y - 0.02, TPZ_DECK.end.y + 0.01, g - 0.1, f - 0.04, TPZ_PINE_D)
	for t: Array in TPZ_TABLES:
		_tpz_table(t[0], t[1], f)
	for umb: Array in TPZ_UMBRELLAS:
		_tpz_umbrella(umb[0], umb[1], umb[2], f)
	# Along the kerb: the long crate bench with its black cushion, the planters with their trees at
	# both ends and one by the door; an A-board by the open bay.
	_tpz_crate(10.6, 12.5, 5.3, 5.85, f, f + 0.42)
	_ubox(10.62, 12.48, 5.32, 5.83, f + 0.42, f + 0.52, TPZ_BLACK, M_STONE, TPZ_BLACK.lightened(0.08))
	_tpz_planter(12.25, 4.6, f, 2.4)
	_tpz_planter(0.75, 5.55, f, 2.2)
	_tpz_planter(12.25, 2.6, f, 2.6)
	_tpz_bar(Vector3(_w(7.3, 1.2).x, g, _w(7.3, 1.2).y), Vector3(_w(7.3, 1.45).x, g + 0.9, _w(7.3, 1.45).y), 0.02, TPZ_BLACK)
	_ubox(7.0, 7.6, 1.35, 1.6, g + 0.15, g + 0.95, TPZ_BLACK, M_STONE, TPZ_BLACK)
	_collide(deck)


# --- Sienkiewicza 4, Harczyk's tenement and the block opposite (F, 2026-11-24) ----------------------
# Three full models on ul. Sienkiewicza, replacing their LoD2 and mapped outlines: the Art Nouveau
# tenement no. 4 (THE TAPCZAN's house: its street level west of u 12.9 stays the pub's), Kamienica
# Maksymiliana Harczyka on the corner of Jasna, and the 1950s block with the arcade across the street.
# Specs docs/landmarks/specs/sienkiewicza4.md, harczyk.md, sienkiewicza3.md.

## The OpenStreetMap rings holding any of `probes` (a house's parts: the block, its rear range and
## the low base), each once, so a site's zone takes the lot off the map.
func _sk_rings(probes: Array) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for bld in data.get("buildings", []):
		var q := _pts(bld["p"])
		if q.size() < 3:
			continue
		for at: Vector2 in probes:
			if Geometry2D.is_point_in_polygon(at, q):
				out.append(q)
				break
	return out


## Plain panes (a trim pane and the glass over it) on every wall of `ring` that `skip` (given the
## edge's two ends) does not name: the sides and the yards of a modelled house, `rows` the sills.
func _sk_sides(ring: PackedVector2Array, f0: Vector2, f1: Vector2, rows: Array, trim: Color, skip: Callable) -> void:
	var n := ring.size()
	var cw := Geometry2D.is_polygon_clockwise(ring)
	for k in n:
		var p := ring[k]
		var q := ring[(k + 1) % n]
		kit_front(f0, f1)   # `skip` reads the site's own frame
		if p.distance_to(q) < 3.0 or skip.call(p, q):
			continue
		var le := kit_front(p, q) if cw else kit_front(q, p)
		var m := maxi(1, floori(le / 4.6))
		var cs: Array = []
		for i in m:
			cs.append((float(i) + 0.5) * le / float(m))
		kit_panes(cs, rows, 1.3, 1.9, trim, 0.03)
		kit_panes(cs, rows, 1.05, 1.7, PAL_GLASS_DARK, 0.06)


## True when both ends of the edge p-q lie within `tol` of the segment a-b (a party wall).
func _sk_on(p: Vector2, q: Vector2, a: Vector2, b: Vector2, tol: float) -> bool:
	return Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < tol \
			and Geometry2D.get_closest_point_to_segment(q, a, b).distance_to(q) < tol


# --- Sienkiewicza 4 -----------------------------------------------------------------------------

const SK4_AT: Array[Vector2] = [Vector2(-776.0, -58.0), Vector2(-790.0, -80.0)]
const SK4_TOP := 20.8
const SK4_REAR_TOP := 24.1
const SK4_CREAM := Color("#ece7db")    # F 2026-11-24: cream as in the photos (it read tan at #e6dcc6)
const SK4_TRIM := Color("#f5f2ea")
const SK4_FRIEZE := Color("#566259")      # the dark green-grey stone bands (leafy relief)
const SK4_LEAF := Color("#6b7a62")
const SK4_STEEL := Color("#4b5156")
const SK4_SILLS: Array[float] = [5.6, 8.6, 11.6, 14.6, 17.6]
const SK4_HEIGHTS: Array[float] = [1.9, 1.7, 1.7, 1.7, 1.7]
## The middle bays' centres (u from the west corner); the two bows stand at each end.
const SK4_BAYS: Array[float] = [6.7, 10.3, 13.9, 17.5, 21.1]
const SK4_BOWS: Array[float] = [2.6, 25.3]
## The pub's street level (TPZ_U1 + the ledge) ends here; east of it the shops and the gate.
const SK4_GATE := 14.75
const SK4_SHOPS: Array[Vector3] = [Vector3(18.5, 1.3, 0.0), Vector3(22.1, 1.5, 0.0), Vector3(25.5, 1.2, 0.0)]


func _find_sienkiewicza4() -> void:
	var rings := _sk_rings(SK4_AT)
	var main := _tallest_at(SK4_AT[0])
	var rear := _tallest_at(SK4_AT[1])
	if rings.size() < 2 or main.size() < 3 or rear.size() < 3:
		return
	_add_site("sienkiewicza4", rings)
	if not sites.is_empty() and sites[-1]["key"] == "sienkiewicza4":
		sites[-1]["main"] = main
		sites[-1]["rear"] = rear


## One of the two rounded corners: a four-sided bow standing out of the front, in three facets,
## each with its windows; curved iron balconies at the 2nd and 3rd floors.
func _sk4_bow(uc: float, g: float) -> void:
	var local: Array[Vector2] = [Vector2(uc - 2.3, 0.0), Vector2(uc - 0.85, 0.88), Vector2(uc + 0.85, 0.88),
			Vector2(uc + 2.3, 0.0)]
	var w: Array[Vector2] = []
	for p: Vector2 in local:
		w.append(_w(p.x, p.y))
	var ring := PackedVector2Array([_w(uc - 2.3, -0.2), w[0], w[1], w[2], w[3], _w(uc + 2.3, -0.2)])
	_prism(ring, g + 4.5, g + SK4_TOP, SK4_CREAM, PAL_ROOF_GRAVEL, M_STONE, M_STONE)
	_soffit(ring, g + 4.5, SK4_CREAM.darkened(0.25))
	_band(ring, 0.08, g + 10.45, g + 11.25, SK4_FRIEZE)
	_band(ring, 0.08, g + 16.45, g + 17.25, SK4_FRIEZE)
	kit_cornice_ring(ring, g + 20.2, SK4_TRIM, 0.55, 0.3)
	for k in 3:
		var le := kit_front(w[k], w[k + 1])
		for i in SK4_SILLS.size():
			var style := Win.SILL_HEAD if i == 0 else Win.SILL
			kit_window(le * 0.5, g + SK4_SILLS[i], SK4_HEIGHTS[i], style, SK4_TRIM, PAL_GLASS_DARK, 0.5)
		for i in [1, 2]:
			kit_balcony(le * 0.5, g + SK4_SILLS[i], 0.62, Balcony.IRON, PAL_PATINA_COPPER, SK4_CREAM, 0.5)
	kit_front(TPZ_FRONT_A, TPZ_FRONT_B)


## The steel truss canopy over the gate: a girder on two raking braces, a zigzag of diagonals.
func _sk4_canopy(u0: float, u1: float, g: float) -> void:
	var at := func(u: float, v: float, y: float) -> Vector3:
		var p := _w(u, v)
		return Vector3(p.x, y, p.y)
	_kbox(u0, u1, 0.0, 1.7, g + 3.95, g + 4.1, SK4_STEEL)
	_kbox(u0, u1, 1.62, 1.7, g + 4.1, g + 4.45, SK4_STEEL)
	for s: float in [u0 + 0.2, u1 - 0.2]:
		_beam(at.call(s, 0.05, g + 4.75), at.call(s, 1.65, g + 4.0), 0.1, SK4_STEEL)
	var n := 8
	for k in n:
		var ua := u0 + (u1 - u0) * float(k) / n
		var ub := u0 + (u1 - u0) * float(k + 1) / n
		var up := k % 2 == 0
		_beam(at.call(ua, 1.78, g + (4.1 if up else 4.45)), at.call(ub, 1.78, g + (4.45 if up else 4.1)), 0.06, SK4_STEEL)


## A dark green-grey frieze band with a row of leaf reliefs (the Art Nouveau stone bands).
func _sk4_frieze(u0: float, u1: float, y0: float, y1: float) -> void:
	_kbox(u0, u1, -0.02, 0.08, y0, y1, SK4_FRIEZE)
	var n := maxi(2, roundi((u1 - u0) / 0.8))
	for i in n:
		var cu := u0 + (float(i) + 0.5) * (u1 - u0) / float(n)
		var tall := 0.1 if i % 2 == 0 else 0.0
		_kbox(cu - 0.2, cu + 0.2, 0.08, 0.15, y0 + 0.1, y1 - 0.1 - tall, SK4_LEAF)


func _build_sienkiewicza4(site: Dictionary) -> void:
	var main: PackedVector2Array = site["main"]
	var rear: PackedVector2Array = site["rear"]
	var le := kit_front(TPZ_FRONT_A, TPZ_FRONT_B)
	var g := _ground_under(_urect(TPZ_U0, TPZ_U1, -0.3, TPZ_DECK.end.y))   # the pub's own ground
	_g = g
	_mode = M_STONE
	# The mass: the front recessed 0.35 m behind the skin (the pub's street level stands in the gap),
	# and the rear range to 24.1 m.
	var body := _largest(Geometry2D.intersect_polygons(main, _urect(-60.0, le + 60.0, -80.0, -0.35)))
	_prism(body, g - 1.0, g + SK4_TOP, SK4_CREAM, PAL_ROOF_GRAVEL, M_STONE, M_STONE)
	_prism(rear, g - 1.0, g + SK4_REAR_TOP, SK4_CREAM.darkened(0.04), PAL_ROOF_GRAVEL.darkened(0.05), M_STONE, M_STONE)
	_collide(main)
	_collide(rear)
	pocket_rings.append(main)
	pocket_rings.append(rear)
	# The skin: the street level east of the pub, and every floor over it.
	kit_wall(TPZ_U1 + 0.1, le, g - 0.3, g + 4.5, SK4_CREAM)
	kit_wall(0.0, le, g + 4.5, g + 20.2, SK4_CREAM)
	kit_ledge(TPZ_U1 + 0.1, le, g, 0.55, PAL_GREY_GRANITE, 0.08)
	kit_cornice(4.9, 23.0, g + 4.75, PAL_DARK_GRANITE, 0.45, 0.6)   # the bows carry their own
	kit_cornice(4.9, 23.0, g + 20.2, SK4_TRIM, 0.6, 1.0)
	# The frieze bands under the 3rd and the top floor, between the bows.
	for y: float in [10.45, 16.45]:
		_sk4_frieze(4.9, 23.0, g + y, g + y + 0.8)
	# The windows: a tall arched one on the first floor of each middle bay, then pairs.
	for u in SK4_BAYS:
		kit_window(u, g + SK4_SILLS[0], SK4_HEIGHTS[0], Win.ARCHED, SK4_TRIM, PAL_GLASS_DARK, 0.9)
		for i in range(1, SK4_SILLS.size()):
			for s: float in [-0.95, 0.95]:
				kit_window(u + s, g + SK4_SILLS[i], SK4_HEIGHTS[i], Win.SILL, SK4_TRIM, PAL_GLASS_DARK, 0.5)
	for y: float in [8.1, 14.1]:
		kit_ledge(4.9, 23.0, g + y, 0.22, SK4_TRIM, 0.12)
	# The gate with the steel canopy, and the shops east of it.
	kit_shop_bay(SK4_GATE, g + 0.05, g + 3.4, 1.15, SK4_TRIM, PAL_GLASS_DARK)
	for s: float in [-1.75, 1.75]:
		kit_pilaster(SK4_GATE + s, g + 0.2, g + 3.9, PAL_GREY_STONE, 0.5, 0.14)
	_sk4_canopy(SK4_GATE - 1.9, SK4_GATE + 1.9, g)
	for sp in SK4_SHOPS:
		kit_shop_bay(sp.x, g + 0.55, g + 3.8, sp.y, SK4_TRIM, PAL_GLASS_DARK)
	# The two bows, the 2nd and 3rd floor balconies on them.
	for uc in SK4_BOWS:
		_sk4_bow(uc, g)
	# The sides and the rear range: plain panes, but not on the party wall with Harczyk's house.
	var rows: Array = [g + 1.2, g + 5.6, g + 8.6, g + 11.6, g + 14.6, g + 17.6]
	var wall_w := Vector2(-789.1, -46.2)
	var wall_n := Vector2(-795.0, -61.6)
	var party := func(p: Vector2, q: Vector2) -> bool:
		return _sk_on(p, q, wall_w, wall_n, 1.0) or absf(_local(p).y) < 0.8 and absf(_local(q).y) < 0.8
	_sk_sides(main, TPZ_FRONT_A, TPZ_FRONT_B, rows, SK4_TRIM, party)
	_sk_sides(rear, TPZ_FRONT_A, TPZ_FRONT_B, rows, SK4_TRIM.darkened(0.03), party)
	kit_front(TPZ_FRONT_A, TPZ_FRONT_B)


# --- Kamienica Maksymiliana Harczyka --------------------------------------------------------------

const HZ_AT := Vector2(-805.0, -50.0)
const HZ_P0 := Vector2(-789.1, -46.2)       # where it meets no. 4
const HZ_J0 := Vector2(-832.1, -61.0)       # the north end of its Jasna front
const HZ_CORNER := Vector2(-820.9, -35.8)   # the mapped corner (a small jog), replaced by a wide chamfer
const HZ_CHAMFER := 5.5                     # each leg of the chamfer, along the two fronts
const HZ_EAVE := 18.85
const HZ_TOP := 20.8
const HZ_DEPTH := 2.0
const HZ_WHITE := Color("#e4d9b8")      # soiled warm cream stucco (photos 1, 4)
const HZ_TRIM := Color("#ebe2c8")
const HZ_PLINTH := Color("#b8a688")     # unpainted sandstone
const HZ_BRICK := Color("#a5523e")
const HZ_GOLD := Color("#c9ac6a")
const HZ_YELLOW := Color(1.0, 0.86, 0.3)
const HZ_SILLS: Array[float] = [5.1, 8.0, 10.9, 13.8, 16.6]
const HZ_HEIGHTS: Array[float] = [2.3, 2.1, 1.9, 1.9, 1.5]


func _find_harczyk() -> void:
	var raw := _tallest_at(HZ_AT)
	if raw.size() < 10:
		return
	var n := raw.size()
	var pi := -1
	var ji := -1
	var ci := -1
	for i in n:
		if raw[i].distance_to(HZ_P0) < 0.5:
			pi = i
		elif raw[i].distance_to(HZ_J0) < 0.5:
			ji = i
		elif raw[i].distance_to(HZ_CORNER) < 0.5:
			ci = i
	if pi < 0 or ji < 0 or ci < 0:
		return
	var f1 := raw[(pi + 1) % n]
	var jd := (raw[ci] - HZ_J0).normalized()
	var hit = Geometry2D.line_intersects_line(HZ_P0, (f1 - HZ_P0).normalized(), HZ_J0, jd)
	if not hit is Vector2:
		return
	var cc: Vector2 = hit
	var k1 := cc + (HZ_P0 - cc).normalized() * HZ_CHAMFER
	var k2 := cc + (HZ_J0 - cc).normalized() * HZ_CHAMFER
	# The ring from the Jasna end round the back to no. 4, then the chamfer: its last three edges are
	# the street fronts (Sienkiewicza, the chamfer, Jasna).
	var ring := PackedVector2Array()
	var i := ji
	while true:
		ring.append(raw[i])
		if i == pi:
			break
		i = (i + 1) % n
	ring.append(k1)
	ring.append(k2)
	_add_site("harczyk", [raw])
	if not sites.is_empty() and sites[-1]["key"] == "harczyk":
		sites[-1]["raw"] = raw
		sites[-1]["ring"] = ring


## A dormer in the current front's frame, standing on the mansard: red brick cheeks, a window, a
## white gable over it.
func _hz_dormer(u: float, g: float, wide: float, rise: float, cheek: float) -> void:
	var y := g + HZ_EAVE
	# brick panel between the gables, then a round-headed gable (a wave skyline) with an arched pane
	_kbox(u - cheek, u + cheek, -HZ_DEPTH + 0.05, -0.45, y + 0.05, y + 2.05, HZ_BRICK)
	var keep := _face
	kit_face(-0.45)
	var at := _w(u, _face)
	var spring := y + 1.7 + rise * 0.4
	_arch_panel(at, _a, _b, wide, y + 0.05, spring, HZ_WHITE, 0.06, M_STONE)
	_arch_panel(at, _a, _b, wide * 0.55, y + 0.6, spring - 0.25, PAL_GLASS_DARK, 0.1, M_STONE)
	kit_face(keep)


## The mansard along a run of the fronts `pts` (ring edges in order): the slope from the eave line
## `y0` back `depth` m and up `rise`; returns the slope's plan so the flat top can leave it out.
func _hz_mansard(ring: PackedVector2Array, pts: Array[Vector2], y0: float, rise: float, depth: float) -> PackedVector2Array:
	var m := pts.size()
	var inward: Array[Vector2] = []
	for i in m - 1:
		inward.append(-_out(ring, pts[i], pts[i + 1]))
	var q: Array[Vector2] = []
	for i in m:
		var d: Vector2
		if i == 0:
			d = inward[0] * depth
		elif i == m - 1:
			d = inward[m - 2] * depth
		else:
			d = (inward[i - 1] + inward[i]) * (depth / maxf(1.0 + inward[i - 1].dot(inward[i]), 0.2))
		q.append(pts[i] + d)
	_mode = M_STONE
	for i in m - 1:
		var o := -inward[i]
		var nrm := (Vector3(o.x, 0.0, o.y) * rise + Vector3.UP * depth).normalized()
		_quad(Vector3(pts[i].x, y0, pts[i].y), Vector3(pts[i + 1].x, y0, pts[i + 1].y),
				Vector3(q[i + 1].x, y0 + rise, q[i + 1].y), Vector3(q[i].x, y0 + rise, q[i].y), nrm, PAL_ROOF_DARK)
	var band := PackedVector2Array()
	for p in pts:
		band.append(p)
	for i in range(m - 1, -1, -1):
		band.append(q[i])
	return band


## A shop opening with a round head: a trim arch behind the dark glass, 3.05 m tall in all.
func _hz_shop(u: float, g: float, hw: float) -> void:
	var at := _w(u, _face)
	_arch_panel(at, _a, _b, hw + 0.15, g + 0.7, g + 3.8 - hw, HZ_TRIM, 0.03, M_STONE)
	_arch_panel(at, _a, _b, hw, g + 0.75, g + 3.8 - hw - 0.05, PAL_GLASS_DARK, 0.07, M_STONE)


## One front's windows, balconies and dormers; `bays` windows across, `bal` the bays with a
## balcony on the 3rd floor, `ground` what stands on the street level (called with the frame set).
func _hz_front(le: float, bays: int, bal: Array, g: float, crown := -1, mid_only := false) -> Array[float]:
	var cs: Array[float] = []
	for i in bays:
		cs.append((float(i) + 0.5) * le / float(bays))
	kit_ledge(0.0, le, g, 0.7, HZ_PLINTH, 0.1)
	kit_bands(0.0, le, g + 0.7, g + 4.3, 0.9, HZ_TRIM.darkened(0.12))
	kit_ledge(0.0, le, g + 4.4, 0.4, HZ_TRIM, 0.22)
	kit_cornice(0.0, le, g + 18.4, HZ_WHITE, 0.45, 0.9)
	for ci in cs.size():
		var u := cs[ci]
		_hz_dormer(u, g, 1.15 if ci == crown else 0.78, 1.6 if ci == crown else 0.8, minf(le / float(bays) * 0.5 - 0.1, 1.9))
		if mid_only and ci != crown:
			continue
		kit_window(u, g + HZ_SILLS[0], HZ_HEIGHTS[0], Win.HOODED, HZ_TRIM, PAL_GLASS_DARK, 0.85)
		kit_window(u, g + HZ_SILLS[1], HZ_HEIGHTS[1], Win.ARCHED, HZ_TRIM, PAL_GLASS_DARK, 0.65)
		kit_window(u, g + HZ_SILLS[2], HZ_HEIGHTS[2], Win.SILL_HEAD, HZ_TRIM, PAL_GLASS_DARK, 0.65)
		kit_window(u, g + HZ_SILLS[3], HZ_HEIGHTS[3], Win.SILL, HZ_TRIM, PAL_GLASS_DARK, 0.65)
		kit_window(u, g + HZ_SILLS[4], HZ_HEIGHTS[4], Win.SILL_HEAD, HZ_TRIM, PAL_GLASS_DARK, 0.6)
	for b: int in bal:
		kit_balcony(cs[b], g + HZ_SILLS[2], 0.95, Balcony.STONE, HZ_WHITE, HZ_TRIM, 0.95)
	return cs


func _build_harczyk(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	var raw: PackedVector2Array = site["raw"]
	var n := ring.size()
	var k1 := ring[n - 2]
	var k2 := ring[n - 1]
	var p0 := ring[n - 3]
	var j0 := ring[0]
	var g := _ground_under(ring)
	_g = g
	_mode = M_STONE
	_collide(raw)
	pocket_rings.append(raw)
	# The walls: the three street fronts to the eaves, the rest to the flat top.
	var run := 0.0
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		var front := i >= n - 3
		_wall(a, b, g - 1.0, g + (HZ_EAVE if front else HZ_TOP), _out(ring, a, b), HZ_WHITE, run)
		run += a.distance_to(b)
	var fronts: Array[Vector2] = [p0, k1, k2, j0]
	var band := _hz_mansard(ring, fronts, g + HZ_EAVE, HZ_TOP - HZ_EAVE, HZ_DEPTH)
	for piece in Geometry2D.clip_polygons(ring, band):
		if piece.size() >= 3 and not Geometry2D.is_polygon_clockwise(piece):
			_cap(piece, g + HZ_TOP, PAL_ROOF_GRAVEL)
	# Sienkiewicza: the long front, the REJNA entrance and LIMONKA at the east end.
	var ls := kit_front(k1, p0)
	var cs := _hz_front(ls, 8, [1, 6], g)
	for i in cs.size():
		if i == 2:
			kit_door(cs[i], g + 0.1, 3.3, 1.0, HZ_TRIM, PAL_DARK_DOOR, true)
			_kbox(cs[i] - 1.6, cs[i] + 1.6, 0.0, 0.12, g + 3.55, g + 4.3, HZ_GOLD)
			_usign("REJNA", cs[i], 0.14, g + 3.85, _b, 2.6, 0.4, Color(0.2, 0.15, 0.08))
		else:
			_hz_shop(cs[i], g, 1.3)
	_usign("LIMONKA", cs[7], 0.2, g + 4.0, _b, 2.0, 0.34, HZ_YELLOW)
	# Jasna: the second long front.
	var lj := kit_front(j0, k2)
	var cj := _hz_front(lj, 7, [1, 5], g)
	for u in cj:
		_hz_shop(u, g, 1.3)
	# The chamfer: three narrow bays, the stack of balconies on the middle one, the crown gable.
	var lk := kit_front(k2, k1)
	var cc := _hz_front(lk, 3, [], g, 1, true)
	# One window a floor; balconies alternate: wide at floor 1, small at floors 3 and 5 (photos 1, 4).
	kit_balcony(cc[1], g + HZ_SILLS[0], 1.3, Balcony.STONE, HZ_TRIM.lightened(0.35), HZ_PLINTH, 0.9)
	kit_balcony(cc[1], g + HZ_SILLS[2], 0.85, Balcony.STONE, HZ_TRIM.lightened(0.35), HZ_PLINTH, 0.8)
	kit_balcony(cc[1], g + HZ_SILLS[4], 0.85, Balcony.STONE, HZ_TRIM.lightened(0.35), HZ_PLINTH, 0.8)
	_hz_shop(cc[0], g, 1.0)
	_hz_shop(cc[2], g, 1.0)
	kit_door(cc[1], g + 0.1, 3.4, 1.1, HZ_TRIM, PAL_DARK_DOOR, true)
	# The sides and the yards: plain panes, but not on the party walls (no. 4, the bank's office).
	var rows: Array = [g + 1.3, g + 5.1, g + 8.0, g + 10.9, g + 13.8, g + 16.6]
	var seg := func(p: Vector2, q: Vector2) -> bool:
		return _sk_on(p, q, p0, Vector2(-795.0, -61.6), 1.0) or _sk_on(p, q, Vector2(-831.6, -61.2), Vector2(-816.4, -67.2), 1.0) \
				or _sk_on(p, q, p0, k1, 1.0) or _sk_on(p, q, k1, k2, 1.0) or _sk_on(p, q, k2, j0, 1.0)
	_sk_sides(ring, k1, p0, rows, HZ_TRIM, seg)
	kit_front(k1, p0)


# --- the block opposite (Sienkiewicza 3 in OpenStreetMap's addresses) ---------------------------------

const SB_AT: Array[Vector2] = [Vector2(-765.0, -25.0), Vector2(-752.0, -30.0)]
const SB_E := Vector2(-752.5, -38.0)        # the east end of its front
const SB_W := Vector2(-778.2, -28.1)        # the west end
const SB_ARCADE := 2.2                      # how far the upper floors stand back of the balcony's edge
const SB_PITCH := 13                        # bays across
const SB_TOP := 20.8
const SB_SAND := Color("#d6c3a0")
const SB_SAND_L := Color("#e3d4b5")
const SB_PILLAR := Color("#c4ae86")
const SB_RED := Color("#b98471")
const SB_SILLS: Array[float] = [4.6, 7.9, 11.2, 14.5, 17.8]
const SB_HEIGHTS: Array[float] = [2.2, 1.7, 1.7, 1.7, 1.7]
const SB_PILLARS: Array[float] = [4.9, 10.4, 17.2, 22.0]
const SB_TUNNEL := Vector2(11.6, 16.0)      # the passage through to the south


func _find_sienkiewicza3() -> void:
	var rings := _sk_rings(SB_AT)
	var main := _tallest_at(SB_AT[0])
	if rings.size() < 2 or main.size() < 3:
		return
	_add_site("sienkiewicza3", rings)
	if not sites.is_empty() and sites[-1]["key"] == "sienkiewicza3":
		sites[-1]["main"] = main


func _build_sienkiewicza3(site: Dictionary) -> void:
	var main: PackedVector2Array = site["main"]
	var le := kit_front(SB_E, SB_W)
	var g := _ground_under(main)
	_g = g
	_mode = M_STONE
	_collide(main)
	pocket_rings.append(main)
	var none := Color(0, 0, 0, 0)
	var inner := _largest(Geometry2D.intersect_polygons(main, _urect(-60.0, le + 60.0, -80.0, -SB_ARCADE)))
	var tunnel := _urect(SB_TUNNEL.x, SB_TUNNEL.y, -80.0, -SB_ARCADE + 0.1)
	# The street level: the ground range with the passage cut through it, its ceiling over the passage.
	for piece in Geometry2D.clip_polygons(inner, tunnel):
		if piece.size() >= 3 and not Geometry2D.is_polygon_clockwise(piece):
			_prism(piece, g - 1.0, g + 4.3, SB_SAND, none, M_STONE)
	for piece in Geometry2D.intersect_polygons(inner, tunnel):
		if piece.size() >= 3 and not Geometry2D.is_polygon_clockwise(piece):
			_soffit(piece, g + 4.3, SB_PILLAR.darkened(0.2))
	# The five floors over it.
	_prism(inner, g + 4.3, g + SB_TOP, SB_SAND, PAL_ROOF_GRAVEL, M_STONE, M_STONE)
	# The arcade: the floor and the three steps up to it, the slab with its fascia, the balustrade.
	_ubox(0.0, le, -SB_ARCADE, 0.0, g - 0.2, g + 0.6, PAL_GREY_GRANITE, M_STONE, PAL_PALE_CONCRETE)
	_ubox(0.3, le - 0.3, 0.0, 1.0, g - 0.2, g + 0.2, PAL_GREY_GRANITE, M_STONE, PAL_PALE_CONCRETE)
	_ubox(0.15, le - 0.15, 0.0, 0.65, g + 0.2, g + 0.4, PAL_GREY_GRANITE, M_STONE, PAL_PALE_CONCRETE)
	_ubox(0.0, le, -SB_ARCADE, 0.0, g + 3.7, g + 4.3, SB_SAND_L, M_STONE, SB_SAND_L)
	_soffit(_urect(0.0, le, -SB_ARCADE, 0.0), g + 3.7, SB_PILLAR.darkened(0.25))
	kit_face(-0.15)
	kit_attic(0.0, le, g + 4.3, SB_SAND_L, 1.0, Attic.BALUSTRADE)
	kit_face(0.0)
	for s: float in [0.1, le - 0.1]:
		_ubox(s - 0.1, s + 0.1, -SB_ARCADE, 0.0, g + 4.5, g + 5.2, SB_SAND_L)
	# The pillars and the end blocks, the doors and the grilled windows of the ground wall.
	_ubox(0.0, 1.3, -SB_ARCADE, -0.15, g + 0.6, g + 3.7, SB_PILLAR)
	_ubox(le - 1.3, le, -SB_ARCADE, -0.15, g + 0.6, g + 3.7, SB_PILLAR)
	for u: float in SB_PILLARS:
		_ubox(u - 0.45, u + 0.45, -1.05, -0.15, g + 0.6, g + 3.7, SB_PILLAR)
	kit_face(-SB_ARCADE)
	kit_door(3.2, g + 0.6, 2.4, 0.55, SB_SAND_L, PAL_OAK)
	kit_door(le - 3.2, g + 0.6, 2.4, 0.55, SB_SAND_L, PAL_OAK)
	for u: float in [7.6, 20.0, 24.0]:
		kit_window(u, g + 1.7, 1.6, Win.SILL, SB_SAND_L, PAL_GLASS_DARK, 0.7)
	# The upper floors: piers (every third one in the reddish stone), windows in the deep bays.
	kit_face(-SB_ARCADE)
	var pitch := le / float(SB_PITCH)
	for i in SB_PITCH + 1:
		var red := i % 3 == 1
		kit_pilaster(float(i) * pitch, g + 4.3, g + 20.0, SB_RED if red else SB_SAND_L, 0.9 if 0 < i and i < SB_PITCH else 0.5, 0.3)
	for i in SB_PITCH:
		var u := (float(i) + 0.5) * pitch
		for k in SB_SILLS.size():
			kit_window(u, g + SB_SILLS[k], SB_HEIGHTS[k], Win.SILL, SB_SAND_L, PAL_GLASS_DARK, 0.55)
	for y: float in [7.4, 10.7, 14.0, 17.3]:
		kit_ledge(0.0, le, g + y, 0.25, SB_SAND_L, 0.12)
	kit_cornice(0.0, le, g + 20.2, SB_SAND_L, 0.6, 1.1)
	# The sides and the rear: plain panes, none on the party wall with the bank next door.
	kit_front(SB_E, SB_W)
	var rows: Array = [g + 1.3, g + 4.6, g + 7.9, g + 11.2, g + 14.5, g + 17.8]
	var party := func(p: Vector2, q: Vector2) -> bool:
		return (_local(p).x > le - 1.5 and _local(q).x > le - 1.5) or (_local(p).y > -SB_ARCADE + 0.5 and _local(q).y > -SB_ARCADE + 0.5)
	_sk_sides(inner, SB_E, SB_W, rows, SB_SAND_L, party)
	kit_front(SB_E, SB_W)


# --- Gmach Chemii Politechniki Warszawskiej (Noakowskiego 3) ------------------------------------
# Spec docs/landmarks/specs/gmach_chemii.md: neo-Renaissance Chemistry building (1899-1901).
# Dark ochre sandstone front with grey rusticated ground floor, three wooden doors up steps in
# a projecting three-part central entrance risalit with giant Corinthian columns and paired
# corner pilasters, two tall upper storeys of arched windows, crowning cornice at 18 m, dark
# grey hipped roofs over four wings round an inner courtyard.

const GC_NAME := "Gmach Chemii"
const GC_WALL := Color("#b3a27f")          # dark ochre sandstone front (spec)
const GC_BASE := Color("#8f8c85")          # grey rusticated ground floor (spec)
const GC_TRIM := Color("#efece4")          # white frames, string courses and cornice (spec)
const GC_COURT := Color("#c9bd9f")         # courtyard render (spec)
const GC_ROOF := Color("#5b5f63")          # dark grey hipped roofs (spec)
const GC_GLASS := Color("#4a5660")         # window glass (spec)
const GC_GLASSES := [Color("#4a5660"), Color("#536068"), Color("#434e57"), Color("#59656c")]  # glass tones
const GC_DOOR := Color("#5a3e2a")          # wooden entrance doors (spec)
const GC_GLOW := Color("#ffd9a0")          # warm night entrance glow (M_LAMP / M_PAVILION)
const GC_BASE_H := 5.5                     # rusticated ground floor height
const GC_WALL_H := 17.0                    # top of upper storeys
const GC_EAVE_H := 18.0                    # top of frieze and main cornice
const GC_ATTIC_H := 1.0                    # attic height over risalits and corner pavilions
const GC_ROOF_H := 1.4                     # low flat-ish dark grey roof rise over wings (3D Tiles)


## Finds Gmach Chemii's OSM outline and registers the `gmach_chemii` site with a 0.5 m outward
## zone offset so the map's plain 10.9 m prism is replaced cleanly.
func _find_gmach_chemii() -> void:
	var raw := _landmark(GC_NAME)
	if raw.size() < 3:
		push_error("gmach_chemii: landmark outline '%s' is missing from centrum.json" % GC_NAME)
		return
	var zone := _largest(Geometry2D.offset_polygon(raw, 0.5, Geometry2D.JOIN_MITER))
	if zone.size() < 3:
		zone = raw
	_add_site("gmach_chemii", [zone])
	if not sites.is_empty() and sites[-1]["key"] == "gmach_chemii":
		sites[-1]["raw"] = raw


## Builds Gmach Chemii from its mapped outline: four 18 m neo-Renaissance wings round an inner
## courtyard, rusticated grey base, three-part central entrance risalit with steps, three wooden
## doors, warm night lanterns and giant columns, four corner pavilions with paired pilasters and
## attics, round-top upper windows, crowning cornice, hipped roofs, and outline collision.
func _build_gmach_chemii(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var m := _gc_frame(raw)
	if m.is_empty():
		return
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	_gc_set_frame(m)
	var outer := _gc_outer_ring(m)
	var court := kit_ccw(_urect(m["cu0"], m["cu1"], m["cv0"], m["cv1"]))
	_gc_main_walls(m, outer, court, g)
	_gc_risalit(m, g)
	_gc_dress_outer(m, g)
	_gc_dress_court(m, g)
	_gc_roofs(m, g)
	_collide(raw)
	_mode = M_STONE


## Restores Gmach Chemii's main local frame (+u SE->NW along Noakowskiego, +v outward NE).
func _gc_set_frame(m: Dictionary) -> void:
	_o = m["o"]
	_a = m["a"]
	_b = m["b"]
	kit_face(0.0)


## Derives Gmach Chemii's local symmetry frame and wing/risalit/pavilion bounds directly from
## its 56-node OSM outline, discarding sub-1.5 m corner wiggles.
func _gc_frame(raw: PackedVector2Array) -> Dictionary:
	var poly := kit_ccw(raw)
	var n := poly.size()
	var want_ne := Vector2(0.743, -0.669).normalized()
	var front_pts: Array[Vector2] = []
	for i in n:
		var a := poly[i]
		var b := poly[(i + 1) % n]
		if a.distance_to(b) > 15.0 and _out(poly, a, b).dot(want_ne) > 0.90:
			front_pts.append(a)
			front_pts.append(b)
	if front_pts.size() < 2:
		return {}
	# Extreme NW and SE endpoints of the Noakowskiego front line (smaller x+z is NW).
	var p_nw := front_pts[0]
	var p_se := front_pts[0]
	for p in front_pts:
		if p.x + p.y < p_nw.x + p_nw.y:
			p_nw = p
		if p.x + p.y > p_se.x + p_se.y:
			p_se = p
	var axis_a := (p_nw - p_se).normalized()
	var out_b := Vector2(-axis_a.y, axis_a.x)
	var origin := (p_nw + p_se) * 0.5
	_o = origin
	_a = axis_a
	_b = out_b
	var front_hw := p_nw.distance_to(p_se) * 0.5
	var u_min := INF
	var u_max := -INF
	var v_min := INF
	var ris_u0 := INF
	var ris_u1 := -INF
	var ris_v_tower := 3.6
	var ris_v_mid := 2.8
	var mid_u0 := -4.9
	var mid_u1 := 4.9
	var v_fpav_front := -6.75
	var v_fpav_back := -16.25
	var v_rpav_front := -54.95
	var v_back_wing := -63.30
	var side_se := -42.30
	var side_nw := 42.50
	var rpav_se_u := -29.10
	var rpav_nw_u := 29.50
	for p in poly:
		var l := _local(p)
		u_min = minf(u_min, l.x)
		u_max = maxf(u_max, l.x)
		v_min = minf(v_min, l.y)
		if l.y > 1.5:
			ris_u0 = minf(ris_u0, l.x)
			ris_u1 = maxf(ris_u1, l.x)
			ris_v_tower = maxf(ris_v_tower, l.y)
	# Refine side-wing, rear-wing and recessed central entrance coordinates from long edges.
	for i in n:
		var a := poly[i]
		var b := poly[(i + 1) % n]
		var ln := a.distance_to(b)
		var out := _out(poly, a, b)
		var ml := _local((a + b) * 0.5)
		if ln > 25.0 and out.dot(-out_b) > 0.90:
			v_back_wing = ml.y
		elif ln > 25.0 and out.dot(-axis_a) > 0.90:
			side_se = ml.x
		elif ln > 25.0 and out.dot(axis_a) > 0.90:
			side_nw = ml.x
		elif ln > 6.0 and ln < 12.0 and out.dot(out_b) > 0.90 and ml.y < -4.0 and ml.y > -10.0:
			v_fpav_front = ml.y
		elif ln > 4.0 and ln < 8.0 and out.dot(out_b) > 0.90 and absf(ml.x) < 5.5 and ml.y > 2.0 and ml.y < 3.3:
			ris_v_mid = minf(ml.y, ris_v_tower - 0.80)
	if ris_u0 >= ris_u1:
		ris_u0 = -10.9
		ris_u1 = 10.9
	mid_u0 = ris_u0 + 6.0
	mid_u1 = ris_u1 - 6.0
	var cv0 := v_back_wing + 13.3
	var cv1 := v_fpav_back
	var uc := (rpav_se_u + rpav_nw_u) * 0.5
	return {
		"o": origin, "a": axis_a, "b": out_b,
		"front_hw": front_hw,
		"u_se": u_min, "u_nw": u_max,
		"side_se": side_se, "side_nw": side_nw,
		"ris_u0": ris_u0, "ris_u1": ris_u1,
		"mid_u0": mid_u0, "mid_u1": mid_u1,
		"ris_v_tower": ris_v_tower, "ris_v_mid": ris_v_mid,
		"v_fpav_front": v_fpav_front, "v_fpav_back": v_fpav_back,
		"v_rpav_front": v_rpav_front,
		"v_back_wing": v_back_wing, "v_back_pav": v_min,
		"rpav_se_u": rpav_se_u, "rpav_nw_u": rpav_nw_u,
		"cu0": rpav_se_u, "cu1": rpav_nw_u,
		"cv0": cv0, "cv1": cv1,
		# Central inner courtyard block (3D Tiles 2026-11-28): T-wing projecting from front wing,
		# dividing the courtyard into two large SE/NW light wells and a narrow SW passage.
		"in_nu0": uc - 7.0, "in_nu1": uc + 7.0,
		"in_u0": uc - 12.8, "in_u1": uc + 12.8,
		"in_v_join": cv1 - 6.0, "in_v0": cv0 + 6.0,
	}


## Builds the clean orthogonal 28-vertex outer plan ring of Gmach Chemii matching all four wings,
## four corner pavilions and the three-part central entrance risalit (no sub-1.5 m wiggles).
func _gc_outer_ring(m: Dictionary) -> PackedVector2Array:
	var fhw: float = m["front_hw"]
	var u_se: float = m["u_se"]
	var u_nw: float = m["u_nw"]
	var s_se: float = m["side_se"]
	var s_nw: float = m["side_nw"]
	var ru0: float = m["ris_u0"]
	var ru1: float = m["ris_u1"]
	var mu0: float = m["mid_u0"]
	var mu1: float = m["mid_u1"]
	var rvt: float = m["ris_v_tower"]
	var rvm: float = m["ris_v_mid"]
	var fpf: float = m["v_fpav_front"]
	var fpb: float = m["v_fpav_back"]
	var rpf: float = m["v_rpav_front"]
	var vbw: float = m["v_back_wing"]
	var vbp: float = m["v_back_pav"]
	var rse: float = m["rpav_se_u"]
	var rnw: float = m["rpav_nw_u"]
	return kit_ccw(_lpoly([
		[u_se, fpf], [-fhw, fpf], [-fhw, 0.0],
		[ru0, 0.0], [ru0, rvt], [mu0, rvt], [mu0, rvm],
		[mu1, rvm], [mu1, rvt], [ru1, rvt], [ru1, 0.0],
		[fhw, 0.0], [fhw, fpf], [u_nw, fpf],
		[u_nw, fpb], [s_nw, fpb], [s_nw, rpf], [u_nw, rpf], [u_nw, vbp],
		[rnw, vbp], [rnw, vbw], [rse, vbw], [rse, vbp],
		[u_se, vbp], [u_se, rpf], [s_se, rpf], [s_se, fpb], [u_se, fpb],
	]))


## A row of `n` dressed casements between u0 and u1 on the current front (sill at y, glass `h`
## tall, half-width `hw`), white frames with a cross, glass in four close tones (lean-kit refit
## 2026-11-28). Returns the centres, as kit_window_grid did, for the rustication and pilasters.
func _gc_casement_row(u0: float, u1: float, n: int, y: float, h: float, hw: float, sill: bool) -> Array[float]:
	var cols: Array[float] = []
	for u: float in _spread(u0, u1, n):
		cols.append(u)
	for c in cols.size():
		kit_casement(cols[c], y, h, hw, GC_TRIM, _gc_glass(c, int(y)), Bars.CROSS, sill)
	return cols


## One of four close glass tones for a window, by a stable hash of its column and floor.
func _gc_glass(c: int, r: int) -> Color:
	return GC_GLASSES[absi(hash(Vector2i(c, r))) % GC_GLASSES.size()]


## Draws horizontal rustication bands (kit_bands) only on ground-floor piers between openings
## so grooves never overlap window panes or doors.
func _gc_rusticate_piers(u0: float, u1: float, centres: Array, gap_hw: float, y0: float, y1: float) -> void:
	var cur := u0
	for c_var in centres:
		var c := float(c_var)
		var stop := c - gap_hw
		if stop - cur > 0.35:
			kit_bands(cur + 0.08, stop - 0.08, y0, y1, 1.25, GC_BASE)
		cur = maxf(cur, c + gap_hw)
	if u1 - cur > 0.35:
		kit_bands(cur + 0.08, u1 - 0.08, y0, y1, 1.25, GC_BASE)


## Builds Gmach Chemii's outer perimeter walls, inward-facing courtyard walls, roof deck with
## open courtyard hole, plinth, string courses and crowning cornice ring.
func _gc_main_walls(m: Dictionary, outer: PackedVector2Array, court: PackedVector2Array, g: float) -> void:
	var none := Color(0, 0, 0, 0)
	_prism(outer, g - 0.5, g + GC_BASE_H, GC_BASE, none, M_STONE)
	_prism(outer, g + GC_BASE_H, g + GC_WALL_H, GC_WALL, none, M_STONE)
	_prism(outer, g + GC_WALL_H, g + GC_EAVE_H, GC_WALL.lightened(0.05), none, M_STONE)
	# Inner courtyard walls facing inward toward the open court.
	var run := 0.0
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		var inward := -_out(court, a, b)
		_wall(a, b, g - 0.5, g + GC_WALL_H, inward, GC_COURT, run)
		_wall(a, b, g + GC_WALL_H, g + GC_EAVE_H, inward, GC_COURT.lightened(0.05), run)
		run += a.distance_to(b)
	_holes = [court]
	_cap(outer, g + GC_EAVE_H - 0.05, GC_ROOF.darkened(0.22))
	_holes = []
	# Courtyard ground paving inside the light wells and the central inner courtyard block (3D Tiles).
	_cap(court, g + 0.04, Color("#6e7174"))
	var nu0: float = m["in_nu0"]
	var nu1: float = m["in_nu1"]
	var iu0: float = m["in_u0"]
	var iu1: float = m["in_u1"]
	var nv_j: float = m["in_v_join"]
	var iv0: float = m["in_v0"]
	var cv1: float = m["cv1"]
	var inner_ring := kit_ccw(_lpoly([
		[nu0, cv1], [nu1, cv1], [nu1, nv_j], [iu1, nv_j],
		[iu1, iv0], [iu0, iv0], [iu0, nv_j], [nu0, nv_j],
	]))
	_prism(inner_ring, g - 0.5, g + GC_WALL_H, GC_COURT, none, M_STONE)
	_prism(inner_ring, g + GC_WALL_H, g + GC_EAVE_H, GC_COURT.lightened(0.05), none, M_STONE)
	_cap(inner_ring, g + GC_EAVE_H - 0.05, GC_ROOF.darkened(0.22))
	# Continuous ground plinth, floor string courses and crowning cornice around the outer ring.
	kit_ledge_ring(outer, g - 0.4, 1.35, GC_BASE.darkened(0.08), 0.12)
	kit_ledge_ring(outer, g + 5.45, 0.28, GC_TRIM, 0.14)
	kit_ledge_ring(outer, g + 11.20, 0.26, GC_TRIM, 0.15)
	kit_cornice_ring(outer, g + 17.48, GC_TRIM, 0.52, 0.52)


## Builds Gmach Chemii's projecting three-part central entrance risalit on Noakowskiego: broad
## stone steps, three wooden double doors with warm night lanterns and transoms, four giant
## Corinthian columns, six round-arched upper windows, flanking projecting piers with paired
## giant pilasters, round-arched first-floor windows and flat-topped attics.
func _gc_risalit(m: Dictionary, g: float) -> void:
	_gc_set_frame(m)
	var ru0: float = m["ris_u0"]
	var ru1: float = m["ris_u1"]
	var mu0: float = m["mid_u0"]
	var mu1: float = m["mid_u1"]
	var rvt: float = m["ris_v_tower"]
	var rvm: float = m["ris_v_mid"]
	var out_ne: Vector2 = m["b"]
	# Recessed central 3-bay entrance loggia (steps, 3 doors, 4 Corinthian columns, 6 arched windows).
	var wm := kit_front_out(_w(mu0, rvm), _w(mu1, rvm), out_ne)
	var step_top := g + 0.66
	for k in 3:
		var run_d := 0.52 * float(3 - k)
		_kbox(-0.08, wm + 0.08, 0.0, run_d, g - 0.4 + k * 0.22, g + 0.22 * float(k + 1), GC_BASE.lightened(0.14))
	var door_cs := _spread(0.35, wm - 0.35, 3)
	for du_var in door_cs:
		var du := float(du_var)
		kit_door(du, step_top, 3.85, 1.00, GC_TRIM, GC_DOOR, false)
		# Warm night glow in the entrance transom over each wooden double door.
		_kbox(du - 0.90, du + 0.90, 0.04, 0.09, step_top + 3.15, step_top + 3.75, GC_GLOW, M_PAVILION)
	_gc_rusticate_piers(0.10, wm - 0.10, door_cs, 1.18, g + 0.95, g + 5.25)
	# Four giant Corinthian columns standing on the rusticated ground floor, plus wall lanterns.
	var col_us: Array[float] = [0.42, (float(door_cs[0]) + float(door_cs[1])) * 0.5,
			(float(door_cs[1]) + float(door_cs[2])) * 0.5, wm - 0.42]
	for cu_c in col_us:
		kit_column(cu_c, 0.48, g + 5.75, g + 17.0, GC_WALL.lightened(0.14), 0.42, Order.CORINTHIAN)
		_kbox(cu_c - 0.10, cu_c + 0.10, 0.08, 0.24, g + 3.55, g + 4.10, GC_GLOW, M_LAMP)
	for du_var in door_cs:
		var du := float(du_var)
		kit_round_window(_w(du, 0.0), _a, _b, g + 6.30, g + 9.10, 0.78, GC_TRIM, GC_GLASS)
		kit_round_window(_w(du, 0.0), _a, _b, g + 12.15, g + 14.55, 0.75, GC_TRIM, GC_GLASS)
	kit_attic(0.0, wm, g + GC_EAVE_H, GC_WALL, 0.85, Attic.WALL)
	# Two projecting flanking risalit towers (paired giant pilasters, arched 1st floor, framed 2nd).
	_gc_set_frame(m)
	for span: Array in [[ru0, mu0], [mu1, ru1]]:
		var u0: float = span[0]
		var u1: float = span[1]
		var wt := kit_front_out(_w(u0, rvt), _w(u1, rvt), out_ne)
		var tc := wt * 0.5
		kit_window(tc - 0.52, g + 1.45, 2.75, Win.PLAIN, GC_TRIM, GC_GLASS, 0.34)
		kit_window(tc + 0.52, g + 1.45, 2.75, Win.PLAIN, GC_TRIM, GC_GLASS, 0.34)
		_gc_rusticate_piers(0.08, wt - 0.08, [tc], 1.12, g + 0.95, g + 5.25)
		kit_round_window(_w(tc, 0.0), _a, _b, g + 6.30, g + 9.25, 0.84, GC_TRIM, GC_GLASS)
		kit_window(tc, g + 12.15, 2.95, Win.FRAMED, GC_TRIM, GC_GLASS, 0.84)
		for pu: float in [0.42, 1.05, wt - 1.05, wt - 0.42]:
			kit_pilaster(pu, g + 5.75, g + 17.0, GC_WALL.lightened(0.06), 0.48, 0.14)
		kit_attic(0.0, wt, g + GC_EAVE_H, GC_WALL, GC_ATTIC_H, Attic.WALL)
		_gc_set_frame(m)
	# Side return attics on the flanking risalit towers (so the attic wraps cleanly back to v = 0).
	for side_cfg: Array in [[ru0, 0.0, rvt, -(m["a"] as Vector2)], [ru1, 0.0, rvt, m["a"] as Vector2]]:
		var su: float = side_cfg[0]
		var out_s: Vector2 = side_cfg[3]
		var ws := kit_front_out(_w(su, side_cfg[1]), _w(su, side_cfg[2]), out_s)
		kit_attic(0.0, ws, g + GC_EAVE_H, GC_WALL, GC_ATTIC_H, Attic.WALL)
		_gc_set_frame(m)


## Dresses every outer facade of Gmach Chemii: Noakowskiego main wings with rusticated ground
## floors and arched upper windows, four corner pavilions with paired giant pilasters and attics,
## and side and rear wings with regular window grids.
func _gc_dress_outer(m: Dictionary, g: float) -> void:
	_gc_set_frame(m)
	var fhw: float = m["front_hw"]
	var u_se: float = m["u_se"]
	var u_nw: float = m["u_nw"]
	var s_se: float = m["side_se"]
	var s_nw: float = m["side_nw"]
	var ru0: float = m["ris_u0"]
	var ru1: float = m["ris_u1"]
	var fpf: float = m["v_fpav_front"]
	var fpb: float = m["v_fpav_back"]
	var rpf: float = m["v_rpav_front"]
	var vbw: float = m["v_back_wing"]
	var vbp: float = m["v_back_pav"]
	var rse: float = m["rpav_se_u"]
	var rnw: float = m["rpav_nw_u"]
	var a_nw: Vector2 = m["a"]
	var b_ne: Vector2 = m["b"]
	# Front Noakowskiego main wings (6 bays each, ~3.8 m spacing, round-top upper windows between giant pilasters).
	for span: Array in [[-fhw, ru0], [ru1, fhw]]:
		var wf := kit_front_out(_w(span[0], 0.0), _w(span[1], 0.0), b_ne)
		var g_cs := _gc_casement_row(0.95, wf - 0.95, 6, g + 1.45, 2.90, 0.74, true)
		_gc_rusticate_piers(0.12, wf - 0.12, g_cs, 1.06, g + 0.95, g + 5.25)
		for wu: float in g_cs:
			kit_round_window(_w(wu, 0.0), _a, _b, g + 6.30, g + 9.05, 0.78, GC_TRIM, GC_GLASS)
			kit_round_window(_w(wu, 0.0), _a, _b, g + 12.10, g + 14.65, 0.76, GC_TRIM, GC_GLASS)
		for k in g_cs.size() - 1:
			var pu := (g_cs[k] + g_cs[k + 1]) * 0.5
			kit_pilaster(pu, g + 5.75, g + 17.0, GC_WALL.lightened(0.08), 0.48, 0.14)
		_gc_set_frame(m)
	# Front wing side returns stepping back to the front corner pavilions.
	for ret: Array in [[-fhw, fpf, 0.0, -a_nw], [fhw, fpf, 0.0, a_nw]]:
		var wr := kit_front_out(_w(ret[0], ret[1]), _w(ret[0], ret[2]), ret[3])
		kit_window_grid(1.1, wr - 1.1, 1, [g + 1.45, g + 6.30, g + 12.05], [2.8, 3.1, 3.1], Win.SILL, GC_TRIM, GC_GLASS, 0.74)
		_gc_set_frame(m)
	# Front corner pavilions (NE street-facing fronts with paired giant pilasters, round-top windows, attic).
	for fp: Array in [[u_se, -fhw], [fhw, u_nw]]:
		var wfp := kit_front_out(_w(fp[0], fpf), _w(fp[1], fpf), b_ne)
		var fp_cs := _gc_casement_row(1.45, wfp - 1.45, 2, g + 1.45, 2.85, 0.72, true)
		_gc_rusticate_piers(0.12, wfp - 0.12, fp_cs, 1.04, g + 0.95, g + 5.25)
		for wu: float in fp_cs:
			kit_round_window(_w(wu, 0.0), _a, _b, g + 6.30, g + 9.05, 0.74, GC_TRIM, GC_GLASS)
			kit_round_window(_w(wu, 0.0), _a, _b, g + 12.10, g + 14.65, 0.72, GC_TRIM, GC_GLASS)
		for pu: float in [0.42, 1.02, wfp - 1.02, wfp - 0.42]:
			kit_pilaster(pu, g + 5.75, g + 17.0, GC_WALL.lightened(0.06), 0.46, 0.14)
		kit_attic(0.0, wfp, g + GC_EAVE_H, GC_WALL, GC_ATTIC_H, Attic.WALL)
		_gc_set_frame(m)
	# Front corner pavilions (NW & SE outer side faces with corner pilasters and attic).
	for fs: Array in [[u_se, fpb, fpf, -a_nw], [u_nw, fpb, fpf, a_nw]]:
		var wfs := kit_front_out(_w(fs[0], fs[1]), _w(fs[0], fs[2]), fs[3])
		var fs_cs := _gc_casement_row(1.55, wfs - 1.55, 2, g + 1.45, 2.80, 0.72, false)
		_gc_casement_row(1.55, wfs - 1.55, 2, g + 6.30, 3.05, 0.74, true)
		for wu: float in fs_cs:
			kit_casement(wu, g + 12.05, 3.00, 0.72, GC_TRIM, _gc_glass(int(wu * 3.0), 2), Bars.CROSS, false, GC_TRIM)
		for pu: float in [0.45, wfs - 0.45]:
			kit_pilaster(pu, g + 5.75, g + 17.0, GC_WALL.lightened(0.06), 0.48, 0.13)
		kit_attic(0.0, wfs, g + GC_EAVE_H, GC_WALL, GC_ATTIC_H, Attic.WALL)
		_gc_set_frame(m)
	# Side wings (SE and NW outer flanks, 9 bays each).
	for sw: Array in [[s_se, rpf, fpb, -a_nw], [s_nw, rpf, fpb, a_nw]]:
		var wsw := kit_front_out(_w(sw[0], sw[1]), _w(sw[0], sw[2]), sw[3])
		var sw_cs := _gc_casement_row(1.1, wsw - 1.1, 9, g + 1.45, 2.75, 0.72, false)
		_gc_casement_row(1.1, wsw - 1.1, 9, g + 6.35, 3.00, 0.74, true)
		for wu: float in sw_cs:
			kit_casement(wu, g + 12.10, 2.95, 0.72, GC_TRIM, _gc_glass(int(wu * 3.0), 2), Bars.CROSS, false, GC_TRIM)
		_gc_set_frame(m)
	# Rear corner pavilions (side faces and rear SW faces, corner pilasters and attic).
	for rs: Array in [[u_se, vbp, rpf, -a_nw], [u_nw, vbp, rpf, a_nw]]:
		var wrs := kit_front_out(_w(rs[0], rs[1]), _w(rs[0], rs[2]), rs[3])
		var rs_cs := _gc_casement_row(1.5, wrs - 1.5, 2, g + 1.45, 2.75, 0.72, false)
		_gc_casement_row(1.5, wrs - 1.5, 2, g + 6.35, 3.00, 0.74, true)
		for wu: float in rs_cs:
			kit_casement(wu, g + 12.10, 2.95, 0.72, GC_TRIM, _gc_glass(int(wu * 3.0), 2), Bars.CROSS, false, GC_TRIM)
		for pu: float in [0.45, wrs - 0.45]:
			kit_pilaster(pu, g + 5.75, g + 17.0, GC_WALL.lightened(0.06), 0.50, 0.13)
		kit_attic(0.0, wrs, g + GC_EAVE_H, GC_WALL, GC_ATTIC_H, Attic.WALL)
		_gc_set_frame(m)
	for rb: Array in [[u_se, rse], [rnw, u_nw]]:
		var wrb := kit_front_out(_w(rb[0], vbp), _w(rb[1], vbp), -b_ne)
		var rb_cs := _gc_casement_row(1.5, wrb - 1.5, 3, g + 1.45, 2.75, 0.72, false)
		_gc_casement_row(1.5, wrb - 1.5, 3, g + 6.35, 3.00, 0.74, true)
		for wu: float in rb_cs:
			kit_casement(wu, g + 12.10, 2.95, 0.72, GC_TRIM, _gc_glass(int(wu * 3.0), 2), Bars.CROSS, false, GC_TRIM)
		for pu: float in [0.45, wrb - 0.45]:
			kit_pilaster(pu, g + 5.75, g + 17.0, GC_WALL.lightened(0.06), 0.50, 0.13)
		kit_attic(0.0, wrb, g + GC_EAVE_H, GC_WALL, GC_ATTIC_H, Attic.WALL)
		_gc_set_frame(m)
	# Rear SW main wing (14 bays).
	var wrw := kit_front_out(_w(rse, vbw), _w(rnw, vbw), -b_ne)
	var rw_cs := _gc_casement_row(1.2, wrw - 1.2, 14, g + 1.45, 2.75, 0.72, false)
	_gc_casement_row(1.2, wrw - 1.2, 14, g + 6.35, 3.00, 0.74, true)
	for wu: float in rw_cs:
		kit_casement(wu, g + 12.10, 2.95, 0.72, GC_TRIM, _gc_glass(int(wu * 3.0), 2), Bars.CROSS, false, GC_TRIM)
	_gc_set_frame(m)


## Dresses the inner courtyard walls and central inner courtyard block of Gmach Chemii with
## kit_panes and bold floor ledges.
func _gc_dress_court(m: Dictionary, g: float) -> void:
	_gc_set_frame(m)
	var cu0: float = m["cu0"]
	var cu1: float = m["cu1"]
	var cv0: float = m["cv0"]
	var cv1: float = m["cv1"]
	var nu0: float = m["in_nu0"]
	var nu1: float = m["in_nu1"]
	var iu0: float = m["in_u0"]
	var iu1: float = m["in_u1"]
	var nv_j: float = m["in_v_join"]
	var iv0: float = m["in_v0"]
	var a_nw: Vector2 = m["a"]
	var b_ne: Vector2 = m["b"]
	# Outer courtyard perimeter walls (front wing split around the inner block's connecting neck).
	var faces := [
		[_w(cu0, cv1), _w(nu0, cv1), -b_ne, 4, true],   # back of front wing SE of neck
		[_w(nu1, cv1), _w(cu1, cv1), -b_ne, 4, true],   # back of front wing NW of neck
		[_w(cu0, cv0), _w(cu1, cv0), b_ne, 13, true],   # inner face of rear wing (facing NE)
		[_w(cu0, cv0), _w(cu0, cv1), a_nw, 8, true],    # inner face of SE wing (facing NW)
		[_w(cu1, cv0), _w(cu1, cv1), -a_nw, 8, true],   # inner face of NW wing (facing SE)
		# Central inner courtyard block faces (plain courtyard panes + cornice/string courses).
		[_w(iu0, iv0), _w(iu1, iv0), -b_ne, 6, true],   # SW face of inner block
		[_w(iu0, iv0), _w(iu0, nv_j), -a_nw, 5, true],  # SE face of inner block
		[_w(iu1, iv0), _w(iu1, nv_j), a_nw, 5, true],   # NW face of inner block
		[_w(iu0, nv_j), _w(nu0, nv_j), b_ne, 1, false], # SE neck shoulder (facing NE)
		[_w(nu1, nv_j), _w(iu1, nv_j), b_ne, 1, false], # NW neck shoulder (facing NE)
		[_w(nu0, nv_j), _w(nu0, cv1), -a_nw, 1, false], # SE flank of connecting neck
		[_w(nu1, nv_j), _w(nu1, cv1), a_nw, 1, false],  # NW flank of connecting neck
	]
	var rows: Array = [g + 1.45, g + 6.40, g + 12.10]
	for cf: Array in faces:
		var wc := kit_front_out(cf[0], cf[1], cf[2])
		var cols := _spread(minf(1.2, wc * 0.25), wc - minf(1.2, wc * 0.25), int(cf[3]))
		var major: bool = cf[4]
		if major:
			kit_ledge(0.2, wc - 0.2, g + 5.45, 0.24, GC_TRIM, 0.13)
			kit_ledge(0.2, wc - 0.2, g + 11.20, 0.22, GC_TRIM, 0.13)
		kit_ledge(0.15, wc - 0.15, g + GC_EAVE_H - 0.35, 0.35, GC_TRIM, 0.24)
		kit_panes(cols, rows, 1.40, 2.70, GC_GLASS, 0.06)
		_gc_set_frame(m)


## Builds Gmach Chemii's flat-ish low dark grey roofs over all four outer wings and the central
## inner courtyard block, plus low flat attic tops over the central risalit and four corner pavilions.
func _gc_roofs(m: Dictionary, g: float) -> void:
	_gc_set_frame(m)
	var y0 := g + GC_EAVE_H
	var fhw: float = m["front_hw"]
	var u_se: float = m["u_se"]
	var u_nw: float = m["u_nw"]
	var s_se: float = m["side_se"]
	var s_nw: float = m["side_nw"]
	var ru0: float = m["ris_u0"]
	var ru1: float = m["ris_u1"]
	var mu0: float = m["mid_u0"]
	var mu1: float = m["mid_u1"]
	var rvt: float = m["ris_v_tower"]
	var rvm: float = m["ris_v_mid"]
	var fpf: float = m["v_fpav_front"]
	var fpb: float = m["v_fpav_back"]
	var rpf: float = m["v_rpav_front"]
	var vbw: float = m["v_back_wing"]
	var vbp: float = m["v_back_pav"]
	var cu0: float = m["cu0"]
	var cu1: float = m["cu1"]
	var cv0: float = m["cv0"]
	var cv1: float = m["cv1"]
	var nu0: float = m["in_nu0"]
	var nu1: float = m["in_nu1"]
	var iu0: float = m["in_u0"]
	var iu1: float = m["in_u1"]
	var nv_j: float = m["in_v_join"]
	var iv0: float = m["in_v0"]
	# Four outer wing flat-ish low dark grey roofs (low pitched frustum with broad flat top).
	_mode = M_STONE
	var roof_top := GC_ROOF.darkened(0.06)
	var wing_rects := [
		[-fhw + 0.25, fhw - 0.25, cv1 + 0.25, -0.25],
		[s_se + 0.25, cu0 - 0.25, rpf + 0.25, fpb - 0.25],
		[cu1 + 0.25, s_nw - 0.25, rpf + 0.25, fpb - 0.25],
		[cu0 + 0.25, cu1 - 0.25, vbw + 0.25, cv0 - 0.25],
	]
	for wr: Array in wing_rects:
		var r0 := kit_ccw(_urect(float(wr[0]), float(wr[1]), float(wr[2]), float(wr[3])))
		var r1 := kit_ccw(_urect(float(wr[0]) + 2.0, float(wr[1]) - 2.0, float(wr[2]) + 2.0, float(wr[3]) - 2.0))
		_frustum(r0, y0, r1, y0 + GC_ROOF_H, GC_ROOF, roof_top)
	# Central inner courtyard block flat-ish dark grey roof, connecting neck roof, and central skylight box.
	var in_r0 := kit_ccw(_urect(iu0 + 0.25, iu1 - 0.25, iv0 + 0.25, nv_j - 0.25))
	var in_r1 := kit_ccw(_urect(iu0 + 2.2, iu1 - 2.2, iv0 + 2.2, nv_j - 2.2))
	_frustum(in_r0, y0, in_r1, y0 + GC_ROOF_H, GC_ROOF, roof_top)
	_ubox(nu0 + 0.25, nu1 - 0.25, nv_j - 0.35, cv1 + 0.65, y0, y0 + GC_ROOF_H * 0.85, GC_ROOF, M_STONE, roof_top)
	_lbox((iu0 + iu1) * 0.5, (iv0 + nv_j) * 0.5, 1.95, 1.40, y0 + GC_ROOF_H - 0.05,
			y0 + GC_ROOF_H + 0.90, GC_ROOF.lightened(0.08), M_STONE, PAL_GLASS_PALE)
	# Small pale-grey rooftop chimney/vent stacks along the SW rear wing and NE front wing (3D Tiles).
	var vent_col := GC_TRIM.darkened(0.10)
	for vu: float in [-20.0, -7.0, 7.0, 20.0]:
		_lbox(vu, (vbw + cv0) * 0.5, 0.70, 0.55, y0 + GC_ROOF_H - 0.05, y0 + GC_ROOF_H + 1.05,
				vent_col, M_STONE, GC_ROOF)
	for vu: float in [-22.0, 22.0]:
		_lbox(vu, (cv1 + 0.0) * 0.5, 0.75, 0.55, y0 + GC_ROOF_H - 0.05, y0 + GC_ROOF_H + 0.95,
				vent_col, M_STONE, GC_ROOF)
	# Flat attic coping roofs over the projecting central risalit and four corner pavilions.
	var coping := GC_WALL.darkened(0.06)
	var flat_top := GC_ROOF.darkened(0.14)
	_ubox(ru0 + 0.22, mu0 - 0.22, 0.20, rvt - 0.22, y0, y0 + 0.82, coping, M_STONE, flat_top)
	_ubox(mu1 + 0.22, ru1 - 0.22, 0.20, rvt - 0.22, y0, y0 + 0.82, coping, M_STONE, flat_top)
	_ubox(mu0 + 0.15, mu1 - 0.15, 0.20, rvm - 0.22, y0, y0 + 0.72, coping, M_STONE, flat_top)
	# Four corner pavilion flat attic tops (each inset 0.22 m inside its attic parapet).
	_ubox(u_se + 0.22, -fhw - 0.22, fpb + 0.22, fpf - 0.22, y0, y0 + 0.82, coping, M_STONE, flat_top)
	_ubox(fhw + 0.22, u_nw - 0.22, fpb + 0.22, fpf - 0.22, y0, y0 + 0.82, coping, M_STONE, flat_top)
	_ubox(u_se + 0.22, cu0 - 0.22, vbp + 0.22, rpf - 0.22, y0, y0 + 0.82, coping, M_STONE, flat_top)
	_ubox(cu1 + 0.22, u_nw - 0.22, vbp + 0.22, rpf - 0.22, y0, y0 + 0.82, coping, M_STONE, flat_top)


# --- Instytut Techniki Cieplnej PW (Nowowiejska 21/25) ------------------------------------------
# Spec docs/landmarks/specs/instytut_techniki_cieplnej.md: 1950s socialist-realist block.
# Six-storey pale beige front block (24.5 m) on Nowowiejska with light stone rusticated ground
# floor, strict window grid, central stone portal with three wooden doors, plain frieze (no
# lettering) and broad front steps, two dark sloping canopies over side entrances, flat-roofed
# East and West back wings (16.0 m) with tall hall windows and roof monitors, and a low hall
# (6.0 m) with long parallel glass roof strips filling the courtyard between them.
# Window refit 2026-11-28 (F's photos): lean kit casements, heights from the LoD2 roofs.

const ITC_NAME := "Instytut Techniki Cieplnej"
const ITC_WALL := Color("#d8cfb9")         # pale beige render (spec)
const ITC_BASE := Color("#e6e1d4")         # light stone ground floor (spec)
const ITC_PORTAL := Color("#ece8de")       # tall stone portal (spec)
const ITC_TRIM := Color("#f1eee6")         # white frames, ledges and cornice (spec)
const ITC_ROOF := Color("#5d6266")         # dark grey flat roofs and industrial hall roof (3D Tiles)
const ITC_ROOF_WEST := Color("#787c80")    # slightly paler grey flat membrane on west back wing (3D Tiles)
const ITC_SKYLIGHT := Color("#62717b")     # dark grey-blue glass roof strips over the hall (3D Tiles, F's photo)
const ITC_FRAME := Color("#3f4448")        # dark steel skylight framing and roof monitors
const ITC_GLASS := Color("#4a5660")        # window glass (spec)
const ITC_DOOR := Color("#6b4a32")         # wooden doors (spec)
const ITC_CANOPY := Color("#3e4448")       # dark grey-glass canopies (spec)
const ITC_GLOW := Color("#ffd9a0")         # warm night portal glow (M_LAMP / M_PAVILION)
const ITC_GLASSES := [Color("#4a5660"), Color("#536068"), Color("#434e57"), Color("#59656c")]  # window glass tones
const ITC_FRONT_H := 24.5                  # front block roof (6 storeys; LoD2 roof level 25 m)
const ITC_GF_H := 5.0                      # stone ground floor
const ITC_UPPER_SILLS := [5.95, 9.90, 13.85, 17.80, 21.70]  # four 3.95 m office storeys and the top storey
const ITC_BACK_H := 16.0                   # back wings roof (LoD2 roof level 16 m, monitors to 18 m)
const ITC_HALL_H := 6.0                    # courtyard hall eaves (LoD2 roof levels 5 and 7 m)


## Finds Instytut Techniki Cieplnej's OSM outline and registers the `itc` site with a 0.5 m
## outward zone offset so the map's plain prisms under it are replaced cleanly.
func _find_itc() -> void:
	var raw := _landmark(ITC_NAME)
	if raw.size() < 3:
		push_error("itc: landmark outline '%s' is missing from centrum.json" % ITC_NAME)
		return
	var zone := _largest(Geometry2D.offset_polygon(raw, 0.5, Geometry2D.JOIN_MITER))
	if zone.size() < 3:
		zone = raw
	_add_site("itc", [zone])
	if not sites.is_empty() and sites[-1]["key"] == "itc":
		sites[-1]["raw"] = raw


## Builds Instytut Techniki Cieplnej from its mapped outline: six-storey pale beige front block
## on Nowowiejska with strict window grid, central stone portal with three wooden doors, plain
## frieze and broad steps, two dark sloping canopies over side entrances, lower four-storey back
## wings round an inner courtyard under low grey hipped roofs, and outline collision.
func _build_itc(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var m := _itc_frame(raw)
	if m.is_empty():
		return
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	_itc_set_frame(m)
	_itc_front_block(m, g)
	_itc_portal(m, g)
	_itc_canopies(m, g)
	_itc_back_wings(m, g)
	_collide(raw)
	_mode = M_STONE


## Restores ITC's main local frame (+u E->W along Nowowiejska, +v outward North).
func _itc_set_frame(m: Dictionary) -> void:
	_o = m["o"]
	_a = m["a"]
	_b = m["b"]
	kit_face(0.0)


## Derives ITC's local frame (+u along Nowowiejska E->W, +v outward North) and measures the front
## block, wider rear wings and recessed south wall directly from the 33-node OSM outline.
func _itc_frame(raw: PackedVector2Array) -> Dictionary:
	var poly := kit_ccw(raw)
	var n := poly.size()
	var want_n := Vector2(0.052, -0.999).normalized()
	var front_pts: Array[Vector2] = []
	for i in n:
		var a := poly[i]
		var b := poly[(i + 1) % n]
		if a.distance_to(b) > 20.0 and _out(poly, a, b).dot(want_n) > 0.90:
			front_pts.append(a)
			front_pts.append(b)
	if front_pts.size() < 2:
		return {}
	# Extreme West (smaller x) and East (larger x) ends of the Nowowiejska front run.
	var p_w := front_pts[0]
	var p_e := front_pts[0]
	for p in front_pts:
		if p.x < p_w.x:
			p_w = p
		if p.x > p_e.x:
			p_e = p
	var axis_a := (p_w - p_e).normalized()
	var out_b := Vector2(-axis_a.y, axis_a.x)
	var origin := (p_w + p_e) * 0.5
	_o = origin
	_a = axis_a
	_b = out_b
	var front_hw := p_w.distance_to(p_e) * 0.5
	var u_min := INF
	var u_max := -INF
	var v_min := INF
	var v_front_back := -15.35
	var south_rec_v := -74.70
	var rec_u0 := -13.80
	var rec_u1 := 13.75
	for p in poly:
		var l := _local(p)
		u_min = minf(u_min, l.x)
		u_max = maxf(u_max, l.x)
		v_min = minf(v_min, l.y)
		if l.y < -12.0 and l.y > -18.0 and absf(l.x) > front_hw - 1.0:
			v_front_back = minf(v_front_back, l.y)
	for i in n:
		var a := poly[i]
		var b := poly[(i + 1) % n]
		var ln := a.distance_to(b)
		var out := _out(poly, a, b)
		var ml := _local((a + b) * 0.5)
		if ln > 7.0 and out.dot(-out_b) > 0.90 and ml.y > v_min + 2.5 and ml.y < v_min + 7.5:
			south_rec_v = ml.y
	var cu0 := rec_u0
	var cu1 := rec_u1
	var cv0 := south_rec_v
	var cv1 := v_front_back
	return {
		"o": origin, "a": axis_a, "b": out_b,
		"front_hw": front_hw,
		"v_fb": v_front_back,
		"back_u_e": u_min, "back_u_w": u_max,
		"back_v_s": v_min,
		"south_rec_v": south_rec_v,
		"rec_u0": rec_u0, "rec_u1": rec_u1,
		"cu0": cu0, "cu1": cu1,
		"cv0": cv0, "cv1": cv1,
	}


## Draws horizontal stone cladding grooves (kit_bands) on ITC's ground-floor wall piers between
## window and door openings so grooves never overlap panes or portal surrounds.
func _itc_rusticate_piers(u0: float, u1: float, skips: Array, y0: float, y1: float) -> void:
	var cur := u0
	for sp: Vector2 in skips:
		if sp.x - cur > 0.35:
			kit_bands(cur + 0.08, sp.x - 0.08, y0, y1, 1.05, ITC_BASE)
		cur = maxf(cur, sp.y)
	if u1 - cur > 0.35:
		kit_bands(cur + 0.08, u1 - 0.08, y0, y1, 1.05, ITC_BASE)


## Builds ITC's six-storey Nowowiejska front block (0-24.5 m, the LoD2 roof is at 25 m): a light
## stone ground floor 5.0 m tall, four pale beige office storeys and a shorter top storey, 19 dressed
## bays in white cross casements (glass varied per window), shade under the cornice and over the
## ground-floor glass, dressed end faces and plain panes on the courtyard side.
func _itc_front_block(m: Dictionary, g: float) -> void:
	_itc_set_frame(m)
	var fhw: float = m["front_hw"]
	var v_fb: float = m["v_fb"]
	var cu0: float = m["cu0"]
	var cu1: float = m["cu1"]
	var out_n: Vector2 = m["b"]
	var a_w: Vector2 = m["a"]
	var none := Color(0, 0, 0, 0)
	var ring := kit_ccw(_urect(-fhw, fhw, v_fb, 0.0))
	var top := g + ITC_FRONT_H
	var gf := g + ITC_GF_H
	_prism(ring, g - 0.5, gf, ITC_BASE, none, M_STONE)
	_prism(ring, gf, top, ITC_WALL, ITC_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(ring, g + 8.90, 0.28, ITC_TRIM, 0.15)
	kit_cornice_ring(ring, top - 0.60, ITC_TRIM, 0.60, 0.55)
	# Low perimeter parapet and small rooftop plant boxes on the flat front block roof (3D Tiles).
	var pw := 0.45
	var para_h := 0.55
	_ubox(-fhw, fhw, -pw, 0.0, top, top + para_h, ITC_TRIM)
	_ubox(-fhw, fhw, v_fb, v_fb + pw, top, top + para_h, ITC_TRIM)
	_ubox(-fhw, -fhw + pw, v_fb + pw, -pw, top, top + para_h, ITC_TRIM)
	_ubox(fhw - pw, fhw, v_fb + pw, -pw, top, top + para_h, ITC_TRIM)
	for ux: float in [-21.0, -10.5, 0.0, 10.5, 21.0]:
		_lbox(ux, v_fb * 0.5, 2.2, 1.3, top, top + 0.90, ITC_BASE.darkened(0.08), M_STONE, ITC_ROOF.lightened(0.10))
	# Nowowiejska north front: 19 equal bays (Street View, F's aerial photo).
	var wf := kit_front_out(_w(-fhw, 0.0), _w(fhw, 0.0), out_n)
	var cu := wf * 0.5
	# Split ground-floor string course around the 12 m central portal so nothing z-fights.
	kit_ledge(0.0, cu - 6.08, gf - 0.06, 0.28, ITC_TRIM, 0.14)
	kit_ledge(cu + 6.08, wf, gf - 0.06, 0.28, ITC_TRIM, 0.14)
	kit_shade(0.0, wf, top - 0.60, 0.45, ITC_WALL)
	kit_shade(0.0, cu - 6.2, gf - 0.20, 0.30, ITC_BASE)
	kit_shade(cu + 6.2, wf, gf - 0.20, 0.30, ITC_BASE)
	var ones: Array = []
	for k in 19:
		ones.append(1.0)
	var bays := kit_rhythm(0.0, wf, ones)
	# Ground floor: skip the 3 portal bays (8, 9, 10) and the 2 side-door bays (3, 15).
	var gf_skip: Array = [3, 8, 9, 10, 15]
	for c in bays.size():
		if not gf_skip.has(c):
			kit_casement(bays[c], g + 1.45, 2.60, 0.62, ITC_TRIM, _itc_glass(c, 0), Bars.CROSS, true)
	# Four office storeys (3.95 m) and a shorter top storey with smaller windows.
	for r in ITC_UPPER_SILLS.size():
		var sy: float = g + float(ITC_UPPER_SILLS[r])
		var wh := 1.85 if r == ITC_UPPER_SILLS.size() - 1 else 2.30
		for c in bays.size():
			kit_casement(bays[c], sy, wh, 0.62, ITC_TRIM, _itc_glass(c, r + 1), Bars.CROSS, true)
	# Rustication grooves on ground-floor stone piers between openings and outside the portal.
	var band_skips: Array = []
	for k in bays.size():
		if k == 8 or k == 9 or k == 10:
			continue
		var hw_gap := 1.15 if (k == 3 or k == 15) else 0.96
		band_skips.append(Vector2(bays[k] - hw_gap, bays[k] + hw_gap))
	band_skips.append(Vector2(cu - 6.15, cu + 6.15))
	band_skips.sort_custom(func(x: Vector2, y: Vector2) -> bool: return x.x < y.x)
	_itc_rusticate_piers(0.10, wf - 0.10, band_skips, g + 1.25, gf - 0.45)
	# Save the exact side-entrance bay u-positions in front-block coordinates for the two canopies.
	m["canopy_u_e"] = -fhw + bays[3]
	m["canopy_u_w"] = -fhw + bays[15]
	_itc_set_frame(m)
	# East and West ends of the front block (4 bays): side faces, dressed windows without sills.
	for end_cfg: Array in [[-fhw, -a_w], [fhw, a_w]]:
		var eu: float = end_cfg[0]
		var out_e: Vector2 = end_cfg[1]
		var we := kit_front_out(_w(eu, v_fb), _w(eu, 0.0), out_e)
		var e_cols := kit_rhythm(0.0, we, [1.0, 1.0, 1.0, 1.0])
		kit_ledge(0.0, we, gf - 0.06, 0.28, ITC_TRIM, 0.14)
		kit_shade(0.0, we, top - 0.60, 0.45, ITC_WALL)
		for c in e_cols.size():
			kit_casement(e_cols[c], g + 1.45, 2.60, 0.62, ITC_TRIM, _itc_glass(c + 20, 0), Bars.CROSS, false)
			for r in ITC_UPPER_SILLS.size():
				var wh := 1.85 if r == ITC_UPPER_SILLS.size() - 1 else 2.30
				kit_casement(e_cols[c], g + float(ITC_UPPER_SILLS[r]), wh, 0.62, ITC_TRIM,
						_itc_glass(c + 20, r + 1), Bars.CROSS, false)
		_itc_set_frame(m)
	# Courtyard (south) face of the front block: plain panes where it shows over the low hall
	# (from 6 m) and over the 16 m back wings (top two storeys).
	var wc := kit_front_out(_w(cu0, v_fb), _w(cu1, v_fb), -out_n)
	var c_cols := _spread(1.2, wc - 1.2, 8)
	kit_panes(c_cols, [g + 9.90, g + 13.85], 1.30, 2.30, ITC_GLASS, 0.06)
	_itc_set_frame(m)
	var w_back_top := kit_front_out(_w(-fhw, v_fb), _w(fhw, v_fb), -out_n)
	var top_cols := _spread(1.4, w_back_top - 1.4, 18)
	kit_panes(top_cols, [g + 17.80, g + 21.70], 1.30, 2.10, ITC_GLASS, 0.06)
	_itc_set_frame(m)


## One of four close glass tones for the window in column c, row r: a stable hash, so the front
## does not read as one printed sheet.
func _itc_glass(c: int, r: int) -> Color:
	return ITC_GLASSES[absi(hash(Vector2i(c, r))) % ITC_GLASSES.size()]


## Builds ITC's central 12 m pale stone portal on Nowowiejska (0-7.5 m, 0.6 m proud): broad
## steps rising 1.2 m over 4 m across ~30 m of the front with flanking plinth terraces, four
## stone piers, three tall wooden double doors, warm night lanterns and transoms, and a plain
## stone frieze (no lettering).
func _itc_portal(m: Dictionary, g: float) -> void:
	_itc_set_frame(m)
	var fhw: float = m["front_hw"]
	var wf := kit_front_out(_w(-fhw, 0.0), _w(fhw, 0.0), m["b"])
	var cu := wf * 0.5
	var proj := 0.60
	var hw := 6.0
	# Main stone portal surround box and projecting cornice cap (frieze stays completely plain).
	_kbox(cu - hw, cu + hw, -0.15, proj, g - 0.5, g + 7.05, ITC_PORTAL)
	_kbox(cu - hw - 0.22, cu + hw + 0.22, -0.15, proj + 0.32, g + 7.05, g + 7.52, ITC_TRIM)
	# Broad entrance steps rising 1.2 m over 4.0 m across the front, flanked by stone terraces.
	var step_top := g + 1.20
	for k in 6:
		var run_d := 4.0 * float(6 - k) / 6.0
		_kbox(cu - 8.2, cu + 8.2, proj - 0.05, proj + run_d, g - 0.35 + k * 0.20,
				g + 0.20 * float(k + 1), ITC_BASE.darkened(0.10))
	for s: float in [-1.0, 1.0]:
		var t0 := cu + s * 8.2
		var t1 := cu + s * 15.0
		_kbox(minf(t0, t1), maxf(t0, t1), -0.05, 3.10, g - 0.35, step_top, ITC_BASE.darkened(0.06))
		_kbox(minf(t0, t1), maxf(t0, t1), 2.85, 3.15, step_top, step_top + 0.22, ITC_TRIM)
	# Portal face: four stone piers, three tall wooden doors, warm night lanterns and transoms.
	kit_face(proj)
	for pu: float in [cu - 4.95, cu - 1.65, cu + 1.65, cu + 4.95]:
		kit_pilaster(pu, step_top, g + 5.75, ITC_PORTAL.lightened(0.03), 0.96, 0.22)
		_kbox(pu - 0.09, pu + 0.09, proj + 0.22, proj + 0.34, g + 3.70, g + 4.25, ITC_GLOW, M_LAMP)
	for du: float in [cu - 3.30, cu, cu + 3.30]:
		kit_door(du, step_top, 3.70, 0.96, ITC_TRIM, ITC_DOOR, false)
		_kbox(du - 0.86, du + 0.86, proj + 0.04, proj + 0.09, step_top + 3.05, step_top + 3.60, ITC_GLOW, M_PAVILION)
	kit_face(0.0)
	_itc_set_frame(m)


## Builds ITC's two dark sloping glass canopies (~8 x 4 m at 4.0-5.0 m) on slender steel posts
## over the side entrances near the front's ends.
func _itc_canopies(m: Dictionary, g: float) -> void:
	_itc_set_frame(m)
	var fhw: float = m["front_hw"]
	var wf := kit_front_out(_w(-fhw, 0.0), _w(fhw, 0.0), m["b"])
	var post_col := ITC_ROOF.darkened(0.18)
	var c_top := ITC_CANOPY.lightened(0.04)
	var c_bot := ITC_CANOPY.darkened(0.16)
	var c_edge := ITC_CANOPY.darkened(0.08)
	var out_n := Vector3(_b.x, 0.0, _b.y)
	var along_n := Vector3(_a.x, 0.0, _a.y)
	for key: String in ["canopy_u_e", "canopy_u_w"]:
		var cu_c: float = float(m.get(key, 0.0)) + fhw
		cu_c = clampf(cu_c, 5.0, wf - 5.0)
		# Stone landing slab grounding the side entrance door and the two canopy steel posts.
		_kbox(cu_c - 3.5, cu_c + 3.5, -0.05, 3.20, g - 0.35, g + 0.16, ITC_BASE.darkened(0.08))
		# Side entrance wooden door centred beneath the canopy.
		kit_door(cu_c, g + 0.16, 3.30, 0.88, ITC_TRIM, ITC_DOOR, false)
		# Thin sloping canopy slab: 8.0 m wide x 4.0 m deep, rising from 4.05 m at wall to 4.95 m out.
		var u0 := cu_c - 4.0
		var u1 := cu_c + 4.0
		var v0 := -0.05
		var v1 := 4.05
		var yb0 := g + 4.05
		var yt0 := g + 4.20
		var yb1 := g + 4.85
		var yt1 := g + 5.00
		var p_fn := func(u: float, v: float, y: float) -> Vector3:
			var q := _w(u, v)
			return Vector3(q.x, y, q.y)
		var b00: Vector3 = p_fn.call(u0, v0, yb0)
		var b10: Vector3 = p_fn.call(u1, v0, yb0)
		var b11: Vector3 = p_fn.call(u1, v1, yb1)
		var b01: Vector3 = p_fn.call(u0, v1, yb1)
		var t00: Vector3 = p_fn.call(u0, v0, yt0)
		var t10: Vector3 = p_fn.call(u1, v0, yt0)
		var t11: Vector3 = p_fn.call(u1, v1, yt1)
		var t01: Vector3 = p_fn.call(u0, v1, yt1)
		var n_top := (t10 - t00).cross(t01 - t00).normalized()
		if n_top.y < 0.0:
			n_top = -n_top
		_mode = M_STONE
		_quad(t00, t10, t11, t01, n_top, c_top)
		_quad(b00, b01, b11, b10, -n_top, c_bot)
		_quad(b01, b11, t11, t01, out_n, c_edge)
		_quad(b00, b01, t01, t00, -along_n, c_edge)
		_quad(b11, b10, t10, t11, along_n, c_edge)
		# Two slender steel posts standing cleanly on the entrance landing slab.
		for du: float in [-2.3, 2.3]:
			_lbox(cu_c + du, 2.55, 0.11, 0.11, g + 0.14, g + 4.62, post_col, M_STONE)
	_itc_set_frame(m)


## Builds ITC's flat-roofed East and West back wings (0-16.0 m, LoD2 roofs at 16 m) with tall hall
## windows over a ground-floor row (F's aerial photos), raised roof monitors to 18 m with a ribbon
## of small windows along each side, and the low glazed hall (0-6.0 m) between them.
func _itc_back_wings(m: Dictionary, g: float) -> void:
	_itc_set_frame(m)
	var fhw: float = m["front_hw"]
	var v_fb: float = m["v_fb"]
	var u_e: float = m["back_u_e"]
	var u_w: float = m["back_u_w"]
	var v_s: float = m["back_v_s"]
	var rec_v: float = m["south_rec_v"]
	var rec_u0: float = m["rec_u0"]
	var rec_u1: float = m["rec_u1"]
	var out_n: Vector2 = m["b"]
	var a_w: Vector2 = m["a"]
	var none := Color(0, 0, 0, 0)
	var btop := g + ITC_BACK_H
	var plinth := g + 4.6
	# Two flat-roofed flanking back wings (East and West), tucked 0.25 m into the front block.
	var east_ring := kit_ccw(_lpoly([
		[u_e, v_fb], [-fhw - 0.05, v_fb], [-fhw - 0.05, v_fb + 0.25], [rec_u0, v_fb + 0.25],
		[rec_u0, v_s], [u_e, v_s],
	]))
	var west_ring := kit_ccw(_lpoly([
		[rec_u1, v_fb + 0.25], [fhw + 0.05, v_fb + 0.25], [fhw + 0.05, v_fb], [u_w, v_fb],
		[u_w, v_s], [rec_u1, v_s],
	]))
	_prism(east_ring, g - 0.5, plinth, ITC_BASE, none, M_STONE)
	_prism(east_ring, plinth, btop, ITC_WALL, ITC_ROOF, M_STONE, M_STONE)
	_prism(west_ring, g - 0.5, plinth, ITC_BASE, none, M_STONE)
	_prism(west_ring, plinth, btop, ITC_WALL, ITC_ROOF_WEST, M_STONE, M_STONE)
	# Perimeter parapets and the long raised roof monitors (3D Tiles top view, F's hall photo):
	# 2.0 m tall, a ribbon of small windows down both long sides.
	var pw := 0.45
	var para_h := 0.52
	for wing_cfg: Array in [[u_e, rec_u0, ITC_FRAME, ITC_ROOF.darkened(0.08)],
			[rec_u1, u_w, ITC_WALL.darkened(0.06), ITC_ROOF_WEST.lightened(0.08)]]:
		var wu0: float = wing_cfg[0]
		var wu1: float = wing_cfg[1]
		var mon_wall: Color = wing_cfg[2]
		var mon_top: Color = wing_cfg[3]
		_ubox(wu0, wu0 + pw, v_s, v_fb, btop, btop + para_h, ITC_TRIM)
		_ubox(wu1 - pw, wu1, v_s, v_fb, btop, btop + para_h, ITC_TRIM)
		_ubox(wu0 + pw, wu1 - pw, v_s, v_s + pw, btop, btop + para_h, ITC_TRIM)
		var mu := (wu0 + wu1) * 0.5
		var mv := (v_s + v_fb) * 0.5
		var mhv := (v_fb - v_s) * 0.38
		_lbox(mu, mv, 3.1, mhv, btop, btop + 2.0, mon_wall, M_STONE, mon_top)
		for side: float in [-1.0, 1.0]:
			var mw := kit_front_out(_w(mu + side * 3.1, mv - mhv), _w(mu + side * 3.1, mv + mhv), a_w * side)
			kit_panes(_spread(0.9, mw - 0.9, 16), [btop + 0.60], 1.15, 0.95, ITC_GLASS, 0.04)
			_itc_set_frame(m)
	# Outer faces (side faces, no sills: budget): a ground-floor row and tall hall windows
	# through two storeys above it.
	var outer_faces := [
		[_w(u_e, v_s), _w(u_e, v_fb), -a_w, 17],         # East flank
		[_w(u_w, v_s), _w(u_w, v_fb), a_w, 17],          # West flank
		[_w(u_e, v_s), _w(rec_u0, v_s), -out_n, 5],      # South-East end face
		[_w(rec_u1, v_s), _w(u_w, v_s), -out_n, 5],      # South-West end face
		[_w(rec_u0, v_s), _w(rec_u0, rec_v), a_w, 1],    # Short inner SE south return
		[_w(rec_u1, v_s), _w(rec_u1, rec_v), -a_w, 1],   # Short inner SW south return
	]
	for of: Array in outer_faces:
		var wo := kit_front_out(of[0], of[1], of[2])
		var ones: Array = []
		for k in int(of[3]):
			ones.append(1.0)
		var cols := kit_rhythm(0.0, wo, ones)
		kit_ledge(0.0, wo, plinth - 0.04, 0.24, ITC_TRIM, 0.13)
		kit_cornice(minf(0.50, wo * 0.15), wo - minf(0.50, wo * 0.15), btop - 0.45, ITC_TRIM, 0.45, 0.42)
		kit_shade(0.0, wo, btop - 0.45, 0.40, ITC_WALL)
		var hw := minf(0.80, wo * 0.3)
		for c in cols.size():
			kit_casement(cols[c], g + 1.10, 2.80, hw, ITC_TRIM, _itc_glass(c + 40, 0), Bars.MULLION, false)
			kit_casement(cols[c], g + 5.40, 8.40, hw, ITC_TRIM, _itc_glass(c + 40, 1), Bars.GRID, false)
		_itc_set_frame(m)
	# Short North-facing shoulders where the wider back wings step out past the front block.
	for sh: Array in [[u_e, -fhw], [fhw, u_w]]:
		var wsh := kit_front_out(_w(sh[0], v_fb), _w(sh[1], v_fb), out_n)
		kit_ledge(0.0, wsh, plinth - 0.04, 0.24, ITC_TRIM, 0.13)
		kit_cornice(0.45, wsh - 0.45, btop - 0.45, ITC_TRIM, 0.45, 0.42)
		_itc_set_frame(m)
	# Inner courtyard walls above the 6 m hall: plain tall panes in the wings' rhythm.
	for cf: Array in [[_w(rec_u0, rec_v), _w(rec_u0, v_fb), a_w], [_w(rec_u1, rec_v), _w(rec_u1, v_fb), -a_w]]:
		var wc := kit_front_out(cf[0], cf[1], cf[2])
		var cols := _spread(1.4, wc - 1.4, 14)
		kit_ledge(0.2, wc - 0.2, btop - 0.32, 0.32, ITC_TRIM, 0.24)
		kit_panes(cols, [g + 7.00], 1.50, 6.60, ITC_GLASS, 0.06)
		_itc_set_frame(m)
	_itc_hall(m, g)


## Builds ITC's low hall (0-6.0 m, LoD2 roof levels 5 and 7 m) filling the courtyard between the
## back wings: parallel pitched glass roof strips in dark grey-blue (3D Tiles top view), a
## penthouse box, and a glazed south gable wall in a dark steel grid toward the yard (F's photo).
func _itc_hall(m: Dictionary, g: float) -> void:
	_itc_set_frame(m)
	var rec_u0: float = m["rec_u0"]
	var rec_u1: float = m["rec_u1"]
	var rec_v: float = m["south_rec_v"]
	var v_fb: float = m["v_fb"]
	var out_n: Vector2 = m["b"]
	var htop := g + ITC_HALL_H
	var hall_ring := kit_ccw(_urect(rec_u0, rec_u1, rec_v, v_fb))
	_prism(hall_ring, g - 0.5, htop, ITC_WALL, ITC_ROOF, M_STONE, M_STONE)
	# Low parapet along the south edge of the hall roof.
	_ubox(rec_u0, rec_u1, rec_v, rec_v + 0.45, htop, htop + 0.48, ITC_TRIM)
	# Glazed south wall: seven tall gridded bays in dark steel across the yard end.
	var ws := kit_front_out(_w(rec_u0, rec_v), _w(rec_u1, rec_v), -out_n)
	kit_ledge(0.1, ws - 0.1, htop - 0.34, 0.34, ITC_TRIM, 0.22)
	kit_shade(0.1, ws - 0.1, htop - 0.34, 0.30, ITC_WALL)
	var g_cols := kit_rhythm(0.6, ws - 0.6, [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0])
	var g_hw := minf(1.55, (ws - 1.2) / 14.0 - 0.12)
	for c in g_cols.size():
		kit_casement(g_cols[c], g + 0.45, 4.85, g_hw, ITC_FRAME, _itc_glass(c + 60, 0), Bars.GRID, false)
	_itc_set_frame(m)
	# Seven long parallel glass roof strips running East-West across the hall.
	var su0 := rec_u0 + 1.20
	var su1 := rec_u1 - 1.20
	var n_strips := 7
	for k in n_strips:
		var cv := lerpf(rec_v + 5.6, rec_v + 35.6, float(k) / float(n_strips - 1))
		_itc_skylight_strip(su0, su1, cv, 1.62, htop, 1.50)
	# Raised plant penthouse in the northern half of the hall, flanked by two shorter strips.
	var cu := (rec_u0 + rec_u1) * 0.5
	var pent_v := rec_v + 41.6
	_lbox(cu, pent_v, 5.2, 3.8, htop, htop + 3.25, ITC_BASE.darkened(0.08), M_STONE, ITC_ROOF.lightened(0.06))
	_itc_skylight_strip(su0, cu - 6.0, pent_v, 1.48, htop, 1.30)
	_itc_skylight_strip(cu + 6.0, su1, pent_v, 1.48, htop, 1.30)
	# Two low plant units on the northern flat hall deck between the penthouse and the front block.
	for du: float in [-7.5, 7.5]:
		_lbox(cu + du, v_fb - 5.2, 2.8, 2.1, htop, htop + 1.15, ITC_FRAME.lightened(0.12), M_STONE, ITC_ROOF)


## Builds one pitched industrial skylight strip running East-West from u0 to u1 centred at cv,
## half-width hv, over a dark grey kerb at y0, rising `rise` m with glass #8fa3ad slopes and dark
## ridge/gable framing.
func _itc_skylight_strip(u0: float, u1: float, cv: float, hv: float, y0: float, rise: float) -> void:
	var kerb_h := 0.35
	var y_eave := y0 + kerb_h
	var y_top := y0 + rise
	_ubox(u0, u1, cv - hv, cv + hv, y0, y_eave, ITC_FRAME, M_STONE, ITC_ROOF)
	var at3 := func(u: float, v: float, y: float) -> Vector3:
		var p := _w(u, v)
		return Vector3(p.x, y, p.y)
	var p00: Vector3 = at3.call(u0, cv - hv, y_eave)
	var p10: Vector3 = at3.call(u1, cv - hv, y_eave)
	var p01: Vector3 = at3.call(u0, cv + hv, y_eave)
	var p11: Vector3 = at3.call(u1, cv + hv, y_eave)
	var r0: Vector3 = at3.call(u0, cv, y_top)
	var r1: Vector3 = at3.call(u1, cv, y_top)
	# Two smooth sloped glass planes (M_GLASS with roof UV = (-1,-1) so glass stays crisp #8fa3ad
	# without white diagonal shader lines, letting the parallel strips and dark ribs read cleanly).
	var keep := _mode
	_mode = M_GLASS
	var ns := (p10 - p00).cross(r0 - p00).normalized()
	if ns.y < 0.0:
		ns = -ns
	var nn := (p01 - p11).cross(r1 - p11).normalized()
	if nn.y < 0.0:
		nn = -nn
	_quad(p00, p10, r1, r0, ns, ITC_SKYLIGHT)
	_quad(p11, p01, r0, r1, nn, ITC_SKYLIGHT)
	# Dark grey gable end triangles and ridge cap beam.
	_mode = M_STONE
	var nw := Vector3(_a.x, 0.0, _a.y)
	_tri(p00, p01, r0, -nw, ITC_ROOF, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_tri(p10, p11, r1, nw, ITC_ROOF, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_beam(r0 + Vector3.UP * 0.04, r1 + Vector3.UP * 0.04, 0.14, ITC_FRAME)
	# Transverse dark framing ribs across the longer skylight strips.
	if u1 - u0 > 12.0:
		var n_ribs := 5
		for k in range(1, n_ribs):
			var u := lerpf(u0, u1, float(k) / float(n_ribs))
			var rp: Vector3 = at3.call(u, cv, y_top + 0.03)
			_beam(at3.call(u, cv - hv, y_eave + 0.03), rp, 0.09, ITC_FRAME)
			_beam(at3.call(u, cv + hv, y_eave + 0.03), rp, 0.09, ITC_FRAME)
	_mode = keep


# --- Centrala NBP, Świętokrzyska 11/21 (docs/landmarks/specs/nbp_centrala.md) ---

const NBP_CENTRALA_ORIGIN := Vector2(-674.9, -234.3)
const NBP_CENTRALA_AXIS := Vector2(0.943, -0.333)
# Sunlit Warecka ends and shaded stone and glass in the h000/h090 3D Tiles views.
const NBP_CENTRALA_WALL := Color("#f4f5f5")
const NBP_CENTRALA_BASE := Color("#cccdcb")
const NBP_CENTRALA_GLASS := Color("#575f66")
const NBP_CENTRALA_ROOF := Color("#c4c6c3")
const NBP_CENTRALA_HALL_GLASS := Color("#52636b")
const NBP_CENTRALA_COPING := Color("#858b89")
const NBP_CENTRALA_EAVE := 36.5
const NBP_CENTRALA_PLINTH := 15.1
const NBP_CENTRALA_STREET_BAYS := [-0.8, 1, -1.15, 1, 1, 1, -0.65, 1, 1, 1, -0.65, 1, 1, 1, -1.15, 1, -0.8]
const NBP_CENTRALA_OFFICE_ROWS := [2.3, 6.48, 10.66, 14.84, 19.02, 23.2, 27.38, 31.56]
const NBP_CENTRALA_STREET_ROWS := [16.9, 20.63, 24.36, 28.09, 31.82]


## The high U and the lower perimeter and court ranges share one street-aligned plan.
func _build_nbp_centrala(site: Dictionary) -> void:
	_o = NBP_CENTRALA_ORIGIN
	_a = NBP_CENTRALA_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	var north := _w(46.0, 0.0)
	_g = map.terrain_height(north.x, north.y)
	var outline: PackedVector2Array = site["zone"][0]
	var foot := _ground_under(outline) - 0.8
	_mode = M_STONE

	var offices := kit_ccw(_lpoly([
		[12.5, 4.3], [81.5, 4.3], [81.5, 127.5], [67.5, 127.5],
		[67.5, 14.2], [26.5, 14.2], [26.5, 127.5], [12.5, 127.5],
	]))
	_prism(offices, foot, _g + NBP_CENTRALA_EAVE, NBP_CENTRALA_WALL, NBP_CENTRALA_ROOF)
	_collide(offices)

	var plinth := kit_ccw(_lpoly([
		[0.9, 0.0], [94.0, 0.0], [94.0, 11.6], [81.35, 11.6],
		[81.35, 4.48], [12.65, 4.48], [12.65, 11.1], [0.9, 11.1],
	]))
	_prism(plinth, foot, _g + NBP_CENTRALA_PLINTH, NBP_CENTRALA_BASE, NBP_CENTRALA_ROOF)
	_collide(plinth)

	_nbp_centrala_solid(Rect2(26.35, 69.8, 41.3, 11.4), foot, 27.0, NBP_CENTRALA_WALL)
	_nbp_centrala_solid(Rect2(34.8, 63.5, 23.7, 6.45), foot, 8.4, NBP_CENTRALA_BASE)
	_nbp_centrala_solid(Rect2(34.6, 81.05, 24.2, 15.85), foot, 11.0, NBP_CENTRALA_WALL)
	_nbp_centrala_solid(Rect2(93.85, 0.0, 15.3, 133.5), foot, 15.2, NBP_CENTRALA_WALL)
	_nbp_centrala_solid(Rect2(10.4, 126.9, 71.9, 4.65), foot, 15.6, NBP_CENTRALA_BASE)
	_nbp_centrala_solid(Rect2(25.8, 120.8, 41.1, 6.25), foot, 15.35, NBP_CENTRALA_BASE)

	var links := [Rect2(0.7, 62.5, 11.95, 4.7), Rect2(81.35, 77.5, 12.65, 4.6)]
	for plan: Rect2 in links:
		var ring := _lrect(plan)
		_prism(ring, _g + 6.0, _g + 10.3, NBP_CENTRALA_BASE, NBP_CENTRALA_ROOF)
		_soffit(ring, _g + 6.0, NBP_CENTRALA_BASE)
		_collide_span(ring, _g + 6.0, _g + 10.3)

	_nbp_centrala_roof(offices)
	_nbp_centrala_street()
	_nbp_centrala_side_ranges(links, foot)
	_nbp_centrala_warecka()
	_nbp_centrala_courts()


## Grounded rectangular ranges use the same outline for masonry and car collision.
func _nbp_centrala_solid(plan: Rect2, foot: float, height: float, wall: Color) -> void:
	var ring := _lrect(plan)
	_prism(ring, foot, _g + height, wall, NBP_CENTRALA_ROOF)
	_collide(ring)


## Roof plant is grouped by range, with three circular housings in the smaller court.
func _nbp_centrala_roof(offices: PackedVector2Array) -> void:
	var deck := _g + NBP_CENTRALA_EAVE
	kit_ledge_ring(offices, deck - 0.42, 0.63, NBP_CENTRALA_COPING, 0.23)
	for plant: Vector4 in [
		Vector4(19.4, 17.0, 7.8, 10.0), Vector4(18.0, 111.0, 4.5, 14.4),
		Vector4(74.9, 47.0, 6.5, 18.4),
		Vector4(74.3, 113.9, 7.1, 12.0),
	]:
		_lbox(plant.x, plant.y, plant.z * 0.5, plant.w * 0.5, deck, deck + 1.25,
				NBP_CENTRALA_COPING, M_STONE, NBP_CENTRALA_ROOF.lightened(0.18))
	_ubox(30.0, 64.0, 73.0, 78.5, _g + 27.0, _g + 27.65, NBP_CENTRALA_COPING)
	_ubox(99.5, 102.4, 12.0, 113.0, _g + 15.2, _g + 15.6, NBP_CENTRALA_ROOF.lightened(0.18))
	for u: float in [39.9, 46.7, 53.5]:
		_prism(_circle(_w(u, 88.0), 2.15, 8), _g + 11.0, _g + 11.55,
				NBP_CENTRALA_COPING, NBP_CENTRALA_HALL_GLASS)


## Convert a street-aligned plan point after a kit front has changed the drawing frame.
func _nbp_centrala_at(u: float, v: float) -> Vector2:
	var axis := NBP_CENTRALA_AXIS.normalized()
	return NBP_CENTRALA_ORIGIN + axis * u + Vector2(-axis.y, axis.x) * v


## The close-set attic lights and regular court runs use the shared punched-window skin.
## Each span is mapped to whole bays and storeys of its 3.2 m by 2.95 m repeat.
func _nbp_centrala_punched_band(u0: float, u1: float, y0: float, y1: float,
		bays: int, floors: int, wall := NBP_CENTRALA_WALL) -> void:
	var left := _w(u0, 0.055)
	var right := _w(u1, 0.055)
	var uv_width := 3.2 * bays
	var uv_height := 2.95 * floors
	var keep := _mode
	_mode = M_SKIN + float(S_PUNCHED) / 16.0
	_quad(Vector3(left.x, _g + y0, left.y), Vector3(right.x, _g + y0, right.y),
			Vector3(right.x, _g + y1, right.y), Vector3(left.x, _g + y1, left.y),
			Vector3(_b.x, 0.0, _b.y), wall,
			Vector2.ZERO, Vector2(uv_width, 0.0), Vector2(uv_width, uv_height), Vector2(0.0, uv_height),
			uv_height)
	_mode = keep


## Three-bay panels alternate punched openings and triple portals along Świętokrzyska.
func _nbp_centrala_street() -> void:
	var width := kit_front(_nbp_centrala_at(94.0, 0.0), _nbp_centrala_at(0.9, 0.0))
	var rhythm: Array = []
	rhythm.resize(21)
	rhythm.fill(1.0)
	var bays := kit_rhythm(0.8, width - 0.8, rhythm)
	var trim := NBP_CENTRALA_BASE.lerp(NBP_CENTRALA_WALL, 0.38)
	kit_ledge(0.1, width - 0.1, _g - 0.7, 1.26, NBP_CENTRALA_BASE.darkened(0.14), 0.11)
	kit_cornice(0.56, width - 0.56, _g + 14.72, trim, 0.42, 0.26)
	kit_shade(0.12, width - 0.12, _g + 14.3, 0.19, NBP_CENTRALA_BASE)
	kit_joints(0.2, width - 0.2, _g + 8.65, _g + 9.15, width, 0.25, NBP_CENTRALA_BASE)
	kit_flat(width)
	for group in 7:
		var first := group * 3
		var middle := bays[first + 1]
		var has_portal := group % 2 == 0
		for index in range(first, first + 3):
			var u := bays[index]
			kit_tenement_window(u, _g + 9.55, 3.08, 0.74, NBP_CENTRALA_WALL, trim,
					Head.NONE, NBP_CENTRALA_GLASS, Bars.TEE)
			if not has_portal or index != first + 1:
				kit_panes([u], [_g + 5.52], 1.2, 1.72, NBP_CENTRALA_GLASS)
		if has_portal:
			kit_gateway(middle, _g - 0.25, 5.45, 1.89, trim)
			for side: int in [-1, 1]:
				kit_gateway(bays[first + 1 + side], _g - 0.25, 3.35, 0.86, NBP_CENTRALA_BASE, false)
			if group == 2 or group == 4:
				_kquad(middle - 1.36, middle + 1.36, _g + 0.65, _g + 4.26, 0.108,
						NBP_CENTRALA_GLASS, M_PAVILION)
				_kquad(middle - 0.08, middle + 0.08, _g + 0.65, _g + 4.26, 0.137, NBP_CENTRALA_COPING)
		else:
			kit_panes(bays.slice(first, first + 3), [_g + 1.23], 1.17, 1.68, NBP_CENTRALA_GLASS)
		if group < 6:
			var pier := (bays[first + 2] + bays[first + 3]) * 0.5
			kit_lesenes(pier - 0.39, pier + 0.39, _g + 0.65, _g + 8.55, 1, trim, 0.78)
			kit_lesenes(pier - 0.39, pier + 0.39, _g + 9.2, _g + 14.02, 1, trim, 0.78)

	width = kit_front(_nbp_centrala_at(81.5, 4.3), _nbp_centrala_at(12.5, 4.3))
	kit_flat(width)
	bays = kit_rhythm(0.4, width - 0.4, NBP_CENTRALA_STREET_BAYS)
	for sill: float in NBP_CENTRALA_STREET_ROWS:
		for u in bays:
			var y := _g + sill
			_kquad(u - 1.09, u + 1.09, y, y + 2.4, 0.055, NBP_CENTRALA_GLASS, _lit_flat(u, y))
	_nbp_centrala_punched_band(0.64, width - 0.64, 34.8, 36.06, 43, 1)
	kit_shade(0.12, width - 0.12, _g + 34.8, 0.18, NBP_CENTRALA_WALL)
	for pier: float in [14.5, 27.8, 41.2, 54.5]:
		kit_lesenes(pier - 0.42, pier + 0.42, _g + 15.25, _g + 34.55, 1,
				NBP_CENTRALA_WALL.darkened(0.05), 0.84)

	# Low end returns and the north gates at the ends of the service slots.
	for face: Array in [
		[Vector2(0.9, 0.0), Vector2(0.9, 11.1), false],
		[Vector2(0.9, 11.1), Vector2(12.5, 11.1), true],
		[Vector2(81.5, 11.6), Vector2(93.85, 11.6), true],
	]:
		var start: Vector2 = face[0]
		var end: Vector2 = face[1]
		width = kit_front(_nbp_centrala_at(start.x, start.y), _nbp_centrala_at(end.x, end.y))
		bays = kit_rhythm(0.55, width - 0.55, [1, 1, 1])
		kit_panes(bays, [_g + 10.05], 1.25, 2.05, NBP_CENTRALA_GLASS)
		if face[2]:
			kit_panes([bays[0], bays[2]], [_g + 6.2], 1.25, 2.05, NBP_CENTRALA_GLASS)
			kit_gateway(width * 0.5, _g + 0.15, 5.1, 1.65, trim)
		else:
			kit_panes(bays, [_g + 1.4, _g + 6.2], 1.25, 1.76, NBP_CENTRALA_GLASS)


## Continuous eight-storey office grids on either side, from the slots up to the attic lights.
func _nbp_centrala_side_ranges(links: Array, foot: float) -> void:
	var west_rhythm: Array = [-0.48]
	for group in 11:
		west_rhythm.append_array([1, 1, 1, -0.46 if group < 10 else -0.65])
	var east_rhythm: Array = [-0.45, 1, 1, 1, -0.65]
	for bay in 32:
		east_rhythm.append(1)
	east_rhythm.append_array([-0.8, 1, 1, 1, -0.65])
	var rows := NBP_CENTRALA_OFFICE_ROWS.map(func(sill: float) -> float: return _g + sill)
	for face: Array in [
		[Vector2(12.5, 4.3), Vector2(12.5, 127.5), west_rhythm, 69],
		[Vector2(81.5, 127.5), Vector2(81.5, 4.3), east_rhythm, 72],
	]:
		var start: Vector2 = face[0]
		var end: Vector2 = face[1]
		var width := kit_front(_nbp_centrala_at(start.x, start.y), _nbp_centrala_at(end.x, end.y))
		_kquad(0.05, width - 0.05, foot, _g + 8.95, 0.025, NBP_CENTRALA_BASE)
		var bays := kit_rhythm(0.55, width - 0.55, face[2])
		kit_panes(bays, rows, 1.67, 2.2, NBP_CENTRALA_GLASS, 0.06)
		if start.x == 12.5:
			# The branch-side slot falls several metres below the main entrance.
			var service_sill := maxf(foot + 0.12, _g - 2.3)
			kit_panes(bays.slice(3, 30), [service_sill], 1.36, 1.15, NBP_CENTRALA_GLASS, 0.06)
		_nbp_centrala_punched_band(0.65, width - 0.65, 34.8, 36.06, face[3], 1)
		kit_shade(0.12, width - 0.12, _g + 34.8, 0.18, NBP_CENTRALA_WALL)

	_nbp_centrala_annex(foot)
	for link: Rect2 in links:
		for v: float in [link.position.y, link.end.y]:
			var from_u := link.end.x if v == link.position.y else link.position.x
			var to_u := link.position.x if v == link.position.y else link.end.x
			var width := kit_front(_nbp_centrala_at(from_u, v), _nbp_centrala_at(to_u, v))
			kit_ribbon(0.34, width - 0.34, _g + 7.03, 2.25, 2.05, NBP_CENTRALA_WALL, NBP_CENTRALA_GLASS)


## The low garden wing has three rows on the garden, service slot and two short ends.
func _nbp_centrala_annex(foot: float) -> void:
	var garden_rhythm: Array = []
	garden_rhythm.resize(38)
	garden_rhythm.fill(1)
	for face: Array in [
		[Vector2(109.15, 133.5), Vector2(109.15, 0.0), garden_rhythm],
		[Vector2(109.15, 0.0), Vector2(94.0, 0.0), [1, 1, 1, 1, 1]],
		[Vector2(93.85, 133.5), Vector2(109.15, 133.5), [1, 1, 1, 1, 1]],
	]:
		var start: Vector2 = face[0]
		var end: Vector2 = face[1]
		var width := kit_front(_nbp_centrala_at(start.x, start.y), _nbp_centrala_at(end.x, end.y))
		var bays := kit_rhythm(0.6, width - 0.6, face[2])
		kit_panes(bays, [_g + 1.72, _g + 11.0], 1.63, 2.16, NBP_CENTRALA_GLASS)
		kit_panes(bays, [_g + 6.24], 1.82, 1.48, NBP_CENTRALA_GLASS)
		kit_shade(0.12, width - 0.12, _g + 8.05, 0.29, NBP_CENTRALA_WALL)
		kit_ledge(0.12, width - 0.12, _g + 8.05, 0.32, NBP_CENTRALA_BASE)
		_kquad(0.05, width - 0.05, foot, _g + 0.83, 0.025, NBP_CENTRALA_BASE)
		_nbp_centrala_punched_band(0.6, width - 0.6, -0.34, 0.83, face[2].size(), 1, NBP_CENTRALA_BASE)

	var width := kit_front(_nbp_centrala_at(93.85, 11.6), _nbp_centrala_at(93.85, 133.5))
	_nbp_centrala_punched_band(0.65, width - 0.65, 0.35, 4.9, 35, 1)
	_nbp_centrala_punched_band(0.65, width - 0.65, 5.3, 8.05, 35, 1)
	_nbp_centrala_punched_band(0.65, width - 0.65, 9.65, 14.2, 35, 1)


## Each tall Warecka end has a single stack of stair lights above the three-storey return.
func _nbp_centrala_warecka() -> void:
	for u: float in [12.5, 67.5]:
		var width := kit_front(_nbp_centrala_at(u, 127.5), _nbp_centrala_at(u + 14.0, 127.5))
		kit_casements([width * 0.5], [_g + 16.9, _g + 20.55, _g + 24.2, _g + 27.85, _g + 31.5],
				2.53, 1.04, NBP_CENTRALA_BASE, NBP_CENTRALA_GLASS, Bars.NONE, false)
		kit_shade(0.12, width - 0.12, _g + 34.8, 0.18, NBP_CENTRALA_WALL)
	var width := kit_front(_nbp_centrala_at(10.4, 131.55), _nbp_centrala_at(82.3, 131.55))
	var bays := kit_rhythm(0.7, width - 0.7, [1, 1, 1, 1, 1, 1, 1, 1, -0.65, 1, 1, 1, 1, 1, 1, 1, 1])
	kit_panes(bays, [_g + 2.18, _g + 6.3, _g + 10.42], 2.85, 2.22, NBP_CENTRALA_GLASS)
	kit_ledge(0.15, width - 0.15, _g + 14.8, 0.5, NBP_CENTRALA_COPING, 0.24)
	for face: Array in [
		[Vector2(10.4, 126.9), Vector2(10.4, 131.55)],
		[Vector2(82.3, 131.55), Vector2(82.3, 126.9)],
	]:
		var start: Vector2 = face[0]
		var end: Vector2 = face[1]
		width = kit_front(_nbp_centrala_at(start.x, start.y), _nbp_centrala_at(end.x, end.y))
		kit_panes([width * 0.5], [_g + 2.18, _g + 6.3, _g + 10.42], 2.0, 2.15, NBP_CENTRALA_GLASS)

	width = kit_front(_nbp_centrala_at(66.9, 120.8), _nbp_centrala_at(26.5, 120.8))
	_nbp_centrala_punched_band(0.65, width - 0.65, 0.91, 13.27, 10, 3)


## The long court elevations share the full eight-storey datum and a row of attic lights.
func _nbp_centrala_courts() -> void:
	for face: Array in [
		[Vector2(26.5, 127.5), Vector2(26.5, 14.2), [[1.4, 4.75, 1], [8.5, 45.5, 11], [57.9, 111.7, 17]]],
		[Vector2(67.5, 14.2), Vector2(67.5, 127.5), [[1.4, 54.6, 17], [67.8, 102.1, 11], [105.5, 112.6, 3]]],
	]:
		var start: Vector2 = face[0]
		var end: Vector2 = face[1]
		var width := kit_front(_nbp_centrala_at(start.x, start.y), _nbp_centrala_at(end.x, end.y))
		for run: Array in face[2]:
			_nbp_centrala_punched_band(run[0], run[1], 1.05, 34.49, run[2], 8)
		_nbp_centrala_punched_band(0.65, width - 0.65, 34.8, 36.06, 66, 1)
		kit_shade(0.12, width - 0.12, _g + 34.8, 0.18, NBP_CENTRALA_WALL)
		var divider: float = 51.0 if start.x == 26.5 else 61.5
		kit_panes([divider], [_g + 27.38, _g + 31.56], 1.68, 2.1, NBP_CENTRALA_GLASS)

	var width := kit_front(_nbp_centrala_at(26.5, 14.2), _nbp_centrala_at(67.5, 14.2))
	var bays := kit_rhythm(0.7, width - 0.7, [1, 1, 1, -0.55, 1, 1, 1, -0.55, 1, 1, 1])
	var rows := NBP_CENTRALA_OFFICE_ROWS.map(func(sill: float) -> float: return _g + sill)
	kit_panes(bays, rows.slice(1, 3), 1.8, 2.14, NBP_CENTRALA_GLASS)
	var half_bay := (bays[1] - bays[0]) * 0.5
	for group in 3:
		var first := group * 3
		_nbp_centrala_punched_band(bays[first] - half_bay, bays[first + 2] + half_bay,
				13.59, 34.49, 3, 5)
	for i in bays.size():
		if i == 1 or i == 7:
			kit_gateway(bays[i], _g + 0.15, 4.52, 1.53, NBP_CENTRALA_BASE)
		else:
			kit_panes([bays[i]], [rows[0]], 1.8, 2.14, NBP_CENTRALA_GLASS)
	_nbp_centrala_punched_band(0.65, width - 0.65, 34.8, 36.06, 24, 1)

	# The canopy and the hall mask the middle bays on the lower floors of the divider.
	for side: int in [-1, 1]:
		var v := 69.8 if side < 0 else 81.2
		var from_u := 67.5 if side < 0 else 26.5
		var to_u := 26.5 if side < 0 else 67.5
		width = kit_front(_nbp_centrala_at(from_u, v), _nbp_centrala_at(to_u, v))
		var divider_bays := _spread(0.65, width - 0.65, 14)
		_nbp_centrala_punched_band(0.65, width - 0.65, 12.935, 25.085, 14, 3)
		kit_panes(divider_bays.slice(0, 3) + divider_bays.slice(11), [_g + 2.0, _g + 6.05, _g + 10.1],
				1.63, 2.03, NBP_CENTRALA_GLASS)
		var exposed_y := 10.1 if side < 0 else 11.08
		kit_panes(divider_bays.slice(3, 11), [_g + exposed_y], 1.63, 12.13 - exposed_y, NBP_CENTRALA_GLASS)

	width = kit_front(_nbp_centrala_at(34.6, 96.9), _nbp_centrala_at(58.8, 96.9))
	kit_panes(_spread(1.7, width - 1.7, 3), [_g + 4.15], 1.65, 3.1, NBP_CENTRALA_GLASS)

	width = kit_front(_nbp_centrala_at(58.5, 63.5), _nbp_centrala_at(34.8, 63.5))
	kit_panes(_spread(1.25, width - 1.25, 5), [_g + 3.35], 1.8, 2.66, NBP_CENTRALA_GLASS)


# --- Ministerstwo Aktywów Państwowych (docs/landmarks/specs/min_aktywow.md) ---------------------

const AKTYWA_ORIGIN := Vector2(-418.8, 582.2)
const AKTYWA_AXIS := Vector2(0.9550, -0.2966)
# The shallow pier offsets are facade detail. The deeper north and south breaks are in the plan.
const AKTYWA_PLAN := [
	[0.0, 0.0], [13.8, 0.0], [13.8, 1.6], [41.7, 1.6], [41.7, 0.0], [55.5, 0.0],
	[55.5, 79.6], [41.7, 79.6], [41.7, 75.0], [14.3, 75.0], [14.3, 79.6], [0.0, 79.6],
]
const AKTYWA_COURT := Rect2(14.4, 16.4, 27.6, 47.0)
const AKTYWA_ATTIC := Rect2(4.9, 4.6, 45.7, 67.3)
const AKTYWA_WALL := Color("#c5bfb1")
const AKTYWA_BASE := Color("#82796f")
const AKTYWA_ROOF := Color("#535760")
const AKTYWA_COPING := Color("#d18f86")
const AKTYWA_FRAME := Color("#e5e4da")
const AKTYWA_GLASS := Color("#5d6d77")
const AKTYWA_EAVE := 26.5
const AKTYWA_TOP := 29.1
const AKTYWA_PLINTH := 3.8
const AKTYWA_LONG_BAYS := [
	1, 1, 1, 1, 1, 1, 1, -0.45, 1, 1, 1, 1, 1, 1, 1, -0.45, 1, 1, 1, 1, 1, 1, 1,
]
const AKTYWA_END_BAYS := [1, 1, 1, 1]
const AKTYWA_CENTRE_BAYS := [1, 1, 1, 1, 1, 1, 1, 1]


func _build_min_aktywow(site: Dictionary) -> void:
	kit_front(AKTYWA_ORIGIN, AKTYWA_ORIGIN + AKTYWA_AXIS)
	_mode = M_STONE
	var grade := _w(0.0, 39.8)
	_g = map.terrain_height(grade.x, grade.y)
	var foot := _ground_under(site["zone"][0]) - 0.65
	var ring := _lpoly(AKTYWA_PLAN)
	var court := _lrect(AKTYWA_COURT)
	var attic := _lrect(AKTYWA_ATTIC)
	var eave := _g + AKTYWA_EAVE
	var top := _g + AKTYWA_TOP

	var prior_flood := _flood
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		_flood = false
		if i == 8:
			kit_flood(FLOOD_CREAM)  # The recessed Wspólna public front.
		_wall(a, b, foot, _g + AKTYWA_PLINTH, out, AKTYWA_BASE)
		_wall(a, b, _g + AKTYWA_PLINTH, eave - 0.24, out, AKTYWA_WALL)
		_flood = false
		_wall(a, b, eave - 0.24, eave, out, AKTYWA_COPING)
	_flood = prior_flood
	_prism(attic, eave, top, AKTYWA_WALL.darkened(0.10), Color.TRANSPARENT)
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		var inward := -_out(court, a, b)
		_wall(a, b, foot, top - 0.24, inward, AKTYWA_WALL)
		_wall(a, b, top - 0.24, top, inward, AKTYWA_COPING)

	_aktywa_roof(ring, court, attic)
	_aktywa_service()
	# Collision boxes tile the solid ranges, including the two pairs of returns.
	var court_end := AKTYWA_COURT.end
	for plan: Rect2 in [
		Rect2(0.0, 1.6, 55.5, AKTYWA_COURT.position.y - 1.6),
		Rect2(0.0, AKTYWA_COURT.position.y, AKTYWA_COURT.position.x, AKTYWA_COURT.size.y),
		Rect2(court_end.x, AKTYWA_COURT.position.y, 55.5 - court_end.x, AKTYWA_COURT.size.y),
		Rect2(0.0, court_end.y, 55.5, 75.0 - court_end.y),
		Rect2(0.0, 0.0, 13.8, 1.6), Rect2(41.7, 0.0, 13.8, 1.6),
		Rect2(0.0, 75.0, 14.3, 4.6), Rect2(41.7, 75.0, 13.8, 4.6),
	]:
		_collide_span(_lrect(plan), foot, eave)
	_aktywa_elevations(ring, court, attic)


func _aktywa_roof(ring: PackedVector2Array, court: PackedVector2Array, attic: PackedVector2Array) -> void:
	var eave := _g + AKTYWA_EAVE
	var top := _g + AKTYWA_TOP
	var outer_flashing := _ring_out(ring, -0.82)
	var inner_flashing := _ring_out(court, 0.62)
	_cap_holes(outer_flashing, [attic], eave, AKTYWA_ROOF)
	_strip(outer_flashing, ring, eave, AKTYWA_COPING)
	_cap_holes(attic, [inner_flashing], top, AKTYWA_ROOF.lightened(0.05))
	_strip(court, inner_flashing, top, AKTYWA_COPING)
	# The upper roof's low seam wraps three sides and stops at the north plant bar.
	var seam := _lpoly([[8.0, 13.0], [8.0, 68.8], [47.8, 68.8], [47.8, 13.0],
		[47.4, 13.0], [47.4, 68.4], [8.4, 68.4], [8.4, 13.0]])
	_prism(seam, top, top + 0.12, AKTYWA_ROOF, AKTYWA_COPING.darkened(0.08))
	_lbox(44.7, 10.5, 4.2, 2.65, top, top + 3.2,
			AKTYWA_WALL.darkened(0.10), M_STONE, AKTYWA_ROOF.lightened(0.17))
	_lbox(46.2, 14.5, 0.55, 0.67, top, top + 1.8, AKTYWA_WALL.darkened(0.17))
	var vent := AKTYWA_ROOF.lightened(0.34)
	for u: float in [15.7, 20.8, 25.9, 31.0, 36.1]:
		_lbox(u, 8.0, 0.67, 0.40, top, top + 0.36, vent)
		_lbox(u + 0.46, 10.6, 0.61, 0.40, top, top + 0.36, vent)
	var yard := _wl(AKTYWA_COURT.get_center())
	_cap(court, map.terrain_height(yard.x, yard.y) + 0.16, Color("#62656b"))


## The red service deck sits over a low retaining wall, stepped in beside the grey lane.
func _aktywa_service() -> void:
	var deck := _lpoly([
		[55.5, 12.0], [61.2, 12.0], [61.2, 53.0], [59.3, 53.0],
		[59.3, 66.0], [61.2, 66.0], [61.2, 75.0], [55.5, 75.0],
	])
	var low := _ground_under(deck) - 0.5
	var centre := _wl(Vector2(60.0, 40.0))
	var high: float = map.terrain_height(centre.x, centre.y) + 0.8
	_prism(deck, low, high, AKTYWA_BASE, Color("#9c6663"))
	for plan: Rect2 in [
		Rect2(55.5, 12.0, 5.7, 41.0), Rect2(55.5, 53.0, 3.8, 13.0), Rect2(55.5, 66.0, 5.7, 9.0),
	]:
		_collide_span(_lrect(plan), low, high)


## The public fronts keep all of their bays. Plain panes carry the sheltered elevations.
func _aktywa_elevations(ring: PackedVector2Array, court: PackedVector2Array, attic: PackedVector2Array) -> void:
	var office := [_g + 4.65, _g + 8.20, _g + 11.75, _g + 15.30, _g + 18.85, _g + 22.40]
	for i: int in [0, 2, 4, 6, 8, 10, 11]:
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var w := kit_front_out(a, b, _out(ring, a, b))
		_aktywa_street(i, w, office)

	var east_out := _out(ring, ring[5], ring[6])
	var east_w := kit_front_out(ring[5], ring[6], east_out)
	kit_night("public_dark", AKTYWA_EAVE)
	var east_bays := kit_rhythm(0.47, east_w - 0.47, AKTYWA_LONG_BAYS)
	var service_cols: Array[float] = []
	for i in range(0, east_bays.size(), 2):
		service_cols.append(east_bays[i])
	kit_panes(service_cols, office, 2.02, 2.16, AKTYWA_GLASS)

	var court_counts := [2, 4, 2, 4]
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		var w := kit_front_out(a, b, -_out(court, a, b))
		kit_night("public_dark", AKTYWA_TOP)
		kit_panes(_spread(1.0, w - 1.0, court_counts[i]), [office[3], office[5]],
				1.55, 2.13, AKTYWA_GLASS)

	for i in attic.size():
		var a := attic[i]
		var b := attic[(i + 1) % attic.size()]
		var w := kit_front_out(a, b, _out(attic, a, b))
		kit_night("public_dark", AKTYWA_TOP)
		var rhythm := [1, 0.8, 1] if i % 2 == 0 else [1, 0.85, 1, -0.55, 1, 1, 0.85, 1]
		var cols := kit_rhythm(1.25, w - 1.25, rhythm)
		kit_casements(cols, [_g + 27.08], 1.18, 0.59, AKTYWA_FRAME, AKTYWA_GLASS, Bars.NONE, false)


func _aktywa_street(edge: int, w: float, office: Array) -> void:
	kit_night("public_dark", AKTYWA_EAVE)
	var centre := edge in [2, 8]
	var krucza := edge == 11
	var rhythm := AKTYWA_LONG_BAYS if krucza else (AKTYWA_CENTRE_BAYS if centre else AKTYWA_END_BAYS)
	var cols := kit_rhythm(0.47, w - 0.47, rhythm)
	var half := 1.12 if krucza else 0.92
	kit_casements(cols, office.slice(1), 2.36, half, AKTYWA_FRAME, AKTYWA_GLASS, Bars.NONE, false)
	for i in cols.size():
		var dressed := (krucza and i >= 7 and i <= 13) or (edge == 8 and i >= 1 and i <= 5)
		kit_casement(cols[i], office[0], 2.36, half, AKTYWA_FRAME, AKTYWA_GLASS,
				Bars.MULLION if dressed else Bars.NONE, dressed)
	var door := w * 0.5
	var ground_cols: Array[float] = []
	for u: float in cols:
		if not centre or absf(u - door) > 2.45:
			ground_cols.append(u)
	kit_casements(ground_cols, [_g + 0.77], 1.95, half * 0.80, AKTYWA_FRAME, AKTYWA_GLASS,
			Bars.NONE, false)
	var pier := AKTYWA_BASE.lightened(0.26)
	kit_lesenes(0.12, w - 0.12, _g + 4.02, _g + 26.00, 2, pier, 0.25)
	if krucza:
		for before: int in [6, 13]:
			var u := (cols[before] + cols[before + 1]) * 0.5
			kit_lesenes(u - 0.24, u + 0.24, _g + 4.02, _g + 26.00, 1, pier, 0.47)
	kit_shade(0.05, w - 0.05, _g + 3.77, 0.19, AKTYWA_BASE)
	kit_shade(0.05, w - 0.05, _g + 26.18, 0.17, AKTYWA_WALL)
	if krucza or edge == 8:
		kit_face(0.026)
		for row: float in office.slice(1):
			kit_shade(0.08, w - 0.08, row - 0.23, 0.17, AKTYWA_WALL.lightened(0.19))
		kit_face(0.0)
	if centre:
		_aktywa_entry(door, edge == 8)


## The south vestibule glows through the night. Żurawia has a smaller employee portal.
func _aktywa_entry(u: float, public_entry: bool) -> void:
	var half := 1.48 if public_entry else 1.07
	kit_face(0.035)
	kit_gateway(u, _g + 0.10, 2.83, half, AKTYWA_BASE.lightened(0.23), false)
	if public_entry:
		kit_lobby(u - half + 0.12, u + half - 0.12, 2.88, Color("#b49a7d"))
	kit_face(0.0)
	if not public_entry:
		return
	kit_canopy(u, _g + 3.31, 2.60, 1.14, AKTYWA_BASE, AKTYWA_BASE)
	for y: float in [_g + 2.11, _g + 2.43, _g + 2.75]:
		_kquad(u + 3.22, u + 3.80, y, y + 0.23, 0.062, Color("#a1383b"))
	var bracket := _w(u + 3.50, 0.0)
	var hoist := _w(u + 3.50, 0.73)
	var fly := _w(u + 4.47, 1.08)
	var y := _g + 4.08
	_beam(Vector3(bracket.x, y - 0.35, bracket.y), Vector3(hoist.x, y, hoist.y), 0.048, AKTYWA_FRAME, false)
	var normal := (fly - hoist).orthogonal().normalized()
	for out: Vector2 in [normal, -normal]:
		_wall(hoist, fly, y - 0.30, y, out, AKTYWA_FRAME)
		_wall(hoist, fly, y - 0.60, y - 0.30, out, Color("#b5293e"))


# --- Ethos, Plac Trzech Krzyży (docs/landmarks/specs/ethos.md) ---

const ETHOS_OUTER := [
	Vector2(-93.7, 477.8), Vector2(-91.0, 474.5), Vector2(-86.7, 472.0),
	Vector2(-81.7, 470.8), Vector2(-76.5, 471.2), Vector2(-70.7, 474.4),
	Vector2(-67.0, 471.7), Vector2(-44.8, 470.1), Vector2(-43.5, 489.5),
	Vector2(-31.4, 491.4), Vector2(-27.0, 553.7), Vector2(-38.5, 554.4),
	Vector2(-57.6, 554.8), Vector2(-88.6, 486.4), Vector2(-81.4, 484.3),
]
const ETHOS_WALL := Color("#d6c6a9")
const ETHOS_BASE := Color("#41474a")
const ETHOS_FRAME := Color("#242e38")
const ETHOS_GLASS := Color("#638090")
const ETHOS_LOBBY := Color("#a89a84")
const ETHOS_ZINC := Color("#9ba9b0")
const ETHOS_GARDEN_RETURN := Color("#998479")
const ETHOS_PODIUM := 13.2
const ETHOS_DECK := 25.3
const ETHOS_GARDEN := 22.5


func _build_ethos(site: Dictionary) -> void:
	var outer := PackedVector2Array(ETHOS_OUTER)
	var main := outer.slice(0, 9)
	main.append_array(PackedVector2Array([
		Vector2(-54.0, 489.5), Vector2(-60.9, 501.5), Vector2(-57.4, 525.0),
		Vector2(-41.6, 527.0),
	]))
	main.append_array(outer.slice(11))
	var garden := outer.slice(8, 12)
	garden.append(Vector2(-46.5, 489.5))
	var court := PackedVector2Array([
		Vector2(-54.5, 491.5), Vector2(-47.4, 491.2), Vector2(-44.9, 524.7),
		Vector2(-55.8, 523.0), Vector2(-59.3, 501.6),
	])
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var podium := _g + ETHOS_PODIUM
	var deck := _g + ETHOS_DECK
	var retail_top := _g + 8.4
	for i in outer.size():
		var a := outer[i]
		var b := outer[(i + 1) % outer.size()]
		var out := _out(outer, a, b)
		var base_top := retail_top if i in [0, 12, 13, 14] else _g + 4.5
		if i < 13:
			_wall(a, b, _g - 0.65, base_top, out, ETHOS_BASE)
			_srodmiescie_office_wall(a, b, out)
		var wall := ETHOS_WALL
		if i in [9, 10]:
			wall = ETHOS_BASE
		elif i == 8:
			wall = ETHOS_GARDEN_RETURN
		_wall(a, b, base_top, podium, out, wall)
	# The slot between the office ranges starts on the continuous retail podium.
	var podium_join := PackedVector2Array([outer[13], outer[14], outer[0]])
	var join_out := _out(outer, outer[13], outer[0])
	_wall(outer[13], outer[0], _g - 0.65, retail_top, join_out, ETHOS_BASE)
	_srodmiescie_office_wall(outer[13], outer[0], join_out)
	_cap(podium_join, retail_top, ETHOS_BASE)
	_cap(outer, podium, Color("#74777a"))
	var deck_color := Color("#a49f94")
	for i in main.size():
		var a := main[i]
		var b := main[(i + 1) % main.size()]
		_wall(a, b, podium, deck, _out(main, a, b), ETHOS_BASE if i in [9, 10, 11] else ETHOS_WALL)
	_cap(main, deck, deck_color)
	# The northwest atrium wall steps out by one floor toward the glass roof.
	var court_step := PackedVector2Array([
		main[9], main[10], main[11], Vector2(-54.0, 523.7), Vector2(-57.6, 502.2), Vector2(-52.2, 491.0),
	])
	_prism(court_step, podium, deck - 3.7, ETHOS_BASE, deck_color)
	for i in garden.size():
		var a := garden[i]
		var b := garden[(i + 1) % garden.size()]
		_wall(a, b, podium, _g + ETHOS_GARDEN, _out(garden, a, b),
				ETHOS_GARDEN_RETURN if i == 0 else ETHOS_BASE)
	_cap(garden, _g + ETHOS_GARDEN, Color("#66686a"))
	_ethos_roof(outer, court)
	_ethos_elevations(outer, main, garden, court_step)


## A shallow oriented collision box on the solid side of a street wall.
func _srodmiescie_office_wall(a: Vector2, b: Vector2, out: Vector2) -> void:
	var inset := (b - a).normalized() * 0.025
	var depth := out * 0.26
	var ring := PackedVector2Array([a + inset, b - inset, b - inset - depth, a + inset - depth])
	var foot := minf(_collide_foot(a), _collide_foot(b))
	_collide_span(ring, foot, foot + 7.0)


## The set-back metal light, screened plant, glazed atrium and planted wing.
func _ethos_roof(outer: PackedVector2Array, court: PackedVector2Array) -> void:
	var deck := _g + ETHOS_DECK
	var width := kit_front(outer[12], outer[13])
	var eave := deck + 0.16
	var ridge := _g + 28.4
	var low := PackedVector2Array([_w(3.2, 0.7), _w(width - 2.1, 0.7)])
	var high := PackedVector2Array([_w(3.2, 6.6), _w(width - 2.1, 6.6)])
	var a := Vector3(low[0].x, eave, low[0].y)
	var b := Vector3(low[1].x, eave, low[1].y)
	var c := Vector3(high[1].x, ridge, high[1].y)
	var d := Vector3(high[0].x, ridge, high[0].y)
	var normal := (d - a).cross(b - a).normalized()
	_quad(a, b, c, d, normal if normal.y > 0.0 else -normal, ETHOS_ZINC)
	_wall(high[0], high[1], deck, ridge, _b, ETHOS_ZINC.darkened(0.35))
	_tri(a, d, Vector3(d.x, eave, d.z), Vector3(-_a.x, 0.0, -_a.y), ETHOS_ZINC.darkened(0.22),
			Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, ridge - _g)
	_tri(b, c, Vector3(c.x, eave, c.z), Vector3(_a.x, 0.0, _a.y), ETHOS_ZINC.darkened(0.22),
			Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, ridge - _g)
	_kbox(2.0, 18.2, 8.5, 17.3, deck, deck + 1.45, Color("#777f83"))
	_kbox(8.0, 18.0, 9.1, 11.2, deck + 1.45, deck + 2.35, Color("#a6a8a6"))
	_kbox(10.5, 18.0, 13.8, 16.8, deck + 1.45, deck + 2.05, Color("#969d9f"))
	_kbox(2.4, 7.8, 13.7, 17.0, deck + 1.45, deck + 1.85, Color("#4f5a62"))
	_kbox(24.0, 45.4, 9.8, 12.4, deck, deck + 1.30, Color("#939ea8"))
	var wedge := PackedVector2Array([_w(73.5, 6.9), _w(71.5, 20.5), _w(55.5, 7.0)])
	var wedge_a := Vector3(wedge[0].x, deck + 1.3, wedge[0].y)
	var wedge_b := Vector3(wedge[1].x, deck + 1.9, wedge[1].y)
	var wedge_c := Vector3(wedge[2].x, deck, wedge[2].y)
	_tri(wedge_a, wedge_b, wedge_c, Vector3.UP, ETHOS_ZINC.darkened(0.13),
			Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, ETHOS_DECK + 1.9)
	var tops := [wedge_a, wedge_b, wedge_c]
	for i in wedge.size():
		var next := (i + 1) % wedge.size()
		var start := Vector3(wedge[i].x, deck, wedge[i].y)
		var end := Vector3(wedge[next].x, deck, wedge[next].y)
		var out := _out(wedge, wedge[i], wedge[next])
		var side := Vector3(out.x, 0.0, out.y)
		if i != 2:
			_tri(start, end, tops[i], side, ETHOS_ZINC.darkened(0.26),
					Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, ETHOS_DECK + 1.9)
		if next != 2:
			_tri(tops[i], end, tops[next], side, ETHOS_ZINC.darkened(0.26),
					Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, ETHOS_DECK + 1.9)
	kit_front(outer[6], outer[7])
	_kbox(-9.0, 19.0, 8.7, 11.6, deck, deck + 1.5, Color("#777f85"))
	_kbox(-7.1, 18.8, 5.0, 7.7, deck, deck + 0.83, Color("#adb1b3"))
	_kbox(-13.0, -9.7, 4.9, 11.8, deck, deck + 1.65, Color("#91999d"))
	_kbox(15.1, 19.8, 11.6, 14.4, deck, deck + 1.48, Color("#777f85"))
	var glass_y := _g + ETHOS_PODIUM + 0.07
	_cap(court, glass_y, Color("#283e58"))
	kit_front(outer[9], outer[10])
	var garden_y := _g + ETHOS_GARDEN
	_cap(_rect(44.5, 5.2, 16.0, 4.0), garden_y + 0.06, Color("#626949"))
	_cap(_rect(21.1, 5.2, 7.0, 4.0), garden_y + 0.06, Color("#806b63"))
	_cap(_rect(8.0, 5.2, 5.8, 4.0), garden_y + 0.06, Color("#50585c"))


## Punched limestone around the square and head, with ribbons on the garden wing and court.
func _ethos_elevations(outer: PackedVector2Array, main: PackedVector2Array,
		garden: PackedVector2Array, court_step: PackedVector2Array) -> void:
	var width := kit_front_out(outer[12], outer[13], _out(outer, outer[12], outer[13]))
	kit_night("public_dark", ETHOS_DECK)
	var square_rhythm: Array = []
	square_rhythm.resize(29)
	square_rhythm.fill(1)
	square_rhythm.push_front(-0.65)
	square_rhythm.push_back(-0.65)
	var cols := kit_rhythm(0.5, width - 0.5, square_rhythm)
	kit_casements(cols, [_g + 12.0, _g + 16.05, _g + 20.1], 2.65, 0.76,
			ETHOS_FRAME, ETHOS_GLASS, Bars.NONE, false)
	kit_shade(0.1, width - 0.1, _g + 24.95, 0.42, ETHOS_WALL)
	# The lower showroom retains two lit runs after the mezzanine switches off.
	kit_night("office_rows", 10.7)
	kit_curtain(0.2, width - 0.2, _g + 0.15, _g + 10.7, (width - 0.4) / 18.0, 5.3,
			ETHOS_GLASS.darkened(0.16), ETHOS_BASE, ETHOS_FRAME, [2, 3, 4, 10, 11])
	kit_face(0.10)
	kit_shade(0.2, width - 0.2, _g + 10.75, 0.5, ETHOS_BASE)
	kit_lobby(2.55, 5.75, 7.35, ETHOS_LOBBY)
	kit_lobby(27.25, 30.45, 6.85, ETHOS_LOBBY)
	kit_face(0.20)
	kit_canopy(5.3, _g + 9.85, 4.7, 1.1, ETHOS_FRAME, ETHOS_BASE)

	# Glass wraps the continuous podium beneath the gap between the office ranges.
	width = kit_front(outer[0], outer[13])
	kit_night("office_rows", 8.4)
	kit_curtain(0.14, width - 0.14, _g + 0.15, _g + 8.36, width / 4.0, 4.1,
			ETHOS_GLASS.darkened(0.18), ETHOS_BASE, ETHOS_FRAME)

	var head_rhythms := [
		[-0.62, 1], [1, 1], [1, 1], [1, 1], [1, 1], [-1],
		[1, 1, 1, 1, 1, -0.26, 1, 1, 1, 1, 1, 1],
		[1, 1, -1.7, 1, 1],
	]
	var round_rows := [_g + 9.05, _g + 12.35, _g + 15.65, _g + 18.95, _g + 22.25]
	var north_rows := [_g + 6.1, _g + 9.85, _g + 13.6, _g + 17.35, _g + 21.1]
	for i in head_rhythms.size():
		var a := outer[i]
		var b := outer[i + 1]
		width = kit_front_out(a, b, _out(outer, a, b))
		kit_night("public_dark", ETHOS_DECK)
		cols = kit_rhythm(0.16, width - 0.16, head_rhythms[i])
		var rows := round_rows if i < 5 else north_rows
		if i == 7:
			rows = north_rows.slice(1)
		kit_casements(cols, rows, 2.12 if i < 5 else 2.4, 0.56,
				ETHOS_FRAME, ETHOS_GLASS, Bars.NONE, false)
		if i == 5 or i == 7:
			continue
		var base_h := 8.25 if i < 5 else 5.35
		kit_night("office_rows", base_h)
		kit_curtain(0.16, width - 0.16, _g + 0.12, _g + base_h, 2.10, base_h * 0.5,
				ETHOS_GLASS.darkened(0.14), ETHOS_BASE, ETHOS_FRAME)
		if i == 6:
			kit_face(0.10)
			kit_lesenes(0.2, width - 0.2, _g + 0.15, _g + base_h, 7, ETHOS_WALL, 0.36)
			kit_lobby(9.0, 11.2, 4.8, ETHOS_LOBBY)
			kit_face(0.22)
			kit_canopy(10.1, _g + 5.2, 1.8, 0.85, ETHOS_FRAME, ETHOS_BASE)

	width = kit_front_out(outer[11], outer[12], _out(outer, outer[11], outer[12]))
	kit_night("public_dark", ETHOS_DECK)
	cols = kit_rhythm(0.6, width - 0.6, [1, 1, 1, -0.35, 1, 1, 1])
	kit_casements(cols, [_g + 7.7, _g + 11.65, _g + 15.6, _g + 19.55], 2.1, 0.64,
			ETHOS_FRAME, ETHOS_GLASS, Bars.NONE, false)
	kit_shade(0.12, width - 0.12, _g + 24.88, 0.35, ETHOS_WALL)

	for i in [9, 10]:
		var a := outer[i]
		var b := outer[i + 1]
		width = kit_front_out(a, b, _out(outer, a, b))
		var modules := 17.0 if i == 9 else 5.0
		for y: float in [2.2, 6.15, 10.1, 14.05, 18.0]:
			kit_night("office_rows" if y < 4.5 else "public_dark", ETHOS_GARDEN)
			kit_ribbon(0.28, width - 0.28, _g + y, 2.55, (width - 0.56) / modules,
					ETHOS_FRAME, ETHOS_GLASS.darkened(0.11))

	# The court's lower glass follows the signed setback. Its upper glazing stays on the high rim.
	for i in range(9, 12):
		width = kit_front_out(main[i], main[i + 1], _out(main, main[i], main[i + 1]))
		kit_night("public_dark", ETHOS_DECK)
		var sill := ETHOS_DECK - 3.45 if i < 11 else ETHOS_PODIUM + 0.25
		kit_curtain(0.17, width - 0.17, _g + sill, _g + 24.85, 2.7, 3.7,
				ETHOS_GLASS.darkened(0.15), ETHOS_BASE, ETHOS_FRAME)
	for i in [3, 4]:
		var a := court_step[i]
		var b := court_step[i + 1]
		width = kit_front_out(a, b, _out(court_step, a, b))
		kit_night("public_dark", ETHOS_DECK)
		kit_curtain(0.18, width - 0.18, _g + ETHOS_PODIUM + 0.25, _g + ETHOS_DECK - 3.95,
				2.65, 3.7, ETHOS_GLASS.darkened(0.15), ETHOS_BASE, ETHOS_FRAME)
	width = kit_front_out(garden[3], garden[4], _out(garden, garden[3], garden[4]))
	kit_night("public_dark", ETHOS_GARDEN)
	kit_curtain(0.16, width - 0.16, _g + ETHOS_PODIUM + 0.25, _g + 22.1, 2.8, 3.8,
			ETHOS_GLASS.darkened(0.15), ETHOS_BASE, ETHOS_FRAME)


# --- Nautilus, Nowogrodzka (docs/landmarks/specs/nautilus.md) ---

const NAUTILUS_HULL := [
	Vector2(0.0, 0.0), Vector2(11.48, 0.0), Vector2(11.35, 37.8), Vector2(-0.31, 38.55),
]
const NAUTILUS_TOWER := [
	Vector2(-0.31, 38.55), Vector2(12.9, 37.85), Vector2(22.75, 37.95),
	Vector2(22.78, 36.90), Vector2(30.59, 36.85), Vector2(30.63, 64.46),
	Vector2(-1.09, 64.2),
]
const NAUTILUS_UPPER_TOWER := [
	Vector2(2.1, 39.35), Vector2(29.7, 37.25), Vector2(29.75, 61.5), Vector2(2.0, 61.5),
]
const NAUTILUS_SHAFT := [
	Vector2(13.1, 16.4), Vector2(13.5, 16.45), Vector2(14.45, 15.53),
	Vector2(15.73, 15.74), Vector2(16.97, 16.7), Vector2(17.44, 19.0),
	Vector2(17.19, 20.97), Vector2(16.19, 22.94), Vector2(15.14, 23.4),
	Vector2(14.02, 22.94), Vector2(13.66, 21.7), Vector2(13.1, 21.7),
]
const NAUTILUS_HULL_TOP := 20.0
const NAUTILUS_PROW_LEAN := 1.35
const NAUTILUS_CURVE_END := 26.0
const NAUTILUS_TOWER_TOP := 33.8
const NAUTILUS_SHAFT_TOP := 23.05
const NAUTILUS_SILVER := Color("#aeb6ba")
const NAUTILUS_CHARCOAL := Color("#687079")
const NAUTILUS_BASE := Color("#77716a")
const NAUTILUS_FRAME := Color("#28353e")
const NAUTILUS_GLASS := Color("#526c7b")
const NAUTILUS_LOBBY := Color("#b0a28e")
const NAUTILUS_ZINC := Color("#667580")
const NAUTILUS_DECK := Color("#a6a094")


func _build_nautilus(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var street_west := Vector2(-439.1, 464.9)
	var street_east := Vector2(-428.2, 461.3)
	var west_index := outline.find(street_west)
	var east_index := outline.find(street_east)
	if west_index < 0 or east_index < 0 or absi(west_index - east_index) not in [1, outline.size() - 1]:
		push_error("nautilus: the measured Nowogrodzka frontage is missing")
		return
	kit_front(outline[west_index], outline[east_index])
	_g = minf(map.terrain_height(street_west.x, street_west.y),
			map.terrain_height(street_east.x, street_east.y))
	_mode = M_STONE
	var hull := PackedVector2Array()
	var tower := PackedVector2Array()
	var upper := PackedVector2Array()
	var shaft := PackedVector2Array()
	for p: Vector2 in NAUTILUS_HULL:
		hull.append(_wl(p))
	for p: Vector2 in NAUTILUS_TOWER:
		tower.append(_wl(p))
	for p: Vector2 in NAUTILUS_UPPER_TOWER:
		upper.append(_wl(p))
	for p: Vector2 in NAUTILUS_SHAFT:
		shaft.append(_wl(p))

	var hull_top := PackedVector2Array(hull)
	hull_top[0] -= _b * NAUTILUS_PROW_LEAN
	hull_top[1] -= _b * NAUTILUS_PROW_LEAN
	var foot := _g - 0.65
	var plinth := _g + 4.1
	var terrace := _g + NAUTILUS_HULL_TOP
	for ring: PackedVector2Array in [hull, tower]:
		var hull_ring: bool = ring == hull
		for edge in ring.size():
			# The hull and tower meet along the same lower seam.
			if hull_ring and edge == 2:
				continue
			var a: Vector2 = ring[edge]
			var next := (edge + 1) % ring.size()
			var b: Vector2 = ring[next]
			var out := _out(ring, a, b)
			_wall(a, b, foot, plinth, out, NAUTILUS_BASE if hull_ring else NAUTILUS_CHARCOAL.darkened(0.18))
			if hull_ring:
				var c := hull_top[next]
				var d := hull_top[edge]
				var p := Vector3(a.x, plinth, a.y)
				var q := Vector3(b.x, plinth, b.y)
				var r := Vector3(c.x, terrace, c.y)
				var s := Vector3(d.x, terrace, d.y)
				var normal := (q - p).cross(s - p).normalized()
				if normal.dot(Vector3(out.x, 0.0, out.y)) < 0.0:
					normal = -normal
				_quad(p, q, r, s, normal, NAUTILUS_ZINC if edge == 0 else NAUTILUS_SILVER)
			else:
				_wall(a, b, plinth, terrace, out, NAUTILUS_CHARCOAL)
			_srodmiescie_office_wall(a, b, out)
	_cap(hull_top, terrace, NAUTILUS_ZINC.darkened(0.18))
	_cap(tower, terrace, NAUTILUS_DECK.darkened(0.08))
	_prism(upper, terrace, _g + NAUTILUS_TOWER_TOP, NAUTILUS_CHARCOAL, NAUTILUS_DECK)
	_parapet(upper, _g + NAUTILUS_TOWER_TOP, 0.35, NAUTILUS_SILVER)
	var shaft_top := _g + NAUTILUS_SHAFT_TOP
	_prism(shaft, foot, shaft_top, Color("#8d99a2"), Color("#3d484f"))
	_parapet(shaft, shaft_top, 0.22, NAUTILUS_SILVER)
	_cap_holes(shaft, [_ring_out(shaft, -0.36)], shaft_top + 0.22, NAUTILUS_SILVER)
	for v: float in [16.6, 20.4]:
		_kbox(11.1, 14.2, v, v + 1.3, _g + 19.0, _g + 21.35, NAUTILUS_SILVER.darkened(0.2))
		_soffit(_rect(12.65, v + 0.65, 1.55, 0.65), _g + 19.0, NAUTILUS_ZINC)
	for edge in shaft.size():
		var a := shaft[edge]
		var b := shaft[(edge + 1) % shaft.size()]
		_srodmiescie_office_wall(a, b, _out(shaft, a, b))
	_nautilus_roof()
	_nautilus_elevations(hull, tower, upper, shaft)


## The rolled prow climbs behind the street and falls onto the lower link.
func _nautilus_roof() -> void:
	var base := _g + NAUTILUS_HULL_TOP
	var profile := [
		Vector2(-NAUTILUS_PROW_LEAN, 22.1), Vector2(2.9, 23.9), Vector2(6.7, 24.9),
		Vector2(11.2, 25.3), Vector2(16.5, 25.1), Vector2(22.0, 24.15),
		Vector2(NAUTILUS_CURVE_END, 22.55),
	]
	for i in profile.size() - 1:
		var p: Vector2 = profile[i]
		var q: Vector2 = profile[i + 1]
		var west := _w(0.12, p.x)
		var east := _w(11.24, p.x)
		var next_east := _w(11.24, q.x)
		var next_west := _w(0.12, q.x)
		var a := Vector3(west.x, _g + p.y, west.y)
		var b := Vector3(east.x, _g + p.y, east.y)
		var c := Vector3(next_east.x, _g + q.y, next_east.y)
		var d := Vector3(next_west.x, _g + q.y, next_west.y)
		var normal := (d - a).cross(b - a).normalized()
		_quad(a, b, c, d, normal if normal.y > 0.0 else -normal, NAUTILUS_ZINC)
		_quad(a, d, Vector3(d.x, base, d.z), Vector3(a.x, base, a.z),
				Vector3(-_a.x, 0.0, -_a.y), NAUTILUS_ZINC.darkened(0.18))
		_quad(b, c, Vector3(c.x, base, c.z), Vector3(b.x, base, b.z),
				Vector3(_a.x, 0.0, _a.y), NAUTILUS_ZINC.darkened(0.26))
	_wall(_w(0.12, -NAUTILUS_PROW_LEAN), _w(11.24, -NAUTILUS_PROW_LEAN),
			base, _g + 22.1, -_b, NAUTILUS_ZINC)
	_wall(_w(0.12, NAUTILUS_CURVE_END), _w(11.24, NAUTILUS_CURVE_END),
			base, _g + 22.55, _b, NAUTILUS_ZINC)
	for u: float in [3.6, 5.1, 6.6]:
		_kbox(u, u + 0.85, 10.7, 11.6, _g + 25.25, _g + 25.52, Color("#b9b9b2"))

	var deck := _g + NAUTILUS_TOWER_TOP
	_kbox(7.2, 17.5, 51.0, 61.0, deck, _g + 37.3, Color("#b1aaa0"))
	_kbox(4.15, 6.9, 44.1, 56.6, deck, deck + 1.25, Color("#8c9da4"))
	_kbox(18.0, 22.0, 49.6, 59.8, deck, deck + 1.4, Color("#777f83"))
	_kbox(7.2, 15.5, 44.1, 49.3, deck, deck + 1.1, Color("#75858e"))
	_kbox(8.0, 14.7, 44.8, 46.1, deck + 1.1, deck + 2.2, Color("#b3c0c4"))
	_kbox(23.8, 27.85, 41.4, 45.1, deck, deck + 0.62, Color("#b5aca0"))


## Fit each course to the raked street plane and keep the ribbon groups on the silver flanks.
func _nautilus_elevations(hull: PackedVector2Array, tower: PackedVector2Array,
		upper: PackedVector2Array, shaft: PackedVector2Array) -> void:
	kit_night("office_rows", 25.3)
	var west_normal := Vector3(-_a.x, 0.0, -_a.y)
	for v: float in [5.2, 8.1, 11.0]:
		var at := _w(0.06, v)
		var centre := Vector3(at.x, _g + 22.9 + v * 0.07, at.y)
		_disc(centre, west_normal, 0.54, 12, NAUTILUS_SILVER)
		_mode = _lit(v, centre.y)
		_disc(centre + west_normal * 0.04, west_normal, 0.40, 12, NAUTILUS_GLASS)
		_mode = M_STONE

	var width := kit_front_out(hull[0], hull[1], _out(hull, hull[0], hull[1]))
	kit_night("office_rows", 25.3)
	var cols := kit_rhythm(0.55, width - 0.55, [1.22, 0.9, 1, -0.68, 1, 0.9, 1.22])
	var plinth := 4.1
	var rake := NAUTILUS_PROW_LEAN / (NAUTILUS_HULL_TOP - plinth)
	for sill: float in [8.85, 12.25, 15.60, 18.28]:
		var pane_h := 1.62 if sill > 18.0 else 1.95
		kit_face(rake * (sill + pane_h - plinth))
		kit_casements(cols, [_g + sill], pane_h, 0.61, NAUTILUS_FRAME, NAUTILUS_GLASS, Bars.NONE, false)
	kit_face(0.0)
	kit_curtain(0.3, width - 0.3, _g + 0.12, _g + 3.96, 1.65, 4.2,
			NAUTILUS_GLASS, NAUTILUS_BASE, NAUTILUS_FRAME)
	kit_face(0.10)
	kit_lobby(5.9, 8.75, 3.55, NAUTILUS_LOBBY)
	kit_face(0.18)
	kit_canopy(7.45, _g + 4.08, 1.78, 0.83, NAUTILUS_FRAME, NAUTILUS_BASE)
	kit_face(rake * (4.6 - plinth))
	kit_oriel(width * 0.5, _g + 4.6, _g + 8.3, width * 0.5 - 0.62, NAUTILUS_ZINC,
			NAUTILUS_FRAME, NAUTILUS_GLASS, 3.7, 1.1)
	kit_face(rake * (16.75 - plinth))
	kit_balcony_run(7.9, 10.45, _g + 15.6, Rail.SCREEN, NAUTILUS_FRAME, NAUTILUS_ZINC, 0.78)
	kit_face(rake * (8.55 - plinth))
	kit_shade(0.3, width - 0.3, _g + 8.55, 0.22, NAUTILUS_ZINC)

	width = kit_front_out(hull[3], hull[0], _out(hull, hull[3], hull[0]))
	kit_night("office_rows", 25.3)
	var west_groups := kit_rhythm(1.2, width - 1.3, [4, -0.7, 4, -1.1, 5])
	var west_bay := (width - 2.5) / 14.8
	for y: float in [4.9, 8.54, 12.18, 15.82, 19.36]:
		for group in west_groups.size():
			var c := west_groups[group]
			var half := west_bay * (2.5 if group == 2 else 2.0)
			kit_ribbon(c - half, c + half, _g + y, 1.44 if y < 19.0 else 0.52,
					west_bay, NAUTILUS_FRAME, NAUTILUS_GLASS)
	kit_shade(0.05, width - 0.05, _g + 4.2, 0.30, NAUTILUS_BASE)
	kit_shop_band(0.5, 18.95, _g + 0.3, _g + 3.73, 2.8, NAUTILUS_GLASS)
	kit_face(0.10)
	kit_lesenes(0.15, 19.2, _g + 0.15, _g + 4.02, 6, NAUTILUS_BASE, 0.36)
	kit_face(-0.16)
	kit_casements([15.05, 18.25], [_g + 21.2], 2.25, 0.20, NAUTILUS_FRAME,
			NAUTILUS_GLASS, Bars.NONE, false)

	width = kit_front_out(hull[1], hull[2], _out(hull, hull[1], hull[2]))
	kit_night("office_rows", 25.3)
	var east_groups := kit_rhythm(1.25, width - 1.05, [5, -2.4, 4])
	var east_bay := (width - 2.3) / 11.4
	for y: float in [4.9, 8.54, 12.18, 15.82, 19.36]:
		for group in east_groups.size():
			var c := east_groups[group]
			var half := east_bay * (2.5 if group == 0 else 2.0)
			if y >= 19.0 and group == 0:
				continue # the low link and the shaft bridges cover this part of the top row
			kit_ribbon(c - half, c + half, _g + y, 1.44 if y < 19.0 else 0.52,
					east_bay, NAUTILUS_FRAME, NAUTILUS_GLASS.darkened(0.1))

	width = kit_front_out(shaft[5], shaft[6], _out(shaft, shaft[5], shaft[6]))
	kit_night("office_rows", NAUTILUS_SHAFT_TOP)
	kit_stair_strip(width * 0.5, _g + 4.6, _g + 21.75, 0.20,
			NAUTILUS_FRAME, NAUTILUS_GLASS, 3.7)
	_nautilus_tower_elevations(tower, upper)


## Four rows above the terrace and a quieter grid on the yard walls below it.
func _nautilus_tower_elevations(tower: PackedVector2Array, upper: PackedVector2Array) -> void:
	var rows := [_g + 21.35, _g + 24.62, _g + 27.89, _g + 31.16]
	var broad := [1, 1, -0.24, 1, 1, 1, -0.24, 1, 1]
	var narrow := [1, 1, 1, -0.38, 1, 1, 1]
	for edge in upper.size():
		var a := upper[edge]
		var b := upper[(edge + 1) % upper.size()]
		var width := kit_front_out(a, b, _out(upper, a, b))
		kit_night("office_rows", NAUTILUS_TOWER_TOP)
		var cols := kit_rhythm(0.55, width - 0.55, broad if edge % 2 == 0 else narrow)
		kit_casements(cols, rows, 1.58, 0.72, NAUTILUS_FRAME, NAUTILUS_GLASS.lightened(0.1),
				Bars.NONE, false)
		kit_shade(0.05, width - 0.05, _g + 33.72, 0.22, NAUTILUS_CHARCOAL)

	for edge in [4, 5, 6]:
		var a := tower[edge]
		var b := tower[(edge + 1) % tower.size()]
		var width := kit_front_out(a, b, _out(tower, a, b))
		kit_night("office_rows", NAUTILUS_HULL_TOP)
		var cols := kit_rhythm(0.65, width - 0.65, broad if edge == 5 else narrow)
		kit_panes(cols, [_g + 5.85, _g + 9.18, _g + 12.51, _g + 15.84], 1.45, 1.62,
				NAUTILUS_GLASS)
		kit_shade(0.05, width - 0.05, _g + 19.94, 0.27, NAUTILUS_CHARCOAL)

	var width := kit_front_out(tower[1], tower[2], _out(tower, tower[1], tower[2]))
	kit_night("office_rows", NAUTILUS_HULL_TOP)
	kit_curtain(0.35, width - 0.35, _g + 0.15, _g + 3.65, 2.2, 3.5,
			NAUTILUS_GLASS, NAUTILUS_BASE, NAUTILUS_FRAME)
	kit_panes(kit_rhythm(0.65, width - 0.65, [1, 1, -0.42, 1]),
			[_g + 5.85, _g + 9.18, _g + 12.51, _g + 15.84], 1.45, 1.62, NAUTILUS_GLASS)
	kit_face(0.10)
	kit_lobby(2.0, 5.65, 3.45, NAUTILUS_LOBBY)
	kit_canopy(3.82, _g + 3.8, 2.24, 1.15, NAUTILUS_FRAME, NAUTILUS_BASE)


# --- Ministerstwo Funduszy i Polityki Regionalnej (docs/landmarks/specs/min_funduszy.md) --------

const MIN_FUNDUSZY_ORIGIN := Vector2(-341.3, 558.4)
const MIN_FUNDUSZY_AXIS := Vector2(0.9511, -0.3090)
const MIN_FUNDUSZY_WALL := Color("#cfd2d2")
const MIN_FUNDUSZY_ROOF := Color("#bcc2c5")
const MIN_FUNDUSZY_BASE := Color("#959b9d")
const MIN_FUNDUSZY_FRAME := Color("#e8e7df")
const MIN_FUNDUSZY_GLASS := Color("#667780")
const MIN_FUNDUSZY_SOUTH := [4, 6, 8, 10, 12, 14, 16]
const MIN_FUNDUSZY_ARCADES := [6, 10, 14]


func _build_min_funduszy(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(MIN_FUNDUSZY_ORIGIN, MIN_FUNDUSZY_ORIGIN + MIN_FUNDUSZY_AXIS)
	var foot := _g - 0.85
	var deck := _g + 25.7
	var west_bridge := _g + 27.1
	var east_bridge := _g + 22.2
	var roof := MIN_FUNDUSZY_ROOF
	var raised_roof := roof.lightened(0.20)
	var court_wall := MIN_FUNDUSZY_WALL.lightened(0.12)
	# Żurawia is straight. Four broad projections interrupt the Wspólna wall.
	var outer := _lpoly([[-1.0, 0.2], [105.3, 0.2], [106.0, 58.0], [104.0, 58.0],
		[104.0, 60.8], [95.0, 60.8], [95.0, 57.6], [72.6, 57.6], [72.6, 60.9],
		[63.5, 60.9], [63.5, 57.6], [41.4, 57.6], [41.4, 60.9], [32.4, 60.9],
		[32.4, 57.6], [10.1, 57.6], [10.1, 61.0], [0.3, 61.0], [0.3, 57.7], [-1.0, 57.7]])
	# One opening in the perimeter deck. The two bridges within it have independent roofs.
	var opening := _lpoly([[13.0, 14.6], [42.4, 14.6], [42.4, 16.6], [62.2, 16.6],
		[62.2, 14.6], [94.5, 14.6], [94.5, 45.3], [13.0, 45.3]])
	_cap_holes(outer, [opening], deck, roof)
	var courts := [_lrect(Rect2(13.0, 14.6, 17.4, 30.7)), _lrect(Rect2(42.4, 16.6, 19.8, 28.7)),
		_lrect(Rect2(74.9, 14.6, 19.6, 30.7))]
	var tops := [[deck, west_bridge, deck, deck], [deck, east_bridge, deck, west_bridge],
		[deck, deck, deck, east_bridge]]
	for c in courts.size():
		var ring: PackedVector2Array = courts[c]
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			_wall(a, b, foot, tops[c][i], -_out(ring, a, b), court_wall)
		_collide(ring)

	_cap(_lrect(Rect2(30.4, 14.6, 12.0, 30.7)), west_bridge, raised_roof)
	_wall(_w(30.4, 14.6), _w(42.4, 14.6), deck, west_bridge, -_b, court_wall)
	_wall(_w(30.4, 45.3), _w(42.4, 45.3), deck, west_bridge, _b, court_wall)
	_wall(_w(42.4, 14.6), _w(42.4, 16.6), deck, west_bridge, _a, court_wall)
	var lower_roof := roof.darkened(0.07)
	_cap(_lrect(Rect2(62.2, 14.6, 12.7, 30.7)), east_bridge, lower_roof)
	_wall(_w(62.2, 14.6), _w(74.9, 14.6), east_bridge, deck, _b, court_wall)
	_wall(_w(62.2, 45.3), _w(74.9, 45.3), east_bridge, deck, -_b, court_wall)
	_wall(_w(62.2, 14.6), _w(62.2, 16.6), east_bridge, deck, _a, court_wall)
	_frustum(_lrect(Rect2(66.1, 14.65, 4.7, 30.6)), east_bridge,
			_lrect(Rect2(67.5, 14.95, 1.7, 30.0)), _g + 26.0, lower_roof, roof.darkened(0.17))

	# The shallow raised band follows the outside roof while the court rims stay lower.
	var ridge := _lrect(Rect2(4.5, 4.6, 96.0, 50.3))
	var inset := _lrect(Rect2(8.7, 10.1, 87.0, 39.6))
	var ridge_top := _g + 27.0
	var ridge_side := roof.darkened(0.18)
	_prism(ridge, deck, ridge_top, ridge_side, Color.TRANSPARENT)
	for i in inset.size():
		var a := inset[i]
		var b := inset[(i + 1) % inset.size()]
		_wall(a, b, deck, ridge_top, -_out(inset, a, b), ridge_side)
	_cap_holes(ridge, [inset], ridge_top, raised_roof)

	# Roof housings read as a cluster along the south rim and smaller masses to the north.
	_lbox(62.7, 47.5, 13.0, 1.55, deck, _g + 27.4, ridge_side)
	_lbox(56.2, 47.5, 3.1, 1.05, _g + 27.4, _g + 29.1, roof.darkened(0.15))
	_lbox(73.9, 47.5, 1.05, 0.95, _g + 27.4, _g + 28.6, roof)
	_lbox(67.7, 7.7, 1.65, 1.45, ridge_top, _g + 28.7, roof)
	_lbox(33.1, 19.8, 0.9, 1.45, west_bridge, _g + 28.5, ridge_side)
	_lbox(39.5, 30.8, 1.0, 1.5, west_bridge, _g + 28.2, roof)
	kit_ledge_ring(outer, deck - 0.30, 0.30, MIN_FUNDUSZY_WALL.lightened(0.18), 0.27)
	_min_funduszy_fronts(outer, foot, deck)
	for c in courts.size():
		var ring: PackedVector2Array = courts[c]
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var width := kit_front_out(a, b, -_out(ring, a, b))
			var height: float = tops[c][i] - _g
			kit_night("office_rows", height)
			var rows := [_g + 10.2, _g + 14.25, _g + 18.3]
			if height > 24.0:
				rows.append(_g + 22.6)
			kit_panes(_spread(1.0, width - 1.0, roundi(width / 5.5)), rows,
					1.05, 1.65, MIN_FUNDUSZY_GLASS.lightened(0.05))


## The three Wspólna arcades recess the base while the upper ranges follow the signed outline.
func _min_funduszy_fronts(outer: PackedVector2Array, foot: float, deck: float) -> void:
	var collision := PackedVector2Array()
	var head := _g + 5.15
	for i in outer.size():
		var a := outer[i]
		var b := outer[(i + 1) % outer.size()]
		var out := _out(outer, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("office_rows", deck - _g)
		var inset := i in MIN_FUNDUSZY_ARCADES
		collision.append(a)
		if inset:
			const DEPTH := 1.65
			collision.append(a - out * DEPTH)
			collision.append(b - out * DEPTH)
			_min_funduszy_portico(width, foot, head, DEPTH, i == 10)
		else:
			_wall(a, b, foot, head, out, MIN_FUNDUSZY_BASE)
		_wall(a, b, head, deck, out, MIN_FUNDUSZY_WALL)
		var bays := _min_funduszy_rhythm(i, width)
		if bays.is_empty():
			continue
		var south := i in MIN_FUNDUSZY_SOUTH
		var half := clampf(width / float(bays.size()) * 0.23, 0.36, 0.83)
		var frame := MIN_FUNDUSZY_FRAME
		var glass := MIN_FUNDUSZY_GLASS
		var surround := MIN_FUNDUSZY_WALL.darkened(0.19) if inset else Color.TRANSPARENT
		kit_casements(bays, [_g + 6.1], 2.85, half, frame, glass,
				Bars.MULLION if south else Bars.NONE, false, surround)
		kit_casements(bays, [_g + 10.2, _g + 14.25, _g + 18.3], 2.22, half, frame, glass, Bars.NONE, false)
		kit_panes(bays, [_g + 22.6], half * 1.80, 1.45, glass, 0.064)
		for y: float in [head, _g + 9.72, _g + 13.77, _g + 17.82, _g + 22.08, deck - 0.32]:
			kit_shade(0.02, width - 0.02, y + 0.15, 0.15, MIN_FUNDUSZY_WALL)
		if i == 1:
			var arcade_start := width * 0.17
			var arcade_end := width * 0.82
			kit_arcade(arcade_start, arcade_end, _g + 0.45, head, 10, MIN_FUNDUSZY_WALL, MIN_FUNDUSZY_BASE, glass, false, false)
			var side_bays := bays.filter(func(u: float) -> bool: return u < arcade_start - half or u > arcade_end + half)
			kit_panes(side_bays, [_g + 2.87], half * 1.6, 1.03, glass, 0.05, false)
		elif i == 0:
			var doorway := width * 0.5
			var side_bays := bays.filter(func(u: float) -> bool: return absf(u - doorway) > 2.15)
			kit_panes(side_bays, [_g + 2.87], half * 1.6, 1.03, glass, 0.05, false)
			kit_gateway(doorway, _g + 0.82, 2.9, 1.06, MIN_FUNDUSZY_WALL.darkened(0.15), false)
			kit_face(0.045)
			for pier: float in [12.2, 31.1, 43.8, 61.6, 75.1, 93.2]:
				kit_lesenes(pier - 0.19, pier + 0.19, head, deck - 0.5, 1, MIN_FUNDUSZY_WALL.darkened(0.09), 0.38)
		elif not inset:
			kit_panes(bays, [_g + 2.87], half * 1.6, 1.03, glass, 0.05, false)
	_collide(collision)


## Group widths follow the Wspólna projections and the stone breaks on the straight fronts.
func _min_funduszy_rhythm(edge: int, width: float) -> Array[float]:
	if edge in MIN_FUNDUSZY_SOUTH:
		return kit_rhythm(0.32, width - 0.32, [1, 1, 1, 1, 1])
	if edge == 1 or edge == 19:
		return kit_rhythm(0.50, width - 0.50, [1, 1, 1, 1, -0.65, 1, 1, 1, 1, 1, 1, 1,
			1, 1, 1, 1, 1, 1, 1, -0.65, 1, 1, 1, 1])
	var bays: Array[float] = []
	if edge == 0:
		var limits := [0.30, 12.2, 31.1, 43.8, 61.6, 75.1, 93.2, width - 0.30]
		for i in limits.size() - 1:
			var rhythm := [1, 1, 1, 1] if i % 2 == 0 else [1, 1, 1, 1, 1, 1]
			bays.append_array(kit_rhythm(limits[i] + 0.30, limits[i + 1] - 0.30, rhythm))
	return bays


## Real square stone piers sit at the pavement edge. The middle run shelters the lit doors.
func _min_funduszy_portico(width: float, foot: float, head: float, depth: float, main_entry: bool) -> void:
	var base := MIN_FUNDUSZY_BASE
	var stone := MIN_FUNDUSZY_WALL
	if main_entry:
		kit_flood(FLOOD_CREAM)
	_wall(_w(0.0, -depth), _w(width, -depth), foot, head, _b, base.darkened(0.27))
	_wall(_w(0.0, 0.0), _w(0.0, -depth), foot, head, _a, base)
	_wall(_w(width, -depth), _w(width, 0.0), foot, head, -_a, base)
	_soffit(_rect(width * 0.5, -depth * 0.5, width * 0.5, depth * 0.5), head, base.darkened(0.15))
	kit_face(0.06)
	var first := 0.43
	var step := (width - 2.0 * first) / 5.0
	for i in 6:
		var u := first + step * i
		kit_wall(u - 0.36, u + 0.36, foot, head, stone)
		_collide(_rect(u, -0.14, 0.36, 0.20))
	_flood = false
	kit_face(-depth)
	var recess_bays := kit_rhythm(first, width - first, [1, 1, 1, 1, 1])
	if main_entry:
		for c: float in recess_bays.slice(1, 4):
			kit_lobby(c - 1.11, c + 1.11, 3.9, Color("#8e8372"))
			kit_face(-depth + 0.13)
			kit_lesenes(c - 1.10, c + 1.10, _g + 0.75, _g + 3.9, 3, MIN_FUNDUSZY_FRAME.darkened(0.25), 0.11)
			kit_face(-depth)
		kit_ledge(recess_bays[1] - 1.2, recess_bays[3] + 1.2, _g + 0.4, 0.24, base, 0.40)
	else:
		kit_panes(recess_bays, [_g + 2.05], 1.85, 1.70, MIN_FUNDUSZY_GLASS.darkened(0.18), 0.05, false)
	kit_face(0.0)


# --- Ministerstwo Cyfryzacji (docs/landmarks/specs/min_cyfryzacji.md) ---------------------------

const CYFRYZACJA_ORIGIN := Vector2(-1113.7, -468.2)
const CYFRYZACJA_AXIS := Vector2(0.905126, -0.425143)
const CYFRYZACJA_DEPTH := 15.9
const CYFRYZACJA_PLINTH := 3.7
const CYFRYZACJA_LINK_DECK := 15.25
const CYFRYZACJA_WING_DECK := 16.1
const CYFRYZACJA_WALL := Color("#d7d6cf")
const CYFRYZACJA_BASE := Color("#90918c")
const CYFRYZACJA_LINK := Color("#a7aaa6")
const CYFRYZACJA_ROOF := Color("#777f89")
const CYFRYZACJA_FRAME := Color("#343c40")
const CYFRYZACJA_GLASS := Color("#6b8290")
const CYFRYZACJA_NORTH_BAYS := [
	[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
	[1, 1.55, 1],
	[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
	[1, 1.55, 1],
	[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
]
# Each section is its west and east station and its setback from Królewska.
const CYFRYZACJA_SPANS := [
	Vector3(0.0, 47.1, 0.0),
	Vector3(47.1, 61.8, 1.3),
	Vector3(61.8, 112.2, 0.0),
	Vector3(112.2, 126.7, 1.15),
	Vector3(126.7, 177.0, 0.0),
]


func _build_cyfryzacja(site: Dictionary) -> void:
	kit_front(CYFRYZACJA_ORIGIN, CYFRYZACJA_ORIGIN + CYFRYZACJA_AXIS)
	var midpoint := _w(88.5, 0.0)
	_g = map.terrain_height(midpoint.x, midpoint.y)
	_mode = M_STONE
	var foot := _ground_under(site["zone"][0]) - 0.6
	var ring := PackedVector2Array([_w(0.0, CYFRYZACJA_DEPTH)])
	for span: Vector3 in CYFRYZACJA_SPANS:
		ring.append(_w(span.x, span.z))
		ring.append(_w(span.y, span.z))
	ring.append(_w(177.0, CYFRYZACJA_DEPTH))
	_collide_span(ring, foot, _g + 6.0)
	_prism(ring, foot, _g + CYFRYZACJA_PLINTH, CYFRYZACJA_BASE, Color.TRANSPARENT)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var wall := CYFRYZACJA_LINK if i in [3, 7] else CYFRYZACJA_WALL
		_wall(a, b, _g + CYFRYZACJA_PLINTH, _g + CYFRYZACJA_LINK_DECK, _out(ring, a, b), wall)
	for span: Vector3 in CYFRYZACJA_SPANS:
		var plan := Rect2(span.x, span.z, span.y - span.x, CYFRYZACJA_DEPTH - span.z)
		var solid := _lrect(plan)
		var deck := _g + CYFRYZACJA_WING_DECK
		var rim_height := 0.55
		var rim_colour := CYFRYZACJA_WALL
		if span.z > 0.0:
			deck = _g + CYFRYZACJA_LINK_DECK
			rim_height = 0.4
			rim_colour = CYFRYZACJA_LINK
			_cap(solid, deck, CYFRYZACJA_ROOF.darkened(0.09))
		else:
			_prism(solid, _g + CYFRYZACJA_LINK_DECK, deck, CYFRYZACJA_WALL, CYFRYZACJA_ROOF)
		var outer := _lrect(plan.grow(-0.08))
		var inner := _lrect(plan.grow(-0.52))
		_prism(outer, deck, deck + rim_height, rim_colour, Color.TRANSPARENT)
		for i in inner.size():
			var a := inner[i]
			var b := inner[(i + 1) % inner.size()]
			_wall(a, b, deck, deck + rim_height, -_out(inner, a, b), rim_colour.darkened(0.20))
		_strip(inner, outer, deck + rim_height, rim_colour)
	_cyfryzacja_plant()
	_cyfryzacja_elevations()


## Low rectangular vents north of the deck centreline, with a staggered row behind.
func _cyfryzacja_plant() -> void:
	var deck := _g + CYFRYZACJA_WING_DECK
	var vent := CYFRYZACJA_ROOF.darkened(0.26)
	var vent_top := CYFRYZACJA_ROOF.darkened(0.34)
	var banks := [Vector3(1.5, 33.0, 10), Vector3(62.6, 111.0, 11), Vector3(131.2, 175.8, 12)]
	for bank: Vector3 in banks:
		for u: float in _spread(bank.x, bank.y, int(bank.z)):
			_lbox(u, 5.85, 0.80, 0.70, deck, deck + 1.05, vent, M_STONE, vent_top)
	for u: float in [7.7, 20.4, 32.3, 67.4, 80.4, 93.2, 109.2, 140.3, 151.8, 162.1, 172.1]:
		_lbox(u, 8.2, 0.85, 0.70, deck, deck + 1.0, vent, M_STONE, vent_top)
	_lbox(104.0, 8.6, 2.05, 1.7, deck, deck + 1.8, CYFRYZACJA_LINK, M_STONE, vent)
	_lbox(174.1, 10.4, 1.15, 0.90, deck, deck + 0.75,
			CYFRYZACJA_LINK, M_STONE, CYFRYZACJA_ROOF.lightened(0.18))


## Three four-storey office grids with a lower stair and entrance link between each pair.
func _cyfryzacja_elevations() -> void:
	var along := CYFRYZACJA_AXIS
	var inward := Vector2(-along.y, along.x)
	var office_rows := [_g + 4.85, _g + 8.60, _g + 12.25]
	for i in CYFRYZACJA_SPANS.size():
		var span: Vector3 = CYFRYZACJA_SPANS[i]
		var west := CYFRYZACJA_ORIGIN + along * span.x
		var east := CYFRYZACJA_ORIGIN + along * span.y
		var width := kit_front_out(west + inward * span.z, east + inward * span.z, -inward)
		var rhythm: Array = CYFRYZACJA_NORTH_BAYS[i]
		var cols := kit_rhythm(0.75, width - 0.75, rhythm)
		var link := span.z > 0.0
		var top := CYFRYZACJA_LINK_DECK if link else CYFRYZACJA_WING_DECK
		# The survey shows virtually dark upper offices and a few occupied ground rooms.
		kit_night("public_dark", top)
		if link:
			_cyfryzacja_entry(width, cols, i == 3)
		else:
			kit_casements(cols, [office_rows[0]], 1.91, 0.86,
					CYFRYZACJA_FRAME, CYFRYZACJA_GLASS, Bars.MULLION)
			kit_casements(cols, office_rows.slice(1), 1.91, 0.86,
					CYFRYZACJA_FRAME, CYFRYZACJA_GLASS, Bars.MULLION, false)
			kit_night("industrial", top)
			kit_casements(cols, [_g + 1.15], 1.70, 0.86, CYFRYZACJA_FRAME,
					CYFRYZACJA_GLASS.darkened(0.13), Bars.MULLION, false)
			kit_shade(0.14, width - 0.14, _g + 15.6, 0.17, CYFRYZACJA_WALL)
			for fraction: float in [0.21, 0.49, 0.78]:
				var u := width * fraction
				kit_edge_line(Vector2(u, _g + 3.49), Vector2(u, _g + 3.77), Color("#e0edf5"), 0.32)
		width = kit_front_out(west + inward * CYFRYZACJA_DEPTH, east + inward * CYFRYZACJA_DEPTH, inward)
		var rear := _spread(0.65, width - 0.65, rhythm.size())
		kit_night("public_dark", top)
		kit_panes(rear, office_rows, 1.46, 1.80, CYFRYZACJA_GLASS.darkened(0.11))
		kit_night("industrial", top)
		kit_panes(rear, [_g + 1.20], 1.46, 1.55, CYFRYZACJA_GLASS.darkened(0.16))

	var east := CYFRYZACJA_ORIGIN + along * 177.0
	var gable := kit_front_out(east, east + inward * CYFRYZACJA_DEPTH, along)
	kit_lesenes(0.7, gable - 0.7, _g + 4.1, _g + 14.65, 2, CYFRYZACJA_WALL.darkened(0.12), 1.25)
	for sill: float in office_rows:
		kit_shade(2.1, gable - 2.1, sill - 0.33, 0.08, CYFRYZACJA_WALL.lightened(0.28))


## Both stair links have a warm vestibule. The main entrance A has the wider canopy and two flags.
func _cyfryzacja_entry(width: float, cols: Array, main_entry: bool) -> void:
	var middle := width * 0.5
	var sides := [cols[0], cols[2]]
	kit_casements(cols, [_g + 4.86, _g + 11.96], 1.74, 0.64,
			CYFRYZACJA_FRAME, CYFRYZACJA_GLASS, Bars.MULLION, false)
	kit_casements(sides, [_g + 8.45], 1.8, 0.64, CYFRYZACJA_FRAME, CYFRYZACJA_GLASS, Bars.MULLION, false)
	kit_ribbon(middle - 1.98, middle + 1.98, _g + 8.45, 1.8, 0.99, CYFRYZACJA_FRAME, CYFRYZACJA_GLASS)
	kit_shade(0.15, width - 0.15, _g + 14.9, 0.14, CYFRYZACJA_LINK)
	kit_night("industrial", CYFRYZACJA_LINK_DECK)
	kit_casements(sides, [_g + 1.15], 1.55, 0.62,
			CYFRYZACJA_FRAME, CYFRYZACJA_GLASS.darkened(0.13), Bars.MULLION, false)

	var half := 2.25 if main_entry else 1.65
	kit_lobby(middle - half, middle + half, 2.9, Color("#9b9387"))
	kit_face(0.125)
	kit_lesenes(middle - half - 0.06, middle + half + 0.06, _g + 0.12, _g + 2.9,
			5 if main_entry else 4, CYFRYZACJA_FRAME, 0.10)
	kit_face(0.0)
	kit_canopy(middle, _g + 3.48, 3.2 if main_entry else 2.35, 2.4 if main_entry else 1.65,
			CYFRYZACJA_BASE.darkened(0.18), CYFRYZACJA_BASE)
	if main_entry:
		var flags := [_w(middle + 3.72, 0.02), _w(middle + 5.50, 0.02)]
		var fly := (_a * 0.65 + _b * 0.76).normalized()
		for mount: Vector2 in flags:
			kit_front(mount, mount + fly)
			kit_lesenes(0.02, 1.05, _g + 3.78, _g + 4.14, 1, Color("#f3f1ee"), 1.03)
			kit_lesenes(0.02, 1.05, _g + 3.42, _g + 3.78, 1, Color("#be3945"), 1.03)


# --- Gmach Architektury PW (docs/landmarks/specs/architektura.md) -------------------------------

const ARCHITEKTURA_WALL := Color("#d6cbb7")
const ARCHITEKTURA_ZINC := Color("#626b78")
const ARCHITEKTURA_TILE := Color("#b4664d")
const ARCHITEKTURA_EAVE := 19.7
# The restored Lwowska stone base, pale sashes and recessed glass in the Mapillary/PW photos.
const ARCHITEKTURA_BASE := Color("#a39989")
const ARCHITEKTURA_FRAME := Color("#f2f0e8")
const ARCHITEKTURA_GLASS := Color("#677683")


## The three unnamed mapped outlines share the main building's LoD2 run. Keep their rings here
## so the landmark has the same footprint with the full map and with the prebuilt landmark index.
func _find_architektura_garden() -> void:
	for site: Dictionary in sites:
		if site["key"] != "architektura":
			continue
		var garden: Array[PackedVector2Array] = [
			# Exhibition pavilion and the approach from the Koszykowa wing.
			_pts([-714.0, 1309.3, -714.8, 1316.8, -716.7, 1335.4, -717.4, 1342.4,
				-724.1, 1341.6, -729.3, 1341.0, -726.8, 1315.5, -723.0, 1315.9,
				-722.7, 1312.2, -719.2, 1312.6, -718.9, 1308.9]),
			# Raised connection to the oficyna.
			_pts([-717.4, 1342.4, -718.3, 1350.1, -718.4, 1351.5, -717.9, 1351.7,
				-718.8, 1360.9, -724.9, 1360.5, -724.0, 1349.6, -725.0, 1349.4, -724.1, 1341.6]),
			# Oficyna along the south side of the garden.
			_pts([-718.8, 1360.9, -719.6, 1368.6, -777.3, 1364.6, -776.0, 1355.0,
				-761.6, 1357.0, -761.8, 1358.2, -749.5, 1359.3, -749.5, 1358.6,
				-745.3, 1358.9, -745.4, 1359.6, -725.3, 1361.3, -725.1, 1360.5, -724.9, 1360.5]),
		]
		site["zone"].append_array(garden)
		site["box"] = _box_of(site["zone"])
		site["garden"] = garden
		return


## The main two wings and their roof hierarchy leave the garden open between the outbuildings.
func _build_architektura(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["zone"][0]
	_g = _ground_under(ring)
	_mode = M_STONE
	kit_front(ring[15], ring[18])
	var eave := _g + ARCHITEKTURA_EAVE
	_prism(ring, _g - 0.9, _g + 4.48, ARCHITEKTURA_BASE, Color.TRANSPARENT)
	_prism(ring, _g + 4.48, eave, ARCHITEKTURA_WALL, ARCHITEKTURA_ZINC)
	_collide(ring)
	_hip(13.0, 7.0, 13.08, 7.08, eave, 8.1, ARCHITEKTURA_TILE)
	_hip(7.7, 40.0, 7.65, 26.5, eave, 1.5, ARCHITEKTURA_ZINC)
	_hip(40.4, 16.3, 14.4, 10.4, eave, 2.0, ARCHITEKTURA_ZINC)
	_hip(7.65, 71.15, 9.45, 4.55, eave, 5.1, ARCHITEKTURA_TILE)

	_architektura_hall(eave)
	for v: float in [33.0, 44.5, 55.7, 64.0]:
		_lbox(9.4, v, 0.85, 0.5, eave + 0.55, eave + 2.2, ARCHITEKTURA_ZINC.lightened(0.16))
	for at: Vector2 in [Vector2(34.0, 14.4), Vector2(37.6, 15.7), Vector2(40.8, 14.3)]:
		_lbox(at.x, at.y, 1.0, 0.72, eave + 1.0, eave + 2.65, ARCHITEKTURA_ZINC.lightened(0.19))
	_architektura_garden(site["garden"])
	_architektura_street(ring)
	_architektura_court(ring, site["garden"])


## The tall arched openings of the corner pavilion and the shorter classroom rows of its wings.
func _architektura_street(ring: PackedVector2Array) -> void:
	var width := kit_front_out(ring[15], ring[18], _out(ring, ring[15], ring[18]))
	kit_face(0.023)
	var axes := kit_rhythm(0.9, width - 0.9, [1, 1, 1.16, 1, 1])
	var entry := axes[2]
	var dress := ARCHITEKTURA_BASE.lerp(ARCHITEKTURA_WALL, 0.34)
	_architektura_stone(width, false, entry)
	# The kit's workroom ranks leave a few ground-floor windows on around the porter's desk.
	kit_night("industrial")
	kit_casements(axes, [_g + 1.35], 2.55, 0.90, ARCHITEKTURA_FRAME, ARCHITEKTURA_GLASS,
			Bars.CROSS, true, Color.TRANSPARENT, [Vector2i(2, 0)])
	kit_night("public_dark", ARCHITEKTURA_EAVE)
	for u in axes:
		kit_tenement_window(u, _g + 5.72, 3.22, 1.05, ARCHITEKTURA_FRAME, dress,
				Head.LINTEL, ARCHITEKTURA_GLASS)
		kit_tenement_window(u, _g + 10.60, 5.35, 1.18, ARCHITEKTURA_FRAME, dress,
				Head.ARCH, ARCHITEKTURA_GLASS, Bars.GRID)
	var piers: Array[float] = [0.75, width - 0.75]
	for i in axes.size() - 1:
		piers.append((axes[i] + axes[i + 1]) * 0.5)
	for u in piers:
		kit_lesenes(u - 0.40, u + 0.40, _g + 5.18, _g + 18.42, 1, dress, 0.78)
		kit_ledge(u - 0.53, u + 0.53, _g + 18.11, 0.27, dress, 0.14)
	kit_gateway(entry, _g + 0.09, 2.93, 1.70, dress)
	kit_lobby(entry - 1.21, entry + 1.21, 2.79, Color("#736353"))
	# Bronze kick plates and astragal keep the glass in two leaves below the arch.
	_kquad(entry - 1.21, entry + 1.21, _g + 0.10, _g + 0.94, _face + 0.155, PAL_OAK)
	_kquad(entry - 0.06, entry + 0.06, _g + 0.94, _g + 2.81, _face + 0.155, PAL_OAK)

	width = kit_front_out(ring[14], ring[15], _out(ring, ring[14], ring[15]))
	_architektura_stone(width, false)
	var return_axes := kit_rhythm(0.6, width - 0.6, [-1.1, 1.6, -1.1])
	var central := return_axes[0]
	kit_tenement_window(central, _g + 10.30, 5.50, 1.28, ARCHITEKTURA_FRAME, dress,
			Head.ARCH, ARCHITEKTURA_GLASS, Bars.GRID)
	var lower_axes := kit_rhythm(1.20, width - 1.20, [1, -1.2, 1])
	kit_casements(lower_axes, [_g + 5.65], 2.65, 0.78, ARCHITEKTURA_FRAME, ARCHITEKTURA_GLASS)
	kit_night("industrial")
	kit_casements(lower_axes, [_g + 1.35], 2.65, 0.78, ARCHITEKTURA_FRAME, ARCHITEKTURA_GLASS)
	for u: float in [central - 2.28, central + 2.28, 0.63, width - 0.63]:
		kit_lesenes(u - 0.3, u + 0.3, _g + 5.20, _g + 18.28, 1, dress, 0.58)

	# Endpoints use the mapped facets. They preserve the step at each risalit and the
	# slight angle between the seven- and two-bay runs on the recessed Koszykowa wing.
	for front: Array in [
		[20, 21, [1, 1, 1, 1, 1, 1, 1], 0.78],
		[21, 22, [1, 1], 0.80],
		[12, 13, [1.25, -0.36, 1.25], 1.28],
		[10, 11, [1, 1, 1, 1.11, 1, 1, 1, 1.11, 1, 1, 1, 1.11, 1], 0.82],
		[8, 9, [1, -0.46, 1], 0.83],
		[7, 8, [1, 1.25, 1], 0.99],
	]:
		var a: Vector2 = ring[front[0]]
		var b: Vector2 = ring[front[1]]
		width = kit_front_out(a, b, _out(ring, a, b))
		_architektura_classrooms(width, front[2], front[3], int(front[0]) == 12)


## Pale stone above a rusticated base. The lower courses leave the Koszykowa doorway clear.
func _architektura_stone(width: float, has_attic: bool, entry := -1.0) -> void:
	kit_night("public_dark", ARCHITEKTURA_EAVE)
	for level: float in [0.87, 1.56, 2.25, 2.94, 3.63, 4.26]:
		if entry > 0.0:
			kit_shade(0.07, entry - 2.08, _g + level, 0.065, ARCHITEKTURA_BASE)
			kit_shade(entry + 2.08, width - 0.07, _g + level, 0.065, ARCHITEKTURA_BASE)
		else:
			kit_shade(0.07, width - 0.07, _g + level, 0.065, ARCHITEKTURA_BASE)
	var stone := ARCHITEKTURA_WALL.lerp(ARCHITEKTURA_BASE, 0.46)
	if entry > 0.0 and not has_attic:
		kit_ledge(0.04, entry - 2.08, _g + 4.48, 0.30, stone, 0.14)
		kit_ledge(entry + 2.08, width - 0.04, _g + 4.48, 0.30, stone, 0.14)
	else:
		kit_ledge(0.04, width - 0.04, _g + 4.48, 0.30, stone, 0.14)
	kit_shade(0.08, width - 0.08, _g + 19.23, 0.29, ARCHITEKTURA_WALL)
	kit_ledge(0.03, width - 0.03, _g + 19.24, 0.37, ARCHITEKTURA_WALL.lerp(ARCHITEKTURA_FRAME, 0.24), 0.19)
	if has_attic:
		kit_shade(0.08, width - 0.08, _g + 16.24, 0.32, ARCHITEKTURA_WALL)
		kit_ledge(0.04, width - 0.04, _g + 16.24, 0.25, ARCHITEKTURA_WALL, 0.14)


## Classroom sashes, with shorter lights at the attic and a paired rhythm beside the pavilion.
func _architektura_classrooms(width: float, rhythm: Array, half: float, paired: bool) -> void:
	_architektura_stone(width, true, width * 0.5 if paired else -1.0)
	var axes := kit_rhythm(0.54, width - 0.54, rhythm)
	var bars := Bars.THIRDS if paired else Bars.CROSS
	var surround := ARCHITEKTURA_BASE.lerp(ARCHITEKTURA_WALL, 0.22)
	kit_night("industrial")
	kit_casements(axes, [_g + 1.32], 2.66, half, ARCHITEKTURA_FRAME, ARCHITEKTURA_GLASS,
			Bars.MULLION, false)
	kit_night("public_dark", ARCHITEKTURA_EAVE)
	kit_casements(axes, [_g + 5.92], 3.25, half, ARCHITEKTURA_FRAME, ARCHITEKTURA_GLASS, bars, false, surround)
	kit_casements(axes, [_g + 10.87], 3.25, half, ARCHITEKTURA_FRAME, ARCHITEKTURA_GLASS, bars, true, surround)
	kit_casements(axes, [_g + 16.93], 1.88, half * 0.86, ARCHITEKTURA_FRAME, ARCHITEKTURA_GLASS,
			Bars.MULLION, false)
	if paired:
		var door := width * 0.5
		kit_gateway(door, _g + 0.08, 3.21, 0.87, ARCHITEKTURA_BASE, false)


## Plain punched openings to the garden, with the raised link's distinct glazed strip.
func _architektura_court(ring: PackedVector2Array, garden: Array[PackedVector2Array]) -> void:
	for edge: Vector2i in [Vector2i(1, 8), Vector2i(3, 3), Vector2i(4, 12), Vector2i(6, 2)]:
		var a := ring[edge.x]
		var b := ring[edge.x + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var bays := _spread(0.7, width - 0.7, edge.y)
		kit_night("industrial")
		kit_panes(bays, [_g + 1.44], 1.30, 2.74, ARCHITEKTURA_GLASS)
		kit_night("public_dark")
		kit_panes(bays, [_g + 5.96, _g + 10.87], 1.30, 2.74, ARCHITEKTURA_GLASS)
		kit_panes(bays, [_g + 16.93], 1.24, 1.88, ARCHITEKTURA_GLASS)

	var annex := garden[2]
	# The south rear is one plane. The north garden front follows the two longest runs.
	for edge: Vector2i in [Vector2i(1, 16), Vector2i(3, 4), Vector2i(5, 3), Vector2i(9, 6)]:
		var a := annex[edge.x]
		var b := annex[edge.x + 1]
		var width := kit_front_out(a, b, _out(annex, a, b))
		var bays := _spread(0.6, width - 0.6, edge.y)
		kit_night("industrial")
		kit_panes(bays, [_g + 1.55], 1.55, 2.65, ARCHITEKTURA_GLASS)
		kit_night("public_dark")
		kit_panes(bays, [_g + 6.01, _g + 10.45], 1.55, 2.65, ARCHITEKTURA_GLASS)
	var link := garden[1]
	for i: int in [5, 7]:
		var a := link[i]
		var b := link[i + 1]
		var width := kit_front_out(a, b, _out(link, a, b))
		kit_night("public_dark")
		kit_ribbon(0.48, width - 0.48, _g + 5.24, 2.55, 1.39, ARCHITEKTURA_FRAME.darkened(0.26), ARCHITEKTURA_GLASS)


## The central hall's low monitor has a sheet-metal north slope and paler glazing to the garden.
func _architektura_hall(eave: float) -> void:
	var sill := _g + 21.2
	var corners := _rect(16.65, 16.75, 8.95, 4.0)
	_prism(corners, eave, sill, ARCHITEKTURA_ZINC, Color.TRANSPARENT)
	var ridge_w := _w(7.7, 16.75)
	var ridge_e := _w(25.6, 16.75)
	var r0 := Vector3(ridge_w.x, _g + 24.0, ridge_w.y)
	var r1 := Vector3(ridge_e.x, _g + 24.0, ridge_e.y)
	var nw := Vector3(corners[0].x, sill, corners[0].y)
	var ne := Vector3(corners[1].x, sill, corners[1].y)
	var se := Vector3(corners[2].x, sill, corners[2].y)
	var sw := Vector3(corners[3].x, sill, corners[3].y)
	_quad(nw, ne, r1, r0, (r0 - nw).cross(ne - nw).normalized(), Color("#68676b"))
	var south_normal := (se - sw).cross(r0 - sw).normalized()
	_quad(sw, r0, r1, se, south_normal, Color("#727c80"))
	# Six flush rooflights on the garden slope. The ridge and roof perimeter stay as approved.
	for i in 6:
		var start := (2.08 + float(i) * 2.43) / 17.9
		var end := start + 0.69 / 17.9
		var a := r0.lerp(r1, start).lerp(sw.lerp(se, start), 0.32)
		var b := r0.lerp(r1, end).lerp(sw.lerp(se, end), 0.32)
		var c := r0.lerp(r1, end).lerp(sw.lerp(se, end), 0.62)
		var d := r0.lerp(r1, start).lerp(sw.lerp(se, start), 0.62)
		var lift := south_normal * 0.038
		_quad(a + lift, b + lift, c + lift, d + lift, south_normal, Color("#9ea7a7"))
	var no_uv := Vector2(-1.0, -1.0)
	_tri(nw, r0, sw, Vector3(-_a.x, 0.0, -_a.y), ARCHITEKTURA_ZINC, no_uv, no_uv, no_uv, 24.0)
	_tri(ne, se, r1, Vector3(_a.x, 0.0, _a.y), ARCHITEKTURA_ZINC, no_uv, no_uv, no_uv, 24.0)


## A single-pitch exhibition hall at the east boundary, a raised link and a slate-roofed oficyna.
func _architektura_garden(garden: Array[PackedVector2Array]) -> void:
	var exhibition := garden[0]
	var link := garden[1]
	var oficyna := garden[2]
	var pavilion := PackedVector2Array([exhibition[6], exhibition[1], exhibition[3], exhibition[5]])
	var low := _g + 9.4
	var high := _g + 16.1
	var neck := PackedVector2Array([exhibition[0], pavilion[1], pavilion[0],
		exhibition[7], exhibition[8], exhibition[9], exhibition[10]])
	_prism(neck, _g - 0.8, _g + 8.6, ARCHITEKTURA_WALL, ARCHITEKTURA_ZINC)
	_prism(pavilion, _g - 0.8, low, ARCHITEKTURA_WALL.lightened(0.12), Color.TRANSPARENT)
	var a := Vector3(pavilion[0].x, low, pavilion[0].y)
	var b := Vector3(pavilion[1].x, high, pavilion[1].y)
	var c := Vector3(pavilion[2].x, high, pavilion[2].y)
	var d := Vector3(pavilion[3].x, low, pavilion[3].y)
	var no_uv := Vector2(-1.0, -1.0)
	_quad(a, b, c, d, (d - a).cross(b - a).normalized(), Color("#9c4b42"))
	_wall(pavilion[1], pavilion[2], low, high, _out(pavilion, pavilion[1], pavilion[2]), ARCHITEKTURA_WALL)
	_tri(a, Vector3(b.x, low, b.z), b, Vector3(-_b.x, 0.0, -_b.y), ARCHITEKTURA_WALL,
			no_uv, no_uv, no_uv, high - _g)
	_tri(d, c, Vector3(c.x, low, c.z), Vector3(_b.x, 0.0, _b.y), ARCHITEKTURA_WALL,
			no_uv, no_uv, no_uv, high - _g)
	_collide(exhibition)

	_prism(link, _g + 4.0, _g + 9.8, Color("#91999a"), ARCHITEKTURA_ZINC.darkened(0.13))
	_soffit(link, _g + 4.0, Color("#777775"))

	var eave := _g + 15.2
	var width := kit_front(oficyna[2], oficyna[1])
	_prism(oficyna, _g - 0.8, eave, ARCHITEKTURA_WALL, ARCHITEKTURA_ZINC.darkened(0.08))
	_gable(0.85, width - 0.2, -4.05, 3.65, eave, 4.8, ARCHITEKTURA_WALL, ARCHITEKTURA_ZINC.darkened(0.14))
	_collide(oficyna)


# --- Gmach Inżynierii Środowiska PW (docs/landmarks/specs/inz_srodowiska.md) ---------------------

const INZ_SRODOWISKA_WALL := Color("#b6b1a6")
const INZ_SRODOWISKA_ROOF := Color("#555a61")
const INZ_SRODOWISKA_PV := Color("#3d4c5e")
# Courtyard mosaic and aluminium glazing in the October 2022 campus photos.
const INZ_SRODOWISKA_MOSAIC := Color("#3f8289")
const INZ_SRODOWISKA_FRAME := Color("#e1e3de")
const INZ_SRODOWISKA_GLASS := Color("#637983")


## Keep the mapped L as a single body under the roof step, with neither adjacent hall in its zone.
func _build_inz_srodowiska(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["zone"][0]
	_g = _ground_under(ring)
	_mode = M_STONE
	kit_front(ring[0], ring[-1])
	var neck := _g + 29.4
	var south := _g + 30.7
	var west := _g + 41.5
	_prism(ring, _g - 0.8, neck, INZ_SRODOWISKA_WALL, Color.TRANSPARENT)
	_collide(ring)

	var street_ring := _largest(Geometry2D.intersect_polygons(ring, _lrect(Rect2(-2.0, -16.55, 77.0, 19.0))))
	var west_ring := _largest(Geometry2D.intersect_polygons(ring, _lrect(Rect2(-2.0, -68.0, 22.0, 44.95))))
	var neck_ring := _largest(Geometry2D.intersect_polygons(ring, _lrect(Rect2(-2.0, -23.05, 77.0, 6.5))))
	_cap(neck_ring, neck, Color("#77776e"))
	_inz_srodowiska_deck(street_ring, neck, south)
	_inz_srodowiska_deck(west_ring, neck, west)

	# Grouped PV rows on the street roof and two smaller fields by the high wing's service heads.
	for bank: Vector4 in [Vector4(18.0, -3.5, 3.4, 1.15), Vector4(29.0, -3.6, 5.8, 1.2),
			Vector4(43.0, -3.6, 6.5, 1.25), Vector4(58.0, -3.7, 4.9, 1.15),
			Vector4(22.0, -8.1, 7.2, 0.95), Vector4(46.5, -11.6, 4.9, 1.4),
			Vector4(59.5, -12.2, 5.3, 1.35)]:
		_lbox(bank.x, bank.y, bank.z, bank.w, south - 0.1, south + 0.6,
				INZ_SRODOWISKA_PV.darkened(0.15), M_STONE, INZ_SRODOWISKA_PV)
	for at: Vector2 in [Vector2(5.1, -38.0), Vector2(5.1, -54.5)]:
		_lbox(at.x, at.y, 1.65, 4.7, west - 0.1, west + 0.5,
				INZ_SRODOWISKA_PV.darkened(0.15), M_STONE, INZ_SRODOWISKA_PV)
	# The main deck's lighter centre group and the small vents north of the elbow.
	_lbox(42.0, -7.4, 5.4, 1.05, south - 0.1, south + 0.68,
			INZ_SRODOWISKA_ROOF, M_STONE, Color("#777f84"))
	for v: float in [-4.4, -8.0, -11.8, -14.0]:
		_lbox(8.6, v, 0.48, 0.61, south - 0.1, south + 0.42, INZ_SRODOWISKA_WALL)
	for at: Vector2 in [Vector2(12.2, -35.1), Vector2(12.4, -49.8)]:
		_lbox(at.x, at.y, 1.85, 2.45, west - 0.1, west + 2.05,
				INZ_SRODOWISKA_WALL, M_STONE, INZ_SRODOWISKA_ROOF.lightened(0.22))

	# Three compact triplets on the tall wing above the neck, seen on the aerial street side.
	var elbow := _edge_facing(west_ring, _b, 8.0)
	var width := kit_front_out(west_ring[elbow], west_ring[(elbow + 1) % west_ring.size()], _b)
	kit_night("public_dark", 41.5)
	var slots := kit_rhythm(width * 0.5 - 1.36, width * 0.5 + 1.36, [1, 1, 1])
	_inz_srodowiska_ribbons(slots, [Vector2i(0, 2)], 3, 31.65, 3.72, 1.0)
	_inz_srodowiska_nowowiejska(ring)
	_inz_srodowiska_approach(ring)
	_inz_srodowiska_courtyard(ring)


## The long openings and photovoltaic spandrels of the Nowowiejska wing.
func _inz_srodowiska_nowowiejska(ring: PackedVector2Array) -> void:
	var width := kit_front_out(ring[12], ring[0], _out(ring, ring[12], ring[0]))
	kit_night("public_dark", 30.7)
	kit_ledge(0.07, width - 0.07, _g - 0.14, 0.93, INZ_SRODOWISKA_WALL.darkened(0.14), 0.10)
	kit_shade(0.12, width - 0.12, _g + 30.30, 0.31, INZ_SRODOWISKA_WALL)

	var street := kit_rhythm(0.58, width - 0.58,
			[1, 1, 1, 1, 1, 1, -0.6,
			1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.6,
			1, 1, 1, 1, 1, 1])
	var pitch := street[1] - street[0]
	var fields: Array[Vector2i] = [Vector2i(0, 5), Vector2i(6, 22), Vector2i(23, 28)]
	_inz_srodowiska_ribbons(street, fields, 6, 6.38, 4.04, 1.78)
	for row in range(3, 6):
		var y := _g + 6.38 + float(row) * 4.04
		_kquad(street[6] - 0.47 * pitch, street[22] + 0.47 * pitch, y - 1.64, y - 0.19,
				0.051, INZ_SRODOWISKA_PV)
		for i in range(7, 22, 3):
			var seam := (street[i] + street[i + 1]) * 0.5
			_kquad(seam - 0.027, seam + 0.027, y - 1.61, y - 0.22, 0.078,
					INZ_SRODOWISKA_PV.lightened(0.25))
	var y := _g + 27.9
	_kquad(street[0] - 0.47 * pitch, street[5] + 0.47 * pitch, y + 0.79, y + 1.60, 0.051,
			INZ_SRODOWISKA_PV)

	var ground_bays := kit_rhythm(0.50, width - 0.50, [
		1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	# Keep the ground-floor lab occupancy sparse so the entrance reads after hours.
	kit_night("industrial")
	for u in ground_bays:
		kit_casement(u - 0.43, _g + 1.08, 3.08, 0.76, INZ_SRODOWISKA_FRAME,
				INZ_SRODOWISKA_GLASS, Bars.TEE, false)
		_kquad(u + 0.46, u + 1.37, _g + 1.07, _g + 4.18, 0.043,
				INZ_SRODOWISKA_MOSAIC.lerp(INZ_SRODOWISKA_WALL, 0.44))
	kit_shade(0.08, width - 0.08, _g + 4.59, 0.31, INZ_SRODOWISKA_WALL)


## Shared repeated rows of this building. Each range is one continuous band between blind piers.
func _inz_srodowiska_ribbons(bays: Array[float], fields: Array[Vector2i], floors: int,
		first_sill: float, floor_height: float, pane_height: float) -> void:
	var pitch := bays[1] - bays[0]
	for row in floors:
		var sill := _g + first_sill + float(row) * floor_height
		for field in fields:
			kit_ribbon(bays[field.x] - 0.47 * pitch, bays[field.y] + 0.47 * pitch, sill, pane_height, pitch,
					INZ_SRODOWISKA_FRAME, INZ_SRODOWISKA_GLASS)


## Campus entrance, the tall western curtains and the small panes in the mostly blind north end.
func _inz_srodowiska_approach(ring: PackedVector2Array) -> void:
	var width := kit_front_out(ring[0], ring[1], _out(ring, ring[0], ring[1]))
	kit_night("public_dark", 30.7)
	var short_bays := kit_rhythm(0.65, width - 0.65, [1, 1, -1.9, 1, 1])
	_inz_srodowiska_ribbons(short_bays, [Vector2i(0, 1), Vector2i(2, 3)], 6, 6.38, 4.04, 1.78)
	var door := width * 0.52
	kit_lesenes(door - 2.79, door + 2.79, _g + 0.58, _g + 3.97, 2,
			INZ_SRODOWISKA_WALL.darkened(0.24), 0.46)
	kit_gateway(door, _g + 0.54, 3.02, 1.91, INZ_SRODOWISKA_WALL.darkened(0.27), false)
	kit_lobby(door - 1.78, door + 1.78, 3.53, Color("#716150"))
	for u: float in [door - 0.89, door, door + 0.89]:
		_kquad(u - 0.045, u + 0.045, _g + 0.57, _g + 3.54, 0.15, INZ_SRODOWISKA_FRAME.darkened(0.35))
	kit_canopy(door, _g + 4.48, 2.98, 1.75, INZ_SRODOWISKA_ROOF, INZ_SRODOWISKA_WALL)
	for step in 3:
		var reach := 1.28 - float(step) * 0.33
		var y := _g + float(step) * 0.18
		_kbox(door - 2.43, door + 2.43, -0.05, reach, y - 0.04, y + 0.18,
				INZ_SRODOWISKA_WALL.darkened(0.14))

	width = kit_front_out(ring[5], ring[6], _out(ring, ring[5], ring[6]))
	kit_night("public_dark", 41.5)
	var west := kit_rhythm(0.75, width - 0.75,
			[1, 1, 1, 1, 1, 1, 1, -0.86, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	var west_fields: Array[Vector2i] = [Vector2i(0, 6), Vector2i(7, 18)]
	_inz_srodowiska_ribbons(west, west_fields, 9, 5.94, 3.92, 1.92)
	kit_night("industrial")
	_inz_srodowiska_ribbons(west, west_fields, 1, 1.30, 3.92, 2.96)
	kit_ledge(0.08, width - 0.08, _g - 0.14, 1.00, INZ_SRODOWISKA_WALL.darkened(0.19), 0.10)
	kit_shade(0.10, width - 0.10, _g + 40.98, 0.38, INZ_SRODOWISKA_WALL)

	width = kit_front_out(ring[6], ring[7], _out(ring, ring[6], ring[7]))
	var stair_axis := kit_rhythm(0.48, width - 0.48, [-3, 1, -2])
	var u := stair_axis[0]
	kit_ledge(0.08, width - 0.08, _g - 0.12, 0.96, INZ_SRODOWISKA_WALL.darkened(0.20), 0.10)
	for floor_no in 9:
		var sill := _g + 2.78 + float(floor_no) * 3.94
		_kquad(u - 0.86, u + 0.86, sill - 0.13, sill + 1.39, 0.045,
				INZ_SRODOWISKA_WALL.darkened(0.28))
		kit_crown_band(sill, sill + 1.25, Color("#516977"), u - 0.71, u + 0.71)
		_kquad(u - 0.045, u + 0.045, sill, sill + 1.25, 0.14, INZ_SRODOWISKA_FRAME)
	kit_ledge(u - 1.02, u + 1.02, _g + 2.49, 0.18, INZ_SRODOWISKA_ROOF, 0.33)


## The two shades of water-coloured masonry between the ribbons on the campus side.
func _inz_srodowiska_courtyard(ring: PackedVector2Array) -> void:
	var width := kit_front_out(ring[7], ring[8], _out(ring, ring[7], ring[8]))
	kit_night("public_dark", 41.5)
	var east := kit_rhythm(0.65, width - 0.65, [1, 1, 1, 1, 1, 1, -1.35, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	var fields: Array[Vector2i] = [Vector2i(0, 5), Vector2i(6, 15)]
	_inz_srodowiska_ribbons(east, fields, 9, 5.94, 3.92, 1.92)
	kit_night("industrial")
	_inz_srodowiska_ribbons(east, fields, 1, 1.31, 3.92, 2.95)
	var pitch := east[1] - east[0]
	var inset := (east[5] + east[6]) * 0.5
	_kquad(inset - 0.64 * pitch, inset + 0.64 * pitch, _g + 0.97, _g + 39.35, 0.033,
			INZ_SRODOWISKA_MOSAIC)
	for i in 5:
		var y := _g + 1.02 + float(i) * 7.72
		_kquad(inset - 0.64 * pitch, inset + 0.64 * pitch, y, y + 3.84, 0.061,
				INZ_SRODOWISKA_MOSAIC.lerp(INZ_SRODOWISKA_PV, 0.39))

	width = kit_front_out(ring[10], ring[11], _out(ring, ring[10], ring[11]))
	kit_night("public_dark", 30.7)
	var b := kit_rhythm(0.65, width - 0.65, [1, 1, 1, 1, 1, -1.2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	kit_panes(b, [_g + 6.38, _g + 10.42, _g + 14.46, _g + 18.50, _g + 22.54, _g + 26.58],
			3.14, 1.86, INZ_SRODOWISKA_GLASS)
	kit_night("industrial")
	kit_panes(b, [_g + 1.23], 2.20, 2.8, INZ_SRODOWISKA_GLASS)
	inset = (b[4] + b[5]) * 0.5
	_kquad(inset - 1.38, inset + 1.38, _g + 0.99, _g + 28.55, 0.031, INZ_SRODOWISKA_MOSAIC)


## A low concrete roof rim with an inset dark membrane, all in the building surface.
func _inz_srodowiska_deck(ring: PackedVector2Array, bottom: float, deck: float) -> void:
	var top := deck + 0.45
	var inner := _inset_ring(ring, 0.26)
	_prism(ring, bottom, top, INZ_SRODOWISKA_WALL, Color.TRANSPARENT)
	_cap(inner, deck, INZ_SRODOWISKA_ROOF)
	_strip(inner, ring, top, INZ_SRODOWISKA_WALL.lightened(0.13))
	for i in inner.size():
		var a := inner[i]
		var b := inner[(i + 1) % inner.size()]
		_wall(a, b, deck, top, -_out(inner, a, b), INZ_SRODOWISKA_ROOF.lightened(0.08))
# --- Kamienica Krakowiacy i Górale (docs/landmarks/specs/krakowiacy.md) ---------------------------
const KRAKOWIACY_STREET_WALL := Color("#ddd9d0")  # Restored plaster on the Mokotowska panorama.
const KRAKOWIACY_YARD_WALL := Color("#b2a79a")
const KRAKOWIACY_STREET_ROOF := Color("#686a70")
const KRAKOWIACY_YARD_ROOF := Color("#868b8b")  # Light zinc on the top view's long west range.
const KRAKOWIACY_ACCENT := Color("#9c8c78")
const KRAKOWIACY_FRAME := Color("#55433b")
const KRAKOWIACY_GLASS := Color("#687784")


## The Mokotowska house and its narrow west ranges enclose the south side of the shared yard.
func _build_krakowiacy(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var street_eave := _g + 15.6
	var yard_eave := _g + 14.9
	var yard_axis := Vector2(0.9814, -0.1922)
	var yard_end := Vector2(-226.7, 969.1)
	kit_front(yard_end, yard_end + yard_axis)
	var seam := _w(40.36, 4.69)
	var wing := PackedVector2Array([seam])
	wing.append_array(outline.slice(9, 29))
	var street := outline.slice(0, 9)
	street.append(seam)
	street.append_array(outline.slice(28))
	_prism(kit_ccw(wing), _g - 0.9, yard_eave, KRAKOWIACY_YARD_WALL, KRAKOWIACY_YARD_ROOF)
	_prism(kit_ccw(street), _g - 0.9, street_eave, KRAKOWIACY_STREET_WALL, KRAKOWIACY_STREET_ROOF)

	# The lateral range is shallow; the crosswing reaches into the yard under its own hip.
	_hip(20.18, 2.35, 20.12, 2.34, yard_eave, 1.8, KRAKOWIACY_YARD_ROOF)
	_hip(23.56, -4.7, 6.18, 7.15, yard_eave, 3.0, KRAKOWIACY_YARD_ROOF.darkened(0.18))
	var width := kit_front(outline[7], outline[5])
	_hip(11.85, -3.5, 11.85, 3.55, street_eave, 2.35, KRAKOWIACY_STREET_ROOF)
	_hip(8.0, -9.45, 8.0, 4.75, street_eave, 1.9, KRAKOWIACY_STREET_ROOF.lightened(0.08))
	_krakowiacy_mokotowska(width)
	_krakowiacy_oficyny(outline, yard_eave)
	_collide(outline)


## Ten axes across Mokotowska, including the two projecting stone loggia stacks.
func _krakowiacy_mokotowska(width: float) -> void:
	var wall := KRAKOWIACY_STREET_WALL
	var trim := KRAKOWIACY_ACCENT.lightened(0.24)
	var frame := KRAKOWIACY_FRAME
	var base := KRAKOWIACY_ACCENT.lerp(wall, 0.44)
	var columns := kit_rhythm(0.4, width - 0.4, [1, 1, 1.32, 1, 0.72, 0.72, 1, 1.32, 1, 1])
	kit_night("flats_warm", 15.6)
	kit_flat(6.0)
	_kquad(0.02, width - 0.02, _g - 0.7, _g + 4.52, 0.027, base)
	kit_ledge(0.04, width - 0.04, _g + 0.15, 0.36, KRAKOWIACY_ACCENT, 0.08)
	kit_ledge(0.04, width - 0.04, _g + 4.44, 0.28, wall, 0.27)
	_kquad(0.1, width - 0.1, _g + 4.28, _g + 4.44, 0.054, base.darkened(0.27))
	for y: float in [8.66, 11.89]:
		_kquad(0.06, width - 0.06, _g + y, _g + y + 0.12, 0.067, trim)
	kit_ledge(0.04, width - 0.04, _g + 15.03, 0.39, wall.lightened(0.12), 0.41)
	kit_shade(0.1, width - 0.1, _g + 15.04, 0.3, wall)
	for row in 3:
		var y: float = _g + [5.16, 8.96, 12.19][row]
		var h: float = [2.3, 1.86, 1.35][row]
		var head: int = [Head.HOOD, Head.LINTEL, Head.ARCH][row]
		for i in columns.size():
			var u := columns[i]
			if i == 2 or i == 7:
				kit_loggia(u, y, h + 0.58, 1.08, Rail.SOLID, trim, wall, KRAKOWIACY_GLASS)
				kit_balcony_run(u - 1.27, u + 1.27, y, Rail.SOLID, wall, trim, 0.67, wall)
				kit_face(0.69)
				kit_lesenes(u - 1.05, u + 1.05, y + 0.19, y + 0.88, 3, trim.darkened(0.16), 0.12)
				kit_face(0.0)
			else:
				var half := 0.40 if i in [4, 5] else 0.56
				kit_tenement_window(u, y, h, half, frame, trim, head, KRAKOWIACY_GLASS, Bars.MULLION)
	var pair := (columns[4] + columns[5]) * 0.5
	kit_balcony_run(columns[4] - 0.48, columns[5] + 0.48, _g + 8.91, Rail.SCREEN, frame, trim, 0.58, wall)
	_krakowiacy_shop_base(width, columns, pair, trim, base)
	for i: int in [2, 7]:
		var u := columns[i]
		for side: float in [-1.0, 1.0]:
			var pier := u + side * 1.08
			_kbox(pier - 0.12, pier + 0.12, 0.4, 0.65, _g + 5.23, _g + 14.51, wall)
		_krakowiacy_atlantes(u, i == 7)


## The restored shop arches, dark carriage gate, and narrow warm glass within the door.
func _krakowiacy_shop_base(width: float, columns: Array[float], gate: float, trim: Color, base: Color) -> void:
	for y: float in [1.40, 1.94, 2.48, 3.02, 3.57, 4.1]:
		_kquad(0.11, width - 0.11, _g + y, _g + y + 0.045, 0.054, base.darkened(0.18))
	kit_face(0.054)
	kit_night("retail_podium", 4.6)
	for i: int in [0, 2, 3, 6, 7, 9]:
		var y := _g + (1.0 if i in [0, 3, 6, 9] else 0.82)
		kit_tenement_window(columns[i], y, _g + 3.36 - y, 0.61, KRAKOWIACY_FRAME,
				trim, Head.ARCH, Color("#535348"), Bars.MULLION)
	for i: int in [1, 8]:
		kit_gateway(columns[i], _g + 0.69, 2.58, 0.53, trim)
	kit_gateway(gate, _g + 0.63, 2.56, 1.02, trim)
	kit_crown_band(_g + 2.53, _g + 2.94, Color("#ac8860"), gate - 0.68, gate + 0.68)
	kit_face(0.177)
	kit_lesenes(gate - 0.7, gate + 0.7, _g + 2.53, _g + 2.94, 3, KRAKOWIACY_FRAME, 0.05)
	for i: int in [0, 3, 6]:
		kit_shopfront(columns[i], _g + 1.06, _g + 2.82, 0.55, KRAKOWIACY_FRAME,
				Color("#575849"), Color("#414042"), Color("#393938"))
	kit_face(0.0)


## The two pairs of stone figures carry the lower loggia slabs. Hats and raised arms distinguish
## the two costumes at street scale.
func _krakowiacy_atlantes(u: float, highlanders: bool) -> void:
	var pale := KRAKOWIACY_STREET_WALL.lightened(0.11)
	kit_ledge(u - 1.46, u + 1.46, _g + 1.27, 0.24, pale, 0.54)
	for side: float in [-1.0, 1.0]:
		var hip := u + side * 1.12
		var shoulder := hip + side * 0.07
		var torso_base := _rect(hip, 0.32, 0.24, 0.18)
		var torso_top := _rect(shoulder, 0.34, 0.26, 0.19)
		_frustum(torso_base, _g + 2.61, torso_top, _g + 4.03, pale)
		var at := func(x: float, y: float, depth: float) -> Vector3:
			var p := _w(x, depth)
			return Vector3(p.x, _g + y, p.y)
		for offset: float in [-0.13, 0.13]:
			_beam(at.call(hip + offset * 1.16, 1.48, 0.34),
					at.call(hip + offset, 2.66, 0.31), 0.2, pale.darkened(0.07), false)
		_lbox(shoulder - side * 0.05, 0.36, 0.15, 0.14, _g + 4.00, _g + 4.43, pale)
		var hat := _rect(shoulder - side * 0.05, 0.36, 0.23 if highlanders else 0.18, 0.18)
		_pyramid(hat, _g + 4.4, _g + (4.52 if highlanders else 4.66), pale.darkened(0.09))
		var elbow: Vector3 = at.call(shoulder + side * 0.34, 4.42, 0.38)
		_beam(at.call(shoulder + side * 0.2, 3.75, 0.34), elbow, 0.16, pale, false)
		_beam(elbow, at.call(shoulder + side * 0.09, 4.99, 0.45), 0.14, pale, false)


## The court walls carry simple openings. A lit stair strip marks the bend of the rear ranges.
func _krakowiacy_oficyny(outline: PackedVector2Array, eave: float) -> void:
	for i: int in [15, 19, 20, 21, 27, 28]:
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var width := kit_front_out(a, b, _out(outline, a, b))
		kit_night("flats_warm", eave - _g)
		kit_flat(6.0)
		var cols := _spread(0.28, width - 0.28, 3 if i == 20 else 2)
		kit_panes(cols, [_g + 2.18, _g + 5.45, _g + 8.63, _g + 11.73], 1.05, 1.68, Color("#686864"))
		if i == 27:
			kit_stair_strip(width * 0.5, _g + 2.7, _g + 14.09, 0.43, KRAKOWIACY_FRAME,
					Color("#93806b"), 2.85)


# --- Rezydencja Foksal (docs/landmarks/specs/rez_foksal.md) -------------------------------------

const REZ_FOKSAL_WALL := Color("#c9c3b4")  # the warm sandstone in the Kopernika corner photo
const REZ_FOKSAL_DECK := Color("#777570")
const REZ_FOKSAL_ACCENT := Color("#886c5b")
const REZ_FOKSAL_FRAME := Color("#393b40")
const REZ_FOKSAL_GLASS := Color("#576875")
const REZ_FOKSAL_ROWS := [7.87, 10.88, 13.89, 16.90]


func _build_rez_foksal(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var origin := Vector2(-265.6, -35.1)
	kit_front(origin, origin + Vector2(0.9542, -0.2991))
	# Local depth runs negative into the block from Przybosia.
	var kopernika := [[0.0, 0.0], [52.7, -0.05], [52.7, -4.4], [55.0, -4.8],
		[54.9, -27.8], [52.9, -27.8], [52.9, -33.5], [40.5, -33.1]]
	var base := kit_ccw(_lpoly(kopernika + [[12.6, -33.1], [12.6, -43.6], [-0.25, -43.6], [-0.25, -33.1]]))
	var body := kit_ccw(_lpoly(kopernika + [[40.5, -18.6], [12.6, -18.6],
		[12.6, -33.1], [-0.25, -33.1]]))
	var court := kit_ccw(_lpoly([[12.6, -18.6], [40.5, -18.6], [40.5, -33.1], [12.6, -33.1]]))
	var planting := _ring_out(court, -0.65)
	var annex := kit_ccw(_lpoly([[-0.25, -33.1], [12.6, -33.1], [12.6, -43.6], [-0.25, -43.6]]))
	var podium := _g + 7.5
	var cornice := _g + 19.9
	var attic := _g + 22.4
	_prism(base, _g - 1.0, podium, REZ_FOKSAL_WALL.darkened(0.08), Color.TRANSPARENT)
	_cap(planting, podium, Color("#4f5546"))
	_strip(planting, court, podium, Color("#8d8a7f"))
	_prism(body, podium, cornice, REZ_FOKSAL_WALL, REZ_FOKSAL_DECK)
	_prism(annex, podium, _g + 17.2, REZ_FOKSAL_WALL, Color.TRANSPARENT)
	_gable(-0.25, 12.6, -38.35, 5.25, _g + 17.2, 1.8, REZ_FOKSAL_WALL, Color("#7b878e"))
	var upper := kit_ccw(_lpoly([[1.25, -2.9], [51.3, -2.9], [51.3, -5.4], [54.0, -5.7],
		[53.85, -25.0], [41.5, -25.0], [41.5, -18.8], [11.75, -18.8],
		[11.75, -31.5], [1.25, -31.5]]))
	_prism(upper, cornice, attic, REZ_FOKSAL_WALL, REZ_FOKSAL_DECK.darkened(0.1))
	_lbox(6.55, -16.0, 4.95, 11.9, attic, _g + 26.2, Color("#53575b"), M_STONE,
			Color("#a29b8c"))
	_lbox(48.3, -14.8, 3.65, 8.35, attic, _g + 26.6, Color("#4d5155"), M_STONE,
			Color("#555956"))
	for depth: float in [-10.25, -19.3]:
		_lbox(48.5, depth, 1.45, 3.0, _g + 26.6, _g + 26.95, Color("#9fa6a5"))
	_lbox(27.0, -10.25, 10.1, 1.2, attic, attic + 0.8, Color("#939a9c"))
	_lbox(18.1, -13.0, 1.2, 1.55, attic, attic + 0.8, Color("#939a9c"))
	_lbox(39.4, -12.6, 1.65, 2.15, attic, attic + 1.25, Color("#a2a39d"))
	_lbox(7.0, -17.05, 2.25, 3.4, _g + 26.2, _g + 27.1, Color("#8b8d89"))
	_collide(base)
	_rez_foksal_facades()


func _rez_foksal_facades() -> void:
	var street := _lpoly([[0.0, 0.0], [52.7, -0.05], [52.7, -4.4], [55.0, -4.8],
		[54.9, -27.8], [52.9, -27.8], [52.9, -33.5], [40.5, -33.1],
		[12.6, -33.1], [-0.25, -33.1], [-0.25, -43.6], [12.6, -43.6]])
	var court := _lpoly([[12.6, -18.6], [40.5, -18.6]])
	var upper := _lpoly([[1.25, -31.5], [1.25, -2.9], [51.3, -2.9],
		[54.0, -5.7], [53.85, -25.0]])

	var width := kit_front(street[0], street[1])
	_rez_foksal_street(width, [1, 0.8, 1.2, -0.35, 1, 0.8, 1.2, -0.35,
		1, 0.8, 1.2, -0.35, 1, 0.8, 1.2],
		[Vector2i(0, 2), Vector2i(3, 5), Vector2i(6, 8), Vector2i(9, 11)],
		[1, 4, 7, 10], [2, 5, 8])
	for u: float in kit_rhythm(1.5, width - 1.5, [1.1, 0.8, 1, 1, 0.85, 1.2]):
		kit_shopfront(u, _g + 0.15, _g + 3.06, 2.65, REZ_FOKSAL_FRAME,
				REZ_FOKSAL_GLASS, REZ_FOKSAL_ACCENT.darkened(0.15))

	width = kit_front(street[9], street[0])
	# This frame faces Gałczyńskiego from the annex toward Przybosia.
	_rez_foksal_street(width, [1, 1, 1, 1, 1, 1, -0.4, 0.8],
			[Vector2i(0, 5), Vector2i(6, 6)], [], [])
	for u: float in kit_rhythm(0.9, width - 0.8, [1, -0.8, 1, 1.25]):
		kit_shopfront(u, _g + 0.15, _g + 3.06, 2.10, REZ_FOKSAL_FRAME,
				REZ_FOKSAL_GLASS, REZ_FOKSAL_ACCENT.darkened(0.15))

	width = kit_front(street[3], street[4])
	var kopernika := [-0.55, 1.05, 0.75, 0.75, 0.75, 0.75, 1.05, -0.55]
	_rez_foksal_street(width, kopernika, [Vector2i(0, 5)], [2, 3], [])
	var columns := kit_rhythm(0.85, width - 0.85, kopernika)
	kit_face(0.16)
	for i in columns.size() - 1:
		var u := (columns[i] + columns[i + 1]) * 0.5
		var pier := 0.40 if i in [0, 4] else 0.26
		kit_lesenes(u - pier * 0.5, u + pier * 0.5, _g + 7.58, _g + 19.52, 1, REZ_FOKSAL_WALL, pier)
	kit_face(0.0)
	var door := width * 0.5
	kit_lobby(door - 2.25, door + 2.25, 3.42, Color("#b9a38b"))
	kit_face(0.15)
	kit_lesenes(door - 2.33, door + 2.33, _g + 0.10, _g + 3.45, 4, REZ_FOKSAL_FRAME, 0.12)
	kit_face(0.0)
	for u: float in [width * 0.20, width * 0.80]:
		kit_shopfront(u, _g + 0.15, _g + 3.06, 1.59, REZ_FOKSAL_FRAME,
				REZ_FOKSAL_GLASS, REZ_FOKSAL_ACCENT)

	for edge: Vector2i in [Vector2i(1, 2), Vector2i(5, 6), Vector2i(10, 9)]:
		width = kit_front(street[edge.x], street[edge.y])
		kit_flat(6.0)
		kit_night("flats_warm")
		var annex := edge.x == 10
		var bays := kit_rhythm(0.35, width - 0.35, [0.85, 0.85] if annex else [0.8])
		var rows := [_g + 4.4, _g + 7.87, _g + 10.88, _g + 13.89]
		if not annex:
			rows.append(_g + 16.9)
		kit_casements(bays, rows, 2.19, 0.91, REZ_FOKSAL_FRAME, REZ_FOKSAL_GLASS,
				Bars.MULLION, false)

	for edge: Vector2i in [Vector2i(0, 1), Vector2i(1, 2), Vector2i(3, 4)]:
		width = kit_front(upper[edge.x], upper[edge.y])
		kit_flat(6.0)
		kit_night("flats_warm")
		var bays := kit_rhythm(1.6, width - 1.6, [1.1, 1, 1, 1, -0.9, 1, 1, 1, 1.1]
				if edge.x == 1 else [0.9, 1, 1, -0.7, 1, 1, 0.9])
		kit_casements(bays, [_g + 20.35], 1.55, 0.74, REZ_FOKSAL_FRAME,
				REZ_FOKSAL_GLASS, Bars.NONE, false)

	# The quieter courtyard elevations have punched glass and a narrow lit stair stack.
	var inner := [PackedVector2Array([court[1], court[0]]), PackedVector2Array([court[0], street[8]]),
		PackedVector2Array([street[7], court[1]]), PackedVector2Array([street[6], street[7]])]
	for i in inner.size():
		width = kit_front(inner[i][0], inner[i][1])
		kit_night("flats_warm")
		var bays := _spread(0.8, width - 0.8, [7, 4, 4, 3][i])
		if i == 3:
			var stair: float = bays.pop_back()
			kit_lesenes(stair - 0.59, stair + 0.59, _g + 3.60, _g + 19.15, 1,
					REZ_FOKSAL_FRAME, 1.18)
			for landing in 6:
				var y := _g + 3.68 + landing * 2.59
				kit_crown_band(y, y + 2.43, Color("#938677"), stair - 0.51, stair + 0.51)
		kit_panes(bays, [_g + 8.0, _g + 11.05, _g + 14.10, _g + 17.15],
				1.25, 1.98, REZ_FOKSAL_GLASS)
	width = kit_front(street[7], street[8])
	kit_night("flats_warm")
	kit_panes(_spread(0.65, width - 0.65, 9), [_g + 1.45, _g + 4.46],
			1.36, 2.1, REZ_FOKSAL_GLASS)
	width = kit_front(street[11], street[10])
	kit_night("flats_warm")
	kit_panes(_spread(0.8, width - 0.8, 3), [_g + 4.4, _g + 7.9, _g + 10.9, _g + 13.9],
			1.15, 1.92, REZ_FOKSAL_GLASS)


func _rez_foksal_street(width: float, rhythm: Array, groups: Array, loggias: Array,
		balconies: Array) -> void:
	kit_flat(6.0)
	kit_night("flats_warm")
	var bays := kit_rhythm(0.85, width - 0.85, rhythm)
	var total := 0.0
	for weight: float in rhythm:
		total += absf(weight)
	var unit := (width - 1.7) / total
	var half_widths: Array[float] = []
	for weight: float in rhythm:
		if weight > 0.0:
			half_widths.append(unit * weight * 0.36)
	for group: Vector2i in groups:
		var left := bays[group.x] - half_widths[group.x] - 0.19
		var right := bays[group.y] + half_widths[group.y] + 0.19
		kit_lesenes(left, right, _g + 7.60, _g + 19.48, 1,
				REZ_FOKSAL_FRAME.lerp(REZ_FOKSAL_ACCENT, 0.28), right - left)
	for i in bays.size():
		var u := bays[i]
		var hw := half_widths[i]
		for sill: float in REZ_FOKSAL_ROWS:
			var y := _g + sill
			if i in loggias:
				kit_face(0.03)
				kit_loggia(u, y, 2.37, hw * 1.17, Rail.SCREEN, REZ_FOKSAL_FRAME,
						REZ_FOKSAL_FRAME.lightened(0.14), REZ_FOKSAL_GLASS)
				kit_face(0.0)
			else:
				kit_casement(u, y, 2.29, hw, REZ_FOKSAL_FRAME, REZ_FOKSAL_GLASS, Bars.MULLION, true)
			if i in balconies:
				kit_balcony_run(u - hw - 0.07, u + hw + 0.07, y - 0.13, Rail.SCREEN,
						REZ_FOKSAL_FRAME, REZ_FOKSAL_ACCENT, 0.56)
				kit_face(0.08)
				kit_shade(u - hw - 0.07, u + hw + 0.07, y - 0.31, 0.21, REZ_FOKSAL_WALL)
				kit_face(0.0)
		kit_casement(u, _g + 4.28, 2.27, hw * 0.65, REZ_FOKSAL_FRAME,
				REZ_FOKSAL_GLASS, Bars.NONE, false)
	kit_shade(0.30, width - 0.30, _g + 19.82, 0.19, REZ_FOKSAL_WALL)
	kit_shade(0.30, width - 0.30, _g + 7.49, 0.23, REZ_FOKSAL_WALL)


# --- Restaura Górskiego (docs/landmarks/specs/restaura_gorskiego.md) ---------------------------

const RESTAURA_WALL := Color("#d8d1c3")  # pale sandstone along the courtyard and Baczyńskiego
const RESTAURA_ROOF := Color("#676254")
const RESTAURA_ACCENT := Color("#8a6354")
const RESTAURA_FRAME := Color("#4f4540")
const RESTAURA_GLASS := Color("#657582")
const RESTAURA_ROWS := [4.58, 7.53, 10.48, 13.43, 16.38, 19.33]


func _build_restaura_gorskiego(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var origin := Vector2(-566.4, 11.1)
	kit_front(origin, origin + Vector2(0.9435, -0.3313))
	# The two wings narrow the court at Górskiego. The shops sit under the projecting street ends.
	var court_sides := [[19.0, -14.2], [15.7, -14.2], [15.7, -29.5],
		[33.7, -29.5], [33.7, -14.2], [30.5, -14.2]]
	var street_ends := [[0.0, 0.0], [19.0, 0.0]] + court_sides + [[30.5, 0.0], [49.5, 0.0]]
	var north_east := [50.8, -43.3]
	var base := kit_ccw(_lpoly([[0.0, -2.9], [19.0, -2.9]] + court_sides
			+ [[30.5, -2.9], [49.59, -2.9], north_east, [0.0, -43.4]]))
	var arcade := _g + 3.9
	_prism(base, _g - 0.85, arcade, RESTAURA_WALL.darkened(0.12), Color.TRANSPARENT)
	_soffit(kit_ccw(_lpoly(street_ends + [north_east, [0.0, -43.4]])), arcade,
			RESTAURA_WALL.darkened(0.15))
	# The northwest terraces step in along the rear lane below the set-back top floor.
	var y := arcade
	for tier: Vector3 in [Vector3(0.0, 43.4, 13.3), Vector3(2.4, 40.8, 16.5),
			Vector3(4.6, 37.8, 19.7), Vector3(6.8, 34.7, 22.7)]:
		var corner: Array = [[0.0, -tier.y]]
		if tier.x > 0.0:
			corner = [[tier.x, -43.4], [tier.x, -tier.y], [0.0, -tier.y]]
		var tier_top := _g + tier.z
		_prism(kit_ccw(_lpoly(street_ends + [north_east] + corner)), y, tier_top,
				RESTAURA_WALL, RESTAURA_ROOF.darkened(0.12))
		y = tier_top
	var attic := kit_ccw(_lpoly([[1.6, -2.8], [18.5, -2.8], [18.5, -14.4], [16.0, -14.4],
		[16.0, -30.0], [33.4, -30.0], [33.4, -14.4], [31.0, -14.4], [31.0, -2.8],
		[47.9, -2.8], [49.0, -41.5], [8.5, -41.6], [8.5, -34.0], [1.6, -34.0]]))
	var roof := _g + 26.1
	var deck := _ring_out(attic, -0.42)
	_prism(attic, y, roof, RESTAURA_WALL, Color.TRANSPARENT)
	_cap(deck, roof, RESTAURA_ROOF)
	_strip(deck, attic, roof, RESTAURA_WALL)
	var plant := Color("#a2a39d")
	for run: Vector4 in [Vector4(10.0, -22.0, 1.9, 7.0), Vector4(8.5, -31.8, 1.25, 1.6),
			Vector4(41.4, -23.0, 1.65, 9.0), Vector4(41.4, -10.0, 1.7, 2.2),
			Vector4(23.2, -37.0, 8.4, 1.55), Vector4(37.0, -36.7, 2.3, 1.7)]:
		_lbox(run.x, run.y, run.z, run.w, roof, roof + 0.65, plant)
	for head: Vector2 in [Vector2(10.0, -18.3), Vector2(41.4, -16.1),
			Vector2(27.0, -37.0), Vector2(18.2, -37.0)]:
		_lbox(head.x, head.y, 1.25, 1.1, roof + 0.65, roof + 1.7, plant)
	_lbox(34.0, -34.0, 1.05, 1.45, roof, roof + 1.7, plant)
	var court_y: float = map.terrain_height(-550.0, -16.0)
	var bed_wall := Color("#80796b")
	var bed_top := Color("#666a49")
	_lbox(24.75, -21.6, 6.1, 5.3, _g - 0.35, court_y + 0.58, bed_wall, M_STONE, bed_top)
	for step: Vector2 in [Vector2(-8.6, 0.2), Vector2(-12.7, 0.36)]:
		_lbox(24.75, step.x, 3.15, 1.55, _g - 0.35, court_y + step.y, bed_wall, M_STONE, bed_top)
	_collide(base)
	_restaura_facades()


func _restaura_facades() -> void:
	var front := _lpoly([[0.0, 0.0], [19.0, 0.0], [30.5, 0.0], [49.5, 0.0],
		[50.8, -43.3], [7.3, -43.4], [0.0, -43.4], [19.0, -14.2], [30.5, -14.2]])
	var shops := _lpoly([[0.0, -2.9], [19.0, -2.9], [30.5, -2.9], [49.59, -2.9]])
	var upper := _lpoly([[1.6, -34.0], [1.6, -2.8], [18.5, -2.8], [31.0, -2.8],
		[47.9, -2.8], [49.0, -41.5], [8.5, -41.6]])
	var courtyard := _lpoly([[15.7, -14.2], [15.7, -29.5], [33.7, -29.5], [33.7, -14.2]])
	var upper_court := _lpoly([[16.0, -14.4], [16.0, -30.0], [33.4, -30.0], [33.4, -14.4]])
	for side in 2:
		var i := side * 2
		var width := kit_front(front[i], front[i + 1])
		_restaura_street(width, [-1.35, 1, 1, 1, 1] if side == 0 else [1, 1, 1, 1, -1.35],
				true, false, [], [])
		kit_ledge(0.27, width - 0.27, _g + 22.38, 0.29,
				RESTAURA_ACCENT if side == 0 else RESTAURA_ACCENT.darkened(0.13), 0.13)
		# The pavement piers meet the overhang. The shop glass stays on the recessed wall.
		kit_face(-0.71)
		for pier in 5:
			var u := lerpf(0.9, width - 0.9, float(pier) / 4.0)
			kit_ledge(u - 0.29, u + 0.29, _g + 0.05, 3.85, RESTAURA_WALL, 0.66)
		_restaura_arcade(kit_front(shops[i], shops[i + 1]))

	# Baczyńskiego runs from the Górskiego corner north. The west frame runs the other way.
	var east := kit_front(front[3], front[4])
	_restaura_street(east, [1.65, 0.8, 1, 0.8, 1, 0.85, 1, 0.85, 1, 0.85, 1, 0.85, 1, 0.85],
			false, false, [[2, 8], [5, 11], [2, 8], [], [], []],
			[[5, 11], [2, 8], [5, 11], [2, 8], [2, 8], []])
	var west := kit_front(front[6], front[0])
	_restaura_street(west, [-0.65, 0.8, 1, 0.8, 1, 0.8, 1, 0.8, 1, 0.8, 1, 0.8, 1.45],
			false, true, [[], [5, 9], [], [], [], []], [])

	for edge: Vector2i in [Vector2i(0, 1), Vector2i(1, 2), Vector2i(3, 4), Vector2i(4, 5)]:
		var width := kit_front(upper[edge.x], upper[edge.y])
		kit_flat(6.0)
		kit_night("flats_warm")
		var terrace_end := edge.x in [1, 3]
		var bays := kit_rhythm(0.8, width - 0.8, [1.15, 1, 0.9, 1, 1.15] if terrace_end else
				[1, 0.85, 1, 0.85, 1, -0.7, 1, 0.85, 1, 0.85, 1])
		kit_casements(bays, [_g + 23.33], 1.93, 0.76, RESTAURA_FRAME,
				RESTAURA_GLASS, Bars.NONE, false)
	var rear_attic := kit_front(upper[5], upper[6])
	kit_night("flats_warm")
	kit_panes(_spread(0.85, rear_attic - 0.85, 10), [_g + 23.33], 1.30, 1.93, RESTAURA_GLASS)
	var rear := kit_front(front[4], front[5])
	kit_night("flats_warm")
	kit_panes(_spread(0.85, rear - 0.85, 9), [_g + 4.72, _g + 7.63,
		_g + 10.60, _g + 13.54, _g + 16.49, _g + 19.43], 1.34, 1.98, RESTAURA_GLASS)

	_restaura_court_entry(front[1], front[7], 4.8)
	_restaura_court_entry(front[8], front[2], front[8].distance_to(front[2]) - 4.8)
	for edge: Vector2i in [Vector2i(0, 1), Vector2i(1, 2), Vector2i(2, 3)]:
		var width := kit_front(courtyard[edge.x], courtyard[edge.y])
		kit_night("flats_warm")
		var count := 5 if edge.x == 1 else 4
		kit_panes(_spread(0.62, width - 0.62, count),
				[_g + 1.03, _g + 4.71, _g + 7.65, _g + 10.59, _g + 13.53, _g + 16.47,
				_g + 19.41], 1.25, 1.88, RESTAURA_GLASS)
		width = kit_front(upper_court[edge.x], upper_court[edge.y])
		kit_night("flats_warm")
		kit_panes(_spread(0.62, width - 0.62, count), [_g + 23.39], 1.25, 1.88, RESTAURA_GLASS)


func _restaura_street(width: float, rhythm: Array, street_end: bool, stepped: bool,
		balconies: Array, iron_rails: Array) -> void:
	kit_flat(6.0)
	kit_night("flats_warm")
	var bays := kit_rhythm(0.55, width - 0.55, rhythm)
	var total := 0.0
	for weight: float in rhythm:
		total += absf(weight)
	var unit := (width - 1.1) / total
	var half_widths: Array[float] = []
	for weight: float in rhythm:
		if weight > 0.0:
			half_widths.append(unit * weight * (0.31 if street_end or weight > 1.1 else 0.265))
	for row in RESTAURA_ROWS.size():
		var y: float = _g + RESTAURA_ROWS[row]
		for i in bays.size():
			var u := bays[i]
			var hw := half_widths[i]
			# Above these terrace breaks the northwest bay has moved back.
			if stepped and u - hw < [0.0, 0.0, 2.6, 5.6, 5.6, 8.7][row]:
				continue
			if not iron_rails.is_empty() and i in iron_rails[row]:
				kit_french_balcony(u, y, 2.23, hw, RESTAURA_FRAME, RESTAURA_ACCENT, RESTAURA_GLASS)
			else:
				kit_casement(u, y, 2.20, hw, RESTAURA_FRAME, RESTAURA_GLASS,
						Bars.MULLION if street_end else Bars.NONE, false)
			if not balconies.is_empty() and i in balconies[row]:
				kit_balcony_run(u - hw - 0.12, u + hw + 0.12, y - 0.11, Rail.SCREEN,
						RESTAURA_ACCENT, RESTAURA_WALL, 0.60, RESTAURA_WALL)
	if not street_end:
		kit_flat(0.0)
		for i in bays.size():
			var u := bays[i]
			if u > (12.0 if stepped else 4.0) and u < width - (4.0 if stepped else 0.4):
				kit_casement(u, _g + 0.78, 2.22, half_widths[i], RESTAURA_FRAME,
						RESTAURA_GLASS, Bars.NONE, false)
	kit_shade(9.05 if stepped else 0.27, width - 0.27, _g + 22.40, 0.18, RESTAURA_WALL)


func _restaura_arcade(width: float) -> void:
	var left := 0.5
	var right := width - 0.5
	var bay := (right - left - 0.8) / 4.0
	kit_arcade(left, right, _g + 0.11, _g + 3.86, 4, RESTAURA_WALL, RESTAURA_WALL,
			RESTAURA_GLASS, false, false)
	kit_night("flats_warm")
	kit_face(0.09)
	for u: float in kit_rhythm(left + 0.4, right - 0.4, [1, 1, 1, 1]):
		kit_shopfront(u, _g + 0.19, _g + 2.52, (bay - 1.0) * 0.42, RESTAURA_FRAME,
				RESTAURA_GLASS, RESTAURA_ACCENT)


func _restaura_court_entry(a: Vector2, b: Vector2, stair: float) -> void:
	var width := kit_front(a, b)
	kit_lobby(stair - 1.38, stair + 1.38, 3.45, Color("#b1a08c"))
	kit_face(0.15)
	kit_lesenes(stair - 1.42, stair + 1.42, _g + 0.10, _g + 3.49, 3, RESTAURA_FRAME, 0.11)
	kit_face(0.0)
	kit_lesenes(stair - 0.55, stair + 0.55, _g + 4.19, _g + 21.95, 1, RESTAURA_FRAME, 1.10)
	for landing in 6:
		var y := _g + 4.27 + landing * 2.96
		kit_crown_band(y, y + 2.80, Color("#8f8478"), stair - 0.47, stair + 0.47)
	kit_night("flats_warm")
	var bays := _spread(0.7, width - 0.7, 5)
	for i in range(bays.size() - 1, -1, -1):
		if absf(float(bays[i]) - stair) < 1.5:
			bays.remove_at(i)
	kit_panes(bays, [_g + 4.71, _g + 7.65, _g + 10.59, _g + 13.53, _g + 16.47,
			_g + 19.41], 1.31, 1.91, RESTAURA_GLASS)


# --- South Centre offices (docs/landmarks/specs/) --------------------------------------------

const MOKOTOWSKA_SQUARE_WALL := Color("#d8d2c5")
const MOKOTOWSKA_SQUARE_ACCENT := Color("#687b88")
const MOKOTOWSKA_SQUARE_FRAME := Color("#354b4a")
const MOKOTOWSKA_SQUARE_GLASS := Color("#566d6d")
const STRATOS_WALL := Color("#c5a376")
const STRATOS_ACCENT := Color("#344d5a")
const STRATOS_FRAME := Color("#b7c3c4")
const STRATOS_GLASS := Color("#506b7c")
const NORWAY_HOUSE_WALL := Color("#c2aa88")
const NORWAY_HOUSE_ACCENT := Color("#526b61")
const NORWAY_HOUSE_FRAME := Color("#aabbbb")
const NORWAY_HOUSE_GLASS := Color("#527777")


## Both city builders carry the named outlines. These polygons claim the OSM shells and the
## centres of their LoD2 runs, leaving the neighbouring tenements and court wings in place.
func _find_south_centre_offices() -> void:
	for office: Array in [
		["mokotowska_square", "Mokotowska Square"],
		["stratos", "Stratos Office Center"],
		["norway_house", "Norway House"],
	]:
		var outline := _landmark(office[1])
		if outline.size() >= 3:
			var zone := [outline]
			if office[0] == "stratos":
				# The LoD2 run's bounding-box centre lies in its open court.
				zone.append(_square(Vector2(-560.2, 884.2), 1.0))
			_add_site(office[0], zone)
			if office[0] == "norway_house":
				sites[-1]["replaces_photo_front"] = "b748"  # Lwowska 19


func _build_mokotowska_square(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var wall := MOKOTOWSKA_SQUARE_WALL
	var gravel := Color("#756a62")
	var membrane := Color("#5e6264")
	var foot := _g - 0.85
	kit_front(Vector2(-278.7, 1086.4), Vector2(-224.3, 1084.1))
	var slab := kit_ccw(_lpoly([[0.0, 0.0], [54.5, 0.0], [62.1, -19.9], [-5.4, -19.3]]))
	var krucza := kit_ccw(_lpoly([[-5.15, -19.0], [9.55, -19.05], [5.4, -37.5], [-8.8, -34.3]]))
	var infill := kit_ccw(_lpoly([[53.75, -19.75], [62.02, -19.65], [65.1, -23.4], [57.6, -26.8]]))
	var court := _rect(28.55, -20.55, 21.3, 1.6)
	_prism(slab, foot, _g + 27.65, wall, gravel)
	_parapet(slab, _g + 27.65, 0.45, wall.lightened(0.08))
	_strip(_ring_out(slab, -0.38), slab, _g + 28.1, wall.lightened(0.08))
	_prism(krucza, foot, _g + 12.0, wall.darkened(0.06), membrane)
	_prism(infill, foot, _g + 22.0, wall.darkened(0.08), membrane)
	_prism(court, foot, _g + 26.1, MOKOTOWSKA_SQUARE_ACCENT, Color("#879399"))
	for ring: PackedVector2Array in [slab, krucza, infill, court]:
		_collide(ring)
	_mokotowska_square_plant(_g + 27.65)
	_mokotowska_square_fronts(slab, krucza, infill, court)


## The setback screen leaves the plant open to the sky.
func _mokotowska_square_plant(deck: float) -> void:
	var screen := Color("#b3b9b9")
	var outer := kit_ccw(_lpoly([[4.8, -1.8], [50.0, -1.8], [50.0, -13.5],
		[40.2, -13.5], [40.2, -12.2], [35.6, -12.2], [35.6, -15.1], [4.8, -15.1]]))
	var inner := _ring_out(outer, -0.48)
	var top := _g + 31.2
	_prism(outer, deck, top, screen, Color.TRANSPARENT)
	for i in inner.size():
		var a := inner[i]
		var b := inner[(i + 1) % inner.size()]
		_wall(a, b, deck, top, -_out(inner, a, b), screen.darkened(0.13))
	_strip(inner, outer, top, screen.lightened(0.1))
	_cap(inner, deck + 0.06, Color("#58636a"))
	for equipment: Vector4 in [Vector4(11.3, -8.7, 3.8, 4.6), Vector4(24.8, -9.2, 8.1, 3.1),
		Vector4(44.3, -8.1, 4.1, 3.7)]:
		_lbox(equipment.x, equipment.y, equipment.z, equipment.w, deck, deck + 1.85,
				screen.darkened(0.21), M_STONE, Color("#899496"))
	_lbox(25.6, -4.0, 12.9, 0.85, deck, deck + 0.95, screen)
	_lbox(44.3, -3.8, 4.4, 0.85, deck, deck + 1.1, screen)


func _mokotowska_square_fronts(slab: PackedVector2Array, wing: PackedVector2Array,
		infill: PackedVector2Array, court: PackedVector2Array) -> void:
	# The counter-clockwise slab starts at the northwest corner. Its three street
	# fronts have a tall shop floor below the six tripartite office rows.
	var rows := [_g + 5.85, _g + 9.48, _g + 13.10, _g + 16.72, _g + 20.34, _g + 23.96]
	for edge: int in [1, 2, 3]:
		var a := slab[edge]
		var b := slab[(edge + 1) % slab.size()]
		var w := kit_front_out(a, b, _out(slab, a, b))
		var passage := edge == 2
		var rhythm := [-0.30, 1, 1, 1, 1, 1, 1, 1.1, 1.1, 1, 1, 1, 1, 1, 1, -0.30] \
				if passage else [1, 1.08, 1]
		var columns := kit_rhythm(0.72, w - 0.72, rhythm)
		var module := (w - 1.44) / (15.0 if passage else 3.08)
		kit_night("office_rows", 27.65)
		for i in columns.size():
			var bipartite_entry := passage and i in [6, 7]
			var half := module * (0.46 if bipartite_entry else 0.42)
			kit_casements([columns[i]], rows.slice(1) if bipartite_entry else rows, 2.78,
					half, MOKOTOWSKA_SQUARE_FRAME, MOKOTOWSKA_SQUARE_GLASS, Bars.THIRDS, true,
					MOKOTOWSKA_SQUARE_WALL.darkened(0.15))
			if not bipartite_entry:
				kit_shopfront(columns[i], _g + 0.24, _g + 4.16, half, MOKOTOWSKA_SQUARE_FRAME,
						MOKOTOWSKA_SQUARE_GLASS, MOKOTOWSKA_SQUARE_ACCENT)
		kit_shade(0.3, w - 0.3, _g + 27.36, 0.32, MOKOTOWSKA_SQUARE_WALL)
		if passage:
			var door := (columns[6] + columns[7]) * 0.5
			kit_lobby(door - 3.38, door + 3.38, 6.95, Color("#c0ab8c"))
			kit_face(0.13)
			kit_lesenes(door - 3.42, door + 3.42, _g + 0.2, _g + 6.95, 5,
					MOKOTOWSKA_SQUARE_FRAME, 0.09)
			kit_face(0.17)
			kit_shade(door - 3.38, door + 3.38, _g + 5.0, 0.11, MOKOTOWSKA_SQUARE_FRAME)
			kit_face(0.0)
			for side: float in [-3.60, 3.60]:
				var u := door + side
				kit_edge_line(Vector2(u, _g + 0.65), Vector2(u, _g + 6.83), Color("#ffe4b5"), 0.16)
			kit_canopy(door, _g + 3.55, 3.52, 1.6, Color("#70878a"), MOKOTOWSKA_SQUARE_WALL)
	var w := kit_front_out(wing[3], wing[0], _out(wing, wing[3], wing[0]))
	kit_night("office_rows", 12.0)
	kit_casements(kit_rhythm(0.6, w - 0.6, [-0.22, 1, 1, 1, -0.22]), [_g + 6.6], 2.95,
			w * 0.115, MOKOTOWSKA_SQUARE_FRAME, MOKOTOWSKA_SQUARE_GLASS, Bars.THIRDS)
	kit_shopfront(w * 0.5, _g + 0.24, _g + 4.75, w * 0.39, MOKOTOWSKA_SQUARE_FRAME,
			MOKOTOWSKA_SQUARE_GLASS, MOKOTOWSKA_SQUARE_ACCENT)
	kit_shade(0.3, w - 0.3, _g + 11.66, 0.30, MOKOTOWSKA_SQUARE_WALL)
	w = kit_front_out(infill[1], infill[2], _out(infill, infill[1], infill[2]))
	kit_night("office_rows", 22.0)
	var link := kit_rhythm(0.4, w - 0.4, [1])
	kit_casements(link, rows.slice(0, 4), 2.78, w * 0.36, MOKOTOWSKA_SQUARE_FRAME,
			MOKOTOWSKA_SQUARE_GLASS, Bars.THIRDS)
	kit_shopfront(link[0], _g + 0.24, _g + 4.15, w * 0.38, MOKOTOWSKA_SQUARE_FRAME,
			MOKOTOWSKA_SQUARE_GLASS, MOKOTOWSKA_SQUARE_ACCENT)
	w = kit_front_out(court[0], court[1], _out(court, court[0], court[1]))
	kit_night("office_rows", 26.1)
	kit_curtain(0.32, w - 0.32, _g + 1.05, _g + 25.55, (w - 0.64) / 20.0, 3.49,
			Color("#526d80"), MOKOTOWSKA_SQUARE_ACCENT.darkened(0.25), Color("#8a9ba4"))
	for edge: int in [1, 3]:
		var a := court[edge]
		var b := court[(edge + 1) % court.size()]
		w = kit_front_out(a, b, _out(court, a, b))
		kit_night("office_rows", 26.1)
		kit_panes([w * 0.55], rows.slice(0, 5), 1.05, 2.3, MOKOTOWSKA_SQUARE_GLASS)


func _build_stratos(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var wall := STRATOS_WALL
	var cement := Color("#cbc9c2")
	var terrace := Color("#8e8578")
	var cornice := _g + 23.6
	var deck := _g + 30.9
	kit_front(Vector2(-583.9, 910.0), Vector2(-522.0, 889.9))
	var body := _lpoly([[0.1, -0.15], [9.2, -2.4], [22.9, -2.8], [23.0, -3.7],
		[27.9, -3.9], [27.8, -2.5], [53.9, -1.7], [57.1, -2.26], [60.8, -5.0],
		[63.3, -9.2], [63.9, -11.7], [63.35, -15.3], [61.7, -18.8], [59.7, -21.2],
		[59.2, -35.6], [36.3, -34.9], [36.9, -15.6], [13.3, -14.8], [12.9, -30.9],
		[-1.5, -30.4]])
	var upper := _lpoly([[0.8, -2.0], [9.5, -3.85], [27.9, -4.25], [53.8, -3.15],
		[57.0, -3.85], [59.65, -6.0], [61.85, -9.6], [62.45, -11.9], [61.95, -15.1],
		[60.5, -18.1], [58.35, -20.6], [57.9, -34.5], [50.0, -34.25], [50.2, -27.4],
		[43.8, -27.2], [43.55, -34.05], [36.75, -33.9], [37.35, -15.25],
		[12.85, -14.45], [12.5, -22.7], [-0.5, -22.25]])
	_stratos_shell(body, 14, _g - 0.85, cornice, wall, cement, terrace)
	_stratos_shell(upper, 11, cornice, deck, Color("#687883"), cement, terrace.lightened(0.07))
	_cap(_rect(5.65, -26.55, 6.4, 3.8), cornice + 0.06, Color("#5e6264"))
	_cap(_rect(46.95, -30.9, 2.85, 3.25), cornice + 0.06, Color("#5e6264"))
	_lbox(6.9, -11.5, 5.35, 6.25, deck, _g + 34.7, cement, M_STONE, terrace)
	_lbox(48.8, -14.1, 9.25, 8.05, deck, _g + 34.9, cement, M_STONE, terrace.lightened(0.03))
	for bank: Vector4 in [Vector4(18.0, -5.65, 3.25, 0.78), Vector4(32.1, -5.65, 3.15, 0.78),
		Vector4(40.4, -25.2, 1.38, 0.75), Vector4(40.5, -30.85, 1.55, 0.8)]:
		_lbox(bank.x, bank.y, bank.z, bank.w, deck, deck + 0.72, cement)
	_collide(body)
	_stratos_fronts(body, upper)


## The street walls turn the rounded corner in one run. Plain cement faces the court.
func _stratos_shell(ring: PackedVector2Array, street_edges: int, y0: float, y1: float,
		street: Color, cement: Color, roof: Color) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		if i < street_edges:
			_wall(a, b, y0, y1 - 0.24, out, street)
			_wall(a, b, y1 - 0.24, y1, out, cement)
		else:
			_wall(a, b, y0, y1, out, cement)
	var outer := kit_ccw(ring)
	var inner := _ring_out(outer, -0.3)
	_cap(inner, y1, roof)
	_strip(inner, outer, y1, cement)


func _stratos_fronts(body: PackedVector2Array, upper: PackedVector2Array) -> void:
	# Skorupki's dark centre crosses the short recess in the signed wall. Keep
	# its ten columns on the three parallel planes, between the honey flanks.
	for run: Array in [
		[0, 0.24, 0.0, [0.72, 0.72, 0.72, 0.8], false],
		[1, 0.18, 0.0, [1.2, 1, 1, 1, 1], true],
		[3, 0.12, 0.0, [1, 1], true],
		[5, 0.15, 6.72, [1, 1, 1.2], true],
		[5, 7.0, 0.0, [0.85, 0.85, 0.85, 0.85, 0.85, 0.85, 0.85, 0.8, 0.8, 0.8], false],
	]:
		var edge: int = run[0]
		var a := body[edge]
		var b := body[edge + 1]
		var w := kit_front_out(a, b, _out(body, a, b))
		var start: float = run[1]
		var end: float = run[2] if run[2] > 0.0 else w - 0.18
		var centres := kit_rhythm(start, end, run[3])
		var step := (end - start) / centres.size()
		kit_night("office_rows", 23.6)
		if run[4]:
			kit_curtain(start, end, _g + 4.55, _g + 23.10, step, 3.71,
					Color("#405c70"), STRATOS_ACCENT, STRATOS_FRAME.darkened(0.18))
			kit_face(0.09)
			for floor_index in 5:
				kit_shade(start, end, _g + 5.66 + 3.71 * floor_index, 0.09, STRATOS_FRAME)
			kit_face(0.0)
		else:
			_stratos_ribbon_bank(start, end, step)
		if edge == 3:
			kit_lobby(start + 0.12, end - 0.12, 4.16, Color("#b4a992"))
			kit_face(0.14)
			kit_lesenes(start + 0.14, end - 0.14, _g + 0.25, _g + 4.16, 3, STRATOS_FRAME, 0.09)
			kit_face(0.0)
		else:
			kit_shop_band(start, end, _g + 0.26, _g + 3.94, step * 1.37, Color("#425966"))
	for edge: int in [2, 4]:
		var a := body[edge]
		var b := body[edge + 1]
		var w := kit_front_out(a, b, _out(body, a, b))
		kit_lesenes(0.015, w - 0.015, _g + 4.55, _g + 23.10, 1, STRATOS_ACCENT, w - 0.03)
	# Thirteen modules follow the east return. The final narrow blind margin
	# meets the tenement, and the little panes stay aligned through the curve.
	var return_rhythm := [[0.7], [0.7], [0.7], [0.8], [0.9], [1], [1], [1, 1, 1, 1, 1, 0.8, -0.32]]
	for i in return_rhythm.size():
		var edge := i + 6
		var a := body[edge]
		var b := body[edge + 1]
		var w := kit_front_out(a, b, _out(body, a, b))
		var full_end := w - 0.15
		var rhythm: Array = return_rhythm[i]
		var centres := kit_rhythm(0.14, full_end, rhythm)
		var end := full_end - (w * (0.32 / 6.12) if rhythm.size() > 1 else 0.0)
		var step := (end - 0.14) / centres.size()
		kit_night("office_rows", 23.6)
		_stratos_ribbon_bank(0.14, end, step)
		if edge == 13:
			var sign_centre := centres[1]
			kit_shopfront(sign_centre, _g + 0.24, _g + 3.34, step * 0.48,
					STRATOS_FRAME, STRATOS_GLASS, STRATOS_ACCENT)
			kit_shop_band(centres[2] - step * 0.45, end, _g + 0.26, _g + 3.94, step, STRATOS_GLASS)
			kit_shop_band(0.14, centres[0] + step * 0.4, _g + 0.26, _g + 3.94, step, STRATOS_GLASS)
			# A Polish shop word stands in for the tenant's logo on the cool fascia.
			var word := "MODA"
			var cap_height := 0.49
			var ink := _w(sign_centre - 0.5 * _serif_width(word) * cap_height, 0.15)
			_serif_word(word, Vector3(ink.x, _g + 3.46, ink.y), Vector3(_a.x, 0.0, _a.y),
					cap_height, Color("#d4eaff"))
		else:
			kit_shop_band(0.14, end, _g + 0.26, _g + 3.94, step, STRATOS_GLASS)
	var upper_modules := [4, 8, 11, 1, 2, 2, 1, 2, 1, 1, 6]
	for edge in upper_modules.size():
		var a := upper[edge]
		var b := upper[edge + 1]
		var w := kit_front_out(a, b, _out(upper, a, b))
		kit_night("office_rows", 30.9)
		for sill: float in [24.15, 27.53]:
			kit_ribbon(0.14, w - 0.14, _g + sill, 2.77,
					(w - 0.28) / upper_modules[edge], STRATOS_FRAME, STRATOS_GLASS.lightened(0.13))
	for edge: int in [15, 16, 17]:
		var a := body[edge]
		var b := body[edge + 1]
		var w := kit_front_out(a, b, _out(body, a, b))
		kit_night("office_rows", 23.6)
		kit_panes(_spread(0.7, w - 0.7, 5 if edge == 16 else 4),
				[_g + 5.40, _g + 9.00, _g + 12.60, _g + 16.20, _g + 19.80],
				2.02, 2.3, STRATOS_GLASS)
	var w := kit_front_out(upper[17], upper[18], _out(upper, upper[17], upper[18]))
	kit_night("office_rows", 30.9)
	kit_panes(_spread(0.7, w - 0.7, 6), [_g + 24.15, _g + 27.53], 2.12, 2.55, STRATOS_GLASS)


func _stratos_ribbon_bank(start: float, end: float, step: float) -> void:
	for sill: float in [5.40, 9.00, 12.60, 16.20, 19.80]:
		kit_ribbon(start, end, _g + sill, 2.46, step,
				STRATOS_FRAME.darkened(0.18), STRATOS_GLASS)


func _build_norway_house(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var wall := NORWAY_HOUSE_WALL
	var top_wall := NORWAY_HOUSE_ACCENT
	var zinc := Color("#747d82")
	var silver := Color("#bbc2c4")
	var cornice := _g + 22.6
	var deck := _g + 25.8
	kit_front(Vector2(-781.3, 1256.6), Vector2(-778.5, 1219.3))
	var body := _lpoly([[0.2, -1.2], [1.65, -0.1], [16.65, 0.0], [17.1, 0.6],
		[20.45, 0.6], [20.9, 0.0], [35.8, 0.18], [37.4, -1.0], [37.4, -1.9],
		[33.8, -20.3], [32.9, -24.1], [23.1, -22.2], [24.0, -17.0],
		[10.9, -17.1], [11.1, -22.0], [1.2, -21.8], [1.05, -18.4], [0.4, -18.5]])
	var attic := kit_ccw(_lpoly([[1.8, -2.7], [16.8, -2.7], [17.25, 0.6], [19.95, 0.6],
		[20.45, -2.7], [35.55, -2.5], [32.7, -18.35], [26.65, -19.8], [25.55, -15.85],
		[9.1, -15.75], [9.25, -19.85], [2.3, -19.7]]))
	for i in body.size():
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var shaft := i >= 2 and i <= 4
		_wall(a, b, _g - 0.85, cornice, _out(body, a, b), top_wall if shaft else wall)
	_cap(kit_ccw(body), cornice, zinc)
	_prism(attic, cornice, deck, top_wall, zinc.darkened(0.11))
	_frustum(_rect(8.05, -7.85, 5.7, 4.25), deck, _rect(8.05, -8.85, 5.35, 3.05),
			_g + 28.6, silver, zinc.lightened(0.06))
	_frustum(_rect(29.0, -8.05, 5.15, 4.5), deck, _rect(29.0, -9.05, 4.95, 3.25),
			_g + 28.6, silver, zinc.lightened(0.06))
	_lbox(18.55, -10.0, 4.35, 2.35, deck, _g + 27.15, silver.darkened(0.1), M_STONE, Color("#536168"))
	_lbox(29.7, -15.05, 3.45, 1.65, deck, _g + 27.75, silver.darkened(0.12), M_STONE, zinc)
	_lbox(29.7, -15.05, 2.65, 0.93, _g + 27.75, _g + 28.15, silver)
	_collide(body)
	_norway_house_fronts(body, attic)


func _norway_house_fronts(body: PackedVector2Array, attic: PackedVector2Array) -> void:
	var rows := [_g + 5.20, _g + 8.16, _g + 12.23, _g + 15.30, _g + 18.37]
	# Lwowska's two stone banks flank the shaft. Each has three fields; the
	# wider middle fields have balconies and the outside corners wrap in glass.
	for frontage: Array in [
		[1, [0.56, 1, 1.33, 1], 0],
		[5, [1, 1.33, 1, 0.56], 3],
		[8, [0.57, 0.86, 1, 1, 0.86, -0.35], 0],
		[17, [-0.45, 1, 1.25, 1, 0.57], 3],
	]:
		var edge: int = frontage[0]
		var a := body[edge]
		var b := body[(edge + 1) % body.size()]
		var w := kit_front_out(a, b, _out(body, a, b))
		var rhythm: Array = frontage[1]
		var columns := kit_rhythm(0.28, w - 0.28, rhythm)
		var weights: Array[float] = []
		var total := 0.0
		for span: float in rhythm:
			total += absf(span)
			if span > 0.0:
				weights.append(span)
		var unit := (w - 0.56) / total
		var corner: int = frontage[2]
		kit_night("office_rows", 22.6)
		for i in columns.size():
			var u := columns[i]
			if i == corner:
				var half := unit * weights[i] * 0.41
				kit_curtain(u - half, u + half, _g + 0.6, _g + 21.75, 1.9, 3.02,
						NORWAY_HOUSE_GLASS, NORWAY_HOUSE_ACCENT.darkened(0.25), NORWAY_HOUSE_FRAME)
				continue
			var middle := (edge == 1 and i == 2) or (edge == 5 and i == 1)
			var half := unit * weights[i] * 0.395
			kit_casements([u], rows, 2.66, half, NORWAY_HOUSE_FRAME, NORWAY_HOUSE_GLASS,
					Bars.TEE, false)
			kit_shopfront(u, _g + 0.24, _g + 3.94, half, NORWAY_HOUSE_FRAME,
					NORWAY_HOUSE_GLASS, NORWAY_HOUSE_ACCENT)
			if middle:
				for row: int in [0, 2, 3]:
					kit_balcony_run(u - half * 0.87, u + half * 0.87, rows[row] + 0.06, Rail.GLASS,
							NORWAY_HOUSE_ACCENT.lightened(0.12), NORWAY_HOUSE_WALL.darkened(0.14), 0.51)
		kit_shade(0.25, w - 0.25, _g + 22.45, 0.35, NORWAY_HOUSE_WALL)
	var w := kit_front_out(body[3], body[4], _out(body, body[3], body[4]))
	kit_night("office_rows", 22.6)
	kit_curtain(0.12, w - 0.12, _g + 3.92, _g + 22.43, 1.55, 3.085,
			NORWAY_HOUSE_GLASS.lightened(0.13), NORWAY_HOUSE_ACCENT.darkened(0.27), NORWAY_HOUSE_FRAME)
	kit_lobby(0.12, w - 0.12, 3.74, Color("#ada596"))
	kit_face(0.14)
	kit_lesenes(0.13, w - 0.13, _g + 0.23, _g + 3.74, 3, NORWAY_HOUSE_FRAME, 0.09)
	for edge: int in [11, 12, 13]:
		var a := body[edge]
		var b := body[(edge + 1) % body.size()]
		w = kit_front_out(a, b, _out(body, a, b))
		kit_night("office_rows", 22.6)
		kit_panes(_spread(0.4, w - 0.4, 4 if edge == 12 else 2), rows, minf(1.15, w * 0.29),
				2.28, NORWAY_HOUSE_GLASS)
	for edge: int in [5, 6, 8, 10, 11]:
		var a := attic[edge]
		var b := attic[(edge + 1) % attic.size()]
		w = kit_front_out(a, b, _out(attic, a, b))
		kit_night("office_rows", 25.8)
		kit_ribbon(0.14, w - 0.14, _g + 22.88, 2.64, 1.42 if edge == 8 else 2.12,
				NORWAY_HOUSE_FRAME, NORWAY_HOUSE_ACCENT.darkened(0.15))


# --- South Centre institutions (docs/landmarks/specs, queue 85) -----------------------------

const IMPAN_WALL := Color("#c4bdab")
const IMPAN_ZINC := Color("#487a91")
const IMPAN_FRAME := Color("#eee9da")
const IMPAN_PANE := Color("#526577")
const IMPAN_DECK := Color("#b2aaa0")
const PEDAGOGIKA_WALL := Color("#aa9986")
const PEDAGOGIKA_FRAME := Color("#eee9df")
const PEDAGOGIKA_PANE := Color("#566879")
const PEDAGOGIKA_ROOF := Color("#656974")
const PEDAGOGIKA_RIM := Color("#d2c6b0")
const KOSZYKOWA_LIBRARY_WALL := Color("#d4cbbc")
const KOSZYKOWA_LIBRARY_ACCENT := Color("#4a4643")
const KOSZYKOWA_LIBRARY_FRAME := Color("#a4a8aa")
const KOSZYKOWA_LIBRARY_PANE := Color("#4a5966")
const KOSZYKOWA_LIBRARY_GLASS_ROOF := Color("#46677a")
const KOSZYKOWA_LIBRARY_STACK_WALL := Color("#c2b6a6")
const KOSZYKOWA_LIBRARY_MEMBRANE := Color("#5d5d60")


## Use the named outlines for the two single buildings. The library has five mapped
## outlines including the Plomba and the stack wing. Each LoD2 run centre lies in
## its own outline, so the library's neighbours and their courts stay in the city.
func _find_south_centre_institutions() -> void:
	for entry: Array in [
		["impan", "Instytut Matematyczny PAN"],
		["wydzial_pedagogiczny", "Wydział Pedagogiczny UW"],
	]:
		var ring := _landmark(entry[1])
		if ring.size() >= 3:
			_add_site(entry[0], [ring])
	var historic := _landmark("Biblioteka Publiczna m.st. Warszawy")
	if historic.size() < 3:
		return
	var joined: Array = [historic]
	for at: Vector2 in [
		Vector2(-366.0, 1253.0),  # reading halls
		Vector2(-395.8, 1284.7),  # Plomba
		Vector2(-393.4, 1256.7),  # stack wing
		Vector2(-396.5, 1232.0),  # north end of the stacks
	]:
		var part := _outline_at(at)
		if part.size() < 3:
			return
		joined.append(part)
	_add_site("biblioteka_publiczna_sc", joined)


## Śniadeckich 8. The zinc roof slopes toward the pale masonry on both long faces.
func _build_impan(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(Vector2(-637.5, 1395.6), Vector2(-602.5, 1366.5))
	var body := _lpoly([[0.0, 0.0], [47.0, 0.0], [47.46, -21.27],
		[39.45, -21.17], [39.25, -19.52], [-0.27, -19.86]])
	var deck := _lpoly([[0.9, -2.25], [46.4, -2.25], [46.5, -18.65],
		[39.45, -18.65], [39.25, -17.55], [0.7, -17.55]])
	var eave := _g + 19.0
	var roof := _g + 26.4
	_prism(body, _g - 0.9, eave, IMPAN_WALL, Color.TRANSPARENT)
	_frustum(body, eave, deck, roof, IMPAN_ZINC, IMPAN_DECK)
	_lbox(23.7, -9.95, 22.0, 0.48, roof, roof + 0.12, IMPAN_DECK.darkened(0.18))
	var plant := Color("#5d6264")
	for at: Vector2 in [Vector2(5.3, -13.2), Vector2(11.4, -5.75), Vector2(16.4, -14.0),
			Vector2(20.5, -6.0), Vector2(25.8, -14.2), Vector2(29.7, -6.1),
			Vector2(33.1, -13.0), Vector2(36.6, -5.3), Vector2(41.0, -13.8), Vector2(43.3, -7.0)]:
		_lbox(at.x, at.y, 1.15, 0.52, roof, roof + 0.43, plant)
	for u: float in [11.2, 12.5, 13.8]:
		_lbox(u, -12.7, 0.31, 0.36, roof, roof + 1.9, plant)
	_collide(body)
	_impan_fronts(body)


## Mokotowska 16/20. Both full-width heads share the teaching range's roof datum.
func _build_wydzial_pedagogiczny(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(Vector2(-328.3, 1406.7), Vector2(-354.9, 1469.7))
	var body := _lpoly([
		[0.0, 0.0], [11.0, 0.0], [11.0, -3.5], [15.3, -3.5], [15.3, -2.8],
		[53.0, -2.8], [53.0, -3.3], [57.5, -3.3], [57.5, 0.0], [68.45, 0.0],
		[68.45, -17.4], [57.55, -17.5], [57.55, -14.0], [53.3, -14.0],
		[53.3, -14.7], [15.5, -14.7], [15.5, -14.05], [11.25, -14.05],
		[11.25, -17.55], [0.1, -17.55],
	])
	var roof := _g + 21.05
	_prism(body, _g - 0.9, roof, PEDAGOGIKA_WALL, PEDAGOGIKA_ROOF)
	_parapet(body, roof, 0.35, PEDAGOGIKA_RIM)
	_strip(_ring_out(body, -0.32), body, roof + 0.35, PEDAGOGIKA_RIM)
	for u: float in [25.2, 43.7]:
		_lbox(u, -8.7, 0.17, 5.6, roof, roof + 0.42, PEDAGOGIKA_ROOF.darkened(0.16))
	for v: float in [-4.2, -6.85, -9.5, -12.15]:
		_lbox(3.25, v, 1.5, 0.77, roof, roof + 0.58, PEDAGOGIKA_RIM)
	for v: float in [-3.2, -5.65, -8.1, -10.55, -13.0]:
		_lbox(65.0, v, 1.5, 0.72, roof, roof + 0.58, PEDAGOGIKA_RIM)
	for at: Vector2 in [Vector2(7.25, -5.1), Vector2(7.6, -11.0), Vector2(11.9, -6.3),
			Vector2(13.5, -9.3), Vector2(55.4, -6.4), Vector2(58.9, -8.6), Vector2(60.6, -12.0)]:
		_lbox(at.x, at.y, 0.52, 0.55, roof, roof + 0.44, PEDAGOGIKA_RIM.darkened(0.18))
	_collide(body)
	_pedagogika_fronts(body)


## Koszykowa 26/28. Two different street roofs lead to the tall western stacks
## and the two lower glazed halls on the east side of the parcel.
func _build_biblioteka_publiczna_sc(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(Vector2(-409.9, 1291.2), Vector2(-348.4, 1296.8))
	var foot := _g - 1.2
	var eave := _g + 16.0
	var stone := KOSZYKOWA_LIBRARY_WALL
	var green := Color("#667664")
	var membrane := KOSZYKOWA_LIBRARY_MEMBRANE
	var historic := _lpoly([[27.7, -0.12], [61.75, 0.0], [57.9, -16.5], [24.0, -16.5]])
	var cap := _lpoly([[29.0, -2.4], [59.3, -2.4], [56.7, -15.0], [25.9, -15.0]])
	kit_flood(FLOOD_CREAM)
	_prism(historic, foot, eave, stone, Color.TRANSPARENT)
	_flood = false
	_frustum(historic, eave, cap, _g + 19.6, green, green)
	for u: float in [32.2, 36.1, 40.0]:
		_hip(u, -10.2, 1.76, 3.7, _g + 19.6, 1.9, green.lightened(0.1))
	_lbox(51.0, -11.7, 4.75, 2.3, _g + 19.6, _g + 19.8, membrane.darkened(0.22))

	var plomba := _lpoly([[0.0, 0.0], [27.7, -0.12], [24.95, -12.6], [0.25, -12.1]])
	var plomba_back := _lpoly([[0.3, -12.08], [24.92, -12.55], [24.26, -15.87], [0.2, -15.75]])
	_prism(plomba, foot, _g + 18.3, KOSZYKOWA_LIBRARY_ACCENT, membrane.lightened(0.17))
	_prism(plomba_back, foot, _g + 16.75, stone.darkened(0.16), membrane)
	var stack := _lpoly([[10.22, -15.69], [24.26, -15.87], [15.42, -56.73], [1.8, -54.09]])
	var north_cap := _lpoly([[1.82, -54.04], [15.44, -56.61], [13.38, -65.8], [-0.2, -63.3]])
	var stack_roof := _g + 25.8
	_prism(stack, foot, stack_roof, KOSZYKOWA_LIBRARY_STACK_WALL, membrane)
	_prism(north_cap, foot, _g + 24.9, stone, membrane.lightened(0.27))
	_lbox(10.5, -38.3, 3.15, 2.7, stack_roof, _g + 28.25, stone.darkened(0.14), M_STONE, membrane)
	_lbox(15.5, -28.7, 2.25, 3.0, stack_roof, _g + 27.25, membrane.lightened(0.18))
	_lbox(20.8, -19.4, 1.12, 1.0, stack_roof, _g + 28.7, stone.darkened(0.13))

	var spine := _lpoly([[19.8, -34.7], [53.65, -37.3], [52.36, -43.3], [18.5, -40.8]])
	_prism(spine, foot, _g + 18.9, stone, membrane)
	for u: float in [24.6, 33.7, 43.1, 48.2]:
		_lbox(u, -37.6 - (u - 24.6) * 0.08, 1.6, 0.82,
				_g + 18.9, _g + 19.82, stone.darkened(0.18), M_STONE, membrane)
	var north := _lpoly([[14.9, -55.3], [50.0, -57.8], [47.74, -63.49], [15.4, -56.73]])
	_prism(north, foot, _g + 16.7, stone, membrane.lightened(0.12))
	var service := _lpoly([[54.0, -16.35], [57.93, -16.4], [56.92, -21.15],
		[54.61, -31.08], [50.85, -30.84]])
	_prism(service, foot, _g + 16.1, stone, membrane.lightened(0.18))

	# Each hall has a shallow glass plane and a steeper fold against the equipment spine.
	var courts := [
		[[Vector2(23.8, -16.45), Vector2(55.7, -16.45), 11.4],
			[Vector2(21.05, -29.1), Vector2(54.8, -31.0), 13.2],
			[Vector2(19.8, -34.82), Vector2(53.42, -37.42), 18.9]],
		[[Vector2(15.25, -55.96), Vector2(49.9, -59.1), 12.0],
			[Vector2(17.15, -47.0), Vector2(50.9, -49.75), 13.35],
			[Vector2(18.5, -40.72), Vector2(52.17, -43.18), 18.9]],
	]
	for court: Array in courts:
		var floor_ring := _lpoly([
			court[0][0], court[0][1], court[1][1], court[2][1], court[2][0], court[1][0],
		])
		var glazing_foot := _g + 11.0
		_prism(floor_ring, foot, glazing_foot, stone, Color.TRANSPARENT)
		for i in 2:
			var from: Array = court[i]
			var to: Array = court[i + 1]
			var a := _wl(from[0])
			var b := _wl(from[1])
			var c := _wl(to[1])
			var d := _wl(to[0])
			var y0 := _g + float(from[2])
			var y1 := _g + float(to[2])
			var pa := Vector3(a.x, y0, a.y)
			var pb := Vector3(b.x, y0, b.y)
			var pc := Vector3(c.x, y1, c.y)
			var pd := Vector3(d.x, y1, d.y)
			var normal := (pb - pa).cross(pd - pa).normalized()
			_quad(pa, pb, pc, pd, normal if normal.y > 0.0 else -normal, KOSZYKOWA_LIBRARY_GLASS_ROOF)
			_koszykowa_atrium_bars(pa, pb, pc, pd, normal if normal.y > 0.0 else -normal)
			_quad(Vector3(a.x, glazing_foot, a.y), Vector3(d.x, glazing_foot, d.y), pd, pa,
					Vector3(_a.x, 0.0, _a.y) * -1.0, stone)
			_quad(Vector3(b.x, glazing_foot, b.y), Vector3(c.x, glazing_foot, c.y), pc, pb,
					Vector3(_a.x, 0.0, _a.y), stone)
		var near_edge: Array = court[0]
		var far_edge: Array = court[2]
		for edge: Array in [near_edge, far_edge]:
			var left := _wl(edge[0])
			var right := _wl(edge[1])
			_wall(left, right, glazing_foot, _g + float(edge[2]), _out(floor_ring, left, right), stone)

	for ring: PackedVector2Array in site["zone"]:
		_collide(ring)
	_koszykowa_library_fronts(historic, plomba, stack, north, service)


## Śniadeckich's five–three–five stone bays and the zinc pairs above the cornice.
func _impan_fronts(body: PackedVector2Array) -> void:
	var w := kit_front(body[0], body[1])
	kit_night("office_rows", 26.4)
	var columns := kit_rhythm(0.75, w - 0.75,
			[0.92, 1, 1, 1, 1.05, -0.18, 1, 1.22, 1, -0.18, 1.05, 1, 1, 1, 0.92])
	var trim := IMPAN_WALL.darkened(0.15)
	for i in columns.size():
		var u := columns[i]
		for sill: float in [5.25, 9.7, 14.1]:
			kit_tenement_window(u, _g + sill, 2.6, 0.73, IMPAN_FRAME, trim,
					Head.HOOD if i == 6 else Head.LINTEL, IMPAN_PANE, Bars.CROSS)
		if i != 2:
			kit_casement(u, _g + 0.95, 2.45, 0.68, IMPAN_FRAME, IMPAN_PANE, Bars.CROSS, false)
	var entry := columns[2]
	kit_gateway(entry, _g + 0.12, 3.08, 1.11, trim)
	kit_lobby(entry - 0.78, entry + 0.78, 2.85, Color("#b99e7d"))
	_sc_institution_label("INSTYTUT LICZB", entry, _g + 4.4, 2.45, trim.darkened(0.47))
	kit_shade(0.18, w - 0.18, _g + 18.72, 0.36, IMPAN_WALL)
	kit_shade(0.18, entry - 1.50, _g + 4.15, 0.16, IMPAN_WALL)
	kit_shade(entry + 1.50, w - 0.18, _g + 4.15, 0.16, IMPAN_WALL)
	for u: float in kit_rhythm(0.8, w - 0.8, [1.1, 1, 1, 1.25, 1, 1, 1.1]):
		# The cheeks sit down into the zinc, leaving the long blue slope readable between pairs.
		_kbox(u - 1.42, u + 1.42, -1.42, -0.28, _g + 19.55, _g + 22.1, IMPAN_ZINC)
		kit_face(-0.28)
		kit_casements([u - 0.66, u + 0.66], [_g + 20.31], 1.35, 0.48, IMPAN_FRAME, IMPAN_PANE,
				Bars.MULLION, false)
		_kbox(u - 1.20, u + 1.20, -2.01, -1.47, _g + 23.5, _g + 25.1, IMPAN_ZINC)
		kit_face(-1.47)
		kit_casements([u - 0.53, u + 0.53], [_g + 23.91], 0.87, 0.37, IMPAN_FRAME, IMPAN_PANE,
				Bars.NONE, false)
	for edge: int in [2, 4]:
		var a := body[edge]
		var b := body[edge + 1]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("office_rows", 26.4)
		var rear := _spread(0.5, width - 0.5, 11 if edge == 4 else 2)
		kit_casements(rear, [_g + 1.35, _g + 5.55, _g + 9.85, _g + 14.2],
				2.24, 0.655, IMPAN_FRAME, IMPAN_PANE, Bars.MULLION, false)


## The classroom bays wrap the two projecting heads. The west rhythm follows the stepped plan.
func _pedagogika_fronts(body: PackedVector2Array) -> void:
	var upper_rows := [_g + 4.62, _g + 8.13, _g + 11.81, _g + 15.49]
	var light_stone := PEDAGOGIKA_RIM
	for front: Array in [
		[0, [1, 1.1, 1]], [2, [0.8, 0.8]],
		[4, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]],
		[6, [-0.7, 0.8]], [8, [1, 1.1, 1]],
	]:
		var edge: int = front[0]
		var w := kit_front(body[edge], body[edge + 1])
		kit_night("public_dark", 21.4)
		var columns := kit_rhythm(0.55, w - 0.55, front[1])
		var entry := w * 0.5
		var bars := Bars.TEE if edge == 4 else (Bars.MULLION if edge in [0, 8] else Bars.NONE)
		for u: float in columns:
			kit_lesenes(u - 0.7, u + 0.7, _g + 3.8, _g + 18.7, 1, light_stone, 1.4)
			kit_casements([u], upper_rows, 2.32, 0.55, PEDAGOGIKA_FRAME, PEDAGOGIKA_PANE,
					bars, false)
			if edge != 4 or absf(u - entry) > 2.25:
				kit_panes([u], [_g + 0.96], 1.05, 1.42, PEDAGOGIKA_PANE)
		kit_shade(0.1, w - 0.1, _g + 20.8, 0.31, PEDAGOGIKA_WALL)
		if edge == 4:
			kit_shade(0.1, entry - 2.06, _g + 0.68, 0.62, Color("#77756e"))
			kit_shade(entry + 2.06, w - 0.1, _g + 0.68, 0.62, Color("#77756e"))
			kit_gateway(entry, _g + 0.12, 3.15, 1.7, light_stone.darkened(0.18), false)
			kit_lobby(entry - 1.36, entry + 1.36, 3.15, Color("#b8a38d"))
			_sc_institution_label("WYDZIAŁ NAUCZANIA", entry + 4.5, _g + 3.30, 3.6, Color("#504a40"))
			kit_face(0.055)
			kit_canopy(entry, _g + 4.12, 2.25, 1.15, light_stone.darkened(0.20), PEDAGOGIKA_WALL)
		else:
			kit_shade(0.1, w - 0.1, _g + 0.68, 0.62, Color("#77756e"))
	for edge: int in [9, 19]:
		var a := body[edge]
		var b := body[(edge + 1) % body.size()]
		var w := kit_front_out(a, b, _out(body, a, b))
		kit_night("public_dark", 21.4)
		var columns := kit_rhythm(0.48, w - 0.48, [1, 1.08, 1.08, 1])
		kit_casements(columns, upper_rows, 2.32, 0.58, PEDAGOGIKA_FRAME, PEDAGOGIKA_PANE,
				Bars.NONE, false)
		kit_shade(0.12, w - 0.12, _g + 0.68, 0.62, Color("#77756e"))
		kit_panes(columns, [_g + 0.96], 1.1, 1.42, PEDAGOGIKA_PANE)
	for edge: int in [10, 12, 14, 16, 18]:
		var a := body[edge]
		var b := body[edge + 1]
		var w := kit_front_out(a, b, _out(body, a, b))
		kit_night("public_dark", 21.4)
		var columns := _spread(0.65, w - 0.65, roundi(w / 2.9))
		if edge == 14:
			for u: float in columns:
				kit_lesenes(u - 0.81, u + 0.81, _g + 3.8, _g + 18.7, 1, light_stone, 1.62)
		kit_panes(columns, upper_rows, 1.27, 2.2, PEDAGOGIKA_PANE, 0.08)
		kit_panes(columns, [_g + 1.05], 1.11, 1.4, PEDAGOGIKA_PANE)


## Put repeated rafters and two low rails on each plane, in the site's existing roof mesh.
func _koszykowa_atrium_bars(a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3) -> void:
	var lift := normal * 0.042
	var metal := KOSZYKOWA_LIBRARY_FRAME.darkened(0.14)
	for division in range(1, 8):
		var t := float(division) / 8.0
		_quad(a.lerp(b, t - 0.0028) + lift, a.lerp(b, t + 0.0028) + lift,
				d.lerp(c, t + 0.0028) + lift, d.lerp(c, t - 0.0028) + lift, normal, metal)
	for t: float in [0.34, 0.69]:
		var rail_lift := normal * 0.071
		_quad(a.lerp(d, t - 0.003) + rail_lift, b.lerp(c, t - 0.003) + rail_lift,
				b.lerp(c, t + 0.003) + rail_lift, a.lerp(d, t + 0.003) + rail_lift, normal, metal.darkened(0.05))


## The pale library has a classical street order, beside the Plomba's bronze screen.
func _koszykowa_library_fronts(historic: PackedVector2Array, plomba: PackedVector2Array,
		stack: PackedVector2Array, north: PackedVector2Array, service: PackedVector2Array) -> void:
	var stone := KOSZYKOWA_LIBRARY_WALL
	var frame := KOSZYKOWA_LIBRARY_FRAME
	var glass := KOSZYKOWA_LIBRARY_PANE
	var trim := stone.darkened(0.16)
	var bronze := KOSZYKOWA_LIBRARY_ACCENT
	var w := kit_front(historic[0], historic[1])
	kit_night("public_dark", 16.0)
	kit_flood(FLOOD_CREAM)
	var axes := kit_rhythm(0.65, w - 0.65, [1.25, 1, 1, 1, 1, 1, 1.25])
	kit_lesenes(axes[0] + 2.06, axes[-1] - 2.06, _g + 5.4, _g + 14.0, 6, stone.lightened(0.22), 0.63)
	for i in axes.size():
		var u := axes[i]
		kit_tenement_window(u, _g + 6.12, 3.45, 0.91, frame, trim, Head.HOOD, glass, Bars.GRID)
		kit_tenement_window(u, _g + 11.65, 1.88, 0.81, frame, trim, Head.LINTEL, glass, Bars.CROSS)
		if i == 0 or i == axes.size() - 1:
			kit_gateway(u, _g + 0.16, 3.54, 1.27, trim, false)
			if i == axes.size() - 1:
				kit_lobby(u - 0.97, u + 0.97, 3.28, Color("#ac9681"), true)
		else:
			kit_casement(u, _g + 1.30, 2.67, 0.77, frame, glass, Bars.CROSS, true, trim)
	kit_ledge(0.08, w - 0.08, _g + 14.56, 0.23, stone.lightened(0.12), 0.16)
	kit_shade(0.12, w - 0.12, _g + 14.56, 0.40, stone)
	kit_shade(0.12, w - 0.12, _g + 5.13, 0.26, stone)
	_flood = false

	w = kit_front(plomba[0], plomba[1])
	kit_night("public_dark", 18.3)
	var widths := [0.7, 1.0, 1.25, 1.25, 1.0, 0.7]
	var divisions := kit_rhythm(0.25, w - 0.25, widths)
	var panes := [2, 2, 3, 3, 2, 2]
	var bronze_glass := glass.lerp(Color("#5c4950"), 0.42).darkened(0.11)
	for i in divisions.size():
		var hw: float = (w - 0.5) * widths[i] / 11.8 - 0.043
		var u := divisions[i]
		var bottom := _g + (4.4 if i == 1 else 0.75)
		kit_curtain(u - hw, u + hw, bottom, _g + 17.85,
				2.0 * hw / panes[i], 3.4, bronze_glass, bronze.darkened(0.21), frame)
	var entry := divisions[1]
	kit_shopfront(entry, _g + 0.15, _g + 3.15, 1.68, bronze.lightened(0.19), glass, bronze)
	kit_lobby(entry - 1.27, entry + 1.27, 3.02, Color("#ad9376"), true)
	_sc_institution_label("CZYTELNIA NA KOSZYKOWEJ", entry, _g + 3.33, 3.28, stone.lightened(0.23))
	kit_shade(0.12, w - 0.12, _g + 18.15, 0.23, bronze)

	var a := stack[3]
	var b := stack[0]
	w = kit_front_out(a, b, _out(stack, a, b))
	kit_night("public_dark", 25.8)
	kit_panes(_spread(0.72, w - 0.72, 18),
			[_g + 2.02, _g + 4.9, _g + 7.78, _g + 10.66, _g + 13.54, _g + 16.42, _g + 19.3, _g + 22.18],
			0.53, 1.48, glass.darkened(0.09))
	for face: Array in [[north, 0, 4], [service, 2, 3]]:
		var ring: PackedVector2Array = face[0]
		var edge: int = face[1]
		a = ring[edge]
		b = ring[edge + 1]
		w = kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark", 16.7)
		for j in int(face[2]):
			kit_ribbon(0.6, w - 0.6, _g + 3.0 + j * 3.12, 1.45, 3.15, frame, glass)


## Small matte captions use the shared glyphs in contiguous strokes on the building mesh.
func _sc_institution_label(word: String, centre: float, bottom: float, width: float, ink: Color) -> void:
	var pixels := PixelFont.width(word)
	var scale := width / float(pixels)
	var left := centre - width * 0.5
	var pattern := []
	for row in PixelFont.ROWS:
		var line := PackedByteArray()
		line.resize(pixels + 1)
		pattern.append(line)
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
		var line: PackedByteArray = pattern[row]
		line[x] = 1
		pattern[row] = line)
	for row in PixelFont.ROWS:
		var start := -1
		var line: PackedByteArray = pattern[row]
		for x in line.size():
			if line[x] == 1 and start < 0:
				start = x
			elif line[x] == 0 and start >= 0:
				var y := bottom + (PixelFont.ROWS - row - 1) * scale
				_kquad(left + start * scale, left + x * scale, y, y + scale, _face + 0.11, ink)
				start = -1
const KEMAL_WALL := Color("#b6ac9b")
const KEMAL_GRANITE := Color("#737c80")
const KEMAL_ROOF := Color("#45474a")
const KEMAL_FRAME := Color("#d3d9d6")
const KEMAL_GLASS := Color("#627580")
const KEMAL_TUBE := Color(1.0, 0.42, 0.16)  # the original venue tube
const KEMAL_RIBBON_BAYS := [
	1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
]
const KEMAL_HEADS := [5.2, 20.5, 35.9, 51.0, 66.6, 82.2]


## The low east wing, long shaft and six raised roof heads follow the GUGiK roof bands.
## The game's shop occupies the ground-floor extension beside the shaft's avenue end.
func _build_kemal(_site: Dictionary) -> void:
	_g = map.terrain_height(KEMAL_DOOR.x, KEMAL_DOOR.y)
	_mode = M_STONE
	kit_front(KEMAL_CORNER, KEMAL_CORNER + KEMAL_AXIS)
	var base := kit_ccw(_lpoly([
		[-14.8, 0.0], [0.0, 0.0], [0.0, 2.2], [22.8, 2.2], [22.8, 8.8],
		[0.0, 8.8], [0.0, 52.2], [-1.1, 52.2], [-1.1, 66.8], [0.0, 66.8],
		[0.0, 92.7], [-14.4, 92.7], [-14.4, 10.7], [-20.3, 10.7],
		[-20.3, 2.4], [-14.8, 2.4],
	]))
	_prism(base, _g - 1.0, _g + 4.85, KEMAL_GRANITE, KEMAL_ROOF, M_STONE, M_STONE)
	_collide(base)
	# Five of the west stair stacks carry the projections of the roof heads to the plinth.
	var shaft_points := [[-14.4, 0.0], [-3.5, 0.0], [-3.5, 92.7], [-14.4, 92.7]]
	for i in range(KEMAL_HEADS.size() - 1, 0, -1):
		var start: float = KEMAL_HEADS[i]
		shaft_points.append_array([[-14.4, start + 5.6], [-15.45, start + 5.6], [-15.45, start], [-14.4, start]])
	var shaft := kit_ccw(_lpoly(shaft_points))
	_prism(shaft, _g + 4.85, _g + 28.0, KEMAL_WALL, KEMAL_ROOF, M_STONE, M_STONE)
	var shoulder := _lrect(Rect2(-20.3, 2.4, 5.9, 8.3))
	_prism(shoulder, _g + 4.85, _g + 26.5, KEMAL_WALL.darkened(0.1), KEMAL_ROOF, M_STONE, M_STONE)
	for start: float in KEMAL_HEADS:
		var left := -14.4 if start < 10.0 else -15.45
		var head := _lrect(Rect2(left, start, -9.05 - left, 5.6))
		_prism(head, _g + 28.0, _g + 31.0, KEMAL_GRANITE, KEMAL_ROOF, M_STONE, M_STONE)
	_kemal_facades()
	_kemal_shop()


## Avenue end first, then the long ribbons and quieter courtyard elevations.
func _kemal_facades() -> void:
	var north := Vector2(KEMAL_AXIS.y, -KEMAL_AXIS.x)
	var south := -north
	var head_east := KEMAL_CORNER - KEMAL_AXIS * 3.5
	var head_west := KEMAL_CORNER - KEMAL_AXIS * 14.4
	var rows: Array[float] = []
	for floor_index in 8:
		rows.append(_g + 5.55 + float(floor_index) * 2.75)
	var width := kit_front_out(head_west, head_east, north)
	kit_flat(5.0)
	kit_night("flats_warm")
	kit_lesenes(0.02, 2.25, _g + 4.88, _g + 27.98, 1, KEMAL_GRANITE, 2.23)
	# The blind corner field also wraps onto the first few metres of the flank.
	kit_casements(kit_rhythm(0.12, width - 0.18, [-0.8, 1.0, 1.0]), rows, 1.55, 1.36,
			KEMAL_FRAME, KEMAL_GLASS, Bars.MULLION, false)
	for row: int in [3, 4]:
		kit_balcony_run(2.55, width - 0.45, rows[row] - 0.15, Rail.SCREEN,
				KEMAL_GRANITE, KEMAL_WALL, 0.38, KEMAL_WALL)
	kit_shade(2.36, width - 0.04, _g + 27.88, 0.35, KEMAL_WALL)

	var tail_east := head_east + south * 92.7
	var tail_west := head_west + south * 92.7
	width = kit_front_out(head_east, tail_east, KEMAL_AXIS)
	kit_night("flats_warm")
	kit_flat(7.7)
	var bays := kit_rhythm(0.68, width - 3.95, KEMAL_RIBBON_BAYS)
	var band_start := bays[0] - 1.66
	var band_end := bays[-1] + 1.66
	for y: float in rows:
		kit_ribbon(band_start, band_end, y, 1.48, (band_end - band_start) / bays.size(),
				KEMAL_FRAME, KEMAL_GLASS)
	kit_ledge(0.1, width - 0.1, _g + 27.88, 0.22, KEMAL_GRANITE)
	kit_lesenes(width - 3.65, width - 0.01, _g + 4.87, _g + 27.87, 1, KEMAL_GRANITE, 3.64)

	width = kit_front_out(tail_east, tail_west, south)
	kit_flat(5.0)
	kit_night("flats_warm")
	kit_panes(kit_rhythm(1.0, width - 1.0, [1.0, 1.0, 1.0]), rows, 2.2, 1.45, KEMAL_GLASS)
	width = kit_front_out(tail_west, head_west, -KEMAL_AXIS)
	kit_flat(6.0)
	kit_night("flats_warm")
	# Three paired fields fit between each run of raised stair stacks.
	for section in 6:
		var centre := 13.0 + float(section) * 15.4
		var columns := kit_rhythm(centre - 6.4, minf(centre + 3.7, width - 1.0), [1, 1, 1])
		kit_panes(columns, rows, 2.25, 1.4, KEMAL_GLASS)
	for i in range(1, KEMAL_HEADS.size()):
		kit_face(1.05)
		var stair_u := width - float(KEMAL_HEADS[i]) - 2.8
		kit_panes([stair_u], rows, 1.08, 0.97, Color("#839088"))
	kit_front_out(KEMAL_CORNER + KEMAL_AXIS * 22.8 - north * 2.2,
			KEMAL_CORNER + KEMAL_AXIS * 22.8 - north * 8.8, KEMAL_AXIS)
	kit_shop_band(0.18, 6.44, _g + 0.72, _g + 3.73, 1.45, KEMAL_GLASS)

	# Tall glazing on the low east wing with a granite plinth below and a dark head above.
	kit_front_out(KEMAL_CORNER + south * 9.1, KEMAL_CORNER + south * 51.9, KEMAL_AXIS)
	kit_shop_band(0.12, 42.68, _g + 0.73, _g + 3.72, 1.92, KEMAL_GLASS)
	kit_shade(0.05, 42.75, _g + 4.2, 0.48, KEMAL_GRANITE)
	kit_front_out(KEMAL_CORNER + south * 67.05, KEMAL_CORNER + south * 92.7, KEMAL_AXIS)
	kit_shop_band(0.12, 25.49, _g + 0.73, _g + 3.72, 1.92, KEMAL_GLASS)
	kit_shade(0.06, 25.6, _g + 4.2, 0.48, KEMAL_GRANITE)


## The old two-row tube uses the same text and font on a warm red-orange fascia.
## The wall behind the serving hatch is the lit back of a shallow display window.
func _kemal_shop() -> void:
	var north := Vector2(KEMAL_AXIS.y, -KEMAL_AXIS.x)
	var front := KEMAL_CORNER - north * 2.2
	var width := kit_front_out(front, front + KEMAL_AXIS * 22.8, north)
	var soffit := Color("#292d30")
	var red := Color("#ad3323")
	var orange := Color("#ec6240")
	var cream := Color("#ffe5b0")
	var hatch := Color("#929c98")
	kit_shopfront(4.25, _g + 0.08, _g + 2.92, 3.86, hatch, KEMAL_GLASS, red)
	kit_shop_band(8.35, width - 0.12, _g + 0.64, _g + 3.21, 1.65, KEMAL_GLASS)
	kit_canopy(width * 0.5, _g + 4.55, width * 0.5, 1.48, soffit, KEMAL_GRANITE)
	_soffit(_lrect(Rect2(0.01, 0.01, width - 0.02, 1.47)), _g + 4.55, soffit)
	# Set the fascia near the canopy edge so the upper row clears it at the driving pitch.
	kit_ledge(0.17, 12.35, _g + 2.91, 1.59, red.darkened(0.16), 1.21)
	kit_face(1.23)
	kit_edge_line(Vector2(0.24, _g + 4.43), Vector2(12.28, _g + 4.43), orange, 0.075)
	kit_edge_line(Vector2(0.24, _g + 2.98), Vector2(12.28, _g + 2.98), orange, 0.075)
	var tube := KEMAL_TUBE.lerp(cream, 0.44)
	kit_letters("KEBAB", 4.05, _g + 3.68, 0.64, tube, M_LAMP)
	kit_letters("U KEMALA", 4.05, _g + 3.06, 0.52, tube, M_LAMP)
	kit_letters("PRAWDZIWY KEBAB", 9.53, _g + 3.53, 0.37, cream)
	kit_face(0.0)

	# The counter, its metal sill and dark hatch surround give the serving opening depth.
	kit_crown_band(_g + 1.08, _g + 2.76, Color("#9f825d"), 0.65, 5.66)
	kit_crown_band(_g + 0.19, _g + 2.79, Color("#857669"), 5.84, 7.99)
	_kbox(0.58, 5.76, 0.12, 0.62, _g + 0.10, _g + 1.05, red)
	_kbox(0.50, 5.82, 0.18, 0.74, _g + 1.06, _g + 1.19, hatch)
	_kbox(0.64, 5.71, 0.10, 0.49, _g + 2.68, _g + 2.79, soffit)
	for u: float in [0.71, 3.49, 5.69, 5.85, 7.96]:
		_lbox(u, 0.23, 0.038, 0.115, _g + 1.2, _g + 2.68, hatch)
	_kbox(6.68, 6.83, 0.13, 0.24, _g + 1.05, _g + 1.35, hatch)
	kit_face(0.08)
	kit_edge_line(Vector2(0.83, _g + 2.61), Vector2(5.54, _g + 2.61), Color("#d0a36c"), 0.095)
	kit_face(0.0)

	# An amber heater sits behind the stacked meat. The cone, skewer and drip tray
	# are static geometry in the building surface, alongside the glass.
	_kbox(1.02, 2.58, 0.21, 0.33, _g + 1.23, _g + 2.61, soffit)
	for y: float in [1.52, 1.81, 2.10, 2.39]:
		_kbox(1.12, 2.42, 0.35, 0.40, _g + y, _g + y + 0.075, Color("#c44924"), M_LAMP)
	_lbox(1.88, 0.49, 0.55, 0.31, _g + 1.21, _g + 1.27, hatch)
	var spit := _w(1.88, 0.55)
	_lbox(1.88, 0.55, 0.058, 0.058, _g + 1.28, _g + 2.57, hatch)
	_mode = M_MEMBRANE  # low warm spill on the meat from the grill
	_frustum(_circle(spit, 0.22, 8), _g + 1.39, _circle(spit, 0.39, 8),
			_g + 2.19, Color("#bd7147"))
	_frustum(_circle(spit, 0.39, 8), _g + 2.19, _circle(spit, 0.31, 8),
			_g + 2.44, Color("#dfa46c"), Color("#e2a571"))
	_mode = M_STONE

	var keep_roof := _no_roof
	_no_roof = true
	for u: float in [0.62, 6.36]:
		var a := _w(u, 0.78)
		var b := _w(u + 5.61, 0.78)
		_pow_festoon(Vector3(a.x, _g + 2.91, a.y), Vector3(b.x, _g + 2.91, b.y), 0.28, 7)
	_kemal_terrace(soffit, red, cream)
	_no_roof = keep_roof


## Keep the three dining sets in one narrow line to the west of the queue and doorway.
func _kemal_terrace(steel: Color, red: Color, cream: Color) -> void:
	for u: float in [9.85, 12.7, 15.55]:
		var at := _w(u, 2.75)
		var foot: float = map.terrain_height(at.x, at.y)
		_lbox(u, 2.75, 0.27, 0.27, foot - 0.05, foot + 0.15, steel)
		_lbox(u, 2.75, 0.1, 0.1, foot + 0.12, foot + 0.86, steel)
		var top := _circle(at, 0.67, 8)
		_prism(top, foot + 0.84, foot + 0.94, red, Color("#ce825e"), M_STONE, M_STONE)
		for offset: float in [-0.97, 0.97]:
			var seat := _w(u + offset, 3.17)
			var y: float = map.terrain_height(seat.x, seat.y)
			_lbox(u + offset, 3.17, 0.14, 0.15, y - 0.06, y + 0.44, steel)
			_prism(_circle(seat, 0.27, 6), y + 0.43, y + 0.54, red, Color("#b96b4e"), M_STONE, M_STONE)
	var shade_at := _w(15.55, 2.75)
	var shade_y: float = map.terrain_height(shade_at.x, shade_at.y)
	_lbox(15.55, 2.75, 0.06, 0.06, shade_y + 0.95, shade_y + 2.89, steel)
	var rim := _circle(shade_at, 1.24, 8)
	_prism(rim, shade_y + 2.47, shade_y + 2.59, cream, Color.TRANSPARENT, M_STONE)
	_pyramid(rim, shade_y + 2.59, shade_y + 2.95, Color("#d56a48"))

	var board := _w(8.55, 1.64)
	var board_y: float = map.terrain_height(board.x, board.y)
	_lbox(8.55, 1.64, 0.4, 0.065, board_y + 0.22, board_y + 1.34, steel)
	for u: float in [8.19, 8.91]:
		_lbox(u, 1.64, 0.055, 0.052, board_y - 0.055, board_y + 1.37, cream)
		var back := _w(u, 1.23)
		var top := _w(u, 1.60)
		_beam(Vector3(back.x, board_y - 0.03, back.y), Vector3(top.x, board_y + 1.34, top.y),
				0.09, cream, false)
	kit_face(1.73)
	kit_letters("MENU", 8.55, board_y + 0.94, 0.18, cream)
	for y: float in [0.46, 0.59, 0.72]:
		_kquad(8.30, 8.80, board_y + y, board_y + y + 0.035, 1.742, cream)
	kit_face(0.0)
	var bin := _w(0.58, 1.56)
	var bin_y: float = map.terrain_height(bin.x, bin.y)
	_prism(_circle(bin, 0.32, 8), bin_y - 0.05, bin_y + 0.79, steel, steel, M_STONE, M_STONE)
	_prism(_circle(bin, 0.36, 8), bin_y + 0.79, bin_y + 0.89, KEMAL_GRANITE, steel, M_STONE, M_STONE)


# --- Skorupki 4 and Żurawia 47 (docs/landmarks/specs/bfg.md and dsp.md) -------------------------

const BFG_ORIGIN := Vector2(-580.4, 931.4)
const BFG_FRONT_END := Vector2(-566.3, 926.4)
const BFG_WALL := Color("#c2ae95")
const BFG_ACCENT := Color("#76695b")
const BFG_FRAME := Color("#60686b")
const BFG_GLASS := Color("#506779")
const BFG_LOBBY := Color("#a89579")
const BFG_TERRACE := Color("#b7aa91")
const BFG_VAULT := Color("#4c6070")
const BFG_PLANT := Color("#d3cbc0")
const BFG_DECK := 25.9

const DSP_ORIGIN := Vector2(-875.9, 716.6)
const DSP_FRONT_END := Vector2(-853.6, 709.6)
const DSP_WALL := Color("#d9d1b9")
const DSP_ACCENT := Color("#4b4c46")
const DSP_FRAME := Color("#f1f0e4")
const DSP_GLASS := Color("#657582")
const DSP_LOBBY := Color("#a89579")
const DSP_COURT := Color("#bca88c")
const DSP_ROOF := Color("#60666d")
const DSP_DECK := 20.8


## Both city paths carry the named outlines. Claim the two BFG appendage shells by centre.
## At Żurawia keep the shared LoD2 run and cut only the pale L, short of the southern party wall.
func _find_skorupki_and_zurawia() -> void:
	var bfg := _landmark("Bankowy Fundusz Gwarancyjny")
	if bfg.size() >= 3:
		_add_site("bfg", [bfg, _square(Vector2(-577.93, 942.45), 0.75),
				_square(Vector2(-562.38, 928.98), 0.75)])
	var dsp := _landmark("Dom Spółdzielczości Pracy")
	if dsp.size() >= 3:
		# The run centre and the target's OSM centre are 5 m apart. Keep the run only.
		_add_site("dsp", [dsp], [_square(Vector2(-868.1, 737.85), 0.35)])
		sites[-1]["replaces_photo_front"] = "b1532"  # Żurawia 47
		kit_front(DSP_ORIGIN, DSP_FRONT_END)
		var cut := _lpoly([[-0.25, -0.25], [23.55, -0.25], [23.82, 14.92],
			[14.18, 14.98], [14.60, 35.71], [0.48, 36.19], [0.34, 31.50], [-0.25, 31.50]])
		lod2_tops.append([cut, -1.5, DSP_ORIGIN])


func _build_bfg(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(BFG_ORIGIN, BFG_FRONT_END)
	var foot := _lpoly([[0.32, 0.0], [14.98, 0.0], [15.05, 7.59],
		[20.85, 7.59], [20.95, 21.48], [22.35, 21.48], [22.35, 31.62],
		[-5.20, 31.62], [-5.43, 20.72], [-3.32, 20.72], [-3.39, 18.78],
		[-1.78, 18.78], [-1.82, 17.02], [0.32, 17.02]])
	# The upper wall bridges the recessed corner. The other walls run straight to the deck.
	var upper := foot.duplicate()
	upper[2] = _w(20.98, 0.0)
	var soffit := _g + 6.6
	for i in upper.size():
		var a := upper[i]
		var b := upper[(i + 1) % upper.size()]
		var bottom := soffit if i in [1, 2] else _g - 0.9
		_wall(a, b, bottom, _g + BFG_DECK, _out(upper, a, b), BFG_WALL)
	for i in [1, 2]:
		var a := foot[i]
		var b := foot[i + 1]
		_wall(a, b, _g - 0.9, soffit, _out(foot, a, b), BFG_WALL)
	_soffit(PackedVector2Array([foot[1], upper[2], foot[3], foot[2]]), soffit, BFG_WALL.darkened(0.15))
	_cap(kit_ccw(upper), _g + BFG_DECK, BFG_TERRACE)

	var stair := kit_ccw(_lpoly([[0.55, 11.85], [-0.35, 11.85], [-1.24, 12.40],
		[-1.53, 13.53], [-1.24, 14.66], [-0.35, 15.25], [0.55, 15.25]]))
	_prism(stair, _g - 0.9, _g + 13.8, BFG_VAULT, BFG_PLANT)
	var footprint := Geometry2D.merge_polygons(foot, stair)
	_collide(_largest(footprint))

	_lbox(9.18, 14.48, 5.65, 9.40, _g + BFG_DECK, _g + 26.85, BFG_PLANT)
	_bfg_vault(9.18, Vector2(5.08, 23.88), 5.65, _g + 26.85, 2.95, false)
	_bfg_vault(9.50, Vector2(0.04, 4.04), 2.70, _g + BFG_DECK, 1.55, true)
	var plant_roof := _g + 31.7
	var plant := _rect(9.25, 27.83, 8.30, 4.00)
	var plant_deck := _rect(9.25, 27.83, 7.90, 3.60)
	_prism(plant, _g + BFG_DECK, plant_roof, BFG_PLANT, Color.TRANSPARENT)
	_strip(plant_deck, plant, plant_roof, BFG_PLANT)
	_cap(plant_deck, plant_roof, Color("#69727b"))
	_lbox(9.8, 27.4, 1.9, 1.05, plant_roof, _g + 32.25, BFG_PLANT)
	_bfg_front(upper, foot)
	_bfg_returns(upper, stair)


## Solid blue-grey roof section with the curved profile across the front axis.
func _bfg_vault(u: float, depths: Vector2, half_width: float, spring: float, rise: float,
		close_back: bool) -> void:
	var along := Vector3(_a.x, 0.0, _a.y)
	var back := Vector3(_b.x, 0.0, _b.y)
	var fa := _w(u, depths.x)
	var ba := _w(u, depths.y)
	var front_centre := Vector3(fa.x, spring, fa.y)
	var back_centre := Vector3(ba.x, spring, ba.y)
	var prev := -along * half_width
	for segment in range(1, 11):
		var across := float(segment) / 5.0 - 1.0
		var at := along * (half_width * across) + Vector3.UP * (rise * sqrt(1.0 - across * across))
		var step := at - prev
		var normal := (Vector3.UP * step.dot(along) - along * step.y).normalized()
		_quad(front_centre + prev, back_centre + prev, back_centre + at, front_centre + at,
				normal, BFG_VAULT)
		_tri(front_centre, front_centre + prev, front_centre + at, -back, BFG_VAULT, Vector2.ZERO,
				Vector2.ZERO, Vector2.ZERO, spring + rise - _g)
		if close_back:
			_tri(back_centre, back_centre + prev, back_centre + at, back, BFG_VAULT, Vector2.ZERO,
					Vector2.ZERO, Vector2.ZERO, spring + rise - _g)
		# A few bars describe the main barrel's grid at driving distance.
		if not close_back:
			var roof_frame := Color("#879399")
			var length := depths.y - depths.x
			var bar_start := front_centre + normal * 0.038
			for rib in range(1, 6):
				var centre := bar_start + back * (length * rib / 6.0)
				var edge := back * 0.044
				_quad(centre + prev - edge, centre + prev + edge, centre + at + edge,
						centre + at - edge, normal, roof_frame)
			if segment % 2 == 1:
				var centre := front_centre + (prev + at) * 0.5 + normal * 0.074
				var edge := step.normalized() * 0.029
				_quad(centre - edge, centre - edge + back * length, centre + edge + back * length,
						centre + edge, normal, roof_frame)
		prev = at


## The long piers run past several floors, with a wider glazed field over the lobby.
func _bfg_front(upper: PackedVector2Array, foot: PackedVector2Array) -> void:
	var width := kit_front(upper[2], upper[0])
	var bays := kit_rhythm(0.3, width - 0.3, [-0.2, 0.85, 1, 1, 1.25, 1, 1, 0.8, -0.2])
	var rows := [_g + 6.99, _g + 10.18, _g + 13.39, _g + 16.58, _g + 19.78, _g + 23.03]
	kit_flat(0.0)
	kit_night("office_rows", BFG_DECK)
	kit_lesenes(bays[3], bays[3], _g + 6.66, _g + 25.48, 1, BFG_ACCENT, 3.15)
	for i in bays.size():
		var half := 1.42 if i == 3 else (0.82 if i in [0, 6] else 0.98)
		var bars := Bars.THIRDS if i in [2, 3, 4] else Bars.MULLION
		kit_casements([bays[i]], rows, 1.98, half, BFG_FRAME, BFG_GLASS, bars, false)
	kit_shade(0.16, width - 0.16, _g + 25.82, 0.20, BFG_WALL)

	width = kit_front(foot[1], foot[0])
	kit_night("office_rows", BFG_DECK)
	var door := width * 0.42
	var base := kit_rhythm(0.6, width - 0.55, [1.05, 1.75, 1.05, 1.05])
	for i in [0, 2, 3]:
		kit_curtain(base[i] - 0.96, base[i] + 0.96, _g + 0.25, _g + 6.22, 0.62, 2.95,
				BFG_GLASS, BFG_ACCENT, BFG_FRAME)
	kit_curtain(door - 2.04, door + 2.04, _g + 2.97, _g + 6.23, 0.82, 3.25,
			BFG_GLASS, BFG_ACCENT, BFG_FRAME)
	kit_lobby(door - 1.91, door + 1.91, 2.96, BFG_LOBBY)
	kit_face(0.13)
	kit_lesenes(door - 1.86, door + 1.86, _g + 0.1, _g + 2.96, 5, BFG_FRAME, 0.08)
	kit_face(0.038)
	kit_canopy(door, _g + 3.15, 2.24, 2.65, BFG_GLASS.lightened(0.25), BFG_WALL)
	_kquad(door - 2.16, door + 2.16, _g + 3.48, _g + 4.09, 0.13, BFG_ACCENT.darkened(0.18))
	kit_face(0.043)
	_south_centre_fascia("FUNDUSZ SPOKOJU", door, _g + 3.78, 0.38, 4.03, BFG_TERRACE.lightened(0.30))

	# The set-back east corner carries a shorter glazed bay under the overhang.
	width = kit_front(foot[3], foot[2])
	kit_night("office_rows", BFG_DECK)
	var recess := kit_rhythm(0.38, width - 0.36, [1, 1.18, 0.92])
	for u in recess:
		kit_panes([u], [_g + 0.95, _g + 3.58], 1.28, 2.25, BFG_GLASS)


## The stone side planes step back towards the rear. The short glass bow follows its facets.
func _bfg_returns(upper: PackedVector2Array, stair: PackedVector2Array) -> void:
	var rows := [_g + 6.89, _g + 10.15, _g + 13.44, _g + 16.64, _g + 19.84, _g + 23.11]
	var rhythms := {
		2: [1.15, 1.15, -0.28], 3: [-0.24, 0.8, 1, 0.8, 1, -0.22], 5: [1, 1, 1, -0.23],
		7: [1.05, 1, 1, 0.8], 13: [1, 1.05, 1, 0.85, -0.65],
	}
	for edge: int in rhythms:
		var a := upper[edge]
		var b := upper[(edge + 1) % upper.size()]
		var width := kit_front_out(a, b, _out(upper, a, b))
		var bays := kit_rhythm(0.55, width - 0.55, rhythms[edge])
		kit_night("office_rows", BFG_DECK)
		for col in bays.size():
			for row: float in rows:
				if edge in [7, 13] and row >= _g + 16.6:
					kit_ribbon(bays[col] - 0.93, bays[col] + 0.93, row, 1.74, 0.92,
							BFG_FRAME, BFG_GLASS)
				elif edge != 13 or col != 0 or row >= _g + 13.7:
					kit_casement(bays[col], row, 1.74, 0.86, BFG_FRAME, BFG_GLASS, Bars.NONE, false)
		if edge in [3, 5, 7]:
			kit_casements(bays, [_g + 3.21], 2.02, 0.79, BFG_FRAME, BFG_GLASS,
					Bars.NONE, false)
		kit_shade(0.16, width - 0.16, _g + 25.85, 0.21, BFG_WALL)
	for i in stair.size():
		var a := stair[i]
		var b := stair[(i + 1) % stair.size()]
		var width := kit_front_out(a, b, _out(stair, a, b))
		if _b.dot((upper[7] - upper[6]).normalized()) < 0.2:
			continue
		kit_night("office_rows", 13.8)
		kit_casements([width * 0.5], [_g + 1.37, _g + 4.35, _g + 7.43, _g + 10.52],
				2.32, width * 0.33, BFG_FRAME, BFG_GLASS, Bars.NONE, false)
	kit_front_out(upper[6], upper[7], _out(upper, upper[6], upper[7]))
	kit_night("office_rows", BFG_DECK)
	kit_panes([3.0, 4.96, 22.6], [_g + 22.05], 0.64, 1.05, BFG_GLASS)


func _build_dsp(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(DSP_ORIGIN, DSP_FRONT_END)
	var ring := _lpoly([[0.02, 0.0], [23.36, 0.0], [23.67, 14.76], [15.19, 14.80],
		[14.06, 16.06], [14.43, 35.82], [0.72, 36.27], [0.55, 31.65]])
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var wall := DSP_COURT if i in [2, 3, 4, 5] else DSP_WALL
		_wall(a, b, _g - 0.9, _g + DSP_DECK, _out(ring, a, b), wall)
	_cap(kit_ccw(ring), _g + DSP_DECK, DSP_ROOF)
	_collide(ring)

	_lbox(8.3, 12.55, 2.7, 2.0, _g + DSP_DECK, _g + 23.6, DSP_WALL, M_STONE,
			DSP_ROOF.lightened(0.22))
	for vent: Vector4 in [Vector4(5.3, 4.8, 0.57, 0.64), Vector4(11.7, 6.0, 0.32, 0.66),
			Vector4(20.1, 5.65, 0.33, 0.70), Vector4(4.0, 17.4, 0.32, 0.74),
			Vector4(8.8, 21.0, 0.33, 0.74), Vector4(8.7, 24.6, 0.28, 0.57)]:
		_lbox(vent.x, vent.y, vent.z, vent.w, _g + DSP_DECK, _g + DSP_DECK + 0.52,
				DSP_ROOF.darkened(0.10))
	for light: Vector4 in [Vector4(3.3, 8.7, 0.73, 0.45), Vector4(16.9, 6.35, 0.64, 0.58),
			Vector4(18.8, 10.2, 0.73, 0.49), Vector4(22.15, 12.9, 0.62, 0.53)]:
		_lbox(light.x, light.y, light.z, light.w, _g + DSP_DECK, _g + DSP_DECK + 0.25,
				DSP_ROOF.darkened(0.17))
	_dsp_public_front(ring[1], ring[0], true)
	_dsp_public_front(ring[0], ring[7], false)
	_dsp_court_fronts(ring)


## Żurawia has nine bays, the parking court fourteen. The top row clears the darker panels.
func _dsp_public_front(a: Vector2, b: Vector2, street: bool) -> void:
	var width := kit_front(a, b)
	var rhythm := [-0.24, 0.92, 1, 1, 0.90, 1.24, 0.87, 0.93, 1, 1, -0.28] if street \
			else [-0.38, 0.88, 1, 1, 0.90, 0.82, 1, 1, 0.95, 1.02, 1.05, 0.90, 0.84,
				0.90, 0.96, -0.35]
	var bays := kit_rhythm(0.26, width - 0.26, rhythm)
	var dark_panels := [0, 3, 5, 8] if street else [0, 3, 4, 7, 10, 11]
	kit_flat(0.0)
	kit_night("office_rows", DSP_DECK)
	kit_lesenes(width * 0.5, width * 0.5, _g - 0.25, _g + 4.48, 1, DSP_ACCENT, width - 0.02)
	for i: int in dark_panels:
		kit_lesenes(bays[i], bays[i], _g + 5.21, _g + 15.67, 1, DSP_ACCENT.lightened(0.14), 0.82)
	var lower := [_g + 5.87, _g + 9.63, _g + 13.40]
	for i in bays.size():
		var half := 0.42 if i in dark_panels else 0.54
		kit_casements([bays[i]], lower, 1.88, half, DSP_FRAME, DSP_GLASS, Bars.CROSS)
		kit_casement(bays[i], _g + 18.16, 1.49, half, DSP_FRAME, DSP_GLASS, Bars.CROSS)
	kit_shade(0.09, width - 0.09, _g + 20.72, 0.27, DSP_WALL)
	kit_ledge(0.035, width - 0.035, _g + 4.44, 0.15, DSP_ACCENT.lightened(0.16), 0.10)

	var shops := [0, 1, 2, 6, 8] if street else [0, 2, 5, 8]
	kit_face(0.041)
	for i: int in shops:
		kit_shopfront(bays[i], _g + 0.36, _g + 2.81, 0.94, DSP_FRAME, DSP_GLASS, DSP_ACCENT)
	if street:
		var door := bays[4]
		kit_gateway(door, _g + 0.08, 2.55, 0.98, DSP_ACCENT.lightened(0.34))
		kit_lobby(door - 0.72, door + 0.72, 2.55, DSP_LOBBY)
		kit_face(0.17)
		kit_lesenes(door - 0.67, door + 0.67, _g + 0.12, _g + 2.55, 3, DSP_ACCENT, 0.07)
		kit_face(0.041)
		_south_centre_fascia("DOM WSPÓLNEJ PRACY", door, _g + 4.01, 0.40, 6.30, DSP_FRAME)
		_south_centre_fascia("47", door - 1.68, _g + 2.47, 0.24, 0.52, DSP_FRAME)


func _dsp_court_fronts(ring: PackedVector2Array) -> void:
	var rows := [_g + 5.89, _g + 9.67, _g + 13.41, _g + 17.75]
	for edge: int in [2, 3, 4, 6]:
		var a := ring[edge]
		var b := ring[edge + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows", DSP_DECK)
		if edge == 6:
			kit_lesenes(width * 0.5, width * 0.5, _g - 0.25, _g + 4.48, 1, DSP_ACCENT, width - 0.02)
		var bays := maxi(1, roundi(width / 3.2))
		kit_panes(_spread(0.15, width - 0.15, bays), rows, minf(1.02, width * 0.65), 1.43, DSP_GLASS)


## Paint the shared font as one quad per horizontal stroke in the landmark mesh.
func _south_centre_fascia(word: String, centre: float, mid_y: float, height: float, width: float,
		colour: Color) -> void:
	var chars := PixelFont.width(word)
	var dx := width / chars
	var dy := height / PixelFont.ROWS
	var left := centre - width * 0.5
	var top := mid_y + height * 0.5
	var rows: Array[Array] = []
	for row in PixelFont.ROWS:
		rows.append([])
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void: rows[row].append(x))
	for row in rows.size():
		if rows[row].is_empty():
			continue
		var start: int = rows[row][0]
		var end := start
		rows[row].append(chars + 1)
		for x: int in rows[row]:
			if x > end + 1:
				_kquad(left + start * dx, left + (end + 1) * dx, top - (row + 1) * dy,
						top - row * dy, _face + 0.13, colour)
				start = x
			end = x


# --- Nobu Hotel Warsaw and Aleja Niepodległości 243 (row 56) ----------------------------------

const NOBU_FRAME := Color("#20292b")
const NOBU_GLASS := Color("#698489")
const NOBU_KOSZYKOWA := [1.2, 1, 1, 1, 1, 1, 1, 1, 1,
		0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, -0.6]
const NOBU_WILCZA := [1.2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
		0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, -0.6, -0.8]
const SWW_WALL := Color("#777771")
const SWW_BASE := Color("#a19a8b")
const SWW_FRAME := Color("#d2d5cc")
const SWW_GLASS := Color("#637778")
const SWW_AVENUE := [-0.65, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.15,
		1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
		1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.3, -0.7]


func _find_nobu_and_sww() -> void:
	var nobu := _landmark("Nobu Hotel Warsaw")
	if nobu.size() >= 3:
		_add_site("nobu_hotel", [nobu])
	var sww := _landmark("Służba Wywiadu Wojskowego")
	if sww.size() >= 3:
		_add_site("sww", [sww])
		sites[-1]["replaces_photo_front"] = "b7719"  # Aleja Niepodległości 243


func _build_nobu_hotel(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var wall := Color("#404649")
	var deck := Color("#656c70")
	var foot := _g - 0.8
	# Split the named outline at the terrace seam, retaining the rounded Wilcza–Koszykowa nose.
	var wedge := kit_ccw(PackedVector2Array([
		Vector2(-1097.4, 1227.6), Vector2(-1151.7, 1222.7), Vector2(-1152.6, 1222.3),
		Vector2(-1153.2, 1221.4), Vector2(-1153.0, 1220.5), Vector2(-1152.1, 1219.8),
		Vector2(-1107.9, 1204.1), Vector2(-1107.2, 1206.0), Vector2(-1099.5, 1203.4),
		Vector2(-1094.1, 1219.7), Vector2(-1096.7, 1220.5),
	]))
	var levels := [4.1, 8.15, 11.34, 14.53, 17.72, 20.91, 24.1]
	var offsets := [-0.65, 0.79, -0.50, 0.72, -0.57, 0.55, -0.70]
	var base := _ring_out(wedge, offsets[0])
	var below := base
	var bottom := foot
	for i in levels.size():
		var top: float = _g + levels[i]
		var ring := _ring_out(wedge, offsets[i])
		if i > 0:
			if offsets[i] > offsets[i - 1]:
				_strip(below, ring, bottom, wall.darkened(0.18), true)
			else:
				_strip(ring, below, bottom, deck)
		_prism(ring, bottom, top, wall, deck if i == levels.size() - 1 else Color.TRANSPARENT)
		_nobu_extension_floor(ring, i, bottom, top, wall)
		below = ring
		bottom = top
	_collide(base)

	# Low volume at the junction. The open terrace above separates the two rooflines.
	var link := kit_ccw(PackedVector2Array([
		Vector2(-1100.0, 1205.3), Vector2(-1095.9, 1203.9),
		Vector2(-1090.8, 1217.8), Vector2(-1095.4, 1219.1),
	]))
	_prism(link, foot, _g + 6.2, wall.darkened(0.10), deck)
	_collide(link)

	var rialto := kit_ccw(PackedVector2Array([
		Vector2(-1097.6, 1200.4), Vector2(-1076.0, 1192.7), Vector2(-1073.2, 1194.0),
		Vector2(-1067.7, 1210.0), Vector2(-1091.2, 1218.7),
	]))
	var eave := _g + 24.4
	var zinc := Color("#535860")
	var roof_centre := _centre(rialto)
	var attic := PackedVector2Array()
	var ridge := PackedVector2Array()
	for corner in rialto:
		attic.append(corner.lerp(roof_centre, 0.14))
		ridge.append(corner.lerp(roof_centre, 0.51))
	_prism(rialto, foot, eave, Color("#d6c8b3"), Color.TRANSPARENT)
	_frustum(rialto, eave, attic, _g + 27.4, zinc)
	_frustum(attic, _g + 27.4, ridge, _g + 28.7, zinc.lightened(0.08), zinc.lightened(0.08))
	_collide(rialto)
	_nobu_rialto_fronts(rialto)
	var ridge_width := kit_front_out(ridge[0], ridge[1], _out(ridge, ridge[0], ridge[1]))
	for u: float in _spread(0.5, ridge_width - 0.5, 4):
		kit_chimney(u, -3.2, _g + 28.55, 0.85, zinc.lightened(0.20), 0.74)

	kit_front(Vector2(-1151.7, 1222.7), Vector2(-1097.4, 1227.6))
	var roof := _g + 24.1
	var plant := Color("#8b8e8b")
	_lbox(47.5, -14.1, 2.40, 2.40, roof, roof + 2.3, plant)
	_lbox(43.3, -10.7, 1.05, 3.75, roof, roof + 1.4, plant.darkened(0.08))
	_lbox(34.0, -6.9, 2.25, 1.85, roof, roof + 1.6, plant)


## On the wedge the rooms follow two measured rhythms with a shared glazed nose.
func _nobu_extension_floor(ring: PackedVector2Array, floor_index: int, bottom: float, top: float,
		wall: Color) -> void:
	for street: int in [0, 5]:
		var a := ring[street]
		var b := ring[street + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_flat(3.6)
		kit_night("hotel_grid", 24.1)
		if floor_index == 0:
			var stores := kit_rhythm(0.55, width - 0.8, [1.2, 1, 1, 1, 1])
			var lobby := stores[0]
			var half := width * 0.083
			for u: float in stores:
				if u != lobby:
					kit_shopfront(u, _g + 0.22, _g + 2.93, half, NOBU_FRAME, NOBU_GLASS, wall)
			kit_lobby(lobby - half, lobby + half, 3.05, Color("#b89873"))
			kit_shade(0.5, width - 0.5, _g + 4.02, 0.3, wall)
			if street == 5:
				_nobu_letters(lobby, _g + 3.14)
			continue

		var rhythm: Array = (NOBU_KOSZYKOWA if street == 0 else NOBU_WILCZA).duplicate()
		if _a.x < 0.0:
			rhythm.reverse()
		var cols := kit_rhythm(0.22, width - 0.22, rhythm)
		var nose := cols[0] if _a.x > 0.0 else cols[-1]
		var units := 0.0
		for bay: float in rhythm:
			units += absf(bay)
		var scale := (width - 0.44) / units
		var at := 0.22
		var start := 0
		while start < rhythm.size():
			var unit := float(rhythm[start])
			var end := start + 1
			while end < rhythm.size() and rhythm[end] == unit:
				end += 1
			var span := (end - start) * absf(unit) * scale
			if unit > 0.0:
				var setback := floor_index in [2, 4, 6]
				if setback and unit == 1.2:
					kit_loggia(nose, bottom + 0.25, top - bottom - 0.5, span * 0.46,
							Rail.GLASS, NOBU_GLASS.darkened(0.18), wall, NOBU_GLASS)
				elif floor_index == 1:
					kit_curtain(at + 0.07, at + span - 0.07, bottom + 0.18, top - 0.2,
							unit * scale, top - bottom, NOBU_GLASS, wall, NOBU_FRAME)
				else:
					var sill := bottom + (0.52 if setback else 0.42)
					kit_ribbon(at + 0.08, at + span - 0.08, sill,
							top - sill - (0.32 if setback else 0.21), unit * scale, NOBU_FRAME, NOBU_GLASS)
			at += span
			start = end
		kit_shade(0.25, width - 0.25, top - 0.035, 0.07, wall)

	for edge: int in range(1, 5):
		var a := ring[edge]
		var b := ring[edge + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("hotel_grid", 24.1)
		if width < 0.52:
			continue
		if floor_index == 0:
			kit_lobby(0.21, width - 0.21, 3.0, Color("#b89873"))
		else:
			var sill := bottom + 0.53
			kit_casement(width * 0.5, sill, top - sill - 0.24, width * 0.5 - 0.21,
					NOBU_FRAME, NOBU_GLASS, Bars.NONE, false)
	if floor_index > 0:
		# The short Wilcza return carries the last three bays before the terrace.
		var width := kit_front_out(ring[7], ring[8], _out(ring, ring[7], ring[8]))
		kit_night("hotel_grid", 24.1)
		kit_ribbon(0.52, width - 0.52, bottom + 0.5, top - bottom - 0.82,
				(width - 1.04) / 3.0, NOBU_FRAME, NOBU_GLASS)


## Warm wall-mounted letters use the shared glyphs and the building's own lamp material.
func _nobu_letters(centre: float, y: float) -> void:
	const WORD := "NOBO"
	const PITCH := 0.145
	var u := centre - 11.5 * PITCH
	for letter in WORD:
		for pixel: Vector2i in _pow_glyph(letter):
			var left := u + pixel.x * PITCH
			var baseline := y + (6 - pixel.y + PixelFont.BODY) * PITCH
			kit_edge_line(Vector2(left, baseline), Vector2(left + PITCH, baseline),
					Color("#ffdfae"), PITCH * 0.9)
		u += (_pow_glyph_w(letter) + 1) * PITCH


func _nobu_rialto_fronts(ring: PackedVector2Array) -> void:
	var wall := Color("#d6c8b3")
	var accent := Color("#91785f")
	var trim := Color("#ac8e72")
	var frame := Color("#514943")
	var glass := Color("#71878b")
	var rows := [5.0, 8.85, 12.7, 16.55, 20.4]
	var rhythms := [[1, 1, 1.15, 1, 1, 0.85], [0.85], [1, 1.1, 1, 0.9]]
	for edge in rhythms.size():
		var a := ring[edge]
		var b := ring[edge + 1]
		var w := kit_front_out(a, b, _out(ring, a, b))
		kit_night("hotel_grid", 24.4)
		var cols := kit_rhythm(0.48, w - 0.48, rhythms[edge])
		kit_shade(0.24, w - 0.24, _g + 24.3, 0.35, wall)
		if edge == 1:
			kit_gateway(cols[0], _g + 0.22, 3.0, 0.85, trim, false)
			kit_canopy(cols[0], _g + 4.10, 1.08, 1.05, glass.darkened(0.24), wall)
			for row: float in rows:
				kit_french_balcony(cols[0], _g + row, 2.58, 0.65, frame, frame, glass, trim)
			continue
		kit_ledge(0.18, w - 0.18, _g + 0.04, 0.6, accent, 0.06)
		for u: float in cols:
			kit_shopfront(u, _g + 0.74, _g + 3.52, 0.79, frame, glass, accent)
			for i in rows.size():
				var y: float = _g + rows[i]
				if i in [1, 2]:
					kit_tenement_window(u, y, 2.12, 0.58, frame, trim,
							Head.HOOD if i == 1 else Head.LINTEL, glass, Bars.CROSS)
				else:
					kit_casement(u, y, 2.34 if i == 0 else 1.87, 0.57,
							frame, glass, Bars.CROSS, true)
		kit_shade(0.24, w - 0.24, _g + 4.53, 0.21, wall)


func _build_sww(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	# Four corners preserve the mapped run and avoid tiny bends along the roof edge.
	var slab := kit_ccw(PackedVector2Array([outline[0], outline[5], outline[6], outline[8]]))
	var eave := _g + 20.8
	var roof := Color("#505257")
	var edge := _ring_out(slab, 0.32)
	_prism(slab, _g - 0.85, eave - 0.25, SWW_WALL, Color.TRANSPARENT)
	_strip(slab, edge, eave - 0.25, roof.darkened(0.15), true)
	_prism(edge, eave - 0.25, eave, roof, Color.TRANSPARENT)
	_frustum(edge, eave, _ring_out(slab, -0.95), eave + 0.55, roof, roof)
	_collide(slab)
	_sww_avenue(slab)
	var rear := kit_front_out(slab[2], slab[3], _out(slab, slab[2], slab[3]))
	kit_night("office_rows", 20.8)
	kit_panes(_spread(1.0, rear - 1.0, 10),
			[_g + 5.2, _g + 8.8, _g + 12.4, _g + 16.0], 1.55, 1.48, SWW_GLASS)


## Dark masonry piers separate the pairs in all four upper rows in one pass.
func _sww_avenue(slab: PackedVector2Array) -> void:
	var w := kit_front_out(slab[0], slab[1], _out(slab, slab[0], slab[1]))
	kit_flat(2.5)
	kit_night("office_rows", 20.8)
	var rhythm := SWW_AVENUE.duplicate()
	if _a.y < 0.0:
		rhythm.reverse()
	var cols := kit_rhythm(0.2, w - 0.2, rhythm)
	var unit := (w - 0.4) / 45.8
	var rows := [_g + 5.66, _g + 9.19, _g + 12.72, _g + 16.25]
	var at := 0.2
	var start := 0
	while start < rhythm.size():
		var bay := float(rhythm[start])
		var end := start + 1
		while end < rhythm.size() and rhythm[end] == bay:
			end += 1
		var span := (end - start) * absf(bay) * unit
		if bay > 0.0:
			for y: float in rows:
				kit_ribbon(at + 0.08, at + span - 0.08, y, 1.78, bay * unit * 0.5, SWW_FRAME, SWW_GLASS)
		at += span
		start = end
	kit_face(0.075)
	for i in range(1, cols.size()):
		var between := (cols[i - 1] + cols[i]) * 0.5
		kit_lesenes(between, between, _g + 5.52, _g + 18.16, 1, SWW_WALL, 0.72)
	kit_face(0.0)
	kit_shade(0.35, w - 0.35, _g + 20.15, 0.33, SWW_WALL)
	kit_lesenes(0.9, w - 0.9, _g + 18.75, _g + 19.68, 29, SWW_BASE, 0.32)
	kit_ledge(0.22, w - 0.22, _g + 0.25, 0.72, SWW_BASE, 0.07)
	var portals := [cols[10], cols[31]]
	var left := 0.8
	# The ground ribbon has a few lit bays in the photo, without a whole floor on.
	kit_night("industrial", 20.8)
	for door: float in portals:
		kit_ribbon(left, door - 1.45, _g + 1.8, 2.1, unit, SWW_FRAME, SWW_GLASS.darkened(0.1))
		kit_gateway(door, _g + 1.08, 3.42, 0.94, SWW_BASE.darkened(0.23), false)
		kit_ledge(door - 1.14, door + 1.14, _g + 0.68, 0.4, SWW_BASE, 0.75)
		kit_ledge(door - 1.14, door + 1.14, _g + 0.16, 0.52, SWW_BASE, 1.18)
		left = door + 1.45
	kit_ribbon(left, w - 0.8, _g + 1.8, 2.1, unit, SWW_FRAME, SWW_GLASS.darkened(0.1))


# --- Plac Powstańców Warszawy and Boduena (row 71) -----------------------------------

const TVP_SQUARE_ORIGIN := Vector2(-773.5, -135.2)
const TVP_SQUARE_AXIS := Vector2(0.944, -0.330)
const TVP_SQUARE_STONE := Color("#d0c3ae")
const TVP_SQUARE_BASE := Color("#8c7b69")
const TVP_SQUARE_FRAME := Color("#494440")
const TVP_SQUARE_GLASS := Color("#5b666d")
const TVP_SQUARE_NEON := Color("#a5d2ff")
const TVP_SQUARE_ROOF := Color("#4f5053")
const TVP_SQUARE_CORNICE := 23.4
const TVP_SQUARE_ATTIC := 27.2

const NSA_JASNA_AT := Vector2(-776.1, 17.1)
const NSA_BODUENA_AT := Vector2(-727.9, 36.2)
const NSA_JASNA_STONE := Color("#c4b9a4")
const NSA_JASNA_BASE := Color("#877368")
const NSA_BODUENA_STONE := Color("#c8ba9f")
const NSA_FRAME := Color("#3c3835")
const NSA_GLASS := Color("#51626b")
const NSA_ENTRY_LIGHT := Color("#898076")
const NSA_WARM_LIGHT := Color("#f1d9ae")
const NSA_DARK_ROOF := Color("#64686c")
const NSA_JASNA_ATTIC := Color("#555b5b")
const NSA_BODUENA_CROWN := Color("#5b6867")


func _find_tvp_powstancow() -> void:
	var corner := _landmark_near("Telewizja Polska", Vector2(-762.2, -157.0), 12.0)
	var moniuszki := _outline_at(Vector2(-791.0, -134.0))
	if corner.size() < 3 or moniuszki.size() < 3:
		return
	# The Moniuszki 2/2A part shares one LoD2 run with the named plot. Its zone contains
	# the run centre at (-781.85, -149.89) and ends at the neighbouring Jasna-side run.
	_add_site("tvp_powstancow", [corner, moniuszki])
	sites[-1]["ring"] = corner
	sites[-1]["replaces_photo_front"] = "b6843"


## The 3D view and map show a rounded square frontage on the taller L and a much
## lower studio behind its Moniuszki range. The roof reference supplies the skylight and plant.
func _build_tvp_powstancow(site: Dictionary) -> Array[PackedVector2Array]:
	_o = TVP_SQUARE_ORIGIN
	_a = TVP_SQUARE_AXIS
	_b = Vector2(_a.y, -_a.x)
	_g = _ground_under(site["ring"])
	_mode = M_STONE
	var body := _lpoly([[-28.6, -0.8], [-22.1, -0.5], [-22.1, 2.1], [-14.2, 2.4],
		[-14.1, -0.1], [0.0, 0.5], [16.8, 0.5], [18.8, 0.9], [20.1, 1.8],
		[20.8, 3.3], [21.4, 31.0], [20.3, 31.0], [20.4, 34.6],
		[0.7, 34.7], [0.3, 13.5], [-28.6, 12.8]])
	var attic := _grown(kit_ccw(body), -0.85)
	var hall := _lpoly([[-28.6, 12.8], [0.3, 13.5], [0.6, 26.7], [-29.0, 25.7]])
	# The pick rectangles of the L-shaped roof's triangles reach the Prudential.
	# The build hook registers the studio's two footprints for its card instead.
	var card_id := _id
	_id = 0
	_prism(body, _g - 0.6, _g + TVP_SQUARE_CORNICE, TVP_SQUARE_STONE, TVP_SQUARE_ROOF)
	_prism(attic, _g + TVP_SQUARE_CORNICE, _g + TVP_SQUARE_ATTIC,
		TVP_SQUARE_STONE, TVP_SQUARE_ROOF)
	_prism(hall, _g - 0.6, _g + 8.2, Color("#9b9290"), Color("#575a5d"))
	_lbox(-15.0, 20.0, 4.1, 1.8, _g + 8.2, _g + 10.0, Color("#797f82"))
	_pyramid(_rect(10.0, 11.5, 4.3, 4.3), _g + TVP_SQUARE_ATTIC,
		_g + TVP_SQUARE_ATTIC + 2.8, Color("#8b959a"))
	_lbox(11.7, 22.3, 2.8, 2.55, _g + TVP_SQUARE_ATTIC, _g + 29.1,
		Color("#858585"), M_STONE, TVP_SQUARE_ROOF)
	_lbox(6.2, 28.4, 2.65, 2.1, _g + TVP_SQUARE_ATTIC, _g + 29.8,
		Color("#a19e96"), M_STONE, TVP_SQUARE_ROOF)
	_lbox(12.5, 30.2, 1.75, 1.3, _g + TVP_SQUARE_ATTIC, _g + 28.3, Color("#777a7c"))
	for ring in [body, hall]:
		_collide(ring)
		pocket_rings.append(ring)
	# Two runs of the same fictional station name face the square and Moniuszki.
	for face: Array in [[_w(10.0, 1.95), _a], [_w(19.7, 6.3), _b]]:
		var at: Vector2 = face[0]
		var dir: Vector2 = face[1]
		_serif_word("NOWA", Vector3(at.x, _g + TVP_SQUARE_ATTIC - 0.02, at.y),
			Vector3(dir.x, 0.0, dir.y), 1.75, TVP_SQUARE_NEON)
	_tvp_square_fronts(body, attic)
	_id = card_id
	return [body, hall]


## The street rhythms split at the actual party line, entrance notch and round corner.
func _tvp_square_fronts(body: PackedVector2Array, attic: PackedVector2Array) -> void:
	var rhythms := {0: [1], 2: [1, 1], 4: [1, 1, 0.65, -0.4],
		5: [1, 1, 1, 1, 1], 6: [0.75], 8: [0.75],
		9: [1, 1, 1, 1, 1, 1, 1, 1, 0.65]}
	for edge: int in rhythms:
		var a := body[edge]
		var b := body[(edge + 1) % body.size()]
		var width := kit_front_out(a, b, _out(body, a, b))
		var cols := kit_rhythm(0.22, width - 0.22, rhythms[edge])
		var half := minf(0.69, width / (float(cols.size()) * 3.2))
		kit_night("office_rows", TVP_SQUARE_CORNICE)
		kit_casements(cols, [_g + 11.1, _g + 15.0, _g + 18.9], 2.54, half,
			TVP_SQUARE_FRAME, TVP_SQUARE_GLASS, Bars.MULLION)
		for i in cols.size():
			var u: float = cols[i]
			if edge in [5, 6, 8, 9]:
				kit_tenement_window(u, _g + 6.25, 2.08, half, TVP_SQUARE_FRAME,
					TVP_SQUARE_STONE.lightened(0.08), Head.ARCH, TVP_SQUARE_GLASS, Bars.MULLION)
			else:
				kit_casement(u, _g + 6.45, 2.18, half, TVP_SQUARE_FRAME, TVP_SQUARE_GLASS, Bars.MULLION)
			if edge == 9 and i == 3:
				kit_gateway(u, _g + 0.35, 4.15, 1.0, TVP_SQUARE_BASE, false)
				kit_lobby(u - 0.87, u + 0.87, 4.2, Color("#897e70"))
			elif edge == 5 and i == 0:
				kit_gateway(u, _g + 0.66, 3.55, 0.98, TVP_SQUARE_BASE)
			else:
				kit_shopfront(u, _g + 0.85, _g + 4.25, half * 1.22,
					TVP_SQUARE_FRAME, TVP_SQUARE_GLASS, TVP_SQUARE_BASE)
			if edge in [5, 9] and i + 1 < cols.size():
				var pier := (u + cols[i + 1]) * 0.5
				kit_lesenes(pier - 0.36, pier + 0.36, _g + 10.3, _g + 22.35, 1,
					TVP_SQUARE_STONE.darkened(0.13), 0.72)
				if edge == 9 and i not in [2, 3]:
					kit_lesenes(pier - 0.32, pier + 0.32, _g + 0.68, _g + 5.35, 1,
						TVP_SQUARE_STONE.darkened(0.12), 0.64)
		kit_shade(0.08, width - 0.08, _g + 22.95, 0.42, TVP_SQUARE_STONE)
		kit_ledge(0.08, width - 0.08, _g + 22.98, 0.29, TVP_SQUARE_STONE.darkened(0.12), 0.22)
		kit_shade(0.08, width - 0.08, _g + 5.93, 0.34, TVP_SQUARE_STONE)
		kit_ledge(0.08, width - 0.08, _g + 0.05, 0.57, TVP_SQUARE_BASE, 0.10)
	for edge: int in [12, 13, 14]:
		var a := body[edge]
		var b := body[(edge + 1) % body.size()]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("office_rows", TVP_SQUARE_CORNICE)
		kit_panes(_spread(0.9, width - 0.9, maxi(1, roundi(width / 3.4))),
			[_g + 10.8, _g + 14.9, _g + 18.9], 1.16, 2.05, TVP_SQUARE_GLASS)
	# Offset-polygon rotation is unspecified. Match the front edges by their direction and position.
	for i in attic.size():
		var a := attic[i]
		var b := attic[(i + 1) % attic.size()]
		var out := _out(attic, a, b)
		for edge: int in [2, 4, 5, 9]:
			var p := body[edge]
			var q := body[(edge + 1) % body.size()]
			if out.dot(_out(body, p, q)) < 0.99 \
					or Geometry2D.get_closest_point_to_segment((a + b) * 0.5, p, q).distance_to((a + b) * 0.5) > 1.1:
				continue
			var width := kit_front_out(a, b, out)
			kit_night("office_rows", TVP_SQUARE_ATTIC)
			kit_casements(kit_rhythm(0.28, width - 0.28, rhythms[edge]), [_g + 24.34], 1.46,
				0.5, TVP_SQUARE_FRAME, TVP_SQUARE_GLASS, Bars.MULLION, false)
			break


func _find_nsa() -> void:
	var jasna := _landmark_near("Naczelny Sąd Administracyjny", NSA_JASNA_AT, 18.0)
	var boduena := _landmark_near("Naczelny Sąd Administracyjny", NSA_BODUENA_AT, 18.0)
	var service := _outline_at(Vector2(-770.0, 4.0))
	if jasna.size() < 3 or boduena.size() < 3 or service.size() < 3:
		return
	# Boduena separates the two buildings. At Jasna 6 the notches put both OSM
	# vertex means and the service wing's LoD2 bounds centre outside their rings.
	var zones: Array[PackedVector2Array] = [jasna, boduena, service]
	for p: Vector2 in [NSA_JASNA_AT, Vector2(-771.5, 7.82), Vector2(-772.91, 6.07)]:
		zones.append(PackedVector2Array([p + Vector2(-0.6, -0.6), p + Vector2(0.6, -0.6),
			p + Vector2(0.6, 0.6), p + Vector2(-0.6, 0.6)]))
	_add_site("nsa", zones)
	sites[-1]["jasna"] = jasna
	sites[-1]["boduena"] = boduena
	sites[-1]["service"] = service
	sites[-1]["replaces_photo_front"] = "b361"


func _build_nsa(site: Dictionary) -> void:
	_mode = M_STONE
	_build_nsa_jasna(site["jasna"], site["service"])
	_build_nsa_boduena(site["boduena"])


## Jasna 6's two old stone ranges, roof addition and the square cap over the corner.
func _build_nsa_jasna(outline: PackedVector2Array, service_outline: PackedVector2Array) -> void:
	_o = Vector2(-788.0, 37.7)
	_a = Vector2(0.921, -0.389)
	_b = Vector2(_a.y, -_a.x)
	_g = _ground_under(outline)
	var stone := _simplify(outline, 0.45)
	var service := _simplify(service_outline, 0.55)
	var attic := _lpoly([[1.3, 1.6], [30.9, 1.6], [31.0, 11.5], [27.0, 12.1],
		[18.3, 10.1], [13.0, 12.4], [13.4, 24.8], [1.1, 25.2]])
	_prism(stone, _g - 0.6, _g + 26.0, NSA_JASNA_STONE, NSA_DARK_ROOF)
	_prism(service, _g - 0.6, _g + 12.9, Color("#a49988"), NSA_DARK_ROOF)
	_prism(attic, _g + 26.0, _g + 33.2, NSA_JASNA_ATTIC, NSA_DARK_ROOF)
	var cap := _rect(4.2, 4.6, 4.25, 4.25)
	_prism(cap, _g + 26.0, _g + 34.4, NSA_JASNA_ATTIC, Color.TRANSPARENT)
	_pyramid(cap, _g + 34.4, _g + 36.3, Color("#929ba1"))
	_lbox(6.9, 20.1, 2.4, 3.3, _g + 33.2, _g + 35.5, Color("#969590"))
	_lbox(25.0, 6.4, 3.9, 2.45, _g + 33.2, _g + 35.1, Color("#969590"))
	for ring in [stone, service]:
		_collide(ring)
		pocket_rings.append(ring)
	_nsa_jasna_fronts(stone, attic, cap)


func _nsa_jasna_fronts(stone: PackedVector2Array, attic: PackedVector2Array, cap: PackedVector2Array) -> void:
	# The Boduena stone face has two nearly collinear edges. Keep a rhythm on each,
	# with the broader corner bays on the western segment.
	var rhythms := {0: [1.45, -0.45, 1, 1], 1: [0.85, 1, 1, 1, 1, 1, -0.55, 1.45],
		stone.size() - 1: [1, 1, 1, -0.45, 0.8, 0.8]}
	for edge: int in rhythms:
		var a := stone[edge]
		var b := stone[(edge + 1) % stone.size()]
		var width := kit_front_out(a, b, _out(stone, a, b))
		var cols := kit_rhythm(0.35, width - 0.35, rhythms[edge])
		kit_night("public_dark", 26.0)
		_kquad(0.06, width - 0.06, _g + 0.08, _g + 7.25, 0.023, NSA_JASNA_BASE)
		kit_casements(cols, [_g + 8.08, _g + 11.85, _g + 15.62, _g + 19.39],
			2.58, 0.72, NSA_FRAME, NSA_GLASS, Bars.CROSS)
		kit_casements(cols, [_g + 23.15], 1.62, 0.63, NSA_FRAME, NSA_GLASS, Bars.MULLION, false)
		kit_casements(cols, [_g + 4.0], 2.08, 0.66, NSA_FRAME, NSA_GLASS, Bars.MULLION)
		for i in cols.size():
			var u: float = cols[i]
			if edge == 1 and i == 4:
				kit_face(0.04)
				kit_gateway(u, _g + 0.20, 3.34, 0.95, NSA_JASNA_BASE, false)
				kit_lobby(u - 0.81, u + 0.81, 3.43, NSA_ENTRY_LIGHT)
				kit_face(0.0)
			else:
				kit_casement(u, _g + 0.85, 2.34, 0.63, NSA_FRAME, NSA_GLASS, Bars.MULLION)
			if i + 1 < cols.size():
				var pier := (u + cols[i + 1]) * 0.5
				kit_lesenes(pier - 0.29, pier + 0.29, _g + 7.65, _g + 22.9,
					1, NSA_JASNA_STONE.darkened(0.12), 0.58)
		kit_ledge(0.12, width - 0.12, _g + 7.28, 0.46, NSA_JASNA_BASE.lightened(0.13), 0.17)
		kit_shade(0.08, width - 0.08, _g + 25.76, 0.33, NSA_JASNA_STONE)
		if edge in [0, 1]:
			# Local wash on the stone flanking the square cap at the junction.
			var lo := 0.34 if edge == 0 else width - 1.64
			kit_flood(FLOOD_CREAM)
			kit_lesenes(lo, lo + 1.3, _g + 7.84, _g + 22.75, 1, NSA_JASNA_STONE, 1.3)
			_flood = false
	for edge: int in [2, 5, 13, 20]:
		var a := stone[edge]
		var b := stone[(edge + 1) % stone.size()]
		var width := kit_front_out(a, b, _out(stone, a, b))
		kit_night("public_dark", 26.0)
		kit_panes(_spread(0.7, width - 0.7, maxi(1, roundi(width / 3.2))),
			[_g + 9.2, _g + 13.1, _g + 17.0, _g + 20.9], 0.95, 1.91, NSA_GLASS)
	for edge: int in [0, 7]:
		var a := attic[edge]
		var b := attic[(edge + 1) % attic.size()]
		var width := kit_front_out(a, b, _out(attic, a, b))
		kit_night("public_dark", 33.2)
		var lo := 7.9 if edge == 0 else 0.3
		var hi := width - 0.3 if edge == 0 else width - 8.8
		var cols := kit_rhythm(lo, hi, [1, 0.82, 1, 1, 0.82, 1, 1, 1])
		kit_casements(cols, [_g + 27.05, _g + 30.0], 2.52, 0.55, NSA_FRAME, NSA_GLASS, Bars.NONE, false)
	for edge: int in [0, 3]:
		var a := cap[edge]
		var b := cap[(edge + 1) % cap.size()]
		var width := kit_front_out(a, b, _out(cap, a, b))
		kit_night("public_dark", 34.4)
		kit_curtain(0.25, width - 0.25, _g + 30.9, _g + 34.13, 1.07, 3.2,
			NSA_GLASS, NSA_JASNA_ATTIC, NSA_FRAME)
		kit_edge_line(Vector2(0.24, _g + 30.55), Vector2(width - 0.24, _g + 30.55),
			NSA_WARM_LIGHT, 0.20)


## Boduena 3/5: a low glass-coloured link between two stone wings and their dark
## setback floors. The mapped outline preserves the entry recess and street gap at Jasna.
func _build_nsa_boduena(outline: PackedVector2Array) -> void:
	_o = Vector2(-777.9, 63.5)
	_a = Vector2(0.948, -0.319)
	_b = Vector2(_a.y, -_a.x)
	_g = _ground_under(outline)
	var base := _grown(kit_ccw(_simplify(outline, 0.55)), -1.15)
	_prism(base, _g - 0.6, _g + 5.2, Color("#887e71"), NSA_DARK_ROOF)
	var west := _lpoly([[0.0, 0.0], [8.5, 0.2], [8.5, -1.4], [34.3, -1.3],
		[34.2, 14.7], [34.1, 17.1], [-1.4, 17.1]])
	var east := _lpoly([[74.6, -1.4], [95.6, -1.3], [95.6, 0.1], [110.1, 0.2],
		[110.1, 17.2], [74.5, 17.2]])
	_prism(west, _g + 5.2, _g + 29.8, NSA_BODUENA_STONE, NSA_DARK_ROOF)
	_prism(east, _g + 5.2, _g + 30.4, NSA_BODUENA_STONE, NSA_DARK_ROOF)
	_soffit(west, _g + 5.2, NSA_BODUENA_STONE)
	_soffit(east, _g + 5.2, NSA_BODUENA_STONE)
	var crowns := [_rect(17.6, 7.8, 14.0, 6.3), _rect(92.6, 7.8, 15.8, 6.3)]
	_lbox(17.6, 7.8, 14.0, 6.3, _g + 29.8, _g + 37.0, NSA_BODUENA_CROWN,
		M_STONE, NSA_DARK_ROOF)
	_lbox(92.6, 7.8, 15.8, 6.3, _g + 30.4, _g + 37.6, NSA_BODUENA_CROWN,
		M_STONE, NSA_DARK_ROOF)
	var link := _lpoly([[34.3, -1.3], [74.6, -1.4], [74.6, 13.0], [68.5, 13.0],
		[68.5, 14.5], [61.0, 14.5], [61.0, 8.6], [47.7, 8.6],
		[47.7, 14.5], [40.1, 14.5], [40.1, 12.8], [34.2, 12.8]])
	_prism(link, _g + 5.2, _g + 21.3, NSA_BODUENA_CROWN, NSA_DARK_ROOF)
	# The low atrium runs along the rear seam between the new court and WSA.
	var atrium := _lrect(Rect2(8.5, -3.05, 87.1, 3.45))
	_prism(atrium, _g - 0.6, _g + 13.0, Color("#666e70"), Color("#515b62"))
	_lbox(20.2, 7.1, 6.2, 3.6, _g + 37.0, _g + 38.3, Color("#8b8b84"))
	_lbox(95.0, 7.2, 6.6, 3.7, _g + 37.6, _g + 39.2, Color("#8b8b84"))
	_collide(base)
	_collide(atrium)
	pocket_rings.append(base)
	_nsa_boduena_fronts(base, west, east, link, crowns, atrium)


## The paired narrow lights sit on the six stone floors above the recessed base.
func _nsa_boduena_fronts(base: PackedVector2Array, west: PackedVector2Array, east: PackedVector2Array,
		link: PackedVector2Array, crowns: Array, atrium: PackedVector2Array) -> void:
	for face: Array in [
		[west, 5, [1.35, 0.65, 1.35, 0.65, 1.35, 0.65, 1.35, 0.65, 1.35, -0.4], 29.8],
		[east, 4, [1.35, 0.65, 1.35, 0.65, 1.35, 0.65, 1.35, 0.65, 1.35, 0.65], 30.4],
		[west, 6, [1.3, 0.7, 1.3, 0.7, 1.3, 0.7], 29.8],
		[east, 3, [1.3, 0.7, 1.3, 0.7, 1.3, 0.7, 1.3], 30.4],
	]:
		var ring: PackedVector2Array = face[0]
		var edge: int = face[1]
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark", face[3])
		var cols := kit_rhythm(0.7, width - 0.7, face[2])
		for i in cols.size():
			var u: float = cols[i]
			var half := 0.91 if i % 2 == 0 else 0.50
			kit_curtain(u - half, u + half, _g + 5.95, _g + float(face[3]) - 0.46, 0.92, 3.92,
				NSA_GLASS, NSA_BODUENA_CROWN, NSA_FRAME)
			if i + 1 < cols.size():
				var pier := (u + cols[i + 1]) * 0.5
				kit_lesenes(pier - 0.15, pier + 0.15, _g + 5.22, _g + float(face[3]) - 0.52,
					1, NSA_BODUENA_STONE.darkened(0.12), 0.3)
		kit_shade(0.09, width - 0.09, _g + float(face[3]) - 0.06, 0.31, NSA_BODUENA_STONE)
		if ring == west and edge == 6:
			kit_edge_line(Vector2(0.8, _g + 5.29), Vector2(width - 0.8, _g + 5.29),
				NSA_WARM_LIGHT, 0.15)
	var link_bays := {4: [1, 1, -0.5], 6: [1.4, 1.4, 1.4], 8: [-0.5, 1, 1]}
	for edge: int in link_bays:
		var a := link[edge]
		var b := link[edge + 1]
		var width := kit_front_out(a, b, _out(link, a, b))
		kit_night("public_dark", 21.3)
		for u: float in kit_rhythm(0.44, width - 0.44, link_bays[edge]):
			var half := minf(1.30, width * 0.17)
			kit_curtain(u - half, u + half, _g + 5.62, _g + 20.94, 1.40, 3.07,
				NSA_GLASS.lightened(0.05), NSA_BODUENA_CROWN, NSA_FRAME)
	for i in crowns.size():
		var ring: PackedVector2Array = crowns[i]
		for edge in ring.size():
			var a := ring[edge]
			var b := ring[(edge + 1) % ring.size()]
			var width := kit_front_out(a, b, _out(ring, a, b))
			var top := 37.0 if i == 0 else 37.6
			kit_night("public_dark", top)
			if edge == 0:
				kit_panes(_spread(0.9, width - 0.9, roundi(width / 2.15)),
					[_g + top - 5.75, _g + top - 2.61], 1.30, 2.20, NSA_GLASS)
			else:
				kit_curtain(0.34, width - 0.34, _g + top - 6.88, _g + top - 0.33, 1.65, 3.4,
					NSA_GLASS, NSA_BODUENA_CROWN, NSA_FRAME)
	# The south ranges face WSA across the atrium, with simpler glazing above its roof.
	for face: Array in [[west, 0], [west, 2], [east, 0], [east, 2], [link, 0]]:
		var ring: PackedVector2Array = face[0]
		var edge: int = face[1]
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark")
		var rows := [_g + 14.8, _g + 18.65]
		if ring != link:
			rows.append_array([_g + 22.5, _g + 26.35])
		kit_panes(_spread(0.9, width - 0.9, maxi(1, roundi(width / 4.8))),
			rows, 1.2, 1.85, NSA_GLASS)
	var atrium_width := kit_front_out(atrium[0], atrium[1], _out(atrium, atrium[0], atrium[1]))
	kit_night("public_dark", 13.0)
	kit_panes(_spread(1.8, atrium_width - 1.8, 17), [_g + 9.6], 1.65, 2.2, NSA_GLASS)
	# Phase 1's continuous ground ring already steps back between the tall wings.
	for edge: int in [5, 6, 8, 10, 11]:
		var a := base[edge]
		var b := base[(edge + 1) % base.size()]
		var width := kit_front_out(a, b, _out(base, a, b))
		kit_night("public_dark", 5.2)
		var rhythm := [1, 0.85, 1, 0.85, 1] if width < 19.0 else [1, 0.7, 1, 0.7, 1, 0.7, 1, 0.7, 1]
		var cols := kit_rhythm(0.55, width - 0.55, rhythm)
		for i in cols.size():
			var u: float = cols[i]
			var half := 0.93 if i % 2 == 0 else 0.68
			kit_gateway(u, _g + 0.25, 4.07, half, NSA_FRAME, false)
			kit_lobby(u - half + 0.10, u + half - 0.10, 4.16, NSA_ENTRY_LIGHT)
			if edge == 8 and i + 1 < cols.size():
				var pier := (u + cols[i + 1]) * 0.5
				kit_lesenes(pier - 0.29, pier + 0.29, _g + 0.32, _g + 4.64, 1,
					NSA_BODUENA_STONE, 0.58)
		if edge == 8:
			kit_shade(width * 0.35, width * 0.65, _g + 5.04, 0.29, NSA_JASNA_BASE)
# --- Koszykowa and Oczki (docs/landmarks/specs/) ------------------------------------------------

## Pale plaster and the weathered plinth on the Krzywickiego photographs.
const SZKOLA_WALL := Color("#c9c2ab")
const SZKOLA_BASE := Color("#827b6a")
const SZKOLA_FRAME := Color("#eeeae1")
const SZKOLA_GLASS := Color("#687781")
## The warm plaster and dark base seen on the Oczki campus approach.
const KANCELARIA_WALL := Color("#cbc0ac")
const KANCELARIA_BASE := Color("#81786a")
const KANCELARIA_FRAME := Color("#eeeae1")
const KANCELARIA_GLASS := Color("#697477")
## Weathered plaster, white sash and amber-brown boarding at Koszykowa 82A.
const KLINIKA_WALL := Color("#c4bfb0")
const KLINIKA_STONE := Color("#858173")
const KLINIKA_FRAME := Color("#efebe0")
const KLINIKA_GLASS := Color("#636b71")
const KLINIKA_BOARD := Color("#856341")


## The named outlines travel in both city data paths and enclose their respective LoD2 run
## centres. Keep the adjoining Krzywickiego range, Oczki street block and Oczki 3 separate.
func _find_koszykowa_oczki_buildings() -> void:
	for entry: Array in [
		["szkola_biznesu", "Gmach Szkoły Biznesu"],
		["kancelaria_wum", "Kancelaria WUM"],
		["klinika_dermatologiczna", "Klinika Dermatologiczna WUM"],
	]:
		var outline := _landmark(entry[1])
		if outline.size() < 3:
			continue
		var zones := [outline]
		if entry[0] == "klinika_dermatologiczna":
			# The west bend and rear projections pull the OSM vertex mean into the yard.
			zones.append(_square(_centre(outline), 0.8))
		_add_site(entry[0], zones)


## The school rises by a storey at the southern lecture hall. The east return starts lower
## than either gable and retains its shallow roof above the courtyard.
func _build_szkola_biznesu(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(Vector2(-1602.8, 1200.0), Vector2(-1606.8, 1249.1))
	var wall := SZKOLA_WALL
	var roof := Color("#65696d")
	var foot := _g - 0.85
	var north_eave := _g + 13.6
	var south_eave := _g + 17.5
	var body_depth := 15.9
	var north := _lrect(Rect2(0.0, -body_depth, 31.0, body_depth))
	var south := _lrect(Rect2(31.0, -body_depth, 18.26, body_depth))
	_prism(north, foot, north_eave, wall, Color.TRANSPARENT)
	_gable(0.0, 31.0, -body_depth * 0.5, body_depth * 0.5, north_eave, 2.9, wall, roof)
	_prism(south, foot, south_eave, wall, Color.TRANSPARENT)
	_gable(31.0, 49.26, -body_depth * 0.5, body_depth * 0.5, south_eave, 3.6, wall, roof)
	_prism(_lrect(Rect2(0.0, -17.4, 5.9, 1.5)), foot, north_eave - 0.15, wall, roof)
	_prism(_lrect(Rect2(14.75, -16.85, 4.95, 0.95)), foot, north_eave - 0.2, wall, roof)
	_prism(_lrect(Rect2(42.5, -20.6, 6.76, 4.7)), foot, _g + 13.3, wall, roof)
	var court := _lrect(Rect2(42.05, -28.53, 7.6, 7.93))
	_prism(court, foot, _g + 13.3, wall, Color.TRANSPARENT)
	_frustum(court, _g + 13.3, _lrect(Rect2(42.05, -28.53, 7.6, 0.25)),
			_g + 14.6, roof, roof)
	_collide(outline)
	_szkola_biznesu_facades()


func _szkola_biznesu_facades() -> void:
	var krzywickiego := [[_w(0, 0), _w(31, 0), [1.15, 1, 1, 1, 1, 1, 1, 1.15], 13.6],
		[_w(31, 0), _w(49.26, 0), [1.2, 1, 1, 1, 1.2], 17.5],
		[_w(0, -17.4), _w(0, 0), [1, 1.15, 1], 13.42]]
	var court := [[_w(14.75, -15.9), _w(5.9, -15.9), 3, 3],
		[_w(31, -15.9), _w(19.7, -15.9), 3, 3],
		[_w(42.5, -15.9), _w(31, -15.9), 3, 4],
		[_w(5.9, -17.4), _w(0, -17.4), 2, 3],
		[_w(19.7, -16.85), _w(14.75, -16.85), 1, 3],
		[_w(49.65, -28.53), _w(42.05, -28.53), 2, 3],
		[_w(42.05, -28.53), _w(42.05, -20.6), 2, 3]]
	for front: Array in krzywickiego:
		var width := kit_front(front[0], front[1])
		var eave: float = front[3]
		kit_night("office_rows", eave)
		var bays := kit_rhythm(0.52, width - 0.52, front[2])
		kit_ledge(0.12, width - 0.12, _g - 0.12, 0.66, SZKOLA_BASE, 0.14)
		kit_ledge(0.08, width - 0.08, _g + 4.38, 0.18, SZKOLA_BASE.lightened(0.24), 0.17)
		kit_ledge(0.08, width - 0.08, _g + eave - 0.21, 0.18, SZKOLA_WALL.lightened(0.13), 0.26)
		kit_shade(0.10, width - 0.10, _g + eave - 0.21, 0.28, SZKOLA_WALL)
		for y: float in [0.82, 1.07, 4.08]:
			kit_shade(0.1, width - 0.1, _g + y, 0.075, SZKOLA_BASE.lightened(0.33))
		for y: float in [2.14, 3.04]:
			var left := 0.10
			for u: float in bays:
				kit_shade(left, u - 0.85, _g + y, 0.065, SZKOLA_BASE.lightened(0.39))
				left = u + 0.85
			kit_shade(left, width - 0.10, _g + y, 0.065, SZKOLA_BASE.lightened(0.39))
		kit_casements(bays, [_g + 1.38], 2.26, 0.6, SZKOLA_FRAME, SZKOLA_GLASS, Bars.CROSS, true)
		for u: float in bays:
			kit_tenement_window(u, _g + 5.42, 2.54, 0.69, SZKOLA_FRAME, SZKOLA_BASE.lightened(0.34),
					Head.LINTEL, SZKOLA_GLASS, Bars.CROSS)
		kit_casements(bays, [_g + 9.64], 2.28, 0.66, SZKOLA_FRAME, SZKOLA_GLASS, Bars.CROSS, true)
		if eave > 14.0:
			kit_casements(bays, [_g + 13.71], 2.08, 0.62, SZKOLA_FRAME, SZKOLA_GLASS, Bars.MULLION, true)
	for i in court.size():
		var face: Array = court[i]
		var width := kit_front(face[0], face[1])
		kit_night("office_rows", 13.6)
		var bays := _spread(0.38, width - 0.38, face[2])
		kit_panes(bays, [_g + 5.45, _g + 9.69], 1.17, 2.08, SZKOLA_GLASS)
		if face[3] == 4:
			kit_panes(bays, [_g + 13.75], 1.12, 1.98, SZKOLA_GLASS)
		if i != 0:
			kit_panes(bays, [_g + 1.51], 1.08, 2.08, SZKOLA_GLASS)
			continue
		kit_panes([bays[0], bays[2]], [_g + 1.51], 1.08, 2.08, SZKOLA_GLASS)
		var door: float = bays[1]
		kit_gateway(door, _g + 0.27, 3.03, 0.89, SZKOLA_BASE.lightened(0.28), false)
		kit_lobby(door - 0.80, door + 0.80, 2.96, Color("#ad9670"))
		kit_face(0.13)
		kit_lesenes(door - 0.78, door + 0.78, _g + 0.29, _g + 2.96, 3, SZKOLA_FRAME, 0.075)
		kit_face(0.0)
		kit_ledge(door - 1.16, door + 1.16, _g - 0.07, 0.22, SZKOLA_BASE, 0.75)
		kit_ledge(door - 1.04, door + 1.04, _g + 0.15, 0.15, SZKOLA_BASE.lightened(0.15), 0.44)
		kit_lesenes(door + 1.44, door + 1.44, _g + 1.76, _g + 2.14, 1, SZKOLA_BASE, 0.4)


## A shallow gabled range with a west lean-to and a recessed yard between the two low roofs.
func _build_kancelaria_wum(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(Vector2(-1531.5, 996.1), Vector2(-1516.0, 1037.4))
	var wall := KANCELARIA_WALL
	var roof := Color("#666b70")
	var foot := _g - 0.85
	var eave := _g + 8.0
	_prism(_lrect(Rect2(0.0, 0.0, 44.05, 19.8)), foot, eave, wall, Color.TRANSPARENT)
	_gable(0.0, 44.05, 9.9, 9.9, eave, 1.6, wall, roof)
	var lean_to := _lrect(Rect2(1.85, 19.8, 26.65, 5.2))
	_prism(lean_to, foot, _g + 3.6, wall, Color.TRANSPARENT)
	_frustum(lean_to, _g + 3.6, _lrect(Rect2(1.85, 19.8, 26.65, 0.2)),
			_g + 3.9, roof, roof)
	_prism(_lrect(Rect2(37.4, 19.8, 6.65, 8.2)), foot, _g + 4.25, wall, roof)
	_lbox(17.5, 5.1, 2.0, 1.3, _g + 8.6, _g + 9.8, roof)
	_lbox(36.25, 2.85, 2.0, 1.2, _g + 8.2, _g + 9.7, roof)
	_lbox(37.25, 14.05, 1.1, 0.73, _g + 8.7, _g + 11.05, wall)
	_collide(outline)
	_kancelaria_wum_facades()


func _kancelaria_wum_facades() -> void:
	var faces := [[_w(44.05, 0), _w(0, 0), [1, 1, 1, 1.35, 1, 1, 1]],
		[_w(44.05, 19.8), _w(44.05, 0), [1, -0.65, 1.4, 1]]]
	var court := [[_w(0, 0), _w(0, 19.8), 4],
		[_w(2.3, 19.8), _w(37.4, 19.8), 7],
		[_w(1.85, 25), _w(28.5, 25), 7],
		[_w(44.05, 28), _w(44.05, 19.8), 2],
		[_w(37.4, 28), _w(44.05, 28), 2]]
	var recess := [_w(28.5, 19.8), _w(37.4, 19.8)]
	for face: Array in faces:
		var width := kit_front(face[0], face[1])
		kit_night("public_dark", 8.0)
		var bays := kit_rhythm(0.65, width - 0.65, face[2])
		kit_casements(bays, [_g + 1.14], 2.13, 0.72, KANCELARIA_FRAME, KANCELARIA_GLASS, Bars.CROSS)
		kit_casements(bays, [_g + 4.78], 1.82, 0.64, KANCELARIA_FRAME, KANCELARIA_GLASS, Bars.CROSS)
		kit_ledge(0.08, width - 0.08, _g - 0.13, 0.68, KANCELARIA_BASE, 0.16)
		kit_shade(0.12, width - 0.12, _g + 7.9, 0.26, KANCELARIA_WALL)
	for i in court.size():
		var face: Array = court[i]
		var width := kit_front(face[0], face[1])
		kit_night("public_dark", 8.0)
		var bays := _spread(0.43, width - 0.43, face[2])
		if i != 1:
			kit_panes(bays, [_g + 1.14], 1.05, 1.72, KANCELARIA_GLASS, 0.05, i == 0)
		if i < 2:
			kit_panes(bays, [_g + 4.85], 1.20, 1.66, KANCELARIA_GLASS)
	var width := kit_front(recess[0], recess[1])
	kit_night("public_dark", 8.0)
	var door := width * 0.50
	kit_gateway(door, _g + 0.12, 2.63, 0.94, KANCELARIA_BASE.lightened(0.19), false)
	kit_lobby(door - 0.82, door + 0.82, 2.58, Color("#a39479"))
	kit_face(0.13)
	kit_lesenes(door - 0.8, door + 0.8, _g + 0.13, _g + 2.57, 3, KANCELARIA_FRAME, 0.07)
	kit_face(0.0)
	kit_ledge(door - 1.19, door + 1.19, _g - 0.04, 0.16, KANCELARIA_BASE, 0.37)
	kit_lesenes(door + 1.61, door + 1.61, _g + 1.62, _g + 2.02, 1, KANCELARIA_BASE, 0.43)


## The long clinic range carries the shallow hip and central cross gable. The detached-looking
## volumes in the court are linked by their own lower sections of the named footprint.
func _build_klinika_dermatologiczna(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var origin := Vector2(-1739.2, 1166.8)
	var end := Vector2(-1621.0, 1176.8)
	kit_front(origin, end)
	var wall := KLINIKA_WALL
	var roof := Color("#535b61")
	var foot := _g - 0.85
	var eave := _g + 10.0
	var street := _lpoly([[0.0, -15.05], [118.6, -15.05], [118.6, 0.0],
		[99.5, 0.0], [99.5, -0.85], [67.15, -0.85], [67.15, 0.0],
		[51.4, 0.0], [51.4, -0.85], [19.3, -0.85], [19.3, 0.0], [0.0, 0.0]])
	_prism(street, foot, eave, wall, Color.TRANSPARENT)
	var bar_roof := _lrect(Rect2(0.0, -15.05, 118.6, 15.05))
	var ridge := _lrect(Rect2(6.75, -8.2, 105.0, 0.35))
	_frustum(bar_roof, eave, ridge, _g + 12.9, roof, roof)
	# The east half of the court pitch springs from a higher wall than the street pitch.
	var east_eave := _g + 12.15
	var east_pitch := _lrect(Rect2(67.0, -15.05, 38.05, 7.1))
	_prism(east_pitch, eave, east_eave, wall, Color.TRANSPARENT)
	_frustum(east_pitch, east_eave, _lrect(Rect2(67.0, -8.45, 38.05, 0.25)),
			_g + 12.9, roof, roof)
	_lbox(97.6, -11.55, 0.9, 1.6, _g + 12.15, _g + 13.95, wall, M_STONE, roof)
	var gable_front := _w(59.28, 0.0)
	kit_front(gable_front, _w(59.28, -8.2))
	_gable(0.0, 8.2, 0.0, 7.87, eave, 2.9, wall, roof, false)
	kit_front(origin, end)

	# Follow the bent west party wall instead of filling the wedge between the ranges.
	var west := _lpoly([[-1.34, -17.05], [-5.97, -26.69], [6.61, -32.5],
		[11.98, -20.88], [8.58, -14.88], [0.0, -14.88]])
	_prism(west, foot, eave, wall, Color.TRANSPARENT)
	var west_ridge := _lpoly([[4.3, -18.7], [3.05, -23.42], [3.36, -23.56],
		[5.64, -18.65], [6.56, -13.2], [6.32, -13.1]])
	_frustum(west, eave, west_ridge, _g + 12.65, roof, roof)
	var annex := _lpoly([[6.61, -32.5], [24.64, -40.92], [25.73, -38.71],
		[27.75, -39.68], [31.43, -31.76], [14.73, -24.04], [12.34, -29.75],
		[8.67, -28.03]])
	_prism(annex, foot, _g + 6.0, wall, roof.darkened(0.13))

	var pavilion := _lpoly([[51.4, -15.05], [51.48, -26.13], [54.48, -27.39],
		[57.94, -28.08], [60.75, -28.02], [63.52, -27.35], [66.94, -26.04],
		[66.87, -15.05]])
	_prism(pavilion, foot, _g + 7.0, wall, Color.TRANSPARENT)
	var pavilion_ridge := _lpoly([[58.95, -18.55], [58.95, -22.32], [59.01, -22.55],
		[59.12, -22.68], [59.29, -22.68], [59.4, -22.55], [59.46, -22.32],
		[59.46, -18.55]])
	_frustum(pavilion, _g + 7.0, pavilion_ridge, _g + 9.7, roof, roof)
	_prism(_lrect(Rect2(99.6, -21.5, 3.65, 6.45)), foot, _g + 5.8, wall, roof)
	var service := _lrect(Rect2(97.25, -28.05, 8.08, 6.68))
	_prism(service, foot, _g + 5.7, wall, Color.TRANSPARENT)
	_hip(101.29, -24.71, 4.04, 3.34, _g + 5.7, 1.4, roof)
	_collide(outline)
	_klinika_dermatologiczna_facades(west, annex, pavilion, service)


func _klinika_dermatologiczna_facades(west: PackedVector2Array, annex: PackedVector2Array,
		pavilion: PackedVector2Array, service: PackedVector2Array) -> void:
	var recessed := [1.12, 1, 1, 1, 1, 1, 1, 1, 1.12]
	var front := [[_w(0, 0), _w(19.3, 0), [1.2, 1, 1, 1, 1.1]],
		[_w(19.3, -0.85), _w(51.4, -0.85), recessed],
		[_w(51.4, 0), _w(67.15, 0), [1, 1, 1.35, 1, 1]],
		[_w(67.15, -0.85), _w(99.5, -0.85), recessed],
		[_w(99.5, 0), _w(118.6, 0), [1.1, 1, 1, 1, 1.2]]]
	var rear := [[_w(51.4, -15.05), _w(11.98, -15.05), 9, [_g + 1.62, _g + 5.86]],
		[_w(97.25, -15.05), _w(66.94, -15.05), 7, [_g + 1.62, _g + 5.86]],
		[_w(118.6, -15.05), _w(105.33, -15.05), 3, [_g + 1.62, _g + 5.86]]]
	for i in front.size():
		var face: Array = front[i]
		_klinika_dermatologiczna_koszykowa(face[0], face[1], face[2], i == 2)

	var width := kit_front_out(west[1], west[2], _out(west, west[1], west[2]))
	kit_night("public_dark", 10.0)
	var bays := kit_rhythm(0.43, width - 0.43, [1, 1.25, 1.4, 1.25, 1])
	var door: float = bays[2]
	kit_gateway(door, _g + 0.11, 2.49, 0.69, KLINIKA_STONE.lightened(0.12))
	kit_casements(bays, [_g + 5.61], 2.61, 0.53, KLINIKA_FRAME, KLINIKA_GLASS, Bars.TEE, true)
	kit_panes([bays[0], bays[1], bays[3], bays[4]], [_g + 1.45], 0.93, 2.26, KLINIKA_GLASS, 0.06, false)
	kit_balcony_run(door - 0.87, door + 0.87, _g + 5.16, Rail.SCREEN, Color("#474a44"), KLINIKA_STONE, 0.36)
	kit_shade(0.14, width - 0.14, _g + 9.88, 0.31, KLINIKA_WALL)
	for face: Array in rear:
		width = kit_front(face[0], face[1])
		kit_night("public_dark", 10.0)
		kit_panes(_spread(0.45, width - 0.45, face[2]), face[3], 1.02, 1.71, KLINIKA_GLASS, 0.05, false)
	for i in range(1, 6):
		width = kit_front_out(pavilion[i], pavilion[i + 1], _out(pavilion, pavilion[i], pavilion[i + 1]))
		kit_night("public_dark", 7.0)
		kit_panes([width * 0.5], [_g + 1.28, _g + 4.63], 0.87, 1.54, KLINIKA_GLASS, 0.05, false)
	for ring: PackedVector2Array in [annex, service]:
		width = kit_front_out(ring[0], ring[1], _out(ring, ring[0], ring[1]))
		kit_night("public_dark", 5.7)
		kit_panes(_spread(0.38, width - 0.38, 3), [_g + 1.45], 0.94, 1.57, KLINIKA_GLASS, 0.05, false)


## The two boarded sashes and closed arch belong to the five bays under the gable.
func _klinika_dermatologiczna_koszykowa(a: Vector2, b: Vector2, rhythm: Array, centre: bool) -> void:
	var width := kit_front(a, b)
	kit_night("public_dark", 10.0)
	var bays := kit_rhythm(0.36, width - 0.36, rhythm)
	var trim := KLINIKA_STONE.lightened(0.23)
	kit_ledge(0.08, width - 0.08, _g - 0.16, 0.70, KLINIKA_STONE, 0.15)
	kit_ledge(0.06, width - 0.06, _g + 4.87, 0.17, trim, 0.17)
	kit_ledge(0.06, width - 0.06, _g + 9.77, 0.22, KLINIKA_WALL.lightened(0.17), 0.26)
	kit_shade(0.10, width - 0.10, _g + 9.77, 0.26, KLINIKA_WALL)
	for i in bays.size():
		var u: float = bays[i]
		if centre and i < 2:
			kit_lesenes(u, u, _g + 5.72, _g + 8.53, 1, trim, 1.65)
			kit_face(0.045)
			kit_lesenes(u, u, _g + 5.90, _g + 8.39, 1, KLINIKA_BOARD, 1.34)
			kit_face(0.0)
		else:
			var half := 0.92 if centre and i == 2 else 0.67
			kit_casement(u, _g + 5.88, 2.64, half, KLINIKA_FRAME, KLINIKA_GLASS, Bars.TEE, true, trim)
		if centre and i == 2:
			kit_door(u, _g + 0.10, 3.64, 0.92, trim, KLINIKA_BOARD, true)
			kit_lesenes(u - 2.15, u - 2.15, _g + 2.12, _g + 2.50, 1, Color("#3d5362"), 0.46)
			kit_face(0.05)
			kit_letters("82A", u - 2.15, _g + 2.23, 0.15, KLINIKA_FRAME)
			kit_face(0.0)
			continue
		# Closed ground floor. The pane carries the kit's unlit rank behind the iron bars.
		kit_lesenes(u, u, _g + 0.93, _g + 4.22, 1, trim, 1.86)
		kit_face(0.04)
		kit_lesenes(u, u, _g + 1.12, _g + 3.97, 1, KLINIKA_FRAME.darkened(0.18), 1.42)
		kit_panes([u], [_g + 1.22], 1.25, 2.64, KLINIKA_GLASS.darkened(0.23), 0.072, false)
		kit_face(0.115)
		kit_lesenes(u - 0.53, u + 0.53, _g + 1.24, _g + 3.83, 3, Color("#665c4b"), 0.091)
		kit_face(0.04)
		kit_lesenes(u, u, _g + 4.05, _g + 4.27, 1, KLINIKA_STONE, 1.91)
		kit_face(0.0)
	if centre:
		for u: float in [0.51, bays[1] + 1.62, bays[3] - 1.62, width - 0.51]:
			kit_lesenes(u, u, _g + 0.65, _g + 9.46, 1, KLINIKA_WALL.lightened(0.14), 0.38)


# --- Nowowiejska, Filtrowa and Rektorska (row 72) -------------------------------------------

const PW_ELEKTRONIKI_ORIGIN := Vector2(-903.9, 1642.6)
const PW_ELEKTRONIKI_AXIS := Vector2(0.99841, 0.05635)
const PW_ELEKTRONIKI_WALL := Color("#d2cebf")
const PW_ELEKTRONIKI_ACCENT := Color("#aa7157")
const PW_ELEKTRONIKI_FRAME := Color("#f4f4ee")
const PW_ELEKTRONIKI_GLASS := Color("#647986")
const PW_ELEKTRONIKI_SILLS := [1.9, 5.6, 9.35, 13.1, 16.85, 20.6]
const PW_ELEKTRONIKI_ROOF := Color("#6b7078")
const PW_ELEKTRONIKI_LABS := [Rect2(0.75, 44.8, 15.85, 15.15), Rect2(45.2, 39.6, 15.9, 20.15)]
const PW_ELEKTRONIKI_ENTRIES := [25.6, 115.05]
const PW_ELEKTRONIKI_LINKS := [
	Rect2(15.4, 8.55, 30.65, 6.15), Rect2(60.3, 8.55, 30.25, 6.15),
	Rect2(104.85, 8.55, 30.65, 6.2),
]
const PW_ELEKTRONIKI_HALLS := [
	Rect2(22.15, 14.5, 17.1, 21.6), Rect2(69.8, 14.5, 11.3, 15.8),
	Rect2(111.55, 14.5, 17.15, 21.55),
]
const PW_ELEKTRONIKI_STORE := Rect2(104.85, 14.6, 6.95, 6.4)
const ITB_WALL := Color("#ccc3b1")
const ITB_ACCENT := Color("#9c876f")
const ITB_FRAME := Color("#f1f3ef")
const ITB_GLASS := Color("#53656c")
const STOLOWKA_PW_WALL := Color("#a9a094")
const STOLOWKA_PW_ACCENT := Color("#6c665c")
const STOLOWKA_PW_FRAME := Color("#d2dad7")
const STOLOWKA_PW_GLASS := Color("#537980")


## Both city paths carry these names in landmarks. The fixed annex plans also cover the OSM
## and LoD2 centres in the comb's gaps, without a hull over the neighbouring buildings.
func _find_nowowiejska() -> void:
	for entry: Array in [
		["pw_elektroniki", "Wydział Elektroniki i Technik Informacyjnych"],
		["itb", "Instytut Techniki Budowlanej"],
		["stolowka_pw", "Stołówka Centralna"],
	]:
		var outline := _landmark(entry[1])
		if outline.size() < 3:
			continue
		var zones: Array = [outline]
		if entry[0] == "pw_elektroniki":
			kit_front(PW_ELEKTRONIKI_ORIGIN, PW_ELEKTRONIKI_ORIGIN + PW_ELEKTRONIKI_AXIS * 150.84)
			for plan: Rect2 in PW_ELEKTRONIKI_LABS + PW_ELEKTRONIKI_LINKS + PW_ELEKTRONIKI_HALLS:
				zones.append(_lrect(plan))
			for u: float in PW_ELEKTRONIKI_ENTRIES:
				zones.append(_lrect(Rect2(u, -16.9, 10.2, 17.1)))
			zones.append(_lrect(PW_ELEKTRONIKI_STORE))
		elif entry[0] == "itb":
			# The connector's extra vertices pull the OSM shell centre just outside its south wall.
			zones.append(_box_poly(Rect2(-1030.1, 1714.9, 1.6, 1.6)))
		_add_site(entry[0], zones)


## The tall teaching bar and fingers are one comb. Lower roofs stand inside three gaps.
func _build_pw_elektroniki(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(PW_ELEKTRONIKI_ORIGIN, PW_ELEKTRONIKI_ORIGIN + PW_ELEKTRONIKI_AXIS * 150.84)
	var comb := _lpoly([[0.0, 0.0], [150.84, 0.0], [150.8, 11.5], [149.75, 11.5],
		[149.75, 40.0], [135.12, 40.0], [135.32, 8.75], [104.98, 8.75],
		[105.0, 40.0], [90.35, 40.0], [90.45, 8.75], [60.4, 8.75],
		[60.45, 39.82], [45.5, 39.82], [45.96, 8.75], [15.53, 8.75],
		[15.66, 33.15], [16.35, 33.15], [16.35, 45.05], [0.65, 45.05],
		[0.5, 33.2], [1.35, 33.2], [1.15, 11.5], [0.0, 11.5]])
	var wall := PW_ELEKTRONIKI_WALL
	var roof := PW_ELEKTRONIKI_ROOF
	var roof_y := _g + 24.8
	_prism(comb, _g - 1.0, roof_y, wall, roof)
	_collide(comb)
	for end: Vector2 in [Vector2(8.5, 45.05), Vector2(53.0, 39.82),
			Vector2(97.7, 40.0), Vector2(142.4, 40.0)]:
		_lbox(end.x, 12.3, 6.0, 2.95, roof_y, roof_y + 0.8, wall.darkened(0.15), M_STONE, roof.lightened(0.10))
		_lbox(end.x, end.y - 3.1, 6.45, 2.85, roof_y, roof_y + 1.65,
				wall.darkened(0.18), M_STONE, roof.lightened(0.07))
	for plan: Rect2 in PW_ELEKTRONIKI_LINKS:
		var link := _lrect(plan)
		_prism(link, _g - 1.0, _g + 10.2, wall.darkened(0.12), roof)
		_collide(link)
	var theatres: Array[PackedVector2Array] = []
	for i in PW_ELEKTRONIKI_HALLS.size():
		var plan: Rect2 = PW_ELEKTRONIKI_HALLS[i]
		var end_inset := 0.0 if i == 1 else 2.1
		var hall := _lpoly([[plan.position.x, plan.position.y], [plan.end.x, plan.position.y],
			[plan.end.x - end_inset, plan.end.y], [plan.position.x + end_inset, plan.end.y]])
		var top := _g + (11.1 if i == 1 else 11.7)
		_prism(hall, _g - 1.0, top, Color("#b18d72"), roof.darkened(0.08))
		_collide(hall)
		theatres.append(hall)
		_lbox(plan.get_center().x, plan.position.y + 7.5, 1.55, 3.7, top, top + 2.05,
				wall, M_STONE, Color("#beb9a6"))
	var store := _lrect(PW_ELEKTRONIKI_STORE)
	_prism(store, _g - 1.0, _g + 3.4, wall.darkened(0.20), roof)
	_collide(store)
	var vestibules: Array[PackedVector2Array] = []
	var mosaics: Array[PackedVector2Array] = []
	for u: float in PW_ELEKTRONIKI_ENTRIES:
		var base := _lrect(Rect2(u + 0.85, -15.45, 8.5, 15.65))
		var upper := _lrect(Rect2(u, -16.9, 10.2, 17.1))
		_prism(base, _g - 1.0, _g + 4.15, wall.darkened(0.18), Color.TRANSPARENT)
		_prism(upper, _g + 4.15, _g + 10.6, wall, roof.darkened(0.16))
		_soffit(upper, _g + 4.15, wall.darkened(0.2))
		_collide(base)
		vestibules.append(base)
		mosaics.append(upper)
	var labs: Array[PackedVector2Array] = []
	for plan: Rect2 in PW_ELEKTRONIKI_LABS:
		var lab := _lrect(plan)
		_prism(lab, _g - 1.0, _g + 22.4, Color("#989a90"), Color("#52575e"))
		_collide(lab)
		_pw_elektroniki_lab_roof(plan, _g + 22.4)
		labs.append(lab)
	_pw_elektroniki_teaching_fronts(comb)
	for i in vestibules.size():
		_pw_elektroniki_entry(vestibules[i], mosaics[i], i == 0)
	for hall: PackedVector2Array in [theatres[0], theatres[2]]:
		for edge: int in [1, 3]:
			var a := hall[edge]
			var b := hall[(edge + 1) % hall.size()]
			var width := kit_front_out(a, b, _out(hall, a, b))
			kit_night("office_rows")
			kit_ribbon(1.2, width - 1.2, _g + 5.0, 3.7, 2.65, PW_ELEKTRONIKI_ACCENT, PW_ELEKTRONIKI_GLASS)
	for i in labs.size():
		_pw_elektroniki_lab_fronts(labs[i], 1 if i == 0 else 3)


## Paired open roof frames, sloping up to the south over each new laboratory.
func _pw_elektroniki_lab_roof(plan: Rect2, deck: float) -> void:
	var metal := Color("#b2b9bd")
	for u0: float in [plan.position.x + 0.95, plan.end.x - 6.45]:
		for rail: Vector2 in [Vector2(plan.end.y - 6.2, 0.20), Vector2(plan.end.y - 1.0, 2.2)]:
			var a := _w(u0, rail.x)
			var b := _w(u0 + 5.5, rail.x)
			_beam(Vector3(a.x, deck + rail.y, a.y), Vector3(b.x, deck + rail.y, b.y), 0.32, metal)
		for u: float in [u0, u0 + 5.5]:
			var high := _w(u, plan.end.y - 1.0)
			var low := _w(u, plan.end.y - 6.2)
			_lbox(u, plan.end.y - 1.0, 0.12, 0.12, deck, deck + 2.08, metal)
			_beam(Vector3(low.x, deck + 0.20, low.y), Vector3(high.x, deck + 2.2, high.y), 0.32, metal)


## The office range ends at its mapped shoulder beside the university annex.
func _build_itb(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var origin := Vector2(-1125.2, 1699.3)
	kit_front(origin, Vector2(-974.3, 1704.7))
	var wall := ITB_WALL
	var roof := Color("#585b60")
	var shoulder := _g + 12.6
	var deck := _g + 16.4
	var body := _lrect(Rect2(0.0, 0.0, 150.85, 12.72))
	var upper := _lrect(Rect2(18.3, 0.95, 115.6, 11.1))
	_prism(body, _g - 1.2, shoulder, wall, Color("#7c7d7d"))
	_prism(upper, shoulder, deck, wall, roof)
	_collide(body)
	var connector := _lrect(Rect2(100.0, 12.5, 2.8, 9.0))
	_prism(connector, _g - 1.2, _g + 8.1, wall.darkened(0.10), roof)
	_collide(connector)
	for u: float in [42.0, 98.0]:
		var cap := _lrect(Rect2(u - 8.2, 1.1, 16.4, 10.85))
		_prism(cap, deck, _g + 18.85, wall.darkened(0.15), Color.TRANSPARENT)
		_hip(u, 6.525, 8.2, 5.425, _g + 18.85, 0.45, roof)
	for span: Vector2 in [Vector2(23.0, 33.5), Vector2(50.2, 89.8), Vector2(106.2, 130.0)]:
		_lbox((span.x + span.y) * 0.5, 5.45, (span.y - span.x) * 0.5, 0.95,
				deck, _g + 17.6, wall.darkened(0.22), M_STONE, Color("#878884"))
	_itb_filtrowa(body)
	_itb_gable(body)
	_itb_service_front(body, upper)


## The dining floor overhangs its east entrance. The west service roofs step down twice.
func _build_stolowka_pw(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var origin := Vector2(-1024.3, 1652.7)
	kit_front(origin, Vector2(-972.5, 1654.9))
	var wall := STOLOWKA_PW_WALL
	var roof := Color("#575c61")
	var base := _lpoly([[0.0, 0.0], [51.85, 0.0], [51.85, 3.05], [67.6, 3.05],
		[67.6, 23.15], [14.8, 23.15], [14.8, 24.65], [6.05, 24.65],
		[6.05, 15.98], [0.0, 15.98]])
	var hall := _lpoly([[14.65, 0.0], [51.85, 0.0], [51.85, 3.05],
		[69.55, 3.05], [69.55, 24.65], [14.65, 24.65]])
	var ground_floor := _g + 4.25
	var deck := _g + 11.6
	_prism(base, _g - 1.1, ground_floor, wall.darkened(0.18), Color.TRANSPARENT)
	_prism(hall, ground_floor, deck, wall, roof)
	_soffit(hall, ground_floor, wall.darkened(0.20))
	_collide(base)
	var service := _lrect(Rect2(0.0, 0.0, 14.8, 16.0))
	var shoulder := _lrect(Rect2(6.05, 15.82, 8.75, 8.83))
	_prism(service, ground_floor, _g + 10.1, wall.darkened(0.10), roof.darkened(0.09))
	_prism(shoulder, ground_floor, _g + 8.8, wall.darkened(0.12), Color("#565d5e"))
	_lbox(10.4, 10.5, 2.8, 3.25, _g + 10.1, _g + 11.8, wall, M_STONE, roof.lightened(0.10))
	for i in 6:
		_lbox(18.5 + 6.0 * i, 9.35, 1.35, 1.18, deck, _g + 12.4,
				wall.lightened(0.16), M_STONE, Color("#9eaaad"))
	_stolowka_pw_dining(hall)
	_stolowka_pw_ground(base, shoulder, service)


## Six classroom bands, with blind divisions in the street runs and simpler court glazing.
func _pw_elektroniki_teaching_fronts(comb: PackedVector2Array) -> void:
	_pw_elektroniki_classrooms(comb, 0, [9, -0.75, 15, -0.6, 8, -0.6, 15, -0.75, 9])
	_pw_elektroniki_classrooms(comb, 3, [7, -0.7, 8])
	_pw_elektroniki_classrooms(comb, 19, [8])
	_pw_elektroniki_classrooms(comb, 21, [7, -0.7])
	for edge: int in [1, 4, 8, 23]:
		var a := comb[edge]
		var b := comb[(edge + 1) % comb.size()]
		var width := kit_front_out(a, b, _out(comb, a, b))
		kit_night("office_rows", 24.8)
		kit_stair_strip(width * 0.31, _g + 1.85, _g + 23.2, 0.54,
				PW_ELEKTRONIKI_FRAME, Color("#667985"), 3.65)
	for edge: int in [5, 6, 7, 9, 10, 11, 13, 14, 15, 17]:
		var a := comb[edge]
		var b := comb[edge + 1]
		var width := kit_front_out(a, b, _out(comb, a, b))
		kit_night("office_rows", 24.8)
		var bays := _spread(2.0, width - 2.0, 8 if edge in [6, 10, 14] else 4)
		kit_panes(bays, [_g + 12.97, _g + 16.72, _g + 20.47], 2.62, 2.28, PW_ELEKTRONIKI_GLASS)
		kit_shade(0.45, width - 0.45, _g + 24.15, 0.22, PW_ELEKTRONIKI_WALL)


## The signed group counts preserve the blind bays between distinct banks of classroom sash.
func _pw_elektroniki_classrooms(ring: PackedVector2Array, edge: int, groups: Array) -> void:
	var a := ring[edge]
	var b := ring[edge + 1]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night("office_rows", 24.8)
	var rhythm := []
	var units := 0.0
	for group: float in groups:
		units += absf(group)
		if group < 0.0:
			rhythm.append(group)
		else:
			for i in int(group):
				rhythm.append(1.0)
	var bays := kit_rhythm(0.56, width - 0.56, rhythm)
	var pitch := (width - 1.12) / units
	var first := 0
	for group: float in groups:
		if group < 0.0:
			continue
		var count := int(group)
		var u0 := bays[first] - pitch * 0.44
		var u1 := bays[first + count - 1] + pitch * 0.44
		first += count
		for sill: float in PW_ELEKTRONIKI_SILLS:
			var y := _g + sill
			kit_face(0.0)
			if edge == 0 or sill > 2.0:
				_kquad(u0 - 0.13, u1 + 0.13, y - 0.34, y + 2.52, 0.03, PW_ELEKTRONIKI_ACCENT)
			kit_face(0.05)
			kit_ribbon(u0, u1, y, 2.28, (u1 - u0) / float(count), PW_ELEKTRONIKI_FRAME, PW_ELEKTRONIKI_GLASS)
	kit_face(0.0)
	kit_shade(0.45, width - 0.45, _g + 24.38, 0.26, PW_ELEKTRONIKI_WALL)


## Two distinct geometric mosaic fields over the glazed vestibules.
func _pw_elektroniki_entry(base: PackedVector2Array, upper: PackedVector2Array, west: bool) -> void:
	var width := kit_front_out(upper[0], upper[1], _out(upper, upper[0], upper[1]))
	var y := _g + 4.36
	var turquoise := Color("#8fbcc6")
	var ink := Color("#263139")
	_kquad(0.18, width - 0.18, y, y + 6.04, 0.035, Color("#736958") if west else Color("#5d6e7b"))
	if west:
		_ktri(1.0, y + 4.35, 6.8, y + 3.4, 1.1, y + 2.47, 0.065, ink)
		_ktri(1.05, y + 1.45, 8.88, y + 2.54, 8.68, y + 4.82, 0.095, turquoise)
		_ktri(1.05, y + 1.45, 1.2, y + 2.38, 8.68, y + 4.82, 0.095, turquoise)
	else:
		_ktri(0.86, y + 5.05, 4.55, y + 3.02, 0.86, y + 1.0, 0.065, turquoise)
		_ktri(9.2, y + 5.05, 5.62, y + 3.02, 9.2, y + 1.0, 0.065, ink)
		var centre := _w(width * 0.5, 0.094)
		_disc(Vector3(centre.x, y + 3.02, centre.y), Vector3(_b.x, 0.0, _b.y),
				1.78, 16, Color("#c2b7a0"))
	for edge: int in [1, 3]:
		var a := upper[edge]
		var b := upper[(edge + 1) % upper.size()]
		width = kit_front_out(a, b, _out(upper, a, b))
		kit_night("office_rows")
		var bays := kit_rhythm(1.28, width - 1.15, [1, 1, 1, 1, 1])
		var pitch := bays[1] - bays[0]
		var u0 := bays[0] - 0.45 * pitch
		var u1 := bays[4] + 0.45 * pitch
		var frame := PW_ELEKTRONIKI_ACCENT.darkened(0.25)
		kit_ribbon(u0, u1, _g + 5.9, 3.45, pitch, frame, PW_ELEKTRONIKI_GLASS)
		_kquad(u0, u1, _g + 7.51, _g + 7.67, 0.11, frame)
	width = kit_front_out(base[0], base[1], _out(base, base[0], base[1]))
	kit_lobby(0.25, width - 0.25, 3.56, Color("#a39076"), true)
	kit_face(0.14)
	kit_lesenes(0.25, width - 0.25, _g + 0.1, _g + 3.57, 7, Color("#514b42"), 0.105)
	_kquad(0.25, width - 0.25, _g + 2.58, _g + 2.69, 0.20, Color("#514b42"))
	kit_face(0.0)
	kit_shade(0.16, width - 0.16, _g + 4.08, 0.36, PW_ELEKTRONIKI_WALL)


## Four glazed fields flanked by narrow pale panels on each exposed laboratory face.
func _pw_elektroniki_lab_fronts(lab: PackedVector2Array, court_edge: int) -> void:
	for edge: int in [1, 2, 3]:
		var a := lab[edge]
		var b := lab[(edge + 1) % lab.size()]
		var width := kit_front_out(a, b, _out(lab, a, b))
		kit_night("office_rows", 22.4)
		var bays := kit_rhythm(0.33, width - 0.33, [0.66, 1, 1, 1, 1, 0.66])
		var pitch := bays[2] - bays[1]
		var u0 := bays[1] - pitch * 0.48
		var u1 := bays[4] + pitch * 0.48
		var panel := Color("#aeb0a0")
		kit_curtain(u0, u1, _g + 0.96, _g + 21.68, pitch, 3.46,
				Color("#3c505d"), panel, PW_ELEKTRONIKI_FRAME)
		if edge == court_edge:
			continue
		for row in 6:
			var y := _g + 0.96 + float(row) * 3.4533
			var accent := Color("#6f797c") if row % 2 == 0 else Color("#c2baa0")
			_kquad(0.25, u0 - 0.095, y, y + 3.25, 0.035, accent)
			_kquad(u1 + 0.095, width - 0.25, y, y + 3.25, 0.035, panel.lerp(accent, 0.5))
			kit_face(0.09)
			kit_shade(u0 + 0.055, u1 - 0.055, y + 3.10, 0.24, panel)
			kit_face(0.0)


## Three tiers of punched sashes and a raised porter's entrance on Filtrowa.
func _itb_filtrowa(body: PackedVector2Array) -> void:
	var width := kit_front_out(body[0], body[1], _out(body, body[0], body[1]))
	kit_night("office_rows", 12.6)
	var rhythm := []
	for group: float in [7, -0.65, 12, -0.85, 12, -0.65, 7]:
		if group < 0.0:
			rhythm.append(group)
		else:
			for i in int(group):
				rhythm.append(1.0)
	var bays := kit_rhythm(1.05, width - 1.05, rhythm)
	var door := width * 0.505
	var skip := []
	var basement := []
	for i in bays.size():
		if absf(bays[i] - door) < 4.2:
			skip.append(Vector2i(i, 0))
		else:
			basement.append(bays[i])
	_kquad(0.08, width - 0.08, _g - 0.05, _g + 1.13, 0.035, ITB_ACCENT.darkened(0.22))
	kit_panes(basement, [_g + 0.32], 1.48, 0.47, ITB_GLASS, 0.075, false)
	kit_casements(bays, [_g + 2.1, _g + 5.72, _g + 9.31], 2.02, 1.04,
			ITB_FRAME, ITB_GLASS, Bars.MULLION, false, Color.TRANSPARENT, skip)
	kit_lobby(door - 2.6, door + 2.6, 4.08, Color("#a18e72"))
	kit_face(0.145)
	kit_lesenes(door - 2.6, door + 2.6, _g + 0.08, _g + 4.09, 5, ITB_ACCENT.darkened(0.14), 0.13)
	kit_face(0.0)
	kit_canopy(door, _g + 4.30, 3.3, 1.55, ITB_FRAME, ITB_WALL)
	for step in 3:
		_kbox(door - 3.0, door + 3.0, 0.0, 1.25 - float(step) * 0.31,
				_g - 0.85 + step * 0.18, _g + 0.18 + step * 0.18, ITB_ACCENT)


## Ivory and tan divide the blind end. The blue monogram is paint, with two small stair stacks.
func _itb_gable(body: PackedVector2Array) -> void:
	var width := kit_front_out(body[3], body[0], _out(body, body[3], body[0]))
	kit_night("office_rows", 12.6)
	_kquad(5.9, width - 0.08, _g + 1.12, _g + 12.55, 0.035, ITB_ACCENT)
	_kquad(0.05, width - 0.06, _g - 0.05, _g + 1.10, 0.035, ITB_ACCENT.darkened(0.22))
	var blue := Color("#315d9b")
	var y := _g + 9.65
	for stroke: Rect2 in [Rect2(1.48, 0.0, 0.51, 1.88), Rect2(2.18, 1.30, 1.56, 0.58),
			Rect2(2.70, 0.0, 0.56, 1.20), Rect2(3.95, 0.0, 0.49, 1.88),
			Rect2(4.56, 1.01, 0.76, 0.87), Rect2(4.56, 0.0, 0.79, 0.86)]:
		_kquad(stroke.position.x, stroke.end.x, y + stroke.position.y, y + stroke.end.y, 0.064, blue)
	kit_face(0.054)
	for u: float in [6.75, 7.78]:
		for i in 9:
			var sill := _g + 1.57 + i * 1.13
			kit_stair_strip(u, sill, sill + 0.49, 0.22, ITB_ACCENT.lightened(0.20), Color("#667b85"), 1.13)
	kit_face(0.0)


func _itb_service_front(body: PackedVector2Array, upper: PackedVector2Array) -> void:
	var width := kit_front_out(body[2], body[3], _out(body, body[2], body[3]))
	kit_night("office_rows", 12.6)
	var rows := [_g + 2.1, _g + 5.72, _g + 9.31]
	kit_panes(_spread(2.1, 97.7, 25), rows, 1.95, 2.04, ITB_GLASS)
	kit_panes(_spread(105.3, width - 2.1, 12), rows, 1.95, 2.04, ITB_GLASS)
	for edge: int in [0, 2]:
		var a := upper[edge]
		var b := upper[(edge + 1) % upper.size()]
		width = kit_front_out(a, b, _out(upper, a, b))
		kit_night("office_rows", 16.4)
		var bays := kit_rhythm(0.78, width - 0.78, [1, 1, 1, -0.28, 1, 1, 1])
		var bay := bays[1] - bays[0]
		var sash_pitch := bay / (6.0 if edge == 0 else 4.0)
		for first: int in [0, 3]:
			kit_ribbon(bays[first] - bay * 0.46, bays[first + 2] + bay * 0.46,
					_g + 13.27, 1.81, sash_pitch, ITB_FRAME, ITB_GLASS)
		kit_shade(0.15, width - 0.15, _g + 16.18, 0.30, ITB_WALL)


## Two glazed registers share the same mullion spacing around the dining-room corner.
func _stolowka_pw_dining(hall: PackedVector2Array) -> void:
	for edge: int in [3, 4]:
		var a := hall[edge]
		var b := hall[edge + 1]
		var width := kit_front_out(a, b, _out(hall, a, b))
		kit_night("retail_podium", 11.6)
		var groups := [13] if edge == 3 else [15, 15]
		var rhythm := []
		for group: int in groups:
			if not rhythm.is_empty():
				rhythm.append(-0.10)
			for i in group:
				rhythm.append(1.0)
		if edge == 3:
			rhythm.append(-0.6)
		var bays := kit_rhythm(0.11, width - 0.38, rhythm)
		var pitch := bays[1] - bays[0]
		var first := 0
		for group: int in groups:
			var u0 := bays[first] - pitch * 0.49
			var u1 := bays[first + group - 1] + pitch * 0.49
			first += group
			for row: Vector2 in [Vector2(4.94, 1.53), Vector2(6.67, 2.33)]:
				kit_ribbon(u0, u1, _g + row.x, row.y, (u1 - u0) / float(group),
						STOLOWKA_PW_FRAME, STOLOWKA_PW_GLASS)
		kit_shade(0.14, width - 0.14, _g + 4.72, 0.32, STOLOWKA_PW_WALL)
	for edge: int in [0, 2]:
		var a := hall[edge]
		var b := hall[edge + 1]
		var width := kit_front_out(a, b, _out(hall, a, b))
		kit_night("retail_podium")
		kit_panes(_spread(1.4, width - 1.4, 12 if edge == 0 else 6), [_g + 6.16],
				1.7, 2.25, STOLOWKA_PW_GLASS)


func _stolowka_pw_ground(base: PackedVector2Array, shoulder: PackedVector2Array, service: PackedVector2Array) -> void:
	var a := base[4]
	var b := base[5]
	var width := kit_front_out(a, b, _out(base, a, b))
	kit_night("retail_podium")
	var rhythm := []
	rhythm.resize(31)
	rhythm.fill(1.0)
	rhythm[15] = -0.36
	var bays := kit_rhythm(0.25, width - 0.28, rhythm)
	kit_casements(bays, [_g + 1.66], 1.91, 0.66,
			STOLOWKA_PW_FRAME, STOLOWKA_PW_GLASS, Bars.NONE, false)
	kit_panes(bays, [_g + 0.38], 0.96, 0.46, STOLOWKA_PW_GLASS, 0.065, false)
	width = kit_front_out(shoulder[2], shoulder[3], _out(shoulder, shoulder[2], shoulder[3]))
	kit_night("retail_podium")
	kit_casements(kit_rhythm(0.55, width - 0.55, [1, 1, 1]), [_g + 6.06], 1.73, 0.72,
			STOLOWKA_PW_FRAME, STOLOWKA_PW_GLASS, Bars.MULLION, false)
	width = kit_front_out(base[6], base[7], _out(base, base[6], base[7]))
	kit_night("retail_podium")
	kit_casements(kit_rhythm(0.55, width - 0.55, [1, 1, 1]), [_g + 1.68], 1.73, 0.72,
			STOLOWKA_PW_FRAME, STOLOWKA_PW_GLASS, Bars.MULLION, false)
	width = kit_front_out(service[3], service[0], _out(service, service[3], service[0]))
	kit_night("retail_podium")
	kit_casements(kit_rhythm(0.6, width - 0.65, [-1.2, 1, 1, -0.8, 1]),
			[_g + 6.38], 1.75, 0.78, STOLOWKA_PW_FRAME, STOLOWKA_PW_GLASS, Bars.NONE, false)
	width = kit_front_out(base[3], base[4], _out(base, base[3], base[4]))
	kit_night("retail_podium")
	var door := width * 0.49
	kit_lobby(door - 3.07, door + 3.07, 3.6, Color("#9d8766"), true)
	kit_face(0.145)
	kit_lesenes(door - 3.07, door + 3.07, _g + 0.1, _g + 3.61, 6, STOLOWKA_PW_FRAME, 0.13)
	kit_face(0.0)
	kit_ribbon(0.46, door - 3.55, _g + 1.52, 1.96, 1.6, STOLOWKA_PW_FRAME, STOLOWKA_PW_GLASS)
	kit_ribbon(door + 3.55, width - 0.45, _g + 1.52, 1.96, 1.6, STOLOWKA_PW_FRAME, STOLOWKA_PW_GLASS)
	for step in 3:
		_kbox(door - 4.1, door + 4.1, 0.0, 1.9 - float(step) * 0.53,
				_g - 0.85 + step * 0.22, _g + 0.22 + step * 0.22, STOLOWKA_PW_ACCENT.lightened(0.16))
# --- Polna (docs/landmarks/specs/bazar_polna.md and polna_corner.md) --------------------------

const BAZAR_POLNA_WALL := Color("#ba9a7e")
const BAZAR_POLNA_STEEL := Color("#60747b")
const BAZAR_POLNA_FRAME := Color("#d1d6d4")
const BAZAR_POLNA_GLASS := Color("#546b71")
const BAZAR_POLNA_ROOF := Color("#646e79")
const POLNA_OFFICE_WALL := Color("#52656f")
const POLNA_OFFICE_ROOF := Color("#626a70")
const POLNA_OFFICE_SCREEN := Color("#303a41")
const POLNA_OFFICE_FRAME := Color("#9aa9ac")
const POLNA_OFFICE_GLASS := Color("#456477")
const POLNA_40_WALL := Color("#dad6c9")
const POLNA_40_ZINC := Color("#606a75")
const PROGI_1_WALL := Color("#cbc9c4")
const PROGI_1_SLATE := Color("#4e555f")
const POLNA_HOUSE_FRAME := Color("#eeefeb")
const POLNA_HOUSE_TRIM := Color("#9f9b91")
const POLNA_40_RING := [
	-624.8, 1734.9, -639.95, 1717.9, -637.8, 1716.1, -637.8, 1684.3,
	-632.7, 1684.15, -631.6, 1685.4, -632.15, 1707.3, -626.2, 1713.7,
	-623.6, 1716.6, -615.0, 1725.75,
]
const PROGI_1_ORIGIN := Vector2(-637.3, 1660.4)
const PROGI_1_END := Vector2(-607.4, 1660.9)


func _find_polna_sites() -> void:
	var market := _landmark("Bazar Polna")
	if market.size() >= 3:
		_add_site("bazar_polna", [market])
	var office := _landmark("Polna Corner")
	if office.size() < 3:
		return
	kit_front(PROGI_1_ORIGIN, PROGI_1_END)
	# The old LoD2 runs' bounds centres fall in the courts, outside their masonry.
	# Cover those centres separately so the red- and green-roofed neighbours stay.
	_add_site("polna_corner", [office, _pts(POLNA_40_RING), _progi_1_plan(),
		_box_poly(Rect2(-623.1, 1677.1, 2.0, 2.0)),
		_box_poly(Rect2(-628.1, 1708.6, 2.0, 2.0))])


## The main deck follows the outline over the open Polna canopy and its parking-side steps.
func _build_bazar_polna(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(Vector2(-730.1, 1731.0), Vector2(-695.6, 1700.2))
	var body := _lpoly([[0.4, 0.35], [41.35, 0.35], [41.35, 26.15], [19.95, 26.15],
		[19.95, 22.1], [0.48, 14.4]])
	var roof := _lpoly([[0.0, 0.0], [46.25, 0.0], [46.44, 32.21], [43.83, 32.29],
		[43.72, 26.56], [19.63, 26.51], [19.53, 22.27], [0.19, 14.65]])
	var underside := _g + 7.7
	var deck := _g + 8.15
	_prism(body, _g - 0.8, underside, BAZAR_POLNA_WALL, Color.TRANSPARENT)
	_prism(roof, underside, deck, BAZAR_POLNA_STEEL, BAZAR_POLNA_ROOF)
	_soffit(roof, underside, BAZAR_POLNA_STEEL)
	_collide(body)
	for v: float in [1.4, 10.4, 19.35, 28.35]:
		var pier := _circle(_w(45.1, v), 0.18, 6)
		_prism(pier, _g - 0.8, underside, BAZAR_POLNA_STEEL, Color.TRANSPARENT)
		_collide(pier)
	# The stair head hangs below the near edge of the canopy and joins the upper hall.
	_lbox(42.6, 3.05, 1.5, 2.35, _g + 4.0, underside, BAZAR_POLNA_STEEL)
	var metal := Color("#a3a9ad")
	_lbox(19.8, 15.4, 1.45, 1.25, deck, deck + 0.9, metal)
	_lbox(34.5, 16.8, 1.7, 1.35, deck, deck + 1.0, metal)
	_lbox(39.15, 9.3, 1.65, 1.65, deck, deck + 0.85, BAZAR_POLNA_STEEL)
	for u: float in [12.9, 27.3, 37.5]:
		_lbox(u, 5.4, 0.55, 0.33, deck, deck + 0.32, metal.darkened(0.23))
	# The landing's glazed ends meet the house beneath the roof, with the hall behind.
	_bazar_polna_stair()
	kit_front(_w(44.1, 5.4), _w(44.1, 0.7))
	kit_night("public_dark", 7.7)
	kit_ribbon(0.12, 4.58, _g + 4.56, 2.89, 2.23, BAZAR_POLNA_FRAME, BAZAR_POLNA_GLASS)
	kit_shade(0.08, 4.62, _g + 7.67, 0.14, BAZAR_POLNA_STEEL)
	_bazar_polna_entry(body, roof)
	_bazar_polna_sides(body)


## The stair follows the street gallery from its northwest landing to the ground.
func _bazar_polna_stair() -> void:
	var lo := 12.4
	var hi := 5.4
	var start := _g + 0.06
	var landing := _g + 4.0
	var normal := Vector3(_b.x, 0.0, _b.y)
	var turn := Vector3(_a.x, 0.0, _a.y)
	var at := func(u: float, v: float, y: float) -> Vector3:
		var p := _w(u, v)
		return Vector3(p.x, y, p.y)
	for i in 10:
		var t := float(i) / 10.0
		var next := float(i + 1) / 10.0
		var v0 := lerpf(lo, hi, t)
		var v1 := lerpf(lo, hi, next)
		var y0 := lerpf(start, landing, t)
		var y1 := lerpf(start, landing, next)
		_quad(at.call(42.65, v0, y0), at.call(43.95, v0, y0),
				at.call(43.95, v0, y1), at.call(42.65, v0, y1), normal, BAZAR_POLNA_STEEL)
		_quad(at.call(42.65, v0, y1), at.call(43.95, v0, y1),
				at.call(43.95, v1, y1), at.call(42.65, v1, y1), Vector3.UP, BAZAR_POLNA_FRAME.darkened(0.33))
	_quad(at.call(43.96, lo, start + 0.12), at.call(43.96, hi, landing - 0.26),
			at.call(43.96, hi, landing), at.call(43.96, lo, start + 0.40), turn, BAZAR_POLNA_STEEL)
	_quad(at.call(43.97, lo, start + 1.03), at.call(43.97, hi, landing + 0.72),
			at.call(43.97, hi, landing + 0.85), at.call(43.97, lo, start + 1.16), turn, BAZAR_POLNA_STEEL)


## The Polna approach is recessed behind the canopy columns and the glazed stair landing.
func _bazar_polna_entry(body: PackedVector2Array, roof: PackedVector2Array) -> void:
	var width := kit_front_out(body[1], body[2], _out(body, body[1], body[2]))
	# The frame runs from the southeast end towards the larger stair bay.
	var bays := kit_rhythm(0.38, width - 0.38, [0.85, 1, 1.6, 1, 1.1])
	for i in bays.size():
		if i != 2:
			kit_night("retail_podium" if i == 1 else "public_dark", 7.7)
			var u := bays[i]
			kit_ribbon(u - 1.85, u + 1.85, _g + 4.6, 2.6, 1.85, BAZAR_POLNA_FRAME, BAZAR_POLNA_GLASS)
	kit_night("retail_podium", 7.7)
	var centre := bays[2]
	kit_shade(0.16, width - 0.16, _g + 4.38, 0.18, BAZAR_POLNA_WALL)
	kit_shade(0.16, width - 0.16, _g + 7.61, 0.28, BAZAR_POLNA_WALL)
	kit_gateway(centre, _g + 0.08, 1.95, 1.22, BAZAR_POLNA_STEEL, false)
	for offset: float in [-4.1, 4.1]:
		var u := centre + offset
		kit_shopfront(u, _g + 0.62, _g + 2.91, 1.5, BAZAR_POLNA_FRAME, BAZAR_POLNA_GLASS,
				BAZAR_POLNA_STEEL)
		kit_face(0.08)
		# Keep the smaller transom on overnight, with the larger market pane on shop hours.
		kit_lobby(u - 1.38, u - 0.58, 2.7, Color("#cdbb96"))
		kit_face(0.0)
		kit_ledge(u - 1.57, u + 1.57, _g + 0.22, 0.20, BAZAR_POLNA_STEEL, 0.62)
		kit_ledge(u - 1.57, u + 1.57, _g + 0.42, 0.20, BAZAR_POLNA_STEEL, 0.34)
	# A narrow upper gallery with a dark guard and the letters above it.
	kit_balcony_run(1.0, width - 1.0, _g + 4.0, Rail.SCREEN, BAZAR_POLNA_STEEL,
			BAZAR_POLNA_STEEL, 0.85)
	_kquad(centre - 3.68, centre + 3.68, _g + 5.22, _g + 6.36, 0.05, BAZAR_POLNA_STEEL.darkened(0.36))
	kit_face(0.095)
	kit_letters("TARG NA POLNEJ", centre, _g + 5.42, 0.72, Color("#f34e3e"), M_LAMP)
	width = kit_front_out(roof[1], roof[2], _out(roof, roof[1], roof[2]))
	for u: float in kit_rhythm(0.8, width - 0.8, [1, 1, 1, 1]):
		kit_edge_line(Vector2(u - 0.25, _g + 7.83), Vector2(u + 0.25, _g + 7.83),
				Color("#f3dfb2"), 0.22)


func _bazar_polna_sides(body: PackedVector2Array) -> void:
	var bay_weights := {
		0: [1.45, 1, 1, 1, 1.25, -1.55],
		2: [1.3, 1.15, -1.6, 1, 1.3, 1],
		4: [0.9, 1, -1.2, 0.9],
		5: [1, 0.75, -0.9, 1],
	}
	for i: int in bay_weights:
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("public_dark" if i in [0, 2] else "industrial", 7.7)
		var bays := kit_rhythm(0.36, width - 0.36, bay_weights[i])
		var rows := [_g + 4.93, _g + 2.05] if i in [4, 5] else [_g + 4.68]
		kit_casements(bays, rows, 1.16 if i in [4, 5] else 1.85, 0.58 if i in [4, 5] else 1.32,
				BAZAR_POLNA_FRAME, BAZAR_POLNA_GLASS, Bars.MULLION, false)
		kit_shade(0.13, width - 0.13, _g + 7.7, 0.27, BAZAR_POLNA_WALL)
		_kquad(0.13, width - 0.13, _g + 0.07, _g + 0.65, 0.04, BAZAR_POLNA_STEEL)


func _build_polna_corner(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(Vector2(-603.7, 1665.4), Vector2(-613.2, 1721.2))
	_polna_office_massing()
	# The green patio lies on the one-storey shop roof between the restored ranges.
	var patio := _pts([-631.85, 1674.0, -614.95, 1674.5, -615.1, 1692.0,
		-619.2, 1711.0, -617.4, 1723.3, -624.25, 1716.7, -631.8, 1710.0])
	_prism(patio, _g - 0.8, _g + 3.7, PROGI_1_WALL.darkened(0.2), Color("#535b51"))
	_collide(patio)
	_polna_40_massing()
	_progi_1_massing()


## The glass bar meets the historic court on its west and cantilevers over the east pavement.
func _polna_office_massing() -> void:
	var body := _lpoly([[-2.45, 1.8], [-2.1, 0.5], [-1.0, -0.45], [0.7, -0.65],
		[30.25, -0.62], [54.8, -0.36], [57.8, -0.18], [58.7, 0.62], [59.05, 1.9],
		[58.35, 3.6], [53.7, 9.5], [46.2, 14.8], [42.1, 15.55], [42.0, 21.4],
		[32.4, 22.85], [32.15, 15.6], [25.0, 14.25], [20.5, 13.55],
		[9.4, 12.8], [3.3, 9.5]])
	var base := _lpoly([[-0.7, 4.0], [1.1, 3.1], [30.0, 3.0], [54.7, 2.9],
		[56.5, 3.85], [52.4, 9.4], [45.6, 14.25], [41.4, 15.15], [41.3, 21.2],
		[33.0, 22.3], [32.4, 15.25], [25.0, 13.9], [20.0, 13.15],
		[9.4, 12.35], [3.5, 9.0]])
	var deck := _g + 33.3
	var soffit := _g + 4.25
	_prism(base, _g - 0.8, soffit, POLNA_OFFICE_WALL.darkened(0.25), Color.TRANSPARENT)
	_prism(body, soffit, deck, POLNA_OFFICE_WALL, POLNA_OFFICE_ROOF)
	_soffit(body, soffit, POLNA_OFFICE_SCREEN)
	_collide(base)
	var screen := _lpoly([[1.5, 1.55], [55.6, 1.6], [55.9, 3.25], [51.1, 8.9],
		[43.0, 13.6], [34.4, 14.7], [26.6, 13.4], [13.2, 11.0], [4.0, 7.9]])
	_ring_slab(screen, deck, deck + 1.15, 0.23, POLNA_OFFICE_SCREEN)
	for i in screen.size():
		var a := screen[i]
		var b := screen[(i + 1) % screen.size()]
		_wall(a, b, deck, deck + 1.15, -_out(screen, a, b), POLNA_OFFICE_SCREEN)
	var plant := Color("#91999d")
	_lbox(8.4, 5.45, 4.0, 1.7, deck, deck + 1.65, plant)
	_lbox(23.0, 4.45, 8.0, 1.4, deck, deck + 1.85, plant)
	_lbox(16.9, 9.1, 2.85, 1.7, deck, deck + 1.3, plant.darkened(0.12))
	_lbox(33.2, 10.7, 4.1, 2.0, deck, deck + 1.65, plant)
	_lbox(38.0, 19.15, 3.15, 2.1, deck, deck + 2.2, POLNA_OFFICE_ROOF.lightened(0.16))
	_lbox(48.0, 5.0, 4.65, 2.6, deck, deck + 2.0, plant)
	_lbox(44.9, 10.45, 2.2, 1.65, deck, deck + 1.45, plant.darkened(0.09))
	# The rebuilt pale courtyard face at the foot of the office's west projection.
	var court_face := _lrect(Rect2(14.0, 12.8, 8.3, 3.25))
	_prism(court_face, _g + 3.7, _g + 18.0, PROGI_1_WALL, PROGI_1_SLATE)
	_polna_office_fronts(body, base, court_face)


## Run the dark floor bands across each of the actual frontage facets.
func _polna_office_fronts(body: PackedVector2Array, base: PackedVector2Array, court_face: PackedVector2Array) -> void:
	# The two long Waryńskiego panels have three groups each. Shorter groups follow the turns.
	var groups := {
		0: [[1.0, 1]], 1: [[1.0, 1]], 2: [[1.0, 1]], 3: [[2.75, 3], [3.1, 3], [3.0, 3]],
		4: [[3.03, 3], [2.9, 3], [2.55, 3]], 5: [[1.0, 1]], 6: [[1.0, 1]],
		7: [[1.0, 1]], 8: [[1.0, 1]], 9: [[1.0, 2]], 10: [[1.0, 3]],
		11: [[1.0, 1]], 19: [[0.85, 2], [1.15, 2]],
	}
	for i: int in groups:
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var width := kit_front_out(a, b, _out(body, a, b))
		var weights: Array = []
		var weight_sum := 0.0
		for group: Array in groups[i]:
			weights.append(group[0])
			weight_sum += group[0]
		var centres := kit_rhythm(0.10, width - 0.10, weights)
		for j in centres.size():
			var half := (width - 0.20) * float(weights[j]) / (2.0 * weight_sum) - 0.075
			var c := centres[j]
			if half >= 0.5:
				# Most of the glass is dark in the evening reference. Only the occupied groups
				# run on office hours, keeping the cool points visible across the spandrels.
				var occupied := i == 3 and j == 0 or i == 4 and j == 2 or i == 19 and j == 1
				kit_night("office_rows" if occupied else "public_dark", 33.3)
				var count: int = groups[i][j][1]
				var bay_width := 2.0 * half / float(count)
				kit_curtain(c - half, c + half, _g + 4.52, _g + 32.94, bay_width, 3.55,
						POLNA_OFFICE_GLASS, POLNA_OFFICE_SCREEN, POLNA_OFFICE_FRAME)
				if i in [3, 4]:
					kit_face(0.075)
					for bay in count:
						var u := c - half + (float(bay) + 0.5) * bay_width
						kit_lesenes(u - bay_width * 0.18, u + bay_width * 0.18, _g + 4.42,
								_g + 32.89, 2, POLNA_OFFICE_FRAME.darkened(0.41), 0.042)
					kit_face(0.0)
		if i in [3, 4]:
			var lamps := [1.0, 1.0, 1.0, 1.0] if i == 3 else [1.0, 1.0, 1.0]
			for floor_index in range(1, 7):
				var y := _g + 4.68 + floor_index * 3.57
				for c: float in kit_rhythm(0.6, width - 0.6, lamps):
					kit_edge_line(Vector2(c - 0.085, y), Vector2(c + 0.085, y), Color("#93a6b4"), 0.12)
	for i: int in [12, 15, 16, 17, 18]:
		var a := body[i]
		var b := body[i + 1]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("office_rows", 33.3)
		var bays := _spread(0.4, width - 0.4, maxi(1, roundi(width / 2.6)))
		kit_panes(bays, [_g + 7.8, _g + 11.35, _g + 14.9, _g + 18.45, _g + 22.0, _g + 25.55, _g + 29.1],
				1.28, 2.10, POLNA_OFFICE_GLASS.darkened(0.14))
	var width := kit_front_out(court_face[2], court_face[3], _out(court_face, court_face[2], court_face[3]))
	kit_night("office_rows", 18.0)
	kit_panes(_spread(0.5, width - 0.5, 3), [_g + 5.0, _g + 8.15, _g + 11.3, _g + 14.45],
			0.97, 1.57, POLNA_OFFICE_GLASS)
	_polna_office_entry(base)


func _polna_office_entry(base: PackedVector2Array) -> void:
	for i: int in [1, 2]:
		var a := base[i]
		var b := base[i + 1]
		var width := kit_front_out(a, b, _out(base, a, b))
		kit_night("retail_podium", 4.25)
		var bays := kit_rhythm(0.35, width - 0.35, [0.9, 1, 1.15, 1, 0.9])
		for j in bays.size():
			var u := bays[j]
			kit_night("retail_podium" if j in [1, 3] else "public_dark", 4.25)
			if i == 2 and j == 2:
				kit_lesenes(u - 2.08, u + 2.08, _g + 0.10, _g + 3.48, 3, POLNA_OFFICE_FRAME, 0.14)
				kit_lobby(u - 1.95, u + 1.95, 3.42, Color("#ccbd9e"))
				kit_face(0.12)
				kit_letters("BIURA", u, _g + 3.53, 0.39, POLNA_OFFICE_FRAME)
				kit_face(0.0)
			else:
				kit_shopfront(u, _g + 0.12, _g + 2.79, 1.92, POLNA_OFFICE_FRAME, POLNA_OFFICE_GLASS,
						POLNA_OFFICE_SCREEN)
		kit_shade(0.13, width - 0.13, _g + 4.22, 0.34, POLNA_OFFICE_WALL)
		if i == 2:
			kit_face(0.11)
			kit_letters("KAWA", bays[3], _g + 2.89, 0.53, Color("#eb9461"), M_LAMP)


func _polna_40_massing() -> void:
	var ring := _pts(POLNA_40_RING)
	var eave := _g + 17.0
	_prism(ring, _g - 0.8, eave, POLNA_40_WALL, POLNA_40_ZINC)
	_collide(ring)
	kit_front(Vector2(-624.8, 1734.9), Vector2(-639.95, 1717.9))
	var street := _lrect(Rect2(0.05, 0.04, 22.65, 13.04))
	_prism(street, eave, _g + 18.2, POLNA_40_WALL, Color.TRANSPARENT)
	_gable(0.05, 22.70, 6.56, 6.52, _g + 18.2, 4.0, POLNA_40_WALL, POLNA_40_ZINC)
	for u: float in [5.5, 17.4]:
		kit_chimney(u, 6.56, _g + 21.65, 1.2, POLNA_HOUSE_TRIM, 0.64)
	_polna_house_front(ring, 0, 1, [0.95, 1, 1, 1.05, 0.95, 1, 1, 0.95, 1, 0.9],
			18.2, POLNA_40_WALL)
	_polna_house_front(ring, ring.size() - 1, 0, [1, 1, 1, 1], 18.2, POLNA_40_WALL)
	kit_front(Vector2(-634.6, 1684.65), Vector2(-634.85, 1716.5))
	_hip(16.0, 0.0, 15.9, 2.74, eave, 3.4, POLNA_40_ZINC.darkened(0.08))
	var width := kit_front_out(ring[5], ring[6], _out(ring, ring[5], ring[6]))
	kit_night("office_rows", 17.0)
	kit_panes(_spread(0.6, width - 0.6, 6), [_g + 4.7, _g + 7.8, _g + 10.9, _g + 14.0],
			0.94, 1.53, POLNA_OFFICE_GLASS)


## The footprint shared by the old Progi building and its replacement zone.
func _progi_1_plan() -> PackedVector2Array:
	return _lpoly([[0.0, 0.0], [29.9, 0.0], [29.9, 16.25], [23.4, 16.25],
		[23.4, 14.5], [6.2, 14.5], [6.2, 19.85], [3.2, 19.85], [3.2, 23.85],
		[-0.08, 23.85]])


func _progi_1_massing() -> void:
	kit_front(PROGI_1_ORIGIN, PROGI_1_END)
	var ring := _progi_1_plan()
	var eave := _g + 17.0
	_prism(ring, _g - 0.8, eave, PROGI_1_WALL, PROGI_1_SLATE)
	_gable(0.0, 29.9, 7.25, 7.25, eave, 4.2, PROGI_1_WALL, PROGI_1_SLATE)
	_hip(3.0, 17.15, 2.99, 2.65, eave, 2.3, PROGI_1_SLATE)
	_hip(1.56, 21.85, 1.55, 2.0, eave, 1.75, PROGI_1_SLATE)
	_hip(26.65, 15.38, 3.25, 0.87, eave, 1.15, PROGI_1_SLATE)
	_collide(ring)
	for u: float in [8.3, 23.05]:
		kit_chimney(u, 7.25, _g + 20.65, 1.22, POLNA_HOUSE_TRIM, 0.65)
	_polna_house_front(ring, 0, 1, [1.55, 0.75, 1.05, 0.85, 1.05, 0.75, 1.55, 0.8],
			17.0, PROGI_1_WALL)
	var width := kit_front_out(ring[4], ring[5], _out(ring, ring[4], ring[5]))
	kit_night("office_rows", 17.0)
	kit_panes(_spread(0.6, width - 0.6, 5), [_g + 4.5, _g + 7.7, _g + 10.9, _g + 14.1],
			1.06, 1.58, POLNA_OFFICE_GLASS)


## The old ranges share the plaster palette but retain separate street rhythms and entries.
func _polna_house_front(ring: PackedVector2Array, first: int, last: int, rhythm: Array,
		eave: float, wall: Color) -> void:
	var a := ring[first]
	var b := ring[last]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night("office_rows", eave)
	var bays := kit_rhythm(0.36, width - 0.36, rhythm)
	var glass := POLNA_OFFICE_GLASS.darkened(0.15)
	var progi := eave < 18.0
	for row in 4:
		var y := _g + (4.48 if progi else 4.83) + row * (3.03 if progi else 3.23)
		for j in bays.size():
			var u := bays[j]
			var hw := 0.36 + 0.13 * float(rhythm[j])
			if row == 1 and progi and j in [0, 6]:
				kit_french_balcony(u, y, 1.76, hw, POLNA_HOUSE_FRAME, POLNA_OFFICE_SCREEN, glass, POLNA_HOUSE_TRIM)
			elif row == 1 and not progi:
				kit_tenement_window(u, y, 1.76, hw, POLNA_HOUSE_FRAME, POLNA_HOUSE_TRIM,
						Head.LINTEL, glass, Bars.MULLION)
			else:
				kit_casement(u, y, 1.76, hw, POLNA_HOUSE_FRAME, glass, Bars.MULLION, true)
		kit_shade(0.1, width - 0.1, y - 0.38, 0.13, wall)
	kit_shade(0.1, width - 0.1, _g + eave - 0.18, 0.35, wall)
	if progi:
		_kquad(0.12, bays[3] - 1.14, _g + 0.07, _g + 0.66, 0.04, POLNA_HOUSE_TRIM)
		_kquad(bays[3] + 1.14, width - 0.12, _g + 0.07, _g + 0.66, 0.04, POLNA_HOUSE_TRIM)
		kit_gateway(bays[3], _g + 0.14, 2.6, 0.83, POLNA_HOUSE_TRIM)
		kit_shopfront(bays[1], _g + 0.72, _g + 2.38, 0.97, POLNA_HOUSE_FRAME, glass, POLNA_HOUSE_TRIM)
		kit_shopfront(bays[6], _g + 0.72, _g + 2.38, 0.74, POLNA_HOUSE_FRAME, glass, POLNA_HOUSE_TRIM)
	else:
		_kquad(0.12, width - 0.12, _g + 0.07, _g + 0.66, 0.04, POLNA_HOUSE_TRIM)
		for j in bays.size():
			if bays.size() == 4 or j in [0, 2, 4, 6, 8, 9]:
				kit_shopfront(bays[j], _g + 0.72, _g + 2.68, 0.8, POLNA_HOUSE_FRAME, glass, POLNA_HOUSE_TRIM)
# --- Nowogrodzka 45 and 47 (specs urzad_telekom.md and cst.md) ---------------------------------

## Shared Nowogrodzka frontage axis. Positive v runs into the yards.
const TELEKOM_ORIGIN := Vector2(-1003.0, 664.4)
const TELEKOM_ALONG := Vector2(0.9468, -0.3218)
const TELEKOM_IN := Vector2(0.3218, 0.9468)
const TELEKOM_WALL := Color("#c8c0b7")
const TELEKOM_SANDSTONE := Color("#8d6155")
const TELEKOM_FRAME := Color("#383b40")
const TELEKOM_GLASS := Color("#4d6779")
const TELEKOM_LETTERS := Color("#c4a88b")
const TELEKOM_ROOF := Color("#575960")
const TELEKOM_UPPER_ROOF := Color("#696b70")
const TELEKOM_FOOT := [
	0.0, 0.0, 45.6, 0.0, 45.6, -1.7, 53.0, -1.7, 53.0, -0.3, 63.4, -0.3,
	63.4, 96.0, 47.6, 96.0, 47.6, 15.7, 27.1, 15.7, 27.1, 41.1, 11.5, 41.1,
	11.5, 20.6, 9.7, 20.6, 9.7, 15.7, 0.0, 15.7,
]
const TELEKOM_SOUTH := [47.5, 47.8, 63.4, 47.8, 63.4, 96.1, 47.5, 96.1]
const TELEKOM_SERVICE := [42.6, 50.0, 47.6, 50.0, 47.6, 86.4, 40.8, 86.4,
		40.8, 71.2, 42.6, 71.2]

const CST_NAME := "Centrum Systemów Telekomunikacyjnych"
const CST_WALL := Color("#c5c4bd")
const CST_PIER := Color("#925d4f")
const CST_FRAME := Color("#e0e3e5")
const CST_GLASS := Color("#54728b")
const CST_DECK := Color("#565a63")
const CST_UPPER_DECK := Color("#97938a")
const CST_SHAFT := Color("#816962")
const CST_SERVICE_FACE := Color("#83848a")
const CST_LINK := [-46.3, 15.55, -43.0, 15.55, -43.0, 34.6, -46.3, 34.6]


func _telekom_point(u: float, v: float) -> Vector2:
	return TELEKOM_ORIGIN + TELEKOM_ALONG * u + TELEKOM_IN * v


func _telekom_plan(flat: Array) -> PackedVector2Array:
	var world := PackedVector2Array()
	for point: Vector2 in _pts(flat):
		world.append(_telekom_point(point.x, point.y))
	return world


func _find_telekom_sites() -> void:
	var office := _landmark("Gmach Urzędu Telekomunikacyjnego i Telegraficznego")
	if office.size() >= 3:
		# LoD2's northern run centres on the open yard. Its southern run and the OSM
		# extension centre in the east range. The house across the south seam stays separate.
		_add_site("urzad_telekom", [office, _telekom_plan(TELEKOM_SOUTH),
				_telekom_plan(TELEKOM_SERVICE), _circle(Vector2(-964.05, 671.20), 1.0, 4)])
		sites[-1]["replaces_photo_front"] = "lod5633"
	var slab := _landmark_near(CST_NAME, Vector2(-1024, 681), 15.0)
	var tower := _landmark_near(CST_NAME, Vector2(-1021, 727), 15.0)
	if slab.size() >= 3 and tower.size() >= 3:
		_add_site("cst", [slab, tower, _telekom_plan(CST_LINK)])


func _build_urzad_telekom(site: Dictionary) -> void:
	var foot := _telekom_plan(TELEKOM_FOOT)
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	_collide(foot)
	var local := _pts(TELEKOM_FOOT)
	for i in foot.size():
		var j := (i + 1) % foot.size()
		var a := foot[i]
		var b := foot[j]
		var street := maxf(local[i].y, local[j].y) <= 0.1 or minf(local[i].x, local[j].x) >= 63.3
		_wall(a, b, _g - 1.2, _g + 9.2, _out(foot, a, b),
				TELEKOM_SANDSTONE if street else TELEKOM_WALL)
	# The little roof east of the stair shaft is lower than either of the street bars.
	var notch := _telekom_plan([53.0, -0.3, 63.4, -0.3, 63.4, 5.5, 53.0, 5.5])
	_prism(notch, _g + 9.2, _g + 12.2, TELEKOM_SANDSTONE.darkened(0.10), Color("#494c54"))
	var north := _telekom_plan([0.0, 0.0, 45.6, 0.0, 45.6, 15.7, 27.1, 15.7, 27.1, 41.1,
			11.5, 41.1, 11.5, 20.6, 9.7, 20.6, 9.7, 15.7, 0.0, 15.7])
	_prism(north, _g + 9.2, _g + 27.4, TELEKOM_WALL, Color("#494c54"))
	var setback := _telekom_plan([0.0, 7.4, 45.6, 7.4, 45.6, 15.7, 27.1, 15.7, 27.1, 41.1,
			11.5, 41.1, 11.5, 20.6, 9.7, 20.6, 9.7, 15.7, 0.0, 15.7])
	_prism(setback, _g + 27.4, _g + 33.5, TELEKOM_WALL, Color.TRANSPARENT)
	# The west end continues the lighter roof band at the seam with No. 47.
	_cap(_telekom_plan([0.0, 7.4, 9.7, 7.4, 9.7, 15.7, 0.0, 15.7]),
			_g + 33.5, Color("#8b8982"))
	_cap(setback, _g + 33.5, TELEKOM_UPPER_ROOF)
	var entry := _telekom_plan([45.6, -1.7, 53.0, -1.7, 53.0, 15.7, 45.6, 15.7])
	for i in entry.size():
		var a := entry[i]
		var b := entry[(i + 1) % entry.size()]
		_wall(a, b, _g + 9.2, _g + 33.5, _out(entry, a, b),
				TELEKOM_WALL if i == 2 else TELEKOM_SANDSTONE)
	_cap(entry, _g + 33.5, TELEKOM_ROOF)
	var east := _telekom_plan([53.0, 5.5, 63.4, 5.5, 63.4, 96.0, 47.6, 96.0,
			47.6, 15.7, 53.0, 15.7])
	_prism(east, _g + 9.2, _g + 27.4, TELEKOM_WALL, TELEKOM_ROOF)
	var old_tower := _telekom_plan([47.6, 71.0, 63.4, 71.0, 63.4, 96.0, 47.6, 96.0])
	_prism(old_tower, _g + 27.4, _g + 44.5, TELEKOM_WALL, TELEKOM_ROOF)

	var annex := _telekom_plan(TELEKOM_SERVICE)
	_collide_span(annex, _g - 1.2, _g + 4.4)
	_prism(annex, _g - 1.2, _g + 4.4, TELEKOM_WALL.darkened(0.16), TELEKOM_ROOF)

	# Large roof and yard equipment only. Heights are measured from the supporting deck.
	for part: Array in [
		[[12.1, 16.1, 26.9, 16.1, 26.9, 22.6, 12.1, 22.6], 33.5, 36.4],
		[[22.4, 26.9, 25.7, 26.9, 25.7, 31.5, 22.4, 31.5], 33.5, 35.0],
		[[47.8, 11.0, 52.7, 11.0, 52.7, 15.2, 47.8, 15.2], 33.5, 36.0],
		[[49.0, 40.5, 55.3, 40.5, 55.3, 47.8, 49.0, 47.8], 27.4, 29.6],
		[[55.5, 8.0, 58.7, 8.0, 58.7, 15.0, 55.5, 15.0], 27.4, 28.5],
		[[48.5, 75.0, 53.1, 75.0, 53.1, 81.5, 48.5, 81.5], 44.5, 46.5],
		[[48.2, 87.0, 61.9, 87.0, 61.9, 91.0, 48.2, 91.0], 44.5, 47.0],
	]:
		_prism(_telekom_plan(part[0]), _g + float(part[1]), _g + float(part[2]),
				TELEKOM_WALL.darkened(0.24), TELEKOM_UPPER_ROOF)

	# The yard machinery is a compact group of pale units near the inner east wall.
	var yard_bed := _telekom_plan([32.5, 18.7, 44.5, 18.7, 44.5, 34.4, 32.5, 34.4])
	_prism(yard_bed, _g - 0.5, _g + 0.35, TELEKOM_ROOF, TELEKOM_ROOF)
	for group: Array in [
		[36.5, 19.4, 43.8, 19.4, 43.8, 25.8, 36.5, 25.8],
		[34.4, 26.8, 42.7, 26.8, 42.7, 32.9, 34.4, 32.9],
	]:
		_prism(_telekom_plan(group), _g + 0.35, _g + 2.1, TELEKOM_ROOF, TELEKOM_WALL)

	_telekom_streets()
	_telekom_court()


func _build_cst(site: Dictionary) -> void:
	var slab: PackedVector2Array = kit_ccw(site["zone"][0])
	var tower: PackedVector2Array = _telekom_plan([-53.0, 34.2, -22.1, 34.2, -22.3, 71.0, -53.0, 71.0])
	var link := _telekom_plan(CST_LINK)
	_g = _ground_under(slab)
	_mode = M_STONE
	_collide(slab)
	_collide(tower)
	var bar := _telekom_plan([-46.8, 0.1, -7.1, 0.1, -7.1, 7.4, 0.0, 7.4, 0.0, 15.75, -46.8, 15.75])
	_prism(bar, _g - 1.2, _g + 25.0, CST_WALL, CST_DECK)
	var pier := _telekom_plan([-7.1, -1.5, 0.0, -1.5, 0.0, 7.4, -7.1, 7.4])
	_prism(pier, _g - 1.2, _g + 26.0, CST_PIER, Color("#665e60"))
	var attic := _telekom_plan([-46.65, 7.4, -0.12, 7.4, -0.12, 15.7, -46.65, 15.7])
	_prism(attic, _g + 25.0, _g + 30.4, CST_WALL, CST_UPPER_DECK)
	for bank: Array in [
		[-43.5, 2.6, -40.8, 2.6, -40.8, 5.7, -43.5, 5.7],
		[-14.1, 2.1, -8.8, 2.1, -8.8, 5.3, -14.1, 5.3],
		[-25.4, 4.0, -21.6, 4.0, -21.6, 6.7, -25.4, 6.7],
	]:
		_prism(_telekom_plan(bank), _g + 25.0, _g + 25.65, CST_SERVICE_FACE, CST_WALL.darkened(0.10))
	_prism(_telekom_plan([-15.7, 10.3, -12.8, 10.3, -12.8, 13.0, -15.7, 13.0]),
			_g + 30.4, _g + 32.2, CST_SERVICE_FACE, CST_DECK)

	_prism(link, _g + 2.8, _g + 6.0, CST_SERVICE_FACE, CST_DECK)
	_soffit(link, _g + 2.8, CST_SERVICE_FACE.darkened(0.15))
	_collide_span(link, _g + 2.8, _g + 6.0)

	_g = _ground_under(tower)
	for i in tower.size():
		var a := tower[i]
		var b := tower[(i + 1) % tower.size()]
		var wall := CST_SHAFT if i == 0 or i == 1 else CST_SERVICE_FACE
		_wall(a, b, _g - 1.2, _g + 73.0, _out(tower, a, b), wall)
	_cap(tower, _g + 73.0, CST_DECK)
	var service_roof := _telekom_plan([-46.8, 39.2, -26.1, 39.2, -26.1, 65.6, -46.8, 65.6])
	_prism(service_roof, _g + 73.0, _g + 78.0, CST_SERVICE_FACE, CST_DECK)
	var points: Array[Vector3] = []
	for at: Vector2 in [_telekom_point(-46.0, 40.0), _telekom_point(-26.9, 64.8)]:
		points.append(Vector3(at.x, _g + 78.27, at.y))
	aviation.append_array(points)
	kit_aviation(points, 0.56)
	_cst_tower_fronts(tower)
	_g = _ground_under(slab)
	_cst_slab_fronts()


## The three planes on Nowogrodzka separate the eleven-bay run, stair shaft, and corner pair.
func _telekom_streets() -> void:
	var w := kit_front_out(_telekom_point(0, 0), _telekom_point(45.6, 0), -TELEKOM_IN)
	kit_night("public_dark")
	var cols := kit_rhythm(0.55, w - 0.55, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	kit_casements(cols, [_g + 10.35, _g + 16.02, _g + 21.65], 3.54, 1.24,
			TELEKOM_FRAME, TELEKOM_GLASS, Bars.GRID, false)
	kit_casements(cols, [_g + 2.1, _g + 5.63], 2.15, 1.02,
			TELEKOM_FRAME, TELEKOM_GLASS.darkened(0.21), Bars.NONE, false)
	kit_shade(0.12, w - 0.12, _g + 9.21, 0.24, TELEKOM_SANDSTONE)
	kit_shade(0.12, w - 0.12, _g + 27.36, 0.31, TELEKOM_WALL)
	kit_shade(0.12, w - 0.12, _g + 1.29, 0.23, TELEKOM_SANDSTONE)
	kit_shade(0.12, w - 0.12, _g + 15.34, 0.21, TELEKOM_WALL)
	kit_shade(0.12, w - 0.12, _g + 21.02, 0.21, TELEKOM_WALL)

	w = kit_front_out(_telekom_point(0, 7.4), _telekom_point(45.6, 7.4), -TELEKOM_IN)
	kit_night("public_dark")
	kit_casements(kit_rhythm(0.55, w - 0.55, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]),
			[_g + 28.3], 3.42, 1.14, TELEKOM_FRAME, TELEKOM_GLASS, Bars.NONE, false)
	kit_shade(0.12, w - 0.12, _g + 33.46, 0.27, TELEKOM_WALL)

	w = kit_front_out(_telekom_point(45.6, -1.7), _telekom_point(53.0, -1.7), -TELEKOM_IN)
	kit_night("public_dark")
	kit_curtain(1.06, w - 1.03, _g + 8.55, _g + 32.72, 0.89, 2.46,
			TELEKOM_GLASS.darkened(0.25), TELEKOM_SANDSTONE.darkened(0.25), TELEKOM_FRAME)
	kit_face(0.09)
	kit_lesenes(0.85, w - 0.82, _g + 8.35, _g + 32.9, 7, TELEKOM_SANDSTONE.lightened(0.19), 0.24)
	kit_face(0.0)
	_telekom_eagle(w * 0.5)

	w = kit_front_out(_telekom_point(53.0, 5.5), _telekom_point(63.4, 5.5), -TELEKOM_IN)
	kit_night("public_dark")
	kit_casements(kit_rhythm(0.38, w - 0.38, [1.1, 1.1]),
			[_g + 12.66, _g + 17.15, _g + 21.65], 3.4, 1.24, TELEKOM_FRAME, TELEKOM_GLASS, Bars.TEE, false)

	w = kit_front_out(_telekom_point(53.0, -0.3), _telekom_point(63.4, -0.3), -TELEKOM_IN)
	kit_night("public_dark")
	kit_gateway(w * 0.64, _g + 0.13, 4.18, 1.5, TELEKOM_SANDSTONE.darkened(0.23), false)
	kit_face(0.09)
	kit_casement(w * 0.64, _g + 0.25, 3.76, 1.23, TELEKOM_FRAME, TELEKOM_GLASS.darkened(0.42), Bars.TEE, false)
	kit_face(0.0)
	kit_casements([w * 0.23], [_g + 1.32, _g + 2.85], 1.02, 1.32,
			TELEKOM_FRAME, TELEKOM_GLASS.darkened(0.18), Bars.NONE, false)
	kit_shade(0.12, w - 0.12, _g + 8.51, 0.22, TELEKOM_SANDSTONE)
	kit_shade(0.12, w - 0.12, _g + 6.71, 0.16, TELEKOM_SANDSTONE)
	kit_shade(0.12, w - 0.12, _g + 5.02, 0.16, TELEKOM_SANDSTONE)
	_telekom_inscription("TELEFON MIĘDZYMIASTOWY", w, _g + 7.99)
	_telekom_inscription("TELEGRAF RADJOTELEGRAF", w, _g + 6.28)

	w = kit_front_out(_telekom_point(63.4, 5.5), _telekom_point(63.4, 71.0), TELEKOM_ALONG)
	kit_night("public_dark")
	var rhythm := [1.15, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.15]
	cols = kit_rhythm(0.22, w - 0.22, rhythm)
	kit_casements(cols, [_g + 10.35, _g + 16.02, _g + 21.65], 3.59, 1.28,
			TELEKOM_FRAME, TELEKOM_GLASS, Bars.TEE, false)
	kit_casements(cols, [_g + 1.96, _g + 5.25], 1.68, 1.32,
			TELEKOM_FRAME, TELEKOM_GLASS.darkened(0.25), Bars.NONE, false, Color.TRANSPARENT, [Vector2i(10, 0)])
	kit_gateway(cols[10], _g + 0.12, 3.71, 0.92, TELEKOM_SANDSTONE.darkened(0.19), false)
	kit_shade(0.08, w - 0.08, _g + 9.2, 0.28, TELEKOM_SANDSTONE)
	kit_shade(0.08, w - 0.08, _g + 27.38, 0.28, TELEKOM_WALL)
	kit_shade(0.08, w - 0.08, _g + 4.43, 0.24, TELEKOM_SANDSTONE)
	kit_shade(0.08, cols[10] - 1.25, _g + 1.33, 0.17, TELEKOM_SANDSTONE)
	kit_shade(cols[10] + 1.25, w - 0.08, _g + 1.33, 0.17, TELEKOM_SANDSTONE)
	kit_shade(0.08, w - 0.08, _g + 15.32, 0.19, TELEKOM_WALL)
	kit_shade(0.08, w - 0.08, _g + 20.98, 0.19, TELEKOM_WALL)

	w = kit_front_out(_telekom_point(63.4, 71.0), _telekom_point(63.4, 96.0), TELEKOM_ALONG)
	kit_night("public_dark")
	cols = kit_rhythm(0.4, w - 0.4, [1, 1.15, 1.15, 1])
	kit_casements(cols, [_g + 1.96, _g + 5.25], 1.68, 1.32,
			TELEKOM_FRAME, TELEKOM_GLASS.darkened(0.24), Bars.NONE, false)
	kit_casements(cols, [_g + 10.35, _g + 16.02, _g + 21.65, _g + 27.8, _g + 33.05, _g + 38.3],
			3.58, 1.52, TELEKOM_FRAME, TELEKOM_GLASS, Bars.NONE, false)
	kit_shade(0.05, w - 0.05, _g + 44.4, 0.29, TELEKOM_WALL)

	w = kit_front_out(_telekom_point(47.6, 96.0), _telekom_point(63.4, 96.0), TELEKOM_IN)
	kit_night("public_dark")
	cols = kit_rhythm(0.48, w - 0.48, [1.05, 1, 1, 1.05])
	kit_casements(cols, [_g + 27.8, _g + 33.05, _g + 38.3], 3.58, 1.25,
			TELEKOM_FRAME, TELEKOM_GLASS, Bars.NONE, false)
	kit_shade(0.06, w - 0.06, _g + 44.4, 0.29, TELEKOM_WALL)


## Unlit metal letters on the sandstone lintel. Rectangles combine contiguous font pixels.
func _telekom_inscription(line: String, w: float, top: float) -> void:
	var dx := (w - 1.04) / float(PixelFont.width(line))
	var dy := 0.105
	var u := 0.52
	for letter in line:
		var pixels := PixelFont.pixels(letter)
		while not pixels.is_empty():
			var p := pixels[0]
			var right := p.x + 1
			var bottom := p.y + 1
			while pixels.has(Vector2i(right, p.y)):
				right += 1
			while range(p.x, right).all(func(x: int) -> bool: return pixels.has(Vector2i(x, bottom))):
				bottom += 1
			_kquad(u + dx * p.x, u + dx * right, top - dy * bottom, top - dy * p.y,
					0.10, TELEKOM_LETTERS)
			for y in range(p.y, bottom):
				for x in range(p.x, right):
					pixels.erase(Vector2i(x, y))
		u += dx * (PixelFont.char_width(letter) + PixelFont.GAP)


func _telekom_eagle(u: float) -> void:
	var base := _g + 4.75
	_kquad(u - 1.26, u + 1.26, base - 0.16, base + 2.13, 0.05, TELEKOM_SANDSTONE.lightened(0.20))
	_kquad(u - 1.16, u + 1.16, base - 0.06, base + 2.03, 0.08, TELEKOM_SANDSTONE.darkened(0.18))
	var bronze := TELEKOM_LETTERS.darkened(0.08)
	for side: float in [-1.0, 1.0]:
		_ktri(u, base + 1.01, u + side * 0.93, base + 1.66, u + side * 0.78, base + 0.96, 0.12, bronze)
		_ktri(u, base + 1.01, u + side * 0.78, base + 0.96, u + side * 0.51, base + 0.67, 0.12, bronze)
		_ktri(u, base + 0.76, u + side * 0.33, base + 0.28, u, base + 0.38, 0.12, bronze)
	_kquad(u - 0.18, u + 0.18, base + 0.8, base + 1.47, 0.15, bronze)
	_ktri(u - 0.16, base + 1.38, u - 0.08, base + 1.75, u + 0.19, base + 1.53, 0.15, bronze)


func _telekom_court() -> void:
	for face: Array in [
		[Vector2(11.5, 41.1), Vector2(27.1, 41.1), TELEKOM_IN, 2, 33.5],
		[Vector2(27.1, 41.1), Vector2(27.1, 15.7), TELEKOM_ALONG, 5, 33.5],
		[Vector2(11.5, 20.6), Vector2(11.5, 41.1), -TELEKOM_ALONG, 4, 33.5],
		[Vector2(27.1, 15.7), Vector2(47.6, 15.7), TELEKOM_IN, 5, 33.5],
		[Vector2(47.6, 15.7), Vector2(47.6, 71.0), -TELEKOM_ALONG, 12, 27.4],
	]:
		var a: Vector2 = face[0]
		var b: Vector2 = face[1]
		var w := kit_front_out(_telekom_point(a.x, a.y), _telekom_point(b.x, b.y), face[2])
		kit_night("public_dark")
		var rows := [_g + 1.55, _g + 5.72, _g + 10.5, _g + 16.13, _g + 21.88]
		if float(face[4]) > 30.0:
			rows.append(_g + 28.24)
		kit_panes(_spread(0.5, w - 0.5, face[3]), rows, 2.12, 2.64, TELEKOM_GLASS)
	var w := kit_front_out(_telekom_point(47.6, 71), _telekom_point(47.6, 96), -TELEKOM_ALONG)
	kit_night("public_dark")
	kit_panes(_spread(0.42, w - 0.42, 4), [_g + 10.5, _g + 16.13, _g + 21.88,
			_g + 28.05, _g + 33.15, _g + 38.35], 2.52, 3.37, TELEKOM_GLASS)


func _cst_slab_fronts() -> void:
	var w := kit_front_out(_telekom_point(-46.8, 0.1), _telekom_point(-7.1, 0.1), -TELEKOM_IN)
	kit_night("office_rows")
	# The eastern blank group is built as the separate red pier, with its own setback.
	var glazed := []
	glazed.resize(38)
	glazed.fill(1.0)
	glazed[37] = -0.5
	var cols := kit_rhythm(0.25, w - 0.25, glazed)
	var step := cols[1] - cols[0]
	kit_curtain(cols[0] - step * 0.5, cols[-1] + step * 0.5, _g + 1.05, _g + 24.55,
			step, 23.5 / 7.0, CST_GLASS, Color("#9ba9b3"), CST_FRAME.darkened(0.08))
	kit_shade(0.14, w - 0.14, _g + 24.95, 0.28, CST_WALL)
	kit_shade(0.14, w - 0.14, _g + 0.99, 0.19, CST_WALL)

	w = kit_front_out(_telekom_point(-46.65, 7.4), _telekom_point(-0.12, 7.4), -TELEKOM_IN)
	kit_night("office_rows")
	for band: Vector2 in [Vector2(1.0, 6.9), Vector2(8.75, 20.5), Vector2(22.2, 37.0), Vector2(38.55, 44.65)]:
		kit_ribbon(band.x, band.y, _g + 26.08, 2.54, 1.02, CST_FRAME, CST_GLASS.darkened(0.13))

	w = kit_front_out(_telekom_point(-46.8, 15.75), _telekom_point(0, 15.75), TELEKOM_IN)
	kit_night("office_rows")
	kit_curtain(0.62, w - 0.64, _g + 1.03, _g + 24.8, 60.0, 3.4,
			CST_GLASS.darkened(0.26), Color("#697582"), CST_FRAME.darkened(0.27))
	kit_face(0.09)
	kit_lesenes(0.78, w - 0.81, _g + 0.62, _g + 29.98, 37, CST_FRAME, 0.23)
	kit_face(0.0)
	w = kit_front_out(_telekom_point(-46.65, 15.7), _telekom_point(-0.12, 15.7), TELEKOM_IN)
	kit_night("office_rows")
	kit_curtain(0.65, w - 0.65, _g + 25.65, _g + 29.92, 62.0, 4.2,
			CST_GLASS.darkened(0.24), Color("#697582"), CST_FRAME.darkened(0.27))


## Profiled panes on the tall panel shaft, one quad per upper opening.
func _cst_tower_fronts(tower: PackedVector2Array) -> void:
	var rows := []
	for floor in range(2, 21):
		rows.append(_g + floor * 3.42 + 0.53)
	for i in tower.size():
		var a := tower[i]
		var b := tower[(i + 1) % tower.size()]
		var w := kit_front_out(a, b, _out(tower, a, b))
		kit_night("office_rows")
		if i < 2:
			var cols := kit_rhythm(0.28, w - 0.28, [-0.8, 1, 1, 1, 1, 1, 1, 1, 1, -0.55])
			kit_panes(cols, rows, 2.38, 1.98, CST_GLASS.darkened(0.2))
			var base := kit_rhythm(0.28, w - 0.28, [-1, 1, 1, 1, 1, -1])
			kit_casements(base, [_g + 4.25], 1.81, 1.42, CST_FRAME.darkened(0.34),
					CST_GLASS.darkened(0.17), Bars.NONE, false)
			if i == 0:
				kit_gateway(w * 0.63, _g + 0.12, 3.38, 2.04, CST_SHAFT.darkened(0.26), false)
				kit_lobby(w * 0.63 - 1.75, w * 0.63 + 1.75, 3.24, Color("#bba284"))
			else:
				kit_casements(base, [_g + 0.96], 2.02, 1.4, CST_FRAME.darkened(0.34),
						CST_GLASS.darkened(0.19), Bars.NONE, false)
			kit_shade(0.12, w - 0.12, _g + 7.06, 0.23, CST_SHAFT)
		else:
			var strip := kit_rhythm(0.22, w - 0.22, [-0.55, 1, 1, -4.8] if i == 2 else [-4.8, 1, 1, -0.55])
			kit_panes(strip, rows, 1.62, 2.08, CST_GLASS.darkened(0.31))


# --- Dom Katolicki Roma, Nowogrodzka 49 -----------------------------------------------------

const ROMA_ORIGIN := Vector2(-1148.0, 715.2)
const ROMA_AXIS := Vector2(0.943446, -0.331526)
const ROMA_WALL := Color("#d4c9b1")
const ROMA_BASE := Color("#986e5f")
const ROMA_FRAME := Color("#53483e")
const ROMA_GLASS := Color("#6d7981")
const ROMA_ZINC := Color("#aeb7bf")
const ROMA_AUDITORIUM_ROOF := Color("#737e8b")
const ROMA_STAGE_ROOF := Color("#60656c")
## First vertices of the attached west wing, auditorium and south range.
const ROMA_REAR_PARTS := [Vector2(-1138.7, 741.9), Vector2(-1097.4, 713.9), Vector2(-1123.7, 783.5)]


## Register with the other tappable sites, ahead of the photo fronts and street blocks.
func _find_dom_katolicki_roma() -> void:
	var front := _landmark('Dom Katolicki "Roma"')
	if front.size() < 3:
		return
	var zone: Array = [front]
	for bld: Dictionary in data["buildings"]:
		var flat: Array = bld["p"]
		if flat.size() >= 6 and Vector2(flat[0], flat[1]) in ROMA_REAR_PARTS:
			zone.append(_pts(flat))
	if zone.size() != 4:
		return
	_add_site("dom_katolicki_roma", zone)
	sites[-1]["replaces_photo_fronts"] = ["lod4810", "lod4811"]


func _build_dom_katolicki_roma(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(ROMA_ORIGIN, ROMA_ORIGIN + ROMA_AXIS)
	var front := _lpoly([[0.0, 0.0], [23.0, 0.0], [23.0, -1.2], [33.5, -1.2],
		[33.5, 0.0], [45.1, 0.0], [45.1, -1.1], [55.5, -1.1], [55.5, 0.0],
		[60.6, 0.0], [60.6, 15.55], [18.95, 15.55], [18.95, 19.35],
		[16.8, 21.55], [0.0, 21.55]])
	_prism(front, _g - 0.8, _g + 21.4, ROMA_WALL, Color.TRANSPARENT)
	_frustum(front, _g + 21.4, _lpoly([[7.5, 7.7], [23.0, 7.7], [23.0, 7.3], [33.5, 7.3],
		[33.5, 7.7], [45.1, 7.7], [45.1, 7.3], [53.3, 7.3], [53.3, 7.7],
		[53.65, 7.7], [53.65, 8.05], [11.0, 8.05], [10.2, 11.4],
		[8.2, 13.9], [7.5, 13.9]]), _g + 24.1, ROMA_ZINC, ROMA_ZINC)
	var west := _lrect(Rect2(0.0, 21.55, 15.35, 34.35))
	_prism(west, _g - 0.8, _g + 15.6, ROMA_WALL, Color.TRANSPARENT)
	_hip(7.675, 38.725, 7.675, 17.175, _g + 15.6, 3.1, ROMA_ZINC.darkened(0.06))
	var link := _lrect(Rect2(15.32, 49.05, 12.05, 7.03))
	_prism(link, _g - 0.8, _g + 13.9, ROMA_WALL.darkened(0.08), ROMA_STAGE_ROOF)
	var back := _lpoly([[0.2, 55.88], [27.37, 55.88], [27.37, 46.1],
		[51.6, 46.9], [51.6, 49.15], [57.8, 49.15], [57.8, 60.0], [72.6, 60.0],
		[72.6, 73.35], [60.1, 73.35], [60.1, 75.45], [51.7, 75.45],
		[51.7, 73.2], [21.5, 72.85], [21.5, 75.05], [13.2, 74.85], [13.2, 72.65],
		[0.2, 72.45]])
	_prism(back, _g - 0.8, _g + 22.6, ROMA_WALL.darkened(0.045), ROMA_STAGE_ROOF)
	var fly_tower := _lrect(Rect2(27.65, 47.15, 23.7, 18.9))
	_prism(fly_tower, _g + 22.6, _g + 29.9, ROMA_WALL.lightened(0.09), ROMA_STAGE_ROOF.darkened(0.06))
	_roma_auditorium()
	for ring: PackedVector2Array in [front, west, link, back]:
		_collide(ring)
	_roma_nowogrodzka(front)
	_roma_side_streets(front, west, back, fly_tower)
	for edge: Array in [[front, 10, 21.4], [west, 1, 15.6], [back, 7, 22.6]]:
		var ring: PackedVector2Array = edge[0]
		var i: int = edge[1]
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark")
		var rows := [_g + 5.65, _g + 9.75, _g + 13.85]
		if float(edge[2]) > 19.0:
			rows.append(_g + 18.55)
		kit_panes(_spread(0.45, width - 0.45, maxi(2, roundi(width / 3.8))), rows, 0.88, 1.47, ROMA_GLASS)


## The rounded auditorium's zinc slopes lift to a narrower, angular roof above the seating.
func _roma_auditorium() -> void:
	var hall := _lpoly([[30.75, 15.5], [48.2, 15.5], [48.3, 19.5], [51.2, 21.0],
		[53.5, 27.0], [54.95, 33.0], [55.25, 38.4], [54.4, 42.1], [51.55, 46.12],
		[27.5, 46.12], [25.35, 42.0], [24.0, 35.6], [24.45, 29.7],
		[26.1, 24.15], [28.5, 21.0], [30.75, 19.25]])
	_prism(hall, _g - 0.8, _g + 16.2, ROMA_WALL.darkened(0.055), Color.TRANSPARENT)
	# Scale the roof ring so the flank facets retain the order of the drum's wall edges.
	var shoulder := PackedVector2Array()
	var centre := _w(39.7, 33.25)
	for p: Vector2 in hall:
		shoulder.append(centre.lerp(p, 0.72))
	_frustum(hall, _g + 16.2, shoulder, _g + 20.4, ROMA_AUDITORIUM_ROOF, ROMA_AUDITORIUM_ROOF)
	var crest := ROMA_ZINC.darkened(0.12)
	_hip(39.6, 33.6, 6.1, 9.6, _g + 20.4, 3.0, crest)
	_hip(39.8, 32.1, 9.6, 4.7, _g + 20.4, 2.65, crest)
	_collide(hall)


## The front sash follows the wall steps. The projecting theatre bay carries the night entrance.
func _roma_nowogrodzka(front: PackedVector2Array) -> void:
	var segments := {
		0: [1.2, 1, 1, 1, 1, 1, 0.92],
		2: [1.2, 1.1, 1.2],
		4: [1, 1, 1, 1],
		6: [1.15, -0.35, 1.45, -0.35, 1.15],
		8: [1, 0.88],
	}
	var g := _g
	var trim := Color("#b1a494")
	for i: int in segments:
		var a := front[i]
		var b := front[i + 1]
		var width := kit_front_out(a, b, _out(front, a, b))
		kit_night("public_dark")
		var rhythm: Array = segments[i].duplicate()
		rhythm.reverse()
		var axes := kit_rhythm(0.28, width - 0.28, rhythm)
		if i == 6:
			var door: float = axes[1]
			_roma_entrance(door)
			kit_ledge(0.04, door - 1.85, g - 0.18, 1.00, ROMA_BASE, 0.09)
			kit_ledge(door + 1.85, width - 0.04, g - 0.18, 1.00, ROMA_BASE, 0.09)
		else:
			kit_ledge(0.04, width - 0.04, g - 0.18, 1.00, ROMA_BASE, 0.09)
		kit_ledge(0.05, width - 0.05, g + 17.98, 0.20, trim, 0.20)
		kit_shade(0.06, width - 0.06, g + 17.95, 0.29, ROMA_WALL)
		kit_shade(0.06, width - 0.06, g + 21.22, 0.21, ROMA_WALL)
		for j in axes.size():
			var u: float = axes[j]
			var projection := i in [2, 6]
			kit_casements([u], [g + 5.81, g + 9.63, g + 13.43], 2.14, 0.62, ROMA_FRAME,
					ROMA_GLASS, Bars.THIRDS if projection else Bars.MULLION, projection,
					trim if projection else Color.TRANSPARENT)
			kit_casement(u, g + 18.68, 1.28, 0.47, ROMA_FRAME, ROMA_GLASS, Bars.MULLION, false)
			if i == 6:
				if j != 1:
					kit_shopfront(u, g + 0.92, g + 4.06, 1.23, ROMA_FRAME,
							ROMA_GLASS.darkened(0.12), ROMA_FRAME)
				continue
			if j == axes.size() - 1 and i in [0, 2, 4]:
				kit_shopfront(u, g + 0.91, g + 4.12, 0.91, ROMA_FRAME, ROMA_GLASS, ROMA_BASE)
			else:
				kit_casement(u, g + 1.53, 2.45, 0.67, ROMA_FRAME, ROMA_GLASS, Bars.TEE, true)


func _roma_entrance(u: float) -> void:
	var g := _g
	# Only this stone panel receives the flood code. The rest of the complex uses ordinary stone.
	kit_face(0.044)
	kit_flood(FLOOD_CREAM)
	kit_wall(u - 1.79, u + 1.79, g + 0.10, g + 5.28, ROMA_WALL)
	_flood = false
	kit_gateway(u, g + 0.12, 3.62, 1.42, ROMA_BASE.darkened(0.16), false)
	kit_lobby(u - 1.27, u + 1.27, 3.12, Color("#988367"), true)
	kit_face(0.174)
	kit_lesenes(u - 1.29, u + 1.29, g + 0.14, g + 3.13, 4, ROMA_FRAME, 0.09)
	kit_face(0.044)
	kit_ledge(u - 1.33, u + 1.33, g + 3.79, 0.85, ROMA_FRAME, 0.07)
	kit_face(0.126)
	kit_letters("RAMA", u, g + 3.90, 0.62, Color("#f1d8a8"), M_LAMP)
	kit_face(0.044)
	kit_crown_band(g + 20.56, g + 20.70, Color("#b7a282"), u - 1.88, u + 1.88)
	for side: float in [-1.0, 1.0]:
		var x := u + side * 1.57
		kit_edge_line(Vector2(x, g + 1.02), Vector2(x, g + 4.92), Color("#d6a161"), 0.12)
	kit_face(0.0)


func _roma_side_streets(front: PackedVector2Array, west: PackedVector2Array, back: PackedVector2Array,
		fly_tower: PackedVector2Array) -> void:
	var g := _g
	_roma_range(front, 14, [1.1, 1, 1, 1, 1.1], [2.0, 5.85, 9.72, 13.59, 18.42], 21.4)
	_roma_range(west, 3, [1, 1, 1, 1, -0.45, 1, 1, 1, 1, 1], [2.05, 6.15, 10.25], 15.6)
	_roma_range(back, 16, [1, 1, 1], [1.55, 5.66, 9.68, 13.70, 17.72], 22.6, Bars.NONE)
	_roma_range(back, 12, [1, 1, 1, 1, 1, 1, 1, 1, 1], [1.55, 5.66, 9.68, 13.70, 17.72], 22.6, Bars.NONE)
	_roma_range(back, 8, [1, 1, 1, 1], [1.55, 5.66, 9.68, 13.70, 17.72], 22.6, Bars.NONE)
	for i in fly_tower.size():
		var a := fly_tower[i]
		var b := fly_tower[(i + 1) % fly_tower.size()]
		var width := kit_front_out(a, b, _out(fly_tower, a, b))
		kit_night("public_dark")
		kit_ribbon(0.43, width - 0.43, g + 27.31, 1.43, 2.15, ROMA_WALL.lightened(0.09), ROMA_GLASS)
		kit_shade(0.3, width - 0.3, g + 29.71, 0.22, ROMA_WALL)


func _roma_range(ring: PackedVector2Array, i: int, rhythm: Array, levels: Array, eave: float,
		bars := Bars.MULLION) -> void:
	var a := ring[i]
	var b := ring[(i + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	var g := _g
	kit_night("public_dark")
	var bays := kit_rhythm(0.28, width - 0.28, rhythm)
	for row: float in levels:
		var h := 1.33 if row > 17.0 else 1.93
		kit_casements(bays, [g + row], h, 0.54, ROMA_FRAME, ROMA_GLASS, bars, false)
	kit_ledge(0.05, width - 0.05, g - 0.18, 1.00, ROMA_BASE, 0.10)
	kit_shade(0.1, width - 0.1, g + eave - 0.15, 0.24, ROMA_WALL)
# --- Saski Park, Królewska 14 ----------------------------------------------------------------

const SASKI_PARK_STONE := Color("#c7cac6")
const SASKI_PARK_GLASS := Color("#77928e")
const SASKI_PARK_FRAME := Color("#454f54")
const SASKI_PARK_VISION := Color("#789892")
const SASKI_PARK_ROOF := Color("#a29a91")
const SASKI_PARK_PLANT := Color("#777e7e")


## GUGiK joins Saski Park to its northwest neighbour, Saski Point. Cut only the Park
## triangles at the foundation so the common run still draws Point beyond the diagonal seam.
func _find_saski_park() -> void:
	var outline := _landmark("Saski Park")
	if outline.size() < 3:
		return
	_add_site("saski_park", [outline])
	sites[-1]["replaces_photo_front"] = "b2778"
	var cut := _largest(Geometry2D.offset_polygon(outline, 0.65, Geometry2D.JOIN_MITER))
	lod2_tops.append([cut, -5.0, Vector2(-1280.0, -480.0)])


## The curve and the stone head share a main roof level. The head's upper floor is recessed.
func _build_saski_park(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var body := PackedVector2Array([
		outline[0], outline[1], outline[2], outline[3], outline[5], outline[7],
		outline[9], outline[11], outline[13], outline[15], outline[18], outline[22],
		outline[26], outline[30], outline[33], outline[36], outline[39], outline[42],
		outline[46], outline[49], outline[52], outline[54]])
	var base := kit_ccw(_largest(Geometry2D.offset_polygon(body, -0.85, Geometry2D.JOIN_MITER)))
	_prism(base, _g - 2.0, _g + 6.4, SASKI_PARK_GLASS.darkened(0.22), SASKI_PARK_ROOF)
	# The convex west wall steps back above the low service roof and rejoins the end blocks.
	for i in range(11, 19):
		var z := body[i].y
		var setback := smoothstep(-499.0, -481.0, z) * (1.0 - smoothstep(-458.0, -442.0, z))
		body[i].x += 4.4 * setback
	_soffit(kit_ccw(body), _g + 6.4, SASKI_PARK_GLASS.darkened(0.22))
	for i in body.size():
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var street_glass := i >= 3 and i <= 9
		_wall(a, b, _g + 6.4, _g + 27.6, _out(body, a, b),
				SASKI_PARK_GLASS if street_glass else SASKI_PARK_STONE)
	_cap(kit_ccw(body), _g + 27.6, SASKI_PARK_ROOF)
	kit_front(outline[54], outline[0])
	var setback_floor := _rect(8.5, 15.8, 6.7, 13.3)
	var head_plant := _rect(5.9, 16.2, 3.3, 8.0)
	_lbox(8.5, 15.8, 6.7, 13.3, _g + 27.6, _g + 31.6, SASKI_PARK_GLASS, M_STONE, SASKI_PARK_PLANT)
	_lbox(5.9, 16.2, 3.3, 8.0, _g + 31.6, _g + 34.2, SASKI_PARK_STONE, M_STONE, SASKI_PARK_PLANT)
	kit_front(outline[18], outline[15])
	_lbox(4.0, -5.3, 1.8, 4.2, _g + 27.6, _g + 29.5, SASKI_PARK_STONE, M_STONE, SASKI_PARK_PLANT)
	_lbox(25.8, -46.7, 2.4, 3.0, _g + 27.6, _g + 29.7, SASKI_PARK_STONE, M_STONE, SASKI_PARK_PLANT)
	_saski_park_floors(body)
	_saski_park_entries(base)
	_saski_park_crown(setback_floor, head_plant)
	_collide(base)


## Tall plaza glazing meets the head's five limestone-separated ribbons.
func _saski_park_floors(body: PackedVector2Array) -> void:
	# The corner's opaque advertisement occupies the southern end of the longest arc chord.
	var arc_bays := [[5], [5], [3], [5], [4], [6, -2], [3, 5]]
	var head_bays := {0: [5, -0.7, 6], 1: [5, -0.7, 2], 19: [2], 20: [4]}
	for i in body.size():
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var w := kit_front_out(a, b, _out(body, a, b))
		kit_night("office_rows", 27.6)
		if i >= 3 and i <= 9:
			var groups: Array = arc_bays[i - 3]
			var n := 0.0
			for group: float in groups:
				n += absf(group)
			var module := (w - 0.14) / n
			var centres := kit_rhythm(0.07, w - 0.07, groups)
			var slot := 0
			for group: float in groups:
				if group < 0:
					continue
				var u := centres[slot]
				slot += 1
				var half := group * module * 0.5 - 0.03
				kit_curtain(u - half, u + half, _g + 6.52, _g + 27.39, module, 3.48,
						SASKI_PARK_VISION, SASKI_PARK_GLASS, SASKI_PARK_STONE.darkened(0.20))
			kit_face(0.10)
			var shade_end := w - 0.06
			if i == 8:
				shade_end -= 2.0 * module
				kit_lesenes(shade_end + 0.13, w - 0.13, _g + 16.0, _g + 26.7,
						1, SASKI_PARK_STONE, w - shade_end - 0.26)
			for row in range(1, 6):
				kit_shade(0.06, shade_end, _g + 6.52 + 3.478 * row + 0.28, 0.27,
						SASKI_PARK_STONE.lightened(0.25))
		elif head_bays.has(i):
			var groups: Array = head_bays[i]
			var n := 0.0
			for group: float in groups:
				n += absf(group)
			var module := (w - 0.8) / n
			var centres := kit_rhythm(0.4, w - 0.4, groups)
			var slot := 0
			for group: float in groups:
				if group < 0:
					continue
				var u := centres[slot]
				slot += 1
				var half := group * module * 0.5 - 0.08
				for row in 5:
					kit_ribbon(u - half, u + half, _g + 7.65 + row * 3.76, 1.80, module,
							SASKI_PARK_FRAME, SASKI_PARK_VISION)
		elif i >= 10 and i <= 17:
			for row in 5:
				kit_ribbon(0.22, w - 0.22, _g + 7.50 + row * 3.77, 1.42, 1.64,
						SASKI_PARK_FRAME, SASKI_PARK_VISION.darkened(0.10))


func _saski_park_entries(base: PackedVector2Array) -> void:
	# Offices continue down to the forecourt behind a taller glass ground level.
	for i: int in [0, 2, 3, 4, 5, 6, 7, 8, 21]:
		var a := base[i]
		var b := base[(i + 1) % base.size()]
		var w := kit_front_out(a, b, _out(base, a, b))
		kit_night("office_rows", 27.6)
		var n := 5 if i in [0, 8, 21] else 3
		kit_curtain(0.12, w - 0.12, _g + 0.18, _g + 6.23, (w - 0.24) / n, 3.03,
				SASKI_PARK_VISION, SASKI_PARK_FRAME, SASKI_PARK_GLASS)
		if i in [0, 5]:
			kit_lobby(w * 0.35, w * 0.65, 3.72, Color("#b9a889"))
			kit_face(0.12)
			kit_canopy(w * 0.5, _g + 3.87, w * 0.38, 0.8, SASKI_PARK_STONE, SASKI_PARK_GLASS)


func _saski_park_crown(floor: PackedVector2Array, plant: PackedVector2Array) -> void:
	for i: int in [1, 2, 3]:
		var a := floor[i]
		var b := floor[(i + 1) % floor.size()]
		var w := kit_front_out(a, b, _out(floor, a, b))
		kit_night("office_rows", 31.6)
		kit_ribbon(0.35, w - 0.35, _g + 28.23, 2.53, 1.55, SASKI_PARK_FRAME, SASKI_PARK_VISION)
	var a := plant[2]
	var b := plant[3]
	var w := kit_front_out(a, b, _out(plant, a, b))
	var word := "S BANK"
	var pixel := 0.22
	var left := (w - PixelFont.width(word) * pixel) * 0.5
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
		var y := _g + 34.02 - row * pixel
		var ink := Color("#f68277") if x < 6 else Color("#a1d0a0")
		_kquad(left + x * pixel, left + (x + 1) * pixel, y - pixel, y, 0.16, ink, M_LAMP))


# --- Ministerstwo Nauki (docs/landmarks/specs/min_nauki.md) -----------------------------------

const MIN_NAUKI_ORIGIN := Vector2(-306.0, 675.7)
const MIN_NAUKI_AXIS := Vector2(0.9589, -0.2838)
const MIN_NAUKI_LOD2 := Vector2(-256.921, 678.172)
const MIN_NAUKI_WALL := Color("#c6baa5")
const MIN_NAUKI_DECK := Color("#777577")
const MIN_NAUKI_CHANNEL := Color("#50535b")
const MIN_NAUKI_PLANT := Color("#b0adb0")
const MIN_NAUKI_ACCENT := Color("#a18a6b")
const MIN_NAUKI_FRAME := Color("#e9e7dc")
const MIN_NAUKI_GLASS := Color("#65727b")


func _find_min_nauki() -> void:
	var outline := _landmark("Ministerstwo Nauki i Szkolnictwa Wyższego")
	if outline.size() < 3:
		return
	# LoD2 tests the centre of the run's bounds, which falls in the open U.
	_add_site("min_nauki", [outline, _square(MIN_NAUKI_LOD2, 0.5)])


func _build_min_nauki(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(MIN_NAUKI_ORIGIN, MIN_NAUKI_ORIGIN + MIN_NAUKI_AXIS)
	var shell := _lpoly([[0.0, 0.0], [16.4, 0.0], [16.4, -0.8], [75.7, -0.8],
		[75.7, 0.0], [92.0, 0.0], [92.0, 32.5], [78.2, 32.5], [78.2, 12.8],
		[56.0, 12.8], [56.0, 15.7], [35.9, 15.7], [35.9, 12.8], [14.2, 12.8],
		[14.2, 32.5], [0.0, 32.5]])
	var deck := _g + 25.7
	_prism(shell, _g - 0.9, deck, MIN_NAUKI_WALL, MIN_NAUKI_DECK)
	_collide(shell)
	pocket_rings.append(shell)

	# The sandstone and ochre roof of the entrance projects into the open forecourt.
	_lbox(46.0, 17.1, 10.0, 1.5, _g + 4.15, _g + 4.6,
			MIN_NAUKI_WALL, M_STONE, MIN_NAUKI_ACCENT)
	# Pale continuous rims follow the dark channel around the two wing corners.
	var channel := _lpoly([[5.65, 1.7], [86.55, 1.7], [86.55, 30.2], [83.45, 30.2],
		[83.45, 6.8], [8.75, 6.8], [8.75, 30.2], [5.65, 30.2]])
	var outer_rim := _lpoly([[5.65, 1.7], [86.55, 1.7], [86.55, 30.2], [86.03, 30.2],
		[86.03, 2.22], [6.17, 2.22], [6.17, 30.2], [5.65, 30.2]])
	var inner_rim := _lpoly([[8.23, 6.28], [83.97, 6.28], [83.97, 30.2], [83.45, 30.2],
		[83.45, 6.8], [8.75, 6.8], [8.75, 30.2], [8.23, 30.2]])
	_prism(channel, deck, deck + 1.2, MIN_NAUKI_PLANT, MIN_NAUKI_CHANNEL)
	_prism(outer_rim, deck + 1.2, deck + 1.8, MIN_NAUKI_PLANT, MIN_NAUKI_PLANT)
	_prism(inner_rim, deck + 1.2, deck + 1.65, MIN_NAUKI_PLANT, MIN_NAUKI_PLANT)
	_lbox(13.3, 4.1, 3.5, 3.45, deck, _g + 30.0,
			MIN_NAUKI_PLANT, M_STONE, MIN_NAUKI_DECK.lightened(0.18))
	_lbox(77.2, 3.5, 2.3, 2.75, deck, _g + 28.7,
			MIN_NAUKI_PLANT, M_STONE, MIN_NAUKI_DECK.lightened(0.18))

	_min_nauki_facades(shell)


## The Ministry's paired openings have a shorter band under the eave and a taller stone base.
func _min_nauki_facades(shell: PackedVector2Array) -> void:
	var rhythms := {
		0: [-0.55, 1, 1, 1, 1, -0.38],
		2: [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
		4: [-0.38, 1, 1, 1, 1, -0.55],
		5: [-0.70, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.65],
		6: [-0.42, 1, 1, 1, 1, -0.45],
		8: [1, 1, 1, 1, 1],
		10: [1, 1, 1.2, 1, 1],
		12: [1, 1, 1, 1, 1],
		14: [-0.45, 1, 1, 1, 1, -0.42],
		15: [-0.65, 1, 1, 1, 1, 1, 1, 1, 1, -0.70],
	}
	var floors := [_g + 5.25, _g + 9.34, _g + 13.44, _g + 17.54]
	for edge: int in rhythms:
		var a := shell[edge]
		var b := shell[(edge + 1) % shell.size()]
		var width := kit_front_out(a, b, _out(shell, a, b))
		kit_night("public_dark", 25.7)
		var cols := kit_rhythm(0.44, width - 0.44, rhythms[edge])
		var bars := Bars.MULLION if edge in [0, 2, 4, 6, 8, 10, 12, 14] else Bars.NONE
		var half := 0.91 if edge in [8, 10, 12] else 0.79
		kit_casements(cols, floors, 2.37, half, MIN_NAUKI_FRAME, MIN_NAUKI_GLASS, bars, false)
		kit_panes(cols, [_g + 22.43], half * 2.0, 1.46, MIN_NAUKI_GLASS, 0.085)
		kit_shade(0.10, width - 0.10, _g + 25.49, 0.36, MIN_NAUKI_WALL)
		kit_shade(0.12, width - 0.12, _g + 21.92, 0.19, MIN_NAUKI_WALL)
		if edge == 10:
			_min_nauki_portico(width, cols)
			continue
		var entry := -1
		if edge in [0, 4]:
			entry = 0 if edge == 0 else cols.size() - 1
			kit_gateway(cols[entry], _g + 0.08, 3.42, 1.04, MIN_NAUKI_ACCENT, false)
		if edge in [6, 8, 12, 14]:
			kit_panes(cols, [_g + 0.89], half * 2.0, 2.32, MIN_NAUKI_GLASS, 0.075, false)
		else:
			var skip := [Vector2i(entry, 0)] if entry >= 0 else []
			kit_casements(cols, [_g + 0.89], 2.32, half, MIN_NAUKI_FRAME, MIN_NAUKI_GLASS,
					Bars.NONE, false, Color.TRANSPARENT, skip)
		kit_shade(0.1, width - 0.1, _g + 4.28, 0.21, MIN_NAUKI_ACCENT)
		if edge == 14:
			# The small amber lamp faces Hoża at the west arm's driveway end.
			kit_edge_line(Vector2(0.92, _g + 2.62), Vector2(1.35, _g + 2.62), Color("#ffc283"), 0.20)

	for edge in [7, 13]:
		var a := shell[edge]
		var b := shell[edge + 1]
		var width := kit_front_out(a, b, _out(shell, a, b))
		kit_night("public_dark", 25.7)
		kit_panes(_spread(0.75, width - 0.75, 6), [_g + 0.89, _g + 5.25, _g + 9.34,
				_g + 13.44, _g + 17.54, _g + 22.43], 1.52, 1.62, MIN_NAUKI_GLASS, 0.075, false)
		kit_shade(0.1, width - 0.1, _g + 25.49, 0.30, MIN_NAUKI_WALL)


## Five openings behind the signed entrance slab, with a row of square sandstone supports.
func _min_nauki_portico(width: float, cols: Array[float]) -> void:
	var edge := 0.46
	var step := (width - edge * 2.0 - 0.8) / 5.0
	kit_arcade(edge, width - edge, _g + 0.08, _g + 4.13, 5, MIN_NAUKI_WALL,
			MIN_NAUKI_WALL, MIN_NAUKI_GLASS, false, false)
	kit_lobby(width * 0.5 - 1.33, width * 0.5 + 1.33, 3.42, Color("#d9b794"))
	kit_face(2.67)
	for i in 6:
		var u := edge + 0.4 + step * i
		kit_wall(u - 0.27, u + 0.27, _g - 0.07, _g + 4.16, MIN_NAUKI_WALL.lightened(0.08))
	kit_face(0.0)
	for i in cols.size() - 1:
		var u := (cols[i] + cols[i + 1]) * 0.5
		kit_lesenes(u - 0.12, u + 0.12, _g + 4.65, _g + 17.15, 1, MIN_NAUKI_ACCENT.lightened(0.18), 0.24)
	kit_ledge(0.15, width - 0.15, _g + 8.88, 0.16, MIN_NAUKI_ACCENT.lightened(0.14), 0.13)
	kit_ledge(0.15, width - 0.15, _g + 16.96, 0.17, MIN_NAUKI_ACCENT.lightened(0.14), 0.13)


# --- Kamienica Zofii Kiersnowskiej (docs/landmarks/specs/kiersnowska.md) -----------------------

const KIERSNOWSKA_WALL := Color("#dfddd6")
const KIERSNOWSKA_COURT_WALL := Color("#c8c5bf")
const KIERSNOWSKA_SLATE := Color("#5a565c")
const KIERSNOWSKA_ZINC := Color("#6d737d")
const KIERSNOWSKA_REAR_ROOF := Color("#66666a")
const KIERSNOWSKA_ACCENT := Color("#9c9388")
const KIERSNOWSKA_FRAME := Color("#f7f5ee")
const KIERSNOWSKA_IRON := Color("#444449")
const KIERSNOWSKA_GLASS := Color("#5f666e")


func _find_kiersnowska() -> void:
	var outline := _landmark("Kamienica Zofii Kiersnowskiej")
	if outline.size() < 3:
		return
	_add_site("kiersnowska", [outline])
	sites[-1]["replaces_photo_front"] = "b12779"


func _build_kiersnowska(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var front_start := Vector2(-494.1, 238.0)
	var front_end := Vector2(-446.8, 268.0)
	kit_front(front_start, front_end)

	# The open court and the outside each carry two section joints, where the lower L
	# meets the taller street range and its returns. All four positions use the same edges
	# in both levels so the walls meet at the eaves without a seam.
	var west_step := Vector2(-459.0, 225.7)
	var west_court_step := Vector2(-456.5, 232.6)
	var south_step := Vector2(-413.8, 252.73)
	var south_court_step := Vector2(-421.15, 248.55)
	var high_court := _pts([-466.7, 236.0, -466.0, 238.0, -463.6, 239.5, -461.8, 239.1,
		-460.8, 240.6, -460.7, 241.4, -454.6, 245.4, -451.7, 241.9, -446.1, 245.8,
		-447.0, 250.3, -442.3, 253.3, -440.7, 252.6, -439.2, 253.1, -438.5, 254.5])
	var north_court_corner := Vector2(-430.7, 222.1)
	var high_outer := PackedVector2Array([south_step, front_end, front_start,
		Vector2(-479.6, 232.8), Vector2(-475.0, 235.9), Vector2(-473.9, 234.2),
		Vector2(-474.9, 231.2), west_step])
	var low_outer := PackedVector2Array([west_step, Vector2(-419.8, 212.4),
		Vector2(-413.7, 229.5), Vector2(-412.4, 229.1), Vector2(-411.0, 233.0),
		Vector2(-412.3, 233.4), Vector2(-406.6, 249.4), south_step])
	var outer := high_outer.slice(0, high_outer.size() - 1)
	outer.append_array(low_outer.slice(0, low_outer.size() - 1))
	var court := PackedVector2Array([west_court_step])
	court.append_array(high_court)
	court.append_array(PackedVector2Array([south_court_step, north_court_corner]))

	var rear_eave := _g + 19.3
	var front_eave := _g + 26.7
	var high_inner := PackedVector2Array([west_court_step])
	high_inner.append_array(high_court)
	high_inner.append(south_court_step)
	var low_inner := PackedVector2Array([south_court_step, north_court_corner, west_court_step])
	# Run the high walls from grade to eave in one span. The shader shades each wall top.
	for walls: Array in [[high_outer, front_eave, false], [low_outer, rear_eave, false],
			[high_inner, front_eave, true], [low_inner, rear_eave, true]]:
		var run: PackedVector2Array = walls[0]
		var inner: bool = walls[2]
		for i in run.size() - 1:
			var a := run[i]
			var b := run[i + 1]
			var out := -_out(court, a, b) if inner else _out(outer, a, b)
			_wall(a, b, _g - 0.9, walls[1], out, KIERSNOWSKA_COURT_WALL if inner else KIERSNOWSKA_WALL)
	_collide(outer)
	_collide(court)
	pocket_rings.append(outer)

	var high := high_outer.duplicate()
	high.append_array(high_inner)
	_wall(west_step, west_court_step, rear_eave, front_eave,
			_out(high, west_step, west_court_step), KIERSNOWSKA_COURT_WALL)
	_wall(south_court_step, south_step, rear_eave, front_eave,
			_out(high, south_court_step, south_step), KIERSNOWSKA_COURT_WALL)
	high = kit_ccw(high)
	var low := low_outer.duplicate()
	low.append_array(low_inner)
	low = kit_ccw(low)
	var rear_deck := _inset_ring(low, 0.85)
	_slope(low, low, rear_eave, rear_deck, _g + 20.5, KIERSNOWSKA_REAR_ROOF)
	_cap(rear_deck, _g + 20.5, KIERSNOWSKA_REAR_ROOF)

	var front_deck := _inset_ring(high, 1.0)
	var ridge := _g + 28.4
	_slope(high, high, front_eave, front_deck, ridge, KIERSNOWSKA_SLATE)
	var zinc_end := _lrect(Rect2(54.5, -35.0, 25.0, 35.0))
	for patch in Geometry2D.intersect_polygons(front_deck, zinc_end):
		_cap(patch, ridge, KIERSNOWSKA_ZINC)
	_cap(front_deck, ridge, KIERSNOWSKA_SLATE)

	# The raised volumes above the front range sit back along the courtyard side.
	for roof: Vector4 in [Vector4(16.8, -4.5, 2.5, 1.0), Vector4(30.15, -11.0, 3.25, 1.2),
			Vector4(44.4, -12.6, 3.1, 1.5), Vector4(56.5, -16.8, 2.1, 1.25)]:
		_lbox(roof.x, roof.y, roof.z, roof.w, ridge, _g + 30.0, KIERSNOWSKA_COURT_WALL,
				M_STONE, KIERSNOWSKA_ZINC)
		_hip(roof.x, roof.y, roof.z, roof.w, _g + 30.0, 0.85, KIERSNOWSKA_ZINC)
	# The southeast party wall holds a taller, single-slope roof above Bracka 16.
	kit_front(front_end, Vector2(-406.6, 249.4))
	var shed := _lrect(Rect2(8.2, -6.4, 19.3, 5.8))
	var shed_top := _g + 32.25
	var fall := Vector3(_b.x, 0.0, _b.y)
	var along := Vector3(_a.x, 0.0, _a.y)
	var a := Vector3(shed[0].x, ridge, shed[0].y)
	var b := Vector3(shed[1].x, ridge, shed[1].y)
	var c := Vector3(shed[2].x, shed_top, shed[2].y)
	var d := Vector3(shed[3].x, shed_top, shed[3].y)
	_wall(shed[2], shed[3], ridge, shed_top, _b, KIERSNOWSKA_WALL)
	var low_uv := Vector2(0.0, ridge - _g)
	var edge_uv := Vector2(5.8, ridge - _g)
	var high_uv := Vector2(5.8, shed_top - _g)
	_tri(a, d, Vector3(d.x, ridge, d.z), -along, KIERSNOWSKA_COURT_WALL,
			low_uv, high_uv, edge_uv, shed_top - _g)
	_tri(b, Vector3(c.x, ridge, c.z), c, along, KIERSNOWSKA_COURT_WALL,
			low_uv, edge_uv, high_uv, shed_top - _g)
	_quad(a, b, c, d, (Vector3.UP * 5.8 - fall * (shed_top - ridge)).normalized(), KIERSNOWSKA_ZINC)
	# A small service enclosure on the low northern range marks the bend in the roof.
	kit_front(Vector2(-419.8, 212.4), Vector2(-407.0, 249.1))
	_lbox(5.1, 4.6, 2.2, 2.15, _g + 20.5, _g + 21.6,
			KIERSNOWSKA_COURT_WALL, M_STONE, KIERSNOWSKA_REAR_ROOF.lightened(0.13))
	_kiersnowska_bracka(front_start, front_end)
	_kiersnowska_court(high_inner, low_inner, court)
	_kiersnowska_rear(outer, low_outer)


## The five upper rows on Bracka vary by floor. The two side oriels carry the middle rows.
func _kiersnowska_bracka(a: Vector2, b: Vector2) -> void:
	var width := kit_front(a, b)
	kit_night("flats_warm", 26.7)
	kit_flat(7.6)
	var axes := kit_rhythm(0.93, width - 0.93,
			[0.8, 1, 1, 1.5, 1, 0.85, 1, 1.35, 1, 0.9, 1.55, 1, 1, 0.8])
	var trim := KIERSNOWSKA_ACCENT.lightened(0.29)
	var sills := [_g + 6.04, _g + 10.19, _g + 14.39, _g + 18.59, _g + 22.92]
	for i in axes.size():
		var u := axes[i]
		var oriel := i in [3, 10]
		var broad := oriel or i == 7
		if oriel:
			kit_oriel(u, _g + 9.34, _g + 22.08, 1.28, KIERSNOWSKA_WALL,
					KIERSNOWSKA_FRAME, KIERSNOWSKA_GLASS, 4.2, 0.46)
		for row in sills.size():
			if oriel and row in [1, 2, 3]:
				continue
			var head := [Head.HOOD, Head.GABLE, Head.LINTEL, Head.HOOD, Head.LINTEL][row] as int
			if broad and row in [2, 4]:
				head = Head.ARCH
			kit_tenement_window(u, sills[row], 1.49 if row == 4 else 2.11,
					0.89 if broad else 0.60, KIERSNOWSKA_FRAME, trim, head, KIERSNOWSKA_GLASS)
		if broad:
			kit_face(0.46 if oriel else 0.0)
			for row in [1, 2, 3]:
				var kind := Rail.SOLID if row == 1 else Rail.SCREEN
				var rail := trim if kind == Rail.SOLID else KIERSNOWSKA_IRON
				kit_balcony_run(u - 1.22, u + 1.22, sills[row] - 0.12, kind, rail, trim, 0.72)
			kit_face(0.0)
		elif i in [1, 5, 8, 12]:
			kit_balcony_run(u - 0.82, u + 0.82, sills[2] - 0.1,
					Rail.SCREEN, KIERSNOWSKA_IRON, trim, 0.62)
		if broad:
			kit_lesenes(u - 1.62, u + 1.62, _g + 9.47, _g + 21.15, 2, trim, 0.20)

	var gate := axes[11]
	kit_shade(0.14, gate - 1.39, _g + 0.39, 0.42, KIERSNOWSKA_ACCENT)
	kit_shade(gate + 1.39, width - 0.14, _g + 0.39, 0.42, KIERSNOWSKA_ACCENT)
	kit_ledge(0.15, width - 0.15, _g + 5.06, 0.38, trim, 0.18)
	kit_ledge(0.15, width - 0.15, _g + 8.85, 0.18, trim, 0.15)
	kit_ledge(0.15, width - 0.15, _g + 21.81, 0.16, trim, 0.13)
	kit_cornice(0.55, width - 0.55, _g + 26.30, trim, 0.25, 0.42)
	kit_shade(0.10, width - 0.10, _g + 25.87, 0.24, KIERSNOWSKA_WALL)
	kit_shade(0.10, width - 0.10, _g + 5.04, 0.18, KIERSNOWSKA_WALL)
	var pier_start := 0.14
	for i in [0, 1, 3, 4, 5, 6, 8, 10, 11, 13]:
		var half := 1.37 if i in [3, 10] else 1.13
		var opening := 1.44 if i == 11 else half + 0.16
		var pier_end := axes[i] - opening
		if pier_end - pier_start > 0.2:
			kit_joints(pier_start, pier_end, _g + 0.46, _g + 4.74, pier_end - pier_start, 0.64,
					KIERSNOWSKA_WALL)
		pier_start = axes[i] + opening
		if i != 11:
			kit_night("retail_podium" if i in [5, 13] else "public_dark")
			kit_shopfront(axes[i], _g + 0.41, _g + 3.89, half,
					KIERSNOWSKA_IRON, KIERSNOWSKA_GLASS, KIERSNOWSKA_ACCENT)
	var pier_end := width - 0.14
	if pier_end - pier_start > 0.2:
		kit_joints(pier_start, pier_end, _g + 0.46, _g + 4.74, pier_end - pier_start, 0.64,
				KIERSNOWSKA_WALL)
	kit_gateway(gate, _g + 0.07, 3.15, 1.04, trim)
	kit_crown_band(_g + 3.25, _g + 3.58, Color("#d7b58e"), gate - 0.60, gate + 0.60)


func _kiersnowska_court(high: PackedVector2Array, low: PackedVector2Array, court: PackedVector2Array) -> void:
	for run: PackedVector2Array in [high, low]:
		var tall := run == high
		var floors := [_g + 3.1, _g + 7.08, _g + 11.13, _g + 15.14]
		if tall:
			floors = [_g + 3.5, _g + 7.65, _g + 11.84, _g + 16.03, _g + 20.21, _g + 23.70]
		for i in run.size() - 1:
			var a := run[i]
			var b := run[i + 1]
			if a.distance_to(b) < 2.7:
				continue
			var width := kit_front_out(a, b, -_out(court, a, b))
			kit_night("flats_warm")
			kit_flat(6.6)
			if tall and i == 7:
				var cols := kit_rhythm(0.35, width - 0.35, [-1, 1])
				kit_panes(cols, floors, 1.22, 1.68, KIERSNOWSKA_GLASS, 0.075)
				var stair := width * 0.25
				kit_lesenes(stair - 0.5, stair + 0.5, _g + 5.8, _g + 22.3, 1, KIERSNOWSKA_ACCENT, 1.0)
				for landing in 5:
					var y := _g + 6.4 + landing * 3.3
					kit_crown_band(y, y + 1.70, Color("#d4aa76"), stair - 0.42, stair + 0.42)
			else:
				kit_panes(_spread(0.34, width - 0.34, maxi(1, floori(width / 3.20))),
						floors, 1.20, 1.66, KIERSNOWSKA_GLASS, 0.075)


## The few rear openings that face the east court are separate from the blind party walls.
func _kiersnowska_rear(outer: PackedVector2Array, low_outer: PackedVector2Array) -> void:
	for edge in [1, 5]:
		var a := low_outer[edge]
		var b := low_outer[edge + 1]
		var width := kit_front_out(a, b, _out(outer, a, b))
		kit_night("flats_warm")
		kit_flat(6.6)
		var rhythm := [1, 1, 1, -0.75] if edge == 1 else [1, 1, 1, 1]
		kit_panes(kit_rhythm(0.6, width - 0.6, rhythm),
				[_g + 3.1, _g + 7.08, _g + 11.13, _g + 15.14], 1.17, 1.60, KIERSNOWSKA_GLASS, 0.075)
# --- Pankiewicza 4 courthouse (docs/landmarks/specs/wsa.md) ---------------------------

const WSA_WALL := Color("#d1cbc0")
const WSA_ACCENT := Color("#69747b")
const WSA_FRAME := Color("#353d41")
const WSA_GLASS := Color("#566b79")
const WSA_DECK := Color("#71777d")
const WSA_ROOF := Color("#56565a")


func _build_wsa(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var corner := Vector2(-1088.9, 605.6)
	kit_front(corner, corner + Vector2(0.947, -0.321))
	var street := _lpoly([[0.0, 0.0], [13.0, 0.0], [13.0, 27.55], [0.0, 27.55],
		[0.0, 13.9], [-0.85, 12.0], [-0.85, 9.4], [0.0, 7.6]])
	var rear := _lpoly([[13.0, 0.0], [32.65, 0.0], [32.65, 27.55], [13.0, 27.55],
		[13.0, 20.0], [23.8, 20.0], [23.8, 7.5], [13.0, 7.5]])
	var eave := _g + 22.2
	_prism(street, _g - 1.0, eave, WSA_WALL, WSA_DECK)
	_prism(rear, _g - 1.0, eave, WSA_WALL.darkened(0.07), WSA_DECK)
	_lbox(28.18, 13.75, 4.4, 13.72, eave, _g + 23.3, WSA_WALL.darkened(0.1), M_STONE, WSA_DECK)
	_cap(_lrect(Rect2(13.0, 7.5, 10.8, 12.5)), _g + 7.4, Color("#444f56"))
	_lbox(18.4, 3.8, 2.5, 1.5, eave, _g + 23.9, WSA_WALL.darkened(0.2), M_STONE, WSA_DECK)
	_lbox(18.3, 23.8, 2.5, 1.5, eave, _g + 24.5, WSA_WALL.darkened(0.15), M_STONE, WSA_DECK)
	var spring := _g + 24.8
	var attic := _rect(6.8, 13.775, 5.8, 13.55)
	_prism(attic, eave, spring, WSA_ACCENT, WSA_ROOF)
	_wsa_barrel(spring)
	_collide(outline)
	_wsa_facades(street, rear, attic)


## The street attic's barrel runs parallel to Pankiewicza, with a closed end on each party wall.
func _wsa_barrel(spring: float) -> void:
	const WIDTH := 11.6
	const RISE := 3.2
	var section := PackedVector2Array()
	for i in range(9):
		var u := 1.0 + WIDTH * float(i) / 8.0
		var x := 2.0 * float(i) / 8.0 - 1.0
		section.append(Vector2(u, spring + RISE * (1.0 - x * x)))
	var along := Vector3(_b.x, 0.0, _b.y)
	var top := spring + RISE - _g
	var middle := _w(1.0 + WIDTH / 2.0, 0.225)
	var near_center := Vector3(middle.x, spring, middle.y)
	var far_center := near_center + along * 27.1
	for i in range(section.size() - 1):
		var p := _w(section[i].x, 0.225)
		var q := _w(section[i + 1].x, 0.225)
		var a := Vector3(p.x, section[i].y, p.y)
		var b := Vector3(q.x, section[i + 1].y, q.y)
		var da := a + along * 27.1
		var db := b + along * 27.1
		_quad(a, b, db, da, along.cross(b - a).normalized(), WSA_ROOF)
		_tri(near_center, a, b, -along, WSA_ROOF, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, top)
		_tri(far_center, da, db, along, WSA_ROOF, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, top)


## The narrow twin bays follow the actual five planes of the Pankiewicza facade.
func _wsa_facades(street: PackedVector2Array, rear: PackedVector2Array, attic: PackedVector2Array) -> void:
	var segments := [street[0], street[7], street[6], street[5], street[4], street[3]]
	var rhythms := [[1, 1, -0.48, 1, 1, -0.48, 1, 1], [1], [1], [1],
		[1, 1, -0.95, 1, 1, -0.95, 1, 1]]
	var rows := [_g + 5.1, _g + 8.6, _g + 12.13, _g + 15.66, _g + 19.18]
	for i in rhythms.size():
		var width := kit_front(segments[i], segments[i + 1])
		kit_night("public_dark", 22.2)
		kit_flat(0.0)
		var bays := kit_rhythm(0.28, width - 0.28, rhythms[i])
		kit_casements(bays, rows, 1.65, 0.36, WSA_FRAME, WSA_GLASS, Bars.MULLION)
		if i in [0, 2, 4]:
			kit_shade(0.14, width - 0.14, _g + 22.13, 0.18, WSA_WALL)
		if i == 0:
			var door := width * 0.55
			kit_lobby(door - 1.12, door + 1.12, 2.87, Color("#8b775c"))
			kit_lesenes(door - 1.48, door + 1.48, _g + 0.03, _g + 2.49, 2, WSA_ACCENT, 0.25)
			kit_canopy(door, _g + 3.02, 1.62, 0.34, WSA_ACCENT, WSA_WALL)
			# Only the stone panel above this doorway takes the cream wash.
			kit_flood(FLOOD_CREAM)
			_kquad(door - 1.6, door + 1.6, _g + 3.21, _g + 4.58, 0.031, WSA_WALL)
			_flood = false
		elif i == 4:
			kit_panes(bays, [_g + 1.38], 0.82, 1.35, WSA_GLASS.darkened(0.24), 0.055, false)
	var ribbon := kit_front(attic[0], attic[3])
	kit_night("public_dark", 24.8)
	kit_ribbon(0.35, ribbon - 0.35, _g + 22.55, 1.85, (ribbon - 0.7) / 12.0, WSA_FRAME, WSA_GLASS)
	var court := [rear[7], rear[6], rear[5], rear[4]]
	for i in court.size():
		var from: Vector2 = court[i]
		var to: Vector2 = court[(i + 1) % court.size()]
		var width := kit_front(from, to)
		kit_night("public_dark", 22.2)
		kit_panes(_spread(0.55, width - 0.55, 4 if i % 2 == 0 else 5),
				[_g + 9.55, _g + 13.05, _g + 16.55], 1.15, 1.52, WSA_GLASS)


# --- Kamienica Hoserów (docs/landmarks/specs/hoserow.md) ------------------------------

const HOSER_WALL := Color("#c9b49e")
const HOSER_ACCENT := Color("#67554b")
const HOSER_FRAME := Color("#eee5d2")
const HOSER_GLASS := Color("#50565b")
const HOSER_COURT := Color("#b48b76")
const HOSER_ZINC := Color("#818c98")
const HOSER_RED := Color("#784c45")


func _build_hoserow(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var corner := Vector2(-1068.7, 565.3)
	kit_front(corner, corner + Vector2(0.947, -0.321))
	var eave := _g + 20.8
	var front := _lrect(Rect2(0.0, -0.2, 30.0, 16.25))
	for i in front.size():
		var a := front[i]
		var b := front[(i + 1) % front.size()]
		_wall(a, b, _g - 1.0, eave, _out(front, a, b), HOSER_COURT if i == 2 else HOSER_WALL)
	var west := _lpoly([[0.16, 16.05], [5.64, 16.05], [3.93, 17.4], [4.3, 18.3],
		[6.55, 20.05], [6.15, 29.45], [0.32, 29.5]])
	var east := _lpoly([[23.0, 16.05], [30.18, 16.05], [30.43, 28.9], [22.9, 28.99]])
	for wing: Array in [[west, 20.0, _a], [east, 20.4, -_a]]:
		var ring: PackedVector2Array = wing[0]
		var top: float = _g + wing[1]
		var courtward: Vector2 = wing[2]
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var out := _out(ring, a, b)
			var wall := HOSER_COURT if out.dot(courtward) > 0.25 else HOSER_WALL
			_wall(a, b, _g - 1.0, top, out, wall)
		_cap(ring, top, HOSER_ZINC)
	_hip(3.25, 23.25, 2.9, 6.2, _g + 20.0, 3.9, HOSER_ZINC.darkened(0.08))
	_hip(26.6, 22.5, 3.63, 6.4, _g + 20.4, 3.9, HOSER_ZINC)
	_hoserow_main_roof(eave)
	for vent: Vector3 in [Vector3(3.4, 6.15, 4.9), Vector3(8.7, 9.5, 4.03),
			Vector3(20.1, 9.1, 4.28), Vector3(26.8, 6.15, 4.9),
			Vector3(3.25, 22.8, 2.82), Vector3(26.6, 20.8, 3.26), Vector3(26.6, 25.1, 3.25)]:
		kit_chimney(vent.x, vent.y, eave + vent.z, 1.15, HOSER_WALL, 0.8)
	# Cross-gable above the central street axis, with its ridge running in towards the main roof.
	var gable := _w(14.9, -0.2)
	kit_front(gable, gable + _b)
	_gable(0.0, 6.35, 0.0, 3.05, eave + 0.03, 7.12, HOSER_WALL, HOSER_RED.darkened(0.06), false)
	_collide(outline)
	_hoserow_facades(front, west, east)


## The street slope and the wider court slope meet at a raised central ridge.
func _hoserow_main_roof(eave: float) -> void:
	var u_marks := PackedFloat32Array([0.0, 6.2, 8.1, 22.0, 23.7, 30.0])
	var ridge := PackedFloat32Array([5.1, 5.1, 6.4, 6.4, 5.1, 5.1])
	for i in range(u_marks.size() - 1):
		var a := _w(u_marks[i], -0.2)
		var b := _w(u_marks[i + 1], -0.2)
		var c := _w(u_marks[i + 1], 6.15)
		var d := _w(u_marks[i], 6.15)
		var e := _w(u_marks[i], 16.05)
		var f := _w(u_marks[i + 1], 16.05)
		var apex_a := Vector3(d.x, eave + ridge[i], d.y)
		var apex_b := Vector3(c.x, eave + ridge[i + 1], c.y)
		var street_a := Vector3(a.x, eave, a.y)
		var street_b := Vector3(b.x, eave, b.y)
		var court_a := Vector3(e.x, eave, e.y)
		var court_b := Vector3(f.x, eave, f.y)
		var tile := HOSER_RED.lightened(0.13) if i == 2 else HOSER_RED
		# A change in ridge height twists the slope, so each triangle takes its own normal.
		for slope: Array in [[street_a, apex_a, apex_b, street_b, tile],
				[court_b, apex_b, apex_a, court_a, HOSER_ZINC]]:
			var p: Vector3 = slope[0]
			var q: Vector3 = slope[1]
			var r: Vector3 = slope[2]
			var s: Vector3 = slope[3]
			var col: Color = slope[4]
			_tri(p, q, r, (q - p).cross(r - p).normalized(), col, Vector2(-1, -1),
				Vector2(-1, -1), Vector2(-1, -1), -1.0)
			_tri(p, r, s, (r - p).cross(s - p).normalized(), col, Vector2(-1, -1),
				Vector2(-1, -1), Vector2(-1, -1), -1.0)
		if i == 0 or i == u_marks.size() - 2:
			var normal := Vector3(_a.x, 0.0, _a.y)
			if i == 0:
				_tri(street_a, court_a, apex_a, -normal, HOSER_WALL, Vector2.ZERO,
					Vector2.ZERO, Vector2.ZERO, apex_a.y - _g)
			else:
				_tri(street_b, court_b, apex_b, normal, HOSER_WALL, Vector2.ZERO,
					Vector2.ZERO, Vector2.ZERO, apex_b.y - _g)


## Dress the street front and the three salmon court faces while keeping the party walls blind.
func _hoserow_facades(front: PackedVector2Array, west: PackedVector2Array, east: PackedVector2Array) -> void:
	var width := kit_front(front[1], front[0])
	kit_night("flats_warm", 20.8)
	kit_flat(6.0)
	var trim := HOSER_WALL.lightened(0.40)
	var bays := kit_rhythm(0.52, width - 0.52, [0.9, 0.92, 1.35, 1.2, 1.35, 0.92, 0.9])
	var rows := [_g + 5.17, _g + 9.03, _g + 12.74, _g + 16.47]
	for r in rows.size():
		for c in bays.size():
			var wide := c in [2, 4]
			var hw := 1.06 if wide else (0.76 if c == 3 else 0.58)
			var h := 2.48 if r == 0 else 2.19
			var head := [Head.HOOD, Head.GABLE, Head.LINTEL, Head.NONE][r] as Head
			if (wide and r < 3) or (c == 3 and r in [0, 1]):
				kit_french_balcony(bays[c], rows[r] - 0.08, h + 0.15, hw, HOSER_FRAME,
						HOSER_ACCENT, HOSER_GLASS, trim)
				if wide and r == 0:
					kit_shade(bays[c] - hw - 0.24, bays[c] + hw + 0.24, rows[r] - 0.45,
							0.18, HOSER_WALL)
			else:
				kit_tenement_window(bays[c], rows[r], h, hw, HOSER_FRAME, trim,
						head, HOSER_GLASS, Bars.TEE)
	# The tall stone strips and the string course anchor the wider balcony stacks.
	for axis: int in [2, 4]:
		var u := bays[axis]
		kit_lesenes(u - 1.76, u + 1.76, _g + 5.62, _g + 15.8, 2, trim, 0.23)
	kit_ledge(0.17, width - 0.17, _g + 4.26, 0.12, trim, 0.16)
	kit_shade(0.15, width - 0.15, _g + 20.56, 0.25, HOSER_WALL)
	var shops := kit_rhythm(0.6, width - 0.6, [1.12, 1, -1.5, 1.0, 1.12])
	for u: float in shops:
		kit_shopfront(u, _g + 0.16, _g + 3.43, 1.88, HOSER_ACCENT, HOSER_GLASS, HOSER_ACCENT)
	var gate := bays[3]
	kit_gateway(gate, _g + 0.1, 2.66, 1.42, trim)
	kit_lobby(gate - 0.91, gate + 0.91, 2.49, Color("#978467"))
	kit_face(0.13)
	kit_lesenes(gate - 0.74, gate + 0.74, _g + 0.12, _g + 2.52, 3, HOSER_ACCENT, 0.08)
	kit_face(0.0)
	kit_tenement_window(gate, _g + 21.25, 1.51, 0.57, HOSER_FRAME, trim, Head.ARCH, HOSER_GLASS)
	var court := [[front[3], front[2], 6], [west[5], west[4], 3],
		[west[4], west[3], 1], [east[0], east[3], 6]]
	for run: Array in court:
		var side := kit_front(run[0], run[1])
		kit_night("flats_warm", 20.4)
		kit_flat(6.0)
		kit_panes(_spread(0.42, side - 0.42, run[2]),
				[_g + 4.65, _g + 8.52, _g + 12.22, _g + 15.95], 1.05, 1.78, HOSER_GLASS)
	kit_front(east[0], east[3])
	kit_night("flats_warm", 20.4)
	kit_panes([3.1, 9.2], [_g + 1.15], 1.02, 1.37, HOSER_GLASS)
	for y: float in [_g + 3.4, _g + 6.9, _g + 10.65, _g + 14.4, _g + 18.2]:
		kit_edge_line(Vector2(0.37, y), Vector2(0.37, y + 0.66), Color("#ba8f54"), 0.12)


# --- Warsaw Corporate Centre (docs/landmarks/specs/wcc.md) ---------------------------

const WCC_STONE := Color("#c3ac8e")
const WCC_GLASS := Color("#3f4d5a")
const WCC_FRAME := Color("#a0aeb2")
const WCC_PANE := Color("#4d626e")
const WCC_ROOF := Color("#646a70")


func _build_wcc(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var corner := Vector2(-1235.9, 685.3)
	kit_front(corner, corner + Vector2(0.947, -0.321))
	var body := _lpoly([[0.0, 0.0], [31.8, 0.0], [31.65, 31.35], [5.7, 31.4],
		[1.55, 31.22], [0.48, 30.18], [0.38, 25.65]])
	var base := _g + 7.4
	var crown := _g + 25.9
	_prism(body, _g - 1.0, base, WCC_GLASS.darkened(0.11), Color.TRANSPARENT)
	for i in body.size():
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		_wall(a, b, base, crown, _out(body, a, b), WCC_GLASS if i in [3, 4, 5] else WCC_STONE)
	_cap(body, crown, WCC_ROOF)
	var tiers := [
		Rect2(0.6, 0.3, 30.75, 30.15),
		Rect2(1.45, 0.5, 29.0, 28.95),
		Rect2(2.75, 0.85, 26.7, 26.65),
	]
	var tier_rings: Array[PackedVector2Array] = []
	for i in tiers.size():
		var bottom := crown + 3.7 * i
		var ring := _lrect(tiers[i])
		tier_rings.append(ring)
		_prism(ring, bottom, bottom + 3.7, WCC_GLASS, WCC_ROOF)
	var top := _g + 37.0
	_lbox(15.4, 1.8, 5.2, 1.8, _g + 21.8, top, Color("#b9b5ab"), M_STONE, WCC_ROOF)
	_lbox(15.5, 4.2, 4.1, 3.75, top, _g + 40.8, Color("#b9b5ab"), M_STONE, WCC_ROOF)
	_lbox(15.6, 10.2, 4.0, 2.25, top, _g + 39.65, WCC_GLASS, M_STONE, Color("#8c9395"))
	_lbox(15.6, 17.1, 4.8, 3.85, top, _g + 38.1, WCC_ROOF, M_STONE, Color("#737a81"))
	_collide(outline)

	_wcc_facades(body, tier_rings)


## The paired office lights repeat as narrow, wide, narrow in each group of the two street faces.
func _wcc_facades(body: PackedVector2Array, tiers: Array[PackedVector2Array]) -> void:
	var rhythms := [[1, 1.43, 1, 1, 1.43, 1, 1, 1.43, 1], [1, 1.35, 1, 1, 1.35, 1, 1, 1.35, 1]]
	var faces := [[body[3], body[2]], [body[0], body[6]]]
	var rows := [_g + 8.30, _g + 12.01, _g + 15.72, _g + 19.42, _g + 23.12]
	for i in faces.size():
		var width := kit_front(faces[i][0], faces[i][1])
		kit_night("office_rows", 37.0)
		kit_flat(0.0)
		var bays := kit_rhythm(0.44, width - 0.44, rhythms[i])
		for c in bays.size():
			var wide := c in [1, 4, 7]
			kit_casements([bays[c]], rows, 1.62, 0.70 if wide else 0.47, WCC_FRAME,
					WCC_PANE, Bars.MULLION if wide else Bars.NONE)
			kit_casement(bays[c], _g + 4.23, 1.74, 0.77 if wide else 0.52, WCC_FRAME,
					WCC_PANE, Bars.MULLION if wide else Bars.NONE, false)
		kit_shade(0.17, width - 0.17, _g + 7.37, 0.19, WCC_GLASS)
		var shops := kit_rhythm(0.43, width - 0.43, [1.05, 1, 1.12, 1, 1.05])
		for u: float in shops:
			kit_shopfront(u, _g + 0.14, _g + 3.25, 1.86, WCC_FRAME, WCC_PANE, WCC_GLASS)
	for i in [3, 4, 5]:
		var width := kit_front_out(body[i], body[i + 1], _out(body, body[i], body[i + 1]))
		kit_night("office_rows", 37.0)
		kit_curtain(0.08, width - 0.08, _g + 3.72, _g + 25.75, 1.05, 3.7,
				WCC_PANE, WCC_GLASS, WCC_FRAME)
		kit_lobby(0.12, width - 0.12, 3.23, Color("#a79984"))
		if i != 4:
			kit_face(0.12)
			kit_lesenes(0.15, width - 0.15, _g + 0.1, _g + 3.23, 3, WCC_GLASS, 0.09)
			kit_face(0.0)
	for level in tiers.size():
		var ring := tiers[level]
		var floor := _g + 25.9 + 3.7 * level
		for edge in ring.size():
			var width := kit_front_out(ring[edge], ring[(edge + 1) % ring.size()],
					_out(ring, ring[edge], ring[(edge + 1) % ring.size()]))
			kit_night("office_rows", 37.0)
			var sections := [Vector2(0.22, width - 0.22)]
			if edge == 0:
				# The north service core meets the lower crown tiers.
				sections = [Vector2(0.22, 10.1 - [0.6, 1.45, 2.75][level]),
						Vector2(20.7 - [0.6, 1.45, 2.75][level], width - 0.22)]
			for section: Vector2 in sections:
				kit_curtain(section.x, section.y, floor + 0.25, floor + 3.59, 1.75 if edge in [2, 3] else 2.65, 3.7,
						WCC_PANE, WCC_GLASS, WCC_FRAME)
				kit_shade(section.x, section.y, floor + 0.24, 0.09, WCC_GLASS)
	for edge in [0, 1]:
		var width := kit_front_out(body[edge], body[edge + 1], _out(body, body[edge], body[edge + 1]))
		kit_night("office_rows", 37.0)
		var bays := kit_rhythm(0.6, width - 0.6, [1, 1, 1, -2.6, 1, 1, 1] if edge == 0
				else [1, 1, 1, 1, 1, 1])
		kit_panes(bays, [_g + 8.3, _g + 12.01, _g + 15.72, _g + 19.42], 0.98, 1.55, WCC_PANE)
# --- Politechnika: Elektrotechniki, Fizyki and Nowa Kreślarnia (specs, queue 79) ------------------

# The secondary outlines come from the map. Fixed rings keep the site identical when the sector
# builder has only the named landmarks and its reduced list of building parts.
const PW_ELEC_LEAN_TO := [-1240.5, 1424.5, -1214.8, 1423.7, -1214.8, 1425.2,
		-1240.4, 1426.0]
const PW_FIZYKI_TRANSFORMER := [-1171.2, 1385.6, -1177.7, 1382.6, -1169.8, 1365.7,
		-1163.2, 1368.8]
const PW_KRESLARNIA_LINK := [-1077.1, 1318.3, -1072.0, 1313.8, -1068.0, 1318.2,
		-1073.1, 1322.8]
const PW_KRESLARNIA_WING := [-1083.9, 1310.6, -1072.0, 1323.3, -1098.8, 1347.1,
		-1110.3, 1334.4]

# Grey cement brick, pale hall masonry and charcoal from the October court photos and the orbits.
const PW_ELEC_WALL := Color("#8c877b")
const PW_ELEC_HALL := Color("#c9baa1")
const PW_ELEC_ROOF := Color("#4c5159")
const PW_ELEC_FRAME := Color("#e4e8e6")
const PW_ELEC_GLASS := Color("#778b9c")

# Cream masonry and the dark perimeter deck from the campus photos and top view.
const PW_FIZYKI_WALL := Color("#d2c6b1")
const PW_FIZYKI_ROOF := Color("#50565f")
const PW_FIZYKI_AULA := Color("#858f99")
const PW_FIZYKI_BASE := Color("#96968a")
const PW_FIZYKI_FRAME := Color("#eeeeea")
const PW_FIZYKI_GLASS := Color("#667e83")

# Lime plaster on the historic ranges, ash limestone on the 2015 wing.
const PW_KRESLARNIA_WALL := Color("#d4c8b4")
const PW_KRESLARNIA_ROOF := Color("#626770")
const PW_KRESLARNIA_STONE := Color("#aeada4")
const PW_KRESLARNIA_WING_ROOF := Color("#525961")
const PW_KRESLARNIA_BASE := Color("#8e887b")
const PW_KRESLARNIA_FRAME := Color("#575a59")
const PW_KRESLARNIA_GLASS := Color("#6d858f")


## Replace the named OSM shells, attached parts and the LoD2 runs centred in those outlines.
func _find_pw_campus() -> void:
	var electrical := _landmark("Gmach Elektrotechniki")
	if electrical.size() >= 3:
		_add_site("pw_elektrotechniki", [electrical, _pts(PW_ELEC_LEAN_TO)])
		sites[-1]["replaces_photo_front"] = "b11"
	var physics := _landmark("Gmach Fizyki")
	if physics.size() >= 3:
		_add_site("pw_fizyki", [physics, _pts(PW_FIZYKI_TRANSFORMER)])
	var drawing := _landmark("Nowa Kreślarnia")
	if drawing.size() >= 3:
		_add_site("nowa_kreslarnia", [drawing, _pts(PW_KRESLARNIA_LINK), _pts(PW_KRESLARNIA_WING)])


## Long teaching spine with a west hall return and the projecting east entrance pavilion.
func _build_pw_elektrotechniki(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var spine := _pts([-1229.0, 1349.5, -1188.7, 1348.2, -1188.3, 1361.6,
		-1211.7, 1362.4, -1211.2, 1384.4, -1209.5, 1384.4, -1209.6, 1391.0,
		-1206.4, 1391.0, -1206.2, 1406.6, -1207.4, 1406.9, -1207.0, 1425.1,
		-1214.8, 1425.2, -1214.8, 1406.3, -1230.4, 1406.8, -1229.6, 1403.9,
		-1227.5, 1397.3])
	var hall := _pts([-1244.1, 1407.2, -1214.8, 1406.3, -1214.8, 1423.7,
		-1243.6, 1424.6])
	var end := _pts([-1263.3, 1407.9, -1244.1, 1407.2, -1243.6, 1424.6, -1262.8, 1425.0])
	var pavilion := _pts([-1209.7, 1382.0, -1200.6, 1382.0, -1200.4, 1391.0,
		-1209.5, 1391.0])
	for volume: Array in [[spine, 22.0, PW_ELEC_WALL], [hall, 17.4, PW_ELEC_HALL],
			[end, 21.0, PW_ELEC_HALL], [pavilion, 9.1, PW_ELEC_HALL.lightened(0.06)]]:
		_prism(volume[0], _g - 0.8, _g + float(volume[1]), volume[2], PW_ELEC_ROOF)
	var lean_to: PackedVector2Array = site["zone"][1]
	_prism(lean_to, _g - 0.8, _g + 3.0, PW_ELEC_WALL.darkened(0.1), PW_ELEC_ROOF)
	kit_front(Vector2(-1229.0, 1349.5), Vector2(-1227.5, 1397.3))
	_lbox(37.0, -13.1, 5.0, 3.1, _g + 22.0, _g + 23.5, PW_ELEC_WALL,
			M_STONE, PW_ELEC_ROOF)
	_lbox(2.9, -10.0, 2.1, 5.3, _g + 22.0, _g + 24.1, PW_ELEC_WALL,
			M_STONE, PW_ELEC_ROOF)
	_lbox(8.3, -34.1, 2.3, 2.6, _g + 22.0, _g + 24.0, PW_ELEC_WALL,
			M_STONE, PW_ELEC_ROOF)
	for v: float in [-4.5, -12.0]:
		_lbox(16.4, v, 8.5, 3.3, _g + 22.0, _g + 22.24, Color("#303b4a"))
	_collide(outline)
	_collide(lean_to)
	_pw_elektrotechniki_court(spine, pavilion)
	_pw_elektrotechniki_hall(hall, end)


## The teaching rows wrap the east court. The service alley takes a simpler window treatment.
func _pw_elektrotechniki_court(spine: PackedVector2Array, pavilion: PackedVector2Array) -> void:
	var rows := [_g + 1.24, _g + 5.8, _g + 9.72, _g + 13.65, _g + 17.46]
	var front_bays := {
		1: [1, 1, 1, 1],
		2: [1, 1, 1, 1, 1, 1],
		3: [1.25, 1.25, 1.25, -0.75, 1, 1],
		7: [1.25, 1.25, 1.25, 1, -0.75],
		9: [1, 1, 1, 1, 1],
	}
	for i: int in [0, 1, 2, 3, 7, 9, 10, 15]:
		var a := spine[i]
		var b := spine[(i + 1) % spine.size()]
		var width := kit_front_out(a, b, _out(spine, a, b))
		kit_night("office_rows", 22.0)
		kit_ledge(0.09, width - 0.09, _g - 0.10, 0.70, PW_ELEC_WALL.darkened(0.25), 0.07)
		kit_shade(0.13, width - 0.13, _g + 21.59, 0.25, PW_ELEC_WALL)
		if not front_bays.has(i):
			var count := maxi(2, roundi(width / 3.65))
			kit_panes(_spread(1.9, width - 1.9, count), rows, 1.6, 1.72, PW_ELEC_GLASS)
			continue
		var rhythm: Array = front_bays[i]
		var bays := kit_rhythm(0.35, width - 0.35, rhythm)
		var half := minf(1.21, width / rhythm.size() * 0.32)
		kit_casements(bays, [rows[0]], 2.38, half, PW_ELEC_FRAME, PW_ELEC_GLASS, Bars.MULLION)
		kit_casements(bays, rows.slice(1), 1.68, half, PW_ELEC_FRAME, PW_ELEC_GLASS, Bars.MULLION)
		if i == 3 or i == 7:
			var stair_fraction := 4.125 / 6.5 if i == 3 else 5.125 / 5.5
			var stair := 0.35 + (width - 0.7) * stair_fraction
			kit_lesenes(stair, stair, _g + 1.25, _g + 19.60, 1, PW_ELEC_FRAME, 1.40)
			for floor_i in 5:
				var y := _g + 1.25 + 3.67 * floor_i
				# A steady cool-white stair, with the rank-zero panes still on at dawn.
				_kquad(stair - 0.61, stair + 0.61, y + 0.09, y + 3.58, 0.08,
						PW_ELEC_GLASS, pack_pane(0, 0.0, 0.78))
	var width := kit_front_out(pavilion[1], pavilion[2], _out(pavilion, pavilion[1], pavilion[2]))
	kit_night("office_rows", 9.1)
	kit_ribbon(0.83, width - 0.79, _g + 4.04, 3.01, (width - 1.62) / 6.0,
			PW_ELEC_FRAME, PW_ELEC_GLASS.lightened(0.12))
	kit_lobby(0.93, 4.59, 2.66, Color("#a6987e"))
	kit_face(0.119)
	kit_lesenes(1.02, 4.50, _g + 0.18, _g + 2.66, 4, PW_ELEC_FRAME, 0.065)
	kit_face(0.0)
	kit_canopy(2.75, _g + 3.18, 2.24, 0.85, PW_ELEC_WALL, PW_ELEC_HALL)
	kit_casement(6.69, _g + 1.35, 0.76, 0.9, PW_ELEC_FRAME, PW_ELEC_GLASS, Bars.MULLION)
	kit_ledge(5.55, width - 0.22, _g + 2.80, 0.21, PW_ELEC_HALL.darkened(0.34), 0.05)
	kit_shade(0.20, width - 0.20, _g + 8.85, 0.21, PW_ELEC_HALL)


## The high-voltage hall's tall slots and its shallower equipment range.
func _pw_elektrotechniki_hall(hall: PackedVector2Array, end: PackedVector2Array) -> void:
	for i: int in [0, 2, 3]:
		var a := end[i]
		var b := end[(i + 1) % end.size()]
		var width := kit_front_out(a, b, _out(end, a, b))
		kit_night("industrial", 21.0)
		var slots := kit_rhythm(1.0, width - 1.0, [1.2, 1.2, 1.2, -0.7])
		kit_casements(slots, [_g + 4.1], 9.7, 0.73, PW_ELEC_FRAME, PW_ELEC_GLASS, Bars.GRID)
		kit_shade(0.15, width - 0.15, _g + 20.78, 0.23, PW_ELEC_HALL)
	for i: int in [0, 2]:
		var a := hall[i]
		var b := hall[i + 1]
		var width := kit_front_out(a, b, _out(hall, a, b))
		kit_night("industrial", 17.4)
		kit_casements(kit_rhythm(0.8, width - 0.8, [1, 1, 1.2, -0.75, 1, 1, 1]),
				[_g + 4.0, _g + 10.1], 3.25, 1.04, PW_ELEC_FRAME, PW_ELEC_GLASS, Bars.MULLION)
		kit_shade(0.25, width - 0.25, _g + 17.1, 0.22, PW_ELEC_HALL)


## Four-storey ranges, a lower east auditorium, and the two roof landmarks over the aula.
func _build_pw_fizyki(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var origin := Vector2(-1156.3, 1355.9)
	kit_front(origin, origin + Vector2(0.904, 0.428))
	var main := _lpoly([[0.0, 0.0], [9.4, 0.0], [9.4, 2.8], [18.8, 2.8],
		[18.8, 0.6], [24.0, 0.6], [24.0, 2.8], [33.3, 2.8], [33.3, -0.2], [42.2, -0.2],
		[42.2, 47.7], [33.0, 47.7], [33.0, 44.9], [23.7, 44.9], [23.7, 46.8],
		[18.5, 46.8], [18.5, 44.9], [9.4, 44.9], [9.4, 47.8], [0.0, 47.8],
		[0.0, 33.7], [-0.7, 33.7], [-0.7, 14.4], [0.0, 14.4]])
	var auditorium := _lrect(Rect2(42.2, 9.8, 15.2, 27.7))
	var transformer: PackedVector2Array = site["zone"][1]
	# Keep the signed outline. Only the entrance wall's lower two levels take the cream wash.
	for i in main.size():
		var a := main[i]
		var b := main[(i + 1) % main.size()]
		var out := _out(main, a, b)
		if i == 14:
			kit_flood(FLOOD_CREAM)
			_wall(a, b, _g - 0.8, _g + 8.55, out, PW_FIZYKI_WALL)
			_flood = false
		_wall(a, b, _g + 8.55 if i == 14 else _g - 0.8, _g + 18.3, out, PW_FIZYKI_WALL)
	_cap(main, _g + 18.3, PW_FIZYKI_ROOF)
	_prism(auditorium, _g - 0.8, _g + 17.8, PW_FIZYKI_WALL, PW_FIZYKI_ROOF)
	_prism(transformer, _g - 0.8, _g + 5.5, PW_FIZYKI_WALL.darkened(0.15), PW_FIZYKI_ROOF)
	_pw_fizyki_aula()
	_lbox(37.6, 24.5, 4.75, 4.8, _g + 18.3, _g + 27.9, PW_FIZYKI_WALL,
			M_STONE, PW_FIZYKI_ROOF.lightened(0.26))
	var dome := _w(37.6, 24.5)
	var metal := Color("#8b9096")
	_frustum(_circle(dome, 3.05, 12), _g + 27.9, _circle(dome, 2.48, 12), _g + 29.6, metal)
	_frustum(_circle(dome, 2.48, 12), _g + 29.6, _circle(dome, 1.18, 12), _g + 30.7, metal)
	_pyramid(_circle(dome, 1.18, 12), _g + 30.7, _g + 31.0, metal)
	for v: float in [17.2, 24.0, 30.8]:
		_lbox(47.8, v, 1.1, 0.75, _g + 17.8, _g + 18.65, PW_FIZYKI_ROOF.lightened(0.38))
	for at: Vector2 in [Vector2(12.0, 7.5), Vector2(19.0, 8.0), Vector2(27.0, 7.7),
			Vector2(12.0, 40.5), Vector2(21.3, 40.0), Vector2(30.3, 40.2)]:
		_lbox(at.x, at.y, 0.55, 0.65, _g + 18.3, _g + 19.25, PW_FIZYKI_WALL.darkened(0.15))
	_collide(outline)
	_collide(transformer)
	_pw_fizyki_ranges(main, auditorium)


## The rusticated campus fronts turn round the corner pavilions and the auditorium.
func _pw_fizyki_ranges(main: PackedVector2Array, auditorium: PackedVector2Array) -> void:
	var fronts := {
		0: [1, 1, 1], 2: [1, 1, 1], 5: [0.9, -1.0, 0.9], 6: [1, 1, 1], 8: [1, 1, 1],
		10: [1, 1, 1], 12: [1, 1, 1], 14: [1], 16: [1, 1, 1], 18: [1, 1, 1],
		19: [1, 1, 1], 21: [1, 1, 1, 1, 1, -0.7], 23: [1, 1, 1],
	}
	var trim := PW_FIZYKI_WALL.lightened(0.14)
	var rows := [_g + 6.03, _g + 10.03, _g + 13.87]
	for i: int in fronts:
		var a := main[i]
		var b := main[(i + 1) % main.size()]
		var w := kit_front_out(a, b, _out(main, a, b))
		kit_night("public_dark", 18.3)
		var bays := kit_rhythm(0.28, w - 0.28, fronts[i])
		if i != 14:
			kit_ledge(0.13, w - 0.13, _g - 0.13, 0.66, PW_FIZYKI_BASE, 0.10)
		for h: float in [0.92, 1.42, 1.92, 2.42, 2.92, 3.42, 3.92, 4.42]:
			kit_shade(0.08, w - 0.08, _g + h, 0.093, PW_FIZYKI_WALL.darkened(0.13))
		kit_shade(0.12, w - 0.12, _g + 5.02, 0.22, PW_FIZYKI_BASE)
		kit_ledge(0.12, w - 0.12, _g + 17.75, 0.44, trim, 0.26)
		kit_shade(0.12, w - 0.12, _g + 17.73, 0.28, PW_FIZYKI_WALL)
		if i == 14:
			kit_face(0.08)
			kit_gateway(w * 0.5, _g + 0.11, 2.94, 1.27, PW_FIZYKI_BASE, true)
			# The shared pane curve has an Evening → Late transition after 22:00.
			_kquad(w * 0.5 - 1.21, w * 0.5 + 1.21, _g + 0.1, _g + 2.98, 0.20,
					Color("#a89170"), pack_pane(0, 0.33, 0.71))
			kit_face(0.201)
			kit_lesenes(w * 0.5 - 0.35, w * 0.5 + 0.35, _g + 0.17, _g + 2.96, 2, PW_FIZYKI_BASE, 0.075)
			kit_face(0.0)
			kit_ledge(w * 0.5 + 1.68, w * 0.5 + 2.25, _g + 2.37, 0.33, PW_FIZYKI_BASE.darkened(0.37), 0.10)
			for offset: float in [0.30, 0.54]:
				kit_ledge(0.67, w - 0.67, _g + offset - 0.52, 0.21, PW_FIZYKI_BASE, 0.81 - offset)
		elif i in [2, 6, 21]:
			kit_panes(bays, [_g + 1.48], 1.48, 2.40, PW_FIZYKI_GLASS, 0.075)
		else:
			kit_casements(bays, [_g + 1.48], 2.40, minf(0.94, w / bays.size() * 0.34),
					PW_FIZYKI_FRAME, PW_FIZYKI_GLASS, Bars.CROSS)
		if i in [0, 8, 10, 18, 19, 23]:
			for u in bays:
				kit_tenement_window(u, rows[0], 2.54, 0.77, PW_FIZYKI_FRAME, trim,
						Head.LINTEL, PW_FIZYKI_GLASS, Bars.CROSS)
			kit_casements(bays, rows.slice(1), 2.25, 0.76, PW_FIZYKI_FRAME, PW_FIZYKI_GLASS, Bars.CROSS)
		elif i in [2, 6, 21]:
			kit_casements(bays, [rows[0]], 2.35, 0.74, PW_FIZYKI_FRAME, PW_FIZYKI_GLASS, Bars.MULLION)
			kit_panes(bays, rows.slice(1), 1.40, 2.25, PW_FIZYKI_GLASS)
		else:
			kit_casements(bays, rows, 2.35, minf(0.77, w / bays.size() * 0.30),
					PW_FIZYKI_FRAME, PW_FIZYKI_GLASS, Bars.MULLION, false)
	for i in range(3):
		var a := auditorium[i]
		var b := auditorium[i + 1]
		var w := kit_front_out(a, b, _out(auditorium, a, b))
		kit_night("public_dark", 17.8)
		var rhythm: Array = [1, 1, 1] if w < 20.0 else [1, 1, 1, 1, 1, 1]
		var bays := kit_rhythm(0.5, w - 0.5, rhythm)
		kit_ledge(0.11, w - 0.11, _g + 4.55, 0.30, PW_FIZYKI_BASE, 0.14)
		kit_ledge(0.10, w - 0.10, _g + 17.27, 0.40, trim, 0.24)
		kit_casements(bays, [_g + 1.42, _g + 5.82], 2.33, 0.91, PW_FIZYKI_FRAME,
				PW_FIZYKI_GLASS, Bars.MULLION, false)
		if w > 20.0:
			kit_casements(bays, [_g + 9.85, _g + 13.63], 2.25, 0.91, PW_FIZYKI_FRAME,
					PW_FIZYKI_GLASS, Bars.MULLION, false)
		else:
			kit_panes(bays, [_g + 9.85, _g + 13.63], 1.70, 2.25, PW_FIZYKI_GLASS)


## The aula's light south-facing slope is larger than the three darker faces.
func _pw_fizyki_aula() -> void:
	var eave := _lpoly([[8.5, 10.8], [33.7, 10.8], [33.7, 37.0], [8.5, 37.0]])
	var ridge := _lpoly([[16.2, 22.0], [26.3, 22.0], [26.3, 24.1], [16.2, 24.1]])
	_prism(eave, _g + 18.3, _g + 21.0, PW_FIZYKI_WALL, Color.TRANSPARENT)
	for i in eave.size():
		var j := (i + 1) % eave.size()
		var a := Vector3(eave[i].x, _g + 21.0, eave[i].y)
		var b := Vector3(eave[j].x, _g + 21.0, eave[j].y)
		var c := Vector3(ridge[j].x, _g + 26.5, ridge[j].y)
		var d := Vector3(ridge[i].x, _g + 26.5, ridge[i].y)
		var normal := (d - a).cross(b - a).normalized()
		_quad(a, b, c, d, normal, PW_FIZYKI_AULA if i == 2 else PW_FIZYKI_ROOF.lightened(0.14))
	_cap(ridge, _g + 26.5, PW_FIZYKI_AULA.darkened(0.12))


## The bent historic school, its stair cap, and the lower linked 2015 wing.
func _build_nowa_kreslarnia(site: Dictionary) -> void:
	var historic: PackedVector2Array = site["zone"][0]
	var link: PackedVector2Array = site["zone"][1]
	var annex: PackedVector2Array = site["zone"][2]
	_g = _ground_under(historic)
	_mode = M_STONE
	var eave := _g + 21.8
	_prism(kit_ccw(historic), _g - 0.8, eave, PW_KRESLARNIA_WALL, PW_KRESLARNIA_ROOF)
	kit_front(Vector2(-1127.6, 1268.8), Vector2(-1103.0, 1284.1))
	_hip(15.0, -8.2, 14.5, 7.6, eave, 1.4, PW_KRESLARNIA_ROOF.lightened(0.03))
	kit_front(Vector2(-1087.1, 1298.1), Vector2(-1068.1, 1318.4))
	_hip(13.5, -8.1, 13.2, 7.5, eave, 1.25, PW_KRESLARNIA_ROOF.lightened(0.03))
	var stair := Vector2(-1092.5, 1288.4)
	_frustum(_circle(stair, 6.1, 16), eave, _circle(stair, 4.6, 16), eave + 1.4,
			PW_KRESLARNIA_ROOF.lightened(0.09), PW_KRESLARNIA_ROOF.lightened(0.04))
	_prism(annex, _g - 0.8, _g + 18.2, PW_KRESLARNIA_STONE, PW_KRESLARNIA_WING_ROOF)
	_prism(link, _g + 3.7, _g + 16.5, Color("#58686e"), PW_KRESLARNIA_WING_ROOF)
	_soffit(link, _g + 3.7, PW_KRESLARNIA_WING_ROOF)
	kit_front(annex[0], annex[3])
	_lbox(18.0, -8.5, 12.5, 2.3, _g + 18.2, _g + 19.6, PW_KRESLARNIA_STONE.darkened(0.18),
			M_STONE, PW_KRESLARNIA_WING_ROOF.lightened(0.15))
	_collide(historic)
	_collide(annex)
	_pw_kreslarnia_historic(historic)
	_pw_kreslarnia_extension(annex, link)


## Both street arms, the pilastered Koszykowa entrance and the projecting stair in the court.
func _pw_kreslarnia_historic(ring: PackedVector2Array) -> void:
	var fronts := {
		0: [1, 1, 1, 1, 1, 1, 1], 3: [1.2], 5: [1.4], 6: [1.4], 8: [1.2],
		11: [1, 1, 1, 1, 1, 1, 1, 1], 12: [1, 1], 13: [-1, 1], 32: [1, 1, 1],
	}
	var rows := [_g + 2.36, _g + 7.35, _g + 12.04, _g + 16.80]
	var trim := PW_KRESLARNIA_WALL.lightened(0.16)
	for i: int in [0, 3, 5, 6, 8, 11, 12, 13, 16, 18, 29, 31, 32]:
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var w := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows", 21.8)
		if not fronts.has(i):
			var cols := _spread(1.16, w - 1.16, maxi(1, roundi(w / 3.5)))
			kit_panes(cols, rows, 1.56, 2.55, PW_KRESLARNIA_GLASS, 0.075)
			kit_shade(0.22, w - 0.22, _g + 20.57, 0.20, PW_KRESLARNIA_WALL)
			continue
		kit_ledge(0.04, w - 0.04, _g - 0.12, 1.08, PW_KRESLARNIA_BASE, 0.08)
		kit_ledge(0.05, w - 0.05, _g + 20.62, 0.42, trim, 0.20)
		kit_shade(0.11, w - 0.11, _g + 20.57, 0.20, PW_KRESLARNIA_WALL)
		if i == 5:
			kit_gateway(w * 0.5, _g + 0.18, 2.95, 0.93, PW_KRESLARNIA_BASE, false)
			kit_ledge(w - 0.61, w - 0.12, _g + 2.33, 0.31, PW_KRESLARNIA_BASE.darkened(0.24), 0.09)
			kit_lesenes(0.25, w - 0.25, _g + 4.5, _g + 14.69, 2, PW_KRESLARNIA_BASE, 0.21)
			kit_casements([w * 0.5], rows.slice(1), 2.34, 0.75, PW_KRESLARNIA_FRAME,
					PW_KRESLARNIA_GLASS, Bars.CROSS)
		else:
			kit_casements(kit_rhythm(0.21, w - 0.21, fronts[i]), rows, 2.73,
					minf(1.08, w / fronts[i].size() * 0.32), PW_KRESLARNIA_FRAME,
					PW_KRESLARNIA_GLASS, Bars.CROSS)
			kit_ledge(0.08, w - 0.08, _g + 6.55, 0.20, PW_KRESLARNIA_BASE, 0.09)
	var portal_w := kit_front_out(ring[5], ring[7], _out(ring, ring[5], ring[7]))
	kit_pediment(portal_w * 0.50, portal_w * 0.48, _g + 19.25, 1.18, trim,
			PW_KRESLARNIA_ROOF, 0.30, PW_KRESLARNIA_BASE)
	for i: int in [21, 25, 27]:
		var a := ring[i]
		var b := ring[i + 1]
		var w := kit_front_out(a, b, _out(ring, a, b))
		kit_lesenes(w * 0.5, w * 0.5, _g + 1.54, _g + 19.2, 1, PW_KRESLARNIA_FRAME, w * 0.76)
		for floor_i in 4:
			var y := _g + 1.54 + 4.415 * floor_i
			_kquad(w * 0.19, w * 0.81, y + 0.10, y + 4.315, 0.08,
					PW_KRESLARNIA_GLASS, pack_pane(0, 0.0, 0.71))


## Vertical glazing between ash-stone piers, with a short raised bridge at the old end.
func _pw_kreslarnia_extension(annex: PackedVector2Array, link: PackedVector2Array) -> void:
	var stone := PW_KRESLARNIA_STONE.darkened(0.24)
	for i in annex.size():
		var a := annex[i]
		var b := annex[(i + 1) % annex.size()]
		var w := kit_front_out(a, b, _out(annex, a, b))
		kit_night("office_rows", 18.2)
		kit_ledge(0.05, w - 0.05, _g - 0.24, 1.58, stone, 0.10)
		kit_shade(0.26, w - 0.26, _g + 17.80, 0.23, PW_KRESLARNIA_STONE)
		var rhythm: Array = [1.2, -0.8, 1.2] if w < 20.0 else [1, -0.65, 1, -0.65, 1, -0.65, 1, -0.65, 1]
		for u in kit_rhythm(0.46, w - 0.46, rhythm):
			var sill := 1.78
			if i == 3 and absf(u - w * 0.50) < 1.2:
				_kquad(u - 1.23, u + 1.23, _g + 0.10, _g + 3.29, 0.12,
						Color("#aa9479"), pack_pane(0, 0.33, 0.71))
				kit_canopy(u, _g + 3.56, 1.64, 0.57, stone, PW_KRESLARNIA_STONE)
				sill = 3.88
			var hw := 0.78 if w > 20.0 else 0.99
			kit_curtain(u - hw, u + hw, _g + sill, _g + 17.3, hw * 2.0, 3.15,
					PW_KRESLARNIA_GLASS, stone, PW_KRESLARNIA_FRAME)
	for i: int in [0, 2]:
		var a := link[i]
		var b := link[i + 1]
		var w := kit_front_out(a, b, _out(link, a, b))
		kit_night("office_rows", 16.5)
		kit_curtain(0.27, w - 0.27, _g + 7.13, _g + 16.13, 1.15, 3.0,
				PW_KRESLARNIA_GLASS, stone, PW_KRESLARNIA_FRAME)
		_kquad(0.30, w - 0.30, _g + 3.80, _g + 6.82, 0.12,
				Color("#859295"), pack_pane(0, 0.33, 0.80))


# --- Politechnika: Mechaniki and the aviation buildings (queue 94) ------------------------------

const PW_MECHANIKI_WALL := Color("#b49a7b")
const PW_MECHANIKI_ROOF := Color("#676a70")
const PW_MECHANIKI_ACCENT := Color("#e1d8c0")
const PW_MECHANIKI_FRAME := Color("#675040")
const PW_MECHANIKI_GLASS := Color("#6e7a75")
const PW_LOTNICZY_WALL := Color("#9b9081")
const PW_LOTNICZY_ROOF := Color("#50565d")
const PW_LOTNICZY_ACCENT := Color("#3e647f")
const PW_LOTNICZY_FRAME := Color("#e5e5dc")
const PW_LOTNICZY_GLASS := Color("#778a91")
const PW_NOWY_LOTNICZY_WALL := Color("#a29684")
const PW_NOWY_LOTNICZY_ROOF := Color("#545962")
const PW_NOWY_LOTNICZY_ACCENT := Color("#665c53")
const PW_NOWY_LOTNICZY_FRAME := Color("#e1dfd5")
const PW_NOWY_LOTNICZY_GLASS := Color("#788d94")
const PW_AERODYNAMIKI_WALL := Color("#8e8275")
const PW_AERODYNAMIKI_ROOF := Color("#4d535a")
const PW_AERODYNAMIKI_ACCENT := Color("#c5bead")
const PW_AERODYNAMIKI_FRAME := Color("#e2dfd4")
const PW_AERODYNAMIKI_GLASS := Color("#63757f")


## Each teaching building has a named outline on both paths. Lotniczy's outline centre falls in
## its courtyard. The aviation buildings and museum share one LoD2 run, so cut only the old
## aviation triangles below grade, following the party line at the south end.
func _find_pw_mechanics_and_aviation() -> void:
	var mechanics := _landmark("Gmach Mechaniki")
	if mechanics.size() >= 3:
		_add_site("pw_mechaniki", [mechanics])
	var aviation_old := _landmark("Gmach Lotniczy")
	var aviation_new := _landmark("Gmach Nowy Lotniczy")
	var aerodynamics := _landmark("Gmach Aerodynamiki")
	if aviation_old.size() >= 3:
		_add_site("pw_lotniczy", [aviation_old, _square(_centre(aviation_old), 0.6)])
	if aviation_new.size() >= 3:
		_add_site("pw_nowy_lotniczy", [aviation_new])
	if aerodynamics.size() >= 3:
		_add_site("pw_aerodynamiki", [aerodynamics])
	if aviation_old.size() >= 3 and aviation_new.size() >= 3 and aerodynamics.size() >= 3:
		var cut := _pts([-1286.5, 1348.0, -1248.4, 1348.0, -1248.1, 1395.0,
				-1267.0, 1395.5, -1265.4, 1440.1, -1212.8, 1441.2,
				-1212.8, 1494.66, -1242.0, 1493.41, -1240.5, 1461.0,
				-1265.0, 1461.0, -1265.0, 1466.9, -1285.0, 1466.9])
		lod2_tops.append([cut, -4.0, Vector2(-1249.52, 1428.50)])


## Three-storey mechanics pavilion with joined hips. Profile: public_dark.
func _build_pw_mechaniki(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var eaves := _pts([-1108.0, 1467.4, -1107.5, 1455.3, -1101.5, 1455.5, -1101.2, 1448.0,
			-1073.1, 1449.1, -1073.4, 1456.7, -1067.4, 1456.9, -1067.9, 1469.0])
	_prism(eaves, _g - 0.8, _g + 16.4, PW_MECHANIKI_WALL, Color.TRANSPARENT)
	var roof := PackedVector3Array()
	for at: Vector2 in eaves:
		roof.append(Vector3(at.x, _g + 16.4, at.y))
	roof.append(Vector3(-1094.8, _g + 20.4, 1458.2))
	roof.append(Vector3(-1080.5, _g + 20.4, 1458.8))
	roof.append(Vector3(-1103.8, _g + 18.6, 1461.5))
	roof.append(Vector3(-1071.5, _g + 18.6, 1463.1))
	for face: Vector3i in [Vector3i(3, 4, 9), Vector3i(3, 9, 8), Vector3i(4, 5, 9),
			Vector3i(5, 6, 11), Vector3i(5, 11, 9), Vector3i(6, 7, 11),
			Vector3i(7, 0, 8), Vector3i(7, 8, 9), Vector3i(7, 9, 11),
			Vector3i(0, 1, 10), Vector3i(1, 2, 10), Vector3i(2, 3, 8),
			Vector3i(2, 8, 10), Vector3i(0, 10, 8)]:
		var a := roof[face.x]
		var b := roof[face.y]
		var c := roof[face.z]
		var normal := (b - a).cross(c - a).normalized()
		_tri(a, b, c, normal if normal.y > 0.0 else -normal, PW_MECHANIKI_ROOF,
				Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 20.4)
	var south := _pts([-1090.65, 1467.9, -1085.47, 1468.1, -1085.5, 1470.5, -1090.7, 1470.3])
	var north := _pts([-1090.4, 1447.7, -1083.9, 1448.0, -1083.9, 1449.6, -1090.4, 1449.3])
	_prism(south, _g - 0.8, _g + 16.8, PW_MECHANIKI_WALL, PW_MECHANIKI_ROOF)
	_prism(north, _g - 0.8, _g + 16.85, PW_MECHANIKI_WALL, PW_MECHANIKI_ROOF)
	_collide(outline)
	_pw_mechaniki_facades(eaves, north, south)


## The avenue bar, low court return and joint with Aerodynamiki. Profile: public_dark.
func _build_pw_lotniczy(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var bar := _pts([-1283.8, 1408.3, -1268.3, 1408.0, -1266.6, 1465.5, -1282.1, 1465.9])
	var ridge := _pts([-1276.17, 1415.1, -1275.27, 1415.1, -1274.01, 1458.8, -1274.91, 1458.8])
	_prism(bar, _g - 0.8, _g + 16.6, PW_LOTNICZY_WALL, Color.TRANSPARENT)
	_slope(bar, bar, _g + 16.6, ridge, _g + 18.1, PW_LOTNICZY_ROOF)
	_cap(ridge, _g + 18.1, PW_LOTNICZY_ROOF)
	var return_wall := Color("#aaa091")
	var court := _pts([-1267.5, 1443.3, -1238.7, 1442.3, -1239.3, 1458.4, -1267.04, 1459.4])
	var court_cap := _pts([-1265.6, 1444.8, -1240.2, 1443.9, -1240.7, 1457.0, -1265.3, 1457.8])
	_prism(court, _g - 0.8, _g + 9.4, return_wall, Color.TRANSPARENT)
	_slope(court, court, _g + 9.4, court_cap, _g + 10.1, PW_LOTNICZY_ROOF)
	_cap(court_cap, _g + 10.1, PW_LOTNICZY_ROOF)
	var link := _pts([-1238.7, 1442.6, -1222.1, 1443.0, -1222.6, 1449.9, -1238.98, 1449.7])
	_prism(link, _g - 0.8, _g + 9.1, return_wall, PW_LOTNICZY_ROOF)
	_collide(outline)
	_pw_lotniczy_facades(bar, court, link)


## The higher teaching wing wraps the north wall of the hangar. Profile: public_dark.
func _build_pw_nowy_lotniczy(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var teaching := _pts([-1285.3, 1350.5, -1252.1, 1349.6, -1251.7, 1363.2,
			-1268.9, 1363.7, -1268.9, 1394.3, -1284.1, 1394.9])
	var ridge := _pts([-1281.5, 1354.0, -1256.0, 1353.3, -1255.8, 1359.6,
			-1272.8, 1360.0, -1272.6, 1390.6, -1280.4, 1390.9])
	_prism(teaching, _g - 0.8, _g + 16.8, PW_NOWY_LOTNICZY_WALL, Color.TRANSPARENT)
	_slope(teaching, teaching, _g + 16.8, ridge, _g + 17.8, PW_NOWY_LOTNICZY_ROOF)
	_cap(ridge, _g + 17.8, PW_NOWY_LOTNICZY_ROOF)
	var hangar := _pts([-1269.0, 1363.7, -1251.7, 1363.2, -1250.6, 1368.0, -1250.2, 1388.0,
			-1250.0, 1388.0, -1249.9, 1391.1, -1251.4, 1391.1, -1251.3, 1393.8, -1269.0, 1394.3])
	_prism(hangar, _g - 0.8, _g + 9.5, PW_NOWY_LOTNICZY_WALL.darkened(0.04), PW_NOWY_LOTNICZY_ROOF)
	kit_front(Vector2(-1260.0, 1363.5), Vector2(-1259.1, 1394.0))
	for u: float in [8.5, 20.7]:
		_lbox(u, 0.0, 2.0, 6.0, _g + 9.5, _g + 11.0, Color("#68717a"), M_STONE)
	var gateway := _pts([-1281.8, 1394.81, -1268.9, 1394.3, -1268.6, 1408.0, -1281.5, 1408.3])
	# At grade the main opening runs into the recessed door line. The upper link spans it.
	var soffit := _g + 4.4
	_prism(gateway, soffit, _g + 16.0, PW_NOWY_LOTNICZY_WALL, PW_NOWY_LOTNICZY_ROOF)
	var opening := PackedVector3Array()
	for at: Vector2 in gateway:
		opening.append(Vector3(at.x, soffit, at.y))
	_quad(opening[0], opening[1], opening[2], opening[3], Vector3.DOWN, Color("#665c53"))
	var back := PackedVector2Array([gateway[0].lerp(gateway[1], 0.45), gateway[0].lerp(gateway[1], 0.57),
			gateway[3].lerp(gateway[2], 0.57), gateway[3].lerp(gateway[2], 0.45)])
	_prism(back, _g - 0.8, soffit, Color("#665c53"), Color.TRANSPARENT)
	_collide(teaching)
	_collide(hangar)
	_collide(back)
	_pw_nowy_lotniczy_facades(teaching, hangar, gateway, back)


## A wide laboratory deck against the higher teaching bar. Profile: public_dark.
func _build_pw_aerodynamiki(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var hall := _pts([-1240.8, 1493.0, -1239.3, 1458.4, -1238.2, 1449.7,
			-1223.1, 1449.9, -1225.5, 1493.6])
	var roof := PackedVector3Array()
	for at: Vector2 in hall:
		var pitch := clampf((at.x + (at.y - 1449.9) * 0.055 + 1239.6) / 16.5, 0.0, 1.0)
		roof.append(Vector3(at.x, _g + lerpf(12.3, 13.5, pitch), at.y))
	for i in hall.size():
		var j := (i + 1) % hall.size()
		var a := hall[i]
		var b := hall[j]
		var out := _out(hall, a, b)
		_quad(Vector3(a.x, _g - 0.8, a.y), Vector3(b.x, _g - 0.8, b.y),
				roof[j], roof[i], Vector3(out.x, 0.0, out.y), PW_AERODYNAMIKI_WALL)
	for i in range(1, roof.size() - 1):
		var normal := (roof[i] - roof[0]).cross(roof[i + 1] - roof[0]).normalized()
		_tri(roof[0], roof[i], roof[i + 1], normal if normal.y > 0.0 else -normal, Color("#545961"),
				Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 13.5)
	var bar := _pts([-1223.1, 1449.9, -1215.1, 1450.2, -1215.3, 1457.2, -1214.6, 1457.3,
			-1216.1, 1494.0, -1225.5, 1493.6])
	var inset := _largest(Geometry2D.offset_polygon(bar, -0.48))
	_prism(bar, _g - 0.8, _g + 18.4, PW_AERODYNAMIKI_WALL, Color.TRANSPARENT)
	_cap(inset, _g + 18.4, PW_AERODYNAMIKI_ROOF)
	_cap_holes(bar, [inset], _g + 18.4, Color("#c5bead"))
	kit_front(Vector2(-1219.1, 1451.0), Vector2(-1220.7, 1493.2))
	for head: Vector3 in [Vector3(19.2, -0.6, 0.75), Vector3(23.0, 1.0, 1.1), Vector3(25.4, -0.5, 0.7)]:
		_lbox(head.x, head.y, 0.95, 0.75, _g + 18.4, _g + 18.4 + head.z, Color("#97958c"))
	_collide(outline)
	_pw_aerodynamiki_facades(hall, bar)


## The facade frame follows the wall edge so the trim sits on the surveyed footprint.
func _pw_academic_front(ring: PackedVector2Array, edge: int, eave: float) -> float:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night("public_dark", eave)
	return width


## Cream courses and tall workshop arches on the court pavilion.
func _pw_mechaniki_facades(eaves: PackedVector2Array, north: PackedVector2Array,
		south: PackedVector2Array) -> void:
	var g := _g
	var width := _pw_academic_front(eaves, 3, 16.4)
	var centre := _local((north[0] + north[1]) * 0.5).x
	for span: Vector2 in [Vector2(0.75, centre - 3.58), Vector2(centre + 3.58, width - 0.75)]:
		var bays := kit_rhythm(span.x, span.y, [1.15, -0.25, 1.0, 1.1])
		kit_casements(bays, [g + 1.7, g + 12.65], 2.45, 0.73,
				PW_MECHANIKI_FRAME, PW_MECHANIKI_GLASS, Bars.CROSS)
		for u: float in bays:
			kit_tenement_window(u, g + 6.28, 3.06, 0.73, PW_MECHANIKI_FRAME,
					PW_MECHANIKI_ACCENT, Head.ARCH, PW_MECHANIKI_GLASS, Bars.CROSS)
		for y: float in [4.72, 5.55, 10.85, 11.62, 15.67]:
			kit_ledge(span.x - 0.5, span.y + 0.12, g + y, 0.17, PW_MECHANIKI_ACCENT)
		kit_shade(span.x - 0.5, span.y + 0.12, g + 15.67, 0.14, PW_MECHANIKI_WALL)
		kit_ledge(span.x - 0.5, span.y + 0.12, g + 0.02, 1.52, PW_MECHANIKI_ACCENT.darkened(0.13))
		kit_face(0.08)
		kit_bands(span.x, span.y, g + 0.08, g + 1.51, 0.31, PW_MECHANIKI_WALL)
		kit_face(0.0)
	width = _pw_academic_front(north, 0, 16.85)
	var middle := width * 0.5
	var porch := kit_rhythm(0.26, width - 0.26, [1, 1.2, 1])
	kit_casements(porch, [g + 12.65], 2.45, 0.65, PW_MECHANIKI_FRAME, PW_MECHANIKI_GLASS, Bars.CROSS)
	for u: float in porch:
		kit_tenement_window(u, g + 6.28, 3.06, 0.65, PW_MECHANIKI_FRAME,
				PW_MECHANIKI_ACCENT, Head.ARCH, PW_MECHANIKI_GLASS, Bars.CROSS)
	kit_flood(FLOOD_CREAM)
	kit_gateway(middle, g + 0.12, 3.22, 1.25, PW_MECHANIKI_ACCENT)
	kit_pediment(middle, 1.83, g + 4.75, 0.72, PW_MECHANIKI_ACCENT, PW_MECHANIKI_ROOF, 0.18)
	for u: float in [middle - 1.85, middle + 1.85]:
		kit_lesenes(u, u, g + 0.07, g + 4.75, 1, PW_MECHANIKI_ACCENT, 0.31)
	_flood = false
	kit_lobby(middle - 0.93, middle + 0.93, 2.93, Color("#815c40"), true)
	kit_ledge(0.12, width - 0.12, g + 5.55, 0.17, PW_MECHANIKI_ACCENT)
	kit_ledge(0.12, width - 0.12, g + 15.67, 0.22, PW_MECHANIKI_ACCENT)

	width = _pw_academic_front(eaves, 7, 16.4)
	centre = _local((south[0] + south[1]) * 0.5).x
	var court := kit_rhythm(1.6, width - 1.6, [1, 1, 1, 1, 1.45, 1, 1, 1, 1])
	for i in court.size():
		if i != 4:
			kit_casements([court[i]], [g + 1.84, g + 6.19, g + 11.12], 2.62, 0.79,
					PW_MECHANIKI_FRAME, PW_MECHANIKI_GLASS, Bars.CROSS)
	for span: Vector2 in [Vector2(0.28, centre - 2.76), Vector2(centre + 2.76, width - 0.28)]:
		for y: float in [0.08, 5.0, 9.65, 15.74]:
			kit_ledge(span.x, span.y, g + y, 0.22, PW_MECHANIKI_ACCENT)
	width = _pw_academic_front(south, 2, 16.8)
	kit_casements(kit_rhythm(0.3, width - 0.3, [1.2]), [g + 1.77, g + 6.19, g + 11.12],
			2.62, 1.05, PW_MECHANIKI_FRAME, PW_MECHANIKI_GLASS, Bars.CROSS)
	for y: float in [0.08, 5.0, 9.65, 15.74]:
		kit_ledge(0.16, width - 0.16, g + y, 0.22, PW_MECHANIKI_ACCENT)
	for edge: int in [0, 6]:
		width = _pw_academic_front(eaves, edge, 16.4)
		var bays := kit_rhythm(0.55, width - 0.55, [1, -0.45, 1, 1])
		kit_casements(bays, [g + 1.8, g + 6.2, g + 11.1], 2.56, 0.76,
				PW_MECHANIKI_FRAME, PW_MECHANIKI_GLASS, Bars.MULLION)
		for y: float in [0.08, 5.0, 9.65, 15.74]:
			kit_ledge(0.16, width - 0.16, g + y, 0.2, PW_MECHANIKI_ACCENT)
	for edge: int in [1, 2, 4, 5]:
		width = _pw_academic_front(eaves, edge, 16.4)
		kit_panes(_spread(0.8, width - 0.8, 2), [g + 1.8, g + 6.2, g + 11.1], 1.18, 2.56,
				PW_MECHANIKI_GLASS)
	kit_front(Vector2(-1103.0, 1462.2), Vector2(-1072.0, 1463.4))
	for stack: Vector3 in [Vector3(1.1, 0.5, 17.85), Vector3(3.0, -0.3, 18.4),
			Vector3(9.3, -2.8, 19.56), Vector3(15.0, -2.2, 19.42),
			Vector3(19.1, 0.55, 18.24), Vector3(28.4, -0.3, 18.3)]:
		kit_chimney(stack.x, stack.y, g + stack.z - 0.45, 1.18, PW_MECHANIKI_ACCENT.darkened(0.13), 0.72)


## The five tall glazed fields sit between ordinary punched bays and above the blue entrance.
func _pw_lotniczy_facades(bar: PackedVector2Array, court: PackedVector2Array,
		link: PackedVector2Array) -> void:
	var g := _g
	var width := _pw_academic_front(bar, 3, 16.6)
	var axes := kit_rhythm(0.45, width - 0.78, [1, 1, 1, 1, 1, 1, 1,
			1.2, 1.2, 1.2, 1.2, 1.2, 1, 1, 1, -1.4])
	var entrance := axes[9]
	for i in axes.size():
		var u := axes[i]
		kit_casement(u, g + 13.42, 2.03, 0.99, PW_LOTNICZY_FRAME, PW_LOTNICZY_GLASS, Bars.CROSS)
		if i in [7, 8, 9, 10, 11]:
			kit_curtain(u - 1.54, u + 1.54, g + 5.45, g + 12.66, 1.03, 2.42,
					PW_LOTNICZY_GLASS, PW_LOTNICZY_FRAME.darkened(0.20), PW_LOTNICZY_FRAME)
			for y: float in [7.06, 9.46, 11.86]:
				kit_ledge(u - 1.54, u + 1.54, g + y, 0.075, PW_LOTNICZY_FRAME, 0.13)
			kit_ledge(u - 1.58, u + 1.58, g + 12.68, 0.14, PW_LOTNICZY_FRAME.darkened(0.21))
		else:
			kit_casements([u], [g + 6.1, g + 9.72], 2.12, 0.99, PW_LOTNICZY_FRAME,
					PW_LOTNICZY_GLASS, Bars.CROSS)
		if i != 9:
			kit_casement(u, g + 1.9, 2.48, 1.07, PW_LOTNICZY_FRAME, PW_LOTNICZY_GLASS, Bars.CROSS)
			kit_casement(u, g + 0.34, 1.14, 0.99, PW_LOTNICZY_FRAME, PW_LOTNICZY_GLASS,
					Bars.MULLION, false)
	kit_ledge(0.15, width - 0.15, g + 16.17, 0.29, PW_LOTNICZY_FRAME.darkened(0.21), 0.22)
	kit_shade(0.2, width - 0.2, g + 16.16, 0.24, PW_LOTNICZY_WALL)
	kit_canopy(entrance, g + 5.0, 6.5, 0.88, PW_LOTNICZY_ACCENT, PW_LOTNICZY_WALL)
	kit_ledge(entrance - 6.5, entrance + 6.5, g + 5.19, 0.43, PW_LOTNICZY_ACCENT, 0.23)
	kit_gateway(entrance, g + 0.06, 3.86, 1.24, PW_LOTNICZY_WALL.darkened(0.26), false)
	kit_lobby(entrance - 1.03, entrance + 1.03, 3.6, Color("#8a6341"), true)
	kit_face(0.24)
	kit_letters("PRACOWNIE LOTU", entrance, g + 5.23, 0.28, PW_LOTNICZY_FRAME)

	width = _pw_academic_front(bar, 2, 16.6)
	kit_casements(kit_rhythm(0.3, width - 0.3, [-1, 1, 1, 1, -0.6]),
			[g + 1.9, g + 6.1, g + 9.72, g + 13.42], 2.12, 0.86, PW_LOTNICZY_FRAME, PW_LOTNICZY_GLASS, Bars.CROSS)
	kit_ledge(0.18, width - 0.18, g + 16.17, 0.29, PW_LOTNICZY_FRAME.darkened(0.21), 0.22)
	width = _pw_academic_front(bar, 1, 16.6)
	kit_panes(_spread(1.0, 33.3, 8), [g + 1.9, g + 6.1, g + 9.72, g + 13.42], 1.52, 2.12, PW_LOTNICZY_GLASS)
	kit_panes(_spread(36.7, 50.5, 4), [g + 11.07, g + 13.97], 1.52, 1.5, PW_LOTNICZY_GLASS)
	kit_panes([width - 2.4], [g + 1.9, g + 6.1, g + 9.72, g + 13.42], 1.52, 2.12, PW_LOTNICZY_GLASS)
	for edge: int in [0, 2]:
		width = _pw_academic_front(court, edge, 9.4)
		kit_panes(_spread(0.7, width - 0.7, 7), [g + 1.28, g + 5.12], 1.66, 2.68, PW_LOTNICZY_GLASS)
		kit_ledge(0.2, width - 0.2, g + 8.95, 0.17, PW_LOTNICZY_WALL.lightened(0.18))
	width = _pw_academic_front(link, 2, 9.1)
	kit_panes(_spread(1.6, width - 1.0, 3), [g + 1.45, g + 5.32], 1.66, 2.45, PW_LOTNICZY_GLASS)
	kit_ledge(0.3, width - 0.3, g + 8.63, 0.18, PW_LOTNICZY_WALL.lightened(0.18))


## Tall transomed sashes face the avenue. The lobby sits inside the shared gateway.
func _pw_nowy_lotniczy_facades(teaching: PackedVector2Array, hangar: PackedVector2Array,
		gateway: PackedVector2Array, back: PackedVector2Array) -> void:
	var g := _g
	var width := _pw_academic_front(teaching, 5, 16.8)
	var bays := kit_rhythm(0.6, width - 0.7, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.15, 1.15, -0.7])
	kit_casements(bays, [g + 5.3, g + 9.15, g + 13.02], 2.12, 0.92,
			PW_NOWY_LOTNICZY_FRAME, PW_NOWY_LOTNICZY_GLASS, Bars.CROSS)
	kit_casements(bays, [g + 0.64], 3.64, 0.84, PW_NOWY_LOTNICZY_FRAME,
			PW_NOWY_LOTNICZY_GLASS, Bars.CROSS, true)
	kit_ledge(0.18, width - 0.18, g + 0.04, 0.41, PW_NOWY_LOTNICZY_ACCENT)
	kit_ledge(0.18, width - 0.18, g + 16.41, 0.23, PW_NOWY_LOTNICZY_FRAME.darkened(0.24), 0.22)
	kit_shade(0.18, width - 0.18, g + 16.4, 0.26, PW_NOWY_LOTNICZY_WALL)
	width = _pw_academic_front(teaching, 0, 16.8)
	var north := kit_rhythm(0.65, width - 0.65, [-0.8, 1, 1, 1, 1, -0.8])
	kit_casements(north, [g + 0.9, g + 5.3, g + 9.15, g + 13.02], 2.36, 1.1,
			PW_NOWY_LOTNICZY_FRAME, PW_NOWY_LOTNICZY_GLASS, Bars.MULLION)
	kit_ledge(0.18, width - 0.18, g + 16.41, 0.23, PW_NOWY_LOTNICZY_FRAME.darkened(0.24))
	width = _pw_academic_front(teaching, 3, 16.8)
	kit_panes(_spread(1.1, width - 0.9, 8), [g + 11.5, g + 14.0], 1.54, 1.73, PW_NOWY_LOTNICZY_GLASS)
	width = _pw_academic_front(teaching, 1, 16.8)
	kit_panes(_spread(0.7, width - 0.7, 3), [g + 1.4, g + 5.55, g + 9.35, g + 13.2],
			1.34, 1.99, PW_NOWY_LOTNICZY_GLASS)
	width = _pw_academic_front(hangar, 2, 9.5)
	kit_panes(_spread(0.65, width - 0.65, 4), [g + 2.2, g + 5.82], 1.95, 2.45, PW_NOWY_LOTNICZY_GLASS)
	width = _pw_academic_front(hangar, 7, 9.5)
	kit_panes(_spread(0.65, width - 0.65, 4), [g + 1.55, g + 5.52], 1.64, 2.41, PW_NOWY_LOTNICZY_GLASS)

	width = _pw_academic_front(gateway, 3, 16.0)
	kit_casements(kit_rhythm(0.38, width - 0.38, [-0.5, 1.1, -0.65]), [g + 7.1, g + 11.35],
			2.75, 1.08, PW_NOWY_LOTNICZY_FRAME, PW_NOWY_LOTNICZY_GLASS, Bars.CROSS)
	kit_ledge(0.18, width - 0.18, g + 15.6, 0.22, PW_NOWY_LOTNICZY_FRAME.darkened(0.24))
	kit_shade(0.15, width - 0.15, g + 4.79, 0.31, PW_NOWY_LOTNICZY_ACCENT)
	width = kit_front_out(back[0], back[3], Vector2.LEFT)
	kit_night("public_dark", 4.4)
	var middle := width * 0.5
	kit_gateway(middle, g + 0.075, 3.51, 2.06, PW_NOWY_LOTNICZY_ACCENT.lightened(0.18), false)
	kit_lobby(middle - 1.85, middle + 1.85, 3.12, Color("#8f6846"), true)
	for u: float in [middle - 0.64, middle + 0.64]:
		kit_face(0.13)
		kit_lesenes(u, u, g + 0.14, g + 3.22, 1, PW_NOWY_LOTNICZY_FRAME.darkened(0.22), 0.075)


## The garden wall marks the tall teaching bar, with long laboratory sashes on the hall.
func _pw_aerodynamiki_facades(hall: PackedVector2Array, bar: PackedVector2Array) -> void:
	var g := _g
	var width := _pw_academic_front(hall, 0, 12.3)
	var labs := kit_rhythm(0.45, width - 0.47, [1, 1, 1, -0.55, 1, 1, 1, 1])
	kit_night("industrial", 12.3)
	kit_casements(labs, [g + 3.35], 5.8, 1.17, PW_AERODYNAMIKI_FRAME,
			PW_AERODYNAMIKI_GLASS, Bars.CROSS)
	kit_panes(labs, [g + 1.13], 1.66, 1.13, PW_AERODYNAMIKI_GLASS)
	kit_ledge(0.2, width - 0.2, g + 2.68, 0.28, PW_AERODYNAMIKI_ACCENT.darkened(0.24))
	kit_ledge(0.22, width - 0.22, g + 10.36, 0.19, PW_AERODYNAMIKI_ACCENT)
	kit_shade(0.22, width - 0.22, g + 10.34, 0.2, PW_AERODYNAMIKI_WALL)
	width = _pw_academic_front(hall, 4, 12.3)
	for u: float in kit_rhythm(0.32, 10.0, [1.3, 1.3, 1.3, -0.65]):
		kit_tenement_window(u, g + 4.5, 3.28, 0.63, PW_AERODYNAMIKI_FRAME,
				PW_AERODYNAMIKI_ACCENT, Head.LINTEL, PW_AERODYNAMIKI_GLASS, Bars.MULLION)
	kit_ledge(0.22, 10.0, g + 2.68, 0.28, PW_AERODYNAMIKI_ACCENT.darkened(0.24))
	width = _pw_academic_front(hall, 1, 12.55)
	kit_pier_windows(width - 0.18, [g + 4.6], 3.85, PW_AERODYNAMIKI_GLASS, 1.30, 0.94)
	width = _pw_academic_front(hall, 2, 13.5)
	kit_panes(_spread(0.7, width - 0.7, 4), [g + 10.1], 1.37, 2.03, PW_AERODYNAMIKI_GLASS)

	width = _pw_academic_front(bar, 3, 18.4)
	var garden := kit_rhythm(0.45, width - 0.35, [1, 1, 1, -0.7, 1, 1, 1, 1, 1, 1])
	var door := garden[4]
	kit_casements(garden, [g + 1.29, g + 5.26, g + 9.24, g + 13.12], 2.47, 0.86,
			PW_AERODYNAMIKI_FRAME, PW_AERODYNAMIKI_GLASS, Bars.MULLION, true, Color.TRANSPARENT,
			[Vector2i(4, 0)])
	kit_ledge(0.2, door - 1.42, g + 0.04, 0.66, PW_AERODYNAMIKI_ACCENT.darkened(0.24))
	kit_ledge(door + 1.42, width - 0.2, g + 0.04, 0.66, PW_AERODYNAMIKI_ACCENT.darkened(0.24))
	kit_ledge(0.2, width - 0.2, g + 16.69, 0.18, PW_AERODYNAMIKI_ACCENT)
	kit_shade(0.2, width - 0.2, g + 16.68, 0.23, PW_AERODYNAMIKI_WALL)
	kit_gateway(door, g + 0.07, 3.23, 0.91, PW_AERODYNAMIKI_ACCENT, false)
	kit_lobby(door - 0.76, door + 0.76, 2.91, Color("#926a49"), true)
	width = _pw_academic_front(bar, 1, 18.4)
	kit_casements(kit_rhythm(0.21, width - 0.21, [1, -0.6, 1]), [g + 1.29, g + 5.26, g + 9.24, g + 13.12],
			2.47, 0.79, PW_AERODYNAMIKI_FRAME, PW_AERODYNAMIKI_GLASS, Bars.MULLION)
	width = _pw_academic_front(bar, 0, 18.4)
	kit_panes(_spread(0.7, width - 0.7, 2), [g + 5.3, g + 9.2, g + 13.1], 1.4, 2.08, PW_AERODYNAMIKI_GLASS)
	width = _pw_academic_front(bar, 4, 18.4)
	kit_panes(kit_rhythm(0.38, width - 0.38, [1, -0.6, 1]), [g + 13.05], 1.36, 2.34, PW_AERODYNAMIKI_GLASS)
	width = _pw_academic_front(bar, 5, 18.4)
	kit_panes(_spread(0.9, width - 0.9, 9), [g + 14.05], 1.34, 2.15, PW_AERODYNAMIKI_GLASS)


# --- Plac Trzech Krzyży 18, Smolna 40 and Pałac Brzozowskich ---------------------------------

## The named polygons also travel in the sector index. All three LoD2 bounds centres lie inside
## their respective outlines, so the adjoining ranges keep their individual roof runs.
func _find_gryfy_indigo_brzozowski() -> void:
	for entry: Array in [["pod_gryfami", "Kamienica pod Gryfami"], ["indigo", "Indigo"],
			["brzozowski", "Pałac Brzozowskich"]]:
		var outline := _landmark(entry[1])
		if outline.size() < 3:
			continue
		_add_site(entry[0], [outline])
		if entry[0] == "indigo":
			sites[-1]["replaces_photo_front"] = "28126423"


const GRYF_WALL := Color("#ded7c7")
const GRYF_ASHLAR := Color("#a5937c")
const GRYF_FRAME := Color("#faf8f2")
const GRYF_GLASS := Color("#536172")
const GRYF_EAVE := 20.1

## Pod Gryfami's zinc roof turns with the two wings. Three pale drums rise through its skirt.
func _build_pod_gryfami(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(Vector2(-206.0, 487.8), Vector2(-169.6, 473.3))
	var zinc := Color("#88919c")
	var eave := _g + GRYF_EAVE
	var body := _lpoly([[0.0, 0.0], [39.18, 0.0], [39.06, -17.72], [6.62, -17.72],
			[7.96, -23.3], [3.97, -31.04], [-11.36, -23.90]])
	_prism(body, _g - 0.9, _g + 9.1, GRYF_WALL.lerp(GRYF_ASHLAR, 0.60), Color.TRANSPARENT)
	_prism(body, _g + 9.1, eave, GRYF_WALL, Color.TRANSPARENT)
	_collide(body)
	var roof_edge := _inset_ring(body, -0.15)
	var shoulder := _inset_ring(body, 1.55)
	var upper_eave := _inset_ring(body, 3.9)
	_slope(body, roof_edge, eave, shoulder, _g + 22.6, Color("#697582"))
	_slope(body, shoulder, _g + 22.6, upper_eave, _g + 23.4, zinc)
	_pod_gryfami_ridge(upper_eave, zinc)
	for at: Vector2 in [Vector2(2.3, -2.7), Vector2(36.6, -2.65), Vector2(-7.6, -22.8)]:
		var centre := _w(at.x, at.y)
		var drum := _circle(centre, 2.55, 12)
		var shoulder_dome := _circle(centre, 2.27, 12)
		var upper_dome := _circle(centre, 1.22, 12)
		var dome := Color("#626f7e")
		_prism(drum, eave - 0.95, _g + 24.65, GRYF_WALL, Color.TRANSPARENT)
		_frustum(drum, _g + 24.65, shoulder_dome, _g + 25.65, dome)
		_frustum(shoulder_dome, _g + 25.65, upper_dome, _g + 26.95, dome)
		_pyramid(upper_dome, _g + 26.95, _g + 27.6, dome)
	for u: float in [10.0, 17.5, 26.0, 32.0]:
		kit_chimney(u, -8.84, _g + 24.22, 0.78, GRYF_ASHLAR, 0.86)
	kit_chimney(0.65, -15.6, _g + 24.07, 0.68, GRYF_ASHLAR)
	kit_chimney(-1.2, -21.7, _g + 24.13, 0.82, GRYF_ASHLAR)
	_pod_gryfami_street(kit_front_out(body[0], body[1], _out(body, body[0], body[1])), true)
	_pod_gryfami_street(kit_front_out(body[6], body[0], _out(body, body[6], body[0])), false)
	for i in [2, 5]:
		var a := body[i]
		var b := body[i + 1]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("office_rows", GRYF_EAVE)
		kit_panes(_spread(1.6, width - 1.6, 8 if i == 2 else 4),
				[_g + 5.5, _g + 10.6, _g + 15.7], 1.16, 2.03, GRYF_GLASS)


## The two street rhythms share the same tall arcaded base and alternating stone heads.
func _pod_gryfami_street(width: float, square: bool) -> void:
	var g := _g
	var square_rhythm := [1.24, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 1.24]
	var rhythm := square_rhythm if square else [1.18, 0.88, 0.94, 0.94, 0.94, 0.88, 1.18]
	var bays := kit_rhythm(0.23, width - 0.23, rhythm)
	var trim := GRYF_WALL.darkened(0.14)
	var shop_frame := GRYF_ASHLAR.darkened(0.42)
	kit_ledge(0.13, width - 0.13, g + 0.08, 0.28, GRYF_ASHLAR.darkened(0.17))
	kit_shade(0.13, width - 0.13, g + 4.86, 0.19, GRYF_ASHLAR)
	kit_ledge(0.11, width - 0.11, g + 8.93, 0.36, trim, 0.24)
	kit_shade(0.24, width - 0.24, g + 8.91, 0.18, GRYF_ASHLAR)
	kit_ledge(0.08, width - 0.08, g + 19.64, 0.47, trim, 0.31)
	kit_shade(0.27, width - 0.27, g + 19.62, 0.32, GRYF_WALL)
	for i in bays.size():
		var u: float = bays[i]
		var end := i == 0 or i == bays.size() - 1
		if square and i == 5:
			kit_gateway(u, g + 0.14, 3.05, 1.27, GRYF_ASHLAR)
			kit_lobby(u - 1.12, u + 1.12, 3.18, Color("#c7a984"))
		else:
			kit_night("retail_podium" if i in [2, 7] else "hotel_grid", GRYF_EAVE)
			kit_tenement_window(u, g + 0.55, 2.62, 1.12 if end else 0.91,
					shop_frame, GRYF_ASHLAR, Head.ARCH, GRYF_GLASS, Bars.NONE)
		kit_night("office_rows", GRYF_EAVE)
		kit_casement(u, g + 5.49, 2.47, 0.77, GRYF_FRAME, GRYF_GLASS, Bars.CROSS)
		kit_tenement_window(u, g + 10.43, 2.64, 0.83 if end else 0.72, GRYF_FRAME, trim,
				Head.GABLE if i % 2 == 0 else Head.HOOD, GRYF_GLASS, Bars.CROSS)
		kit_casement(u, g + 15.86, 2.47, 0.70, GRYF_FRAME, GRYF_GLASS, Bars.CROSS, false)
		if end or (not square and i == 3):
			kit_balcony_run(u - 1.24, u + 1.24, g + 10.37, Rail.SOLID, trim, trim, 0.93, GRYF_WALL)
		if square and end:
			kit_balcony_run(u - 1.24, u + 1.24, g + 5.42, Rail.SOLID, trim, trim, 0.93)
			kit_lesenes(u - 1.13, u + 1.13, g + 6.48, g + 8.65, 2, trim, 0.26)
		if i + 1 < bays.size():
			var between := (u + float(bays[i + 1])) * 0.5
			kit_lesenes(between - 0.27, between + 0.27, g + 11.55, g + 19.15, 1, trim, 0.38)
	for u: float in [1.25, width - 1.25]:
		_pod_gryfami_griffin(u, g + 20.11, 1.0 if u < width * 0.5 else -1.0)


## Small bronze ornaments flank the street ends of the domed pavilions.
func _pod_gryfami_griffin(u: float, y: float, direction: float) -> void:
	var profile := PackedVector2Array([Vector2(-0.60, 0.0), Vector2(0.54, 0.0),
			Vector2(0.44, 0.42), Vector2(0.72, 0.55), Vector2(0.48, 0.62), Vector2(0.41, 0.84),
			Vector2(0.18, 0.76), Vector2(0.04, 0.49), Vector2(-0.15, 0.90), Vector2(-0.57, 1.08),
			Vector2(-0.39, 0.59), Vector2(-0.24, 0.39), Vector2(-0.66, 0.46), Vector2(-0.79, 0.31)])
	var indices := Geometry2D.triangulate_polygon(profile)
	var normal := Vector3(_b.x, 0.0, _b.y)
	var uv := Vector2(-1.0, -1.0)
	for k in range(0, indices.size(), 3):
		var points := PackedVector3Array()
		for j in 3:
			var q := profile[indices[k + j]]
			var p := _w(u + direction * q.x, 0.22)
			points.append(Vector3(p.x, y + q.y, p.y))
		_tri(points[0], points[1], points[2], normal, PAL_BRONZE, uv, uv, uv, -1.0, false)
		_tri(points[0], points[1], points[2], -normal, PAL_BRONZE, uv, uv, uv, -1.0, false)


## The shallow upper slopes share a ridge at the turn from the square into Bracka.
func _pod_gryfami_ridge(upper_eave: PackedVector2Array, zinc: Color) -> void:
	var vertices := PackedVector3Array()
	for p in upper_eave:
		vertices.append(Vector3(p.x, _g + 23.4, p.y))
	for p: Vector2 in [_w(2.75, -8.85), _w(33.0, -8.85), _w(-1.5, -22.7)]:
		vertices.append(Vector3(p.x, _g + 24.5, p.y))
	var facets: Array[Vector3i] = [
		Vector3i(0, 1, 8), Vector3i(0, 8, 7), Vector3i(1, 2, 8), Vector3i(2, 3, 7),
		Vector3i(2, 7, 8), Vector3i(3, 4, 9), Vector3i(3, 9, 7), Vector3i(4, 5, 9),
		Vector3i(5, 6, 9), Vector3i(6, 0, 7), Vector3i(6, 7, 9),
	]
	var roof_uv := Vector2(-1.0, -1.0)
	for facet in facets:
		var a := vertices[facet.x]
		var b := vertices[facet.y]
		var c := vertices[facet.z]
		var normal := (b - a).cross(c - a).normalized()
		_tri(a, b, c, normal, zinc, roof_uv, roof_uv, roof_uv, -1.0)


const SMOLNA_WALL := Color("#e8e4dc")
const SMOLNA_STONE := Color("#a9a296")
const SMOLNA_FRAME := Color("#fffdf7")
const SMOLNA_GLASS := Color("#596e80")
const SMOLNA_EAVE := 19.6

## Smolna 40 has a zinc mansard on its historic L and a flat modern wing across the atrium.
func _build_indigo(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(Vector2(-195.2, 163.9), Vector2(-165.7, 154.2))
	var zinc := Color("#939ca5")
	var slate := Color("#65707b")
	var ground := _g - 0.9
	var eave := _g + SMOLNA_EAVE
	var historic := _lpoly([[0.0, 0.0], [31.05, 0.0], [30.72, -13.4], [12.4, -13.4],
			[12.4, -30.8], [14.82, -32.0], [14.8, -38.92], [-2.12, -38.7]])
	_prism(historic, ground, eave, SMOLNA_WALL, Color.TRANSPARENT)
	_lbox(8.84, 0.17, 2.89, 0.55, ground, eave, SMOLNA_WALL, M_STONE, slate)
	_lbox(27.77, 0.10, 2.88, 0.39, ground, eave, SMOLNA_WALL, M_STONE, slate)
	var roof_edge := _inset_ring(historic, -0.18)
	var shoulder := _inset_ring(historic, 1.75)
	var crest := _inset_ring(historic, 3.7)
	_slope(historic, roof_edge, eave, shoulder, _g + 23.15, slate)
	_slope(historic, shoulder, _g + 23.15, crest, _g + 24.6, zinc)
	_cap(crest, _g + 24.6, zinc)

	var deck := _g + 23.5
	var modern := _lpoly([[21.8, -13.15], [30.32, -13.15], [29.35, -32.2],
			[29.06, -38.76], [18.91, -38.63], [19.06, -31.8], [21.8, -31.0]])
	var service_base := _g + 3.2
	_prism(modern, ground, service_base, SMOLNA_WALL.darkened(0.08), Color.TRANSPARENT)
	for i in modern.size():
		var a := modern[i]
		var b := modern[(i + 1) % modern.size()]
		var cladding := SMOLNA_WALL.darkened(0.12) if i in [1, 2] else Color("#59636b")
		_wall(a, b, service_base, deck, _out(modern, a, b), cladding)
	_cap(modern, deck, Color("#71777d"))
	_lbox(25.4, -25.8, 1.95, 7.0, deck, _g + 24.8, slate, M_STONE, slate)
	_lbox(24.1, -35.6, 3.85, 2.55, deck, _g + 24.15, slate, M_STONE, zinc.darkened(0.08))

	var atrium := _lrect(Rect2(12.16, -31.25, 10.0, 18.15))
	var spring := _g + 21.4
	var shoulder_atrium := _lrect(Rect2(13.18, -31.25, 7.96, 18.15))
	var crest_atrium := _lrect(Rect2(15.22, -31.25, 3.88, 18.15))
	var roof_blue := Color("#596f84")
	_prism(atrium, ground, spring, Color("#64717b"), Color.TRANSPARENT)
	_frustum(atrium, spring, shoulder_atrium, _g + 22.2, roof_blue)
	_frustum(shoulder_atrium, _g + 22.2, crest_atrium, _g + 22.7, roof_blue, roof_blue)
	for at: Vector2 in [Vector2(7.5, -1.72), Vector2(28.5, -1.72),
			Vector2(0.25, -13.5), Vector2(0.55, -35.9)]:
		_lbox(at.x, at.y, 1.95, 1.62, eave - 0.3, _g + 24.28, slate, M_STONE, Color("#72969a"))
	_collide(outline)
	var west_dormers := [_w(-1.70, -13.5), _w(-1.40, -35.9)]
	var west_right := _b
	_indigo_street(kit_front_out(historic[0], historic[1], _out(historic, historic[0], historic[1])), true)
	kit_face(-0.10)
	kit_casements([7.5, 28.5], [_g + 20.52], 2.76, 1.28, SMOLNA_FRAME, SMOLNA_GLASS, Bars.MULLION, false)
	var west := kit_front_out(historic[7], historic[0], _out(historic, historic[7], historic[0]))
	_indigo_street(west, false)
	_indigo_letters(west - 0.67, _g + 9.47)
	for p: Vector2 in west_dormers:
		kit_front(p, p + west_right)
		kit_night("hotel_grid", 24.28)
		kit_casement(0.0, _g + 20.52, 2.76, 1.10, SMOLNA_FRAME, SMOLNA_GLASS, Bars.MULLION, false)

	var rear := kit_front_out(historic[6], historic[7], _out(historic, historic[6], historic[7]))
	kit_night("hotel_grid", SMOLNA_EAVE)
	kit_casements(kit_rhythm(1.15, rear - 1.15, [-0.55, 1.0, 1.0, -0.55]),
			[_g + 1.53, _g + 5.8, _g + 10.47, _g + 15.23],
			1.88, 0.65, SMOLNA_FRAME, SMOLNA_GLASS, Bars.MULLION)
	var annex := kit_front_out(modern[3], modern[4], _out(modern, modern[3], modern[4]))
	kit_night("office_rows", 23.5)
	for u: float in kit_rhythm(0.35, annex - 0.35, [1.2, 1.2, -0.4]):
		kit_curtain(u - 1.36, u + 1.36, service_base + 0.35, deck - 0.7, 1.36, 4.9,
				SMOLNA_GLASS, Color("#49545d"), Color("#869098"))
	kit_ledge(0.22, annex - 0.22, service_base - 0.02, 0.22, SMOLNA_STONE, 0.15)
	kit_shade(0.26, annex - 0.26, deck - 0.37, 0.28, SMOLNA_WALL)


## Smolna's two projecting triples and the west face with its deeper corner bays.
func _indigo_street(width: float, smolna: bool) -> void:
	var g := _g
	var smolna_rhythm := [0.9, 0.9, 1.5, 0.9, 0.9, 0.9, 0.9, 0.9, 1.5]
	var rhythm := smolna_rhythm if smolna else [1, 1, 1, 1.55, 1, 1, 1, 1, 1, 1.55]
	var bays := kit_rhythm(0.15, width - 0.17, rhythm)
	kit_night("hotel_grid", SMOLNA_EAVE)
	kit_ledge(0.1, width - 0.1, g + 0.24, 0.57, SMOLNA_STONE)
	for y: float in [4.43, 9.05, 14.05, 19.23]:
		kit_ledge(0.12, width - 0.12, g + y, 0.22, SMOLNA_WALL.darkened(0.13), 0.26)
		kit_shade(0.19, width - 0.19, g + y - 0.03, 0.21, SMOLNA_WALL)
	for i in bays.size():
		var u: float = bays[i]
		var broad: bool = rhythm[i] > 1.4
		if smolna and broad:
			kit_face(0.72 if i == 2 else 0.49)
		var half := 1.17 if broad else 0.60
		var bars := Bars.THIRDS if broad else Bars.CROSS
		if smolna and i == 5:
			kit_gateway(u, g + 0.12, 2.73, 1.03, SMOLNA_STONE)
			kit_lobby(u - 0.90, u + 0.90, 2.72, Color("#b39b7f"))
		elif i % 2 == 0 or broad:
			kit_tenement_window(u, g + 0.96, 1.87, half, SMOLNA_FRAME, SMOLNA_STONE,
					Head.ARCH, SMOLNA_GLASS, Bars.MULLION)
		else:
			kit_casement(u, g + 1.09, 2.18, half, SMOLNA_FRAME, SMOLNA_GLASS, Bars.MULLION, false)
		kit_casement(u, g + 5.39, 2.60, half, SMOLNA_FRAME, SMOLNA_GLASS,
				bars if broad else Bars.MULLION)
		kit_tenement_window(u, g + 10.18, 2.61, half, SMOLNA_FRAME, SMOLNA_STONE,
				Head.HOOD if broad else Head.GABLE, SMOLNA_GLASS, bars)
		kit_casement(u, g + 15.17, 2.43, half, SMOLNA_FRAME, SMOLNA_GLASS, bars, false)
		if broad:
			var terrace := 1.41 if smolna else 1.43
			kit_balcony_run(u - terrace, u + terrace, g + 10.1, Rail.SOLID, SMOLNA_STONE,
					SMOLNA_WALL, 0.73, SMOLNA_WALL)
			if smolna:
				kit_balcony_run(u - terrace, u + terrace, g + 5.31, Rail.SOLID, SMOLNA_STONE,
						SMOLNA_WALL, 0.61, SMOLNA_WALL)
		kit_face(0.0)


## A vertical wall sign in warm ivory, with each contiguous glyph stroke one kit light strip.
func _indigo_letters(u: float, bottom: float) -> void:
	const PITCH := 0.134
	var height := bottom
	kit_face(0.19)
	for letter in "HOTEL SMOLNA":
		var glyph := PixelFont.pixels(letter)
		var width := PixelFont.char_width(letter)
		for row in range(PixelFont.BODY, PixelFont.BODY + 7):
			var start := -1
			for x in width + 1:
				if Vector2i(x, row) in glyph:
					if start < 0:
						start = x
				elif start >= 0:
					var at := u + (float(row - PixelFont.BODY) - 3.0) * PITCH
					kit_edge_line(Vector2(at, height + start * PITCH), Vector2(at, height + x * PITCH),
							Color("#ffe4bf"), PITCH * 0.83)
					start = -1
		height += (width + PixelFont.GAP) * PITCH
	kit_lesenes(u, u, bottom - 0.16, height + 0.02, 1, SMOLNA_GLASS.darkened(0.44), 1.13)


## The palace stops at the two party walls. Only its own strip and the end risalits are rebuilt.
func _build_brzozowski(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(Vector2(-472.6, 186.0), Vector2(-459.0, 225.7))
	var zinc := Color("#90989e")
	var copper := Color("#728e84")
	var eave := _g + 14.8
	var body := _lpoly([[-1.99, 0.0], [42.02, 0.0], [42.10, -16.12], [38.6, -16.05],
			[37.6, -16.9], [36.24, -17.02], [34.63, -15.95], [31.49, -15.9],
			[31.55, -14.08], [9.07, -14.08], [9.05, -15.96], [5.79, -15.99],
			[5.48, -16.98], [3.95, -17.38], [2.05, -16.8], [1.81, -16.08], [-1.99, -16.11]])
	for i in body.size():
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var out := _out(body, a, b)
		if i == 0:
			kit_flood(FLOOD_CREAM)
		_wall(a, b, _g - 0.9, _g + 0.65, out, BRZOZOWSKI_BASE)
		_wall(a, b, _g + 0.65, eave, out, BRZOZOWSKI_WALL)
		_flood = false
	_hip(20.05, -7.04, 22.11, 7.16, eave, 4.0, zinc)
	_hip(3.55, -11.3, 5.62, 6.17, eave, 3.35, zinc.darkened(0.07))
	_hip(36.78, -11.18, 5.36, 5.96, eave, 3.6, zinc.darkened(0.05))
	_hip(38.5, -1.65, 3.58, 1.73, eave + 0.05, 1.55, copper.darkened(0.07))
	for stack: Vector3 in [Vector3(5.8, -6.9, 17.62), Vector3(11.8, -8.3, 17.99),
			Vector3(15.1, -5.5, 17.50), Vector3(19.1, -8.9, 17.66),
			Vector3(23.3, -7.4, 18.23), Vector3(28.4, -8.1, 18.03), Vector3(34.6, -6.9, 17.87)]:
		kit_chimney(stack.x, stack.y, _g + stack.z, 0.98, BRZOZOWSKI_BASE.lightened(0.20))
	var cross_front := _w(19.05, 0.05)
	kit_front(cross_front, cross_front + _b)
	_gable(0.0, -7.5, 0.0, 3.8, eave, 4.1, BRZOZOWSKI_WALL, copper, false)
	_collide(body)
	_brzozowski_court(kit_front_out(body[0], body[1], _out(body, body[0], body[1])))
	for i in [2, 8, 10, 15]:
		var a := body[i]
		var b := body[i + 1]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("public_dark", 14.8)
		var bays := _spread(1.45, width - 1.45, 6) if i == 8 else [width * 0.5]
		kit_panes(bays,
				[_g + 1.9, _g + 6.03, _g + 10.74], 1.20, 2.02, BRZOZOWSKI_GLASS)


const BRZOZOWSKI_WALL := Color("#b3aa9b")
const BRZOZOWSKI_BASE := Color("#80796d")
const BRZOZOWSKI_FRAME := Color("#ebe7dc")
const BRZOZOWSKI_GLASS := Color("#596573")

## Weathered sash fronts and the carriage porch, under light confined to the west courtyard.
func _brzozowski_court(width: float) -> void:
	var g := _g
	var bays := kit_rhythm(0.15, width - 0.15, [1.2, 1, 1, 1, 1.45, 1, 1, 1, 1.2])
	var trim := BRZOZOWSKI_WALL.lightened(0.29)
	var middle: float = bays[4]
	kit_flood(FLOOD_CREAM)
	kit_night("public_dark", 14.8)
	kit_ledge(0.15, width - 0.15, g + 0.26, 0.29, BRZOZOWSKI_BASE)
	kit_ledge(0.12, width - 0.12, g + 4.64, 0.28, trim, 0.22)
	kit_ledge(0.12, width - 0.12, g + 9.65, 0.18, trim, 0.19)
	kit_ledge(0.07, width - 0.07, g + 14.48, 0.32, trim, 0.25)
	kit_shade(0.21, width - 0.21, g + 14.43, 0.26, BRZOZOWSKI_WALL)
	for i in bays.size():
		var u: float = bays[i]
		if i == 4:
			kit_gateway(u, g + 0.2, 2.98, 1.29, trim)
		else:
			kit_casement(u, g + 1.25, 2.51, 0.83, BRZOZOWSKI_FRAME, BRZOZOWSKI_GLASS,
					Bars.CROSS, true, BRZOZOWSKI_BASE)
		kit_tenement_window(u, g + 5.68, 2.81, 0.88, BRZOZOWSKI_FRAME, trim,
				Head.GABLE if i % 2 == 0 else Head.HOOD, BRZOZOWSKI_GLASS, Bars.CROSS)
		kit_tenement_window(u, g + 10.46, 2.33, 0.81, BRZOZOWSKI_FRAME, trim, Head.LINTEL,
				BRZOZOWSKI_GLASS, Bars.CROSS)
	for i in [1, 7]:
		var u: float = bays[i]
		kit_balcony_run(u - 1.52, u + 1.52, g + 5.62, Rail.SOLID, trim, trim, 0.89, BRZOZOWSKI_WALL)
	kit_balcony_run(middle - 3.26, middle + 3.26, g + 4.61, Rail.SOLID, trim, trim, 2.17)
	for offset: float in [-2.75, -1.73, 1.73, 2.75]:
		kit_column(middle + offset, 1.66, g + 0.27, g + 4.43, trim, 0.31)
	kit_ledge(middle - 3.3, middle + 3.3, g - 0.12, 0.38, BRZOZOWSKI_BASE, 2.17)
	kit_ledge(middle - 3.09, middle + 3.09, g + 0.26, 0.15, trim, 1.98)
	_collide(_lrect(Rect2(middle - 3.3, -0.18, 6.6, 2.35)))
	_flood = false


# --- Aleje Jerozolimskie 85, 87 and 91 -------------------------------------------------------

const JER_ORIGIN := Vector2(-1635.0, 761.3)
const JER_AXIS := Vector2(0.943, -0.333)
const JER85_WALL := Color("#e3cc90")
const JER85_ROOF := Color("#686266")
const JER87_WALL := Color("#bab7ac")
const JER87_ROOF := Color("#606468")
const JER91_WALL := Color("#cbb795")
const JER91_ROOF := Color("#646267")


## The OSM perimeter, with a recessed carriage entrance under the west end and a raised attic.
func _build_jer85(site: Dictionary) -> void:
	kit_front(JER_ORIGIN, JER_ORIGIN + JER_AXIS)
	var street := _w(37.0, 0.3)
	_g = map.terrain_height(street.x, street.y)
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	var house := kit_ccw(_lpoly([
		[20.2, 0.3], [53.6, 0.3], [54.0, 32.6], [51.8, 32.7], [51.8, 33.3],
		[49.3, 33.5], [49.2, 36.8], [43.0, 36.6], [43.1, 34.8], [24.3, 35.1],
		[24.3, 30.3], [20.5, 30.6], [20.2, 12.3],
	]))
	var base := kit_ccw(_lpoly([
		[20.2, 0.3], [20.55, 0.3], [20.55, 3.4], [23.6, 3.4], [23.6, 0.3],
		[53.6, 0.3], [54.0, 32.6], [51.8, 32.7], [51.8, 33.3], [49.3, 33.5],
		[49.2, 36.8], [43.0, 36.6], [43.1, 34.8], [24.3, 35.1], [24.3, 30.3],
		[20.5, 30.6], [20.2, 12.3],
	]))
	var annex := kit_ccw(site["zone"][1])
	_prism(base, _g - 1.0, _g + 3.55, JER85_WALL, none)
	_soffit(_lrect(Rect2(20.55, 0.3, 3.05, 3.1)), _g + 3.55, JER85_WALL.darkened(0.24))
	_prism(house, _g + 3.55, _g + 20.7, JER85_WALL, JER85_ROOF)
	_prism(annex, _g - 1.0, _g + 14.2, JER85_WALL.darkened(0.14), JER85_ROOF.darkened(0.07))
	_collide(base)
	_collide(annex)
	var attic := _lrect(Rect2(25.0, 1.7, 23.7, 13.8))
	_prism(attic, _g + 20.7, _g + 22.9, JER85_WALL.lightened(0.1), JER85_ROOF)
	_hip(36.85, 8.6, 11.85, 6.9, _g + 22.9, 0.65, JER85_ROOF)
	for u: float in [24.0, 37.0, 48.0]:
		kit_chimney(u, 19.0, _g + 20.7, 0.8, JER85_WALL.darkened(0.24))
	_jer85_facade(house, annex)


## No. 87's LoD2 roof is 27 m above the street, with a low central upstand and a lower raised link.
func _build_jer87(_site: Dictionary) -> void:
	kit_front(JER_ORIGIN, JER_ORIGIN + JER_AXIS)
	var street := _w(7.2, 0.0)
	_g = map.terrain_height(street.x, street.y)
	_mode = M_STONE
	var office := kit_ccw(_lpoly([
		[0.0, 0.0], [14.4, 0.0], [14.7, 12.5], [15.2, 46.4], [0.4, 46.6],
		[0.3, 24.2], [-1.0, 24.2], [-1.2, 13.2], [0.1, 13.2],
	]))
	var link := kit_ccw(_lpoly([[14.4, 0.16], [20.18, 0.16], [20.18, 12.3], [14.7, 12.5]]))
	_prism(office, _g - 1.0, _g + 26.65, JER87_WALL, JER87_ROOF)
	_prism(link, _g + 3.65, _g + 22.0, JER87_WALL.lightened(0.06), JER87_ROOF)
	_soffit(link, _g + 3.65, JER87_ROOF)
	_collide(office)
	_collide_span(link, _g + 3.65, _g + 22.0)
	_lbox(3.2, 21.0, 1.25, 1.45, _g + 26.65, _g + 28.15, JER87_WALL.darkened(0.13), M_STONE, JER87_ROOF)
	_jer87_facade(office)


## No. 91's ribbed OSM outline becomes a straight wall with individual kit pilasters.
## The same LoD2 run contains the low T behind the avenue house.
func _build_jer91(_site: Dictionary) -> void:
	kit_front(JER_ORIGIN, JER_ORIGIN + JER_AXIS)
	var street := _w(-63.0, -0.45)
	_g = map.terrain_height(street.x, street.y)
	_mode = M_STONE
	var house := _lrect(Rect2(-79.65, -0.45, 33.6, 15.35))
	var attic := _lrect(Rect2(-79.3, 1.7, 32.9, 13.0))
	var rear := kit_ccw(_lpoly([
		[-68.7, 14.9], [-55.1, 14.9], [-55.0, 40.6], [-46.0, 40.6], [-46.0, 67.2],
		[-79.2, 68.2], [-79.4, 40.6], [-74.2, 40.6], [-74.1, 37.5], [-68.5, 37.5],
	]))
	var spine := kit_ccw(_lpoly([[-68.7, 14.92], [-55.1, 14.92], [-55.0, 67.5], [-68.4, 67.9]]))
	_prism(house, _g - 1.0, _g + 25.8, JER91_WALL, JER91_ROOF)
	_prism(attic, _g + 25.8, _g + 29.75, JER91_WALL.darkened(0.07), JER91_ROOF)
	_prism(rear, _g - 1.0, _g + 7.05, JER91_WALL.darkened(0.16), JER91_ROOF)
	_prism(spine, _g + 7.05, _g + 9.8, JER91_WALL.darkened(0.16), JER91_ROOF)
	_hip(-61.84, 41.26, 6.64, 26.28, _g + 9.8, 1.6, JER91_ROOF)
	_hip(-50.55, 53.7, 4.43, 13.0, _g + 7.05, 3.6, JER91_ROOF)
	_hip(-73.83, 54.2, 5.29, 13.4, _g + 7.05, 3.6, JER91_ROOF)
	_collide(house)
	_collide(rear)
	_jer91_facade(house, attic, rear)


## The measured frame along the avenue, with depth increasing into the block.
func _jer_point(u: float, depth: float) -> Vector2:
	return JER_ORIGIN + JER_AXIS * u + Vector2(-JER_AXIS.y, JER_AXIS.x) * depth


## The two pedimented bays, classically paired centre and deep first-floor gallery.
func _jer85_facade(house: PackedVector2Array, annex: PackedVector2Array) -> void:
	var frame := Color("#e4e5d9")
	var stone := Color("#e3d6b3")
	var granite := Color("#a27167")
	var glass := Color("#667f8a")
	var width := kit_front_out(_jer_point(20.2, 0.3), _jer_point(53.6, 0.3), -Vector2(-JER_AXIS.y, JER_AXIS.x))
	kit_night("flats_warm")
	kit_flat(6.0)
	var bays := kit_rhythm(0.15, width - 0.15, [1, 1.45, 1, 1, -0.23, 1, 1, -0.23, 1, 1, 1.45, 1])
	var gallery_from := bays[2] - 1.56
	var gallery_to := bays[7] + 1.56
	for i in bays.size():
		var u := bays[i]
		if i in [1, 8]:
			kit_face(0.33)
			kit_wall(u - 2.05, u + 2.05, _g + 4.3, _g + 20.45, JER85_WALL.lightened(0.04))
			kit_cornice(u - 1.65, u + 1.65, _g + 20.4, stone, 0.24, 0.4)
			kit_pediment(u, 2.0, _g + 20.64, 1.05, stone, JER85_ROOF, 0.29, JER85_WALL.darkened(0.07))
			for y: float in [4.94, 8.7, 12.6, 16.65]:
				kit_casement(u, _g + y, 2.65, 1.22, frame, glass, Bars.TEE, true, stone)
			kit_ledge(u - 2.08, u + 2.08, _g + 4.22, 0.25, stone, 0.29)
			kit_ledge(u - 1.75, u + 1.75, _g + 15.7, 0.19, stone, 0.23)
			kit_face(0.0)
		elif i in [0, 9]:
			for y: float in [4.85, 8.65, 12.55, 16.65]:
				kit_casement(u, _g + y, 2.38, 0.68, frame, glass, Bars.TEE)
				if i == 0 or y > 5.0:
					kit_balcony_run(u - 0.91, u + 0.91, _g + y - 0.22, Rail.SOLID,
							stone.darkened(0.1), stone, 0.76, JER85_WALL)
		else:
			for y: float in [4.64, 8.8, 12.63, 16.53]:
				kit_casement(u, _g + y, 2.43, 0.72, frame, glass, Bars.TEE, true, stone)
			if i in [3, 5]:
				kit_pilaster((u + bays[i + 1]) * 0.5, _g + 8.45, _g + 19.9, stone, 0.55, 0.18)
	kit_balcony_run(gallery_from, gallery_to, _g + 4.42, Rail.SOLID, stone.darkened(0.09), stone, 1.79, JER85_WALL)
	var columns := kit_colonnade(gallery_from + 0.26, gallery_to - 0.26, 9, 1.44,
			_g + 4.42, _g + 8.12, stone.lightened(0.06), 0.22)
	for u: float in columns:
		kit_ledge(u - 0.20, u + 0.20, _g + 3.15, 0.39, stone.darkened(0.2), 0.37)
		kit_ledge(u - 0.22, u + 0.22, _g + 3.54, 0.36, stone.darkened(0.15), 0.75)
		kit_ledge(u - 0.25, u + 0.25, _g + 3.90, 0.34, stone, 1.27)
	kit_cornice(gallery_from + 0.5, gallery_to - 0.5, _g + 8.15, stone, 0.27, 1.70)
	kit_shade(gallery_from, gallery_to, _g + 8.12, 0.36, JER85_WALL)
	kit_ledge(gallery_from, gallery_to, _g + 19.82, 0.3, stone, 0.27)
	kit_ledge(0.08, width - 0.08, _g + 20.47, 0.19, stone, 0.3)

	# Granite blocks, vents, street windows and the two very different entrances.
	var portal := width - 1.88
	kit_ledge(0.03, portal - 1.53, _g - 0.24, 1.15, granite, 0.07)
	kit_face(0.07)
	kit_joints(0.03, portal - 1.53, _g + 0.01, _g + 0.91, 1.45, 0.3, granite)
	kit_panes(kit_rhythm(3.0, portal - 1.6, [1, 1, 1, 1, 1, 1, 1, 1]), [_g + 0.25], 0.46, 0.23,
			Color("#372d28"), 0.08, false)
	kit_face(0.0)
	for i in range(1, bays.size() - 1):
		kit_casement(bays[i], _g + 1.14, 1.98, 0.63, frame, glass, Bars.MULLION)
	kit_face(-2.95)
	kit_gateway(portal, _g + 0.03, 3.02, 1.24, granite.darkened(0.13), false)
	kit_face(-0.48)
	for u: float in kit_rhythm(portal - 1.19, portal + 1.19, [1, 1, 1, 1, 1, 1, 1, 1]):
		kit_ledge(u - 0.028, u + 0.028, _g + 0.18, 2.98, Color("#565450"), 0.06)
	kit_face(0.0)
	kit_canopy(portal, _g + 3.55, 1.52, 0.83, stone, JER85_WALL)
	kit_face(0.10)
	kit_shopfront(bays[0], _g + 0.12, _g + 2.7, 0.83, granite.darkened(0.35), glass, Color("#a15438"))
	kit_lobby(bays[0] - 0.46, bays[0] + 0.35, 2.29, Color("#938570"), true)
	kit_face(0.0)
	kit_ledge(0.37, 0.88, _g + 3.77, 0.36, Color("#41698e"), 0.09)
	kit_face(0.09)
	kit_letters("85", 0.625, _g + 3.84, 0.19, frame)
	kit_face(0.0)

	width = kit_front(_jer_point(48.7, 1.7), _jer_point(25.0, 1.7))
	kit_night("flats_warm")
	kit_flat(6.0)
	kit_casements(kit_rhythm(2.0, width - 2.0, [1, 1, 1, 1, 1, 1]), [_g + 21.12], 1.08, 0.43,
			frame, glass, Bars.MULLION)
	kit_ledge(0.0, width, _g + 22.63, 0.25, stone, 0.54)
	kit_shade(0.0, width, _g + 22.63, 0.24, JER85_WALL)

	# The advertising gable is blind. Only the lower courtyard walls get windows.
	var courtyard_rows := [_g + 1.65, _g + 5.2, _g + 9.3, _g + 13.6, _g + 17.7]
	for ring: PackedVector2Array in [house, annex]:
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var out := _out(ring, a, b)
			if a.distance_to(b) < 4.5 or out.dot(Vector2(-JER_AXIS.y, JER_AXIS.x)) < 0.45:
				continue
			# The lower range covers the middle of the main back wall up to its own roof.
			var rows := courtyard_rows.slice(3) if ring == house else courtyard_rows.slice(0, 3)
			width = kit_front_out(a, b, out)
			kit_night("flats_warm")
			kit_flat(6.0)
			var rhythm := []
			rhythm.resize(maxi(1, roundi(width / 3.1)))
			rhythm.fill(1)
			kit_panes(kit_rhythm(0.45, width - 0.45, rhythm), rows, 1.15, 1.72, glass)
	kit_front(_jer_point(54.0, 32.6), _jer_point(53.6, 0.3))
	kit_ledge(0.03, 32.0, _g - 0.25, 1.15, granite, 0.07)
	kit_ledge(0.02, 32.1, _g + 20.47, 0.19, stone, 0.23)
	kit_face(0.13)
	kit_wall(4.5, 31.2, _g + 3.22, _g + 20.21, Color("#4c4a50"))
	kit_ledge(4.45, 31.25, _g + 3.1, 0.13, stone.darkened(0.34), 0.08)
	kit_face(0.0)


## No. 87's main façade and lower carriageway link are set in distinct planes.
func _jer87_facade(office: PackedVector2Array) -> void:
	var frame := Color("#d9ddda")
	var stone := JER87_WALL.lightened(0.18)
	var granite := Color("#625b53")
	var glass := Color("#637882")
	var rows := [_g + 5.35, _g + 8.57, _g + 11.96, _g + 15.78, _g + 19.17, _g + 22.65]
	var width := kit_front(_jer_point(14.4, 0.0), _jer_point(0.0, 0.0))
	kit_night("office_rows")
	var bays := kit_rhythm(0.44, width - 0.36, [1, 1, 1, 1])
	kit_casements(bays, rows, 2.04, 0.93, frame, glass, Bars.CROSS, true, stone.darkened(0.07))
	for i in range(1, bays.size()):
		kit_pilaster((bays[i - 1] + bays[i]) * 0.5, _g + 7.72, _g + 25.98, stone, 0.52, 0.19)
	for y: float in [7.84, 14.55, 21.81]:
		kit_ledge(0.0, width, _g + y, 0.15, stone, 0.25)
		kit_shade(0.0, width, _g + y, 0.20, JER87_WALL)
	kit_cornice(0.45, width - 0.45, _g + 26.19, stone, 0.4, 0.62)
	kit_shade(0.0, width, _g + 26.1, 0.48, JER87_WALL)
	kit_ledge(0.06, width - 0.06, _g - 0.16, 0.7, granite, 0.10)
	for i in bays.size():
		var u := bays[i]
		kit_shopfront(u, _g + 0.24, _g + 3.76, 1.19, granite.darkened(0.17), glass.darkened(0.08), JER87_WALL)
		if i == 2:
			kit_lobby(u + 0.37, u + 1.01, 3.36, Color("#9a917b"))
			kit_face(0.04)
			kit_letters("PIE", u, _g + 3.91, 0.28, Color("#365054"))
			kit_face(0.0)

	width = kit_front(_jer_point(20.18, 0.16), _jer_point(14.4, 0.16))
	kit_night("office_rows")
	var link_bay := kit_rhythm(0.2, width - 0.25, [1.6])
	kit_casements(link_bay, [_g + 5.35, _g + 8.57, _g + 11.96, _g + 15.4, _g + 18.9],
			1.76, 1.45, frame, glass, Bars.THIRDS)
	kit_ledge(0.04, width - 0.04, _g + 3.65, 0.26, stone, 0.17)
	kit_ledge(0.04, width - 0.04, _g + 21.71, 0.28, stone, 0.25)
	kit_attic(0.2, width - 0.12, _g + 22.0, stone, 0.66)

	# The short west plane and the projecting three bays over the court door.
	width = kit_front(_jer_point(0.0, 0.0), _jer_point(0.1, 13.2))
	kit_night("office_rows")
	bays = kit_rhythm(0.55, width - 0.32, [1, 1, 1, 1, -0.5])
	kit_casements(bays, rows, 1.92, 0.82, frame, glass, Bars.CROSS)
	kit_casements(bays, [_g + 0.9], 2.5, 0.94, granite, glass, Bars.MULLION)
	kit_ledge(0.04, width - 0.04, _g + 7.72, 0.15, stone, 0.18)
	kit_ledge(0.04, width - 0.04, _g + 26.36, 0.22, stone, 0.45)

	width = kit_front(_jer_point(-1.2, 13.2), _jer_point(-1.0, 24.2))
	kit_night("office_rows")
	bays = kit_rhythm(0.4, width - 0.4, [1, 1.14, 1])
	kit_face(0.035)
	kit_wall(0.0, width, _g - 0.2, _g + 26.47, JER87_WALL.lightened(0.11))
	kit_casements(bays, rows, 1.91, 0.89, frame, glass, Bars.CROSS)
	kit_gateway(bays[1], _g + 0.04, 2.87, 0.77, granite.lightened(0.11))
	kit_casements([bays[0], bays[2]], [_g + 1.1], 2.24, 0.81, granite, glass, Bars.MULLION)
	kit_ledge(0.0, width, _g + 7.72, 0.17, stone, 0.26)
	kit_ledge(0.0, width, _g + 26.34, 0.25, stone, 0.43)

	width = kit_front(_jer_point(0.3, 24.2), _jer_point(0.4, 46.6))
	kit_night("office_rows")
	bays = kit_rhythm(0.55, width - 0.55, [1, 1, 1, 1, 1, 1, 1])
	kit_casements(bays, rows, 1.89, 0.76, frame, glass, Bars.MULLION)
	kit_ledge(0.06, width - 0.06, _g + 26.38, 0.23, stone, 0.26)

	for i in office.size():
		var a := office[i]
		var b := office[(i + 1) % office.size()]
		var out := _out(office, a, b)
		if a.distance_to(b) < 10.0 or out.dot(JER_AXIS + Vector2(-JER_AXIS.y, JER_AXIS.x)) < 0.5:
			continue
		# The east link joins the first 12.5 m of the office.
		var depth_axis := Vector2(-JER_AXIS.y, JER_AXIS.x)
		if minf((a - JER_ORIGIN).dot(depth_axis), (b - JER_ORIGIN).dot(depth_axis)) < 12.0:
			continue
		width = kit_front_out(a, b, out)
		kit_night("office_rows")
		var rhythm := []
		rhythm.resize(roundi(width / 3.0))
		rhythm.fill(1)
		kit_panes(kit_rhythm(0.5, width - 0.5, rhythm), rows, 1.42, 1.83, glass)
		kit_ledge(0.05, width - 0.05, _g + 26.41, 0.2, stone, 0.26)
	width = kit_front(_jer_point(0.4, 46.6), _jer_point(15.2, 46.4))
	kit_night("office_rows")
	kit_stair_strip(0.69, _g + 4.03, _g + 23.5, 0.36, granite, glass, 3.25)


## No. 91's projecting masonry ribs and the seven-level avenue elevation.
func _jer91_facade(house: PackedVector2Array, attic: PackedVector2Array, rear: PackedVector2Array) -> void:
	var frame := Color("#dededa")
	var stone := JER91_WALL.lightened(0.1)
	var granite := Color("#956c64")
	var glass := Color("#667a83")
	var blue := Color("#41698e")
	var width := kit_front(_jer_point(-46.05, -0.45), _jer_point(-79.65, -0.45))
	kit_night("office_rows")
	var bays := kit_rhythm(0.25, width - 0.25, [-1.45, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1.45])
	var tall := [_g + 9.26, _g + 13.18]
	var short := [_g + 17.33, _g + 21.14]
	for i in range(1, bays.size()):
		var foot := _g + (4.87 if i == 8 else 0.74)
		kit_pilaster((bays[i - 1] + bays[i]) * 0.5, foot, _g + 25.63, stone, 0.50, 0.39)
	kit_pilaster(bays[0] - 0.87, _g + 0.74, _g + 25.63, stone, 0.50, 0.39)
	kit_casements(bays, [_g + 5.28], 2.23, 0.60, frame, glass.lerp(granite, 0.28), Bars.MULLION)
	kit_casements(bays, tall, 2.23, 0.60, frame, glass, Bars.MULLION)
	kit_casements(bays, short, 1.85, 0.61, frame, glass, Bars.MULLION, true)
	for y: float in [15.91, 25.61]:
		kit_cornice(0.49, width - 0.49, _g + y, stone, 0.30, 0.77)
		kit_shade(0.0, width, _g + y, 0.42, JER91_WALL)
	kit_ledge(0.04, width - 0.04, _g - 0.20, 0.58, granite.darkened(0.38), 0.1)
	var portal := (bays[7] + bays[8]) * 0.5
	kit_ledge(0.06, portal - 1.27, _g + 0.39, 0.39, granite, 0.09)
	kit_ledge(portal + 1.27, width - 0.05, _g + 0.39, 0.39, granite, 0.09)
	for i in bays.size():
		if i in [7, 8]:
			continue
		var u := bays[i]
		kit_casement(u, _g + 1.52, 2.19, 0.53, granite.darkened(0.35), glass.darkened(0.19), Bars.THIRDS, false)
		kit_ledge(u - 0.61, u + 0.61, _g + 1.01, 0.34, blue, 0.10)
	kit_gateway(portal, _g + 0.02, 2.79, 1.22, granite, false)
	kit_lobby(portal - 0.86, portal + 0.84, 2.48, Color("#999078"))
	kit_gateway(width - 1.35, _g + 0.03, 3.38, 0.91, granite.darkened(0.26), false)
	kit_ledge(width - 1.62, width - 1.06, _g + 3.81, 0.37, blue, 0.09)
	kit_face(0.09)
	kit_letters("91", width - 1.34, _g + 3.89, 0.19, frame)
	kit_face(0.0)
	# The stone panel over the door keeps the relief's asymmetrical silhouettes.
	kit_face(0.11)
	kit_wall(portal - 1.45, portal + 1.45, _g + 3.10, _g + 4.84, stone.darkened(0.1))
	for i in 5:
		var u := portal + (i - 2) * 0.43
		var y := _g + 3.33 + 0.09 * (i % 2)
		kit_ledge(u - 0.12, u + 0.12, y, 0.79 + 0.10 * (i % 3), stone, 0.07)
		kit_ledge(u - 0.09, u + 0.09, y + 0.91 + 0.09 * (i % 3), 0.19, stone.lightened(0.05), 0.08)
	kit_face(0.0)

	width = kit_front(_jer_point(-46.4, 1.7), _jer_point(-79.3, 1.7))
	kit_night("office_rows")
	kit_ribbon(0.26, width - 0.26, _g + 26.49, 1.89, 1.79, frame, glass)
	kit_ledge(0.02, width - 0.02, _g + 29.42, 0.23, JER91_ROOF, 0.28)
	kit_shade(0.0, width, _g + 29.42, 0.4, JER91_WALL)

	# Keep the side walls quiet, with smaller windows and stair lights on the courtyard.
	for ring: PackedVector2Array in [house, attic, rear]:
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var out := _out(ring, a, b)
			if a.distance_to(b) < 4.5 or ring != rear and out.dot(Vector2(-JER_AXIS.y, JER_AXIS.x)) < 0.45:
				continue
			width = kit_front_out(a, b, out)
			kit_night("office_rows")
			var rhythm := []
			rhythm.resize(roundi(width / 2.6))
			rhythm.fill(1)
			var rows := [_g + 5.28] + tall + short
			if ring == rear:
				rows = [_g + 1.32, _g + 4.25]
				var spine_corner := _jer_point(-55.1, 14.9)
				if out.dot(JER_AXIS) > 0.9 and minf(a.distance_to(spine_corner), b.distance_to(spine_corner)) < 0.02:
					var stair := width - 0.6 - (width - 1.2) * 0.5 / rhythm.size()
					rhythm[-1] = -1
					kit_stair_strip(stair, _g + 0.95, _g + 7.02, 0.41, frame, glass, 2.1)
			elif ring == attic:
				rows = [_g + 26.78]
			kit_panes(kit_rhythm(0.6, width - 0.6, rhythm), rows, 1.18, 1.55, glass)

# --- Nowy Świat 15/17 at Rondo de Gaulle'a -----------------------------------------------------

const NS15_CORNER := Vector2(-257.9, 229.5)
const NS15_ALEJE := Vector2(-0.939693, 0.342020)
const NS15_WALL := Color("#ded2b9")
const NS15_WING := Color("#c8b29e")
const NS15_BASE := Color("#8e8172")
const NS15_COPPER := Color("#7e9176")
const NS15_FRAME := Color("#383532")
const NS15_GLASS := Color("#4e595e")
const NS15_HONEY := Color("#ffd088")
const NS15_PLAN := [
	[0.0, 0.0], [24.49, 0.0], [24.65, 16.35], [16.82, 16.35],
	[16.69, 26.93], [2.62, 26.71], [1.18, 14.58], [0.27, 14.46],
]
const NS15_HOUSE_EAVE := 12.55
const NS15_WING_EAVE := 11.45
const NS15_HOUSE_RIDGE := 15.40
const NS15_WING_RIDGE := 14.45


func _find_nowy_swiat15() -> void:
	# The map joins the green wings and connector in one unnamed retail outline.
	for part: Dictionary in data["buildings"]:
		if part.get("kind") != "retail":
			continue
		var raw := _pts(part["p"])
		if not Geometry2D.is_point_in_polygon(Vector2(-272.0, 224.0), raw):
			continue
		# The hull also captures the box centre of the old L-shaped LoD2 mesh.
		_add_site("nowy_swiat15", [raw, Geometry2D.convex_hull(raw)])
		sites[-1]["raw"] = raw
		sites[-1]["box"] = (sites[-1]["box"] as Rect2).grow(3.2)
		return


func _ns15_frame() -> void:
	_o = NS15_CORNER
	_a = NS15_ALEJE
	_b = Vector2(-_a.y, _a.x)


func _build_nowy_swiat15(_site: Dictionary) -> void:
	_ns15_frame()
	var ring := _lpoly(NS15_PLAN)
	var house_at := _w(12.0, 6.0)
	var wing_at := _w(9.0, 21.0)
	var house_g: float = map.terrain_height(house_at.x, house_at.y)
	var wing_g: float = map.terrain_height(wing_at.x, wing_at.y)
	var gh := house_g + NS15_HOUSE_EAVE
	var gw := wing_g + NS15_WING_EAVE
	_mode = M_STONE
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var wing := i >= 3 and i <= 6
		_g = wing_g if wing else house_g
		var out := _out(ring, a, b)
		var belt := _g + (4.7 if i == 0 else 4.45)
		_wall(a, b, _g - 0.65, belt, out, NS15_BASE)
		_wall(a, b, belt, gw if wing else gh, out, NS15_WING if wing else NS15_WALL)
	# The wide house's cornice follows both public faces and returns to the roof valley.
	_g = house_g
	var house := _lpoly([[0.0, 0.0], [24.49, 0.0], [24.65, 16.35], [0.27, 16.35]])
	kit_cornice_ring(house, gh - 0.31, NS15_WALL.darkened(0.12), 0.31, 0.56)
	_ns15_roof(house_g, wing_g)
	# The connector belongs to this plot and stops at the next block's wall. Leave clear
	# space below the soffit at street level.
	var link := _lpoly([[24.55, 3.8], [32.03, 3.8], [32.03, 10.25], [24.60, 10.25]])
	var middle := _centre(link)
	_g = map.terrain_height(middle.x, middle.y)
	_prism(link, _g + 3.4, _g + 6.75, Color("#a79783"), Color("#626764"), M_STONE, M_STONE)
	_soffit(link, _g + 3.4, NS15_FRAME)
	var link_w := kit_front_out(link[0], link[1], _out(link, link[0], link[1]))
	kit_ledge(0.03, link_w - 0.03, _g + 3.40, 0.18, NS15_FRAME, 0.22)
	kit_ledge(0.06, link_w - 0.06, _g + 6.49, 0.23, NS15_BASE, 0.27)
	# The surviving mosaic beats sit over the opening; use abstract stone insets.
	_kquad(0.37, link_w - 0.37, _g + 3.78, _g + 6.36, 0.03, Color("#715b55"))
	for i in 7:
		var x := 0.78 + i * 0.92
		var tone := [Color("#ad886e"), Color("#502f2d"), Color("#b4a18d")][i % 3] as Color
		_kquad(x, x + 0.68, _g + 4.12 + 0.25 * (i % 3), _g + 5.57 + 0.21 * (i % 2), 0.065, tone)
	_collide_span(link, _g + 3.4, _g + 6.75)
	_ns15_frame()
	# Three shallow treads and the landing against the glazed front.
	_g = house_g
	for step in 3:
		var front := -3.6 + 0.63 * step
		_prism(_lrect(Rect2(0.23, front, 24.03, 0.63)), _g - 0.55, _g + 0.12 + 0.14 * step,
				NS15_BASE, Color("#aaa08d"), M_STONE, M_STONE)
	var landing := _lrect(Rect2(0.23, -1.71, 24.03, 1.71))
	_prism(landing, _g - 0.55, _g + 0.52, NS15_BASE, Color("#b2aa9a"), M_STONE, M_STONE)
	_collide_span(_lrect(Rect2(0.23, -3.6, 24.03, 3.6)), _g - 0.55, _g + 0.12)
	_collide(ring)
	_ns15_facades(ring, house_g, wing_g)


## Roof slopes above both ranges. The lower ridge enters the back pitch of the high hip.
func _ns15_roof(house_g: float, wing_g: float) -> void:
	var heel := house_g + NS15_HOUSE_EAVE
	var ridge := house_g + NS15_HOUSE_RIDGE
	var a := Vector3(-0.56, heel, -0.56)
	var b := Vector3(25.03, heel, -0.56)
	var c := Vector3(25.21, heel, 16.91)
	var d := Vector3(-0.29, heel, 16.91)
	var east := Vector3(7.45, ridge, 7.8)
	var west := Vector3(17.55, ridge, 7.8)
	kit_seamed_pitch(a, b, east, west, NS15_COPPER)
	kit_seamed_pitch(b, c, west, west, NS15_COPPER.darkened(0.06))
	kit_seamed_pitch(c, d, west, east, NS15_COPPER.darkened(0.09))
	kit_seamed_pitch(d, a, east, east, NS15_COPPER)
	var low := wing_g + NS15_WING_EAVE
	var high := wing_g + NS15_WING_RIDGE
	var near_east := Vector3(0.62, low, 14.46)
	var far_east := Vector3(2.02, low, 26.80)
	var far_west := Vector3(17.13, low, 27.03)
	var near_west := Vector3(17.21, low, 14.46)
	var near_ridge := Vector3(8.65, high, 10.85)
	var far_ridge := Vector3(9.70, high, 24.57)
	kit_seamed_pitch(near_east, far_east, near_ridge, far_ridge, NS15_COPPER.lightened(0.04))
	kit_seamed_pitch(far_east, far_west, far_ridge, far_ridge, NS15_COPPER)
	kit_seamed_pitch(far_west, near_west, far_ridge, near_ridge, NS15_COPPER.darkened(0.07))
	_ns15_roof_fittings(c, west, near_east, far_east, near_ridge)


## Two street orders around the corner and the photographed courtyard opening.
func _ns15_facades(ring: PackedVector2Array, house_g: float, wing_g: float) -> void:
	var fronts := [
		[ring[1], ring[0], [1, 1, 1, 1, 1, 1, 1], house_g, true, true],
		[ring[0], ring[7], [1, 1, 1, 1], house_g, true, false],
		[ring[6], ring[5], [1, 1, 1, 1], wing_g, false, false],
	]
	for f: Array in fronts:
		_g = f[3]
		var high: bool = f[4]
		var south: bool = f[5]
		var wide := kit_front(f[0], f[1])
		kit_flat(0.0)  # Profile: public_dark
		kit_night("public_dark")
		var inset := 0.53 if high else 0.34
		var axes := kit_rhythm(inset, wide - inset, f[2])
		var stride: float = axes[1] - axes[0]
		var stone := NS15_WALL if high else NS15_WING
		var deck := _g + (5.03 if high else 4.72)
		var top := _g + (NS15_HOUSE_EAVE if high else NS15_WING_EAVE)
		var tall := 3.35 if high else 2.92
		var hw := 0.90 if high else 0.83
		var sills := [deck + 0.16]
		kit_casements(axes, sills, tall, hw, NS15_FRAME, NS15_GLASS, Bars.CROSS, false, stone.darkened(0.26))
		kit_casements(axes, [deck + (4.84 if high else 4.89)], 1.12 if south else 0.77, hw,
				NS15_FRAME, NS15_GLASS, Bars.MULLION, false, stone.darkened(0.22))
		kit_shade(0.09, wide - 0.09, top - 0.31, 0.25, stone)
		if high:
			kit_lesenes(0.18, wide - 0.18, deck + 0.15, top - 0.76, axes.size() + 1,
					stone.lightened(0.14), 0.30)
			kit_ledge(0.08, wide - 0.08, deck - 0.92, 0.65, NS15_BASE.lightened(0.22), 0.34)
			kit_ledge(0.04, wide - 0.04, deck - 0.27, 0.095, NS15_FRAME, 0.45)
			kit_balcony_run(0.085, wide - 0.085, deck, Rail.RAKED_WIRE, NS15_FRAME, stone.darkened(0.17), 0.48)
			var pier_axes: Array[float] = []
			for k in range(1, axes.size()):
				pier_axes.append((axes[k - 1] + axes[k]) * 0.5)
			kit_pier_slots(pier_axes, _g + (0.52 if south else 0.12), deck - 0.91, 0.63, 0.22,
					NS15_BASE.lightened(0.12), false)
			for k in axes.size():
				var c: float = axes[k]
				var sill := _g + (0.56 if south else 0.18)
				var display := k % 3 != (2 if south else 1)
				kit_display_window(c, sill, deck - 0.96, stride * 0.35, NS15_FRAME,
						NS15_GLASS.lerp(NS15_HONEY, 0.12) if display else NS15_GLASS, display, k == 0 or k == 3)
				if k % 2 == 0:
					var p := _w(c, 0.061)
					var direction := Vector3(_b.x, 0.0, _b.y)
					_disc(Vector3(p.x, deck + 4.24, p.y), direction, 0.28, 10, stone.darkened(0.25))
					p += _b * 0.039
					_disc(Vector3(p.x, deck + 4.24, p.y), direction, 0.19, 8, stone.lightened(0.12))
				else:
					kit_ledge(c - hw, c + hw, deck + 3.99, 0.47, stone.darkened(0.22), 0.1)
			if south:
				# Incised fascia. The game's inscription follows the photographed spacing.
				kit_face(0.34)
				var captions := ["WARSZAWA", "PO", "ODBUDOWIE"]
				var centres := [5.0, 12.4, 19.9]
				for k in captions.size():
					kit_letters(captions[k], centres[k], deck - 0.73, 0.34, NS15_BASE.darkened(0.27))
		else:
			kit_ledge(0.05, wide - 0.05, top - 0.23, 0.22, stone.darkened(0.12), 0.42)
			kit_lesenes(0.07, wide - 0.07, top - 0.40, top - 0.24, 29, stone.darkened(0.28), 0.12)
			kit_ledge(0.0, wide, deck - 0.28, 0.17, stone.darkened(0.14), 0.18)
			kit_balcony_run(axes[1] - 0.82, axes[2] + 0.82, deck, Rail.IRON, NS15_FRAME,
					stone.darkened(0.17), 0.88)
			kit_joints(0.08, wide - 0.08, _g + 0.15, deck - 0.29, wide, 0.5, NS15_BASE)
			var entrance := (axes[1] + axes[2]) * 0.5
			kit_face(0.05)  # Lift the shop frames clear of the base course joints.
			kit_display_window(axes[0], _g + 0.30, deck - 0.98, 0.99, NS15_FRAME, NS15_GLASS, true)
			kit_display_window(entrance, _g + 0.10, deck - 0.91, 0.99, NS15_FRAME, NS15_GLASS, false, true)
			kit_display_window(axes[3], _g + 0.30, deck - 0.98, 0.99, NS15_FRAME, NS15_GLASS, true)
			kit_face(0.0)
			var crest := _w(entrance, 0.06)
			_disc(Vector3(crest.x, deck - 0.53, crest.y), Vector3(_b.x, 0.0, _b.y), 0.23, 10,
					stone.lightened(0.2))
		kit_ledge(0.02, wide - 0.02, _g - 0.12, 0.63 if south else 0.26, NS15_BASE.darkened(0.2), 0.12)
	_g = house_g
	kit_front_out(ring[2], ring[3], _out(ring, ring[2], ring[3]))
	kit_night("public_dark")
	kit_panes([4.5], [_g + 5.6], 3.15, 1.75, NS15_GLASS)


## Roof glass and vents sit on the same planes as the copper.
func _ns15_roof_fittings(eave: Vector3, ridge: Vector3, wing_eave: Vector3, wing_far: Vector3,
		wing_ridge: Vector3) -> void:
	var trim := NS15_COPPER.darkened(0.35)
	var fall := Vector2(0.0, (ridge.y - eave.y) / (ridge.z - eave.z))
	var court_light := Vector2(18.3, 13.45)
	var court_y := eave.y + fall.y * (court_light.y - eave.z)
	kit_pitch_rooflight(Vector3(court_light.x, court_y, court_light.y), Vector2(1.30, 1.55), fall, trim, NS15_GLASS)
	for p: Vector2 in [Vector2(10.8, 2.6), Vector2(19.9, 3.8), Vector2(13.7, 2.1)]:
		var y := eave.y + (ridge.y - eave.y) * (p.y + 0.56) / (ridge.z + 0.56)
		kit_chimney(p.x, p.y, y - 0.33, 0.83, trim, 0.43)
	for p: Vector2 in [Vector2(19.2, 14.6), Vector2(20.1, 14.7), Vector2(21.0, 14.8), Vector2(22.1, 15.0)]:
		var y := eave.y + fall.y * (p.y - eave.z)
		kit_chimney(p.x, p.y, y - 0.46, 1.22, NS15_COPPER.lightened(0.06), 0.57)

	var n := (wing_far - wing_eave).cross(wing_ridge - wing_eave)
	var slope := Vector2(-n.x, -n.z) / n.y
	for p: Vector2 in [Vector2(5.2, 17.95), Vector2(5.4, 20.6), Vector2(6.15, 23.25)]:
		var y := wing_eave.y + slope.dot(p - Vector2(wing_eave.x, wing_eave.z))
		kit_pitch_rooflight(Vector3(p.x, y + 0.055, p.y), Vector2(1.42, 1.24), slope, trim, NS15_GLASS)
	var west := Vector2(12.4, 20.55)
	var west_slope := Vector2(-0.39, -0.005)
	var west_y := wing_ridge.y + west_slope.dot(west - Vector2(wing_ridge.x, wing_ridge.z))
	kit_pitch_rooflight(Vector3(west.x, west_y, west.y), Vector2(1.42, 1.33), west_slope, trim, NS15_GLASS)
	var dormer := Vector2(3.38, 22.65)
	var dormer_y := wing_eave.y + slope.dot(dormer - Vector2(wing_eave.x, wing_eave.z))
	_g = wing_eave.y - NS15_WING_EAVE
	kit_night("public_dark")
	kit_dormer(_wl(dormer), -_a, dormer_y, NS15_COPPER, trim, NS15_GLASS)

# --- Pałac Kossakowskich, Nowy Świat 19 --------------------------------------------------------
# Spec docs/landmarks/specs/kossakowski.md. Plan frame: origin at the south end of the street
# face, u runs north-north-west along it, v points out (east) to Nowy Świat.

const KOS_O := Vector2(-269.6, 203.9)
const KOS_A := Vector2(-0.4075046, -0.9132031)
const KOS_LEN := 40.7357
const KOS_WALL := Color("#ede6d2")
const KOS_BASE := Color("#d9d0b8")
const KOS_FRAME := Color("#f2efe6")
const KOS_GLASS := Color("#46535a")
const KOS_STONE := Color("#e6dfcb")
const KOS_ZINC := Color("#9ea6a9")
const KOS_IRON := Color("#2e2c2b")
const KOS_HONEY := Color("#ffd088")
const KOS_BLUE := Color("#3d63a8")
const KOS_FASCIA := Color("#26478f")
const KOS_SIGN := Color("#cfe6ff")
const KOS_BRICK := Color("#8c5d4c")
const KOS_EAVE := 14.5
const KOS_RIDGE := 17.0
const KOS_PAV_EAVE := 16.5
const KOS_PAV_RIDGE := 19.0
const KOS_DEPTH := 14.5
const KOS_PASSAGE := 12.0
## The mapped ring in the frame (u, v): the street face, the slanted north end, the rear wings.
const KOS_PLAN := [
	[0.0, 0.0], [40.74, 0.0], [42.52, -16.51], [42.62, -17.23], [33.86, -17.96], [33.56, -14.59],
	[27.1, -14.4], [27.0, -15.87], [13.31, -15.85], [13.25, -14.24], [-0.1, -14.5],
]


func _find_kossakowski() -> void:
	for part: Dictionary in data["buildings"]:
		if part.get("name") != "Pałac Kossakowskich":
			continue
		var raw := _pts(part["p"])
		_add_site("kossakowski", [raw, Geometry2D.convex_hull(raw)])
		sites[-1]["raw"] = raw
		sites[-1]["box"] = (sites[-1]["box"] as Rect2).grow(2.0)
		return


func _kos_frame() -> void:
	_o = KOS_O
	_a = KOS_A
	_b = Vector2(-_a.y, _a.x)


func _build_kossakowski(_site: Dictionary) -> void:
	_kos_frame()
	var mid := _w(20.0, 1.5)
	var g: float = map.terrain_height(mid.x, mid.y)
	_g = g
	_mode = M_STONE
	var ring := _lpoly(KOS_PLAN)
	var bay := KOS_LEN / 12.0
	var gate := bay * 2.5
	# Walls: the street face in pieces round the gateway, every other edge plain.
	for i in range(1, ring.size()):
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		_wall(a, b, g - 0.9, g + KOS_EAVE, _out(ring, a, b), KOS_WALL)
	var piece := [[0.0, gate - 2.0], [gate + 2.0, 40.74]]
	for p: Array in piece:
		_wall(_w(p[0], 0.0), _w(p[1], 0.0), g - 0.9, g + 4.6, _b, KOS_BASE)
		_wall(_w(p[0], 0.0), _w(p[1], 0.0), g + 4.6, g + KOS_EAVE, _b, KOS_WALL)
	_wall(_w(gate - 2.0, 0.0), _w(gate + 2.0, 0.0), g + 5.35, g + KOS_EAVE, _b, KOS_WALL)
	# The passage's dark back wall and the roof caps of the rear wings.
	_wall(_w(gate + 1.6, -KOS_PASSAGE), _w(gate - 1.6, -KOS_PASSAGE), g - 0.9, g + 5.2, _b, Color("#16181a"))
	_cap(_lpoly([[13.25, -14.3], [27.0, -14.3], [27.0, -15.87], [13.31, -15.85]]), g + KOS_EAVE, KOS_ZINC)
	_cap(_lpoly([[33.56, -14.5], [42.5, -14.5], [42.62, -17.23], [33.86, -17.96]]), g + KOS_EAVE, KOS_ZINC)
	# The two end pavilions: an attic storey over the cornice and a hip each.
	var south := [[0.0, 0.0], [bay * 2.0, 0.0], [bay * 2.0, -KOS_DEPTH], [-0.1, -KOS_DEPTH]]
	var north := [[bay * 10.0, 0.0], [40.74, 0.0], [42.43, -KOS_DEPTH], [bay * 10.0, -KOS_DEPTH]]
	for pav: Array in [south, north]:
		_prism(_lpoly(pav), g + KOS_EAVE, g + KOS_PAV_EAVE, KOS_WALL, Color(0, 0, 0, 0))
		_kos_hip(pav, g)
	_kos_range_roof(g, bay)
	_kos_facade(g, bay, gate)
	var hole := KOS_PLAN.duplicate()
	hole.insert(1, [gate - 1.6, 0.0])
	hole.insert(2, [gate - 1.6, -KOS_PASSAGE])
	hole.insert(3, [gate + 1.6, -KOS_PASSAGE])
	hole.insert(4, [gate + 1.6, 0.0])
	_collide(_lpoly(hole))


## A hipped zinc roof over a four-corner pavilion (front left, front right, rear right, rear left,
## in the frame): a short ridge, the eaves 0.4 m out of the walls.
func _kos_hip(pav: Array, g: float) -> void:
	var pts: Array[Vector2] = []
	for q: Array in pav:
		pts.append(Vector2(q[0], q[1]))
	var centre := (pts[0] + pts[1] + pts[2] + pts[3]) * 0.25
	var eave: Array[Vector3] = []
	for p: Vector2 in pts:
		var d := (p - centre).normalized()
		var q := p + d * 0.4
		eave.append(Vector3(q.x, g + KOS_PAV_EAVE, q.y))
	var front := (pts[0] + pts[1]) * 0.5
	var rear := (pts[2] + pts[3]) * 0.5
	var r0 := front.lerp(rear, 0.32)
	var r1 := front.lerp(rear, 0.68)
	var ry := g + KOS_PAV_RIDGE
	var a := Vector3(r0.x, ry, r0.y)
	var b := Vector3(r1.x, ry, r1.y)
	kit_seamed_pitch(eave[0], eave[1], a, a, KOS_ZINC, 1.2)
	kit_seamed_pitch(eave[3], eave[0], b, a, KOS_ZINC.darkened(0.05), 1.2)
	kit_seamed_pitch(eave[1], eave[2], a, b, KOS_ZINC.darkened(0.05), 1.2)
	kit_seamed_pitch(eave[2], eave[3], b, b, KOS_ZINC.darkened(0.08), 1.2)
	if pav[0][0] < 1.0:
		# One skylight on the front hip, on the slope.
		var slope := (ry - eave[0].y) / (eave[0].z - r0.y)
		var sv := -2.2
		kit_pitch_rooflight(Vector3((r0.x + r1.x) * 0.5, eave[0].y + slope * (eave[0].z - sv), sv),
				Vector2(1.1, 1.3), Vector2(0.0, -slope), KOS_ZINC.darkened(0.35), KOS_GLASS)


## The long low roof between the pavilions: two pitches to a 17 m ridge, skylights, two chimneys.
func _kos_range_roof(g: float, bay: float) -> void:
	var u0 := bay * 2.0
	var u1 := bay * 10.0
	var e := g + KOS_EAVE
	var r := g + KOS_RIDGE
	kit_seamed_pitch(Vector3(u0, e, -0.2), Vector3(u1, e, -0.2), Vector3(u0, r, -7.4), Vector3(u1, r, -7.4), KOS_ZINC, 1.2)
	kit_seamed_pitch(Vector3(u1, e, -KOS_DEPTH), Vector3(u0, e, -KOS_DEPTH), Vector3(u1, r, -7.4), Vector3(u0, r, -7.4),
			KOS_ZINC.darkened(0.06), 1.2)
	var slope := (KOS_RIDGE - KOS_EAVE) / (KOS_DEPTH - 7.4)
	for u: float in [12.5, 19.5, 26.0]:
		var v := -10.2
		kit_pitch_rooflight(Vector3(u, r + slope * (v + 7.4), v), Vector2(1.3, 1.5), Vector2(0.0, slope),
				KOS_ZINC.darkened(0.35), KOS_GLASS)
	for u: float in [12.0, 28.5]:
		kit_chimney(u, -7.4, r - 0.3, 2.2, KOS_BRICK, 0.9)


func _kos_facade(g: float, bay: float, gate: float) -> void:
	var width := kit_front(KOS_O, KOS_O + KOS_A * KOS_LEN)
	kit_flat(0.0)  # Profile: palace_warm
	kit_night("palace_warm")
	var axes := kit_rhythm(0.0, width, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	var left := gate - 2.0
	var right := gate + 2.0
	# Ground floor: rustication, a string course, the gateway.
	kit_bands(0.0, left, g, g + 4.6, 0.55, KOS_BASE)
	kit_bands(right, width, g, g + 4.6, 0.55, KOS_BASE)
	kit_ledge(0.0, left, g + 4.6, 0.4, KOS_STONE, 0.12)
	kit_ledge(right, width, g + 4.6, 0.4, KOS_STONE, 0.12)
	kit_open_portal(gate, g - 0.65, g + 3.6, g + 5.35, 1.6, 2.0, KOS_PASSAGE, KOS_BASE)
	_collide(_lrect(Rect2(left, -KOS_PASSAGE, 0.4, KOS_PASSAGE)))
	_collide(_lrect(Rect2(right - 0.4, -KOS_PASSAGE, 0.4, KOS_PASSAGE)))
	_kos_shops(g, axes, bay)
	# First floor: tall windows, alternating hoods, a flat pilaster on every pier.
	for k in 12:
		var head := Head.GABLE if k % 2 == 0 else Head.SEGMENTAL
		kit_tenement_window(axes[k], g + 5.4, 2.3, 0.62, KOS_FRAME, KOS_STONE, head, KOS_GLASS, Bars.CROSS)
	for k in range(1, 12):
		var pier := bay * k
		kit_lesenes(pier - 0.3, pier + 0.3, g + 5.05, g + 8.9, 1, KOS_STONE, 0.6)
	# Second floor: shorter windows, and a small statue on a plinth on every pier.
	kit_casements(axes, [g + 10.0], 1.4, 0.55, KOS_FRAME, KOS_GLASS, Bars.MULLION, true)
	for k in range(1, 12):
		var u := bay * k
		_lbox(u, 0.18, 0.26, 0.18, g + 9.1, g + 9.55, KOS_STONE)
		var foot := PackedVector2Array()
		var head_r := PackedVector2Array()
		for s in 6:
			var an := TAU * s / 6.0
			foot.append(_w(u + cos(an) * 0.24, 0.18 + sin(an) * 0.24))
			head_r.append(_w(u + cos(an) * 0.12, 0.18 + sin(an) * 0.12))
		_frustum(foot, g + 9.55, head_r, g + 11.2, KOS_STONE, KOS_STONE.lightened(0.05))
	# Iron balconies over the south pavilion's first bay and the door under the flag.
	for k: int in [0, 7]:
		kit_balcony_run(axes[k] - 1.6, axes[k] + 1.6, g + 5.3, Rail.IRON, KOS_IRON, KOS_STONE, 1.0)
	# Pavilions' attic windows and their own cornice.
	for pair: Array in [[0, 1], [10, 11]]:
		kit_casements([axes[pair[0]], axes[pair[1]]], [g + 14.9], 1.0, 0.5, KOS_FRAME, KOS_GLASS, Bars.MULLION, false)
		kit_cornice(bay * pair[0], bay * (pair[1] + 1), g + 16.0, KOS_STONE, 0.5, 0.7)
	# The main cornice with its modillions, and the balustrade on top with a finial on each pier.
	kit_cornice(0.0, width, g + 14.0, KOS_STONE, 0.5, 0.9)
	kit_face(0.14)
	kit_lesenes(0.3, width - 0.3, g + 13.6, g + 14.0, 60, KOS_BASE.darkened(0.08), 0.2)
	kit_face(0.7)
	var b0 := bay * 2.0
	var b1 := bay * 10.0
	kit_attic(b0, b1, g + KOS_EAVE, KOS_STONE, 1.1, Attic.BALUSTRADE)
	var n := maxi(1, roundi((b1 - b0) / 3.0))
	for k in n + 1:
		var u := b0 + 0.2 + (b1 - b0 - 0.4) * float(k) / float(n)
		var foot := PackedVector2Array()
		var top := PackedVector2Array()
		for s in 6:
			var an := TAU * s / 6.0
			foot.append(_w(u + cos(an) * 0.17, 0.68 + sin(an) * 0.17))
			top.append(_w(u + cos(an) * 0.09, 0.68 + sin(an) * 0.09))
		_frustum(foot, g + KOS_EAVE + 1.2, top, g + KOS_EAVE + 2.0, KOS_STONE, KOS_STONE)
	kit_face(0.0)


## The ground floor's shop bays from the south: a blue-lit pane and the balcony bay, the gateway
## (built by the caller), a wall bay, the PIJALNIA shop over two bays, two doors, the café and the
## north pavilion's shop and entrance.
func _kos_shops(g: float, axes: Array, bay: float) -> void:
	var glass := KOS_GLASS.lerp(KOS_HONEY, 0.12)
	kit_face(0.05)
	kit_display_window(axes[0], g + 0.55, g + 3.7, 0.95, KOS_FRAME, KOS_BLUE, true)
	kit_display_window(axes[1], g + 0.55, g + 3.7, 1.35, KOS_FRAME, KOS_BLUE, true)
	# Pijalnia: two wide lit panes, a blue fascia over both bays with the parody name.
	for k: int in [4, 5]:
		kit_display_window(axes[k], g + 0.55, g + 3.6, 1.3, KOS_FRAME, glass, true)
	var f0: float = axes[4] - bay * 0.5
	var f1: float = axes[5] + bay * 0.5
	_kquad(f0, f1, g + 3.65, g + 4.5, 0.1, KOS_FASCIA, M_NIGHT_LAMP)
	kit_face(0.08)
	kit_letters("WÓDKI I PIANY", (f0 + f1) * 0.5, g + 3.72, 0.22, KOS_SIGN, M_LAMP)
	kit_face(0.05)
	var at := _w((f0 + f1) * 0.5, 0.16)
	signs.append(["PIJALNIA", Vector3(at.x, g + 4.12, at.y), Vector3(_b.x, 0.0, _b.y),
			3.2 / Neon.length_of("PIJALNIA"), KOS_SIGN])
	kit_display_window(axes[6], g + 0.1, g + 3.0, 0.55, KOS_FRAME, KOS_GLASS, false, true)
	kit_display_window(axes[7], g + 0.1, g + 3.0, 0.6, KOS_FRAME, KOS_GLASS, false, true)
	for k: int in [8, 9]:
		kit_display_window(axes[k], g + 0.55, g + 3.4, 1.25, KOS_FRAME, glass, true)
		kit_face(0.02)
		kit_canopy(axes[k], g + 3.95, 1.3, 0.9, Color("#4c5a6a"), KOS_BASE)
		kit_face(0.05)
	kit_display_window(axes[10], g + 0.55, g + 3.6, 1.3, KOS_FRAME, glass, true)
	kit_display_window(axes[11], g + 0.1, g + 3.4, 1.1, KOS_FRAME, KOS_GLASS, false, true)
	kit_face(0.0)


# --- Al. Jerozolimskie 28 --------------------------------------------------------------------

# Plan from the south-east corner: u follows Aleje west, v reaches into the courtyard.
const AJ28_ORIGIN := Vector2(-285.0, 248.24)
const AJ28_AXIS := Vector2(-0.939693, 0.342020)
const AJ28_PLAN := [
	[0.0, 0.0], [45.98, 0.0], [45.98, 12.58], [35.26, 12.58], [35.26, 14.0],
	[23.26, 14.0], [23.26, 12.60], [12.46, 12.60], [12.46, 16.92],
	[13.62, 16.92], [13.62, 26.94], [0.0, 26.94],
]
const AJ28_ATTIC := Rect2(7.40, 1.45, 38.58, 10.94)
const AJ28_WALL := Color("#a88b71")
const AJ28_BASE := Color("#ccbda2")
const AJ28_TRIM := Color("#96836d")
const AJ28_FRAME := Color("#bcbdb3")
const AJ28_GLASS := Color("#394650")
const AJ28_COURT := Color("#9a9387")
const AJ28_DECK := Color("#a48a73")
const AJ28_REAR_ROOF := Color("#686d75")
const AJ28_EAVE := 20.16
const AJ28_ATTIC_EAVE := 23.5
const AJ28_RIDGE := 26.13


func _find_aleje28() -> void:
	var raw := _outline_at(Vector2(-309.0, 247.0))
	if raw.is_empty():
		return
	# LoD2 uses the centre of its box, which can sit in the notch of an L-shaped ring.
	_add_site("aleje28", [raw, Geometry2D.convex_hull(raw)])
	sites[-1]["raw"] = raw


func _build_aleje28(_site: Dictionary) -> void:
	_o = AJ28_ORIGIN
	_a = AJ28_AXIS
	_b = Vector2(-_a.y, _a.x)
	var ring := _lpoly(AJ28_PLAN)
	var attic := _lrect(AJ28_ATTIC)
	var street := _w(23.0, 0.0)
	var street_ground: float = map.terrain_height(street.x, street.y)
	var eave := street_ground + AJ28_EAVE
	var shop_head := street_ground + 4.75
	_mode = M_STONE
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var mid := (a + b) * 0.5
		var foot: float = minf(map.terrain_height(mid.x, mid.y),
				minf(map.terrain_height(a.x, a.y), map.terrain_height(b.x, b.y))) - 0.75
		var out := _out(ring, a, b)
		var public_front := i == 0 or i == ring.size() - 1
		_wall(a, b, foot, shop_head, out, AJ28_BASE if public_front else AJ28_COURT.darkened(0.12))
		if i == ring.size() - 1:
			_wall(a, b, shop_head, street_ground + 8.81, out, AJ28_BASE.darkened(0.08))
			_wall(a, b, street_ground + 8.81, eave, out, AJ28_WALL.lightened(0.07))
		else:
			_wall(a, b, shop_head, eave, out, AJ28_WALL if i == 0 else AJ28_COURT)
	_cap(ring, eave, AJ28_REAR_ROOF.darkened(0.15))
	kit_ledge_ring(ring, eave - 0.24, 0.20, AJ28_TRIM.darkened(0.13), 0.36)
	kit_ledge_ring(ring, eave + 0.28, 0.17, AJ28_BASE.darkened(0.06), 0.18)
	_parapet(ring, eave, 0.28, AJ28_TRIM)
	_collide(ring)
	_aj28_roof(attic, street_ground)
	_aj28_south(ring[1], ring[0], street_ground)
	_aj28_east(ring[0], ring[-1], street_ground)
	_aj28_court(ring, street_ground)
	_aj28_attic_faces(attic, street_ground)


## The return's flat deck wraps the east hip. The continuous ridge meets no. 30 at the west wall.
func _aj28_roof(attic: PackedVector2Array, ground: float) -> void:
	_g = ground
	var top := ground + AJ28_ATTIC_EAVE
	var peak := ground + AJ28_RIDGE
	var deck := ground + AJ28_EAVE
	_cap(_lrect(Rect2(0.22, 0.22, 7.11, 26.50)), deck + 0.045, AJ28_DECK)
	_prism(attic, deck, top, AJ28_WALL, Color.TRANSPARENT, M_STONE)
	var a := Vector3(AJ28_ATTIC.position.x - 0.16, top, AJ28_ATTIC.position.y - 0.16)
	var b := Vector3(AJ28_ATTIC.end.x, top, a.z)
	var c := Vector3(b.x, top, AJ28_ATTIC.end.y + 0.16)
	var d := Vector3(a.x, top, c.z)
	var east := Vector3(12.25, peak, 5.55)
	var west := Vector3(b.x, peak, east.z)
	var silver := Color("#a4a9ac")
	kit_seamed_pitch(a, b, east, west, silver, 2.5)
	kit_seamed_pitch(c, d, west, east, AJ28_REAR_ROOF, 1.65)
	kit_seamed_pitch(d, a, east, east, silver.darkened(0.12), 2.5)
	var p := _w(b.x, b.z)
	var q := _w(c.x, c.z)
	var r := _w(west.x, west.z)
	var uv := Vector2(-1.0, -1.0)
	_tri(Vector3(p.x, top, p.y), Vector3(q.x, top, q.y), Vector3(r.x, peak, r.y),
			Vector3(_a.x, 0.0, _a.y), AJ28_COURT, uv, uv, uv, -1.0)
	for stack: Vector3 in [Vector3(13.5, 10.4, 1.04), Vector3(17.7, 9.2, 0.95),
			Vector3(24.85, 8.3, 1.22), Vector3(25.83, 8.1, 1.36), Vector3(26.8, 8.8, 0.97),
			Vector3(31.3, 10.1, 0.93), Vector3(38.5, 9.65, 0.86), Vector3(43.15, 10.6, 0.9)]:
		var y := lerpf(peak, top, (stack.y - west.z) / (c.z - west.z))
		kit_chimney(stack.x, stack.y, y - 0.27, stack.z, AJ28_REAR_ROOF.lightened(0.24), 0.65)


func _aj28_south(a: Vector2, b: Vector2, ground: float) -> void:
	_g = ground
	var width := kit_front(a, b)
	kit_flat(0.0)  # Profile: office_rows
	kit_night("office_rows")
	var axes := kit_rhythm(0.48, width - 0.48, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	var bays := axes.slice(0, 13)
	var corner := axes.slice(13)
	var pitch := axes[1] - axes[0]
	var piers: Array[float] = []
	for u: float in bays:
		piers.append(u - pitch * 0.5)
	var order_end: float = bays[-1] + pitch * 0.5
	piers.append(order_end)
	kit_pier_slots(piers, ground + 8.98, ground + 19.78, 0.41, 0.135,
			AJ28_WALL.lightened(0.16), false)
	kit_face(0.135)
	for u in piers:
		kit_lesenes(u - 0.135, u + 0.135, ground + 9.19, ground + 9.68, 1, AJ28_TRIM, 0.26)
	kit_face(0.0)
	kit_ledge(0.09, order_end + 0.17, ground + 8.81, 0.17, AJ28_TRIM, 0.12)
	kit_casements(bays, [ground + 9.64, ground + 13.21, ground + 16.73], 1.93, 0.55,
			AJ28_FRAME, AJ28_GLASS, Bars.NONE, true, AJ28_TRIM)
	for u: float in bays:
		kit_tenement_window(u, ground + 5.88, 2.17, 0.60, AJ28_FRAME, AJ28_TRIM.darkened(0.09),
				Head.BRACKET_HOOD, AJ28_GLASS, Bars.NONE)
	kit_joints(order_end + 0.25, width - 0.10, ground + 4.66, ground + 8.84, width, 0.58, AJ28_WALL)
	kit_face(0.045)
	for u: float in corner:
		for y: float in [ground + 5.73, ground + 9.47]:
			kit_tenement_window(u, y, 1.97, 0.54, AJ28_FRAME, AJ28_TRIM, Head.HOOD, AJ28_GLASS, Bars.NONE)
	kit_casements(corner, [ground + 13.21, ground + 16.73], 1.85, 0.52,
			AJ28_FRAME, AJ28_GLASS, Bars.NONE, true, AJ28_TRIM)
	kit_face(0.0)
	kit_shade(0.08, width - 0.08, ground + 19.9, 0.24, AJ28_WALL)
	kit_ledge(0.04, width - 0.04, ground + 4.61, 0.23, AJ28_BASE.lightened(0.10), 0.23)
	kit_ledge(0.05, width - 0.05, ground + 4.34, 0.14, AJ28_BASE.darkened(0.14), 0.09)
	kit_joints(0.07, width - 0.09, ground + 0.47, ground + 4.30, width, 0.50, AJ28_BASE)
	kit_shade(0.07, width - 0.09, ground + 0.55, 0.55, AJ28_BASE.darkened(0.10))
	kit_face(0.045)
	for u: float in [2.0, 5.4, 8.9, 12.5, 16.5, 19.8, 26.4, 33.1, 38.55]:
		kit_display_window(u, ground + 0.62, ground + 3.81, 0.89, PAL_IRON, AJ28_GLASS)
	kit_display_window(width - 2.94, ground + 0.20, ground + 3.65, 2.25, PAL_BRONZE, AJ28_GLASS, false, true)
	kit_ledge(width - 5.39, width - 0.49, ground + 3.68, 0.20, AJ28_BASE, 0.15)
	_aj28_portals([22.8, 29.55, 36.0])


func _aj28_east(a: Vector2, b: Vector2, street_ground: float) -> void:
	var width := kit_front(a, b)
	var pavement := _w(6.0, 0.0)
	_g = map.terrain_height(pavement.x, pavement.y)
	kit_flat(0.0)  # Profile: office_rows
	kit_night("office_rows")
	var axes := kit_rhythm(0.40, width - 0.40, [1, 1, 1, 1, 1, 1, 1, 1, 1])
	var base := street_ground + 4.75
	var belt := street_ground + 8.81
	var russet := Color("#825c4e")
	kit_ledge(0.04, width - 0.04, base - 0.02, 0.28, russet, 0.13)
	kit_ledge(0.04, width - 0.04, belt - 0.16, 0.34, russet, 0.17)
	kit_joints(0.09, width - 0.07, base + 0.28, belt - 0.14, 1.72, 0.58, AJ28_BASE)
	kit_shade(0.08, width - 0.08, street_ground + 19.90, 0.24, AJ28_WALL)
	kit_face(0.045)
	kit_casements(axes, [street_ground + 5.92], 1.96, 0.51, AJ28_FRAME, AJ28_GLASS,
			Bars.NONE, true, AJ28_TRIM)
	kit_casements(axes, [street_ground + 9.61, street_ground + 13.15, street_ground + 16.71], 1.88,
			0.51, AJ28_FRAME, AJ28_GLASS, Bars.NONE, true, AJ28_TRIM)
	for i: int in [0, 2, 3]:
		kit_display_window(axes[i], _g + 0.42, _g + 3.55, 0.88, PAL_BRONZE, AJ28_GLASS)
	kit_panes(axes.slice(6), [_g + 0.86], 1.17, 2.02, AJ28_GLASS, 0.10)
	_aj28_portals([axes[1]])


## The amber transom is set into the dressed portal above the timber leaf.
func _aj28_portals(positions: Array) -> void:
	var portal := Color("#b28f6b")
	for u: float in positions:
		kit_face(0.075)
		kit_gateway(u, _g + 0.06, 3.12, 0.65, portal, false)
		kit_ledge(u - 1.01, u + 1.01, _g + 3.25, 0.19, portal.lightened(0.13), 0.24)
		kit_lobby(u - 0.53, u + 0.53, 3.10, Color("#ffdcaa"))
		kit_face(0.22)
		kit_door(u, _g + 0.06, 2.22, 0.53, PAL_OAK, PAL_OAK)
	kit_face(0.0)


func _aj28_court(ring: PackedVector2Array, street_ground: float) -> void:
	for i in range(2, ring.size() - 1):
		var a := ring[i]
		var b := ring[i + 1]
		if a.distance_to(b) < 3.0:
			continue
		var centre := (a + b) * 0.5
		_g = map.terrain_height(centre.x, centre.y)
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_flat(0.0)  # Profile: office_rows
		kit_night("office_rows")
		var axes := _spread(0.36, width - 0.36, maxi(1, roundi(width / 3.0)))
		if i == ring.size() - 2:
			axes = kit_rhythm(0.40, width - 0.40, [1, 1, 1, 1])
		kit_panes(axes, [street_ground + 5.78, street_ground + 9.53, street_ground + 13.11,
				street_ground + 16.70], 1.09, 1.86, AJ28_GLASS)


func _aj28_attic_faces(attic: PackedVector2Array, ground: float) -> void:
	_g = ground
	var width := kit_front(attic[1], attic[0])
	for u: float in kit_rhythm(0.28, width - 0.28, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]):
		kit_casement(u, ground + 20.83, 1.48, 0.43, AJ28_FRAME.darkened(0.18), AJ28_GLASS,
				Bars.NONE, false, AJ28_TRIM, false)
	width = kit_front(attic[0], attic[3])
	kit_panes(kit_rhythm(0.38, width - 0.38, [1, 1, 1]), [ground + 20.84], 0.86, 1.47, AJ28_GLASS, 0.05, false)
	width = kit_front(attic[3], attic[2])
	kit_panes(_spread(0.30, width - 0.30, 13), [ground + 20.88], 1.00, 1.51, AJ28_GLASS, 0.05, false)



# --- Pałac Branickich, Nowy Świat 18/20 -----------------------------------------------------

const BRANICKI_NS_CORNER := Vector2(-227.2, 184.3)
const BRANICKI_NS_SMOLNA := Vector2(-199.7, 174.4)
const BRANICKI_NS_EAVE := 12.45
const BRANICKI_NS_WALL := Color("#e9dbc2")
const BRANICKI_NS_PEACH := Color("#c29974")
const BRANICKI_NS_TRIM := Color("#bc9f7f")
const BRANICKI_NS_PLINTH := Color("#a19e98")
const BRANICKI_NS_FRAME := Color("#f5f3e9")
const BRANICKI_NS_GLASS := Color("#667786")
const BRANICKI_NS_ZINC := Color("#9ca7ad")
const BRANICKI_NS_GATE_GLASS := Color("#e4c69e")


## The built volumes stay on the named L and the two unnamed pavilion parcels.
func _find_branicki_ns() -> void:
	var main := _landmark_near("Pałac Branickich", Vector2(-221.0, 162.0), 35.0)
	var south := _outline_at(Vector2(-246.62, 186.38))
	var north := _outline_at(Vector2(-258.0, 155.0))
	if main.size() < 3 or south.size() < 3 or north.size() < 3:
		return
	_add_site("branicki_ns", [main, Geometry2D.convex_hull(main), south, north, Geometry2D.convex_hull(north)])
	# Pick only the built parcels. The replacement hull also covers the LoD2 bounds centre.
	sites[-1]["pick_rings"] = [main, south, north]
	# Include both gate links, the west-facing terrace and the roof overhangs in the bounds.
	sites[-1]["box"] = (sites[-1]["box"] as Rect2).grow(0.65)


## The surveyed corner and party lines establish the frame. Inside offsets simplify small ledges
## in the map outline and leave the parking lane and the western yard open.
func _build_branicki_ns(_site: Dictionary) -> void:
	kit_front(BRANICKI_NS_CORNER, BRANICKI_NS_SMOLNA)
	_mode = M_STONE
	kit_flood(FLOOD_SOFT)
	var main := _lpoly([[0.0, 0.0], [29.23, 0.0], [29.08, -13.73],
			[12.97, -13.73], [12.60, -35.60], [-0.66, -35.60]])
	var south_bounds := Rect2(-28.12, -9.65, 17.84, 9.38)
	var north_bounds := Rect2(-28.92, -47.72, 17.86, 21.44)
	var north_arm_bounds := Rect2(-11.06, -47.37, 7.46, 5.81)
	var south := _lrect(south_bounds)
	var north := _lrect(north_bounds)
	var north_arm := _lrect(north_arm_bounds)
	var gate_fronts := [_w(-10.3, -0.43), _w(-11.12, -35.05)]
	var gate_ends := [_w(0.0, -0.43), _w(-0.64, -35.05)]

	_g = _ground_under(main)
	var main_g := _g
	var eave := _g + BRANICKI_NS_EAVE
	_prism(main, _g - 0.8, _g + 4.55, BRANICKI_NS_PEACH, Color.TRANSPARENT)
	_prism(main, _g + 4.55, eave, BRANICKI_NS_WALL, Color.TRANSPARENT)
	kit_ledge_ring(main, _g - 0.72, 1.30, BRANICKI_NS_PLINTH, 0.07)
	kit_ledge_ring(main, _g + 4.49, 0.23, BRANICKI_NS_TRIM, 0.16)
	kit_cornice_ring(main, eave - 0.20, BRANICKI_NS_TRIM, 0.22, 0.37)
	var hip := _inset_ring(main, 6.09)
	_slope(main, _inset_ring(main, -0.33), eave, hip, _g + 15.20, BRANICKI_NS_ZINC)
	_cap(hip, _g + 15.20, BRANICKI_NS_ZINC)
	for stack: Vector3 in [Vector3(6.5, -30.0, 15.0), Vector3(9.2, -9.0, 14.9), Vector3(24.2, -7.3, 14.8)]:
		kit_chimney(stack.x, stack.y, _g + stack.z, 0.69, BRANICKI_NS_WALL, 0.78)
	for cv: float in [-26.6, -22.4, -18.1, -14.7, -11.0]:
		_lbox(9.94, cv, 0.59, 0.57, _g + 13.29, _g + 13.86,
				BRANICKI_NS_ZINC.darkened(0.14), M_STONE, Color("#5a666c"))
	_collide(main)

	_branicki_ns_pavilion_mass(south, south_bounds, 7.50, 2.05, BRANICKI_NS_WALL)
	_branicki_ns_pavilion_mass(north, north_bounds, 7.50, 2.28, Color("#b77965"))
	_branicki_ns_pavilion_mass(north_arm, north_arm_bounds, 7.15, 1.42, BRANICKI_NS_WALL, false)

	_g = main_g
	_branicki_ns_main_face(main, 0, [1, 1, 1, 1, 1, 1, 1, 1])
	_branicki_ns_main_face(main, 1, [1, 1])
	_branicki_ns_main_face(main, 5, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], true)
	for rear: Vector2i in [Vector2i(2, 4), Vector2i(3, 7)]:
		var a := main[rear.x]
		var b := main[rear.x + 1]
		var span := kit_front_out(a, b, _out(main, a, b))
		kit_night("public_dark", BRANICKI_NS_EAVE)
		var bays := _spread(0.45, span - 0.45, rear.y)
		kit_panes(bays, [_g + 1.52, _g + 5.76], 0.96, 2.14, BRANICKI_NS_GLASS, 0.05, false)
		kit_panes(bays, [_g + 10.40], 0.82, 1.04, BRANICKI_NS_GLASS, 0.05, false)

	_branicki_ns_pavilion_fronts(south, [5, 3, 5, 3], 7.50, false)
	_branicki_ns_pavilion_fronts(north, [0, 4, 5, 5], 7.50, true)
	_branicki_ns_pavilion_fronts(north_arm, [0, 1, 2, 0], 7.15, false)
	_branicki_ns_gate(gate_fronts[0], gate_ends[0], true)
	_branicki_ns_gate(gate_ends[1], gate_fronts[1], false)


func _branicki_ns_pavilion_mass(ring: PackedVector2Array, bounds: Rect2, eave: float,
		rise: float, upper: Color, detached := true) -> void:
	_g = _ground_under(ring)
	var centre := bounds.get_center()
	var half := bounds.size * 0.5
	_prism(ring, _g - 0.72, _g + 3.76, BRANICKI_NS_PEACH, Color.TRANSPARENT)
	_prism(ring, _g + 3.76, _g + eave, upper, Color.TRANSPARENT)
	if detached:
		kit_ledge_ring(ring, _g - 0.68, 1.09, BRANICKI_NS_PLINTH, 0.06)
		kit_ledge_ring(ring, _g + 3.68, 0.15, BRANICKI_NS_TRIM, 0.09)
		kit_cornice_ring(ring, _g + eave - 0.19, BRANICKI_NS_TRIM, 0.19, 0.23)
	_hip(centre.x, centre.y, half.x + 0.22, half.y + 0.22, _g + eave, rise, BRANICKI_NS_ZINC)
	kit_chimney(centre.x - half.x * 0.34, centre.y, _g + eave + rise - 0.36, 0.58,
			BRANICKI_NS_WALL, 0.62)
	if bounds.size.x > 10.0:
		kit_chimney(centre.x + half.x * 0.34, centre.y, _g + eave + rise - 0.36, 0.58,
				BRANICKI_NS_WALL, 0.70)
	_collide(ring)


func _branicki_ns_main_face(ring: PackedVector2Array, edge: int, rhythm: Array, terrace := false) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	var g := _g
	kit_flat(0.0) # Profile: public_dark
	kit_night("public_dark", BRANICKI_NS_EAVE)
	var bays := kit_rhythm(0.73, width - 0.73, rhythm)
	var base_bays := bays.duplicate()
	if terrace:
		base_bays = bays.slice(0, 4) + bays.slice(7)
	kit_casements(base_bays, [g + 1.05], 2.30, 0.69, BRANICKI_NS_FRAME, BRANICKI_NS_GLASS,
			Bars.CROSS, true, Color.TRANSPARENT, [], false)
	kit_casements(bays, [g + 10.35], 1.06, 0.58, BRANICKI_NS_FRAME, BRANICKI_NS_GLASS, Bars.MULLION, false)
	for u: float in bays:
		kit_tenement_window(u, g + 5.66, 2.42, 0.71, BRANICKI_NS_FRAME, BRANICKI_NS_TRIM,
				Head.HOOD, BRANICKI_NS_GLASS, Bars.CROSS)
	for y: float in [1.07, 1.63, 2.19, 2.75, 3.31, 3.87, 4.43]:
		kit_shade(0.055, width - 0.055, g + y, 0.035, BRANICKI_NS_PEACH)
	kit_shade(0.05, width - 0.05, g + BRANICKI_NS_EAVE - 0.58, 0.15, BRANICKI_NS_WALL)
	kit_lesenes(0.045, width - 0.045, g + 4.73, g + 11.68, 2, BRANICKI_NS_TRIM, 0.49)
	for corner: float in [0.045, width - 0.535]:
		for course in 12:
			kit_shade(corner, corner + 0.49, g + 5.0 + 0.59 * course, 0.05, BRANICKI_NS_TRIM, 0.055)
	if terrace:
		_branicki_ns_terrace(bays[5])


func _branicki_ns_pavilion_fronts(ring: PackedVector2Array, counts: Array, eave: float, red := false) -> void:
	_g = _ground_under(ring)
	for i in ring.size():
		var count: int = counts[i]
		if count == 0:
			continue
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark", eave)
		var rhythm := [1.0]
		rhythm.resize(count)
		rhythm.fill(1.0)
		var bays := kit_rhythm(0.39, width - 0.39, rhythm)
		kit_casements(bays, [_g + 0.80], 1.91, 0.62, BRANICKI_NS_FRAME, BRANICKI_NS_GLASS,
				Bars.CROSS, true, Color.TRANSPARENT, [], false)
		kit_casements(bays, [_g + 4.48], 1.60, 0.60, BRANICKI_NS_FRAME, BRANICKI_NS_GLASS,
				Bars.MULLION, false, Color.TRANSPARENT, [], false)
		kit_shade(0.04, width - 0.04, _g + eave - 0.56, 0.14, BRANICKI_NS_TRIM)
		if red:
			kit_lesenes(0.05, width - 0.05, _g + 3.83, _g + eave - 0.74, count + 1, BRANICKI_NS_TRIM, 0.22)


## A shallow terrace over three arches. The glazed door is on the wall behind them.
func _branicki_ns_terrace(middle: float) -> void:
	var g := _g
	var deck := g + 4.53
	var stone := BRANICKI_NS_TRIM
	kit_lobby(middle - 0.77, middle + 0.77, 3.61, BRANICKI_NS_GATE_GLASS)
	kit_face(3.03)
	for k in range(-1, 2):
		var u := middle + 3.1 * k
		kit_open_portal(u, g - 0.12, g + 2.47, deck - 0.16, 1.19, 1.55, 0.73, stone)
		_collide(_lrect(Rect2(u - 1.55, 2.30, 0.36, 0.73)))
		_collide(_lrect(Rect2(u + 1.19, 2.30, 0.36, 0.73)))
	for side: float in [-1.0, 1.0]:
		var pier := middle + side * 4.43
		var end := _lrect(Rect2(pier - 0.22, 0.0, 0.44, 2.30))
		_prism(end, g - 0.12, g + 2.49, stone, stone)
		_collide(end)
	kit_face(0.0)
	kit_balcony_run(middle - 4.76, middle + 4.76, deck, Rail.STONE_BALUSTERS,
			BRANICKI_NS_WALL, stone, 3.23, BRANICKI_NS_PEACH)


## Each gateway has a low wall on either hand and a taller archivolt. Pavilion bounds never
## supply collision across the opening.
func _branicki_ns_gate(a: Vector2, b: Vector2, south: bool) -> void:
	var width := kit_front(a, b)
	var centre := width * 0.51
	var half_open := 1.62
	var half_wall := 2.78
	var depth := 1.06
	_g = _ground_under(_lrect(Rect2(0.0, -depth, width, depth)))
	var g := _g
	var stone := BRANICKI_NS_PEACH
	var trim := BRANICKI_NS_TRIM.lightened(0.13)
	var top := g + 5.45
	var left := centre - half_wall
	var right := centre + half_wall
	for wing: Vector2 in [Vector2(0.0, left), Vector2(right, width)]:
		var wall := _lrect(Rect2(wing.x, -0.69, wing.y - wing.x, 0.65))
		_prism(wall, g - 0.6, g + 2.90, stone, trim)
		kit_ledge(wing.x, wing.y, g + 2.88, 0.23, trim, 0.12)
		_collide(wall)
	kit_open_portal(centre, g - 0.55, g + 3.13, top, half_open, half_wall, depth, stone, trim, south)
	kit_ledge(left - 0.19, right + 0.19, top - 0.02, 0.25, trim, 0.22)
	kit_shade(left, right, top - 0.10, 0.13, stone)
	_collide(_lrect(Rect2(left, -depth, half_wall - half_open, depth)))
	_collide(_lrect(Rect2(centre + half_open, -depth, half_wall - half_open, depth)))
	if south:
		# Slim panes recessed along the jambs leave the open centre visible from Smolna.
		var jambs := [_w(centre - half_open + 0.50, -0.88), _w(centre + half_open - 0.50, -0.88)]
		var mouths := [_w(centre - half_open - 0.03, -0.36), _w(centre + half_open + 0.03, -0.36)]
		kit_front(mouths[0], jambs[0])
		kit_crown_band(g + 2.06, g + 2.94, BRANICKI_NS_GATE_GLASS)
		kit_front(jambs[1], mouths[1])
		kit_crown_band(g + 2.06, g + 2.94, BRANICKI_NS_GATE_GLASS)
