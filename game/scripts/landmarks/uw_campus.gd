extends "res://scripts/landmarks/shared.gd"
## The University of Warsaw's main campus, the inner blocks (F 2026-12-17: "the windows are very
## random"). The mass stays LoD2's, in its skin (shared.gd SKINS, kept skins); these blocks get
## the classical front grammar the Street View and 3D Tiles of the campus show on every one of
## them: a rusticated ground floor with round-headed windows, first-floor windows with sills and
## heads (stone balconies on the tall ones), plain upper windows, giant pilasters between the
## bays on the pilaster blocks, the cornice. Gate, Uruski, the Old Library, Kazimierzowski, the
## Auditorium Maximum and the old computer centre are their own models (old_town.gd) and not here.
## Spec docs/landmarks/specs/uw_inner_blocks.md; one data row per block in UWB.

## Per block: `eave` the LoD2 wall's top over the ground (measured from lod2.bin, 2026-12-17),
## `floors` the storeys over the rusticated base, `bay` the bay width, `wall` and `trim` the plaster
## and the stone, `pilasters` giant pilasters between the bays, `balconies` stone balcony fronts on
## the first floor, `min_face` the shortest face that gets a front (the ends of a long block stay LoD2's).
const UWB := {
	"uw_poseminaryjny": {"eave": 16.4, "floors": 2, "bay": 3.7, "wall": "#e6dcba", "trim": "#f4f0e4", "pilasters": true, "balconies": true, "min_face": 12.0},
	"uw_szkola_glowna": {"eave": 16.7, "floors": 2, "bay": 3.7, "wall": "#e6cf86", "trim": "#f4f0e4", "pilasters": true, "balconies": true, "min_face": 12.0},
	"uw_porektorski": {"eave": 15.4, "floors": 2, "bay": 3.7, "wall": "#e8dcbc", "trim": "#f4f0e4", "pilasters": false, "balconies": true, "min_face": 12.0},
	"uw_pomuzealny": {"eave": 16.9, "floors": 2, "bay": 3.9, "wall": "#e8e0c9", "trim": "#f4f0e4", "pilasters": true, "balconies": false, "min_face": 12.0},
	"uw_audytoryjny": {"eave": 17.8, "floors": 2, "bay": 3.9, "wall": "#e8dfc8", "trim": "#f4f0e4", "pilasters": true, "balconies": false, "min_face": 12.0},
	"uw_mineralogiczny": {"eave": 16.6, "floors": 2, "bay": 3.7, "wall": "#e9dcc0", "trim": "#f4f0e4", "pilasters": false, "balconies": true, "min_face": 12.0},
	"uw_jezyki": {"eave": 19.0, "floors": 3, "bay": 3.6, "wall": "#e9e9e3", "trim": "#f4f0e4", "pilasters": false, "balconies": false, "min_face": 12.0},
	"uw_roch": {"eave": 17.0, "floors": 2, "bay": 3.7, "wall": "#eeebe2", "trim": "#f6f2e8", "pilasters": false, "balconies": false, "min_face": 12.0},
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
	var eave: float = cfg["eave"]
	var floors: int = cfg["floors"]
	var n := ring.size()
	_mode = M_STONE
	for k in n:
		var a := ring[k]
		var b := ring[(k + 1) % n]
		if (b - a).length() < float(cfg["min_face"]):
			continue
		var out := _out(ring, a, b)
		var w := kit_front_out(a, b, out)
		var mid := (a + b) * 0.5
		_g = map.terrain_height(mid.x, mid.y)
		var g := _g
		var top := g + eave
		var base_top := g + UWB_BASE
		var cornice_h := 1.0
		var floor_h := (eave - UWB_BASE - cornice_h) / float(floors)
		kit_face(0.1)  # clear of LoD2's wall on the outline
		kit_wall(0.0, w, g - 0.4, top - 0.35, wall)  # up to the cornice frieze, no gap under it
		kit_bands(0.0, w, g + 0.5, base_top, 0.55, wall)
		kit_ledge(0.0, w, base_top + 0.012 * float(k % 4), 0.3, trim, 0.12)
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
			var style := Win.SILL_HEAD if f == 0 else Win.SILL
			kit_window_grid(u0, u1, bays, [sill], wh, style, trim, glass, 0.55)
			if f == 0 and cfg["balconies"]:
				for c in centres:
					kit_balcony(c, sill + 0.1, 0.62, Balcony.STONE, trim, trim, 0.25)
		kit_ledge(0.0, w, top - cornice_h - 0.2 + 0.012 * float(k % 4), 0.2, trim, 0.1)
		kit_cornice(0.0, w, top + 0.015 * float(k % 4), trim, 0.55, 0.9)  # staggered: slabs of two faces overlap at a corner
