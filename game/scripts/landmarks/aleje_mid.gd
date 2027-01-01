extends "res://scripts/landmarks/shared.gd"
## Aleje Jerozolimskie between the Rotunda and the Palm, both sides: the houses a player passes on the
## way to the quest "Tajny klient" (F, 2026-12-25: the first quests' whole route recognisable as in
## real life). They were painted boxes. Shapes from the 3D view, fronts from street photos of May and
## September 2026. Specs: docs/landmarks/specs/aleje42.md, krucza51.md, bracka16.md, aleje30_32.md,
## aleje21_33.md and aleje11_19.md. The outlines are the map's own, so the shops of chain_stores.json
## and the kebab stand keep their walls.

const AJ_SOUTH := Vector2(0.327, 0.945)   # out of the north row's street fronts
const AJ_WEST := Vector2(-0.945, 0.327)
const AJ_GLASS := Color("#46586a")
const AJ_FRAME := Color("#e8e6df")
const AJ_ROOF := Color("#5d6068")
const AJ_IRON := Color("#3a3c3e")
const AJ_GRANITE := Color("#55555a")
const AJ_CANOPY := Color("#6f6a68")   # the roofing on the long canopies, seen from above
const AJ_GROUND_KIT := preload("res://scripts/ground_kit.gd")
## The map's outlines (OSM building numbers of centrum.json at the time): x, z in turn. Kept here because the
## streamed city starts without the map's buildings.
const AJ_RINGS := {
	170: [-644.1, 366.9, -683.6, 380.6, -683.3, 381.4, -706.8, 389.5, -707.1, 388.9, -716.8, 392.1, -717.3, 392.3, -717.5, 391.7, -719.6, 392.4, -720.5, 389.5, -723.0, 381.5, -721.1, 380.9, -713.3, 378.2, -710.4, 377.2, -678.4, 366.1, -678.7, 365.4, -662.0, 359.7, -661.8, 360.2, -648.1, 355.4, -648.0, 355.7, -639.6, 352.5, -626.0, 347.7, -626.2, 347.2, -609.5, 341.3, -609.3, 342.1, -566.7, 327.3, -562.6, 338.8, -572.6, 342.0, -572.3, 342.8, -595.9, 351.0, -596.1, 350.3, -627.1, 361.0, -635.6, 363.9],
	5513: [-721.1, 380.9, -722.3, 377.5, -724.4, 378.2, -735.6, 346.1, -735.3, 346.0, -736.9, 341.6, -735.1, 340.9, -736.9, 336.5, -725.5, 332.8, -725.0, 334.1, -723.8, 337.2, -722.5, 336.8, -721.1, 340.7, -722.5, 341.3, -719.4, 350.4, -717.8, 349.8, -716.4, 354.1, -718.0, 354.6, -714.8, 363.7, -713.2, 363.0, -711.7, 367.3, -713.3, 367.8, -713.1, 368.1, -713.5, 368.3, -710.4, 377.2, -713.3, 378.2],
	169: [-562.5, 339.1, -562.6, 338.8, -566.7, 327.3, -558.4, 324.6, -572.9, 279.9, -573.6, 278.0, -573.1, 277.8, -573.3, 277.3, -573.6, 276.1, -574.5, 273.2, -575.9, 269.3, -576.6, 267.1, -577.0, 265.9, -590.9, 270.3, -594.1, 260.4, -580.2, 256.0, -583.4, 246.3, -571.9, 242.5, -565.4, 263.5, -564.8, 265.5, -563.6, 269.5, -562.6, 272.5, -541.6, 337.6, -554.6, 341.7, -560.0, 343.5, -560.3, 342.6, -561.1, 342.9],
	247: [-397.5, 271.0, -392.3, 286.2, -411.8, 292.8, -414.0, 293.6, -414.4, 292.8, -415.8, 291.7, -416.3, 292.1, -431.3, 279.1, -446.8, 268.0, -406.6, 249.4, -405.4, 248.9, -403.7, 252.8, -405.0, 253.4, -401.1, 262.4],
	165: [-397.5, 271.0, -384.3, 266.4, -383.1, 266.0, -382.9, 265.5, -379.2, 264.2, -378.9, 264.5, -370.2, 261.5, -369.0, 264.7, -364.8, 276.8, -377.6, 281.2, -379.1, 281.7, -392.3, 286.2],
	164: [-364.2, 256.3, -364.1, 254.5, -363.2, 253.0, -361.7, 252.1, -360.0, 251.9, -358.4, 252.5, -357.2, 253.6, -355.4, 258.4, -348.5, 256.1, -348.1, 257.1, -340.7, 254.4, -340.4, 254.4, -340.1, 254.5, -339.8, 254.8, -332.3, 252.3, -328.1, 264.3, -330.1, 265.0, -346.7, 270.7, -364.8, 276.8, -369.0, 264.7, -362.2, 262.2],
	4604: [-695.1, 436.4, -690.0, 450.8, -688.9, 454.0, -688.1, 453.9, -684.2, 464.5, -692.2, 467.2, -693.9, 462.4, -695.6, 463.0, -703.4, 440.4, -700.8, 439.5, -701.0, 438.6],
	171: [-695.1, 436.4, -694.9, 436.3, -695.0, 436.2, -692.0, 434.9, -691.8, 435.1, -688.8, 434.1, -688.9, 434.0, -683.5, 432.2, -683.5, 431.8, -681.1, 431.0, -679.5, 430.5, -679.5, 430.8, -668.2, 426.9, -668.1, 427.0, -667.8, 426.9, -663.1, 439.7, -662.5, 441.0, -670.3, 443.8, -669.8, 445.4, -670.1, 446.2, -673.6, 447.3, -674.2, 447.0, -674.5, 446.3, -675.7, 446.7, -677.3, 447.3, -677.6, 447.1, -682.0, 448.6, -682.1, 448.2, -690.0, 450.8],
	111: [-667.8, 426.9, -667.8, 426.7, -661.7, 424.4, -661.6, 424.7, -657.2, 423.0, -655.0, 422.3, -649.6, 420.3, -643.9, 418.2, -641.6, 417.6, -637.5, 415.9, -637.4, 416.2, -636.9, 416.0, -632.6, 428.5, -638.9, 430.9, -637.9, 433.1, -640.5, 434.0, -641.3, 431.8, -645.1, 433.2, -654.3, 436.6, -653.6, 438.4, -656.2, 439.4, -656.9, 437.5, -663.1, 439.7],
	172: [-611.8, 407.0, -607.8, 419.5, -606.8, 423.0, -607.4, 423.2, -606.6, 425.8, -611.0, 427.2, -611.6, 425.7, -612.2, 425.9, -612.4, 425.2, -611.8, 424.6, -613.3, 423.6, -620.9, 426.2, -620.8, 426.5, -624.9, 427.9, -625.0, 427.5, -626.9, 428.2, -628.0, 430.4, -626.8, 431.1, -627.3, 431.9, -628.9, 430.8, -631.6, 432.2, -632.6, 428.5, -636.9, 416.0, -637.0, 415.8, -632.9, 414.4, -632.9, 414.5],
	112: [-579.6, 395.9, -575.6, 407.9, -575.5, 408.5, -581.9, 410.7, -581.8, 411.0, -580.9, 413.4, -584.0, 414.3, -584.7, 412.1, -586.5, 412.7, -586.8, 412.5, -593.3, 414.6, -596.4, 415.6, -596.3, 416.0, -598.1, 416.5, -597.4, 418.8, -600.4, 419.7, -601.3, 417.4, -607.8, 419.5, -611.8, 407.0, -608.7, 406.2, -608.7, 406.0, -597.5, 402.3, -586.0, 398.6, -586.0, 398.0],
	174: [-545.9, 385.1, -542.0, 396.5, -541.9, 396.8, -549.7, 399.4, -549.6, 399.7, -549.0, 401.8, -552.1, 402.8, -552.9, 400.7, -554.6, 401.2, -554.7, 401.1, -561.1, 403.2, -564.1, 404.2, -564.2, 404.2, -564.2, 404.4, -565.9, 405.0, -565.2, 407.1, -568.3, 408.1, -569.0, 406.1, -569.1, 405.8, -575.6, 407.9, -579.6, 395.9, -577.2, 395.1, -568.0, 392.1, -565.1, 391.1, -553.7, 387.4, -553.6, 387.5, -547.2, 385.4, -547.2, 385.6],
	4605: [-528.5, 378.2, -526.6, 384.2, -526.0, 384.0, -518.9, 406.8, -519.3, 406.9, -519.0, 408.1, -531.5, 411.4, -533.4, 405.6, -535.3, 406.2, -536.2, 403.4, -534.3, 402.8, -536.8, 394.7, -541.2, 396.3, -542.0, 396.5, -545.9, 385.1, -546.2, 384.2],
	173: [-519.0, 408.1, -518.0, 410.9, -517.6, 410.8, -515.5, 417.4, -516.2, 417.7, -513.8, 425.4, -513.5, 425.3, -513.2, 425.1, -511.5, 430.3, -511.8, 430.4, -511.4, 431.6, -524.0, 435.8, -532.1, 438.4, -540.0, 440.7, -542.4, 433.7, -547.1, 419.7, -543.7, 418.6, -542.9, 421.0, -541.1, 420.4, -540.7, 421.0, -541.1, 421.3, -540.5, 422.8, -539.6, 422.6, -537.2, 429.8, -537.4, 430.4, -538.0, 430.7, -537.1, 433.4, -535.5, 433.0, -535.5, 432.6, -530.0, 431.0, -530.0, 430.5, -526.5, 429.2, -526.2, 429.9, -524.3, 429.1, -525.0, 426.8, -527.0, 427.5, -528.2, 423.9, -528.7, 424.0, -529.5, 423.6, -530.7, 419.8, -530.6, 419.4, -532.6, 413.0, -532.8, 412.4, -533.0, 412.0, -531.5, 411.4],
	433: [-496.2, 371.3, -495.5, 371.0, -496.1, 369.2, -489.4, 367.0, -489.1, 367.9, -484.4, 366.2, -484.7, 365.3, -479.3, 363.5, -479.1, 364.3, -475.6, 363.0, -475.8, 362.4, -470.4, 360.5, -470.1, 361.4, -465.4, 359.8, -465.7, 358.9, -465.1, 358.8, -457.5, 356.2, -454.0, 355.1, -453.7, 355.8, -452.5, 355.7, -452.4, 356.2, -450.5, 355.6, -450.7, 355.1, -449.8, 354.5, -450.1, 353.7, -441.2, 350.8, -440.7, 352.3, -436.9, 351.0, -437.4, 349.4, -426.4, 345.6, -425.8, 345.5, -420.9, 343.8, -420.9, 343.5, -415.7, 341.7, -415.4, 342.4, -412.3, 341.4, -412.5, 340.6, -407.2, 339.0, -407.1, 339.4, -401.8, 337.5, -400.9, 337.2, -396.2, 335.6, -395.1, 335.2, -394.5, 337.0, -393.6, 336.8, -393.6, 336.9, -389.4, 348.4, -399.6, 351.9, -399.6, 351.8, -421.6, 359.2, -460.6, 372.3, -482.9, 379.9, -482.9, 379.8, -492.2, 382.8],
}


# --- shared by the row -------------------------------------------------------------------------

## Adds the quiet site `key` over the map's buildings `ids` (AJ_RINGS), before the photo fronts.
func _aj_site(key: String, ids: Array[int], fronts: Array) -> void:
	var zone: Array = []
	var rings: Array[PackedVector2Array] = []
	for id in ids:
		var raw := PackedVector2Array()
		var flat: Array = AJ_RINGS[id]
		for k in range(0, flat.size(), 2):
			raw.append(Vector2(flat[k], flat[k + 1]))
		rings.append(raw)
		zone.append(raw)
		# The map asks by a building's vertex mean and by its box's centre; an L-shape has both outside itself.
		var mean := Vector2.ZERO
		for q in raw:
			mean += q / raw.size()
		zone.append(_circle(mean, 0.65, 4))
		zone.append(_circle(_box_of([raw]).get_center(), 0.65, 4))
	_add_site(key, zone)
	sites[-1]["rings"] = rings
	sites[-1]["replaces_photo_fronts"] = fronts
	sites[-1]["quiet"] = true


## `ring` drawn back `d` metres from every front that faces one of `dirs`: the attic floor behind its terrace.
func _aj_setback(ring: PackedVector2Array, dirs: Array, d: float) -> PackedVector2Array:
	var out := ring
	for dir: Vector2 in dirs:
		var moved := PackedVector2Array()
		for p in ring:
			moved.append(p - dir * d)
		var cut := _largest(Geometry2D.intersect_polygons(out, moved))
		if cut.size() >= 3:
			out = cut
	return kit_ccw(out)


## `ring` with a loggia `d` deep cut out from u0 to u1 of the front set last (`kit_front_out`).
func _aj_cut(ring: PackedVector2Array, u0: float, u1: float, d: float) -> PackedVector2Array:
	var hole := kit_ccw(PackedVector2Array([_w(u0, 1.5), _w(u1, 1.5), _w(u1, -d), _w(u0, -d)]))
	return kit_ccw(_largest(Geometry2D.clip_polygons(ring, hole)))


## How far `ring` steps out in front of the line from a to b (0 or more): the mapped fronts jump by up to
## 0.4 m, and windows laid on that line would stand inside the wall. The street front goes this far out.
func _aj_bulge(ring: PackedVector2Array, a: Vector2, b: Vector2, out: Vector2) -> float:
	var along := (b - a).normalized()
	var most := 0.0
	for p in ring:
		var u := (p - a).dot(along)
		if u > -0.5 and u < a.distance_to(b) + 0.5:
			most = maxf(most, (p - a).dot(out))
	return most


## What the 3D view shows on every roof of the row, along the front set last: party walls that stick
## out of the tar every 16 m or so, chimney stacks beside them, stair hatches and vents.
func _aj_roof_row(w: float, depth: float, y: float, seed: int, wall := Color("#cfc9bb")) -> void:
	var n := maxi(1, roundi(w / 16.0))
	var step := w / n
	for k in n + 1:
		var u := clampf(k * step, 0.25, w - 0.25)
		_kbox(u - 0.17, u + 0.17, -depth + 0.6, -1.6, y, y + 0.55, wall)
		if k < n:
			var h := absi(hash(Vector2i(k, seed)))
			var a := u + step * (0.12 + 0.1 * (h % 3))
			_kbox(a, a + 0.75, -depth * 0.62 - 1.1, -depth * 0.62 + 1.1, y, y + 1.5, wall)
			_kbox(a + 0.1, a + 0.65, -depth * 0.62 - 0.9, -depth * 0.62 + 0.9, y + 1.5, y + 1.62, AJ_IRON)
			var b := u + step * (0.52 + 0.08 * (h / 7 % 3))
			_kbox(b, b + 2.4, -depth * 0.8, -depth * 0.8 + 2.3, y, y + 1.9, wall.lightened(0.1))
			_cap(_lrect(Rect2(b - 0.12, -depth * 0.8 - 0.12, 2.64, 2.54)), y + 1.95, AJ_ROOF.darkened(0.12))
			for s: float in [0.36, 0.9]:
				_kbox(u + step * s, u + step * s + 0.45, -depth * 0.34, -depth * 0.34 + 0.45, y, y + 0.8, PLANT_STEEL)


## A yard front between a and b: plain two-light windows about every `step` metres on every floor.
func _aj_yard(a: Vector2, b: Vector2, out: Vector2, rows: Array, step := 3.3, balconies := Color(0, 0, 0, 0), every := 4) -> void:
	var w := kit_front_out(a, b, out)
	if w < 2.2:
		return
	var n := maxi(1, roundi(w / step))
	var cols := _spread(0.3, w - 0.3, n)
	kit_panes(cols, rows, 1.5, 1.55, AJ_GLASS.darkened(0.15))
	for u: float in cols:
		_kquad(u - 0.04, u + 0.04, float(rows[0]), float(rows[0]) + 1.55, 0.08, AJ_FRAME)
	if balconies.a > 0.0:
		for k in n:
			if k % every == every / 2:
				for r in range(1, rows.size()):
					kit_balcony_run(float(cols[k]) - 1.15, float(cols[k]) + 1.15, float(rows[r]) - 0.75, Rail.SOLID, balconies, balconies.darkened(0.2), 0.95)


## Every edge of `ring` longer than 2.2 m that looks away from `street`, as a yard front.
func _aj_yards(ring: PackedVector2Array, street: Vector2, rows: Array, step := 3.3, balconies := Color(0, 0, 0, 0), skip: Array = []) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		if a.distance_to(b) < 2.2 or out.dot(street) > 0.6:
			continue
		var party := false
		for s: Vector2 in skip:
			party = party or out.dot(s) > 0.8
		if not party:
			_aj_yard(a, b, out, rows, step, balconies)


## A shop's name in lit letters over its window, centred at u.
func _aj_sign(text: String, u: float, y: float, size: float, col: Color, v := 0.3) -> void:
	var at := _w(u, v)
	signs.append([text, Vector3(at.x, y, at.y), Vector3(_b.x, 0.0, _b.y), size, col])


## Granite shop floor from u0 to u1: tall panes between piers, a dark transom line, `fascias` as
## [from, to, colour, name, letters' colour, awning colour or ""].
func _aj_shops(u0: float, u1: float, g: float, top: float, step: float, fascias: Array) -> void:
	kit_shop_band(u0 + 0.3, u1 - 0.3, g + 0.35, g + top - 1.0, step, PAL_GLASS_DARK, 0.4)
	var n := maxi(1, roundi((u1 - u0) / step))
	for k in n:   # the glass bars' cross line
		var u := lerpf(u0 + 0.3, u1 - 0.3, (k + 0.5) / n)
		_kquad(u - step * 0.36, u + step * 0.36, g + top - 1.95, g + top - 1.87, 0.13, AJ_IRON)
	for f: Array in fascias:
		var a := float(f[0])
		var b := float(f[1])
		_kbox(a, b, 0.0, 0.22, g + top - 1.15, g + top - 0.35, Color(str(f[2])))
		if str(f[3]) != "":
			_aj_sign(str(f[3]), (a + b) * 0.5, g + top - 1.05, 0.5, Color(str(f[4])))
		if str(f[5]) != "":
			_aj_awning(a, b, g + top - 1.15, 1.7, Color(str(f[5])))


func _aj_awning(u0: float, u1: float, y: float, d: float, col: Color) -> void:
	var a := _w(u0, 0.24)
	var b := _w(u1, 0.24)
	var c := _w(u1, d)
	var e := _w(u0, d)
	_mode = M_STONE
	_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y - 0.6, c.y), Vector3(e.x, y - 0.6, e.y),
			Vector3(_b.x * 0.35, 0.93, _b.y * 0.35), col)
	_kquad(u0, u1, y - 0.85, y - 0.59, d, col.darkened(0.1))


## The rail of a terrace on the wall's edge: sparse iron bars, so that the attic shows through.
func _aj_rail(u0: float, u1: float, y: float, v := -0.05) -> void:
	kit_face(v)
	kit_railing(u0, u1, y, y + 0.95, AJ_IRON, 1.3, 0.06)
	kit_face(0.0)


# --- Al. Jerozolimskie 42 (the block from the Widok corner to Krucza) --------------------------------

const A42_STONE := Color("#ddd0b6")
const A42_PALE := Color("#ece4d2")     # columns, courses, the attic
const A42_BACK := Color("#b9a98d")     # inside the loggias
const A42_FOOT := 4.9
const A42_MID := 12.0
const A42_EAVE := 19.0
const A42_TOP := 25.2
const A42_BAY := 3.4
## The avenue front in its mapped steps, west to east: from, to, and the bays, W a window, L a loggia
## between columns (photos of 2026-05-21 beside the 3D view's front).
const A42_FRONTS := [
	[Vector2(-717.3, 392.3), Vector2(-707.1, 388.9), "WWW"],
	[Vector2(-706.8, 389.5), Vector2(-683.3, 381.4), "WLLLLLW"],
	[Vector2(-683.6, 380.6), Vector2(-596.1, 350.3), "WWWLLLLLWWWWLLLLLWWLLLLLWWW"],
	[Vector2(-595.9, 351.0), Vector2(-572.3, 342.8), "WLLLLLW"],
	[Vector2(-572.6, 342.0), Vector2(-562.6, 338.8), "WWW"],
]
const A42_SHOPS := [
	[[0.6, 9.6, "#2a2624", "FARAON", "#f0a030", "#efe3c2"]],
	[[1.0, 7.4, "#2a2624", "STEKI", "#f0a030", "#efe3c2"], [15.0, 21.5, "#3b3f46", "KAWA", "#fff2dc", ""]],
	[[1.5, 9.5, "#30343a", "KSIĘGI", "#f3ead2", ""], [38.0, 47.0, "#28435e", "", "#ffffff", ""],
			[53.5, 64.0, "#d8d4c8", "ZEGARY", "#33383c", ""], [71.0, 80.0, "#5b2f63", "KWIATY", "#ffd9f0", ""]],
	[[3.0, 11.0, "#30343a", "KAWA", "#f2e6b8", ""], [13.5, 21.0, "#3e2a5c", "", "#ffd24a", ""]],
	[],
]


func _find_aleje42() -> void:
	_aj_site("aleje42", [170, 5513], ["b170"])


func _build_aleje42(site: Dictionary) -> void:
	var rings: Array[PackedVector2Array] = site["rings"]
	var main := kit_ccw(rings[0])
	var wing := kit_ccw(rings[1])
	var g := _ground_under(main)
	_g = g
	kit_night("flats_warm")
	# The avenue block in tiers: granite, two plain floors, two floors with the loggias cut in, the cornice's terrace.
	var none := Color(0, 0, 0, 0)
	var order := main
	for f: Array in A42_FRONTS:
		var w := kit_front_out(f[0], f[1], AJ_SOUTH)
		for r in _a42_runs(str(f[2])):
			var bw := w / str(f[2]).length()
			order = _aj_cut(order, r.x * bw + 0.1, r.y * bw - 0.1, 1.15)
	var corner := kit_front_out(Vector2(-720.5, 389.5), Vector2(-723.0, 381.5), AJ_WEST)
	order = _aj_cut(order, 0.5, corner - 0.4, 1.1)
	_prism(main, g - 0.4, g + A42_FOOT, AJ_GRANITE, none, M_STONE)
	_prism(main, g + A42_FOOT, g + A42_MID, A42_STONE, A42_BACK, M_STONE, M_STONE)
	_prism(order, g + A42_MID, g + A42_EAVE - 0.7, A42_STONE, none, M_STONE)
	_prism(main, g + A42_EAVE - 0.7, g + A42_EAVE, A42_PALE, Color("#a39b8b"), M_STONE, M_STONE)
	_prism(wing, g - 0.4, g + A42_FOOT, AJ_GRANITE, none, M_STONE)
	_prism(wing, g + A42_FOOT, g + A42_EAVE, A42_STONE, Color("#a39b8b"), M_STONE, M_STONE)
	for p: Array in [[main, [AJ_SOUTH, AJ_WEST]], [wing, [AJ_WEST]]]:
		_prism(_aj_setback(p[0], p[1], 1.25), g + A42_EAVE, g + A42_TOP, A42_PALE, AJ_ROOF, M_STONE, M_STONE)
		_collide(p[0])
		var up := 0.0 if p[0] == main else 0.03   # the two outlines share an edge: their courses must not meet in one plane
		kit_ledge_ring(p[0], g + A42_FOOT - 0.1 + up, 0.35, A42_PALE, 0.16)
		kit_ledge_ring(p[0], g + A42_MID - 0.25 + up, 0.3, A42_PALE.darkened(0.08), 0.14)
		kit_ledge_ring(p[0], g + A42_EAVE - 0.31 + up, 0.35, A42_PALE, 0.45)
	for k in A42_FRONTS.size():
		_a42_front(A42_FRONTS[k], A42_SHOPS[k], g, k)
	_a42_west(g)
	_a42_yard(main, wing, g)
	# The big hoarding on the west end of the roof, on its steel legs (KEBAB FM is the game's station).
	kit_front_out(Vector2(-717.3, 392.3), Vector2(-683.3, 381.4), AJ_SOUTH)
	_kbox(0.8, 31.0, -1.9, -1.6, g + A42_TOP - 0.3, g + A42_TOP + 4.3, Color("#27335e"))
	_kquad(0.8, 31.0, g + A42_TOP - 0.1, g + A42_TOP + 0.3, -1.57, Color("#c8322e"))
	kit_face(-1.57)
	kit_letters("KEBAB FM 87,3", 15.9, g + A42_TOP + 0.95, 2.7, Color("#ffd24a"), M_STONE, true)
	kit_face(0.0)
	for k in 6:
		var u := 2.6 + k * 5.4
		_kbox(u, u + 0.12, -4.2, -1.9, g + A42_TOP, g + A42_TOP + 2.8, AJ_IRON)


## Runs of L in a bay string, as from and to bay numbers.
func _a42_runs(bays: String) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var from := -1
	for k in bays.length() + 1:
		var loggia := k < bays.length() and bays[k] == "L"
		if loggia and from < 0:
			from = k
		elif not loggia and from >= 0:
			out.append(Vector2i(from, k))
			from = -1
	return out


func _a42_front(f: Array, shops: Array, g: float, seed: int) -> void:
	var bays := str(f[2])
	var w := kit_front_out(f[0], f[1], AJ_SOUTH)
	var bw := w / bays.length()
	var plain: Array = []
	var open: Array = []
	for k in bays.length():
		(open if bays[k] == "L" else plain).append((k + 0.5) * bw)
	var glass := AJ_GLASS
	kit_casements(plain + open, [g + 6.0, g + 9.3], 1.65, 0.78, AJ_FRAME, glass, Bars.MULLION)
	kit_casements(plain, [g + 13.0, g + 16.2], 1.65, 0.78, AJ_FRAME, glass, Bars.MULLION)
	kit_face(-1.15)
	kit_casements(open, [g + 13.0, g + 16.2], 1.75, 0.85, AJ_FRAME, glass, Bars.MULLION, false)
	kit_casements(plain + open, [g + A42_EAVE + 1.1], 1.75, 0.75, AJ_FRAME, glass, Bars.MULLION, false)
	kit_face(0.0)
	for r in _a42_runs(bays):
		for k in range(r.x, r.y + 1):   # the order: square columns two floors tall in the wall's line
			var u := clampf(k * bw, r.x * bw + 0.35, r.y * bw - 0.35)
			_kbox(u - 0.24, u + 0.24, -0.5, 0.02, g + A42_MID, g + A42_EAVE - 0.65, A42_PALE)
		_kbox(r.x * bw + 0.1, r.y * bw - 0.1, -1.15, -0.55, g + 15.3, g + 15.5, A42_BACK.darkened(0.1))
		_aj_rail(r.x * bw + 0.3, r.y * bw - 0.3, g + A42_MID + 0.05, -0.55)
	for k in bays.length():   # round attic windows, one in three bays
		if k % 3 == 1:
			var at := _w((k + 0.5) * bw + bw * 0.5, -1.2)
			_disc(Vector3(at.x, g + A42_EAVE + 4.7, at.y), Vector3(_b.x, 0.0, _b.y), 0.34, 8, AJ_IRON)
	_aj_rail(0.1, w - 0.1, g + A42_EAVE)
	_aj_shops(0.0, w, g, A42_FOOT, bw, shops)
	_aj_roof_row(w, 11.5, g + A42_TOP, 42 + seed)


## The side street: the corner portico of two tiers, then window columns with a balcony in every fourth.
func _a42_west(g: float) -> void:
	var w := kit_front_out(Vector2(-720.5, 389.5), Vector2(-723.0, 381.5), AJ_WEST)
	for k in 4:
		var u := lerpf(0.8, w - 0.7, k / 3.0)
		_kbox(u - 0.24, u + 0.24, -0.5, 0.02, g + A42_MID, g + A42_EAVE - 0.65, A42_PALE)
		_kbox(u - 0.24, u + 0.24, 0.0, 0.3, g + A42_FOOT + 0.2, g + A42_MID, A42_PALE)
	kit_casements(_spread(0.8, w - 0.7, 3), [g + 6.0, g + 9.3], 1.65, 0.6, AJ_FRAME, AJ_GLASS, Bars.MULLION)
	kit_face(-1.1)
	kit_casements(_spread(0.8, w - 0.7, 3), [g + 13.0, g + 16.2], 1.75, 0.6, AJ_FRAME, AJ_GLASS, Bars.MULLION, false)
	kit_face(0.0)
	kit_shop_band(0.4, w - 0.4, g + 0.35, g + 3.9, 2.8, PAL_GLASS_DARK, 0.5)
	for f: Array in [[Vector2(-724.4, 378.2), Vector2(-735.6, 346.1), 10], [Vector2(-735.1, 340.9), Vector2(-736.9, 336.5), 1]]:
		w = kit_front_out(f[0], f[1], AJ_WEST)
		var cols := _spread(0.4, w - 0.4, int(f[2]))
		kit_casements(cols, [g + 6.0, g + 9.3, g + 13.0, g + 16.2], 1.65, 0.78, AJ_FRAME, AJ_GLASS, Bars.MULLION)
		kit_face(-1.25)
		kit_casements(cols, [g + A42_EAVE + 1.1], 1.75, 0.75, AJ_FRAME, AJ_GLASS, Bars.MULLION, false)
		kit_face(0.0)
		_aj_rail(0.1, w - 0.1, g + A42_EAVE)
		kit_shop_band(0.4, w - 0.4, g + 0.35, g + 3.9, 3.4, PAL_GLASS_DARK, 0.3)
		if w > 20.0:
			for c: int in [2, 5, 8]:
				for y: float in [g + 8.6, g + 12.3, g + 15.5]:
					kit_balcony_run(float(cols[c]) - 1.3, float(cols[c]) + 1.3, y, Rail.IRON, AJ_IRON, A42_PALE, 0.9)
			_aj_roof_row(w, 13.0, g + A42_TOP, 77)


func _a42_yard(main: PackedVector2Array, wing: PackedVector2Array, g: float) -> void:
	var rows: Array = [g + 1.6]
	for k in 7:
		rows.append(g + 4.9 + k * 2.9)
	_aj_yards(main, AJ_SOUTH, rows, 3.1, A42_PALE.darkened(0.08), [AJ_WEST, -AJ_WEST])
	_aj_yards(wing, AJ_WEST, rows, 3.1, A42_PALE.darkened(0.08), [AJ_SOUTH])


# --- Krucza 51, the corner block with the pub -------------------------------------------------------

const K51_TOP := 27.4
const K51_TIERS := [[5.3, 12.1], [12.1, 19.2]]
const K51_GRANITE := Color("#6e7278")
## Widok drives under the block's north end (the lane graph's edge): the ground floor leaves this strip open.
const K51_WIDOK := [Vector2(-578.0, 274.4), Vector2(-560.0, 268.3)]
const K51_WIDOK_HALF := 3.2


func _find_krucza51() -> void:
	_aj_site("krucza51", [169], ["28126642"])


func _build_krucza51(site: Dictionary) -> void:
	var rings: Array[PackedVector2Array] = site["rings"]
	var ring := kit_ccw(rings[0])
	var g := _ground_under(ring)
	_g = g
	_mode = M_STONE
	kit_night("flats_warm")
	var none := Color(0, 0, 0, 0)
	var east := -AJ_WEST
	var se := Vector2(-541.6, 337.6)
	var sw := Vector2(-560.0, 343.5)
	var ne := Vector2(-562.6, 272.5)
	var north := Vector2(-565.4, 263.5)
	var end := Vector2(-571.9, 242.5)
	# Both tiers of the corner stand behind columns: the avenue's five bays and Krucza's first ten metres.
	var w := kit_front_out(sw, se, AJ_SOUTH)
	var open := _aj_cut(ring, 0.4, w - 0.4, 1.2)
	var ew := kit_front_out(se, ne, east)
	var south_first := _w(0.0, 0.0).distance_to(se) < 1.0
	var e0 := 0.4 if south_first else ew - 10.4
	open = _aj_cut(open, e0, e0 + 10.0, 1.2)
	var a: Vector2 = K51_WIDOK[0]
	var b: Vector2 = K51_WIDOK[1]
	var side := (b - a).normalized().orthogonal() * K51_WIDOK_HALF
	var passage := kit_ccw(PackedVector2Array([a + side, b + side, b - side, a - side]))
	# The raised block's foot leaves Widok open too: under the whole ring it walled the lane off.
	if not _plinths.is_empty():
		var foot: Array = _plinths.pop_back()
		for part: PackedVector2Array in Geometry2D.clip_polygons(ring, passage):
			_plinths.append([kit_ccw(part), foot[1], foot[2]])
	var east_arcade := PackedVector2Array([_w(e0, -1.2), _w(e0 + 10.0, -1.2)])
	var street := PackedVector2Array([se, ne])
	var pharmacy := PackedVector2Array([north, end])
	var lower_fronts: Array[PackedVector2Array] = [street, pharmacy, east_arcade]
	for part: PackedVector2Array in Geometry2D.clip_polygons(open, passage):
		_k51_ground_walls(kit_ccw(part), lower_fronts, g - 1.2, g + 4.6, a, (b - a).normalized())
	# The granite shops replace the outside of the first-floor band on Krucza.
	# Keep the band across the arcade and across the Widok bridge at its old level.
	_k51_ground_walls(ring, [street, pharmacy], g + 4.6, g + 5.3, a, (b - a).normalized(), A42_PALE)
	_wall(se, se.lerp(ne, 10.4 / ew), g + 4.6, g + 5.3, _b, A42_PALE)
	_cap(ring, g + 5.3, A42_BACK)
	for t: Array in K51_TIERS:
		if float(t[0]) > 5.3:
			_prism(ring, g + float(t[0]) - 0.7, g + float(t[0]), A42_PALE, A42_BACK, M_STONE, M_STONE)
		_prism(open, g + float(t[0]), g + float(t[1]) - 0.7, A42_STONE, none, M_STONE)
	_prism(ring, g + 18.5, g + 19.2, A42_PALE, Color("#a39b8b"), M_STONE, M_STONE)
	kit_ledge_ring(ring, g + 18.85, 0.35, A42_PALE, 0.5)
	kit_ledge_ring(ring, g + 11.75, 0.3, A42_PALE, 0.2)
	var attic := _simplify(_aj_setback(ring, [AJ_SOUTH, east], 1.25), 0.1)
	_prism(attic, g + 19.2, g + K51_TOP, A42_PALE, AJ_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(attic, g + K51_TOP - 0.25, 0.25, A42_STONE, 0.25)
	for part: PackedVector2Array in Geometry2D.clip_polygons(ring, passage):
		_collide(kit_ccw(part))
	w = kit_front_out(sw, se, AJ_SOUTH)
	_k51_face(0.0, w, 5, g)
	for k in 5:
		var u := (k + 0.5) * w / 5.0
		var half := w * 0.10 - 0.42
		var level := _aj_pavement(u - half, u + half)
		_k51_arcade_floor(maxf(0.4, u - w * 0.10), minf(w - 0.4, u + w * 0.10))
		kit_face(-1.2)
		kit_display_window(u, level, g + 3.2, half, AJ_IRON, PAL_GLASS_DARK, true, k == 2)
		_kquad(u - 1.6, u + 1.6, g + 3.3, g + 4.3, -1.1, Color("#8f2424") if k == 2 else Color("#23211f"))
		_kquad(u - 1.6, u + 1.6, g + 3.36, g + 3.42, -1.05, Color("#c8322e"))
		_aj_sign(["STEKI", "RYBA", "BULDOŻEK", "MECZE", "FRYTKI"][k], u, g + 3.55, 0.46, Color("#f6e9c9"), -1.0)
	_aj_roof_row(w, 14.0, g + K51_TOP, 51)
	# The mast the photos show over the corner.
	var m := _w(w * 0.62, -6.0)
	for s: Vector2 in [Vector2(-0.45, 0.0), Vector2(0.45, 0.0), Vector2(0.0, 0.6)]:
		_beam(Vector3(m.x + s.x, g + K51_TOP, m.y + s.y), Vector3(m.x + s.x * 0.4, g + K51_TOP + 7.5, m.y + s.y * 0.4), 0.1, PLANT_STEEL)
	for y: float in [4.2, 5.7, 6.7]:
		_kbox(w * 0.62 - 0.6, w * 0.62 + 0.6, -6.3, -5.7, g + K51_TOP + y, g + K51_TOP + y + 0.75, PAL_WHITE_STONE)
	# Krucza: the columns go round the corner, then flats over the shops.
	ew = kit_front_out(se, ne, east)
	_k51_face(e0 - 0.4, e0 + 10.4, 3, g)
	var from := e0 + 11.0 if south_first else 0.5
	var to := ew - 0.5 if south_first else e0 - 1.0
	var cols := _spread(from, to, 17)
	kit_casements(cols, [g + 6.2, g + 9.4, g + 13.1, g + 16.2], 1.65, 0.78, AJ_FRAME, AJ_GLASS, Bars.MULLION)
	_k51_south_shops(ew)
	_aj_rail(from, to, g + 19.2)
	kit_face(-1.25)
	kit_casements(_spread(from, to, 17), [g + 20.4], 1.7, 0.72, AJ_FRAME, AJ_GLASS, Bars.MULLION, false)
	kit_panes(_spread(from, to, 17), [g + 24.5], 0.8, 0.8, AJ_GLASS)
	kit_face(0.0)
	_aj_roof_row(ew, 11.0, g + K51_TOP, 52)
	w = kit_front_out(north, end, east)
	cols = _spread(0.4, w - 0.4, 6)
	kit_casements(cols, [g + 6.2, g + 9.4, g + 13.1, g + 16.2], 1.65, 0.78, AJ_FRAME, AJ_GLASS, Bars.MULLION)
	_k51_north_shops(w)
	var rows: Array = []
	for k in 8:
		rows.append(g + 4.9 + k * 2.75)
	_k51_yards(ring, rows)


## Put the storefront kit in the shell, with the same cut as collision at the passage jambs.
func _k51_ground_walls(ring: PackedVector2Array, fronts: Array[PackedVector2Array], bottom: float,
		top: float, passage_start: Vector2, passage_dir: Vector2, stone := K51_GRANITE) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var replaced := false
		for front in fronts:
			if a.distance_to(Geometry2D.get_closest_point_to_segment(a, front[0], front[1])) < 0.025 and \
					b.distance_to(Geometry2D.get_closest_point_to_segment(b, front[0], front[1])) < 0.025:
				replaced = true
				break
		if not replaced:
			var jamb := absf(absf((a - passage_start).cross(passage_dir)) - K51_WIDOK_HALF) < 0.02 and \
					absf(absf((b - passage_start).cross(passage_dir)) - K51_WIDOK_HALF) < 0.02
			_wall(a, b, bottom, top, _out(ring, a, b), stone.darkened(0.38) if jamb else stone)


## Keep the upstairs pane grid on the back walls. The yard base leaves the Widok mouth clear.
func _k51_yards(ring: PackedVector2Array, rows: Array) -> void:
	var rail := A42_PALE.darkened(0.08)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		if a.distance_to(b) < 2.2 or out.dot(AJ_SOUTH) > 0.6 or out.dot(-AJ_WEST) > 0.8:
			continue
		var width := kit_front_out(a, b, out)
		var cols := _spread(0.3, width - 0.3, maxi(1, roundi(width / 3.2)))
		kit_panes(cols, rows, 1.5, 1.55, AJ_GLASS.darkened(0.15))
		# The two stacks nearest Widok on the long west wall face into the yard.
		var first := 10 if width > 40.0 else 2
		for k in range(first, cols.size(), 4):
			var u: float = cols[k]
			for y: float in rows:
				kit_balcony_run(u - 1.15, u + 1.15, y - 0.75, Rail.SOLID, rail, rail.darkened(0.2), 0.95)


func _aj_pavement(a: float, b: float) -> float:
	var level := -INF
	for u: float in [a, (a + b) * 0.5, b]:
		var p := _w(u, 0.5)
		level = maxf(level, map.terrain_height(p.x, p.y))
	return level


## Carry the street grade across the covered walk to the threshold.
func _k51_arcade_floor(a: float, b: float) -> void:
	var ya := _aj_pavement(a, a) + 0.018
	var yb := _aj_pavement(b, b) + 0.018
	var plan := [_w(a, -1.2), _w(b, -1.2), _w(b, 0.0), _w(a, 0.0)]
	_quad(Vector3(plan[0].x, ya, plan[0].y), Vector3(plan[1].x, yb, plan[1].y),
			Vector3(plan[2].x, yb, plan[2].y), Vector3(plan[3].x, ya, plan[3].y), Vector3.UP, K51_GRANITE)


## Survey widths are clear openings. Set each threshold from the pavement outside its own bay.
func _aj_shop_row(a: float, b: float, units: Array[Dictionary], stone: Color, top: float, seed: int, details := {}) -> void:
	var levels: Array[float] = []
	for unit in units:
		var u: float = a + unit.at
		var half: float = unit.w * 0.5
		levels.append(_aj_pavement(u - half, u + half))
	var spec := {"kit": "mdm", "stone": stone, "plinth": stone.darkened(0.10), "units": units, "seed": seed}
	AJ_GROUND_KIT.on(self).kit_ground_row(a, b, _g - 1.2, top, levels, spec.merged(details))


func _k51_south_shops(width: float) -> void:
	kit_face(-1.2)
	_k51_arcade_floor(1.25, 10.4)
	_aj_shop_row(0.4, 10.4, [
		{"at": 2.28, "w": 3.45, "k": "door", "glazed": true, "paint": "#614133"},
		{"at": 7.20, "w": 3.45, "k": "door", "glazed": true, "paint": "#2c4e78"},
	], K51_GRANITE, _g + 5.27, 52)
	_aj_shop_name("OBIADEK", 2.68, 3.7, _g + 4.50, Color("#f1deac"), Color("#694337"), -1.14)
	_aj_shop_name("KAJZERKA", 7.6, 3.8, _g + 4.50, Color("#fff3cb"), Color("#244d82"), -1.14)
	kit_face(0.0)
	_aj_shop_row(10.4, width, [
		{"at": 2.5, "w": 3.5, "k": "shop", "paint": "#536552"},
		{"at": 6.95, "w": 2.0, "k": "door", "paint": "#52392f"},
		{"at": 11.72, "w": 3.5, "k": "shop", "dark": true, "paint": "#30424e"},
		{"at": 16.8, "w": 3.5, "k": "shop", "dark": true, "paint": "#512f44"},
		{"at": 21.2, "w": 3.5, "k": "shop", "dark": true, "paint": "#512f44"},
		{"at": 25.6, "w": 3.5, "k": "shop", "dark": true, "paint": "#3a302a", "transom": true},
		{"at": 30.0, "w": 3.5, "k": "shop", "dark": true, "paint": "#3a302a"},
		{"at": 34.4, "w": 3.5, "k": "shop", "dark": true, "paint": "#65563c"},
		{"at": 38.5, "w": 2.6, "k": "door", "glazed": true, "dark": true, "paint": "#262820"},
		{"at": 42.85, "w": 3.5, "k": "shop", "paint": "#626040"},
		{"at": 46.5, "w": 3.49, "k": "shop", "dark": true, "paint": "#6f4737"},
		{"at": 49.7, "w": 2.4, "k": "door", "glazed": true, "paint": "#6f4737"},
		{"at": 52.9, "w": 2.3, "k": "shop", "dark": true, "paint": "#7c312b"},
		{"at": 55.5, "w": 1.8, "k": "door", "glazed": true, "paint": "#7c312b"},
	], K51_GRANITE, _g + 5.3, 52)
	_aj_shop_name("TANIE TOMY", 64.55, 4.9, _g + 4.50, Color("#fff4dd"), Color("#a32c32"))


func _k51_north_shops(width: float) -> void:
	_aj_shop_row(0.0, width, [
		{"at": 2.95, "w": 2.9, "k": "shop", "dark": true, "paint": "#344462"},
		{"at": 6.55, "w": 2.9, "k": "door", "glazed": true, "paint": "#315c4a"},
		{"at": 10.3, "w": 3.0, "k": "shop", "paint": "#315c4a"},
		{"at": 14.1, "w": 3.0, "k": "shop", "paint": "#315c4a"},
		{"at": 17.45, "w": 2.6, "k": "shop", "dark": true, "paint": "#66514a"},
		{"at": 20.6, "w": 2.4, "k": "shop", "dark": true, "paint": "#625643"},
	], K51_GRANITE, _g + 5.3, 52, {"awnings": [{"span": [1.46, 4.43], "color": "#23385f", "short": true}]})
	kit_face(0.074)
	kit_letters("APTEKA", 10.35, _g + 4.42, 0.64, Color("#d53132"))
	kit_face(0.0)
	_kquad(13.15, 13.33, _g + 4.42, _g + 5.06, 0.10, Color("#29ad62"), M_LAMP)
	_kquad(12.91, 13.57, _g + 4.65, _g + 4.83, 0.13, Color("#29ad62"), M_LAMP)


## A flat enamel or painted fascia gives the short names a full-height letter at driving distance.
func _aj_shop_name(word: String, u: float, width: float, y: float, ink: Color, board: Color, v := 0.042) -> void:
	_kquad(u - width * 0.5, u + width * 0.5, y - 0.10, y + 0.57, v, board)
	kit_face(v + 0.034)
	kit_letters(word, u, y, 0.45, ink)
	kit_face(0.0)


## One open corner face: columns through both tiers, French windows and a railing behind each bay, the attic over it.
func _k51_face(u0: float, u1: float, n: int, g: float) -> void:
	var bw := (u1 - u0) / n
	for t: Array in K51_TIERS:
		for k in n + 1:
			var u := clampf(u0 + k * bw, u0 + 0.3, u1 - 0.3)
			_kbox(u - 0.27, u + 0.27, -0.55, 0.05, g + float(t[0]), g + float(t[1]) - 0.7, A42_PALE)
		kit_face(-1.2)
		kit_casements(_spread(u0, u1, n), [g + float(t[0]) + 0.3, g + float(t[0]) + 3.5], 2.1, 0.8, AJ_FRAME, AJ_GLASS, Bars.MULLION, false)
		_aj_rail(u0 + 0.5, u1 - 0.5, g + float(t[0]), -0.3)
	for k in n + 1:   # the granite piers of the pub's arcade
		var u := clampf(u0 + k * bw, u0 + 0.35, u1 - 0.35)
		_kbox(u - 0.35, u + 0.35, -0.7, 0.05, g - 0.4, g + 4.6, AJ_GRANITE.lightened(0.06))
	kit_face(-1.25)
	kit_casements(_spread(u0, u1, n), [g + 20.4], 1.7, 0.75, AJ_FRAME, AJ_GLASS, Bars.MULLION, false)
	kit_panes(_spread(u0, u1, n), [g + 24.5], 0.8, 0.8, AJ_GLASS)
	kit_face(0.0)
	_aj_rail(u0 + 0.1, u1 - 0.1, g + 19.2)


# --- Bracka 16, the corner with the globe -----------------------------------------------------------

const B16_WALL := Color("#cfb9a6")
const B16_WHITE := Color("#efe9dc")
const B16_CREAM := Color("#e4d5b4")
const B16_ROOF := Color("#75605a")
const B16_EAVE := 20.0
const B16_TOP := 22.8


func _find_bracka16() -> void:
	_aj_site("bracka16", [247], ["b247"])


func _build_bracka16(site: Dictionary) -> void:
	var rings: Array[PackedVector2Array] = site["rings"]
	var ring := kit_ccw(rings[0])
	var g := _ground_under(ring)
	_g = g
	kit_night("office_rows")
	var none := Color(0, 0, 0, 0)
	_prism(ring, g - 0.4, g + 4.7, B16_CREAM, none, M_STONE)
	_prism(ring, g + 4.7, g + 8.6, B16_WHITE, none, M_STONE)
	_prism(ring, g + 8.6, g + B16_EAVE, B16_WALL, none, M_STONE)
	_prism(ring, g + B16_EAVE, g + B16_TOP, B16_WHITE, B16_ROOF, M_STONE, M_STONE)
	_collide(ring)
	kit_ledge_ring(ring, g + 8.45, 0.25, B16_WHITE.darkened(0.12), 0.18)
	kit_cornice_ring(ring, g + B16_EAVE - 0.4, B16_WHITE, 0.4, 0.5)
	kit_ledge_ring(ring, g + B16_TOP - 0.2, 0.25, B16_ROOF.darkened(0.2), 0.3)
	# Behind the red-brown roofs of both wings lies the pale tar over the shops' halls, with its skylights.
	var hall := PackedVector2Array([Vector2(-403.9, 263.8), Vector2(-407.4, 254.4), Vector2(-435.0, 267.4), Vector2(-413.5, 282.0), Vector2(-399.6, 277.2)])
	_cap(kit_ccw(hall), g + B16_TOP + 0.05, Color("#c3c2bc"))
	kit_front_out(Vector2(-414.0, 293.6), Vector2(-392.3, 286.2), AJ_SOUTH)
	for k in 3:
		_kbox(4.5 + k * 5.6, 8.0 + k * 5.6, -15.5, -13.7, g + B16_TOP, g + B16_TOP + 0.75, PLANT_STEEL)
		_kbox(3.2 + k * 6.4, 4.4 + k * 6.4, -5.6, -4.2, g + B16_TOP, g + B16_TOP + 1.5, B16_CREAM.darkened(0.1))
	var bracka := Vector2(-0.62, 0.78)
	for f: Array in [[Vector2(-414.0, 293.6), Vector2(-392.3, 286.2), AJ_SOUTH, 8],
			[Vector2(-416.3, 292.1), Vector2(-431.3, 279.1), bracka, 6], [Vector2(-431.3, 279.1), Vector2(-446.8, 268.0), bracka, 6]]:
		var w := kit_front_out(f[0], f[1], f[2])
		var cols := _spread(0.5, w - 0.5, int(f[3]))
		for y: float in [5.35, 6.2, 7.05]:   # the white floor's coursed stone
			_kquad(0.05, w - 0.05, g + y, g + y + 0.06, 0.025, B16_WHITE.darkened(0.2))
		kit_casements(cols, [g + 5.75], 1.75, 0.95, AJ_FRAME, AJ_GLASS, Bars.MULLION)
		for u: float in cols:
			kit_tenement_window(u, g + 9.0, 2.1, 0.8, AJ_FRAME, B16_WHITE, Head.HOOD, AJ_GLASS, Bars.MULLION)
		kit_casements(cols, [g + 13.0, g + 16.5], 1.75, 0.85, AJ_FRAME.darkened(0.1), AJ_GLASS, Bars.MULLION, true, B16_WALL.darkened(0.12))
		kit_panes(cols, [g + B16_EAVE + 0.7], 1.1, 0.8, AJ_GLASS)
		for k in cols.size() + 1:   # the attic's baluster fields between the small windows
			var u := clampf(0.5 + k * (w - 1.0) / cols.size(), 0.55, w - 0.55)
			_kquad(u - 0.45, u + 0.45, g + B16_EAVE + 0.75, g + B16_EAVE + 1.4, 0.04, B16_WHITE.darkened(0.28))
		_aj_rail(0.0, w, g + B16_TOP, -0.3)
		kit_shop_band(0.6, w - 0.6, g + 0.5, g + 3.5, w / float(f[3]), PAL_GLASS_DARK, 0.25)
	# The canopy over the avenue's pavement, which runs on along no. 32, and the entrance on Bracka.
	var w := kit_front_out(Vector2(-414.0, 293.6), Vector2(-392.3, 286.2), AJ_SOUTH)
	_kbox(-0.6, w, 0.0, 2.7, g + 4.45, g + 4.75, AJ_CANOPY)
	_kquad(-0.6, w, g + 4.4, g + 4.8, 2.75, B16_CREAM)
	_b16_letters(g)
	kit_front_out(Vector2(-431.3, 279.1), Vector2(-446.8, 268.0), bracka)
	kit_face(0.1)
	kit_canopy(4.0, g + 3.7, 2.4, 1.8, PAL_DARK_STEEL, B16_CREAM)
	kit_face(1.9)
	kit_letters("ORBITA", 4.0, g + 3.95, 0.8, Color("#3a7fd0"), M_NIGHT_LAMP)
	kit_face(0.0)
	_b16_globe(g)
	var rows: Array = []
	for k in 6:
		rows.append(g + 2.0 + k * 3.35)
	_aj_yards(ring, AJ_SOUTH, rows, 3.6, none, [bracka, -AJ_WEST])


## The six white letter boxes one over another on the corner, black letters.
func _b16_letters(g: float) -> void:
	var w := kit_front_out(Vector2(-414.4, 292.8), Vector2(-416.3, 292.1), Vector2(-0.33, 0.95))
	var text := "ORBITA"
	for k in text.length():
		var y := g + 17.6 - k * 1.95
		_kbox(w * 0.5 - 0.85, w * 0.5 + 0.85, 1.0, 1.25, y, y + 1.75, PAL_WHITE_STONE)
		kit_face(1.27)
		kit_letters(text[k], w * 0.5, y + 0.22, 1.3, Color("#1f2226"), M_STONE, true)
		kit_face(0.0)
		_kbox(w * 0.5 - 0.06, w * 0.5 + 0.06, 0.0, 1.0, y + 0.8, y + 0.92, AJ_IRON)


## The openwork globe on the corner's roof: a white drum, eight meridians, three parallels and the
## silver continents.
func _b16_globe(g: float) -> void:
	const R := 2.55
	var at := Vector2(-412.2, 288.2)
	_prism(_circle(at, 1.45, 10), g + B16_TOP, g + B16_TOP + 1.5, PAL_WHITE_STONE, PAL_WHITE_STONE.darkened(0.1), M_STONE, M_STONE)
	_prism(_circle(at, 0.8, 8), g + B16_TOP + 1.5, g + B16_TOP + 2.3, PLANT_STEEL, PLANT_STEEL, M_STONE, M_STONE)
	var c := Vector3(at.x, g + B16_TOP + 2.0 + R, at.y)
	var p := func(lon: float, lat: float, r: float) -> Vector3:
		return c + Vector3(cos(lon) * cos(lat), sin(lat), sin(lon) * cos(lat)) * r
	var steel := Color("#7d858b")
	for m in 12:
		for s in 6:
			_beam(p.call(m * TAU / 12.0, -PI * 0.5 + s * PI / 6.0, R), p.call(m * TAU / 12.0, -PI * 0.5 + (s + 1) * PI / 6.0, R), 0.09, steel)
	for lat: float in [-PI / 6.0, 0.0, PI / 6.0]:
		for m in 12:
			_beam(p.call(m * TAU / 12.0, lat, R), p.call((m + 1) * TAU / 12.0, lat, R), 0.09, steel)
	_mode = M_STONE
	# The land, on a grid of 24 by 12 fields, from 75 degrees north down; # is a silver plate.
	const LAND := ["..####....####..########", "..#####...##############", "...####...#############.", "....##....####.####.##..",
			".....###..######.##.#...", "......####.#####....##..", "......####..###.....###.", ".......##...###......##.", ".......#.....#........#."]
	for r in LAND.size():
		for k in 24:
			if str(LAND[r])[k] != "#":
				continue
			var top := deg_to_rad(75.0 - r * 15.0)
			var low := top - deg_to_rad(15.0)
			var a := k * TAU / 24.0
			var b := a + TAU / 24.0
			var n: Vector3 = (p.call((a + b) * 0.5, (top + low) * 0.5, 1.0) as Vector3) - c
			_quad(p.call(a, low, R), p.call(b, low, R), p.call(b, top, R), p.call(a, top, R), n, Color("#c9ced2").darkened(0.08 * ((k + r) % 3)))


# --- Al. Jerozolimskie 32 and 30, the brown brick row ------------------------------------------------

const A32_BRICK := Color("#a3846e")
const A32_PIER := Color("#8d7a6c")
const A32_ATTIC := Color("#c38c68")
const A32_CREAM := Color("#e6d6a8")
const A32_TRIM := Color("#6e5749")
const A32_EAVE := 20.16   # as no. 28 beside it (srodmiescie.gd AJ28_*)
const A32_ATTIC_TOP := 23.5
const A32_RIDGE := 25.9


func _find_aleje30_32() -> void:
	_aj_site("aleje30_32", [165, 164], ["b164"])


func _build_aleje30_32(site: Dictionary) -> void:
	var rings: Array[PackedVector2Array] = site["rings"]
	var none := Color(0, 0, 0, 0)
	var g := _ground_under(rings[0])
	_g = g
	for ring: PackedVector2Array in rings:
		var r := kit_ccw(ring)
		_prism(r, g - 0.5, g + 4.75, A32_CREAM, none, M_STONE)
		_prism(r, g + 4.75, g + A32_EAVE, A32_BRICK, AJ_ROOF, M_STONE, M_STONE)
		kit_ledge_ring(r, g + A32_EAVE - (0.26 if ring == rings[0] else 0.23), 0.3, A32_TRIM, 0.4)
		_collide(r)
		var rows: Array = []
		for k in 5:
			rows.append(g + 2.4 + k * 3.55)
		_aj_yards(r, AJ_SOUTH, rows, 3.4, none, [AJ_WEST, -AJ_WEST])
	kit_night("office_rows")
	var step := AJ_SOUTH * 0.03   # past the mapped fronts' few centimetres of step
	_a32_front(Vector2(-392.3, 286.2) + step, Vector2(-364.8, 276.8) + step, 8, g, true)
	_a32_front(Vector2(-364.8, 276.8) + step, Vector2(-328.1, 264.3) + step, 12, g, false)


## One house of the pair: windows with grey surrounds between piers, air conditioners under some of
## them, the orange attic behind a gutter under a low metal roof, shops under the canopy.
func _a32_front(a: Vector2, b: Vector2, n: int, g: float, west: bool) -> void:
	var w := kit_front_out(a, b, AJ_SOUTH)
	var cols := _spread(0.4, w - 0.4, n)
	var bw := (w - 0.8) / n
	var sills: Array = [g + 5.9, g + 9.6, g + 13.15, g + 16.7]
	if not west:   # the cream panelled floor of no. 30
		_kbox(0.1, w - 0.1, 0.0, 0.12, g + 4.75, g + 8.9, A32_CREAM)
		_kbox(0.0, w, 0.0, 0.3, g + 8.7, g + 8.95, A32_CREAM.lightened(0.1))
		for k in n + 1:
			var u := clampf(0.4 + k * bw, 0.55, w - 0.55)
			_kquad(u - 0.5, u + 0.5, g + 5.6, g + 8.1, 0.15, Color("#cfae5e"))
	kit_face(0.0 if west else 0.12)
	kit_casements(cols, [sills[0]], 1.95, 0.62, AJ_FRAME, AJ_GLASS, Bars.MULLION, true, A32_TRIM if west else A32_CREAM.lightened(0.15))
	kit_face(0.0)
	kit_casements(cols, sills.slice(1), 1.9, 0.62, AJ_FRAME, AJ_GLASS, Bars.MULLION, true, A32_TRIM)
	for k in n + 1:   # flat piers up the brick: every second bay at no. 32, two pairs at no. 30
		if (west and k % 2 == 0) or (not west and k in [0, 3, 9, 12]):
			var u := clampf(0.4 + k * bw, 0.45, w - 0.45)
			_kquad(u - 0.3, u + 0.3, g + (4.8 if west else 9.0), g + A32_EAVE - 0.3, 0.06, A32_PIER)
	for k in n:
		for r in sills.size():
			if absi(hash(Vector3i(k, r, n))) % 3 == 0:
				var u := float(cols[k]) + 0.15
				_kquad(u - 0.45, u + 0.45, float(sills[r]) - 0.85, float(sills[r]) - 0.25, 0.36, PAL_WHITE_STONE)
				_kquad(u - 0.32, u + 0.12, float(sills[r]) - 0.77, float(sills[r]) - 0.33, 0.4, PLANT_LOUVRE)
	# The attic floor, 1.3 m behind the gutter, and the metal roof over it.
	var d := 11.2
	_prism(kit_ccw(_lrect(Rect2(0.0, -d, w, d - 0.9))), g + A32_EAVE, g + A32_ATTIC_TOP, A32_ATTIC, Color(0, 0, 0, 0), M_STONE)
	kit_face(-0.9)
	kit_casements(cols, [g + A32_EAVE + 0.95], 1.35, 0.55, AJ_FRAME.darkened(0.1), AJ_GLASS, Bars.MULLION, false)
	kit_face(0.0)
	_aj_rail(0.0, w, g + A32_ATTIC_TOP, -0.85)
	var top := g + A32_ATTIC_TOP
	var peak := g + A32_RIDGE
	var sheet := Color("#b4b7b6") if west else Color("#686c72")
	kit_seamed_pitch(Vector3(0.0, top, -0.75), Vector3(w, top, -0.75), Vector3(0.0, peak, -5.8), Vector3(w, peak, -5.8), sheet, 2.2)
	kit_seamed_pitch(Vector3(w, top, -d), Vector3(0.0, top, -d), Vector3(w, peak, -5.8), Vector3(0.0, peak, -5.8), AJ_ROOF, 2.2)
	for k in 5 if west else 6:
		var u := w * (k + 0.5) / (5.0 if west else 6.0)
		kit_chimney(u, -8.6, g + A32_ATTIC_TOP + 0.6, 2.2, Color("#c4bba9"), 1.0)
	if west:   # stone balls at the ends and over the piers
		for u: float in [0.6, w * 0.25, w * 0.75, w - 0.6]:
			kit_stone_ball(u, -0.45, g + A32_EAVE, 0.55, A32_PIER)
	# The canopy, the shops and the milk bar's terrace under it.
	if west:
		_kbox(0.0, w, 0.0, 2.7, g + 4.45, g + 4.75, AJ_CANOPY)
		_kquad(0.0, w, g + 4.4, g + 4.8, 2.75, A32_CREAM)
		kit_shop_band(0.5, w - 0.5, g + 0.4, g + 3.5, bw, PAL_GLASS_DARK, 0.5)
		_kbox(0.8, 13.0, 0.0, 0.25, g + 3.55, g + 4.2, Color("#f0ece0"))
		_aj_sign("CHEMIA", 7.0, g + 3.6, 0.5, Color("#1f4fa8"))
		_kquad(14.2, 17.2, g - 0.1, g + 4.1, 0.08, Color("#2a2523"))   # the passage to the yard
		_kbox(18.4, w - 0.6, 0.0, 0.25, g + 3.55, g + 4.2, Color("#2b2f38"))
		_aj_sign("BAR MLECZNY", 23.6, g + 3.6, 0.55, Color("#4aa3ff"))
	else:
		_kbox(0.0, w, 0.0, 2.7, g + 4.45, g + 4.75, AJ_CANOPY)
		_kquad(0.0, w, g + 4.4, g + 4.8, 2.75, A32_CREAM)
		kit_shop_band(0.5, 17.5, g + 0.4, g + 3.7, bw, PAL_GLASS_DARK, 0.5)
		kit_casements(cols.slice(6), [g + 1.2], 2.4, 0.75, PAL_DARK_STEEL, AJ_GLASS, Bars.CROSS)
		_aj_sign("PIEROGI", 5.4, g + 3.75, 0.5, Color("#69e06a"))
		kit_joints(18.0, w - 0.1, g + 0.5, g + 4.6, 40.0, 0.7, A32_CREAM)


# --- Al. Jerozolimskie 21 to 33, the south row up to Krucza ------------------------------------------

## The avenue's south houses, west to east, in the order of the site's rings: the street front's west and east ends, bays (W a
## window, B a balcony), the wall, the shop floor, the yard's plaster, the kind.
const A21_HOUSES := [
	[Vector2(-701.0, 438.6), Vector2(-695.1, 436.4), "WW", "#8b7f70", "#3a3838", "#d6c6a4", "stone"],
	[Vector2(-695.0, 436.2), Vector2(-667.8, 426.9), "WWWWWWWWW", "#cdc0a6", "#3a3838", "#d9cfba", "panels"],
	[Vector2(-667.8, 426.7), Vector2(-636.9, 416.0), "WWBWBWBWW", "#d9ceb2", "#4a4643", "#d9cfba", "eave"],
	[Vector2(-636.9, 416.0), Vector2(-611.8, 407.0), "WWWWWWWWWWW", "#dccfb0", "#d8c9a6", "#ece7da", "palace"],
	[Vector2(-611.8, 407.0), Vector2(-579.6, 395.9), "WBWBWBWWW", "#dfd3ad", "#46444a", "#d9cfba", "eave"],
	[Vector2(-579.6, 395.9), Vector2(-545.9, 385.1), "WBWBWBWWW", "#e4e2da", "#46444a", "#d9ccb0", "eave"],
	[Vector2(-546.2, 384.2), Vector2(-528.5, 378.2), "WWWWW", "#9d8f7b", "#8f8471", "#d9ccb0", "stone"],
]
const A21_FOOT := 7.0       # the avenue shops still span the full base
const A21_KRUCZA_SHOP_TOP := 4.75
const A21_KRUCZA_STONE := Color("#8f8471")
const A21_FLOORS := 4
const A21_FLOOR := 3.6
const A21_EAVE := 21.9
const A21_TOP := 26.4
const A21_SHOPS := [
	[],
	[[3.0, 10.0, "#b3262a", "PĄCZEK", "#ffffff", ""], [18.0, 26.0, "#232323", "KAWA", "#fff2dc", ""]],
	[[12.0, 20.0, "#232a52", "", "#ffffff", ""], [22.0, 30.0, "#26221f", "ZEGARY", "#f1d9a0", ""]],
	[[1.0, 10.0, "#e9f3f1", "KREDYCIK", "#1f7f78", ""]],
	[[2.0, 13.0, "#3e2a5c", "MASAŻ", "#ffe9b8", ""], [20.0, 30.0, "#eceae2", "", "#33383c", ""]],
	[[3.0, 14.0, "#26221f", "CYGARA", "#e8c07a", ""], [22.0, 33.0, "#26221f", "BUŁA", "#f4f0e8", "#e9e4d6"]],
	[[0.6, 13.5, "#2f8f55", "APTEKA", "#ffffff", ""]],
]


func _find_aleje21_33() -> void:
	_aj_site("aleje21_33", [4604, 171, 111, 172, 112, 174, 4605, 173], ["b4604", "b171", "b111", "b172", "b112", "b174", "b173"])


func _build_aleje21_33(site: Dictionary) -> void:
	var rings: Array[PackedVector2Array] = site["rings"]
	var north := -AJ_SOUTH
	var none := Color(0, 0, 0, 0)
	_mode = M_STONE
	kit_night("flats_warm")
	for k in A21_HOUSES.size():
		var h: Array = A21_HOUSES[k]
		var ring := kit_ccw(rings[k])
		var g := _ground_under(ring)
		_g = g
		var wall := Color(str(h[3]))
		var kind := str(h[6])
		_prism(ring, g + A21_FOOT, g + A21_EAVE, wall, wall.darkened(0.2), M_STONE, M_STONE)
		var back: Array = [north, -AJ_WEST] if k == 6 else [north]
		var attic := _aj_setback(ring, back, 1.5 if kind != "stone" or k == 0 else 0.05)
		_prism(attic, g + A21_EAVE, g + A21_TOP, wall.lightened(0.06), AJ_ROOF, M_STONE, M_STONE)
		_collide(ring)
		var out_n := (Vector2(h[1]) - Vector2(h[0])).orthogonal().normalized()
		out_n = out_n if out_n.dot(north) > 0.0 else -out_n
		var step := out_n * (_aj_bulge(ring, h[0], h[1], out_n) + 0.01)
		var front := h.duplicate()
		front[0] = Vector2(h[0]) + step
		front[1] = Vector2(h[1]) + step
		var fw := kit_front_out(front[0], front[1], north)
		var set_back := 0.0 if kind == "stone" and k != 0 else 1.45
		var base_stone := Color(str(h[4]))
		if k == 6:
			# This box closes the avenue side of the corner. Its ring opens onto Krucza below.
			_kbox(0.0, fw, -1.4, 0.0, g - 0.4, g + A21_FOOT, base_stone)
		else:
			# The avenue's stone skin and its backing share one perimeter, without buried walls.
			var skin := kit_ccw(_lrect(Rect2(0.0, -1.4, fw, 1.4)))
			# Keep mapped faces that already take precedence over the skin in the wall overlap check.
			for i in ring.size():
				var a := ring[i]
				var b := ring[(i + 1) % ring.size()]
				var out := _out(ring, a, b)
				if out.dot(_b) > 0.9995 and absf(_local(a).y) <= 0.03 and absf(_local(b).y) <= 0.03:
					_wall(a, b, g - 0.4, g + A21_FOOT, out, base_stone)
			for outline: PackedVector2Array in Geometry2D.merge_polygons(ring, skin):
				if not Geometry2D.is_polygon_clockwise(outline):
					_prism(_simplify(outline, 0.02), g - 0.4, g + A21_FOOT, base_stone, none, M_STONE)
			_cap(skin, g + A21_FOOT, base_stone.darkened(0.1))
		_kbox(0.0, fw, -1.4, 0.0, g + A21_FOOT, g + A21_EAVE, wall)
		_kbox(0.0, fw, -3.0, -set_back, g + A21_EAVE, g + A21_TOP, wall.lightened(0.06))
		_a21_street(front, A21_SHOPS[k], g, k)
		# The yard side is plaster of its own colour, over the whole height.
		var rows: Array = []
		for r in 8:
			rows.append(g + 1.7 + r * 3.05)
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var out := _out(ring, a, b)
			if out.dot(north) > 0.6 or absf(out.dot(AJ_WEST)) > 0.8 and a.distance_to(b) > 6.0:
				continue
			_mode = M_STONE
			_wall(a + out * 0.04, b + out * 0.04, g, g + A21_TOP, out, Color(str(h[5])))
			if a.distance_to(b) > 2.2:
				_aj_yard(a + out * 0.04, b + out * 0.04, out, rows, 3.0, Color("#5e5b57") if k != 3 else none, 3)
	_a21_gable(rings[0])
	_a21_krucza(kit_ccw(rings[6]), kit_ccw(rings[7]))


func _a21_street(h: Array, shops: Array, g: float, k: int) -> void:
	var north := -AJ_SOUTH
	var w := kit_front_out(h[0], h[1], north)
	var bays := str(h[2]).reverse()   # seen from the street the east end is on the left
	var kind := str(h[6])
	var wall := Color(str(h[3]))
	var n := bays.length()
	var bw := w / n
	var cols := _spread(0.0, w, n)
	var sills: Array = []
	for r in A21_FLOORS:
		sills.append(g + A21_FOOT + 0.9 + r * A21_FLOOR)
	if kind == "palace":
		_a21_palace(w, g, cols, wall)
	else:
		if kind == "panels":   # the middle third in darker stone plates, as re-clad
			_kquad(w / 3.0, w * 2.0 / 3.0, g + A21_FOOT, g + A21_EAVE, 0.025, Color("#b3a288"))
			kit_face(0.03)
		kit_joints(0.0, w, g + A21_FOOT + 0.6, g + A21_FOOT + 0.6 + A21_FLOORS * A21_FLOOR, 60.0, A21_FLOOR * 0.5, wall)   # a line under every sill
		var windows: Array = []
		for c in n:
			if bays[c] == "B":
				kit_casements([cols[c]], sills, 1.9, 1.05, AJ_FRAME, AJ_GLASS, Bars.THIRDS, false)
				for r in A21_FLOORS:
					if r > 0:
						kit_balcony_run(float(cols[c]) - 1.35, float(cols[c]) + 1.35, float(sills[r]) - 0.55, Rail.SOLID, Color("#b9beba"), wall.darkened(0.15), 0.95, wall)
			else:
				windows.append(cols[c])
		kit_casements(windows, sills, 1.6, 0.78, AJ_FRAME, AJ_GLASS, Bars.MULLION)
	var stone := kind == "stone" and k == 6
	kit_face(0.0 if stone else -1.45)
	kit_casements(cols, [g + A21_EAVE + 1.1], 1.6, 0.72, AJ_FRAME, AJ_GLASS, Bars.MULLION, false)
	kit_face(0.0)
	if not stone:
		_aj_rail(0.1, w - 0.1, g + A21_EAVE + 0.05)
		# The row of small windows right under the thin eave, a dashed line from above.
		kit_face(-1.45)
		kit_panes(_spread(0.4, w - 0.4, roundi(w / 1.35)), [g + A21_TOP - 1.35], 0.55, 0.8, AJ_GLASS)
		kit_face(0.0)
	else:
		_aj_rail(0.4, w - 0.4, g + A21_EAVE + 0.6, 0.16)
	kit_ledge(0.0, w, g + A21_EAVE - 0.3, 0.32, Color("#8a4a3a") if kind == "eave" and k == 2 else wall.lightened(0.2), 0.4)
	# The thin eave over the attic.
	_kbox(0.0, w, -1.6, -0.6, g + A21_TOP - 0.15, g + A21_TOP + 0.1, Color("#8a4a3a") if k == 2 else Color("#dedad0"))
	_aj_shops(0.0, w, g, A21_FOOT, bw * 1.1, shops)
	kit_ledge(0.0, w, g + A21_FOOT - 0.12, 0.25, Color("#8a4a3a") if k == 2 else Color("#dedad0"), 0.5)
	_aj_roof_row(w, 12.0, g + A21_TOP, 210 + k)


## No. 27, the one old front in the row: three tall floors, the upper one under arches, up to a dentilled
## cornice in the neighbours' eave line. Bays 2 + 3 + 1 + 3 + 2: flat piers beside the outer pairs, two
## round columns and a bay on brackets in the middle. Two low attic rows are the row's own.
func _a21_palace(w: float, g: float, cols: Array, wall: Color) -> void:
	var white := Color("#efe8d8")
	var hw := 0.6
	kit_casements(cols, [g + 7.9], 1.9, hw, AJ_FRAME, AJ_GLASS, Bars.CROSS, true, white)
	kit_ledge(0.0, w, g + 11.2, 0.35, white, 0.3)
	kit_casements(cols, [g + 12.4], 2.3, hw, AJ_FRAME, AJ_GLASS, Bars.CROSS, true, white)
	for u: float in cols:
		kit_tenement_window(u, g + 16.9, 1.9, hw, AJ_FRAME, white, Head.ARCH, AJ_GLASS, Bars.CROSS)
	kit_ledge(0.0, w, g + 15.9, 0.18, white, 0.15)
	var bw := w / cols.size()
	for k: int in [5, 6]:
		kit_column(k * bw, 0.25, g + 11.55, g + 20.2, white, 0.36, Order.CORINTHIAN)
	for k: int in [0, 2, 9, 11]:
		var u := clampf(k * bw, 0.35, w - 0.35)
		_kbox(u - 0.3, u + 0.3, 0.0, 0.2, g + 11.55, g + 20.2, white)
	kit_canopy(cols[5], g + 11.5, 2.6, 1.0, white, wall)
	kit_ledge(0.0, w, g + 20.2, 0.5, white, 0.35)
	kit_cornice(0.0, w, g + 21.1, white, 0.45, 0.85)


## The blind west gable over the Rotunda's square: a painted wall, as there always is one.
func _a21_gable(raw: PackedVector2Array) -> void:
	var a := Vector2(-703.4, 440.4)
	var b := Vector2(-695.6, 463.0)
	var w := kit_front_out(a, b, AJ_WEST)
	var g := _ground_under(raw)
	_kquad(0.2, w - 0.2, g + 5.2, g + A21_TOP - 0.3, 0.05, Color("#e9e2d2"))
	_kquad(2.0, w - 2.0, g + 7.0, g + A21_TOP - 1.4, 0.09, Color("#2d6f8f"))
	_kquad(2.0, w - 2.0, g + 7.0, g + 11.6, 0.11, Color("#e8b04a"))
	var sun := _w(w * 0.68, 0.12)
	_disc(Vector3(sun.x, g + 18.6, sun.y), Vector3(_b.x, 0.0, _b.y), 2.6, 16, Color("#f3d667"))
	# The Palace of Culture as the mural's figure.
	for s: Array in [[3.4, 7.0, 12.4], [2.2, 12.4, 15.6], [1.2, 15.6, 18.4], [0.35, 18.4, 22.0]]:
		_kquad(w * 0.36 - float(s[0]), w * 0.36 + float(s[0]), g + float(s[1]) + 1.2, g + float(s[2]) + 1.2, 0.15, Color("#f2ead6"))
	kit_face(0.18)
	kit_letters("DA SIĘ LUBIĆ", w * 0.5, g + 8.6, 1.5, Color("#7a2f2a"), M_STONE, true)
	kit_face(0.0)


## The corner's Krucza side and the wing behind it.
func _a21_krucza(corner: PackedVector2Array, wing: PackedVector2Array) -> void:
	var east := -AJ_WEST
	var g := _ground_under(corner)
	_g = g
	var wall := Color("#9d8f7b")
	var none := Color(0, 0, 0, 0)
	_prism(wing, g + A21_FOOT, g + 23.0, Color("#b7a88c"), AJ_ROOF, M_STONE, M_STONE)
	_collide(wing)
	var sills: Array = []
	for r in A21_FLOORS:
		sills.append(g + A21_FOOT + 0.9 + r * A21_FLOOR)
	for f: Array in [[Vector2(-528.5, 378.2), Vector2(-519.0, 408.1), 9], [Vector2(-518.0, 410.9), Vector2(-511.4, 431.6), 6]]:
		var on_corner := int(f[2]) == 9
		var ring := corner if on_corner else wing
		var out_n := (Vector2(f[1]) - Vector2(f[0])).orthogonal().normalized()
		out_n = out_n if out_n.dot(east) > 0.0 else -out_n
		var step := out_n * (_aj_bulge(ring, f[0], f[1], out_n) + 0.01)
		var w := kit_front_out(Vector2(f[0]) + step, Vector2(f[1]) + step, east)
		var north_at_zero := _w(0.0, 0.0).distance_squared_to(f[0]) < _w(0.0, 0.0).distance_squared_to(f[1])
		var top := g + (A21_TOP if on_corner else 23.0)
		_a21_krucza_base(ring, w, g)
		_kbox(0.0, w, -1.4, 0.0, g + A21_FOOT, top, wall if on_corner else Color("#b7a88c"))
		var cols := _spread(0.4, w - 0.4, int(f[2]))
		kit_casements(cols, sills, 1.65, 0.8, AJ_FRAME, AJ_GLASS, Bars.MULLION)
		_a21_krucza_shops(w, on_corner, north_at_zero)
		kit_panes(cols, [g + 5.25], 1.6, 1.2, AJ_GLASS)
		kit_ledge(0.0, w, g + A21_FOOT - 0.12, 0.25, wall.lightened(0.3), 0.3)
		if on_corner:
			kit_casements(cols, [g + A21_EAVE + 1.1], 1.6, 0.72, AJ_FRAME, AJ_GLASS, Bars.MULLION, false)
			var first: float = cols[0] if north_at_zero else cols[-1]
			for y: float in [sills[0], sills[1], sills[2], sills[3]]:
				kit_balcony_run(first - 1.25, first + 1.25, y - 0.6, Rail.IRON, AJ_IRON, wall.lightened(0.2), 0.9)
		_aj_roof_row(w, 11.0, top, 300)
	var rows: Array = []
	for r in 7:
		rows.append(g + 1.7 + r * 3.05)
	_aj_yards(wing, east, rows, 3.3)


## The ground row supplies the front wall. Close the short returns and the stone above the row.
func _a21_krucza_base(ring: PackedVector2Array, w: float, g: float) -> void:
	var shop_top := g + A21_KRUCZA_SHOP_TOP
	var foot := g + A21_FOOT
	_mode = M_STONE
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var p := _local(a)
		var q := _local(b)
		if minf(p.x, q.x) >= -0.10 and maxf(p.x, q.x) <= w + 0.10 and minf(p.y, q.y) > -0.9:
			continue
		_wall(a, b, g - 0.4, foot, _out(ring, a, b), A21_KRUCZA_STONE)
	_wall(_w(0.0, -1.4), _w(0.0, 0.0), g - 0.4, foot, -_a, A21_KRUCZA_STONE)
	_wall(_w(w, 0.0), _w(w, -1.4), g - 0.4, foot, _a, A21_KRUCZA_STONE)
	kit_wall(0.0, w, shop_top, foot, A21_KRUCZA_STONE, 0.0)


## Shop centres are measured from the north end of each Krucza face, starting at the avenue.
func _a21_krucza_shops(w: float, on_corner: bool, north_at_zero: bool) -> void:
	var units: Array[Dictionary]
	var names: Array
	if on_corner:
		units = [
			{"at": 3.10, "w": 3.20, "k": "shop", "trade": "apteka", "transom": false, "paint": "#1f6b46"},
			{"at": 7.00, "w": 3.30, "k": "shop", "paint": "#7a2a32"},
			{"at": 10.90, "w": 3.20, "k": "shop", "trade": "szewc", "transom": false, "paint": "#e2b33c"},
			{"at": 14.35, "w": 2.40, "k": "door", "glazed": true, "paint": "#614133"},
			{"at": 17.83, "w": 3.25, "k": "shop", "paint": "#254b36"},
			{"at": 21.77, "w": 3.30, "k": "shop", "dark": true, "paint": "#254b36"},
		]
		names = [
			["ZIELARNIA", 3.10, 3.10, "#fff0cd", "#1f6b46"],
			["GUZIK", 7.00, 2.50, "#fff0cd", "#7a2a32"],
			["KLUCZE", 10.90, 2.85, "#191713", "#e2b33c"],
			["OGÓREK", 19.80, 3.10, "#fff0cd", "#254b36"],
		]
	else:
		units = [
			{"at": 2.55, "w": 3.60, "k": "shop", "trade": "foto", "transom": false, "paint": "#28435e"},
			{"at": 6.90, "w": 3.60, "k": "shop", "trade": "kwiaty", "transom": false, "paint": "#315e40"},
			{"at": 11.25, "w": 3.60, "k": "shop", "paint": "#435f88"},
			{"at": 15.225, "w": 2.85, "k": "door", "glazed": true, "paint": "#664738"},
		]
		names = [
			["KSERO", 2.55, 2.50, "#fff0cd", "#28435e"],
			["PRALNIA", 11.25, 3.20, "#28435e", "#fffdf6"],
		]
	if not north_at_zero:
		for unit in units:
			unit.at = w - float(unit.at)
	var florist := 6.90 if north_at_zero else w - 6.90
	var details := {} if on_corner else {
		"awnings": [{"span": [florist - 1.94, florist + 1.94], "color": "#315e40", "short": true}],
	}
	_aj_shop_row(0.0, w, units, A21_KRUCZA_STONE, _g + A21_KRUCZA_SHOP_TOP, 301 if on_corner else 302, details)
	for name: Array in names:
		var u := float(name[1]) if north_at_zero else w - float(name[1])
		var half := float(name[2]) * 0.5
		_kquad(u - half, u + half, _g + 3.92, _g + 4.61, 0.042, Color(name[4]))
		AJ_GROUND_KIT.on(self)._gf_word(name[0], u, _g + 4.245, 0.046, name[2], 0.45, Color(name[3]))
	if on_corner:
		var bar := 19.80 if north_at_zero else w - 19.80
		kit_cafe_awning(bar, _g + 3.90, 6.0, Color("#254b36"))


# --- Al. Jerozolimskie 11/19, the long block with the studios on the roof ------------------------------

const A11_WALL := Color("#cbb98f")
const A11_LINE := Color("#efe6cb")
const A11_YARD := Color("#e3d6b4")
const A11_FOOT := 7.0
const A11_TOP := 26.6
## Bays from the west end (Krucza) to the east: W a window, B a balcony in a stack of three.
const A11_BAYS := "WWBBBWWBBBWWWWWBBBWWBBBWW"


## The avenue block alone: its wings on Krucza and Bracka (map houses 434 and 436) are the street set nowogrodzka's.
func _find_aleje11_19() -> void:
	_aj_site("aleje11_19", [433], ["30241325"])


func _build_aleje11_19(site: Dictionary) -> void:
	var rings: Array[PackedVector2Array] = site["rings"]
	var north := -AJ_SOUTH
	var none := Color(0, 0, 0, 0)
	var main := kit_ccw(rings[0])
	var g := _ground_under(main)
	_g = g
	kit_night("flats_warm")
	var end := PackedVector2Array([Vector2(-496.2, 371.3), Vector2(-492.2, 382.8)])
	for i in main.size():
		var a := main[i]
		var b := main[(i + 1) % main.size()]
		if Geometry2D.get_closest_point_to_segment((a + b) * 0.5, end[0], end[1]).distance_to((a + b) * 0.5) > 0.05:
			_mode = M_STONE
			_wall(a, b, g - 0.4, g + A11_FOOT, _out(main, a, b), Color("#a89c84"))
	_a11_krucza(end, g)
	_prism(main, g + A11_FOOT, g + A11_TOP, A11_YARD, AJ_ROOF, M_STONE, M_STONE)
	_collide(main)
	var w := kit_front_out(Vector2(-496.1, 369.2), Vector2(-394.8, 335.0), north)
	var bays := A11_BAYS.reverse()
	var n := bays.length()
	# The two posters take the ends: the bays stand between them.
	var u0 := 9.0
	var u1 := w - 7.4
	var bw := (u1 - u0) / n
	var sills: Array = []
	for r in 5:
		sills.append(g + 7.9 + r * 3.2)
	# The mapped front steps in and out by a metre: one plane before its foremost line (0.36 m) carries the front.
	_kbox(0.0, w, -1.6, 0.4, g + A11_FOOT, g + A11_TOP, A11_WALL)
	_collide(PackedVector2Array([_w(0.0, 0.4), _w(w, 0.4)]), false)  # the drawn plane: the map's outline steps back behind it
	kit_face(0.4)
	var windows: Array = []
	for c in n:
		var u := u0 + (c + 0.5) * bw
		if bays[c] == "B":
			kit_casements([u], sills, 1.9, 0.95, AJ_FRAME, AJ_GLASS, Bars.THIRDS, false)
			for r in range(1, 5):
				kit_balcony_run(u - 1.3, u + 1.3, float(sills[r]) - 0.45, Rail.SOLID, Color("#eee4c6"), A11_LINE, 1.1)
			kit_casements([u], [g + 23.5], 1.9, 0.4, AJ_FRAME, AJ_GLASS, Bars.TEE, false)   # the blank top storey: only a narrow door over each axis
		else:
			windows.append(u)
	kit_casements(windows, sills, 1.6, 0.75, AJ_FRAME, AJ_GLASS, Bars.MULLION, false)
	for r in range(1, 6):
		_kquad(0.0, w, g + 7.3 + r * 3.2, g + 7.45 + r * 3.2, 0.43, A11_LINE)
	kit_face(0.0)
	_kbox(0.0, w, -1.2, 0.65, g + A11_TOP - 0.1, g + A11_TOP + 0.25, A11_LINE)
	_a11_studios(w, u0, bw, bays, g)
	_a11_shops(w, g)
	_a11_posters(w, g)
	_aj_roof_row(w, 14.0, g + A11_TOP, 11, Color("#c9bfa6"))
	_a11_yard(g)


## The short end on Krucza, beside the crossing: two shops and a door under three plain window axes.
func _a11_krucza(end: PackedVector2Array, g: float) -> void:
	var w := kit_front_out(end[0], end[1], AJ_WEST)
	_aj_shop_row(0.0, w, [
		{"at": 2.45, "w": 3.3, "k": "shop", "trade": "kwiaty", "transom": false, "paint": "#315e40"},
		{"at": 6.09, "w": 2.2, "k": "door", "glazed": true, "paint": "#614133"},
		{"at": 9.72, "w": 3.3, "k": "shop", "paint": "#28435e"},
	], Color("#a89c84"), g + 4.75, 303)
	kit_wall(0.0, w, g + 4.75, g + A11_FOOT, Color("#a89c84"), 0.0)
	_aj_shop_name("BUKIET", 2.45, 3.1, g + 4.0, Color("#fff0cd"), Color("#315e40"))
	_aj_shop_name("BILETY", 9.72, 3.1, g + 4.0, Color("#fff0cd"), Color("#28435e"))
	kit_ledge(0.0, w, g + A11_FOOT - 0.12, 0.25, A11_LINE, 0.3)
	var sills: Array = []
	for r in 5:
		sills.append(g + 7.9 + r * 3.2)
	kit_casements(_spread(0.4, w - 0.4, 3), sills, 1.6, 0.75, AJ_FRAME, AJ_GLASS, Bars.MULLION, false)


## The glazed studios on the roof: one over every stack of balconies, three gridded windows each, and one
## over the middle bays, further back.
func _a11_studios(w: float, u0: float, bw: float, bays: String, g: float) -> void:
	var studios: Array[Vector3] = []   # from, to, front line
	for c in bays.length():
		if bays[c] == "B" and (c == 0 or bays[c - 1] != "B"):
			studios.append(Vector3(u0 + c * bw - 0.4, u0 + (c + 3) * bw + 0.4, -2.5))
	studios.append(Vector3(u0 + 10.3 * bw, u0 + 14.7 * bw, -5.0))
	for s in studios:
		_prism(kit_ccw(_lrect(Rect2(s.x, -11.5, s.y - s.x, 11.5 + s.z))), g + A11_TOP, g + A11_TOP + 3.0, A11_WALL, AJ_ROOF.lightened(0.06), M_STONE, M_STONE)
		_kbox(s.x - 0.25, s.y + 0.25, s.z - 0.3, s.z + 0.4, g + A11_TOP + 2.9, g + A11_TOP + 3.15, A11_LINE)
		kit_face(s.z)
		kit_casements(_spread(s.x + 0.2, s.y - 0.2, 3), [g + A11_TOP + 0.5], 2.1, 1.5, AJ_FRAME, AJ_GLASS, Bars.GRID, false)
		kit_face(0.0)
		var south := kit_front_out(_w(s.x, -11.5), _w(s.y, -11.5), AJ_SOUTH)
		kit_panes(_spread(0.3, south - 0.3, 3), [g + A11_TOP + 0.8], 1.5, 1.4, AJ_GLASS)
		kit_front_out(Vector2(-496.1, 369.2), Vector2(-394.8, 335.0), -AJ_SOUTH)


## The shops behind their piers under the long white canopy: the drugstore of chain_stores.json, the
## chicken place under its red awning, and the rest dark glass.
func _a11_shops(w: float, g: float) -> void:
	_kbox(-0.4, w + 0.4, 0.0, 3.4, g + A11_FOOT - 0.55, g + A11_FOOT - 0.1, Color("#ebe7dc"))
	kit_face(0.4)
	_kbox(0.0, w, -1.6, 0.4, g - 0.4, g + A11_FOOT, Color("#a89c84"))
	kit_shop_band(1.0, w - 7.0, g + 0.3, g + 3.6, 3.4, PAL_GLASS_DARK, 0.5)
	for u: float in _spread(1.5, w - 7.5, 16):
		kit_panes([u], [g + 5.0], 1.7, 0.7, PAL_GLASS_DARK)
	kit_face(0.0)
	_kbox(w - 26.0, w - 9.5, 0.0, 0.7, g + 3.6, g + 4.5, Color("#c22a28"))
	_aj_awning(w - 26.0, w - 9.5, g + 3.7, 2.4, Color("#c22a28"))
	_kbox(w - 21.5, w - 13.0, 0.0, 0.75, g + 4.7, g + 6.2, Color("#c22a28"))
	_aj_sign("KURAK", w - 17.2, g + 4.95, 1.0, Color("#ffffff"), 0.85)
	_kbox(24.0, 33.0, 0.0, 0.7, g + 3.7, g + 4.6, Color("#7d2a55"))
	_kbox(4.0, 14.0, 0.0, 0.7, g + 3.7, g + 4.6, Color("#e8e4da"))
	_kbox(w - 6.6, w, 0.0, 0.5, g, g + 6.4, Color("#b9ad96"))
	_aj_sign("DELIKATESY", w - 3.3, g + 3.9, 0.5, Color("#f2efe6"), 0.6)


## The two wall-high posters: a parody of the jeans on the east end and one of the station's on the west.
func _a11_posters(w: float, g: float) -> void:
	_kbox(0.6, 8.6, 0.0, 0.85, g + A11_FOOT + 0.4, g + A11_TOP + 1.0, Color("#dedede"))
	_kquad(0.9, 8.3, g + A11_FOOT + 0.7, g + A11_TOP + 0.7, 0.88, Color("#9a9c9f"))
	_kquad(2.4, 6.8, g + A11_FOOT + 0.7, g + 17.5, 0.91, Color("#e6e6e4"))
	_kquad(2.9, 6.3, g + 18.6, g + 24.6, 0.91, Color("#f3f3f1"))
	_kquad(2.6, 6.6, g + 17.5, g + 18.6, 0.91, Color("#c79f86"))
	_kquad(4.5, 4.7, g + A11_FOOT + 0.7, g + 14.0, 0.945, Color("#a9aaac"))
	kit_face(0.945)
	kit_letters("ZGADNIJ", 4.6, g + 13.6, 1.05, Color("#c8322e"), M_STONE, true)
	_kbox(w - 6.9, w - 0.5, 0.0, 0.85, g + A11_FOOT + 0.4, g + A11_TOP + 1.0, Color("#e9e6de"))
	_kquad(w - 6.6, w - 0.8, g + A11_FOOT + 0.7, g + A11_TOP - 3.6, 0.88, Color("#2f6db0"))
	_kquad(w - 5.2, w - 2.2, g + A11_FOOT + 1.5, g + 13.6, 0.91, Color("#d9a441"))
	_kquad(w - 5.5, w - 1.9, g + 13.6, g + 14.5, 0.91, Color("#6fae4a"))
	_kquad(w - 5.3, w - 2.1, g + 14.5, g + 15.4, 0.91, Color("#8a4a2f"))
	kit_letters("KEBAB", w - 3.7, g + 19.6, 1.1, Color("#ffd24a"), M_STONE, true)
	kit_letters("O 4 RANO", w - 3.7, g + 17.6, 0.72, Color("#ffd24a"), M_STONE, true)
	kit_letters("87,3 FM", w - 3.7, g + A11_TOP - 2.5, 1.0, Color("#33383c"), M_STONE, true)
	kit_face(0.0)


func _a11_yard(g: float) -> void:
	var rows: Array = [g + 1.8]
	for r in 7:
		rows.append(g + 4.9 + r * 3.05)
	_aj_yard(Vector2(-482.9, 379.9), Vector2(-399.6, 351.9), AJ_SOUTH, rows, 3.0)
	var w := kit_front_out(Vector2(-495.5, 371.0), Vector2(-492.2, 382.8), AJ_WEST)
	kit_casements(_spread(0.5, w - 0.5, 3), rows.slice(2), 1.6, 0.75, AJ_FRAME, AJ_GLASS, Bars.MULLION)
