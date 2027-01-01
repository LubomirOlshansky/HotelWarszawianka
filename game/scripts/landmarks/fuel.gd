extends "res://scripts/landmarks/shared.gd"
## The city's petrol stations: one quiet site per row of game/data/fuel_stations.json (its measured
## layout: canopy, columns, pump islands, price pylons, shop, markings), so a new station is a row of
## data and never code here. Plan and field guide: docs/design/petrol-stations.md; the chain's colour
## and name come from chain_catalogue.gd. Checked by game/tools/check_fuel_stations.gd.
##
## Everything goes into the city's building surface: no draw call of its own, the same on both city
## paths, and the canopy thins into the building ghost over the car. Only what a car would really hit
## is solid (columns, pumps, pylons, the shop); the space under the canopy stays open.

const Catalogue := preload("res://scripts/chain_catalogue.gd")

const FU_PATH := "res://data/fuel_stations.json"
const FU_WHITE := Color("#e6e8ea")
const FU_SOFFIT := Color("#c9cdd0")
const FU_GUTTER := Color("#8f9599")
const FU_CLAD := Color("#b3b9be")  # the shop's grey sandwich panels
const FU_ROOF := Color("#474b51")
const FU_COLUMN := Color("#c3c8cc")
const FU_KERB := Color("#a7a9a8")
const FU_DARK := Color("#24272d")
const FU_FRAME := Color("#4b5057")
const FU_GLASS := Color("#5b7284")
const FU_WOOD := Color("#8a6242")
const FU_SLAT := Color("#6c4c38")
const FU_LEAF := Color("#4c7038")
const FU_NAVY := Color("#24417e")
const FU_CREAM := Color("#fff3d8")
const FU_BEAK := Color("#ffc83a")
const FU_LINE := Color("#d9dad6")
const FU_LAMP := Color("#fff0d6")
## The night pool's bands from its rim inwards, as shares of M_PAVING_SPILL's full light: hard steps
## (art bible), the middle still dimmer than a lit window, and no dark rim.
const FU_POOL: Array[float] = [0.28, 0.46, 0.66]
const FU_POOL_STEP := 1.2
const FU_LAWN := 0.05  # over the paving round it, under the slab
const FU_GRASS := Color("#7fae4a")
const FU_NOZZLES: Array[Color] = [Color("#3f9a4c"), Color("#2d6fc0"), Color("#1c1d20"), Color("#e8c33a")]

## Pump sizes the check shares: half length along its island, half width across it, height.
const FU_PUMP := Vector3(0.62, 0.3, 1.95)
const FU_KERB_H := 0.14
## The forecourt's layers, metres over the terrain. The map's own service lanes are not drawn under it
## (`lane_free`); the slab lies a little over them (map_builder.gd Y_ROAD 0.06) where one runs out.
const FU_SLAB := 0.07
const FU_TILE := 0.095
const FU_GLOW := 0.12
const FU_PAINT := 0.145
const FU_PAVING := Color("#a3a3a2")


## Every station row by site key.
static func fuel_rows() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(FU_PATH))
	if parsed is Dictionary and (parsed as Dictionary).get("stations") is Dictionary:
		return parsed["stations"]
	push_error("fuel: could not read %s" % FU_PATH)
	return {}


## [u, v] of a row's frame as a map point.
static func fuel_world(row: Dictionary, p: Vector2) -> Vector2:
	var a := Vector2(row["east"][0], row["east"][1]).normalized()
	return Vector2(row["origin"][0], row["origin"][1]) + a * p.x + Vector2(-a.y, a.x) * p.y


## What a car hits, in the row's frame: [name, ring, height over the ground]. The builder makes its
## colliders from this list and nothing else; the check drives the row's routes past it.
static func fuel_solids(row: Dictionary) -> Array:
	var out := []
	for c: Dictionary in row["columns"]:
		var h := float(c["size"]) * 0.5
		var clear := 0.0
		for k: Dictionary in row["canopies"]:
			clear = maxf(clear, float(k["soffit"]))
		out.append(["column", _fu_box(_fu_v(c["at"]), Vector2(1, 0), h, h), clear])
	for i: Dictionary in row["islands"]:
		var along := Vector2(1, 0) if i["along"] == "u" else Vector2(0, 1)
		for d: float in i["pumps"]:
			out.append(["pump", _fu_box(_fu_v(i["at"]) + along * d, along, FU_PUMP.x, FU_PUMP.y), FU_PUMP.z])
		for s: float in [-1.0, 1.0]:  # the bumper bar and the bin at each end
			out.append(["bar", _fu_box(_fu_v(i["at"]) + along * s * (float(i["length"]) * 0.5 - 0.68), along, 0.32, float(i["width"]) * 0.5 - 0.12), 1.0])
	for p: Dictionary in row["pylons"]:
		var across := _fu_v(p["faces"]).normalized().orthogonal()
		out.append(["pylon", _fu_box(_fu_v(p["at"]), across, float(p["width"]) * 0.5, float(p["depth"]) * 0.5), float(p["height"])])
	if row.has("shop"):
		var r: Array = row["shop"]["rect"]
		out.append(["shop", PackedVector2Array([Vector2(r[0], r[2]), Vector2(r[1], r[2]), Vector2(r[1], r[3]), Vector2(r[0], r[3])]),
				float(row["shop"]["height"])])
	for d: Array in row.get("dressing", []):
		var at := Vector2(d[1], d[2])
		match d[0]:
			"cabinet":
				out.append(["cabinet", _fu_box(at, Vector2(1, 0), float(d[3]) * 0.5, float(d[4]) * 0.5), float(d[5])])
			"planter":
				out.append(["planter", _fu_box(at, Vector2(1, 0), float(d[3]) * 0.5, float(d[4]) * 0.5), 1.15])
			"umbrella":  # its table and two chairs (common.gd _umbrella)
				out.append(["table", _fu_box(at, Vector2(1, 0), 0.4, 1.0), 1.0])
			"atm":
				out.append(["cash machine", _fu_box(at, Vector2(1, 0), 0.4, 0.5), 2.1])
	return out


static func _fu_v(a: Array) -> Vector2:
	return Vector2(a[0], a[1])


## A rectangle round `c`: half length `hl` along `d`, half width `hw` across it.
static func _fu_box(c: Vector2, d: Vector2, hl: float, hw: float) -> PackedVector2Array:
	var e := Vector2(-d.y, d.x)
	return PackedVector2Array([c - d * hl - e * hw, c + d * hl - e * hw, c + d * hl + e * hw, c - d * hl + e * hw])


# --- the site ----------------------------------------------------------------------------------

var _fu: Dictionary = {}
var _fu_brand := Color.WHITE
var _fu_name := ""


func _find_fuel() -> void:
	var rows := fuel_rows()
	for key: String in rows:
		var row: Dictionary = rows[key]
		_fu = row
		var zone := []
		for ring: Array in row["replace"]:
			zone.append(_fu_ring(ring))
		_add_site(key, zone)
		if sites.is_empty() or sites[-1]["key"] != key:
			continue
		var plot := _fu_ring(row["forecourt"])
		var box: Rect2 = (sites[-1]["box"] as Rect2).merge(_box_of([plot]))
		for s: Array in fuel_solids(row):
			box = box.merge(_box_of([_fu_ring_of(s[1])]))
		sites[-1]["box"] = box
		sites[-1]["quiet"] = true
		sites[-1]["fuel"] = row
		tree_free.append([plot, 0.0, _box_of([plot])])
		parked_free.append([plot, _box_of([plot])])
		lane_free.append([plot, _box_of([plot])])
		for p: Dictionary in row["pylons"]:
			tree_free.append([fuel_world(row, _fu_v(p["at"])), 2.5])  # the scan took the pylon for a small tree


func _fu_ring(ring: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Array in ring:
		out.append(fuel_world(_fu, _fu_v(p)))
	return out


func _fu_ring_of(ring: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in ring:
		out.append(fuel_world(_fu, p))
	return out


## Back to the station's own frame (the fronts move the kit's).
func _fu_frame() -> void:
	_o = fuel_world(_fu, Vector2.ZERO)
	_a = Vector2(_fu["east"][0], _fu["east"][1]).normalized()
	_b = Vector2(-_a.y, _a.x)
	_mode = M_STONE


## The ground at (u, v).
func _fu_y(p: Vector2) -> float:
	var w := fuel_world(_fu, p)
	return map.terrain_height(w.x, w.y)


## Turns the kit to side `side` of the rectangle [u0, u1, v0, v1]: along it metres run from the
## viewer's left, v out of it. Returns the side's length.
func _fu_side(r: Array, side: String) -> float:
	var nw := fuel_world(_fu, Vector2(r[0], r[2]))
	var ne := fuel_world(_fu, Vector2(r[1], r[2]))
	var se := fuel_world(_fu, Vector2(r[1], r[3]))
	var sw := fuel_world(_fu, Vector2(r[0], r[3]))
	match side:
		"n": return kit_front(ne, nw)
		"s": return kit_front(sw, se)
		"w": return kit_front(nw, sw)
	return kit_front(se, ne)


func _build_fuel(site: Dictionary) -> void:
	_fu = site["fuel"]
	_id = 0  # quiet: no card, not on the picking grid
	_fu_brand = Catalogue.fascia(_fu["chain"])
	_fu_brand.a = 1.0
	_fu_name = Catalogue.sign(_fu["chain"])
	kit_use(Use.RETAIL)
	_fu_frame()
	_fu_ground()
	for c: Dictionary in _fu["canopies"]:
		_fu_canopy(c)
	for i: Dictionary in _fu["islands"]:
		_fu_island(i)
	for c: Dictionary in _fu["columns"]:
		_fu_canopy_post(c)
	for p: Dictionary in _fu["pylons"]:
		_fu_pylon(p)
	if _fu.has("shop"):
		_fu_shop(_fu["shop"])
	for d: Array in _fu.get("dressing", []):
		_fu_dress(d)
	for s: Array in fuel_solids(_fu):
		var ring := _fu_ring_of(s[1])
		var g := _ground_under(ring)
		_collide_span(ring, g - 1.0, g + float(s[2]))
	_mode = M_STONE


## The canopy's ground: heights are over the mean ground under it, so its roof stays level.
func _fu_level(r: Array) -> float:
	return _mean_ground(_fu_ring([[r[0], r[2]], [r[1], r[2]], [r[1], r[3]], [r[0], r[3]]]))


# --- ground ------------------------------------------------------------------------------------

func _fu_ground() -> void:
	_no_roof = true
	_drape_cap(_fu_ring(_fu["forecourt"]), FU_SLAB, FU_PAVING)
	for lawn: Array in _fu.get("lawns", []):
		_drape_cap(_fu_ring(lawn), FU_LAWN, FU_GRASS)
	for t: Dictionary in _fu.get("tiles", []):
		var r: Array = t["rect"]
		_drape_cap(_urect(r[0], r[1], r[2], r[3]), FU_TILE, Color(str(t["colour"])))
	for b: Dictionary in _fu.get("bays", []):
		var line := _fu_v(b["line"])
		for k in int(b["count"]):
			var at := _fu_v(b["at"]) + _fu_v(b["step"]) * k
			_fu_stroke(at, at + line, 0.12, FU_LINE)
	for l: Array in _fu.get("lids", []):
		_drape_cap(_rect(l[0], l[1], 0.55, 0.55), FU_PAINT, FU_FRAME)
	_no_roof = false
	for g: Array in _fu.get("glow", []):
		_fu_pool(g)


## The light on the ground at night, [u0, u1, v0, v1]: one frame per band, the last one filled.
func _fu_pool(r: Array) -> void:
	_no_roof = true
	_mode = M_PAVING_SPILL
	for k in FU_POOL.size():
		var a := Rect2(r[0], r[2], r[1] - r[0], r[3] - r[2]).grow(-FU_POOL_STEP * k)
		var b := a.grow(-FU_POOL_STEP)
		var uv := Vector2.ONE * asin(sqrt(FU_POOL[k])) / PI  # the shader's soft pool, held at this share
		var parts := [a]
		if k < FU_POOL.size() - 1:
			parts = [Rect2(a.position, Vector2(a.size.x, FU_POOL_STEP)), Rect2(a.position.x, b.end.y, a.size.x, FU_POOL_STEP),
					Rect2(a.position.x, b.position.y, FU_POOL_STEP, b.size.y), Rect2(b.end.x, b.position.y, FU_POOL_STEP, b.size.y)]
		for part: Rect2 in parts:
			var n := Vector2i((part.size / 5.0).ceil())
			var cell := part.size / Vector2(n)
			for i in n.x * n.y:
				var c := part.position + cell * Vector2(i % n.x, i / n.x)
				var pts: Array[Vector3] = []
				for q: Vector2 in [c, c + Vector2(cell.x, 0), c + cell, c + Vector2(0, cell.y)]:
					var at := _wl(q)
					pts.append(Vector3(at.x, _fu_y(q) + FU_GLOW, at.y))
				_quad(pts[0], pts[1], pts[2], pts[3], Vector3.UP, FU_LAMP, uv, uv, uv, uv)
	_mode = M_STONE
	_no_roof = false


## A painted line from p to q ([u, v]), in 3 m pieces laid on the ground.
func _fu_stroke(p: Vector2, q: Vector2, w: float, col: Color) -> void:
	var side := (q - p).normalized().orthogonal() * w * 0.5
	var n := ceili(p.distance_to(q) / 3.0)
	for k in n:
		var pts: Array[Vector3] = []
		var c0 := p.lerp(q, float(k) / n)
		var c1 := p.lerp(q, float(k + 1) / n)
		for c: Vector2 in [c0 - side, c1 - side, c1 + side, c0 + side]:
			var at := _wl(c)
			pts.append(Vector3(at.x, _fu_y(c) + FU_PAINT, at.y))
		_quad(pts[0], pts[1], pts[2], pts[3], Vector3.UP, col)


# --- canopy ------------------------------------------------------------------------------------

func _fu_canopy(c: Dictionary) -> void:
	_fu_frame()
	var r: Array = c["rect"]
	var g := _fu_level(r)
	_g = g
	var y0 := g + float(c["soffit"])
	var y1 := g + float(c["top"])
	var ring := _urect(r[0], r[1], r[2], r[3])
	_prism(ring, y0, y1, FU_WHITE, FU_WHITE.darkened(0.06), M_STONE, M_STONE)
	_soffit(ring, y0, FU_SOFFIT)
	_ring_slab(ring, y1 - 0.1, y1 + 0.08, 0.05, FU_WHITE)
	# The gutter down the middle, over the columns, and the light panels under the roof.
	var mid_u := (float(r[0]) + float(r[1])) * 0.5
	var mid_v := (float(r[2]) + float(r[3])) * 0.5
	var gutter := _urect(mid_u - 0.2, mid_u + 0.2, r[2] + 0.1, r[3] - 0.1) if c["gutter"] == "v" \
			else _urect(r[0] + 0.1, r[1] - 0.1, mid_v - 0.2, mid_v + 0.2)
	_cap(gutter, y1 + 0.03, FU_GUTTER)
	_mode = M_LAMP
	for i: Dictionary in _fu["islands"]:
		var at := _fu_v(i["at"])
		if at.x > r[0] and at.x < r[1] and at.y > r[2] and at.y < r[3]:
			for s: float in [-2.6, 2.6]:
				for t: float in [-1.7, 1.7]:
					_soffit(_rect(at.x + t, at.y + s, 0.5, 0.25), y0 - 0.03, FU_LAMP)
	_mode = M_STONE
	for b: Array in c["bands"]:
		_fu_side(r, b[0])
		_fu_band(b[1], b[2], y0 + 0.12, y1 + 0.14)
	for s: Array in c["signs"]:
		_fu_side(r, s[0])
		_fu_brand_line(s[1], y0 + 0.29, 0.7, 0.23)


## The coloured band along a fascia: it stands proud, its ends cut on the slant, and it lights up.
func _fu_band(c0: float, c1: float, y0: float, y1: float) -> void:
	var out := 0.2
	var cut := 0.45
	var p := func(c: float, v: float, y: float) -> Vector3:
		var q := _w(c, v)
		return Vector3(q.x, y, q.y)
	var n := Vector3(_b.x, 0.0, _b.y)
	var side := Vector3(_a.x, 0.0, _a.y)
	_mode = M_LAMP
	_quad(p.call(c0 + cut, out, y0), p.call(c1 - cut, out, y0), p.call(c1, out, y1), p.call(c0, out, y1), n, _fu_brand)
	_mode = M_STONE
	_quad(p.call(c0, 0.0, y1), p.call(c1, 0.0, y1), p.call(c1, out, y1), p.call(c0, out, y1), Vector3.UP, _fu_brand)
	_quad(p.call(c0 + cut, 0.0, y0), p.call(c1 - cut, 0.0, y0), p.call(c1 - cut, out, y0), p.call(c0 + cut, out, y0), Vector3.DOWN, _fu_brand.darkened(0.3))
	_quad(p.call(c0 + cut, 0.0, y0), p.call(c0 + cut, out, y0), p.call(c0, out, y1), p.call(c0, 0.0, y1), -side, _fu_brand.darkened(0.2))
	_quad(p.call(c1 - cut, 0.0, y0), p.call(c1 - cut, out, y0), p.call(c1, out, y1), p.call(c1, 0.0, y1), side, _fu_brand.darkened(0.2))


## The eaglet and the station's name on the current front, centred at c, `h` tall, `v` out.
func _fu_brand_line(c: float, y: float, h: float, v: float) -> void:
	var px := h / 7.0
	var long := PixelFont.width(_fu_name) * px
	kit_face(v - 0.01)
	kit_letters(_fu_name, c + h * 0.75, y, h, FU_WHITE, M_LAMP)
	_fu_eaglet(c - long * 0.5 - h * 0.05, y + h * 0.5, h * 0.62, v + 0.03)
	kit_face(0.0)


## The chain's mark: a round white eaglet with a yellow beak, a tuft and stubby wings.
func _fu_eaglet(c: float, y: float, r: float, v: float) -> void:
	var white := FU_WHITE
	for k in range(2, 8):
		var a0 := TAU * k / 8.0
		var a1 := TAU * (k + 1) / 8.0
		_ktri(c + r * cos(TAU / 8.0), y + r * sin(TAU / 8.0), c + r * cos(a0), y + r * sin(a0), c + r * cos(a1), y + r * sin(a1), v, white, M_LAMP)
	for s: float in [-1.0, 1.0]:
		_ktri(c + s * r * 0.92, y + r * 0.25, c + s * r * 1.5, y + r * 0.55, c + s * r * 0.85, y - r * 0.45, v + 0.001, white, M_LAMP)
		_kquad(c + s * r * 0.38 - r * 0.11, c + s * r * 0.38 + r * 0.11, y + r * 0.2, y + r * 0.46, v + 0.03, FU_DARK)
	_ktri(c - r * 0.3, y + r * 0.9, c + r * 0.3, y + r * 0.9, c + r * 0.1, y + r * 1.4, v + 0.001, white, M_LAMP)
	_ktri(c - r * 0.3, y + r * 0.1, c + r * 0.3, y + r * 0.1, c, y - r * 0.4, v + 0.03, FU_BEAK, M_LAMP)


# --- under the canopy --------------------------------------------------------------------------

func _fu_island(i: Dictionary) -> void:
	_fu_frame()
	var at := _fu_v(i["at"])
	var g := _fu_y(at)
	# From here the frame is the island's: u along it, v across.
	_o = _wl(at)
	if i["along"] != "u":
		_a = _b
		_b = Vector2(-_a.y, _a.x)
	var hl := float(i["length"]) * 0.5
	var hw := float(i["width"]) * 0.5
	var nose := hw * 0.7
	_prism(_lpoly([[-hl, -hw + nose], [-hl + nose, -hw], [hl - nose, -hw], [hl, -hw + nose], [hl, hw - nose], [hl - nose, hw],
			[-hl + nose, hw], [-hl, hw - nose]]), g - 0.3, g + FU_KERB_H, FU_KERB, FU_KERB.lightened(0.1), M_STONE, M_STONE)
	var y := g + FU_KERB_H
	for s: float in [-1.0, 1.0]:
		# The bar that keeps bumpers off, and the bin with its windscreen water.
		_kbox(s * (hl - 0.42) - 0.06, s * (hl - 0.42) + 0.06, -hw + 0.12, hw - 0.12, y, y + 0.72, _fu_brand)
		_kbox(s * (hl - 0.8) - 0.2, s * (hl - 0.8) + 0.2, -0.22, 0.22, y, y + 0.95, FU_COLUMN if s > 0.0 else _fu_brand)
	for d: float in i["pumps"]:
		_fu_pump(d, y)


## One dispenser at `d` along its island: a dark foot with the nozzles, the white head with a display
## on both sides, a coloured hose loop at each end.
func _fu_pump(d: float, y: float) -> void:
	var hl := FU_PUMP.x
	var hw := FU_PUMP.y
	var top := y + FU_PUMP.z - FU_KERB_H
	_kbox(d - hl, d + hl, -hw, hw, y, y + 0.72, FU_WHITE.darkened(0.08))
	_kbox(d - hl + 0.06, d + hl - 0.06, -hw + 0.06, hw - 0.06, y + 0.72, y + 1.32, FU_DARK)
	_kbox(d - hl, d + hl, -hw, hw, y + 1.32, top, FU_WHITE)
	var o := _o
	var a := _a
	var b := _b
	for s: float in [1.0, -1.0]:
		if s < 0.0:
			_a = -a
			_b = -b
		var c := d * s
		_kquad(c - hl, c + hl, y + 0.2, y + 0.42, hw + 0.025, _fu_brand)
		_kquad(c - 0.4, c + 0.4, y + 1.42, top - 0.1, hw + 0.025, FU_NAVY, M_LAMP)
		for k in FU_NOZZLES.size():
			var u := c - 0.42 + 0.28 * k
			_kquad(u - 0.07, u + 0.07, y + 0.8, y + 1.24, hw - 0.06 + 0.03, FU_NOZZLES[k])
	_o = o
	_a = a
	_b = b
	for s: float in [-1.0, 1.0]:
		var p := _w(d + s * (hl + 0.05), 0.0)
		var q := _w(d + s * (hl + 0.24), 0.0)
		_beam(Vector3(p.x, y + 1.5, p.y), Vector3(q.x, y + 0.5, q.y), 0.07, FU_DARK, false)


func _fu_canopy_post(c: Dictionary) -> void:
	_fu_frame()
	var at := _fu_v(c["at"])
	var g := _fu_y(at)
	var top := g + 4.0
	for k: Dictionary in _fu["canopies"]:
		var r: Array = k["rect"]
		if at.x > r[0] and at.x < r[1] and at.y > r[2] and at.y < r[3]:
			top = _fu_level(r) + float(k["soffit"])
	var h := float(c["size"]) * 0.5
	_lbox(at.x, at.y, h, h, g - 0.3, top, FU_COLUMN)
	# The dark board with the bay's lights hangs beside the column.
	_lbox(at.x - 1.5, at.y, 0.14, 0.75, top - 0.7, top, FU_DARK)
	var rect := [at.x - h, at.x + h, at.y - h, at.y + h]
	for side: String in ["w", "e", "n", "s"]:
		_fu_side(rect, side)
		_kquad(0.0, h * 2.0, g + 0.15, g + 1.9, 0.025, FU_NAVY if side in ["w", "e"] else _fu_brand)
		if side in ["n", "s"]:
			_kquad(-0.06, h * 2.0 + 0.06, g + 2.45, g + 3.1, 0.05, _fu_brand, M_LAMP)
			kit_face(0.045)
			var bays: PackedStringArray = str(c["bay"]).split("-")
			kit_letters(bays[0 if side == "n" else 1], h, g + 2.58, 0.4, FU_WHITE, M_LAMP)
			kit_face(0.0)
		elif c.get("prices", false):
			for k in 5:
				_kquad(0.02, h * 2.0 - 0.02, g + 2.2 + 0.42 * k, g + 2.52 + 0.42 * k, 0.03, _fu_brand if k % 2 == 0 else FU_WHITE, M_LAMP)


# --- pylon -------------------------------------------------------------------------------------

## The price pylon: the coloured head with the mark and the name, the black board with the lit
## prices, a poster foot. The same on both faces.
func _fu_pylon(p: Dictionary) -> void:
	_fu_frame()
	var at := _fu_v(p["at"])
	var n := _fu_v(p["faces"]).normalized()
	var w := float(p["width"])
	var d := float(p["depth"]) * 0.5
	var h := float(p["height"])
	var ring := _fu_ring_of(_fu_box(at, n.orthogonal(), w * 0.5, d))
	var g := _ground_under(ring)
	_g = g
	var foot := h * 0.22
	var board := h * 0.68
	_prism(ring, g - 0.3, g + foot, FU_WHITE, Color(0, 0, 0, 0), M_STONE)
	_prism(ring, g + foot, g + board, _fu_brand, Color(0, 0, 0, 0), M_STONE)
	_prism(ring, g + board, g + h, _fu_brand, _fu_brand, M_LAMP, M_STONE)
	var prices: Array = _fu["prices"]
	var row_h := (board - foot) / (prices.size() + 1.0)
	for s: float in [1.0, -1.0]:
		var face := n * s
		var left := at + face * d + Vector2(face.y, -face.x) * w * 0.5
		var right := at + face * d - Vector2(face.y, -face.x) * w * 0.5
		var dir := fuel_world(_fu, face) - fuel_world(_fu, Vector2.ZERO)
		kit_front_out(fuel_world(_fu, left), fuel_world(_fu, right), dir)
		_fu_eaglet(w * 0.5, g + board + (h - board) * 0.62, w * 0.29, 0.04)
		var px := minf(w * 0.86 / PixelFont.width(_fu_name), 0.06)
		kit_letters(_fu_name, w * 0.5, g + board + 0.35, px * 7.0, FU_WHITE, M_LAMP)
		_kquad(0.0, w, g + board - row_h * 0.85, g + board - row_h * 0.15, 0.03, FU_NAVY)
		kit_letters("24H", w * 0.5, g + board - row_h * 0.72, row_h * 0.44, FU_WHITE, M_LAMP)
		for k in prices.size():
			var y := g + board - row_h * (k + 1.85)
			_kquad(w * 0.42, w - 0.08, y, y + row_h * 0.74, 0.03, FU_DARK)
			_kquad(0.08, w * 0.4, y, y + row_h * 0.74, 0.03, FU_WHITE)
			kit_letters(prices[k][0], w * 0.24, y + row_h * 0.2, row_h * (0.36 if (prices[k][0] as String).length() < 3 else 0.24), FU_DARK)
			var size := minf(row_h * 0.5, w * 0.46 / PixelFont.width(prices[k][1]) * 7.0)
			kit_letters(prices[k][1], w * 0.68, y + (row_h * 0.74 - size) * 0.5, size, FU_BEAK, M_LAMP)
		_kquad(0.1, w - 0.1, g + 0.35, g + foot - 0.12, 0.03, _fu_brand)


# --- shop --------------------------------------------------------------------------------------

func _fu_shop(shop: Dictionary) -> void:
	_fu_frame()
	var r: Array = shop["rect"]
	var ring := _urect(r[0], r[1], r[2], r[3])
	var g := _ground_under(ring)
	_g = g
	var top := g + float(shop["height"])
	_prism(ring, g - 0.4, top, FU_CLAD, FU_ROOF, M_STONE, M_STONE)
	_ring_slab(ring, top - 0.12, top + 0.18, 0.07, FU_WHITE)
	for p: Array in shop.get("plant", []):
		_lbox(p[0], p[1], float(p[2]) * 0.5, float(p[3]) * 0.5, top - 0.05, top + float(p[4]), FU_COLUMN)
	for side: String in shop["sides"]:
		var w := _fu_side(r, side)
		_kquad(0.0, w, g - 0.3, g + 0.3, 0.025, FU_FRAME)
		for y: float in [1.45, 2.7]:
			_kquad(0.0, w, g + y, g + y + 0.05, 0.022, FU_CLAD.darkened(0.16))
		for part: Array in shop["sides"][side]:
			_fu_wall_part(part, g, w)
	# The coloured wedges that cap the roof's corners.
	for corner: String in shop.get("caps", []):
		for side: String in corner.split(""):
			var w := _fu_side(r, side)
			var starts := {"n": "e", "s": "w", "w": "n", "e": "s"}
			var other := corner.replace(side, "")
			var at_left: bool = starts[side] == other
			_fu_cap(0.0 if at_left else w, 1.0 if at_left else -1.0, top)
	_fu_frame()


## Half of a corner wedge on the current front: from the corner at c, running `dir`.
func _fu_cap(c: float, dir: float, top: float) -> void:
	_ktri(c, top - 0.42, c + dir * 1.5, top - 0.42, c + dir * 2.0, top + 0.2, 0.1, _fu_brand, M_LAMP)
	_ktri(c, top - 0.42, c + dir * 2.0, top + 0.2, c, top + 0.2, 0.1, _fu_brand, M_LAMP)


func _fu_wall_part(part: Array, g: float, _w_side: float) -> void:
	var c0 := float(part[1])
	var c1 := float(part[2])
	match part[0]:
		"wood":
			_kquad(c0, c1, g + part[3], g + part[4], 0.05, FU_WOOD)
		"glass":
			_kquad(c0, c1, g + part[3], g + part[4], 0.08, FU_FRAME)
			var n := maxi(1, roundi((c1 - c0) / 1.3))
			for k in n:
				var a := lerpf(c0, c1, float(k) / n)
				var b := lerpf(c0, c1, float(k + 1) / n)
				_kquad(a + 0.06, b - 0.06, g + part[3] + 0.08, g + part[4] - 0.08, 0.11, FU_GLASS, _retail_glass(a, g + part[3]))
		"door":
			_kquad(c0, c1, g - 0.05, g + part[3], 0.08, FU_FRAME)
			var glazed := c1 - c0 > 1.6
			var m := (c0 + c1) * 0.5
			for q: Array in ([[c0 + 0.08, m - 0.04], [m + 0.04, c1 - 0.08]] if glazed else [[c0 + 0.08, c1 - 0.08]]):
				_kquad(q[0], q[1], g + 0.06, g + part[3] - 0.08, 0.11, FU_GLASS if glazed else FU_CLAD.darkened(0.12),
						_retail_glass(m, g) if glazed else M_STONE)
		"louvre":
			_kquad(c0, c1, g + part[3], g + part[4], 0.05, FU_SLAT.darkened(0.35))
			var rows := roundi((float(part[4]) - float(part[3])) / 0.36)
			for k in rows:
				var y: float = g + lerpf(part[3], part[4], (k + 0.2) / rows)
				_kquad(c0, c1, y, y + 0.2, 0.1, FU_SLAT.lightened(0.12))
		"ivy":
			_kbox(c0, c1, 0.15, 0.8, g - 0.2, g + part[4], FU_LEAF)
			_kbox(c0 + 0.8, c1 - 1.4, 0.13, 0.55, g + part[4] - 0.05, g + part[4] + 0.7, FU_LEAF.lightened(0.08))
		"board":
			_kquad(c0, c1, g + part[3], g + part[4], 0.08, FU_FRAME)
			_kquad(c0 + 0.09, c1 - 0.09, g + part[3] + 0.09, g + part[4] - 0.09, 0.11, FU_NAVY)
			var m := (c0 + c1) * 0.5
			var h: float = float(part[4]) - float(part[3])
			var room := (c1 - c0) * 0.88
			kit_face(0.1)
			for l: Array in [[part[5], 0.5, 0.34, FU_CREAM], [part[6], 0.16, 0.2, FU_BEAK]]:
				var size := minf(h * float(l[2]), room / PixelFont.width(l[0]) * 7.0)
				kit_letters(l[0], m, g + float(part[3]) + h * float(l[1]), size, l[3], M_LAMP)
			kit_face(0.0)
		"awning":
			_kbox(c0, c1, 0.0, part[5], g + part[3], g + part[4], _fu_brand)
			_kquad(c0 + 0.1, c1 - 0.1, g + part[3] + 0.08, g + part[4] - 0.08, float(part[5]) + 0.03, _fu_brand, M_LAMP)
			kit_face(float(part[5]) + 0.03)
			kit_letters(_fu_name, (c0 + c1) * 0.72, g + part[3] + 0.11, 0.34, FU_WHITE, M_LAMP)
			kit_face(0.0)


# --- small things ------------------------------------------------------------------------------

func _fu_dress(d: Array) -> void:
	_fu_frame()
	var at := Vector2(d[1], d[2])
	var y := _fu_y(at)
	match d[0]:
		"atm":
			_lbox(at.x, at.y, 0.4, 0.5, y - 0.1, y + 2.1, FU_NAVY)
			_fu_side([at.x - 0.4, at.x + 0.4, at.y - 0.5, at.y + 0.5], "w")
			_kquad(0.15, 0.85, y + 1.05, y + 1.55, 0.03, FU_LAMP, M_LAMP)
			_kquad(0.15, 0.85, y + 1.7, y + 1.98, 0.03, FU_BEAK, M_LAMP)
		"umbrella":
			_umbrella(_wl(at), atan2(_a.x, _a.y), y, _fu_brand)
		"planter":
			_lbox(at.x, at.y, float(d[3]) * 0.5, float(d[4]) * 0.5, y - 0.1, y + 0.45, FU_WHITE)
			_lbox(at.x, at.y, float(d[3]) * 0.42, float(d[4]) * 0.46, y + 0.4, y + 1.15, FU_LEAF)
		"cabinet":
			# A switch cabinet: a dark foot, a cap, double doors with louvres on both long sides.
			var hu := float(d[3]) * 0.5
			var hv := float(d[4]) * 0.5
			var high := float(d[5])
			_lbox(at.x, at.y, hu, hv, y - 0.3, y + high, FU_WHITE)
			_lbox(at.x, at.y, hu + 0.04, hv + 0.04, y - 0.3, y + 0.15, FU_NAVY)
			_lbox(at.x, at.y, hu + 0.1, hv + 0.1, y + high, y + high + 0.1, FU_NAVY)
			var long_v := hv > hu
			var along := hv if long_v else hu
			for face in (["w", "e"] if long_v else ["n", "s"]):
				_fu_side([at.x - hu, at.x + hu, at.y - hv, at.y + hv], face)
				var leaves := maxi(2, roundi(along * 2.0 / 0.9))
				var step := along * 2.0 / leaves
				for k in leaves:
					_kquad(k * step + 0.05, (k + 1) * step - 0.05, y + 0.25, y + high - 0.12, 0.02, FU_WHITE.darkened(0.14))
					for r in 4:
						_kquad(k * step + 0.18, (k + 1) * step - 0.18, y + high - 0.8 + r * 0.14, y + high - 0.73 + r * 0.14, 0.035, FU_NAVY)
		"marker":
			_lbox(at.x, at.y, 0.16, 0.16, y - 0.1, y + 1.0, _fu_brand)
			_fu_side([at.x - 0.16, at.x + 0.16, at.y - 0.16, at.y + 0.16], "n")
			_ktri(0.06, y + 0.6, 0.06, y + 0.84, 0.28, y + 0.72, 0.03, FU_WHITE, M_LAMP)
