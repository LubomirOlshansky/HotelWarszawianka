extends "res://scripts/place.gd"
## The inside of Stadion Leguminy (F, 2026-12-24: the Legia and Torwar reel): what lies in the bowl that
## landmarks/ujazdow.gd `_build_legia` builds. Rows of green seats on both tiers with their aisles, the word
## in white seats across the east stand, the pitch with its mowing and all its markings, goals, dugouts and
## the boards round it.
##
## It is poured here and not built with the bowl because of winter: the roof keeps the snow off the seats and
## the pitch is heated, so in Zima both stay green, while building.gdshader snows on every face that looks
## up. The actors' material leaves DRY faces alone (its frost is for green FIXED ones only).
## Local frame: the pitch's middle on the ground, +x across it (east), +z along it (south), as stadium_match.gd,
## whose goals these are: the match's own stand in the same place.

const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const Match := preload("res://scripts/stadium_match.gd")

## models.gd's hero part with no glow (UV.y 0): its own colour, no frost and no snow in winter.
const DRY := 8.0

## The tiers of `_build_legia`: [half sizes, corner cut, height over the ground] of the first and last row, rows.
const TIERS: Array[Array] = [
	[[Vector2(38.0, 55.5), 3.0, 1.2], [Vector2(54.0, 71.0), 12.0, 9.5], 20],
	[[Vector2(57.0, 74.0), 13.0, 12.5], [Vector2(72.8, 93.2), 19.7, 22.0], 10],
]
const SEATS: Array[Color] = [Color("#2f7d4d"), Color("#2a7146")]
const RISER := Color("#1f5236")
const AISLE := Color("#b9bcb1")
const LETTERS := Color("#eef1ea")
const AISLE_GAP := 9.5
const RAIL := Color("#bfe3d2")

const TURF: Array[Color] = [Color("#4c8a3a"), Color("#5b9a45")]
const APRON := Color("#437a37")
const LINE := Color("#f4f5ef")
const LINE_W := 0.4
const PITCH := Vector2(34.0, 52.5)
const BOARDS: Array[Color] = [Color("#f1f3ee"), Color("#1f8a50"), Color("#f1f3ee"), Color("#e0b63c"), Color("#22282e"), Color("#c9473d")]

var _st: SurfaceTool


func build() -> void:
	var g: float = map.terrain_height(Match.CENTRE.x, Match.CENTRE.y)
	var frame := Match.frame(g)
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for t in TIERS.size():
		_tier(TIERS[t], t == 0)
	_letters("LEGUMINA")
	_pitch()
	_boards()
	_dugouts()
	var world := SurfaceTool.new()
	world.begin(Mesh.PRIMITIVE_TRIANGLES)
	Models.append_arrays(world, _st.commit_to_arrays(), frame)
	Models.append_arrays(world, Match.goals_arrays(), frame * Transform3D(Basis.IDENTITY, Vector3(0, Match.GRASS, 0)))
	pour(world, true, "LegiaBowl", Match.CENTRE)


## A flat face, turned to look along `n`.
func _face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	_st.set_color(col)
	_st.set_uv(Vector2(DRY, 0.0))
	_st.set_normal(n)
	# Godot's front faces are clockwise.
	var turned := (b - a).cross(c - a).dot(n) > 0.0
	for v: Vector3 in ([a, c, b, a, d, c] if turned else [a, b, c, a, c, d]):
		_st.add_vertex(v)


func _box(centre: Vector3, size: Vector3, col: Color) -> void:
	Models.box(_st, centre, size, col, DRY)


## A rectangle on the ground.
func _flat(x0: float, x1: float, z0: float, z1: float, y: float, col: Color) -> void:
	_face(Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), Vector3.UP, col)


## The chamfered ring of a tier at a share `k` of its depth, as `_legia_ring`.
static func ring(tier: Array, k: float) -> PackedVector2Array:
	var h: Vector2 = (tier[0][0] as Vector2).lerp(tier[1][0], k)
	var c := lerpf(tier[0][1], tier[1][1], k)
	return PackedVector2Array([Vector2(h.x, -h.y + c), Vector2(h.x, h.y - c), Vector2(h.x - c, h.y), Vector2(-h.x + c, h.y),
			Vector2(-h.x, h.y - c), Vector2(-h.x, -h.y + c), Vector2(-h.x + c, -h.y), Vector2(h.x - c, -h.y)])


static func _up(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


## A tier: every row a riser and a tread over the bowl's own slope, the two greens in turn, and pale
## aisles up it; the lower tier ends in a light rail before the boxes.
func _tier(tier: Array, lower: bool) -> void:
	var rows: int = tier[2]
	var y0: float = tier[0][2]
	var step: float = (float(tier[1][2]) - y0) / rows
	for r in rows:
		var a := ring(tier, float(r) / rows)
		var b := ring(tier, float(r + 1) / rows)
		var y := y0 + step * (r + 1) + 0.12
		for i in a.size():
			var j := (i + 1) % a.size()
			_face(_up(a[i], y - step), _up(a[j], y - step), _up(a[j], y), _up(a[i], y), _inward(a[i], a[j]), RISER)
			_face(_up(a[i], y), _up(a[j], y), _up(b[j], y), _up(b[i], y), Vector3.UP, SEATS[(r + i / 2) % 2])
	var first := ring(tier, 0.0)
	var last := ring(tier, 1.0)
	var rise := Vector3.UP * (step + 0.2)
	for i in first.size():
		var j := (i + 1) % first.size()
		var n := maxi(roundi(first[i].distance_to(first[j]) / AISLE_GAP), 1)
		var along := (first[j] - first[i]).normalized()
		for k in range(0, n + 1):
			var f := float(k) / n
			if k == 0 and first[i].distance_to(first[j]) < 20.0:
				continue
			var p := first[i].lerp(first[j], f)
			var q := last[i].lerp(last[j], f)
			var up := (Vector3(q.x - p.x, float(tier[1][2]) - y0, q.y - p.y)).cross(_up(along, 0.0)).normalized()
			_face(_up(p - along * 0.6, y0) + rise, _up(p + along * 0.6, y0) + rise, _up(q + along * 0.6, tier[1][2]) + rise,
					_up(q - along * 0.6, tier[1][2]) + rise, up if up.y > 0.0 else -up, AISLE)
		if lower:
			var top: float = tier[1][2]
			_face(_up(last[i], top), _up(last[j], top), _up(last[j], top + 1.0), _up(last[i], top + 1.0), _inward(last[i], last[j]), RAIL)


## The side of an edge of a ring round the middle that looks at the pitch.
static func _inward(a: Vector2, b: Vector2) -> Vector3:
	var n := (b - a).normalized().orthogonal()
	if n.dot((a + b) * 0.5) > 0.0:
		n = -n
	return Vector3(n.x, 0.0, n.y)


## The word in white seats across the lower tier of the east stand, read from the pitch: a letter's pixel is
## two rows high and PX wide, each run of pixels one pair of faces a row.
func _letters(word: String) -> void:
	const PX := 1.5
	var tier: Array = TIERS[0]
	var rows: int = tier[2]
	var y0: float = tier[0][2]
	var step: float = (float(tier[1][2]) - y0) / rows
	var lit := {}
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
		if not lit.has(row):
			lit[row] = []
		(lit[row] as Array).append(x))
	var z0 := -PixelFont.width(word) * PX * 0.5 - 6.0  # north of the middle: the roof hides the south end from the city
	var low := 2
	var last_row: int = lit.keys().max()
	for row: int in lit:
		var xs: Array = lit[row]
		xs.sort()
		var s: int = xs[0]
		for k in xs.size():
			if k + 1 < xs.size() and int(xs[k + 1]) == int(xs[k]) + 1:
				continue
			var za := z0 + s * PX
			var zb := z0 + (int(xs[k]) + 1) * PX
			if k + 1 < xs.size():
				s = xs[k + 1]
			for half in 2:
				var r := low + (last_row - row) * 2 + half
				var xa := lerpf(38.0, 54.0, float(r) / rows) - 0.03
				var xb := lerpf(38.0, 54.0, float(r + 1) / rows)
				var y := y0 + step * (r + 1) + 0.16
				_face(Vector3(xa, y - step, za), Vector3(xa, y - step, zb), Vector3(xa, y, zb), Vector3(xa, y, za), Vector3.LEFT, LETTERS.darkened(0.2))
				_face(Vector3(xa, y, za), Vector3(xa, y, zb), Vector3(xb, y, zb), Vector3(xb, y, za), Vector3.UP, LETTERS)


## The grass out to the boards, mown in stripes across, and the markings of a real pitch.
func _pitch() -> void:
	var y := Match.GRASS
	_flat(-37.4, 37.4, -55.0, 55.0, y - 0.03, APRON)
	for b in 12:
		var z := -PITCH.y + b * PITCH.y / 6.0
		_flat(-PITCH.x, PITCH.x, z, z + PITCH.y / 6.0, y, TURF[b % 2])
	y += 0.03
	var w := LINE_W * 0.5
	for s: float in [-1.0, 1.0]:
		_flat(s * PITCH.x - w, s * PITCH.x + w, -PITCH.y - w, PITCH.y + w, y, LINE)
		_flat(-PITCH.x, PITCH.x, s * PITCH.y - w, s * PITCH.y + w, y, LINE)
		for area: Vector2 in [Vector2(20.16, 16.5), Vector2(9.16, 5.5)]:
			var inner := s * (PITCH.y - area.y)
			_flat(-area.x, area.x, inner - w, inner + w, y, LINE)
			for x: float in [-area.x, area.x]:
				_flat(x - w, x + w, minf(inner, s * PITCH.y), maxf(inner, s * PITCH.y), y, LINE)
		var spot := s * (PITCH.y - 11.0)
		_flat(-0.35, 0.35, spot - 0.35, spot + 0.35, y, LINE)
		_arc(Vector2(0.0, spot), 9.15, PI * 0.5 + (PI if s > 0.0 else 0.0) - 0.926, 1.852, 8, y)
	_flat(-PITCH.x, PITCH.x, -w, w, y, LINE)
	_flat(-0.45, 0.45, -0.45, 0.45, y, LINE)
	_arc(Vector2.ZERO, 9.15, 0.0, TAU, 28, y)


func _arc(c: Vector2, r: float, from: float, sweep: float, n: int, y: float) -> void:
	for k in n:
		var a := Vector2.from_angle(from + sweep * k / n)
		var b := Vector2.from_angle(from + sweep * (k + 1) / n)
		_face(_up(c + a * (r - LINE_W * 0.5), y), _up(c + b * (r - LINE_W * 0.5), y), _up(c + b * (r + LINE_W * 0.5), y),
				_up(c + a * (r + LINE_W * 0.5), y), Vector3.UP, LINE)


## The boards round the grass, a colour every seven metres or so.
func _boards() -> void:
	for s: float in [-1.0, 1.0]:
		for k in 14:
			var z := -52.0 + (k + 0.5) * 104.0 / 14.0
			_box(Vector3(36.6 * s, 0.95, z), Vector3(0.25, 1.1, 104.0 / 14.0), BOARDS[(k * 5 + (2 if s > 0.0 else 0)) % BOARDS.size()])
		for k in 10:
			var x := -35.0 + (k + 0.5) * 7.0
			_box(Vector3(x, 0.95, 54.6 * s), Vector3(7.0, 1.1, 0.25), BOARDS[(k * 5 + 1) % BOARDS.size()])


## The two benches on the main stand's side, under curved clear roofs.
func _dugouts() -> void:
	for s: float in [-1.0, 1.0]:
		var c := Vector3(-35.4, 0.45, 11.0 * s)
		_box(c + Vector3(-0.5, 0.9, 0), Vector3(0.2, 1.8, 9.0), Color("#24523a"))
		_box(c + Vector3(0.1, 1.85, 0), Vector3(1.6, 0.14, 9.0), Color("#c9d6d6"))
		_box(c + Vector3(0.0, 0.35, 0), Vector3(0.7, 0.5, 8.4), Color("#20262c"))
