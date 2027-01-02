extends "res://scripts/landmarks/shared.gd"
## v0.8 "Landmarks": the buildings that make it Warsaw at a glance, built in code
## from the real footprints and heights in centrum.json (OpenStreetMap outlines and
## building parts, which carry `height` / `min_height`) instead of their GUGiK LoD2 or
## OpenStreetMap lumps: the Palace of Culture and Science (stepped tower, attics and
## pinnacles, clock faces, the gilded spire, the Congress Hall and the wings),
## Złote Tarasy's glass wave, the Rotunda, Varso Tower and its spire, Stadion Narodowy,
## Warszawa Centralna's roof and the gate towers of Most Poniatowskiego. The landmarks loop
## (2026-10-30) adds the skyline's towers (TOWERS: Złota 44, Warsaw Spire, Q22, Rondo 1 and
## the rest), each from its mapped parts in its own colour and skin, and Muzeum Narodowe.
##
## map_builder.gd asks `replaces(p)` for every LoD2 building and OpenStreetMap outline
## (whatever stands in a landmark's zone is dropped), then `build(st)` adds the models
## to the city's building meshes. building.gdshader draws them: UV2.x >= 2 is a
## material code (M_*), UV2.y the wall's top above the ground, UV the metres along and
## up a wall (UV.x < 0 on tops). Every triangle also goes into the helicopter's roof
## grid (map_builder._roof_triangle) and the grid the game picks a tapped landmark
## from; the walls at street level stop the car.
##
## TD-10 (2026-11-15): this file is the core, the site list (`_find_sites`, in card order with the
## quiet sites last), `build()`'s dispatch by key and what the map asks. The models are in
## game/scripts/landmarks/: common.gd (what two areas share) and one file per area, each the base of
## the next, this file extending the last. A new landmark goes into its area's file
## (docs/architecture/extending.md).

## The landmarks loop (2026-10-30): the skyline's towers, so each reads as itself and not as one
## more blue box. Each is built from its mapped building parts (the outline `osm` names; what
## else stands in it is dropped) in its skin, glass colour and roof colour; `crest` adds its
## top: "slope" (Złota 44's sail falls away from its high corner), "frame" (Rondo 1's open
## crown); `mapped` keeps the parts' mapped colours. Colours from photographs, kept a step
## paler than life for the game's palette. The Rondo Daszyńskiego towers (Spire, Skyliner, Unit,
## Mennica, Generation Park Y, the HUB) are the exception: dark navy glass as in life (F's photos,
## 2026-11-17: the light blue read wrong next to them).
const ChunkedSurface := preload("res://scripts/chunked_surface.gd")

const TOWERS := [
	{"key": "zlota44", "use": "flat", "osm": "Złota 44", "style": S_SAIL, "glass": "#bccdd8", "roof": "#e4e8ea", "crest": "slope",
			"podium": "#7c92a4", "podium_style": S_BANDS},
	{"key": "spire", "use": "office", "osm": "Warsaw Spire", "style": S_MIRROR, "glass": "#33475a", "roof": "#b9c4cc",
			"with": [Vector2(-2672.0, 195.0), Vector2(-2745.0, 150.0)]},  # the two crescent wings
	# Q22 and Rondo 1 rebuilt from the top-50 photo set (2026-11-08): _build_q22, _build_rondo1.
	{"key": "q22", "use": "office", "osm": "Q22", "style": S_BANDS, "glass": "#3f5e5c", "roof": "#9ea4a6", "sign": "DELOJT"},
	{"key": "rondo1", "use": "office", "osm": "Rondo 1", "style": S_BANDS, "glass": "#35494c", "roof": "#8b8f8e",
			"base_sign": "ENELMEDIK"},
	{"key": "plater49", "use": "hotel", "osm": "InterContinental", "style": S_GRID, "glass": "#5f7f9a", "roof": "#c3c7c9", "sign": "INTERKONTI"},
	# Cosmopolitan (Twarda 2/4, F's photos 2026-11-08, docs/landmarks/photo-reports/cosmopolitan.md): a dark
	# glass shaft with a red-soffit cantilever over a stepped glass podium (_build_cosmopolitan).
	{"key": "cosmopolitan", "use": "mixed", "osm": "Cosmopolitan", "style": S_GRID, "glass": "#33485d", "roof": "#8d9399"},
	# WTT from the top-50 photo set (T05, 2026-11-08; reworked 2026-11-15, spec wtt.md): the parts by
	# their mapped colours, the dark grey glass drum in floor bands, the warm beige stone slab with
	# punched windows, the plain silver crown (its slits and the mast in skyline.gd) and its name.
	{"key": "wtt", "use": "office", "osm": "Warsaw Trade Tower", "style": S_RIBBON, "glass": "#36434e", "roof": "#8d979c",
			"crown_from": 162.0, "crown": "#c5c6c5", "crown_sign": true, "sign": "UNIKWA", "sign_col": Color(0.95, 0.97, 1.0),
			"skins": {"#f4d9c6": [S_PUNCHED, "#d8c1a5"], "#2e404e": [S_RIBBON, "#36434e"],
					"#a6abaa": [S_BANDS, "#9aa3a8"]}},
	# The Rondo Daszyńskiego towers rebuilt from the Mac's photo reports (F, 2026-11-03;
	# docs/landmarks/photo-reports/skyliner.md, warsaw_unit.md, mennica.md, gpy.md, warsaw_hub.md).
	# `crown_from`: candidate part bases for the opaque crown cladding (`crown`);
	# `crown_sign`: the `sign` goes on that block (in `sign_col`), not on the shaft; `slope_to`: the
	# roof's cut rises towards that side; `roof_plant`: plant on the flat or cut roof (its layout's seed); `fin`: a glass plate on the cut's high corner; `strips`:
	# dark vertical strips at the long faces' ends and middles; `top`: a part's height cap.
	# Skyliner: dark navy mirror glass (a fine spandrel at every floor), the roof cut rising to the east (the Rondo)
	# with a glass fin on the high corner, the black crown block (130-180 m) and the mast at the
	# north end; no real sign up there, so the parody NOSE AGENCY sits on the block's east face, dim grey
	# (night plan C4: the photo report finds no lit sign, so it must not read as one).
	# F's HUB photos (2026-11-06): the fin is bronze-gold (the full-height gold strip under it: BACKLOG).
	{"key": "skyliner", "use": "office", "osm": "Skyliner", "style": S_MIRROR, "glass": "#33424f", "roof_plant": 11, "roof": "#59636b", "sign": "NOSE AGENCY", "sign_col": Color(0.42, 0.45, 0.5),
			"crown_from": 125.0, "crown": "#1e2226", "crown_sign": true, "slope_to": Vector2(1.0, 0.0), "fin": "#c9a24a",
			"shops": [["KANTOR", "#ffb81f", 0.25], ["SUSHI", "#ff4a6a", 0.7]], "shops_dir": Vector2(0.0, -1.0)},
	# Warsaw Unit: dark navy glass between black strips (each corner and the middle of the long
	# faces), the 22 m black crown block (180-202 m) with the insurer's logo, here WARTKA in white (Mapillary night photo, Dec 2025: the name
	# reads white at night; night plan C4).
	# RD-1 (2026-11-06, the report and street photos): the shaft tapers from the 27 m base to
	# 90 % at 168.8 m and the crown stands on the narrowed top (`taper`: from, to, scale); the
	# base's lifted wings (9 m up) stand over a glass hall set 6 m in, so the tower's foot reads
	# as the two-storey gate (`hall`); F's photos (2026-11-06) show the podium blocks clad in a
	# fine grid of warm grey stone panels, floodlit at night (`podium`, `podium_style`).
	# The Dragon Skin (F's photos and notes, 2026-11-19): that "stone" is the kinetic skin of loose
	# aluminium plates over the podium box east of the shaft, crossed by white light slits, lit
	# salmon pink at night, with a green wall in a recess and the tenant's red name (`scales`: the
	# plates' colour, building.gdshader S_SCALES; skyline.gd _unit_skin_dress); the shaft's glass
	# runs down to the ground (`podium` is the tower's glass), and the café on the corner (`shops`).
	{"key": "unit", "use": "office", "osm": "Warsaw Unit", "style": S_MIRROR, "glass": "#2e3f56", "roof_plant": 12, "roof": "#8a96a0", "sign": "WARTKA",
			"crown_from": 168.8, "crown": "#1b1e22", "crown_sign": true, "sign_col": Color(0.96, 0.97, 1.0), "strips": "#20252c",
			"taper": Vector3(27.0, 168.8, 0.9), "hall": 6.0, "podium": "#2c4264", "podium_style": S_MIRROR,
			"scales": "#80878e", "shops": [["STARY BAKS", "#2fd18a", 0.35]]},
	# Mennica Legacy Tower (Prosta 18, the bank's head office): two sloping glass blades with
	# silver fins, built whole from photos (skyline.gd _build_mennica, docs/landmarks/specs/mennica.md).
	# F's photos (2026-11-06): the bank's white name high on the faces, here the parody MBĄK.
	{"key": "mennica", "use": "office", "osm": "Mennica Legacy Tower", "style": S_MIRROR, "glass": "#37547a", "roof": "#b5c0c9",
			"sign": "MBĄK", "sign_col": Color(0.95, 0.97, 1.0), "lobby": "#8a4a32", "columns": "#c9ced3"},
	# Generation Park Y: dark blue glass in a white grid (white piers every 3 m), a flat roof; 140 m.
	# RD-3 (2026-11-06): black spandrel patches a bay or two wide every few storeys and the two
	# dark top storeys (`patches`), and the decked roof terraces of the Z and X wings (`terraces`:
	# a point in each wing's roof, its deck at the roof's mapped height).
	{"key": "gpy", "use": "office", "osm": "Generation Park Y", "style": S_GRID, "glass": "#3c4c5a", "roof_plant": 13, "roof": "#8d969c",
			"patches": "#1a1d22", "terraces": [Vector3(-2654.0, 43.9, 268.0), Vector3(-2687.0, 53.8, 286.0), Vector3(-2605.0, 37.3, 300.0)],
			"shops": [["PIEKARNIA", "#ffcf5a", 0.3], ["APTEKA", "#33ff73", 0.75]]},
	# The Warsaw HUB's two glass towers (unnamed in OpenStreetMap: found by a point, `at`, in
	# the tallest building there): dark blue glass, flat roofs; B (the south one) stands about
	# 15 % lower than A in the photos though OSM gives both 130 m.
	# RD-4 (2026-11-06): a 1.5 m parapet with a silver edge and the grey plant blocks on each
	# roof (`parapet`, `plant`), and the 8 x 12 m glazed skylight on the 10.9 m podium between
	# the two (`skylight`: its rectangle, the podium's height).
	{"key": "hub_b", "use": "office", "at": Vector2(-2677.0, 576.0), "style": S_MIRROR, "glass": "#3f6078", "roof_plant": 14, "roof": "#b8bcbf",
			"parapet": "#c8ccd0", "plant": Vector2(17.0, 13.0), "skylight": [Rect2(-2678.0, 599.0, 9.0, 12.0), 10.9],
			"shops": [["RAMEN", "#ff6a3a", 0.3], ["KAWA", "#ffe2b0", 0.7],
					["ORAKEL", "#ff3b30", 0.18, 0.0, 7.6, 1.0], ["STANDARD CZARTER", "#3fb4ff", 0.62, 0.0, 7.6, 1.0]],
			"screen": 4.5},
	{"key": "hub_c", "use": "office", "at": Vector2(-2677.0, 633.0), "style": S_MIRROR, "glass": "#3f6078", "roof_plant": 15, "roof": "#b8bcbf", "top": 112.0,
			"parapet": "#c8ccd0", "plant": Vector2(12.0, 8.0), "screen": 4.5,
			"shops": [["HUB", "#f2f4f6", 0.5, 0.0, 4.0, 2.4]]},
	# The HUB's third, round-ended tower is the hotel (85 m): cream fins over narrow windows, a
	# dark band over the glazed ground floors.
	# F's photos (2026-11-19): the office towers' glass runs 4.5 m over their roofs under a dark
	# crown band (`screen`), the tenants' names over the podium's street front (parodies); the
	# hotel's name twice on its band and The Roof bar on top (`the_roof`, `band_signs`:
	# [word, colour, facing, height, letter height]).
	{"key": "crowne", "use": "hotel", "at": Vector2(-2706.0, 512.0), "style": S_TILE, "glass": "#e8e4da", "roof": "#b8bcbf", "cool": true,
			"band": "#3a3c40", "the_roof": true,
			"band_signs": [["KORONA", "#f4f1ea", Vector2(0.0, -1.0), 10.1, 0.8], ["PLAZA", "#f4f1ea", Vector2(0.0, -1.0), 9.0, 0.8],
					["HOLIDEJ INN", "#7fd35a", Vector2(0.7, -0.7), 9.6, 0.8],
					["KORONA PLAZA", "#f4f1ea", Vector2(1.0, -0.3), 9.6, 0.8]]},
	# The Zachodnia offices by the tracks (F, 2026-11-06; street photos from Mapillary and Panoramax,
	# refs/equator*, refs/brama): Brama Zachodnia is the terracotta tower with a green-glazed ground
	# floor; Equator a graphite block in ribbon glazing over a perforated-metal car-park screen;
	# Equator II graphite with blue-grey ribbon glass. The software house on Equator II's 9th floor
	# gets the parody BLUZOFT on the roof edge.
	{"key": "brama", "use": "office", "osm": "Brama Zachodnia", "style": S_PUNCHED, "glass": "#c99573", "roof": "#8d8a86", "h": 47.2},
	# Both stand on modelled street blocks (blk_31002630, blk_305521858) that carry their roofs and
	# plant: `on_block` (the block's roof height) leaves the body to the block, the tower adds its sign.
	{"key": "equator", "use": "office", "block": "31002630", "osm": "Equator", "style": S_RIBBON, "glass": "#4a5a6c", "roof": "#8a8f93", "h": 53.8, "on_block": 63.4},
	{"key": "equator2", "use": "office", "block": "305521858", "osm": "Equator II", "style": S_RIBBON, "glass": "#5a7490", "roof": "#8a8f93", "h": 50.5, "sign": "BLUZOFT",
			"on_block": 61.9},
	{"key": "skysawa", "use": "office", "osm": "Skysawa", "style": S_BANDS, "glass": "#566874", "roof": "#8f9596", "roof_plant": 19},
	# Błękitny Wieżowiec (Plac Bankowy 2, 1991): untinted reflective float glass that mirrors the
	# sky, hence blue (its first cladding was copper, the "Golden Tower"; spec blekitny.md). Deep
	# blue panes in the kit's grid skin (F's look check, 2026-11-15): the glass shader read it grey.
	{"key": "blekitny", "use": "office", "osm": "Błękitny Wieżowiec", "style": S_GRID, "glass": "#2f6cbf", "roof": "#9aa3aa", "cool": true},
	# The blue glass office north of Hotel Warszawa on Plac Powstańców (F's photos, 2026-11-08): the
	# GUGiK LoD2 mesh of this 70 m tower is open (walls and roof in pieces: it read see-through with
	# a broken top), so the mapped outline is built whole, in solid blue reflective glass.
	{"key": "powstancow_blue", "use": "office", "at": Vector2(-792.0, -97.0), "style": S_MIRROR, "glass": "#35649f", "roof": "#8d969e",
			"h": 70.0, "cool": true},
	{"key": "wcf", "use": "office", "osm": "Warszawskie Centrum Finansowe", "style": S_DARK, "glass": "#4d6862", "roof": "#7d8580"},
	# The dusk loop (2026-10-31): Centrum LIM holds the Marriott (the 140 m tower at about
	# (-1308, 697)), so the one site is dressed as it: dark green-black glass in a fine grid,
	# dark bands, a lattice mast and the names (_marriott; rebuilt from photos 2026-11-15, spec lim.md).
	{"key": "lim", "use": "mixed", "osm": "Centrum LIM", "style": S_GRID, "glass": "#132a2e", "roof": "#6f777b", "sign": "PREZYDENT", "marriott": true},
	# Chałubińskiego 8 (Oxford Tower): the car maker's lit name on its crown (F's LIM photos,
	# 2026-11-06), as the parody CZERY.
	{"key": "chalubinskiego8", "use": "office", "osm": "Chałubińskiego 8", "style": S_FINS, "glass": "#2f6f8f", "roof": "#c9cfd2", "mapped": true,
			"sign": "CZERY"},
	# Spektrum from the top-50 photo set (T35, 2026-11-08): the parts by their mapped colours, the
	# drum in blue glass between white aluminium bands, the dark slabs in a square dark-glass grid.
	# Rebuilt from F's photos (2026-11-13, _build_spektrum): the glass fin, the podium, the crown's
	# screens and the rooftop club THE WJU, colours in its SPEKTRUM_* constants.
	{"key": "spektrum", "use": "office", "osm": "Spektrum Tower", "style": S_BANDS, "glass": "#4a6d86", "roof": "#7c878c", "mapped": true},
	# The Bridge is its own site now (_build_bridge, F's photos 2026-11-06).
	# The second pass: the rest of the skyline over 80 m (the hotels by their addresses).
	{"key": "grzybowska63", "use": "hotel", "osm": "Hilton Warsaw City", "style": S_BANDS, "glass": "#4d7590", "roof": "#9aa5ad", "sign": "CHILTON"},
	{"key": "jp2_21", "use": "hotel", "osm": "The Westin Warsaw", "style": S_GRID, "glass": "#567072", "roof": "#8d8781", "sign": "WESTYNKA",
			"skins": {"#9f948b": [S_PUNCHED, "#c9b8ae"]}, "roof_plant": 17},
	# The Novotel is modelled whole from F's five photos (2026-11-07): _build_novotel.
	{"key": "marszalkowska94", "use": "hotel", "osm": "Novotel Warszawa Centrum", "style": S_TILE, "glass": "#d9dcdf", "roof": "#c9c9c2", "novotel": true},
	{"key": "central", "use": "office", "osm": "Central Tower", "style": S_DARK, "glass": "#3e5c78", "roof": "#6f7d88"},
	# Ilmet (Al. Jana Pawła II 15, 103 m; rebuilt from photos 2026-12-21, spec ilmet.md): _build_ilmet.
	{"key": "ilmet", "use": "office", "osm": "Ilmet", "style": S_BANDS, "glass": "#a65842", "roof": "#88827a"},
	# Platinum Towers from the top-50 photo set (T36, 2026-11-08): cream stone piers with punched
	# windows at the corners, the glass between them banded by the balconies' white glass railings.
	{"key": "platinum_a", "use": "flat", "osm": "Platinum Tower A", "style": S_RIBBON, "glass": "#6b7f8e", "roof": "#c4c8c8", "mapped": true,
			"skins": {"#c1a48b": [S_PUNCHED, "#e4e0d6"], "#647887": [S_BANDS, "#8aa1ad"]}},
	{"key": "platinum_b", "use": "flat", "osm": "Platinum Tower B", "style": S_RIBBON, "glass": "#6b7f8e", "roof": "#c4c8c8", "mapped": true,
			"skins": {"#c1a48b": [S_PUNCHED, "#e4e0d6"], "#647887": [S_BANDS, "#8aa1ad"]}},
	# The bank tower on Grzybowska (T37, 2026-11-08; OSM name kept for the lookup only): beige stone with punched windows over a green
	# glass grid on the lower floors, the bank's name (the parody) on the crown, grey glass podium.
	# Built whole from photos (landmarks/pepeo_tower.gd): the row keeps the name and the card.
	{"key": "pepeo_tower", "use": "office", "osm": "Pekao Tower", "style": S_PUNCHED, "glass": "#d9d2c2", "roof": "#a9a69c", "mapped": true,
			"sign": "PEPEO ŻUBR",
			"skins": {"#ffffff": [S_PUNCHED, "#d9d2c2"], "#2c4c50": [S_GRID, "#4f7a76"], "#545a56": [S_DARK, "#545a56"],
					"": [S_GRID, "#6f7c80"]}},
	# Widok Towers (F's photos, 2026-11-08, folder E4-widok): pale blue-grey glass in a white
	# aluminium grid, not green; a white roof edge.
	{"key": "widok", "use": "office", "osm": "Widok Towers", "style": S_GRID, "glass": "#86a3b8", "roof": "#c6cbcf", "cool": true},
	# The PZU Tower's two stepped glass volumes (92 and 97 m, one round-topped) in pale
	# green-blue glass with ribbon bands, and its slim white mast (106 m).
	{"key": "pzu", "use": "office", "osm": "PZU Tower", "style": S_RIBBON, "glass": "#8fb5bd", "roof": "#c4cccf"},
	# JM Tower's dedicated mixed-use builder retains the narrow mapped alloy ribs.
	{"key": "jm", "use": "mixed", "osm": "JM Tower", "glass": "#263d57", "mapped": true},
	# Babka Tower (Rondo Zgrupowania AK "Radosław", 2000; spec babka.md, F's photos): a pale grey
	# stone tower with punched windows and a glazed loggia column on each face, the cable firm's
	# parody name on the top floor, a red mast, and the stone office block round its foot (_babka).
	{"key": "babka", "use": "mixed", "osm": "Babka Tower", "style": S_PUNCHED, "glass": "#d9d8d3", "roof": "#9b9794", "sign": "WEKTRA",
			"sign_col": Color(0.3, 0.45, 1.0), "babka": true,
			"with": [Vector2(-2739.5, -2255.0), Vector2(-2736.0, -2200.0)]},  # the 34 m block round its foot, the balcony row on the avenue (_babka_block, _babka_gallery)
	# Atlas Tower (Al. Jerozolimskie 123A, 1999, 116 m; spec atlas-tower.md, _build_atlas_tower):
	# white ceramic-tiled piers, mirror-blue NNW cylinder with three overhanging white rings,
	# wide west curtain wall, stepped 116 m east wing, and white podium with proud blue entrance bay.
	{"key": "atlas_tower", "use": "office", "osm": "Atlas Tower", "style": S_MIRROR, "glass": "#1e3d70", "roof": "#5a5d5f"},
]

## The info cards: name, then Polish and English lines. Facts kept to what is certain.
const INFO := {
	"femina_corner": ["Kino Femina",
			"Kino od lat zamknięte, za to reklama na ścianie gra dalej.",
			"The cinema closed years ago. The advert on the wall still plays."],
	"bar_a_boo": ["Bar a Buu",
			"Szklana muszla na placu Europejskim. W środku turkus, na zewnątrz stolik.",
			"A glass shell on Plac Europejski. Turquoise inside, a table outside."],
	"frascati_3": ["Frascati 3",
		"Dom Lacherta i Szanajcy z długim balkonem na rogu.",
		"Lachert and Szanajca’s flats turn the corner with a long balcony."],
	"frascati_4": ["Willa Chmielewskich",
		"Willa Wroczyńskiej i Schayera. Jej poziome pasy przetrwały wojnę.",
		"Wroczyńska and Schayer’s villa still wears its horizontal bands."],
	"frascati_6": ["Frascati 6",
		"Ciepły piaskowiec i narożne okna nad chodnikiem.",
		"Warm sandstone and corner windows above the pavement."],
	"frascati_8_10": ["Frascati 8/10",
		"Balkony willi Kostaneckiego otwierają się na zieleń.",
		"The Kostanecki villa’s balconies look into the trees."],
	"frascati_8_10a": ["Frascati 8/10A",
		"Dom w głębi ogrodu, tuż za niskimi garażami.",
		"A home tucked into the garden beyond the low garages."],
	"frascati_12": ["Willa Handzelewicza",
		"Willa z kolumnowym gankiem na zakręcie Frascati.",
		"A villa with a columned porch at the bend in Frascati."],
	"frascati_14": ["Frascati 14",
		"Długie balkony wychodzą na cichy parkowy odcinek ulicy.",
		"Long balconies face the quiet park end of the street."],
	"nullo_13": ["Francesca Nullo 13",
		"Jasny dom z szerokimi oknami nad kamiennym cokołem.",
		"A pale house with wide windows above a stone base."],
	"konopnickiej_3": ["Marii Konopnickiej 3",
		"Piaskowcowe wykusze to podpis Gelbarda i Sigalina.",
		"Sandstone bay windows are Gelbard and Sigalin’s signature."],
	"konopnickiej_5": ["Marii Konopnickiej 5",
		"Kamienica Pniewskiego z tarasem nad koronami drzew.",
		"Pniewski’s apartment house has a terrace above the trees."],
	"wiejska_12": ["Wiejska 12",
		"Równe rzędy jasnych okien nad kamiennym parterem.",
		"Even rows of white windows sit above a stone ground floor."],
	"wiejska_12a": ["Wiejska 12A",
		"Kamienna fasada zakręca razem z ulicą.",
		"The stone facade turns with the street."],
	"wiejska_14": ["Wiejska 14",
		"Długie pasy okien podkreślają linię Wiejskiej.",
		"Long bands of windows follow the line of Wiejska."],
	"sejm_fr_front_wing": ["Skrzydło kompleksu sejmowego",
		"Wąskie skrzydło biur za gmachem Kancelarii Senatu.",
		"A narrow office wing behind the Senate Chancellery."],
	"wiejska_10": ["Kancelaria Prezydenta RP",
		"Gmach dawnej Izby Przemysłowo-Handlowej przy Wiejskiej.",
		"The former Chamber of Commerce and Industry on Wiejska."],
	"frascati_gate_north": ["Północna wartownia przy Wiejskiej",
		"Mała biała wartownia przy bruku Frascati.",
		"A small white guardhouse by the Frascati cobbles."],
	"frascati_gate_south": ["Południowa wartownia przy Wiejskiej",
		"Biała wartownia przy wejściu od Wiejskiej.",
		"A white guardhouse beside the Wiejska entrance."],
	"willa_pniewskiego": ["Willa Pniewskiego",
		"Kamienny dom i pracownia architekta na skraju skarpy.",
		"The architect’s stone home and studio on the escarpment."],
	"targowa74": ["Dawna Dyrekcja Kolei", "Gmach dawnej Dyrekcji Okręgowej Kolei Państwowych (1928–30), z doryckim portykiem od Targowej.", "The former State Railways district directorate (1928–30), its Doric portico facing Targowa."],
	"dobra55": ["Dobra 55 (UW)", "Gmach Wydziału Neofilologii i Lingwistyki Stosowanej Uniwersytetu Warszawskiego naprzeciwko BUW-u.", "The University of Warsaw’s Faculty of Modern Languages opposite the university library."],
	"nowowiejska": ["XIV LO im. Staszica i Internat", "Gmach XIV Liceum im. Stanisława Staszica i internat przy Nowowiejskiej 37A na Ochocie.", "The XIV LO Stanisław Staszic high school and boarding house complex at Nowowiejska 37A in Ochota."],
	"kaw": ["Zajezdnia Praga", "Zabytkowa hala postojowa tramwajów z 1925 roku przy ul. Kawęczyńskiej 16A.", "Historic 1925 Praga tram depot hall at Kawęczyńska 16A."],
	"pwt": ["Pracownia Przewrotu Kopernikańskiego", "Szklano-stalowy budynek badawczy Centrum Nauki Kopernik przy Wybrzeżu Kościuszkowskim 18, z panelami słonecznymi na dachu.", "The Copernicus Science Centre’s glass-and-steel research lab at Wybrzeże Kościuszkowskie 18, with roof solar panels."],
	"m11": ["Urząd Dzielnicy Praga-Północ", "Jasny gmach urzędu przy Kłopotowskiego 15.", "The pale district offices at Kłopotowskiego 15."],
	"m12": ["Szkoła Poligraficzna", "Szkoła na Stawkach z zębatym dachem warsztatów.", "The printing school on Stawki, with a sawtooth workshop roof."],
	"m13": ["Dobra 32", "Grafitowe apartamenty i sąsiedni biurowiec przy Zajęczej.", "Graphite apartments and their office neighbour on Zajęcza."],
	"m14": ["Leszno 12", "Jasny biurowiec z zaokrąglonym łącznikiem.", "A pale office block with a curved connector."],
	"m15": ["Aleja Niepodległości 235/237", "Dom mieszkalny z narożnym lokalem przy Nowowiejskiej.", "Flats with a corner shop by Nowowiejska."],
	"m16": ["Szkoła przy Targowej 86", "Modernistyczna szkoła przy łuku torów na Pradze.",
		"A modernist school beside the tram curve in Praga."],
	"m17": ["Szkoła przy Raszyńskiej 22", "Przedwojenny gmach szkolny na Ochocie.",
		"An interwar school building in Ochota."],
	"m18": ["Zygmunta Słomińskiego 1", "Dawna szkoła na skraju parku Traugutta.",
		"A former school on the edge of Park Traugutt."],
	"m19": ["Biurowce przy Nieporęckiej", "Dwa ceglane biurowce przy dawnych zakładach.",
		"Two brick office blocks beside the former works."],
	"m20": ["Skrzydło przy Kruczej", "Wapienne skrzydło gmachu Ministerstwa Rolnictwa.",
		"The limestone wing of the Ministry of Agriculture."],
	"m21": ["Pawilon Towarowa 33", "Klinowy pawilon handlowy przy Towarowej.", "A wedge-shaped retail pavilion on Towarowa."],
	"m22": ["Szpital przy Karowej", "Szpital z czerwonymi dachami nad Wisłą.", "A hospital with red roof ranges by the Vistula."],
	"m23": ["Dawny Szpital na Solcu", "Dawne skrzydła szpitalne przy torach.", "Former hospital wards beside the railway."],
	"m24": ["Gmach Ministerstwa Rolnictwa", "Kamienny gmach z długim dziedzińcem.", "A stone ministry building around a long courtyard."],
	"m25": ["Centrum Milenium", "Biurowiec z pasami szyb u zbiegu dwóch ulic.", "An office building with ribbon windows around the corner."],
	"m26": ["Technikum Samochodowe",
			"Szkoła z halą warsztatową przy alei Jana Pawła II.",
			"Automotive school and workshop off Jana Pawła II Avenue."],
	"m28": ["Centrum Okopowa",
			"Jasny gmach z dwoma płaskimi dachami przy Okopowej.",
			"A pale building with two flat roof decks on Okopowa."],
	"m29": ["Jasna 24",
			"Wąski gmach biurowy z dwiema dobudowanymi kondygnacjami.",
			"A narrow office block with two added upper floors."],
	"m30": ["Krucza 6/14",
			"Różowy gmach z podcieniami przy Kruczej.",
			"A rose-coloured office block with an arcade on Krucza."],
	"m31": ["Dubois 5A", "Trójkątny biurowiec na Muranowie.", "A triangular office building in Muranów."],
	"m32": ["Żelazna 61", "Zaokrąglony biurowiec przy Grzybowskiej.", "The rounded office wing by Grzybowska."],
	"m33": ["Żurawia 6/12", "Długi biurowiec z podcieniem przy ulicy Żurawiej.", "A long office building with an arcade on Żurawia."],
	"m34": ["Grzybowska 81", "Ciemny biurowiec naprzeciw muzeum.", "A dark office building across from the museum."],
	"m35": ["Jana Zamoyskiego", "Jasne skrzydło historycznej fabryki czekolady.", "The pale street wing of the historic chocolate factory."],
	"m37": ["Liceum im. Jakuba Jasińskiego", "Długie skrzydło szkolne przy Grochowskiej.",
			"A long classroom wing facing Grochowska."],
	"m38": ["Pańska 73", "Biurowiec z niższym skrzydłem przy Żelaznej.",
			"A corner office with a low wing on Żelazna."],
	"m39": ["Pańska 77/79 i 81/83", "Biurowe kamienice ze szklanym dachem nad dziedzińcem.",
			"Office ranges with a glazed roof over part of the court."],
	"m40": ["Szpital Nowowiejski", "Ceglane skrzydła przy otwartym dziedzińcu.",
			"Brick hospital wings around an open court."],
	"motel_one": ["Motel One Warsaw-Chopin",
			"Hotel przy Tamce naprzeciwko muzeum Chopina.",
			"A hotel on Tamka opposite the Chopin Museum."],
	"bulwar_kopernik": ["Bulwar przy Koperniku",
			"Kamienny stok przy muzeum i dwa zejścia nad Wisłę.",
			"A stone bank by the museum and two levels of riverside steps."],
	"statki_powisle": ["Statki na Powiślu",
			"Za czerwonym statkiem nocą błękitna linia okala pokład barki.",
			"Beyond the red ship, a blue line circles the barge at night."],
	"bulwar_stone_a": ["Nabrzeże pod mostem",
			"Pod mostem schodzą ku rzece dwa poziomy kamiennych nabrzeży.",
			"Two stone quays step down to the river under the bridge."],
	"bulwar_stone_b": ["Bulwary przy kładce",
			"Zielone schody i kamienny łuk nad przejściem pod jezdnią.",
			"Planted steps and a stone arch over the passage under the road."],
	"bulwar_solec": ["Schodki na Solcu",
			"Sześć rzędów kamiennych siedzeń między mostem kolejowym a mostem Poniatowskiego.",
			"Six rows of stone seats between the railway bridge and Poniatowski Bridge."],
	"barki_solec": ["Barki na Solcu",
			"Dwie barki i czerwony holownik. Wieczorem nad pokładem zapalają się żarówki.",
			"Two barges and a red tug. At dusk a string of bulbs lights up over the deck."],
	"bulwar_plac": ["Wodny plac zabaw na bulwarach",
			"Kamienny sum i fontanny z chodnika. Ławica obok pływa w piasku.",
			"A stone catfish and pavement jets. The shoal next door swims in sand."],
	"wk_blocks_a": ["Wybrzeże Kościuszkowskie 45",
			"Trzy pawilony mieszkań nad Wisłą, z ogrodami na dachu.",
			"Three blocks of flats by the river, with gardens on the roof."],
	"wk_blocks_b": ["Leszczyńska 4",
			"Szklane balkony, każdy o krok obok sąsiada, i brama na dziedziniec.",
			"Glass balconies out of step and a gateway to the court."],
	"wk_back_a": ["Nowy blok przy Elektrowni Powiśle",
			"Długi jasny blok obok dawnej elektrowni.",
			"A long pale block beside the old power station."],
	"wk_back_b": ["Zachodnie skrzydło zabudowy przy Lipowej",
			"Piaskowe skrzydło osiedla za blokami przy Wybrzeżu.",
			"The sand-coloured west wing of the estate behind the riverside blocks."],
	"wk_back_c": ["Biała kamienica przy Lipowej",
			"Pięciopiętrowy jasny dom przy Lipowej.",
			"A five-storey pale house on Lipowa."],
	"wk_back_d": ["Szary blok przy Lipowej",
			"Sześciopiętrowy szary dom przy Lipowej.",
			"A six-storey grey house on Lipowa."],
	"wk_back_e": ["Kamienice z czerwonymi dachami przy Dobrej",
			"Dwie kremowe kamienice pod czerwonymi dachami.",
			"Two cream houses under red roofs."],
	"holiday_inn": ["Holiday Inn Warsaw City Centre",
			"Smukły hotel na trójkątnej działce przy Twardej.",
			"A slender hotel on a triangular plot on Twarda."],
	"wise_point": ["Wise Point",
			"Biurowiec z półkolistą fasadą nad placem.",
			"An office tower with a curved front above the plaza."],
	"life_building": ["LIFE Building",
			"Dawny Atrium Tower z zaokrąglonym skrzydłem.",
			"The former Atrium Tower with a rounded wing."],
	"zaglebie_row": ["Zagłębie Kebabowe",
			"Rząd pawilonów z zielonymi dachami przy alei Jana Pawła II.",
			"A row of green-roofed pavilions on Aleja Jana Pawła II."],
	"nowolipie17b": ["Nowolipie 17B",
			"Pięciokondygnacyjny blok za pawilonami na Muranowie.",
			"A five-storey Muranów apartment block behind the pavilions."],
	"kino_muranow": ["Kino Muranów",
			"Kino studyjne z 1951 roku. Przed nim fontanna z puttami.",
			"An arthouse cinema since 1951. A fountain with putti in front."],
	"kamienica_muranow": ["Kamienica Muranów",
			"Biały dom przy Dzielnej 72 z łukami i zielonymi tarasami.",
			"A white house at Dzielna 72 with rounded corners and roof gardens."],
	"pasaz_muranow": ["Pasaż Muranów",
			"Galeria przy alei Jana Pawła II z witrynami pod wysuniętym piętrem.",
			"A gallery on Jana Pawła II with shops under a projecting floor."],
	"ibis_stare_miasto": ["Hotel Żuraw",
			"Hotel na Muranowskiej z zaokrąglonym narożnikiem i podcieniem.",
			"A hotel on Muranowska with a rounded corner and a covered walk."],
	"plywalnia_foka": ["Pływalnia Foka",
			"Pływalnia przy Esperanto 5 z łukowym dachem i świetlikami.",
			"A blue swimming hall at Esperanto 5 with a curved roof and skylights."],
	"dom_studencki_4": ["Dom studencki nr 4",
			"Akademik przy Zamenhofa 10A, za blokiem od ulicy.",
			"A student residence set back from Zamenhofa Street at 10A."],
	"bursa_6": ["Bursa nr 6",
			"Bursa przy Okopowej 55A, z łukiem przy północnym narożniku.",
			"A residence at Okopowa 55A with a curved northern corner."],
	"sp_210": ["Szkoła Podstawowa nr 210",
			"Szkoła przy Karmelickiej 13 z krytym przejściem do hali.",
			"The school at Karmelicka 13 has a covered link to its gym."],
	"intraco": ["Intraco",
			"Wieżowiec biurowy z 1975 roku przy Stawki 2, w ciemnozielonym szkle.",
			"A 1975 office tower at Stawki 2, wrapped in dark teal mirror glass."],
	"intraco_prime": ["Intraco Prime",
			"Niebieski biurowiec przy ul. Stawki 2B z narożnym podcieniem.",
			"A blue-glass office block at Stawki 2B with a corner arcade."],
	"palace": ["Pałac Kultury i Nauki",
			"237 m razem z iglicą. Otwarty w 1955 roku.",
			"237 m with its spire. Opened in 1955."],
	"lawrynowicz": ["Kamienica Ławrynowicza",
			"Pasiasta jak tort: żółta i czerwona cegła, arkady i schodkowe szczyty przy Alejach Ujazdowskich.",
			"Striped like a layer cake: yellow and red brick, arcades and stepped gables on Aleje Ujazdowskie."],
	"wedel": ["Kamienica Wedla",
			"Biała, bogato zdobiona kamienica, a nad jej rogiem cwałuje neonowa zebra.",
			"A white tenement with a neon zebra galloping over the corner."],
	"szpitalna5": ["Szpitalna 5",
			"Narożna kamienica w brzoskwiniowym tynku, z balkonami i ślepą arkadą na rogu.",
			"A corner tenement in peach plaster, with iron balconies and a blind arch at the corner."],
	"adwentysci": ["Kościół Adwentystów na Foksal", "Zbór w żółtej kamienicy za ogródkiem.", "A church inside a yellow house behind a front garden."],
	"plebania_zwycieskiej": ["Plebania parafii Matki Boskiej Zwycięskiej", "Plebania za ogrodzeniem, w kremowym tynku.", "The presbytery behind its railings, in cream plaster."],
	"plebania_pallotynow": ["Plebania przy Skaryszewskiej", "Plebania pallotynów obok kaplicy Matki Boskiej Częstochowskiej.", "The Pallottines' presbytery beside the Our Lady of Częstochowa chapel."],
	"pallotyni_dom": ["Dom pallotynów przy Skaryszewskiej", "Dom zakonny pallotynów za kościołem Chrystusa Króla.", "The Pallottine fathers' house behind the church of Christ the King."],
	"plebania_zagorna": ["Plebania przy Zagórnej", "Dom parafii Matki Bożej Częstochowskiej, w szarym tynku jak kościół.", "Our Lady of Częstochowa's parish house, in the church's grey render."],
	"rodziny_maryi_pawilon": ["Pawilon sióstr Rodziny Maryi", "Niski dom przy klasztorze sióstr, pod zieloną miedzią.", "The low house by the sisters' convent, under green copper."],
	"plebania_leszno": ["Plebania parafii Narodzenia NMP", "Plebania kościoła na Lesznie, w łososiowym tynku jak kościół.", "The presbytery of the church on Leszno, in the church's salmon plaster."],
	"misjonarze_tyl": ["Dom zakonny Księży Misjonarzy", "Tylne skrzydło domu misjonarzy przy kościele Świętego Krzyża.", "The back wing of the Missionaries' house by the Holy Cross church."],
	"solec_dom": ["Dom przy kościele Świętej Trójcy na Solcu", "Dom parafii Świętej Trójcy, w kremowym tynku jak kościół.", "Holy Trinity parish's house, in the church's cream plaster."],
	"dom_parafialny_barbara": ["Dom Parafialny im. Prymasa Tysiąclecia", "Dom parafii św. Barbary, w żółtym tynku przy Świętej Barbary.", "St Barbara's parish house, in yellow plaster on Świętej Barbary."],
	"szarytki_zaulek": ["Domy Szarytek przy zaułku", "Dwa domy sióstr miłosierdzia za klasztorem na Tamce.", "Two houses of the Sisters of Charity behind their convent on Tamka."],
	"faustyna_klasztor": ["Klasztor przy sanktuarium św. Faustyny", "Domy Zgromadzenia Sióstr Matki Bożej Miłosierdzia przy Żytniej.", "The Sisters of Our Lady of Mercy's houses round St Faustina's shrine."],
	"elzbietanki": ["Siostry Elżbietanki", "Dom prowincjalny sióstr za Piekarską, nad ogrodami Podwala.", "The Elizabethan sisters' provincial house behind Piekarska, over the Podwale gardens."],
	"szarytki": ["Siostry Szarytki na Tamce", "Klasztor sióstr miłosierdzia pod skarpą, z wieżyczką.", "The Sisters of Charity under the escarpment, with their turret."],
	"gigantami": ["Kamienica Pod Gigantami",
			"Dwaj kamienni giganci trzymają balkon nad bramą. Dobre miejsce na randkę, jeśli zdążysz.",
			"Two stone giants hold up the balcony over the gate. A fine place for a date, if you get there in time."],
	"filtry": ["Stacja Filtrów Lindleya",
			"Czysta woda dla Warszawy od 1886 roku. William Lindley, Sokrat Starynkiewicz i 36 filtrów ukrytych pod trawą.",
			"Clean water for Warsaw since 1886. William Lindley, Sokrat Starynkiewicz and 36 filter beds hidden under the grass."],
	"tarasy": ["Złote Tarasy",
			"Centrum handlowe pod falującym szklanym dachem, obok biurowce Lumen i Skylight. Otwarte w 2007 roku.",
			"A shopping centre under a rolling glass roof, with the Lumen and Skylight office buildings. Opened in 2007."],
	"rotunda": ["Rotunda",
			"Okrągły szklany pawilon u zbiegu Marszałkowskiej i Alej Jerozolimskich. Klasyczne miejsce spotkań: „pod Rotundą”.",
			"A round glass pavilion where Marszałkowska meets Al. Jerozolimskie. The classic place to meet: \"under the Rotunda\"."],
	"varso": ["Varso Tower",
			"310 m z iglicą: najwyższy budynek w Unii Europejskiej.",
			"310 m with its spire: the tallest building in the European Union."],
	"stadium": ["Stadion Narodowy",
			"Otwarty w 2012 roku na Euro 2012, w misie dawnego Stadionu Dziesięciolecia. Biało-czerwona plecionka fasady.",
			"Opened in 2012 for Euro 2012, in the bowl of the old Tenth-Anniversary Stadium. A red-and-white woven skin."],
	"legia": ["Stadion Leguminy",
			"Stadion przy Łazienkowskiej, dom stołecznych legionistów od 1930 roku, przebudowany w 2010. Biało-czerwono-zielone trybuny pod białym dachem.",
			"The ground on Łazienkowska, home of the capital's legionnaires since 1930, rebuilt in 2010. White, red and green stands under a white roof."],
	"strzelnica_legia": ["Klub Leguminy",
			"Niska hala przy Czerniakowskiej z płytkim dachem.",
			"A low sports hall with a shallow roof on Czerniakowska."],
	"wiselka": ["Wisełka",
			"Hostel pod wiaduktem Trasy Łazienkowskiej.",
			"A hostel below the Łazienkowska interchange."],
	"centralna": ["Warszawa Centralna",
			"Dworzec otwarty w 1975 roku: szklana hala pod płaskim, wysuniętym dachem na paraboloidach hiperbolicznych.",
			"The main station, opened in 1975: a glass hall under a flat overhanging roof on hyperbolic paraboloid shells."],
	"poniatowski": ["Most Poniatowskiego",
			"Most otwarty w 1914 roku. Wieże strzegą wjazdów.",
			"The bridge opened in 1914. Its towers guard the way on."],
	"powisle_towers": ["Wieże wiaduktu przy Powiślu",
			"Druga para bram mostu Poniatowskiego, nad torami linii średnicowej. W jednej z wież od lat działa klub.",
			"The bridge's second pair of gates, over the cross-city line. One of the towers has held a club for years."],
	"kruczk_towers": ["Brama wiaduktu nad Kruczkowskiego",
			"Wieże i arkady mostu Poniatowskiego nad Kruczkowskiego i Alejami 3 Maja, z lat 1904-1914.",
			"The Poniatowski viaduct's towers and arcades over Kruczkowskiego and Al. 3 Maja, 1904-1914."],
	"nordic_park": ["Nordic Park",
			"Granitowa wieża i szklany narożnik biurowca przy Kruczkowskiego 8.",
			"A granite stair tower and a glass curve at 8 Kruczkowskiego."],
	"zlota44": ["Złota 44",
			"192 m. Apartamentowiec Daniela Libeskinda, zwany Żaglem: biała wieża, której narożnik wygina się jak skrzydło orła aż po ostry szczyt.",
			"192 m. Daniel Libeskind's apartment tower, called the Sail: a white tower whose corner sweeps out like an eagle's wing to a sharp tip."],
	"spire": ["Warsaw Spire",
			"220 m. Szklana wieża, smukła przy ziemi i pękata w połowie, z lustrzanym daszkiem nad wejściem i stalowymi kolumnami. Obok dwa łukowe biurowce, Spire B i C, a między nimi plac z fontannami. Otwarta w 2016 roku.",
			"220 m. A glass tower, slim at the ground and swelling halfway up, with a mirrored canopy over the entrance and steel columns. Beside it two curved office blocks, Spire B and C, with a fountain plaza between them. Opened in 2016."],
	"q22": ["Q22",
			"155 m. Ciemnozielone szkło, grafitowa korona i maszt w biało-czerwone pasy. Obok niższe skrzydło ze szklanym, pochyłym dachem. Otwarty w 2016 roku.",
			"155 m. Dark green glass, a graphite crown and a red-and-white mast. Beside it a lower wing with a sloping glass roof. Opened in 2016."],
	"rondo1": ["Rondo 1",
			"159 m, a z anteną 192 m. Zaokrąglony, srebrny front do ronda, ciemna płyta z boku i szklany ekran ponad dachem. Otwarty w 2006 roku.",
			"159 m, 192 m to the antenna. A rounded silver front to the roundabout, a dark slab on its side and a glass screen over the roof. Opened in 2006."],
	"plater49": ["Emilii Plater 49",
			"164 m. Dolne piętra przecina wielki prześwit.",
			"164 m. A great gap cuts through its lower floors."],
	"cosmopolitan": ["Cosmopolitan",
			"160 m. Projekt Helmuta Jahna, białe pasy balkonów.",
			"160 m. Designed by Helmut Jahn: white bands of balconies."],
	"wtt": ["Warsaw Trade Tower",
			"208 m z iglicą. Ciemnoniebieski szklany walec, beżowa kamienna ściana z oknami i srebrna korona. Otwarty w 1999 roku.",
			"208 m with its spire. A dark blue glass drum, a beige stone wall of windows and a silver crown. Opened in 1999."],
	"atlas_tower": ["Atlas Tower",
			"116 m przy placu Zawiszy. Biała krata z płytek, lustrzany walec i trzy obręcze pod dachem.",
			"116 m by Plac Zawiszy. White tiled piers, a mirror cylinder and three rings at the crown."],
	"skyliner": ["Skyliner",
			"195 m przy rondzie Daszyńskiego.",
			"195 m by Rondo Daszyńskiego."],
	"unit": ["Warsaw Unit",
			"202 m przy rondzie Daszyńskiego.",
			"202 m by Rondo Daszyńskiego."],
	"hub_b": ["The Warsaw HUB",
			"Dwie wieże po 130 m nad węzłem przesiadkowym przy rondzie Daszyńskiego.",
			"Two 130 m towers over the interchange at Rondo Daszyńskiego."],
	"hub_c": ["The Warsaw HUB",
			"Dwie wieże po 130 m nad węzłem przesiadkowym przy rondzie Daszyńskiego.",
			"Two 130 m towers over the interchange at Rondo Daszyńskiego."],
	"mennica": ["Mennica Legacy Tower",
			"140 m przy Prostej.",
			"140 m on Prosta."],
	"gpy": ["Generation Park Y",
			"140 m przy rondzie Daszyńskiego.",
			"140 m by Rondo Daszyńskiego."],
	"gpxz": ["Generation Park X i Z",
			"Dwa biurowce przy rondzie Daszyńskiego po bokach wieży Y.",
			"Two office blocks by Rondo Daszyńskiego framing tower Y."],
	"tvp_powstancow": ["Studio przy placu Powstańców",
			"Dawny bank z zaokrąglonym narożnikiem, później studio telewizyjne.",
			"A former bank with a rounded corner, later a television studio."],
	"nsa": ["Naczelny Sąd Administracyjny",
			"Dwa gmachy sądu po obu stronach ulicy Boduena.",
			"Two court buildings stand on either side of Boduena Street."],
	"powstancow_blue": ["Szklana wieża przy placu Powstańców",
			"70 m niebieskiego szkła przy Hotelu Warszawa.",
			"70 m of blue glass beside Hotel Warszawa."],
	"skysawa": ["Skysawa",
			"155 m przy Świętokrzyskiej.",
			"155 m on Świętokrzyska."],
	"blekitny": ["Błękitny Wieżowiec",
			"120 m przy placu Bankowym. Szkło lustrzane z 1991 roku: błękitny, bo odbija niebo.",
			"120 m on Plac Bankowy. 1991 mirror glass: blue because it reflects the sky."],
	"wcf": ["Warszawskie Centrum Finansowe",
			"144 m. Otwarte w 1998 roku.",
			"144 m. Opened in 1998."],
	"lim": ["Centrum LIM",
			"Hotel Prezydent nad Dworcem Centralnym, 140 m, od 1989 roku.",
			"Hotel Prezydent over the Central Station, 140 m, since 1989."],
	"chalubinskiego8": ["Chałubińskiego 8",
			"140 m. Białe żebra na niebieskim szkle.",
			"140 m. White ribs on blue glass."],
	"spektrum": ["Spektrum Tower",
			"128 m przy Twardej. Niebieski walec w białych pasach, ukośna szklana płetwa, a na dachu klub THE WJU: białe kanapy, palmy, wieczorem DJ i pierścień światła nad miastem.",
			"128 m on Twarda. A blue drum in white bands, a slanted glass fin, and on the roof the club THE WJU: white sofas, palms, a DJ in the evening and a ring of light over the city."],
	"bridge": ["The Bridge",
			"174 m szkła przy Placu Europejskim. Fasada złamana ukośnymi szwami jak kartka papieru, na szczycie ciemna korona, a na dachu bank ERZATZ.",
			"174 m of glass on Plac Europejski. Its faces fold along diagonal seams like a sheet of paper, a dark crown on top, and the ERZATZ bank on the roof."],
	"grzybowska77": ["Grzybowska 77",
			"Biurowiec z cegły i kamienia w stylu lat 50.: kamienne filary parteru, długi balkon nad ulicą. Stoi u stóp The Bridge.",
			"An office block of brick and stone in the 1950s style: stone piers on the ground floor, a long balcony over the street. It stands at the foot of The Bridge."],
	"grzybowska63": ["Chilton", "Hotel przy Grzybowskiej 63, 94 m. Na luzie.", "A hotel at Grzybowska 63, 94 m. Chilled."],
	"unique": ["Unique Tower",
			"Białe balkony oplatają trzy budynki przy Grzybowskiej 51.",
			"White balconies wrap around three buildings at Grzybowska 51."],
	"the_form": ["The Form",
			"36 m szkła i zaokrąglonych pasów na 9 kondygnacjach przy Pańskiej 97.",
			"36 m of glass and rounded bands across nine floors at Pańska 97."],
	"jp2_21": ["Westynka", "Hotel przy Jana Pawła II 21, 94 m, z rurą szkła na fasadzie.", "A hotel at Jana Pawła II 21, 94 m, with a glass tube up its front."],
	"marszalkowska94": ["Nowotel", "Hotel przy Marszałkowskiej 94/98, 95 m. Nowy od 1974 roku.", "A hotel at Marszałkowska 94/98, 95 m. New since 1974."],
	"central": ["Central Tower", "115 m przy Alejach Jerozolimskich.", "115 m on Al. Jerozolimskie."],
	"ilmet": ["Ilmet", "103 m.", "103 m."],
	"platinum_a": ["Platinum Tower A", "83 m kremowego kamienia i szklanych balkonów.", "83 m of cream stone and glass balconies."],
	"platinum_b": ["Platinum Tower B", "Bliźniak A: kamienne narożniki, szklane balkony.", "A's twin: stone corners, glass balconies."],
	"hoza_1": ["Hoża 1",
			"Kamienica Sukertów z 1912 roku. Od tyłu goła cegła, bo sąsiad nigdy nie wrócił.",
			"The Sukert tenement of 1912. Bare brick at the back: its neighbour never came back."],
	"mokotowska_73": ["Mokotowska 73",
			"Kamienica w siatce. Czeka na remont dłużej niż Ty na światłach.",
			"A tenement under a net. It has waited for repairs longer than you at the lights."],
	"mokotowska_71": ["Mokotowska 71",
			"Powojenny blok z balkonami na ogród.",
			"A post-war block with balconies over the garden."],
	"mokotowska_67": ["Mokotowska 67",
			"Długi blok z białymi balkonami i gołębiem na ścianie.",
			"A long block with white balconies and a pigeon on the wall."],
	"mokotowska_69": ["Mokotowska 69",
			"Okrągła kawiarnia w ogrodzie między blokami.",
			"A round café in the garden between the blocks."],
	"mokotowska_64": ["Plac Trzech Krzyży 3",
			"Stare pałacowe fronty pod błękitnym dachem, w podwórzu nowy dom.",
			"Old palace fronts under a blue roof, with a new house in the yard."],
	"plac3krzyzy_16": ["Plac Trzech Krzyży 16",
			"Biała kamienica na rogu Nowego Światu.",
			"The white house on the corner of Nowy Świat."],
	"ksiazeca_6": ["Książęca 6",
			"Dwa srebrne hełmy i pięć okien jak bulaje. Morza brak.",
			"Two silver caps and five round windows like portholes. No sea."],
	"nowy_swiat_2": ["Nowy Świat 2",
			"Kamienica na zakręcie. Zegar na dachu śpieszy się bardziej niż Ty.",
			"The house on the bend. The watchmaker on its roof is in a bigger hurry than you."],
	"nowy_swiat_4": ["Nowy Świat 4",
			"Góra odświętna, parter po przejściach.",
			"Sunday best upstairs, a hard life downstairs."],
	"radoslawa_osiedle": ["Dzika 6",
			"Osiedle z czerwonymi basztami. Klatka schodowa jak z zamku, winda jak z bloku.",
			"The estate with red turrets. A castle's staircase, a block of flats' lift."],
	"slominskiego19": ["Słomińskiego 19",
			"Szklany wykusz od alei, tarasy i biała korona nad rondem.",
			"A glass bay facing the avenue, terraces and a white crown above the roundabout."],
	"slominskiego17": ["Słomińskiego 17",
			"Długi dom z zaokrąglonym narożnikiem i sklepami pod podcieniem.",
			"A long block with a rounded corner and shops under the arcade."],
	"burakowska_16": ["Burakowska 16",
			"Nowe bloki ze szklanymi balkonami. Widok na rondo, więc nudno nie jest.",
			"New flats with glass balconies. They look at the roundabout, so it is never dull."],
	"klopot_hotel": ["Hotel Kłopot",
			"Hotel przy ulicy Kłopot. Nazwa uczciwa, śniadanie w cenie.",
			"A hotel on Kłopot, which means Trouble Street. An honest name, breakfast included."],
	"burakowska_yard": ["Podwórko na Burakowskiej",
			"Stary dom z czerwonym dachem. Sąsiadów zburzono, on został.",
			"An old house under a red roof. They pulled its neighbours down; it stayed."],
	"central_garden": ["Osiedle Jeszcze Chwilka",
			"Dwa bloki w stanie surowym. Termin oddania? Jeszcze chwilka.",
			"Two bare apartment shells. When will they be ready? Any minute now."],
	"inflancka_estate": ["Osiedle przy Inflanckiej", "Białe domy dookoła ogrodu, a ogród stoi na dachu garażu. Marchewki sąsiadów mają widok na korki.",
			"White houses round a garden, and the garden sits on the roof of the garage."],
	"stawki_triangle": ["Trójkąt przy Stawki", "Beżowa wieża na działce w kształcie kawałka pizzy.",
			"A beige tower on a plot shaped like a slice of pizza."],
	"carwash_slominskiego": ["Myjnia MOKRA FURA", "Zielona myjnia przy Słomińskiego. Szczotki kręcą, fura błyszczy, a po wyjeździe i tak zaczyna padać.",
			"The green car wash on Słomińskiego. The brushes spin, the car shines, and then it rains."],
	"gdanska_huts": ["Ceglane budki przy wiadukcie", "Dwie budki techniczne przy Dworcu Gdańskim. Co jest w środku? Nikt nie pyta.",
			"Two service huts by Gdańska station. What is inside? Nobody asks."],
	"gdanska_sheds": ["Barak pod czerwonym dachem", "Czerwony dach między parkingiem a torami, obok szara stróżówka.",
			"A red roof between the car park and the tracks, with a grey watchman's hut beside it."],
	"inflancka_small": ["Pawilony przy basenach", "Szatnie, kasa i trybunka pod białym dachem przy Inflanckiej.",
			"Changing rooms, a ticket office and a small stand under a white roof, on Inflancka."],
	"pepeo_tower": ["Wieża PEPEO ŻUBR", "Beżowy kamień nad zielonym szkłem, na Grzybowskiej.", "Beige stone over green glass, on Grzybowska."],
	"lucka": ["Łucka City", "Biały wieżowiec mieszkalny przy Łuckiej 15, 100 m, schodkami w dół do Łuckiej i do Prostej. Na dachu INTERBRUK.",
			"A white residential tower at Łucka 15, 100 m, stepping down to Łucka and to Prosta. INTERBRUK on the roof."],
	"prosta32": ["Prosta 32",
			"Biurowiec w białej betonowej koronce z rombów na niebieskim szkle. Na dachu czerwony MARZYPOL.",
			"An office tower in a white concrete lace of diamonds over blue glass. MARZYPOL in red on the roof."],
	"prosta28": ["Prosta 28",
			"Zielona szklana wieża na stalowych iksach, z tarasami pełnymi drzew na szczycie.",
			"A green glass tower on steel X braces, with terraces full of trees at the top."],
	"widok": ["Widok Towers", "95 m przy Alejach Jerozolimskich.", "95 m on Al. Jerozolimskie."],
	"pzu": ["Wieża PZU", "Biurowiec przy Alejach Jana Pawła II: dwie szklane bryły, jedna z okrągłym szczytem.",
			"An office tower on Al. Jana Pawła II: two glass volumes, one with a round top."],
	"jm": ["JM Tower", "Wieża przy Grzybowskiej 45 z hotelem na górnych piętrach.",
			"Tower at 45 Grzybowska Street with a hotel on the upper floors."],
	"babka": ["Babka Tower",
			"96 m przy rondzie Babka. Mieszkania nad biurami, z 2000 roku.",
			"96 m at the Babka roundabout. Flats over offices, from 2000."],
	"teatr": ["Teatr Wielki",
			"Opera Narodowa. Gmach Antonia Corazziego z 1833 roku: dziesięć kolumn, tympanon z płaskorzeźbą i kwadryga Apollina na attyce.",
			"The National Opera. Antonio Corazzi's building of 1833: ten columns, a carved pediment and Apollo's quadriga on the attic."],
	"kopernik": ["Centrum Nauki Kopernik",
			"Otwarte w 2010 roku. Ogród na dachu, obok miedzianoczerwone planetarium.",
			"Opened in 2010. A roof garden, the copper-red planetarium beside it."],
	"buw": ["Biblioteka Uniwersytecka",
			"Otwarta w 1999 roku. Miedziane strony z tekstami, ogród na dachu.",
			"Opened in 1999. Copper pages of text out front, a garden on the roof."],
	"dziennikarstwa": ["Dawne Łaźnie Majewskiej",
			"Sześć kolumn nad wejściem do dawnych łaźni przy Bednarskiej.",
			"Six columns frame the entrance to the former baths on Bednarska."],
	"artes_liberales": ["Biała Willa",
			"Dobra 72, jasna willa UW za dziedzińcem i dwoma skrzydłami.",
			"Dobra 72, a pale university villa behind a court and two wings."],
	"biurowiec_sklepienie": ["Biurowiec ze szklanym sklepieniem",
			"Jasny gmach przy Senatorskiej z przeszklonym dachem atrium.",
			"A pale Senatorska office with a glass barrel over its atrium."],
	"mbpr": ["Mazowieckie Biuro Planowania Regionalnego",
			"Długa płyta z paneli, z klatką schodową i sklepami u dołu.",
			"A long panel slab with a stair core and shops below."],
	"zus_senatorska": ["Zakład Ubezpieczeń Społecznych",
			"Czerwone dachy i dwa dziedzińce przy Senatorskiej 6/8.",
			"Red roofs and two courtyards at Senatorska 6/8."],
	"resort": ["RESORTO · Bielańska 1",
			"Modernistyczny pawilon z falującym dachem i ogródkiem na Bielańskiej.",
			"A modernist bar pavilion with a pleated concrete roof on Bielańska."],
	"helvetia": ["Helvetia",
			"Dawny drapacz chmur przy Kopernika, odbudowany bez wieży.",
			"The former Kopernika skyscraper, rebuilt without its tower."],
	"gis": ["Główny Inspektorat Sanitarny", "Biura przy Targowej 65 z otwartym dziedzińcem.", "The public health offices at Targowa 65, around an open court."],
	"poczta_praga": ["Poczta Praska", "Modernistyczna poczta przy Targowej z rzędem świetlików.", "The modernist Targowa post office with rows of rooflights."],
	"urzad_marszalkowski": ["Urząd Marszałkowski", "Piaskowcowy gmach urzędu przy Brechta 3.", "The sandstone regional offices at Brechta 3."],
	"arte_praga": ["Arte Praga", "Ośmiokondygnacyjny blok przy Markowskiej.", "An eight-storey apartment block on Markowska."],
	"burke": ["Oficyna Burkego", "Drewniana oficyna przy Kawęczyńskiej 26.", "The timber courtyard house at Kawęczyńska 26."],
	"medyczna": ["Szkoła Medyczna", "Niska szkoła wśród zieleni na Szmulowiźnie.", "A low medical school amid the greenery of Szmulowizna."],
	"prokuratura_praga": ["Prokuratura Rejonowa Warszawa-Praga Północ",
			"Dawna giełda mięsna przy Jagiellońskiej 5.",
			"The former meat exchange at Jagiellońska 5."],
	"kamienica_rozyckiego": ["Kamienica Juliana Różyckiego",
			"Kamienica przy Kłopotowskiego 30, z dwiema oficynami.",
			"A tenement with two court wings at Kłopotowskiego 30."],
	"fort_legionow": ["Fort Legionów",
			"Ceglana reduta z fosą przy Zakroczymskiej.",
			"A brick redoubt and moat by Zakroczymska."],
	"zoo_sloniarnia": ["Słoniarnia",
			"Pawilon słoni pod wielobocznym dachem.",
			"The elephant house under a faceted roof."],
	"zoo_ptaszarnia": ["Ptaszarnia",
			"Pawilon ptaków z Halą Wolnych Lotów.",
			"The bird pavilion with a free-flight hall."],
	"zoo_malpy": ["Małpy człekokształtne",
			"Pawilon małp z dwoma skrzydłami od strony wybiegów.",
			"The great ape pavilion with two wings facing the enclosures."],
	"zoo_akwarium": ["Akwarium",
			"Zabytkowy pawilon akwarium przy Jagiellońskiej.",
			"The historic aquarium pavilion by Jagiellońska."],
	"zoo_zabinscy": ["Willa Antoniny i Jana Żabińskich",
			"W tej willi Żabińscy ukrywali ludzi uciekających z getta.",
			"The Żabińskis sheltered Warsaw Ghetto escapees in this villa."],
	"palac_pod_blacha": ["Pałac pod Blachą",
			"Barokowy pałac na skarpie. Miedziany dach góruje nad dziedzińcem.",
			"A Baroque palace with a copper roof above its court."],
	"biblioteka_krolewska": ["Biblioteka Królewska",
			"Klasycystyczne skrzydło między pałacem a ogrodem zamkowym.",
			"A Classicist wing between the palace court and the castle gardens."],
	"plac_zamkowy_north": ["Północna zabudowa placu Zamkowego",
			"Kamienice, Dwór Dziekana i dziedziniec między katedrą a zamkiem.",
			"The Dean’s House, tenements and a court north of the castle."],
	"zamek": ["Zamek Królewski",
			"Zniszczony w 1944 roku, odbudowany w latach 1971–1984.",
			"Destroyed in 1944, rebuilt in 1971–1984."],
	"dekalog_estate": ["Osiedle Inflancka, Dzika 6",
			"Tu Kieślowski kręcił Dekalog: okna naprzeciw okien, 14 pięter.",
			"Kieślowski shot the Dekalog here: windows facing windows, 14 floors."],
	"slominskiego5": ["Słomińskiego 5",
			"Jasny blok nad przejazdem, z przeszkloną wieżą i ogrodem na dachu garażu.",
			"A pale block over a gateway, with a glazed tower and a garden over the garage."],
	"slominskiego7": ["Słomińskiego 7",
			"Dwie wieże z przeszklonymi loggiami nad zielonym dziedzińcem.",
			"Twin towers with glazed loggias over a green courtyard."],
	"inflancka_pools": ["Ośrodek Sportowy Inflancka",
			"Balon nad krytym basenem, latem okrągłe baseny i zjeżdżalnie.",
			"An air dome over the indoor pool; round pools and slides in summer."],
	"arkady": ["Arkady Kubickiego i ogrody zamkowe",
			"Arkady z 1821 roku, na nich Ogród Górny, niżej Ogród Dolny.",
			"Kubicki's arcades of 1821, the Upper Garden on top, the Lower below."],
	"barbakan": ["Barbakan",
			"Ceglana brama dawnych murów miejskich, odbudowana po wojnie.",
			"A brick gate of the old city walls, rebuilt after the war."],
	"archikatedra": ["Archikatedra św. Jana",
			"Gotycki kościół z cegły na Starym Mieście.",
			"A Gothic brick church in the Old Town."],
	"jezuici": ["Kościół Jezuitów",
			"Sanktuarium Matki Bożej Łaskawej przy Świętojańskiej, tuż obok katedry.",
			"The Jesuit church on Świętojańska, right next to the Cathedral."],
	"sw_anna": ["Kościół Świętej Anny",
			"Na początku Krakowskiego Przedmieścia.",
			"Where Krakowskie Przedmieście begins."],
	"mansjonaria": ["Mansjonaria",
			"Dom z wielkimi przyporami na rogu placu Zamkowego i Świętojańskiej, przy dębie.",
			"The house with the big buttresses on the corner of Castle Square and Świętojańska, by the oak."],
	"nikidw": ["Instytut Kultury Wsi",
			"Długa arkada na Krakowskim Przedmieściu, tuż za kościołem św. Anny.",
			"The long arcade on Krakowskie Przedmieście, right past St Anne's."],
	"dom_polonii": ["Dom Polonii",
			"Biały pałac dawnej Resursy: ganek na kolumnach, balkon i rzeźby na attyce.",
			"The white palace of the old Resursa: a porch on columns, a balcony and statues on the attic."],
	"prezydencki": ["Pałac Prezydencki",
			"Przed nim książę Józef Poniatowski na koniu i cztery kamienne lwy.",
			"Prince Józef Poniatowski on horseback and four stone lions before it."],
	"bbn": ["Biuro Bezpieczeństwa Narodowego",
			"Zielonoszary gmach pod ogrodem Pałacu Prezydenckiego.",
			"The green-grey building below the Presidential Palace garden."],
	"sw_krzyz": ["Kościół Świętego Krzyża",
			"W filarze kościoła spoczywa serce Chopina.",
			"Chopin's heart rests in one of its pillars."],
	"staszic": ["Pałac Staszica",
			"Przed nim stoi pomnik Kopernika.",
			"Copernicus's statue stands in front of it."],
	"zacheta": ["Zachęta",
			"Galeria sztuki w gmachu z 1900 roku.",
			"An art gallery in a building of 1900."],
	"trojca": ["Kościół Świętej Trójcy",
			"Luterańska rotunda Zuga z 1781 roku przy placu Małachowskiego.",
			"Zug's Lutheran rotunda of 1781 on Plac Małachowskiego."],
	"wszystkich": ["Kościół Wszystkich Świętych",
			"Przy placu Grzybowskim.",
			"On Plac Grzybowski."],
	"wizytki": ["Kościół Wizytek",
			"Rokokowa fasada z 1761 roku, tuż przy Krakowskim Przedmieściu.",
			"A rococo facade of 1761, right on Krakowskie Przedmieście."],
	"branickich": ["Pałac Branickich",
			"Barokowy pałac przy Miodowej, z rzędem wazonów na attyce.",
			"The baroque palace on Miodowa, with a row of vases along its attic."],
	"senatorska_srebrny": ["Biurowiec przy Senatorskiej", "Nowy dom w starym szeregu, pod srebrnym dachem.", "A new house in an old row, under a silver roof."],
	"szaniawski": ["Pałac Szaniawskich", "Mały biały pałac przy Miodowej z balkonem nad bramą.", "A small white palace on Miodowa, a balcony over its gate."],
	"mlodziejowski": ["Pałac Młodziejowskiego", "Dwa dziedzińce między Miodową a Podwalem.", "Two courtyards between Miodowa and Podwale."],
	"prymasowski": ["Pałac Prymasowski",
			"Klasycystyczny pałac przy Senatorskiej z półkolistymi kolumnadami.",
			"A classical palace on Senatorska with curved courtyard colonnades."],
	"jablonowskich": ["Pałac Jabłonowskich",
			"Neobarokowy pałac z wieżą zegarową przy placu Teatralnym.",
			"A neo-baroque palace with a clock tower on Plac Teatralny."],
	"dom_pod_krolami": ["Dom Pod Królami",
			"Dawna Biblioteka Załuskich z popiersiami królów przy Hipotecznej.",
			"The former Załuski Library, with royal busts on Hipoteczna."],
	"paca": ["Pałac Paca", "Wklęsła brama i okrągły dziedziniec przy Miodowej.", "A curved gateway and circular court on Miodowa."],
	"chodkiewicz": ["Pałac Chodkiewiczów", "Pałac przy Miodowej z balkonem na czterech kolumnach.", "A palace on Miodowa with a balcony on four columns."],
	"palac_blanka": ["Pałac Blanka",
			"Pałac przy Senatorskiej z dziedzińcem między dwiema oficynami.",
			"A palace on Senatorska with a courtyard between its two wings."],
	"petyskus": ["Kamienica Petyskusa",
			"Klasycystyczna kamienica z arkadami i zielonym dachem.",
			"A classicist tenement with a green roof and street arcades."],
	"reduta_bp": ["Reduta Bank Polski",
			"Ocalałe skrzydło dawnego banku przy Bielańskiej.",
			"The surviving wing of the former bank on Bielańska."],
	"puro_hotel": ["Hotel Piure Stare Miasto",
			"Hotel z tarasem na dachu przy Canaletta 4.",
			"A hotel with a roof terrace at Canaletta 4."],
	"biskupow_krakowskich": ["Pałac Biskupów Krakowskich",
			"Barokowy pałac na rogu Miodowej i Senatorskiej pod zieloną miedzią.",
			"A baroque palace at Miodowa and Senatorska under green copper."],
	"archiwum_agad": ["Archiwum Główne Akt Dawnych",
			"Klasycystyczny Pałac Raczyńskich przy Długiej, siedziba archiwum.",
			"The classicist Raczyński Palace on Długa, state archive of records."],
	"karmelici": ["Kościół Karmelitów",
			"Rokokowo-klasycystyczna fasada z końca XVIII wieku, ze złotym globem na szczycie.",
			"A late-18th-century front with a gilt globe on top."],
	"asp_south": ["Akademia Sztuk Pięknych – skrzydło południowe",
			"Pracownie Akademii od strony ulicy Traugutta.", "The Academy's studios along Traugutta Street."],
	"asp_north": ["Akademia Sztuk Pięknych – skrzydło północne",
			"Północne skrzydło przy dziedzińcu pałacu.", "The north wing of the palace forecourt."],
	"czapski": ["Pałac Czapskich",
			"Barokowy pałac Krasińskich-Czapskich, dziś Akademia Sztuk Pięknych.",
			"The baroque Krasiński-Czapski palace, now the Academy of Fine Arts."],
	"prus": ["Pomnik Bolesława Prusa",
			"Pisarz z laską za plecami, z brązu, 3,6 m, na skwerze Twardowskiego.",
			"The novelist, bronze, 3.6 m, cane behind his back, on Twardowski Square."],
	"wyszynski": ["Pomnik Kardynała Wyszyńskiego",
			"Prymas Tysiąclecia na tronie, z brązu, przed kościołem Wizytek.",
			"The Primate seated in bronze before the Visitationists' church."],
	"zamoyski": ["Pałac Zamoyskich",
			"Klasycystyczny pałac przy Nowym Świecie, odbudowany po wojnie; dziś uniwersytecki instytut.",
			"A classicist palace on Nowy Świat, rebuilt after the war; today a university institute."],
	"mikulski55": ["Kamienice Mikulskiego",
			"Dwie sąsiednie kamienice z dolnego Nowego Światu, z lokalami w parterach i oficynami w podwórzach.",
			"Two neighbouring tenements of lower Nowy Świat, shops below and courtyard wings behind."],
	"mikulski53": ["Kamienice Mikulskiego",
			"Dwie sąsiednie kamienice z dolnego Nowego Światu, z lokalami w parterach i oficynami w podwórzach.",
			"Two neighbouring tenements of lower Nowy Świat, shops below and courtyard wings behind."],
	"burger": ["Kamienica Bürgera",
			"Czteropiętrowa kamienica przy Nowym Świecie, jedna z odbudowanych w latach 1948-1953.",
			"A four-storey tenement on Nowy Świat, rebuilt in the years 1948-1953."],
	"jasinski": ["Kamienica Jasińskiego",
			"Kamienica przy Nowym Świecie z kawiarnianymi ogródkami pod oknami.",
			"A tenement on Nowy Świat with café gardens below its windows."],
	"kossakowski": ["Pałac Kossakowskich",
			"Pałac przy dolnym Nowym Świecie, w parterze lokale i cukiernia.",
			"A palace on lower Nowy Świat, shops and a pastry café on its ground floor."],
	"mickiewicz": ["Pomnik Adama Mickiewicza",
			"Poeta z 1898 roku na wysokim cokole, na skwerze przy Krakowskim Przedmieściu.",
			"The poet, 1898, on a tall pedestal in the square on Krakowskie Przedmieście."],
	"brama_uw": ["Brama Główna Uniwersytetu",
			"Wejście na kampus najstarszej uczelni stolicy, z 1816 roku.",
			"The way into the campus of the capital's oldest university, 1816."],
	"ratusz": ["Ratusz przy placu Bankowym",
			"Pałac Komisji Rządowej Przychodów i Skarbu (Corazzi, 1825): żółty, z kolumnami, dziś urząd miasta.",
			"The Treasury palace (Corazzi, 1825): yellow, columned, today the city hall."],
	"wojewodzki": ["Mazowiecki Urząd Wojewódzki",
			"Skrzydło pałacu Komisji Skarbu od strony placu: tu załatwia się sprawy wojewody.",
			"The Treasury palace's wing on the square, where the voivode's paperwork gets done."],
	"gielda": ["Giełda i Bank Polski",
			"Klasycystyczny gmach Corazziego z rotundą, kiedyś giełda, dziś siedziba spółek.",
			"Corazzi's classical bourse and bank with its rotunda, now offices."],
	"urzad_miar": ["Główny Urząd Miar",
			"Tu Polska przechowuje wzorce kilograma i metra.",
			"Poland keeps its kilogram and metre standards here."],
	"bankowy_east": ["Plac Bankowy 4",
			"Długi modernistyczny galeriowiec wzdłuż torów tramwajowych z pasażem sklepów i Kerfik Express w parterze.",
			"Long 1960s modernist gallery slab along the tram tracks with ground-floor shops and Kerfik Express."],
	"bank_marszalkowska": ["Bank · Marszałkowska 115",
			"Białe żebra kamienne otaczają dziedziniec nad cofniętym parterem.",
			"White stone fins wrap a courtyard above the recessed ground floor."],
	"filharmonia": ["Filharmonia Narodowa",
			"Sala koncertowa przy Jasnej, otwarta w 1901 roku, odbudowana w 1955. Tu odbywa się Konkurs Chopinowski.",
			"The concert hall on Jasna, opened in 1901, rebuilt in 1955. The Chopin Competition is played here."],
	"teatr_narodowy": ["Teatr Narodowy",
		"Jasny gmach teatru przy Placu Teatralnym, z wysokimi otworami parteru i ramowymi oknami pięter.",
		"The pale National Theatre block on Plac Teatralny, tall openings below and framed windows above."],
	"teatr_polski": ["Teatr Polski",
			"Teatr Arnolda Szyfmana przy Karasia, otwarty w 1913 roku.",
			"Arnold Szyfman's theatre on Karasia, opened in 1913."],
	"arsenal": ["Arsenał",
			"Siedemnastowieczny arsenał królewski, od 1953 Muzeum Archeologiczne.",
			"The seventeenth-century royal arsenal, the Archaeological Museum since 1953."],
	"mniszchow": ["Pałac Mniszchów",
			"Niski pałacyk przy Senatorskiej, z cegły i tynku.",
			"A low palace on Senatorska, brick and plaster."],
	"uruski": ["Pałac Uruskich",
			"Pałac z 1847 roku przy bramie uniwersytetu; dziś geografowie.",
			"An 1847 palace beside the University's gate; geographers inside now."],
	"tyszkiewicz_potocki": ["Pałac Tyszkiewiczów-Potockich",
			"Czterej atlanci pod balkonem pałacu przy Krakowskim Przedmieściu 32.",
			"Four atlantes hold up the balcony at Krakowskie Przedmieście 32."],
	"grodzicki": ["Kamienica Grodzickiego",
			"Kamienica Henryka Marconiego przy Krakowskim Przedmieściu 7.",
			"Henryk Marconi's tenement at Krakowskie Przedmieście 7."],
	"stara_buw": ["Stara Biblioteka",
			"Dawna biblioteka uniwersytetu z zegarem i grupą rzeźb na attyce.",
			"The University's old library, a clock and three statues on its attic."],
	"uw_straz": ["Straż Uniwersytecka",
			"Zielona budka strażników kampusu. Tu wiedzą wszystko.",
			"The campus guards' green kiosk. They know everything here."],
	"uw_roch": ["Szpital św. Rocha",
			"Dawny szpital, dziś kultura polska i samorząd studentów.",
			"A former hospital, now Polish culture and the student union."],
	"uw_oficyny": ["Oficyny archiwum",
			"Najcichsze podwórko na Krakowskim. Ciii.",
			"The quietest yard on Krakowskie. Shh."],
	"not_dom_technika": ["Dom Technika",
			"Tu inżynierowie od stu lat wiedzą lepiej.",
			"Engineers have known better here for a hundred years."],
	"traugutta_west": ["Traugutta, Czackiego, Mazowiecka",
			"Cały kwartał z tarasem na dachu. Klucz ma dozorca.",
			"A whole block with a roof terrace. The caretaker has the key."],
	"czackiego_biura": ["Biura na Czackiego",
			"Kawa o dziewiątej, spotkanie o dziesiątej, kawa o jedenastej.",
			"Coffee at nine, a meeting at ten, coffee at eleven."],
	"uw_jezyki": ["Szkoła Języków Obcych",
			"Tu uczą się mówić po ludzku w każdym języku.",
			"Where students learn to talk like people in every language."],
	"uw_pomuzealny": ["Gmach Pomuzealny",
			"Dawne muzeum, dziś historycy i Sala Kolumnowa.",
			"A former museum, now the historians and the Column Hall."],
	"uw_szkola_glowna": ["Szkoła Główna",
			"Najstarszy gmach dydaktyczny kampusu; archeolodzy.",
			"The campus's oldest teaching house; the archaeologists."],
	"uw_porektorski": ["Gmach Porektorski",
			"Tu mieszkał Fryderyk Chopin.",
			"Fryderyk Chopin lived here."],
	"uw_poseminaryjny": ["Collegium Iuridicum I",
			"Dawne seminarium, dziś prawnicy.",
			"A former seminary, now the lawyers."],
	"uw_audytoryjny": ["Gmach Audytoryjny",
			"Sale wykładowe nauk politycznych.",
			"Lecture halls of the political scientists."],
	"uw_mineralogiczny": ["Pawilon Mineralogiczny",
			"Dawny pawilon minerałów, dziś poloniści.",
			"The old minerals pavilion, now the Polish department."],
	"auditorium_maximum": ["Auditorium Maximum Uniwersytetu Warszawskiego",
			"Za portykiem mieści się aula im. Adama Mickiewicza.",
			"Behind the portico is the Adam Mickiewicz lecture hall."],
	"kazimierzowski": ["Pałac Kazimierzowski",
			"Barokowy pałac w głębi kampusu, siedziba rektoratu.",
			"A baroque palace deep in the campus, home of the rector's office."],
	"potocki": ["Pałac Potockich",
			"Pałac z dziedzińcem honorowym, dziś Ministerstwo Kultury.",
			"A palace round its court, today the Ministry of Culture."],
	"kordegarda": ["Kordegarda",
			"Dawna wartownia przy pałacu Potockich, dziś galeria sztuki.",
			"The palace's old guardhouse, today an art gallery."],
	"hotel_kasztel": ["Kasztel Inn",
			"Mały hotel w kamienicy tuż przy placu Zamkowym i Świętojańskiej.",
			"A small hotel in a tenement by Castle Square and Świętojańska."],
	"hotel_canaletto": ["Hotel Canaletto",
			"Hotel w starej kamienicy, nazwany od malarza widoków Warszawy.",
			"A hotel in an old tenement, named for the painter of Warsaw's views."],
	"hotel_starowka": ["Rezydencja Starówka",
			"Apartamenty w kamienicy przy Rynku, dla gości z walizką na kółkach.",
			"Apartments in a tenement on the Market, for wheeled-suitcase guests."],
	"bristol": ["Hotel Bristol",
			"Wielki hotel z 1901 roku, z mansardą i belwederem na rogu.",
			"A grand hotel of 1901, with a mansard and a belvedere on its corner."],
	"smolensk": ["Pomnik Ofiar Tragedii Smoleńskiej",
			"Czarne kamienne schody z 2018 roku, pamięci ofiar katastrofy z 10 kwietnia 2010.",
			"Black stone stairs of 2018, for the victims of the 10 April 2010 air crash."],
	"pilsudski": ["Pomnik Józefa Piłsudskiego",
			"Marszałek w płaszczu, z dłońmi na szabli, na granitowym głazie (1995).",
			"The Marshal in a greatcoat, hands on his sabre, on a granite block (1995)."],
	"kaczynski": ["Pomnik Lecha Kaczyńskiego",
			"Prezydent z brązu na niskim cokole, odsłonięty w 2021 roku.",
			"The President in bronze on a low plinth, unveiled in 2021."],
	"polonia": ["Hotel Polonia Palace",
			"Hotel z 1913 roku przy Alejach Jerozolimskich. Przetrwał powstanie.",
			"A hotel of 1913 on Al. Jerozolimskie. It outlived the Uprising."],
	"ujazdowski": ["Zamek Ujazdowski",
			"Z 1624 roku, zburzony w 1944, odbudowany. Dziś sztuka współczesna.",
			"Built 1624, razed 1944, rebuilt. Now a centre for modern art."],
	"ujazdowski_lab": ["Laboratorium",
			"Drugi dom centrum sztuki, z czerwonym dachem. Kiedyś szpital.",
			"The art centre's second house, under a red roof. Once a hospital."],
	"polskie_radio": ["Polskie Radio",
			"Siedziba Polskiego Radia przy Myśliwieckiej, tuż obok Agrykoli.",
			"Polish Radio headquarters on Myśliwiecka, right beside Agrykola."],
	"dom_poselski": ["Dom Poselski",
			"Hotel posłów przy Sejmie.",
			"The deputies' hotel by the Sejm."],
	"stary_dom_poselski": ["Stary Dom Poselski",
			"Przedwojenny gmach przy Sejmie z okrągłym narożnikiem na Wiejskiej.",
			"Pre-war Sejm building with a rounded corner on Wiejska."],
	"rembielinskiego": ["Pałacyk Rembielińskiego",
			"Klasycystyczny pałacyk z lat 40. XIX w. z kolumnową loggią.",
			"An 1840s classical palace with a columned loggia on the avenue."],
	"willa_raua": ["Willa Raua",
			"Włoska willa z lat 60. XIX w. z boniowaniem i głębokim gzymsem.",
			"An 1860s Italianate villa with rusticated corners and deep eaves."],
	"dziewulskich": ["Pałacyk Dziewulskich",
			"Kameralny kremowy pałacyk w ogrodzie przy Alejach Ujazdowskich.",
			"A compact cream villa in a garden along Aleje Ujazdowskie."],
	"pod_karczochem": ["Pałac pod Karczochem",
			"Pałacowa kamienica z balkonami i wieżyczką z kamiennym karczochem.",
			"Five-storey tenement with balconies and a stone artichoke turret."],
	"ambasada_wegier": ["Ambasada Węgier",
			"Biały neorenesansowy pałacyk z arkadami przy Chopina.",
			"A white neo-Renaissance palazzo with arcades by Chopina."],
	"leszczynskich": ["Pałacyk Leszczyńskich",
			"Kremowy klasycystyczny pałacyk z arkadową loggią w parterze.",
			"A cream classical palace with an arched ground-floor loggia."],
	"szelechowa": ["Kamienica Szelechowa",
			"Czteropiętrowa eklektyczna kamienica z balkonami na konsolach.",
			"A four-storey eclectic tenement with stone balconies on corbels."],
	"wielopolskich": ["Pałacyk Wielopolskich",
			"Dwupiętrowy klasycystyczny pałacyk wśród drzew w głębi.",
			"A two-storey classical palace set back among the trees."],
	"ministerstwo_sprawiedliwosci": ["Ministerstwo Sprawiedliwości",
			"Kremowy gmach belle époque z mansardowym dachem i portalami.",
			"A cream belle-époque block with mansard roofs, dormers and portals."],
	"pomnik_reagana": ["Pomnik Ronalda Reagana", "Brązowa postać przy granitowej mównicy.", "A bronze speaker at a granite lectern."],
	"pomnik_dmowskiego": ["Pomnik Romana Dmowskiego", "Figura z brązu wyrasta z bloku.", "A bronze figure rises from a solid block."],
	"pomnik_roweckiego": ["Pomnik Stefana Roweckiego „Grota”", "Postać w płaszczu wykuta w granicie.", "A granite figure carved in a long coat."],
	"pomnik_paderewskiego": ["Pomnik Ignacego Jana Paderewskiego", "Siedząca figura obok ogrodu różanego.", "A seated bronze next to the rose garden."],
	"pomnik_korfantego": ["Pomnik Wojciecha Korfantego", "Brązowa figura obok czarnego granitu.", "A bronze figure beside a black granite block."],
	"pomnik_daszynskiego": ["Pomnik Ignacego Daszyńskiego", "Brązowa postać przy mównicy.", "A bronze figure at a rostrum."],
	"pomnik_kosciuszki": ["Pomnik Tadeusza Kościuszki", "Brązowy posąg na jasnym granitowym cokole.", "A bronze figure on a pale granite pedestal."],
	"palac_lubomirskich": ["Pałac Lubomirskich",
			"Pałac z zielonym dachem obrócony ku Ogrodowi Saskiemu.",
			"A green-roofed palace turned to face the Saxon Garden."],
	"kamienica_krasinskich": ["Kamienica Krasińskich",
			"Jasna kamienica Heuricha z dziedzińcem i nowym skrzydłem.",
			"Heurich's pale tenement with a courtyard and modern wing."],
	"pomnik_solidarnosci": ["Pomnik Solidarności", "Rdzawa stal przecina betonową ścianę.", "Weathering steel cuts through a concrete wall."],
	"memorial_wolnego_slowa": ["Memoriał Wolnego Słowa", "Czarna wstęga unosi się nad placem.", "A black ribbon rises from the square."],
	"witos": ["Pomnik Wincentego Witosa",
			"Premier z brązu w płaszczu u zbiegu Ujazdowskich i Wiejskiej.",
			"The bronze premier in an open coat at Ujazdowskie and Wiejska."],
	"kancelaria_senatu": ["Kancelaria Senatu",
			"Kremowy gmach przy Wiejskiej z narożnym pawilonem pod szarym dachem.",
			"A cream office block on Wiejska with a grey-roofed corner pavilion."],
	"wolf_nullo": ["Wolf Nullo",
			"Trawertynowa willa z wysokimi oknami w brązie przy parku.",
			"A travertine villa with bronze-framed windows by Ujazdów park."],
	"karskich": ["Kamienica Karskich",
			"Biało-szara neorenesansowa kamienica z mansardą przy Wiejskiej.",
			"A white-grey neo-Renaissance tenement with dormers on Wiejska."],
	"lindelfelda": ["Kamienica Jakuba Lindelfelda",
			"Długa kremowa kamienica z balkonami i sklepami w Alejach.",
			"A long cream eclectic tenement with iron balconies on the Aleje."],
	"krakowiacy": ["Kamienica Krakowiacy i Górale",
			"Kamienica przy Mokotowskiej z atlantami w strojach ludowych.",
			"A Mokotowska tenement with atlantes in traditional folk dress."],
	"dom_oficerski": ["Dom Oficerski Funduszu Kwaterunku Wojskowego",
			"Jasny dom przy Myśliwieckiej z czterema narożnymi dachami.",
			"A pale house on Myśliwiecka with four red pavilion roofs."],
	"breslauer": ["Kamienica Leona Breslauera",
			"Secesyjna kamienica przy Górnośląskiej z otwartym podwórzem.",
			"An Art Nouveau tenement on Górnośląska with an open court."],
	"sobieski": ["Radysław Blu",
			"Hotel przy placu Zawiszy, w kolorowych pasach.",
			"A hotel on Plac Zawiszy, in colourful bands."],
	"mariensztat": ["Rynek Mariensztacki",
			"Fontanna z dwojgiem chłopców, kamienna balustrada i rzeźba Przekupki zdobią rynek osiedla odbudowanego w 1949 roku.",
			"The market square of the estate rebuilt in 1949 has a fountain with two boys, a stone balustrade and the Przekupka statue."],
	"zbawiciela": ["Kościół Najświętszego Zbawiciela",
			"Bazylika z 1911 roku w duchu polskiego renesansu i baroku, z dwiema smukłymi wieżami; od niej wziął nazwę plac.",
			"The 1911 basilica in the Polish Renaissance and Baroque manner, with two slender towers; the square is named after it."],
	"zbawiciela_plac": ["Plac Zbawiciela",
			"Okrągły plac MDM z lat 50.: kolumnady wokół ronda, a pod nimi kawiarnie do późnej nocy.",
			"MDM's round square of the 1950s: colonnades round the roundabout and cafés under them till late."],
	"plac3krzyzy_crosses": ["Kolumny z krzyżami",
			"Złote krzyże wyznaczały początek Kalwarii Ujazdowskiej.",
			"The gilded crosses marked the start of the Ujazdów Calvary route."],
	"nepomuk": ["Figura św. Jana Nepomucena",
			"Kamienny święty trzyma trzeci krzyż placu. Stoi tu od 1752 roku.",
			"The stone saint has held the square's third cross since 1752."],
	"aleksander": ["Kościół Świętego Aleksandra",
			"Rotunda Aignera z dwoma portykami. Odbudowana po wojnie.",
			"Aigner's two-portico rotunda, rebuilt after the war."],
	"zelazna": ["Osiedle Za Żelazną Bramą",
			"Jedenaście bloków z wielkiej płyty, zaprojektowanych przez Skolimowskiego.",
			"Eleven large-panel blocks of the 1960s-70s, designed by Jerzy Skolimowski."],
	"norblin": ["Fabryka Norblina",
			"Białe warsztaty przy uliczce, miedziane ściany i szklane piętra. Tu się teraz siedzi.",
			"White workshops along a lane, copper walls and glass storeys on top. People sit here now."],
	"browary": ["Browary Warszawskie",
			"Dawny browar Haberbuscha i Schielego, dziś biura i bary.",
			"The old Haberbusch and Schiele brewery, offices and bars now."],
	"koszyki": ["Hala Koszyki",
			"Ceglana hala targowa z 1909 roku. Dziś: ramen.",
			"The brick market hall of 1909. Now: ramen."],
	"szkola_biznesu": ["Gmach Szkoły Biznesu",
			"Dwa dachy nad dawnymi koszarami przy Koszykowej 79.",
			"Two ridges top the former barracks at Koszykowa 79."],
	"kancelaria_wum": ["Kancelaria WUM",
			"Niski gmach z płytkim dwuspadowym dachem przy Oczki.",
			"A low campus office with a shallow gable off Oczki."],
	"klinika_dermatologiczna": ["Dawna Klinika Dermatologiczna",
			"Trójkątny fronton i łukowa brama przy Koszykowej 82A.",
			"A triangular pediment and arched door at Koszykowa 82A."],
	"torwar": ["Torwar",
			"Hala przy Łazienkowskiej z lat 50.: hokej, koncerty, gale. Od ulicy biały portyk na smukłych kolumnach, po meczu zawsze korek.",
			"The 1950s hall on Łazienkowska: hockey, concerts, galas. A white portico on slender columns faces the street, and there's a jam after every game."],
	"legia_tennis": ["Korty Leguminy",
			"Kort centralny z dwiema betonowymi trybunami. Od października do kwietnia gra się pod białymi balonami.",
			"The centre court between two concrete stands. From October to April they play under white air domes."],
	"uk_embassy": ["Ambasada Wielkiej Brytanii",
			"Szkło, brąz i ogrody na dachu przy Kawalerii, projekt Tony'ego Frettona z 2009 roku. Herbata punktualnie o piątej.",
			"Glass, bronze and roof gardens on Kawalerii, by Tony Fretton, 2009. Tea at five sharp."],
	"torwar2": ["Torwar II",
			"Kryte lodowisko przy Łazienkowskiej pod czerwonym dachem.",
			"The indoor ice rink off Łazienkowska has a red roof."],
	"sad_okregowy": ["Sąd Okręgowy w Warszawie",
			"Sądy na Lesznie to dzieło Bohdana Pniewskiego z lat 1935–39. Za jasną fasadą kryje się pięć dziedzińców.",
			"Bohdan Pniewski designed the Leszno courts, built in 1935–39. Five courtyards lie behind the pale stone front."],
	"nbp": ["NBP, Oddział Okręgowy",
			"Oddział Narodowego Banku Polskiego przy placu Powstańców: długi dom w ciemnych, pochylonych blachach, szklany parter na tarasie, szerokie granitowe schody. Tu pieniądze śpią, zanim pójdą w miasto.",
			"The National Bank's Warsaw branch on Plac Powstańców: a long block in dark, leaning metal panels, a glass ground floor on a terrace, a wide flight of granite steps. The money sleeps here before it goes out into the city."],
	"nbp_centrala": ["Narodowy Bank Polski, Centrala",
			"Gmach Bohdana Pniewskiego z dwoma dziedzińcami i Centrum Pieniądza.",
			"Pniewski's bank headquarters, with two courts and the Money Centre."],
	"ethos": ["Ethos przy placu Trzech Krzyży",
			"Kamienny biurowiec ze szklanym atrium i zielonym dachem.",
			"A stone office block with a glass atrium and a green roof."],
	"nautilus": ["Biurowiec Nautilus",
			"Srebrny dziób przy Nowogrodzkiej kryje ciemną wieżę w głębi.",
			"A silver prow on Nowogrodzka fronts a dark tower in the yard."],
	"min_aktywow": ["Ministerstwo Aktywów Państwowych",
			"Gmach przy Kruczej 36 otacza długi dziedziniec.",
			"The ministry at Krucza 36 wraps around a long courtyard."],
	"min_funduszy": ["Ministerstwo Funduszy i Polityki Regionalnej",
			"Gmach przy Wspólnej 2/4 mieści trzy dziedzińce.",
			"The ministry at Wspólna 2/4 encloses three courtyards."],
	"cyfryzacja": ["Ministerstwo Cyfryzacji",
			"Trzy skrzydła przy Królewskiej wychodzą na Ogród Saski.",
			"Three wings on Królewska face the Saxon Garden."],
	"nik": ["Najwyższa Izba Kontroli",
			"Za dziedzińcem przy Filtrowej od 1986 roku pracuje NIK.",
			"Beyond the Filtrowa courtyard, NIK has worked here since 1986."],
	"city_gate": ["City Gate",
			"Biurowiec przy Wolskiej: białe pasy na wygiętym szkle.",
			"An office block on Wolska: white bands on curved glass."],
	"towarowa25a": ["Towarowa 25A",
			"Biała krata, granatowe szkło i okrągły koniec, żeby rondo miało się w czym przejrzeć.",
			"A white grid, navy glass and a round end for the roundabout to admire itself in."],
	"towarowa25": ["Towarowa 25",
			"Niski sąsiad wysokiego biura. Parkingu pilnuje od lat.",
			"The tall office's low neighbour. It has watched the car park for years."],
	"wronia31": ["Wronia 31",
			"Szklane ostrze na niskim cokole z trawą na dachu.",
			"A glass blade on a low base with grass on its roof."],
	"kaskada_biuro": ["Kaskada",
			"Różowy kamień, morskie szkło i wieżyczka. Lata 90. w pełnej krasie.",
			"Pink stone, sea-green glass and a turret. The nineties in full bloom."],
	"jp2_13": ["Aleja Jana Pawła II 13",
			"Morskie lustro przytulone do Ilmetu.",
			"A sea-green mirror snuggled up to Ilmet."],
	"wronia_homes": ["Domy przy Łuckiej",
			"Białe piętra i balkony schodzą tarasami ku podwórku.",
			"White storeys and balconies step down to the courtyard."],
	"meridian": ["Meridian",
			"Jasne skrzydła z balkonami wokół otwartego dziedzińca.",
			"Pale wings with balconies round an open courtyard."],
	"crown_square": ["Crown Square",
			"Szklana krata nad Przyokopową. Najmłodszy z trzech Crownów.",
			"A glass grid above Przyokopowa. The youngest of the three Crowns."],
	"crown_tower": ["Crown Tower",
			"Czerwony okap wieńczy szklaną wieżę przy Hrubieszowskiej.",
			"A red canopy crowns the glass tower on Hrubieszowska."],
	"crown_point": ["Crown Point",
			"Zaokrąglony szklany narożnik przy Prostej. Pierwszy z Crownów.",
			"A rounded glass corner on Prosta. The first of the Crowns."],
	"wola_center": ["Wola Center",
			"Dwie grafitowe wieże i szklany dach nad patio.",
			"Twin graphite towers flank a glass-roofed atrium."],
	"sienna_center": ["Sienna Center",
			"Trzy biurowe skrzydła otaczają trójkątny dziedziniec.",
			"Three office wings enclose a triangular courtyard."],
	"klif": ["Dom Mody Klif i wieża biurowa",
			"Galeria przy Okopowej z parkingiem na dachu i szklaną wieżą.",
			"An Okopowa shopping centre with roof parking and a glass tower."],
	"vizja_park": ["Vizja Park",
			"Kampus przy Okopowej 59 z jasnymi pasami i szklanym narożnikiem.",
			"A campus at Okopowa 59 with pale bands and a glazed corner."],
	"feniks": ["Biurowiec Feniks",
			"Szklana fasada przy Żelaznej skręca w kamienny front Siennej.",
			"A glass front on Żelazna turns into stone along Sienna."],
	"jer85": ["Kamienica Mikołaja Szelechowa",
			"Żółta kamienica z galerią dorycką przy Alejach Jerozolimskich 85.",
			"Yellow tenement with a Doric gallery at 85 Aleje Jerozolimskie."],
	"jer87": ["Aleje Jerozolimskie 87",
			"Kamienny biurowiec Polskiego Instytutu Ekonomicznego.",
			"Stone office building of the Polish Economic Institute."],
	"jer91": ["Aleje Jerozolimskie 91",
			"Gmach z 1936 roku z kamiennymi żebrami i płaskorzeźbą nad portalem.",
			"1936 office with stone ribs and a relief above the portal."],
	"kemal": ["Kebab u Kemala",
			"Bar pod długim modernistycznym blokiem przy Alejach Jerozolimskich.",
			"A kebab shop under the long modernist slab on Aleje Jerozolimskie."],
	"prosta_office": ["Biurowiec Prosta Office Center",
			"Szklane pasy od Prostej, trzy kamienne ryzality od Pańskiej.",
			"Glass bands face Prosta, three stone bays face Pańska."],
	"astoria": ["Astoria",
			"Biurowiec z zaokrąglonym narożnikiem i zielonymi tarasami.",
			"An office block with a rounded corner and planted terraces."],
	"centrum_jasna": ["Centrum Jasna",
			"Wąski biurowiec przy Jasnej ze srebrnym dachem.",
			"A narrow office block on Jasna with a silver roof."],
	"hotel_mazowiecki": ["Hotel Mazowiecki",
			"Hotel z arkadowym parterem przy Mazowieckiej 10.",
			"A hotel with an arched ground floor at Mazowiecka 10."],
	"opera_kameralna": ["Warszawska Opera Kameralna",
			"Teatr w dawnym zborze pod podwójnym zielonym dachem.",
			"A theatre in a former church under a double green roof."],
	"central_point": ["Central Point",
			"Szklany biurowiec nad skrzyżowaniem dwóch linii metra.",
			"A glass office tower above the meeting of two metro lines."],
	"igrek": ["Igrek",
			"Trzy skrzydła mieszkalne przy Emilii Plater.",
			"Three apartment wings on Emilii Plater."],
	"kam_brenkina": ["Kamienica Brenkina",
			"Dwa skrzydła kamienicy z arkadami przy placu Grzybowskim.",
			"Two arcaded tenement ranges on Plac Grzybowski."],
	"jp2_wschod": ["Blok przy al. Jana Pawła II",
			"Socrealistyczny blok z tympanonem nad sklepami alei.",
			"A 1950s block with a pediment over the avenue's shops."],
	"kam_trachtenberga": ["Kamienica Trachtenberga",
			"Zielone mansardy nad dwiema częściami kamienicy.",
			"Green mansards flank the tenement's open court."],
	"swedecenter": ["SwedeCenter",
			"Niski biurowiec nad torami przy Żelaznej.",
			"A low office block above the railway by Żelazna."],
	"collegium_anatomicum": ["Collegium Anatomicum",
			"Dwa gmachy uczelni medycznej po obu stronach Oczki.",
			"Two medical university buildings on opposite sides of Oczki."],
	"park_avenue": ["Park Avenue",
			"Kamienne skrzydło i szklana wieża przy Wspólnej.",
			"A stone wing and glass tower on Wspólna."],
	"warsaw_towers": ["Warsaw Towers",
			"Biurowiec przy Siennej 39 z wygiętą fasadą nad ceglastym cokołem.",
			"A bowed office tower over a brick-coloured base at Sienna 39."],
	"dworzec_gdanski": ["Dworzec Warszawa Gdańska",
			"Za szklanymi wejściami do metra widać łukowaty dach hali dworca.",
			"A curved station hall rises behind the glass metro entrances."],
	"zegar": ["Kamienica pod Zegarem",
			"Secesyjna kamienica z zegarem przy Chłodnej 20.",
			"An Art Nouveau tenement with a clock at Chłodna 20."],
	"sanepid": ["Wojewódzka Stacja Sanitarno-Epidemiologiczna",
			"Gmach przy Żelaznej z pasami okien i muralem na szczycie.",
			"The Żelazna office has ribbon windows and a gable mural."],
	"prima_court": ["Prima Court",
			"Biurowiec z zielonkawym szkłem przy Nowogrodzkiej 68.",
			"A green-glass office building at Nowogrodzka 68."],
	"wsa": ["Wojewódzki Sąd Administracyjny",
			"Gmach przy Pankiewicza ma łukowy dach i wewnętrzny świetlik.",
			"The Pankiewicza courthouse has a barrel roof and a lightwell."],
	"hoserow": ["Kamienica Hoserów",
			"Za bramą kamienicy przy Alejach mieści się fotoplastikon.",
			"The tenement's gateway leads to a historic stereoscope theatre."],
	"wcc": ["Warsaw Corporate Centre",
			"Szklany narożnik i trzy uskoki dachu przy Emilii Plater.",
			"A glazed corner and three stepped floors on Emilii Plater."],
	"kai": ["Katolicka Agencja Informacyjna",
			"Dawne biuro agencji w kamiennym gmachu przy skwerze.",
			"The agency’s former office in a stone building on the square."],
	"m1": ["Ratuszowa 11",
			"Długi gmach Instytutu Tele- i Radiotechnicznego.",
			"The long building of the Tele and Radio Research Institute."],
	"m2": ["Grójecka 1/3 i 5",
			"Dwa sąsiednie biurowce między Zawiszy a Daleką.",
			"Two adjoining offices between Zawiszy and Daleka."],
	"m3": ["Aleja Solidarności 171",
			"Szklany biurowiec na planie litery H.",
			"A glass office building with an H-shaped plan."],
	"m4": ["Grójecka 17",
			"Ceglany gmach z jasnym narożnikiem przy Dalekiej.",
			"A brick building with a pale corner on Daleka."],
	"m5": ["Krucza 38/42",
			"Powojenny gmach z kamiennym podcieniem.",
			"A postwar government building with a stone arcade."],
	"m6": ["Gmach Ministerstwa Komunikacji",
			"Modernistyczny gmach z klinkieru przy Chałubińskiego 4.",
			"A modernist clinker-brick ministry at 4 Chałubińskiego Street."],
	"m8": ["Świętokrzyska 18",
			"Długi jasny gmach ze sklepami przy rogu Jasnej.",
			"A long pale block with shops at the Jasna Street corner."],
	"m9": ["Dawny biurowiec przy Prostej 69",
			"Przeszklony biurowiec z dawnych lat przy rondzie Daszyńskiego.",
			"The former glass-fronted office by the Daszyński roundabout."],
	"m10": ["Szkoły przy Stawkach",
			"Dwa przedwojenne gmachy szkolne po obu stronach Stawek.",
			"Two pre-war school buildings facing each other across Stawki."],
	"pod_strzelcem": ["Kamienica „Pod Strzelcem”",
			"Dom z tarasami i rzeźbą łucznika na rogu Żelaznej i Siennej.",
			"A corner block with stepped terraces and a bronze archer."],
	"instytut_pileckiego": ["Instytut Pileckiego",
			"Siedziba instytutu badającego historię XX wieku przy Siennej 82.",
			"The institute at Sienna 82 studies twentieth-century history."],
	"concept_tower": ["Concept Tower / Karolkowa Business Park",
			"Szklana wieża, ceglane szczyty i zielone tarasy na Woli.",
			"A glass tower, brick gables and green terraces in Wola."],
	"kolmex_prime": ["Kolmex / Prime Corporate Center",
			"Zaokrąglony Kolmex i wieżowiec nad Grzybowską.",
			"The rounded Kolmex and a glass tower on Grzybowska."],
	"moxy_city": ["Hotel Moksi przy Towarowej",
			"Grafitowy hotel z miedzianą kratą przy Towarowej 36.",
			"A charcoal hotel with a copper grid at Towarowa 36."],
	"ibis_styles_city": ["Hotel Ibik przy Grzybowskiej",
			"Hotel przy Grzybowskiej 43 z pasami niebieskiego szkła.",
			"A hotel at Grzybowska 43 with bands of blue glass."],
	"boduen": ["Dom Księdza Boduena",
			"Dawny dom wychowawczy z ceglanymi narożnikami przy Koszykowej.",
			"The former children’s home with brick corners on Koszykowa."],
	"rostkowski": ["Kamienica Stanisława Rostkowskiego",
			"Dwa wykusze i otwarty dziedziniec od Alej Jerozolimskich.",
			"A tenement with twin oriels and an open court on Aleje Jerozolimskie."],
	"krongold": ["Kamienica Wolfa Krongolda",
			"Odnowiona kamienica z narożną attyką przy Złotej i Żelaznej.",
			"A restored tenement with a corner attic at Złota and Żelazna."],
	"pod_gryfami": ["Kamienica pod Gryfami",
			"Trzy kopułki i gryfy nad placem Trzech Krzyży.",
			"Three domes and bronze griffins above Three Crosses Square."],
	"indigo": ["Hotel przy Smolnej 40",
			"Biała kamienica z mansardą i szklanym atrium.",
			"A white tenement with a mansard roof and a glazed atrium."],
	"branicki_ns": ["Pałac Branickich · Nowy Świat",
			"Dwie bramy prowadzą na otwarty dziedziniec pałacu przy Smolnej.",
			"Two gates lead into the open courtyard of the palace on Smolna."],
	"brzozowski": ["Pałac Brzozowskich",
			"Pałac z kolumnowym gankiem ukryty w podwórzu przy Brackiej.",
			"A columned palace hidden in a courtyard off Bracka."],
	"metropoint": ["Biurowiec przy Hrubieszowskiej 6B",
			"Szklane biura ze srebrnymi żaluzjami i zielonymi tarasami.",
			"Glass offices with silver fins and planted terraces."],
	"pauza_ochota": ["Dom przy Joteyki 3",
			"Jasne mieszkania i otwarty dziedziniec od strony parku.",
			"Pale apartments around an open courtyard facing the park."],
	"mpwik": ["Dyrekcja Wodociągów",
			"Gmach wodociągów przy placu Starynkiewicza.",
			"The waterworks headquarters on Starynkiewicza Square."],
	"polityka_bldg": ["Dom redakcji przy Słupeckiej 6",
			"Dwa skrzydła redakcji połączone przeszklonym łącznikiem.",
			"Two editorial wings joined by a glazed link."],
	"mokotowska_square": ["Mokotowska Square",
			"Jasny biurowiec dawnego Metalexportu przy Mokotowskiej.",
			"The former Metalexport offices in pale stone on Mokotowska."],
	"stratos": ["Stratos Office Center",
			"Biurowiec z zaokrąglonym narożnikiem przy ulicy Skorupki.",
			"An office building with a rounded corner on Skorupki."],
	"norway_house": ["Norway House",
			"Kamienny biurowiec z zielonym przeszkleniem przy Lwowskiej.",
			"A stone office building with green glazing on Lwowska."],
	"impan": ["Instytut Matematyczny PAN",
			"Dawna szkoła przy Śniadeckich z niebieskim dachem.",
			"A former school on Śniadeckich with a blue mansard."],
	"wydzial_pedagogiczny": ["Wydział Pedagogiczny UW",
			"Gmach przy Mokotowskiej o dwóch szerszych skrzydłach.",
			"The Mokotowska faculty has two projecting end wings."],
	"biblioteka_publiczna_sc": ["Biblioteka Publiczna na Koszykowej",
			"Kamienny front osłania dwie czytelnie pod szklanymi dachami.",
			"The stone front hides two glass-roofed reading courts."],
	"bfg": ["Bankowy Fundusz Gwarancyjny",
			"Kamienny biurowiec ze szklanym sklepieniem przy Skorupki 4.",
			"A stone office with a glazed barrel roof at Skorupki 4."],
	"dsp": ["Dom Spółdzielczości Pracy",
			"Jasny gmach z ciemnym parterem przy Żurawiej 47.",
			"A pale building with a dark base at Żurawia 47."],
	"ibis_styles": ["ibis Styles Warszawa Centrum",
			"Hotel z zielonymi pasami i przeszklonym narożnikiem.",
			"A hotel with green stripes and a glazed corner."],
	"ibis_budget": ["ibis budget Warszawa Centrum",
			"Długi hotel przy Zagórnej z małymi oknami nad podjazdem.",
			"A long hotel on Zagórna with small windows above the drive."],
	"rpo": ["Biuro Rzecznika Praw Obywatelskich",
			"Zabytkowe kamienice z otwartym dziedzińcem przy Długiej.",
			"Historic houses around an open courtyard on Długa."],
	"radziwillowa": ["Pałac Marii Radziwiłłowej",
			"Pałac przy Długiej 26 z czerwonym dachem i lukarnami.",
			"A palace at Długa 26 with a red roof and dormers."],
	"sad_rejonowy_ogrodowa": ["Sąd Rejonowy przy Ogrodowej 51A",
			"Dwa skrzydła sądu obejmują podwórze przy Ogrodowej.",
			"Two courthouse wings frame a yard off Ogrodowa."],
	"nobu_hotel": ["Hotel NOBO",
			"Szklane skrzydło łączy się z dawną kamienicą przy Wilczej.",
			"A stepped glass wing joins the old tenement on Wilcza."],
	"sww": ["Służba Wywiadu Wojskowego",
			"Przedwojenny gmach przy alei Niepodległości 243.",
			"A pre-war office building at Niepodległości 243."],
	"teppera_duckerta": ["Pałac Teppera-Dückerta",
			"Pałac Pod Czterema Wiatrami z dziedzińcem od Długiej.",
			"The Palace of the Four Winds encloses a court off Długa."],
	"villa_bogoria": ["Villa Bogoria",
			"Wapienna fasada i tarasy na rogu Długiej i Starych Nalewek.",
			"Limestone curves below terraces at Długa and Stare Nalewki."],
	"mercure_grand": ["Meridian Grand",
			"Hotel przy Kruczej z szerokim zadaszeniem i szklaną koroną.",
			"A Krucza hotel with a broad canopy and a glass crown."],
	"mercure_centrum": ["Meridian Central",
			"Hotel przy Złotej z kamiennymi skrzydłami i łamanym szkłem.",
			"A hotel on Złota with stone wings and folded glass."],
	"bagienski": ["Kamienica Karola Bagieńskiego",
			"Kamienica przy Chmielnej 122 z żelaznymi balkonami i dwoma podwórzami.",
			"A tenement at Chmielna 122 with iron balconies and two courtyards."],
	"ambasada_wloch": ["Ambasada Włoch",
			"Renesansowy pałac Szlenkierów przy placu Dąbrowskiego.",
			"Szlenkier Palace, a Renaissance Revival house on Dąbrowski Square."],
	"brain_embassy": ["Brain Embassy",
			"Dawny Teatr Kwadrat przy Czackiego, dziś miejsce do pracy.",
			"The former Kwadrat Theatre on Czackiego, now a coworking space."],
	"dom_technika": ["Dom Technika",
			"Gmach techników z 1905 roku, z rzeźbioną fasadą.",
			"The engineers' 1905 hall with an ornate stone facade."],
	"nowa_dziekanka": ["Nowa Dziekanka",
			"Akademik na rogu Bednarskiej i Krakowskiego Przedmieścia.",
			"A student residence at Bednarska and Krakowskie Przedmieście."],
	"dziekanka": ["Dziekanka",
			"Dawny zajazd z bramą wjazdową i wewnętrznym dziedzińcem.",
			"A former inn with a carriage arch and an inner courtyard."],
	"departament_mecenatu": ["Departament Mecenatu",
			"Narożny gmach z kinem Kultura przy Trębackiej.",
			"The corner building with Kino Kultura on Trębacka."],
	"bialy_palacyk": ["Biały Pałacyk",
			"Klasycystyczny pałacyk Muzeum Ziemi na skarpie.",
			"The Earth Museum’s classical palace on the escarpment."],
	"rezydencja_orlowicza": ["Rezydencja Orłowicza",
			"Jasny dom z pasami szklanych balkonów przy Orłowicza.",
			"A pale apartment house with rows of glass balconies."],
	"urzad_telekom": ["Gmach Urzędu Telekomunikacyjnego i Telegraficznego",
			"Przedwojenny urząd z orłem i napisem nad wejściem od Nowogrodzkiej.",
			"The prewar telegraph office with an eagle above the entrance."],
	"cst": ["Centrum Systemów Telekomunikacyjnych",
			"Przeszklona centrala przy Nowogrodzkiej i wieża techniczna w głębi.",
			"A glazed exchange on Nowogrodzka with a technical tower behind it."],
	"dom_katolicki_roma": ["Dom Katolicki Roma",
			"Gmach teatralny z zaokrągloną widownią przy Nowogrodzkiej 49.",
			"A theatre complex with a rounded auditorium at Nowogrodzka 49."],
	"pasaz_saski": ["Pasaż Saski",
			"Tarasy i zielone ramy okien nad pasażem przy Grzybowskiej.",
			"Stepped terraces and green window frames above Grzybowska."],
	"saski_park": ["Saski Park",
			"Łuk szklanych biur przy Królewskiej, naprzeciw Ogrodu Saskiego.",
			"A curved glass office on Królewska, by the Saxon Garden."],
	"dom_schichta": ["Dom Schichta",
			"Przedwojenne biura mydlarni. Dom przy moście przetrwał wojnę.",
			"Interwar soap maker’s offices. It survived the war beside the bridge."],
	"dom_dziennikarza": ["Dom Dziennikarza",
			"Dom prasy przy Foksal, w odbudowanym pałacu Wołowskiego.",
			"The Foksal press house in the rebuilt Wołowski palace."],
	"allegro": ["Allegro",
			"Blok Sonaty z czerwonym dachem nad Jeziorkiem Kamionkowskim.",
			"Sonata’s red-roofed apartment block above Lake Kamionkowskie."],
	"katakumby": ["Katakumby",
			"Długa galeria grobowa na Starych Powązkach.",
			"The long burial gallery at Old Powązki Cemetery."],
	"graniczna_a": ["Osiedle Graniczna – Grzybowska",
			"Dwa wykusze nad podcieniami handlowymi przy Grzybowskiej.",
			"Two projecting bays over the Grzybowska shopping arcade."],
	"graniczna_b": ["Osiedle Graniczna – od parku",
			"Tarasowe skrzydła otaczają dziedziniec od strony parku.",
			"Terraced wings enclose a courtyard on the park side."],
	"grzybowska_park": ["Grzybowska Park",
			"Szklany łuk i kamienne skrzydło przy Grzybowskiej 5A.",
			"A sweep of glass and a stone wing at Grzybowska 5A."],
	"mik": ["Mazowiecki Instytut Kultury",
			"Dawny szpital przy Elektoralnej z portykiem i salą na tyłach.",
			"The former hospital on Elektoralna with a portico and rear hall."],
	"kamienica_osnosa": ["Kamienica Lejba Osnosa",
			"Kamienica przy Twardej 28 z zaokrąglonym narożnikiem.",
			"The tenement at Twarda 28 with a rounded corner."],
	"min_nauki": ["Ministerstwo Nauki i Szkolnictwa Wyższego",
			"Gmach przy Wspólnej z wejściem od strony Hożej.",
			"The science ministry on Wspólna, with its entrance on Hoża."],
	"kiersnowska": ["Kamienica Zofii Kiersnowskiej",
			"Kamienica przy Brackiej 18 z wykuszami i dziedzińcem.",
			"Bracka 18, a tenement with oriels and an enclosed courtyard."],
	"atrium2": ["Atrium 2",
			"Biała siatka biurowca nad cofniętym parterem przy Pereca.",
			"A white office grid above a recessed lobby on Pereca."],
	"atrium_centrum": ["Atrium Centrum",
			"Długi biurowiec ze szklanymi kolebkami na dachu.",
			"A long office block with glazed roof vaults."],
	"atrium_plaza": ["Atrium Plaza",
			"Dwa skrzydła biurowca nad przejazdem przy placu.",
			"Two office wings span a drive beside the square."],
	"deloitte_house": ["Atrium Garden",
			"Schodkowy biurowiec pod numerem 19, ze szklanym dachem nad atrium.",
			"A stepped office at No. 19 with a glass roof over the atrium."],
	"mlt_west": ["Mennica Legacy Tower Budynek Zachodni",
			"Szklany łuk i zielony dach niższego budynku przy Prostej.",
			"Curved glass and a planted roof on the lower Prosta building."],
	"pereca": ["Apartamenty Pereca",
			"Białe elewacje, rdzawe balkony i cofnięte górne piętra.",
			"White walls, rust-coloured balconies and set-back upper floors."],
	"v_tower": ["V Tower",
			"Dawna Warta Tower przy Chmielnej. Wieża pośród dziedzińców.",
			"The former Warta Tower on Chmielna rises among courtyards."],
	"oxygen": ["Oxygen",
			"Zaokrąglone narożniki, pasy okien, a z góry tarasy.",
			"Rounded corners, ribbons of windows and terraces on top."],
	"mostowski": ["Pałac Mostowskich",
			"Cztery kolumny w portyku Corazziego witają od strony alei Solidarności. Odbudowany po wojnie pałac jest dziś siedzibą stołecznej policji.",
			"Four columns in Corazzi’s portico greet you from al. Solidarności. Rebuilt after the war, the palace is now home to Warsaw’s police headquarters."],
	"radisson_coll": ["Radysław Collection",
		"Hotel przy Grzybowskiej 24 z zielonym dachem i szklaną fasadą.",
		"A hotel at 24 Grzybowska with a green roof and a glass front."],
	"atelier": ["Apartamentowiec Atelier Residence",
		"Jasne ramy i trzy tarasy między Bagnem a Grzybowską.",
		"Pale frames and three terraces between Bagno and Grzybowska."],
	"hotel_saski": ["Hotel Saski",
			"Dawny hotel przy placu Bankowym, z dziedzińcem ukrytym za bramą.",
			"The old hotel on Plac Bankowy hides a courtyard behind its gate."],
	"palac_blekitny": ["Pałac Błękitny",
			"Klasycystyczny pałac przy Senatorskiej o błękitnych dachach z miedzi.",
			"Classicist palace on Senatorska with blue-green copper roofs."],
	"muzeum_niepodleglosci": ["Muzeum Niepodległości",
			"Barokowy pałac Przebendowskich pośrodku alei Solidarności.",
			"A Baroque palace on its own island in Aleja Solidarności."],
	"muzeum_etnograficzne": ["Państwowe Muzeum Etnograficzne",
			"Muzeum w dawnym gmachu Towarzystwa Kredytowego Ziemskiego.",
			"The museum occupies Marconi’s former Land Credit Society building."],
	"ministerstwo_rozwoju": ["Ministerstwo Rozwoju i Technologii",
			"Gmach przy placu Trzech Krzyży z dwoma dziedzińcami.",
			"An office building with two courtyards on Three Crosses Square."],
	"urzad_miasta": ["Urząd m.st. Warszawy",
			"Biura miasta w secesyjnej kamienicy przy Kredytowej 3.",
			"City offices in the Art Nouveau building at Kredytowa 3."],
	"uokik": ["Urząd Ochrony Konkurencji i Konsumentów",
			"Długi gmach biurowy przy placu Powstańców Warszawy.",
			"A long office building on Warsaw Insurgents Square."],
	"dom_chlopa": ["Dom Chłopa",
			"Hotel na placu Powstańców z lat 1958-61, zbudowany dla chłopów przyjeżdżających do stolicy. Falisty gzyms na dachu, zielony neon, kasyno na parterze.",
			"The hotel on Plac Powstańców of 1958-61, built for farmers visiting the capital. A wavy roof edge, a green neon on top, a casino on the ground floor."],
	"batalion_kilinski": ["Pomnik Batalionu AK „Kiliński”",
			"Pomnik żołnierzy batalionu Armii Krajowej „Kiliński”, który w sierpniu 1944 roku zdobył PAST-ę. Pochyła granitowa płyta, białe stele z Kotwicą, 1939 i 1945, zawsze świeże kwiaty.",
			"The monument to the Home Army battalion \"Kiliński\", which took the PAST building in August 1944. A tilted granite slab, white stelae with the Kotwica, 1939 and 1945, and always fresh flowers."],
	"pomnik_ak": ["Pomnik Polskiego Państwa Podziemnego i Armii Krajowej",
			"Granitowy obelisk z Kotwicą, odsłonięty w 1999 roku przy Sejmie.",
			"Granite monument to the Polish Underground State and Home Army."],
	"zyletkowiec": ["Żyletkowiec",
			"Biurowiec przy Marszałkowskiej z 1952 roku. Białe żyletki na każdej osi elewacji robią pasy światła i cienia, a ciemny dach wystaje nad ulicę.",
			"The 1952 office block on Marszałkowska. A white razor-blade fin on every bay makes bands of light and shadow, and a dark roof overhangs the street."],
	"rotunda_dynasy": ["Rotunda na Dynasach",
			"Okrągły dom na miejscu dawnej panoramy na Dynasach: ceglany parter, białe ramy, szkło.",
			"A round house where the old panorama stood on Dynasy: a brick base, white frames, glass."],
	"elektrownia": ["Elektrownia Powiśle",
			"Dawna elektrownia na Dobrej: ceglane hale, sklepy, hala z jedzeniem, ogródki w pasażach i cztery kominy, nocą na niebiesko.",
			"The old power station on Dobra: brick halls, shops, a food hall, beer gardens in the passages and four stacks, blue at night."],
	"mpw": ["Muzeum Powstania Warszawskiego",
			"Dawna elektrownia tramwajowa z 1908 roku. Wieża z Kotwicą, a w Parku Wolności Mur Pamięci z nazwiskami poległych.",
			"The tram power station of 1908. The tower with the Kotwica, and in Freedom Park the Wall of Remembrance with the names of the fallen."],
	"mirowska": ["Hala Mirowska",
			"Ceglana hala targowa.",
			"A brick market hall."],
	"gwardii": ["Hala Gwardii",
			"Ceglana hala przy Żelaznej Bramie, bliźniaczka Mirowskiej.",
			"A brick market hall by Żelazna Brama, Mirowska's twin."],
	"mirow_market": ["Bazar pod Halą",
			"Pomidory, kwiaty i pani, która wie lepiej, ile ci trzeba.",
			"Tomatoes, flowers and a lady who knows better how much you need."],
	"mirow_stalls": ["Stragany przy parku",
			"Plandeka różowa, zielona, liliowa. Cena zależy od pogody.",
			"Pink, green and lilac tarps. The price depends on the weather."],
	"arkadia": ["Arkadka",
			"Największe centrum handlowe w mieście, przy rondzie Radosława: okrągły plac z fontanną, wieża z neonem i wachlarz szklanych dachów.",
			"The city's biggest mall, by Rondo Radosława: a round fountain plaza, a sign tower and a fan of glass roofs."],
	"forest": ["Forest",
			"Biurowiec z zielonymi tarasami i 120-metrową wieżą.",
			"An office block of planted terraces and a 120 m tower."],
	"towarowa22": ["Towarowa 22",
			"Superkwartał na miejscu drukarni Domu Słowa Polskiego: wieże, ogrody i park. W grze już gotowy, w prawdziwej Warszawie jeszcze się buduje.",
			"A superblock on the old Dom Słowa Polskiego printing works: towers, gardens and a park. Finished in the game; in the real Warsaw still being built."],
	"noho": ["OHO ONE (budowa)",
			"Tu robiono leki. Teraz rosną tarasowe kaskady apartamentów, a trzy żurawie liczą piętra.",
			"Medicines were made here. Now terraced cascades of flats are rising, and three cranes count the floors."],
	"stacja_muzeum": ["Stacja Muzeum",
			"Dawny dworzec Warszawa Główna. Na bocznicach śpią parowozy na czerwonych kołach; jeżdżą już tylko w pamięci.",
			"The old Warszawa Główna station. Steam engines on red wheels sleep on its sidings; they only run in memory now."],
	"nocny": ["Nocny Targ",
			"Stary peron pod graffiti. W weekend pachnie tu ramenem, pizzą i frytkami do świtu.",
			"An old platform under graffiti. At weekends it smells of ramen, pizza and chips until dawn."],
	"kolejowa": ["Kolejowa",
			"Stare magazyny kolejowe: w jednym grają flippery, w turkusowym klubie gra muzyka do rana.",
			"The old railway warehouses: pinball machines play in one, music plays till morning in the teal club."],
	"d19": ["19. Dzielnica",
			"Warszawa ma osiemnaście dzielnic. To osiedle przy Kolejowej uważa się za dziewiętnastą.",
			"Warsaw has eighteen districts. This estate on Kolejowa counts itself as the nineteenth."],
	"kolejowa43": ["Kolejowa 43",
			"Południowe skrzydło 19. Dzielnicy: jasny kamień, głębokie loggie i sklepy pod arkadami.",
			"The southern wing of 19. Dzielnica: pale stone, deep loggias and shops under the arcades."],
	"asbud": ["Towarowa Towers",
			"Dwie wieże mieszkalne w złotych i pomarańczowych ramach. Widok na Mordor w cenie.",
			"Two towers of flats in gold and orange frames. The view of Mordor comes with the rent."],
	"gbc": ["Gdański Business Center",
			"Biurowce przy Inflanckiej: ciemna szklana wieża, kamienne skrzydła i cztery bloki z białymi pasami pięter.",
			"The offices on Inflancka: a dark glass tower, stone wings and four blocks with white floor bands."],
	"flaga": ["Flaga na rondzie Radosława",
			"Biało-czerwona na maszcie wysokim na prawie 58 m.",
			"The white-and-red on a mast almost 58 m tall."],
	"kladka": ["Kładka Abakanowicz",
			"452 metry z Karowej na Pragę, otwarta w 2024. Mówili: kładka donikąd. Pierwszy tydzień: 200 tysięcy ludzi idących donikąd. Samochodów zero, schodki do siedzenia, a czerwona linia to południk.",
			"452 metres from Karowa to Praga, opened in 2024. They called it the bridge to nowhere. First week: 200,000 people walking to nowhere. Zero cars, steps to sit on, and the red line is the meridian."],
	"wiadukt_markiewicza": ["Wiadukt Markiewicza",
			"1904: Karowa zawraca i przejeżdża nad sobą. Syrena Woydygi patrzy w dół, a w grudniu Barbórka robi tu Kryterium Asów i cała Warszawa stoi przy balustradzie.",
			"1904: Karowa turns back and drives over itself. Woydyga's mermaid looks down, and every December the Barbórka rally runs its Kryterium Asów here while all of Warsaw leans on the balustrade."],
	"szaja": ["Pomnik Krzysztofa „Szayi” Szaykowskiego",
			"Głos Kryterium Asów na Karowej przez lata. To on nazwał tę ulicę Panią Karową.",
			"The voice of the Kryterium Asów on Karowa for years. He was the one who named this street Lady Karowa."],
	"swieto": ["Most Świętokrzyski",
			"Most wantowy z 2000 roku. Pylon stoi okrakiem nad jezdnią i trzyma 48 want.",
			"A cable-stayed bridge of 2000. Its pylon stands astride the road and holds 48 stays."],
	"nowy_swiat15": ["Nowy Świat 15/17",
			"Kamienica przy rondzie de Gaulle’a. Zielony dach z miedzi i szerokie schody od Alej.",
			"A corner house by the de Gaulle roundabout, with a green copper roof and wide steps on Aleje Jerozolimskie."],
	"aleje28": ["Al. Jerozolimskie 28",
			"Brązowa kamienica przy rondzie de Gaulle’a. Jasne pasy nad witrynami i przejście pod łącznikiem na Nowy Świat.",
			"The brown block by the de Gaulle roundabout, with pale stone bands above the shops and a passage under the link to Nowy Świat."],
	"ns4a": ["Nowy Świat 4A",
			"Szklany róg przy Dom Partii: cztery piętra świecących żeber, biało-czerwony pas, flaga na maszcie. Na górze PGR, na dole PRZEGRYWKI, gdzie gra się do rana.",
			"The glass corner by the Party House: four floors of glowing fins, a white-and-red band, a flag on the mast. PGR upstairs, PRZEGRYWKI downstairs, where the games run till morning."],
	"dom_partii": ["Dom Partii",
			"Biały gmach z 1952 roku. Była partia, giełda, dziś biura i bary.",
			"A white block from 1952. Once the Party, then the stock exchange, now offices and bars."],
	"deski": ["WTS DESKA",
			"Za mostem biały balon, korty i padel pod chmurką.",
			"Past the bridge, a white tennis dome and open-air padel."],
	"plaza_przystan": ["Przystań Warszafka",
			"Siatkówka nad Wisłą. Piasek do domu jedzie gratis.",
			"Riverside volleyball. The sand in your shoes is free."],
	"gaulle": ["Pomnik generała de Gaulle'a",
			"Maszeruje Alejami od 2005 roku. Kopia tego z Paryża.",
			"Marching down the Avenues since 2005. A copy of the one in Paris."],
	"rynek_dekerta": ["Rynek, Strona Dekerta",
			"Osiem kamienic, siedem kolorów i jedna latarnia na dachu.",
			"Eight houses, seven colours and a lantern on the roof."],
	"rynek_barssa": ["Rynek, Strona Barssa",
			"Kamienice od morelowej po miętową. Pudełko pasteli w skali 1:1.",
			"Houses from apricot to mint. A box of pastels at full size."],
	"rynek_zakrzewski": ["Rynek, Strona Zakrzewskiego",
			"Od rynku poważna, od podwórza różowa.",
			"Serious on the square, pink in the yard."],
	"rynek_kollataj": ["Rynek, Strona Kołłątaja",
			"Kominy wyższe niż ambicje sąsiadów.",
			"Chimneys taller than the neighbours' ambitions."],
	"mariensztat_rynek": ["Pierzeje Rynku Mariensztackiego",
			"Podcienia, pastelowe elewacje i białe kominy nad rynkiem.",
			"Arcades, pastel fronts and white chimneys around the square."],
	"mariensztat_ulica": ["Kamienice przy Mariensztacie",
			"Rzędy powojennych domów wzdłuż ulicy Mariensztat.",
			"Rows of post-war houses along Mariensztat Street."],
	"mariensztat_dobra": ["Kamienice przy Dobrej",
			"Różowe kamienice od Dobrej do Bednarskiej.",
			"Pink houses from Dobra to Bednarska."],
	"bednarska_gora": ["Górna Bednarska",
			"Kamienice na skarpie i dawna łaźnia przy Bednarskiej.",
			"Hillside houses and the former bathhouse on Bednarska."],
	"bednarska_dol": ["Dolna Bednarska i Sowia",
			"Schodkowe dachy, arkady i brama przejazdowa.",
			"Stepped rooflines, arcades and a carriage passage."],
	"furmanska": ["Domy przy Furmańskiej",
			"Willa i długi dom z otwartymi galeriami.",
			"A villa and a long house with open galleries."],
	"seminarium": ["Wyższe Seminarium Duchowne",
			"Ogród z widokiem na Wisłę. Wejście tylko z powołaniem.",
			"A garden over the Vistula. You need a calling to get in."],
	"res_sacra_miser": ["Res Sacra Miser",
			"Po łacinie: ubogi to rzecz święta. Po warszawsku: tu zawsze ktoś pomoże.",
			"Latin for: the poor are sacred. In Warsaw terms: someone here will always help."],
	"kp_bednarska_2": ["Bednarska przy Krakowskim",
			"Stąd na Powiśle jest z górki. Z powrotem już nie.",
			"It is downhill to Powiśle from here. Not on the way back."],
	"kp_row_north": ["Krakowskie Przedmieście 16-22",
			"Kawa z widokiem na św. Krzyż. Kolejka też ma widok.",
			"Coffee with a view of Holy Cross. So has the queue."],
	"kp_row_south": ["Krakowskie Przedmieście 6-14",
			"Pięć kolorów, pięć dachów, jeden chodnik pełen studentów.",
			"Five colours, five roofs, one pavement full of students."],
	"zamkowy_pierzeja": ["Kamienice przy Kolumnie Zygmunta",
			"Limonka, róż i cegła. Najczęściej fotografowane ściany w Warszawie.",
			"Lime, pink and brick. The most photographed walls in Warsaw."],
	"kanonia_polnoc": ["Północna pierzeja Kanonii",
			"Kręcone szczyty kamienic nad placem Kanonia.",
			"Scrolled house gables above Kanonia Square."],
	"kanonia_wschod": ["Wschodnia pierzeja Kanonii",
			"Pastelowe kamienice z białymi lukarnami od strony Wisły.",
			"Pastel houses with white dormers on the river side."],
	"jezuicka": ["Kamienice Jezuickiej i Celnej",
			"Długi dom na Jezuickiej i bramy w stronę Kanonii.",
			"The long range on Jezuicka and passage arches towards Kanonia."],
	"brzozowa_skarpa": ["Kamienice Brzozowej pod skarpą",
			"Domy z przyporami wzdłuż stromej ulicy poniżej Rynku.",
			"Buttressed houses along the steep lane below the Market Square."],
	"brzozowa_ogrody": ["Kamienice Brzozowej nad ogrodami",
			"Jasne kamienice z ogrodami na stoku ku Wiśle.",
			"Pale houses above gardens on the slope to the Vistula."],
	"dunaj_waski": ["Kamienice Wąskiego Dunaju",
			"Portale i lukarny przy drodze od Rynku do murów.",
			"Portals and dormers between the Market Square and the walls."],
	"dunaj_szeroki": ["Kamienice Szerokiego Dunaju",
			"Ceglane fasady i malowane tynki po obu stronach placu.",
			"Brick-red fronts and painted plaster on both sides of the square."],
	"nowomiejska_zachod": ["Nowomiejska, pierzeja zachodnia",
			"Jasne nadbudówki nad dachami w drodze do Barbakanu.",
			"Pale raised storeys along the way to the Barbican."],
	"nowomiejska_wschod": ["Nowomiejska, pierzeja wschodnia",
			"Kamienice przy Nowomiejskiej i zaułki za ich dachami.",
			"The Nowomiejska houses and the lanes behind their roofs."],
	"krzywe_kolo": ["Kamienice Krzywego Koła",
			"Malowane fryzy, wysokie dachy i bramy na zakręcie.",
			"Painted friezes, tall roofs and gates around the bend."],
	"rycerska": ["Kamienice Rycerskiej",
			"Wąskie domy stojące wzdłuż staromiejskich murów.",
			"Narrow houses along the Old Town walls."],
	"podwale_polnoc": ["Północne Podwale",
			"Powojenne domy, łącznik i pasy okien.",
			"Post-war houses, a low link and ribbon windows."],
	"podwale_srodek": ["Kamienice przy Podwalu",
			"Lukarny i frontony przy zakręcie w Kapitulną.",
			"Dormers and pediments by the Kapitulna turn."],
	"podwale_dziedziniec": ["Dziedzińce Podwala",
			"Szkolne skrzydła i ceglane arkady.",
			"School wings and brick arcades."],
	"kapitulna": ["Kamienice przy Kapitulnej",
			"Ochrowe fasady pod rzędami lukarn.",
			"Ochre façades beneath rows of dormers."],
	"senatorska_rog": ["Kamienice Miodowej i Senatorskiej",
			"Narożne fasady, fronton i dach pałacowego skrzydła.",
			"Corner façades, a pediment and a palace wing roof."],
	"piwna_zapiecek": ["Kamienice Piwnej i Piekarskiej",
			"Od Zapiecka po zakręt Piekarskiej.",
			"From Zapiecek to the bend in Piekarska."],
	"piwna_dunaj": ["Kamienice Piwnej przy Wąskim Dunaju",
			"Kamienne portale i malowane tynki przy Wąskim Dunaju.",
			"Stone portals and painted plaster by Wąski Dunaj."],
	"piwna_kosciol": ["Kamienice Piwnej przy kościele św. Marcina",
			"Kamienice przy kościele i wzdłuż Piekarskiej.",
			"Houses by St Martin’s and along Piekarska."],
	"swietojanska_zachod": ["Kamienice Świętojańskiej od Zapiecka",
			"Pierzeja od strony Zapiecka.",
			"The row of houses on the Zapiecek side."],
	"swietojanska_zaulek": ["Kamienice Piwnej i Świętojańskiej",
			"Malowane fasady kamienic w zaułkach obu ulic.",
			"Painted tenement fronts in the lanes off both streets."],
	"swietojanska_jezuici": ["Kamienice obok kościoła Jezuitów",
			"Trzy fasady pod rzędem lukarn.",
			"Three façades below a row of dormers."],
	"krakowskie_57_67": ["Krakowskie Przedmieście 57-67",
			"Od frontu lody, od Koziej cisza. Dachy wszystkie na czerwono.",
			"Ice cream at the front, quiet on Kozia. Red roofs all the way."],
	"krakowskie_45_55": ["Krakowskie Przedmieście 45-55",
			"Pięć pięter widoku na spacerowiczów.",
			"Five floors with a view of everyone out for a walk."],
	"kozia_long": ["Długa kamienica przy Koziej",
			"Siedemnaście okien w rzędzie. Mycie zajmuje cały sezon.",
			"Seventeen windows in a row. Washing them takes a season."],
	"muzeum_karykatury": ["Muzeum Karykatury",
			"Pawilon w ogrodzie na Koziej, w którym wolno się śmiać na głos.",
			"A garden pavilion on Kozia where you may laugh out loud."],
	"rynek": ["Rynek Starego Miasta",
			"Serce Starówki, odbudowane po wojnie z gruzów. Pod parasolami kawa, lody i turyści.",
			"The heart of the Old Town, rebuilt from rubble after the war. Coffee, ice cream and tourists under umbrellas."],
	"zamkowy": ["Plac Zamkowy",
			"Kolumna, zamek i parasole. Gołębie czekają na okruchy.",
			"The column, the castle and the umbrellas. Pigeons wait for crumbs."],
	"syrenka": ["Syrenka",
			"Z mieczem i tarczą, jak w herbie miasta. Stoi w fontannie pośrodku Rynku i pilnuje Warszawy.",
			"With her sword and shield, as on the city's coat of arms. She stands in the fountain in the middle of the square and watches over Warsaw."],
	"syrenka_powisle": ["Syrenka na Powiślu",
			"Brązowa, z 1939 roku, dłuta Ludwiki Nitschowej. Z mieczem nad głową stoi w fontannie na skraju bulwaru i patrzy na Wisłę. Nocą prowadzą do niej światła w bruku.",
			"Bronze, of 1939, by Ludwika Nitschowa. Sword over her head, she stands in her fountain at the boulevard's edge and watches the Vistula. At night the lights in the paving lead to her."],
	"dworzec_wodny": ["Dworzec Wodny",
			"Niski pawilon na nabrzeżu: szkło i drewno nad samą Wisłą.",
			"A low pavilion on the quay: glass and timber right over the Vistula."],
	"piano_house": ["Piano House",
			"Dom na Zajęczej, tuż pod Akademią Muzyczną. Elewacja jak klawiatura: białe klawisze, czarne okna.",
			"Flats on Zajęcza, just below the music university. The front is a keyboard: white keys, black windows."],
	"cube_house": ["Cube House",
			"Biała wieża przy Topieli. Kostka tylko z nazwy, za to z ceglaną koroną na dachu.",
			"A white tower on Topiel. A cube in name only, but it wears a brick crown on its roof."],
	"znp": ["Związek Nauczycielstwa Polskiego",
			"Wieża z wysokim oknem klatki schodowej zamyka dziedziniec.",
			"A tall stair window faces the courtyard at the teachers’ union."],
	"carpathia": ["Carpathia Office House",
			"Na rogu Zajęczej i Topiel jasny kamień otacza szklany hol.",
			"Pale stone frames a two-storey glass lobby on Zajęcza and Topiel."],
	"bursa_salezjanska": ["Bursa Salezjańska",
			"Bursa przy Wiślanej 6, w dawnej szkole drukarskiej.",
			"A student residence in the former printing school at Wiślana 6."],
	"hortus": ["Hortus",
			"Biura i kamienica wokół ogrodu, tam gdzie stała fabryka cukierków. Hortus to po łacinie ogród.",
			"Offices and a tenement-style block round a garden, where a sweet factory stood. Hortus is Latin for garden."],
	"pomnik_powstania": ["Pomnik Powstania Warszawskiego",
			"Wincenty Kućma, 1989. Powstańcy wybiegają spod walących się murów; obok zejście do kanału.",
			"Wincenty Kućma, 1989. Insurgents run out from under falling walls; beside them, the descent into the sewers."],
	"komora_celna": ["Komora Celna",
			"Dawna komora celna na rogu Długiej i Miodowej, pod stromym dachem z dwoma rzędami okienek.",
			"The old customs house on the corner of Długa and Miodowa, under a steep roof with two rows of dormers."],
	"dluga_red_row": ["Czerwone dachy na Długiej",
			"Pomarańczowa kamienica, kremowy narożnik i skrzydło w ogrodzie, wszystko pod czerwoną dachówką.",
			"An orange house, a cream end house and a wing in the garden, all under red tiles."],
	"dluga_19": ["Długa 19",
			"Blok z lat 60.: loggie od podwórza, a na dachu trzy szklane daszki nad klatkami schodowymi.",
			"A 1960s block of flats with loggias to the yard and three glass lights over its stairs on the roof."],
	"schillera_4": ["Schillera 4",
			"Bliźniak bloku z Długiej 19, po drugiej stronie wspólnego podwórza z drzewami.",
			"The twin of the block at Długa 19, across a shared yard full of trees."],
	"miodowa_23": ["Miodowa 23",
			"Długi blok nad sklepami. Klatki schodowe oświetlają wysokie szklane pasy.",
			"A long block over a row of shops. Tall strips of glass light its stairs."],
	"miodowa_26": ["Miodowa 26",
			"Klasycystyczny dom obok katedry polowej, z boniowanym parterem i blaszanym dachem.",
			"A classicist house beside the Field Cathedral, with a rusticated ground floor and a metal roof."],
	"dluga_22": ["Długa 22",
			"Różowa kamienica z miedzianym dachem zamyka plac Krasińskich od wschodu.",
			"A pink house with a copper roof end closes Krasiński Square to the east."],
	"swietojerska_9": ["Świętojerska 9",
			"Centrum doskonalenia nauczycieli: dwa równoległe skrzydła i niska sala między nimi.",
			"A training centre for teachers: two parallel wings with a low hall between them."],
	"krasinski": ["Pałac Krasińskich",
			"Barok Tylmana z Gameren, 1677–1683. Dziś zbiory specjalne Biblioteki Narodowej.",
			"Tylman van Gameren's baroque palace, 1677–1683. Today the National Library's special collections."],
	"wierzbowa_ratusz": ["Urząd Miasta Stołecznego Warszawy",
		"Gmach urzędu miasta na rogu Wierzbowej i Niecałej.",
		"Warsaw municipal offices at the corner of Wierzbowa and Niecała."],
	"sad_najwyzszy": ["Sąd Najwyższy i IPN",
			"Marek Budzyński i Zbigniew Badowski, 1999. Na zielonych kolumnach łacińskie sentencje prawa, na dachu ogród, a IPN mieszka częściowo nad ulicą.",
			"The Supreme Court and the Institute of National Remembrance, 1999. Latin maxims on green columns, a garden on the roof, and the Institute partly lives over the street."],
	"moderna": ["Modernka Powiśle",
			"Z jednej strony odnowiona przedwojenna kamienica, z drugiej nowe szkło i penthouse'y. Wisła trzysta kroków stąd.",
			"A restored pre-war tenement on one side, new glass and penthouses on the other. The Vistula is three hundred steps away."],
	"zygmunt": ["Kolumna Zygmunta",
			"Najstarszy świecki pomnik Warszawy, z 1644 roku.",
			"Warsaw's oldest secular monument, of 1644."],
	"metropolitan": ["Metropolitan",
			"Biurowiec Normana Fostera przy placu Piłsudskiego, z 2003 roku.",
			"Norman Foster's office building on Plac Piłsudskiego, of 2003."],
	"sejm": ["Sejm RP",
			"Przy Wiejskiej.",
			"On Wiejska."],
	"politechnika": ["Gmach Główny Politechniki",
			"Gmach Główny Politechniki Warszawskiej z 1901 roku. W środku Duża Aula pod szklanym dachem, na froncie Nauka z pochodnią.",
			"The Warsaw University of Technology's main building of 1901. Inside, the Great Hall under its glass roof; on the front, Science with her torch."],
	"gmach_chemii": ["Gmach Chemii Politechniki Warszawskiej",
			"Neorenesansowy gmach przy Noakowskiego z lat 1899-1901.",
			"Neo-Renaissance chemistry building on Noakowskiego (1899-1901)."],
	"pw_elektrotechniki": ["Gmach Elektrotechniki",
			"Modernistyczny gmach z halą wysokich napięć.",
			"Modernist teaching block with a high-voltage hall."],
	"pw_fizyki": ["Gmach Fizyki",
			"Gmach Stefana Szyllera z dachem auli i wieżą z kopułą.",
			"Stefan Szyller’s physics building with a glazed aula and dome."],
	"nowa_kreslarnia": ["Nowa Kreślarnia",
			"Dawne kreślarnie z okrągłą klatką schodową i nowszym skrzydłem.",
			"Former drawing school with a round stair and a newer wing."],
	"pw_mechaniki": ["Gmach Mechaniki",
			"Gmach dawnych warsztatów z łukowymi oknami i wysokim dachem.",
			"Former mechanics workshops with arched windows and a tall hipped roof."],
	"pw_lotniczy": ["Gmach Lotniczy",
			"Pięć wysokich pól okien nad wejściem od alei Niepodległości.",
			"Five tall glazed bays above the entrance on Aleja Niepodległości."],
	"pw_nowy_lotniczy": ["Gmach Nowy Lotniczy",
			"Skrzydło dydaktyczne połączone z halą, z bramą od alei Niepodległości.",
			"Teaching wing and hangar with a gateway off Aleja Niepodległości."],
	"pw_aerodynamiki": ["Gmach Aerodynamiki",
			"Hala laboratoryjna z wysokimi oknami i skrzydłem od strony ogrodu.",
			"An aerodynamics lab hall with tall windows and a garden-side wing."],
	"itc": ["Instytut Techniki Cieplnej PW",
			"Socrealistyczny gmach z lat 50. przy Nowowiejskiej z portalem.",
			"1950s socialist-realist institute on Nowowiejska with a stone portal."],
	"pw_elektroniki": ["Wydział Elektroniki",
			"Gmach przy Nowowiejskiej z dwiema mozaikami nad wejściami.",
			"The Electronics building with two mosaics above its entrances."],
	"itb": ["Instytut Techniki Budowlanej",
			"Długi gmach Instytutu przy Filtrowej z niebieskim znakiem ITB.",
			"A long research building on Filtrowa with a blue ITB mark."],
	"stolowka_pw": ["Stołówka Centralna PW",
			"Studencka stołówka przy Rektorskiej z przeszkloną salą.",
			"The campus canteen on Rektorska with a glass dining room."],
	"bazar_polna": ["Bazar Polna",
			"Hala targowa przy Polnej z galerią pod szerokim dachem.",
			"Market hall on Polna with a gallery under a wide canopy."],
	"polna_corner": ["Polna Corner",
			"Szklany biurowiec przy Waryńskiego i dwie odnowione kamienice.",
			"A glass office block and two restored Warsaw tenements."],
	"architektura": ["Gmach Architektury",
			"Dawne gimnazjum na rogu Koszykowej i Lwowskiej.",
			"Former gymnasium at the corner of Koszykowa and Lwowska."],
	"inz_srodowiska": ["Gmach Inżynierii Środowiska",
			"Modernistyczne skrzydła Politechniki przy Nowowiejskiej.",
			"Modernist university wings on Nowowiejska."],
	"poczta": ["Poczta Główna",
			"Główna poczta przy Świętokrzyskiej, z kopułką na rogu Jasnej. Kolejka do okienka jak zawsze.",
			"The main post office on Świętokrzyska, a small dome on the Jasna corner. A queue at the counter, as ever."],
	"pasta": ["PAST-a",
			"Wieża telefoniczna z 1908 roku. 20 sierpnia 1944 roku zdobyta przez powstańców z batalionu „Kiliński”.",
			"The telephone tower of 1908. Taken by the insurgents of the Kiliński Battalion on 20 August 1944."],
	"mf": ["Ministerstwo Finansów",
			"Gmach z lat 1953–56 przy Świętokrzyskiej. Tu liczą cudze pieniądze.",
			"1953–56 on Świętokrzyska: where the country's money is counted."],
	"florian": ["Katedra św. Floriana",
			"Neogotycka katedra na Pradze, 1888–1904. Dwie wieże po 75 m widać z drugiego brzegu Wisły.",
			"Praga's neo-Gothic cathedral, 1888–1904. Its two 75 m spires are seen from across the Vistula."],
	"kosciuszkowcy": ["Pomnik Kościuszkowców",
			"12 m brązu z 1985 roku: żołnierz sięga ręką ku drugiemu brzegowi. Warszawa mówi: „Pięć piw proszę”.",
			"12 m of bronze from 1985: a soldier reaching for the other bank. Warsaw calls it \"Five beers, please\"."],
	"port_praski": ["Port Praski",
			"Port budowany od 1919 roku, bez śluzy aż do 2017. Dziś kamienice, a doki wciąż za płotem.",
			"A port dug from 1919 with no lock until 2017. Now tenements, the docks still behind a fence."],
	"pp_basin": ["Basen Portu Praskiego",
			"Śluza, wieża i bulwar. Statków na razie brak, bobry są.",
			"A lock, a tower and a boulevard. No ships yet, beavers yes."],
	"bazar": ["Bazar Różyckiego",
			"Najstarszy bazar Warszawy, od 1882 roku. Stare budy obok nowych zielonych pawilonów. Kupisz tu wszystko.",
			"Warsaw's oldest market, since 1882. Old sheds face the new green kiosks. Everything is for sale."],
	"centrum_praha": ["Centrum Praha",
			"Dawny dom towarowy z kamiennym reliefem, dziś w szkle.",
			"The old department store with its stone relief, now in glass."],
	"florianska_6": ["Floriańska 6",
			"Biały dom pod blaszaną beczką i ceglany z okrągłym rogiem. Najlepszy widok na wieże katedry.",
			"A white house under a metal barrel roof and a brick one with a round corner. The best view of the spires."],
	"florianska_8": ["Floriańska 8",
			"Wysoka kamienica z zielonym dachem. Sąsiadów z obu stron zabrała historia, ona została.",
			"A tall tenement with a green roof. History took the neighbours; this one stayed."],
	"florianska_10": ["Floriańska 10 i 12",
			"Spokojne domy naprzeciwko katedry. Dzwony budzą tu punktualnie.",
			"Quiet houses opposite the cathedral. The bells wake everyone on time."],
	"florianska_3a": ["Floriańska 3A",
			"Biały kwartał z dziedzińcem, tuż za katedrą.",
			"A white block round a courtyard, right behind the cathedral."],
	"florianska_2a": ["Pałacyk przy Floriańskiej 2A",
			"Długi, niski pałacyk na klinie dwóch ulic.",
			"A long, low palace on the wedge between two streets."],
	"weteranow_1": ["Wieżowiec przy placu Weteranów 1863 roku",
			"Jedenaście pięter i cały plac pod oknem.",
			"Eleven storeys, with the whole square under the window."],
	"weteranow_tyl": ["Domy za placem Weteranów",
			"Podwórka, trzepak i cisza dwa kroki od alei.",
			"Courtyards, a carpet frame and quiet, two steps from the avenue."],
	"klopotowskiego_36": ["Kłopotowskiego 36 i 38",
			"Praskie kamienice pod mansardą pełną okienek.",
			"Praga tenements under a mansard full of little windows."],
	"klopotowskiego_school": ["Stara szkoła przy Kłopotowskiego",
			"Kremowe skrzydła, zawijane szczyty i okrągła wieżyczka. Dzwonek słychać do dziś.",
			"Cream wings, curling gables and a round turret. You can almost hear the bell."],
	"klopotowskiego_manor": ["Niski dom przy Kłopotowskiego",
			"Stara, niska Praga pod blaszanym dachem.",
			"Old, low Praga under a sheet-metal roof."],
	"hotel_hit": ["Hotel przy Kłopotowskiego",
			"Kremowa kostka z wielką pustą ścianą. Mural aż się prosi.",
			"A cream cube with a huge blank wall. It is begging for a mural."],
	"sor_praski": ["Szpital Praski, izba przyjęć",
			"Długi gmach z pasami okien. Tu nikt nie śpi.",
			"A long building with bands of windows. Nobody sleeps here."],
	"dosir": ["DOSiR „Prawy Brzeg”",
			"Hala sportowa i pływalnia przy Jagiellońskiej 7.",
			"A sports hall and swimming pool at Jagiellońska 7."],
	"szpital_praski": ["Szpital Praski – Budynek A",
			"Łukowy gmach Szpitala Praskiego przy alei Solidarności.",
			"The curved Praski Hospital building on Aleja Solidarności."],
	"rez_symfonia": ["Rezydencja Symfonia",
			"Jasne balkony nad ceglanym murem dawnego młyna przy Okrzei.",
			"Pale balconies above the old mill's brick wall on Okrzei."],
	"symfonia": ["Symfonia",
			"Biurowe skrzydło przy Kłopotowskiego dzieli dziedziniec z rezydencją.",
			"The Kłopotowskiego office wing shares a courtyard with the flats."],
	"stacja_dializ": ["Stacja Dializ",
			"Pawilon F Szpitala Praskiego z czerwonymi dachami i narożnym wejściem.",
			"Praski Hospital's Pavilion F has red roofs and a corner entrance."],
	"pracownia_sztuk": ["Pracownia Sztuk Plastycznych",
			"Dawna pracownia przy Finlandzkiej 10, dziś biurowiec na Saskiej Kępie.",
			"The former studio at Finlandzka 10, now offices in Saska Kępa."],
	"usc_praga": ["Urząd Stanu Cywilnego Praga-Północ",
			"Dawna Komora Wodna z zielonym dachem i Posejdonem nad wejściem.",
			"The old Water Chamber with Poseidon above the entrance."],
	"targowa33a": ["Pasaż Handlowy Targowa 33A",
			"Dwukondygnacyjny pasaż handlowy w głębi kwartału przy Targowej.",
			"A low two-storey trade podium tucked inside the Targowa block."],
	"rainbow_center": ["Rainbow Center",
			"Biurowiec w tęczowe pasy na rogu Okrzei i Jagiellońskiej.",
			"A rainbow-banded office block on the Okrzei and Jagiellońska corner."],
	"pod_sowami": ["Kamienica pod Sowami",
			"Biała secesyjna kamienica z narożną kopułką przy Okrzei.",
			"A white Art Nouveau corner tenement with a domed bay on Okrzei."],
	"manufaktura_praska": ["Manufaktura Praska",
			"Nowy kwartał przy Okrzei: ciemna rama, tarasy i mansardowy dach.",
			"A new block on Okrzei with a dark frame grid, balconies and mansard."],
	"na_okrzei": ["Na Okrzei",
			"Ceglany apartamentowiec na kamiennym cokole ze szklanymi balkonami.",
			"A red-brick apartment block on a stone base with glass balconies."],
	"powszechny": ["Teatr Powszechny im. Zygmunta Hübnera",
			"Przy Zamoyskiego 20 praska scena nosi imię Zygmunta Hübnera. Wysoka wieża nad dachem mieści sceniczne dekoracje.",
			"At Zamoyskiego 20, Praga's theatre bears Zygmunt Hübner's name. The tower above the roof holds the stage scenery."],
	"teresy": ["Kościół św. Teresy od Dzieciątka Jezus",
			"Jasny kościół parafialny przy Tamce, z wysokimi łukowymi oknami, okrągłym oknem i wielkim portalem.",
			"A light parish church on Tamka, with tall arched windows, a round window and a big arched porch."],
	"solec_residence": ["Solec Residence",
			"Jasne skrzydła mieszkalne i zielone tarasy nad Wisłą.",
			"Pale apartment wings and planted terraces by the Vistula."],
	"gfk_polonia": ["Ludna 2",
			"Biurowiec z niebieskoszarym szkłem i ściętymi narożnikami.",
			"An office block with blue-grey glass and chamfered corners."],
	"ateneum": ["Teatr Ateneum",
			"Szary dom teatru przy Jaracza, z kolumnowym portykiem i kolorowym napisem nad wejściem.",
			"The theatre's grey house on Jaracza, with a columned porch and the colourful name over the door."],
	"lipowa1a": ["Lipowa 1A",
			"Siedmiopiętrowy dom na Lipowej, naprzeciwko Biblioteki: biały cokół, szkło i zielonkawe żebra, taras na dachu.",
			"A seven-storey house on Lipowa across from the Library: white base, glass and teal fins, a roof terrace."],
	"flisac": ["Flisac, Tamka 2",
			"Apartamentowiec przy moście Świętokrzyskim: jasny kamienny szkielet, tarasy na dachu i kawa na rogu.",
			"The apartment block by the Świętokrzyski bridge: a light stone grid, roof terraces and coffee on the corner."],
	"muzeum": ["Muzeum Narodowe",
			"Gmach z lat 1927–1938 przy Alejach Jerozolimskich.",
			"The museum's building of 1927–1938 on Al. Jerozolimskie."],
	"wiktoria": ["Hotel Wiktoria",
			"Hotel z 1976 roku przy Królewskiej, z widokiem na plac Piłsudskiego.",
			"A hotel of 1976 on Królewska, looking out over Plac Piłsudskiego."],
	"bez_kantow": ["Dom bez Kantów",
			"Piaskowiec i zaokrąglone narożniki. Kantów tu nie ma.",
			"Sandstone and rounded corners: no kanty (edges, or swindles)."],
	"departament": ["Departament Wojskowej Służby Zdrowia",
			"Przy Królewskiej, na skraju placu Piłsudskiego.",
			"On Królewska, at the edge of Plac Piłsudskiego."],
	"europejski": ["Hotel Europejski",
			"Hotel Marconiego z 1877 roku, odnowiony i otwarty na nowo w 2018.",
			"Marconi's hotel of 1877, restored and reopened in 2018."],
	"msn": ["Muzeum Sztuki Nowoczesnej",
			"Biały gmach Thomasa Phifera przy Placu Defilad. Otwarty w 2024 roku.",
			"Thomas Phifer's white museum on Plac Defilad. Opened in 2024."],
	"trybuna": ["Trybuna honorowa",
			"Ocalały fragment trybuny z placu Defilad (1955), złożony z dawnego granitu. Dziś ogród widokowy na placu Centralnym.",
			"What is left of Plac Defilad's 1955 parade tribune, rebuilt in its old granite. Now a garden with a view over Plac Centralny."],
	"tr": ["Plac budowy TR Warszawa",
			"Betonowy szkielet nowego teatru, dwa czerwone żurawie i czarny płot.",
			"TR Warszawa's new theatre: a concrete shell, two red cranes, a black hoarding."],
	"nozyce": ["Złote nożyce",
			"Wielkie złote nożyce na granitowym cokole przed białym muzeum.",
			"Giant gold scissors on a granite plinth in front of the white museum."],
	"jarmark": ["Jarmark Warszawski",
			"Ponad 200 budek pod Pałacem, grzaniec, wielka choinka, karuzela wenecka, filiżanki i wieża z krzesełkami na placu Centralnym. Do 6 stycznia.",
			"Over 200 huts under the Palace: mulled wine, the big tree, a Venetian carousel, teacups and a chair-swing tower on Plac Centralny. Until 6 January."],
	"obeliski": ["Obeliski przy Pałacu",
			"Dwa granitowe obeliski z 1955 roku, po około 27 metrów, w półkolach od strony Marszałkowskiej. Z czterech zostały dwa.",
			"Two granite obelisks of 1955, about 27 m tall, in the semicircles on the Marszałkowska side. Two of the four survive."],
	"dtc": ["Domy Towarowe Centrum",
			"Trzy szklane domy towarowe Ściany Wschodniej, 1962–1970. Nazwy po Warsie i Sawie z legendy.",
			"The Eastern Wall's three glass department stores, 1962–1970, named after the legend's Wars and Sawa."],
	"grob": ["Grób Nieznanego Żołnierza",
			"Trzy łuki ocalałe z Pałacu Saskiego. Wieczny ogień i warta.",
			"Three arches left of the Saxon Palace. An eternal flame, a guard."],
	"hotel_warszawa": ["Hotel Warszawa",
			"Dawny Prudential z 1933 roku, pierwszy wieżowiec Warszawy. Kamienne lizeny, od 2018 znów hotel.",
			"The 1933 Prudential, Warsaw's first skyscraper: stone pilasters, a hotel again since 2018."],
	"cedet": ["Cedet",
			"Dawny Centralny Dom Towarowy z 1951 roku: pasy szkła, zaokrąglony narożnik, przebudowa 2018.",
			"The 1951 Central Department Store: ribbon glass, a rounded corner, rebuilt in 2018."],
	"polin": ["POLIN Muzeum Historii Żydów Polskich",
			"Muzeum z 2013 roku: szklana bryła przecięta kanionem holu, naprzeciw Pomnika Bohaterów Getta.",
			"The 2013 museum: a glass box split by the canyon of its hall, facing the Ghetto Heroes Monument."],
	"getto": ["Pomnik Bohaterów Getta",
			"Natan Rapaport, 1948: pomnik bojowników powstania w getcie warszawskim z 1943 roku.",
			"Nathan Rapoport, 1948: the memorial to the fighters of the 1943 Warsaw Ghetto Uprising."],
	"nike": ["Pomnik Bohaterów Warszawy",
			"Warszawska Nike Mariana Koniecznego, 1964: z mieczem w ręku, nad Trasą W-Z. Przeniesiona tu z placu Teatralnego w 1997 roku.",
			"The Warsaw Nike by Marian Konieczny, 1964, sword in hand over Trasa W-Z. Moved here from Plac Teatralny in 1997."],
	"slowacki": ["Pomnik Juliusza Słowackiego",
			"Poeta w długim płaszczu, z pochyloną głową, na wysokim słupie przed pałacem Ministra Skarbu.",
			"The poet in a long cloak, head bowed, on a tall pillar before the Treasury Minister's palace."],
	"starzynski": ["Pomnik Stefana Starzyńskiego",
			"Prezydent Warszawy, który we wrześniu 1939 roku poprowadził obronę miasta. Zapada się w wielki brązowy fotel.",
			"The mayor who led the city's defence in September 1939, sinking into a huge bronze armchair."],
	"maly_powstaniec": ["Pomnik Małego Powstańca",
			"Chłopiec w za dużym hełmie, z pistoletem maszynowym: pamięć dzieci, które walczyły w Powstaniu Warszawskim. Jerzy Jarnuszkiewicz, 1983.",
			"A boy in a helmet far too big, with a submachine gun: for the children who fought in the Warsaw Rising. Jerzy Jarnuszkiewicz, 1983."],
	"kilinski": ["Pomnik Jana Kilińskiego",
			"Szewc, który w 1794 roku poprowadził warszawiaków w insurekcji kościuszkowskiej. Stanisław Jackowski, 1936.",
			"The shoemaker who led the people of Warsaw in the 1794 Kościuszko Rising. Stanisław Jackowski, 1936."],
	"umschlagplatz": ["Umschlagplatz",
			"Stąd w latach 1942–1943 Niemcy wywieźli setki tysięcy Żydów z warszawskiego getta do obozu zagłady w Treblince.",
			"From here, in 1942–1943, the Germans deported hundreds of thousands of Jews from the Warsaw Ghetto to the Treblinka death camp."],
	"pomnik_wschod": ["Pomnik Poległym i Pomordowanym na Wschodzie",
			"Wagon pełen krzyży na torach, na podkładach nazwy miejsc kaźni. Pamięć ofiar sowieckiej napaści z 17 września 1939 roku.",
			"A wagon full of crosses on a track whose sleepers name the places of killing: for the victims of the Soviet invasion of 17 September 1939."],
	"vitkac": ["Vipkac",
			"Luksusowy dom towarowy przy Brackiej: ciemny kamień, ogród na dachu.",
			"A luxury store on Bracka: dark stone outside, a garden on the roof."],
	"jablkowscy": ["Dom Towarowy Braci Jabłkowskich",
			"Bracka 25, 1914: secesja, łuki witryn i dwie kolumny przy wejściu.",
			"Bracka 25, 1914: Art Nouveau, arched windows, two columns at the door."],
	"foksal": ["Kamienice Foksal 13 i 15",
			"Dwie odnowione kamienice: cegła, biały kamień, żeliwne balkony.",
			"Two restored pre-war tenements: brick, white stone, iron balconies."],
	"rez_foksal": ["Rezydencja Foksal",
			"Jasny piaskowiec i ciemne loggie przy Kopernika.",
			"Pale sandstone and dark loggias on Kopernika."],
	"restaura_gorskiego": ["Restaura Górskiego",
			"Dwa skrzydła z piaskowca otwierają dziedziniec na Górskiego.",
			"Two sandstone wings frame a courtyard open to Górskiego."],
	"lilpopow_warecka": ["Kamienica Lilpopów",
			"Klinowa kamienica u zbiegu Zgody i Chmielnej.",
			"The wedge-shaped tenement at Zgoda and Chmielna."],
	"rezydencja_warecka": ["Rezydencja Warecka",
			"Jasna rezydencja z tarasami przy Baczyńskiego.",
			"A cream apartment building with terraces on Baczyńskiego."],
	"arkada": ["Centrum Handlowe Arkada",
			"Pasaż handlowy pod wiaduktem Mostu Poniatowskiego.",
			"A shopping arcade beneath the Poniatowski viaduct."],
	"bgk": ["Gmach Banku Gospodarstwa Krajowego",
			"Al. Jerozolimskie 7, 1928–31: kamienny gmach Rudolfa Świerczyńskiego.",
			"Al. Jerozolimskie 7, 1928–31: Rudolf Świerczyński's granite bank."],
	"pge_hq": ["Polska Grupa Energetyczna",
			"Dawne Ministerstwo Energetyki z kamienną fasadą przy Mysiej 2.",
			"The former Ministry of Energy at Mysia 2."],
	"centrum_gieldowe": ["Centrum Giełdowe",
			"Gmach giełdy z przeszklonym atrium przy Książęcej 4.",
			"The stock exchange with a glass atrium at Książęca 4."],
	"ufficio_primo": ["Ufficio Primo",
			"Wspólna 62, 1952: kamienna kostka Marka Leykama, dziś biura.",
			"Wspólna 62, 1952: Marek Leykam's stone cube, offices today."],
	"komuna_warszawa": ["Komuna Warszawa",
			"Teatr w dawnej szkole przy Emilii Plater 31.",
			"A theatre in the former school at Emilii Plater 31."],
	"muzeum_zoologii": ["Dawne Muzeum Zoologii PAN",
			"Dawna siedziba muzeum z dziedzińcem przy Wilczej 64.",
			"The former zoology museum and its courtyard at Wilcza 64."],
	"jamnik": ["Jamnik, Kijowska 11",
			"Lata 70.: ponad pół kilometra bloku w jednej prostej linii, naprzeciw Dworca Wschodniego.",
			"The 1970s: more than half a kilometre of flats in one straight line, facing Wschodnia station."],
	"mlotek": ["Młotek",
			"Smolna 8, 1976: blok Bogusławskiego i Gniewiewskiego, głowa młotka nad skarpą.",
			"Smolna 8, 1976: Bogusławski and Gniewiewski's block, a hammer's head over the escarpment."],
	"kozia9": ["Kozia 9",
			"1974–76, Kuźmienko i Sembrat: blok wspina się po piętrze, okna chowają się w zębach.",
			"1974-76, Kuźmienko and Sembrat: the block climbs a storey at a time, windows hidden in its teeth."],
	"jerozolimskie57": ["Aleje Jerozolimskie 57",
			"Czerwona kamienica po remoncie: loggia na górze, dwa szczyty i ceglany dach. Parter wciąż za parkanem.",
			"The red tenement after its restoration: a loggia on top, two gables and a tiled roof. The ground floor is still behind a hoarding."],
	"jerozolimskie_83": ["Aleje Jerozolimskie 83",
			"Szara, cofnięta kamienica. Całą robotę robi reklama na ścianie sąsiada.",
			"A grey house that stands back. The advert on the neighbour's wall does all the work."],
	"jerozolimskie_61": ["Aleje Jerozolimskie 61-63",
			"Dwie białe kamienice ze wspólnym dziedzińcem pod szklanymi piramidami; w 63 mieszkał kiedyś Lipiński.",
			"Two white tenements sharing a courtyard under glass pyramids; number 63 was once Lipiński's house."],
	"jerozolimskie_59": ["Aleje Jerozolimskie 59",
			"Skromna biała kamienica, a na niej reklama większa od niej samej.",
			"A modest white house wearing an advert bigger than itself."],
	"jerozolimskie_55": ["Aleje Jerozolimskie 55",
			"Żółta kamienica na rogu Pankiewicza, z wieżyczkami na obu końcach.",
			"The yellow house on the corner of Pankiewicza, with a little tower at each end."],
	"jerozolimskie_53": ["Aleje Jerozolimskie 53",
			"Kremowa kamienica z zaokrąglonym rogiem pełnym balkonów.",
			"A cream tenement whose rounded corner is all balconies."],
	"jerozolimskie_49": ["Aleje Jerozolimskie 49",
			"Dwa zaokrąglone wykusze, wielki trójkątny szczyt i zielony dach z miedzi.",
			"Two round bay windows, a great triangular gable and a green copper roof."],
	"jerozolimskie_47": ["Aleje Jerozolimskie 47",
			"Biała secesyjna kamienica na rogu Poznańskiej. Kopułę widać aż spod Pałacu.",
			"A white Art Nouveau house on the corner of Poznańska. You can see its dome from the Palace."],
	"wolf_marszalkowska": ["Marszałkowska 89",
			"Srebrne żebra nad ulicą, a wyżej ogród i szklany dach.",
			"Silver fins above the street and a rooftop garden beside the glass."],
	"pko_marszalkowska": ["Biurowiec przy Nowogrodzkiej",
			"Jasne pasy i granatowe szyby nad szerokim podcieniem.",
			"Pale bands and navy glazing above a wide overhang."],
	"smolna_36": ["Smolna 36",
			"Niższa kamienica z kamiennymi balkonami i dawną pracownią w podwórzu.",
			"A low tenement with stone balconies and a former courtyard studio."],
	"smolna_34": ["Smolna 34",
			"Kamienica z trójkątnym zwieńczeniem i balkonem nad Smolną.",
			"A tenement with a triangular pediment and balconies over Smolna."],
	"smolna_32": ["Smolna 32",
			"Jasna kamienica z żelaznymi balkonami tuż przy liceum.",
			"The pale tenement with iron balconies beside the high school."],
	"smolna_30": ["Smolna 30",
			"XVIII LO im. Jana Zamoyskiego. Wysokie okna wokół dziedzińca.",
			"Jan Zamoyski High School. Tall windows frame the courtyard."],
	"smolna_20": ["Smolna 20",
			"Piaskowa fasada kamienicy przy Kopernika.",
			"The sand-coloured tenement on Kopernika."],
	"smolna_18": ["Smolna 18",
			"Kamienica z szerokimi balkonami przy Kopernika.",
			"The tenement with broad balconies on Kopernika."],
	"smolna_16": ["Smolna 16",
			"Kamienica na rogu Kopernika i Smolnej.",
			"The corner tenement on Kopernika."],
	"smolna_14": ["Smolna 14",
			"Kamienica z wysokimi oknami i żelaznymi balkonami.",
			"A tenement with tall windows and iron balconies."],
	"smolna_12": ["Smolna 12",
			"Wstęgi okien nad wejściem z ulicy Smolnej.",
			"Ribbon windows above the Smolna entrance."],
	"smolna_10": ["Smolna 10",
			"Blok z zabudowanymi balkonami, a pod nim siłownia z czerwoną dychą.",
			"Flats with glazed-in balconies over a gym with a big red ten."],
	"szczygla_slab": ["Blok przy Szczyglej",
			"Dziewięć pięter mieszkań nad białym daszkiem. Na dole FROGS, na górze loggie i widok na wszystko.",
			"Nine floors of flats over a long white canopy. FROGS downstairs, loggias and the whole view upstairs."],
	"foksal_10": ["Foksal 10",
			"Pałacyk z czerwonym dachem na rogu Foksal i Krywulta.",
			"A small palace with a red roof on the corner of Foksal and Krywulta."],
	"foksal_city": ["Biurowiec przy Krywulta",
			"Piaskowiec, szkło i trawa na dachu. Trawnika nie wolno deptać, bo nikt tam nie wejdzie.",
			"Sandstone, glass and grass on the roof. Keep off the grass: nobody can get up there anyway."],
	"okolnik_9": ["Okólnik 9",
			"Biała kamienica wciśnięta między blok a bibliotekę.",
			"A white tenement squeezed between the tower block and the library."],
	"smolna_10a": ["Smolna 10A",
			"Biała kamienica schowana na podwórku, między blokiem a Młotkiem.",
			"A white tenement tucked into the yard, between the flats and Młotek."],
	"okolnik_9a": ["Okólnik 9A",
			"Biała kamienica pod zielonym dachem, tuż za biblioteką.",
			"A white house under a green roof, right behind the library."],
	"szczygla_8": ["Szczygla 8",
			"Cztery piętra i balkony rozrzucone jak na szachownicy.",
			"Four storeys with balconies scattered like chess pieces."],
	"kopernika_6": ["Kopernika 6",
			"Wieżowiec w kratkę: loggia, okno, okno, loggia, i tak do samej góry.",
			"A chequered tower: loggia, window, window, loggia, all the way up."],
	"kopernika_8": ["Kopernika 8/18",
			"Sto dwadzieścia metrów balkonów, na zmianę czerwonych i kremowych.",
			"A hundred and twenty metres of balconies, red and cream by turns."],
	"mokotowska_23": ["Mokotowska 23",
			"Jasna, spokojna kamienica. Balkoniki akurat na jedną pelargonię i jedną klimę.",
			"A calm, pale house. Each balcony fits one geranium and one air conditioner."],
	"mokotowska_21": ["Mokotowska 21",
			"Cegła w paski, kamienne balkony i brama, która pamięta dorożki.",
			"Striped brick, stone balconies and a gate that remembers the horse cabs."],
	"mokotowska_19": ["Mokotowska 19",
			"Beżowa elegancja na rogu placu Zbawiciela, ze szklanym piętrem na dachu.",
			"Beige elegance on the corner of Plac Zbawiciela, with a glass floor on the roof."],
	"mokotowska_14": ["Mokotowska 14",
			"Osiem pięter pod dzikim winem. Jesienią cała ściana zmienia kolor.",
			"Eight storeys under Virginia creeper. In autumn the whole wall turns."],
	"mokotowska_12": ["Mokotowska 12",
			"Szary olbrzym z wieżyczką i apteką na dole, tuż przy placu.",
			"A grey giant with a turret, and a pharmacy downstairs, right by the square."],
	"the_nest": ["Piękna 49",
			"Trzy szklane pudła krzywo jedno na drugim. Nos wisi nad chodnikiem.",
			"Three glass boxes, stacked crooked. The nose hangs over the pavement."],
	"smolna23": ["Smolna 23",
			"Dom z czarnymi balkonami i tarasem nad przystankiem w Alejach.",
			"A pale apartment house with black balconies by the bus stop and lawn."],
	"smolna38": ["Smolna 38",
			"Przedwojenna kamienica z bramą pod kamienną konsolą i erkerem; wieczorem czerwone światło i kolejka do klubu.",
			"A pre-war tenement: a gate under a stone console and an oriel; at night red light and the club queue."],
	"cparking": ["Cyfrowy Parking Novotel",
			"Nowogrodzka 27: osiem otwartych poziomów, murale w czerwone róże i na dole bar. Wjazd od Parkingowej.",
			"Nowogrodzka 27: eight open decks painted with red roses, a bar on the corner. The way in is off Parkingowa."],
	"karowa18a": ["Karowa 18a",
			"1978: blok-rzeźba na zakręcie Karowej, kolumny skrzyń przesunięte o piętro.",
			"1978: a block like a sculpture on Karowa's bend, columns of boxes a storey apart."],
	"neofilologii": ["Dom Kupców",
			"Dawna Neofilologia UW pod rzędami lukarn przy Oboźnej.",
			"Former modern languages faculty under the dormers on Oboźna."],
	"karowa_20": ["Karowa 20",
			"Kremowy sąsiad Bristolu: wysokie okna za kratami i półkola nad nimi.",
			"The Bristol's cream neighbour: tall barred windows under half-round lights."],
	"karowa_14_16": ["Karowa 14/16",
			"Jasny kamienny dom z balkonikami nad zakrętem Karowej.",
			"Pale stone flats with little balconies over Karowa's bend."],
	"socjologii": ["Wydział Socjologii",
			"Pięć osi okien od Karowej i dziedziniec między skrzydłami.",
			"Five window bays on Karowa and a court between the wings."],
	"centrum_informatyczne_uw": ["Gmach Pokuratorski",
			"Dawne Centrum Informatyczne UW w klasycystycznym gmachu.",
			"The former UW computing centre in a neoclassical pavilion."],
	"pth_higieniczne": ["Polskie Towarzystwo Higieniczne",
			"Kolumny i czerwony dach na zakręcie Karowej.",
			"Columns and a red roof that follow the bend in Karowa."],
	"sheraton": ["Szeraton Grand",
			"Hotel przy placu Trzech Krzyży: pasy na fasadzie, wieża na rogu.",
			"A hotel on Plac Trzech Krzyży: banded fronts, a drum on the corner."],
	"orly": ["Dom pod Orłami",
			"Jasna 1, 1912–17: dwa orły na narożnych wieżach patrzą na nowy skwer na Złotej.",
			"Jasna 1, 1912–17: two eagles on the corner towers look down on Złota's new park."],
	"cepelia": ["Pawilon Cepelii",
			"Szklany pawilon z 1966 roku na rogu Alej, odnowiony w 2024: książki i winyle na trzech poziomach.",
			"A 1966 glass pavilion on the Aleje corner, restored in 2024: books and vinyl on three levels."],
	"tapczan": ["The Tapczan",
			"Pub z piwem kraftowym na Sienkiewicza: szesnaście kranów, trzy poziomy i ogródek na paletach pod czarnymi parasolami. Tak, to parodia.",
			"A craft-beer pub on Sienkiewicza: sixteen taps, three floors and a pallet terrace under black umbrellas. Yes, a parody."],
	"sienkiewicza4": ["Sienkiewicza 4",
			"Secesyjna kamienica z zaokrąglonymi narożnikami, żelaznymi balkonami i ciemnymi fryzami z liśćmi. Na parterze pub, a stalowy daszek nad bramą.",
			"An Art Nouveau tenement with rounded corners, iron balconies and dark leafy friezes. A pub on the ground floor and a steel canopy over the gate."],
	"harczyk": ["Kamienica Harczyka",
			"Śnieżnobiała neobarokowa kamienica na rogu Jasnej: skośny narożnik z balkonami, mansarda z czerwonymi lukarnami i białymi szczytami.",
			"A brilliant-white neo-baroque corner tenement on Jasna: a chamfered corner stacked with balconies, a mansard with red-brick dormers and white gables."],
	"sienkiewicza3": ["Sienkiewicza 3",
			"Socrealistyczny blok z lat 50.: siatka piaskowych filarów, czerwonawe płyty, długi balkon nad arkadą i przejście na południe.",
			"A 1950s socialist-classicist block: a grid of sandstone piers, reddish panels, a long balcony over an arcade and a passage south."],
	"pijana": ["Pijana Czereśnia",
			"Ciemny ośmioboczny pawilon w parku, z beczkowatym bębnem na dachu. Nalewka z czereśni, drewniany taras i światełka. Tak, to parodia.",
			"A dark octagonal pavilion in the park with a barrel-like drum on its roof. Cherry liqueur, a timber deck and string lights. Yes, a parody."],
	"zodiak": ["Zodiak",
			"Pawilon w Pasażu Wiecha: dawny bar, dziś Warszawski Pawilon Architektury z kawiarnią.",
			"A pavilion in Pasaż Wiecha: once a bar, now the Warsaw Architecture Pavilion and its café."],
	"aleje2": ["Aleje Jerozolimskie 2",
			"Dom Kultury Śródmieście. Tęczowy pas nad czarną witryną.",
			"Śródmieście Cultural Centre. Black glass and a rainbow stripe."],
	"aleje4": ["Aleje Jerozolimskie 4",
			"Biały dom przy Smolnej 11. Schodki prowadzą do pubu Szmaragd.",
			"The white house at Smolna 11. Steps lead down to Szmaragd Pub."],
	"aleje4a": ["Szary dom przy Alejach",
			"Małe balkony nad witrynami. Od Smolnej świeci klatka schodowa.",
			"Small balconies over shopfronts. The stairwell glows on Smolna."],
	"sowa": ["Sowa Club",
			"Szklany pawilon przy skwerze na Smolnej. Różowy neon wita nocne sowy.",
			"A glass pavilion by Smolna lawn. Pink neon greets the night owls."],
	"jerozolimskie6": ["Aleje Jerozolimskie 6",
			"Jasny blok nad pawilonem. JETLAG na dachu, w biurach jeszcze ruch.",
			"The pale block above the pavilion. JETLAG tops the rows of windows."],
	"wiecha": ["Pasaż Wiecha",
			"Deptak za Domami Towarowymi Centrum, nazwany na cześć Stefana Wiecheckiego „Wiecha”. Pawilony z witrynami pod blokami.",
			"The walkway behind the Eastern Wall's stores, named after the writer Stefan Wiechecki, \"Wiech\". Shop pavilions under the slabs."],
	"kamienica_johna": ["Kamienica Johna",
		"Narożna kamienica z mansardą przy placu Zamkowym.",
		"The mansard-roofed corner house on Castle Square."],
	"kamienica_prazmowskich": ["Kamienica Prażmowskich",
		"Rokokowa kamienica, w której mieści się Dom Literatury.",
		"The Rococo town house that is home to the House of Literature."],
	"kamienica_roeslera": ["Kamienica Roeslera i Hurtiga",
			"Dawny dom handlowy na rogu Miodowej i Krakowskiego Przedmieścia.",
			"A former trading house at Miodowa and Krakowskie Przedmieście."],
	"niecala7": ["Rezydencja Opera · Niecała 7",
			"Luksusowa kamienica z 2005 roku tuż przy Ogrodzie Saskim: kremowy tynk na miodowym piaskowcu, okrągłe balkony na żelaznych wspornikach i pergola nad łukiem od strony ogrodu.",
			"A luxury block of 2005 beside the Saxon Garden: cream plaster on honey sandstone, round balconies on iron brackets and a pergola over the arc on the garden side."],
	"warsztat_mirka": ["Warsztat u Mirka",
			"Trzeci wieżowiec między dwoma prawdziwymi: osiem pięter aut, warsztat z podnośnikami i komis. Jedno auto stoi na dachu, bo „zrobi się”. Wjedź pod różowy neon.",
			"The third high-rise between two real ones: eight floors of cars, a workshop with lifts and a car lot. One car stands on the roof because \"it'll get done\". Drive in under the pink neon."],
	"rynek_swieta": ["Święta na Rynku Starego Miasta",
			"Lodowisko dookoła Syrenki pod parasolem z tysięcy żarówek, krąg drewnianych budek z grzańcem, białe świetlne drzewa i kolorowe bramy. Do 14 lutego.",
			"An ice rink round the Syrenka under an umbrella of thousands of bulbs, a ring of wooden stalls with mulled wine, white light trees and coloured arches. Until 14 February."],
	"zamkowy_swieta": ["Legendy na Placu Zamkowym",
			"Napis WARSZAWA z gwiazdą, labirynt z turkusowych świateł ze złotą rybką, Złota Kaczka w koronie, ramka Wars i Sawa i świecąca księga legend. Do 14 lutego.",
			"The WARSZAWA letters with a star, a maze of turquoise lights with the golden fish, the Golden Duck in her crown, a Wars i Sawa frame and a lit book of legends. Until 14 February."],
	"wiecha_swieta": ["Święta w Pasażu Wiecha",
			"Spadające gwiazdy na każdej latarni, piernikowy ludzik, przez którego się przechodzi, neonowa choinka i bombki, w których można usiąść. Do Trzech Króli.",
			"Shooting stars on every lamp mast, a gingerbread man you walk through, a neon fir and baubles you can sit in. Until Epiphany."],
	"ochota": ["Warszawa Ochota",
			"Dworzec z 1963 roku: szklana kasa na moście nad wykopem pod betonowym siodłem paraboloidy.",
			"A 1963 station: a glass ticket hall on a bridge over the cutting, under a concrete saddle roof."],
	"powisle": ["Warszawa Powiśle",
			"Stacja z 1963 roku: szklany pawilon pod skręconym dachem nad wylotem tunelu i okrągłe „UFO”, dziś bar z leżakami i wieczorami jazzu.",
			"A 1963 station: a glass pavilion under a twisted roof over the tunnel's mouth and a round \"UFO\", now a bar with deck chairs and jazz nights."],
	"srodmiescie": ["Warszawa Śródmieście",
			"Dwa kamienne pawilony z 1963 roku nad stacją linii średnicowej.",
			"Two 1963 stone pavilions above the underground cross-city station."],
	"lussi": ["Luzik",
			"Od lat 90. na schodach pod Pałacem. Zapiekanki z okienka całą dobę.",
			"On the Palace steps since the ’90s. Zapiekanki from the hatch 24/7."],
	"wkd_srodmiescie": ["Warszawa Śródmieście WKD",
			"Końcówka kolejki WKD w wykopie przy Alejach: dwa betonowe śmigła nad schodami w dół.",
			"The WKD commuter line's terminus in a cutting by the Aleje: two concrete propellers over the stairs down."],
	"wkd_ochota": ["Warszawa Ochota WKD",
			"Przystanek kolejki WKD w wykopie przy placu Zawiszy: ciężki betonowy dach na nogach w kształcie litery V.",
			"The WKD stop in the cutting by Plac Zawiszy: a heavy concrete roof on V-shaped legs."],
	"stadion_pkp": ["Warszawa Stadion",
			"Przystanek z 1958 roku pod stadionem: biała hala z żaglem i perony w czerwono-białej mozaice.",
			"A 1958 stop by the stadium: a white hall with a sail and platforms in red-and-white mosaic."],
	"ncs": ["Narodowe Centrum Sportu",
			"Dawny pawilon Stadionu Dziesięciolecia, dziś biura operatora.",
			"The former Stadion Dziesięciolecia pavilion, now stadium offices."],
	"padel_blonia": ["PALETY PADEL",
			"Biała hala z niebieskimi kortami na Błoniach pod Stadionem.",
			"A white padel hall with blue courts on the Błonia by the stadium."],
	"wschodnia_podm": ["Warszawa Wschodnia (podmiejski)",
			"Hala od ulicy Lubelskiej pod fałdowanym żelbetowym dachem.",
			"The Lubelska suburban hall under its folded concrete roof."],
	"wschodnia": ["Warszawa Wschodnia",
			"Dworzec praski z 1969 roku, odnowiony na Euro 2012: przeszklona hala pod dachem z łamaną krawędzią na stalowych podporach V.",
			"Praga's station of 1969, refitted for Euro 2012: a glazed hall under a roof with a folded edge on V-shaped steel struts."],
	"barka_wieczor": ["Wieczorek nad Wisłą",
			"Barka-bar pod Starówką: przeszklony dół, taras na dachu, dwa bary i parasole.",
			"A bar barge below the Old Town: a glazed lower deck, a roof terrace, two bars."],
	"barka_biala": ["Biała Barka",
			"Biała barka przy kilometrze 512: food trucki na pokładzie, scena i lampki.",
			"The white barge at river km 512: food stalls on deck, a stage and fairy lights."],
	"barka_marina": ["Marinka Warszawka",
			"Barka w stylu marynarskim między Kopernikiem a kładką. Granat, biel, cień.",
			"A nautical barge between the Copernicus Centre and the footbridge: navy and white."],
	"barka_rzeczna": ["Rzeczna Kawka",
			"Dwa białe stateczki przycumowane burta w burtę pod mostem: kawa na dole, lampki na górnym pokładzie.",
			"Two white riverboats moored side by side below the bridge: coffee below, fairy lights on the upper deck."],
	"port_majami": ["Majami Wawa",
			"Drewniane budki, płócienne żagle i pomost pod wierzbami.",
			"Timber cabins, canvas sails and a landing under the willows."],
	"monkey_love": ["Małpi Love",
			"Ogródek przy Bulwarze Flotylli Pińskiej, pod Mostem Łazienkowskim: drewniane domki, żółte drzwi, białe parasole i lampki pod drzewami.",
			"A garden on Bulwar Flotylli Pińskiej by Most Łazienkowski: timber cabins, a yellow door, white umbrellas and fairy lights under the trees."],
	"port_wtw": ["WTW · Warszawskie Towarzystwo Wioślarskie",
			"Zaruskiego 12. Niebieski łuk nad wejściem, kotwice przy bramie.",
			"The rowing clubhouse at Zaruskiego 12. Blue crest, blue anchors."],
	"port_boatyard": ["Plac Szalup",
			"Łodzie na wózkach i niebieski dach po zachodniej stronie portu.",
			"Boats on trailers by the blue-roofed shed on the west bank."],
	"marina": ["Przystań w Porcie Czerniakowskim",
			"Port żeglarski przy Zaruskiego: klubowy domek, pomosty i jachty, które zimują tu od pokoleń.",
			"The sailing harbour by Zaruskiego street: a club house, finger piers and yachts that have wintered here for generations."],
	"bulwary_pawilony": ["Pawilony na bulwarach",
			"Czarne drewniane pawilony na nabrzeżu, z białymi pergolami. Latem bary, leżaki i kolejka po lemoniadę.",
			"Black timber pavilions on the quay, with white pergolas. In summer: bars, deck chairs and a queue for lemonade."],
	"bulwary_bary": ["Kontenery na bulwarach",
			"Kontenery z okienkiem: piwo, lemoniada, zapiekanki. Leżak obok zawsze zajęty.",
			"Containers with a hatch: beer, lemonade, zapiekanki. The deck chair next to it is always taken."],
	"pawilon_tanca": ["Pawilon Tańca",
			"Biały pawilon nad bulwarem z napisem MUZEUM na dachu i cienkoliniowymi muralami; przy nim Palomka z białymi krzesłami.",
			"A white pavilion above the boulevard with MUZEUM on its roof and fine-line murals; Palomka's white chairs beside it."],
	"bella_italia": ["Bella Wiślana",
			"Długi, ciemny pawilon z szklanym frontem nad Wisłą i piaszczysty taras pod białymi parasolami; w piątek wieczorem nie ma wolnego stolika.",
			"A long dark pavilion with a glass front above the Vistula and a sand terrace under white parasols; on a Friday evening there is not a free table."],
	"zachodni_brzezek": ["Zachodni Brzeżek",
			"Bar z wielkim tarasem przy Wioślarskiej: szary beton, białe litery, palmy w beczkach i lampiony nad Wisłą.",
			"A bar with a big terrace on Wioślarska: grey concrete, white letters, palms in barrels and bulbs above the Vistula."],
	"plyta_desantu": ["Płyta Desantu",
			"Piaszczysta plaża pod Mostem Poniatowskiego: trzy bary z leżakami, parasolami i pomostem prosto z desantu.",
			"The sandy beach under Most Poniatowskiego: three bars with deck chairs, parasols and a dock straight off the landing."],
	"barka_nowa_falka": ["Nowa Falka",
			"Długa czarna barka z piaskowym pokładem, białymi parasolami i stolikami przed Pawilonem Tańca.",
			"A long dark barge with a sand-coloured deck, white umbrellas and tables in front of the Dance Pavilion."],
	"barka_zanurzenie": ["Zanurzenie",
			"Barka pod płóciennym dachem: paletowe sofy, lampiony i kraftowe piwo kołyszące się przy trapie.",
			"A canopied barge: pallet sofas, lanterns and craft beer swaying by the gangplank."],
	"barka_wirek": ["Wirek",
			"Drewniana platforma na wodzie naprzeciw Schodków: leżaki, palety i industrialne lampy.",
			"A timber platform on the water facing the Steps: deck chairs, pallets and industrial lamps."],
	"barka_kalmar": ["Kalmar",
			"Pływająca plaża obok Dworca Wodnego: piasek pod stopami, leżaki i bar z białego muru.",
			"A floating beach next to Dworzec Wodny: sand underfoot, loungers and a whitewashed bar."],
	"barka_barkas": ["Barkas",
			"Biała barka z płaskim dachem i dwiema scenami; latem koncerty i kino pod gołym niebem.",
			"A white flat-topped barge with two stages; free concerts and open-air cinema in summer."],
	"barka_kaskada": ["Kaskadka",
			"Długa czarna barka koncertowa: industrial, minimalizm i bas słyszalny na Pradze.",
			"A long black concert barge: industrial, minimal, and bass you can hear in Praga."],
	"pawilony": ["Pawilony",
			"Labirynt barów wielkości kiosku za bramą przy Nowym Świecie.",
			"A maze of kiosk-sized bars behind a gate on Nowy Świat."],
	"ostrogski": ["Zamek Ostrogskich",
			"Pałac nad skarpą na Tamce; w nim Muzeum Fryderyka Chopina.",
			"A palace on the Tamka escarpment, home of the Fryderyk Chopin Museum."],
	"przezdziecki": ["Pałac Przezdzieckich",
			"Pałac przy Foksal 6 z piętrową loggią i zielonym dachem.",
			"A palace at Foksal 6 with a two-storey loggia and green roof."],
	"bibl_krasinskich": ["Gmach Biblioteki Ordynacji Krasińskich",
			"Dawna biblioteka przy Okólniku 9, z czterema kolumnami.",
			"The former library at Okólnik 9, with four columns."],
	"piekna_44": ["Piękna 44",
			"Biała kamienica bez sąsiadów po bokach. Ma spokój od 1945.",
			"A white tenement with no neighbours on either side. It has had peace since 1945."],
	"piekna_46": ["Piękna 46",
			"Szary biurowiec. W środku też szaro, ale jest ekspres do kawy.",
			"A grey office block. Grey inside too, but there is a coffee machine."],
	"willa_struvego": ["Willa Struvego",
			"Mała willa w wielkich drzewach. Starsza od całego MDM.",
			"A small villa under big trees. Older than the whole of MDM."],
	"mokotowska_25": ["Mokotowska 25",
			"Pół dachu czerwone, pół szare. Głosowali i był remis.",
			"Half the roof is red, half is grey. They voted and it was a tie."],
	"mokotowska_13": ["Mokotowska 13",
			"Teatr na rogu Jaworzyńskiej. Biały dach to jedyna kurtyna, którą widać z góry.",
			"The theatre at the corner of Jaworzyńska. Its white roof is the only curtain you see from above."],
	"mokotowska_15": ["Mokotowska 15",
			"Kamienica naprzeciw kościoła. Budzik niepotrzebny, są dzwony.",
			"The house opposite the church. No alarm clock needed, there are bells."],
	"mokotowska_15a": ["Mokotowska 15A",
			"Białe mieszkania z tarasem na samej górze. Najwyższy leżak w okolicy.",
			"White flats with a terrace at the very top. The highest deckchair around."],
	"mdm": ["MDM",
			"Marszałkowska Dzielnica Mieszkaniowa, socrealizm z lat 1950–1952.",
			"The socialist-realist housing district of 1950–1952."],
	"mdm_wyzwolenia": ["Osiedle Latawiec (Al. Wyzwolenia)",
			"Ceglane piętra nad kremowymi podcieniami i arkadowymi bramami wzdłuż alei Wyzwolenia.",
			"Brick-red upper storeys over cream rusticated bases, throat arcades and monumental archways along Aleja Wyzwolenia."],
	"church_sw_marcin": ["Kościół św. Marcina", "Kościół przy Piwnej na Starym Mieście.", "A church on Piwna, in the Old Town."],
	"church_kapucyni": ["Kościół Kapucynów", "Barokowy kościół Przemienienia Pańskiego na Miodowej.", "The baroque Church of the Transfiguration on Miodowa."],
	"church_niepokalanego": ["Kościół Niepokalanego Poczęcia NMP", "Mały klasycystyczny kościół Res Sacra Miser przy Krakowskim Przedmieściu.", "The small classicist Res Sacra Miser church on Krakowskie Przedmieście."],
	"church_katedra_polowa": ["Katedra Polowa Wojska Polskiego", "Barokowy kościół dawnych pijarów, dziś katedra wojskowa.", "A baroque former Piarist church, now the army's cathedral."],
	"church_duch": ["Kościół Świętego Ducha", "Barokowy kościół paulinów na Nowym Mieście.", "A baroque Pauline church in the New Town."],
	"church_jacek": ["Kościół św. Jacka", "Kościół dominikanów na Nowym Mieście.", "The Dominicans' church in the New Town."],
	"church_antoniego": ["Kościół św. Antoniego Padewskiego", "Kościół franciszkanów na Senatorskiej.", "The Franciscans' church on Senatorska."],
	"church_alberta": ["Kościół św. Brata Alberta i św. Andrzeja", "Kościół środowisk twórczych przy placu Teatralnym.", "The artists' church on Theatre Square."],
	"church_reformowany": ["Kościół Ewangelicko-Reformowany", "Neogotycki kościół z ażurową iglicą.", "A neo-Gothic church with an openwork spire."],
	"church_jerozolimska": ["Kościół Matki Bożej Jerozolimskiej", "Ceglany kościół z portykiem naprzeciw stadionu.", "A brick church with a portico across from the stadium."],
	"church_zielonoswiatkowy": ["Kościół Zielonoświątkowy", "Zbór zielonoświątkowy.", "A Pentecostal church."],
	"church_dzieciatka": ["Kościół Dzieciątka Jezus", "Kościół parafialny z wysoką wieżą.", "A parish church with a tall tower."],
	"church_narodzenia": ["Kościół Narodzenia NMP na Lesznie", "Barokowy kościół z wieżyczką zegarową.", "A Baroque church with a clock turret."],
	"church_karol": ["Kościół św. Karola Boromeusza", "Klasycystyczna bazylika przy Chłodnej.", "The classical basilica on Chłodna Street."],
	"church_augustyn": ["Kościół św. Augustyna", "Ceglana bazylika z wieżą na 70 metrów.", "A brick basilica with a 70-metre tower."],
	"church_miloserdzie": ["Kościół Miłosierdzia Bożego", "Kościół parafialny.", "A parish church."],
	"church_piotr_pawel": ["Kościół Świętych Piotra i Pawła", "Kościół parafialny z cegły.", "A brick parish church."],
	"church_trojca_praga": ["Kościół Świętej Trójcy na Solcu", "Klasycystyczny kościół z wieżyczką.", "A classicist church with a bell turret."],
	"church_czestochowska": ["Kościół Matki Bożej Częstochowskiej", "Modernistyczny kościół z dachem do ziemi.", "A modernist church with a roof down to the ground."],
	"church_zwycieska": ["Kościół Matki Boskiej Zwycięskiej", "Kościół parafialny z dwiema wieżami.", "A parish church with two towers."],
	"church_siostry_milosierdzia_zytnia": ["Siostry Matki Bożej Miłosierdzia", "Dom sióstr przy sanktuarium św. Faustyny na Żytniej.", "The Sisters of Our Lady of Mercy's house by St Faustina's shrine."],
	"church_uczennice_boskiego_mistrza": ["Siostry Uczennice Boskiego Mistrza", "Ceglany dom zakonny sióstr uczennic przy Żytniej.", "The Sister Disciples of the Divine Master's brick convent."],
	"church_kaplica_hoza": ["Kaplica przy Hożej", "Długa kaplica w podwórzu za domem przy Hożej.", "A long chapel in the yard behind a house on Hoża."],
	"church_kaplica_lucka": ["Kaplica przy Łuckiej", "Mała kaplica w podwórzu za domami przy Łuckiej.", "A small chapel in the yard behind the houses on Łucka."],
	"church_kaplica_florianska": ["Kaplica przy katedrze św. Floriana", "Ośmioboczna ceglana kaplica z łupkowym hełmem, przy ogrodzeniu katedry.", "A small octagonal brick chapel with a slate bell roof, by the cathedral's fence."],
	"church_zytnia_dom_zakonny_tyl": ["Dom zakonny na Żytniej, skrzydło", "Długie skrzydło domu zakonnego w głębi posesji przy Żytniej.", "The long wing of the convent behind its range on Żytnia."],
	"church_zytnia_dom_zakonny": ["Dom zakonny na Żytniej", "Dom zakonny po południowej stronie Żytniej, przy Wolności.", "The convent range on the south side of Żytnia, by Wolność."],
	"church_zwycieska_klasztor": ["Klasztor przy Matce Bożej Zwycięskiej", "Dom zakonny obok kościoła Matki Bożej Zwycięskiej na Kamionku.", "The religious house beside Our Lady of Victory in Kamionek."],
	"church_klopotowskiego_18": ["Okno Życia na Kłopotowskiego", "Dom kościelny z oknem życia przy Kłopotowskiego 18.", "A church house with a window of life on Kłopotowskiego."],
	"church_plebania_florian": ["Plebania katedry św. Floriana", "Plebania praskiej katedry przy Floriańskiej.", "The presbytery of Praga's cathedral on Floriańska."],
	"church_sluzki_dom_generalny": ["Dom Generalny Sióstr Sług Jezusa", "Dom generalny Zgromadzenia Sióstr Sług Jezusa na Sewerynowie.", "The generalate of the Servants of Jesus sisters."],
	"church_plebania_augustyn": ["Plebania św. Augustyna", "Plebania parafii św. Augustyna na Nowolipkach.", "St Augustine's presbytery on Nowolipki."],
	"church_plebania_katedra_polowa": ["Plebania Katedry Polowej", "Plebania katedry wojskowej przy Długiej.", "The Field Cathedral's presbytery on Długa."],
	"church_reformaci_klasztor": ["Klasztor Reformatów", "Klasztor franciszkanów reformatów przy kościele św. Antoniego.", "The Reformati Franciscans' friary beside St Anthony's."],
	"church_wizytki_klasztor": ["Klasztor Wizytek", "Klasztor sióstr wizytek za ich kościołem.", "The Visitation sisters' convent behind their church."],
	"church_sala_faustyny": ["Sala św. Faustyny", "Ceglana sala parafii św. Jakuba na Ochocie.", "The brick parish hall of St James', Ochota."],
	"church_franciszkanki_piwna": ["Siostry na Piwnej", "Dom sióstr franciszkanek przy kościele św. Marcina.", "The Franciscan sisters' house by St Martin's."],
	"church_kapucyni_klasztor": ["Klasztor Kapucynów", "Klasztor ojców kapucynów przy Miodowej.", "The Capuchin friars' monastery on Miodowa."],
	"church_misjonarze_radna": ["Misjonarze na Radnej", "Dom misjonarzy z kaplicą Cudownego Medalika.", "The Missionaries' house with the Miraculous Medal chapel."],
	"kp_misjonarze_dom": ["Dom Księży Misjonarzy", "Dom misjonarzy przy kościele Świętego Krzyża.", "The Missionaries' house by the Holy Cross church."],
	"church_barbara": ["Kaplica św. Barbary", "Ceglana kaplica na Koszykach.", "The brick chapel on Koszyki."],
	"church_baptysci": ["Kościół Baptystów", "Zbór baptystów przy Walicowie.", "The Baptist church on Waliców."],
	"church_chrystusa_krola": ["Kościół Chrystusa Króla Pokoju", "Kościół pallotynów i kaplica MB Częstochowskiej.", "The Pallottines' church and the Częstochowa chapel."],
	"church_pallotyni": ["Dom pallotynów", "Modernistyczny dom pallotynów przy Skaryszewskiej.", "The Pallottines' modernist house on Skaryszewska."],
	"church_rodziny_maryi": ["Siostry Rodziny Maryi", "Dom zgromadzenia sióstr franciszkanek Rodziny Maryi.", "The house of the Franciscan Sisters of the Family of Mary."],
	"church_dominikanie": ["Klasztor Dominikanów", "Klasztor dominikanów przy kościele św. Jacka.", "The Dominican priory beside St Hyacinth's."],
	"church_bazylianie": ["Klasztor Bazylianów", "Klasztor bazylianów z frontem cerkwi przy Miodowej.", "The Basilian monastery with the church's front on Miodowa."],
	"church_cerkiew": ["Cerkiew Zaśnięcia Matki Bożej", "Greckokatolicka cerkiew bazylianów przy Miodowej.", "The Basilians' Greek Catholic church on Miodowa."],
	"church_nozykow": ["Synagoga Nożyków", "Jedyna przedwojenna synagoga Warszawy, przy Twardej.", "Warsaw's only pre-war synagogue, on Twarda."],
}

## Courtyards (F, 2026-11-03: "some kamienica from the top have the hole in the center"): the
## What the game shows when a landmark is tapped: [{key, name, pl, en, centre}], in id order.
var info: Array[Dictionary] = []


## The landmark parts (Android crash fix, 2026-12-06): every file of game/scripts/landmarks/ but
## common.gd, shared.gd and jarmark_kit.gd, each its own object on shared.gd. They are loaded one
## after the other with load() (never preload, which would read them all at once again) when the
## first Landmarks is made, on the main thread, and landmarks.gd calls into them with `_run`.
## A new part (a Codex row file) extends shared.gd, joins this list, and keeps every name that
## another part, landmarks.gd or the game reads in shared.gd (tools/check_architecture.py checks
## all three).
const PARTS: Array[String] = [
	"bar_a_boo",
	"europejski_fronts",
	"ratusz_stops",
	"bulwar_stone",
	"bulwar_kopernik",
	"bulwar_plac",
	"bulwar_solec",
	"centre",
	"churches",
	"fronts",
	"front_profiles",
	"street_tamka_top",
	"street_obozna",
	"street_tamka",
	"villa_kit",
	"jarmark",
	"karowa",
	"dom_schichta",
	"karowa_yard",
	"kp_staszic",
	"kp_krolewska",
	"kp_wessel",
	"kaw",
	"kladka",
	"kp_mf",
	"kp_asp",
	"leszczynska",
	"krzyzy_houses",
	"kladka_houses",
	"mdm",
	"lazienkowska",
	"mdm_houses",
	"mazowiecka_houses",
	"malachowskiego_houses",
	"kredytowa_houses",
	"prozna_houses",
	"twarda_houses",
	"zbawiciela_houses",
	"jerozolimskie",
	"mirek",
	"mirowska",
	"mlotek",
	"moliera",
	"muranow",
	"femina",
	"femina_crossing",
	"niecala",
	"niecala_west",
	"norblin",
	"nowe_miasto",
	"nowowiejska",
	"okolnik",
	"mokotowska",
	"the_nest",
	"old_town",
	"mariensztat_square",
	"miodowa_zachod",
	"sad_najwyzszy",
	"teatr_wielki",
	"wierzbowa",
	"canaletta",
	"plac",
	"powisle",
	"powisle2",
	"powisle3",
	"dobra55",
	"florian",
	"florianska",
	"pwt",
	"praga",
	"praga2",
	"praga3",
	"plac3krzyzy",
	"radoslawa",
	"arkadia",
	"slominskiego",
	"central_garden",
	"gdanska",
	"inflancka",
	"gdanska_small",
	"inflancka_estate",
	"railway",
	"river",
	"rynek_houses",
	"mariensztat_parts",
	"ujazdowski",
	"row230",
	"row_231",
	"row_232",
	"row_233",
	"row_234",
	"row_235",
	"row_236",
	"row_237",
	"miodowa_wschod",
	"aleje_mid",
	"frascati",
	"skyline",
	"smolna_north",
	"srodmiescie",
	"srodmiescie_south",
	"ujazdow",
	"uw_campus",
	"wiecha_swieta",
	"old_town_xmas",
	"wola",
	"wola_offices",
	"daszynski",
	"wola_przyokopowa",
	"wola_karolkowa",
	"wola_okopowa",
	"wola_d19_west",
	"wola_noho_strip",
	"wola_d19_east",
	"pepeo_tower",
	"plac_krasinskich",
	"towarowa",
	"fuel",
	"works",
	"first_route",
	"street_swietokrzyska",
	"marsz140",
	"kp_krzyz",
	"aleje_offices",
	"poznanska_office",
	"nowogrodzka_offices",
	"marszalkowska_slabs",
	"powstancow",
	"elektoralna",
	"kp_obozna",
	"kp_zamoyski",
	"kladka_west",
]
const PART_DIR := "res://scripts/landmarks/"

static var _part_scripts: Dictionary = {}  # part name -> its GDScript, loaded once per run
static var _part_lock := Mutex.new()
## The site keys a tool builds (`--solo`, `--site=`, front_stage.gd), empty in the game: only the parts that
## name one of them are loaded, which takes about 12 s instead of the 75 s all 131 need in the cloud. Most other
## sites are not found then, so nothing that looks at the whole city may set it. A key that no loaded part
## finds loads them all after all.
static var only_keys: PackedStringArray = []
var _only := only_keys  # this object's own copy, so a tool may set and clear the static round `new`
var _part_of := {}  # StringName function -> its part's name, with `only_keys` set

var _owners: Dictionary = {}  # StringName function -> the part object that has it
var _shared_vars: Array[StringName] = []  # the instance state the parts share (shared.gd and below)


## The part scripts, loaded in order the first time (main thread: Landmarks.new runs there).
static func part_scripts(needed: Array = PARTS) -> Dictionary:
	_part_lock.lock()
	var scripts := {}
	for name: String in needed:
		if not _part_scripts.has(name):
			_part_scripts[name] = load(PART_DIR + name + ".gd")
		scripts[name] = _part_scripts[name]
	_part_lock.unlock()
	return scripts


## One object of every part, and which part answers which function. A name two parts define is
## an error (check_architecture.py catches it first).
func _make_parts() -> void:
	var base: Script = (get_script() as Script).get_base_script()
	var base_methods := {}
	for m: Dictionary in base.get_script_method_list():
		base_methods[m["name"]] = true
	for prop: Dictionary in base.get_script_property_list():
		if int(prop["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			_shared_vars.append(StringName(prop["name"]))
	var wanted: Array = PARTS if _only.is_empty() else _parts_naming(_only)
	var scripts := part_scripts(wanted)
	for name: String in wanted:
		var s: GDScript = scripts[name]
		var o: Object = s.new()
		for m: Dictionary in s.get_script_method_list():
			var fn := StringName(m["name"])
			if base_methods.has(fn):
				continue
			if _owners.has(fn) and _owners[fn] != o:
				push_error("landmarks: %s is defined in two parts (%s)" % [fn, name])
			_owners[fn] = o


## The parts whose text names one of `keys` (or puts it together: `"stem_%d"`, `"sf_" + id`), and
## who owns which function in the rest, for `_run` to load when a build asks for it.
func _parts_naming(keys: PackedStringArray) -> Array:
	var found := {}
	var func_line := RegEx.create_from_string("(?m)^(?:static )?func (\\w+)")
	for name: String in PARTS:
		var text := FileAccess.get_file_as_string(PART_DIR + name + ".gd")
		for m in func_line.search_all(text):
			_part_of[StringName(m.get_string(1))] = name
		for key in keys:
			if text.contains('"%s"' % key) or text.contains('"%s_%%' % key.rstrip("0123456789abcdefgh").trim_suffix("_")) \
					or text.contains('"%s_" + ' % key.get_slice("_", 0)):
				found[name] = true
	return found.keys()


## Calls part function `fn` with this object's shared state, and takes the state back after.
## Packed arrays move rather than copy (the pick grid is megabytes: a shared one would be
## copied on the part's first write), so nothing here holds them while the part runs.
func _run(fn: StringName, args: Array = []) -> Variant:
	var o: Object = _owners.get(fn)
	if o == null and not _only.is_empty():
		if fn.begins_with("_find_") or not _part_of.has(fn):
			return null  # a site no one asked for
		var part: String = _part_of[fn]
		o = part_scripts([part])[part].new()
		for f: StringName in _part_of:
			if _part_of[f] == part:
				_owners[f] = o
	if o == null:
		push_error("landmarks: no part has %s" % fn)
		return null
	var v: Variant
	for n in _shared_vars:
		v = get(n)
		o.set(n, v)
		if typeof(v) >= TYPE_PACKED_BYTE_ARRAY:
			set(n, type_convert(null, typeof(v)))
	v = null
	var r: Variant = o.callv(fn, args)
	for n in _shared_vars:
		v = o.get(n)
		set(n, v)
		if typeof(v) >= TYPE_PACKED_BYTE_ARRAY:
			o.set(n, type_convert(null, typeof(v)))
	v = null
	return r

## Recover the prop exclusions from saved map data when a packed city has no landmark builder.
static func prop_exclusions(platforms: Array) -> Array:
	var scripts := part_scripts(["ratusz_stops", "marszalkowska_slabs"])
	var ratusz: RefCounted = scripts["ratusz_stops"].new()
	ratusz.data = {"platforms": platforms}
	ratusz._find_ratusz_stops()
	var slabs: RefCounted = scripts["marszalkowska_slabs"].new()
	slabs._find_marszalkowska_slabs()
	return ratusz.prop_free + slabs.prop_free


func _init(builder, map_data: Dictionary) -> void:
	map = builder
	data = map_data
	_make_parts()
	_find_sites()
	for key in _only:
		if not sites.any(func(s: Dictionary) -> bool: return s["key"] == key):
			_only = []  # its name is put together somewhere else: every part, as in the game
			sites.clear()
			_owners.clear()
			_shared_vars.clear()
			_make_parts()
			_find_sites()
			break
	# Loop 3c: the info cards (and so the picking ids) for every site up front, in site order,
	# so a sector built alone gives its landmarks the same ids as the whole city.
	for s in sites:
		if s.has("block") or s.has("quiet"):
			continue  # street blocks and gardens come last and are no landmarks: no card, no map icon
		var card: Array = INFO.get(s["key"], [s["key"], "", ""])
		if s.has("gone"):
			card = [s["key"], "", ""]  # a barge OSM still maps that is gone (river.gd BARGE_GONE): its id kept, no card
		var entry := {"key": s["key"], "name": card[0], "pl": card[1], "en": card[2],
				"centre": (s["box"] as Rect2).get_center(), "box": s["box"]}
		if s.has("gone"):
			entry["gone"] = true  # nothing stands there: check_landmarks flies to none of it
		# The card's place in `info`, not the site's in `sites`: quiet sites before it have no card, and
		# counting them gave eight houses on Aleje Jerozolimskie their neighbour's card (2026-12-25).
		s["pick_id"] = info.size() + 1
		info.append(entry)


## True when a LoD2 building or an OpenStreetMap outline centred at p is replaced.
func replaces(p: Vector2) -> bool:
	for s in sites:
		if s.has("skin") or not (s["box"] as Rect2).has_point(p):
			continue
		var inside := false
		for z: PackedVector2Array in s["zone"]:
			if Geometry2D.is_point_in_polygon(p, z):
				inside = true
				break
		if not inside:
			continue
		for k: PackedVector2Array in s["keep"]:
			if Geometry2D.is_point_in_polygon(p, k):
				inside = false
				break
		if inside:
			return true
	return false


## A modelled block that keeps LoD2's measured roof over its own walls.
func keeps_lod2_roof(p: Vector2) -> bool:
	for s in sites:
		if s.has("lod2_roof") and (s["box"] as Rect2).has_point(p):
			for z: PackedVector2Array in s["zone"]:
				if Geometry2D.is_point_in_polygon(p, z):
					return true
	return false


## The walls a kept LoD2 roof meets, for the modelled block that keeps it at p (as
## keeps_lod2_roof): {"ring": the block's outline, "eaves": one absolute wall-top height per
## outline edge (NAN where no wall of the model runs along it)}, or empty. From index.json's
## `eaves` (tools/block_eaves.py) over the block's own ground (_build_block's `_g`), so
## map_builder can lift a roof that sat a storey down inside its walls (F's shot, 2026-11-19).
func block_eaves_at(p: Vector2) -> Dictionary:
	for s in sites:
		if not s.has("lod2_roof") or not s.has("eaves") or not (s["box"] as Rect2).has_point(p):
			continue
		for z: PackedVector2Array in s["zone"]:
			if Geometry2D.is_point_in_polygon(p, z):
				return _eaves_of(s)
	return {}


func _eaves_of(s: Dictionary) -> Dictionary:
	if not s.has("eaves"):
		return {}
	var stood := _stood_ground(s["raw"], str(s["key"]))
	var g := stood.x + stood.y
	var tops := PackedFloat32Array()
	for e in s["eaves"]:
		tops.append(g + float(e) if e != null else NAN)
	return {"ring": s["raw"], "eaves": tops}


## The modelled blocks keeping LoD2's roof whose box meets `box`: [{"zone", "area" (m2), "eaves"
## (block_eaves_at's)}, ...]. map_builder.gd `_shared_lod2_run` asks it for a run no model replaces.
func roof_blocks_near(box: Rect2) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s in sites:
		if not s.has("lod2_roof") or not (s["box"] as Rect2).intersects(box):
			continue
		var ring: PackedVector2Array = s["raw"]
		var area := 0.0
		for i in ring.size():
			area += ring[i].cross(ring[(i + 1) % ring.size()])
		out.append({"zone": (s["zone"] as Array)[0], "area": absf(area) * 0.5, "eaves": _eaves_of(s)})
	return out


## The skin of the kept skin (SKINS) `key`, the same Dictionary `skin_at` returns for its
## buildings (compare with is_same: two skins can share their colours), or empty. The turntable
## (`--solo=KEY`, tools/site_cams.gd) uses it to show a recoloured LoD2 building alone.
func skin_of(key: String) -> Dictionary:
	for s in sites:
		if s["key"] == key and s.has("skin"):
			return s["skin"]
	return {}


## The skin sites (a photo front's house, a kept building in a landmark's stone) whose box meets
## `box`, with their zones: [[zone polygons, skin], ...]. map_builder.gd `_build_lod2` asks it
## once per LoD2 run a modelled block replaces, then `skin_in` per triangle (F 2026-12-14,
## Emilii Plater 18: the run reached past the block into a photo-front house next door).
func skins_near(box: Rect2) -> Array:
	var out: Array = []
	for s in sites:
		if s.has("skin") and (s["box"] as Rect2).intersects(box, true):
			out.append([s["zone"], s["skin"]])
	return out


## The skin of the first of `near` (skins_near's list) whose zone holds `p`, or empty.
static func skin_in(near: Array, p: Vector2) -> Dictionary:
	for e: Array in near:
		for z: PackedVector2Array in e[0]:
			if Geometry2D.is_point_in_polygon(p, z):
				return e[1]
	return {}


## The landmarks loop: how a kept building whose plan spans `box` is drawn instead of its own
## look (Muzeum Narodowe's stone): {"mode", "wall", "roof"}, or empty. A building counts when
## its centre is inside the site's outline, or its whole box inside the outline's box (the
## museum's LoD2 model is one run round its courtyards: its centre is in one).
func skin_at(box: Rect2) -> Dictionary:
	var p := box.get_center()
	for s in sites:
		if not s.has("skin") or not (s["box"] as Rect2).has_point(p):
			continue
		# One outline round courtyards (the museum): anything in its box. A site of many
		# blocks (MDM): only what has its centre in one of them.
		if s["zone"].size() == 1 and (s["box"] as Rect2).encloses(box):
			return s["skin"]
		for z: PackedVector2Array in s["zone"]:
			if Geometry2D.is_point_in_polygon(p, z):
				return s["skin"]
	return {}


## The landmarks loop: a tower's glass (or a low-rise landmark's wall) for the far skyline
## (sector_proxies.gd).
static func tower_colour(key: String, fallback: Color) -> Color:
	for t: Dictionary in TOWERS:
		if t["key"] == key:
			return Color(t["glass"])
	for t: Dictionary in SKINS:
		if t["key"] == key:
			return Color(t["wall"])
	if key in ALEJE_OFFICE_WALLS:
		return ALEJE_OFFICE_WALLS[key]
	# Plac Piłsudskiego, part 2: the square's models and skins.
	if PLAC_WALLS.has(key):
		return Color(PLAC_WALLS[key])
	if MALACHOWSKI_WALLS.has(key):
		return Color(MALACHOWSKI_WALLS[key])
	if key == "gbc":
		return GBC_GLASS
	if key == "prosta32":
		return P32_GLASS
	if key == "prosta28":
		return P28_GLASS
	if key == "lucka":
		return LUCKA_WHITE
	if key == "buw":
		return BUW_GLASS
	if key == "kopernik":
		return KOP_WALL
	if key == "mf":
		return MF_WALL
	if key == "pasta":
		return PASTA_WALL
	if key == "barbakan":
		return BARB_WALL
	if key == "teresy":
		return TERESY_BRICK
	if key == "flisac":
		return FLISAC_STONE
	if key == "ateneum":
		return ATE_WALL
	if key == "lipowa1a":
		return L1A_WHITE
	if key == "vitkac":
		return VITKAC_WALL
	if key == "dom_partii":
		return DOM_STONE
	if key == "ns4a":
		return NS4A_GLASS
	if key == "eon41":
		return EON_STONE
	if key == "asp37":
		return ASP_PLASTER
	if key == "jablkowscy":
		return JAB_WALL
	if key == "sheraton":
		return SHER_WHITE
	if key == "bgk":
		return BGK_STONE
	if key == "ufficio_primo":
		return UP_STONE
	if key == "mlotek":
		return ML_WALL
	if key == "kozia9":
		return KZ_WALL
	if key == "smolna38":
		return S38_CREAM
	if key == "cparking":
		return CP_RED
	if key == "karowa18a":
		return KR_TAN
	if key == "karowa_20":
		return Color("#d8d0bd")
	if key == "karowa_14_16":
		return Color("#c3bcab")
	if key == "florian":
		return FL_BRICK
	if key == "mpw":
		return MPW_BRICK
	return fallback


## The court walls' colour: the model's own wall stone.
func _court_wall_colour(key: String) -> Color:
	match key:
		"muzeum":
			return MUZEUM_STONE
	return tower_colour(key, Color("#d9d2c4"))


## Whether an OpenStreetMap building of the bake should still be drawn.
func keeps_building(bld: Dictionary) -> bool:
	var poly := _pts(bld["p"])
	if poly.size() < 3:
		return true
	return not replaces(_centre(poly))


## The zones each landmark replaces, from the map data.
func _find_sites() -> void:
	var palace := _landmark("Pałac Kultury i Nauki")
	if palace.size() >= 3:
		_add_site("palace", [palace])
		# The glb's triangles read here, on the main thread, for every build of the Palace's
		# sector after, the streamer's worker's too (centre.gd `palace_glb_surfaces`).
		warm_palace_glb()
	# Złote Tarasy (spec docs/landmarks/specs/tarasy.md, 2026-10-31): the whole complex inside
	# its outline is the landmark, built from its mapped parts. The glass wave is mapped as
	# eight glass domes over the mall; the rest is the terraced mall, Lumen and Skylight.
	var tarasy := _landmark("Złote Tarasy")
	if tarasy.size() >= 3:
		var parts := _parts_in(tarasy, func(b: Dictionary) -> bool:
				return float(b["h"]) > float(b["mh"]) and not b.get("br", false))
		var domes: Array[Dictionary] = []
		for b in parts:
			if _run(&"_tarasy_dome", [b]):
				domes.append(b)
		_add_site("tarasy", [tarasy])
		if not sites.is_empty() and sites[-1]["key"] == "tarasy":
			sites[-1]["domes"] = domes
			sites[-1]["parts"] = parts
	var rotunda := _landmark("Rotunda PKO")
	if rotunda.size() >= 3:
		_add_site("rotunda", [rotunda])
	var varso := _landmark("Varso Tower")
	if varso.size() >= 3:
		_add_site("varso", [varso])
	_run(&"_find_varso_place", [])
	_run(&"_find_stadium", [])
	_run(&"_find_legia", [])
	_add_site("strzelnica_legia", [_landmark("Strzelnica Legia")])
	_add_site("wiselka", [_landmark("Wisełka")])
	_run(&"_find_centralna", [])
	_run(&"_find_towers", [])
	# Most Poniatowskiego's towers over the railway at Warszawa Powiśle (F, 2026-11-13).
	_run(&"_find_powisle_towers", [])
	# Most Poniatowskiego's gate over Kruczkowskiego (F's Powiśle reel, 2026-12-10).
	_run(&"_find_kruczk_towers", [])
	_run(&"_find_nordic_park", [])
	# The landmarks loop: the skyline's towers, then Muzeum Narodowe.
	for t: Dictionary in TOWERS:
		var outline := _landmark(t["osm"]) if t.has("osm") else _tallest_at(t["at"])
		if outline.size() >= 3:
			var zone: Array = [outline]
			for at: Vector2 in t.get("with", []):
				zone.append(_tallest_at(at))  # a tower's low wings, built with it (the Spire's)
			if t.get("babka", false) and zone.size() > 1:
				# Babka's block is a U round a courtyard: its centre is in the yard, so its hull
				# is what takes it off the map's own buildings.
				zone.append(Geometry2D.convex_hull(zone[1]))
			_add_site(t["key"], zone)
			if not sites.is_empty() and sites[-1]["key"] == t["key"]:
				sites[-1]["tower"] = t
				if t["key"] == "spire":
					# Plac Europejski extends north to the white glass pavilion and round garden,
					# and south to the SSW entrance forecourt along Towarowa/Łucka: expand the site's
					# box (not its building zone) so sectors and check_sites keep all plaza ground.
					sites[-1]["box"] = (sites[-1]["box"] as Rect2).merge(Rect2(-2784.0, 54.0, 152.0, 206.0))
				if t.has("terraces"):
					sites[-1]["terraces"] = _run(&"_find_terraces", [t["terraces"]])
	_run(&"_find_muzeum", [])
	_run(&"_find_mdm", [])
	_run(&"_find_mdm_wyzwolenia", [])
	_run(&"_find_zamoyski", [])
	_run(&"_find_skins", [])
	_run(&"_find_staszic", [])
	_run(&"_find_aleje_offices", [])
	_run(&"_find_poznanska_office", [])
	_run(&"_find_vizja_park", [])
	_run(&"_find_architektura_garden", [])
	# The Institute next to St Anne's (F, 2026-11-26): a model instead of a street block.
	_run(&"_find_nikidw", [])
	# Dom Polonii, the Institute's neighbour (F, build 21 video): a model instead of a street block.
	_run(&"_find_dom_polonii", [])
	# The glass block beside Ilmet has no mapped outline (daszynski.gd).
	_run(&"_find_jp2_13", [])
	# Western Wola round the Uprising Museum (2026-12-26), each street its own part.
	_run(&"_find_wola_przyokopowa", [])
	_run(&"_find_wola_karolkowa", [])
	_run(&"_find_wola_okopowa", [])
	_run(&"_find_wola_d19_west", [])
	_run(&"_find_wola_noho_strip", [])
	# The buttressed house by the oak (F, 2026-11-26): a model instead of a street block.
	_run(&"_find_mansjonaria", [])
	# Before the column: a later site's tap cells win, and the column's must (check_landmarks).
	_run(&"_find_zamkowy", [])
	_run(&"_find_prymasowski", [])
	_run(&"_find_jablonowskich", [])
	_run(&"_find_biurowiec_sklepienie", [])
	_run(&"_find_dom_pod_krolami", [])
	_run(&"_find_palac_blanka", [])
	_run(&"_find_plac_teatralny", [])
	_run(&"_find_miodowa_wschod", [])
	_run(&"_find_zus_senatorska", [])
	_run(&"_find_mbpr", [])
	_run(&"_find_resort", [])
	_run(&"_find_archiwum_agad", [])
	_run(&"_find_gmach_chemii", [])
	_run(&"_find_pw_campus", [])
	_run(&"_find_pw_mechanics_and_aviation", [])
	_run(&"_find_itc", [])
	_run(&"_find_zygmunt", [])
	_run(&"_find_gaulle", [])
	_run(&"_find_rondo", [])
	_run(&"_find_sunken", [])
	_run(&"_find_deski", [])
	_run(&"_find_plaza_przystan", [])
	_run(&"_find_dom_partii", [])
	_run(&"_find_ns4a", [])
	_run(&"_find_nowy_swiat15", [])
	_run(&"_find_kossakowski", [])
	_run(&"_find_aleje28", [])
	_run(&"_find_eon41", [])
	_run(&"_find_wk43", [])
	_run(&"_find_asp37", [])
	_run(&"_find_rynek", [])
	# The city's Christmas 2026 on the Rynek (F, 2026-12-11): the rink, the canopy, the stalls.
	_run(&"_find_rynek_swieta", [])
	_run(&"_find_rynek_houses", [])
	_run(&"_find_zamkowy_swieta", [])
	_run(&"_find_arkadia", [])
	_run(&"_find_forest", [])
	_run(&"_find_prosta32", [])
	_run(&"_find_prosta28", [])
	_run(&"_find_lucka", [])
	_run(&"_find_towarowa22", [])
	_run(&"_find_sienna_landmarks", [])
	# F's photos (2026-11-07): the Kolejowa estate, Asbud's towers, the drug works' building site.
	_run(&"_find_dzielnica19", [])
	_run(&"_find_kolejowa43", [])
	_run(&"_find_stacja_muzeum", [])
	_run(&"_find_kolejowa", [])
	_run(&"_find_bridge", [])
	_run(&"_find_flag", [])
	_run(&"_find_swieto", [])
	_run(&"_find_kladka", [])
	# Teatr Ateneum and Lipowa 1A (F, 2026-11-20).
	_run(&"_find_ateneum", [])
	_run(&"_find_lipowa1a", [])
	# Karowa's serpentine (F, 2026-11-20): Wiadukt Markiewicza and the memorial to "Szaya".
	_run(&"_find_markiewicz", [])
	_run(&"_find_szaja", [])
	# The museum and Plac Piłsudskiego loop (2026-10-31): the square's edges.
	_run(&"_find_plac", [])
	_run(&"_find_departament", [])
	_run(&"_find_plac_photos", [])
	_run(&"_find_pawilony", [])
	# G3 (gaulle-and-food-hype.md): LORETKA, the date bar on HOTEL PIURE's roof, in pink, like
	# METROPOLKA: a 0.2 m zone at the roof's south-east corner keeps the hotel the map's.
	var piure := _landmark("Puro Warszawa Centrum")
	if piure.size() >= 3:
		var pe := _box_of([piure]).end
		_add_site("loretka", [PackedVector2Array([pe, pe + Vector2(0.2, 0), pe + Vector2(0.2, 0.2), pe + Vector2(0, 0.2)])])
	# Level 26 (F, 2026-11-01): the rooftop club on the Atlas Tower, Al. Jerozolimskie 123A. The tower
	# stays the map's own; a 0.2 m zone at its bounding box's corner makes it a site.
	var atlas := _landmark("Atlas Tower")
	if atlas.size() >= 3:
		var ae := _box_of([atlas]).end
		_add_site("level26_club", [PackedVector2Array([ae, ae + Vector2(0.2, 0), ae + Vector2(0.2, 0.2), ae + Vector2(0, 0.2)])])
	var metropol := _landmark("Hotel Metropol")
	if metropol.size() >= 3:
		# The hotel is rebuilt whole (_build_metropol_sign, F's photos 2026-11-07): the zone is its outline.
		# The zone is the outline's convex hull: the slab's own centre falls in its courtyard notch.
		var hull := Geometry2D.convex_hull(metropol)
		_add_site("metropolsign", [hull])
		sites[-1]["outline"] = metropol
		sites[-1]["hull"] = hull
	# First scene item 1 (2026-10-31): the Museum of Modern Art on Plac Defilad.
	_run(&"_find_msn", [])
	_run(&"_find_tr", [])
	_run(&"_find_nozyce", [])
	_run(&"_find_jarmark", [])
	_run(&"_find_obeliski", [])
	# First scene item 3 (2026-10-31): the Eastern Wall's three glass department stores.
	_run(&"_find_dtc", [])
	# The Mac photo check (2026-11-01, specs C and D): the tower and the slabs behind the stores.
	_run(&"_find_behind", [])
	# Osiedle Za Żelazną Bramą (2026-11-01): the eleven blocks between Żelazna and Jana Pawła II.
	_run(&"_find_zelazna", [])
	# Generation Park X and Z (Rondo Daszyńskiego): the two stone-grid office blocks framing Y.
	_run(&"_find_gpxz", [])
	# Pokorna 2 (F, 2026-11-01): the 57 m residential block by Muranów, a model with balconies.
	_run(&"_find_pokorna2", [])
	# I Oddział PKO (F's photo, 2026-11-09): the first branch on Marszałkowska, rebuilt as one block.
	_run(&"_find_pko_branch", [])
	_run(&"_find_dekalog_estate", [])
	# Kino Muranów (F's photos, 2026-11-07): the cinema pavilion, its terrace, the arch, the fountain.
	_run(&"_find_kino_muranow", [])
	_run(&"_find_kamienica_muranow", [])
	_run(&"_find_pasaz_muranow", [])
	_run(&"_find_plywalnia_foka", [])
	_run(&"_find_dom_studencki_4", [])
	_run(&"_find_bursa_6", [])
	_run(&"_find_sp_210", [])
	_run(&"_find_intraco", [])
	_run(&"_find_intraco_prime", [])
	# R5 of docs/design/start-area-real.md: the Cepelia pavilion and Zodiak.
	_run(&"_find_modern_pavilions", [])
	# F's photos (2026-11-08): the cherry-liqueur kiosk in the park by Emilii Plater, as a parody.
	_run(&"_find_pijana", [])
	# F's photos (2026-11-24): THE TAPCZAN, the craft-beer pub on Sienkiewicza 4 and its terrace.
	_run(&"_find_tapczan", [])
	# F (2026-11-24): the three houses round THE TAPCZAN: no. 4 itself, Harczyk's corner and the block opposite.
	_run(&"_find_sienkiewicza4", [])
	_run(&"_find_harczyk", [])
	_run(&"_find_sienkiewicza3", [])
	# First scene items 4-5 (2026-11-02, the Mac photo report dt_pawilony): Pasaż Wiecha's pavilions.
	_run(&"_find_wiecha", [])
	# F's photos and the opening night's Instagram (2026-11-22): the pasaż's Christmas lights.
	_run(&"_find_wiecha_swieta", [])
	# The pavilion and the white end block share one mapped outline on Aleje.
	_run(&"_find_sowa", [])
	_run(&"_find_aleje2", [])
	# Skwer Linearny na Złotej (F's photo, 2026-11-02): Dom pod Orłami over the new square.
	_run(&"_find_orly", [])
	# City inventory item 4 (2026-11-02, Mac photos refs/hotel_warszawa, refs/cedet): Hotel Warszawa
	# (the 1933 Prudential) on Plac Powstańców and Cedet on Al. Jerozolimskie at Krucza.
	_run(&"_find_hotel_warszawa", [])
	_run(&"_find_cedet", [])
	# Muranów (2026-11-02, spec polin.md): POLIN and the Ghetto Heroes Monument before it.
	_run(&"_find_polin", [])
	# The monuments pass, part 2 (2026-11-02): seven monuments from the Mac's photo reports.
	_run(&"_find_monuments", [])
	# The railway (docs/design/railway.md, S1): Warszawa Ochota's hall and its saddle roof.
	_run(&"_find_ochota", [])
	# S2: Warszawa Powiśle's two pavilions and the platform canopies.
	_run(&"_find_powisle", [])
	_run(&"_find_stadion_pkp", [])
	# S3e (2026-11-03, the Mac photo report wschodnia): Warszawa Wschodnia's hall and platform roofs.
	_run(&"_find_wschodnia", [])
	# The river's bar barges and houseboats (2026-11-01, spec docs/landmarks/specs/barki.md).
	_run(&"_find_barges", [])
	_run(&"_find_marina", [])
	# Port Czerniakowski's spit and basin (F, 2026-11-07, his photos: port-czerniakowski).
	_run(&"_find_port", [])
	_run(&"_find_monkey", [])
	# The boulevards' dressing (2026-11-02, spec docs/landmarks/specs/bulwary.md).
	_run(&"_find_bulwar_dress", [])
	_run(&"_find_bulwary_pool", [])
	# Schodki nad Wisłą (2026-11-19, spec docs/landmarks/specs/schodki_wisla.md): the seating steps' band.
	_run(&"_find_schodki_wisla", [])
	# Punkt widokowy (2026-12-11, spec docs/landmarks/specs/punkt_widokowy.md): the stepped viewing plaza.
	_run(&"_find_punkt_widokowy", [])
	# The boulevard from Most Świętokrzyski to the railway bridge (2026-12-23, spec bulwar_syrenka.md): the long
	# steps, the river wall, the plaza's masts, the barges and the bars.
	_run(&"_find_bulwar_syrenka", [])
	_run(&"_find_bulwar_solec", [])
	# Pawilon 512 (2026-12-18, spec docs/landmarks/specs/pawilon_512.md): the rammed-earth riverside pavilion.
	_run(&"_find_pawilon_512", [])
	# The boulevards, phase C (2026-11-19): the dance pavilion with Palomka, the bar barges.
	_run(&"_find_pawilon_tanca", [])
	_run(&"_find_zachodni_brzezek", [])
	_run(&"_find_bella_italia", [])
	_run(&"_find_bbc_barges", [])
	_run(&"_find_plyta_desantu", [])
	_run(&"_find_srodmiescie", [])
	_run(&"_find_lussi", [])
	# The railway S3c-e (2026-11-02): the WKD stops, from the Mac photo gather.
	_run(&"_find_wkd", [])
	# Plac Małachowskiego and the Presidential Palace (2026-10-31): models instead of skins.
	_run(&"_find_trojca", [])
	_run(&"_find_zacheta", [])
	_add_site("kamienica_krasinskich", [_landmark(INFO["kamienica_krasinskich"][0])])
	_run(&"_find_mirow", [])
	_add_site("palac_lubomirskich", [_landmark(INFO["palac_lubomirskich"][0])])
	_run(&"_find_prezydencki", [])
	_run(&"_find_bbn", [])
	# St Alexander's church (2026-11-01): a model instead of a skin.
	_run(&"_find_aleksander", [])
	_run(&"_find_plac3krzyzy_monuments", [])
	# The Barbican (2026-11-02): a model instead of a skin.
	_run(&"_find_barbakan", [])
	_run(&"_find_arkady", [])
	# Powiśle's new flats (2026-11-02): Piano House and Cube House, models from their outlines.
	_run(&"_find_piano_house", [])
	_run(&"_find_cube_house", [])
	# Powiśle (2026-11-02): Hortus on Topiel and Moderna on Zajęcza, models from their outlines.
	_run(&"_find_hortus", [])
	_run(&"_find_moderna", [])
	_run(&"_find_flisac", [])
	# Row 82: the teachers’ union and Carpathia take over from the survey and OSM shells.
	_run(&"_find_znp", [])
	_run(&"_find_carpathia", [])
	_run(&"_find_bursa_salezjanska", [])
	# Row 204: named map rings are available in the full map and the sector index.
	_add_site("ministerstwo_rozwoju", [_landmark(INFO["ministerstwo_rozwoju"][0])])
	_run(&"_find_urzad_miasta", [_landmark(INFO["urzad_miasta"][0])])
	_run(&"_find_uokik", [_landmark(INFO["uokik"][0])])
	# Al. Jerozolimskie 57-63 (F's photos, 2026-11-15): Nowa Jerozolima's red tenement and the row beside it.
	# Plac Krasińskich (CITY_INVENTORY 22 and 79, 2026-11-02): the Uprising Monument and the palace.
	# Sąd Najwyższy and the IPN, the whole complex (sad_najwyzszy.gd, 2026-12-23).
	# Found (and built) before the monument: its beams' cells would cover the monument's tap.
	_run(&"_find_sad_najwyzszy", [])
	_run(&"_find_moliera_sites", [])
	_run(&"_find_plac_krasinskich", [])
	_run(&"_find_krasinski", [])
	# The Długa whole-building models keep their courts open.
	_run(&"_find_rpo", [])
	_run(&"_find_dluga_palaces", [])
	var radziwillowa := _landmark("Pałac Marii z Lubomirskich Radziwiłłowej")
	if radziwillowa.size() >= 3:
		_add_site("radziwillowa", [radziwillowa])
	var sad_51a := _tallest_at(SAD_51A_AT)
	if sad_51a.size() >= 3:
		_add_site("sad_rejonowy_ogrodowa", [sad_51a])
	# Bracka and Plac Trzech Krzyży (CITY_INVENTORY 80-82, 2026-11-03): Vitkac, Jabłkowski's, the Sheraton.
	_run(&"_find_bracka", [])
	# The BGK building next to Vitkac (F, 2026-11-03), from the Mac photo gather.
	_run(&"_find_bgk", [])
	_run(&"_find_pge_hq", [_landmark("Polska Grupa Energetyczna")])
	_run(&"_find_centrum_gieldowe", [_landmark("Centrum Giełdowe")])
	# Ufficio Primo, Wspólna 62 (spec 2026-11-26): the whole stone cube from its four corners.
	_run(&"_find_ufficio_primo", [])
	_run(&"_find_komuna_warszawa", [])
	_add_site("muzeum_zoologii", [_landmark("Muzeum i Instytut Zoologii PAN")])
	# Foksal 13 and 15 (F's photos, 2026-11-05): the two restored tenements' street fronts.
	_run(&"_find_foksal", [])
	var rez_foksal := _landmark("Rezydencja Foksal")
	if rez_foksal.size() >= 3:
		_add_site("rez_foksal", [rez_foksal])
	var restaura := _landmark("Restaura Górskiego")
	if restaura.size() >= 3:
		# The LoD2 run centre and the OSM outline's vertex mean both fall in the open court.
		var old_centres := PackedVector2Array([Vector2(-552.0, -20.5), Vector2(-548.8, -20.5),
				Vector2(-548.8, -14.7), Vector2(-552.0, -14.7)])
		_add_site("restaura_gorskiego", [restaura, old_centres])
	for key: String in ["lilpopow_warecka", "rezydencja_warecka", "arkada"]:
		_add_site(key, [_landmark(INFO[key][0])])
	# Warsaw modernism (F, 2026-11-03), from the Mac photo gathers.
	_run(&"_find_jamnik", [])
	_run(&"_find_mlotek", [])
	_run(&"_find_kozia9", [])
	_run(&"_find_karowa18a", [])
	_run(&"_find_socjologii", [])
	_run(&"_find_karowa20", [])
	_run(&"_find_karowa14", [])
	_run(&"_find_pth_higieniczne", [])
	# Row 205: named outlines and court ranges from the whole map or the sector index.
	_run(&"_find_opera_kameralna", [_landmark(INFO["opera_kameralna"][0])])
	_run(&"_find_central_point", [_landmark(INFO["central_point"][0])])
	_run(&"_find_igrek", [])
	_run(&"_find_kam_brenkina", [_landmark(INFO["kam_brenkina"][0])])
	_run(&"_find_kam_trachtenberga", [])
	_run(&"_find_jp2_wschod", [])
	# Smolna 38 (F's photos, 2026-11-08): the tenement with the club gate.
	_run(&"_find_smolna38", [])
	# Nowogrodzka 31 and its rooftop billboard (F's four photos, 2026-11-07).
	_run(&"_find_nowogrodzka31", [])
	_run(&"_find_marszalkowska99", [])
	# The car park behind the Novotel (F's photos, 2026-11-07).
	_run(&"_find_cparking", [])
	# Plac Zbawiciela (Marszałkowska street by street, 2026-11-01): the basilica, a model.
	_run(&"_find_zbawiciela", [])
	# Plac Zbawiciela's colonnades and its MDM frontage (F's photos, 2026-11-13).
	_run(&"_find_zbawiciela_plac", [])
	# F's ask (2026-11-01): every church designed by the same rules (the church kit).
	_run(&"_find_churches", [])
	_run(&"_find_jana_bozego", [])
	_run(&"_find_benona", [])
	# The University Library (2026-10-31): a model instead of a skin.
	_run(&"_find_buw", [])
	_run(&"_find_dziennikarstwa", [])
	_run(&"_find_artes_liberales", [])
	_run(&"_find_helvetia", [])
	_run(&"_find_uw_teaching_buildings", [])
	# The Copernicus Science Centre and its planetarium (2026-11-01): a model instead of a skin.
	_run(&"_find_kopernik", [])
	_run(&"_find_krakowskie", [])
	_run(&"_find_kp_asp", [])
	_run(&"_find_mariensztat", [])
	# F's ask (2026-11-01): the Old Town hotels, as fronts on the tenements.
	_run(&"_find_hotels", [])
	_run(&"_find_ujazdowski", [])
	_run(&"_find_polskie_radio", [])
	_run(&"_find_dom_poselski", [])
	_run(&"_find_stary_dom_poselski", [])
	_run(&"_find_rembielinskiego", [])
	_run(&"_find_willa_raua", [])
	_run(&"_find_dziewulskich", [])
	_run(&"_find_pod_karczochem", [])
	_run(&"_find_ambasada_wegier", [])
	_run(&"_find_leszczynskich", [])
	_run(&"_find_szelechowa", [])
	_run(&"_find_wielopolskich", [])
	_run(&"_find_ministerstwo_sprawiedliwosci", [])
	_run(&"_find_witos", [])
	_run(&"_find_approach_monuments", [])
	_run(&"_find_pomnik_kosciuszki", [])
	_run(&"_find_kopernika_mysia_memorials", [])
	_run(&"_find_pomnik_ak", [])
	_run(&"_find_kancelaria_senatu", [])
	_run(&"_find_wolf_nullo", [])
	_run(&"_find_karskich", [])
	_run(&"_find_lindelfelda", [])
	# F's ask (2026-11-01): Norblin, Browary Warszawskie, Hala Koszyki, Elektrownia Powiśle.
	_run(&"_find_norblin", [])
	_run(&"_find_works", [])
	# F's ask (2026-11-02, CITY_INVENTORY #21): the Warsaw Rising Museum, from the Mac's photos.
	_run(&"_find_mpw", [])
	# The Ministry of Finance replaces the OSM building and its LoD2 shell.
	_run(&"_find_mf", [])
	# Świętokrzyska's big three (2026-11-03, the Mac photo reports): PAST-a, a model instead of
	# the mapped block (Poczta Główna is a kept skin, SKINS).
	_run(&"_find_pasta", [])
	# Powiśle, street by street: Ostrogski Castle, Tamka 41.
	_run(&"_find_ostrogski", [])
	_add_site("motel_one", [_landmark("Motel One Warsaw-Chopin")])
	# Wybrzeże Kościuszkowskie's blocks across Skwer Cubryny (2026-12-10, the Pawilon reel).
	_run(&"_find_wk_blocks", [])
	_run(&"_find_bulwar_stone", [])
	_run(&"_find_bulwar_kopernik", [])
	_run(&"_find_bulwar_plac", [])
	_run(&"_find_wk_back", [])
	_run(&"_find_foksal_palace_and_library", [])
	# The Powiśle parish church (2026-11-01): a model instead of the mapped box.
	_run(&"_find_teresy", [])
	# The Powiśle boulevards (2026-11-01): the riverside Syrenka, the water station, the Kaskada.
	_run(&"_find_bulwary", [])
	# Praga (2026-11-02, the Mac's photo reports): St Florian's cathedral and Bazar Różyckiego.
	_run(&"_find_florian", [])
	_run(&"_find_bazylika_nsj", [])
	_run(&"_find_bazar", [])
	_run(&"_find_koneser_works", [])
	_run(&"_find_targowa33a", [])
	_run(&"_find_rainbow_center", [])
	_run(&"_find_pod_sowami", [])
	_run(&"_find_manufaktura_praska", [])
	_run(&"_find_na_okrzei", [])
	_run(&"_find_praga_row221", [])
	_run(&"_find_prokuratura_praga", [_landmark(INFO["prokuratura_praga"][0])])
	_run(&"_find_kamienica_rozyckiego", [_landmark(INFO["kamienica_rozyckiego"][0])])
	_run(&"_find_fort_legionow", [])
	_add_site("zoo_sloniarnia", [_landmark("Słoniarnia")])
	_add_site("zoo_ptaszarnia", [_landmark("Ptaszarnia")])
	_add_site("zoo_malpy", [_landmark("Małpy człekokształtne")])
	_add_site("zoo_akwarium", [_landmark("Akwarium")])
	_add_site("zoo_zabinscy", [_landmark("Willa Antoniny i Jana Żabińskich")])
	_run(&"_find_port_praski", [])
	_add_site("pracownia_sztuk", [_landmark("Pracownia Sztuk Plastycznych")])
	_add_site("usc_praga", [_landmark("Urząd Stanu Cywilnego Warszawa Praga-Północ")])
	_run(&"_find_teatr_narodowy", [])
	_add_site("sobor_magdaleny", [_landmark("Cerkiew metropolitalna Świętej Równej Apostołom Marii Magdaleny")])
	_run(&"_find_kosciuszkowcy", [])
	_run(&"_find_filtry", [])
	# Kamienica Pod Gigantami (F, 2026-11-06): LoD2's mass in its stone, the front is ours.
	_add_site("gigantami", [_pts(GG_OUTLINE)])
	if not sites.is_empty() and sites[-1]["key"] == "gigantami":
		sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": GG_STONE, "roof": Color("#6c6a66")}
	# Szpitalna 5 (F's photos, 2026-11-06): LoD2's mass in its plaster, both street fronts are ours.
	_add_site("szpitalna5", [_pts(SZ_OUTLINE)])
	if not sites.is_empty() and sites[-1]["key"] == "szpitalna5":
		sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": SZ_WALL, "roof": Color("#6c6a66")}
	# Kamienica Wedla (F's photos, 2026-11-06): LoD2's mass, both fronts and the corner are ours.
	_add_site("wedel", [_pts(WD_OUTLINE)])
	if not sites.is_empty() and sites[-1]["key"] == "wedel":
		sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": WD_WHITE, "roof": WD_ZINC}
	# Kamienica Ławrynowicza (F's photos, 2026-11-06): LoD2's mass in its brick, the front is ours.
	_add_site("lawrynowicz", [_pts(LW_OUTLINE)])
	if not sites.is_empty() and sites[-1]["key"] == "lawrynowicz":
		sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": LW_BRICK, "roof": Color("#6c6a66")}
	# The Sisters of Charity on Tamka (F's photos, 2026-11-15): LoD2's mass in white plaster and green
	# copper, the turret is ours.
	var szt := _outline_at(SZT_AT)
	if szt.size() >= 3:
		_add_site("szarytki", [szt])
		if not sites.is_empty() and sites[-1]["key"] == "szarytki":
			sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": SZT_WALL, "roof": SZT_ROOF, "steep": 0.3}
	# The Adventist church on Foksal 8 (F's photos, 2026-11-15): LoD2's mass in its yellow plaster, the
	# gate, the balconies and the name band are ours.
	var adw := _outline_at(ADW_AT)
	if adw.size() >= 3:
		_add_site("adwentysci", [adw])
		if not sites.is_empty() and sites[-1]["key"] == "adwentysci":
			sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": ADW_WALL, "roof": ADW_ROOF}
	# The Elizabethan sisters' provincial house behind Piekarska (LoD2 only, no photo, 2026-11-15):
	# LoD2's mass in default Old Town plaster and tiles; the rounded east end is ours.
	var elz := _outline_at(ELZ_AT)
	if elz.size() >= 3:
		_add_site("elzbietanki", [elz])
		if not sites.is_empty() and sites[-1]["key"] == "elzbietanki":
			sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": ELZ_WALL, "roof": ELZ_ROOF}
	# The rest of St Faustina's convent on Żytnia (2026-11-15): LoD2's mass of three buildings in the
	# shrine's white plaster and grey roofs.
	var fkl: Array = []
	for at: Vector2 in FKL_AT:
		fkl.append(_outline_at(at))
	_add_site("faustyna_klasztor", fkl)
	if not sites.is_empty() and sites[-1]["key"] == "faustyna_klasztor":
		sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": FKL_WALL, "roof": FKL_ROOF}
	# The Sisters of Charity's two houses by Zaułek Ku Szarytkom (LoD2 only, no photo, 2026-11-15):
	# LoD2's mass in the convent's white plaster and green copper. Provisional.
	var szz: Array = []
	for at: Vector2 in SZZ_AT:
		szz.append(_outline_at(at))
	_add_site("szarytki_zaulek", szz)
	if not sites.is_empty() and sites[-1]["key"] == "szarytki_zaulek":
		sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": SZT_WALL, "roof": SZT_ROOF, "steep": 0.3}
	# St Barbara's parish house on Świętej Barbary (2026-11-15): LoD2's mass in its yellow plaster.
	var dpb := _outline_at(DPB_AT)
	if dpb.size() >= 3:
		_add_site("dom_parafialny_barbara", [dpb])
		if not sites.is_empty() and sites[-1]["key"] == "dom_parafialny_barbara":
			sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": DPB_WALL, "roof": DPB_ROOF}
	# The presbytery by Our Lady of Victory (2026-11-15): its mass in cream plaster.
	var pzw := _outline_at(PZW_AT)
	if pzw.size() >= 3:
		_add_site("plebania_zwycieskiej", [pzw])
		if not sites.is_empty() and sites[-1]["key"] == "plebania_zwycieskiej":
			sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": PZW_WALL, "roof": PZW_ROOF}
	# The Pallottines' presbytery on Skaryszewska (2026-11-15): its mass in the parish wings' plaster.
	var ppl := _outline_at(PPL_AT)
	if ppl.size() >= 3:
		_add_site("plebania_pallotynow", [ppl])
		if not sites.is_empty() and sites[-1]["key"] == "plebania_pallotynow":
			sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": PPL_WALL, "roof": PPL_ROOF}
	# The Pallottines' house behind Christ the King on Skaryszewska (2026-11-15): its mass in the parish wings' plaster.
	var pdm := _outline_at(PDM_AT)
	if pdm.size() >= 3:
		_add_site("pallotyni_dom", [pdm])
		if not sites.is_empty() and sites[-1]["key"] == "pallotyni_dom":
			sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": PDM_WALL, "roof": PDM_ROOF}
	# Our Lady of Częstochowa's parish house on Zagórna (2026-11-15): its mass in the church's grey render.
	var pzg := _outline_at(PZG_AT)
	if pzg.size() >= 3:
		_add_site("plebania_zagorna", [pzg])
		if not sites.is_empty() and sites[-1]["key"] == "plebania_zagorna":
			sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": PZG_WALL, "roof": PZG_ROOF}
	# The low house east of the Family of Mary sisters' convent on Żytnia (2026-11-15): its mass in the convent's plaster.
	var rmp := _outline_at(RMP_AT)
	if rmp.size() >= 3:
		_add_site("rodziny_maryi_pawilon", [rmp])
		if not sites.is_empty() and sites[-1]["key"] == "rodziny_maryi_pawilon":
			sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": RMP_WALL, "roof": RMP_ROOF}
	# The presbytery of the Nativity church on Leszno (2026-11-15): its mass in the neighbour's colours, provisional.
	var pls := _outline_at(PLS_AT)
	if pls.size() >= 3:
		_add_site("plebania_leszno", [pls])
		if not sites.is_empty() and sites[-1]["key"] == "plebania_leszno":
			sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": PLS_WALL, "roof": PLS_ROOF}
	# The back wing of the Missionaries' house by Holy Cross (2026-11-15): its mass in the neighbour's colours, provisional.
	var mst := _outline_at(MST_AT)
	if mst.size() >= 3:
		_add_site("misjonarze_tyl", [mst])
		if not sites.is_empty() and sites[-1]["key"] == "misjonarze_tyl":
			sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": MST_WALL, "roof": MST_ROOF}
	# Holy Trinity parish's house on Solec (2026-11-15): its mass in the neighbour's colours, provisional.
	var sld := _outline_at(SLD_AT)
	if sld.size() >= 3:
		_add_site("solec_dom", [sld])
		if not sites.is_empty() and sites[-1]["key"] == "solec_dom":
			sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": SLD_WALL, "roof": SLD_ROOF}
	# F (2026-11-24): Mirek's tuning workshop, since 2026-12-22 on the empty plot on Emilii Plater (garage.gd's place).
	_run(&"_find_warsztat_mirka", [])
	# Rezydencja Opera, Niecała 7 (F, 2026-11-26): a whole model over the mapped outline, with a card.
	_run(&"_find_niecala7", [])
	_run(&"_find_wierzbowa_ratusz", [])
	_run(&"_find_unique", [])
	_run(&"_find_the_form", [])
	# Row 44 has cards. Its site indices must still match the picking IDs.
	_run(&"_find_okrzei44", [])
	_run(&"_find_south_centre_offices", [])
	_run(&"_find_south_centre_institutions", [])
	_run(&"_find_skorupki_and_zurawia", [])
	_run(&"_find_nobu_and_sww", [])
	_run(&"_find_ibis_hotels", [])
	_add_site("mercure_grand", [_landmark("Mercure Warszawa Grand")])
	_add_site("mercure_centrum", [_landmark("Mercure Warszawa Centrum")])
	var bagienski := _landmark("Kamienica Bagieńskiego")
	if bagienski.size() >= 3:
		_add_site("bagienski", [bagienski])
		sites[-1]["replaces_photo_front"] = "b12654"
	_run(&"_find_tvp_powstancow", [])
	_run(&"_find_nsa", [])
	_run(&"_find_polna_sites", [])
	_run(&"_find_koszykowa_oczki_buildings", [])
	# Row 206: the medical buildings are separate from the retained Oczki street block.
	_run(&"_find_swedecenter", [])
	_run(&"_find_collegium_anatomicum", [])
	_run(&"_find_park_avenue", [])
	_run(&"_find_nowowiejska", [])
	_run(&"_find_dabrowskiego_czackiego", [])
	_run(&"_find_dziekanka_row", [])
	_run(&"_find_bialy_palacyk", [])
	_run(&"_find_rezydencja_orlowicza", [])
	_run(&"_find_wola_city_hotels", [])
	_run(&"_find_atrium_offices", [])
	_add_site("holiday_inn", [_landmark("Holiday Inn Warszawa City Centre")])
	_add_site("wise_point", [_landmark("Wise Point")])
	_add_site("life_building", [_landmark("Life Building")])
	_run(&"_find_royal_route_houses", [])
	_run(&"_find_wola_tenements_and_home", [])
	_run(&"_find_prima_court", [])
	_run(&"_find_telekom_sites", [])
	_run(&"_find_dom_katolicki_roma", [])
	var pasaz_saski := _landmark("Pasaż Saski")
	if pasaz_saski.size() >= 3:
		_add_site("pasaz_saski", [pasaz_saski])
	_run(&"_find_saski_park", [])
	_run(&"_find_graniczna", [])
	_run(&"_find_dom_dziennikarza", [])
	_add_site("allegro", [_landmark("Allegro")])
	_add_site("katakumby", [_landmark("Katakumby")])
	var grzybowska_park := _landmark("Grzybowska Park")
	if grzybowska_park.size() >= 3:
		_add_site("grzybowska_park", [grzybowska_park])
	_add_site("mik", [_landmark("Mazowiecki Instytut Kultury")])
	var osnos := _landmark("Kamienica Lejba Osnosa")
	if osnos.size() >= 3:
		# The bent outline's vertex mean and the LoD2 run centre are in the open court.
		_add_site("kamienica_osnosa", [osnos, _square(_centre(osnos), 0.5),
				_square(Vector2(-1840.51, 75.96), 0.5)])
	_run(&"_find_min_nauki", [])
	_run(&"_find_kiersnowska", [])
	# Row 78 whole buildings. The other WSA outline is by Jasna.
	var wsa := _landmark_near("Wojewódzki Sąd Administracyjny", Vector2(-1069, 613), 45.0)
	if wsa.size() >= 3:
		_add_site("wsa", [wsa])
		sites[-1]["replaces_photo_front"] = "b12808"
	_add_site("hoserow", [_landmark("Kamienica Hoserów")])
	_add_site("wcc", [_landmark("Warsaw Corporate Centre")])
	_run(&"_find_solec_ludna", [])
	_run(&"_find_gryfy_indigo_brzozowski", [])
	var mpwik := _landmark("Miejskie Przedsiębiorstwo Wodociągów i Kanalizacji")
	if mpwik.size() >= 3:
		# The headquarters' LoD2 bounds centre falls in the open yard.
		_add_site("mpwik", [mpwik, _square(Vector2(-1966.2, 964.18), 0.5)])
		sites[-1]["replaces_photo_front"] = "b7812"
	# Row 80: the carded models take their named outlines before the quiet sites.
	for entry: Array in [["metropoint", "Metropoint Office"], ["pauza_ochota", "Pauza Ochota"],
			["polityka_bldg", "Polityka"]]:
		var outline := _landmark(entry[1])
		if outline.size() >= 3:
			_add_site(entry[0], [outline])
	# Row 207: register the whole models before the street-block and photo-front pass.
	for key: String in ["astoria", "centrum_jasna", "hotel_mazowiecki"]:
		var outline := _landmark(INFO[key][0])
		if outline.size() < 3:
			continue
		_add_site(key, [outline])
		if key == "centrum_jasna":
			sites[-1]["replaces_photo_front"] = "b11867"
	_run(&"_find_ibis_stare_miasto", [])
	_add_site("warsaw_towers", [_landmark(INFO["warsaw_towers"][0])])
	_run(&"_find_dworzec_gdanski", [_landmark(INFO["dworzec_gdanski"][0])])
	_run(&"_find_wola_offices", [])
	_add_site("kamienica_johna", [_landmark("Kamienica Johna")])
	_add_site("kamienica_prazmowskich", [_landmark("Kamienica Prażmowskich")])
	_run(&"_find_row230", [])
	_run(&"_find_row_231", [])
	_add_site("kamienica_roeslera", [_landmark("Kamienica Roesslera i Hurtiga")])
	_run(&"_find_row_232", [])
	_run(&"_find_row_233", [])
	_run(&"_find_row_234", [])
	_run(&"_find_row_235", [])
	_run(&"_find_row_236", [])
	_run(&"_find_row_237", [])
	_run(&"_find_targowa74", [])
	_run(&"_find_dobra55", [])
	_run(&"_find_florianska", [])
	_run(&"_find_torwar", [])
	_run(&"_find_legia_tennis", [])
	_run(&"_find_uk_embassy", [])
	_run(&"_find_nowowiejska37", [])
	_run(&"_find_kaw", [])
	_run(&"_find_pwt", [])
	_run(&"_find_frascati", [])
	_run(&"_find_padel_blonia", [])
	_run(&"_find_nar_small_sites", [])
	_run(&"_find_zoo_brama", [])
	_run(&"_find_smolna_north", [])
	_run(&"_find_okolnik", [])
	_run(&"_find_mokotowska", [])
	_run(&"_find_the_nest", [])
	_run(&"_find_smolna23", [])
	_run(&"_find_kp_nowy_swiat_69", [])
	# Quiet sites from here: the Traugutta office and the University campus's escarpment wall and furniture.
	_run(&"_find_ratusz_stops", [])
	_run(&"_find_traugutta_block", [])
	_run(&"_find_uw_kampus_quiet", [])
	_run(&"_find_wierzbowa_houses", [])
	_run(&"_find_dom_schichta", [])
	_run(&"_find_karowa_yard", [])
	_run(&"_find_polonia_trybuna", [])
	_run(&"_find_desa_unicum", [])
	# The formal garden before Pałac Krasińskich (F's photos, 2026-11-06).
	if _landmark("Pałac Krasińskich").size() >= 3:
		_o = KRAS
		_a = KRAS_AXIS
		_b = Vector2(-_a.y, _a.x)
		_add_site("krasinski_ogrod", [_rect(0.0, 70.0, 44.0, 56.0)])
		if not sites.is_empty() and sites[-1]["key"] == "krasinski_ogrod":
			sites[-1]["quiet"] = true
	# Aleje Ujazdowskie 47 (F's photos, 2026-11-06): no landmark, LoD2's mass, the front is ours.
	_add_site("ujazdowskie47", [_pts(U47_OUTLINE)])
	if not sites.is_empty() and sites[-1]["key"] == "ujazdowskie47":
		sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": U47_WALL, "roof": Color("#6d6f70")}
		sites[-1]["quiet"] = true
	# Centrum Marszałkowska (F's photos, 2026-11-08): the stepped glass office on the corner.
	_run(&"_find_cmarsz", [])
	_run(&"_find_prozna", [])
	# Scena Relax (F's photos, 2026-11-06): the old cinema with its yellow banner.
	if _landmark("Scena Relax").size() >= 3:
		_add_site("scena_relax", [_landmark("Scena Relax")])
		if not sites.is_empty() and sites[-1]["key"] == "scena_relax":
			sites[-1]["raw"] = _landmark("Scena Relax")
			sites[-1]["ring"] = sites[-1]["raw"]
			sites[-1]["quiet"] = true
	# The Tides (F's photos, 2026-11-06): no landmark card, a full model over the mapped outline.
	_add_site("tides", [_pts(TD_OUTLINE)])
	if not sites.is_empty() and sites[-1]["key"] == "tides":
		sites[-1]["raw"] = _pts(TD_OUTLINE)
		sites[-1]["ring"] = sites[-1]["raw"]
		sites[-1]["quiet"] = true
	_run(&"_find_nowemiasto_churches", [])
	_run(&"_find_stygmatow", [])
	_run(&"_find_palac_sapiehow", [])
	_run(&"_find_pwpw", [])
	_run(&"_find_zabkowska", [])
	_run(&"_find_targowa_east", [])
	_run(&"_find_zabkowska_east", [])
	_run(&"_find_brzeska", [])
	_run(&"_find_praga_north_frontages", [])
	_run(&"_find_n16_streets", [])
	_run(&"_find_jagiellonska", [])
	_run(&"_find_n18_frontages", [])
	_run(&"_find_mdm_houses", [])
	_run(&"_find_zbawiciela_houses", [])
	_run(&"_find_jerozolimskie", [])
	_run(&"_find_nowogrodzka_offices", [])
	# Quiet houses that replace photo fronts: before the fronts they replace.
	_run(&"_find_kp_wessel", [])
	_run(&"_find_niecala_west", [])
	_run(&"_find_canaletta", [])
	_run(&"_find_marsz136", [])
	_run(&"_find_marsz138", [])
	_run(&"_find_marsz140", [])
	_run(&"_find_swieto30", [])
	_run(&"_find_aleje42", [])
	_run(&"_find_krucza51", [])
	_run(&"_find_bracka16", [])
	_run(&"_find_aleje30_32", [])
	_run(&"_find_aleje21_33", [])
	_run(&"_find_aleje11_19", [])
	_run(&"_find_marszalkowska_slabs", [])
	# Houses with street fronts read from F's photos (2026-11-06): game/data/photo_fronts.json.
	_run(&"_find_krzyzy_houses", [])
	# The plain houses of Zachęta and Plac Grzybowski (squares F6 and E7, 2026-12-26).
	_run(&"_find_mazowiecka_houses", [])
	_run(&"_find_malachowskiego_houses", [])
	_run(&"_find_kredytowa_houses", [])
	_run(&"_find_prozna_houses", [])
	_run(&"_find_twarda_houses", [])
	_run(&"_find_radoslawa", [])
	_run(&"_find_slominskiego", [])
	_run(&"_find_central_garden", [])
	_run(&"_find_inflancka", [])
	_run(&"_find_gdanska_small", [])
	_run(&"_find_inflancka_estate", [])
	_run(&"_find_photo_fronts", [])
	# Street blocks with modelled fronts (Nowy Świat, 2026-11-06).
	var tower_uses := {}
	for t: Dictionary in TOWERS:
		if t.has("block"):
			tower_uses[t["block"]] = t["use"]
	_run(&"_find_blocks", [tower_uses])
	_run(&"_find_mirow_quiet", [])
	# Houses the street-fronts pipeline read from photos (2026-12-05): game/data/street_fronts/.
	_run(&"_find_street_fronts", [])
	# This quiet site comes after the existing picking IDs.
	_add_site("galeria_wilenska", [_landmark("Galeria Wileńska")])
	if not sites.is_empty() and sites[-1]["key"] == "galeria_wilenska":
		sites[-1]["quiet"] = true
	_run(&"_find_bonifraterska_10", [])
	_run(&"_find_bonifraterska_west", [])
	_run(&"_find_bonifraterska_east", [])
	_run(&"_find_konwiktorska_association", [])
	_run(&"_find_konwiktorska_4", [])
	_run(&"_find_ratuszowa_targowa_west", [])
	_run(&"_find_bankowy_east", [])
	_run(&"_find_branicki_ns", [])
	_run(&"_find_warecka_hotel", [])
	_run(&"_find_powstancow_pergola", [])
	_run(&"_find_powstancow_pavilion", [])
	_run(&"_find_swietokrzyska14", [])
	_run(&"_find_klopotowskiego_2", [])
	_run(&"_find_europejski_fronts", [])
	_run(&"_find_okrzei_1a", [])
	_run(&"_find_karowa_corner_pavilions", [])
	_run(&"_find_kp_obozna", [])
	# Petrol stations (game/data/fuel_stations.json), quiet: after the existing picking IDs.
	_run(&"_find_fuel", [])
	_run(&"_find_bank_marszalkowska", [])
	_run(&"_find_urzad_miar", [])
	_run(&"_find_femina_corner", [])
	# Append this card after every existing card to preserve their picking IDs.
	_run(&"_find_bar_a_boo", [])
	_run(&"_find_femina_crossing", [])


# --- building -------------------------------------------------------------------------

## KEEP preserves Warsaw Towers' automatic halos while the kit still records its beacon centres.
var _aviation_keep := PackedVector3Array()


## The registered centres eligible for custom halos and suppression of automatic lamps.
func aviation_for_halos() -> PackedVector3Array:
	var points := PackedVector3Array()
	for at in aviation:
		if not _aviation_keep.has(at):
			points.append(at)
	return points


## A part keeps the shared state of its last call (`_run`), so each of the 130 parts held the whole surface of the
## last sector it drew in: 80 MB a sector in December, 150 in January, 10 GB over a whole-city build (2027-01-02).
func _let_go() -> void:
	var done := {}
	for o: Object in _owners.values():
		if done.has(o):
			continue
		done[o] = true
		for n: StringName in [&"st", &"xmas_st", &"_xm_st", &"block_fit"]:
			o.set(n, null)


## `only` (the mesh-quality check, loop 0.1): build just the site with this key.
func build(surface, near := Rect2(), only := "") -> void:
	_let_go()
	st = surface
	# What this build keeps: a sector's own tiles (chunked_surface.gd `only`) when it has them,
	# else `near`; the market skips the parts that reach none of it (jarmark.gd _jm_here).
	_near = near
	var tiles = surface.get("only") if near.has_area() else null
	if tiles is Rect2i and (tiles as Rect2i).has_area():
		var tile: float = ChunkedSurface.TILE
		_near = Rect2(Vector2((tiles as Rect2i).position) * tile, Vector2((tiles as Rect2i).size) * tile)
	pocket_rings.clear()
	fp_openings.clear()
	fp_storeys.clear()
	ad_wall_ground.clear()
	aviation.clear()
	aviation_colours.clear()
	_aviation_keep.clear()
	_pick.resize(map._roof_nx * map._roof_nz * 2)
	_pick.fill(0)
	if only == "kit_sampler":  # the facade kit's test building (facade_kit.gd), not a site: `--solo=kit_sampler`
		_id = 0
		_night = ""
		_night_top = 0.0
		_night_use = Use.LEGACY
		_legacy_night_panes = false
		_night_site = Vector2.INF
		_walls.clear()
		_caps.clear()
		_holes = [] as Array[PackedVector2Array]
		kit_sampler()
		return
	var t0 := Time.get_ticks_msec()
	var built := 0
	for k in sites.size():
		if _run(&"_quit_stop", []):
			return  # the quit fix: the game quits while this sector builds (map_builder.gd `cancel_build`)
		var s: Dictionary = sites[k]
		# Loop 3c: building one sector, only the sites that reach `near` (the sector grown by
		# the split's margin); the builder keeps the triangles that lie in the sector. Every
		# site sets its own frame, ground and material code, so it builds the same alone.
		if near.has_area() and not (s["box"] as Rect2).grow(SITE_REACH).intersects(near):
			continue
		var key: String = s["key"]
		if only != "" and key != only:
			continue
		if era_hides(key):
			continue  # the reel's 1930: today's monuments keep their zones (no lumps) but stand unbuilt
		# Narrow adjoining parcels use the footprint at each pick cell centre.
		# Marking a whole triangle's bounds there could give the next house's card.
		_id = 0 if s.has("pick_rings") else int(s.get("pick_id", 0))
		_r2 = {"site": key}
		_close_low = closes_low_walls(key)
		_low_walls.clear()
		_walls.clear()
		_caps.clear()
		_holes = s.get("courts", [] as Array[PackedVector2Array])
		# What a site's helpers carry from part to part starts afresh with every site, so a site
		# builds the same whatever was built before it (check_sector_order.gd, 2026-11-30): the
		# sunken tops laid (`_sunk_top` clips against them: kept, a sector lost the stadium's Arka
		# cut coping after another sector's build) and the Pawilon Tańca murals' paint depths
		# (`_bbc_poly` counts levels: kept, the murals stood a few millimetres off by build order).
		_sunk_done.clear()
		_bbc_lvl = 0
		_night = ""
		_night_top = 0.0
		_night_use = Use.LEGACY
		_legacy_night_panes = key in ["palace", "zlota44", "warsaw_towers", "asbud"]
		_night_site = (s["box"] as Rect2).get_center()
		_flood = FLOODLIT_SITES.has(key)
		_flood_frac = FLOOD_CREAM
		_flood_top = 0.0
		built += 1
		var xmas := XMAS_SITES.has(key)
		if xmas:
			_xmas_begin()
		match key:
			"bar_a_boo":
				_run(&"_build_bar_a_boo", [s])
			"ratusz_stops":
				_run(&"_build_ratusz_stops", [s])
			"wessel", "kp_saxe", "kp_heyna_row":
				_run(&"_build_kp_wessel", [s])
			_ when s.has("fuel"):
				_run(&"_build_fuel", [s])  # every petrol station: its layout is its row of fuel_stations.json
			"femina_corner":
				_run(&"_build_femina_corner", [s])
			"femina_crossing":
				_run(&"_build_femina_crossing", [s])
			"zaglebie_row":
				_run(&"_build_zaglebie_row", [s])
			"nowolipie17b":
				_run(&"_build_nowolipie17b", [s])
			"palace":
				_run(&"_build_palace", [s])
			"tarasy":
				_run(&"_build_tarasy", [s])
			"rotunda":
				_run(&"_build_rotunda", [s])
			"varso":
				_run(&"_build_varso", [s])
			"varso_place":
				_run(&"_build_varso_place", [s])
			"stadium":
				_run(&"_build_stadium", [s])
			"legia":
				_run(&"_build_legia", [s])
			"strzelnica_legia":
				_run(&"_build_strzelnica_legia", [s])
			"wiselka":
				_run(&"_build_wiselka", [s])
			"polonia_trybuna":
				_run(&"_build_polonia_trybuna", [s])
			"centralna":
				_run(&"_build_centralna", [s])
			"poniatowski":
				_run(&"_build_towers", [s])
			"powisle_towers":
				_run(&"_build_powisle_towers", [s])
			"kruczk_towers":
				_run(&"_build_kruczk_towers", [s])
			"nordic_park":
				_run(&"_build_nordic_park", [s])
			"zygmunt":
				_run(&"_build_zygmunt", [s])
			"gaulle":
				_run(&"_build_gaulle", [s])
			"deski":
				_run(&"_build_deski", [s])
			"plaza_przystan":
				_run(&"_build_plaza_przystan", [s])
			"dom_partii":
				_run(&"_build_dom_partii", [s])
			"nowy_swiat15":
				_run(&"_build_nowy_swiat15", [s])
			"kossakowski":
				_run(&"_build_kossakowski", [s])
			"aleje28":
				_run(&"_build_aleje28", [s])
			"ns4a":
				_run(&"_build_ns4a", [s])
			"wk43":
				_run(&"_build_wk43", [s])
			"eon41":
				_run(&"_build_eon41", [s])
			"asp37":
				_run(&"_build_asp37", [s])
			"rynek":
				_run(&"_build_rynek", [s])
			"syrenka":
				_run(&"_build_syrenka", [s])
			"rynek_dekerta", "rynek_barssa", "rynek_zakrzewski", "rynek_kollataj",\
			"zamkowy_pierzeja", "krakowskie_57_67", "krakowskie_45_55", "kozia_long", "muzeum_karykatury",\
			"kanonia_polnoc", "kanonia_wschod", "jezuicka", "brzozowa_skarpa", "brzozowa_ogrody",\
			"dunaj_waski", "dunaj_szeroki", "nowomiejska_zachod", "nowomiejska_wschod", "krzywe_kolo", "rycerska",\
			"podwale_polnoc", "podwale_srodek", "podwale_dziedziniec", "kapitulna", "senatorska_rog",\
			"piwna_zapiecek", "piwna_dunaj", "piwna_kosciol",\
			"swietojanska_zachod", "swietojanska_zaulek", "swietojanska_jezuici",\
			"kp_row_north", "kp_row_south", "uw_roch", "seminarium", "kp_bednarska_2",\
			"uw_jezyki", "uw_oficyny", "czackiego_biura",\
			"mariensztat_rynek", "mariensztat_ulica", "mariensztat_dobra", "bednarska_gora", "bednarska_dol", "furmanska":
				_run(&"_build_rynek_houses", [s, _owners[&"_mz_face_parts"]])
			"res_sacra_miser":
				_run(&"_build_rynek_houses", [s, _owners[&"_mz_face_parts"]])
				_run(&"_build_np_twin")
			"rynek_swieta":
				_run(&"_build_rynek_swieta", [s])
			"zamkowy_swieta":
				_run(&"_build_zamkowy_swieta", [s])
			"zamkowy":
				_run(&"_build_zamkowy", [s])
			"prymasowski":
				_run(&"_build_prymasowski", [s])
			"jablonowskich":
				_run(&"_build_jablonowskich", [s])
			"biurowiec_sklepienie":
				_run(&"_build_biurowiec_sklepienie", [s])
			"dom_pod_krolami":
				_run(&"_build_dom_pod_krolami", [s])
			"paca", "chodkiewicz", "church_kapucyni", "church_kapucyni_klasztor", "church_bazylianie", "church_cerkiew":
				_run(&"_build_miodowa_zachod", [s])
			"palac_blanka":
				_run(&"_build_palac_blanka", [s])
			"petyskus":
				_run(&"_build_petyskus", [s])
			"reduta_bp":
				_run(&"_build_reduta_bp", [s])
			"puro_hotel":
				_run(&"_build_puro_hotel", [s])
			"biskupow_krakowskich", "branickich", "szaniawski", "mlodziejowski", "senatorska_srebrny":
				_run(&"_build_miodowa_wschod", [s])
			"zus_senatorska":
				_run(&"_build_zus_senatorska", [s])
			"mbpr":
				_run(&"_build_mbpr", [s])
			"resort":
				_run(&"_build_resort", [s])
			"archiwum_agad":
				_run(&"_build_archiwum_agad", [s])
			"arkadia":
				_run(&"_build_arkadia", [s])
			"forest":
				_run(&"_build_forest", [s])
			"prosta32":
				_run(&"_build_prosta32", [s])
			"prosta28":
				_run(&"_build_prosta28", [s])
			"lucka":
				_run(&"_build_lucka", [s])
			"towarowa22":
				_run(&"_build_towarowa22", [s])
			"noho":
				_run(&"_build_noho", [s])
			"stacja_muzeum":
				_run(&"_build_stacja_muzeum", [s])
			"nocny":
				_run(&"_build_nocny", [s])
			"kolejowa":
				_run(&"_build_kolejowa", [s])
			"kolejowa43":
				_run(&"_build_kolejowa43", [s])
			"gbc":
				_run(&"_build_gbc", [s])
			"bridge":
				_run(&"_build_bridge", [s])
			"grzybowska77":
				_run(&"_build_bellona", [s])
			"flaga":
				_run(&"_build_flag", [s])
			"kladka":
				_run(&"_build_kladka", [s])
			"ateneum":
				_run(&"_build_ateneum", [s])
			"lipowa1a":
				_run(&"_build_lipowa1a", [s])
			"solec_residence":
				_run(&"_build_solec_residence", [s])
			"gfk_polonia":
				_run(&"_build_gfk_polonia", [s])
			"wiadukt_markiewicza":
				_run(&"_build_markiewicz", [s])
			"szaja":
				_run(&"_build_szaja", [s])
			"swieto":
				_run(&"_build_swieto", [s])
			"muzeum":
				_run(&"_build_muzeum", [s])
			"europejski":
				_run(&"_build_europejski", [s])
			"departament":
				_run(&"_build_departament", [s])
			"traugutta_block":
				_run(&"_build_traugutta_block", [s])
			"grob":
				_run(&"_build_grob", [s])
			"bruhl_dig":
				_run(&"_build_bruhl_dig", [s])
			"palac_saski":
				_run(&"_build_palac_saski", [])
			"poniatowski_1930":
				_run(&"_build_poniatowski_1930", [])
			"palac_bruhla":
				_run(&"_build_palac_bruhla", [s])
			"krolewska_1930":
				_run(&"_build_krolewska_1930", [s])
			"plac_north_1930":
				_run(&"_build_plac_north_1930", [s])
			"metropolitan":
				_run(&"_build_metropolitan", [s])
			"wiktoria":
				_run(&"_build_wiktoria", [s])
			"metropolsign":
				_run(&"_build_metropol_sign", [s])
			"loretka":
				_run(&"_build_loretka", [s])
			"level26_club":
				_run(&"_build_level26_club", [s])
			"msn":
				_run(&"_build_msn", [s])
			"tr":
				_run(&"_build_tr", [s])
			"nozyce":
				_run(&"_build_nozyce", [s])
			"jarmark":
				_run(&"_build_jarmark", [s])
			"obeliski":
				_run(&"_build_obeliski", [s])
			"dtc":
				_run(&"_build_dtc", [s])
			"trojca":
				_run(&"_build_trojca", [s])
			"zacheta":
				_run(&"_build_zacheta", [s])
			"kamienica_krasinskich":
				_run(&"_build_kamienica_krasinskich", [s])
			"muzeum_etnograficzne":
				_run(&"_build_muzeum_etnograficzne", [s])
			"ministerstwo_rozwoju":
				_run(&"_build_ministerstwo_rozwoju", [s])
			"urzad_miasta":
				_run(&"_build_urzad_miasta", [s])
			"uokik":
				_run(&"_build_uokik", [s])
			"mirowska":
				_run(&"_build_mirowska", [s])
			"gwardii":
				_run(&"_build_gwardii", [s])
			"mirow_market":
				_run(&"_build_mirow_market", [s])
			"mirow_stalls":
				_run(&"_build_mirow_stalls", [s])
			"marszalkowska_111a", "graniczna_4":
				_run(&"_build_mirow_slab", [s])
			"jpii_32":
				_run(&"_build_jpii_32", [s])
			"palac_lubomirskich":
				_run(&"_build_palac_lubomirskich", [s])
			"prezydencki":
				_run(&"_build_prezydencki", [s])
			"bbn":
				_run(&"_build_bbn", [s])
			"plac3krzyzy_crosses":
				_run(&"_build_plac3krzyzy_crosses", [s])
			"nepomuk":
				_run(&"_build_nepomuk", [s])
			"aleksander":
				_run(&"_build_aleksander", [s])
			"barbakan":
				_run(&"_build_barbakan", [s])
			"piano_house":
				_run(&"_build_piano_house", [s])
			"cube_house":
				_run(&"_build_cube_house", [s])
			"hortus":
				_run(&"_build_hortus", [s])
			"moderna":
				_run(&"_build_moderna", [s])
			"flisac":
				_run(&"_build_flisac", [s])
			"znp":
				_run(&"_build_znp", [s])
			"carpathia":
				_run(&"_build_carpathia", [s])
			"bursa_salezjanska":
				_run(&"_build_bursa_salezjanska", [s])
			"pomnik_powstania":
				_run(&"_build_pomnik_powstania", [s])
			"komora_celna":
				_run(&"_build_komora_celna", [s])
			"dluga_red_row":
				_run(&"_build_dluga_red_row", [s])
			"dluga_19":
				_run(&"_build_dluga_19", [s])
			"schillera_4":
				_run(&"_build_schillera_4", [s])
			"miodowa_23":
				_run(&"_build_miodowa_23", [s])
			"miodowa_26":
				_run(&"_build_miodowa_26", [s])
			"dluga_22":
				_run(&"_build_dluga_22", [s])
			"swietojerska_9":
				_run(&"_build_swietojerska_9", [s])
			"krasinski":
				_run(&"_build_krasinski", [s])
			"sad_najwyzszy":
				_run(&"_build_sad_najwyzszy", [s])
			"moliera2", "trebacka4", "kozia_yard", "trebacka_biuro", "moliera_yard":
				_run(&"_build_moliera_sites", [s])
			"teatr_narodowy":
				_mark_zone(s)
				_run(&"_build_teatr_narodowy", [s])
			"wierzbowa_ratusz":
				_run(&"_build_wierzbowa_ratusz", [s])
			"fredry6":
				_run(&"_build_fredry6", [s])
			"niecala_blok":
				_run(&"_build_niecala_blok", [s])
			"ratusz_biuro":
				_run(&"_build_ratusz_biuro", [s])
			"zbawiciela":
				_run(&"_build_zbawiciela", [s])
			"aleje42":
				_id = 0  # not tappable
				_run(&"_build_aleje42", [s])
			"krucza51":
				_id = 0  # not tappable
				_run(&"_build_krucza51", [s])
			"bracka16":
				_id = 0  # not tappable
				_run(&"_build_bracka16", [s])
			"aleje30_32":
				_id = 0  # not tappable
				_run(&"_build_aleje30_32", [s])
			"aleje21_33":
				_id = 0  # not tappable
				_run(&"_build_aleje21_33", [s])
			"aleje11_19":
				_id = 0  # not tappable
				_run(&"_build_aleje11_19", [s])
			"zbawiciela_plac":
				_run(&"_build_zbawiciela_plac", [s])
			"buw":
				_run(&"_build_buw", [s])
			"dziennikarstwa":
				_run(&"_build_dziennikarstwa", [s])
			"artes_liberales":
				_run(&"_build_artes_liberales", [s])
			"helvetia":
				_run(&"_build_helvetia", [s])
			"kopernik":
				_run(&"_build_kopernik", [s])
			"norblin":
				_run(&"_build_norblin", [s])
			"browary":
				_run(&"_build_browary", [s])
			"koszyki":
				_run(&"_build_koszyki", [s])
			"szkola_biznesu":
				_run(&"_build_szkola_biznesu", [s])
			"kancelaria_wum":
				_run(&"_build_kancelaria_wum", [s])
			"klinika_dermatologiczna":
				_run(&"_build_klinika_dermatologiczna", [s])
			"torwar":
				_run(&"_build_torwar", [s])
			"legia_tennis":
				_run(&"_build_legia_tennis", [s])
			"uk_embassy":
				_run(&"_build_uk_embassy", [s])
			"torwar2":
				_run(&"_build_torwar2", [s])
			"desa_unicum":
				_run(&"_build_desa_unicum", [])
			"ibis_styles":
				_run(&"_build_ibis_styles", [s])
			"ibis_budget":
				_run(&"_build_ibis_budget", [s])
			"mercure_grand":
				_run(&"_build_mercure_grand", [s])
			"mercure_centrum":
				_run(&"_build_mercure_centrum", [s])
			"sad_okregowy":
				_run(&"_build_sad_okregowy", [s])
			"nbp":
				_run(&"_build_nbp", [s])  # the whole branch (SKINS entry with `model`: it replaces LoD2)
			"nbp_centrala":
				_run(&"_build_nbp_centrala", [s])
			"ethos":
				_run(&"_build_ethos", [s])
			"nautilus":
				_run(&"_build_nautilus", [s])
			"min_aktywow":
				_run(&"_build_min_aktywow", [s])
			"min_funduszy":
				_run(&"_build_min_funduszy", [s])
			"cyfryzacja":
				_run(&"_build_cyfryzacja", [s])
			"nik":
				_run(&"_build_nik", [s])
			"city_gate":
				_run(&"_build_city_gate", [s])
			"meridian":
				_run(&"_build_meridian", [s])
			"proximo1", "proximo2":
				_run(&"_build_proximo", [s])
			"towarowa25a":
				_run(&"_build_towarowa25a", [s])
			"towarowa25":
				_run(&"_build_towarowa25", [s])
			"wronia31":
				_run(&"_build_wronia31", [s])
			"europejski_fronts":
				_run(&"_build_europejski_fronts", [s])
			"kaskada_biuro":
				_run(&"_build_kaskada", [s])
			"jp2_13":
				_run(&"_build_jp2_13", [s])
			"oxygen":
				_run(&"_build_oxygen", [s])
			"crown_square":
				_run(&"_build_crown_square", [s])
			"crown_tower":
				_run(&"_build_crown_tower", [s])
			"crown_point":
				_run(&"_build_crown_point", [s])
			"wola_center":
				_run(&"_build_wola_center", [s])
			"sienna_center":
				_run(&"_build_sienna_center", [s])
			"klif":
				_run(&"_build_klif", [s])
			"feniks":
				_run(&"_build_feniks", [s])
			"jer85":
				_run(&"_build_jer85", [s])
			"jer87":
				_run(&"_build_jer87", [s])
			"jer91":
				_run(&"_build_jer91", [s])
			"kemal":
				_run(&"_build_kemal", [s])
			"prosta_office":
				_run(&"_build_prosta_office", [s])
			"astoria":
				_run(&"_build_astoria", [s])
			"centrum_jasna":
				_run(&"_build_centrum_jasna", [s])
			"hotel_mazowiecki":
				_run(&"_build_hotel_mazowiecki", [s])
			"opera_kameralna":
				_run(&"_build_opera_kameralna", [s])
			"central_point":
				_run(&"_build_central_point", [s])
			"igrek":
				_run(&"_build_igrek", [s])
			"kam_brenkina":
				_run(&"_build_kam_brenkina", [s])
			"kam_trachtenberga":
				_run(&"_build_kam_trachtenberga", [s])
			"jp2_wschod":
				_run(&"_build_jp2_wschod", [s])
			"swedecenter":
				_run(&"_build_swedecenter", [s])
			"collegium_anatomicum":
				_run(&"_build_collegium_anatomicum", [s])
			"park_avenue":
				_run(&"_build_park_avenue", [s])
			"warsaw_towers":
				var first_beacon := aviation.size()
				_run(&"_build_warsaw_towers", [])
				_aviation_keep = aviation.slice(first_beacon)
			"dworzec_gdanski":
				_run(&"_build_dworzec_gdanski", [s, String(INFO[key][0]).split(" ", true, 1)[1].to_upper()])
			"stygmatow":
				_run(&"_build_stygmatow", [s])
			"palac_sapiehow":
				_run(&"_build_palac_sapiehow", [s])
			"klopotowskiego_2":
				_id = 0
				_run(&"_build_klopotowskiego_2", [s])
			"okrzei_1a":
				_id = 0
				_run(&"_build_okrzei_1a", [s])
			"powstancow_pavilion":
				_id = 0
				_run(&"_build_powstancow_pavilion", [s])
			"swietokrzyska14":
				_id = 0
				_run(&"_build_swietokrzyska14", [s])
			"powstancow_pergola":
				_id = 0
				_run(&"_build_powstancow_pergola", [s])
			"karowa_corner_pavilions":
				_id = 0
				_run(&"_build_karowa_corner_pavilions", [s])
			"warecka_hotel":
				_id = 0
				_run(&"_build_warecka_hotel", [s])
			"kp_obozna":
				_run(&"_build_kp_obozna", [s])
			"kp_sewerynow_tall":
				_run(&"_build_kp_sewerynow_tall", [s])
			"bonifraterska_10":
				_id = 0
				_run(&"_build_bonifraterska_10", [s])
			"bonifraterska_13":
				_id = 0
				_run(&"_build_bonifraterska_13", [s])
			"bonifraterska_15":
				_id = 0
				_run(&"_build_bonifraterska_15", [s])
			"bonifraterska_10b", "bonifraterska_16":
				_id = 0
				_run(&"_build_bonifraterska_east", [s])
			"konwiktorska_4":
				_id = 0
				_run(&"_build_konwiktorska_4", [s])
			"konwiktorska_7":
				_id = 0
				_run(&"_build_konwiktorska_7", [s])
			"konwiktorska_9":
				_id = 0
				_run(&"_build_konwiktorska_9", [s])
			"jana_bozego":
				_run(&"_build_jana_bozego", [s])
			"benona":
				_run(&"_build_benona", [s])
			"m11":
				_run(&"_build_m11", [s])
			"targowa74":
				_run(&"_build_targowa74", [s])
			"dobra55":
				_run(&"_build_dobra55", [s])
			"nowowiejska":
				_run(&"_build_nowowiejska", [s])
			"kaw":
				_run(&"_build_kaw", [s])
			"pwt":
				_run(&"_build_pwt", [s])
			"m12":
				_run(&"_build_m12", [s])
			"m13":
				_run(&"_build_m13", [s])
			"m14":
				_run(&"_build_m14", [s])
			"m15":
				_run(&"_build_m15", [s])
			"m16", "m17", "m18", "m19", "m20":
				_run(&"_build_row_233", [s])
			"m21", "m22", "m23", "m24", "m25":
				_run(&"_build_row_234", [s])
			"m26":
				_run(&"_build_m26", [s])
			"m28":
				_run(&"_build_m28", [s])
			"m29":
				_run(&"_build_m29", [s])
			"m30":
				_run(&"_build_m30", [s])
			"m31":
				_run(&"_build_m31", [s])
			"m32":
				_run(&"_build_m32", [s])
			"m33":
				_run(&"_build_m33", [s])
			"m34":
				_run(&"_build_m34", [s])
			"m35":
				_run(&"_build_m35", [s])
			"m37":
				_run(&"_build_m37", [s])
			"m38":
				_run(&"_build_m38", [s])
			"m39":
				_run(&"_build_m39", [s])
			"m40":
				_run(&"_build_m40", [s])
			"zegar":
				_run(&"_build_zegar", [s])
			"sanepid":
				_run(&"_build_sanepid", [s])
			"kai":
				_run(&"_build_kai", [s])
			"m1":
				_run(&"_build_m1", [s])
			"m2":
				_run(&"_build_m2", [s])
			"m3":
				_run(&"_build_m3", [s])
			"m4":
				_run(&"_build_m4", [s])
			"m5":
				_run(&"_build_m5", [s])
			"m6", "m8", "m9", "m10":
				_run(&"_build_row_231", [s, only.is_empty()])
			"pod_strzelcem":
				_run(&"_build_pod_strzelcem", [s])
			"instytut_pileckiego":
				_run(&"_build_instytut_pileckiego", [s])
			"concept_tower":
				_run(&"_build_concept_tower", [s])
			"kolmex_prime":
				_run(&"_build_kolmex_prime", [s])
			"moxy_city":
				_run(&"_build_moxy_city", [s])
			"ibis_styles_city":
				_run(&"_build_ibis_styles_city", [s])
			"krongold":
				_run(&"_build_krongold", [s])
			"boduen":
				_run(&"_build_boduen", [s])
			"rostkowski":
				_run(&"_build_rostkowski", [s])
			"prima_court":
				_run(&"_build_prima_court", [s])
			"wsa":
				_run(&"_build_wsa", [s])
			"hoserow":
				_run(&"_build_hoserow", [s])
			"wcc":
				_run(&"_build_wcc", [s])
			"przezdziecki":
				_run(&"_build_przezdziecki", [s])
			"bibl_krasinskich":
				_run(&"_build_bibl_krasinskich", [s])
			"metropoint":
				_run(&"_build_metropoint", [s])
			"mpwik":
				_run(&"_build_mpwik", [s])
			"pauza_ochota":
				_run(&"_build_pauza_ochota", [s])
			"polityka_bldg":
				_run(&"_build_polityka_bldg", [s])
			"pwpw":
				_run(&"_build_pwpw", [s])
			"vizja_park":
				_run(&"_build_vizja_park", [s])
			"mokotowska_square":
				_run(&"_build_mokotowska_square", [s])
			"stratos":
				_run(&"_build_stratos", [s])
			"norway_house":
				_run(&"_build_norway_house", [s])
			"impan":
				_run(&"_build_impan", [s])
			"wydzial_pedagogiczny":
				_run(&"_build_wydzial_pedagogiczny", [s])
			"biblioteka_publiczna_sc":
				_run(&"_build_biblioteka_publiczna_sc", [s])
			"bfg":
				_run(&"_build_bfg", [s])
			"dsp":
				_run(&"_build_dsp", [s])
			"rpo":
				_run(&"_build_rpo", [s])
			"radziwillowa":
				_run(&"_build_radziwillowa", [s])
			"sad_rejonowy_ogrodowa":
				_run(&"_build_sad_rejonowy_ogrodowa", [s])
			"nobu_hotel":
				_run(&"_build_nobu_hotel", [s])
			"sww":
				_run(&"_build_sww", [s])
			"teppera_duckerta":
				_run(&"_build_teppera_duckerta", [s])
			"villa_bogoria":
				_run(&"_build_villa_bogoria", [s])
			"bagienski":
				_run(&"_build_bagienski", [s])
			"tvp_powstancow":
				_mark_zone({"box": s["box"], "zone": _run(&"_build_tvp_powstancow", [s])})
			"nsa":
				_run(&"_build_nsa", [s])
			"ambasada_wloch":
				_run(&"_build_ambasada_wloch", [s])
			"brain_embassy":
				_run(&"_build_brain_embassy", [s])
			"dom_technika":
				_run(&"_build_dom_technika", [s])
			"nowa_dziekanka":
				_run(&"_build_nowa_dziekanka", [s])
			"dziekanka":
				_run(&"_build_dziekanka", [s])
			"departament_mecenatu":
				_run(&"_build_departament_mecenatu", [s])
			"bialy_palacyk":
				_run(&"_build_bialy_palacyk", [s])
			"rezydencja_orlowicza":
				_run(&"_build_rezydencja_orlowicza", [s])
			"urzad_telekom":
				_run(&"_build_urzad_telekom", [s])
			"cst":
				_run(&"_build_cst", [s])
			"dom_katolicki_roma":
				_run(&"_build_dom_katolicki_roma", [s])
			"pasaz_saski":
				_run(&"_build_pasaz_saski", [s])
			"saski_park":
				_run(&"_build_saski_park", [s])
			"dom_dziennikarza":
				_run(&"_build_dom_dziennikarza", [s])
			"allegro":
				_run(&"_build_allegro", [s])
			"katakumby":
				_run(&"_build_katakumby", [s])
			"graniczna_a":
				_run(&"_build_graniczna_a", [s])
			"graniczna_b":
				_run(&"_build_graniczna_b", [s])
			"grzybowska_park":
				_run(&"_build_grzybowska_park", [s])
			"mik":
				_run(&"_build_mik", [s])
			"kamienica_osnosa":
				_run(&"_build_kamienica_osnosa", [s])
			"min_nauki":
				_run(&"_build_min_nauki", [s])
			"kiersnowska":
				_run(&"_build_kiersnowska", [s])
			"atrium2":
				_run(&"_build_atrium2", [s])
			"atrium_centrum":
				_run(&"_build_atrium_centrum", [s])
			"atrium_plaza":
				_run(&"_build_atrium_plaza", [s])
			"deloitte_house":
				_run(&"_build_deloitte_house", [s])
			"holiday_inn":
				_run(&"_build_holiday_inn", [s])
			"wise_point":
				_run(&"_build_wise_point", [s])
			"life_building":
				_run(&"_build_life_building", [s])
			"mlt_west":
				_run(&"_build_mlt_west", [s])
			"pereca":
				_run(&"_build_pereca", [s])
			"v_tower":
				_run(&"_build_v_tower", [s])
			"mostowski":
				_run(&"_build_mostowski", [s])
			"radisson_coll":
				_run(&"_build_radisson_coll", [s])
			"atelier":
				_run(&"_build_atelier", [s])
			"hotel_saski":
				_run(&"_build_hotel_saski", [s])
			"palac_blekitny":
				_run(&"_build_palac_blekitny", [s])
			"muzeum_niepodleglosci":
				_run(&"_build_muzeum_niepodleglosci", [s])
			"dom_chlopa":
				_run(&"_build_dom_chlopa", [s])  # over its street block: the wavy roof edge and the signs
			"batalion_kilinski":
				_run(&"_build_batalion_kilinski", [s])  # the battalion's monument on Plac Powstańców Warszawy
			"pomnik_ak":
				_run(&"_build_pomnik_ak", [])
			"zyletkowiec":
				_run(&"_build_zyletkowiec", [s])  # over its street block: the fins, the piers, the roof lid
			"elektrownia":
				_run(&"_build_elektrownia", [s])
			"rotunda_dynasy":
				_run(&"_build_rotunda_dynasy", [s])
			"mpw":
				_run(&"_build_mpw", [s])
			"mf":
				_run(&"_build_mf", [s])
			"poczta":
				_mark_zone(s)  # the mass stays LoD2's, in its skin; the front, the dome and the hall's glass are ours
				_run(&"_build_poczta", [s])
			"politechnika":
				_mark_zone(s)  # the mass stays LoD2's, in its skin; the rounded front pavilion is ours
				_run(&"_build_politechnika", [s])
			"gmach_chemii":
				_run(&"_build_gmach_chemii", [s])
			"pw_elektrotechniki":
				_run(&"_build_pw_elektrotechniki", [s])
			"pw_fizyki":
				_run(&"_build_pw_fizyki", [s])
			"nowa_kreslarnia":
				_run(&"_build_nowa_kreslarnia", [s])
			"pw_mechaniki":
				_run(&"_build_pw_mechaniki", [s])
			"pw_lotniczy":
				_run(&"_build_pw_lotniczy", [s])
			"pw_nowy_lotniczy":
				_run(&"_build_pw_nowy_lotniczy", [s])
			"pw_aerodynamiki":
				_run(&"_build_pw_aerodynamiki", [s])
			"itc":
				_run(&"_build_itc", [s])
			"pw_elektroniki":
				_run(&"_build_pw_elektroniki", [s])
			"itb":
				_run(&"_build_itb", [s])
			"stolowka_pw":
				_run(&"_build_stolowka_pw", [s])
			"bazar_polna":
				_run(&"_build_bazar_polna", [s])
			"polna_corner":
				_run(&"_build_polna_corner", [s])
			"architektura":
				_run(&"_build_architektura", [s])
			"inz_srodowiska":
				_run(&"_build_inz_srodowiska", [s])
			"pasta":
				_run(&"_build_pasta", [s])
			"teatr":
				_run(&"_build_teatr", [s])
			"plac_zamkowy_north":
				_run(&"_build_plac_zamkowy_north", [s])
			"zamek":
				_mark_zone(s)  # the mass stays LoD2's, in its skin; the towers' helms, the Vistula front, the plinth are ours
				_run(&"_build_zamek", [s])
			"palac_pod_blacha":
				_run(&"_build_palac_pod_blacha", [s])
			"biblioteka_krolewska":
				_run(&"_build_biblioteka_krolewska", [s])
			"ratusz":
				_mark_zone(s)
				_run(&"_build_ratusz", [s])
			"wojewodzki":
				_mark_zone(s)
				_run(&"_build_wojewodzki", [s])
			"gielda":
				_mark_zone(s)
				_run(&"_build_gielda", [s])
			"mniszchow":
				_run(&"_build_mniszchow", [s])
			"urzad_miar":
				_run(&"_build_urzad_miar", [s])
			"bankowy_east":
				_run(&"_build_bankowy_east", [s])
			"bank_marszalkowska":
				_run(&"_build_bank_marszalkowska", [s])
			"filharmonia":
				_mark_zone(s)  # the mass stays LoD2's, in its skin; the Jasna front is ours
				_run(&"_build_filharmonia", [s])
			"teatr_polski":
				_mark_zone(s)  # the mass stays LoD2's, in its skin; the Karasia front is ours
				_run(&"_build_teatr_polski", [s])
			"arkady":
				_run(&"_build_arkady", [s])
			"sw_krzyz":
				_run(&"_build_krzyz", [s])  # the whole church (SKINS entry with `model`: it replaces LoD2)
			"wszystkich":
				_run(&"_build_wszystkich", [s])  # the whole church (SKINS entry with `model`: it replaces LoD2)
			"archikatedra":
				_mark_zone(s)  # the nave stays LoD2's, in its brick; the stepped-gable front is ours
				_run(&"_build_archikatedra", [s])
			"jezuici":
				_run(&"_build_jezuici", [s])  # the whole church (SKINS entry with `model`: it replaces LoD2)
			"kazimierz_sakramentki":
				_id = 0  # no landmark card
				_run(&"_build_kazimierz_sakramentki", [s])
			"nawiedzenia_nmp":
				_id = 0
				_run(&"_build_nawiedzenia_nmp", [s])
			"wizytki":
				_run(&"_build_wizytki", [s])  # the whole church (SKINS entry with `model`: it replaces LoD2)
			"karmelici":
				_run(&"_build_karmelici", [s])  # the whole church (SKINS entry with `model`: it replaces LoD2)
			"mickiewicz":
				_run(&"_build_mickiewicz", [s])
			"prus":
				_run(&"_build_prus", [s])
			"wyszynski":
				_run(&"_build_wyszynski", [s])
			"brama_uw":
				_run(&"_build_brama_uw", [s])
			"potocki":
				_run(&"_build_potocki", [s])
			"kordegarda":
				_run(&"_build_kordegarda", [s])
			"smolensk":
				_run(&"_build_smolensk", [s])
			"pilsudski":
				_run(&"_build_pilsudski", [s])
			"kaczynski":
				_run(&"_build_kaczynski", [s])
			"plac_maszty":
				_id = 0  # the masts: no card, not on the picking grid
				_run(&"_build_plac_masts", [s])
			"plac_centralny":
				_id = 0  # the square's furniture: no card, not on the picking grid
				_run(&"_build_plac_centralny", [s])
			"trybuna":
				_run(&"_build_trybuna", [s])
			"plac_centralny_lamps":
				_id = 0
				_run(&"_build_plac_centralny_lamps", [s])
			"kazimierzowski":
				_mark_zone(s)  # the mass stays LoD2's, in its skin; the risalit's portico is ours
				_run(&"_build_kazimierzowski", [s])
				_run(&"_build_kazimierzowski_garden", [])  # the garden front over the escarpment (2026-11-15)
			"uruski":
				_mark_zone(s)  # the mass stays LoD2's, in its skin; the street front is ours
				_run(&"_build_uruski", [s])
			"tyszkiewicz_potocki":
				_run(&"_build_tyszkiewicz_potocki", [s])
			"grodzicki":
				_run(&"_build_grodzicki", [s])
			"stara_buw":
				_run(&"_build_rynek_houses", [s, _owners[&"_mz_face_parts"]])  # the body and its flat roof; the fronts are kit work
				_run(&"_build_stara_buw", [s])
			"auditorium_maximum":
				_run(&"_build_auditorium_maximum", [s])
			"dom_schichta":
				_run(&"_build_dom_schichta", [s])
			"karowa_yard":
				_id = 0  # quiet: no card
				_mark_zone(s)
				_run(&"_build_karowa_yard", [s])
			"uw_skarpa":
				_id = 0  # the escarpment wall: no card, not on the picking grid
				_run(&"_build_uw_skarpa", [s])
			"uw_straz":
				_run(&"_build_uw_straz", [s])
			"uw_pomuzealny", "uw_szkola_glowna", "uw_porektorski", "uw_poseminaryjny", "uw_audytoryjny",\
			"not_dom_technika", "traugutta_west":
				_run(&"_build_rynek_houses", [s, _owners[&"_mz_face_parts"]])  # walls and roofs
				_run(&"_build_uw_block", [s])  # the campus fronts on them
			"uw_mineralogiczny":
				_mark_zone(s)  # the mass stays LoD2's, in its skin; the classical front grammar is ours
				_run(&"_build_uw_block", [s])
			"neofilologii":
				_run(&"_build_neofilologii", [s])
			"socjologii":
				_run(&"_build_socjologii", [s])
			"karowa_20":
				_run(&"_build_karowa20", [s])
			"karowa_14_16":
				_run(&"_build_karowa14", [s])
			"centrum_informatyczne_uw":
				_run(&"_build_centrum_informatyczne_uw", [s])
			"uw_kampus":
				_id = 0  # the campus furniture: no card, not on the picking grid
				_run(&"_build_uw_kampus", [s])
			"czapski":
				_run(&"_build_czapski", [s])
			"asp_south", "asp_north":
				_run(&"_build_asp_wing", [s])
			"kp_misjonarze_dom":
				_run(&"_build_kp_misjonarze_dom", [s])
			"mariensztat":
				_run(&"_build_mariensztat", [s])
			"hotel_kasztel", "hotel_canaletto", "hotel_starowka":
				_run(&"_build_hotel", [s])
			"polonia":
				_run(&"_build_polonia", [s])
			"ujazdowski":
				_run(&"_build_ujazdowski", [s])
			"ujazdowski_lab":
				_run(&"_build_ujazdowski_lab", [s])
			"polskie_radio":
				_run(&"_build_polskie_radio", [s])
			"dom_poselski":
				_run(&"_build_dom_poselski", [s])
			"stary_dom_poselski":
				_run(&"_build_stary_dom_poselski", [s])
			"rembielinskiego":
				_run(&"_build_rembielinskiego", [s])
			"willa_raua":
				_run(&"_build_willa_raua", [s])
			"dziewulskich":
				_run(&"_build_dziewulskich", [s])
			"pod_karczochem":
				_run(&"_build_pod_karczochem", [s])
			"ambasada_wegier":
				_run(&"_build_ambasada_wegier", [s])
			"leszczynskich":
				_run(&"_build_leszczynskich", [s])
			"szelechowa":
				_run(&"_build_szelechowa", [s])
			"wielopolskich":
				_run(&"_build_wielopolskich", [s])
			"ministerstwo_sprawiedliwosci":
				_run(&"_build_ministerstwo_sprawiedliwosci", [s])
			"witos":
				_run(&"_build_witos", [s])
			"pomnik_reagana", "pomnik_dmowskiego", "pomnik_roweckiego", "pomnik_paderewskiego", \
					"pomnik_korfantego", "pomnik_daszynskiego":
				_run(&"_build_approach_monument", [s])
				if key in ["pomnik_reagana", "pomnik_roweckiego"]:
					# The smallest statues need two by two tap cells. Keep their ownership zones tight.
					var centre: Vector2 = APPROACH_MONUMENTS[key][0]
					kit_front(centre, centre + Vector2.RIGHT)
					var tap := Rect2(centre - Vector2(4.1, 4.1), Vector2(8.2, 8.2))
					_mark_zone({"box": tap, "zone": [_rect(0.0, 0.0, 4.1, 4.1)]})
				else:
					_mark_zone(s)
			"pomnik_kosciuszki":
				_run(&"_build_pomnik_kosciuszki", [str(INFO[key][0]).split(" ", true, 1)[1].to_upper()])
				_mark_zone(s)
			"pomnik_solidarnosci":
				_run(&"_build_pomnik_solidarnosci", [])
				_mark_zone(s)
			"memorial_wolnego_slowa":
				_run(&"_build_memorial_wolnego_slowa", [])
				var tip := [s["zone"][0]]
				_mark_zone({"box": _box_of(tip), "zone": tip})
			"frascati_3", "frascati_4", "frascati_6", "frascati_8_10", \
					"frascati_8_10a", "frascati_12", "frascati_14", "nullo_13", \
					"konopnickiej_3", "konopnickiej_5", "wiejska_12", "wiejska_12a", \
					"wiejska_14", "sejm_fr_front_wing", "wiejska_10", "frascati_gate_north", \
					"frascati_gate_south", "willa_pniewskiego":
				_run(&"_build_frascati_site", [s])
			"kancelaria_senatu":
				_run(&"_build_kancelaria_senatu", [s])
			"wolf_nullo":
				_run(&"_build_wolf_nullo", [s])
			"karskich":
				_run(&"_build_karskich", [s])
			"lindelfelda":
				_run(&"_build_lindelfelda", [s])
			"krakowiacy":
				_run(&"_build_krakowiacy", [s])
			"dom_oficerski":
				_run(&"_build_dom_oficerski", [s])
			"breslauer":
				_run(&"_build_breslauer", [s])
			"sobieski":
				_run(&"_build_sobieski", [s])
			"bristol":
				_run(&"_build_bristol", [s])  # the whole hotel replaces LoD2
			"sw_anna":
				_mark_zone(s)  # the whole church and the bell tower are ours (a model, SKINS `runs`)
				_run(&"_build_anna", [s])
			"nikidw":
				_mark_zone(s)
				_run(&"_build_nikidw", [s])
			"dom_polonii":
				_mark_zone(s)
				_run(&"_build_dom_polonii", [s])
			"mansjonaria":
				_mark_zone(s)
				_run(&"_build_mansjonaria", [s])
			"staszic":
				_run(&"_build_staszic", [s])
			"sejm":
				_mark_zone(s)  # the mass stays LoD2's, in its skin; the hall's colonnade is ours
				_run(&"_build_sejm", [s])
			"tower75":
				_id = 0  # unnamed: no card, not on the picking grid
				_run(&"_build_tower75", [s])
			"tower_white":
				_id = 0
				_run(&"_build_tower_white", [s])
			"unique":
				_run(&"_build_unique", [s])
			"the_form":
				_run(&"_build_the_form", [s])
			"slabs":
				_id = 0
				_run(&"_build_slabs", [s])
			"zelazna":
				_run(&"_build_zelazna", [s])
			"gpxz":
				_run(&"_build_gpxz", [s])
			"pokorna2":
				_id = 0
				_run(&"_build_pokorna2", [s])
			"slominskiego7":
				_run(&"_build_slominskiego7", [s])
			"slominskiego5":
				_run(&"_build_slominskiego5", [s])
			"pko_branch":
				_id = 0
				_run(&"_build_pko_branch", [s])
			"dekalog_estate":
				_run(&"_build_dekalog_estate", [s])
			"inflancka_pools":
				_run(&"_build_inflancka_pools", [s])
			"kino_muranow":
				_run(&"_build_kino_muranow", [s])
			"kamienica_muranow":
				_run(&"_build_kamienica_muranow", [s])
			"pasaz_muranow":
				_run(&"_build_pasaz_muranow", [s])
			"ibis_stare_miasto":
				_run(&"_build_ibis_stare_miasto", [s])
			"plywalnia_foka":
				_run(&"_build_plywalnia_foka", [s])
			"dom_studencki_4":
				_run(&"_build_dom_studencki_4", [s])
			"bursa_6":
				_run(&"_build_bursa_6", [s])
			"sp_210":
				_run(&"_build_sp_210", [s])
			"intraco":
				_run(&"_build_intraco", [s])
			"intraco_prime":
				_run(&"_build_intraco_prime", [s])
			"pawilony":
				_run(&"_build_pawilony", [s])
			"cepelia":
				_run(&"_build_cepelia", [s])
			"aleje2", "aleje4", "aleje4a":
				# Triangle bounds from the angled party walls cross the neighbouring roofs.
				_id = 0
				var footprint: PackedVector2Array = _run(StringName("_build_" + key), [s])
				_id = s["pick_id"]
				_mark_zone({"box": s["box"], "zone": [footprint]})
			"sowa":
				_run(&"_build_sowa", [s])
			"jerozolimskie6":
				_run(&"_build_jerozolimskie6", [s])
			"rondo":
				_id = 0
				_run(&"_build_rondo", [s])
			"sunken", "underpass", "defilad_ramp", "powstancow_ramp", "tarasy_plaza", "rondo_wells", "mw_cen", "mw_onz", "mw_dasz", "mw_ratusz", "mw_nsu", "mw_poli", "mw_cnk", "mw_varso":
				_id = 0
				_run(&"_build_sunken", [s])
			"metro_tubes":
				_id = 0
				_run(&"_build_metro_tubes", [])
			"metro_pavilion":
				_id = 0
				_run(&"_build_metro_pavilion", [])
			"zodiak":
				_run(&"_build_zodiak", [s])
			"pijana":
				_run(&"_build_pijana", [s])
			"tapczan":
				_run(&"_build_tapczan", [s])
			"sienkiewicza4":
				_run(&"_build_sienkiewicza4", [s])  # the whole house (it replaces LoD2 and the mapped parts)
			"harczyk":
				_run(&"_build_harczyk", [s])
			"sienkiewicza3":
				_run(&"_build_sienkiewicza3", [s])
			"wiecha":
				_run(&"_build_wiecha", [s])
			"marsz136":
				_id = 0  # not tappable
				_run(&"_build_marsz136", [s])
			"marsz138":
				_id = 0  # not tappable
				_run(&"_build_marsz138", [s])
			"marsz140":
				_id = 0  # not tappable
				_run(&"_build_marsz140", [s])
			"roma_office", "nowogrodzka_urzad", "nowogrodzka_palac":
				_id = 0  # quiet buildings
				_run(StringName("_build_" + key), [s])
			"poznanska_office":
				_id = 0  # a quiet building
				_run(&"_build_poznanska_office", [s])
			"wolf_marszalkowska":
				_run(&"_build_wolf_marszalkowska", [s])
			"pko_marszalkowska":
				_run(&"_build_pko_marszalkowska", [s])
			"marszalkowska_87", "marszalkowska_85":
				_run(&"_build_marsz_slab", [key == "marszalkowska_87"])
			"wspolna_47":
				_run(&"_build_wspolna_47", [s])
			"swieto30":
				_id = 0  # not tappable
				_run(&"_build_swieto30", [s])
			"wiecha_swieta":
				_run(&"_build_wiecha_swieta", [s])
			"warsztat_mirka":
				_run(&"_build_warsztat_mirka", [s])
			"kamienica_johna":
				_run(&"_build_kamienica_johna", [s])
			"kamienica_prazmowskich":
				_run(&"_build_kamienica_prazmowskich", [s])
			"kamienica_roeslera":
				_run(&"_build_kamienica_roeslera", [s])
			"niecala7":
				_run(&"_build_niecala7", [s])
			"niecala_wieza":
				_run(&"_build_niecala_wieza", [s])
			"canaletta_sw", "canaletta_se", "canaletta_n":
				_run(&"_build_canaletta_tower", [s])
			"senatorska_corner":
				_run(&"_build_senatorska_corner", [s])
			"canaletta_pavilion":
				_run(&"_build_canaletta_pavilion", [s])
			"moliera8":
				_run(&"_build_moliera8", [s])
			"niecala_park":
				_run(&"_build_niecala_park", [s])
			"niecala_szkola":
				_run(&"_build_niecala_szkola", [s])
			"orly":
				_run(&"_build_orly", [s])
			"hotel_warszawa":
				_run(&"_build_hotel_warszawa", [s])
			"zamoyski":
				_run(&"_build_zamoyski", [s])
			"kp_nowy_swiat_69":
				_run(&"_build_kp_nowy_swiat_69", [s])
			"cedet":
				_run(&"_build_cedet", [s])
			"polin":
				_run(&"_build_polin", [s])
			"getto":
				_run(&"_build_getto", [s])
			"nike":
				_run(&"_build_nike", [s])
			"slowacki":
				_run(&"_build_slowacki", [s])
			"starzynski":
				_run(&"_build_starzynski", [s])
			"maly_powstaniec":
				_run(&"_build_maly_powstaniec", [s])
			"kilinski":
				_run(&"_build_kilinski", [s])
			"umschlagplatz":
				_run(&"_build_umschlagplatz", [s])
			"pomnik_wschod":
				_run(&"_build_pomnik_wschod", [s])
			"ochota":
				_run(&"_build_ochota", [s])
			"powisle":
				_run(&"_build_powisle", [s])
			"stadion_pkp":
				_run(&"_build_stadion_pkp", [s])
			"wschodnia":
				_run(&"_build_wschodnia", [s])
			"wschodnia_podm":
				_run(&"_build_wschodnia_podm", [s])
			"ncs":
				_run(&"_build_ncs", [s])
			"padel_blonia":
				_run(&"_build_padel_blonia", [s])
			"nar_wybrzeze", "nar_toalety", "nar_pawilon", "nar_wentylatornia", "nar_brama":
				_run(StringName("_build_" + key), [s])
			"barka_wieczor", "barka_biala", "barka_marina", "barka_kaskada", "barka_rzeczna":
				_run(&"_build_barge", [s])
			"marina":
				_run(&"_build_marina", [s])
			"port_majami":
				_run(&"_build_port_majami", [s])
			"port_wtw":
				_run(&"_build_port_wtw", [s])
			"monkey_love":
				_run(&"_build_monkey_love", [s])
			"port_halls":
				_id = 0  # club halls and sheds: no card, not on the picking grid
				_run(&"_build_port_halls", [s])
			"port_boatyard":
				_run(&"_build_port_boatyard", [s])
			"port_basin":
				_id = 0  # moored boats: no card, not on the picking grid
				_run(&"_build_port_basin", [s])
			"houseboats":
				_id = 0  # private homes: no card, not on the picking grid
				_run(&"_build_houseboats", [s])
			"bulwary_pawilony":
				_run(&"_build_bulwar_pavilions", [s])
			"bulwary_bary":
				_run(&"_build_bulwar_bars", [s])
			"bulwary_pomosty":
				_id = 0  # deck strips: no card, not on the picking grid
				_run(&"_build_bulwar_decks", [s])
			"bulwary_basen":
				_id = 0  # the children's corner: no card, not on the picking grid
				_run(&"_build_bulwary_pool", [s])
			"schodki_wisla":
				_id = 0  # ground-level steps: no card, not on the picking grid
				_run(&"_build_schodki_wisla", [s])
			"punkt_widokowy":
				_id = 0  # a ground-level plaza: no card, not on the picking grid
				_run(&"_build_punkt_widokowy", [s])
			"bulwar_solec":
				_run(&"_build_bulwar_solec", [s])
			"barki_solec":
				_run(&"_build_barki_solec", [s])
			"bulwar_syrenka":
				_id = 0  # ground-level steps and walls: no card, not on the picking grid
				_run(&"_build_bulwar_syrenka", [s])
			"bulwar_syrenka_bary":
				_id = 0  # four small cabins: no card
				_run(&"_build_bulwar_syrenka_bary", [s])
			"pawilon_512":
				_id = 0  # riverside pavilion: no card, not on the picking grid
				_run(&"_build_pawilon_512", [s])
			"pawilon_tanca":
				_run(&"_build_pawilon_tanca", [s])
			"zachodni_brzezek":
				_run(&"_build_zachodni_brzezek", [s])
			"bella_italia":
				_run(&"_build_bella_italia", [s])
			"plyta_desantu":
				_run(&"_build_plyta_desantu", [s])
			"barka_nowa_falka", "barka_zanurzenie", "barka_wirek", "barka_kalmar", "barka_barkas":
				_run(&"_build_bbc_barge", [s])
			"srodmiescie":
				_run(&"_build_srodmiescie", [s])
			"lussi":
				_run(&"_build_lussi", [s])
			"wkd_srodmiescie":
				_run(&"_build_wkd_srodmiescie", [s])
			"wkd_ochota":
				_run(&"_build_wkd_ochota", [s])
			"ostrogski":
				_run(&"_build_ostrogski", [s])
			"motel_one":
				_run(&"_build_motel_one", [s])
			"bulwar_stone_a", "bulwar_stone_b":
				_run(&"_build_bulwar_stone", [s])
			"bulwar_kopernik":
				_run(&"_build_bulwar_kopernik", [s])
			"statki_powisle":
				_run(&"_build_statki_powisle", [s])
			"bulwar_plac":
				_run(&"_build_bulwar_plac", [s])
			"wk_blocks_a":
				_run(&"_build_wk_blocks_a", [s])
			"wk_blocks_b":
				_run(&"_build_wk_blocks_b", [s])
			"wk_back_a", "wk_back_b", "wk_back_c", "wk_back_d", "wk_back_e":
				_run(&"_build_wk_back", [s])


			"teresy":
				_run(&"_build_teresy", [s])
			"florian":
				_run(&"_build_florian", [s])
			"zabkowska_north_targowa", "zabkowska_north_brzeska", "zabkowska_south_targowa", "zabkowska_south_brzeska":
				_id = 0  # residential street fronts have no landmark card
				_run(&"_build_zabkowska", [key])
			"targowa_east":
				_id = 0
				_run(&"_build_targowa_east", [])
			"zabkowska_east_north", "zabkowska_east_south_brzeska", "zabkowska_east_south_middle", "zabkowska_east_south_markowska":
				_id = 0
				_run(&"_build_zabkowska_east", [s])
			"brzeska_west_north", "brzeska_west_south", "brzeska_east_north", "brzeska_east_south":
				_id = 0  # quiet street frontage
				_run(&"_build_brzeska", [key])
			"wilenska_north_targowa", "wilenska_north_inzynierska", "wilenska_north_zaokopowa", \
			"wilenska_north_konopacka", "wilenska_north_srodkowa", "wilenska_south_west", \
			"wilenska_south_east", "inzynierska_west_wilenska", "inzynierska_west_listopada", \
			"inzynierska_east_wilenska", "inzynierska_east_listopada":
				_id = 0
				_run(&"_build_praga_north_frontage", [s])
			"kaweczynska_west_south", "kaweczynska_west_north", "kaweczynska_12", \
			"kaweczynska_depot_front", "kaweczynska_east_south", "kaweczynska_music_school", \
			"kaweczynska_east_north", "radzyminska_corner", "radzyminska_east_folwarczna", \
			"radzyminska_wolominska", "radzyminska_east_north", "radzyminska_west_north":
				_id = 0  # quiet street frontage
				_run(&"_build_n16_street", [s])
			"jagiellonska_lyceum", "jagiellonska_tenements_west", "jagiellonska_tenements_east", \
			"jagiellonska_plebania", "jagiellonska_praga_i", "cyryla_metodego_4", "bialostocka_west", "bialostocka_school":
				_id = 0
				_run(&"_build_jagiellonska", [s])
			"stalowa_north", "stalowa_south_west", "stalowa_south_east", "listopada_east", \
			"konopacka_west", "konopacka_east":
				_id = 0
				_run(&"_build_n18_frontage", [s])
			"ratuszowa_10", "ratuszowa_12_14", "targowa_west_83", "targowa_west_81":
				_id = 0
				_run(&"_build_ratuszowa_targowa_west", [s])
			"bazar":
				_run(&"_build_bazar", [s])
			"koneser_works":
				_run(&"_build_koneser_works", [s])
			"florianska_6":
				_run(&"_build_florianska_6", [s])
			"florianska_8":
				_run(&"_build_florianska_8", [s])
			"florianska_10":
				_run(&"_build_florianska_10", [s])
			"florianska_3a":
				_run(&"_build_florianska_3a", [s])
			"florianska_2a":
				_run(&"_build_florianska_2a", [s])
			"weteranow_1":
				_run(&"_build_weteranow_1", [s])
			"weteranow_tyl":
				_run(&"_build_weteranow_tyl", [s])
			"klopotowskiego_36":
				_run(&"_build_klopotowskiego_36", [s])
			"klopotowskiego_school":
				_run(&"_build_klopotowskiego_school", [s])
			"klopotowskiego_manor":
				_run(&"_build_klopotowskiego_manor", [s])
			"hotel_hit":
				_run(&"_build_hotel_hit", [s])
			"sor_praski":
				_run(&"_build_sor_praski", [s])
			"centrum_praha":
				_run(&"_build_centrum_praha", [s])
			"dosir":
				_run(&"_build_dosir", [s])
			"szpital_praski":
				_run(&"_build_szpital_praski", [s])
			"rez_symfonia":
				_run(&"_build_rez_symfonia", [s])
			"symfonia":
				_run(&"_build_symfonia", [s])
			"stacja_dializ":
				_run(&"_build_stacja_dializ", [s])
			"pracownia_sztuk":
				_run(&"_build_pracownia_sztuk", [s])
			"usc_praga":
				_run(&"_build_usc_praga", [s])
			"sobor_magdaleny":
				_run(&"_build_sobor_magdaleny", [s])
			"galeria_wilenska":
				_id = 0
				_run(&"_build_galeria_wilenska", [s])
			"bazylika_nsj":
				_run(&"_build_bazylika_nsj", [s])
			"zoo_brama":
				_run(&"_build_zoo_brama", [])
			"targowa33a":
				_run(&"_build_targowa33a", [s])
			"rainbow_center":
				_run(&"_build_rainbow_center", [s])
			"pod_sowami":
				_run(&"_build_pod_sowami", [s])
			"manufaktura_praska":
				_run(&"_build_manufaktura_praska", [s])
			"na_okrzei":
				_run(&"_build_na_okrzei", [s])
			"gis":
				_run(&"_build_gis", [s])
			"poczta_praga":
				_run(&"_build_poczta_praga", [s])
			"urzad_marszalkowski":
				_run(&"_build_urzad_marszalkowski", [s])
			"arte_praga":
				_run(&"_build_arte_praga", [s])
			"burke":
				_run(&"_build_burke", [s])
			"medyczna":
				_run(&"_build_medyczna", [s])
			"prokuratura_praga":
				_run(&"_build_prokuratura_praga", [s])
			"kamienica_rozyckiego":
				_run(&"_build_kamienica_rozyckiego", [s])
			"fort_legionow":
				_run(&"_build_fort_legionow", [s])
			"zoo_sloniarnia":
				_run(&"_build_zoo_sloniarnia", [s])
			"zoo_ptaszarnia":
				_run(&"_build_zoo_ptaszarnia", [s])
			"zoo_malpy":
				_run(&"_build_zoo_malpy", [s])
			"zoo_akwarium":
				_run(&"_build_zoo_akwarium", [s])
			"zoo_zabinscy":
				_run(&"_build_zoo_zabinscy", [s])
			"powszechny":
				_run(&"_build_powszechny", [s])
			"port_praski":
				_run(&"_build_port_praski", [s])
			"kosciuszkowcy":
				_run(&"_build_kosciuszkowcy", [s])
			"pp_basin":
				_run(&"_build_pp_basin", [s])
			"syrenka_powisle":
				_run(&"_build_syrenka_powisle", [s])
			"dworzec_wodny":
				_run(&"_build_dworzec_wodny", [s])
			"mdm":
				_run(&"_build_mdm", [s])
			"piekna_44":
				_run(&"_build_piekna_44", [s])
			"piekna_46":
				_run(&"_build_piekna_46", [s])
			"willa_struvego":
				_run(&"_build_willa_struvego", [s])
			"mokotowska_25":
				_run(&"_build_mokotowska_25", [s])
			"mokotowska_13":
				_run(&"_build_mokotowska_13", [s])
			"mokotowska_15":
				_run(&"_build_mokotowska_15", [s])
			"mokotowska_15a":
				_run(&"_build_mokotowska_15a", [s])
			"jaworzynska_4", "wyzwolenia_14a", "wyzwolenia_16":
				_run(&"_build_zbh_kept", [s])  # laser shape kept (a skin); its flues
			"koszykowa_35", "mokotowska_29a":
				_run(&"_build_mh_kept", [s])  # laser shape kept (a skin); its flues and dormers
			"mdm_wyzwolenia":
				_run(&"_build_mdm_wyzwolenia", [s])
			"vitkac":
				_run(&"_build_vitkac", [s])
			"jablkowscy":
				_run(&"_build_jablkowscy", [s])
			"sheraton":
				_run(&"_build_sheraton", [s])
			"bgk":
				_run(&"_build_bgk", [s])
			"pge_hq":
				_run(&"_build_pge_hq", [s])
			"centrum_gieldowe":
				_run(&"_build_centrum_gieldowe", [s])
			"ufficio_primo":
				_run(&"_build_ufficio_primo", [s])
			"komuna_warszawa":
				_run(&"_build_komuna_warszawa", [s])
			"muzeum_zoologii":
				_run(&"_build_muzeum_zoologii", [s])
			"foksal":
				_mark_zone(s)  # the masses and the mansards stay LoD2's, in their skin; the fronts are ours
				_run(&"_build_foksal", [s])
			"rez_foksal":
				_run(&"_build_rez_foksal", [s])
			"restaura_gorskiego":
				_run(&"_build_restaura_gorskiego", [s])
			"lilpopow_warecka":
				_run(&"_build_lilpopow_warecka", [s])
			"rezydencja_warecka":
				_run(&"_build_rezydencja_warecka", [s])
			"arkada":
				_run(&"_build_arkada", [s])
			"mlotek":
				_run(&"_build_mlotek", [s])
			"jamnik":
				_run(&"_build_jamnik", [s])
			"kozia9":
				_run(&"_build_kozia9", [s])
			"cparking":
				_run(&"_build_cparking", [s])
			"karowa18a":
				_run(&"_build_karowa18a", [s])
			"pth_higieniczne":
				_run(&"_build_pth_higieniczne", [s])
			"smolna_36":
				_run(&"_build_smolna_36", [s])
			"smolna_34":
				_run(&"_build_smolna_34", [s])
			"smolna_32":
				_run(&"_build_smolna_32", [s])
			"smolna_30":
				_run(&"_build_smolna_30", [s])
			"smolna_20":
				_run(&"_build_smolna_20", [s])
			"smolna_18":
				_run(&"_build_smolna_18", [s])
			"smolna_16":
				_run(&"_build_smolna_16", [s])
			"smolna_14":
				_run(&"_build_smolna_14", [s])
			"smolna_12":
				_run(&"_build_smolna_12", [s])
			"smolna_10":
				_run(&"_build_smolna_10", [s])
			"szczygla_slab":
				_run(&"_build_szczygla_slab", [s])
			"foksal_10":
				_run(&"_build_foksal_10", [s])
			"foksal_city":
				_run(&"_build_foksal_city", [s])
			"okolnik_9":
				_run(&"_build_okolnik_9", [s])
			"smolna_10a":
				_run(&"_build_smolna_10a", [s])
			"okolnik_9a":
				_run(&"_build_okolnik_9a", [s])
			"szczygla_8":
				_run(&"_build_szczygla_8", [s])
			"kopernika_6":
				_run(&"_build_kopernika_6", [s])
			"kopernika_8":
				_run(&"_build_kopernika_8", [s])
			"mokotowska_23":
				_run(&"_build_mokotowska_23", [s])
			"mokotowska_21":
				_run(&"_build_mokotowska_21", [s])
			"mokotowska_19":
				_run(&"_build_mokotowska_19", [s])
			"mokotowska_14":
				_run(&"_build_mokotowska_14", [s])
			"mokotowska_12":
				_run(&"_build_mokotowska_12", [s])
			"the_nest":
				_run(&"_build_the_nest", [s])
			"smolna38":
				_run(&"_build_smolna38", [s])
			"smolna23":
				_id = s["pick_id"]
				_run(&"_build_smolna23", [s])
			"pod_gryfami":
				_run(&"_build_pod_gryfami", [s])
			"indigo":
				_run(&"_build_indigo", [s])
			"branicki_ns":
				_run(&"_build_branicki_ns", [s])
			"brzozowski":
				_run(&"_build_brzozowski", [s])
			"jerozolimskie57":
				_run(&"_build_jerozolimskie57", [s])
			"jerozolimskie_83":
				_run(&"_build_jerozolimskie_83", [s])
			"jerozolimskie_61":
				_run(&"_build_jerozolimskie_61", [s])
			"jerozolimskie_59":
				_run(&"_build_jerozolimskie_59", [s])
			"jerozolimskie_55":
				_run(&"_build_jerozolimskie_55", [s])
			"jerozolimskie_53":
				_run(&"_build_jerozolimskie_53", [s])
			"jerozolimskie_49":
				_run(&"_build_jerozolimskie_49", [s])
			"jerozolimskie_47":
				_run(&"_build_jerozolimskie_47", [s])
			"nowogrodzka31":
				_id = 0  # no card, not on the picking grid
				_run(&"_build_nowogrodzka31", [s])
			"marszalkowska99":
				_id = 0  # no card, not on the picking grid
				_run(&"_build_marszalkowska99", [s])
			"filtry":
				_run(&"_build_filtry", [s])
			"scena_relax":
				_id = 0  # not tappable
				_run(&"_build_scena_relax", [s])
			"cmarsz":
				_id = 0  # not tappable
				_run(&"_build_cmarsz", [s])
			"tides":
				_id = 0  # not tappable
				_run(&"_build_tides", [s])
			"ujazdowskie47":
				_id = 0  # not tappable
				_run(&"_build_ujazdowskie47", [])
			"plac_grzybowski":
				_id = 0  # not tappable
				_run(&"_build_plac_grzybowski", [s])
			"krasinski_ogrod":
				_id = 0  # not tappable
				_run(&"_build_kras_garden", [])
			"adwentysci":
				_mark_zone(s)  # the mass stays LoD2's, in its skin; the gate, balconies and band are ours
				_run(&"_build_adwentysci", [s])
			"faustyna_klasztor":
				_mark_zone(s)  # the mass stays LoD2's, in its skin
			"szarytki_zaulek":
				_mark_zone(s)  # the mass stays LoD2's, in its skin
			"dom_parafialny_barbara":
				_mark_zone(s)  # the mass stays LoD2's, in its skin
			"solec_dom":
				_mark_zone(s)  # the mass stays LoD2's, in its skin
			"misjonarze_tyl":
				_mark_zone(s)  # the mass stays LoD2's, in its skin
			"plebania_leszno":
				_mark_zone(s)  # the mass stays LoD2's, in its skin
			"rodziny_maryi_pawilon":
				_mark_zone(s)  # the mass stays LoD2's, in its skin
			"plebania_zagorna":
				_mark_zone(s)  # the mass stays LoD2's, in its skin
			"pallotyni_dom":
				_mark_zone(s)  # the mass stays LoD2's, in its skin
			"plebania_pallotynow":
				_mark_zone(s)  # the mass stays LoD2's, in its skin
			"plebania_zwycieskiej":
				_mark_zone(s)  # the mass stays LoD2's, in its skin
			"elzbietanki":
				_mark_zone(s)  # the mass stays LoD2's, in its skin; the rounded east end is ours
				_run(&"_build_elzbietanki", [s])
			"szarytki":
				_mark_zone(s)  # the mass stays LoD2's, in its skin; the turret is ours
				_run(&"_build_szarytki", [s])
			"lawrynowicz":
				_mark_zone(s)  # the mass stays LoD2's, in its skin; the street front is ours
				_run(&"_build_lawrynowicz", [s])
			"wedel":
				_mark_zone(s)  # the mass stays LoD2's, in its skin; the fronts and the corner are ours
				_run(&"_build_wedel", [s])
			"szpitalna5":
				_mark_zone(s)  # the mass stays LoD2's, in its skin; the two street fronts are ours
				_run(&"_build_szpitalna5", [s])
			"gigantami":
				_mark_zone(s)  # the mass stays LoD2's, in its skin; the street front is ours
				_run(&"_build_gigantami", [s])
			"bez_kantow":
				_run(&"_build_bez_kantow", [s])  # the whole block, Królewska 2 included (it replaces LoD2's wings)
			"hoza_1":
				_run(&"_build_hoza_1", [s])
			"mokotowska_73":
				_run(&"_build_mokotowska_73", [s])
			"mokotowska_71":
				_run(&"_build_mokotowska_71", [s])
			"mokotowska_67":
				_run(&"_build_mokotowska_67", [s])
			"mokotowska_69":
				_run(&"_build_mokotowska_69", [s])
			"mokotowska_64":
				_run(&"_build_mokotowska_64", [s])
			"plac3krzyzy_16":
				_run(&"_build_plac3krzyzy_16", [s])
			"ksiazeca_6":
				_run(&"_build_ksiazeca_6", [s])
			"nowy_swiat_2":
				_run(&"_build_nowy_swiat_2", [s])
			"nowy_swiat_4":
				_run(&"_build_nowy_swiat_4", [s])
			"radoslawa_osiedle":
				_run(&"_build_radoslawa_osiedle", [s])
			"slominskiego19":
				_run(&"_build_slominskiego19", [s])
			"slominskiego17":
				_run(&"_build_slominskiego17", [s])
			"burakowska_16":
				_run(&"_build_burakowska_16", [s])
			"klopot_hotel":
				_run(&"_build_klopot_hotel", [s])
			"burakowska_yard":
				_run(&"_build_burakowska_yard", [s])
			"central_garden":
				_run(&"_build_central_garden", [s])
			"inflancka_estate":
				_run(&"_build_inflancka_estate", [s])
			"stawki_triangle":
				_run(&"_build_stawki_triangle", [s])
			"carwash_slominskiego":
				_run(&"_build_carwash_slominskiego", [s])
			"gdanska_huts":
				_run(&"_build_gdanska_huts", [s])
			"gdanska_sheds":
				_run(&"_build_gdanska_sheds", [s])
			"inflancka_small":
				_run(&"_build_inflancka_small", [s])
			"pepeo_tower":
				_run(&"_build_pepeo_tower", [s])  # found by the tower table, its body in its own part
			"grzybowska63":
				_run(&"_build_grzybowska63", [s])
			"platinum_a", "platinum_b":
				_run(&"_build_platinum", [s, key == "platinum_a"])
			"jm":
				_run(&"_build_jm", [s])
			_:
				if s.has("builder"):
					_run(s["builder"], [s])  # the part that found the site named its own builder
				elif key.begins_with("church_"):
					_run(&"_build_church", [s])
				elif s.has("make"):
					_id = 0  # a quiet house of its own part: no card
					_run(s["make"], [s])
				elif s.has("block"):
					_id = 0  # not tappable
					_run(&"_build_block", [s])
				elif s.has("fronts"):
					_id = 0  # not tappable
					_run(&"_build_photo_fronts", [s])
				elif s.has("look"):
					if s.get("quiet", false):
						_id = 0  # not tappable
					var own: Variant = (s["look"] as Dictionary).get("own", "")
					if own is Dictionary:
						# These measured volumes supply the shell and its recesses together.
						_run(StringName(own["shell"]), [s])
					elif (s["look"] as Dictionary).has("villa"):
						_run(&"_build_villa_front", [s])
					elif (s["look"] as Dictionary).has("profiled"):
						_run(&"_build_profiled_front", [s])
					else:
						_mf_site(s, s["look"])
					if own is String and not own.is_empty():
						# A front with a shape no other house has: its street's part draws it over the shell.
						_run(StringName(own), [s])
				elif s.has("tower"):
					_run(&"_build_tower", [s])
					if (s["tower"] as Dictionary).has("on_block"):
						_mark_zone(s)  # no body of its own to tap: the block's outline
				elif s.has("skin"):
					_mark_zone(s)
		_build_plinths()
		if xmas:
			_xmas_end((s["box"] as Rect2).grow(SITE_REACH * 2.0))
		if s.has("pick_rings"):
			_id = s["pick_id"]
			_mark_zone({"box": s["box"], "zone": s["pick_rings"]})
		if not _holes.is_empty():
			_court_walls(_court_wall_colour(key))
			_holes = []
	_id = 0
	_flood = false
	_flood_top = 0.0
	if not near.has_area():
		print("landmarks: %d built in %d ms" % [built, Time.get_ticks_msec() - t0])


## Loop 3c: how far a landmark's model may reach outside its site's box (slack: the models
## stand inside their zones); a sector builds every site whose box comes this close.
const SITE_REACH := 24.0

## The sites that are the city's Christmas and nothing else: they stand while weather.gd `xmas` says so.
## (The tree and the light basilisk on Plac Zamkowy are parts of `zamkowy`, old_town.gd.)
const XMAS_SITES: Array[String] = ["rynek_swieta", "zamkowy_swieta", "wiecha_swieta", "jarmark"]


## Which landmark covers a roof-grid cell (0: none), for map_builder.landmark_at: a 16-bit id per
## cell, two bytes each, since one byte ran out at 255 sites (the 2026-11-08 merge train had 257).
func pick_grid() -> PackedByteArray:
	return _pick


# --- emitting ----------------------------------------------------------------------------

## Courtyards (F, 2026-11-03): the walls round the current site's courts, facing in, from the
## ground to the roof that rims each side (the highest flat top of the site 1 m behind it; a
## side with none takes the court's highest), with a window bay every COURT_STEP m on every
## storey.
func _court_walls(wall: Color) -> void:
	var keep := _mode
	for h in _holes:
		var tops := PackedFloat32Array()
		var best := -INF
		for i in h.size():
			var a := h[i]
			var b := h[(i + 1) % h.size()]
			var behind := (a + b) * 0.5 - _out(h, a, b) * -1.0
			var top := -INF
			for c in _caps:
				if float(c[0]) > top and Geometry2D.is_point_in_polygon(behind, c[1]):
					top = float(c[0])
			tops.append(top)
			best = maxf(best, top)
		if best == -INF:
			continue
		var run := 0.0
		for i in h.size():
			var a := h[i]
			var b := h[(i + 1) % h.size()]
			var inward := -_out(h, a, b)
			var top := tops[i] if tops[i] > -INF else best
			_mode = M_STONE
			_wall(a, b, _g - 0.6, top, inward, wall, run)
			var length := a.distance_to(b)
			run += length
			var n := floori((length - 1.5) / COURT_STEP)
			if n < 1:
				continue
			_mode = M_GLASS
			var e := (b - a) / length
			var t0 := (length - n * COURT_STEP) * 0.5 + COURT_STEP * 0.5
			var y := _g + 1.0
			while y + 2.4 < top - 0.8:
				for k in n:
					var p := a + e * (t0 + k * COURT_STEP) + inward * 0.07
					_wall(p - e * 0.7, p + e * 0.7, y, y + 2.4, inward, COURT_GLASS, floorf((t0 + k * COURT_STEP) / 1.5) * 1.5 + 0.05)
				y += COURT_FLOOR
	_mode = keep


# --- Most Świętokrzyski (the landmarks loop, the user's ask 2026-10-31) --------------------------

## A kept building's site (the museum) on the picking grid: every cell whose centre is inside.
func _mark_zone(site: Dictionary) -> void:
	var cell: float = map.ROOF_CELL
	var box: Rect2 = site["box"]
	var i0 := maxi(floori((box.position.x - map._roof_x0) / cell), 0)
	var i1 := mini(floori((box.end.x - map._roof_x0) / cell), map._roof_nx - 1)
	var j0 := maxi(floori((box.position.y - map._roof_z0) / cell), 0)
	var j1 := mini(floori((box.end.y - map._roof_z0) / cell), map._roof_nz - 1)
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var p := Vector2(map._roof_x0 + (i + 0.5) * cell, map._roof_z0 + (j + 0.5) * cell)
			for z: PackedVector2Array in site["zone"]:
				if Geometry2D.is_point_in_polygon(p, z):
					_pick.encode_u16((j * map._roof_nx + i) * 2, _id)
					break


# --- Plac Piłsudskiego, part 2 (2026-10-31) ---------------------------------------------------

## The far skyline's colour of each (sector_proxies.gd, through `tower_colour`).
const PLAC_WALLS := {"metropolitan": Color("#53616a"), "wiktoria": Color("#d9d7d0"),
		"europejski": Color("#e7ddc5"), "grob": Color("#ddd3bf"), "bez_kantow": Color("#cfcbbf"),
		"departament": PAL_GREY_STONE, "traugutta_block": PAL_CREAM_STONE}


# --- Filharmonia Narodowa and Teatr Polski ----------------------------------------------------

## The Sisters of Charity on Tamka (Zakład Sióstr Miłosierdzia św. Wincentego à Paulo, the
## "szarytki", Tamka 35; 1730s-1850s, rebuilt after 1944): long white two-storey ranges round a
## courtyard below the escarpment, under tall dull green copper roofs with rows of white dormers,
## and a slim green turret with an onion on the ridge. The mass stays GUGiK's LoD2 (OSM building
## 12823, unnamed; ridges about 14 m over the ground) in its white plaster and copper (`steep`:
## LoD2's tall roofs keep the roof colour); the turret is ours. From F's 11 Commons photos
## (refs/churches/szarytki_tamka, reference only, never shipped): 01 and 02 show the roofs and the
## turret from the escarpment, 03 and 11 the white courtyard fronts. Spec
## docs/landmarks/specs/szarytki.md. Not built: the dormers (the roofs are LoD2's, not ours).
const SZT_AT := Vector2(72.0, -200.0)        ## inside the outline (the east range)

const ADW_WALL := Color("#ead9a2")           ## pale yellow plaster (photos 01, 02, 05)
const ADW_ROOF := Color("#7b7d7f")

## The Presidential Palace (Pałac Prezydencki; Aigner's classical rebuilding, 1818-1819) on
## Krakowskie Przedmieście: the main block across the back of the forecourt with a portico of
## four giant columns under a pediment, two long wings to the street ending in pavilions with
## pediments, the iron fence with its gate between four stone lions on pedestals and two
## guardhouses, and Thorvaldsen's Prince Józef Poniatowski on horseback in the forecourt.
## Frame: u from the main block's front towards the street (WNW), v across (v < 0 north).
## The far skyline's colour of each (sector_proxies.gd, through `tower_colour`).
const MALACHOWSKI_WALLS := {"trojca": "#e9e7e1", "zacheta": "#ebeae4", "prezydencki": "#efe9da", "aleksander": "#ebe4d2"}


# --- Centrum Nauki Kopernik ---------------------------------------------------------------------

const KOP_WALL := Color("#a8958c")   # the strips' average (the far skyline)
