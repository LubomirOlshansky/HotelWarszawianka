extends "res://scripts/landmarks/shared.gd"
## One part of landmarks.gd (rule 5 of tools/check_architecture.py): MDM, Plac Zbawiciela's
## colonnades and Osiedle Latawiec on Aleja Wyzwolenia, moved out of srodmiescie.gd on 2026-12-22 with no
## line changed, when the new facade kit parts took that file's extends chain past 30,000 lines.

const MDM_A := Vector2(0.349, 0.937)
const MDM_STONE := Color("#dfdacc")
## Every roof but two is dark blue-grey felt (3D view, 2026-12-23), with rows of roof windows on it.
const MDM_ROOF := Color("#6b6e74")
## The blocks at Plac Zbawiciela: white eaves and only flues on the roof (3D view, 2026-12-24).
const MDM_FLUE_ROOFS := ["zbawiciela_east", "zbawiciela_west", "nowowiejska"]
const MDM_SLATE := Color("#5d6168")
const MDM_SILVER_ROOF := Color("#b9bfc3")
const MDM_RED_ROOF := Color("#84433f")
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


## The flat roofs of the block being built: [ring, height, colour], lowest first.
var _mdm_crown := MDM_COPPER  # the end pavilions' cornice colour, set per block
var _mdm_decks: Array = []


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


const MDM_TRIM := Color("#e9e4d8")
const MDM_PIER := Color("#d2c7ad")
const MDM_SAND := Color("#cbbd9e")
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

## The yard side of these blocks is ochre plaster, not stone.
const MDM_YARD := {"west_marszalkowska": Color("#c6a07f"), "warynskiego": Color("#c6a07f"), "west_square": Color("#d8bba4"),
	"west_gallery": Color("#bd9470")}
const MDM_ROOF_FRAME := Color("#b9bdc0")
const MDM_ROOF_PANE := Color("#56616c")
const MDM_OCHRE := Color("#b98f69")
## The arcade walk before both Marszałkowska wings: a terrace on paired square piers that stands out
## over the pavement as far as the end pavilions, not a recess (3D view and 2026 street photos).
## Ring edge of each wing, how far out it stands, and its deck's colour.
const MDM_TERRACES := {"west_marszalkowska": [2, 7.0, Color("#b9ab93")], "east_marszalkowska": [5, 7.2, Color("#83868a")]}
const MDM_DECK := 9.75
const MDM_DECK_SLAB := 1.35
## Roof windows and flues: the step along the roof and the clear edge (m).
const MDM_ROOF_STEP := 3.1
const MDM_ROOF_EDGE := 1.7

enum MdmBase { STOREFRONT, ARCHES, PORTICO, LOBBY }
enum MdmWindows { STONE_BAYS, PAIRED, CASEMENTS, PILASTER_PAIRED }

## Edges of each simplified ring, in kit_front_out order. Each face gives the upper-storey
## bay rhythm, tall rows, shop openings, and the base and window treatments.
const MDM_STREETS := {
	"north_approach": {
		2: [[1.2, 1, 1, 1, 1, 1, 1, 1.2], 6, 4, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Marszałkowska north section
		3: [[1.25, 1, 1, 1.14, 1, 1, 1.14, 1, 1, 1.14, 1, 1, 1.14, 1, 1, 1.14, 1, 1, -0.5, 1.25], 6, 12, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Marszałkowska long section
		5: [[1.2, 1, 1, 1.2], 6, 2, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Marszałkowska by Piękna
	},
	"northwest_gate": {
		0: [[1.0, 1.35, 1.35, 1.0], 6, 3, MdmBase.STOREFRONT, MdmWindows.PILASTER_PAIRED],  # Marszałkowska entrance side
		3: [[0.75, 1.35, 1.35, 1.35, 0.75], 6, 3, MdmBase.ARCHES, MdmWindows.PILASTER_PAIRED],  # northwest gateway square front
		7: [[1, 1, -0.45, 1, 1.23, 1.23, 1, -0.5, 1, 1], 6, 4, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Piękna north-facing elevation
	},
	"northeast_gate": {
		2: [[0.75, 1.35, 1.35, 1.35, 0.75], 6, 3, MdmBase.ARCHES, MdmWindows.PILASTER_PAIRED],  # northeast gateway square front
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
		2: [[1.1, 1, 1, 0.95, 1, 1.08, 1, 1.03, 1, 1.03, 1, 1.08, 1, 1, 1.1], 5, 14, MdmBase.PORTICO, MdmWindows.PAIRED],  # Plac Konstytucji east long face (recessed arcade per J4NNP Street View)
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
		9: [[1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0], 5, 7, MdmBase.LOBBY, MdmWindows.PILASTER_PAIRED],  # Hotel MDM square front (7 paired bays between 8 pilasters)
		10: [[1.0, 1.0, 1.0], 5, 3, MdmBase.STOREFRONT, MdmWindows.PILASTER_PAIRED],  # Hotel MDM Marszałkowska return
		6: [[1.1, 1.25], 5, 1, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Hotel MDM Waryńskiego corner
		4: [[1, 1], 5, 1, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Hotel MDM Waryńskiego seam
		3: [[1.18, 1, 1, 1.18], 5, 2, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Hotel MDM Waryńskiego return
	},
	"southeast_gate": {
		2: [[1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0], 5, 7, MdmBase.STOREFRONT, MdmWindows.PILASTER_PAIRED],  # SE gate square front (7 paired bays between pilasters)
		1: [[1.0, 1.0, 1.0], 5, 3, MdmBase.STOREFRONT, MdmWindows.PILASTER_PAIRED],  # SE gate Marszałkowska return
		3: [[1, 1.25, 1.25, 1], 5, 2, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # SE gate east end
	},
	"west_marszalkowska": {
		2: [[1.12, 1, 1, 1, 1.05, 1, 1, 1, 1, 1, 1.08, 1, 1, 1.12], 5, 14, MdmBase.STOREFRONT, MdmWindows.PAIRED],  # Marszałkowska west colonnade
		5: [[1.12, 1.38, 1.12], 5, 2, MdmBase.STOREFRONT, MdmWindows.CASEMENTS],  # Marszałkowska west south pavilion
		6: [[1.15, 1.35, 1.35, 1.15], 5, 1, MdmBase.STOREFRONT, MdmWindows.STONE_BAYS],  # Marszałkowska west end toward Zbawiciela
	},
	"east_marszalkowska": {
		5: [[1.12, 1, 1, 1, 1.05, 1, 1, 1, 1, 1, 1.07, 1, 1, 1.12], 5, 14, MdmBase.STOREFRONT, MdmWindows.PAIRED],  # Marszałkowska east colonnade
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
## Both long square fronts (J4NNP_h135, ZTXz_h270/h315) carry stone-balustrade balconies on row 2
## (third upper storey above the mezzanine) at regular 3-bay intervals.
const MDM_BALCONIES := {
	"east_square": {2: [Vector2i(1, 2), Vector2i(4, 2), Vector2i(7, 2), Vector2i(10, 2), Vector2i(13, 2)]},
	"west_square": {8: [Vector2i(1, 2), Vector2i(4, 2)],
		9: [Vector2i(1, 2), Vector2i(4, 2), Vector2i(7, 2)]},
	"west_marszalkowska": {5: [Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 2), Vector2i(2, 1)]},
	"east_marszalkowska": {0: [Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 2), Vector2i(2, 1)]},
}
## Neon colours measured on F's night photo (2026-12-18, median of the saturated pixels per sign;
## the cores are blown to white, so these are the halo colours).
const MDM_ORANGE := Color("#ed5a11")  # roof MDM
const MDM_HOTEL_VERT := Color("#c06137")  # vertical HOTEL on the corner block
const MDM_DOOR_GOLD := Color("#dfa861")  # HOTEL MDM over the door
const MDM_PUB_PINK := Color("#db785a")  # the pub's own sign
const MDM_SILVER := Color(0.88, 0.92, 0.97)
const MDM_ARCADE_DEPTH := 1.8
const MDM_BAND := 9.5
## Word, anchor, outward direction, height above ground, width and colour.
## Roof MDM (F's real night photo: warm orange; ZTXz_h135/h180: on the east front parapet of Hotel MDM),
## HOTEL MDM over the east-end entrance bay, BYDŁO on the west roof edge, XIAOMY on SE gate, and
## U SZWAGRA on the SW corner pavilion fascia.
const MDM_SIGNS := [
	["MDM", Vector2(-506.4, 1382.2), -MDM_A, 28.8, 8.5, MDM_ORANGE],
	["BYDŁO", Vector2(-526.0, 1390.2), -MDM_A, 30.2, 11.5, MDM_SILVER],
	["XIAOMY", Vector2(-447.0, 1366.0), -MDM_A, 28.9, 11.0, MDM_ORANGE],
	["HOTEL MDM", Vector2(-501.7, 1380.4), -MDM_A, 5.65, 5.0, MDM_DOOR_GOLD],
	["U SZWAGRA", Vector2(-541.1, 1391.9), -MDM_A, 3.06, 4.2, MDM_PUB_PINK],
]
## Vertical HOTEL neon mounted tightly on Hotel MDM's NE (Marszałkowska / square) corner (ZTXz_h090/h135/h180).
const MDM_HOTEL_VERT_AT := Vector2(-496.6, 1378.8)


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
	# Vertical stacked HOTEL letters on Hotel MDM's NE corner, facing Plac Konstytucji.
	var vert_g: float = map.terrain_height(MDM_HOTEL_VERT_AT.x, MDM_HOTEL_VERT_AT.y)
	var vert_out := Vector3(-MDM_A.x, 0.0, -MDM_A.y)
	var hotel_word := "HOTEL"
	for n in hotel_word.length():
		var ch := hotel_word[n]
		var kv := 1.65 / Neon.length_of(ch)
		signs.append([ch, Vector3(MDM_HOTEL_VERT_AT.x, vert_g + 23.6 - float(n) * 2.1, MDM_HOTEL_VERT_AT.y), vert_out, kv, MDM_HOTEL_VERT])


func _mdm_block(block: String, ring: PackedVector2Array, h: float, roof: Color) -> void:
	_g = _ground_under(ring)
	var g := _g
	var arcades: Array[int] = []
	var ground := ring
	var depth := MDM_ARCADE_DEPTH
	if block in ["west_square", "east_square"]:
		var facing_east := Vector2(MDM_A.y, -MDM_A.x)
		var front := -facing_east if block == "east_square" else facing_east
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			if _out(ring, a, b).dot(front) > 0.92 and a.distance_to(b) > 25.0:
				arcades.append(i)
		if not arcades.is_empty():
			ground = ring.duplicate()
			var shifted := {}
			for idx in arcades:
				var next := (idx + 1) % ring.size()
				var inward := -_out(ring, ring[idx], ring[next]) * depth
				if not shifted.has(idx):
					ground[idx] += inward
					shifted[idx] = true
				if not shifted.has(next):
					ground[next] += inward
					shifted[next] = true
			_mode = M_LAMP
			for idx in arcades:
				var next := (idx + 1) % ring.size()
				_soffit(PackedVector2Array([ring[idx], ring[next], ground[next], ground[idx]]), g + 5.8, MDM_SOFFIT_GLOW)
	_mode = M_STONE
	var streets: Dictionary = MDM_STREETS.get(block, {})
	var wall := MDM_PIER if block == "west_gallery" else MDM_STONE
	var yard: Color = MDM_YARD.get(block, MDM_STONE)
	if not arcades.is_empty():
		_mdm_shell(ground, g - 0.8, g + 5.8, streets, MDM_SAND, yard)
	_mdm_shell(ring, g + (5.8 if not arcades.is_empty() else -0.8), g + h, streets, wall, yard)
	_cap(ring, g + h, roof)
	_collide(ground)
	_mdm_decks = [[ring, g + h, roof]]
	_mdm_roofs(block, ring, h, roof)
	_mdm_roof_life(ring, block in MDM_FLUE_ROOFS)
	_g = g
	_mdm_crown = MDM_TRIM if block in MDM_FLUE_ROOFS else MDM_COPPER
	_mdm_elevations(block, ring, streets, h, arcades, depth)
	if MDM_TERRACES.has(block):
		_mdm_terrace(ring, MDM_TERRACES[block])


## Emit the original walls with a centred window grid UV on the courtyard runs.
func _mdm_shell(ring: PackedVector2Array, bottom: float, top: float, streets: Dictionary, street_wall: Color,
		yard := MDM_STONE) -> void:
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
		_wall(a, b, bottom, top, _out(ring, a, b), street_wall if street else yard, uv_origin)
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
		"north_approach":
			_mdm_setback(ring, top, 1.35, 0.85, raised)
			# The green copper edge that runs round the long Marszałkowska wing.
			kit_ledge_ring(ring, top - 0.38, 0.44, MDM_COPPER, 0.42)
		"piękna_wing", "koszykowa_wing", "piekna_north":
			_mdm_setback(ring, top, 1.35, 0.85, raised)
		"east_return":
			_mdm_roof_step(ring, Vector2(-432.7, 1314.3), Vector2(7.5, 13.0), top, 1.2, raised)
		"hotel":
			_mdm_setback(ring, top, 1.05, 1.25, MDM_SLATE.darkened(0.16))
			_mdm_roof_step(ring, Vector2(-502.8, 1389.6), Vector2(9.7, 6.5), top + 1.25, 1.15, MDM_SLATE.darkened(0.1))
			kit_ledge_ring(ring, top - 0.38, 0.44, MDM_COPPER, 0.42)
			_mdm_roof_step(ring, Vector2(-536.1, 1401.0), Vector2(6.2, 7.6), top + 1.25, 0.85, raised)
			_mdm_hotel_court()
		"southeast_gate":
			_mdm_setback(ring, top, 1.25, 1.2, raised)
			_mdm_roof_step(ring, Vector2(-459.1, 1373.1), Vector2(7.0, 5.5), top + 1.2, 0.7, raised)
		"east_marszalkowska":
			_mdm_roof_step(ring, Vector2(-449.0, 1389.5), Vector2(7.0, 7.1), top, 1.4, raised)
			_mdm_roof_step(ring, Vector2(-423.2, 1461.8), Vector2(7.0, 9.0), top, 1.1, raised)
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
			_mdm_decks.append([piece, bottom + height, roof])
			if height >= 1.55:
				_mdm_attic_level(piece, bottom, height)


func _mdm_setback(ring: PackedVector2Array, bottom: float, inset: float, height: float, roof: Color) -> void:
	for piece: PackedVector2Array in Geometry2D.offset_polygon(ring, -inset, Geometry2D.JOIN_MITER):
		if absf(_area(piece)) > 8.0:
			_prism(piece, bottom, bottom + height, MDM_TRIM, roof, M_STONE)
			_mdm_decks.append([piece, bottom + height, roof])


## What the roofs carry in the 3D view: two or three staggered rows of white roof windows with dark
## glass, and flat dark flues between them. Each stands on the highest deck over its spot, clear of
## every edge. `ring` is the block's own outline; the grid follows its longest side.
func _mdm_roof_life(ring: PackedVector2Array, flues_only := false) -> void:
	var longest := 0
	for i in ring.size():
		if ring[i].distance_to(ring[(i + 1) % ring.size()]) > ring[longest].distance_to(ring[(longest + 1) % ring.size()]):
			longest = i
	kit_front(ring[longest], ring[(longest + 1) % ring.size()])
	var box := Rect2(_local(ring[0]), Vector2.ZERO)
	for p in ring:
		box = box.expand(_local(p))
	var inner := Geometry2D.offset_polygon(ring, -MDM_ROOF_EDGE, Geometry2D.JOIN_MITER)
	for column in int(box.size.x / MDM_ROOF_STEP):
		var u := box.position.x + (float(column) + 0.5) * MDM_ROOF_STEP
		# The free width at this spot, so a narrow run between two broad ends still gets two rows.
		for piece: PackedVector2Array in inner:
			for run: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(
					PackedVector2Array([_w(u, box.position.y), _w(u, box.end.y)]), piece):
				var v0 := _local(run[0]).y
				var v1 := _local(run[-1]).y
				var lanes := clampi(roundi((v1 - v0) / 5.0), 1, 5)
				for lane in lanes:
					var v := lerpf(v0, v1, (float(lane) + 0.5) / lanes)
					# shaken off the grid by the spot itself, the same on every phone
					var shake := absi(hash(Vector2i(roundi(_w(u, v).x), roundi(_w(u, v).y))))
					_mdm_roof_thing(u + float(shake % 21 - 10) * 0.11, v + float(shake / 21 % 13 - 6) * 0.1,
							(10 if shake / 300 % 5 < 2 else 6) if flues_only else shake / 300 % 10, inner)


## A white roof window, a dark flue or (10) a long plastered chimney at one spot of the roof frame, by
## `pick`; nothing over an edge.
func _mdm_roof_thing(u: float, v: float, pick: int, inner: Array[PackedVector2Array]) -> void:
	if pick == 6:
		return
	var flue := pick in [1, 4]
	var chimney := pick == 10
	var half := Vector2(0.45, 1.7) if chimney else Vector2(0.42, 1.0) if flue else Vector2(1.45 if pick in [3, 8] else 0.85, 0.75)
	var y := _mdm_deck_under(_rect(u, v, half.x + 0.1, half.y + 0.1), inner)
	if y == -INF:
		return
	if flue or chimney:
		_kbox(u - half.x, u + half.x, v - half.y, v + half.y, y, y + 1.2, Color("#b4aea3") if chimney else Color("#45484d"))
		return
	_kbox(u - half.x, u + half.x, v - half.y, v + half.y, y, y + 0.55, MDM_ROOF_FRAME)
	_mode = M_STONE
	_cap(_rect(u, v, half.x - 0.24, half.y - 0.24), y + 0.62, MDM_ROOF_PANE)


## The height of the one deck that holds the whole footprint, or -INF where a step or an edge cuts it.
func _mdm_deck_under(foot: PackedVector2Array, inner: Array[PackedVector2Array]) -> float:
	var y := -INF
	for p in foot:
		if not inner.any(func(piece: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(p, piece)):
			return -INF
		var at := -INF
		for deck: Array in _mdm_decks:
			if Geometry2D.is_point_in_polygon(p, deck[0]):
				at = maxf(at, deck[1])
		if y != -INF and not is_equal_approx(at, y):
			return -INF
		y = at
	return y


## One Marszałkowska arcade: the flat deck with its stone parapet, the lit ceiling under it and a
## pair of giant square piers at every bay line. Cars drive up to the piers, not through them.
func _mdm_terrace(ring: PackedVector2Array, row: Array) -> void:
	var a := ring[row[0]]
	var b := ring[(int(row[0]) + 1) % ring.size()]
	var w := kit_front_out(a, b, _out(ring, a, b))
	var deep := float(row[1])
	var top := _g + MDM_DECK
	var foot := top - MDM_DECK_SLAB
	var slab := _rect(w * 0.5, deep * 0.5, w * 0.5, deep * 0.5)
	_mode = M_LAMP
	_soffit(slab, foot, MDM_SOFFIT_GLOW)
	_mode = M_STONE
	_kbox(0.0, w, deep - 0.45, deep, foot, top + 0.75, MDM_STONE)
	_cap(slab, top, row[2])
	kit_face(deep)
	kit_ledge(0.0, w, foot + 0.55, 0.24, MDM_TRIM, 0.22)
	kit_ledge(0.0, w, top + 0.62, 0.18, MDM_TRIM, 0.16)
	_collide_span(slab, foot, top + 0.75)
	var bays := 14
	for k in bays + 1:
		var u := lerpf(1.1, w - 1.1, float(k) / bays)
		for side: float in [-0.72, 0.72]:
			_kbox(u + side - 0.42, u + side + 0.42, deep - 0.98, deep - 0.14, _g - 0.5, foot, MDM_TRIM)
		_kbox(u - 1.3, u + 1.3, deep - 1.12, deep, _g - 0.5, _g + 0.75, MDM_PIER)
		_collide(_rect(u, deep - 0.56, 1.3, 0.56))
	kit_face(0.0)


func _mdm_attached_mass(points: Array[Vector2], height: float, roof: Color) -> void:
	var ring := PackedVector2Array(points)
	_mdm_shell(ring, _g - 0.65, _g + height, {}, MDM_STONE, MDM_OCHRE)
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


## Dress the surveyed street elevations with the measured bays and shopfronts.
func _mdm_elevations(block: String, ring: PackedVector2Array, streets: Dictionary, h: float, arcades: Array[int], depth: float) -> void:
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
		var stone_balc := block in ["east_square", "west_square"]
		_mdm_street(streets[i], h, depth if arcades.has(i) else 0.0,
			MDM_BALCONIES.get(block, {}).get(i, []), colonnade_back, stone_balc)
		for shop: Array in Neon.MDM_SHOPS.get(block, []):
			if int(shop[0]) != i:
				continue
			var at := _w(_front_w * float(shop[1]), 0.12)
			var word: String = shop[4]
			signs.append([word, Vector3(at.x, _g + float(shop[3]), at.y), Vector3(_b.x, 0.0, _b.y),
				float(shop[2]) / Neon.length_of(word), shop[6]])
		kit_face(0.0)


func _mdm_street(plan: Array, h: float, depth: float, balconies: Array, colonnade_back: bool, stone_balc := false) -> void:
	var w := _front_w
	var rhythm: Array = plan[0]
	var rows := int(plan[1])
	var shops := int(plan[2])
	var base := int(plan[3])
	var look := int(plan[4])
	var course := MDM_BAND
	var ground := _g
	var roof := ground + h
	var start := ground + 10.4
	var pane_h := minf(1.88, (roof - start - 3.0) / (rows * 1.55))
	var floor := (roof - start - 3.3) / rows
	var attic_y := roof - 2.05
	var cols := kit_rhythm(0.70, w - 0.70, rhythm)
	var total := 0.0
	for n in rhythm:
		total += absf(float(n))
	var unit := (w - 1.4) / total
	var hw := clampf(unit * 0.30, 0.40, 1.10)
	var main := look in [MdmWindows.PAIRED, MdmWindows.PILASTER_PAIRED] or base != MdmBase.STOREFRONT
	_mdm_shop_level(base, shops, course, depth, main, colonnade_back)
	kit_face(0.0)

	match look:
		MdmWindows.PILASTER_PAIRED:
			# Hotel MDM, SE gate, and the two north gate piers: recessed paired window bays framed
			# by wide pale stone pilasters, iron balconettes on floors 0..3, and a belt course under
			# the top storey (ZTXz_h135/h180, J4NNP_h315).
			var north_gate := base == MdmBase.ARCHES
			var hotel_front := base == MdmBase.LOBBY
			var belt_y := start + float(rows - 1) * floor - 0.42
			var pilaster_top := (roof - 0.75) if north_gate else (belt_y - 0.04)
			var u := 0.70
			kit_face(0.030)
			for idx in rhythm.size():
				var span := absf(float(rhythm[idx])) * unit
				if north_gate and idx > 0 and idx < rhythm.size():
					# Twin colossal columns flanking the 3 wide central bays (J4NNP_h315), non-overlapping.
					kit_lesenes(u - 0.24, u - 0.24, ground + course + 0.12, pilaster_top, 1, MDM_TRIM, 0.34)
					kit_lesenes(u + 0.24, u + 0.24, ground + course + 0.12, pilaster_top, 1, MDM_TRIM, 0.34)
				else:
					var pil_w := clampf(unit * 0.18, 0.45, 0.85)
					kit_lesenes(u, u, ground + course + 0.12, pilaster_top, 1, MDM_TRIM, pil_w)
				u += span
			kit_lesenes(u, u, ground + course + 0.12, pilaster_top, 1, MDM_TRIM, clampf(unit * 0.18, 0.45, 0.85))
			kit_face(0.0)
			if not north_gate:
				kit_ledge(0.65, w - 0.65, belt_y, 0.28, MDM_TRIM, 0.24)
			var pair_h := minf(floor * 0.64, 2.05)
			var top_h := minf(floor * 0.48, 1.35)
			for idx in cols.size():
				var cu := float(cols[idx])
				var span := absf(float(rhythm[idx])) * unit
				var is_narrow := north_gate and (idx == 0 or idx == cols.size() - 1)
				var off := span * 0.19
				var pw := clampf(span * 0.25, 0.55, 1.15)
				var bg_hw := span * 0.38 if not is_narrow else span * 0.26
				if hotel_front:
					# Hotel MDM hero front: real paired M_PANE windows on all 5 storeys (hotel_grid) + balconettes.
					_kquad(cu - bg_hw, cu + bg_hw, start - 0.2, pilaster_top - 0.05, 0.032, MDM_SPANDREL)
					for j in rows:
						var y := start + j * floor
						var rh := top_h if j == rows - 1 else pair_h
						kit_panes([cu - off, cu + off], [y], pw, rh, MDM_GLASS, 0.088)
						if j < rows - 1:
							_kquad(cu - bg_hw * 0.92, cu + bg_hw * 0.92, y - 0.04, y + 0.48, 0.115, MDM_RAIL)
				else:
					# SE gate & north gate piers: recessed monument paired grid for middle rows + real kit panes on row 0 & top.
					var first_m := start + floor
					var bot_m := first_m - floor * 0.22
					var mid_rows := rows - 2 if not north_gate else rows - 1
					var top_m := minf(bot_m + float(mid_rows) * floor, pilaster_top - 0.05)
					var ty := (top_m - bot_m) * 3.6 / floor
					var a := _w(cu - bg_hw, 0.032)
					var b := _w(cu + bg_hw, 0.032)
					var tx := float(1 + idx % 2) * 2.3
					var sx := 2.299 if is_narrow else 4.598
					_mode = M_MONUMENT
					_quad(Vector3(a.x, bot_m, a.y), Vector3(b.x, bot_m, b.y),
						Vector3(b.x, top_m, b.y), Vector3(a.x, top_m, a.y), Vector3(_b.x, 0.0, _b.y), MDM_SPANDREL,
						Vector2(tx, 0.0), Vector2(tx + sx, 0.0), Vector2(tx + sx, ty), Vector2(tx, ty))
					_mode = M_STONE
					if is_narrow:
						kit_panes([cu], [start], pw * 0.9, pair_h, MDM_GLASS, 0.088)
					else:
						kit_panes([cu - off, cu + off], [start], pw, pair_h, MDM_GLASS, 0.088)
						if not north_gate:
							kit_panes([cu - off, cu + off], [start + (rows - 1) * floor], pw, top_h, MDM_GLASS, 0.088)
							for j in rows - 1:
								var by := start + j * floor
								_kquad(cu - bg_hw * 0.92, cu + bg_hw * 0.92, by - 0.04, by + 0.48, 0.115, MDM_RAIL)
		MdmWindows.CASEMENTS:
			for j in rows:
				var y := start + j * floor
				if j == 0:
					kit_casements(cols, [y], pane_h, hw, MDM_FRAME, MDM_GLASS, Bars.NONE, false)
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
			var rail_kind := Rail.SOLID if stone_balc else Rail.SCREEN
			var rail_col := MDM_TRIM if stone_balc else MDM_RAIL
			kit_balcony_run(u - span, u + span, y, rail_kind, rail_col, MDM_TRIM, 0.70)
	if base == MdmBase.ARCHES:
		# Patinated green copper cornice & attic on the two north gate piers (J4NNP_h315, mdm_h000).
		kit_cornice(0.60, w - 0.60, roof - 0.48, _mdm_crown, 0.46, 0.72)
		kit_attic(0.68, w - 0.68, roof - 0.04, _mdm_crown.darkened(0.06), 0.62, Attic.WALL)
	elif main and (w > 36.0 or look == MdmWindows.PILASTER_PAIRED):
		kit_cornice(0.70, w - 0.70, roof - 0.48, MDM_TRIM, 0.44, 0.64)
		if look == MdmWindows.PILASTER_PAIRED:
			kit_attic(0.78, w - 0.78, roof - 0.08, MDM_PIER, 0.54, Attic.WALL)
		else:
			kit_ledge(0.78, w - 0.78, roof - 0.08, 0.54, MDM_PIER, 0.16)
	elif main and w > 18.0:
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
	if main:
		var groove_bottom := g + (6.05 if depth > 0.0 else 0.35)
		var groove_top := g + course - 0.39
		if groove_top > groove_bottom + 0.5:
			kit_joints(0.38, w - 0.38, groove_bottom, groove_top, w * 2.0, 1.08, MDM_SAND)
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
				# Twin panes in wide bays on hero fronts; single bays on distant side wings.
				var step := span * 0.5 if (main and span > 5.5) else span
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
	if shops > 0 and main:
		# Keep the separate mezzanine above the shop glass on the hero square & Marszałkowska fronts.
		kit_night("public_dark" if base in [MdmBase.STOREFRONT, MdmBase.LOBBY] or depth > 0.0 else "retail_podium")
		kit_panes(shop_cols, [g + 7.0], minf(span * 0.45, 1.7), 1.02, MDM_GLASS)
	if depth > 0.0:
		for j in range(1, shops):
			var u := 0.60 + span * j
			var half := 0.38
			kit_face(0.025)
			kit_wall(u - half, u + half, g - 0.5, g + 5.8, MDM_PIER)
			_collide(_rect(u, -0.37, half, 0.40))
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


func _mdm_attic_level(ring: PackedVector2Array, bottom: float, height: float) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(b) >= 6.5:
			var w := kit_front_out(a, b, _out(ring, a, b))
			kit_night("flats_warm")
			var cols := _spread(0.6, w - 0.6, clampi(roundi(w / 4.8), 2, 4))
			kit_panes(cols, [bottom + 0.23], 0.75, minf(height - 0.54, 0.92), MDM_GLASS)


# --- MDM Aleja Wyzwolenia / Osiedle Latawiec (pass B, docs/landmarks/specs/mdm_wyzwolenia.md) ---

## Measured daylight colours from refs/mdm_wyzw/streetview/ (BFoMUD5IW_h090/h180, N7SNQp_h045/h315)
## and 3D Tiles top/orbits (mdm_wyzw_top.png): brick-red upper storeys over cream rusticated base
## and tall throat arcades, under steep terracotta-red mansard roofs with pale grey zinc decks.
const WYZW_PLINTH := Color("#b5986f")
const WYZW_CREAM := Color("#e5dfd0")
const WYZW_BUFF := Color("#e0d6be")
const WYZW_TRIM := Color("#f2eee4")
const WYZW_BRICK := Color("#8f4536")
const WYZW_ROOF_TILE := Color("#b04e39")
const WYZW_ROOF_DECK := Color("#9b9e9e")
const WYZW_GLASS := Color("#6e8599")
const WYZW_COURT := Color("#dfd9cb")
const WYZW_RAIL := Color("#2e3235")

const WYZW_BASE_H := 7.2
const WYZW_EAVE_H := 20.8
const WYZW_RIDGE_H := 24.8
const WYZW_ARCADE_H := 5.8
const WYZW_ARCADE_D := 2.2
const WYZW_ARCH_TOP := 6.4

## First-node keys of all 18 mapped Osiedle Latawiec buildings in centrum.json so _find_mdm_wyzwolenia
## claims their exact footprints and replaces all 10 overlapping LoD2 runs.
const WYZW_KEYS := {
	Vector2(-324.4, 1551.9): "nw_wing",
	Vector2(-254.8, 1523.1): "n_long",
	Vector2(-93.5, 1561.7): "ne_wing",
	Vector2(-325.7, 1576.7): "sw_wing",
	Vector2(-247.4, 1605.1): "s_long",
	Vector2(-116.3, 1613.4): "se_wing",
	Vector2(-284.2, 1521.8): "nw_gate_w",
	Vector2(-278.8, 1522.6): "nw_gate_arch",
	Vector2(-275.0, 1522.8): "nw_gate_e",
	Vector2(-112.9, 1529.7): "ne_gate_e",
	Vector2(-116.3, 1529.6): "ne_gate_arch",
	Vector2(-125.5, 1539.5): "ne_gate_w",
	Vector2(-291.2, 1615.7): "sw_gate_w",
	Vector2(-279.8, 1605.3): "sw_gate_arch",
	Vector2(-279.9, 1605.6): "sw_gate_e",
	Vector2(-121.9, 1612.8): "se_gate_e",
	Vector2(-122.4, 1623.5): "se_gate_arch",
	Vector2(-128.9, 1623.2): "se_gate_w",
}

const WYZW_LOD2_CENTRES := [
	Vector2(-300.5, 1537.7), Vector2(-271.6, 1527.5), Vector2(-199.5, 1532.3),
	Vector2(-130.5, 1534.6), Vector2(-100.1, 1543.4), Vector2(-307.3, 1595.8),
	Vector2(-276.7, 1610.2), Vector2(-201.9, 1612.3), Vector2(-129.7, 1617.2),
	Vector2(-99.1, 1606.6),
]

## Clean architectural outlines derived from the OSM footprints (in kit_ccw order when passed to
## builders). Keeping uniform 4- and 8-corner rings avoids tiny 0.2 m OSM wall micro-jogs and
## ensures clean mitered red-tile mansard roofs with zero self-intersection.
const WYZW_LONG_RINGS := {
	"n_long": [
		Vector2(-254.8, 1523.1), Vector2(-144.4, 1528.3),
		Vector2(-144.9, 1540.8), Vector2(-255.4, 1535.8),
	],
	"s_long": [
		Vector2(-258.8, 1604.6), Vector2(-148.3, 1609.7),
		Vector2(-148.8, 1622.3), Vector2(-259.2, 1617.3),
	],
}

## Four bent corner wings (8-vertex clean elbows; each has throat edge 15.3..15.9 m, return edge
## ~9.9 m, diagonal boulevard edge ~21 m, and party seam meeting its cross-street gateway).
## Edge indices (in order listed): [throat_edge, return_edge, diag_edge, party_edge].
const WYZW_WINGS := {
	"nw_wing": {
		"ring": [
			Vector2(-324.2, 1539.9), Vector2(-316.7, 1540.1), Vector2(-299.4, 1522.2),
			Vector2(-286.8, 1522.3), Vector2(-287.2, 1531.8), Vector2(-291.0, 1534.0),
			Vector2(-309.2, 1548.5), Vector2(-309.3, 1558.0), Vector2(-324.8, 1557.2),
		],
		"throat": 7, "ret": 6, "diag": 5, "party": 3,
	},
	"ne_wing": {
		"ring": [
			Vector2(-112.8, 1530.4), Vector2(-100.8, 1529.2), Vector2(-84.2, 1550.5),
			Vector2(-77.3, 1550.9), Vector2(-77.9, 1568.6), Vector2(-93.7, 1568.1),
			Vector2(-93.1, 1558.2), Vector2(-109.6, 1540.0), Vector2(-113.2, 1539.8),
		],
		"throat": 4, "ret": 5, "diag": 6, "party": 8,
	},
	"sw_wing": {
		"ring": [
			Vector2(-325.7, 1576.7), Vector2(-310.4, 1577.3), Vector2(-310.7, 1587.1),
			Vector2(-294.4, 1605.0), Vector2(-290.7, 1605.1), Vector2(-291.2, 1615.3),
			Vector2(-302.8, 1615.2), Vector2(-318.9, 1594.7), Vector2(-326.4, 1594.3),
		],
		"throat": 0, "ret": 1, "diag": 2, "party": 4,
	},
	"se_wing": {
		"ring": [
			Vector2(-116.3, 1613.4), Vector2(-112.9, 1611.5), Vector2(-94.9, 1597.5),
			Vector2(-94.7, 1587.9), Vector2(-78.8, 1588.7), Vector2(-79.7, 1606.2),
			Vector2(-87.1, 1605.8), Vector2(-105.5, 1623.9), Vector2(-116.9, 1623.5),
		],
		"throat": 3, "ret": 2, "diag": 1, "party": 8,
	},
}

## Small northern rear annex of ne_wing (idx 720, x=-108.7..-96.1, z=1520.9..1529.4).
const WYZW_NE_ANNEX := [
	Vector2(-108.7, 1520.9), Vector2(-96.1, 1521.4),
	Vector2(-96.5, 1529.4), Vector2(-109.0, 1530.4),
]

## Four monumental cross-street gateway pavilions (each split into outer cream pier, open
## drive-through round-arched bridge, inner cream flank, and stepped-forward brick range end).
## Order of vertices for every quad: [back_l, back_r, front_r, front_l] so edge 2 is the street
## front facing Al. Wyzwolenia, edge 0 is the courtyard back, and edges 1 & 3 are party seams.
const WYZW_GATES := [
	{
		"name": "nw_gate", "south_front": true,
		"outer": [Vector2(-286.8, 1522.3), Vector2(-282.1, 1522.5), Vector2(-282.4, 1532.2), Vector2(-287.2, 1531.8)],
		"arch": [Vector2(-282.1, 1522.5), Vector2(-275.0, 1522.8), Vector2(-275.4, 1532.6), Vector2(-282.4, 1532.2)],
		"flank": [Vector2(-275.0, 1522.8), Vector2(-267.6, 1522.9), Vector2(-267.6, 1532.8), Vector2(-275.4, 1532.6)],
		"brick": [Vector2(-267.6, 1522.6), Vector2(-254.8, 1523.1), Vector2(-255.4, 1535.8), Vector2(-267.6, 1535.2)],
	},
	{
		"name": "ne_gate", "south_front": true,
		"outer": [Vector2(-116.3, 1529.6), Vector2(-112.8, 1530.4), Vector2(-113.2, 1539.8), Vector2(-116.7, 1539.9)],
		"arch": [Vector2(-124.9, 1529.3), Vector2(-116.3, 1529.6), Vector2(-116.7, 1539.9), Vector2(-125.5, 1539.5)],
		"flank": [Vector2(-132.5, 1528.9), Vector2(-124.9, 1529.3), Vector2(-125.5, 1539.5), Vector2(-132.9, 1539.0)],
		"brick": [Vector2(-144.4, 1528.3), Vector2(-132.5, 1528.9), Vector2(-133.0, 1541.4), Vector2(-144.9, 1540.8)],
	},
	{
		"name": "sw_gate", "south_front": false,
		"outer": [Vector2(-285.8, 1616.1), Vector2(-291.2, 1615.7), Vector2(-290.7, 1605.1), Vector2(-285.3, 1605.4)],
		"arch": [Vector2(-280.1, 1616.4), Vector2(-285.8, 1616.1), Vector2(-285.3, 1605.4), Vector2(-279.9, 1605.6)],
		"flank": [Vector2(-271.4, 1616.8), Vector2(-280.1, 1616.4), Vector2(-279.9, 1605.6), Vector2(-270.9, 1606.3)],
		"brick": [Vector2(-259.2, 1617.3), Vector2(-271.4, 1616.8), Vector2(-270.7, 1604.0), Vector2(-258.8, 1604.6)],
	},
	{
		"name": "se_gate", "south_front": false,
		"outer": [Vector2(-116.9, 1623.5), Vector2(-122.4, 1623.5), Vector2(-121.9, 1612.8), Vector2(-116.3, 1613.4)],
		"arch": [Vector2(-122.4, 1623.5), Vector2(-128.9, 1623.2), Vector2(-128.4, 1612.4), Vector2(-121.9, 1612.8)],
		"flank": [Vector2(-128.9, 1623.2), Vector2(-136.6, 1622.6), Vector2(-136.3, 1612.5), Vector2(-128.4, 1612.4)],
		"brick": [Vector2(-136.6, 1622.9), Vector2(-148.8, 1622.3), Vector2(-148.3, 1609.7), Vector2(-136.3, 1610.2)],
	},
]


func _find_mdm_wyzwolenia() -> void:
	var zone: Array = []
	var found := 0
	for bld: Dictionary in data["buildings"]:
		var p: Array = bld["p"]
		if p.size() < 6:
			continue
		var at := Vector2(p[0], p[1])
		if not WYZW_KEYS.has(at):
			continue
		var ring := _pts(p)
		zone.append(ring)
		var centre := _centre(ring)
		if not Geometry2D.is_point_in_polygon(centre, ring):
			zone.append(_mdm_centre_box(centre, 0.7))
		found += 1
	if found == 0:
		return
	for at: Vector2 in WYZW_LOD2_CENTRES:
		zone.append(_mdm_centre_box(at, 1.1))
	_add_site("mdm_wyzwolenia", zone)


func _build_mdm_wyzwolenia(_site: Dictionary) -> void:
	# 1. Two 111 m straight central apartment ranges along Aleja Wyzwolenia.
	for name: String in WYZW_LONG_RINGS:
		var ring := PackedVector2Array(WYZW_LONG_RINGS[name])
		_wyzw_long_range(name, ring)
	# 2. Four bent corner pavilions with tall round-headed cream throat arcades.
	for name: String in WYZW_WINGS:
		_wyzw_bent_wing(name, WYZW_WINGS[name])
	# Rear north annex of ne_wing (plain courtyard block under red mansard roof).
	var annex := PackedVector2Array(WYZW_NE_ANNEX)
	_g = _ground_under(annex)
	_wyzw_court_shell(annex, _g - 0.8, _g + WYZW_EAVE_H, [])
	_wyzw_quad_mansard(annex, _g + WYZW_EAVE_H, _g + WYZW_RIDGE_H, [2])
	_collide(annex)
	# 3. Four monumental cross-street gateway pavilions with open drive-through archways.
	for gate: Dictionary in WYZW_GATES:
		_wyzw_gateway(gate)


func _wyzw_long_range(name: String, ring: PackedVector2Array) -> void:
	_g = _ground_under(ring)
	var g := _g
	var south_front := name == "n_long"
	var street_idx := 2 if south_front else 0
	# Photo check (BFoMUD5IW_h315 / h180 / h225): n_long has 3 brick floors right to the cornice;
	# s_long has 2 brick floors below a warm buff-cream top storey.
	var brick_top := 19.8 if south_front else 15.8
	_wyzw_banded_shell(ring, g - 0.8, g + WYZW_EAVE_H, [street_idx], brick_top, [1, 3])
	_wyzw_quad_mansard(ring, g + WYZW_EAVE_H, g + WYZW_RIDGE_H, [1, 3])
	_collide(ring)
	var a := ring[street_idx]
	var b := ring[(street_idx + 1) % ring.size()]
	var out := _out(ring, a, b)
	var w := kit_front_out(a, b, out)
	var rhythm := [1, 1, -0.75, 1, 1, 1, -0.75, 1, 1, 1, -0.75, 1, 1, 1, -0.75, 1, 1]
	_wyzw_street_dress(w, rhythm, brick_top, false, true, 4, false)
	for frac: float in [0.145, 0.375, 0.625, 0.855]:
		_wyzw_portico(w * frac, g)
	kit_face(0.0)


func _wyzw_bent_wing(_name: String, cfg: Dictionary) -> void:
	var ring := PackedVector2Array(cfg["ring"])
	_g = _ground_under(ring)
	var g := _g
	var throat_i := int(cfg["throat"])
	var ret_i := int(cfg["ret"])
	var diag_i := int(cfg["diag"])
	var party_i := int(cfg["party"])
	var street_edges := [throat_i, ret_i, diag_i]
	# Inset ground wall by 2.2 m on the throat face so kit_open_arcade forms a real 3D open gallery.
	var ground := ring.duplicate()
	var t_next := (throat_i + 1) % ring.size()
	var t_out := _out(ring, ring[throat_i], ring[t_next])
	ground[throat_i] -= t_out * WYZW_ARCADE_D
	ground[t_next] -= t_out * WYZW_ARCADE_D
	# Emit courtyard backs once (full height on ring) and split only the throat+adjacent edges around the arcade.
	_wyzw_banded_shell(ground, g - 0.8, g + WYZW_ARCADE_H, [throat_i], 16.8,
		_wyzw_wing_skip(ring.size(), [throat_i, (throat_i + ring.size() - 1) % ring.size(), t_next]), true)
	_wyzw_banded_shell(ring, g + WYZW_ARCADE_H, g + WYZW_EAVE_H, [throat_i], 16.8,
		_wyzw_wing_skip(ring.size(), [throat_i, (throat_i + ring.size() - 1) % ring.size(), t_next]))
	_wyzw_banded_shell(ring, g - 0.8, g + WYZW_EAVE_H, [ret_i, diag_i], 16.8,
		[party_i, throat_i, (throat_i + ring.size() - 1) % ring.size(), t_next])
	# Close the non-throat street edges that share a corner with the throat recess above ground.
	for e_idx: int in [(throat_i + ring.size() - 1) % ring.size(), t_next]:
		if street_edges.has(e_idx):
			var ea := ring[e_idx]
			var eb := ring[(e_idx + 1) % ring.size()]
			var eout := _out(ring, ea, eb)
			_mode = M_STONE
			_wall(ea, eb, g + WYZW_ARCADE_H, g + WYZW_BASE_H, eout, WYZW_CREAM)
			_wall(ea, eb, g + WYZW_BASE_H, g + 16.8, eout, WYZW_BRICK)
			_wall(ea, eb, g + 16.8, g + WYZW_EAVE_H, eout, WYZW_BUFF)
	_wyzw_wing_mansard(ring, g + WYZW_EAVE_H, g + WYZW_RIDGE_H, party_i)
	_collide(ground)
	# 1. Throat face: 3-bay deep 3D open round-headed cream arcade + warm night pendants + 3 brick bays.
	var ta := ring[throat_i]
	var tb := ring[t_next]
	var tw := kit_front_out(ta, tb, t_out)
	kit_face(0.0)
	kit_open_arcade(0.35, tw - 0.35, g, g + WYZW_ARCADE_H, 3, WYZW_ARCADE_D, 0.90,
		WYZW_CREAM, WYZW_CREAM, Color(0, 0, 0, 0), false, true)
	# The front piers are at street level, in front of the recessed ground wall `_collide` made: each gets its
	# own footprint from the sizes the kit drew it with, so a car stops at a pier and passes the opening.
	for pier: Vector4 in kit_arcade_piers(0.35, tw - 0.35, 3, WYZW_ARCADE_D, 0.90):
		_collide(_rect((pier.x + pier.y) * 0.5, _face + (pier.z + pier.w) * 0.5,
				(pier.y - pier.x) * 0.5, (pier.w - pier.z) * 0.5))
	var span := (tw - 0.70 - 0.90) / 3.0
	for k in 3:
		var cu := 0.35 + 0.90 + span * float(k) + (span - 0.90) * 0.5
		_mdm_arcade_fixture(cu, -WYZW_ARCADE_D * 0.42, g + WYZW_ARCADE_H - 0.15, minf(span * 0.30, 1.05), WYZW_ARCADE_D)
	kit_face(0.0)
	_wyzw_street_dress(tw, [1, 1, 1], 16.8, true, false, 0, false)
	# 2. Inner return face (~10 m): rusticated cream base + 2 brick-red upper bays.
	var ra := ring[ret_i]
	var rb := ring[(ret_i + 1) % ring.size()]
	var rw := kit_front_out(ra, rb, _out(ring, ra, rb))
	_wyzw_street_dress(rw, [1, 1], 16.8, false, false, 0, false)
	# 3. Diagonal boulevard face (~21 m, BFoMUD5IW_h090): 5 brick-red bays + top attic + dormers.
	var da := ring[diag_i]
	var db := ring[(diag_i + 1) % ring.size()]
	var dw := kit_front_out(da, db, _out(ring, da, db))
	_wyzw_street_dress(dw, [1, 1, 1, 1, 1], 16.8, false, true, 2, true)
	kit_face(0.0)


func _wyzw_wing_skip(n: int, keep: Array) -> Array:
	var skip: Array = []
	for i in n:
		if not keep.has(i):
			skip.append(i)
	return skip


func _wyzw_gateway(gate: Dictionary) -> void:
	var outer := PackedVector2Array(gate["outer"])
	var arch := PackedVector2Array(gate["arch"])
	var flank := PackedVector2Array(gate["flank"])
	var brick := PackedVector2Array(gate["brick"])
	_g = _ground_under(arch)
	var g := _g
	var south_front: bool = gate["south_front"]
	var brick_top := 19.8 if south_front else 15.8
	# 1. Outer narrow cream pier (solid, collider; skip hidden party seams [1, 3]).
	_wyzw_court_shell(outer, g - 0.8, g + WYZW_EAVE_H, [2], [1, 3])
	_wyzw_quad_mansard(outer, g + WYZW_EAVE_H, g + WYZW_RIDGE_H, [1, 3])
	_collide(outer)
	var ow := kit_front_out(outer[2], outer[3], _out(outer, outer[2], outer[3]))
	_wyzw_cream_gateway_face(ow, [1], true)
	# 2. Central open drive-through round-arched bridge (NO ground collider over road!).
	var a_front_a := arch[2]
	var a_front_b := arch[3]
	var a_out := _out(arch, a_front_a, a_front_b)
	var aw := kit_front_out(a_front_a, a_front_b, a_out)
	var depth := a_front_a.distance_to(arch[1])
	kit_face(0.0)
	var half_open := clampf(aw * 0.5 - 0.72, 1.8, 2.95)
	kit_open_portal(aw * 0.5, g - 0.25, g + 2.85, g + WYZW_ARCH_TOP, half_open, aw * 0.5 - 0.04, depth,
		WYZW_CREAM, Color.TRANSPARENT, false)
	_mdm_arcade_fixture(aw * 0.5, -depth * 0.35, g + WYZW_ARCH_TOP - 0.65, minf(half_open * 0.55, 1.5), depth * 0.6)
	# Upper cream apartment wall above the archway (g + 6.4 .. g + 20.8; skip hidden party seams [1, 3]).
	_wyzw_court_shell(arch, g + WYZW_ARCH_TOP, g + WYZW_EAVE_H, [2], [1, 3])
	_wyzw_quad_mansard(arch, g + WYZW_EAVE_H, g + WYZW_RIDGE_H, [1, 3])
	kit_front_out(a_front_a, a_front_b, a_out)
	kit_face(0.0)
	kit_balcony_run(0.40, aw - 0.40, g + WYZW_ARCH_TOP + 0.52, Rail.SOLID, WYZW_TRIM, WYZW_TRIM, 0.55)
	_wyzw_cream_gateway_face(aw, [1], false)
	# 3. Inner cream flank pier (solid, collider; 1 column flanking arch per BFoMUD5IW_h000).
	_wyzw_court_shell(flank, g - 0.8, g + WYZW_EAVE_H, [2], [1, 3])
	_wyzw_quad_mansard(flank, g + WYZW_EAVE_H, g + WYZW_RIDGE_H, [1, 3])
	_collide(flank)
	var fw := kit_front_out(flank[2], flank[3], _out(flank, flank[2], flank[3]))
	_wyzw_cream_gateway_face(fw, [1], true)
	# 4. Stepped-forward brick range end joining n_long / s_long (solid, collider).
	var long_side := 1 if south_front else 3
	_wyzw_banded_shell(brick, g - 0.8, g + WYZW_EAVE_H, [2], brick_top, [long_side])
	_wyzw_quad_mansard(brick, g + WYZW_EAVE_H, g + WYZW_RIDGE_H, [1, 3])
	_collide(brick)
	var bw := kit_front_out(brick[2], brick[3], _out(brick, brick[2], brick[3]))
	_wyzw_street_dress(bw, [1, 1], brick_top, false, false, 0, false)
	kit_face(0.0)


## Emit exterior walls: street edges split horizontally into plinth, cream base, brick-red shaft,
## and cream top band; courtyard back edges use MDM_COURT_GRID; hidden party seams are skipped.
func _wyzw_banded_shell(ring: PackedVector2Array, y0: float, y1: float, street_edges: Array,
		brick_top_rel: float, skip_edges: Array, ground_only := false) -> void:
	var g := _g
	for i in ring.size():
		if skip_edges.has(i):
			continue
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := a.distance_to(b)
		if width < 0.25:
			continue
		var out := _out(ring, a, b)
		if street_edges.has(i):
			_mode = M_STONE
			if ground_only:
				_wall(a, b, y0, minf(y1, g + 0.9), out, WYZW_PLINTH)
				if y1 > g + 0.9:
					_wall(a, b, maxf(y0, g + 0.9), y1, out, WYZW_CREAM)
			else:
				var bands := [
					[y0, g + 0.9, WYZW_PLINTH],
					[g + 0.9, g + WYZW_BASE_H, WYZW_CREAM],
					[g + WYZW_BASE_H, g + brick_top_rel, WYZW_BRICK],
					[g + brick_top_rel, y1, WYZW_BUFF],
				]
				for band: Array in bands:
					var lo := maxf(y0, float(band[0]))
					var hi := minf(y1, float(band[1]))
					if hi > lo + 0.05:
						_wall(a, b, lo, hi, out, band[2])
		elif width < 3.0:
			_mode = M_STONE
			_wall(a, b, y0, y1, out, WYZW_CREAM)
		else:
			var bays := maxi(1, roundi(width / MDM_COURT_BAY))
			var first_bay := 2 * (1 + posmod(hash(a), 251))
			var uv_origin := first_bay * MDM_COURT_BAY + (bays * MDM_COURT_BAY - width) * 0.5
			_mode = MDM_COURT_GRID
			_wall(a, b, y0, y1, out, WYZW_COURT, uv_origin)
			_mode = M_STONE


## Plain cream/courtyard shell used by gateway piers, bridges and rear annexes.
func _wyzw_court_shell(ring: PackedVector2Array, y0: float, y1: float, plain_edges: Array,
		skip_edges: Array = []) -> void:
	for i in ring.size():
		if skip_edges.has(i):
			continue
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := a.distance_to(b)
		if width < 0.25:
			continue
		var out := _out(ring, a, b)
		if plain_edges.has(i) or width < 3.0:
			_mode = M_STONE
			_wall(a, b, y0, y1, out, WYZW_BUFF)
		else:
			var bays := maxi(1, roundi(width / MDM_COURT_BAY))
			var first_bay := 2 * (1 + posmod(hash(a), 251))
			var uv_origin := first_bay * MDM_COURT_BAY + (bays * MDM_COURT_BAY - width) * 0.5
			_mode = MDM_COURT_GRID
			_wall(a, b, y0, y1, out, WYZW_COURT, uv_origin)
			_mode = M_STONE


## Pitched terracotta-red mansard roof over a 4-corner quad with party seams kept flush so
## adjacent ranges and gateway pavilions form one continuous ridge line.
func _wyzw_quad_mansard(ring: PackedVector2Array, eave_y: float, ridge_y: float, party_edges: Array) -> void:
	var n := ring.size()
	if n != 4:
		_cap(ring, eave_y, WYZW_ROOF_DECK)
		return
	var inner := PackedVector2Array()
	for i in 4:
		var prev_e := (i + 3) % 4
		var p_in := ring[i]
		if not party_edges.has(prev_e):
			p_in -= _out(ring, ring[prev_e], ring[i]) * 2.9
		if not party_edges.has(i):
			p_in -= _out(ring, ring[i], ring[(i + 1) % 4]) * 2.9
		inner.append(p_in)
	_wyzw_roof_skirt(ring, inner, eave_y, ridge_y, party_edges)


## Pitched terracotta-red mansard roof over an 8/9-corner bent corner wing (mitred inward offset
## with party seam kept flush).
func _wyzw_wing_mansard(ring: PackedVector2Array, eave_y: float, ridge_y: float, party_edge: int) -> void:
	var n := ring.size()
	var inner := PackedVector2Array()
	for i in n:
		var prev_i := (i + n - 1) % n
		var next_i := (i + 1) % n
		var n0 := _out(ring, ring[prev_i], ring[i])
		var n1 := _out(ring, ring[i], ring[next_i])
		var p_in := ring[i]
		if prev_i == party_edge:
			p_in -= n1 * 2.6
		elif i == party_edge:
			p_in -= n0 * 2.6
		else:
			var bis := -(n0 + n1)
			var denom := maxf(0.55, bis.dot(-n0))
			p_in += bis * minf(2.6 / denom, 3.6)
		inner.append(p_in)
	_wyzw_roof_skirt(ring, inner, eave_y, ridge_y, [party_edge])


func _wyzw_roof_skirt(outer: PackedVector2Array, inner: PackedVector2Array, eave_y: float,
		ridge_y: float, skip_edges: Array = []) -> void:
	var n := outer.size()
	_mode = M_STONE
	for i in n:
		if skip_edges.has(i):
			continue
		var j := (i + 1) % n
		var a0 := outer[i]
		var b0 := outer[j]
		var a1 := inner[i]
		var b1 := inner[j]
		if a0.distance_to(b0) < 0.25:
			continue
		var p0 := Vector3(a0.x, eave_y, a0.y)
		var p1 := Vector3(b0.x, eave_y, b0.y)
		var p2 := Vector3(b1.x, ridge_y, b1.y)
		var p3 := Vector3(a1.x, ridge_y, a1.y)
		var nrm := (p1 - p0).cross(p3 - p0).normalized()
		var out2 := _out(outer, a0, b0)
		if nrm.y < 0.0 or (absf(nrm.y) < 0.05 and Vector2(nrm.x, nrm.z).dot(out2) < 0.0):
			nrm = -nrm
		var l := a0.distance_to(b0)
		var h0 := eave_y - _g
		var h1 := ridge_y - _g
		_quad(p0, p1, p2, p3, nrm, WYZW_ROOF_TILE, Vector2(0.0, h0), Vector2(l, h0),
			Vector2(l, h1), Vector2(0.0, h1), h1)
	_cap(inner, ridge_y, WYZW_ROOF_DECK)


## Dress a brick-and-cream Al. Wyzwolenia street front: rusticated cream base with belt course,
## vertical white window surrounds + horizontal string courses across the brick-red upper shaft,
## M_PANE windows (flats_warm + kit_flat), iron French balconettes, cornice, and mansard dormers.
func _wyzw_street_dress(w: float, rhythm: Array, brick_top_rel: float, has_arcade: bool,
		hero_cornice: bool, dormer_count: int, six_storeys: bool) -> void:
	var g := _g
	var cols := kit_rhythm(0.85, w - 0.85, rhythm)
	var total := 0.0
	for n in rhythm:
		total += absf(float(n))
	var unit := (w - 1.70) / maxf(total, 1.0)
	var win_w := clampf(unit * 0.42, 1.15, 1.95)
	var strip_w := clampf(win_w + 0.50, 1.55, 2.45)
	kit_face(0.0)
	# Rusticated cream base grooves (2 bands) & cream belt course at 7.1 m (flat band to stay in L2 budget).
	if not has_arcade and hero_cornice:
		kit_joints(0.25, w - 0.25, g + 2.4, g + WYZW_BASE_H - 0.9, w * 2.0, 2.2, WYZW_CREAM)
	_kquad(0.08, w - 0.08, g + WYZW_BASE_H - 0.24, g + WYZW_BASE_H + 0.06, 0.064, WYZW_TRIM)
	kit_face(0.002)
	for cu: float in cols:
		kit_lesenes(cu, cu, g + WYZW_BASE_H + 0.08, g + brick_top_rel - 0.04, 1, WYZW_TRIM, strip_w)
	kit_face(0.0)
	_kquad(0.08, w - 0.08, g + 11.15, g + 11.35, 0.064, WYZW_TRIM)
	_kquad(0.08, w - 0.08, g + 15.15, g + 15.35, 0.064, WYZW_TRIM)
	if brick_top_rel < 18.0:
		_kquad(0.08, w - 0.08, g + brick_top_rel - 0.14, g + brick_top_rel + 0.12, 0.064, WYZW_TRIM)
	if hero_cornice:
		kit_ledge(0.05, w - 0.05, g + WYZW_EAVE_H - 0.36, 0.36, WYZW_TRIM, 0.42)
	else:
		_kquad(0.05, w - 0.05, g + WYZW_EAVE_H - 0.36, g + WYZW_EAVE_H, 0.064, WYZW_TRIM)
	kit_shade(0.15, w - 0.15, g + WYZW_EAVE_H - 0.38, 0.32, WYZW_BUFF)
	kit_face(0.0)
	if not has_arcade:
		kit_night("retail_podium")
		kit_panes(cols, [g + 1.35], win_w * 0.96, 2.35, WYZW_GLASS, 0.096)
		kit_night("flats_warm", WYZW_EAVE_H)
		kit_flat(6.4, true)
		kit_panes(cols, [g + 4.55], win_w * 0.92, 1.55, WYZW_GLASS, 0.096)
	kit_night("flats_warm", WYZW_EAVE_H)
	kit_flat(6.4, true)
	var upper_rows := [g + 8.05, g + 11.35, g + 14.55, g + 17.65] if six_storeys else [g + 8.15, g + 12.15, g + 16.25]
	kit_panes(cols, upper_rows, win_w, 1.90, WYZW_GLASS, 0.096)
	if hero_cornice:
		var rail_y := g + 11.30 if six_storeys else g + 12.10
		for cu: float in cols:
			_kquad(cu - win_w * 0.54, cu + win_w * 0.54, rail_y, rail_y + 0.62, 0.128, WYZW_RAIL)
	if dormer_count > 0:
		_wyzw_dormers(w, dormer_count)


## Dress a full-height cream gateway elevation (BFoMUD5IW_h000/h180).
func _wyzw_cream_gateway_face(w: float, rhythm: Array, with_base: bool) -> void:
	var g := _g
	var cols := kit_rhythm(0.75, w - 0.75, rhythm)
	var win_w := clampf((w - 1.5) / maxf(float(rhythm.size()), 1.0) * 0.44, 1.25, 2.25)
	kit_face(0.0)
	_kquad(0.08, w - 0.08, g + WYZW_BASE_H - 0.22, g + WYZW_BASE_H + 0.06, 0.064, WYZW_TRIM)
	_kquad(0.05, w - 0.05, g + WYZW_EAVE_H - 0.36, g + WYZW_EAVE_H, 0.064, WYZW_TRIM)
	if with_base:
		kit_night("retail_podium")
		if w >= 6.0:
			kit_lobby(w * 0.16, w * 0.44, 3.85, WYZW_GLASS, false, true)
			_mdm_arcade_fixture(w * 0.30, 0.20, g + 4.10, 0.65, 0.0)
			kit_panes([w * 0.72], [g + 1.35], minf(win_w, 1.45), 2.30, WYZW_GLASS, 0.096)
		else:
			kit_panes(cols, [g + 1.35], minf(win_w, 1.45), 2.30, WYZW_GLASS, 0.096)
		kit_night("flats_warm", WYZW_EAVE_H)
		kit_flat(6.4, true)
		kit_panes(cols, [g + 4.55], minf(win_w, 1.50), 1.55, WYZW_GLASS, 0.096)
	kit_night("flats_warm", WYZW_EAVE_H)
	kit_flat(6.4, true)
	kit_panes(cols, [g + 8.15, g + 12.15, g + 16.25], win_w, 1.90, WYZW_GLASS, 0.096)


## Projecting square-headed cream entrance portico on n_long and s_long (N7SNQp_h045/h270/h315).
func _wyzw_portico(u: float, g: float) -> void:
	kit_face(0.0)
	_kbox(u - 1.90, u + 1.90, 0.0, 0.72, g + 4.65, g + 5.75, WYZW_TRIM)
	kit_face(0.08)
	kit_lobby(u - 1.15, u + 1.15, 4.25, WYZW_GLASS, false, true)
	_mdm_arcade_fixture(u, 0.38, g + 4.55, 0.75, 0.0)
	kit_face(0.0)


## Lean cream mansard dormers marching evenly along the steep red tile roof slope (8 tris each).
func _wyzw_dormers(w: float, count: int) -> void:
	var g := _g
	var step := (w - 3.0) / float(count)
	for k in count:
		var u := 1.5 + step * (float(k) + 0.5)
		var y0 := g + WYZW_EAVE_H + 0.65
		var y1 := g + WYZW_EAVE_H + 2.55
		_kquad(u - 0.90, u + 0.90, y0, y1, -0.78, WYZW_TRIM)
		_kquad(u - 0.54, u + 0.54, y0 + 0.35, y1 - 0.38, -0.74, WYZW_GLASS, _lit(u, y0 + 0.9))
		# Top cap sloping back into the mansard.
		var p0 := _w(u - 0.90, -0.78)
		var p1 := _w(u + 0.90, -0.78)
		var p2 := _w(u + 0.90, -2.15)
		var p3 := _w(u - 0.90, -2.15)
		_quad(Vector3(p0.x, y1, p0.y), Vector3(p1.x, y1, p1.y), Vector3(p2.x, y1, p2.y),
			Vector3(p3.x, y1, p3.y), Vector3.UP, WYZW_ROOF_DECK, Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN)


# --- The de Gaulle statue by Rondo de Gaulle'a (F's photo, 2026-11-01) ---------------------------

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
const ZBP_WALL_DEPTHS := [9.3, 15.6, 11.5]
const ZBP_WALL_HEIGHTS := [23.2, 22.5, 24.4]
const ZBP_WALL_ROOFS := [Color("#777d70"), Color("#6f5a5a"), Color("#8b9097")]
## The curved southwest house beyond its arcade: it reaches the pavement of Mokotowska and runs to
## number 15, and its hollow back stands 15 m behind the colonnade (3D view, 2026-12-24).
const ZBP_CURVE_STREET := Vector2(-446.6, 1620.3)
const ZBP_CURVE_YARD: Array[Vector2] = [Vector2(-451.0, 1618.6), Vector2(-459.0, 1615.3), Vector2(-457.9, 1612.0),
		Vector2(-465.0, 1605.0), Vector2(-471.4, 1596.4), Vector2(-476.2, 1582.5), Vector2(-479.4, 1577.5)]
## The northeast house's yard line, from number 12's party wall round to the Wyzwolenia wing.
const ZBP_EAST_YARD: Array[Vector2] = [Vector2(-359.0, 1528.7), Vector2(-353.2, 1540.9), Vector2(-349.0, 1541.1),
		Vector2(-349.0, 1552.7)]
## What stands on the two roofs: [middle, half length, half width, height], long side across the house.
const ZBP_CURVE_FLUES := [[Vector2(-470.0, 1578.5), 0.9, 0.8, 1.6], [Vector2(-468.8, 1585.7), 1.5, 0.4, 1.1],
		[Vector2(-470.6, 1590.0), 0.8, 0.5, 1.0], [Vector2(-468.0, 1594.7), 1.0, 0.4, 1.1], [Vector2(-461.7, 1596.0), 1.5, 0.4, 1.2],
		[Vector2(-465.2, 1599.6), 1.0, 0.4, 1.1], [Vector2(-457.0, 1602.0), 1.7, 0.4, 1.2], [Vector2(-461.3, 1603.4), 1.0, 0.5, 1.0],
		[Vector2(-458.0, 1605.0), 1.0, 0.4, 1.1], [Vector2(-451.7, 1606.5), 1.1, 0.7, 1.5], [Vector2(-450.4, 1609.6), 0.6, 0.9, 0.9],
		[Vector2(-455.8, 1610.4), 0.5, 0.7, 0.9], [Vector2(-452.4, 1614.6), 1.1, 0.4, 1.1], [Vector2(-447.6, 1612.6), 1.8, 0.3, 0.7]]
const ZBP_EAST_FLUES := [[Vector2(-360.6, 1537.7), 1.7, 0.5, 1.3], [Vector2(-358.4, 1546.0), 1.0, 0.6, 1.0],
		[Vector2(-353.3, 1548.4), 1.2, 0.5, 1.2], [Vector2(-355.0, 1541.6), 0.7, 0.5, 1.0], [Vector2(-361.2, 1532.6), 0.8, 0.5, 1.1]]
## Where the curved roof was patched with fresh red felt.
const ZBP_CURVE_PATCHES := [
	[Vector2(-471.7, 1575.4), Vector2(-467.4, 1577.4), Vector2(-465.8, 1584.3), Vector2(-471.0, 1585.6), Vector2(-475.2, 1582.2), Vector2(-477.6, 1579.2)],
	[Vector2(-468.0, 1597.4), Vector2(-464.4, 1599.1), Vector2(-458.2, 1609.4), Vector2(-459.4, 1610.0), Vector2(-466.6, 1602.6)],
	[Vector2(-456.2, 1605.8), Vector2(-450.8, 1610.0), Vector2(-452.1, 1613.6), Vector2(-456.6, 1611.6)],
]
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

enum ZbpElevation { CASEMENTS, ARCHES, TENEMENT, GUARDED }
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
	# Mokotowska 19 and 12 are whole houses of their own (landmarks/mokotowska.gd, 2026-12-23).
	# Both Wyzwolenia connecting wings and the pilastered Marszałkowska south return.
	[Vector2(-347.9, 1551.0), Vector2(-324.1, 1552.0), 18.4, 7, 4, ZbpElevation.ARCHES],
	[Vector2(-325.6, 1582.0), Vector2(-348.9, 1581.1), 18.9, 7, 4, ZbpElevation.ARCHES],
	[Vector2(-380.3, 1619.8), Vector2(-375.8, 1618.2), 22.8, 1, 5, ZbpElevation.CASEMENTS],
	[Vector2(-375.8, 1618.2), Vector2(-363.9, 1651.2), 22.8, 9, 5, ZbpElevation.CASEMENTS],
	# Mokotowska 15 is a whole house of its own (landmarks/zbawiciela_houses.gd, 2026-12-24).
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
		elif i == 1:
			extent.append(PackedVector2Array(ZBP_CURVE_YARD))
		elif i == 2:
			extent.append(PackedVector2Array(ZBP_EAST_YARD))
	for plan: Array in ZBP_STREET_FRONTS:
		extent.append(PackedVector2Array([plan[0], plan[1]]))
	sites[-1]["box"] = _box_of(extent)
	sites[-1]["replaces_photo_fronts"] = ["b6873"]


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
	if index == 1:
		back = _zbp_curve_face(front, back)
	var body := _zbp_body(index, front, back)
	var roof := _g + float(ZBP_WALL_HEIGHTS[index])
	var col := PAL_CREAM_STONE
	if index == 0:
		_prism(body, _g - 0.45, roof, col, ZBP_WALL_ROOFS[index], M_STONE, M_STONE)
	else:
		_mh_flat(body, -0.45, float(ZBP_WALL_HEIGHTS[index]) + 0.35, col, ZBP_WALL_ROOFS[index], PAL_WHITE_STONE)
		_zbp_roof(index, roof - _g - 0.1)
	_collide(body)
	_prism(_ring_out(body, 0.18), roof - 0.48, roof - 0.09, PAL_WHITE_STONE, Color.TRANSPARENT, M_STONE)
	if index == 1:
		_zbp_curve_back(body, back.size() - 1, roof)
	elif index == 0:
		# the corner house's cornice band (frieze to slab) stays clear of the yard windows
		var band := top + ZBP_HOUSE_STEP * 4.0 + 0.25
		_zbp_yard_faces(body, back.size() - 1, roof, band - 0.45, band + 0.4)
	if index == 0:
		_zbp_corner_house(body, back, top, roof)
		return
	for i in back.size() - 1:
		var a := back[i]
		var b := back[i + 1]
		var w := kit_front_out(a, b, a.direction_to(b).orthogonal())
		_kquad(0.025, w - 0.025, top + (8.2 if index == 2 else 6.40), top + (8.48 if index == 2 else 6.68), 0.061, MDM_TRIM)
		kit_flat(5.7)
		kit_night("flats_warm", roof - _g)
		var plan_c := index == 2 and i >= 2
		var columns := maxi(1, roundi(w / (3.65 if plan_c else 3.05)))
		var floors := 4
		var cols := _spread(0.0, w, columns)
		var pair_w := minf(0.72, w / columns * 0.23)
		for f in floors:
			var y := top + float(([0.94, 5.0, 9.0, 12.4] if index == 2 else [0.94, 3.74, 7.15, 10.1])[f])
			if f == 0 or (index == 1 and f == 1):
				kit_casements(cols, [y], 2.6 if index == 2 else 2.04, pair_w, MDM_FRAME, MDM_GLASS, Bars.TEE, false)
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
	# `_zbp_strip` turns its second line round, so the yards that start at the street's end go in turned.
	var yard := PackedVector2Array(ZBP_CURVE_YARD if index == 1 else ZBP_EAST_YARD)
	yard.reverse()
	return _zbp_strip(back, yard)


## The curved house's street line above the arcade: the wall behind the terrace runs straight on over
## the last bay to the pavement of Mokotowska and turns along it.
func _zbp_curve_face(front: PackedVector2Array, back: PackedVector2Array) -> PackedVector2Array:
	var face := back.slice(0, back.size() - 2)
	var n := back.size()
	var corner: Variant = Geometry2D.line_intersects_line(back[n - 3], back[n - 2] - back[n - 3],
			front[n - 2], front[n - 1] - front[n - 2])
	face.append(corner if corner != null else front[n - 1])
	face.append(ZBP_CURVE_STREET)
	return face


## A felt patch with worn, uneven edges: points along its outline pushed in and out by where they lie.
func _zbp_worn(patch: PackedVector2Array) -> PackedVector2Array:
	var middle := _centre(patch)
	var worn := PackedVector2Array()
	for i in patch.size():
		var a := patch[i]
		var b := patch[(i + 1) % patch.size()]
		var steps := maxi(1, roundi(a.distance_to(b) / 1.3))
		for k in steps:
			var p := a.lerp(b, float(k) / steps)
			worn.append(p.lerp(middle, 0.16 * absf(sin(p.x * 5.3 + p.y * 3.1))))
	return worn


## What the curved and the northeast roof carry: long flues across the house, a plant deck, fresh red
## felt and the frame of an old aerial.
func _zbp_roof(index: int, deck: float) -> void:
	_mode = M_STONE
	if index == 1:
		for patch: Array in ZBP_CURVE_PATCHES:
			_cap(kit_ccw(_zbp_worn(PackedVector2Array(patch))), _g + deck + 0.03, Color("#8f5450"))
		for leg: Array in [[Vector2(-466.4, 1590.4), Vector2(-463.0, 1593.6)], [Vector2(-463.6, 1589.4), Vector2(-466.0, 1594.4)]]:
			var a: Vector2 = leg[0]
			var b: Vector2 = leg[1]
			var peak := Vector3((a.x + b.x) * 0.5, _g + deck + 2.4, (a.y + b.y) * 0.5)
			_beam(Vector3(a.x, _g + deck, a.y), peak, 0.14, Color("#6b5a5a"))
			_beam(Vector3(b.x, _g + deck, b.y), peak, 0.14, Color("#6b5a5a"))
	else:
		var hall := PackedVector2Array([Vector2(-364.0, 1533.4), Vector2(-359.6, 1531.0), Vector2(-354.2, 1542.6),
				Vector2(-350.4, 1542.8), Vector2(-350.2, 1550.6), Vector2(-357.6, 1550.0), Vector2(-361.6, 1542.0)])
		_prism(hall, _g + deck, _g + deck + 1.1, PAL_WHITE_STONE, ZBP_WALL_ROOFS[2].lightened(0.06), M_STONE, M_STONE)
		deck += 1.0
	var hub := Vector2(-431.0, 1575.0) if index == 1 else Vector2(-382.0, 1550.0)
	for row: Array in (ZBP_CURVE_FLUES if index == 1 else ZBP_EAST_FLUES):
		var at: Vector2 = row[0]
		_mh_box(at, at - hub, Vector2(row[1], row[2]), deck - 0.1, deck + float(row[3]), Color("#c9c2b6"), Color("#77787b"))


## The curved house's back to the yard: white plaster, seven rows of small paired windows, a string
## course under the attic row, and the stair bay that stands out in the middle.
func _zbp_curve_back(body: PackedVector2Array, street_edges: int, roof: float) -> void:
	var n := body.size()
	var white := Color("#ece9e2")
	var tall := roof - _g
	for i in range(street_edges, n):
		var a := body[i]
		var b := body[(i + 1) % n]
		if a.distance_to(b) < 2.0:
			continue
		var w := kit_front_out(a, b, _out(body, a, b))
		_kquad(0.0, w, _g - 0.45, roof - 0.5, 0.03, white)
		kit_face(0.03)
		var stair := i == street_edges + 4
		if stair:
			_kbox(w * 0.28, w * 0.72, 0.0, 0.75, _g - 0.45, roof - 0.5, white.lightened(0.15))
		kit_night("flats_warm", tall)
		kit_flat(5.2)
		var count := maxi(1, floori(w / 2.35))
		for k in count:
			var u := w * (k + 0.5) / count
			var on_stair := stair and u > w * 0.26 and u < w * 0.74
			kit_face(0.75 if on_stair else 0.03)
			for f in 7:
				if on_stair and f in [1, 6]:
					continue
				var low := f == 6
				kit_casements([u], [_g + 1.0 + 2.98 * f + (0.35 if low else 0.0)], 0.85 if low else 1.4, 0.52, MDM_FRAME, MDM_GLASS,
						Bars.MULLION, false)
		kit_face(0.03)
		kit_ledge(0.0, w, _g + 18.35, 0.18, MDM_TRIM, 0.12)
		kit_ledge(0.0, w, _g + 3.55, 0.14, MDM_TRIM, 0.08)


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


## The yard and end walls of the northwest corner house: plain punched windows on every floor from the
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
	var classical := style == ZbpElevation.TENEMENT
	var arched := style == ZbpElevation.ARCHES
	var guarded := style == ZbpElevation.GUARDED
	var trim := MDM_TRIM
	var shade := MDM_SAND if not classical else PAL_WARM_GRANITE.lightened(0.16)
	var stone := PAL_CREAM_STONE if not classical else MDM_STONE
	if arched:
		stone = Color("#d2c2a2")  # both Wyzwolenia wings are browner sandstone than the square
	var belt := _g + 5.45
	var crown := roof - 0.55
	var face := 0.17
	_kquad(0.015, w - 0.015, _g - 0.43, belt, face, shade)
	_kquad(0.015, w - 0.015, belt, crown, face, stone)
	if guarded and bays > 3:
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
		if span >= 2.05 and (gateway or (arched and col % 3 == 0)):
			kit_gateway(u, _g + 0.22, belt - _g - half - 0.64, half, trim)
		var top := belt - (1.47 if gateway or arched else 0.77)
		var foot := _g + (0.24 if col % 3 == 1 else 0.55)
		_kquad(u - half, u + half, foot, top, face + 0.095, ZBP_FRAME)
		_kquad(u - half + 0.11, u + half - 0.11, foot + 0.12, top - 0.10,
				face + 0.125, ZBP_GLASS, M_PAVILION + 0.75)
		_kquad(u - half + 0.11, u + half - 0.11, top - 0.76, top - 0.64,
				face + 0.155, ZBP_FRAME)
		if guarded:
			_kquad(u - 0.04, u + 0.04, foot + 0.13, top - 0.11, face + 0.187, ZBP_FRAME)

	kit_face(face)
	kit_night("flats_warm", roof - _g)
	kit_flat(span * 2.0)
	var step := (crown - belt - 0.20) / rows
	var half := minf(0.83, span * 0.285)
	var top_rows: Array[float] = []
	for j in rows:
		var sill := belt + 0.61 + step * j
		if (j == 0 and classical) or guarded:
			kit_casements(cols, [sill], step * 0.72, half, MDM_FRAME, MDM_GLASS, Bars.MULLION, false)
		else:
			top_rows.append(sill)
		kit_shade(0.18, w - 0.18, sill - 0.12, 0.13, trim)
		if guarded:
			for u: float in cols:
				_kquad(u - half - 0.04, u + half + 0.04, sill + 0.08, sill + 0.15, face + 0.18, MDM_RAIL)
	kit_panes(cols, top_rows, half * 1.86, step * 0.58, MDM_GLASS, 0.056)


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
