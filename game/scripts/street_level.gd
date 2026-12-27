extends RefCounted
## Street level for a camera behind the car (the street race pilot, F 2026-12-23): real houses along a race
## course, drawn whole from street photos, so that whoever walked the street yesterday knows it. One record for
## each house (data/street_level/ID.json): its wall, floors and windows, and its ground floor as a row of units
## in the order they really stand (shop, door, window, gate, garage, arcade), with its real signs. The shops are
## the kinds that are there, under names of our own. Big simple shapes, nothing smaller than a hand.
##
## For the race's camera alone: from above the fronts along a street are edge-on or behind the roofs, so a simpler
## level for that view was tried and taken out. Into the caller's SurfaceTool in the models' material: no material,
## light or draw call of its own, nothing per frame.
##
## The house stands in front of the wall the city draws there: THICK is how far.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const Parts := preload("res://scripts/street_parts.gd")

const DIR := "res://data/street_level/"
## The front wall's face off the city's wall, and how deep its panes lie in it (m).
const THICK := 0.5
const PANE := 0.14
const BASE_OUT := 0.07
## A parked car's wheels off its middle (m), and how far it stands over the ground's height: the road is drawn that much higher.
const WHEELS := Vector2(0.75, 1.3)
const PARKED_UP := 0.05
const WARM := Color("#e6cf9c")
const GLASS := Color("#3f5263")
const DARK := Color("#17181c")
const IRON := Color("#26282c")
const STONE := Color("#aaa69c")


## The record of course `id`; a street drawn stretch by stretch keeps each stretch in a file of its own
## (`include`: names under DIR), its lists put after the record's.
static func read(id: String) -> Dictionary:
	var got := _file(id)
	for part: String in got.get("include", []):
		var more := _file(part)
		for key: String in ["houses", "stands", "loose", "overhangs", "open", "parked"]:
			if more.has(key):
				got[key] = (got.get(key, []) as Array) + (more[key] as Array)
	return got


static func _file(id: String) -> Dictionary:
	var path := DIR + id + ".json"
	var got: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	return got if got is Dictionary else {}


## The house `row` of the data into `st`, its foot at `ground` (map x, z -> m).
static func add_house(st: SurfaceTool, row: Dictionary, ground: Callable) -> void:
	var from := Vector2(row["from"][0], row["from"][1])
	var to := Vector2(row["to"][0], row["to"][1])
	var right := (to - from).normalized()
	# Seen from the street the wall runs to the right: out of it is right x down.
	var out := Vector2(-right.y, right.x)
	var long := from.distance_to(to)
	var y := INF
	for k in 5:
		var p := from.lerp(to, k / 4.0) + out * 0.8
		y = minf(y, float(ground.call(p.x, p.y)))
	var origin := Vector3(from.x, y, from.y)
	# x from the left end of the wall, z out of it.
	var xf := Transform3D(Basis(Vector3(right.x, 0, right.y), Vector3.UP, Vector3(out.x, 0, out.y)), origin)
	if str(row.get("hero", "")) == "koszyki":
		Parts.koszyki_gate(st, xf, row)
		for s: Dictionary in row.get("signs", []):
			_sign(st, xf, s, 1.0)
		return
	var units: Array = row["ground"]
	var sum := 0.0
	for u: Dictionary in units:
		sum += float(u["w"])
	var share := long / sum
	var x := 0.0
	for u: Dictionary in units:
		var w := float(u["w"]) * share
		_unit(st, xf * Transform3D(Basis.IDENTITY, Vector3(x + w * 0.5, 0, 0)), w, u, row)
		x += w
	if row.has("rustic_bands"):
		# Stone courses the whole length of the wall between these heights, over the windows and under them.
		for band: Array in row["rustic_bands"]:
			Parts.courses(st, xf, 0.0, long, float(band[0]), float(band[1]), Color(str(row["rustic"])), float(band[2]))
	if row.has("zones"):
		_zones(st, xf, long, row)
	elif row.has("floors"):
		_floors(st, xf, long, row)
	var top := float(row["h"])
	var trim := Color(str(row.get("trim", row["wall"])))
	if row.has("quoins"):
		Parts.quoins(st, xf, long, float(row["gf"]) if not bool(row.get("quoins_down", false)) else 0.0, top, Color(str(row["quoins"])))
	if row.has("cornice"):
		Parts.cornice(st, xf, long, top + 0.1, trim, float(row["cornice"]))
	if row.has("roof"):
		var roof: Dictionary = row["roof"]
		Parts.mansard(st, xf, long, top + 0.05, float(roof["h"]), Color(str(roof["paint"])), int(roof.get("dormers", 0)), Color("#eceae4"))
	Parts.extras(st, xf, long, row)
	for s: Dictionary in row.get("signs", []):
		_sign(st, xf, s, share)
	for e: Dictionary in row.get("extras", []):
		Parts.extra(st, xf, e, share)


## What stands out over the pavement for the whole width of a house's upper floors (bays, a balcony along each
## floor): [metres out of its line, from this height, to that one]. A single balcony is no wall to the lens.
static func juts(row: Dictionary) -> Array[Vector3]:
	var found: Array[Vector3] = []
	if row.has("slabs") or row.has("bays"):
		found.append(Vector3(THICK + 0.9, float(row["gf"]), float(row["h"])))
	var y := float(row["gf"])
	for z: Dictionary in row.get("zones", []):
		var top := y + int(z["n"]) * float(z.get("storey", 3.3))
		if str(z.get("look", "")) in ["long", "loggias"]:
			found.append(Vector3(THICK + float(z.get("deep", 0.9)), y, top))
		elif z.has("slabs") or z.has("bays"):
			found.append(Vector3(THICK + 0.9, y, top))
		y = top
	return found


## A solid block behind the wall from `from` to `to` (left to right, seen from the street): its face `off` m out of
## that line, from `low` to `high` m over the ground: [size, middle].
static func wall_block(from: Vector2, to: Vector2, off: float, low: float, high: float, ground: Callable) -> Array:
	var right := (to - from).normalized()
	var out := Vector2(-right.y, right.x)
	var mid := (from + to) * 0.5 + out * (off - 0.5)
	var y := float(ground.call(mid.x + out.x * 1.5, mid.y + out.y * 1.5))
	return [Vector3(from.distance_to(to), high - low, 1.0), Transform3D(Basis(Vector3(right.x, 0, right.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(mid.x, y + (low + high) * 0.5, mid.y))]


## One unit of the ground floor: the wall round its opening, and what is in it. `xf`: its middle, on the ground.
static func _unit(st: SurfaceTool, xf: Transform3D, w: float, u: Dictionary, row: Dictionary) -> void:
	var kind := str(u["k"])
	if kind == "open":
		# Nothing: the floors above stand on their columns (`posts`), the wall is a row of its own behind.
		return
	var wall := Color(str(u.get("wall", row["wall"])))
	var base := Color(str(row["base"]))
	var base_h := float(row.get("base_h", 1.0))
	var h := float(row["gf"])
	# The opening of each kind: width, foot, head (m).
	var size: Vector3 = {"win": Vector3(1.4, 1.45, 3.0), "shop": Vector3(w - 0.7, 0.45, 3.05), "door": Vector3(1.25, 0.0, 2.65),
			"gate": Vector3(w - 0.9, 0.0, 3.1), "garage": Vector3(w - 0.9, 0.0, 3.3), "arcade": Vector3(w - 0.8, 0.12, h - 0.35), "wall": Vector3.ZERO,
			"glass": Vector3(w - 0.12, 0.12, h - 0.75), "passage": Vector3(w - 0.7, 0.0, h - 0.7)}[kind]
	var ow := minf(float(u.get("open", size.x)), w - 0.2)
	var foot := float(u.get("foot", size.y))
	var head := float(u.get("head", size.z))
	# `level`: the stone foot keeps its own height under the windows instead of climbing to their sills.
	var level := bool(row.get("level", false))
	if ow <= 0.0:
		_box(st, xf, Vector3(0, h * 0.5 - 0.2, THICK * 0.5), Vector3(w, h + 0.4, THICK), wall)
		_box(st, xf, Vector3(0, base_h * 0.5 - 0.2, (THICK + BASE_OUT) * 0.5), Vector3(w, base_h + 0.4, THICK + BASE_OUT), base)
		if level and row.has("rustic"):
			Parts.courses(st, xf, -w * 0.5, w * 0.5, base_h, h, Color(str(row["rustic"])) if row["rustic"] is String else wall.darkened(0.22))
		return
	# The wall round it: two piers with their stone base, the head, the sill.
	var side := (w - ow) * 0.5
	var pier := Color(str(u.get("pier", "#" + wall.to_html(false))))
	for s: float in [-1.0, 1.0]:
		var cx := s * (w - side) * 0.5
		_box(st, xf, Vector3(cx, h * 0.5 - 0.2, THICK * 0.5), Vector3(side, h + 0.4, THICK), pier)
		if base_h > 0.0 and kind != "arcade":
			_box(st, xf, Vector3(cx, base_h * 0.5 - 0.2, (THICK + BASE_OUT) * 0.5), Vector3(side, base_h + 0.4, THICK + BASE_OUT), base)
	if h - head > 0.02:
		_box(st, xf, Vector3(0, (head + h) * 0.5, THICK * 0.5), Vector3(ow, h - head, THICK), wall)
	if level and foot > base_h:
		_box(st, xf, Vector3(0, foot * 0.5 - 0.2, THICK * 0.5), Vector3(ow, foot + 0.4, THICK), wall)
		_box(st, xf, Vector3(0, base_h * 0.5 - 0.2, (THICK + BASE_OUT) * 0.5), Vector3(ow, base_h + 0.4, THICK + BASE_OUT), base)
	elif foot > 0.0:
		_box(st, xf, Vector3(0, foot * 0.5 - 0.2, (THICK + BASE_OUT) * 0.5), Vector3(ow, foot + 0.4, THICK + BASE_OUT), base if base_h > 0.0 else wall)
	var spring := head
	if bool(u.get("arch", false)):
		# A round head as far as the wall over it has room, a flat bow on a wide opening.
		spring = head - minf(ow * 0.5, float(u.get("rise", 1.5)))
		Parts.arch(st, xf, ow, spring, head, Color(str(u.get("stone", "#" + wall.to_html(false)))))
	if row.has("rustic"):
		var joint := Color(str(row["rustic"])) if row["rustic"] is String else pier.darkened(0.22)
		for s: float in [-1.0, 1.0]:
			if side > 0.15:
				var mid_x := s * (w - side) * 0.5
				Parts.courses(st, xf, mid_x - side * 0.5, mid_x + side * 0.5, base_h, h, joint)
	var frame := Color(str(u.get("frame", "#eceae4")))
	var fill := _fill(kind, u)
	var mid := (foot + head) * 0.5
	var tall := head - foot
	if u.has("awning"):
		var cloth: Array = u["awning"] if u["awning"] is Array else ["#f1eee6"]
		Parts.awning(st, xf, ow + 0.4, head + 0.2, float(u.get("reach", 1.1)), cloth)
	if u.has("top"):
		Parts.head_piece(st, xf, str(u["top"]), ow, head, Color(str(row.get("trim", row["wall"]))))
	if spring < head and kind in ["win", "shop"]:
		Parts.fan(st, xf, ow, spring, head, frame)
	match kind:
		"win":
			_box(st, xf, Vector3(0, mid, PANE), Vector3(ow, tall, 0.06), fill)
			_cross(st, xf, ow, foot, head, frame)
			if u.has("poster"):
				_box(st, xf, Vector3(0, foot + tall * 0.4, PANE + 0.05), Vector3(ow * 0.8, tall * 0.62, 0.04), Color(str(u["poster"])))
				if u.has("face"):
					Parts.portrait(st, xf, ow, foot, tall, Color(str(u["face"])))
				else:
					_box(st, xf, Vector3(0, foot + tall * 0.42, PANE + 0.08), Vector3(ow * 0.4, tall * 0.28, 0.03), WARM)
		"shop", "arcade", "glass":
			Parts.shopfront(st, xf, ow, foot, head, fill, frame, str(u.get("goods", "")), float(u.get("pitch", 1.7)))
			if kind == "glass" and u.has("entry"):
				# The way in: a darker leaf with its long handle, its middle `entry` m from the unit's.
				var ex := float(u["entry"])
				_box(st, xf, Vector3(ex, 1.2, PANE + 0.14), Vector3(1.7, 2.35, 0.08), Color("#1d2125"))
				for s: float in [-0.42, 0.42]:
					_box(st, xf, Vector3(ex + s, 1.2, PANE + 0.19), Vector3(0.68, 2.1, 0.04), fill.darkened(0.15), Models.LIT_WINDOW)
				for s: float in [-0.08, 0.08]:
					_box(st, xf, Vector3(ex + s, 1.2, PANE + 0.24), Vector3(0.05, 1.1, 0.05), Parts.STEEL)
		"passage":
			# A way through the house: its dark, the floor running in, the yard's light at the end.
			_box(st, xf, Vector3(0, mid, PANE - 0.06), Vector3(ow, tall, 0.06), DARK)
			_box(st, xf, Vector3(0, tall * 0.42, PANE), Vector3(ow * 0.4, tall * 0.6, 0.04), Color("#9fb3ad"))
			_box(st, xf, Vector3(0, tall * 0.2, PANE + 0.03), Vector3(ow * 0.4, tall * 0.18, 0.03), Color("#5f7a4a"))
			_box(st, xf, Vector3(0, head - 0.35, PANE + 0.02), Vector3(0.5, 0.12, 0.05), WARM, Models.LIT_WINDOW)
		"door":
			_box(st, xf, Vector3(0, mid, PANE), Vector3(ow, tall, 0.1), fill)
			_box(st, xf, Vector3(0, mid, PANE + 0.06), Vector3(0.05, tall, 0.04), fill.darkened(0.5))
			for x: float in [-ow * 0.25, ow * 0.25]:
				_box(st, xf, Vector3(x, head - tall * 0.32, PANE + 0.06), Vector3(ow * 0.3, tall * 0.34, 0.04), GLASS)
			_box(st, xf, Vector3(0, 0.02, THICK + 0.2), Vector3(ow + 0.4, 0.26, 0.5), STONE)
		"gate", "garage":
			_box(st, xf, Vector3(0, mid, PANE - 0.06), Vector3(ow, tall, 0.06), fill)
			if not bool(u.get("lamps", false)):
				_box(st, xf, Vector3(0, foot + tall * 0.45, PANE), Vector3(ow * 0.34, tall * 0.55, 0.04), Color("#8f8b80") if kind == "gate" else Color("#c9ccd0"), Models.LIT_WINDOW)
			if bool(u.get("lamps", false)):
				Parts.tunnel(st, xf, ow, tall)
			if bool(u.get("bars", false)):
				for i in 9:
					_box(st, xf, Vector3(ow * (i / 8.0 - 0.5), 1.15, THICK - 0.15), Vector3(0.05, 2.3, 0.05), IRON)


## What is seen in an opening.
static func _fill(kind: String, u: Dictionary) -> Color:
	if u.has("fill"):
		return Color(str(u["fill"]))
	match kind:
		"win":
			return GLASS
		"shop", "glass":
			return WARM
		"arcade":
			return Color("#4b5a66")
		"door":
			return Color("#4a3a2e")
	return DARK


static func _cross(st: SurfaceTool, xf: Transform3D, ow: float, foot: float, head: float, frame: Color) -> void:
	var z := PANE + 0.05
	for x: float in [-ow * 0.5 + 0.05, 0.0, ow * 0.5 - 0.05]:
		_box(st, xf, Vector3(x, (foot + head) * 0.5, z), Vector3(0.1, head - foot, 0.08), frame)
	for y: float in [foot + 0.05, lerpf(foot, head, 0.68), head - 0.05]:
		_box(st, xf, Vector3(0, y, z), Vector3(ow, 0.1, 0.08), frame)


## The upper floors in zones, from the ground floor up: [{n: floors, storey: m each, look: "windows" (as `_floors`,
## the zone's own wall, cols, heads...), "curtain", "grid", "long" (balconies the whole length) or "blind"}].
static func _zones(st: SurfaceTool, xf: Transform3D, long: float, row: Dictionary) -> void:
	var y := float(row["gf"])
	for z: Dictionary in row["zones"]:
		var n := int(z["n"])
		var top := y + n * float(z.get("storey", 3.3))
		var own := row.merged(z, true)
		own["gf"] = y
		own["h"] = top
		own["floors"] = n
		var wall := Color(str(own["wall"]))
		var glass := Color(str(own.get("glass", "#56788f")))
		match str(z.get("look", "windows")):
			"curtain":
				Parts.curtain(st, xf, long, y, top, int(own["cols"]), n * int(z.get("rows", 1)), glass, Color(str(own.get("bar", "#c9ced2"))), float(z.get("fin", 0.1)), int(long))
			"grid":
				Parts.grid(st, xf, long, y, top, int(own["cols"]), n, wall, glass, float(z.get("rib", 0.42)))
			"long":
				_box(st, xf, Vector3(long * 0.5, (y + top) * 0.5, 0.12), Vector3(long, top - y, 0.24), wall)
				var pitch := long / int(own["cols"])
				for r in n:
					var foot := y + (top - y) / n * r
					for c in int(own["cols"]):
						var lit := (r * 5 + c * 3 + int(long)) % 4 == 0
						_box(st, xf, Vector3(pitch * (c + 0.5), foot + 1.3, 0.26), Vector3(pitch * 0.72, 2.2, 0.08), WARM.darkened(0.1) if lit else glass, Models.LIT_WINDOW if lit else Models.FIXED)
						_box(st, xf, Vector3(pitch * (c + 0.5), foot + 1.3, 0.32), Vector3(0.09, 2.2, 0.05), Color("#eceae4"))
						if c > 0 and bool(z.get("fences", true)):
							_box(st, xf, Vector3(pitch * c, foot + 1.35, THICK * 0.5 + 0.3), Vector3(0.14, (top - y) / n, THICK + 0.6), wall)
					Parts.balcony(st, xf * Transform3D(Basis.IDENTITY, Vector3(long * 0.5, 0, 0)), foot + 0.1, long, float(z.get("deep", 0.9)), str(z.get("front", "solid")), Color(str(z.get("panel", "#eceae4"))))
			"loggias":
				Parts.loggias(st, xf, long, y, top, int(own["cols"]), n, wall, float(z.get("deep", 0.9)))
			"strips":
				Parts.strips(st, xf, long, y, top, n, own)
			"pairs":
				Parts.pairs(st, xf, long, y, top, n, own)
			"blind":
				_box(st, xf, Vector3(long * 0.5, (y + top) * 0.5, THICK * 0.5), Vector3(long, top - y, THICK), wall)
			_:
				_floors(st, xf, long, own)
		y = top


## The floors over the ground floor: `floors` rows of `cols` windows; `bays` columns stand out (from the second
## row up to the last but one), `rails` columns have an iron balcony, `slabs` true: a balcony along every floor.
static func _floors(st: SurfaceTool, xf: Transform3D, long: float, row: Dictionary) -> void:
	var wall := Color(str(row["wall"]))
	var trim := Color(str(row.get("trim", row["wall"])))
	var gf := float(row["gf"])
	var n := int(row["floors"])
	var cols := int(row["cols"])
	var storey := (float(row["h"]) - gf) / n
	var ww := float(row.get("win_w", 1.35))
	var wh := float(row.get("win_h", 1.75))
	var pitch := long / cols
	var bays: Array = row.get("bays", [])
	var rails: Array = row.get("rails", [])
	var frame := Color(str(row.get("frame", "#eceae4")))
	_box(st, xf, Vector3(long * 0.5, gf + 0.06, THICK * 0.5 + 0.06), Vector3(long, 0.22, THICK + 0.12), trim)
	if not row.has("cornice"):
		_box(st, xf, Vector3(long * 0.5, float(row["h"]) - 0.1, THICK * 0.5 + 0.14), Vector3(long, 0.3, THICK + 0.28), trim)
	if row.has("rustic_up"):
		Parts.courses(st, xf, 0.0, long, gf, float(row["h"]), wall.darkened(0.14))
	for r in n:
		var y := gf + storey * r
		var foot := y + (storey - wh) * 0.45
		var head := foot + wh
		# The wall of this floor: a band under the windows, one over them, piers between.
		_box(st, xf, Vector3(long * 0.5, (y + foot) * 0.5, THICK * 0.5), Vector3(long, foot - y, THICK), wall)
		_box(st, xf, Vector3(long * 0.5, (head + y + storey) * 0.5, THICK * 0.5), Vector3(long, y + storey - head, THICK), wall)
		for c in cols + 1:
			var a := 0.0 if c == 0 else pitch * (c - 0.5) + ww * 0.5
			var b := long if c == cols else pitch * (c + 0.5) - ww * 0.5
			_box(st, xf, Vector3((a + b) * 0.5, (foot + head) * 0.5, THICK * 0.5), Vector3(b - a, wh, THICK), wall)
		for c in cols:
			var own := xf * Transform3D(Basis.IDENTITY, Vector3(pitch * (c + 0.5), 0, 0))
			# One window in four is lit in the evening; by day it has its curtains drawn.
			var lit := (r * 5 + c * 3 + int(long)) % 4 == 0
			var pane := WARM.darkened(0.1) if lit else GLASS
			var part := Models.LIT_WINDOW if lit else Models.FIXED
			if _has(bays, c) and r >= 1 and r < n - 1:
				own = own * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.75))
				for s: float in [-1.0, 1.0]:
					_box(st, own, Vector3(s * (ww * 0.5 + 0.22), y + storey * 0.5, 0.1), Vector3(0.44, storey, 0.8), wall)
				_box(st, own, Vector3(0, (y + foot) * 0.5, 0.1), Vector3(ww, foot - y, 0.8), wall)
				_box(st, own, Vector3(0, (head + y + storey) * 0.5, 0.1), Vector3(ww, y + storey - head, 0.8), wall)
				if r == 1:
					_box(st, own, Vector3(0, y - 0.2, 0.0), Vector3(ww + 0.6, 0.4, 0.6), wall.darkened(0.12))
				if r == n - 2:
					_box(st, own, Vector3(0, y + storey + 0.4, 0.42), Vector3(ww + 0.9, 0.8, 0.12), trim)
			_box(st, own, Vector3(0, (foot + head) * 0.5, PANE), Vector3(ww, wh, 0.06), pane, part)
			var z := PANE + 0.05
			if row.has("lights"):
				# A wide window of so many upright lights, no crossbar, in a slim frame.
				var lights := int(row["lights"])
				for k in lights + 1:
					_box(st, own, Vector3((ww - 0.09) * (float(k) / lights - 0.5), (foot + head) * 0.5, z), Vector3(0.09, wh, 0.07), frame)
				for e: float in [foot + 0.05, head - 0.05]:
					_box(st, own, Vector3(0, e, z), Vector3(ww, 0.1, 0.07), frame)
			else:
				_box(st, own, Vector3(0, (foot + head) * 0.5, z), Vector3(0.09, wh, 0.07), frame)
				_box(st, own, Vector3(0, head - wh * 0.3, z), Vector3(ww, 0.09, 0.07), frame)
			_box(st, own, Vector3(0, foot - 0.05, THICK * 0.5 + 0.06), Vector3(ww + 0.2, 0.1, THICK + 0.1), trim)
			if _has(rails, c):
				_balcony(st, own, foot, ww + 0.5, 0.3)
			if row.has("heads") and (not row.has("heads_on") or _has(row["heads_on"], r)):
				Parts.head_piece(st, own, str(row["heads"]), ww, head, trim)
			for b: Dictionary in row.get("balconies", []):
				# {at: [columns], on: [floors, from 0], w, deep, front: iron/solid, paint}
				if _has(b["at"], c) and _has(b["on"], r):
					Parts.balcony(st, own, y + 0.12, float(b.get("w", ww + 1.5)), float(b.get("deep", 1.0)), str(b.get("front", "iron")), Color(str(b.get("paint", "#e4e0d6"))))
		if bool(row.get("slabs", false)):
			var own := xf * Transform3D(Basis.IDENTITY, Vector3(long * 0.5, 0, 0))
			_box(st, own, Vector3(0, y + 0.1, THICK + 0.4), Vector3(long - 0.3, 0.2, 0.9), Color("#7f98a0"))
			_balcony(st, own, y + 0.2, long - 0.3, 0.85)


## Whether the data's list names `n` (JSON numbers are floats, and `2 in [2.0]` is false).
static func _has(list: Array, n: int) -> bool:
	return list.has(n) or list.has(float(n))


## An iron railing `deep` m off the wall.
static func _balcony(st: SurfaceTool, xf: Transform3D, y: float, w: float, deep: float) -> void:
	var z := THICK + deep
	_box(st, xf, Vector3(0, y + 0.95, z), Vector3(w, 0.06, 0.06), IRON)
	_box(st, xf, Vector3(0, y + 0.12, z), Vector3(w, 0.05, 0.05), IRON)
	var n := maxi(4, roundi(w / 0.45))
	for i in n + 1:
		_box(st, xf, Vector3(w * (float(i) / n - 0.5), y + 0.5, z), Vector3(0.035, 0.9, 0.035), IRON)


## A sign or a thing on the wall: `at` its middle along the wall (m, by the units' widths), `y` its middle.
static func _sign(st: SurfaceTool, xf: Transform3D, s: Dictionary, share: float) -> void:
	var own := xf * Transform3D(Basis.IDENTITY, Vector3(float(s["at"]) * share, float(s["y"]), THICK))
	var w := float(s["w"])
	var h := float(s["h"])
	var paint := Color(str(s["paint"]))
	var deep := float(s.get("deep", 0.12))
	if bool(s.get("blade", false)):
		# A blade sign: square to the wall, read by the one who drives along the street.
		for turn: float in [-PI * 0.5, PI * 0.5]:
			var side := own * Transform3D(Basis(Vector3.UP, turn), Vector3(0, 0, w * 0.5 + 0.25))
			_box(st, side, Vector3(0, 0, 0.05), Vector3(w, h, 0.1), paint)
			for line: Array in s.get("text", []):
				_word(st, side, str(line[0]), Vector3(float(line[1]), float(line[2]), 0.14), Vector3.RIGHT, float(line[3]), float(line[4]), Color(str(s["ink"])))
		return
	_box(st, own, Vector3(0, 0, deep * 0.5), Vector3(w, h, deep), paint)
	if s.has("bands"):
		var bands: Array = s["bands"]
		for i in bands.size():
			_box(st, own, Vector3(0, h * (0.5 - (i + 0.5) / bands.size()), deep * 0.5 + 0.02), Vector3(w, h / bands.size(), deep), Color(str(bands[i])))
	var lines: Array = s.get("text", [])
	for i in lines.size():
		var line: Array = lines[i]
		_word(st, own, str(line[0]), Vector3(float(line[1]), float(line[2]), deep + 0.06), Vector3.RIGHT, float(line[3]), float(line[4]), Color(str(s["ink"])))
	Parts.mark(st, own, str(s.get("mark", "")), w, h)
	match str(s.get("mark", "")):
		"glasses":
			for x: float in [-0.32, 0.32]:
				_ring(st, own, Vector3(x, h * 0.2, deep + 0.03), 0.42, 0.26, Color(str(s["ink"])))
			_box(st, own, Vector3(0, h * 0.24, deep + 0.03), Vector3(0.24, 0.05, 0.04), Color(str(s["ink"])))
		"flower":
			for k in 6:
				var a := k * TAU / 6.0
				_box(st, own, Vector3(-w * 0.5 + 0.5 + cos(a) * 0.22, sin(a) * 0.22, deep + 0.03), Vector3(0.18, 0.18, 0.04), Color("#f0a13c") if k < 3 else Color("#9ed08a"))
		"face":
			# The kiosk's painted wall: a man in a cap between a red shield and leaves.
			_box(st, own, Vector3(-w * 0.2, -0.1, deep + 0.03), Vector3(0.7, 0.8, 0.04), Color("#d8a47c"))
			_box(st, own, Vector3(-w * 0.2, 0.42, deep + 0.04), Vector3(0.9, 0.34, 0.06), Color("#3f4a52"))
			_box(st, own, Vector3(-w * 0.2, -0.55, deep + 0.03), Vector3(1.2, 0.36, 0.04), Color("#2f5a3c"))
			_box(st, own, Vector3(w * 0.22, 0.0, deep + 0.03), Vector3(1.0, 1.15, 0.04), Color("#f4efe2"))
			_box(st, own, Vector3(w * 0.22, 0.0, deep + 0.05), Vector3(0.84, 0.98, 0.04), Color("#b8322c"))


static func _ring(st: SurfaceTool, xf: Transform3D, at: Vector3, w: float, h: float, ink: Color) -> void:
	for s: float in [-1.0, 1.0]:
		_box(st, xf, at + Vector3(s * w * 0.5, 0, 0), Vector3(0.05, h, 0.04), ink)
		_box(st, xf, at + Vector3(0, s * h * 0.5, 0), Vector3(w, 0.05, 0.04), ink)


## `text` in pixel letters round `at`, reading along local `along`, no wider than `room` m.
static func _word(st: SurfaceTool, xf: Transform3D, text: String, at: Vector3, along: Vector3, room: float, most: float, ink: Color) -> void:
	var wide := PixelFont.width(text)
	if wide <= 0:
		return
	var px := minf(most, room / wide)
	var origin := at - along * (wide * px * 0.5) + Vector3.UP * (PixelFont.BODY + 3.5) * px
	PixelFont.add_quads(st, text, xf * origin, xf.basis * along, Vector3.DOWN, px, ink, Models.LIT_SIGN)


static func _box(st: SurfaceTool, xf: Transform3D, centre: Vector3, size: Vector3, colour: Color, part := Models.FIXED) -> void:
	Props.obox(st, xf * centre, xf.basis, size, colour, part)


# --- what stands along a railed course ---------------------------------------------------------

## Where the rail of side `side` (-1 left, 1 right) passes metre `m` of the lap, and the way away from the road.
static func rail_at(course: RefCounted, m: float, side: float) -> Array:
	var pose: Transform3D = course.pose(course.spot(m))
	var at := Vector2(pose.origin.x, pose.origin.z)
	var ahead := Vector2(-pose.basis.z.x, -pose.basis.z.z).normalized()
	var out := Vector2(-ahead.y, ahead.x) * side
	var line: PackedVector2Array = course.rail_left if side < 0.0 else course.rail_right
	var best := at + out * 4.0
	var least := INF
	for i in line.size():
		var a := line[i]
		var b := line[(i + 1) % line.size()]
		if a.distance_squared_to(at) > 400.0:
			continue
		var hit: Variant = Geometry2D.segment_intersects_segment(at, at + out * 12.0, a, b)
		if hit is Vector2 and at.distance_squared_to(hit) < least:
			least = at.distance_squared_to(hit)
			best = hit
	return [best, out, pose.origin.y]


## Where a parked car stands: `row` is [car (show_cars.gd), metres round the lap, side, metres from the rail to its middle, degrees
## off the way driven, paint]. All four wheels on the ground: it leans as the ground under them does.
static func parked_at(row: Array, course: RefCounted, ground: Callable) -> Transform3D:
	var r := rail_at(course, float(row[1]), float(row[2]))
	var out: Vector2 = r[1]
	var at: Vector2 = r[0] + out * float(row[3])
	var ahead := (Vector2(out.y, -out.x) * float(row[2])).rotated(deg_to_rad(float(row[4])))
	var right := Vector2(-ahead.y, ahead.x)
	var h: Array[float] = []
	for q: Vector2 in [ahead * WHEELS.y, ahead * -WHEELS.y, right * WHEELS.x, right * -WHEELS.x]:
		h.append(float(ground.call(at.x + q.x, at.y + q.y)))
	var back := Vector3(-ahead.x * WHEELS.y * 2.0, h[1] - h[0], -ahead.y * WHEELS.y * 2.0).normalized()
	var x := Vector3(right.x * WHEELS.x * 2.0, h[2] - h[3], right.y * WHEELS.x * 2.0).normalized()
	var up := back.cross(x).normalized()
	return Transform3D(Basis(up.cross(back), up, back), Vector3(at.x, (h[0] + h[1] + h[2] + h[3]) * 0.25 + PARKED_UP, at.y))


## What really stands on the pavement: `row` is [kind, metres round the lap, side, metres past the rail, how long,
## colour] (street_parts.gd `stand` has most of the kinds).
static func add_stand(st: SurfaceTool, row: Array, course: RefCounted, ground: Callable) -> void:
	var r := rail_at(course, float(row[1]), float(row[2]))
	var out: Vector2 = r[1]
	var at: Vector2 = r[0] + out * float(row[3])
	# Its front to the road.
	var xf := Transform3D(Basis(Vector3(-out.y, 0, out.x), Vector3.UP, Vector3(-out.x, 0, -out.y)), Vector3(at.x, float(ground.call(at.x, at.y)), at.y))
	if Parts.stand(st, xf, str(row[0]), float(row[4]) if row.size() > 4 else 3.0, Color(str(row[5])) if row.size() > 5 else IRON):
		return
	match str(row[0]):
		"bollard":
			_box(st, xf, Vector3(0, 0.42, 0), Vector3(0.14, 0.84, 0.14), IRON)
			_box(st, xf, Vector3(0, 0.1, 0), Vector3(0.22, 0.2, 0.22), IRON)
			_box(st, xf, Vector3(0, 0.95, 0), Vector3(0.2, 0.18, 0.2), IRON)
		"bins":
			# The week's rubbish in its colours: plastic, paper, mixed, bio.
			for i in 4:
				_box(st, xf, Vector3(i * 1.55 - 2.3, 0.62, 0), Vector3(1.25 if i < 3 else 0.6, 1.0, 0.95), Color(["#e6c522", "#1f5fc4", "#24262a", "#6a4128"][i]))
				_box(st, xf, Vector3(i * 1.55 - 2.3, 1.2, 0), Vector3(1.32 if i < 3 else 0.64, 0.18, 1.02), Color(["#d4b41c", "#1a52aa", "#191a1e", "#5a3620"][i]))
		"board":
			_box(st, xf, Vector3(0, 0.55, 0), Vector3(0.7, 1.1, 0.3), Color("#f1eee6"))
			_word(st, xf, "OPTYK", Vector3(0, 0.8, 0.17), Vector3.RIGHT, 0.6, 0.03, DARK)
