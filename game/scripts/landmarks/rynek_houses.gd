extends "res://scripts/landmarks/shared.gd"
## The houses round Rynek Starego Miasta (2026-12-23, the reel frame of the square): 38 fronts on
## the square's four sides, each with its own colour, windows and roof line, in the place of the
## map's painted walls and even roofs. One site per side, named as Varsovians name it (Strona
## Dekerta, Barssa, Zakrzewskiego, Kołłątaja). Plans are OpenStreetMap's outlines, roof heights the
## 2018 laser model's, eaves, window rows and roof parts read from the 3D view, colours from street
## photos of 2018-2025 (docs/landmarks/specs/rynek_houses.md, docs/areas/rynek.md).
##
## Every house is one row of RH_SIDES, drawn by the same few functions:
## "q" the plan [front left, front right, back right, back left] as seen from the square; "col" the
## front, "base" the ground floor, "trim" the window surrounds, "frame" the sashes, "back" the yard
## wall; "eave" the front wall's top; "rows" [[sill, height], ...] and "x" the bays as shares of the
## width, "hw" half a window; "ground" the openings of the ground floor [kind, share, half width,
## height]; "roof" the cross-section from the front eave to the yard, [metres behind the front, height, kind]:
## a kind names what leads UP TO that point: tile (default), "z" zinc, "c" green copper, "f" felt, or
## "w" the wall of the lantern storey with a fourth value, its windows. Heights are absolute metres,
## as the laser model's, so the numbers can be read straight off the measured roofs.
##
## Other measured rows use the same keys. "grade" is the four ground heights in q order;
## "foot" extends party walls to ground, "coping" is their rise over the roof. "cross" adds a
## height at each roof edge [left, right, optional taper from the front in metres], and
## "hip_end" [side, run] sets a three-point
## gable ridge back from l, r or both ends. "street" [side, bays, overrides] dresses a second
## street with the main front's storeys; overrides can give its colours, ground openings,
## or "span" [from, to] within the wall. Side "dormers" are [distance from the front, width].
## "yard_floors" and "yard_bays" set the rear rhythm. "free" [left, right] marks a gable end that
## no neighbour covers: its window bays, or -1 for the front's plaster without windows.
## "window_heads" lists named Head styles by storey; "middle_head" overrides the first-floor
## middle bay. "blind_arch" adds a painted arch above each first-floor window; "twin" pairs
## a bay under one sill. "squares" paints outlined squares between bays, "rustication" is
## "lines" or "brick", "sgraffito" is the triangle colour on the base, "buttress" is [side,
## width, depth, height above ground]. "hanging_sign" gives the sign's share and colour.
## Ground openings also accept "r" (rusticated portal), "g" (grated window), "j" (segmental
## shop), "k" (segmental shop with shutters). Optional fifth and sixth values give door steps
## and a trim colour. Dormers can give a fourth value ("round" or "pediment"), and a fifth
## value (width). A "twin" cap has two casements. Yard dormers use the same options;
## their sixth value is the cheek colour.
## "ledge_col" colours the stringcourses, "cornice_brackets" adds supports under the eave,
## "middle_relief" gives the first-floor centre a broken pediment or scroll, "rake_window"
## dresses a high half gable, and "yard_gable" is the rise of an ornamental rear pediment.
## "tablet" is [share, stone colour, optional rise from its usual position]; "pilasters" are
## shares for painted upright strips. "rosettes" is the colour of a carved band below the first
## windows. "bare_front" is a wall shared by two attached ranges.
##
## Rows that stand free give "survey" instead (Mariensztat): ground heights [front left, front right, back right, back left], and use
## "yard" and "sides" (keys "l", "r") for other street faces. These dictionaries override face
## colours, bays, and ground openings, and use the front's storey heights. "blank" closes a face
## along a party wall. "hips" gives the ridge
## setback in metres at either end [left, right]. "bevel" is [side, front run, side run, face].
## "base_rise" is the stringcourse height above the ground, 4 m by default on measured rows.
## "coping_sides" gives the plaster upstand at each party edge [left, right].
## "arcade" is [arches, depth, from share, to share, show shop panes]; the span defaults to
## the full face and the panes default to visible.
## "passage" is [width, crown height above grade] and opens from front to rear.
## "gallery" is [bays, depth] for open upper storeys; "ribs" is standing-seam spacing in metres.
## "balconies" lists bay shares, "balcony_storeys" lists zero-based floors, and "creeper" adds
## foliage. "blind_arches" and "grilles" dress
## ground windows, "rustic" bands the base, and "window_head" selects an existing kit head.
## "sgraffito" is [share, width, height]; "centre" is [half-width share, projection, rise, round
## window], a shallow central pediment; "stair_glass" is the width of a central stair strip.
## "roof_windows" lists [share, distance, width, height, form], with form "strip", "brow",
## or "round". "dormer_sheet" colours those caps. "terrace" is [left share, right share, start
## depth, end depth, deck height].
## Mariensztat's "arcade_form" selects flat, round, battered or rusticated arches. "clock_panel"
## and "glass_canopy" give [share, width], and "faded_panels" lists [share, width] for each panel.
## "shop_signs" and "wall_awnings" list shares, "stone_shield" is a share, and "curved_balcony" is
## a half-width in metres. "wall_cover" gives [ivy or worn, from share, to share].
## "gable" extends the centre pediment back into the roof. The "shed" and "tile" dormer forms use
## low caps, "yard_tile" colours the far pitch, and "deck" colours the terrace and its lining.
## "ridge_run" [share, heights] gives a ridge running from street to yard, with an absolute
## ridge height at each "roof" knot. Those knots then describe the eaves. "shaped_gable"
## [form, rise, plaster, cap, windows] adds a front silhouette and attic casements. Its forms
## are "round", "scroll", "stepped", "shell", "triangle" and "pediment". Window entries are
## [share, sill above eave, height, half width].
## "sloping_buttresses" lists [side, width, projection at foot, rise, colour]. "climber"
## [from share, to share, rise] paints a vine from grade. "masonry_patches" lists
## [share, height above grade, width, colour]. "oval_light" [sill above grade, width, height]
## places a small oval window. "arch_trim" [share, half width, spring above grade, rise, colour]
## adds a broad arch over an opening. "rail_panels" lists first-floor bay shares. On a graded
## frontage "ground_at_bay" follows the ground at each opening, and "t" is a glazed timber door.
## Survey terraces can use "passages" [[share, width, height], ...] for several through arches.
## "face_stripes" [shares, colour, optional end share, optional end colour] paints lesenes,
## stringcourses and an end bay group. "dark_plinth" adds a low stone base.
## Measured details shared by either row form: "ridge_cross" gives the middle ridge rise
## by depth [[v, rise], ...]; "ridge_lights" are [share, depth, width, length] (optional round
## shape), and "ridge_dormers" are [share, depth, width, height] facing the nearest edge.
## "front_attic"/"yard_attic" glaze the end of that ridge. Grade rows can set "party_col"
## and "edge_coping" per side. "dormer_sheet" also colours grade dormer cheeks.
## "friezes" are [sill, height, ink, pattern]; "surrounds" colours painted window borders,
## "base_panels" is [ink, spacing], "stone_base" is the cellar cladding colour, and
## "cellar_bays" and "flower_boxes" give shares for cellar lights and planted window boxes.
## "braces" are sloping buttresses [share, width, projection, rise]; "awning_stripes" lists
## [left, right] shares for striped canopies. "fixtures" are [kind, share, rise, colour].
## "q" is also the ground opening kind for a square grated window (in the opening array).
## "yard_openings" and "yard_frame" dress a grade row's rear. "bare_yard" closes it at a party wall.
## "thick_stack" gives [share, depth, width, rise, plaster]. "sgraffito_scale" sizes the triangles.
## "court_gate" is [side, half opening, extension, crown rise, plaster].
## A survey "jetty" is [side, width share, projection].
## "window_pattern" gives survey faces economical "plain", "ribbon" or "triples" windows.
## "bay_span" [from, to] limits that row of windows to the exposed part of a face.
## "balcony_rail" colours the rail, "quoins" colours corner blocks and "ivy" dresses a blank face.
## "shop_awnings" lists [from share, to share, cloth colour].
## "dormer_groups" lists [shares, depth, width, height, "box"/"point"/"round", optional yard flag].
## "gable_roofs" lists [face, centre share, half width, eave, peak, run, plaster, optional attic windows].
## Faces are "front", "l" or "r". Gables begin at the wall and run inwards to meet the main roof.
const ROW_FILES := [
	preload("res://scripts/zamkowy_rows.gd"),
	preload("res://scripts/starowka_rows.gd"),
	preload("res://scripts/mariensztat_rows.gd"),
	preload("res://scripts/kanonia_rows.gd"),
	preload("res://scripts/dunaj_rows.gd"),
	preload("res://scripts/podwale_rows.gd"),
	preload("res://scripts/krakowskie_rows.gd"),
	preload("res://scripts/czackiego_rows.gd"),
]
const RH_LEAD := Color("#8b9094")  # the estate's sheet dormers
const RH_WHITE := Color("#efebe0")
const RH_CREAM := Color("#e4d9c0")
const RH_WALL := Color("#d9d0bd")  # fire walls and their copings
const RH_GLASS := Color("#46525d")
const RH_ZINC := Color("#7d8588")
const RH_PLUM := Color("#75636a")  # the painted sheet of the Zakrzewski yard side
const RH_COPPER := Color("#6d877b")
const RH_FELT := Color("#6d6c70")
const RH_TILE := Color("#b4513a")
const RH_DUST := Color("#b9ab98")
const RH_OLD_TILE := Color("#96584a")
const RH_FIRE := Color("#f2eee4")  # the whitewashed fire walls of Krakowskie Przedmieście
const RH_SIDE := Color("#b3a894")  # a bare side wall, greyer than its coping
const RH_PIPE := Color("#4b4a48")
const RH_OAK := Color("#4a3428")
const RH_ROOF_MODE := 0.3  # below 1: the shader's roof surfaces (ceramic courses on red, seams on the rest)

const RH_SIDES := {
	"rynek_dekerta": [
		{"no": 42, "q": [-859.9, -1760.1, -853.4, -1765.6, -867.8, -1782.7, -874.3, -1777.3], "col": "#626774", "base": "#565a66",
			"trim": "#e8e2d2", "back": "#a7a39a", "eave": 17.4, "rows": [[8.4, 1.8], [12.0, 1.5], [15.1, 1.5]], "x": [0.22, 0.49, 0.77], "hw": 0.5,
			"ground": [["s", 0.42, 1.1, 2.6], ["a", 0.8, 0.6, 2.1]], "quoin": true, "tile": "#bd5a3d",
			"hip": {"side": "l", "a": 0.0, "b": 11.5, "out": 17.4, "in": 24.0, "dormers": [3.5, 7.0, 10.5, 14.0, 17.5], "bays": 6},
			"chimneys": [[0.93, 9.0, 26.0, 0.8], [0.93, 14.0, 25.4, 0.7]]},
		{"no": 40, "q": [-853.4, -1765.6, -848.1, -1770.9, -862.5, -1787.1, -867.8, -1782.7], "col": "#e6d9b9", "base": "#c9bfae",
			"trim": "#f1ead6", "back": "#ddd3bd", "eave": 18.6, "rows": [[8.4, 2.1], [12.2, 2.1], [15.9, 1.9]], "x": [0.21, 0.5, 0.79], "hw": 0.78,
			"ground": [["a", 0.14, 0.45, 2.2], ["d", 0.42, 0.5, 2.1], ["w", 0.8, 0.5, 1.4]], "studs": [11.2, 14.9],
			"roof": [[0, 18.6], [10.3, 26.7], [20.6, 19.3]], "dormers": [[0.2, 1.6], [0.78, 1.6]], "tile": "#c05c3f",
			"lights": [[0.7, 14.0, 1.8, 2.6]], "chimneys": [[0.04, 12.0, 28.2, 0.7], [0.96, 8.0, 27.2, 0.7]]},
		{"no": 38, "q": [-848.1, -1770.9, -841.7, -1776.7, -857.3, -1794.0, -863.2, -1788.0], "col": "#a9a7b2", "base": "#b3aeae",
			"trim": "#e6e0d3", "back": "#c9c1b0", "eave": 19.2, "rows": [[8.8, 1.9], [12.5, 1.9], [16.3, 1.6]], "x": [0.18, 0.41, 0.64, 0.87], "hw": 0.52,
			"ground": [["p", 0.24, 0.85, 2.0], ["w", 0.52, 0.32, 0.7], ["a", 0.8, 0.75, 1.7]], "ledges": [11.4, 15.1], "sign": "MUZEUM",
			"roof": [[0, 19.2], [11.5, 25.9], [21.6, 20.2]], "dormers": [[0.36, 1.8], [0.78, 1.8]], "tile": "#c4603f",
			"lights": [[0.4, 15.0, 1.6, 2.2]], "chimneys": [[0.04, 9.0, 27.2, 0.8], [0.95, 14.0, 26.6, 0.8]]},
		{"no": 36, "q": [-841.7, -1776.7, -836.8, -1781.2, -853.8, -1801.7, -859.2, -1797.2], "col": "#cdb283", "base": "#454852",
			"trim": "#eadbb2", "back": "#cbb58d", "eave": 20.4, "rows": [[8.7, 1.6], [11.9, 1.8], [15.2, 1.5], [18.0, 1.7]], "x": [0.2, 0.51, 0.83], "hw": 0.5,
			"ground": [["p", 0.2, 0.6, 1.9], ["s", 0.68, 1.2, 2.6]], "base_top": 6.9, "panels": [7.6, 10.75, 14.2, 17.0], "panel_col": "#a5854f", "top_floor": [17.7, "#c79a4c"],
			"roof": [[0, 20.4], [8.5, 25.0], [8.5, 28.9, "w", 3], [13.2, 32.2], [18.0, 28.9], [18.0, 25.3, "w", 3], [25.8, 21.2]],
			"lantern": "#ecc877", "tile": "#c05a3e", "chimneys": [[0.06, 10.5, 33.0, 0.8], [0.94, 15.0, 32.6, 0.8]]},
		{"no": 34, "q": [-836.8, -1781.2, -832.2, -1785.7, -848.4, -1803.8, -852.5, -1800.2], "col": "#ab6c60", "base": "#b98476",
			"trim": "#dcc3a2", "back": "#c4a89c", "eave": 17.3, "rows": [[8.5, 1.8], [12.0, 1.5], [15.0, 1.5]], "x": [0.21, 0.5, 0.79], "hw": 0.52,
			"ground": [["s", 0.24, 0.85, 2.4], ["w", 0.5, 0.45, 1.0], ["a", 0.76, 0.45, 1.9]], "ledges": [11.0, 14.3], "quoin": true, "niche": 20.4,
			"roof": [[0, 20.4], [12.3, 25.0], [23.6, 18.7]], "tile": "#c65f3c", "lights": [[0.36, 9.0, 2.0, 3.4]],
			"chimneys": [[0.05, 14.0, 26.6, 0.8]]},
		{"no": 32, "q": [-832.2, -1785.7, -825.9, -1791.7, -843.9, -1813.2, -850.4, -1806.6], "col": "#7b8070", "base": "#8a8b7b",
			"trim": "#e9e4d4", "back": "#a9a898", "eave": 21.0, "rows": [[9.4, 1.9], [13.7, 1.7], [17.3, 1.3]], "x": [0.17, 0.39, 0.61, 0.83], "hw": 0.5,
			"ground": [["s", 0.24, 1.2, 2.5], ["d", 0.55, 0.5, 2.0], ["p", 0.8, 0.95, 2.1]], "ledges": [11.7, 15.9], "rounds": 19.9, "scroll": 1.5,
			"roof": [[0, 21.0], [1.0, 20.6, "f"], [27.8, 20.9, "f"]], "flat": true, "chimneys": [[0.4, 11.0, 24.0, 0.9], [0.6, 6.5, 23.0, 0.8]]},
		{"no": 30, "q": [-825.9, -1791.7, -820.7, -1796.5, -838.0, -1816.7, -843.2, -1812.4], "col": "#c9644e", "base": "#cf7259",
			"trim": "#f0d9c6", "back": "#c9927c", "eave": 19.2, "rows": [[8.5, 1.8], [12.3, 1.9], [16.6, 1.4]], "x": [0.21, 0.52, 0.84], "hw": 0.55,
			"ground": [["s", 0.36, 1.2, 1.5], ["d", 0.7, 0.4, 2.2], ["a", 0.9, 0.32, 2.2]], "ledges": [11.2],
			"roof": [[0, 19.2], [2.4, 20.6], [6.0, 22.7, "z"], [10.2, 25.0], [10.2, 28.7, "w", 4], [13.9, 31.8], [18.0, 28.7], [18.0, 25.4, "w", 3], [26.4, 21.0, "z"]],
			"dormers": [[0.2, 2.6, 1.5], [0.5, 2.6, 1.5], [0.8, 2.6, 1.5]], "lantern": "#ecc98c", "tile": "#c55b3f",
			"chimneys": [[0.05, 13.9, 33.2, 0.7]]},
		{"no": 28, "q": [-820.7, -1796.5, -815.0, -1801.8, -831.4, -1822.2, -838.0, -1816.7], "col": "#bcc1b4", "base": "#c0c4b8",
			"trim": "#efece3", "back": "#bdb9af", "eave": 17.0, "rows": [[9.2, 1.7], [13.2, 1.8]], "x": [0.17, 0.45, 0.75], "hw": 0.5,
			"ground": [["a", 0.18, 0.5, 1.7], ["d", 0.42, 0.45, 2.1], ["s", 0.75, 1.0, 1.0]], "obelisks": true, "tile": "#8f4a40",
			"hip": {"side": "r", "a": 6.0, "b": 26.2, "out": 17.4, "in": 25.6, "dormers": [7.0, 11.0, 15.0, 19.0], "bays": 7},
			"chimneys": [[0.08, 16.0, 27.5, 0.9]]},
	],
	"rynek_barssa": [
		{"no": 26, "q": [-814.0, -1811.5, -807.5, -1802.9, -791.4, -1817.4, -799.2, -1825.1], "col": "#e9c3b0", "base": "#dcb3a2",
			"trim": "#f2e8dc", "back": "#d6bfae", "eave": 18.9, "rows": [[8.9, 2.0], [12.4, 1.8], [16.0, 1.5]], "x": [0.12, 0.31, 0.5, 0.69, 0.88], "hw": 0.52,
			"ground": [["s", 0.24, 1.6, 2.4], ["a", 0.5, 0.55, 2.0], ["s", 0.78, 1.6, 2.4]], "ledges": [11.6, 15.3], "tile": "#b1503d",
			"hip": {"side": "l", "a": 7.0, "b": 15.0, "out": 18.9, "in": 25.2, "dormers": [6.0, 11.0, 16.0], "bays": 5},
			"chimneys": [[0.95, 11.0, 27.0, 0.8]]},
		{"no": 24, "q": [-807.5, -1802.9, -803.4, -1797.7, -786.6, -1812.1, -791.4, -1817.4], "col": "#dcb67f", "base": "#d3a873",
			"trim": "#f0e6d2", "back": "#cdb693", "eave": 20.4, "rows": [[8.8, 2.1], [13.3, 1.9], [17.5, 1.5]], "x": [0.22, 0.5, 0.79], "hw": 0.55,
			"ground": [["a", 0.22, 0.4, 1.9], ["w", 0.72, 0.8, 1.3]], "ledges": [8.2, 12.2, 16.6],
			"roof": [[0, 20.4], [3.2, 22.6, "z"], [7.6, 26.0], [7.6, 29.4, "w", 3], [10.8, 32.0], [14.3, 29.4], [14.3, 26.0, "w", 3], [22.0, 21.2]],
			"dormers": [[0.28, 0.5, 1.4], [0.72, 0.5, 1.4]], "lantern": "#f0ece2", "chimneys": [[0.05, 9.0, 33.4, 0.8], [0.05, 13.0, 32.6, 0.8]]},
		{"no": 22, "q": [-803.4, -1797.7, -799.4, -1792.6, -782.1, -1807.2, -786.6, -1812.1], "col": "#d9a766", "base": "#cf9a63",
			"trim": "#efe2c8", "back": "#c9a87e", "eave": 19.3, "rows": [[9.1, 1.9], [12.6, 1.8], [16.2, 1.6]], "x": [0.19, 0.49, 0.8], "hw": 0.52,
			"ground": [["w", 0.3, 0.75, 1.3], ["a", 0.76, 0.85, 1.9]], "ledges": [8.4, 11.7, 14.8, 18.2],
			"roof": [[0, 19.3], [3.4, 21.7, "z"], [7.4, 24.6], [7.4, 27.4, "w", 3], [10.8, 29.8], [14.0, 27.6], [14.0, 24.6, "w", 3], [22.0, 20.0]],
			"dormers": [[0.27, 0.6, 1.4], [0.7, 0.6, 1.4]], "lantern": "#ead9bd", "chimneys": [[0.95, 9.0, 31.0, 0.8]]},
		{"no": 20, "q": [-799.4, -1792.6, -793.9, -1785.8, -776.3, -1800.8, -782.1, -1807.2], "col": "#d87b5c", "base": "#d98a68",
			"trim": "#edcbb2", "frame": "#5d4436", "back": "#c98f77", "eave": 18.8, "rows": [[8.8, 1.9], [12.6, 2.0], [16.2, 1.6]], "x": [0.18, 0.47, 0.76], "hw": 0.62,
			"ground": [["p", 0.21, 0.9, 2.0], ["p", 0.77, 0.8, 1.7]], "ledges": [8.0, 11.5, 15.3],
			"roof": [[0, 18.8], [3.0, 21.0, "z"], [7.0, 24.4], [7.0, 26.4, "w", 3], [10.4, 28.9], [14.6, 26.0], [14.6, 24.3, "w", 3], [22.8, 19.9]],
			"dormers": [[0.24, 0.5, 1.6], [0.5, 0.5, 1.6], [0.76, 0.5, 1.6]], "lantern": "#e9e0d2", "chimneys": [[0.05, 8.5, 30.2, 0.9], [0.95, 12.0, 29.8, 0.8]]},
		{"no": 18, "q": [-793.9, -1785.8, -788.2, -1778.9, -770.7, -1793.3, -776.3, -1800.8], "col": "#eee3c8", "base": "#e4d6ba",
			"trim": "#f6f0e0", "back": "#d8ccb4", "eave": 17.9, "rows": [[8.6, 2.1], [12.4, 1.9], [15.7, 1.5]], "x": [0.12, 0.37, 0.63, 0.88], "hw": 0.52,
			"ground": [["a", 0.26, 0.85, 1.8], ["w", 0.6, 0.6, 1.6], ["a", 0.84, 0.6, 1.9]], "ledges": [7.8], "gable": 3.5,
			"roof": [[0, 18.0], [1.2, 19.0, "c"], [7.6, 24.0], [7.6, 27.3, "w", 2], [11.0, 30.0], [14.8, 27.4], [14.8, 24.0, "w", 3], [22.8, 17.9]],
			"lantern": "#f1ede2", "chimneys": [[0.95, 9.5, 31.4, 0.9]], "lights": [[0.2, 5.4, 0.8, 1.1], [0.8, 5.4, 0.8, 1.1]]},
		{"no": 16, "q": [-788.2, -1778.9, -784.4, -1774.4, -766.9, -1788.2, -770.7, -1793.3], "col": "#d59f86", "base": "#cf9880",
			"trim": "#eed9c6", "back": "#caa690", "eave": 17.7, "rows": [[8.1, 1.7], [11.8, 1.7], [15.0, 1.4]], "x": [0.19, 0.5, 0.81], "hw": 0.46,
			"ground": [["s", 0.36, 1.0, 2.0], ["a", 0.85, 0.42, 1.5]], "ledges": [7.4, 10.9, 14.2],
			"roof": [[0, 17.7], [3.4, 20.3, "z"], [8.6, 24.7], [8.6, 26.7, "w", 2], [10.6, 27.9], [13.6, 26.4], [13.6, 23.9, "w", 2], [22.0, 17.9]],
			"dormers": [[0.32, 0.6, 1.4], [0.68, 0.6, 1.4]], "lantern": "#d9d3c8", "chimneys": [[0.06, 10.5, 29.2, 0.8]]},
		{"no": 14, "q": [-784.4, -1774.4, -780.7, -1770.1, -763.3, -1784.0, -766.9, -1788.2], "col": "#cf9f98", "base": "#c4958c",
			"trim": "#eadfd6", "back": "#c7a9a0", "eave": 18.2, "rows": [[8.5, 2.1], [12.2, 2.1], [15.9, 1.6]], "x": [0.25, 0.75], "hw": 0.7,
			"ground": [["s", 0.36, 1.2, 2.2], ["a", 0.84, 0.42, 1.8]], "panels": [11.0, 14.7], "panel_col": "#a8736f",
			"roof": [[0, 18.2], [1.4, 19.2], [3.6, 20.9, "z"], [8.2, 23.9], [8.2, 27.0, "w", 2], [10.7, 28.1], [13.6, 26.6], [13.6, 23.5, "w", 2], [22.4, 18.4]],
			"dormers": [[0.27, 1.4, 1.5], [0.73, 1.4, 1.5]], "lantern": "#efe7da", "chimneys": [[0.94, 9.6, 29.6, 0.8]]},
		{"no": 12, "q": [-780.7, -1770.1, -775.3, -1763.9, -758.5, -1778.3, -763.3, -1784.0], "col": "#e0a56a", "base": "#dfb887",
			"trim": "#f0e2cc", "back": "#d1a77b", "eave": 18.0, "rows": [[8.6, 1.9], [12.0, 1.7], [15.2, 1.6]], "x": [0.2, 0.49, 0.79], "hw": 0.55,
			"ground": [["s", 0.22, 0.95, 2.1], ["s", 0.52, 0.95, 2.1], ["a", 0.88, 0.55, 1.6]], "ledges": [7.3],
			"roof": [[0, 18.0], [1.4, 18.9], [3.6, 20.6, "z"], [8.0, 23.3], [8.0, 26.0, "w", 3], [10.5, 27.2], [13.4, 25.6], [13.4, 23.0, "w", 3], [21.6, 18.4]],
			"dormers": [[0.2, 1.4, 1.5], [0.5, 1.4, 1.5], [0.8, 1.4, 1.5]], "lantern": "#e4dccb", "chimneys": [[0.05, 9.0, 29.0, 0.8]]},
		{"no": 10, "q": [-775.3, -1763.9, -769.2, -1757.9, -752.9, -1771.7, -758.5, -1778.3], "col": "#cbd0c0", "base": "#bfc4b4",
			"trim": "#f1eee2", "back": "#bfc0b2", "eave": 19.4, "rows": [[9.0, 2.1], [12.9, 2.0], [16.7, 1.8]], "x": [0.16, 0.46, 0.77], "hw": 0.62,
			"ground": [["s", 0.2, 1.1, 2.4], ["d", 0.47, 0.8, 2.4], ["s", 0.78, 1.1, 2.4]], "ledges": [8.2], "hood": true, "balcony": 8.6,
			"roof": [[0, 19.4], [0.9, 20.5, "c"], [9.6, 28.7], [13.4, 27.3], [13.4, 24.6, "w", 3], [21.0, 20.4]],
			"dormers": [[0.5, 2.2, 2.0]], "lantern": "#ddd9cb", "tile": "#b24f3a", "chimneys": [[0.03, 8.5, 30.6, 0.9], [0.97, 8.5, 30.4, 0.9]]},
		{"no": 8, "q": [-769.2, -1757.9, -764.3, -1752.3, -748.2, -1766.0, -752.9, -1771.7], "col": "#dcae6c", "base": "#d79f5f",
			"trim": "#f0e4cc", "back": "#c9a26c", "eave": 18.6, "rows": [[9.0, 2.0], [12.6, 1.6], [16.0, 1.2]], "x": [0.15, 0.49, 0.83], "hw": 0.55,
			"ground": [["a", 0.16, 0.5, 1.9], ["w", 0.5, 0.35, 0.9], ["a", 0.83, 0.5, 1.8]], "ledges": [8.4, 11.6, 15.0], "panels": [14.5], "panel_col": "#a97b45",
			"roof": [[0, 18.6], [0.8, 19.4, "z"], [9.4, 27.4], [13.0, 25.5], [13.0, 22.6, "w", 3], [21.2, 18.4]],
			"dormers": [[0.3, 1.2, 1.7], [0.64, 1.2, 1.7]], "lantern": "#e6dcc6", "chimneys": [[0.96, 10.5, 29.4, 0.8]]},
		{"no": 6, "q": [-764.3, -1752.3, -760.4, -1748.1, -744.4, -1762.2, -748.2, -1766.0], "col": "#a7a9b8", "base": "#a39ba3",
			"trim": "#e9e4da", "back": "#b4b1ae", "eave": 20.4, "rows": [[8.7, 2.0], [12.3, 1.7], [15.4, 1.6], [18.3, 1.3]], "x": [0.3, 0.72], "hw": 0.55,
			"ground": [["s", 0.3, 0.9, 1.9], ["a", 0.72, 0.55, 1.9]], "ledges": [11.9, 17.7], "quoin": true, "top_floor": [17.9, "#eee0c6"],
			"roof": [[0, 20.4], [11.0, 28.1], [16.4, 25.6], [16.4, 23.9, "w", 2], [21.4, 22.6]],
			"dormers": [[0.5, 3.0, 1.4]], "lantern": "#dcd6c8", "chimneys": [[0.05, 9.5, 29.6, 0.7]]},
		{"no": 4, "q": [-760.4, -1748.1, -756.3, -1743.6, -740.6, -1758.4, -744.4, -1762.2], "col": "#c3897b", "base": "#a98379",
			"trim": "#ecdcce", "back": "#b89385", "eave": 20.4, "rows": [[8.7, 2.0], [12.3, 1.7], [15.4, 1.6], [18.3, 1.3]], "x": [0.24, 0.7], "hw": 0.55,
			"ground": [["w", 0.24, 0.5, 1.2], ["a", 0.76, 0.6, 1.9]], "ledges": [11.9, 17.7], "top_floor": [17.9, "#c9bdb0"],
			"roof": [[0, 20.4], [6.6, 24.6], [6.6, 27.4, "w", 2], [10.8, 29.6], [13.6, 27.2], [13.6, 24.4, "w", 2], [21.4, 20.5]],
			"dormers": [[0.28, 1.4, 1.2], [0.72, 1.4, 1.2]], "lantern": "#efe8dc", "chimneys": [[0.95, 9.0, 31.0, 0.7]]},
		{"no": 2, "q": [-756.3, -1743.6, -750.8, -1737.7, -734.8, -1752.0, -740.6, -1758.4], "col": "#dcb76a", "base": "#cfab67",
			"trim": "#ead7a8", "frame": "#8c4a34", "back": "#cbb07a", "eave": 18.6, "rows": [[8.9, 1.7], [12.7, 1.7], [16.2, 1.7]], "x": [0.18, 0.47, 0.76], "hw": 0.64,
			"ground": [["w", 0.22, 0.6, 1.3], ["a", 0.55, 0.6, 1.8]], "tile": "#cb6440",
			"hip": {"side": "r", "a": 7.6, "b": 14.6, "out": 18.8, "in": 24.5, "dormers": [8.0, 13.0], "bays": 5}, "front_dormers": [0.2, 0.5],
			"chimneys": [[0.05, 11.0, 26.4, 0.8]]},
	],
	"rynek_zakrzewski": [
		{"no": 1, "q": [-758.7, -1725.4, -765.0, -1719.7, -750.7, -1703.0, -744.4, -1708.4], "col": "#c8b46a", "base": "#cf8a5c",
			"trim": "#c9603c", "back": "#d19a3e", "eave": 21.2, "rows": [[8.4, 2.3], [12.5, 2.0], [16.1, 1.7], [19.2, 1.3]], "x": [0.2, 0.5, 0.78], "hw": 0.58,
			"ground": [["a", 0.32, 0.85, 1.5], ["a", 0.68, 0.6, 1.5]], "ledges": [7.4, 11.3, 15.2], "panels": [18.3], "panel_col": "#8c6a33",
			"roof": [[0, 21.2], [5.6, 27.0], [5.6, 30.3, "w", 2], [8.6, 32.0], [11.6, 30.4], [11.6, 27.3, "w", 2], [21.8, 21.6]],
			"lantern": "#eee9dc", "chimneys": [[0.05, 7.6, 33.4, 1.5], [0.95, 10.0, 33.2, 1.5]], "lights": [[0.5, 16.5, 1.2, 2.4]]},
		{"no": 3, "q": [-765.0, -1719.7, -770.2, -1715.1, -754.9, -1697.4, -749.7, -1701.9], "col": "#b9b7b0", "base": "#8f9698",
			"trim": "#e4dfd2", "back": "#b8487e", "eave": 17.7, "rows": [[8.0, 2.1], [11.7, 2.1], [15.0, 2.0]], "x": [0.18, 0.49, 0.8], "hw": 0.72,
			"ground": [["p", 0.38, 0.85, 1.5], ["p", 0.8, 0.6, 1.5]], "studs": [11.0, 14.2],
			"roof": [[0, 17.7], [10.4, 27.3], [18.6, 21.6], [23.4, 18.8, "z"]], "sheet": "#75636a", "dormers": [[0.5, 3.5, 1.8]],
			"yard_dormers": [[0.2, 20.2], [0.5, 20.2], [0.8, 20.2]], "lights": [[0.5, 12.4, 3.6, 2.4], [0.3, 16.0, 0.7, 1.0], [0.7, 16.0, 0.7, 1.0]],
			"chimneys": [[0.04, 11.0, 29.4, 1.7], [0.96, 9.0, 28.8, 1.4]]},
		{"no": 5, "q": [-770.2, -1715.1, -775.9, -1709.9, -760.2, -1691.8, -754.9, -1697.4], "col": "#b98a4d", "base": "#7a5b3c",
			"trim": "#e2cf9f", "back": "#d99a55", "eave": 18.0, "rows": [[8.6, 1.9], [12.2, 1.9], [15.7, 1.6]], "x": [0.19, 0.5, 0.81], "hw": 0.6,
			"ground": [["a", 0.2, 0.6, 1.6], ["s", 0.64, 1.6, 2.4]], "ledges": [7.6, 11.4],
			"roof": [[0, 18.0], [3.4, 21.0, "z"], [10.0, 27.0], [18.8, 21.3], [23.4, 18.6, "z"]], "dormers": [[0.2, 0.7, 1.6], [0.5, 0.7, 1.6], [0.8, 0.7, 1.6]],
			"yard_dormers": [[0.32, 20.2], [0.7, 20.2]], "chimneys": [[0.04, 11.4, 30.6, 1.9], [0.96, 12.5, 29.0, 1.7], [0.04, 15.5, 27.0, 1.4]]},
		{"no": 7, "q": [-775.9, -1709.9, -780.8, -1705.0, -766.0, -1687.1, -760.2, -1691.8], "col": "#7c4236", "base": "#5b3a32",
			"trim": "#d9cbb2", "back": "#dcd0ba", "eave": 17.8, "rows": [[8.1, 1.9], [11.7, 1.9], [15.0, 1.7]], "x": [0.15, 0.48, 0.82], "hw": 0.55,
			"ground": [["a", 0.26, 0.7, 1.2], ["p", 0.72, 0.9, 1.4]], "ledges": [10.6, 14.4],
			"roof": [[0, 17.8], [3.4, 20.8, "z"], [9.6, 26.7], [18.4, 21.4], [22.8, 19.0, "z"]], "dormers": [[0.32, 0.7, 1.6], [0.7, 0.7, 1.6]],
			"yard_dormers": [[0.3, 19.8], [0.72, 19.8]], "lights": [[0.46, 11.4, 3.4, 2.2], [0.3, 15.6, 0.7, 1.0], [0.6, 15.6, 0.7, 1.0]],
			"chimneys": [[0.04, 11.0, 29.0, 1.9]]},
		{"no": 9, "q": [-780.8, -1705.0, -785.6, -1700.2, -771.9, -1682.6, -766.0, -1687.1], "col": "#b98b96", "base": "#b08a90",
			"trim": "#e6d3cc", "back": "#e3d8bf", "eave": 17.7, "rows": [[8.4, 1.9], [12.1, 2.0], [15.4, 1.7]], "x": [0.17, 0.5, 0.84], "hw": 0.55,
			"ground": [["s", 0.3, 1.2, 1.7], ["a", 0.8, 0.5, 1.4]], "ledges": [10.9, 14.4],
			"roof": [[0, 17.7], [10.2, 28.0], [22.6, 19.3]], "dormers": [[0.3, 1.4, 1.6], [0.7, 1.4, 1.6]],
			"yard_dormers": [[0.26, 19.4], [0.66, 19.4]], "chimneys": [[0.05, 11.5, 30.6, 1.7], [0.2, 12.0, 29.4, 1.4]], "lights": [[0.72, 11.8, 2.0, 1.0]]},
		{"no": 11, "q": [-785.6, -1700.2, -791.7, -1693.9, -777.7, -1677.8, -771.9, -1682.6], "col": "#c9c5bf", "base": "#bdb8b2",
			"trim": "#eae6dc", "back": "#e8dcc0", "eave": 18.0, "rows": [[8.9, 1.5], [12.2, 1.7], [15.6, 1.4]], "x": [0.17, 0.48, 0.79], "hw": 0.6,
			"ground": [["w", 0.18, 0.75, 1.9], ["d", 0.48, 0.45, 2.0], ["w", 0.78, 0.75, 1.9]], "ledges": [8.4, 11.3, 14.8],
			"roof": [[0, 18.0], [10.0, 28.7], [18.2, 22.4], [22.6, 19.2, "z"]], "sheet": "#75636a", "dormers": [[0.5, 1.6, 1.7]],
			"yard_dormers": [[0.2, 19.6], [0.5, 19.6], [0.8, 19.6]], "lights": [[0.45, 11.6, 4.6, 2.4], [0.3, 15.4, 0.7, 1.1], [0.5, 15.4, 0.7, 1.1], [0.7, 15.4, 0.7, 1.1]],
			"fire": [0.96, 5.5, 14.5, 31.6, 4], "chimneys": [[0.04, 11.0, 31.0, 1.9]]},
		{"no": 13, "q": [-791.7, -1693.9, -797.5, -1689.0, -785.0, -1672.8, -777.7, -1677.8], "col": "#c9a27e", "base": "#b98f63",
			"trim": "#e6d3b2", "back": "#dccaa6", "eave": 16.2, "rows": [[7.9, 1.6], [11.6, 1.6]], "x": [0.18, 0.62], "hw": 0.6,
			"ground": [["a", 0.16, 0.55, 1.5], ["s", 0.62, 1.3, 1.7]], "ledges": [7.0], "tile": "#c05a3f", "side_col": "#e2bf86",
			"hip": {"side": "r", "a": 0.0, "b": 14.0, "out": 16.6, "in": 24.6, "dormers": [2.8, 5.4, 8.0, 10.6, 13.2], "bays": 7},
			"chimneys": [[0.2, 8.0, 27.0, 1.7]]},
	],
	"rynek_kollataj": [
		{"no": 15, "q": [-803.8, -1684.1, -806.6, -1693.4, -823.6, -1678.6, -817.4, -1671.2], "col": "#8f2f36", "base": "#6f2830",
			"trim": "#efe8dc", "back": "#a9484a", "eave": 18.8, "rows": [[9.3, 2.2], [13.2, 2.0], [16.5, 1.7]], "x": [0.2, 0.5, 0.8], "hw": 0.62,
			"ground": [["s", 0.3, 1.1, 2.0], ["a", 0.76, 0.8, 1.8]], "ledges": [8.5], "tile": "#b14c3b", "side_col": "#8f2f36",
			"hip": {"side": "l", "a": 7.5, "b": 15.5, "out": 18.9, "in": 26.8, "dormers": [4.6, 6.8, 9.0, 13.6], "row": 0.3, "bays": 6, "cellar": true},
			"chimneys": [[0.88, 13.0, 28.6, 1.0]]},
		{"no": 17, "q": [-806.6, -1693.4, -812.5, -1699.8, -829.6, -1685.0, -823.6, -1678.6], "col": "#cf9f56", "base": "#8f6a4c",
			"trim": "#ecd9ae", "back": "#e6d2a0", "eave": 18.9, "rows": [[9.0, 2.6], [13.2, 2.2], [16.5, 2.0]], "x": [0.22, 0.5, 0.79], "hw": 0.74,
			"ground": [["a", 0.2, 0.7, 1.8], ["s", 0.64, 1.7, 2.6]], "ledges": [12.0, 12.9], "band": [7.8, 8.5],
			"roof": [[0, 18.9], [2.0, 20.4], [5.0, 23.0, "z"], [9.4, 27.0], [13.0, 24.9, "c"], [17.4, 22.4], [21.6, 20.2, "c"], [22.8, 19.6]],
			"dormers": [[0.24, 2.2, 1.7], [0.52, 2.2, 1.7], [0.8, 2.2, 1.7]], "yard_dormers": [[0.3, 20.4], [0.55, 20.4], [0.8, 20.4]],
			"tile": "#cd6640", "chimneys": [[0.04, 10.5, 29.4, 1.0], [0.96, 9.0, 29.0, 0.9]]},
		{"no": 19, "q": [-812.5, -1699.8, -819.8, -1707.7, -836.6, -1692.4, -829.6, -1685.0], "col": "#cc7f78", "base": "#bd7872",
			"trim": "#ecd2c6", "back": "#d3cab6", "eave": 18.9, "rows": [[9.5, 2.0], [13.1, 2.2], [16.6, 1.7]], "x": [0.18, 0.5, 0.84], "hw": 0.62,
			"ground": [["s", 0.2, 1.1, 2.2], ["d", 0.5, 0.7, 2.6], ["s", 0.82, 1.1, 2.2]], "ledges": [8.6], "medals": true, "balcony": 8.8,
			"roof": [[0, 18.9], [2.4, 20.8], [4.6, 22.4, "z"], [10.6, 27.8], [12.6, 26.4], [16.0, 24.2, "c"], [22.8, 20.0]],
			"dormers": [[0.16, 2.6, 1.6], [0.5, 2.6, 1.6], [0.82, 2.6, 1.6]], "yard_dormers": [[0.24, 19.6], [0.38, 19.6]], "tile": "#cd6640",
			"chimneys": [[0.04, 11.0, 29.8, 1.1], [0.55, 17.0, 27.0, 0.8]]},
		{"no": 21, "q": [-819.8, -1707.7, -825.0, -1713.6, -843.5, -1699.0, -836.6, -1692.4], "col": "#a68f9a", "base": "#a08a92",
			"trim": "#ddcfcb", "back": "#e6bf9e", "eave": 18.0, "rows": [[9.0, 1.6], [12.5, 1.7], [15.6, 1.7]], "x": [0.2, 0.51, 0.84], "hw": 0.52,
			"ground": [["w", 0.22, 0.55, 1.2], ["a", 0.5, 0.6, 1.6], ["w", 0.8, 0.55, 1.2]], "ledges": [8.2],
			"roof": [[0, 18.0], [5.0, 21.4], [8.6, 24.0, "z"], [12.4, 26.5], [23.6, 19.2]], "yard_dormers": [[0.3, 20.0], [0.72, 20.0]],
			"lights": [[0.2, 13.6, 0.8, 1.2], [0.5, 13.6, 0.8, 1.2], [0.8, 13.6, 0.8, 1.2], [0.28, 17.0, 0.9, 1.5], [0.76, 17.0, 0.9, 1.5]], "tile": "#cb6340",
			"chimneys": [[0.96, 12.0, 29.4, 1.1]]},
		{"no": "21A", "q": [-825.0, -1713.6, -830.3, -1719.8, -848.8, -1704.3, -843.5, -1699.0], "col": "#e0bfa4", "base": "#cda18a",
			"trim": "#efdfcc", "back": "#eceae4", "eave": 18.3, "rows": [[8.9, 2.3], [12.6, 2.1], [15.8, 1.7]], "x": [0.18, 0.5, 0.83], "hw": 0.72,
			"ground": [["s", 0.2, 0.9, 1.8], ["a", 0.46, 0.65, 1.6], ["s", 0.8, 1.1, 1.8]], "ledges": [8.3, 11.6, 14.9], "panels": [14.945], "panel_col": "#b98e76",
			"roof": [[0, 18.3], [1.6, 19.4], [3.8, 21.0, "z"], [8.8, 24.0], [8.8, 27.0, "w", 3], [12.4, 29.8], [15.8, 27.6], [15.8, 24.4, "w", 3], [24.0, 19.0]],
			"dormers": [[0.22, 1.8, 1.5], [0.5, 1.8, 1.5], [0.8, 1.8, 1.5]], "yard_dormers": [[0.16, 20.2], [0.5, 20.2], [0.84, 20.2]], "lantern": "#f0eee8",
			"lights": [[0.22, 18.0, 0.8, 1.2], [0.5, 18.0, 1.3, 1.2], [0.78, 18.0, 0.8, 1.2]], "tile": "#cd6841", "chimneys": [[0.96, 12.0, 31.8, 1.0]]},
		{"no": 23, "q": [-830.3, -1719.8, -835.6, -1725.9, -854.5, -1710.6, -849.8, -1705.4], "col": "#d9826a", "base": "#a8705f",
			"trim": "#ecc9b4", "back": "#e2d8c2", "eave": 22.0, "rows": [[9.1, 1.9], [12.9, 1.9], [16.4, 1.8], [19.8, 1.5]], "x": [0.17, 0.52, 0.8], "hw": 0.62,
			"ground": [["w", 0.18, 0.7, 1.3], ["a", 0.54, 0.65, 1.7], ["w", 0.84, 0.6, 1.3]], "ledges": [8.3, 12.2],
			"roof": [[0, 22.0], [8.8, 27.7], [8.8, 31.2, "w", 2], [12.0, 33.2], [15.2, 31.4], [15.2, 28.1, "w", 2], [24.6, 22.6]],
			"dormers": [[0.2, 3.0, 1.0]], "yard_dormers": [[0.3, 20.2], [0.7, 20.2]], "lantern": "#f1efea", "tile": "#cf6a42",
			"lights": [[0.3, 17.2, 1.1, 1.6], [0.7, 17.2, 1.1, 1.6]], "chimneys": [[0.06, 10.4, 35.4, 1.3], [0.94, 10.4, 35.6, 1.3], [0.5, 13.6, 34.0, 0.8]]},
		{"no": 25, "q": [-835.6, -1725.9, -840.8, -1731.3, -859.8, -1716.2, -854.5, -1710.6], "col": "#b98a68", "base": "#a37a5c",
			"trim": "#dcc4a4", "back": "#ddd5c4", "eave": 21.4, "rows": [[8.6, 2.4], [12.9, 2.1], [16.3, 2.0], [19.3, 1.3]], "x": [0.22, 0.52, 0.82], "hw": 0.76,
			"ground": [["s", 0.2, 0.9, 1.9], ["a", 0.52, 0.7, 1.8], ["s", 0.84, 0.9, 1.9]], "ledges": [8.2, 11.8, 15.6], "arched_top": true,
			"roof": [[0, 21.4], [9.2, 26.2], [9.2, 28.5, "w", 3], [13.2, 30.7], [16.6, 29.2], [16.6, 26.6, "w", 3], [24.4, 22.2]],
			"dormers": [[0.5, 3.2, 1.3]], "lantern": "#efece4", "tile": "#cc6640", "chimneys": [[0.95, 12.0, 32.6, 1.0]],
			"lights": [[0.3, 21.0, 0.6, 1.0], [0.75, 21.0, 0.6, 1.0]]},
		{"no": 27, "q": [-840.8, -1731.3, -847.1, -1738.6, -866.2, -1723.6, -859.8, -1716.2], "col": "#e2c08a", "base": "#a98d73",
			"trim": "#efe0c0", "back": "#e4d9c2", "eave": 18.4, "rows": [[9.0, 2.2], [12.7, 2.0], [16.0, 1.8]], "x": [0.25, 0.55, 0.86], "hw": 0.6, "head": "seg",
			"ground": [["s", 0.24, 1.2, 2.6], ["d", 0.55, 0.7, 2.6], ["s", 0.84, 0.9, 2.6]], "band": [7.6, 8.2], "stone_dormer": true,
			"roof": [[0, 18.4], [3.0, 20.2], [6.0, 22.2, "z"], [13.4, 26.6], [20.4, 22.0], [24.6, 19.4, "z"]],
			"dormers": [[0.24, 3.2, 1.6], [0.84, 3.2, 1.6]], "yard_dormers": [[0.3, 21.2], [0.52, 21.2], [0.74, 21.2]], "tile": "#cb6440",
			"cabin": [0.05, 0.42, 9.8, 15.6, 28.2, 29.8], "lantern": "#eae4d6", "chimneys": [[0.04, 13.0, 30.8, 1.0], [0.96, 12.0, 28.6, 0.9]]},
		{"no": 29, "q": [-847.1, -1738.6, -852.8, -1745.3, -872.2, -1730.7, -866.2, -1723.6], "col": "#c4bcd0", "base": "#c3bccb",
			"trim": "#ebe6ea", "back": "#eae7e0", "eave": 17.0, "rows": [[8.4, 2.1], [11.7, 1.7], [14.5, 1.6]], "x": [0.2, 0.5, 0.79], "hw": 0.6,
			"ground": [["w", 0.21, 0.85, 1.7], ["d", 0.5, 0.5, 2.2], ["w", 0.78, 0.85, 1.7]], "ledges": [8.0],
			"roof": [[0, 17.0], [9.0, 22.8], [9.0, 26.1, "w", 3], [12.6, 28.9], [16.2, 26.2], [16.2, 22.7, "w", 3], [25.0, 17.8]],
			"lantern": "#f1efea", "tile": "#cd6641", "lights": [[0.24, 20.6, 1.2, 0.9], [0.5, 20.6, 1.2, 0.9], [0.76, 20.6, 1.2, 0.9]],
			"chimneys": [[0.04, 11.4, 31.0, 1.0], [0.96, 11.4, 30.6, 1.0]]},
		{"no": 31, "q": [-852.8, -1745.3, -859.3, -1753.0, -877.7, -1739.2, -872.2, -1730.7], "col": "#d3d0d0", "base": "#c3bfbd",
			"trim": "#a5a1a2", "back": "#d9d5cc", "eave": 17.8, "rows": [[8.6, 2.0], [11.9, 1.8], [15.0, 1.8]], "x": [0.24, 0.52, 0.8], "hw": 0.55,
			"ground": [["p", 0.2, 0.65, 1.9], ["s", 0.72, 1.1, 1.7]], "ledges": [10.9, 14.2], "attic": 1.8, "tile": "#a9493c",
			"hip": {"side": "r", "a": 6.5, "b": 23.0, "out": 18.6, "in": 26.2, "dormers": [6.0, 10.0, 14.0, 18.0], "bays": 6},
			"chimneys": [[0.08, 12.0, 28.0, 0.9]]},
	],
}


func _find_rynek_houses() -> void:
	for key: String in RH_SIDES:
		var zones: Array = []
		var rings: Array[PackedVector2Array] = []
		for h: Dictionary in RH_SIDES[key]:
			var ring := _rh_ring(h)
			rings.append(ring)
			zones.append(ring)
		_add_site(key, zones)
		sites[-1]["box"] = (sites[-1]["box"] as Rect2).grow(1.2)
		sites[-1]["pick_rings"] = rings
	for table in ROW_FILES:
		for key: String in table.SITES:
			var d: Dictionary = table.SITES[key]
			var zones: Array = []
			for z: Array in d["zones"]:
				zones.append(_pts(z))
			_add_site(key, zones)
			sites[-1]["box"] = (sites[-1]["box"] as Rect2).grow(1.2)
			var rings: Array[PackedVector2Array] = []
			for h: Dictionary in d["rows"]:
				rings.append(_rh_ring(h))
			sites[-1]["pick_rings"] = rings
			sites[-1]["replaces_photo_fronts"] = d.get("pf", [])
			sites[-1]["house_rows"] = d["rows"]


func _rh_ring(h: Dictionary) -> PackedVector2Array:
	return _pts(h.get("ring", h["q"]))


var _mz_parts: RefCounted
var _slab_chimneys := false  # Mariensztat's estate has long chimney slabs, the Old Town square stacks


func _build_rynek_houses(site: Dictionary, mariensztat_parts: RefCounted = null) -> void:
	_mz_parts = mariensztat_parts
	_no_roof = false
	var key: String = site["key"]
	_slab_chimneys = preload("res://scripts/mariensztat_rows.gd").SITES.has(key)
	for h: Dictionary in RH_SIDES.get(key, site.get("house_rows", [])):
		_rh_house(h)
	_no_roof = false


## One house: the front, the yard side, the roof with all that stands on it, the open side of a corner.
func _rh_house(row: Dictionary) -> void:
	var q := _rh_ring(row)
	if row.has("shell"):
		_rh_shell_house(row, q)
		return
	if row.has("survey"):
		_rh_free_house(row, q)
		return
	_g = _rh_grade(row, 0, 1, _ground_under(q))
	var h := _rh_spaced(row)
	_mode = M_STONE
	_collide(q)
	_rh_front(h, q)
	if h.has("hip"):
		_rh_corner(h, q)
	else:
		_rh_roof(h, q)
	_rh_yard(h, q)
	_rh_frame(q)
	for c: Array in h.get("chimneys", []):
		_rh_chimney(q, c, RH_FIRE if h.has("coping") else RH_WALL.lightened(0.1))


func _rh_grade(h: Dictionary, a: int, b: int, fallback: float) -> float:
	if not h.has("grade"):
		return fallback
	var grade: Array = h["grade"]
	return (float(grade[a]) + float(grade[b])) * 0.5


func _rh_foot(h: Dictionary, q: PackedVector2Array) -> float:
	return minf(_ground_under(q), float((h["grade"] as Array).min())) - 0.6 if h.has("grade") else _g - 0.6


## A row that gives only "floors" and "bays" gets its windows spaced evenly up to the eave.
func _rh_spaced(row: Dictionary) -> Dictionary:
	if not row.has("floors"):
		return row
	var h := row.duplicate()
	var foot: float = row.get("base_top", _g + float(row.get("base_rise", 4.1)))
	h["base_top"] = foot
	var floors: int = row["floors"]  # above the ground floor: 0 for a shed
	var step := (float(row["eave"]) - foot) / maxi(floors, 1)
	var rows: Array = []
	for k in floors:
		rows.append([foot + step * k + step * 0.27, minf(step * 0.56, 2.0)])
	h["rows"] = rows
	var bays: int = row["bays"]
	var x: Array = []
	for k in bays:
		x.append((k + 0.5) / bays)
	h["x"] = x
	return h


# --- the house's own frame: s across the front (0 left, 1 right), v metres behind the front -------

func _rh_frame(q: PackedVector2Array) -> float:
	var w := kit_front(q[0], q[1])
	kit_night("flats_warm")
	return w


func _rh_depth(q: PackedVector2Array) -> float:
	return (q[0].distance_to(q[3]) + q[1].distance_to(q[2])) * 0.5


## A plan point of the parcel: its two side walls are seldom square to the front.
func _rh_at(q: PackedVector2Array, s: float, v: float) -> Vector2:
	var t := v / _rh_depth(q)
	return q[0].lerp(q[3], t).lerp(q[1].lerp(q[2], t), s)


func _rh_p(q: PackedVector2Array, s: float, v: float, y: float) -> Vector3:
	var at := _rh_at(q, s, v)
	return Vector3(at.x, y, at.y)


## The roof's height at v on a cross-section, and its rise per metre there.
func _rh_height(roof: Array, v: float) -> Vector2:
	for i in range(1, roof.size()):
		var a: Array = roof[i - 1]
		var b: Array = roof[i]
		if float(b[0]) - float(a[0]) > 0.01 and v <= float(b[0]):
			var rise := (float(b[1]) - float(a[1])) / (float(b[0]) - float(a[0]))
			return Vector2(float(a[1]) + rise * (v - float(a[0])), rise)
	return Vector2(float(roof[-1][1]), 0.0)


## A roof plane in the shader's roof materials, its normal turned up.
func _rh_plane(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, mode := RH_ROOF_MODE) -> void:
	var keep := _mode
	_mode = mode
	var n := (b - a).cross(d - a)
	if n.length() < 0.001:
		n = (c - b).cross(d - b)
	n = n.normalized()
	if n.y < 0.0:
		n = -n
	if a.distance_to(d) < 0.02:
		var none := Vector2(-1.0, -1.0)
		_tri(a, b, c, n, col, none, none, none, -1.0)
	elif a.distance_to(b) < 0.02 or c.distance_to(d) < 0.02:
		var none := Vector2(-1.0, -1.0)
		_tri(a, b if a.distance_to(b) > 0.02 else c, d if a.distance_to(b) < 0.02 else c, n, col, none, none, none, -1.0)
	else:
		_quad(a, b, c, d, n, col)
	_mode = keep


## The house's own plaster, dusted: the photos' colours stand a step purer in the game's light.
func _rh_plaster(hex: String) -> Color:
	return Color(hex).lerp(RH_DUST, 0.2)


## The house's own tile: the row's colour, weathered towards the old brown-red the roofs share.
func _rh_tile(h: Dictionary) -> Color:
	if h.has("survey"):
		return Color(h.get("tile", "#a5503f"))
	var tile := "#c66040" if h.has("grade") else "#b4513a"
	return Color(h.get("tile", tile)).lerp(RH_OLD_TILE, 0.32)


# --- the front ------------------------------------------------------------------------------------

func _rh_front(h: Dictionary, q: PackedVector2Array) -> void:
	var w := _rh_frame(q)
	var g := _g
	var col := _rh_plaster(h["col"])
	var trim := Color(h["trim"])
	var frame := Color(h.get("frame", "#f0ece2"))
	var eave: float = h["eave"]
	_wall(q[0], q[1], _rh_foot(h, q), eave, _b, col)
	if h.get("bare_front", false):
		_rh_ridge_end(h, w, eave, 0.0, col, false)
		return
	if h.has("cross"):
		_rh_raked_wall(0.0, w, eave, eave + _rh_cross(h, 0.0), eave + _rh_cross(h, 1.0), col)
		if h.get("rake_window", false):
			var share := 0.72 if _rh_cross(h, 1.0) > _rh_cross(h, 0.0) else 0.28
			kit_casement(w * share, eave + 0.5, 1.05, 0.43, frame, RH_GLASS, Bars.TEE, true, trim)
	if h.has("bare"):  # another part draws this front
		return
	var base_top: float = h.get("base_top", 7.2)
	_rh_front_base(h, w, g, base_top)
	if h.has("top_floor"):
		_kquad(0.0, w, float(h["top_floor"][0]), eave, 0.03, Color(h["top_floor"][1]))
	for y: float in h.get("ledges", [base_top]):
		kit_ledge(0.02, w - 0.02, y, 0.16, Color(h.get("ledge_col", trim.lerp(col, 0.35))), 0.12)
	if h.has("band"):
		kit_ledge(0.05, w - 0.05, float(h["band"][0]), float(h["band"][1]) - float(h["band"][0]), RH_WHITE, 0.16)
	# The gutter board and the pipe between two houses.
	var gap := 0.03 if h.has("coping") else 0.0  # at a skew neighbour its ends would lie in that wall
	kit_ledge(gap, w - gap, eave - 0.32, 0.32, trim.lerp(col, 0.25), 0.3)
	var inset := 0.08 if h.has("grade") else 0.0
	_kbox(w - 0.1 - inset, w + 0.02 - inset, 0.0, 0.14, g, eave - 0.32, RH_PIPE)
	# The window rows, all kit windows.
	var hw: float = h["hw"]
	var rows: Array = h["rows"]
	for r in rows.size():
		var top_row: bool = r == rows.size() - 1
		kit_face(0.03 if h.has("top_floor") and top_row else 0.0)
		for x: float in h["x"]:
			var head := Head.LINTEL if r == 0 else Head.NONE
			if h.get("hoods", false) and r == 0:
				head = Head.GABLE
			if h.get("head", "") == "seg" and not top_row:
				head = Head.SEGMENTAL
			if h.get("arched_top", false) and top_row:
				head = Head.ARCH
			var measured := h.has("grade")
			_rh_window_surround(h, w * x, rows[r], hw)
			var u := x * w
			var y: float = rows[r][0]
			var tall: float = rows[r][1]
			if measured:
				head = _rh_head_style(h, r, x)
			if h.get("twin", false) and is_equal_approx(x, 0.5):
				var half := minf(hw * 0.55, w * 0.04)
				for d: float in [-1.25, 1.25]:
					kit_casement(u + d * half, y, tall, half, frame, RH_GLASS, Bars.MULLION)
				_kquad(u - 2.75 * half, u + 2.75 * half, y - 0.15, y, 0.12, trim)
			else:
				kit_tenement_window(u, y, tall, hw, frame, trim, head, RH_GLASS,
						Bars.CROSS if hw > 0.6 else Bars.TEE)
			if r == 0 and h.has("blind_arch"):
				_rh_blind_arch(u, y + tall + 0.27, hw + 0.16, Color(h["blind_arch"]))
	kit_face(0.0)
	kit_face(0.03)
	for o: Array in h["ground"]:
		_rh_front_opening(h, o, w, trim, frame)
	kit_face(0.0)
	if h.has("grade"):
		_rh_measured_dress(h, w, col, trim)
	_rh_dress(h, w, col, trim)
	_rh_street_details(h, w, eave, col, trim)
	_rh_parcel_dress(h, w, col, trim)


## The dark foot of the front, left out where a gate or a door stands.
func _rh_plinth(ground: Array, w: float, col: Color) -> void:
	var from := 0.0
	var gaps: Array = []
	for o: Array in ground:
		if str(o[0]) in ["a", "p", "d", "r", "q"]:
			var half := float(o[2]) + (0.7 if str(o[0]) in ["p", "r"] else 0.3)
			gaps.append([w * float(o[1]) - half, w * float(o[1]) + half])
	gaps.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	gaps.append([w, w])
	for gap: Array in gaps:
		if float(gap[0]) - from > 0.05:
			_kquad(from, gap[0], _g - 0.3, _g + 0.55, 0.055, col)
		from = maxf(from, gap[1])



## A ground-floor opening: "a" an arched gate, "p" the same in a carved stone portal, "d" a door,
## "s" a shop or café window, "w" a window.
func _rh_opening(o: Array, w: float, trim: Color, frame: Color, measured := false) -> void:
	var u: float = w * float(o[1])
	var hw: float = o[2]
	var tall: float = o[3]
	if measured:
		_rh_measured_opening(o, u, hw, tall, trim, frame)
		return
	match str(o[0]):
		"a", "p":
			if str(o[0]) == "p":
				_kbox(u - hw - 0.55, u + hw + 0.55, 0.0, 0.12, _g, _g + tall + hw + 0.45, RH_CREAM)
				_kbox(u - hw - 0.75, u + hw + 0.75, 0.0, 0.3, _g + tall + hw + 0.45, _g + tall + hw + 0.68, RH_WHITE)
				kit_face(0.12)
			kit_gateway(u, _g + 0.02, tall, hw, trim)
			_kquad(u - hw + 0.08, u - 0.03, _g + 0.1, _g + tall, _face + 0.08, RH_OAK)
			_kquad(u + 0.03, u + hw - 0.08, _g + 0.1, _g + tall, _face + 0.08, RH_OAK)
			kit_face(0.03)
		"d":
			kit_door(u, _g, tall, hw, trim, RH_OAK)
		"s":
			kit_shop_pane(u, _g + 0.7, _g + 0.7 + tall, hw, RH_OAK, Color("#4c4f50"), Color("#ffd49a"))
		"w":
			kit_casement(u, _g + 1.1, tall, hw, frame, RH_GLASS, Bars.CROSS, true, trim)


func _rh_head_style(h: Dictionary, floor_index: int, share: float) -> Head:
	var heads: Array = h.get("window_heads", [] if h.has("blind_arch") else ["LINTEL"])
	var head: String = heads[floor_index] if floor_index < heads.size() else "NONE"
	if floor_index == 0 and is_equal_approx(share, 0.5):
		head = h.get("middle_head", head)
	return Head[head]


func _rh_measured_opening(o: Array, u: float, hw: float, tall: float, trim: Color, frame: Color) -> void:
	var kind: String = o[0]
	if o.size() > 5:
		trim = Color(o[5])
	var steps := int(o[4]) if o.size() > 4 else 0
	var y := _g
	if steps > 0:
		var rise := 0.15 * steps
		var depth := 0.28 * steps
		kit_stair_flight(_w(u, depth), _w(u, 0.0), y, y + rise, 2.0 * hw + 0.31, steps, trim)
		y += rise
	match kind:
		"a", "p", "r":
			var face := _face
			if kind != "a":
				var stone := trim.darkened(0.13)
				_kquad(u - hw - 0.46, u + hw + 0.46, y, y + tall + hw + 0.38, face + 0.055, stone)
				kit_face(face + 0.065)
				if kind == "r":
					for k in range(1, 5):
						var joint := y + 0.43 * k
						for side: float in [-1.0, 1.0]:
							var pier := u + side * (hw + 0.35)
							_kquad(pier - 0.04, pier + 0.04, joint, joint + 0.035, face + 0.082, stone.darkened(0.22))
			kit_gateway(u, y + 0.025, tall, hw, trim)
			_kquad(u - hw + 0.07, u - 0.035, y + 0.06, y + tall, _face + 0.09, RH_OAK)
			_kquad(u + 0.035, u + hw - 0.07, y + 0.06, y + tall, _face + 0.09, RH_OAK)
			kit_face(face)
		"d", "t":
			kit_door(u, y, tall, hw, trim, RH_OAK)
			if kind == "t":
				var face := _face
				kit_face(face + 0.08)
				kit_casement(u, y + tall * 0.48, tall * 0.39, hw * 0.7, RH_OAK, RH_GLASS, Bars.GRID)
				kit_face(face)
		"s":
			kit_shop_pane(u, y + 0.65, y + 0.65 + tall, hw, RH_OAK, Color("#4c4f50"), Color("#ffd49a"))
		"g":
			kit_tenement_window(u, y + 0.78, tall, hw, RH_PIPE, trim, Head.ARCH_HOOD, RH_GLASS, Bars.GRID)
		"j", "k":
			var sill := y + 0.78
			var face := _face
			kit_tenement_window(u, sill, tall, hw, frame, trim, Head.ARCH_HOOD, RH_GLASS, Bars.CROSS)
			if kind == "k":
				for sign_side: float in [-1.0, 1.0]:
					var end := u + sign_side * (hw + 0.16)
					_kquad(end - 0.12, end + 0.12, sill, sill + tall, face + 0.15, trim.darkened(0.34))
		"w":
			kit_casement(u, y + 1.1, tall, hw, frame, RH_GLASS, Bars.CROSS, true, trim)
		"q":
			kit_tenement_window(u, y + 0.75, tall, hw, RH_PIPE, trim, Head.NONE, RH_GLASS, Bars.GRID)


func _rh_blind_arch(u: float, y: float, hw: float, ink: Color) -> void:
	for k in 6:
		var a := k * PI / 6.0
		var b := (k + 1) * PI / 6.0
		_ktri(u, y, u + cos(a) * hw, y + sin(a) * hw * 0.65,
				u + cos(b) * hw, y + sin(b) * hw * 0.65, _face + 0.061, ink)


## Leave bare plaster around the stonework when a pattern covers the ground storey.
func _rh_paint_spans(openings: Array, width: float) -> Array[Vector2]:
	var cuts: Array[Vector2] = [Vector2(width - 0.08, width)]
	for o: Array in openings:
		var u := width * float(o[1])
		var radius := float(o[2]) + (0.54 if str(o[0]) in ["p", "r"] else 0.38)
		cuts.append(Vector2(u - radius, u + radius))
	cuts.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var spans: Array[Vector2] = []
	var at := 0.08
	for cut: Vector2 in cuts:
		if cut.x > at + 0.09:
			spans.append(Vector2(at, cut.x))
		at = maxf(at, cut.y)
	return spans


func _rh_measured_dress(h: Dictionary, w: float, col: Color, trim: Color) -> void:
	var top: float = h["base_top"]
	if h.has("rustication") or h.has("sgraffito"):
		var brick: bool = h.get("rustication") == "brick"
		var triangles := h.has("sgraffito")
		var ink := Color(h["sgraffito"]) if triangles else Color(h["base"]).darkened(0.17)
		var step := 0.4 if brick else (0.52 * sqrt(float(h.get("sgraffito_scale", 1.0))) if triangles else 0.56)
		var plane := 0.11 if h.get("ground_at_bay", false) else 0.067
		for span: Vector2 in _rh_paint_spans(h["ground"], w):
			for k in ceili((top - _g - 0.78) / step):
				var y := _g + 0.78 + k * step
				if y + 0.27 >= top:
					break
				if not triangles:
					_kquad(span.x, span.y, y, y + 0.027, plane, ink)
				if brick or triangles:
					var pitch := 0.68 if brick else 0.57
					for j in floori((span.y - span.x) / pitch):
						var u := span.x + j * pitch + (pitch * 0.44 if k % 2 else 0.0)
						if triangles:
							_rh_sgraffito_triangle(h, u, y, ink)
						else:
							_kquad(u, u + 0.025, y + 0.027, minf(y + step, top - 0.01), plane, ink)
	if h.has("squares"):
		var ink := Color(h["squares"])
		var cols: Array = h["x"]
		for r: Array in h["rows"]:
			for k in range(1, cols.size()):
				var u := w * (float(cols[k - 1]) + float(cols[k])) * 0.5
				var y := float(r[0]) + float(r[1]) * 0.45
				var half := minf(0.43, w * 0.055)
				_kquad(u - half, u + half, y - half, y + half, 0.047, ink)
				_kquad(u - half + 0.07, u + half - 0.07, y - half + 0.07, y + half - 0.07, 0.074, col)
	if h.has("hanging_sign"):
		var sign: Array = h["hanging_sign"]
		var u := w * float(sign[0])
		var y := top + 0.35
		_kbox(u - 0.045, u + 0.045, 0.0, 0.85, y + 0.7, y + 0.78, RH_PIPE)
		_kbox(u - 0.055, u + 0.055, 0.26, 0.82, y, y + 0.65, Color(sign[1]))
	if h.has("tablet"):
		var tablet: Array = h["tablet"]
		var u := w * float(tablet[0])
		var rise := float(tablet[2]) if tablet.size() > 2 else 0.0
		_kquad(u - 0.33, u + 0.33, top - 0.55 + rise, top - 0.05 + rise, 0.095, Color(tablet[1]))
	if h.has("buttress"):
		var buttress: Array = h["buttress"]
		var wide: float = buttress[1]
		var u := 0.0 if buttress[0] == "l" else w - wide
		var out: float = buttress[2]
		var y := _g + float(buttress[3])
		_kbox(u, u + wide, 0.0, out, _g - 0.3, y, col)
		kit_ledge(u, u + wide, y, 0.18, trim, out + 0.12)
		_collide(PackedVector2Array([_w(u, 0), _w(u + wide, 0), _w(u + wide, out), _w(u, out)]))
	if h.has("pilasters"):
		for x: float in h["pilasters"]:
			_kquad(w * x - 0.14, w * x + 0.14, top + 0.2, float(h["eave"]) - 0.34, 0.035, trim.lerp(col, 0.55))
	if h.get("cornice_brackets", false):
		var n := floori(w / 0.7)
		var eave: float = h["eave"]
		for k in n:
			var u := w * (k + 0.5) / n
			_ktri(u - 0.1, eave - 0.34, u + 0.1, eave - 0.34, u, eave - 0.69, 0.1, trim)
	if h.has("middle_relief"):
		var y := float(h["rows"][0][0]) + float(h["rows"][0][1]) + 0.48
		var u := w * 0.5
		for sign_side: float in [-1.0, 1.0]:
			if h["middle_relief"] == "broken":
				_kdiag(u + sign_side * 0.25, y + 0.38, u + sign_side * 0.8, y, 0.07, 0.075, trim)
			else:
				_kdiag(u + sign_side * 0.14, y + 0.2, u + sign_side * 0.32, y + 0.32, 0.038, 0.075, trim)
				_kdiag(u + sign_side * 0.32, y + 0.32, u + sign_side * 0.53, y + 0.25, 0.038, 0.075, trim)
		_kdiamond(u, y + 0.26, 0.18, 0.103, trim.darkened(0.12))
	if h.has("rosettes"):
		var y := float(h["rows"][0][0]) - 0.4
		var relief := Color(h["rosettes"])
		for x: float in h["x"]:
			var u := w * x
			for k in 5:
				var a := TAU * k / 5.0
				_kdiamond(u + cos(a) * 0.085, y + sin(a) * 0.085, 0.048, 0.083, relief)
			_kdiamond(u, y, 0.055, 0.111, trim)


## What makes each front its own: quoins, painted panels, medallions, attics, gables.
func _rh_dress(h: Dictionary, w: float, col: Color, trim: Color) -> void:
	var g := _g
	var eave: float = h["eave"]
	var base_shift := float(h.get("base_top", 7.2)) - 7.2
	if h.get("quoin", false):
		var n := floori((eave - g - 0.6) / 0.72)
		var measured := h.has("grade")
		var margin := 0.015 if measured else 0.12
		for k in n:
			var long := 0.62 if k % 2 == 0 else 0.4
			if measured:
				long -= 0.08
			for u0: float in [0.0, w - margin - long]:
				_kquad(u0, u0 + long, g + 0.6 + k * 0.72, g + 1.22 + k * 0.72, 0.075, trim)
	for y: float in h.get("studs", []):
		for x: float in h["x"]:
			for d: float in [-0.55, 0.0, 0.55]:
				_kdiamond(x * w + d, y + 0.35, 0.17 if d == 0.0 else 0.11, 0.03, Color("#a9793f"))
	for level: float in h.get("panels", []):
		var ink := Color(h["panel_col"])
		var measured := h.has("grade")
		var y := minf(level, float(h["rows"][0][0]) - 0.54) if measured else level
		var tall := 0.27 if measured else 0.62
		var face := 0.064 if measured else 0.03
		var cells := maxi(4, roundi(w / 0.9))
		_kquad(0.25, w - 0.25, y, y + tall, face, col.lerp(ink, 0.3))
		for k in cells:
			_kdiamond(0.25 + (w - 0.5) * (k + 0.5) / cells, y + tall * 0.5, minf(tall * 0.4, 0.24),
					0.092 if measured else 0.055, ink if k % 2 == 0 else trim)
	if h.get("medals", false):
		for x: float in [0.34, 0.66]:
			for r: Array in [[0.5, trim, 0.03], [0.36, col.darkened(0.2), 0.055]]:
				_kdiamond(x * w, 14.4 + base_shift, float(r[0]), float(r[2]), r[1])
	if h.has("sign"):
		kit_letters(h["sign"], w * 0.5, float(h.get("sign_at", 11.75)) + base_shift, 0.42, Color("#4a4650"))
	if h.has("balcony"):
		kit_balcony(w * 0.5, float(h["balcony"]) + 0.1, 0.95, Balcony.IRON, RH_PIPE, trim, 0.7)
	for b: Array in h.get("balconies", []):  # several on one front: [share, floor]
		kit_balcony(w * float(b[0]), float(b[1]) + 0.1, 0.95, Balcony.IRON, RH_PIPE, trim, 0.7)
	if h.has("gable_mid"):  # a low plastered gable over the middle bays: [share, half width, rise]
		var m: Array = h["gable_mid"]
		kit_pediment(w * float(m[0]), w * float(m[1]), eave, float(m[2]), trim, _rh_tile(h), 0.28, col, 0.34)
	if h.get("hood", false):
		kit_pediment(w * 0.46, 1.3, 11.6 + base_shift, 0.8, trim, trim.darkened(0.1), 0.35)
	if h.has("rounds"):
		for x: float in [0.22, 0.5, 0.78]:
			var o3 := Vector3(_b.x, 0.0, _b.y)
			for r: Array in [[0.42, trim, 0.04], [0.28, RH_GLASS, 0.07]]:
				var at := _w(x * w, float(r[2]))
				_disc(Vector3(at.x, float(h["rounds"]), at.y), o3, float(r[0]), 10, r[1])
	if h.has("niche"):
		_rh_niche(w, eave, float(h["niche"]), col, trim)
	if h.has("gable"):
		var lid := Color(h.get("gable_back", RH_COPPER))
		kit_pediment(w * 0.5, w * 0.48, eave, float(h["gable"]), Color(h["col"]).lightened(0.2), lid, 0.28, col.darkened(0.12), 0.34)
		_rh_gable_back(w, eave, float(h["gable"]), h.get("gable_run", 0.0), lid)
	if h.has("scroll"):
		_rh_scroll_attic(w, eave, float(h["scroll"]))
	if h.has("obelisks"):
		_rh_obelisk_attic(w, eave)
	if h.has("attic"):
		_kbox(0.0, w, -0.5, 0.02, eave, eave + float(h["attic"]), RH_WHITE)
		kit_ledge(0.0, w, eave + float(h["attic"]) - 0.02, 0.2, Color("#8f8c8c"), 0.2)
		for k in 7:
			_kquad(w * (k + 0.28) / 7.0, w * (k + 0.72) / 7.0, eave + 0.35, eave + float(h["attic"]) - 0.35, 0.05, Color("#b3b0b2"))
	if h.has("raised"):
		_rh_raised(h, w, eave, trim)
	if h.has("awning"):
		_rh_awning(w * float(h["awning"][0]), w * float(h["awning"][1]))
	if h.has("stone_dormer"):
		var y := eave + 0.15
		_kbox(w * 0.52 - 1.0, w * 0.52 + 1.0, -1.6, 0.05, y - 0.2, y + 1.9, RH_CREAM)
		kit_face(0.05)
		kit_casement(w * 0.52, y + 0.3, 1.2, 0.42, RH_WHITE, RH_GLASS, Bars.TEE)
		kit_pediment(w * 0.52, 1.2, y + 1.9, 0.9, RH_CREAM, RH_CREAM.darkened(0.12), 0.06)
		kit_face(0.0)


## An attic wall over a part of the front, with its own windows, and on some a strip of tiles under it.
func _rh_raised(h: Dictionary, w: float, eave: float, trim: Color) -> void:
	var r: Array = h["raised"]
	var u0 := w * float(r[0])
	var u1 := w * float(r[1])
	var top: float = r[2]
	var col := Color(r[5])
	_kbox(u0, u1, -0.7, 0.02, eave - 0.1, top, col)
	kit_ledge(u0, u1, top, 0.18, trim, 0.1)
	var n: int = r[3]
	kit_face(0.02)
	for k in n:
		kit_casement(lerpf(u0, u1, (k + 0.5) / n), eave + 0.85, minf(top - eave - 1.15, 1.5), 0.5, RH_WHITE, RH_GLASS, Bars.TEE, true, trim)
	kit_face(0.0)
	if r[4]:
		var a := _w(0.0, 0.6)
		var b := _w(w, 0.6)
		var c := _w(w, -0.02)
		var d := _w(0.0, -0.02)
		_rh_plane(Vector3(a.x, eave - 0.05, a.y), Vector3(b.x, eave - 0.05, b.y), Vector3(c.x, eave + 0.7, c.y), Vector3(d.x, eave + 0.7, d.y), _rh_tile(h))


## A café's sheet awning, falling 1.9 m out over the pavement, with a hanging edge.
func _rh_awning(u0: float, u1: float) -> void:
	var y := _g + 3.7
	var col := Color("#7f918a")
	var a := _w(u0, 1.9)
	var b := _w(u1, 1.9)
	var c := _w(u1, 0.06)
	var d := _w(u0, 0.06)
	var out := Vector3(_b.x, 0.0, _b.y)
	var pa := Vector3(a.x, y - 1.0, a.y)
	var pb := Vector3(b.x, y - 1.0, b.y)
	_rh_plane(pa, pb, Vector3(c.x, y, c.y), Vector3(d.x, y, d.y), col)
	var drop := Vector3(0.0, -0.32, 0.0)
	_quad(pa + drop, pb + drop, pb, pa, out, col.lightened(0.18))
	for u: float in [u0 + 0.05, u1 - 0.05]:
		_kbox(u - 0.04, u + 0.04, 1.78, 1.86, _g, y - 1.0, RH_PIPE)


## A small lozenge on the front, for painted patterns: two triangles.
func _kdiamond(u: float, y: float, r: float, v: float, col: Color) -> void:
	_ktri(u - r, y, u, y - r, u + r, y, v, col)
	_ktri(u - r, y, u + r, y, u, y + r, v, col)


## No. 34's top: a wide shallow arch under a pent strip of tiles, a tiled half dome in its shade.
func _rh_niche(w: float, eave: float, top: float, col: Color, trim: Color) -> void:
	_kbox(0.0, w, -0.5, 0.0, eave, top, col.lightened(0.04))
	kit_ledge(0.0, w, top, 0.24, trim, 0.32)
	var hw := w * 0.42
	var rise := 1.7
	var u := w * 0.5
	for r: Array in [[1.06, trim, 0.03], [1.0, Color("#9c5342"), 0.055]]:
		for k in 8:
			var a0 := PI * k / 8.0
			var a1 := PI * (k + 1) / 8.0
			_ktri(u, eave + 0.05, u + cos(a0) * hw * float(r[0]), eave + 0.05 + sin(a0) * rise * float(r[0]),
					u + cos(a1) * hw * float(r[0]), eave + 0.05 + sin(a1) * rise * float(r[0]), float(r[2]), r[1])


## The back of a gable: two slopes that meet the roof behind in a point, or (`deep` over 0) a whole
## gabled roof that runs `deep` metres back, into the slope of the wing behind it.
func _rh_gable_back(w: float, eave: float, rise: float, deep: float, col: Color) -> void:
	var l := _w(w * 0.02, -0.02)
	var r := _w(w * 0.98, -0.02)
	var m := _w(w * 0.5, -0.02)
	var back := _w(w * 0.5, -deep if deep > 0.0 else -5.6)
	var pl := Vector3(l.x, eave, l.y)
	var pr := Vector3(r.x, eave, r.y)
	var pm := Vector3(m.x, eave + rise, m.y)
	var pb := Vector3(back.x, eave + rise, back.y)
	var bl := _w(w * 0.02, -deep)
	var br := _w(w * 0.98, -deep)
	_rh_plane(pl, pm, pb, pl if deep <= 0.0 else Vector3(bl.x, eave, bl.y), col)
	_rh_plane(pr, pm, pb, pr if deep <= 0.0 else Vector3(br.x, eave, br.y), col)


## No. 32's attic: a white parapet of scrolls that rises in three waves, a finial on each.
func _rh_scroll_attic(w: float, eave: float, tall: float) -> void:
	_kbox(0.0, w, -0.42, 0.02, eave, eave + 0.55, RH_WHITE)
	for k in 5:
		var u := w * (k + 0.5) / 5.0
		var hw := w * 0.078
		var up := tall * (1.0 if k == 2 else 0.8)
		_kbox(u - hw, u + hw, -0.36, -0.02, eave + 0.5, eave + up - 0.3, RH_WHITE)
		_kbox(u - hw * 0.55, u + hw * 0.55, -0.34, -0.04, eave + up - 0.3, eave + up + 0.1, RH_WHITE)
		_pinnacle(u, -0.19, 0.22, eave + up + 0.05, 0.6, RH_WHITE)
	for u: float in [0.2, w - 0.2]:
		_pinnacle(u, -0.2, 0.34, eave + 0.5, 1.5, RH_WHITE)


## No. 28's white attic storey over a strip of tiles, statues and obelisks along its edge.
func _rh_obelisk_attic(w: float, eave: float) -> void:
	var rise := eave - 17.0
	var a := _w(-0.1, 0.55)
	var b := _w(w + 0.1, 0.55)
	var c := _w(w + 0.1, -0.35)
	var d := _w(-0.1, -0.35)
	_rh_plane(Vector3(a.x, eave - 0.05, a.y), Vector3(b.x, eave - 0.05, b.y), Vector3(c.x, eave + 0.75, c.y), Vector3(d.x, eave + 0.75, d.y), RH_TILE.lightened(0.05))
	_kbox(0.0, w, -1.2, -0.3, eave, 20.3 + rise, RH_WHITE)
	kit_ledge(0.0, w, 20.3 + rise, 0.22, RH_WHITE.darkened(0.06), -0.1)
	kit_face(-0.3)
	kit_casements([w * 0.17, w * 0.45, w * 0.75], [17.55 + rise], 1.2, 0.42, RH_WHITE, RH_GLASS, Bars.TEE, true, Color("#c9c6bb"))
	kit_face(0.0)
	# The parapet dips between its ends and the middle, where four statues stand; an obelisk at each end.
	for step: Array in [[0.0, 0.14, 0.75], [0.14, 0.24, 0.4], [0.24, 0.76, 0.62], [0.76, 0.86, 0.4], [0.86, 1.0, 0.75]]:
		_kbox(w * float(step[0]), w * float(step[1]), -0.85, -0.45, 20.5 + rise, 20.5 + rise + float(step[2]), RH_WHITE)
	for u: float in [0.35, w - 0.35]:
		_pinnacle(u, -0.65, 0.34, 21.25 + rise, 1.7, RH_WHITE)
	for k in 4:
		var u := w * (0.32 + 0.12 * k)
		_kbox(u - 0.15, u + 0.15, -0.78, -0.52, 21.12 + rise, 21.85 + rise, RH_CREAM)
		_kbox(u - 0.09, u + 0.09, -0.74, -0.56, 21.85 + rise, 22.1 + rise, RH_CREAM)


# --- the roof ------------------------------------------------------------------------------------

func _rh_measured_plane(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	_rh_plane(a, b, c, a, col)
	if a.distance_squared_to(d) > 0.001:
		_rh_plane(a, c, d, a, col)


## The roof edge and the corresponding panel in the end wall share their exact heights.
func _rh_cross(h: Dictionary, share: float, v := 0.0) -> float:
	var cross: Array = h.get("cross", [0.0, 0.0])
	var t := clampf(v / float(cross[2]), 0.0, 1.0) if cross.size() > 2 else 1.0
	return lerpf(float(cross[0]), float(cross[1]), share) * t


func _rh_raked_wall(u0: float, u1: float, low: float, y0: float, y1: float, col: Color) -> void:
	if y0 > low + 0.01:
		_ktri(u0, low, u1, low, u0, y0, 0.0, col)
	if y1 > low + 0.01:
		_ktri(u0, y0, u1, low, u1, y1, 0.0, col)


func _rh_measured_sides(h: Dictionary, q: PackedVector2Array, roof: Array) -> void:
	var hip: Array = h.get("hip_end", ["", 0.0])
	var street: Array = h.get("street", [])
	var foot := _rh_foot(h, q)
	for side: String in ["l", "r"]:
		var share := 0.0 if side == "l" else 1.0
		var exposed: bool = not street.is_empty() and street[0] == side
		var hipped: bool = hip[0] in [side, "both"]
		var section: Array = []
		for i in roof.size():
			if hipped and i == 1:
				continue
			var p: Array = roof[i].duplicate()
			p[1] = float(p[1]) + _rh_cross(h, share, float(p[0]))
			section.append(p)
		if not exposed and not hipped and h.has("coping"):
			_rh_frame(q)
			_rh_grade_party(h, q, section, share, foot)
			continue
		var a := q[3] if side == "l" else q[1]
		var b := q[0] if side == "l" else q[2]
		var dir := (b - a).normalized()
		var out := Vector2(-dir.y, dir.x)
		var dress: Dictionary = street[2] if exposed and street.size() > 2 else {}
		var col := _rh_plaster(dress.get("col", h["col"]))
		var base := _rh_plaster(dress.get("base", h["base"]))
		var p0: Array = section[0]
		var minimum: float = p0[1]
		for i in range(1, section.size()):
			var p1: Array = section[i]
			minimum = minf(minimum, float(p1[1]))
			if float(p1[0]) > float(p0[0]) + 0.01:
				var normal := Vector3(out.x, 0.0, out.y)
				_quad(_rh_p(q, share, p0[0], foot), _rh_p(q, share, p1[0], foot),
						_rh_p(q, share, p1[0], p1[1]), _rh_p(q, share, p0[0], p0[1]), normal, col)
			p0 = p1
		if exposed:
			var a_idx := 3 if side == "l" else 1
			var b_idx := 0 if side == "l" else 2
			_rh_second_front(h, a, b, minimum, int(street[1]), dress, base, _rh_grade(h, a_idx, b_idx, _g))
			for dormer: Array in dress.get("dormers", []):
				var v: float = dormer[0]
				var s := lerpf(share, 1.0 - share, 0.23)
				var pitch := absf(_rh_cross(h, 0.0, v) - _rh_cross(h, 1.0, v)) / q[0].distance_to(q[1])
				var y := _rh_height(roof, v).x + _rh_cross(h, s, v)
				_rh_dormer(_rh_at(q, s, v), out, y, dormer[1], 1.02, pitch, RH_ZINC, "", true)


func _rh_second_front(h: Dictionary, a: Vector2, b: Vector2, low: float, bays: int, dress: Dictionary,
		base: Color, ground: float) -> void:
	var width := kit_front(a, b)
	kit_night("flats_warm")
	var old_ground := _g
	_g = ground
	var trim := Color(h["trim"])
	var top := ground + 4.0
	var span: Array = dress.get("span", [0.0, 1.0])
	var u0 := width * float(span[0])
	var u1 := width * float(span[1])
	var open := u1 - u0
	_kquad(u0 + 0.06, u1 - 0.06, ground - 0.3, top, 0.032, base)
	_kquad(u0 + 0.06, u1 - 0.06, ground - 0.3, ground + 0.52, 0.055, base.darkened(0.28))
	kit_ledge(u0 + 0.12, u1 - 0.12, top, 0.16, trim, 0.12)
	kit_ledge(u0 + 0.12, u1 - 0.12, low - 0.32, 0.32, trim, 0.2)
	if dress.has("band"):
		_kquad(u0 + 0.08, u1 - 0.08, top - 0.66, top - 0.14, 0.056, Color(dress["band"]))
	for k in bays:
		var u := u0 + open * (k + 0.5) / bays
		var hw := minf(float(h["hw"]), open / bays * 0.5 - 0.59)
		if hw < 0.22:
			continue
		for r: Array in h["rows"]:
			kit_tenement_window(u, float(r[0]), float(r[1]), hw, RH_WHITE, trim, Head.NONE, RH_GLASS, Bars.TEE)
		if not dress.has("ground"):
			kit_face(0.032)
			kit_casement(u, ground + 1.2, 1.2, hw, RH_WHITE, RH_GLASS, Bars.CROSS, true, trim)
			kit_face(0.0)
	kit_face(0.032)
	for o: Array in dress.get("ground", []):
		_rh_measured_opening(o, u0 + float(o[1]) * open, o[2], o[3], trim, RH_WHITE)
	kit_face(0.0)
	_g = old_ground


func _rh_measured_roof_wall(h: Dictionary, q: PackedVector2Array, v: float, y0: float, y1: float,
		wall: Color, windows: int) -> void:
	var front := y1 > y0
	var a := _rh_at(q, 0.0, v)
	var b := _rh_at(q, 1.0, v)
	var dir := (b - a).normalized() * (1.0 if front else -1.0)
	var out := Vector2(-dir.y, dir.x)
	var normal := Vector3(out.x, 0.0, out.y)
	var low := minf(y0, y1)
	var high := maxf(y0, y1)
	_quad(_rh_p(q, 0.0, v, low + _rh_cross(h, 0.0, v)), _rh_p(q, 1.0, v, low + _rh_cross(h, 1.0, v)),
			_rh_p(q, 1.0, v, high + _rh_cross(h, 1.0, v)), _rh_p(q, 0.0, v, high + _rh_cross(h, 0.0, v)), normal, wall)
	if windows == 0:
		return
	var w := kit_front(a, b) if front else kit_front(b, a)
	kit_night("flats_warm")
	for i in windows:
		var share := (i + 0.5) / windows
		var y := low + 0.48 + _rh_cross(h, share if front else 1.0 - share, v)
		kit_casement(w * share, y, minf(high - low - 0.85, 1.35), minf(0.42, w / windows * 0.22), RH_WHITE, RH_GLASS, Bars.TEE)


func _rh_roof(h: Dictionary, q: PackedVector2Array) -> void:
	if _rh_ridge_roof(h, q): return
	var w := _rh_frame(q)
	var roof: Array = h["roof"]
	var tile := _rh_tile(h)
	var over: float = h.get("eaves", 0.38)  # how far the roof reaches past the walls
	var sheet := Color(h.get("sheet", "#7d8588"))
	var cloth := {"t": tile, "z": sheet, "c": RH_COPPER, "f": RH_FELT}
	var wall := Color(h.get("lantern", "#ece6d8"))
	var measured := h.has("grade")
	var hip: Array = h.get("hip_end", ["", 0.0])
	var setback := float(hip[1]) / w
	var left := setback if hip[0] in ["l", "both"] else 0.0
	var right := 1.0 - setback if hip[0] in ["r", "both"] else 1.0
	for i in range(1, roof.size()):
		var a: Array = roof[i - 1]
		var b: Array = roof[i]
		var kind: String = b[2] if b.size() > 2 else "t"
		var v0: float = a[0]
		var v1: float = b[0]
		var y0: float = a[1]
		var y1: float = b[1]
		if kind == "w":
			if measured:
				_rh_measured_roof_wall(h, q, v0, y0, y1, wall, int(b[3]))
			else:
				_rh_lantern(q, v0, y0, y1, wall, int(b[3]))
			continue
		if measured:
			var l0 := left if hip[0] != "" and i == 2 else 0.0
			var l1 := left if hip[0] != "" and i == 1 else 0.0
			var r0 := right if hip[0] != "" and i == 2 else 1.0
			var r1 := right if hip[0] != "" and i == 1 else 1.0
			if _rh_ridge_plane(h, q, a, b, cloth[kind]):
				continue
			_rh_measured_plane(_rh_p(q, l0, v0, y0 + _rh_cross(h, l0, v0)), _rh_p(q, r0, v0, y0 + _rh_cross(h, r0, v0)),
					_rh_p(q, r1, v1, y1 + _rh_cross(h, r1, v1)), _rh_p(q, l1, v1, y1 + _rh_cross(h, l1, v1)), cloth[kind])
			continue
		if not h.has("flat"):
			# The eaves reach past the walls.
			var rise := (y1 - y0) / maxf(v1 - v0, 0.01)
			if i == 1:
				v0 -= over
				y0 -= over * rise
			if i == roof.size() - 1:
				v1 += over
				y1 += over * rise
			elif roof[i + 1].size() > 2 and str(roof[i + 1][2]) == "w" and float(roof[i + 1][1]) < y1:
				v1 += 0.3  # over the lantern's back wall
				y1 += 0.3 * rise
		if i > 1 and roof[i - 1].size() > 2 and str(roof[i - 1][2]) == "w" and y1 > y0:
			var lip := (y1 - y0) / maxf(v1 - v0, 0.01)
			v0 -= 0.3
			y0 -= 0.3 * lip
		var s0 := 1.0
		var s1 := 1.0
		if h.has("end"):  # hipped at the right-hand street: the ridge stops short of it
			var short := 1.0 - float(h["end"]["run"]) / w
			var past := 1.0 + over / w
			s0 = past if i == 1 else short
			s1 = short if i == 1 else past
		var l0 := 0.0
		var l1 := 0.0
		if h.has("tent"):  # hipped at both ends, on all four sides
			var short := float(h["tent"]["run"]) / w
			l0 = -over / w if i == 1 else short
			l1 = short if i == 1 else -over / w
			s0 = 1.0 - l0
			s1 = 1.0 - l1
		_rh_plane(_rh_p(q, l0, v0, y0), _rh_p(q, s0, v0, y0), _rh_p(q, s1, v1, y1), _rh_p(q, l1, v1, y1), cloth[kind])
	if h.has("end"):
		_rh_hip_end(h, q, tile)
		_rh_frame(q)
	if measured:
		for side: float in [0.0, 1.0]:
			var ridge := left if side == 0.0 else right
			if not is_equal_approx(side, ridge):
				var a := _rh_p(q, side, roof[0][0], float(roof[0][1]) + _rh_cross(h, side, float(roof[0][0])))
				var b := _rh_p(q, side, roof[2][0], float(roof[2][1]) + _rh_cross(h, side, float(roof[2][0])))
				_rh_plane(a, b, _rh_p(q, ridge, roof[1][0], float(roof[1][1]) + _rh_cross(h, ridge, float(roof[1][0]))), a, tile)
		_rh_measured_sides(h, q, roof)
	elif h.has("tent"):
		_rh_tent_ends(h, q, tile)
		_rh_frame(q)
	else:
		for s: float in [0.0] if h.has("end") else [0.0, 1.0]:
			_rh_party(q, roof, s, h.has("flat"), wall, _g - 0.6 if h.has("foot") else 12.0,
					_rh_plaster(h["col"]) if h.has("foot") else (RH_FIRE if h.has("coping") else RH_SIDE), h.get("coping", 0.32))
	_rh_frame(q)
	for d: Array in h.get("dormers", []):
		var v: float = d[1]
		var at := _rh_height(roof, v)
		var wide := minf(w * 0.24, 1.5) if d.size() < 3 or w > 6.0 else 1.05
		_rh_dormer(_rh_at(q, float(d[0]), v), _b, at.x + _rh_cross(h, d[0], v),
				float(d[4]) if d.size() > 4 else wide, float(d[2]) if d.size() > 2 else 1.7, at.y, Color(h.get("dormer_sheet", sheet)),
				d[3] if d.size() > 3 else "", measured)
	for d: Array in h.get("yard_dormers", []):
		var at := _rh_height(roof, float(d[1]))
		_rh_dormer(_rh_at(q, float(d[0]), float(d[1])), -_b, at.x + _rh_cross(h, d[0], float(d[1])),
				float(d[4]) if d.size() > 4 else minf(w * 0.24, 1.35), float(d[2]) if d.size() > 2 else 1.6,
				-at.y, Color(d[5]) if d.size() > 5 else sheet, d[3] if d.size() > 3 else "", measured)
	for l: Array in h.get("lights", []):
		_rh_skylight(q, roof, float(l[0]), float(l[1]), float(l[2]) / w, float(l[3]))
	for d: Array in h.get("shed", []):
		_rh_shed(q, roof, float(d[0]), float(d[1]), float(d[2]))
	if h.has("flat") and h.get("plant", true):
		_rh_flat_plant(q, w, float(h["eave"]) - 0.25)
	if h.has("fire"):
		_rh_fire_wall(q, h["fire"])
	if h.has("cabin"):
		_rh_cabin(q, h["cabin"], wall, tile, h.get("cabin_foot", 22.5))
	_rh_parcel_roof_dress(h, q)


## The slope over a gable roof's right-hand end and the street wall under it.
func _rh_hip_end(h: Dictionary, q: PackedVector2Array, tile: Color) -> void:
	var roof: Array = h["roof"]
	var depth := _rh_depth(q)
	var w := _rh_frame(q)
	var past := 1.0 + 0.38 / w
	var low: float = roof[0][1]
	var back: float = roof[2][1]
	var f0 := (float(roof[1][1]) - low) / float(roof[1][0]) * 0.38
	var f1 := (float(roof[1][1]) - back) / (float(roof[2][0]) - float(roof[1][0])) * 0.38
	var tip := _rh_p(q, 1.0 - float(h["end"]["run"]) / w, float(roof[1][0]), float(roof[1][1]))
	_rh_plane(_rh_p(q, past, -0.38, low - f0), _rh_p(q, past, depth + 0.38, back - f1), tip, _rh_p(q, past, -0.38, low - f0), tile)
	_rh_street_wall(h, q[1], q[2], minf(low, back), int(h["end"]["bays"]), {})


## The two end slopes of a roof hipped all round ("tent": {"run": metres the ridge stops short of each
## end, "bays": windows in the end walls}), and the walls under them. The roof is [eave, ridge, eave].
func _rh_tent_ends(h: Dictionary, q: PackedVector2Array, tile: Color) -> void:
	var roof: Array = h["roof"]
	var depth := _rh_depth(q)
	var w := _rh_frame(q)
	var low: float = roof[0][1]
	var back: float = roof[2][1]
	var out: float = h.get("eaves", 0.38)
	var f0 := (float(roof[1][1]) - low) / float(roof[1][0]) * out
	var f1 := (float(roof[1][1]) - back) / (float(roof[2][0]) - float(roof[1][0])) * out
	var cloth := Color(h.get("sheet", "#7d8588")) if roof[1].size() > 2 else tile
	for k in 2:
		var s := -out / w if k == 0 else 1.0 + out / w
		var tip := _rh_p(q, float(h["tent"]["run"]) / w if k == 0 else 1.0 - float(h["tent"]["run"]) / w, float(roof[1][0]), float(roof[1][1]))
		var front := _rh_p(q, s, -out, low - f0)
		_rh_plane(front, _rh_p(q, s, depth + out, back - f1), tip, front, cloth)
	_rh_street_wall(h, q[1], q[2], minf(low, back), int(h["tent"]["bays"]), {"plain": true})
	_rh_street_wall(h, q[3], q[0], minf(low, back), int(h["tent"]["bays"]), {"plain": true})


## A white dormer with a flat lid: its box runs back into the slope.
func _rh_shed(q: PackedVector2Array, roof: Array, s: float, v: float, wide: float) -> void:
	var w := _rh_frame(q)
	var at := _rh_height(roof, v)
	var tall := 1.5
	var long := tall / maxf(at.y, 0.3)
	_kbox(s * w - wide * 0.5, s * w + wide * 0.5, -v - long, -v, at.x - 0.15, at.x + tall, RH_WHITE)
	kit_ledge(s * w - wide * 0.5, s * w + wide * 0.5, at.x + tall, 0.08, RH_WHITE.darkened(0.08), -v + 0.12)
	kit_face(-v)
	kit_casement(s * w, at.x + 0.35, tall - 0.6, wide * 0.5 - 0.25, RH_WHITE, RH_GLASS, Bars.TEE)
	kit_face(0.0)


## The set-back lantern storey's wall across the roof at v, from y0 to y1: up faces the square, down
## the yard. `n` windows in it.
func _rh_lantern(q: PackedVector2Array, v: float, y0: float, y1: float, wall: Color, n: int) -> void:
	var front := y1 > y0
	var a := _rh_at(q, 0.0, v)
	var b := _rh_at(q, 1.0, v)
	var w := kit_front(a, b) if front else kit_front(b, a)
	kit_night("flats_warm")
	var low := minf(y0, y1)
	var high := maxf(y0, y1)
	_wall(_w(0.0, 0.0), _w(w, 0.0), low - 0.3, high, _b, wall)
	var tall := minf(high - low - 1.0, 1.5)
	if tall < 0.5:
		return
	for k in n:
		kit_casement(w * (0.16 + 0.68 * (k + 0.5) / n), low + 0.55, tall, minf(0.5, w * 0.07), RH_WHITE, RH_GLASS, Bars.TEE, true)


## A side wall between two houses: the wall itself up to the roof line, and the plastered fire
## coping that stands over the tiles.
func _rh_party(q: PackedVector2Array, roof: Array, s: float, flat: bool, wall := Color(0, 0, 0, 0),
		foot := 12.0, bare := RH_SIDE, rim_up := 0.32, proud := 0.0, cap_inset := 0.0) -> void:
	var lantern := Vector3(INF, -INF, INF)  # the storey's front and back wall, its lowest foot
	for i in range(1, roof.size()):
		if roof[i].size() > 2 and str(roof[i][2]) == "w":
			lantern.x = minf(lantern.x, float(roof[i][0]))
			lantern.y = maxf(lantern.y, float(roof[i][0]))
			lantern.z = minf(lantern.z, minf(float(roof[i][1]), float(roof[i - 1][1])))
	var side := (q[1] - q[0]).normalized() * (1.0 if s > 0.5 else -1.0)
	var out := Vector3(side.x, 0.0, side.y)
	var keep := _mode
	_mode = M_STONE
	var thick := 0.3 / q[0].distance_to(q[1])
	var s1 := s + (thick if s < 0.5 else -thick)
	for i in range(1, roof.size()):
		var v0: float = roof[i - 1][0]
		var v1: float = roof[i][0]
		if v1 - v0 < 0.01:
			continue
		var y0: float = roof[i - 1][1]
		var y1: float = roof[i][1]
		if i == 1:
			v0 -= proud  # the coping's ends stand proud of the front and the yard wall beside them
		if i == roof.size() - 1:
			v1 += proud
		var up := 0.55 if flat else rim_up
		var a := _rh_p(q, s, v0, y0 + up)
		var b := _rh_p(q, s, v1, y1 + up)
		_quad(_rh_p(q, s, v0, foot), _rh_p(q, s, v1, foot), b, a, out, bare)
		if wall.a > 0.0 and v0 >= lantern.x - 0.01 and v1 <= lantern.y + 0.01:
			# Beside the lantern storey: its own plaster, 3 cm proud of the bare wall.
			var step := out * 0.03
			_quad(_rh_p(q, s, v0, lantern.z) + step, _rh_p(q, s, v1, lantern.z) + step, b + step, a + step, out, wall)
		if up < 0.0:
			continue  # a wall kept under its roof: nothing of it stands over the tiles
		var c := _rh_p(q, s1, v1, y1 + up)
		var d := _rh_p(q, s1, v0, y0 + up)
		var n := (b - a).cross(d - a).normalized()
		_quad(a, b, c, d, n if n.y > 0.0 else -n, RH_WALL.lightened(0.16))
		var sink := Vector3(0.0, -up - 0.12, 0.0)
		_quad(d + sink, c + sink, c, d, -out, RH_WALL.darkened(0.04))
		# Its ends, at the eaves and where it steps up or down past the lantern storey.
		var ahead := Vector3(_b.x, 0.0, _b.y)
		var rim := Vector3(0.0, -up, 0.0)
		var inset := ahead * cap_inset
		if i == 1 or float(roof[i - 1][1]) >= float(roof[i - 2][1]) or roof[i - 1].size() < 4:
			_quad(a + rim - inset, d + rim - inset, d - inset, a - inset, ahead, RH_WALL)
		if i == roof.size() - 1 or float(roof[i + 1][1]) <= y1 or roof[i + 1].size() < 4:
			_quad(b + rim + inset, c + rim + inset, c + inset, b + inset, -ahead, RH_WALL)
	_mode = keep


## A gabled roof window with sheet cheeks: front `w` wide and `tall` high on the slope at `at`, the
## slope `y` high there and rising `pitch` per metre away from `out`.
func _rh_dormer(at: Vector2, out: Vector2, y: float, w: float, tall: float, pitch: float, sheet: Color,
		cap := "", measured := false, roof_mode := RH_ROOF_MODE) -> void:
	var keep_o := _o
	var keep_a := _a
	var keep_b := _b
	var keep_mode := _mode
	_mode = M_STONE
	_o = at
	_b = out.normalized()
	_a = Vector2(_b.y, -_b.x)
	var r := maxf(pitch, 0.3)
	var hw := w * 0.5
	var ridge := tall + hw * (0.52 if cap == "round" else 0.75)
	var cheek := tall / r
	var spine := ridge / r
	var p := func(u: float, v: float, yy: float) -> Vector3:
		var g2 := _w(u, v)
		return Vector3(g2.x, yy, g2.y)
	var face := Vector3(_b.x, 0.0, _b.y)
	var cream := RH_WHITE
	var none := Vector2(-1.0, -1.0)
	var l0: Vector3 = p.call(-hw, 0.0, y - 0.1)
	var r0: Vector3 = p.call(hw, 0.0, y - 0.1)
	var l1: Vector3 = p.call(-hw, 0.0, y + tall)
	var r1: Vector3 = p.call(hw, 0.0, y + tall)
	var apex: Vector3 = p.call(0.0, 0.0, y + ridge)
	_quad(l0, r0, r1, l1, face, cream)
	if cap != "round":
		_tri(l1, r1, apex, face, cream.darkened(0.1), none, none, none, -1.0)
	_tri(l0, l1, p.call(-hw, -cheek, y + tall), Vector3(-_a.x, 0.0, -_a.y), sheet.darkened(0.12), none, none, none, -1.0)
	_tri(r0, r1, p.call(hw, -cheek, y + tall), Vector3(_a.x, 0.0, _a.y), sheet.darkened(0.12), none, none, none, -1.0)
	var top: Vector3 = p.call(0.0, 0.16, y + ridge + 0.03)
	var back: Vector3 = p.call(0.0, -spine, y + ridge + 0.03)
	if cap == "round":
		for i in 6:
			var a := PI * i / 6.0
			var b := PI * (i + 1) / 6.0
			var p0: Vector3 = p.call(cos(a) * hw, 0.0, y + tall + sin(a) * (ridge - tall))
			var p1: Vector3 = p.call(cos(b) * hw, 0.0, y + tall + sin(b) * (ridge - tall))
			_tri(p.call(0.0, 0.0, y + tall), p0, p1, face, cream, none, none, none, -1.0)
			var extrude := Vector3(_b.x, 0.0, _b.y)
			_rh_plane(p0 + extrude * 0.08, p1 + extrude * 0.08,
					p1 - extrude * ((p1.y - y) / r), p0 - extrude * ((p0.y - y) / r), sheet, roof_mode)
	else:
		_rh_plane(p.call(-hw - 0.12, 0.16, y + tall - 0.09), top, back, p.call(-hw - 0.12, -cheek, y + tall - 0.09), sheet, roof_mode)
		_rh_plane(p.call(hw + 0.12, 0.16, y + tall - 0.09), top, back, p.call(hw + 0.12, -cheek, y + tall - 0.09), sheet, roof_mode)
	if cap == "pediment":
		_ktri(-hw, y + tall - 0.05, hw, y + tall - 0.05, 0.0, y + ridge - 0.03, 0.055, cream)
		_kquad(-hw, hw, y + tall - 0.08, y + tall + 0.04, 0.095, cream.darkened(0.14))
	_mode = M_STONE
	if measured:
		kit_night("flats_warm")
	_rh_dormer_lights(y, tall, hw, cap)
	_o = keep_o
	_a = keep_a
	_b = keep_b
	_mode = keep_mode


## Roof glass lying on the slope: a grey frame and blue panes, `ds` wide (a share of the front) and
## `dv` long down the slope.
func _rh_skylight(q: PackedVector2Array, roof: Array, s: float, v: float, ds: float, dv: float) -> void:
	var keep := _mode
	_mode = M_STONE
	for layer: Array in [[1.0, 0.07, Color("#5e666b")], [0.86, 0.11, Color("#8fa3b1")]]:
		var hs := ds * 0.5 * float(layer[0])
		var hv := dv * 0.5 * float(layer[0])
		var y0 := _rh_height(roof, v - hv).x + float(layer[1])
		var y1 := _rh_height(roof, v + hv).x + float(layer[1])
		var a := _rh_p(q, s - hs, v - hv, y0)
		var b := _rh_p(q, s + hs, v - hv, y0)
		var c := _rh_p(q, s + hs, v + hv, y1)
		var d := _rh_p(q, s - hs, v + hv, y1)
		var n := (b - a).cross(d - a).normalized()
		_quad(a, b, c, d, n if n.y > 0.0 else -n, layer[2])
	# Bars across a wide one: a studio's glazing, not one sheet.
	var bars := floori(ds * q[0].distance_to(q[1]) / 0.8)
	for k in range(1, bars):
		var sk := s - ds * 0.43 + ds * 0.86 * k / bars
		var half := 0.035 / q[0].distance_to(q[1])
		var ya := _rh_height(roof, v - dv * 0.43).x + 0.145
		var yb := _rh_height(roof, v + dv * 0.43).x + 0.145
		var a := _rh_p(q, sk - half, v - dv * 0.43, ya)
		var b := _rh_p(q, sk + half, v - dv * 0.43, ya)
		var c := _rh_p(q, sk + half, v + dv * 0.43, yb)
		var d := _rh_p(q, sk - half, v + dv * 0.43, yb)
		var n := (b - a).cross(d - a).normalized()
		_quad(a, b, c, d, n if n.y > 0.0 else -n, Color("#dfe3e4"))
	_mode = keep


## A tall white fire wall that stands over the lower neighbour, a row of small windows in it:
## [share, v from, v to, top, windows].
func _rh_fire_wall(q: PackedVector2Array, f: Array) -> void:
	var s: float = f[0]
	var side := 1.0 if s > 0.5 else -1.0
	var thick := 0.5 / q[0].distance_to(q[1])
	var s1 := s + thick * side
	var ring := PackedVector2Array([_rh_at(q, s, f[1]), _rh_at(q, s1, f[1]), _rh_at(q, s1, f[2]), _rh_at(q, s, f[2])])
	_prism(ring, 18.0, f[3], RH_WHITE, RH_WALL, M_STONE, M_STONE)
	for face: Array in [[ring[1], ring[2]], [ring[3], ring[0]]]:
		var w := kit_front(face[0], face[1])
		if _b.dot(((face[0] as Vector2) + (face[1] as Vector2)) * 0.5 - _centre(ring)) < 0.0:
			w = kit_front(face[1], face[0])
		kit_night("flats_warm")
		for k in int(f[4]):
			kit_casement(w * (k + 0.75) / (float(f[4]) + 0.5), float(f[3]) - 3.0, 1.0, 0.36, RH_WALL, RH_GLASS, Bars.TEE)
	_rh_frame(q)


func _rh_chimney(q: PackedVector2Array, c: Array, plaster: Color, white_block := false) -> void:
	var at := _local(_rh_at(q, float(c[0]), float(c[1])))
	var wide: float = c[3]
	var top: float = c[2]
	var hu := 0.34
	var hv := wide
	_kbox(at.x - hu, at.x + hu, at.y - hv, at.y + hv, top - 5.5, top - 0.2, plaster)
	_kbox(at.x - hu - 0.07, at.x + hu + 0.07, at.y - hv - 0.07, at.y + hv + 0.07, top - 0.2, top, RH_WALL.darkened(0.14))
	for k in 2:
		var v := at.y + (float(k) - 0.5) * hv
		if white_block:
			_cap(_lrect(Rect2(at.x - 0.12, v - 0.13, 0.24, 0.26)), top + 0.028, Color("#665b51"))
			continue
		_kbox(at.x - 0.13, at.x + 0.13, v - 0.13, v + 0.13, top, top + 0.35, Color("#9c5a45"))


## The estate's chimneys are long slabs across the ridge, on the party walls, well clear of the tiles.
func _rh_long_chimney(q: PackedVector2Array, c: Array) -> void:
	var a := _rh_at(q, c[0], c[1])
	var keep := [_o, _a, _b]
	kit_front(a, a + _b)
	_rh_stack(Vector2.ZERO, Vector2(float(c[3]) * 2.1, 0.36), float(c[2]) - 5.5, float(c[2]) + 0.55, RH_FIRE)
	_o = keep[0]
	_a = keep[1]
	_b = keep[2]


## No. 32's flat dark roof: the long dark glass over the museum's stair, vents and a hatch.
func _rh_flat_plant(q: PackedVector2Array, w: float, y: float) -> void:
	_rh_frame(q)
	var glass := Color("#39424c")
	_kbox(w * 0.6, w * 0.94, -15.0, -5.0, y, y + 0.6, RH_ZINC)
	for k in 6:
		_kbox(w * 0.62, w * 0.92, -14.8 + k * 1.65, -13.4 + k * 1.65, y + 0.6, y + 0.72, glass)
	for box: Array in [[0.18, 4.0, 0.6, 0.7, 1.1], [0.3, 9.0, 0.9, 0.5, 0.8], [0.2, 17.0, 1.1, 1.2, 1.4], [0.7, 20.0, 0.8, 0.6, 1.0], [0.42, 23.0, 0.5, 0.5, 0.9]]:
		_kbox(w * float(box[0]) - float(box[2]), w * float(box[0]) + float(box[2]), -float(box[1]) - float(box[3]),
				-float(box[1]) + float(box[3]), y, y + float(box[4]), RH_ZINC.lightened(0.1))


## No. 27's lantern takes only a part of the roof's width: [s0, s1, v0, v1, eaves, ridge].
func _rh_cabin(q: PackedVector2Array, c: Array, wall: Color, tile: Color, foot: float) -> void:
	var s0: float = c[0]
	var s1: float = c[1]
	var v0: float = c[2]
	var v1: float = c[3]
	var mid := (v0 + v1) * 0.5
	var ring := PackedVector2Array([_rh_at(q, s0, v0), _rh_at(q, s1, v0), _rh_at(q, s1, v1), _rh_at(q, s0, v1)])
	_prism(ring, foot, float(c[4]), wall, Color(0, 0, 0, 0), M_STONE)
	for s: float in [s0, s1]:
		var side := (q[1] - q[0]).normalized() * (1.0 if s == s1 else -1.0)
		var none := Vector2(-1.0, -1.0)
		_tri(_rh_p(q, s, v0, c[4]), _rh_p(q, s, v1, c[4]), _rh_p(q, s, mid, c[5]), Vector3(side.x, 0.0, side.y), wall, none, none, none, -1.0)
	for end: float in [v0 - 0.3, v1 + 0.3]:
		_rh_plane(_rh_p(q, s0, end, float(c[4]) - 0.2), _rh_p(q, s1, end, float(c[4]) - 0.2), _rh_p(q, s1, mid, c[5]), _rh_p(q, s0, mid, c[5]), tile)
	var w := kit_front(ring[2], ring[3])
	kit_casements([w * 0.3, w * 0.7], [float(c[4]) - 1.9], 1.2, 0.4, RH_WHITE, RH_GLASS, Bars.TEE)
	w = kit_front(ring[0], ring[1])
	kit_casements([w * 0.3, w * 0.7], [float(c[4]) - 1.9], 1.2, 0.4, RH_WHITE, RH_GLASS, Bars.TEE)


# --- a corner house: one slope falls to the side street --------------------------------------------

func _rh_corner(h: Dictionary, q: PackedVector2Array) -> void:
	var hip: Dictionary = h["hip"]
	var left: bool = hip["side"] == "l"
	var so := 0.0 if left else 1.0
	var si := 1.0 - so
	var tile := _rh_tile(h)
	var low: float = hip["out"]
	var high: float = hip["in"]
	var va: float = hip["a"]
	var vb: float = hip["b"]
	var depth := _rh_depth(q)
	var w := q[0].distance_to(q[1])
	var over := 0.35 / w * (-1.0 if left else 1.0)
	var fall := 0.35 * (high - low) / w
	var o0 := _rh_p(q, so + over, -0.3, low - fall)
	var o1 := _rh_p(q, so + over, depth + 0.3, low - fall)
	var ia := _rh_p(q, si, va, high)
	var ib := _rh_p(q, si, minf(vb, depth), high)
	_rh_plane(o0, o1, ib, ia, tile)
	var fronts := _rh_p(q, si, -0.3, low - fall)
	if va > 0.5:
		_rh_plane(o0, fronts, ia, o0, tile)
	else:
		_rh_gable_wall(h, q, low, high, left)
	if vb < depth - 0.5:
		_rh_plane(o1, _rh_p(q, si, depth + 0.3, low - fall), ib, o1, tile)
	var section: Array = [[0.0, low], [va, high], [minf(vb, depth), high], [depth, low]]
	if va < 0.5:
		section.remove_at(0)
	if vb > depth - 0.5:
		section[-1] = [depth, high]
	_rh_party(q, section, si, false, Color(0, 0, 0, 0), 12.0, RH_SIDE, 0.32, hip.get("proud", 0.0))
	_rh_street_wall(h, q[3] if left else q[1], q[0] if left else q[2], low, int(hip["bays"]), hip)
	# Dormers up the street slope, two rows on the long ones.
	var out := _b
	var pitch := (high - low) / w
	var n := 0
	for v: float in hip["dormers"]:
		var up: float = hip.get("row", 0.3 if n % 2 == 0 else 0.42)
		var s := lerpf(so, si, up)
		_rh_dormer(_rh_at(q, s, v), out, lerpf(low, high, up), 1.25, 1.35, pitch, Color(h.get("sheet", "#7d8588")))
		n += 1
	if h.has("front_dormers"):
		_rh_frame(q)
		for s: float in h["front_dormers"]:
			var v := 2.6
			_rh_dormer(_rh_at(q, s, v), _b, low + (high - low) * v / va, 1.2, 1.4, (high - low) / va, Color("#7d8588"))
	if h.has("cabin"):
		_rh_cabin(q, h["cabin"], Color(h.get("cabin_col", "#ece6d8")), tile, float(h.get("cabin_foot", 22.5)))


## A corner house's wall on the side street, from `a` to `b`: its own windows, base and openings.
func _rh_street_wall(h: Dictionary, a: Vector2, b: Vector2, low: float, bays: int, hip: Dictionary) -> void:
	var length := kit_front(a, b)
	kit_night("flats_warm")
	var col := _rh_plaster(h.get("side_col", h["col"]))
	var trim := Color(h["trim"])
	var frame := Color(h.get("frame", "#f0ece2"))
	var base_top: float = h.get("base_top", 7.2)
	_wall(a, b, _g - 0.6, low, _b, col)
	if h.has("bare"):
		return
	_kquad(0.0, length, _g - 0.3, base_top, 0.03, _rh_plaster(h["base"]))
	kit_ledge(0.0, length, low - 0.32, 0.32, trim.lerp(col, 0.25), 0.3)
	kit_ledge(0.0, length, base_top + 0.2, 0.18, trim.lerp(col, 0.3), 0.12)
	var open := length - float(hip.get("blank", 0.0))  # a buttress by the square has no windows
	for r: Array in h["rows"]:
		if float(r[0]) + float(r[1]) > low - 0.3:
			continue
		for k in bays:
			kit_tenement_window(open * (k + 0.5) / bays, float(r[0]), float(r[1]), h["hw"], frame, trim, Head.NONE, RH_GLASS, Bars.CROSS)
	kit_face(0.03)
	for k in bays:
		var kind := "a" if k % 2 == 1 else "s"
		if hip.get("cellar", false) and k != 2:
			_rh_low_arch(open * (k + 0.5) / bays)
			continue
		_rh_opening(["w", (k + 0.5) / bays, 0.5, 1.4] if hip.has("plain") else [kind, (k + 0.5) / bays, 0.7, 1.6], open, trim, frame)
	kit_face(0.0)
	var out := 0.45 * (hip.get("steps", []) as Array).size()
	if out > 0.0:
		_collide(PackedVector2Array([_w(open, 0.0), _w(length, 0.0), _w(length, out), _w(open, out)]))
	for y: float in hip.get("steps", []):
		# The buttress steps back under strips of tiles.
		_kbox(open, length, 0.0, out, _g - 0.3, y, _rh_plaster(h["col"]))
		var p0 := _w(open - 0.1, out + 0.12)
		var p1 := _w(length + 0.1, out + 0.12)
		var p2 := _w(length + 0.1, out - 0.45)
		var p3 := _w(open - 0.1, out - 0.45)
		_rh_plane(Vector3(p0.x, y - 0.1, p0.y), Vector3(p1.x, y - 0.1, p1.y), Vector3(p2.x, y + 0.85, p2.y), Vector3(p3.x, y + 0.85, p3.y), _rh_tile(h))
		out -= 0.45


## A wide low arched window of a wine cellar's ground floor (no. 15 on Świętojańska).
func _rh_low_arch(u: float, rise := 1.0, half_width := 1.05) -> void:
	for r: Array in [[1.16, RH_CREAM.darkened(0.12), 0.03], [1.0, RH_GLASS.darkened(0.15), 0.06]]:
		var hw := half_width * float(r[0])
		var y := _g + rise
		_kquad(u - hw, u + hw, y - 0.1 * float(r[0]), y + 0.75, _face + float(r[2]), r[1])
		for k in 6:
			_ktri(u, y + 0.75, u + cos(PI * k / 6.0) * hw, y + 0.75 + sin(PI * k / 6.0) * 0.62 * float(r[0]),
					u + cos(PI * (k + 1) / 6.0) * hw, y + 0.75 + sin(PI * (k + 1) / 6.0) * 0.62 * float(r[0]), _face + float(r[2]), r[1])


## A corner house whose slope runs through to the front: the wedge of wall under it, a low parapet
## and two attic windows in it.
func _rh_gable_wall(h: Dictionary, q: PackedVector2Array, low: float, high: float, left: bool) -> void:
	var w := _rh_frame(q)
	var col := _rh_plaster(h["col"])
	var ui := w if left else 0.0
	var uo := 0.0 if left else w
	_ktri(uo, low, ui, low, ui, high, 0.0, col)
	if h["hip"].get("plain_front", false):
		return  # an attic wall stands before it (`_rh_raised`)
	kit_ledge(0.0, w, low - 0.1, 0.2, _rh_tile(h), 0.25)
	# The coping up the slope.
	var a := _w(uo, 0.0)
	var b := _w(ui, 0.0)
	_beam(Vector3(a.x, low + 0.12, a.y), Vector3(b.x, high + 0.12, b.y), 0.34, RH_WALL.lightened(0.12))
	for x: float in [0.52, 0.8]:
		var u := w * (x if left else 1.0 - x)
		kit_casement(u, low + 0.9, 1.2, 0.42, RH_WHITE, RH_GLASS, Bars.TEE, true, Color(h["trim"]))


# --- the yard side ---------------------------------------------------------------------------------

func _rh_yard(h: Dictionary, q: PackedVector2Array) -> void:
	var w := kit_front(q[2], q[3])
	kit_night("flats_warm")
	var col := Color(h["back"])
	var top: float = float(h["roof"][-1][1]) if h.has("roof") else float(h["hip"]["out"])
	if h.has("hip") and float(h["hip"]["b"]) > _rh_depth(q) - 0.5:
		var left: bool = h["hip"]["side"] == "l"
		_ktri(w if left else 0.0, top, 0.0 if left else w, top, 0.0 if left else w, float(h["hip"]["in"]), 0.0, col)
	_wall(q[2], q[3], _rh_foot(h, q), top, _b, col)
	_rh_ridge_end(h, w, top, _rh_depth(q), col, h.get("yard_attic", false))
	if h.get("bare_yard", false):
		return
	if h.has("yard_gable"):
		var rise: float = h["yard_gable"]
		kit_pediment(w * 0.5, w * 0.38, top, rise, col, _rh_tile(h), 0.2)
	if h.has("cross"):
		var depth := _rh_depth(q)
		_rh_raked_wall(0.0, w, top, top + _rh_cross(h, 1.0, depth), top + _rh_cross(h, 0.0, depth), col)
	if h.has("bare") and int(h["yard_bays"]) == 0:
		return
	var gap := 0.03 if h.has("coping") else 0.0  # as on the front
	var drop := 0.06 if h.has("grade") else 0.0
	kit_ledge(gap, w - gap, top - 0.3 - drop, 0.3, col.lightened(0.12), 0.25)
	var bays: int = h.get("yard_bays", 2 if w < 6.6 else 3)
	var rows: Array[float] = []
	var floor_ground := _rh_grade(h, 2, 3, _g)
	var y := top - 2.6
	var floor_limit: int = h.get("yard_floors", 99)
	while y > _rh_yard_minimum(h, floor_ground) and rows.size() < floor_limit:
		rows.append(y)
		y -= 2.3 if h.has("yard_openings") else 3.3
	var cols: Array[float] = []
	for k in bays:
		cols.append(w * (k + 0.5) / bays)
	var hw := minf(0.5, w / maxi(bays, 1) * 0.5 - 0.39) if h.has("grade") else 0.5
	if hw > 0.15 and bays > 0:
		kit_casements(cols, rows, 1.6, hw, Color(h.get("yard_frame", RH_WHITE)), RH_GLASS, Bars.TEE, true)
	_rh_yard_openings(h, w, floor_ground)


# --- House rows with surveyed ground and more than one street face -------------------------------

## A house whose roof has no plain cross-section: the measured model's own facets ("shell"), and the
## street walls, roof windows and terrace rims laid on them. Mariensztat's office house.
func _rh_shell_house(row: Dictionary, q: PackedVector2Array) -> void:
	# "plan" is the shell's real outline where the four corners of "q" cut across it.
	_collide(_pts(row["plan"]) if row.has("plan") else q)
	var shell: Dictionary = row["shell"]
	var points: Array = shell["v"]
	var wall := _rh_plaster(row["col"])
	var sheet := Color(row["sheet"])
	var none := Vector2(-1.0, -1.0)
	for part: Array in [["roof", sheet, RH_ROOF_MODE], ["wall", wall, M_STONE], ["deck", Color("#b9b4aa"), M_STONE]]:
		_mode = part[2]
		var order: Array = shell.get(part[0], [])
		for i in range(0, order.size(), 3):
			var t: Array[Vector3] = []
			for k in 3:
				var at := int(order[i + k]) * 3
				t.append(Vector3(points[at], points[at + 1], points[at + 2]))
			# The model winds its facets clockwise, seen from outside.
			_tri(t[0], t[1], t[2], (t[2] - t[0]).cross(t[1] - t[0]).normalized(), part[1], none, none, none, -1.0)
	_mode = M_STONE
	for f: Array in row["faces"]:
		var foot := minf(f[5], f[6]) - 0.6
		_rh_free_face(row, Vector2(f[0], f[1]), Vector2(f[2], f[3]), f[4], foot, f[5], f[6], _rh_return_face(row, f[7]))
	var frame := Color("#f0ece2")
	var trim := Color(row["trim"])
	for f: Array in row.get("windows", []):
		kit_front(Vector2(f[0], f[1]), Vector2(f[2], f[3]))
		for o: Array in f[4]:
			kit_casement(o[0], o[1], o[2], o[3], frame, RH_GLASS, Bars.MULLION, true, trim)
	for f: Array in row.get("rims", []):
		var w := kit_front(Vector2(f[0], f[1]), Vector2(f[2], f[3]))
		_kbox(0.0, w, -0.42, 0.06, float(f[4]) - 0.1, float(f[4]) + 0.75, sheet)
		_kbox(0.0, w, -0.47, 0.1, float(f[4]) + 0.75, float(f[4]) + 0.85, RH_WHITE)
	for d: Array in row.get("hoods", []):
		var on := _rh_on_shell(shell, Vector2(d[0], d[1]))
		_rh_dormer(Vector2(d[0], d[1]), Vector2(on.x, on.z), on.y, d[2], d[3], Vector2(on.x, on.z).length(), RH_LEAD, "round", true, M_STONE)
	for c: Array in row.get("stacks", []):
		var on := _rh_on_shell(shell, Vector2(c[0], c[1]))
		var down := Vector2(on.x, on.z).normalized()
		kit_front(Vector2(c[0], c[1]), Vector2(c[0], c[1]) + down)
		_rh_stack(Vector2.ZERO, Vector2(c[2], 0.36), on.y - 1.2, on.y + 2.2, RH_FIRE)
	if not row.has("glass_bay"):
		return
	var street: Array = row["faces"][0]
	kit_front(Vector2(street[0], street[1]), Vector2(street[2], street[3]))
	var pitch: Array = row["roof"]
	var eave: float = pitch[0][1]
	var slope := (float(pitch[1][1]) - eave) / float(pitch[1][0])
	_rh_street_bays(row, eave, slope, sheet, wall)
	for u: float in row["roof_lights"]:
		_rh_shell_light(shell, u, 0.55, 0.8, 1.75, 0.08, RH_WHITE)
		_rh_shell_light(shell, u, 0.42, 0.92, 1.63, 0.12, Color("#c9d6dc"))


## Where a plan point meets the shell's roof: the height in y, the fall towards the eave in x and z.
func _rh_on_shell(shell: Dictionary, at: Vector2) -> Vector3:
	var v: Array = shell["v"]
	var order: Array = shell["roof"]
	for i in range(0, order.size(), 3):
		var t: Array[Vector3] = []
		for k in 3:
			var n := int(order[i + k]) * 3
			t.append(Vector3(v[n], v[n + 1], v[n + 2]))
		if Geometry2D.point_is_inside_triangle(at, Vector2(t[0].x, t[0].z), Vector2(t[1].x, t[1].z), Vector2(t[2].x, t[2].z)):
			var up := (t[2] - t[0]).cross(t[1] - t[0])
			var fall := Vector2(up.x, up.z) / up.y
			return Vector3(fall.x, t[0].y - fall.dot(at - Vector2(t[0].x, t[0].z)), fall.y)
	push_error("rynek_houses: no roof under %s" % at)
	return Vector3(0.0, 0.0, 1.0)


## The estate's long whitewashed chimney slab with its row of dark flues: `half` is half its length and thickness.
func _rh_stack(at: Vector2, half: Vector2, foot: float, top: float, plaster: Color) -> void:
	_kbox(at.x - half.x, at.x + half.x, at.y - half.y, at.y + half.y, foot, top - 0.2, plaster)
	_kbox(at.x - half.x - 0.08, at.x + half.x + 0.08, at.y - half.y - 0.08, at.y + half.y + 0.08, top - 0.2, top, RH_WALL.darkened(0.14))
	var flues := maxi(roundi(half.x * 2.4), 2)
	for k in flues:
		var d := (float(k) + 0.5) / flues * 2.0 - 1.0
		_cap(_lrect(Rect2(at.x + d * half.x * 0.9 - 0.13, at.y - 0.14, 0.26, 0.28)), top + 0.028, Color("#665b51"))


## A flat pane on the shell's street pitch, `lift` metres over it; `v0` and `v1` are metres behind the front.
func _rh_shell_light(shell: Dictionary, u: float, hw: float, v0: float, v1: float, lift: float, col: Color) -> void:
	var p: Array[Vector3] = []
	for c: Vector2 in [Vector2(u - hw, v0), Vector2(u + hw, v0), Vector2(u + hw, v1), Vector2(u - hw, v1)]:
		var at := _w(c.x, -c.y)
		p.append(Vector3(at.x, _rh_on_shell(shell, at).y + lift, at.y))
	_rh_plane(p[0], p[1], p[2], p[3], col, M_STONE)


## The office house's street side: the pointed bay with its strip of glass, and the grey middle bay.
func _rh_street_bays(row: Dictionary, eave: float, slope: float, sheet: Color, wall: Color) -> void:
	var g := (float(row["survey"][0]) + float(row["survey"][1])) * 0.5
	var bay: Array = row["glass_bay"]
	var u: float = bay[0]
	var hw: float = bay[1]
	var rise: float = bay[2]
	var white := Color("#f0ece2")
	_kbox(u - hw, u + hw, 0.0, 0.3, g, eave, wall)
	_ktri(u - hw, eave, u + hw, eave, u, eave + rise, 0.3, wall)
	kit_face(0.3)
	kit_stair_strip(u, g + 3.0, eave + 0.25, 0.62, white, RH_GLASS)
	kit_face(0.0)
	var back := _w(u, -rise / slope)
	var top := _w(u, 0.5)
	for side: float in [-1.0, 1.0]:
		var low := _w(u + side * (hw + 0.2), 0.5)
		var foot := _w(u + side * (hw + 0.2), 0.0)
		_rh_plane(Vector3(low.x, eave - 0.12, low.y), Vector3(top.x, eave + rise + 0.1, top.y), Vector3(back.x, eave + rise + 0.1, back.y),
				Vector3(foot.x, eave + 0.02, foot.y), sheet)
	var grey: Array = row["grey_bay"]
	u = grey[0]
	hw = grey[1]
	var stone := Color("#b7aeac")
	_kbox(u - hw, u + hw, 0.0, 0.4, g, eave + 0.55, stone)
	_kbox(u - hw - 0.12, u + hw + 0.12, -0.5, 0.5, eave + 0.55, eave + 0.75, sheet)
	_kbox(u - hw * 0.55, u + hw * 0.55, -0.7, 0.45, eave + 0.75, eave + 1.05, sheet)
	kit_face(0.4)
	for y: float in [g + 0.9, g + 4.6, g + 8.3]:
		for side: float in [-1.0, 1.0]:
			kit_casement(u + side * hw * 0.48, y, 1.9, 0.52, Color("#4a4749"), RH_GLASS, Bars.MULLION, true, stone.darkened(0.12))
	kit_face(0.0)


func _rh_free_house(row: Dictionary, q: PackedVector2Array) -> void:
	var grade: Array = row["survey"]
	_g = (float(grade[0]) + float(grade[1])) * 0.5
	var h := _rh_spaced(row)
	var foot := _rh_survey_foot(h, q, grade)
	var roof: Array = h["roof"]
	var back := float(roof[-1][1])
	var depth := _rh_depth(q)
	var bevel: Array = h.get("bevel", [])
	var front := PackedVector2Array([q[0], q[1]])
	var cut := Vector2.ZERO
	if not bevel.is_empty():
		var corner := 0 if bevel[0] == "l" else 1
		var rear := q[3] if corner == 0 else q[2]
		front[corner] = q[corner].move_toward(q[1 - corner], float(bevel[1]))
		cut = q[corner].move_toward(rear, float(bevel[2]))
	_rh_free_face(h, front[0], front[1], float(h["eave"]), foot, grade[0], grade[1])
	_rh_survey_front_details(h, front)
	var yard: Dictionary = h.get("yard", {})
	if yard.is_empty():
		yard = {"bays": h.get("yard_bays", 2 if q[2].distance_to(q[3]) < 9.0 else 3), "ground": []}
	_rh_free_face(h, q[2], q[3], back, foot, grade[2], grade[3], _rh_return_face(h,
			{"col": h["back"], "base": h["back"], "passage": h.get("passage", []), "passages": h.get("passages", [])}.merged(yard, true)))
	_rh_ridge_end(h, q[2].distance_to(q[3]), back, depth, _rh_plaster(h["back"]), h.get("yard_attic", false))
	for s: int in [0, 1]:
		var side := "l" if s == 0 else "r"
		var start := q[s]
		var end := q[3 - s]
		var facade: Dictionary = h.get("sides", {}).get(side, {})
		var low := minf(float(h["eave"]), back)
		var cut_v := 0.0
		if not bevel.is_empty() and side == bevel[0]:
			cut_v = depth * start.distance_to(cut) / start.distance_to(end)
			start = cut
			var a := cut if s == 0 else front[s]
			var b := front[s] if s == 0 else cut
			var corner_face: Dictionary = bevel[3]
			_rh_free_face(h, a, b, float(h["eave"]), foot, grade[s], grade[s], _rh_return_face(h, corner_face))
		if not facade.is_empty():
			var a := end if s == 0 else start
			var b := start if s == 0 else end
			_rh_free_face(h, a, b, low, foot, grade[3] if s == 0 else grade[1],
					grade[0] if s == 0 else grade[2], _rh_return_face(h, facade))
		else:
			_collide(PackedVector2Array([start, end]), false)
		_rh_free_side(h, q, s, low if not facade.is_empty() else foot, cut_v)
	_g = (float(grade[0]) + float(grade[1])) * 0.5
	if h.has("passage"):
		_rh_passage(h, q)
	_rh_passage_tunnels(h, q, foot)
	_rh_free_roof(h, q)


func _rh_return_face(h: Dictionary, face: Dictionary) -> Dictionary:
	return {"col": h["col"], "base": h["base"], "ground": [], "balconies": [], "arcade": [],
		"gallery": [], "centre": [], "sgraffito": [], "stair_glass": 0.0, "awning": [],
		"pediment": [], "passage": [], "passages": [], "blind_arches": false, "grilles": false, "blank": false,
		"rustic": false, "entry_balcony": 0.0, "ledges": [], "pilasters": false,
		"parapet_panels": false, "wall_cover": [], "glass_canopy": []}.merged(face, true)


func _rh_free_face(row: Dictionary, a: Vector2, b: Vector2, top: float, foot: float,
		g0: float, g1: float, extra := {}) -> void:
	var h := row.merged(extra, true)
	var w := kit_front(a, b)
	_g = (g0 + g1) * 0.5
	kit_night("flats_warm")
	var col := _rh_plaster(h["col"])
	var trim := Color(h["trim"])
	var frame := Color(h.get("frame", "#f0ece2"))
	var base := _rh_plaster(h["base"])
	if h.get("blank", false):
		_wall(a, b, foot, top, _b, col)
		_rh_blank_ivy(h, w, top)
		_collide(PackedVector2Array([a, b]), false)
		return
	var base_top := minf(top - 0.45, _g + float(h.get("base_rise", 4.0)))
	if not extra.is_empty():
		# Opposite sides can have different grades and eaves on the slope.
		h["eave"] = top
		h["base_top"] = base_top
		h = _rh_spaced(h)
		h["x"] = extra.get("x", h["x"])
	var arcade: Array = h.get("arcade", [])
	var gallery: Array = h.get("gallery", [])
	var passage: Array = h.get("passage", [])
	var upper := top
	if not gallery.is_empty():
		upper = base_top
	if not arcade.is_empty():
		_rh_arcade_base(arcade, w, foot, base_top, col, base, trim, h.get("arcade_form", ""))
	elif not passage.is_empty():
		var hw := float(passage[0]) * 0.5
		_rh_base_panel(0.0, w * 0.5 - hw, foot, base_top, base)
		_rh_base_panel(w * 0.5 + hw, w, foot, base_top, base)
	elif _rh_passage_base(h, w, foot, base_top, base): pass
	else:
		_rh_base_panel(0.0, w, foot, base_top, base)
	if upper - base_top > 0.02:
		_rh_upper_face(h, a, b, base_top, upper, col, extra)
	kit_ledge(0.04, w - 0.04, base_top - 0.12, 0.12, trim.lerp(base, 0.27), 0.13)
	_rh_survey_cornice(h, w, top)
	if arcade.is_empty() and passage.is_empty() and (h.get("passages", []) as Array).is_empty():
		_collide(PackedVector2Array([a, b]), false)
	_rh_free_ground(h, w, g0, g1, base_top, trim, frame, base)
	if not gallery.is_empty():
		_rh_gallery(gallery, h["rows"], w, base_top, top, col, trim)
		return
	_rh_free_windows(h, w, top, trim, frame, col, base_top)
	_mz_parts._mz_face_parts(self, h, w, top, base_top, col, trim, Vector2(g0, g1))
	if extra.is_empty():
		_rh_street_details(h, w, top, col, trim)
	_rh_survey_face_details(h, w, base_top, top)


func _rh_base_panel(u0: float, u1: float, foot: float, top: float, col: Color) -> void:
	if u1 - u0 > 0.02:
		_wall(_w(u0, 0.0), _w(u1, 0.0), foot, top, _b, col, u0)


func _rh_free_ground(h: Dictionary, w: float, g0: float, g1: float, top: float,
		trim: Color, frame: Color, base: Color) -> void:
	var g := _g
	if h.get("rustic", false):
		kit_bands(0.06, w - 0.06, minf(g0, g1) + 0.35, top - 0.12, 0.55, base.darkened(0.15))
	for opening: Array in h.get("ground", []):
		var share := float(opening[1])
		var u := share * w
		var hw := minf(float(opening[2]), w / maxi((h["ground"] as Array).size(), 1) * 0.5 - 0.29)
		if hw < 0.19:
			continue
		var kind := str(opening[0])
		var surround := 0.35 if kind in ["w", "r"] else (0.75 if kind == "p" else 0.24)
		if minf(u, w - u) < hw + surround + 0.35:
			continue
		_g = lerpf(g0, g1, share)
		var tall := minf(float(opening[3]), top - _g - (1.08 if kind in ["w", "r"] else 0.82))
		if tall < 0.45:
			continue
		kit_face(0.025)
		if _rh_survey_ground_window(h, kind, u, hw, tall, frame):
			continue
		if kind == "r":
			kit_tenement_window(u, _g + 0.85, maxf(tall - hw, 0.45), hw, frame, trim, Head.ARCH_HOOD, RH_GLASS)
		else:
			_rh_opening([kind, share, hw, tall], w, trim, frame)
		if kind == "w" and h.get("blind_arches", false):
			var spring := _g + 1.1 + tall + 0.27
			for k in 6:
				var a := PI * k / 6.0
				var b := PI * (k + 1) / 6.0
				var radius := hw + 0.24
				_ktri(u, spring, u + cos(a) * radius, spring + sin(a) * radius * 0.66,
						u + cos(b) * radius, spring + sin(b) * radius * 0.66, 0.036, base.darkened(0.14))
		if kind == "w" and h.get("grilles", false):
			for j in range(-2, 3):
				var x := u + hw * j / 2.8
				_kquad(x - 0.02, x + 0.02, _g + 1.1, _g + 1.1 + tall, 0.211, trim)
	_g = g
	kit_face(0.0)


func _rh_arcade_base(arcade: Array, w: float, foot: float, top: float, col: Color,
		base: Color, trim: Color, form: String) -> void:
	var n := int(arcade[0])
	var depth := float(arcade[1])
	var u0 := float(arcade[2]) * w if arcade.size() > 2 else 0.0
	var u1 := float(arcade[3]) * w if arcade.size() > 3 else w
	var pier := clampf((u1 - u0) / (n * 5.6), 0.48, 0.83)
	_rh_base_panel(0.0, u0, foot, top, base)
	_rh_base_panel(u1, w, foot, top, base)
	if not form.is_empty():
		_mz_parts._mrz_arcade(self, arcade, w, foot, top, base, form)
		for edge: Vector2 in [Vector2(0.0, u0), Vector2(u1, w)]:
			if edge.y - edge.x > 0.02:
				_collide(PackedVector2Array([_w(edge.x, 0.0), _w(edge.y, 0.0)]), false)
		return
	kit_open_arcade(u0, u1, foot, top, n, depth, pier, base, col, trim, false, false)
	var bay := (u1 - u0 - pier) / n
	kit_face(-depth + 0.065)
	for k in n if arcade.size() < 5 or arcade[4] else 0:
		var u := u0 + (k + 0.5) * bay + pier * 0.5
		kit_shop_pane(u, _g + 0.48, top - 0.79, maxf((bay - pier) * 0.44, 0.28), RH_OAK, RH_GLASS, Color("#ffd49a"))
	kit_face(0.0)
	for p: Vector4 in kit_arcade_piers(u0, u1, n, depth, pier):
		_collide(_lrect(Rect2(p.x, p.z, p.y - p.x, -p.z)))
	for edge: Array in [[0.0, u0, 0.0], [u1, w, 0.0], [u0, u1, -depth]]:
		if float(edge[1]) - float(edge[0]) > 0.02:
			_collide(PackedVector2Array([_w(edge[0], edge[2]), _w(edge[1], edge[2])]), false)


func _rh_gallery(gallery: Array, rows: Array, w: float, base: float, top: float,
		col: Color, trim: Color) -> void:
	var bays := int(gallery[0])
	var depth := float(gallery[1])
	var bay := w / bays
	var sill := base
	for k in rows.size():
		var head: float = top - 0.32 if k == rows.size() - 1 else (float(rows[k][0]) + float(rows[k + 1][0])) * 0.5 + 0.55
		_kbox(0.0, w, -depth, 0.0, sill, sill + 0.24, trim)
		_kbox(0.0, w, -depth, 0.0, head - 0.24, head, trim)
		for j in bays:
			var u := j * bay
			var start := u + 0.19
			var end := u + bay - 0.19
			kit_deep_loggia(start, end, sill + 0.24, head - 0.24, 0.0, -depth,
					col.darkened(0.25), trim, RH_GLASS, _lit_flat((start + end) * 0.5, sill))
			_kbox(u, start, -0.25, 0.0, sill + 0.24, head - 0.24, trim)
			_kbox(end, u + bay, -0.25, 0.0, sill + 0.24, head - 0.24, trim)
			kit_railing(start, end, sill + 0.24, sill + 1.08, trim, 0.55, 0.045)
		sill = head


func _rh_free_windows(h: Dictionary, w: float, top: float, trim: Color, frame: Color, col: Color, base: float) -> void:
	if _rh_pattern_windows(h, w, top, base, trim, frame, col):
		return
	var centre: Array = h.get("centre", [])
	var stair := float(h.get("stair_glass", 0.0))
	var mid_hw := w * float(centre[0]) if not centre.is_empty() else 0.0
	if not centre.is_empty():
		_kbox(w * 0.5 - mid_hw, w * 0.5 + mid_hw, 0.01, float(centre[1]), base, top - 0.02, col)
		if h.get("gable", false):
			_mz_parts._mz_cross_gable(self, h, w * 0.5, mid_hw, top - 0.02, col, trim, _rh_tile(h))
		else:
			kit_pediment(w * 0.5, mid_hw + 0.07, top - 0.06, float(centre[2]), trim, RH_ZINC, float(centre[1]) + 0.15)
	if stair > 0.0:
		kit_stair_strip(w * 0.5, base + 0.18, top - 0.5, stair * 0.5, frame, RH_GLASS)
	var bays: Array = h["x"]
	if h.has("bays") and h["bays"] != bays.size():
		bays = []
		for k in int(h["bays"]):
			bays.append((k + 0.5) / float(h["bays"]))
	var rows: Array = h["rows"]
	var bay_width := w / maxi(bays.size(), 1)
	for floor_index in rows.size():
		var row: Array = rows[floor_index]
		var y := float(row[0])
		var head: int = h.get("window_head", Head.LINTEL)
		var rise := 0.58 if head in [Head.ARCH, Head.ARCH_HOOD] else 0.47
		var headroom := 0.86 if h.get("parapet_panels", false) else 0.36
		var desired := float(h.get("window_height", row[1]))
		if floor_index + 1 < rows.size():
			desired = minf(desired, float(rows[floor_index + 1][0]) - y - rise - 0.29)
		var tall := minf(desired, top - y - rise - headroom)
		if y < base + 0.05 or tall < 0.45:
			continue
		for s: float in bays:
			var u := w * s
			var hw := minf(float(h["hw"]), minf(bay_width * 0.5 - 0.31, minf(u, w - u) - 0.73))
			if hw < 0.2 or (stair > 0.0 and absf(u - w * 0.5) < stair * 0.5 + hw + 0.32):
				continue
			kit_face(float(centre[1]) + 0.012 if mid_hw > 0.0 and absf(u - w * 0.5) < mid_hw else 0.0)
			kit_tenement_window(u, y, tall, hw, frame, trim, head, RH_GLASS, Bars.MULLION)
			var balconies: Array = h.get("balconies", [])
			if balconies.any(func(at: float) -> bool: return is_equal_approx(at, s)) \
					and floor_index in h.get("balcony_storeys", range(rows.size())):
				kit_balcony(u, y + 0.04, hw + 0.33, Balcony.IRON, RH_PIPE, trim, 0.78)
				if h.has("creeper"):
					_mz_parts._mz_trailing_vines(self, u, y, hw, Color(h["creeper"]))
			if h.get("shutters", false):
				for side: float in [-1.0, 1.0]:
					var at := u + side * (hw + 0.25)
					_kquad(at - 0.10, at + 0.10, y, y + tall, _face + 0.13, RH_WHITE)
	kit_face(0.0)
	_rh_free_dress(h, w, top, base, trim, col)


func _rh_free_dress(h: Dictionary, w: float, top: float, base: float, trim: Color, col: Color) -> void:
	for y: float in h.get("ledges", []):
		kit_ledge(0.06, w - 0.06, y, 0.13, trim, 0.14)
	var awning: Array = h.get("awning", [])
	if not awning.is_empty():
		_rh_awning(w * float(awning[0]), w * float(awning[1]))
	var picture: Array = h.get("sgraffito", [])
	if not picture.is_empty():
		_rh_sgraffito(w * float(picture[0]), _g + 0.8, float(picture[1]), float(picture[2]))
	var pediment: Array = h.get("pediment", [])
	if not pediment.is_empty():
		kit_pediment(w * float(pediment[0]), float(pediment[1]), top - 0.12, float(pediment[2]), trim, RH_ZINC, 0.32)
	if float(h.get("entry_balcony", 0.0)) > 0.0:
		kit_balcony(w * 0.5, base + 0.3, float(h["entry_balcony"]), Balcony.IRON, RH_PIPE, trim, 0.95)
	if h.get("niche", false):
		_rh_low_arch(w * 0.5, base - _g + 2.95, minf(w * 0.25, 0.63))
	if h.get("pilasters", false):
		for k in range(1, int(h["bays"])):
			var u := w * k / float(h["bays"])
			_kquad(u - 0.09, u + 0.09, base + 0.07, top - 0.36, 0.115, col.lightened(0.12))
	if h.get("parapet_panels", false):
		for s: float in h["x"]:
			_kquad(w * s - 0.43, w * s + 0.43, top - 0.76, top - 0.43, 0.062, trim)


func _rh_sgraffito(u: float, y: float, w: float, tall: float) -> void:
	var start := u - w * 0.5
	_kquad(start, start + w, y, y + tall, 0.025, Color("#e3c795"))
	for p: Array in [[0.08, 0.59, 0.27, 0.84, 0.47, 0.59, "#9c603a"],
			[0.53, 0.59, 0.71, 0.78, 0.93, 0.59, "#bb864e"],
			[0.18, 0.23, 0.22, 0.55, 0.34, 0.22, "#734a37"],
			[0.43, 0.2, 0.49, 0.54, 0.60, 0.23, "#855538"],
			[0.64, 0.22, 0.78, 0.55, 0.89, 0.23, "#976744"],
			[0.12, 0.18, 0.88, 0.18, 0.69, 0.06, "#b98148"]]:
		_ktri(start + w * p[0], y + tall * p[1], start + w * p[2], y + tall * p[3],
				start + w * p[4], y + tall * p[5], 0.049, Color(p[6]))


func _rh_passage(h: Dictionary, q: PackedVector2Array) -> void:
	var opening: Array = h["passage"]
	var hw := float(opening[0]) * 0.5
	var height := float(opening[1])
	var grade: Array = h["survey"]
	var arches: Array[PackedVector3Array] = []
	for edge: int in [0, 2]:
		var a := q[edge]
		var b := q[edge + 1]
		var axis := (b - a).normalized()
		var c := (a + b) * 0.5
		var g := (float(grade[edge]) + float(grade[edge + 1])) * 0.5
		var front := kit_front(a, b)
		var top := g + float(h.get("base_rise", 4.0))
		var spring := g + height - hw * 0.42
		var ring := PackedVector3Array()
		var col := _rh_plaster(h["base"] if edge == 0 else h["back"])
		for k in 7:
			var t := PI * k / 6.0
			var u := -cos(t) * hw
			var y := spring + sin(t) * hw * 0.42
			ring.append(Vector3(c.x + axis.x * u, y, c.y + axis.y * u))
			if k == 0:
				continue
			var p := front * 0.5 - cos(t - PI / 6.0) * hw
			var r := front * 0.5 + u
			var low := ring[k - 1].y
			_ktri(p, low, r, y, p, top, 0.0, col)
			_ktri(p, top, r, y, r, top, 0.0, col)
			_ktri(p, low, r, y, p, low + 0.2, 0.035, RH_WHITE)
			_ktri(p, low + 0.2, r, y, r, y + 0.2, 0.035, RH_WHITE)
		arches.append(ring)
		for side: float in [-1.0, 1.0]:
			_collide(PackedVector2Array([c + axis * hw * side, c + axis * front * 0.5 * side]), false)
	var front := arches[0]
	var rear := arches[1]
	var shade := _rh_plaster(h["col"]).darkened(0.46)
	for k in 6:
		var normal := (rear[6 - k] - front[k]).cross(front[k + 1] - front[k]).normalized()
		_quad(front[k], front[k + 1], rear[5 - k], rear[6 - k], normal, shade)
	for k: int in [0, 6]:
		var a := front[k]
		var b := rear[6 - k]
		var inset := (Vector3(q[1].x - q[0].x, 0.0, q[1].y - q[0].y)).normalized() * (1.0 if k == 0 else -1.0)
		_quad(Vector3(a.x, a.y - height, a.z), Vector3(b.x, b.y - height, b.z), b, a, inset, shade)
		_collide(PackedVector2Array([Vector2(a.x, a.z), Vector2(b.x, b.z)]), false)


## Roof bands share their edges across the full plan. Hips taper each band to a ridge setback.
func _rh_free_roof(h: Dictionary, q: PackedVector2Array) -> void:
	if _rh_ridge_roof(h, q): return
	var roof: Array = h["roof"]
	var w := _rh_frame(q)
	var depth := _rh_depth(q)
	var hips: Array = h.get("hips", [0.0, 0.0])
	var peak := _rh_peak(roof)
	var bevel: Array = h.get("bevel", [])
	var bevel_side := -1 if bevel.is_empty() else (0 if bevel[0] == "l" else 1)
	var cut := 0.0 if bevel_side < 0 else float(bevel[2]) * depth / q[bevel_side].distance_to(q[3 - bevel_side])
	var hip_at_cut := 0.0 if bevel_side < 0 else float(hips[bevel_side])
	var materials := {"t": _rh_tile(h), "z": Color(h.get("sheet", "#7d8588")), "c": RH_COPPER, "f": RH_FELT}
	for i in range(1, roof.size()):
		var a: Array = roof[i - 1]
		var b: Array = roof[i]
		var kind: String = b[2] if b.size() > 2 else "t"
		var from: float = a[0]
		var to: float = b[0]
		if kind != "w" and _rh_ridge_plane(h, q, a, b, materials[kind]):
			continue
		if kind == "w":
			_rh_lantern(q, from, a[1], b[1], _rh_plaster(h["col"]), int(b[3]))
			_rh_frame(q)
			continue
		var cuts: Array[float] = [from, to]
		if cut > 0.0:
			var meet := float(bevel[1]) / (float(bevel[1]) / cut + hip_at_cut / maxf(peak, 0.01))
			for v: float in [cut] if hip_at_cut == 0.0 else [meet, cut]:
				if v > from + 0.01 and v < to - 0.01:
					cuts.append(v)
		var terrace: Array = h.get("terrace", [])
		if not terrace.is_empty():
			for v: float in [terrace[2], terrace[3]]:
				if v > from + 0.01 and v < to - 0.01:
					cuts.append(v)
		cuts.sort()
		for j in range(1, cuts.size()):
			var v0 := cuts[j - 1]
			var v1 := cuts[j]
			var y0 := lerpf(float(a[1]), float(b[1]), (v0 - from) / (to - from))
			var y1 := lerpf(float(a[1]), float(b[1]), (v1 - from) / (to - from))
			var edge0 := _rh_roof_span(h, q, hips, v0, peak)
			var edge1 := _rh_roof_span(h, q, hips, v1, peak)
			var col: Color = materials[kind]
			if kind == "t" and h.has("yard_tile") and v0 >= peak:
				col = Color(h["yard_tile"])
			if not terrace.is_empty() and v0 >= float(terrace[2]) - 0.01 and v1 <= float(terrace[3]) + 0.01:
				_rh_roof_patch(h, q, Vector2(edge0.x, terrace[0]), Vector2(edge1.x, terrace[0]), Vector2(v0, y0), Vector2(v1, y1), kind, col)
				_rh_roof_patch(h, q, Vector2(terrace[1], edge0.y), Vector2(terrace[1], edge1.y), Vector2(v0, y0), Vector2(v1, y1), kind, col)
				_rh_roof_terrace(q, terrace, Vector2(v0, y0), Vector2(v1, y1), Color(h.get("deck", "#8e8c8a")))
			else:
				_rh_roof_patch(h, q, edge0, edge1, Vector2(v0, y0), Vector2(v1, y1), kind, col)
			for s in [0, 1]:
				var hip := float(hips[s])
				var b0 := _rh_p(q, edge0[s], v0, y0)
				var b1 := _rh_p(q, edge1[s], v1, y1)
				var a0 := b0
				var a1 := b1
				if s == bevel_side and v0 < cut - 0.01:
					if hip > 0.0:
						a0 = _rh_bevel_roof_edge(h, q, s, cut, hip / w, peak, v0, y0)
						a1 = _rh_bevel_roof_edge(h, q, s, cut, hip / w, peak, v1, y1)
					var axis := (a1 - a0)
					var n := Vector3(-axis.z, 0.0, axis.x).normalized() * (-1.0 if s == 0 else 1.0)
					_rh_profile_wall(a0, a1, h["eave"], n, _rh_plaster(h["col"]))
				elif hip > 0.0:
					a0 = _rh_p(q, s, v0, _rh_free_side_y(h, s, v0))
					a1 = _rh_p(q, s, v1, _rh_free_side_y(h, s, v1))
				else:
					continue
				if a1.distance_to(b1) < 0.02:
					if a0.distance_to(b0) > 0.02:
						_rh_plane(a1, b0, a0, a1, col)
				elif a0.distance_to(b0) < 0.02:
					_rh_plane(a0, a1, b1, a0, col)
				else:
					_rh_plane(a0, a1, b1, b0, col)
	_rh_frame(q)
	for d: Array in h.get("dormers", []):
		var at := _rh_height(roof, float(d[1]))
		_rh_dormer(_rh_at(q, d[0], d[1]), _b, at.x, float(d[3]) if d.size() > 3 else 1.42,
				d[2], at.y, materials["z"], "", true, M_STONE)
	for l: Array in h.get("lights", []):
		_rh_skylight(q, roof, l[0], l[1], float(l[2]) / w, l[3])
	for d: Array in h.get("roof_windows", []):
		_rh_roof_opening(h, q, d)
	_rh_survey_roof_details(h, q)
	for d: Array in h.get("yard_hoods", []):
		var v := depth - float(d[1])
		var at := _rh_height(roof, v)
		_rh_dormer(_rh_at(q, d[0], v), -_b, at.x, float(d[3]), d[2], absf(at.y), RH_LEAD, "", true, M_STONE)
	for c: Array in h.get("chimneys", []):
		if _slab_chimneys:
			_rh_long_chimney(q, c)
		else:
			_rh_chimney(q, c, RH_FIRE, true)
	_rh_parcel_roof_dress(h, q)


func _rh_peak(roof: Array) -> float:
	var high := -INF
	var at := 0.0
	for p: Array in roof:
		if float(p[1]) > high:
			high = p[1]
			at = p[0]
	return at


func _rh_roof_span(h: Dictionary, q: PackedVector2Array, hips: Array, v: float, peak: float) -> Vector2:
	var d := _rh_depth(q)
	var w := q[0].distance_to(q[1])
	var rise := clampf(minf(v / maxf(peak, 0.01), (d - v) / maxf(d - peak, 0.01)), 0.0, 1.0)
	var span := Vector2(float(hips[0]) * rise / w, 1.0 - float(hips[1]) * rise / w)
	var bevel: Array = h.get("bevel", [])
	if not bevel.is_empty():
		var s := 0 if bevel[0] == "l" else 1
		var cut := float(bevel[2]) * d / q[s].distance_to(q[3 - s])
		var inset := float(bevel[1]) / w * maxf(1.0 - v / cut, 0.0)
		if s == 0:
			span.x = maxf(span.x, inset)
		else:
			span.y = minf(span.y, 1.0 - inset)
	return span


## The bevel crosses the end pitch or the main pitch depending on the hip setback at this band.
func _rh_bevel_roof_edge(h: Dictionary, q: PackedVector2Array, s: int, cut: float,
		hip: float, peak: float, v: float, y: float) -> Vector3:
	var w := q[0].distance_to(q[1])
	var d := _rh_depth(q)
	var inset := float(h["bevel"][1]) / w * maxf(1.0 - v / cut, 0.0)
	var rise := clampf(minf(v / maxf(peak, 0.01), (d - v) / maxf(d - peak, 0.01)), 0.0, 1.0)
	var level := lerpf(_rh_free_side_y(h, s, v), y, clampf(inset / maxf(hip * rise, 0.0001), 0.0, 1.0))
	return _rh_p(q, inset if s == 0 else 1.0 - inset, v, level)


func _rh_free_side_y(h: Dictionary, s: int, v: float) -> float:
	var roof: Array = h["roof"]
	if float(h.get("hips", [0.0, 0.0])[s]) > 0.0:
		return lerpf(float(h["eave"]), float(roof[-1][1]), v / float(roof[-1][0]))
	return _rh_height(roof, v).x


func _rh_free_side(h: Dictionary, q: PackedVector2Array, s: int, foot: float, cut: float) -> void:
	var roof: Array = h["roof"]
	var axis := (q[3 - s] - q[s]).normalized()
	var n := Vector3(axis.y, 0.0, -axis.x) * (1.0 if s == 0 else -1.0)
	var side := "l" if s == 0 else "r"
	var col := _rh_plaster(h.get("sides", {}).get(side, {}).get("col", h["col"]))
	var hip := float(h.get("hips", [0.0, 0.0])[s]) > 0.0
	var copings: Array = h.get("coping_sides", [0.18, 0.0])
	var rim := 0.0 if hip else float(copings[s])
	for i in range(1, roof.size()):
		var a: Array = roof[i - 1]
		var b: Array = roof[i]
		var v0 := maxf(cut, float(a[0]))
		var v1 := float(b[0])
		if v1 - v0 < 0.01:
			continue
		var y0 := _rh_free_side_y(h, s, v0) if hip or v0 > float(a[0]) else float(a[1])
		var y1 := _rh_free_side_y(h, s, v1) if hip else float(b[1])
		var p := _rh_p(q, s, v0, y0)
		var r := _rh_p(q, s, v1, y1)
		_rh_survey_side_wall(h, p, r, foot, n, col)
		if rim > 0.0:
			var up := Vector3.UP * rim
			var inset := n * 0.25
			_quad(p, r, r + up, p + up, n, RH_FIRE)
			var normal := (r - p).cross(-inset).normalized()
			_quad(p + up, r + up, r + up - inset, p + up - inset, normal if normal.y > 0.0 else -normal, RH_FIRE)
			_quad(r - inset, p - inset, p + up - inset, r + up - inset, -n, RH_WALL)


func _rh_profile_wall(p: Vector3, r: Vector3, foot: float, n: Vector3, col: Color) -> void:
	var floor_p := Vector3(p.x, foot, p.z)
	var floor_r := Vector3(r.x, foot, r.z)
	var uv := Vector2(-1.0, -1.0)
	if r.y - foot > 0.02:
		_tri(floor_p, floor_r, r, n, col, uv, uv, uv, -1.0)
	if p.y - foot > 0.02:
		_tri(floor_p, r, p, n, col, uv, uv, uv, -1.0)


func _rh_roof_patch(h: Dictionary, q: PackedVector2Array, span0: Vector2, span1: Vector2, a: Vector2,
		b: Vector2, kind: String, col: Color) -> void:
	var p := _rh_p(q, span0.x, a.x, a.y)
	var r := _rh_p(q, span0.y, a.x, a.y)
	var s := _rh_p(q, span1.y, b.x, b.y)
	var t := _rh_p(q, span1.x, b.x, b.y)
	if kind == "t" and col.r > col.g + 0.07:
		col = _mz_parts._mz_weathered_tile(col, (p + r + s + t) * 0.25)
	if kind == "z" and h.has("ribs"):
		var p2 := _local(Vector2(p.x, p.z))
		var r2 := _local(Vector2(r.x, r.z))
		var s2 := _local(Vector2(s.x, s.z))
		var t2 := _local(Vector2(t.x, t.z))
		kit_seamed_pitch(Vector3(p2.x, p.y, p2.y), Vector3(r2.x, r.y, r2.y),
				Vector3(t2.x, t.y, t2.y), Vector3(s2.x, s.y, s2.y), col, h["ribs"])
	else:
		_rh_plane(p, r, s, t, col)


func _rh_roof_terrace(q: PackedVector2Array, terrace: Array, a: Vector2, b: Vector2, col: Color) -> void:
	var l: float = terrace[0]
	var r: float = terrace[1]
	var y: float = terrace[4]
	var p := _rh_p(q, l, a.x, y)
	var t := _rh_p(q, r, a.x, y)
	var u := _rh_p(q, r, b.x, y)
	var v := _rh_p(q, l, b.x, y)
	_quad(p, t, u, v, Vector3.UP, col)
	col = col.darkened(0.14)
	var side := Vector3(_a.x, 0.0, _a.y)
	var out := Vector3(_b.x, 0.0, _b.y)
	_quad(p, v, v + Vector3.UP * (b.y - y), p + Vector3.UP * (a.y - y), side, col)
	_quad(u, t, t + Vector3.UP * (a.y - y), u + Vector3.UP * (b.y - y), -side, col)
	if absf(a.x - float(terrace[2])) < 0.02:
		_quad(p, t, t + Vector3.UP * (a.y - y), p + Vector3.UP * (a.y - y), -out, col)
	if absf(b.x - float(terrace[3])) < 0.02:
		_quad(u, v, v + Vector3.UP * (b.y - y), u + Vector3.UP * (b.y - y), out, col)


func _rh_roof_opening(h: Dictionary, q: PackedVector2Array, d: Array) -> void:
	var at := _rh_height(h["roof"], d[1])
	var centre := _rh_at(q, d[0], d[1])
	var toward := _b
	kit_front_out(centre - _a * float(d[2]) * 0.5, centre + _a * float(d[2]) * 0.5, toward)
	kit_night("flats_warm")
	var w := float(d[2])
	var tall := float(d[3])
	var col := Color(h.get("dormer_sheet", h.get("sheet", "#8a9298")))
	if d[4] in ["shed", "tile"]:
		var end: float = _mz_parts._mz_roof_meet(h["roof"], d[1], at.x + tall + 0.23)
		if end > float(d[1]):
			_mz_parts._mz_shed_dormer(self, w, at.x, tall, end - float(d[1]), _rh_tile(h) if d[4] == "tile" else col)
		_rh_frame(q)
		return
	var run := minf(tall / maxf(at.y, 0.28), float(h["roof"][-1][0]) - float(d[1]) - 0.1)
	_prism(_lrect(Rect2(0.0, -run, w, run)), at.x - 0.16, at.x + tall, RH_WHITE,
			RH_WALL if d[4] == "strip" else Color.TRANSPARENT, M_STONE)
	if d[4] == "round":
		kit_tenement_window(w * 0.5, at.x + 0.12, tall - 0.23, minf(w * 0.34, 0.64),
				RH_WHITE, RH_WALL, Head.ARCH, RH_GLASS, Bars.MULLION)
	elif d[4] == "brow":
		kit_tenement_window(w * 0.5, at.x + 0.11, tall - 0.18, minf(w * 0.34, 0.58),
				RH_WHITE, RH_WALL, Head.ARCH, RH_GLASS, Bars.MULLION)
	else:
		kit_ribbon(0.17, w - 0.17, at.x + 0.15, tall - 0.24, 0.66, RH_WHITE, RH_GLASS)
	var y := at.x + tall
	if d[4] == "strip":
		kit_ledge(-0.12, w + 0.12, y - 0.03, 0.11, col, 0.15)
	else:
		for k in 4:
			var x0 := float(k) / 4.0
			var x1 := float(k + 1) / 4.0
			var a := _w(lerpf(-0.14, w + 0.14, x0), 0.16)
			var b := _w(lerpf(-0.14, w + 0.14, x1), 0.16)
			var c := _w(lerpf(0.0, w, x1), -run)
			var e := _w(lerpf(0.0, w, x0), -run)
			var y0 := y + 0.39 * sin(PI * x0)
			var y1 := y + 0.39 * sin(PI * x1)
			if k > 0:
				_ktri(w * x0, y, w * x1, y, w * x0, y0, 0.0, RH_WHITE)
			if k < 3:
				_ktri(w * x0, y0, w * x1, y, w * x1, y1, 0.0, RH_WHITE)
			_rh_plane(Vector3(a.x, y + 0.5 * sin(PI * x0), a.y), Vector3(b.x, y + 0.5 * sin(PI * x1), b.y),
					Vector3(c.x, y, c.y), Vector3(e.x, y, e.y), col, M_STONE)
	_rh_frame(q)


func _rh_survey_foot(h: Dictionary, q: PackedVector2Array, grade: Array) -> float:
	var ground := float(grade.min())
	if h.get("foot", false) or h.has("ridge_cross") or h.has("window_pattern"):
		ground = minf(ground, _ground_under(q))
	return ground - 0.6


func _rh_front_opening(h: Dictionary, opening: Array, w: float, trim: Color, frame: Color) -> void:
	var ground := _g
	if h.get("ground_at_bay", false):
		var grade: Array = h["grade"]
		_g = lerpf(float(grade[0]), float(grade[1]), float(opening[1]))
	_rh_opening(opening, w, trim, frame, h.has("grade"))
	_g = ground


func _rh_front_plinth(h: Dictionary, w: float, col: Color) -> void:
	if not h.get("ground_at_bay", false):
		_rh_plinth(h["ground"], w, col)
		return
	var grade: Array = h["grade"]
	for span: Vector2 in _rh_paint_spans(h["ground"], w):
		var left := lerpf(float(grade[0]), float(grade[1]), span.x / w)
		var right := lerpf(float(grade[0]), float(grade[1]), span.y / w)
		_ktri(span.x, left - 0.30, span.y, right - 0.30, span.y, right + 0.55, 0.055, col)
		_ktri(span.x, left - 0.30, span.y, right + 0.55, span.x, left + 0.55, 0.055, col)


func _rh_ridge_roof(h: Dictionary, q: PackedVector2Array) -> bool:
	if not h.has("ridge_run"):
		return false
	var run: Array = h["ridge_run"]
	var share: float = run[0]
	var heights: Array = run[1]
	var roof: Array = h["roof"]
	var tile := _rh_tile(h)
	for i in range(1, roof.size()):
		var a: Array = roof[i - 1]
		var b: Array = roof[i]
		var spine0 := _rh_p(q, share, a[0], heights[i - 1])
		var spine1 := _rh_p(q, share, b[0], heights[i])
		for side: float in [0.0, 1.0]:
			var eave0 := _rh_p(q, side, a[0], a[1])
			var eave1 := _rh_p(q, side, b[0], b[1])
			_rh_measured_plane(eave0, spine0, spine1, eave1, tile)
	for end: int in [0, roof.size() - 1]:
		var front := end == 0
		var w := kit_front(q[0], q[1]) if front else kit_front(q[2], q[3])
		var y: float = roof[end][1]
		var crest := w * (share if front else 1.0 - share)
		_ktri(0.0, y, w, y, crest, heights[end], 0.0, _rh_plaster(h["col"] if front else h["back"]))
	if h.has("grade"):
		_rh_measured_sides(h, q, roof)
	else:
		_rh_frame(q)
		for c: Array in h.get("chimneys", []):
			_rh_chimney(q, c, RH_FIRE, true)
	return true


func _rh_street_details(h: Dictionary, w: float, top: float, col: Color, trim: Color) -> void:
	if h.has("shaped_gable"):
		_rh_shaped_gable(w, top, h["shaped_gable"], trim)
	for d: Array in h.get("sloping_buttresses", []):
		_rh_sloping_buttress(w, d)
	if h.has("climber"):
		_rh_climber(w, h["climber"])
	for d: Array in h.get("masonry_patches", []):
		_rh_masonry_patch(w * float(d[0]), _g + float(d[1]), d[2], Color(d[3]))
	if h.has("oval_light"):
		_rh_oval_light(w * 0.5, h["oval_light"], trim)
	for d: Array in h.get("arch_trim", []):
		_rh_arch_band(w * float(d[0]), float(d[1]), _g + float(d[2]), float(d[3]), 0.22, 0.12, Color(d[4]))
	for share: float in h.get("rail_panels", []):
		var y := float(h["rows"][0][0]) - 0.09
		kit_balcony(w * share, y, 0.80, Balcony.IRON, RH_PIPE, trim, 0.36)
	if h.has("face_stripes"):
		_rh_face_stripes(h, w, top, h["face_stripes"])
	if h.has("survey") and h.get("cornice_brackets", false):
		var ledges: Array = h.get("ledges", [top - 0.36])
		var cornice: float = ledges[0]
		var count := floori(w / 0.76)
		for k in count:
			var u := w * (k + 0.5) / count
			_ktri(u - 0.09, cornice, u + 0.09, cornice, u, cornice - 0.31, 0.11, trim)


func _rh_shaped_gable(w: float, top: float, d: Array, trim: Color) -> void:
	var form: String = d[0]
	var rise: float = d[1]
	var plaster := Color(d[2])
	var cap := Color(d[3])
	var points: Array = []
	match form:
		"triangle":
			points = [[0.0, 0.0], [0.5, 1.0], [1.0, 0.0]]
		"pediment":
			points = [[0.29, 0.0], [0.5, 1.0], [0.71, 0.0]]
		"round":
			points = [[0.02, 0.0], [0.02, 0.17], [0.09, 0.49], [0.23, 0.80], [0.37, 0.95],
				[0.5, 1.0], [0.63, 0.95], [0.77, 0.80], [0.91, 0.49], [0.98, 0.17], [0.98, 0.0]]
		"stepped":
			points = [[0.03, 0.0], [0.03, 0.23], [0.19, 0.34], [0.19, 0.60], [0.34, 0.69], [0.34, 0.84],
				[0.5, 1.0], [0.66, 0.84], [0.66, 0.69], [0.81, 0.60], [0.81, 0.34], [0.97, 0.23], [0.97, 0.0]]
		_:
			points = [[0.02, 0.0], [0.02, 0.22], [0.14, 0.24], [0.23, 0.39], [0.31, 0.69], [0.38, 0.87],
				[0.5, 1.0], [0.62, 0.87], [0.69, 0.69], [0.77, 0.39], [0.86, 0.24], [0.98, 0.22], [0.98, 0.0]]
	for i in range(1, points.size()):
		var a := Vector2(float(points[i - 1][0]) * w, top + float(points[i - 1][1]) * rise)
		var b := Vector2(float(points[i][0]) * w, top + float(points[i][1]) * rise)
		if form != "triangle":
			_ktri(w * 0.5, top, a.x, a.y, b.x, b.y, 0.12, plaster)
		_kdiag(a.x, a.y, b.x, b.y, 0.10, 0.17, cap)
		if form != "triangle":
			var end_a := _w(a.x, 0.12)
			var end_b := _w(b.x, 0.12)
			var end_c := _w(b.x, -0.46)
			var end_d := _w(a.x, -0.46)
			_rh_plane(Vector3(end_a.x, a.y, end_a.y), Vector3(end_b.x, b.y, end_b.y),
					Vector3(end_c.x, b.y, end_c.y), Vector3(end_d.x, a.y, end_d.y), cap)
	if form in ["round", "scroll", "stepped", "shell"]:
		kit_finial_ball(w * 0.5, 0.01, top + rise - 0.04, 0.28, trim)
	if form == "shell":
		for side: float in [0.15, 0.85]:
			kit_finial_ball(w * side, 0.04, top + rise * 0.23, 0.23, trim)
		_rh_arch_band(w * 0.5, 0.47, top + rise * 0.66, 0.36, 0.12, 0.18, trim)
	kit_face(0.22 if form == "triangle" else 0.13)
	for window: Array in d[4]:
		kit_casement(w * float(window[0]), top + float(window[1]), window[2], window[3],
				RH_WHITE, RH_GLASS, Bars.TEE, true, trim)
	kit_face(0.0)


func _rh_sloping_buttress(w: float, d: Array) -> void:
	var wide: float = d[1]
	var u := 0.04 if d[0] == "l" else w - wide - 0.04
	var out: float = d[2]
	var top := _g + float(d[3])
	var foot := _g - 0.48
	var col := Color(d[4])
	var a := _w(u, out)
	var b := _w(u + wide, out)
	var c := _w(u + wide, 0.05)
	var e := _w(u, 0.05)
	var front := Vector3(_b.x, 0.0, _b.y)
	var side := Vector3(_a.x, 0.0, _a.y)
	_quad(Vector3(a.x, foot, a.y), Vector3(b.x, foot, b.y), Vector3(c.x, top, c.y), Vector3(e.x, top, e.y),
			(front + Vector3.UP * (out - 0.05) / (top - foot)).normalized(), col)
	var none := Vector2(-1.0, -1.0)
	_tri(Vector3(a.x, foot, a.y), Vector3(e.x, top, e.y), Vector3(e.x, foot, e.y),
			-side, col.darkened(0.12), none, none, none, -1.0)
	_tri(Vector3(b.x, foot, b.y), Vector3(c.x, foot, c.y), Vector3(c.x, top, c.y),
			side, col.darkened(0.08), none, none, none, -1.0)
	_collide(PackedVector2Array([a, b, c, e]))


func _rh_climber(w: float, d: Array) -> void:
	var u0 := w * float(d[0])
	var span := w * (float(d[1]) - float(d[0]))
	var rise: float = d[2]
	var cols := maxi(1, floori(span / 0.48))
	var bands := maxi(1, floori(rise / 0.46))
	for row in bands:
		var t := (row + 0.5) / bands
		var y := _g + t * rise
		for k in cols:
			var wave := sin((row * cols + k) * 2.39)
			var u := u0 + span * (k + 0.5) / cols + wave * 0.055
			var green := Color("#4e6639").lerp(Color("#869654"), (wave + 1.0) * 0.5)
			var leaf := 0.17 + (1.0 - t) * 0.038
			_kdiamond(u, y + wave * 0.013, leaf, 0.21, green)


func _rh_masonry_patch(u: float, y: float, wide: float, ink: Color) -> void:
	for row in 3:
		var shift := float(row % 2) * wide * 0.13
		for k in range(row, 4):
			var x := u - wide * 0.5 + float(k) * wide * 0.22 + shift
			var yy := y + row * 0.18
			_kquad(x, x + wide * 0.19, yy, yy + 0.14, 0.094, ink.lightened(0.05 * ((k + row) % 3)))


func _rh_oval_light(u: float, d: Array, trim: Color) -> void:
	var y := _g + float(d[0]) + float(d[2]) * 0.5
	for k in 12:
		var a := TAU * k / 12.0
		var b := TAU * (k + 1) / 12.0
		for inset: float in [0.0, 0.16]:
			var rx := float(d[1]) * 0.5 - inset
			var ry := float(d[2]) * 0.5 - inset
			_ktri(u, y, u + cos(a) * rx, y + sin(a) * ry, u + cos(b) * rx, y + sin(b) * ry,
					0.08 + inset * 0.35, trim if inset == 0.0 else RH_GLASS)


func _rh_arch_band(u: float, hw: float, spring: float, rise: float, band: float, v: float, col: Color) -> void:
	for k in 8:
		var a := PI * k / 8.0
		var b := PI * (k + 1) / 8.0
		var p := Vector2(u + cos(a) * hw, spring + sin(a) * rise)
		var q := Vector2(u + cos(b) * hw, spring + sin(b) * rise)
		var r := Vector2(u + cos(b) * (hw + band), spring + sin(b) * (rise + band))
		var s := Vector2(u + cos(a) * (hw + band), spring + sin(a) * (rise + band))
		_ktri(p.x, p.y, q.x, q.y, r.x, r.y, v, col)
		_ktri(p.x, p.y, r.x, r.y, s.x, s.y, v, col)


func _rh_face_stripes(h: Dictionary, w: float, top: float, d: Array) -> void:
	var stripe := Color(d[1])
	var base := _g + float(h.get("base_rise", 4.0))
	for s: float in d[0]:
		var u := w * s
		_kquad(u - 0.24, u + 0.24, base, top - 0.37, 0.075, stripe)
	for r: Array in h["rows"]:
		_kquad(0.0, w, float(r[0]) - 0.35, float(r[0]) - 0.17, 0.11, stripe)
	if h.get("dark_plinth", false):
		for span: Vector2 in _rh_paint_spans(h["passages"].map(
				func(p: Array) -> Array: return ["a", p[0], float(p[1]) * 0.5, p[2]]), w):
			_kquad(span.x, span.y, _g - 0.50, _g + 0.38, 0.055, Color(h["base"]).darkened(0.25))


func _rh_upper_face(h: Dictionary, a: Vector2, b: Vector2, low: float, high: float,
		col: Color, extra: Dictionary) -> void:
	var stripes: Array = h.get("face_stripes", [])
	if stripes.size() > 2 and extra.is_empty():
		var divide := a.lerp(b, stripes[2])
		_wall(a, divide, low, high, _b, col)
		_wall(divide, b, low, high, _b, _rh_plaster(stripes[3]), a.distance_to(divide))
	else:
		_wall(a, b, low, high, _b, col)


func _rh_passage_base(h: Dictionary, w: float, foot: float, top: float, col: Color) -> bool:
	var passages: Array = h.get("passages", [])
	if passages.is_empty():
		return false
	var from := 0.0
	var trim := Color(h["trim"])
	for d: Array in passages:
		var u := w * float(d[0])
		var hw := float(d[1]) * 0.5
		var rise := hw * 0.53
		var spring := _g + float(d[2]) - rise
		_rh_base_panel(from, u - hw, foot, top, col)
		for k in 8:
			var a := PI * k / 8.0
			var b := PI * (k + 1) / 8.0
			var p := Vector2(u - cos(a) * hw, spring + sin(a) * rise)
			var q := Vector2(u - cos(b) * hw, spring + sin(b) * rise)
			_ktri(p.x, p.y, q.x, q.y, p.x, top, 0.0, col)
			_ktri(p.x, top, q.x, q.y, q.x, top, 0.0, col)
		_rh_arch_band(u, hw + 0.11, spring, rise + 0.11, 0.24, 0.065, trim)
		if u - hw > from:
			_collide(PackedVector2Array([_w(from, 0), _w(u - hw, 0)]), false)
		from = u + hw
	_rh_base_panel(from, w, foot, top, col)
	if from < w:
		_collide(PackedVector2Array([_w(from, 0), _w(w, 0)]), false)
	return true


func _rh_passage_tunnels(h: Dictionary, q: PackedVector2Array, foot: float) -> void:
	var grade: Array = h["survey"]
	var a := (q[1] - q[0]).normalized()
	var b := (q[2] - q[3]).normalized()
	var col := _rh_plaster(h["base"]).darkened(0.37)
	for d: Array in h.get("passages", []):
		var front := q[0].lerp(q[1], d[0])
		var back := q[3].lerp(q[2], d[0])
		var hw := float(d[1]) * 0.5
		var rise := hw * 0.53
		var yf := (float(grade[0]) + float(grade[1])) * 0.5 + float(d[2]) - rise
		var yb := (float(grade[2]) + float(grade[3])) * 0.5 + float(d[2]) - rise
		var arch0 := PackedVector3Array()
		var arch1 := PackedVector3Array()
		for k in 9:
			var angle := PI * k / 8.0
			var u := -cos(angle) * hw
			var y := sin(angle) * rise
			var p := front + a * u
			var r := back + b * u
			arch0.append(Vector3(p.x, y + yf, p.y))
			arch1.append(Vector3(r.x, y + yb, r.y))
			if k > 0:
				var normal := (arch1[k - 1] - arch0[k - 1]).cross(arch0[k] - arch0[k - 1]).normalized()
				_quad(arch0[k - 1], arch0[k], arch1[k], arch1[k - 1], normal, col)
		for k: int in [0, 8]:
			var p := arch0[k]
			var r := arch1[k]
			var normal := Vector3(a.x, 0.0, a.y) * (1.0 if k == 0 else -1.0)
			_quad(Vector3(p.x, foot, p.z), Vector3(r.x, foot, r.z), r, p, normal, col)
			_collide(PackedVector2Array([Vector2(p.x, p.z), Vector2(r.x, r.z)]), false)


## The middle survey column is the ridge of these roofs. The outer columns give their eaves.
func _rh_ridge_rise(h: Dictionary, depth: float) -> float:
	var ridge: Array = h["ridge_cross"]
	for i in range(1, ridge.size()):
		var a: Array = ridge[i - 1]
		var b: Array = ridge[i]
		if depth <= float(b[0]):
			return lerpf(float(a[1]), float(b[1]), inverse_lerp(float(a[0]), float(b[0]), depth))
	return float(ridge[-1][1])


func _rh_ridge_y(h: Dictionary, roof: Array, s: float, v: float) -> float:
	return _rh_height(roof, v).x + (1.0 - absf(s * 2.0 - 1.0)) * _rh_ridge_rise(h, v)


func _rh_ridge_plane(h: Dictionary, q: PackedVector2Array, a: Array, b: Array, col: Color) -> bool:
	if not h.has("ridge_cross"):
		return false
	var v0: float = a[0]
	var v1: float = b[0]
	var stations: Array[float] = [v0]
	for r: Array in h["ridge_cross"]:
		if r[0] > v0 + 0.01 and r[0] < v1 - 0.01:
			stations.append(r[0])
	stations.append(v1)
	var sheet: float = h.get("ribs", 0.0)
	var length := _rh_depth(q)
	for i in range(1, stations.size()):
		var lo := stations[i - 1]
		var hi := stations[i]
		var low := lerpf(float(a[1]), float(b[1]), inverse_lerp(v0, v1, lo))
		var high := lerpf(float(a[1]), float(b[1]), inverse_lerp(v0, v1, hi))
		var m := _rh_p(q, 0.5, lo, low + _rh_ridge_rise(h, lo))
		var n := _rh_p(q, 0.5, hi, high + _rh_ridge_rise(h, hi))
		for s: float in [0.0, 1.0]:
			var p := _rh_p(q, s, lo, low)
			var r := _rh_p(q, s, hi, high)
			_rh_measured_plane(p, m, n, r, col)
			if sheet > 0.0:
				for k in range(floori(lo / sheet) + 1, ceili(hi / sheet)):
					var v := k * sheet
					if v < 0.2 or v > length - 0.2:
						continue
					var t := inverse_lerp(lo, hi, v)
					_beam(p.lerp(r, t) + Vector3.UP * 0.028, m.lerp(n, t) + Vector3.UP * 0.028, 0.047, col.lightened(0.18), false)
	return true


func _rh_ridge_end(h: Dictionary, width: float, y: float, v: float, col: Color, attic: bool) -> void:
	if not h.has("ridge_cross"):
		return
	var rise := _rh_ridge_rise(h, v)
	if rise < 0.03:
		return
	_ktri(0.0, y, width, y, width * 0.5, y + rise, 0.0, col)
	if attic and rise > 1.15:
		kit_casement(width * 0.5, y + 0.21, minf(1.22, rise - 0.47), 0.42,
				Color(h.get("frame", RH_WHITE)), RH_GLASS, Bars.TEE, true, Color(h["trim"]))


func _rh_survey_front_details(h: Dictionary, front: PackedVector2Array) -> void:
	var w := front[0].distance_to(front[1])
	_rh_ridge_end(h, w, h["eave"], 0.0, _rh_plaster(h["col"]), h.get("front_attic", false))
	if not h.has("jetty"):
		return
	var jetty: Array = h["jetty"]
	var wide := w * float(jetty[1])
	var u := w - wide if jetty[0] == "r" else 0.0
	var y := _g + float(h.get("base_rise", 4.0)) + 0.12
	var col := _rh_plaster(h["col"])
	_kbox(u, u + wide, 0.0, jetty[2], y - 0.27, y, col.darkened(0.12))
	for share: float in [0.25, 0.75]:
		var at := u + wide * share
		_kbox(at - 0.08, at + 0.08, 0.0, jetty[2], y - 0.57, y - 0.27, RH_OAK)


func _rh_window_surround(h: Dictionary, u: float, r: Array, hw: float) -> void:
	if not h.has("surrounds"):
		return
	var y: float = r[0]
	var top := y + float(r[1])
	var half := hw + 0.37
	var ink := Color(h["surrounds"])
	for side: float in [-1.0, 1.0]:
		var x := u + side * half
		_kquad(x - 0.04, x + 0.04, y - 0.13, top + 0.17, 0.067, ink)
	_kquad(u - half, u + half, top + 0.16, top + 0.23, 0.071, ink)


func _rh_parcel_dress(h: Dictionary, w: float, col: Color, trim: Color) -> void:
	_rh_ridge_end(h, w, h["eave"], 0.0, col, h.get("front_attic", false))
	for band: Array in h.get("friezes", []):
		_rh_painted_frieze(w, band, col, 0.63 if h.get("quoin", false) else 0.15)
	if h.has("base_panels"):
		var panels: Array = h["base_panels"]
		var ink := Color(panels[0])
		var spacing: float = panels[1]
		for span: Vector2 in _rh_paint_spans(h["ground"], w):
			for x in floori((span.y - span.x) / spacing):
				for y in floori((float(h["base_top"]) - _g - 0.67) / spacing):
					var u := span.x + (x + 0.5) * spacing
					var low := _g + 0.59 + y * spacing
					_kquad(u - spacing * 0.39, u + spacing * 0.39, low, low + spacing * 0.82, 0.081, ink)
					_kquad(u - spacing * 0.29, u + spacing * 0.29, low + 0.08, low + spacing * 0.72, 0.104, col.lerp(ink, 0.7))
	for brace: Array in h.get("braces", []):
		_rh_sloping_brace(w * float(brace[0]), brace, _rh_plaster(h["base"]))
	for a: Array in h.get("awning_stripes", []):
		_rh_striped_awning(w * float(a[0]), w * float(a[1]))
	for detail: Array in h.get("fixtures", []):
		_rh_fixture(w * float(detail[1]), _g + float(detail[2]), detail)
	if h.has("stone_base"):
		var stone := Color(h["stone_base"])
		for s: float in h.get("cellar_bays", []):
			kit_face(0.066)
			kit_casement(w * s, _g + 0.30, 0.34, 0.31, RH_PIPE, RH_GLASS, Bars.GRID, true, stone.lightened(0.2))
			kit_face(0.0)
	for s: float in h.get("flower_boxes", []):
		_rh_flower_box(w * s, _g + 0.79, trim)


func _rh_painted_frieze(w: float, band: Array, col: Color, margin: float) -> void:
	var low: float = band[0]
	var tall: float = band[1]
	var ink := Color(band[2])
	var pattern: String = band[3]
	_kquad(margin, w - margin, low, low + tall, 0.074, col.lerp(ink, 0.38))
	var n := maxi(1, floori((w - margin * 2.0 - 0.15) / (0.46 if pattern in ["lace", "weave"] else 0.76)))
	for i in n:
		var u := margin + 0.075 + (w - margin * 2.0 - 0.15) * (i + 0.5) / n
		var y := low + tall * 0.5
		match pattern:
			"weave":
				var t := 1.0 if i % 2 == 0 else -1.0
				_kdiag(u - 0.17, y - t * tall * 0.28, u + 0.17, y + t * tall * 0.28, 0.033, 0.106, ink.darkened(0.26))
				_kquad(u - 0.065, u + 0.065, y - 0.065, y + 0.065, 0.13, ink)
			"lace":
				_kdiamond(u, y, tall * 0.29, 0.104, ink)
				_kdiamond(u, y, tall * 0.11, 0.135, col.lightened(0.19))
			"scene":
				_ktri(u - 0.24, low + 0.08, u + 0.24, low + 0.08, u, low + tall * (0.8 if i % 2 == 0 else 0.58), 0.105, ink)
				_kquad(u - 0.052, u + 0.052, low + 0.08, y, 0.131, col.darkened(0.23))
			"panels":
				_kquad(u - 0.22, u + 0.22, low + 0.07, low + tall - 0.07, 0.105, ink)
			_:
				_kdiamond(u, y, tall * 0.34, 0.105, ink)


func _rh_sloping_brace(u: float, brace: Array, col: Color) -> void:
	var half := float(brace[1]) * 0.5
	var out: float = brace[2]
	var y0 := _g - 0.28
	var y1 := _g + float(brace[3])
	var a := _w(u - half, out)
	var b := _w(u + half, out)
	var c := _w(u + half, 0.04)
	var d := _w(u - half, 0.04)
	var p := Vector3(a.x, y0, a.y)
	var q := Vector3(b.x, y0, b.y)
	var r := Vector3(c.x, y1, c.y)
	var s := Vector3(d.x, y1, d.y)
	_quad(p, q, r, s, (s - p).cross(q - p).normalized(), col)
	var axis := Vector3(_a.x, 0.0, _a.y)
	var none := Vector2(-1, -1)
	_tri(p, s, Vector3(d.x, y0, d.y), -axis, col.darkened(0.12), none, none, none, -1.0)
	_tri(q, r, Vector3(c.x, y0, c.y), axis, col.darkened(0.08), none, none, none, -1.0)
	_collide(PackedVector2Array([a, b, c, d]))


func _rh_striped_awning(left: float, right: float) -> void:
	var width := right - left
	var n := maxi(4, ceili(width / 0.31))
	var y := _g + 3.55
	var out := Vector3(_b.x, 0.0, _b.y)
	for i in n:
		var u := left + width * i / n
		var v := left + width * (i + 1) / n
		var a := _w(u, 1.47)
		var b := _w(v, 1.47)
		var c := _w(v, 0.09)
		var d := _w(u, 0.09)
		var ink := Color("#eee5d5") if i % 2 == 0 else Color("#983d39")
		var p := Vector3(a.x, y - 0.67, a.y)
		var q := Vector3(b.x, y - 0.67, b.y)
		var r := Vector3(c.x, y, c.y)
		var s := Vector3(d.x, y, d.y)
		_quad(p, q, r, s, (s - p).cross(q - p).normalized(), ink)
		_quad(p - Vector3.UP * 0.22, q - Vector3.UP * 0.22, q, p, out, ink.darkened(0.07))


func _rh_flower_box(u: float, y: float, trim: Color) -> void:
	_kbox(u - 0.59, u + 0.59, 0.08, 0.36, y - 0.18, y, trim.darkened(0.28))
	for i in 5:
		var x := u - 0.49 + i * 0.245
		_kdiamond(x, y + 0.11, 0.16, 0.30, Color("#546542"))
		_kdiamond(x + 0.032, y + 0.19, 0.085, 0.34, Color("#b43e3d"))


func _rh_fixture(u: float, y: float, detail: Array) -> void:
	var ink := Color(detail[3])
	match str(detail[0]):
		"sign":
			var p := _w(u, 0.18)
			_disc(Vector3(p.x, y, p.y), Vector3(_b.x, 0, _b.y), 0.39, 10, ink)
			_kdiamond(u, y, 0.22, 0.203, RH_CREAM)
		"niche":
			_rh_blind_arch(u, y, 0.32, ink)
			_kquad(u - 0.31, u + 0.31, y - 0.74, y, 0.043, ink)
		"ball":
			kit_finial_ball(u, 0.25, y, 0.19, ink)
		"upper_light":
			kit_face(0.038)
			kit_casement(u, y, 0.49, 0.32, RH_WHITE, RH_GLASS, Bars.TEE, true, ink)
			kit_face(0.0)
		"lamp":
			_kbox(u - 0.035, u + 0.035, 0.01, 0.44, y, y + 0.045, ink)
			_kbox(u - 0.12, u + 0.12, 0.31, 0.52, y - 0.35, y, Color("#c1b28d"))
			_ktri(u - 0.15, y, u + 0.15, y, u, y + 0.18, 0.53, ink)
		"evergreen":
			var p := _w(u, 0.64)
			_prism(_circle(p, 0.27, 5), y - 0.23, y + 0.05, Color("#80736a"), Color("#80736a"), M_STONE, M_STONE)
			_frustum(_circle(p, 0.31, 6), y, _circle(p, 0.04, 6), y + 0.95, ink)


func _rh_yard_openings(h: Dictionary, w: float, ground: float) -> void:
	var keep := _g
	_g = ground
	for o: Array in h.get("yard_openings", []):
		_rh_opening(o, w, Color(h["trim"]), Color(h.get("yard_frame", RH_WHITE)), true)
	_g = keep


func _rh_parcel_roof_dress(h: Dictionary, q: PackedVector2Array) -> void:
	if not (h.has("ridge_cross") or h.has("ridge_dormers") or h.has("thick_stack") or h.has("court_gate")):
		return
	var roof: Array = h["roof"]
	for d: Array in h.get("ridge_dormers", []):
		var s: float = d[0]
		var v: float = d[1]
		var y := _rh_ridge_y(h, roof, s, v) if h.has("ridge_cross") else _rh_height(roof, v).x + _rh_cross(h, s, v)
		var side := 0 if s < 0.5 else 1
		var axis := (q[3 - side] - q[side]).normalized()
		var out := Vector2(axis.y, -axis.x) * (1.0 if side == 0 else -1.0)
		var peak := _rh_ridge_rise(h, v) if h.has("ridge_cross") else absf(_rh_cross(h, 0.0, v) - _rh_cross(h, 1.0, v)) * 0.5
		_rh_dormer(_rh_at(q, s, v), out, y, d[2], d[3], 2.0 * peak / q[0].distance_to(q[1]), RH_ZINC, "pediment", true)
	for light: Array in h.get("ridge_lights", []):
		_rh_ridge_light(h, q, roof, light)
	for stack: Array in h.get("thick_stack", []):
		var at := _local(_rh_at(q, stack[0], stack[1]))
		var y := _rh_height(roof, stack[1]).x
		var half := float(stack[2]) * 0.5
		var cap := y + float(stack[3])
		var col := Color(stack[4])
		_kbox(at.x - half, at.x + half, at.y - 0.56, at.y + 0.56, y - 0.78, cap, col)
		_kbox(at.x - half - 0.075, at.x + half + 0.075, at.y - 0.62, at.y + 0.62, cap, cap + 0.2, RH_FIRE)
	if h.has("court_gate"):
		_rh_court_gate(h, q)


func _rh_ridge_light(h: Dictionary, q: PackedVector2Array, roof: Array, light: Array) -> void:
	var s: float = light[0]
	var v: float = light[1]
	var hw := float(light[2]) * 0.5 / q[0].distance_to(q[1])
	var dv := float(light[3]) * 0.5
	var glass := Color("#8595a1")
	var round_light: bool = light.size() > 4 and light[4] == "round"
	for layer in 2:
		var scale := 1.0 if layer == 0 else 0.81
		var y := 0.08 + layer * 0.034
		var col := Color("#565d5e") if layer == 0 else glass
		var n := 8 if round_light else 4
		var centre := _rh_p(q, s, v, _rh_ridge_y(h, roof, s, v) + y)
		for k in n:
			var a := TAU * (k + (0.0 if round_light else 0.5)) / n
			var b := a + TAU / n
			var a_s := s + cos(a) * hw * scale
			var b_s := s + cos(b) * hw * scale
			var a_v := v + sin(a) * dv * scale
			var b_v := v + sin(b) * dv * scale
			var p := _rh_p(q, a_s, a_v, _rh_ridge_y(h, roof, a_s, a_v) + y)
			var r := _rh_p(q, b_s, b_v, _rh_ridge_y(h, roof, b_s, b_v) + y)
			var none := Vector2(-1, -1)
			var normal := (p - centre).cross(r - centre).normalized()
			_tri(centre, p, r, normal if normal.y > 0.0 else -normal, col, none, none, none, -1.0)


func _rh_court_gate(h: Dictionary, q: PackedVector2Array) -> void:
	var gate: Array = h["court_gate"]
	var corner := 2 if gate[0] == "r" else 3
	var end := q[corner] + (q[corner] - q[5 - corner]).normalized() * float(gate[2])
	var width := kit_front(q[corner], end)
	var ground := _rh_grade(h, 2, 3, _g)
	var tall: float = gate[3]
	var hw: float = gate[1]
	var col := Color(gate[4])
	kit_open_portal(width * 0.5, ground - 0.38, ground + tall - hw - 0.36,
			ground + tall, hw, width * 0.5, 0.36, col, RH_CREAM)
	for limits: Vector2 in [Vector2(0.0, width * 0.5 - hw), Vector2(width * 0.5 + hw, width)]:
		_collide(PackedVector2Array([_w(limits.x, 0.0), _w(limits.y, 0.0)]), false)



func _rh_front_base(h: Dictionary, width: float, ground: float, top: float) -> void:
	var col := _rh_plaster(h["base"])
	if h.has("stone_base"):
		_kquad(0.0, width, ground - 0.3, ground + 1.2, 0.03, Color(h["stone_base"]))
		_kquad(0.0, width, ground + 1.2, top, 0.03, col)
	else:
		_kquad(0.0, width, ground - 0.3, top, 0.03, col)
		_rh_front_plinth(h, width, col.darkened(0.28))



func _rh_sgraffito_triangle(h: Dictionary, u: float, y: float, ink: Color) -> void:
	_ktri(u, y, u + 0.29, y, u + 0.145, y + 0.24 * float(h.get("sgraffito_scale", 1.0)), 0.068, ink)


func _rh_grade_party(h: Dictionary, q: PackedVector2Array, section: Array, share: float, foot: float) -> void:
	var side := int(share)
	var paint := Color(h.get("party_col", [RH_FIRE, RH_FIRE])[side])
	var height: float = h["coping"]
	var rise: float = h.get("edge_coping", [height, height])[side]
	var inset := 0.045 if h.has("ridge_cross") else (0.035 if h.has("cross") or h.has("ridge_run") else 0.0)
	var free := int(h.get("free", [0, 0])[side])
	if free != 0:  # nothing stands against it: the front's own plaster, a low rim, windows
		paint = _rh_plaster(h["col"])
		rise = minf(rise, 0.2)
	_rh_party(q, section, share, false, Color.TRANSPARENT, foot, paint, rise, 0.0, inset)
	if free > 0:
		_rh_free_end(h, q, section, side, free)


## Windows on the storeys of a gable end that no neighbour covers, `bays` of them, and the front's
## base colour carried round the corner. A window that would cut the roof line is left out.
func _rh_free_end(h: Dictionary, q: PackedVector2Array, section: Array, side: int, bays: int) -> void:
	var width := kit_front(q[3] if side == 0 else q[1], q[0] if side == 0 else q[2])
	var ground := _rh_grade(h, 3 if side == 0 else 1, 0 if side == 0 else 2, _g)
	var depth := float(section[-1][0])
	var hw := minf(float(h["hw"]), 0.55)
	kit_night("flats_warm")
	_kquad(0.0, width, ground - 0.3, float(h.get("base_top", ground + 4.0)), 0.022, _rh_plaster(h["base"]))
	var storeys: Array = h["rows"].duplicate()
	if storeys.is_empty() or float(storeys[0][0]) > ground + 3.0:
		storeys.push_front([ground + 1.3, 1.25])
	for k in bays:
		var u := width * (k + 0.5) / bays
		var v := depth * (u / width if side == 1 else 1.0 - u / width)
		for r: Array in storeys:
			if float(r[0]) + float(r[1]) + 0.5 < _rh_height(section, v).x:
				_rh_flat_casement(u, float(r[0]), float(r[1]), hw, Color(h["trim"]), false)


func _rh_dormer_lights(y: float, tall: float, hw: float, cap: String) -> void:
	if cap == "twin":
		for side: float in [-1.0, 1.0]:
			kit_casement(side * hw * 0.45, y + 0.38, tall - 0.51, hw * 0.27, RH_WHITE, RH_GLASS, Bars.TEE, true, RH_CREAM)
		return
	kit_casement(0.0, y + 0.42, tall - 0.55, hw - 0.24, RH_WHITE, RH_GLASS, Bars.CROSS, false)


func _rh_yard_minimum(h: Dictionary, ground: float) -> float:
	return ground + (3.15 if h.has("yard_openings") else 1.0)


## The long elevations need a readable window rhythm without a projecting surround at every opening.
func _rh_pattern_windows(h: Dictionary, w: float, top: float, base: float, trim: Color, frame: Color, col: Color) -> bool:
	var pattern: String = h.get("window_pattern", "")
	if pattern.is_empty():
		return false
	var count: int = h["bays"]
	var span: Array = h.get("bay_span", [0.0, 1.0])
	var bay := w * (float(span[1]) - float(span[0])) / maxi(count, 1)
	for storey: Array in h["rows"]:
		var y := float(storey[0])
		var tall := minf(float(storey[1]), top - y - 0.42)
		if y - 0.12 <= base or tall < 0.38 or count < 1:
			continue
		if pattern == "ribbon":
			_kquad(0.39, w - 0.39, y - 0.24, y + tall + 0.24, 0.031, Color("#5c6467"))
			kit_face(0.068)
			kit_ribbon(0.56, w - 0.56, y, tall, bay, frame, RH_GLASS)
			kit_face(0.0)
			continue
		for i in count:
			var share := (i + 0.5) / count
			var u := w * lerpf(float(span[0]), float(span[1]), share)
			var hw := minf(float(h["hw"]), bay * 0.5 - 0.55)
			if hw < 0.19:
				continue
			if pattern == "triples":
				var half := minf(hw * 0.65, (bay * 0.5 - 0.48) / 3.6)
				for j in range(-1, 2):
					_rh_flat_casement(u + j * half * 2.5, y, tall, half, frame, false)
			else:
				_rh_flat_casement(u, y, tall, hw, frame, count <= 11)
				if h.get("window_head", Head.NONE) == Head.LINTEL:
					_kquad(u - hw - 0.17, u + hw + 0.17, y + tall + 0.13, y + tall + 0.26, 0.065, trim)
			for balcony: float in h.get("balconies", []):
				if is_equal_approx(share, balcony):
					kit_balcony(u, y + 0.04, hw + 0.28, Balcony.IRON,
							Color(h.get("balcony_rail", RH_PIPE)), trim, 0.74)
	_rh_free_dress(h, w, top, base, trim, col)
	return true


func _rh_blank_ivy(h: Dictionary, w: float, top: float) -> void:
	if not h.get("ivy", false):
		return
	var count := ceili(w * 2.1)
	var step := (w - 0.6) / count
	for i in count:
		var u := 0.30 + (i + 0.5) * step
		var y := lerpf(_g + 1.6, top - 1.2, 0.42 + 0.36 * sin(u * 0.72) + 0.16 * cos(u * 2.8))
		var ink := Color("#466141").lerp(Color("#748557"), 0.42 + 0.36 * sin(i * 3.8))
		_ktri(u - step * 0.49, _g + 0.16, u + step * 0.49, _g + 0.18,
				u + step * 0.30 * sin(i), y, 0.04, ink)


func _rh_survey_face_details(h: Dictionary, w: float, base: float, top: float) -> void:
	if h.has("quoins"):
		var ink := Color(h["quoins"])
		for k in floori((top - base - 0.35) / 0.54):
			var y := base + k * 0.54
			var width := 0.60 if k % 2 == 0 else 0.39
			_kquad(0.04, width, y, y + 0.44, 0.055, ink)
			_kquad(w - width, w - 0.04, y, y + 0.44, 0.055, ink)
	for d: Array in h.get("shop_awnings", []):
		var u0 := w * float(d[0])
		var u1 := w * float(d[1])
		var y := base - 0.12
		var colour := Color(d[2])
		var a := _w(u0, 1.35)
		var b := _w(u1, 1.35)
		var c := _w(u1, 0.09)
		var d0 := _w(u0, 0.09)
		_rh_plane(Vector3(a.x, y - 0.72, a.y), Vector3(b.x, y - 0.72, b.y),
				Vector3(c.x, y, c.y), Vector3(d0.x, y, d0.y), colour)
		_kquad(u0, u1, y - 0.91, y - 0.72, 1.35, colour.lightened(0.13))


func _rh_survey_roof_details(h: Dictionary, q: PackedVector2Array) -> void:
	var sheet := Color(h.get("dormer_sheet", h.get("sheet", "#9b8080")))
	for group: Array in h.get("dormer_groups", []):
		var v := float(group[1])
		var yard := group.size() > 5 and bool(group[5])
		_rh_frame(q)
		var out := -_b if yard else _b
		for share: float in group[0]:
			var at := _rh_at(q, share, v)
			var y := _rh_height(h["roof"], v).x
			_rh_survey_dormer(at, out, y, group, sheet)
	for gable: Array in h.get("gable_roofs", []):
		_rh_attached_gable(h, q, gable)


func _rh_survey_dormer(at: Vector2, out: Vector2, y: float, group: Array, sheet: Color) -> void:
	var span := float(group[2])
	var tall := float(group[3])
	var along := Vector2(out.y, -out.x)
	var w := kit_front_out(at - along * span * 0.5, at + along * span * 0.5, out)
	kit_night("flats_warm")
	var run := minf(1.9, span * 0.90 + 0.36)
	var face := RH_WHITE
	var floor_y := y - 0.42
	var head := y + tall
	var crown := 0.12 if group[4] == "box" else minf(span * 0.36, 0.66)
	var fall := 0.35 if group[4] == "point" else 0.48
	_kquad(0.0, w, floor_y, head, 0.0, face)
	var back_out := Vector3(-_b.x, 0.0, -_b.y)
	var back_a := _w(0.0, -run)
	var back_b := _w(w, -run)
	_quad(Vector3(back_a.x, floor_y, back_a.y), Vector3(back_b.x, floor_y, back_b.y),
			Vector3(back_b.x, head - fall, back_b.y), Vector3(back_a.x, head - fall, back_a.y),
			back_out, sheet.darkened(0.16))
	for j in (6 if group[4] == "round" else 2):
		var divisions := 6.0 if group[4] == "round" else 2.0
		var s0 := j / divisions
		var s1 := (j + 1) / divisions
		var c0 := crown * sin(PI * s0)
		var c1 := crown * sin(PI * s1)
		var u0 := w * s0
		var u1 := w * s1
		if group[4] == "box":
			c0 = crown
			c1 = crown
		if c0 > 0.01:
			_ktri(u0, head, u0, head + c0, u1, head, 0.0, face)
		if c1 > 0.01:
			_ktri(u0, head + c0, u1, head + c1, u1, head, 0.0, face)
		var a := _w(u0, 0.12)
		var b := _w(u1, 0.12)
		var c := _w(u1, -run)
		var d := _w(u0, -run)
		_rh_plane(Vector3(a.x, head + c0, a.y), Vector3(b.x, head + c1, b.y),
				Vector3(c.x, head + c1 - fall, c.y), Vector3(d.x, head + c0 - fall, d.y), sheet)
		_rh_profile_wall(Vector3(d.x, head + c0 - fall, d.y), Vector3(c.x, head + c1 - fall, c.y),
				head - fall, back_out, sheet.darkened(0.16))
	for u: float in [0.0, w]:
		var a := _w(u, 0.0)
		var b := _w(u, -run)
		var n := Vector3(_a.x, 0.0, _a.y) * (-1.0 if u == 0.0 else 1.0)
		var extra := crown if group[4] == "box" else 0.0
		_rh_profile_wall(Vector3(a.x, head + extra, a.y), Vector3(b.x, head + extra - fall, b.y),
				floor_y, n, sheet.darkened(0.08))
	kit_casement(w * 0.5, y + 0.08, tall - 0.17, w * 0.29, RH_WHITE, RH_GLASS, Bars.MULLION, false)


func _rh_attached_gable(h: Dictionary, q: PackedVector2Array, d: Array) -> void:
	var edge: Vector2i = {"front": Vector2i(0, 1), "l": Vector2i(3, 0), "r": Vector2i(1, 2)}[d[0]]
	var w := kit_front(q[edge.x], q[edge.y])
	kit_night("flats_warm")
	var u := w * float(d[1])
	var half := float(d[2])
	var eave := float(d[3])
	var peak := float(d[4])
	var run := float(d[5])
	var ink := Color(d[6])
	# Start within the existing wall and taper both planes into the main roof.
	var eaves := [_w(u - half, 0.045), _w(u + half, 0.045)]
	var nose := _w(u, 0.045)
	var tail := _w(u, -run)
	_ktri(u - half, eave, u + half, eave, u, peak, 0.045, ink)
	if d[0] == "front":
		_kquad(u - half, u + half, float(h["eave"]) - 0.06, eave, 0.045, ink)
	else:
		kit_ledge(u - half, u + half, eave - 0.18, 0.18, ink.lightened(0.15), 0.21)
	for p: Vector2 in eaves:
		var a := Vector3(p.x, eave, p.y)
		var b := Vector3(nose.x, peak, nose.y)
		var c := Vector3(tail.x, peak - 1.1, tail.y)
		var back := p - _b * run
		_rh_plane(a, b, c, Vector3(back.x, eave - 0.42, back.y), _rh_tile(h))
	if d.size() > 7 and d[7]:
		var out := Vector3(_b.x, 0.0, _b.y)
		var centre := _w(u, 0.13)
		var y := eave + (peak - eave) * 0.48
		_disc(Vector3(centre.x, y, centre.y), out, 0.66, 12, RH_WHITE)
		centre = _w(u, 0.158)
		_disc(Vector3(centre.x, y, centre.y), out, 0.48, 12, RH_GLASS)
		kit_face(0.08)
		for side: float in [-1.0, 1.0]:
			kit_casement(u + side * half * 0.44, eave + 0.20, 0.77, 0.32, RH_WHITE, RH_GLASS, Bars.TEE, true)
		kit_face(0.0)


func _rh_flat_casement(u: float, y: float, tall: float, hw: float, frame: Color, mullion: bool) -> void:
	var margin := 0.12 if mullion else 0.045
	_kquad(u - hw - margin, u + hw + margin, y - 0.10, y + tall + 0.10, 0.045, frame)
	kit_panes([u], [y], hw * 2.0, tall, RH_GLASS, 0.085)
	if mullion:
		_kquad(u - 0.035, u + 0.035, y, y + tall, 0.118, frame)


func _rh_survey_ground_window(h: Dictionary, kind: String, u: float, hw: float, tall: float, frame: Color) -> bool:
	if kind != "w" or not h.has("window_pattern") or h.get("grilles", false) or h.get("blind_arches", false):
		return false
	_rh_flat_casement(u, _g + 1.1, tall, hw, frame, false)
	return true

func _rh_survey_cornice(h: Dictionary, w: float, top: float) -> void:
	var span: Array = h.get("bay_span", [0.0, 1.0])
	kit_ledge(w * float(span[0]) + 0.04, w * float(span[1]) - 0.04, top - 0.36, 0.30,
			Color(h.get("cornice", h["trim"])), 0.35)


func _rh_survey_side_wall(h: Dictionary, p: Vector3, r: Vector3, foot: float, n: Vector3, col: Color) -> void:
	if h.has("window_pattern") and (p.y < foot) != (r.y < foot):
		var edge := p.lerp(r, inverse_lerp(p.y, r.y, foot))
		_rh_profile_wall(edge if p.y < foot else p, edge if r.y < foot else r, foot, n, col)
	else:
		_rh_profile_wall(p, r, foot, n, col)
