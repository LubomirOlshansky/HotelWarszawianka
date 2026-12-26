extends RefCounted
## Krakowskie Przedmieście 4 to 26, the houses across from Holy Cross with their yard wings,
## and Szpital św. Rocha (2026-12-26), as rows for the drawing code of `rynek_houses.gd` (its header and zamkowy_rows.gd's
## explain every key). Only numbers live here: plans are OpenStreetMap's outlines, eaves and ridges
## the laser model's in absolute metres, floors, dormers and roof parts read from the 3D view,
## colours and fronts from street photos of June 2026 (docs/landmarks/specs/kp_row.md).

const TILE := "#c1573c"
const TILE_NEW := "#d9683f"
const TILE_DARK := "#9a4a38"
const ZINC := "#a3adb4"
const ZINC_LIGHT := "#bcc5c9"
const SHEET_DARK := "#5e6064"
const TILE_ROCH := "#b8493a"
const WHITE_WALL := "#f3efe6"

## key: the map outlines a site takes over ("zones"), the photo fronts it replaces ("pf"), its houses.
const SITES := {
	"kp_row_north": {
		"zones": [
			[-433.5, -600.6, -429.3, -590.5, -426.2, -583.0, -426.0, -582.5, -441.8, -575.6, -442.6, -578.2, -448.1, -594.3],
			[-426.0, -582.5, -425.2, -582.7, -424.5, -582.2, -423.0, -577.8, -424.8, -577.1, -424.3, -575.4, -423.9, -574.0, -423.2, -574.2, -423.1, -573.8, -421.6, -572.3, -422.1, -570.5, -420.5, -569.5, -418.7, -564.6, -435.8, -557.7, -438.7, -566.5, -439.9, -570.3, -441.8, -575.6],
			[-389.0, -598.0, -402.2, -592.6, -408.2, -608.9, -411.4, -607.4, -409.6, -603.7, -427.7, -595.6, -429.3, -599.2, -430.3, -598.9, -431.4, -601.4, -396.0, -616.6],
			# The low sheds that filled the yard are gone: open ground in the 3D view.
			[-429.3, -590.5, -413.3, -597.4, -414.3, -599.8, -407.9, -602.6, -404.0, -592.4, -413.0, -588.7, -412.9, -588.4, -426.2, -583.0],
			[-372.9, -572.4, -386.0, -601.1, -385.0, -601.6, -392.5, -618.2, -385.1, -621.5, -377.5, -605.0, -376.5, -605.4, -370.7, -592.8, -369.8, -590.8, -363.4, -576.8],
		],
		"pf": ["b236", "b237"],
		"rows": [
			# No. 22: cream, tiled, two dormers and a tall double stack.
			{"q": [-448.1, -594.3, -445.3, -586.1, -430.2, -592.6, -433.5, -600.6], "foot": true, "col": "#ecdba9", "base": "#e8dcbd", "trim": "#fbf6e4", "back": "#e6dcc2",
				"eave": 24.5, "floors": 2, "bays": 3, "hw": 0.62, "ground": [["s", 0.24, 1.2, 2.2], ["a", 0.55, 0.6, 2.0], ["s", 0.83, 0.9, 2.2]],
				"roof": [[0, 24.5], [7.2, 28.9], [16.3, 24.5]], "coping": 0.4, "tile": TILE_NEW, "sheet": ZINC_LIGHT,
				"dormers": [[0.3, 1.2, 1.5], [0.72, 1.2, 1.5]], "chimneys": [[0.5, 6.4, 30.7, 1.1], [0.95, 9.0, 30.0, 1.6]]},
			# No. 20: a floor higher, salmon, under grey sheet with two wide dormers.
			{"q": [-445.3, -586.1, -441.8, -575.6, -426.0, -582.5, -430.2, -592.6], "foot": true, "col": "#ecc195", "base": "#f0d2ac", "trim": "#fbf0dc", "back": "#e8d8be",
				"eave": 26.3, "floors": 3, "bays": 3, "hw": 0.75, "yard_bays": 4, "ground": [["s", 0.2, 1.4, 2.2], ["s", 0.52, 1.4, 2.2], ["a", 0.84, 0.7, 2.0]], "awning": [0.05, 0.7],
				"roof": [[0, 26.3], [6.6, 30.5, "z"], [16.6, 26.2, "z"]], "coping": 0.4, "sheet": ZINC,
				"dormers": [[0.36, 1.3, 1.6], [0.72, 1.3, 1.6]], "lights": [[0.5, 9.6, 3.4, 2.2]], "chimneys": [[0.04, 6.4, 31.8, 1.5], [0.96, 10.0, 31.2, 2.0]]},
			# No. 18 and 16: one weathered peach front in two halves, a tile slope over the street, dark felt behind.
			{"q": [-441.8, -575.6, -438.8, -566.6, -422.4, -573.5, -426.0, -582.5], "foot": true, "col": "#e2bd8d", "base": "#e6c39b", "trim": "#c9ab88", "back": "#d9c9ad",
				"eave": 25.5, "floors": 2, "bays": 3, "hw": 0.6, "ground": [["d", 0.2, 0.7, 2.3], ["s", 0.55, 1.0, 2.2], ["s", 0.85, 0.8, 2.2]], "awning": [0.3, 1.0],
				"roof": [[0, 25.5], [6.9, 30.0], [7.4, 29.5, "f"], [17.4, 28.9, "f"]], "coping": 0.35, "tile": TILE_NEW,
				"lights": [[0.28, 3.6, 0.9, 1.2]], "chimneys": [[0.4, 9.5, 31.0, 0.7], [0.75, 12.5, 30.8, 0.7]]},
			{"q": [-438.8, -566.6, -435.8, -557.7, -418.7, -564.6, -422.4, -573.5], "foot": true, "col": "#e4b98c", "base": "#dd9f83", "trim": "#c79f82", "back": "#d9c9ad",
				"eave": 25.5, "floors": 2, "bays": 3, "hw": 0.62, "balcony": 15.2, "ground": [["s", 0.2, 1.0, 2.2], ["s", 0.5, 1.0, 2.2], ["d", 0.84, 0.6, 2.3]],
				"roof": [[0, 25.5], [6.9, 30.0], [7.4, 29.5, "f"], [17.9, 28.9, "f"]], "coping": 0.35, "tile": TILE_NEW,
				"lights": [[0.6, 3.8, 1.1, 1.3]], "chimneys": [[0.97, 7.6, 31.5, 1.4], [0.5, 12.0, 30.6, 0.7]]},
			# The narrow range along the hospital's yard, flat and dark, and the steep sheet roof that closes the court.
			{"q": [-427.7, -595.6, -409.6, -603.7, -412.4, -609.6, -430.2, -601.9], "foot": true, "col": "#ddd3c0", "base": "#cfc5b2", "trim": "#eee8da", "back": "#e4dfd3",
				"eave": 19.9, "floors": 2, "bays": 6, "hw": 0.5, "yard_bays": 6, "ground": [["w", 0.12, 0.5, 1.5], ["d", 0.3, 0.5, 2.1], ["w", 0.5, 0.5, 1.5], ["w", 0.7, 0.5, 1.5], ["w", 0.9, 0.5, 1.5]],
				"roof": [[0, 19.9], [3.2, 20.5, "f"], [6.4, 19.9, "f"]], "coping": 0.2, "chimneys": [[0.4, 3.2, 22.4, 0.8], [0.52, 3.2, 22.2, 0.8]]},
			{"q": [-409.6, -611.0, -402.2, -592.6, -389.0, -598.0, -396.0, -616.6], "foot": true, "col": "#d9cdb8", "base": "#c9bda8", "trim": "#eee8da", "back": "#dccfb8",
				"eave": 19.6, "floors": 2, "bays": 6, "hw": 0.55, "yard_bays": 6, "ground": [["w", 0.1, 0.5, 1.5], ["w", 0.26, 0.5, 1.5], ["a", 0.5, 0.8, 2.0], ["w", 0.74, 0.5, 1.5], ["w", 0.9, 0.5, 1.5]],
				"roof": [[0, 19.6], [2.4, 22.6, "z"], [7.2, 23.9, "z"], [11.8, 22.6, "z"], [14.3, 19.6, "z"]], "coping": 0.3, "sheet": "#8696a6",
				"dormers": [[0.12, 0.5, 1.5], [0.31, 0.5, 1.5], [0.5, 0.5, 1.5], [0.69, 0.5, 1.5], [0.88, 0.5, 1.5]], "yard_dormers": [[0.2, 13.6], [0.4, 13.6], [0.6, 13.6], [0.8, 13.6]]},
			# The two low university sheds behind, long and pale under light sheet.
			{"q": [-386.0, -601.1, -372.9, -572.4, -363.4, -576.8, -376.5, -605.4], "foot": true, "col": "#dcd8ce", "base": "#cfcabf", "trim": "#eeeae0", "back": "#dcd8ce",
				"eave": 15.4, "floors": 0, "bays": 8, "hw": 0.7, "yard_bays": 8, "ground": [["w", 0.08, 0.7, 1.6], ["w", 0.22, 0.7, 1.6], ["w", 0.36, 0.7, 1.6], ["d", 0.5, 0.7, 2.4], ["w", 0.64, 0.7, 1.6], ["w", 0.78, 0.7, 1.6], ["w", 0.92, 0.7, 1.6]],
				"roof": [[0, 15.4], [5.2, 17.4, "z"], [10.4, 15.4, "z"]], "sheet": ZINC, "lights": [[0.2, 7.4, 0.7, 1.0], [0.35, 7.4, 0.7, 1.0], [0.65, 7.4, 0.7, 1.0], [0.8, 7.4, 0.7, 1.0]], "chimneys": [[0.4, 5.2, 18.8, 0.5]]},
			{"q": [-392.5, -618.2, -385.35, -602.3, -377.85, -605.7, -385.1, -621.5], "foot": true, "col": "#dcd8ce", "base": "#cfcabf", "trim": "#eeeae0", "back": "#dcd8ce",
				"eave": 15.0, "floors": 0, "bays": 5, "hw": 0.7, "yard_bays": 5, "ground": [["w", 0.2, 0.7, 1.4], ["w", 0.5, 0.7, 1.4], ["w", 0.8, 0.7, 1.4]],
				"roof": [[0, 15.0], [4.1, 16.6, "z"], [8.2, 15.0, "z"]], "sheet": ZINC, "chimneys": [[0.5, 4.1, 18.0, 0.5]]},
		],
	},
	# Szpital św. Rocha (now the university's culture institute), white ranges round a court: the street
	# wing with its pediment, seventeen windows long, then three tiled ranges and the gabled court house.
	"uw_roch": {
		"zones": [[-460.4, -631.0, -460.0, -631.2, -450.8, -635.3, -448.8, -636.2, -447.5, -636.8, -409.9, -653.7, -403.0, -635.6, -395.8, -616.7, -396.0, -616.6, -431.4, -601.4, -433.5, -600.6, -448.1, -594.3, -450.5, -601.4, -451.6, -604.7, -452.9, -608.5, -453.3, -608.4, -456.1, -616.7, -455.7, -616.8]],
		"pf": [],
		"rows": [
			{"q": [-460.4, -631.0, -455.7, -616.8, -445.3, -620.3, -450.0, -634.5], "foot": true, "col": WHITE_WALL, "base": "#e3dac9", "trim": "#fbf7ee", "back": "#ece7dc",
				"eave": 21.9, "floors": 2, "bays": 7, "hw": 0.52, "yard_bays": 4, "ground": [["s", 0.08, 0.7, 1.9], ["s", 0.24, 0.7, 1.9], ["s", 0.4, 0.7, 1.9], ["s", 0.58, 0.7, 1.9], ["s", 0.76, 0.7, 1.9], ["s", 0.92, 0.6, 1.9]],
				"roof": [[0, 21.9], [5.0, 24.0, "z"], [11.0, 21.5, "z"]], "coping": -0.1, "sheet": ZINC, "awning": [0.18, 0.85],
				"chimneys": [[0.35, 7.4, 24.7, 0.6], [0.8, 7.4, 24.7, 0.6]]},
			{"q": [-456.1, -616.7, -453.3, -608.4, -442.5, -612.0, -445.3, -620.3], "foot": true, "col": WHITE_WALL, "base": "#e3dac9", "trim": "#fbf7ee", "back": "#ece7dc",
				"eave": 21.9, "floors": 2, "bays": 3, "hw": 0.55, "hoods": true, "yard_bays": 1, "ground": [["s", 0.18, 0.7, 1.9], ["d", 0.5, 0.75, 2.4], ["s", 0.82, 0.7, 1.9]],
				"roof": [[0, 21.9], [5.4, 24.0, "z"], [11.4, 21.5, "z"]], "coping": -0.1, "sheet": ZINC, "gable": 2.05, "gable_back": ZINC, "gable_run": 5.4},
			{"q": [-452.9, -608.5, -448.1, -594.3, -437.7, -597.8, -442.5, -612.0], "foot": true, "col": WHITE_WALL, "base": "#e3dac9", "trim": "#fbf7ee", "back": "#ece7dc",
				"eave": 21.9, "floors": 2, "bays": 7, "hw": 0.52, "yard_bays": 5, "ground": [["s", 0.08, 0.7, 1.9], ["a", 0.3, 1.2, 1.9], ["s", 0.5, 0.7, 1.9], ["s", 0.65, 0.7, 1.9], ["s", 0.79, 0.7, 1.9], ["s", 0.92, 0.6, 1.9]],
				"roof": [[0, 21.9], [5.0, 24.0, "z"], [11.0, 21.5, "z"]], "coping": -0.1, "sheet": ZINC, "chimneys": [[0.3, 7.4, 24.7, 0.6], [0.7, 7.4, 24.7, 0.6]]},
			# The projection on the court side, under its own low pediment.
			{"q": [-438.2, -613.4, -441.0, -621.7, -445.3, -620.3, -442.5, -612.0], "foot": true, "col": WHITE_WALL, "base": "#ece7dc", "trim": "#fbf7ee", "back": "#ece7dc",
				"eave": 21.4, "floors": 2, "bays": 2, "hw": 0.55, "yard_bays": 1, "ground": [["w", 0.25, 0.55, 1.5], ["w", 0.75, 0.55, 1.5]],
				"roof": [[0, 21.2], [4.5, 21.3, "z"]], "coping": -0.1, "sheet": ZINC, "gable": 1.7, "gable_back": ZINC, "gable_run": 8.0},
			# The long range at the back, tile over white.
			{"q": [-395.8, -616.7, -409.9, -653.7, -418.8, -650.4, -404.9, -613.3], "foot": true, "col": "#efeade", "base": "#dcd5c6", "trim": "#fbf7ee", "back": "#f1ede4",
				"eave": 18.9, "floors": 2, "bays": 11, "hw": 0.5, "yard_bays": 11, "ground": [["w", 0.08, 0.5, 1.4], ["w", 0.23, 0.5, 1.4], ["d", 0.41, 0.6, 2.2], ["w", 0.59, 0.5, 1.4], ["w", 0.77, 0.5, 1.4], ["w", 0.92, 0.5, 1.4]],
				"roof": [[0, 18.9], [4.7, 23.7], [9.6, 18.9]], "coping": -0.1, "tile": TILE_ROCH, "sheet": SHEET_DARK,
				"yard_dormers": [[0.2, 7.4], [0.8, 7.4]], "chimneys": [[0.24, 6.0, 25.6, 1.2], [0.6, 6.0, 25.6, 1.2]]},
			# Along the yard of no. 22: one slope down to the court, white dormers on dark red tile.
			{"q": [-407.7, -619.2, -434.2, -607.8, -437.2, -598.9, -404.9, -612.8], "foot": true, "col": "#f1ede4", "base": "#e6e0d3", "trim": "#fbf7ee", "back": "#cbbfa9",
				"eave": 18.4, "floors": 2, "bays": 7, "hw": 0.5, "yard_bays": 1, "ground": [["w", 0.1, 0.5, 1.4], ["d", 0.3, 0.6, 2.2], ["w", 0.5, 0.5, 1.4], ["w", 0.7, 0.5, 1.4], ["w", 0.9, 0.5, 1.4]],
				"roof": [[0, 18.4], [0.9, 20.2], [7.9, 24.2]], "coping": -0.1, "tile": "#a83a33", "sheet": "#e9e6df",
				"dormers": [[0.2, 2.0, 1.5], [0.4, 2.0, 1.5], [0.6, 2.0, 1.5], [0.8, 2.0, 1.5]]},
			# Along the gate to the campus: a low mansard, seven dormers to the court.
			{"q": [-418.6, -649.8, -450.0, -635.6, -447.1, -629.2, -415.7, -643.4], "foot": true, "col": "#f1ede4", "base": "#e6e0d3", "trim": "#fbf7ee", "back": "#f3efe7",
				"eave": 16.9, "floors": 1, "bays": 9, "hw": 0.5, "yard_bays": 9, "ground": [["w", 0.1, 0.5, 1.4], ["w", 0.3, 0.5, 1.4], ["d", 0.5, 0.6, 2.2], ["w", 0.7, 0.5, 1.4], ["w", 0.9, 0.5, 1.4]],
				"roof": [[0, 16.9], [0.9, 19.8], [3.4, 21.8], [6.1, 20.0], [6.9, 16.9]], "coping": -0.1, "tile": TILE_NEW, "sheet": SHEET_DARK,
				"yard_dormers": [[0.1, 6.5], [0.233, 6.5], [0.367, 6.5], [0.5, 6.5], [0.633, 6.5], [0.767, 6.5], [0.9, 6.5]],
				"chimneys": [[0.12, 2.2, 23.2, 1.0], [0.38, 2.2, 23.2, 1.0], [0.62, 2.2, 23.2, 1.0], [0.88, 2.2, 23.2, 1.0]]},
			# The house in the court, a baroque gable to the street side.
			{"q": [-420.3, -626.1, -417.5, -618.6, -408.1, -622.1, -410.9, -629.6], "foot": true, "col": WHITE_WALL, "base": "#e6e0d3", "trim": "#fbf7ee", "back": "#f1ede4",
				"eave": 18.4, "floors": 1, "base_top": 14.2, "bays": 3, "hw": 0.55, "yard_bays": 1, "ground": [["w", 0.2, 0.5, 1.4], ["a", 0.5, 0.65, 1.6], ["w", 0.8, 0.5, 1.4]],
				"roof": [[0, 18.15], [10.0, 18.25]], "coping": -0.1, "tile": TILE_NEW, "gable": 3.6, "gable_back": TILE_NEW, "gable_run": 13.0},
		],
	},
	"kp_row_south": {
		"zones": [
			[-418.7, -564.6, -416.8, -560.0, -423.1, -557.6, -421.3, -553.0, -432.9, -548.3, -435.8, -557.7],
			[-421.3, -553.0, -378.4, -570.7, -375.2, -562.1, -380.6, -560.2, -381.9, -563.3, -413.0, -550.6, -412.8, -550.0, -419.6, -547.0, -418.5, -544.6, -430.2, -540.0, -432.9, -548.3],
			[-418.5, -544.6, -418.1, -544.8, -414.9, -535.5, -427.1, -530.5, -430.2, -540.0],
			[-427.1, -530.5, -414.9, -535.5, -401.3, -541.2, -398.5, -542.4, -398.3, -542.1, -396.1, -537.0, -399.0, -535.8, -412.6, -529.9, -411.5, -527.5, -424.0, -522.0],
			[-411.5, -527.5, -410.5, -527.9, -405.3, -516.3, -403.2, -511.5, -401.6, -508.0, -400.3, -505.1, -414.1, -499.5, -419.0, -510.6, -424.0, -522.0],
		],
		"pf": ["b238", "b239", "b240", "b7023", "b6954"],
		"rows": [
			# No. 14: cream, arched top windows, a white gable between two round-headed dormers.
			{"q": [-435.8, -557.7, -432.9, -548.3, -422.0, -552.7, -425.2, -561.9], "foot": true, "col": "#f1dcb4", "base": "#efe0c2", "trim": "#fbf3df", "back": "#ead9ba",
				"eave": 23.4, "floors": 2, "bays": 3, "hw": 0.6, "arched_top": true, "gable_mid": [0.5, 0.25, 1.3], "balcony": 15.1,
				"ground": [["s", 0.18, 1.0, 1.9], ["a", 0.5, 0.75, 2.2], ["s", 0.82, 1.0, 1.9]],
				"roof": [[0, 23.4], [6.0, 28.0], [11.6, 22.8]], "coping": 0.45, "tile": TILE_NEW, "sheet": "#d8d4c6",
				"dormers": [[0.16, 1.4, 1.2], [0.84, 1.4, 1.2]], "chimneys": [[0.97, 6.0, 30.6, 1.2]]},
			{"q": [-423.1, -557.6, -416.8, -560.0, -418.7, -564.6, -425.2, -561.9], "foot": true, "col": "#e6d8bd", "base": "#d6c8ad", "trim": "#f3ead6", "back": "#e6d8bd",
				"eave": 22.0, "floors": 3, "bays": 2, "hw": 0.5, "ground": [["d", 0.5, 0.5, 2.1]], "roof": [[0, 22.0], [5.0, 22.8]], "coping": 0.2, "tile": TILE_NEW},
			# No. 12: raw sand-brown, three gabled dormers on dark tile; its wing runs forty metres back.
			{"q": [-432.9, -548.3, -430.2, -540.0, -418.5, -544.6, -421.3, -553.0], "foot": true, "col": "#c9a883", "base": "#c4ac8f", "trim": "#a68a6d", "back": "#d0bb9c",
				"eave": 23.5, "floors": 2, "bays": 3, "hw": 0.6, "hoods": true, "balcony": 15.1, "ground": [["s", 0.3, 1.4, 1.9], ["a", 0.82, 0.6, 2.0]], "awning": [0.14, 0.48],
				"roof": [[0, 23.5], [5.9, 28.0], [7.4, 26.6], [12.6, 26.4, "f"]], "coping": 0.45, "tile": TILE_DARK, "sheet": SHEET_DARK,
				"dormers": [[0.2, 1.2, 1.5], [0.5, 1.2, 1.5], [0.8, 1.2, 1.5]], "chimneys": [[0.03, 8.4, 29.4, 1.6], [0.96, 6.6, 30.2, 1.0]]},
			{"q": [-419.2, -547.2, -407.0, -553.0, -409.6, -557.8, -421.2, -553.0], "foot": true, "col": "#ddceb2", "base": "#cdbfa4", "trim": "#efe5cf", "back": "#d8c8ac",
				"eave": 26.0, "floors": 4, "bays": 4, "hw": 0.5, "yard_bays": 1, "ground": [["d", 0.3, 0.5, 2.1], ["w", 0.7, 0.5, 1.5]],
				"roof": [[0, 26.0], [5.6, 26.7, "f"]], "coping": 0.25, "chimneys": [[0.5, 4.6, 28.2, 0.5], [0.9, 4.6, 28.2, 0.5]]},
			{"q": [-407.0, -553.0, -398.5, -556.5, -400.9, -561.4, -409.6, -557.8], "foot": true, "col": "#e4d6ba", "base": "#cdbfa4", "trim": "#efe5cf", "back": "#d8c8ac",
				"eave": 24.0, "floors": 4, "bays": 3, "hw": 0.5, "yard_bays": 1, "ground": [["d", 0.5, 0.5, 2.1]], "tile": "#c22f30", "sheet": "#a8322f",
				"roof": [[0, 24.0], [1.7, 27.3], [5.5, 27.8]], "coping": 0.3, "dormers": [[0.2, 0.3, 1.5], [0.5, 0.3, 1.5], [0.8, 0.3, 1.5]], "chimneys": [[0.04, 4.0, 29.0, 0.7]]},
			{"q": [-398.5, -556.5, -381.9, -563.3, -384.4, -568.2, -400.9, -561.4], "foot": true, "col": "#e6dcc6", "base": "#cfc4ac", "trim": "#f2ead8", "back": "#d8cab0",
				"eave": 20.4, "floors": 3, "bays": 5, "hw": 0.5, "yard_bays": 1, "ground": [["d", 0.2, 0.5, 2.1], ["w", 0.5, 0.5, 1.5], ["w", 0.8, 0.5, 1.5]], "sheet": ZINC_LIGHT,
				"roof": [[0, 20.4], [2.7, 22.6, "z"], [5.5, 20.6, "z"]], "coping": 0.2, "dormers": [[0.25, 0.7, 1.2], [0.6, 0.7, 1.2]], "chimneys": [[0.5, 4.2, 23.8, 0.5]]},
			{"q": [-380.6, -560.2, -375.2, -562.1, -378.4, -570.7, -384.0, -568.4], "foot": true, "col": "#8d7c74", "base": "#7f7069", "trim": "#cfc4ac", "back": "#8d7c74",
				"eave": 20.8, "floors": 3, "bays": 2, "hw": 0.5, "ground": [["d", 0.5, 0.5, 2.1]], "sheet": ZINC_LIGHT,
				"roof": [[0, 20.8], [4.6, 22.9, "z"], [9.2, 20.8, "z"]], "coping": 0.2},
			# No. 10: straw yellow, tile, round-headed dormers.
			{"q": [-430.2, -540.0, -427.1, -530.5, -414.9, -535.5, -418.1, -544.8], "foot": true, "col": "#edcf8f", "base": "#e9d7ae", "trim": "#fbf0d2", "back": "#e8d5a8",
				"eave": 23.5, "floors": 2, "bays": 3, "hw": 0.6, "ledges": [15.3, 19.4], "ground": [["a", 0.16, 0.65, 1.8], ["a", 0.5, 0.65, 1.8], ["a", 0.82, 0.8, 1.8]], "awning": [0.36, 1.0],
				"roof": [[0, 23.5], [6.0, 28.2], [12.9, 22.7]], "coping": 0.45, "tile": TILE_NEW, "sheet": "#d8d4c6",
				"dormers": [[0.22, 1.3, 1.3], [0.52, 1.2, 1.6], [0.8, 1.3, 1.3]], "chimneys": [[0.97, 6.0, 30.4, 1.4]]},
			# No. 8: apricot with three iron balconies, its long pale wing along the yard.
			{"q": [-427.1, -530.5, -424.0, -522.0, -411.5, -527.5, -414.9, -535.5], "foot": true, "col": "#e6bb84", "base": "#dcb68c", "trim": "#f3dfbd", "back": "#e4d3b4",
				"eave": 23.5, "floors": 2, "bays": 3, "hw": 0.6, "balconies": [[0.17, 14.9], [0.5, 14.9], [0.5, 19.3]], "ground": [["s", 0.2, 0.9, 2.0], ["s", 0.5, 0.9, 2.0], ["a", 0.82, 0.9, 1.9]],
				"roof": [[0, 23.5], [6.3, 27.7], [10.4, 25.1], [13.5, 25.0, "z"]], "coping": 0.45, "tile": TILE_DARK, "sheet": "#d8d4c6",
				"dormers": [[0.3, 1.3, 1.4], [0.7, 1.3, 1.4]], "chimneys": [[0.03, 7.4, 30.0, 1.2], [0.96, 6.4, 29.8, 1.2]]},
			{"q": [-412.6, -529.9, -399.0, -535.8, -401.3, -541.2, -414.9, -535.5], "foot": true, "col": "#ece2c8", "base": "#dccfb2", "trim": "#f8f1de", "back": "#e4dac0",
				"eave": 23.6, "floors": 4, "bays": 4, "hw": 0.5, "yard_bays": 4, "ground": [["w", 0.15, 0.5, 1.5], ["d", 0.4, 0.5, 2.1], ["a", 0.8, 0.9, 1.9]],
				"roof": [[0, 23.6], [5.8, 24.9, "z"]], "coping": 0.25, "sheet": ZINC, "chimneys": [[0.4, 4.6, 26.6, 0.5]]},
			# No. 6: long and stone grey, tile with a row of roof windows, a pale sheet deck on the yard half.
			{"q": [-424.0, -522.0, -414.1, -499.5, -400.3, -505.1, -410.5, -527.9], "foot": true, "col": "#c5bda9", "base": "#aba291", "trim": "#dcd5c2", "back": "#d8ceb8",
				"eave": 24.3, "floors": 2, "bays": 8, "hw": 0.62, "yard_bays": 8, "ground": [["d", 0.06, 0.6, 2.3], ["s", 0.18, 1.1, 2.3], ["s", 0.3, 1.1, 2.3], ["s", 0.42, 1.0, 2.3], ["a", 0.54, 1.1, 1.9], ["s", 0.67, 1.0, 2.3], ["s", 0.79, 1.1, 2.3], ["s", 0.91, 1.1, 2.3]],
				"roof": [[0, 24.3], [6.6, 28.2], [6.6, 28.6, "z"], [14.9, 26.9, "z"]], "coping": 0.3, "tile": TILE_DARK, "sheet": ZINC_LIGHT,
				"lights": [[0.1, 3.4, 0.8, 1.2], [0.21, 3.4, 0.8, 1.2], [0.32, 3.4, 0.8, 1.2], [0.43, 3.4, 0.8, 1.2], [0.54, 3.4, 0.8, 1.2], [0.65, 3.4, 0.8, 1.2], [0.76, 3.4, 0.8, 1.2], [0.88, 3.4, 0.8, 1.2]],
				"chimneys": [[0.03, 6.0, 30.4, 1.2], [0.5, 10.5, 28.8, 0.5]]},
		],
	},
}
