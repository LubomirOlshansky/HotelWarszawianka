extends "res://scripts/landmarks/shared.gd"
## The University of Warsaw's main campus, the inner blocks (F 2026-12-17: "the windows are very
## random"). The mass stays LoD2's, in its skin (shared.gd SKINS, kept skins); these blocks get
## the classical front grammar the Street View and 3D Tiles of the campus show on every one of
## them: a rusticated ground floor with round-headed windows, first-floor windows with sills and
## heads (stone balconies on the tall ones), plain upper windows, giant pilasters between the
## bays on the pilaster blocks, the cornice. Gate, Uruski, the Old Library, Kazimierzowski, the
## Auditorium Maximum and the old computer centre are their own models (old_town.gd) and not here.
## Spec docs/landmarks/specs/uw_inner_blocks.md; one data row per block in UWB.

## Per block: `eave` the LoD2 wall's top over the ground (measured from lod2.bin, 2026-12-17), or
## `top`, its absolute height, where the walls and the roof are rows of krakowskie_rows.gd (2026-12-26),
## `floors` the storeys over the rusticated base, `bay` the bay width, `wall` and `trim` the plaster
## and the stone, `pilasters` giant pilasters between the bays, `balconies` stone balcony fronts on
## the first floor, `min_face` the shortest face that gets a front (the ends of a long block stay LoD2's).
const UWB := {
	"uw_poseminaryjny": {"top": 18.5, "floors": 2, "bay": 3.7, "wall": "#e6dcba", "trim": "#f4f0e4", "pilasters": true, "balconies": true, "min_face": 12.0},
	"uw_szkola_glowna": {"top": 19.7, "floors": 2, "bay": 3.7, "wall": "#ebe2cd", "trim": "#f4f0e4", "pilasters": false, "balconies": false, "min_face": 12.0},
	"uw_porektorski": {"top": 17.65, "floors": 2, "bay": 3.7, "wall": "#e8dcbc", "trim": "#f4f0e4", "pilasters": false, "balconies": true, "min_face": 12.0},
	"uw_pomuzealny": {"top": 22.7, "floors": 2, "bay": 3.9, "wall": "#e8e0c9", "trim": "#f4f0e4", "pilasters": true, "balconies": false, "min_face": 12.0},
	"uw_audytoryjny": {"top": 22.9, "floors": 2, "bay": 3.9, "wall": "#e8dfc8", "trim": "#f4f0e4", "pilasters": true, "balconies": false, "min_face": 12.0},
	"uw_mineralogiczny": {"eave": 16.6, "floors": 2, "bay": 3.7, "wall": "#e9dcc0", "trim": "#f4f0e4", "pilasters": false, "balconies": true, "min_face": 12.0},
	"not_dom_technika": {"top": 27.0, "floors": 2, "bay": 3.2, "wall": "#e6dcc6", "trim": "#f0e9da", "pilasters": true, "balconies": false, "arched_first": true, "min_face": 5.0},
	"traugutta_west": {"top": 28.85, "floors": 3, "bay": 3.7, "wall": "#e2cfb0", "trim": "#efe6d2", "pilasters": false, "balconies": false, "min_face": 5.0},
}
## The fronts of the blocks whose map outline breaks a side into short pieces, corner to
## corner, each side running the way the counter-clockwise outline does.
const UWB_FACES := {
	"uw_audytoryjny": [[-432.5, -745.5, -439.2, -761.1], [-419.4, -716.6, -431.9, -745.7], [-413.3, -700.5, -420, -716.4], [-399, -706.7, -413.3, -700.5], [-405.7, -722.5, -399, -706.7], [-418.5, -750.9, -406.3, -722.3], [-424.9, -767.3, -418.28, -751.8], [-439.2, -761.1, -424.9, -767.3]],
	"uw_porektorski": [[-286.5, -686.2, -274.5, -691.6], [-322.7, -669.3, -286.2, -685.7], [-335.1, -664.5, -323, -669.9], [-329.6, -652.4, -335.1, -664.5], [-317.5, -657.8, -329.6, -652.4], [-281.4, -674.7, -317.8, -658.3], [-269.1, -679.6, -281.2, -674.2], [-274.5, -691.6, -269.1, -679.6]],
	"uw_szkola_glowna": [[-301.9, -618.9, -255.6, -638.4], [-247.6, -619.3, -294.6, -599.1], [-255.6, -638.4, -247.6, -619.3]],
	"uw_poseminaryjny": [[-319, -758.3, -306.5, -764.1], [-354.6, -741.9, -318.8, -757.9], [-367.4, -736.6, -354.8, -742.3], [-361.7, -723.8, -367.4, -736.6], [-349.1, -729.4, -361.7, -723.8], [-313.5, -745.9, -349.3, -729.8], [-300.7, -751.2, -313.3, -745.5], [-306.5, -764.1, -300.7, -751.2]],
	"not_dom_technika": [[-650.3, -488.6, -644.0, -461.0], [-643.7, -463.1, -641.6, -453.9], [-641.9, -452.0, -637.6, -433.0]],
	"traugutta_west": [[-757.1, -508.4, -670.6, -534.4], [-659.55, -529.5, -650.9, -488.9], [-750.9, -468.2, -757.1, -508.5], [-668.4, -535.9, -659.0, -530.5]],
}
const UWB_BASE := 4.6  ## the rusticated ground floor's height


func _build_uw_block(site: Dictionary) -> void:
	var cfg: Dictionary = UWB.get(site["key"], {})
	if cfg.is_empty():
		return
	var ring := kit_ccw(site["zone"][0])
	var wall := Color(String(cfg["wall"]))
	var trim := Color(String(cfg["trim"]))
	var glass := PAL_GLASS_DARK
	var floors: int = cfg["floors"]
	var faces: Array = UWB_FACES.get(site["key"], [])
	if faces.is_empty():
		for k in ring.size():
			faces.append([ring[k].x, ring[k].y, ring[(k + 1) % ring.size()].x, ring[(k + 1) % ring.size()].y])
	_mode = M_STONE
	for k in faces.size():
		var a := Vector2(faces[k][0], faces[k][1])
		var b := Vector2(faces[k][2], faces[k][3])
		if (b - a).length() < float(cfg["min_face"]):
			continue
		var out := _out(ring, a, b)
		var w := kit_front_out(a, b, out)
		var mid := (a + b) * 0.5
		_g = map.terrain_height(mid.x, mid.y)
		var g := _g
		var eave: float = cfg["top"] - g if cfg.has("top") else cfg["eave"]
		var top := g + eave
		var base_top := g + UWB_BASE
		var cornice_h := 1.0
		var floor_h := (eave - UWB_BASE - cornice_h) / float(floors)
		var e := 0.02 if cfg.has("top") else 0.0  # the slab's ends stay out of the row's own side walls
		kit_face(0.1)  # clear of LoD2's wall on the outline
		kit_wall(e, w - e, g - 0.4, top - 0.35, wall)  # up to the cornice frieze, no gap under it
		kit_bands(e, w - e, g + 0.5, base_top, 0.55, wall)
		kit_ledge(e, w - e, base_top + 0.012 * float(k % 4), 0.3, trim, 0.12)
		var bays := maxi(1, roundi((w - 1.6) / float(cfg["bay"])))
		var u0 := 0.8
		var u1 := w - 0.8
		var centres := kit_window_grid(u0, u1, bays, [g + 0.9], 2.7, Win.ARCHED, trim, glass, 0.6)
		if cfg["pilasters"]:
			var step := (u1 - u0) / float(bays)
			for i in bays + 1:
				kit_pilaster(u0 + step * i, base_top + 0.3, top - cornice_h - 0.06, trim, 0.7, 0.16)
		for f in floors:
			var sill := base_top + 0.3 + float(f) * floor_h + 0.9
			var wh := floor_h * (0.62 if f == 0 else 0.5)
			var style := Win.SILL if f > 0 else (Win.ARCHED if cfg.get("arched_first", false) else Win.SILL_HEAD)
			kit_window_grid(u0, u1, bays, [sill], wh, style, trim, glass, 0.55)
			if f == 0 and cfg["balconies"]:
				for c in centres:
					kit_balcony(c, sill + 0.1, 0.62, Balcony.STONE, trim, trim, 0.25)
		kit_ledge(e, w - e, top - cornice_h - 0.2 + 0.012 * float(k % 4), 0.2, trim, 0.1)
		kit_cornice(0.0, w, top + 0.015 * float(k % 4), trim, 0.55, 0.9)  # staggered: slabs of two faces overlap at a corner
