extends RefCounted
## The richer house parts for a camera behind the car (street_level.gd owns the houses and calls these; F
## 2026-12-24, "the ground floors nice, real places recognised, an effect of wow"). One part for one thing that
## makes a Warsaw house known from a passing car: shop windows with goods and a slanted sky in the glass, real
## arches, rusticated stone, window heads, glass and concrete office grids, long balconies, mansard roofs; and
## what stands in front: terraces with parasols, planters, hedges, lamps, trees, container stacks.
##
## Big simple shapes in flat colours: nothing under 4 cm, no texture, no material or light of its own. The way
## to use them is in the skill `race-street`.
##
## Every `xf` is a wall's or a thing's own frame: x to the right along the wall, y up, z out to the street.

const FineParts := preload("res://scripts/fine_parts.gd")
const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")

## The wall's face and its panes, as in street_level.gd (THICK, PANE).
const FACE := 0.5
const PANE := 0.14
const SKY := Color("#8fb0c4")
const STEEL := Color("#c9ced2")
const LEAF := Color("#4f7a3a")
const EARTH := Color("#4a4d50")
## What stands in a shop window: the colours of the goods, by kind.
const GOODS := {
	"cafe": ["#7a4a2c", "#e8d3a2", "#c5562f", "#f4efe2"], "clothes": ["#2c3a5c", "#b8443c", "#e9e2d2", "#4c7265"],
	"books": ["#b5432f", "#2f6285", "#d9a441", "#507a4a"], "plants": ["#4f8a3e", "#74a851", "#33632f", "#c9596f"],
	"bottles": ["#3c5a34", "#7c2f35", "#c9a24a", "#2b3b30"], "beauty": ["#e7b7bd", "#f6eee9", "#b98aa0", "#d8c6a4"],
	"office": ["#dfe3e4", "#5f7587", "#b9c3c9", "#3f4c57"], "art": ["#e9e4d8", "#d1602f", "#24486b", "#e2b13c"],
	"food": ["#c23b2c", "#e6a02e", "#5d8a3a", "#f1ead8"],
}


static func box(st: SurfaceTool, xf: Transform3D, centre: Vector3, size: Vector3, colour: Color, part := Models.FIXED) -> void:
	Props.obox(st, xf * centre, xf.basis, size, colour, part)


static func tri(st: SurfaceTool, xf: Transform3D, a: Vector3, b: Vector3, c: Vector3, colour: Color, part := Models.FIXED) -> void:
	var n := (b - a).cross(c - a).normalized()
	# The side that is seen: up, or out to the street (Props.tri winds it).
	if n.y < -0.3 or (absf(n.y) <= 0.3 and n.z < 0.0):
		n = -n
	Props.tri(st, xf * a, xf * b, xf * c, xf.basis * n, colour, part)


static func quad(st: SurfaceTool, xf: Transform3D, a: Vector3, b: Vector3, c: Vector3, d: Vector3, colour: Color, part := Models.FIXED) -> void:
	if FineParts.tools.has(st) and minf(a.distance_to(b), b.distance_to(c)) < FineParts.THIN:
		st = FineParts.cell(xf * a)
	tri(st, xf, a, b, c, colour, part)
	tri(st, xf, a, c, d, colour, part)


# --- glass -------------------------------------------------------------------------------------

## A shop's glass from `foot` to `head`, `ow` wide: a lit room with its goods on the sill, a slanted strip of sky
## across the pane, slim frames. `goods` a kind of GOODS ("" none).
static func shopfront(st: SurfaceTool, xf: Transform3D, ow: float, foot: float, head: float, fill: Color, frame: Color, goods: String, pitch := 1.7) -> void:
	var tall := head - foot
	if goods == "dark" or goods == "painting":
		_dark_glass(st, xf, ow, foot, head, fill, frame, goods == "painting", pitch)
		return
	box(st, xf, Vector3(0, foot + tall * 0.68, PANE), Vector3(ow, tall * 0.64, 0.06), fill, Models.LIT_WINDOW)
	box(st, xf, Vector3(0, foot + tall * 0.18, PANE), Vector3(ow, tall * 0.36, 0.06), fill.darkened(0.5))  # below the lamps: lit whole, a pane is one glowing sheet at night
	# The lamp strip under the ceiling.
	box(st, xf, Vector3(0, head - 0.3, PANE + 0.03), Vector3(ow * 0.92, 0.1, 0.05), fill.lightened(0.5), Models.LIT_WINDOW)
	var n := maxi(1, roundi(ow / pitch))
	if goods in GOODS:
		var tints: Array = GOODS[goods]
		for i in n:
			var cx := ow * ((i + 0.5) / n - 0.5)
			var w := ow / n
			match goods:
				"clothes":
					for k in 2:
						var x := cx + w * (k * 0.42 - 0.21)
						box(st, xf, Vector3(x, foot + 0.95, PANE + 0.06), Vector3(0.4, 0.75, 0.08), Color(str(tints[(i + k) % 4])))
						box(st, xf, Vector3(x, foot + 0.35, PANE + 0.06), Vector3(0.24, 0.5, 0.06), Color(str(tints[(i + k + 2) % 4])))
						box(st, xf, Vector3(x, foot + 1.45, PANE + 0.06), Vector3(0.2, 0.22, 0.08), Color("#d9c3a8"))
				"books", "bottles", "food", "beauty":
					for r in 2:
						box(st, xf, Vector3(cx, foot + 0.32 + r * 0.62, PANE + 0.05), Vector3(w * 0.86, 0.05, 0.08), Color("#5a4636"))
						for k in 4:
							var tall_k: float = [0.38, 0.3, 0.42, 0.26][(k + i + r) % 4]
							box(st, xf, Vector3(cx + w * (k * 0.2 - 0.3), foot + 0.35 + r * 0.62 + tall_k * 0.5, PANE + 0.06), Vector3(w * 0.13, tall_k, 0.07), Color(str(tints[(k + i * 2 + r) % 4])))
				"plants":
					for k in 3:
						var size_k: float = [0.9, 0.6, 1.2][(k + i) % 3]
						box(st, xf, Vector3(cx + w * (k * 0.3 - 0.3), foot + size_k * 0.5, PANE + 0.06), Vector3(w * 0.26, size_k, 0.08), Color(str(tints[(k + i) % 4])))
				"art":
					box(st, xf, Vector3(cx, foot + tall * 0.45, PANE + 0.05), Vector3(w * 0.62, tall * 0.5, 0.05), Color(str(tints[0])))
					box(st, xf, Vector3(cx - w * 0.08, foot + tall * 0.42, PANE + 0.08), Vector3(w * 0.3, tall * 0.26, 0.04), Color(str(tints[1 + i % 3])))
				_:
					# Tables with people's backs left out: a counter, a chair, a hanging lamp.
					box(st, xf, Vector3(cx, foot + 0.42, PANE + 0.06), Vector3(w * 0.62, 0.84, 0.07), Color(str(tints[i % 4])).darkened(0.15))
					box(st, xf, Vector3(cx, head - 0.72, PANE + 0.06), Vector3(0.05, 0.6, 0.04), Color("#26282c"))
					box(st, xf, Vector3(cx, head - 1.05, PANE + 0.07), Vector3(0.42, 0.22, 0.08), Color(str(tints[(i + 1) % 4])), Models.LIT_WINDOW)
	# The sky in the glass: one slanted strip over every other pane.
	for i in range(0, n, 2):
		var l := ow * (float(i) / n - 0.5) + 0.1
		var w := ow / n - 0.2
		var z := PANE + 0.105
		quad(st, xf, Vector3(l + w * 0.45, foot + 0.1, z), Vector3(l + w * 0.62, foot + 0.1, z), Vector3(l + w * 0.95, head - 0.1, z), Vector3(l + w * 0.78, head - 0.1, z), fill.lerp(SKY.lightened(0.35), 0.65))
	for i in n + 1:
		box(st, xf, Vector3(ow * (float(i) / n - 0.5), (foot + head) * 0.5, PANE + 0.12), Vector3(0.09, tall, 0.12), frame)
	for y: float in [foot + 0.06, head - 0.06, foot + tall * 0.8]:
		box(st, xf, Vector3(0, y, PANE + 0.12), Vector3(ow, 0.1, 0.1), frame)


## A shopfront's `goods` "dark": quiet, nearly black glass with a faint slant of light in every third pane;
## "painting": the same with one lit canvas far inside.
static func _dark_glass(st: SurfaceTool, xf: Transform3D, ow: float, foot: float, head: float, fill: Color, frame: Color, art: bool, pitch: float) -> void:
	var mid := (foot + head) * 0.5
	var tall := head - foot
	var n := maxi(1, roundi(ow / pitch))
	# Closed for the night: one in three has a light left on, or a dark front would be the brightest on the street.
	var on := art or int(absf(xf.origin.x + xf.origin.z)) % 3 == 0
	pane(st, xf, Vector3(0, mid, PANE + 0.03), ow, tall, fill, Models.LIT_WINDOW if on else Models.FIXED)
	pane(st, xf, Vector3(0, foot + tall * 0.14, PANE + 0.04), ow, tall * 0.28, fill.darkened(0.3))
	for i in range(1, n, 3):
		var l := ow * (float(i) / n - 0.5)
		var w := ow / n
		quad(st, xf, Vector3(l + w * 0.2, foot, PANE + 0.05), Vector3(l + w * 0.5, foot, PANE + 0.05), Vector3(l + w * 0.95, head, PANE + 0.05), Vector3(l + w * 0.65, head, PANE + 0.05), fill.lerp(SKY, 0.17))
	if art:
		pane(st, xf, Vector3(ow * 0.12, foot + tall * 0.6, PANE + 0.06), 1.25, 1.0, Color("#3a2a1c"))
		pane(st, xf, Vector3(ow * 0.12, foot + tall * 0.6, PANE + 0.07), 1.1, 0.85, Color("#e07a32"), Models.LIT_SIGN)
		pane(st, xf, Vector3(ow * 0.12 - 0.15, foot + tall * 0.57, PANE + 0.08), 0.4, 0.42, Color("#f3c46a"), Models.LIT_SIGN)
	for i in n + 1:
		box(st, xf, Vector3(ow * (float(i) / n - 0.5), mid, PANE + 0.12), Vector3(0.06, tall, 0.12), frame)
	for y: float in [foot + 0.05, head - 0.05]:
		box(st, xf, Vector3(0, y, PANE + 0.12), Vector3(ow, 0.1, 0.1), frame)


## Glass with the sky in it, for the floors of an office: `cols` by `rows` panes in four blues, mullions `fin` m deep.
static func curtain(st: SurfaceTool, xf: Transform3D, long: float, low: float, high: float, cols: int, rows: int, glass: Color, bar: Color, fin: float, seed_n: int) -> void:
	var pw := long / cols
	var ph := (high - low) / rows
	for r in rows:
		for c in cols:
			var k := (c * 7 + r * 5 + (c / 3) * 11 + seed_n) % 9
			var tint := glass.lightened(0.22) if k < 2 else glass.darkened(0.2) if k > 6 else glass.lightened(0.08) if k % 2 == 0 else glass
			var lit := (c * 3 + r * 7 + seed_n) % 6 == 0
			box(st, xf, Vector3(pw * (c + 0.5), low + ph * (r + 0.5), FACE - 0.1), Vector3(pw, ph, 0.1), tint, Models.LIT_WINDOW if lit else Models.FIXED)
		box(st, xf, Vector3(long * 0.5, low + ph * r + 0.1, FACE), Vector3(long, 0.2, 0.16), bar)
	for c in cols + 1:
		box(st, xf, Vector3(pw * c, (low + high) * 0.5, FACE + fin * 0.5 - 0.05), Vector3(0.09, high - low, fin + 0.1), bar)


## Concrete or stone fins and slabs with the glass deep between them (the office over Hala Koszyki).
static func grid(st: SurfaceTool, xf: Transform3D, long: float, low: float, high: float, cols: int, rows: int, wall: Color, glass: Color, rib := 0.42) -> void:
	var pw := long / cols
	var ph := (high - low) / rows
	box(st, xf, Vector3(long * 0.5, (low + high) * 0.5, 0.1), Vector3(long, high - low, 0.1), glass.darkened(0.25))
	for r in rows:
		for c in cols:
			var lit := (c * 5 + r * 3) % 7 == 0
			box(st, xf, Vector3(pw * (c + 0.5), low + ph * (r + 0.52), 0.17), Vector3(pw - rib, ph * 0.72, 0.06), glass.lightened(0.12 * ((c + r) % 3)), Models.LIT_WINDOW if lit else Models.FIXED)
	for r in rows + 1:
		box(st, xf, Vector3(long * 0.5, low + ph * r, FACE * 0.5), Vector3(long, rib, FACE), wall.darkened(0.05))
	for c in cols + 1:
		box(st, xf, Vector3(clampf(pw * c, rib * 0.5, long - rib * 0.5), (low + high) * 0.5, FACE * 0.5 + 0.06), Vector3(rib, high - low, FACE + 0.12), wall)


# --- stone -------------------------------------------------------------------------------------

## The wall over a real arch: `ow` wide, springing from `spring` to its top at `head`, filled up to `top`.
static func arch(st: SurfaceTool, xf: Transform3D, ow: float, spring: float, head: float, colour: Color, deep := FACE) -> void:
	var r := ow * 0.5
	var steps := 6
	for s: float in [-1.0, 1.0]:
		for i in steps:
			var a := PI * 0.5 * i / steps
			var b := PI * 0.5 * (i + 1) / steps
			var p := Vector3(s * r * cos(a), spring + (head - spring) * sin(a), deep)
			var q := Vector3(s * r * cos(b), spring + (head - spring) * sin(b), deep)
			tri(st, xf, p, q, Vector3(s * r, head, deep), colour)
			var back := Vector3(0, 0, -deep + PANE)
			# The arch's own underside, in its shade.
			var dark := colour.darkened(0.3)
			var n := Vector3(-s * cos((a + b) * 0.5), -sin((a + b) * 0.5), 0)
			for t: Array in [[p, q, q + back], [p, q + back, p + back]]:
				var u: Vector3 = t[0]
				var v: Vector3 = t[1]
				var w: Vector3 = t[2]
				if (v - u).cross(w - u).dot(n) < 0.0:
					v = t[2]
					w = t[1]
				Props.tri(st, xf * u, xf * v, xf * w, xf.basis * n, dark)


## The bars of an arched window's head: a fan of `n` rays.
static func fan(st: SurfaceTool, xf: Transform3D, ow: float, spring: float, head: float, frame: Color, n := 3) -> void:
	for i in n:
		var a := PI * (i + 1.0) / (n + 1)
		var tip := Vector3(cos(a) * ow * 0.5, (head - spring) * sin(a), 0)
		var turn := Transform3D(Basis(Vector3.BACK, atan2(tip.y, tip.x)), Vector3(tip.x * 0.5, spring + tip.y * 0.5, PANE + 0.09))
		box(st, xf * turn, Vector3.ZERO, Vector3(tip.length(), 0.08, 0.07), frame)


## Stone courses: dark joints across a wall from `a` to `b` (m along it), `low` to `high`, every `course` m.
static func courses(st: SurfaceTool, xf: Transform3D, a: float, b: float, low: float, high: float, colour: Color, course := 0.62) -> void:
	var y := low + course
	while y < high - 0.15:
		box(st, xf, Vector3((a + b) * 0.5, y, FACE + 0.012), Vector3(b - a, 0.055, 0.03), colour)
		y += course


## Over a window: "hood" a ledge, "pediment" a low gable, "round" a shallow bow, "key" a stone in the middle.
static func head_piece(st: SurfaceTool, xf: Transform3D, kind: String, w: float, y: float, trim: Color) -> void:
	match kind:
		"hood":
			box(st, xf, Vector3(0, y + 0.26, FACE + 0.12), Vector3(w + 0.5, 0.13, 0.26), trim)
			box(st, xf, Vector3(0, y + 0.13, FACE + 0.04), Vector3(w + 0.3, 0.14, 0.1), trim.darkened(0.08))
		"pediment", "round":
			box(st, xf, Vector3(0, y + 0.16, FACE + 0.1), Vector3(w + 0.55, 0.12, 0.24), trim)
			var half := w * 0.5 + 0.28
			var up := 0.5 if kind == "pediment" else 0.36
			var pts: Array[Vector2] = [Vector2(-half, 0), Vector2(0, up), Vector2(half, 0)]
			if kind == "round":
				pts = [Vector2(-half, 0), Vector2(-half * 0.55, up * 0.85), Vector2(0, up), Vector2(half * 0.55, up * 0.85), Vector2(half, 0)]
			for i in pts.size() - 1:
				var p: Vector2 = pts[i]
				var q: Vector2 = pts[i + 1]
				var mid := (p + q) * 0.5
				box(st, xf * Transform3D(Basis(Vector3.BACK, (q - p).angle()), Vector3(mid.x, y + 0.24 + mid.y, FACE + 0.12)), Vector3.ZERO, Vector3(p.distance_to(q) + 0.06, 0.11, 0.28), trim)
				tri(st, xf, Vector3(p.x, y + 0.22 + p.y, FACE + 0.05), Vector3(q.x, y + 0.22 + q.y, FACE + 0.05), Vector3(0, y + 0.2, FACE + 0.05), trim.darkened(0.14))
		"key":
			box(st, xf, Vector3(0, y + 0.18, FACE + 0.07), Vector3(0.34, 0.46, 0.16), trim)


## Cornerstones up both ends of a front.
static func quoins(st: SurfaceTool, xf: Transform3D, long: float, low: float, high: float, colour: Color) -> void:
	var y := low
	var k := 0
	while y < high - 0.4:
		var w := 0.85 if k % 2 == 0 else 0.55
		for x: float in [w * 0.5, long - w * 0.5]:
			box(st, xf, Vector3(x, y + 0.24, FACE + 0.04), Vector3(w, 0.44, 0.1), colour)
		y += 0.52
		k += 1


## A stepped cornice with its little blocks: the edge that makes a tenement's top.
static func cornice(st: SurfaceTool, xf: Transform3D, long: float, y: float, trim: Color, deep: float) -> void:
	box(st, xf, Vector3(long * 0.5, y - 0.12, FACE + deep * 0.5), Vector3(long, 0.24, deep), trim)
	box(st, xf, Vector3(long * 0.5, y - 0.36, FACE + deep * 0.3), Vector3(long, 0.24, deep * 0.6), trim.darkened(0.08))
	var n := maxi(2, roundi(long / 1.1))
	for i in n:
		box(st, xf, Vector3(long * (i + 0.5) / n, y - 0.6, FACE + deep * 0.22), Vector3(0.26, 0.26, deep * 0.44), trim)


## A steep roof over the front from `y`, `up` m high, with `n` dormers.
static func mansard(st: SurfaceTool, xf: Transform3D, long: float, y: float, up: float, colour: Color, n: int, frame: Color) -> void:
	var back := up * 0.55
	quad(st, xf, Vector3(0, y, FACE), Vector3(long, y, FACE), Vector3(long, y + up, FACE - back), Vector3(0, y + up, FACE - back), colour)
	for i in n:
		var x := long * (i + 0.5) / n
		box(st, xf, Vector3(x, y + up * 0.42, FACE - 0.45), Vector3(1.5, up * 0.72, 1.0), colour.lightened(0.1))
		box(st, xf, Vector3(x, y + up * 0.42, FACE + 0.07), Vector3(1.0, up * 0.5, 0.06), Color("#3f5263"))
		box(st, xf, Vector3(x, y + up * 0.42, FACE + 0.11), Vector3(0.08, up * 0.5, 0.05), frame)
		box(st, xf, Vector3(x, y + up * 0.82, FACE - 0.4), Vector3(1.75, 0.12, 1.2), colour.darkened(0.2))


# --- on the wall -------------------------------------------------------------------------------

## A cloth awning `w` wide, its back edge at `y`, reaching `deep` m out; `tints` one colour or stripes.
static func awning(st: SurfaceTool, xf: Transform3D, w: float, y: float, deep: float, tints: Array) -> void:
	var n := 1 if tints.size() == 1 else maxi(3, roundi(w / 0.55))
	for i in n:
		var a := w * (float(i) / n - 0.5)
		var b := w * (float(i + 1) / n - 0.5)
		var c := Color(str(tints[i % tints.size()]))
		quad(st, xf, Vector3(a, y, FACE + 0.02), Vector3(b, y, FACE + 0.02), Vector3(b, y - deep * 0.42, FACE + deep), Vector3(a, y - deep * 0.42, FACE + deep), c)
		box(st, xf, Vector3((a + b) * 0.5, y - deep * 0.42 - 0.13, FACE + deep), Vector3(b - a, 0.26, 0.05), c.darkened(0.08))


## A balcony: its slab, and a front of iron bars, a solid white panel or glass.
static func balcony(st: SurfaceTool, xf: Transform3D, y: float, w: float, deep: float, kind: String, colour: Color) -> void:
	if kind == "panels" or kind == "stone":
		_balcony_more(st, xf, y, w, deep, kind, colour)
		return
	box(st, xf, Vector3(0, y - 0.1, FACE + deep * 0.5), Vector3(w, 0.2, deep), colour.darkened(0.1) if kind != "iron" else Color("#b9b2a4"))
	if kind == "iron":
		box(st, xf, Vector3(0, y + 1.0, FACE + deep), Vector3(w, 0.07, 0.07), Color("#26282c"))
		var n := maxi(4, roundi(w / 0.4))
		for i in n + 1:
			box(st, xf, Vector3(w * (float(i) / n - 0.5), y + 0.5, FACE + deep), Vector3(0.045, 0.98, 0.045), Color("#26282c"))
		for s: float in [-0.5, 0.5]:
			box(st, xf, Vector3(s * w, y + 1.0, FACE + deep * 0.5), Vector3(0.07, 0.07, deep), Color("#26282c"))
			box(st, xf, Vector3(s * w * 0.72, y - 0.38, FACE + deep * 0.28), Vector3(0.18, 0.4, deep * 0.5), Color("#a39c8e"))
		return
	box(st, xf, Vector3(0, y + 0.48, FACE + deep), Vector3(w, 0.96, 0.08), colour)
	box(st, xf, Vector3(0, y + 1.0, FACE + deep), Vector3(w, 0.07, 0.12), Color("#3a3d40"))
	for s: float in [-0.5, 0.5]:
		box(st, xf, Vector3(s * (w - 0.08), y + 0.48, FACE + deep * 0.5), Vector3(0.08, 0.96, deep), colour.darkened(0.12))


# --- on the pavement ---------------------------------------------------------------------------

## What stands in front of a house, `long` m of it along the street, its middle at `xf` (z to the road).
## False: no such thing.
static func stand(st: SurfaceTool, xf: Transform3D, kind: String, long: float, tint: Color) -> bool:
	match kind:
		"terrace":
			# A cafe's garden: planters to the road, tables, parasols.
			var n := maxi(1, roundi(long / 3.2))
			for i in n:
				var x := long * ((i + 0.5) / n - 0.5)
				box(st, xf, Vector3(x, 1.25, 0), Vector3(0.09, 2.5, 0.09), Color("#6b5a48"))
				for s: float in [-1.0, 1.0]:
					quad(st, xf, Vector3(x - 1.4, 2.3, s * 1.3), Vector3(x + 1.4, 2.3, s * 1.3), Vector3(x + 0.05, 2.85, 0), Vector3(x - 0.05, 2.85, 0), tint if s > 0.0 else tint.darkened(0.12))
					tri(st, xf, Vector3(x + s * 1.4, 2.3, 1.3), Vector3(x + s * 1.4, 2.3, -1.3), Vector3(x, 2.85, 0), tint.darkened(0.06))
				box(st, xf, Vector3(x, 0.74, 0.1), Vector3(0.95, 0.07, 0.8), Color("#8a6a48"))
				box(st, xf, Vector3(x, 0.36, 0.1), Vector3(0.1, 0.72, 0.1), Color("#2b2d30"))
				for s: float in [-1.0, 1.0]:
					box(st, xf, Vector3(x + s * 0.85, 0.45, 0.1), Vector3(0.45, 0.08, 0.45), Color("#3c4146"))
					box(st, xf, Vector3(x + s * 1.05, 0.72, 0.1), Vector3(0.07, 0.55, 0.45), Color("#3c4146"))
			for i in n:
				_planter(st, xf * Transform3D(Basis.IDENTITY, Vector3(long * ((i + 0.5) / n - 0.5), 0, 1.45)), long / n - 0.5, 0.5, i)
		"planters":
			var n := maxi(1, roundi(long / 2.6))
			for i in n:
				_planter(st, xf * Transform3D(Basis.IDENTITY, Vector3(long * ((i + 0.5) / n - 0.5), 0, 0)), long / n - 0.45, 0.55, i)
		"hedge":
			box(st, xf, Vector3(0, 0.42, 0), Vector3(long, 0.84, 0.8), LEAF)
			box(st, xf, Vector3(0, 0.88, 0), Vector3(long - 0.2, 0.12, 0.6), LEAF.lightened(0.14))
		"railing":
			box(st, xf, Vector3(0, 1.1, 0), Vector3(long, 0.07, 0.07), tint)
			box(st, xf, Vector3(0, 0.25, 0), Vector3(long, 0.05, 0.05), tint)
			var n := maxi(2, roundi(long / 0.5))
			for i in n + 1:
				box(st, xf, Vector3(long * (float(i) / n - 0.5), 0.55, 0), Vector3(0.05, 1.1, 0.05), tint)
		"pergola":
			# A steel frame over a yard's edge, green under it (the front yard of Hala Koszyki).
			var n := maxi(2, roundi(long / 3.4))
			for i in n + 1:
				for z: float in [-1.4, 1.4]:
					box(st, xf, Vector3(long * (float(i) / n - 0.5), 1.45, z), Vector3(0.13, 2.9, 0.13), Color("#1f2225"))
			box(st, xf, Vector3(0, 2.95, 0), Vector3(long + 0.6, 0.18, 3.4), Color("#26292d"))
			for i in n:
				var x := long * ((i + 0.5) / n - 0.5)
				_planter(st, xf * Transform3D(Basis.IDENTITY, Vector3(x, 0, 1.2)), long / n - 0.7, 1.0, i)
				box(st, xf, Vector3(x, 2.55, 0.0), Vector3(0.34, 0.3, 0.34), Color("#f2d28a"), Models.LIT_WINDOW)
		"containers":
			# A building site's blue office boxes, two high.
			var n := maxi(1, roundi(long / 6.1))
			for r in 2:
				for i in n:
					var x := long * ((i + 0.5) / n - 0.5)
					var w := long / n - 0.08
					box(st, xf, Vector3(x, 1.4 + r * 2.7, 0), Vector3(w, 2.62, 2.4), tint.lightened(0.06 * ((i + r) % 2)))
					for k in 9:
						box(st, xf, Vector3(x + w * (k / 8.0 - 0.5) * 0.96, 1.4 + r * 2.7, 1.22), Vector3(0.09, 2.3, 0.05), tint.darkened(0.16))
					for k in 2:
						box(st, xf, Vector3(x + w * (k * 0.46 - 0.23), 1.62 + r * 2.7, 1.25), Vector3(1.5, 1.15, 0.05), Color("#e9ecec"))
						box(st, xf, Vector3(x + w * (k * 0.46 - 0.23), 1.62 + r * 2.7, 1.28), Vector3(1.3, 0.95, 0.05), Color("#54687a"), Models.LIT_WINDOW if (i + k + r) % 3 == 0 else Models.FIXED)
		"hoarding":
			var n := maxi(1, roundi(long / 2.5))
			for i in n:
				box(st, xf, Vector3(long * ((i + 0.5) / n - 0.5), 1.1, 0), Vector3(long / n - 0.06, 2.2, 0.08), tint.darkened(0.07 * (i % 2)))
		"lamp":
			box(st, xf, Vector3(0, 0.45, 0), Vector3(0.36, 0.9, 0.36), Color("#24272a"))
			box(st, xf, Vector3(0, 3.4, 0), Vector3(0.16, 5.4, 0.16), Color("#24272a"))
			box(st, xf, Vector3(0, 6.05, 0.45), Vector3(0.1, 0.1, 1.0), Color("#24272a"))
			box(st, xf, Vector3(0, 5.75, 0.95), Vector3(0.42, 0.5, 0.42), Color("#f6e6b4"), Models.LIT_WINDOW)
			box(st, xf, Vector3(0, 6.04, 0.95), Vector3(0.56, 0.12, 0.56), Color("#24272a"))
		"scooters":
			var n := maxi(1, roundi(long / 0.9))
			for i in n:
				_scooter(st, xf * Transform3D(Basis(Vector3.UP, 0.25), Vector3(long * ((i + 0.5) / n - 0.5), 0, 0)), tint)
		"tree":
			box(st, xf, Vector3(0, 1.6, 0), Vector3(0.26, 3.2, 0.26), Color("#5a4a3c"))
			_blob(st, xf * Transform3D(Basis.IDENTITY, Vector3(0, 4.7, 0)), Vector3(long * 0.5, 2.1, long * 0.5), tint)
			_blob(st, xf * Transform3D(Basis(Vector3.UP, 0.7), Vector3(long * 0.2, 3.7, long * 0.12)), Vector3(long * 0.32, 1.3, long * 0.32), tint.darkened(0.1))
		"column":
			# The advert column with its cap.
			for k in 8:
				var a := TAU * k / 8.0
				var own := xf * Transform3D(Basis(Vector3.UP, a), Vector3.ZERO)
				box(st, own, Vector3(0, 1.55, 0.6), Vector3(0.52, 2.4, 0.06), [tint, Color("#e9e2d2"), Color("#2c4a66"), Color("#d9a441")][k % 4])
			box(st, xf, Vector3(0, 0.2, 0), Vector3(1.35, 0.4, 1.35), Color("#2a2d30"))
			box(st, xf, Vector3(0, 2.9, 0), Vector3(1.5, 0.3, 1.5), Color("#2a2d30"))
		_:
			return stand_more(st, xf, kind, long, tint)
	return true


static func _planter(st: SurfaceTool, xf: Transform3D, w: float, green: float, k: int) -> void:
	box(st, xf, Vector3(0, 0.3, 0), Vector3(w, 0.6, 0.55), EARTH)
	var n := maxi(2, roundi(w / 0.55))
	for i in n:
		var h: float = green * [0.8, 1.2, 0.95][(i + k) % 3]
		box(st, xf, Vector3(w * ((i + 0.5) / n - 0.5), 0.6 + h * 0.5, 0), Vector3(w / n * 0.92, h, 0.46), LEAF.lightened(0.09 * ((i + k) % 3)))


static func _scooter(st: SurfaceTool, xf: Transform3D, tint: Color) -> void:
	box(st, xf, Vector3(0, 0.16, 0), Vector3(0.16, 0.1, 1.0), Color("#24272a"))
	box(st, xf, Vector3(0, 0.62, 0.48), Vector3(0.08, 1.05, 0.08), tint)
	box(st, xf, Vector3(0, 1.14, 0.48), Vector3(0.5, 0.06, 0.06), Color("#24272a"))
	for z: float in [-0.5, 0.52]:
		box(st, xf, Vector3(0, 0.13, z), Vector3(0.07, 0.26, 0.26), Color("#17181c"))


## A crown of eight flat faces.
static func _blob(st: SurfaceTool, xf: Transform3D, r: Vector3, colour: Color) -> void:
	var ring := 6
	for i in ring:
		var a := TAU * i / ring
		var b := TAU * (i + 1) / ring
		var p := Vector3(cos(a) * r.x, 0, sin(a) * r.z)
		var q := Vector3(cos(b) * r.x, 0, sin(b) * r.z)
		for s: float in [-1.0, 1.0]:
			var tip := Vector3(0, s * r.y, 0)
			var n := (p + q + tip).normalized()
			var u := p
			var v := q
			if (v - u).cross(tip - u).dot(n) < 0.0:
				u = q
				v = p
			Props.tri(st, xf * u, xf * v, xf * tip, xf.basis * n, colour.lightened(0.08 * (i % 3)) if s > 0.0 else colour.darkened(0.12))


# --- Koszykowa east: Hala Koszyki's gate, painted walls, small street things ------------------

const KOS_STONE := Color("#ecdcae")
const KOS_LIGHT := Color("#fbf0d2")
const KOS_GRANITE := Color("#9d978c")
const KOS_BRICK := Color("#d2683a")
const KOS_GREEN := Color("#2f8458")


## A flat many-sided patch, its corners in order round it, `z` out of the frame.
static func patch(st: SurfaceTool, xf: Transform3D, pts: Array, z: float, colour: Color, part := Models.FIXED) -> void:
	for i in range(1, pts.size() - 1):
		var a: Vector2 = pts[0]
		var b: Vector2 = pts[i]
		var c: Vector2 = pts[i + 1]
		tri(st, xf, Vector3(a.x, a.y, z), Vector3(b.x, b.y, z), Vector3(c.x, c.y, z), colour, part)


static func disc(st: SurfaceTool, xf: Transform3D, at: Vector2, r: Vector2, z: float, colour: Color, sides := 10, part := Models.FIXED) -> void:
	var pts: Array = []
	for k in sides:
		pts.append(at + Vector2(cos(TAU * k / sides) * r.x, sin(TAU * k / sides) * r.y))
	patch(st, xf, pts, z, colour, part)


## One 1909 gate of Hala Koszyki, 13.2 m wide, the wall's left end at the frame's foot: one great arch of green
## iron lattice over an entrance and two shops, a stepped gable with its cartouche, pylons with brick panels.
## `row`: `shops`: two of {goods, paint, ink}, left and right. It stands before the city's own model of the gate.
static func koszyki_gate(st: SurfaceTool, wall: Transform3D, row: Dictionary) -> void:
	var xf := wall * Transform3D(Basis.IDENTITY, Vector3(6.6, 0, 0))
	var wide := 4.55
	var spring := 5.55
	var rise := 4.75
	var crown := func(x: float) -> float: return spring + rise * sqrt(maxf(0.0, 1.0 - x * x / (wide * wide)))
	var gable := func(x: float) -> float: return 12.1 - 1.2 * pow(clampf((absf(x) - 1.7) / 2.9, 0.0, 1.0), 1.5)
	var steps := 14
	var glass := Color("#a3c9c0")
	var iron := KOS_GREEN.lightened(0.18)
	# The big window's panes lie shallow: seen aslant from the street, deep ones hide behind the stone.
	var pane := 0.36
	for i in steps:
		# Even steps of the angle, so that the arch's feet are round too.
		var a := -cos(PI * i / steps) * wide
		var b := -cos(PI * (i + 1.0) / steps) * wide
		var p := Vector2(a, crown.call(a))
		var q := Vector2(b, crown.call(b))
		quad(st, xf, Vector3(p.x, p.y, FACE), Vector3(q.x, q.y, FACE), Vector3(b, gable.call(b), FACE), Vector3(a, gable.call(a), FACE), KOS_STONE)
		# The glass, lighter low down where the hall's light is.
		var pm := lerpf(5.3, p.y, 0.5)
		var qm := lerpf(5.3, q.y, 0.5)
		quad(st, xf, Vector3(a, 5.3, pane), Vector3(b, 5.3, pane), Vector3(b, qm, pane), Vector3(a, pm, pane), glass, Models.LIT_WINDOW)
		quad(st, xf, Vector3(a, pm, pane), Vector3(b, qm, pane), Vector3(q.x, q.y, pane), Vector3(p.x, p.y, pane), glass.darkened(0.16), Models.LIT_WINDOW)
		# The iron rim has real depth in front of the stone arch.
		var centre := Vector2(0, spring)
		var outer_p := centre + (p - centre) * 1.09
		var outer_q := centre + (q - centre) * 1.09
		quad(st, xf, Vector3(p.x, p.y, 0.61), Vector3(q.x, q.y, 0.61), Vector3(outer_q.x, outer_q.y, 0.61), Vector3(outer_p.x, outer_p.y, 0.61), KOS_LIGHT)
		quad(st, xf, Vector3(outer_p.x, outer_p.y, FACE), Vector3(outer_p.x, outer_p.y, 0.61), Vector3(outer_q.x, outer_q.y, 0.61), Vector3(outer_q.x, outer_q.y, FACE), KOS_STONE)
		var mid := centre + ((p + q) * 0.5 - centre) * 0.965
		var rim := xf * Transform3D(Basis(Vector3.BACK, (q - p).angle()), Vector3(mid.x, mid.y, 0.59))
		box(st, rim, Vector3.ZERO, Vector3(p.distance_to(q) * 0.965 + 0.06, 0.27, 0.39), iron)
		box(st, rim, Vector3(0, 0, 0.195), Vector3(p.distance_to(q) * 0.965 + 0.07, 0.08, 0.08), iron.lightened(0.13))
	# The sky in the glass.
	for x: float in [-3.5, -0.9, 2.5]:
		quad(st, xf, Vector3(x, 5.7, pane + 0.02), Vector3(x + 0.45, 5.7, pane + 0.02), Vector3(x + 1.0, 8.6, pane + 0.02), Vector3(x + 0.55, 8.6, pane + 0.02), Color("#c4dcdc"))
	# The iron lattice.
	for x: float in [-0.95, -0.48, 0.0, 0.48, 0.95, 2.6, 3.08, 3.56, 4.04, -2.6, -3.08, -3.56, -4.04]:
		var top: float = crown.call(x) - 0.2
		box(st, xf, Vector3(x, (5.4 + top) * 0.5, pane + 0.07), Vector3(0.07, top - 5.4, 0.08), KOS_GREEN)
	for y: float in [6.3, 7.15, 8.0, 8.85]:
		var half := wide * sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, y - spring) / rise, 2.0)))
		box(st, xf, Vector3(0, y, pane + 0.09), Vector3(half * 2.0 - 0.2, 0.14 if y == 7.15 else 0.07, 0.08), KOS_GREEN)
	# The horizontal coping blocks climb from the pylon into the cartouche.
	var coping_top: Array[float] = [12.38, 12.18, 11.94, 11.66, 11.37]
	for s: float in [-1.0, 1.0]:
		box(st, xf, Vector3(s * 4.67, 7.98, 0.26), Vector3(0.26, 5.76, 0.46), KOS_STONE)
		for i in coping_top.size():
			var a := 1.58 + 0.64 * i
			var b := a + 0.64
			var top := coping_top[i]
			var low: float = gable.call(b) - 0.16
			var x := s * (a + b) * 0.5
			box(st, xf, Vector3(x, (low + top) * 0.5 - 0.07, 0.37), Vector3(0.64, top - low - 0.14, 0.53), KOS_STONE.darkened(0.08))
			box(st, xf, Vector3(x, top - 0.07, 0.37), Vector3(0.67, 0.14, 0.7), KOS_LIGHT)
	box(st, xf, Vector3(0, 12.0, 0.38), Vector3(3.45, 1.7, 0.78), KOS_STONE.lightened(0.05))
	box(st, xf, Vector3(0, 12.92, 0.38), Vector3(3.65, 0.23, 0.98), KOS_LIGHT)
	_kos_stone_head(st, xf, 0.36, [Vector3(13.02, 1.47, 0.43), Vector3(13.4, 1.25, 0.41), Vector3(13.71, 0.9, 0.36), Vector3(13.94, 0.47, 0.29), Vector3(14.02, 0.24, 0.22)])
	var shield: Array[Vector2] = [Vector2(-0.71, 12.69), Vector2(-0.58, 11.65), Vector2(0.0, 11.03), Vector2(0.58, 11.65), Vector2(0.71, 12.69), Vector2(0.0, 12.95)]
	patch(st, xf, shield, 0.89, KOS_LIGHT)
	for i in shield.size():
		var p := shield[i]
		var q := shield[(i + 1) % shield.size()]
		var edge := xf * Transform3D(Basis(Vector3.BACK, (p - q).angle()), Vector3(q.x, q.y, 0))
		var length := p.distance_to(q)
		quad(st, edge, Vector3(0, 0, 0.48), Vector3(length, 0, 0.48), Vector3(length, 0, 0.89), Vector3(0, 0, 0.89), KOS_STONE.darkened(0.14))
	patch(st, xf, [Vector2(-0.52, 12.56), Vector2(-0.41, 11.74), Vector2(0.0, 11.31), Vector2(0.41, 11.74), Vector2(0.52, 12.56), Vector2(0.0, 12.76)], 0.91, KOS_STONE.darkened(0.16))
	disc(st, xf, Vector2(0, 12.1), Vector2(0.31, 0.41), 0.94, KOS_LIGHT, 8)
	for s: float in [-1.0, 1.0]:
		_boss(st, xf, Vector3(s * 1.1, 12.04, 0.78), Vector2(0.43, 0.56))
		_boss(st, xf, Vector3(s * 0.62, 11.0, FACE + 0.12), Vector2(0.5, 0.32))
	# The two piers through the arch down to the street, carved fruit on them.
	for s: float in [-1.0, 1.0]:
		var x := s * 1.76
		box(st, xf, Vector3(x, 2.6, 0.36), Vector3(0.66, 5.4, 0.44), KOS_STONE)
		box(st, xf, Vector3(x, 7.6, 0.32), Vector3(0.5, 4.9, 0.46), KOS_STONE)
		box(st, xf, Vector3(x, 0.5, 0.46), Vector3(1.0, 1.0, 0.84), KOS_GRANITE)
		box(st, xf, Vector3(x, 1.05, 0.46), Vector3(0.9, 0.16, 0.74), KOS_LIGHT)
		box(st, xf, Vector3(x, 5.6, 0.42), Vector3(0.78, 0.6, 0.6), KOS_LIGHT)
		box(st, xf, Vector3(x, 9.6, 0.42), Vector3(0.74, 0.7, 0.4), KOS_LIGHT)
		for k in 3:
			_boss(st, xf, Vector3(x + 0.14 * (k % 2) - 0.07, 3.8 - k * 0.44, 0.66), Vector2(0.36 - 0.07 * k, 0.32))
	# The ledge under the arch, its little brackets, the green balcony railings.
	for bay: Vector3 in [Vector3(-3.32, 2.4, 0.95), Vector3(0.0, 3.0, 0.99), Vector3(3.32, 2.4, 0.95)]:
		var at := bay.x
		var w := bay.y
		var z := bay.z
		box(st, xf, Vector3(at, 5.2, z * 0.5), Vector3(w, 0.26, z), KOS_LIGHT)
		for k in 6:
			box(st, xf, Vector3(at + w * ((k + 0.5) / 6.0 - 0.5), 4.97, z * 0.5 - 0.05), Vector3(0.16, 0.2, z - 0.12), KOS_STONE.darkened(0.12))
		var n := roundi(w / 0.34)
		for k in n + 1:
			box(st, xf, Vector3(at + w * (float(k) / n - 0.5), 5.78, z - 0.06), Vector3(0.075, 0.9, 0.075), iron)
		for y: float in [5.42, 6.24]:
			box(st, xf, Vector3(at, y, z - 0.06), Vector3(w + 0.06, 0.09, 0.09), iron)
			for s: float in [-1.0, 1.0]:
				box(st, xf, Vector3(at + s * w * 0.5, y, (z + 0.4) * 0.5), Vector3(0.08, 0.08, z - 0.51), iron)
		for k in 10:
			var a := TAU * k / 10.0
			var b := TAU * (k + 1) / 10.0
			var p := Vector2(0.43 * cos(a), 0.36 * sin(a))
			var q := Vector2(0.43 * cos(b), 0.36 * sin(b))
			quad(st, xf, Vector3(at + p.x, 5.84 + p.y, z), Vector3(at + q.x, 5.84 + q.y, z), Vector3(at + q.x * 0.77, 5.84 + q.y * 0.77, z), Vector3(at + p.x * 0.77, 5.84 + p.y * 0.77, z), iron.lightened(0.12))
	# The entrance keeps the same arch opening, with a shaded reveal, tile and one globe.
	var passage := xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.1))
	box(st, xf, Vector3(0, 4.65, 0.38), Vector3(2.9, 0.9, 0.76), KOS_STONE)
	arch(st, passage, 2.8, 3.55, 4.3, KOS_STONE, 0.86)
	box(st, xf, Vector3(0, 2.15, 0.02), Vector3(2.8, 4.3, 0.06), Color("#1b1e1d"))
	for s: float in [-1.0, 1.0]:
		box(st, xf, Vector3(s * 1.47, 1.78, 0.4), Vector3(0.14, 3.56, 0.72), KOS_STONE.darkened(0.45))
	box(st, xf, Vector3(0, 1.65, 0.067), Vector3(1.7, 2.65, 0.03), Color("#44443a"))
	for x: float in [-1.16, -0.78, -0.39, 0.0, 0.39, 0.78, 1.16]:
		box(st, xf, Vector3(x, 1.78, 0.104), Vector3(0.05, 3.44, 0.05), Color("#242825"))
	for y: float in [2.21, 2.94, 3.5]:
		box(st, xf, Vector3(0, y, 0.107), Vector3(2.62, 0.06, 0.05), Color("#242825"))
	box(st, xf, Vector3(0, 3.86, 0.45), Vector3(0.06, 0.76, 0.06), Color("#343732"))
	_kos_globe(st, xf * Transform3D(Basis.IDENTITY, Vector3(0, 3.3, 0.45)))
	box(st, xf, Vector3(0, 0.043, 0.49), Vector3(2.72, 0.09, 0.98), Color("#8b7348"))
	var tiles: Array[Color] = [Color("#d7ac52"), Color("#e8be61"), Color("#bf923f"), Color("#edca7c"), Color("#b4a17e")]
	for r in 4:
		for c in 9:
			var x := -1.35 + c * 0.3
			var z := r * 0.245
			var tint := tiles[(c * 3 + r * 2 + c / 3) % tiles.size()]
			quad(st, xf, Vector3(x, 0.091, z), Vector3(x + 0.28, 0.091, z), Vector3(x + 0.28, 0.091, z + 0.226), Vector3(x, 0.091, z + 0.226), tint)
	patch(st, xf, [Vector2(-0.34, 5.05), Vector2(-0.34, 4.62), Vector2(0, 4.32), Vector2(0.34, 4.62), Vector2(0.34, 5.05)], FACE + 0.46, KOS_LIGHT)
	box(st, xf, Vector3(0, 4.76, FACE + 0.2), Vector3(1.3, 0.34, 0.3), KOS_STONE.darkened(0.1))
	# The shops, their boards over them, the bar in front.
	var shops: Array = row["shops"]
	for k in 2:
		var shop: Dictionary = shops[k]
		var s := -1.0 if k == 0 else 1.0
		var own := xf * Transform3D(Basis.IDENTITY, Vector3(s * 3.32, 0, 0))
		box(st, own, Vector3(0, 0.24, 0.3), Vector3(2.5, 0.6, 0.6), KOS_STONE.darkened(0.15))
		shopfront(st, own, 2.4, 0.52, 3.95, Color("#efd49a"), KOS_GREEN, str(shop["goods"]), 1.2)
		box(st, own, Vector3(0, 4.4, 0.3), Vector3(2.5, 0.96, 0.5), Color(str(shop["paint"])))
		box(st, own, Vector3(0, 1.02, 0.84), Vector3(2.5, 0.08, 0.08), Color("#26282c"))
		for x: float in [-0.75, 0.75]:
			box(st, own, Vector3(x, 0.5, 0.84), Vector3(0.07, 1.0, 0.07), Color("#26282c"))
	# The car passes the +x pylon first. Give both towers finished outer faces.
	var brick_side := bool(row.get("brick_side", false))
	var wing := KOS_BRICK.lerp(Color("#794638"), 0.57) if brick_side else KOS_STONE.darkened(0.08)
	for s: float in [-1.0, 1.0]:
		var own := xf * Transform3D(Basis.IDENTITY, Vector3(s * 5.55, 0, 0))
		var turn := Basis(Vector3.UP, s * PI * 0.5)
		_kos_pylon(st, own, turn, s)
		# The wall back to the wing starts behind the carved return of the pylon.
		box(st, xf, Vector3(s * 6.49, 5.6, -1.39), Vector3(0.2, 11.4, 1.42), wing.darkened(0.23) if brick_side else wing)
		if brick_side:
			var side := xf * Transform3D(turn, Vector3(s * 6.59, 0.02, -1.39))
			_kos_masonry(st, side, Vector2(1.42, 11.26), 40, 0.43, wing, 0.036)


static func _kos_pylon(st: SurfaceTool, xf: Transform3D, turn: Basis, s: float) -> void:
	var granite := KOS_GRANITE.lerp(Color("#616874"), 0.62)
	# Each stage has a narrower face and a shallower return, with the ledges spanning both.
	var sizes: Array[Vector3] = [Vector3(2.22, 1.02, 1.65), Vector3(2.13, 2.0, 1.57), Vector3(2.03, 2.34, 1.51), Vector3(1.83, 5.68, 1.45)]
	var bases: Array[float] = [-0.04, 1.0, 3.17, 5.55]
	var courses: Array[int] = [3, 3, 4, 9]
	for i in sizes.size():
		var size := sizes[i]
		var low := bases[i]
		var z := -0.72 + size.z * 0.5
		var stone := granite if i == 0 else KOS_STONE.darkened(0.07 + i * 0.016)
		box(st, xf, Vector3(0, low + size.y * 0.5, z), size, stone.darkened(0.23))
		var front := xf * Transform3D(Basis.IDENTITY, Vector3(0, low, z + size.z * 0.5))
		var side := xf * Transform3D(turn, Vector3(s * size.x * 0.5, low, z))
		var pitch := 0.54 if i == 0 else 0.8
		_kos_masonry(st, front, Vector2(size.x, size.y), courses[i], pitch, stone, 0.05, i == 0)
		_kos_masonry(st, side, Vector2(size.z, size.y), courses[i], pitch, stone.darkened(0.05), 0.05, i == 0)
	for ledge: Vector3 in [Vector3(1.03, 2.27, 1.69), Vector3(3.11, 2.28, 1.68), Vector3(5.5, 2.13, 1.63), Vector3(11.27, 1.98, 1.6)]:
		var z := -0.72 + ledge.z * 0.5
		box(st, xf, Vector3(0, ledge.x - 0.085, z), Vector3(ledge.y - 0.08, 0.12, ledge.z - 0.08), KOS_STONE.darkened(0.22))
		box(st, xf, Vector3(0, ledge.x + 0.045, z), Vector3(ledge.y, 0.16, ledge.z), KOS_LIGHT)
	_boss(st, xf, Vector3(-s * 0.48, 2.77, 0.85), Vector2(0.4, 0.31))
	var return_face := xf * Transform3D(turn, Vector3(s * 1.015, 0, 0.035))
	box(st, return_face, Vector3(0, 4.62, 0.036), Vector3(0.76, 1.0, 0.12), KOS_STONE.darkened(0.17))
	_boss(st, return_face, Vector3(0, 4.64, -0.008), Vector2(0.31, 0.36))
	var front_panel := xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.76))
	var side_panel := xf * Transform3D(turn, Vector3(s * 0.946, 0, 0.005))
	_kos_brick_panel(st, front_panel, 0.67)
	_kos_brick_panel(st, side_panel, 0.56)
	_kos_stone_head(st, xf, 0.045, [Vector3(11.38, 0.91, 0.73), Vector3(11.77, 0.85, 0.67), Vector3(12.14, 0.73, 0.58), Vector3(12.48, 0.53, 0.42), Vector3(12.65, 0.3, 0.26)])


static func _kos_brick_panel(st: SurfaceTool, xf: Transform3D, half: float) -> void:
	var brick := KOS_BRICK.lerp(Color("#9e382c"), 0.48)
	var shape: Array[Vector2] = [Vector2(-half, 6.49), Vector2(-half * 0.63, 6.10), Vector2(half * 0.63, 6.10), Vector2(half, 6.49), Vector2(half, 10.37), Vector2(half * 0.73, 10.71), Vector2(-half * 0.73, 10.71), Vector2(-half, 10.37)]
	var rim: Array[Vector2] = []
	for p in shape:
		rim.append(p + Vector2(signf(p.x) * 0.08, signf(p.y - 8.4) * 0.09))
	patch(st, xf, rim, 0.025, KOS_STONE.lightened(0.1))
	patch(st, xf, shape, 0.037, brick.darkened(0.28))
	patch(st, xf, [shape[0], shape[1], shape[2], shape[3]], 0.045, brick)
	patch(st, xf, [shape[4], shape[5], shape[6], shape[7]], 0.045, brick)
	var field := xf * Transform3D(Basis.IDENTITY, Vector3(0, 6.49, 0.039))
	_kos_masonry(st, field, Vector2(half * 2.0, 3.88), 16, 0.43, brick, 0.033)


# Stagger the joints, with a few warmer or lighter faces among the main stone or brick colour.
static func _kos_masonry(st: SurfaceTool, xf: Transform3D, size: Vector2, courses: int, pitch: float, colour: Color, gap: float, rough := false) -> void:
	var height := size.y / courses
	for r in courses:
		var y := r * height + gap * 0.5
		var left := -size.x * 0.5 - (r % 2) * pitch * 0.5
		var right := size.x * 0.5
		for c in ceili(size.x / pitch) + 1:
			var a := maxf(left + c * pitch, -right) + gap * 0.5
			var b := minf(left + (c + 1) * pitch, right) - gap * 0.5
			if b - a < gap:
				continue
			var k := (r * 13 + c * 7 + r / 3) % 19
			var tint := colour.lightened(0.25) if k == 0 else colour.lerp(Color("#be835f"), 0.20) if k == 5 else colour.darkened(0.037 * (k % 4))
			var y_top := y + height - gap
			quad(st, xf, Vector3(a, y, 0.017), Vector3(b, y, 0.017), Vector3(b, y_top, 0.017), Vector3(a, y_top, 0.017), tint)
			if rough:
				var w := b - a
				var h := y_top - y
				var chip: Array[Vector2] = [Vector2(a + w * 0.12, y + h * 0.31), Vector2(b - w * 0.12, y + h * 0.22), Vector2(b - w * 0.22, y + h * 0.71), Vector2(a + w * 0.27, y + h * 0.86)]
				patch(st, xf, chip, 0.026, tint.lightened(0.11))


# Each tier gives height, half width and half depth of a solid cap.
static func _kos_stone_head(st: SurfaceTool, xf: Transform3D, z: float, tiers: Array[Vector3]) -> void:
	var centre := xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, z))
	for f in 4:
		var face := centre * Transform3D(Basis(Vector3.UP, f * PI * 0.5), Vector3.ZERO)
		for i in tiers.size() - 1:
			var a := tiers[i]
			var b := tiers[i + 1]
			if f % 2 == 1:
				a = Vector3(a.x, a.z, a.y)
				b = Vector3(b.x, b.z, b.y)
			quad(st, face, Vector3(-a.y, a.x, a.z), Vector3(a.y, a.x, a.z), Vector3(b.y, b.x, b.z), Vector3(-b.y, b.x, b.z), KOS_STONE.lightened(0.07 + i * 0.08))
	var top := tiers[-1]
	quad(st, centre, Vector3(-top.y, top.x, -top.z), Vector3(top.y, top.x, -top.z), Vector3(top.y, top.x, top.z), Vector3(-top.y, top.x, top.z), KOS_LIGHT)


static func _kos_globe(st: SurfaceTool, xf: Transform3D) -> void:
	var white := Color("#fffdf2")
	var tiers: Array[Vector2] = [Vector2(0.0, 0.25), Vector2(0.15, 0.20), Vector2(0.24, 0.085)]
	for s in 2:
		for f in 8:
			var axis := Basis(Vector3.UP, f * TAU / 8.0) * Basis(Vector3.BACK, s * PI)
			var face := xf * Transform3D(axis, Vector3.ZERO)
			for i in tiers.size() - 1:
				var a := tiers[i]
				var b := tiers[i + 1]
				var da := Vector2(sin(PI / 8.0), cos(PI / 8.0)) * a.y
				var db := Vector2(sin(PI / 8.0), cos(PI / 8.0)) * b.y
				quad(st, face, Vector3(-da.x, a.x, da.y), Vector3(da.x, a.x, da.y), Vector3(db.x, b.x, db.y), Vector3(-db.x, b.x, db.y), white.darkened(0.09 * s), Models.LIT_WINDOW)
		var pole := xf * Transform3D(Basis(Vector3.RIGHT, (s - 0.5) * PI), Vector3.ZERO)
		disc(st, pole, Vector2.ZERO, Vector2(0.085, 0.085), 0.24, white.darkened(0.09 * s), 8, Models.LIT_WINDOW)


## A piece of carved stone standing out of a wall at `at`: a dark edge under a light face.
static func _boss(st: SurfaceTool, xf: Transform3D, at: Vector3, r: Vector2) -> void:
	box(st, xf, at + Vector3(0, 0, 0.05), Vector3(r.x * 1.3, r.y * 1.5, 0.12), KOS_STONE.darkened(0.16))
	disc(st, xf, Vector2(at.x, at.y), r * 0.92, at.z + 0.12, KOS_STONE.darkened(0.04), 8)
	disc(st, xf, Vector2(at.x - r.x * 0.1, at.y + r.y * 0.16), r * 0.5, at.z + 0.14, KOS_LIGHT, 8)


## A picture on a wall, drawn in flat shapes round the middle of a sign `w` by `h` (street_level.gd `_sign`, `mark`).
static func mark(st: SurfaceTool, xf: Transform3D, kind: String, w: float, h: float) -> void:
	match kind:
		"portrait":
			# A blind wall's huge advert: a face of nobody's, a hand, a bottle. All in halves of its width.
			var k := w * 0.5
			var at := func(x: float, y: float) -> Vector2: return Vector2(x * k, h * -0.5 + (y + 1.5) * k)
			var z := 0.16
			var skin := Color("#e9b793")
			patch(st, xf, [at.call(-1, -1.5), at.call(1, -1.5), at.call(1, 1), at.call(-1, 1)], z, Color("#d9c3b4"))
			patch(st, xf, [at.call(-0.86, -0.5), at.call(-0.72, 0.45), at.call(-0.3, 0.9), at.call(0.3, 0.92), at.call(0.72, 0.55), at.call(0.86, -0.1), at.call(0.95, -0.85), at.call(0.2, -1.1), at.call(-0.7, -1.0)], z + 0.03, Color("#4a2a1f"))
			patch(st, xf, [at.call(-0.25, -0.4), at.call(0.25, -0.4), at.call(0.36, -0.95), at.call(1.0, -1.25), at.call(1.0, -1.5), at.call(-1.0, -1.5), at.call(-0.8, -1.15), at.call(-0.3, -0.95)], z + 0.05, skin.darkened(0.13))
			patch(st, xf, [at.call(-0.46, 0.32), at.call(-0.42, -0.2), at.call(-0.14, -0.62), at.call(0.12, -0.64), at.call(0.42, -0.25), at.call(0.48, 0.3), at.call(0.25, 0.66), at.call(-0.22, 0.66)], z + 0.08, skin)
			patch(st, xf, [at.call(0.12, -0.64), at.call(0.42, -0.25), at.call(0.48, 0.3), at.call(0.3, 0.5), at.call(0.22, -0.2)], z + 0.1, skin.darkened(0.12))
			patch(st, xf, [at.call(-0.5, 0.2), at.call(-0.3, 0.72), at.call(0.3, 0.74), at.call(0.5, 0.3), at.call(0.42, 0.62), at.call(0.05, 0.95), at.call(-0.45, 0.8), at.call(-0.62, 0.3)], z + 0.12, Color("#5d3626"))
			for s: float in [-1.0, 1.0]:
				patch(st, xf, [at.call(s * 0.11, 0.1), at.call(s * 0.22, 0.17), at.call(s * 0.35, 0.09), at.call(s * 0.22, 0.03)], z + 0.13, Color("#f7f1ea"))
				disc(st, xf, at.call(s * 0.23, 0.1), Vector2(0.055, 0.07) * k, z + 0.15, Color("#3b2a22"), 6)
				patch(st, xf, [at.call(s * 0.09, 0.23), at.call(s * 0.24, 0.31), at.call(s * 0.39, 0.23), at.call(s * 0.24, 0.26)], z + 0.13, Color("#4a2a1f"))
				patch(st, xf, [at.call(s * 0.1, 0.12), at.call(s * 0.22, 0.2), at.call(s * 0.37, 0.1), at.call(s * 0.22, 0.16)], z + 0.16, Color("#2a1a14"))
			patch(st, xf, [at.call(0.0, 0.1), at.call(0.09, -0.16), at.call(-0.07, -0.16)], z + 0.13, skin.darkened(0.16))
			patch(st, xf, [at.call(-0.17, -0.34), at.call(-0.05, -0.27), at.call(0.05, -0.27), at.call(0.17, -0.34), at.call(0.0, -0.45)], z + 0.13, Color("#b8262f"))
			# The hand under the chin.
			patch(st, xf, [at.call(-0.75, -1.5), at.call(-0.3, -1.5), at.call(-0.12, -0.85), at.call(-0.3, -0.55), at.call(-0.5, -0.7)], z + 0.17, skin.lightened(0.1))
			for f in 4:
				patch(st, xf, [at.call(-0.42 + f * 0.13, -0.8), at.call(-0.29 + f * 0.13, -0.84), at.call(-0.26 + f * 0.15, -0.5 - f * 0.05), at.call(-0.36 + f * 0.15, -0.48 - f * 0.05)], z + 0.19 + f * 0.01, skin.lightened(0.06 + 0.05 * (f % 2)))
			# The bottle, beside the name over the face.
			var by := h * 0.5 - 2.7
			box(st, xf, Vector3(0, by, z + 0.1), Vector3(1.9, 1.5, 0.12), Color("#c8324a"))
			box(st, xf, Vector3(0, by, z + 0.18), Vector3(1.1, 0.6, 0.05), Color("#f6efe2"))
			box(st, xf, Vector3(0, by + 1.0, z + 0.1), Vector3(0.7, 0.5, 0.12), Color("#d9a441"))
			for f: Array in [[-1.9, -0.4, "#8e1f38"], [-2.6, 0.0, "#c8324a"], [1.9, -0.35, "#e28a2f"], [2.6, 0.1, "#8e1f38"]]:
				disc(st, xf, Vector2(float(f[0]), by + float(f[1])), Vector2(0.45, 0.45), z + 0.14, Color(str(f[2])), 8)
		"doodles":
			# White chalk creatures on a dark car park wall.
			var n := maxi(3, roundi(w / 1.35))
			for i in n:
				var x := w * ((i + 0.5) / n - 0.5)
				var y := h * (0.1 if i % 2 == 0 else -0.08)
				var ink := Color("#e9ecee") if i % 4 != 3 else Color("#c56a8c")
				disc(st, xf, Vector2(x, y), Vector2(0.44, 0.52), 0.14, ink, 5 + i % 4)
				for s: float in [-1.0, 1.0]:
					disc(st, xf, Vector2(x + s * 0.17, y + 0.1), Vector2(0.09, 0.12), 0.16, Color("#23262b"), 6)
					patch(st, xf, [Vector2(x + s * 0.12, y + 0.42), Vector2(x + s * 0.42, y + 0.36), Vector2(x + s * 0.4, y + 0.85)], 0.14, ink)
				box(st, xf, Vector3(x, y - 0.24, 0.15), Vector3(0.36, 0.07, 0.04), Color("#23262b"))
				box(st, xf, Vector3(x + 0.6, y - 0.45, 0.14), Vector3(0.1, 0.62, 0.04), ink)
				box(st, xf, Vector3(x + 0.6, y - 0.3, 0.14), Vector3(0.4, 0.09, 0.04), ink)
		"recline":
			# A long white figure at rest before a black net.
			for i in roundi(w / 0.45):
				box(st, xf, Vector3(w * -0.5 + 0.3 + i * 0.45, 0, 0.13), Vector3(0.05, h * 0.86, 0.02), Color("#26282c"))
			for i in 4:
				box(st, xf, Vector3(0, h * (i * 0.22 - 0.33), 0.13), Vector3(w * 0.94, 0.05, 0.02), Color("#26282c"))
			for g in 2:
				var ink := Color("#17181c") if g == 0 else Color("#fafaf6")
				var o := 0.1 * (1 - g)
				disc(st, xf, Vector2(-w * 0.33, h * 0.12), Vector2(0.4 + o, 0.36 + o), 0.16 + g * 0.03, ink, 8)
				patch(st, xf, [Vector2(-w * 0.27, -h * 0.3 - o), Vector2(w * 0.05, -h * 0.34 - o), Vector2(w * 0.42 + o, -h * 0.3 - o), Vector2(w * 0.42 + o, -h * 0.12 + o), Vector2(w * 0.24, h * 0.24 + o), Vector2(w * 0.06, -h * 0.02 + o), Vector2(-w * 0.2, h * 0.1 + o)], 0.17 + g * 0.03, ink)
		"rubble":
			# Rough stones in a wall, each a little out of it, no two alike.
			var rows := maxi(1, roundi(h / 0.5))
			var cols := maxi(1, roundi(w / 0.85))
			for r in rows:
				for c in cols:
					var dice := (r * 7 + c * 13 + r * c * 3 + roundi(w * 10.0)) % 11
					if dice < 5:
						continue
					var x := w * ((c + 0.5 + (0.22 if r % 2 == 0 else -0.22)) / cols - 0.5)
					var sw := w / cols * (0.62 + 0.05 * (dice % 5))
					x = clampf(x, -w * 0.5 + sw * 0.5, w * 0.5 - sw * 0.5)
					box(st, xf, Vector3(x, h * ((r + 0.5) / rows - 0.5), 0.12), Vector3(sw, h / rows * 0.82, 0.06), [Color("#8d7a62"), Color("#5a4d41"), Color("#7d5f4a"), Color("#a08d73")][dice % 4])
		"limits":
			# The round signs over a garage, its blue P and the green number of free places.
			for i in 5:
				var x := w * 0.5 - 0.5 - i * 0.82
				disc(st, xf, Vector2(x, 0), Vector2(0.38, 0.38), 0.16, Color("#c9282d"), 10)
				disc(st, xf, Vector2(x, 0), Vector2(0.27, 0.27), 0.18, Color("#f6f4ee"), 10)
				box(st, xf, Vector3(x, 0, 0.19), Vector3(0.1, 0.26, 0.02), Color("#26282c"))
			box(st, xf, Vector3(-w * 0.5 + 0.6, 0, 0.16), Vector3(0.7, 0.7, 0.06), Color("#2450b8"), Models.LIT_WINDOW)
			for b: Array in [[-0.12, 0.0, 0.1, 0.46], [0.05, 0.18, 0.26, 0.1], [0.05, -0.03, 0.26, 0.1], [0.15, 0.08, 0.1, 0.24]]:
				box(st, xf, Vector3(-w * 0.5 + 0.6 + float(b[0]), b[1], 0.2), Vector3(b[2], b[3], 0.03), Color("#ffffff"))
		_:
			mark_more(st, xf, kind, w, h)


## The inside of a wide garage: rows of lamps running to the far end, a step down in brightness each.
static func tunnel(st: SurfaceTool, xf: Transform3D, w: float, tall: float) -> void:
	var far := Vector2(w * 0.12, tall * 0.42)
	for i in 6:
		var t := 1.0 - pow(0.62, i + 0.4)
		var y := lerpf(tall - 0.35, far.y + 0.35, t)
		for s: float in [-0.24, 0.24]:
			box(st, xf, Vector3(lerpf(w * s, far.x + 0.5 * signf(s), t), y, PANE + 0.02), Vector3(1.7 * (1.0 - t) + 0.14, 0.13 * (1.0 - t) + 0.05, 0.04), Color("#fff1c8"), Models.LIT_WINDOW)
	quad(st, xf, Vector3(-w * 0.5, 0, PANE + 0.01), Vector3(w * 0.5, 0, PANE + 0.01), Vector3(far.x + 1.0, far.y - 0.5, PANE + 0.01), Vector3(far.x - 1.0, far.y - 0.5, PANE + 0.01), Color("#4b4d50"))
	box(st, xf, Vector3(far.x, far.y, PANE + 0.02), Vector3(1.9, 1.0, 0.04), Color("#6d6a62"), Models.LIT_WINDOW)
	# The far end's one car.
	box(st, xf, Vector3(far.x + 0.2, far.y - 0.28, PANE + 0.05), Vector3(0.9, 0.4, 0.04), Color("#dfe3e6"))


## More things for the pavement (from `stand`).
static func stand_more(st: SurfaceTool, xf: Transform3D, kind: String, long: float, tint: Color) -> bool:
	match kind:
		"bollards":
			# Warsaw's black iron posts in their row, some with a yellow head.
			var n := maxi(1, roundi(long / 1.9))
			for i in n:
				var x := long * ((i + 0.5) / n - 0.5)
				box(st, xf, Vector3(x, 0.46, 0), Vector3(0.15, 0.92, 0.15), Color("#1f2225"))
				box(st, xf, Vector3(x, 1.0, 0), Vector3(0.2, 0.17, 0.2), Color("#e0a62a") if i % 3 == 1 else Color("#1f2225"))
		"pots":
			# Big glazed pots, each with a bush.
			var n := maxi(1, roundi(long / 1.7))
			for i in n:
				var own := xf * Transform3D(Basis.IDENTITY, Vector3(long * ((i + 0.5) / n - 0.5), 0, 0.12 * (i % 2)))
				box(st, own, Vector3(0, 0.34, 0), Vector3(0.62, 0.68, 0.62), [tint, Color("#b8643a"), tint.darkened(0.15)][i % 3])
				_blob(st, own * Transform3D(Basis(Vector3.UP, i * 1.1), Vector3(0, 1.2 + 0.15 * (i % 2), 0)), Vector3(0.62, 0.75, 0.62), LEAF.lightened(0.08 * (i % 3)))
		"heightbars":
			# Yellow and black beams hung under a drive's roof.
			for i in 2:
				var w := long * 0.46
				var x := (i - 0.5) * long * 0.52
				for k in 8:
					box(st, xf, Vector3(x + w * ((k + 0.5) / 8.0 - 0.5), 3.1, 0), Vector3(w / 8.0, 0.4, 0.12), Color("#f0b41e") if k % 2 == 0 else Color("#1d1f22"))
		"noentry", "nostop":
			box(st, xf, Vector3(0, 1.35, 0), Vector3(0.09, 2.7, 0.09), Color("#a9adb0"))
			disc(st, xf, Vector2(0, 2.75), Vector2(0.5, 0.5), 0.07, Color("#c9282d"), 10)
			if kind == "noentry":
				box(st, xf, Vector3(0, 2.75, 0.09), Vector3(0.74, 0.19, 0.03), Color("#f6f4ee"))
			else:
				disc(st, xf, Vector2(0, 2.75), Vector2(0.38, 0.38), 0.09, Color("#2450b8"), 10)
				box(st, xf * Transform3D(Basis(Vector3.BACK, -PI * 0.25), Vector3(0, 2.75, 0.1)), Vector3.ZERO, Vector3(0.78, 0.11, 0.03), Color("#c9282d"))
		"bench":
			for s: float in [-0.5, 0.5]:
				box(st, xf, Vector3(s * long * 0.8, 0.22, 0), Vector3(0.1, 0.44, 0.5), Color("#2b2d30"))
			box(st, xf, Vector3(0, 0.48, 0), Vector3(long, 0.09, 0.5), Color("#9a6a3c"))
			box(st, xf, Vector3(0, 0.85, -0.25), Vector3(long, 0.36, 0.08), Color("#9a6a3c"))
		"bikes":
			var n := maxi(1, roundi(long / 0.8))
			for i in n:
				var own := xf * Transform3D(Basis(Vector3.UP, 0.35), Vector3(long * ((i + 0.5) / n - 0.5), 0, 0))
				for z: float in [-0.52, 0.52]:
					for s: float in [-0.5, 0.5]:
						var wheel := own * Transform3D(Basis(Vector3.UP, PI * s), Vector3(0, 0.36, z))
						disc(st, wheel, Vector2.ZERO, Vector2(0.36, 0.36), 0.02, Color("#26282c"), 8)
						disc(st, wheel, Vector2.ZERO, Vector2(0.25, 0.25), 0.04, Color("#8f979c"), 8)
				box(st, own, Vector3(0, 0.62, 0), Vector3(0.07, 0.07, 1.0), tint)
				box(st, own, Vector3(0, 0.98, -0.3), Vector3(0.14, 0.09, 0.3), Color("#26282c"))
				box(st, own, Vector3(0, 1.0, 0.45), Vector3(0.5, 0.06, 0.06), Color("#26282c"))
		"umbrellas":
			# Cream parasols still folded, and one open over the tables.
			var n := maxi(1, roundi(long / 2.2))
			for i in n:
				var own := xf * Transform3D(Basis.IDENTITY, Vector3(long * ((i + 0.5) / n - 0.5), 0, 0))
				box(st, own, Vector3(0, 1.2, 0), Vector3(0.08, 2.4, 0.08), Color("#6b5a48"))
				_blob(st, own * Transform3D(Basis.IDENTITY, Vector3(0, 2.1, 0)), Vector3(0.24, 0.85, 0.24), tint)
		"canopy":
			# A cafe's dark cloth roof on four posts, its boxes and tables under it.
			for s: float in [-0.5, 0.5]:
				for z: float in [-0.8, 0.85]:
					box(st, xf, Vector3(s * long, 1.3, z), Vector3(0.09, 2.6, 0.09), Color("#3b444d"))
				box(st, xf, Vector3(s * long * 0.96, 0.36, 0.6), Vector3(0.6, 0.72, 0.9), Color("#3b444d"))
			quad(st, xf, Vector3(-long * 0.52, 2.85, -1.0), Vector3(long * 0.52, 2.85, -1.0), Vector3(long * 0.52, 2.55, 1.05), Vector3(-long * 0.52, 2.55, 1.05), tint)
			box(st, xf, Vector3(0, 2.45, 1.05), Vector3(long * 1.04, 0.24, 0.05), tint.darkened(0.15))
			var n := maxi(1, roundi(long / 1.9))
			for i in n:
				var x := long * ((i + 0.5) / n - 0.5) * 0.8
				box(st, xf, Vector3(x, 0.74, 0.1), Vector3(0.7, 0.06, 0.7), Color("#efe9dc"))
				box(st, xf, Vector3(x, 0.36, 0.1), Vector3(0.08, 0.72, 0.08), Color("#2b2d30"))
				for s: float in [-1.0, 1.0]:
					box(st, xf, Vector3(x + s * 0.6, 0.45, 0.1), Vector3(0.42, 0.07, 0.42), Color("#6b4a34"))
					box(st, xf, Vector3(x + s * 0.8, 0.75, 0.1), Vector3(0.06, 0.55, 0.42), Color("#6b4a34"))
		_:
			return stand_yard(st, xf, kind, long, tint)
	return true


## Two more balcony fronts: "panels", iron bars with a white panel hung on part of them, and "stone", a balustrade
## on brackets.
static func _balcony_more(st: SurfaceTool, xf: Transform3D, y: float, w: float, deep: float, kind: String, colour: Color) -> void:
	if kind == "panels":
		box(st, xf, Vector3(0, y - 0.1, FACE + deep * 0.5), Vector3(w, 0.2, deep), Color("#d9d9d4"))
		for h: float in [0.12, 1.0]:
			box(st, xf, Vector3(0, y + h, FACE + deep), Vector3(w, 0.07, 0.07), Color("#26282c"))
		var n := maxi(4, roundi(w / 0.5))
		for i in n + 1:
			box(st, xf, Vector3(w * (float(i) / n - 0.5), y + 0.5, FACE + deep), Vector3(0.05, 0.98, 0.05), Color("#26282c"))
		for s: float in [-0.5, 0.5]:
			box(st, xf, Vector3(s * w, y + 0.55, FACE + deep * 0.5), Vector3(0.05, 0.9, deep), Color("#4a4d50"))
		var at := w * (0.32 if roundi(y) % 2 == 0 else -0.18)
		box(st, xf, Vector3(at, y + 0.55, FACE + deep + 0.05), Vector3(w * 0.28, 0.78, 0.05), colour)
		return
	box(st, xf, Vector3(0, y - 0.12, FACE + deep * 0.5), Vector3(w, 0.26, deep), colour)
	box(st, xf, Vector3(0, y + 0.95, FACE + deep - 0.1), Vector3(w, 0.16, 0.26), colour)
	var n := maxi(3, roundi(w / 0.42))
	for i in n + 1:
		box(st, xf, Vector3((w - 0.24) * (float(i) / n - 0.5), y + 0.45, FACE + deep - 0.1), Vector3(0.24 if i % n == 0 else 0.15, 0.9, 0.2), colour.lightened(0.06))
	for s: float in [-0.5, 0.5]:
		box(st, xf, Vector3(s * (w - 0.24), y + 0.5, FACE + deep * 0.5), Vector3(0.2, 0.95, deep - 0.1), colour.darkened(0.12))
		box(st, xf, Vector3(s * w * 0.72, y - 0.5, FACE + deep * 0.35), Vector3(0.3, 0.6, deep * 0.6), colour.darkened(0.2))


# --- things on one house's wall (a house's `extras`) -------------------------------------------

const PixelLetters := preload("res://scripts/pixel_font.gd")

## `text` in pixel letters round `at`, no wider than `room` m, reading along local `along`.
static func letters(st: SurfaceTool, xf: Transform3D, text: String, at: Vector3, along: Vector3, room: float, most: float, ink: Color) -> void:
	var wide := PixelLetters.width(text)
	if wide <= 0:
		return
	var px := minf(most, room / wide)
	var origin := at - along * (wide * px * 0.5) + Vector3.UP * (PixelLetters.BODY + 3.5) * px
	PixelLetters.add_quads(st, text, xf * origin, xf.basis * along, Vector3.DOWN, px, ink, Models.LIT_SIGN)


## A flat piece with its normal given: for undersides, which `tri` turns up.
static func _flat(st: SurfaceTool, xf: Transform3D, pts: Array, n: Vector3, colour: Color, part := Models.FIXED) -> void:
	for i in range(1, pts.size() - 1):
		Props.tri(st, xf * (pts[0] as Vector3), xf * (pts[i] as Vector3), xf * (pts[i + 1] as Vector3), (xf.basis * n).normalized(), colour, part)


## One row of a house's `extras`: {k, at: its middle along the wall (m, by the units' widths), y: its foot, w, h,
## paint...}. What each kind takes is in the skill's table. `share` stretches `at` with the units.
static func extra(st: SurfaceTool, house: Transform3D, e: Dictionary, share: float) -> void:
	var xf := house * Transform3D(Basis.IDENTITY, Vector3(float(e.get("at", 0.0)) * share, float(e.get("y", 0.0)), 0))
	var w := float(e.get("w", 1.0))
	var h := float(e.get("h", 1.0))
	var paint := Color(str(e.get("paint", "#e4e0d6")))
	var ink := Color(str(e.get("ink", "#26282c")))
	var deep := float(e.get("deep", 0.5))
	if str(e["k"]).begins_with("kos_"):
		extra_kos(st, xf, e, w, h, deep, paint, ink)
		return
	match str(e["k"]):
		"box":
			box(st, xf, Vector3(0, h * 0.5, FACE + deep * 0.5), Vector3(w, h, deep), paint, Models.LIT_WINDOW if bool(e.get("lit", false)) else Models.FIXED)
		"baywindow":
			_bay_window(st, xf, w, h, deep, ink, paint)
		"steps":
			var n := int(e.get("n", 3))
			for i in n:
				var out := 0.32 * (n - i)
				box(st, xf, Vector3(0, h * (i + 0.5) / n, FACE + out * 0.5), Vector3(w, h / n + 0.02, out), paint.lightened(0.05 * i))
		"glassblocks":
			box(st, xf, Vector3(0, h * 0.5, FACE + 0.03), Vector3(w + 0.24, h + 0.24, 0.06), ink)
			box(st, xf, Vector3(0, h * 0.5, FACE + 0.06), Vector3(w, h, 0.08), paint, Models.LIT_WINDOW)
			for i in range(1, roundi(w / 0.42)):
				box(st, xf, Vector3(w * (i / roundf(w / 0.42) - 0.5), h * 0.5, FACE + 0.13), Vector3(0.05, h, 0.03), paint.lightened(0.42))
			for i in range(1, roundi(h / 0.42)):
				box(st, xf, Vector3(0, h * i / roundf(h / 0.42), FACE + 0.13), Vector3(w, 0.05, 0.03), paint.lightened(0.42))
		"lattice":
			# White iron in diamonds over a ground-floor window.
			for s: float in [-1.0, 1.0]:
				var n := maxi(2, roundi(w / 0.55))
				for i in n:
					var own := xf * Transform3D(Basis(Vector3.BACK, s * 0.72), Vector3(w * ((i + 0.5) / n - 0.5), h * 0.5, FACE - 0.06))
					box(st, own, Vector3.ZERO, Vector3(0.05, minf(h * 1.3, w * 1.2), 0.04), paint)
			for y: float in [0.0, h]:
				box(st, xf, Vector3(0, y, FACE - 0.04), Vector3(w, 0.07, 0.06), paint)
		"balustrade":
			balustrade(st, xf, w, float(e.get("deep", 1.0)), paint)
		"bow":
			_bow(st, xf, w, float(e.get("deep", 1.4)), str(e.get("front", "solid")), paint, ink, bool(e.get("lean", false)))
		"rubble":
			# Rough stone: blocks in three tones, some standing out further.
			var rows := maxi(1, roundi(h / 0.5))
			for r in rows:
				var x := -w * 0.5
				var k := r
				while x < w * 0.5 - 0.05:
					var long: float = minf([0.85, 0.6, 1.05, 0.7][k % 4], w * 0.5 - x)
					var out: float = [0.1, 0.17, 0.13][(k + r) % 3]
					box(st, xf, Vector3(x + long * 0.5, h * (r + 0.5) / rows, FACE + out * 0.5), Vector3(long - 0.05, h / rows - 0.05, out), [paint, paint.darkened(0.13), paint.lightened(0.1)][(k * 2 + r) % 3])
					x += long
					k += 1
		"oriel":
			# A bay over a door on stepped stone, `n` floors of a wide window.
			var n := int(e.get("n", 4))
			for i in 4:
				box(st, xf, Vector3(0, -0.2 - i * 0.24, FACE + (deep + 0.12) * (4 - i) / 8.0), Vector3(w + 0.3 - i * 0.24, 0.2, (deep + 0.12) * (4 - i) / 4.0), paint.darkened(0.03 * i + 0.02))
			box(st, xf, Vector3(0, h * 0.5, FACE + deep * 0.5), Vector3(w, h, deep), paint)
			for i in n:
				var y := h * (i + 0.5) / n
				box(st, xf, Vector3(0, y, FACE + deep + 0.02), Vector3(w * 0.68, 1.75, 0.06), Color("#4c6072"), Models.LIT_WINDOW if i % 3 == 1 else Models.FIXED)
				box(st, xf, Vector3(0, y, FACE + deep + 0.06), Vector3(0.1, 1.75, 0.06), Color("#eceae4"))
				box(st, xf, Vector3(0, y - 0.95, FACE + deep + 0.06), Vector3(w * 0.76, 0.14, 0.16), paint.darkened(0.08))
			for x: float in [-0.45, -0.38, 0.38, 0.45]:
				box(st, xf, Vector3(x * w, h * 0.5, FACE + deep + 0.05), Vector3(0.09, h, 0.12), paint.darkened(0.1))
		"loggia":
			# A deep recess the width of three windows behind one iron rail.
			box(st, xf, Vector3(0, h * 0.5, FACE + 0.02), Vector3(w, h, 0.06), Color("#39424a"))
			var n := maxi(2, roundi(w / 1.9))
			for i in n:
				box(st, xf, Vector3(w * ((i + 0.5) / n - 0.5), h * 0.52, FACE + 0.05), Vector3(w / n - 0.3, h * 0.74, 0.06), Color("#8fa3ad").darkened(0.12 * (i % 2)), Models.LIT_WINDOW if i % 3 == 1 else Models.FIXED)
			box(st, xf, Vector3(0, h + 0.1, FACE + 0.16), Vector3(w + 0.4, 0.22, 0.34), paint)
			for s: float in [-0.5, 0.5]:
				box(st, xf, Vector3(s * (w + 0.2), h * 0.5, FACE + 0.12), Vector3(0.22, h, 0.26), paint)
			box(st, xf, Vector3(0, -0.02, FACE + 0.18), Vector3(w + 0.4, 0.2, 0.38), paint)
			box(st, xf, Vector3(0, 0.95, FACE + 0.3), Vector3(w, 0.07, 0.07), ink)
			for i in roundi(w / 0.5) + 1:
				box(st, xf, Vector3(w * (i / roundf(w / 0.5) - 0.5), 0.5, FACE + 0.3), Vector3(0.045, 0.9, 0.045), ink)
		"column":
			for a: float in [0.0, PI * 0.25]:
				box(st, xf * Transform3D(Basis(Vector3.UP, a), Vector3(0, h * 0.5, FACE + deep)), Vector3.ZERO, Vector3(w, h, w), paint)
		"flag":
			box(st, xf * Transform3D(Basis(Vector3.RIGHT, 0.7), Vector3(0, 0.5, FACE + 0.6)), Vector3.ZERO, Vector3(0.06, 1.9, 0.06), STEEL)
			box(st, xf, Vector3(0, 0.72, FACE + 0.95), Vector3(0.05, 0.42, 1.0), Color("#f4f3ef"))
			box(st, xf, Vector3(0, 0.3, FACE + 0.95), Vector3(0.05, 0.42, 1.0), Color("#cf2338"))
		"ivy":
			var n := maxi(3, roundi(w / 0.7))
			for i in n:
				var tall: float = h * [0.72, 1.0, 0.82, 0.92][i % 4]
				var out: float = deep * [0.8, 1.0, 0.65][i % 3]
				box(st, xf, Vector3(w * ((i + 0.5) / n - 0.5), h - tall * 0.5, FACE + out * 0.5), Vector3(w / n + 0.05, tall, out), LEAF.lightened([0.0, 0.12, 0.05][i % 3]).darkened(0.12 * (i % 2)))
		"slats":
			for i in roundi(w / 0.32):
				box(st, xf, Vector3(w * ((i + 0.5) / roundf(w / 0.32) - 0.5), h * 0.5, FACE + 0.04), Vector3(0.24, h, 0.08), paint.lightened(0.05 * (i % 2)))
		"cellars":
			var n := int(e.get("n", 4))
			for i in n:
				var x := w * ((i + 0.5) / n - 0.5)
				box(st, xf, Vector3(x, 0.22, FACE + 0.08), Vector3(0.95, 0.46, 0.05), Color("#22262a"))
				box(st, xf, Vector3(x, 0.48, FACE + 0.1), Vector3(1.15, 0.09, 0.1), paint)
		"pilaster":
			box(st, xf, Vector3(0, h * 0.5, FACE + deep * 0.5), Vector3(w, h, deep), paint)
			box(st, xf, Vector3(0, h - 0.12, FACE + deep * 0.6), Vector3(w + 0.3, 0.26, deep * 1.2 + 0.12), paint.lightened(0.06))
			box(st, xf, Vector3(0, 0.3, FACE + deep * 0.6), Vector3(w + 0.2, 0.6, deep * 1.2 + 0.08), paint.darkened(0.08))
		"shell":
			# A carved bow with its shield over a window: the richest tenements' own mark.
			head_piece(st, xf * Transform3D(Basis.IDENTITY, Vector3(0, -0.24, 0.06)), "round", w, 0.0, paint)
			box(st, xf, Vector3(0, 0.16, FACE + 0.22), Vector3(0.42, 0.46, 0.18), paint.lightened(0.08))
			for s: float in [-1.0, 1.0]:
				box(st, xf, Vector3(s * (w * 0.5 + 0.12), -0.3, FACE + 0.1), Vector3(0.24, 0.5, 0.22), paint.darkened(0.06))
		"tiled":
			_tiled_roof(st, xf, w, h, paint, ink, e)
		"blade":
			# A sign across the pavement, read by whoever comes along the street: `see` "left" for a house on the
			# left of the way driven, "right" for one on the right.
			var s := -1.0 if str(e.get("see", "left")) == "left" else 1.0
			box(st, xf, Vector3(0, h * 0.5, FACE + 0.2 + w * 0.5), Vector3(0.14, h, w), paint)
			for y: float in [0.08, h - 0.08]:
				box(st, xf, Vector3(0, y, FACE + 0.12), Vector3(0.06, 0.06, 0.4), Color("#26282c"))
			var lines: Array = e.get("text", [])
			for i in lines.size():
				letters(st, xf, str(lines[i]), Vector3(s * 0.09, h * (1.0 - (i + 0.5) / lines.size()), FACE + 0.2 + w * 0.5), Vector3(0, 0, -s), w * 0.88, h / lines.size() * 0.11, ink)
		"aircon":
			for i in int(e.get("n", 2)):
				box(st, xf, Vector3((i - 0.5) * 1.0, 0.3, FACE + 0.2), Vector3(0.85, 0.6, 0.36), Color("#d9dbd8"))
				box(st, xf, Vector3((i - 0.5) * 1.0 - 0.1, 0.3, FACE + 0.39), Vector3(0.46, 0.46, 0.03), Color("#565c60"))
		_:
			extra_more(st, xf, e, w, h, deep, paint, ink)


## A dark-framed shop bay standing out of the wall, its two sides aslant, a lit room behind.
static func _bay_window(st: SurfaceTool, xf: Transform3D, w: float, h: float, deep: float, frame: Color, fill: Color) -> void:
	var slant := minf(deep, w * 0.2)
	var front := w - slant * 2.0
	var out := FACE + deep
	box(st, xf, Vector3(0, h * 0.66, out - 0.05), Vector3(front, h * 0.68, 0.06), fill, Models.LIT_WINDOW)
	box(st, xf, Vector3(0, h * 0.17, out - 0.05), Vector3(front, h * 0.34, 0.06), fill.darkened(0.45), Models.LIT_WINDOW)
	for i in 3:
		box(st, xf, Vector3(front * (i / 3.0 - 0.33), h * 0.24, out), Vector3(front * 0.2, h * [0.3, 0.22, 0.36][i], 0.05), Color(str(["#c5562f", "#e8d3a2", "#4f8a3e"][i])))
	quad(st, xf, Vector3(front * 0.02, 0.1, out + 0.03), Vector3(front * 0.16, 0.1, out + 0.03), Vector3(front * 0.42, h - 0.1, out + 0.03), Vector3(front * 0.28, h - 0.1, out + 0.03), fill.lerp(SKY.lightened(0.35), 0.7))
	for s: float in [-1.0, 1.0]:
		var a := Vector3(s * w * 0.5, 0, FACE)
		var b := Vector3(s * front * 0.5, 0, out)
		var up := Vector3(0, h, 0)
		quad(st, xf, a, b, b + up, a + up, SKY.lightened(0.12))
		box(st, xf, Vector3(s * front * 0.5, h * 0.5, out), Vector3(0.13, h, 0.13), frame)
		box(st, xf, Vector3(s * w * 0.5, h * 0.5, FACE + 0.05), Vector3(0.13, h, 0.13), frame)
		var turn := atan2(b.z - a.z, b.x - a.x)
		for y: float in [0.0, h]:
			box(st, xf * Transform3D(Basis(Vector3.UP, -turn), (a + b) * 0.5 + Vector3(0, y, 0)), Vector3.ZERO, Vector3(a.distance_to(b), 0.16, 0.13), frame)
	for y: float in [0.0, h]:
		box(st, xf, Vector3(0, y, out - deep * 0.5), Vector3(front, 0.17, deep + 0.12), frame)
	box(st, xf, Vector3(0, h * 0.5, out), Vector3(0.09, h, 0.09), frame)


## A stone balcony on brackets with a row of fat balusters.
static func balustrade(st: SurfaceTool, xf: Transform3D, w: float, deep: float, stone: Color) -> void:
	box(st, xf, Vector3(0, -0.12, FACE + deep * 0.5), Vector3(w, 0.24, deep), stone)
	box(st, xf, Vector3(0, 0.9, FACE + deep - 0.08), Vector3(w, 0.16, 0.24), stone.lightened(0.05))
	var n := maxi(3, roundi(w / 0.42))
	for i in n + 1:
		var end := i == 0 or i == n
		box(st, xf, Vector3((w - 0.24) * (float(i) / n - 0.5), 0.41, FACE + deep - 0.08), Vector3(0.26 if end else 0.15, 0.84, 0.24 if end else 0.13), stone if end else stone.darkened(0.05))
	for s: float in [-0.5, 0.5]:
		box(st, xf, Vector3(s * (w - 0.16), 0.9, FACE + deep * 0.5), Vector3(0.16, 0.16, deep), stone.lightened(0.05))
		box(st, xf, Vector3(s * (w - 0.16), 0.36, FACE + deep * 0.5), Vector3(0.1, 0.74, deep * 0.7), stone.darkened(0.08))
		box(st, xf, Vector3(s * w * 0.62, -0.5, FACE + deep * 0.3), Vector3(0.26, 0.56, deep * 0.6), stone.darkened(0.14))


## A round balcony, `w` wide and `deep` out: "solid" its white wall with a rail on top, "iron" bars.
## `lean`: its rail, ledge and glass lie flat, a third of the cost, for the floors over the third.
static func _bow(st: SurfaceTool, xf: Transform3D, w: float, deep: float, kind: String, paint: Color, ink: Color, lean := false) -> void:
	var n := 7
	var low := -0.32
	var rim := 0.72 if kind == "solid" else 0.08
	var under: Array = []
	for i in n:
		var a := PI * i / n
		var b := PI * (i + 1) / n
		var p := Vector3(-cos(a) * w * 0.5, 0, FACE + sin(a) * deep)
		var q := Vector3(-cos(b) * w * 0.5, 0, FACE + sin(b) * deep)
		var mid := (p + q) * 0.5 - Vector3(0, 0, FACE)
		var n_out := Vector3(mid.x / (w * w), 0, mid.z / (4.0 * deep * deep)).normalized()
		_flat(st, xf, [p + Vector3(0, low, 0), q + Vector3(0, low, 0), q + Vector3(0, rim, 0), p + Vector3(0, rim, 0)], n_out, paint)
		var own := xf * Transform3D(Basis(Vector3.UP, -atan2(q.z - p.z, q.x - p.x)), (p + q) * 0.5)
		if lean:
			_flat(st, xf, [p + Vector3(0, 0.96, 0), q + Vector3(0, 0.96, 0), q + Vector3(0, 1.04, 0), p + Vector3(0, 1.04, 0)], n_out, ink)
		else:
			box(st, own, Vector3(0, 1.0, 0), Vector3(p.distance_to(q) + 0.04, 0.08, 0.08), ink)
		if kind == "iron":
			for k in 3:
				box(st, own, Vector3(p.distance_to(q) * ((k + 0.5) / 3.0 - 0.5), 0.54, 0), Vector3(0.045, 0.92, 0.045), ink)
		if i == 0:
			under.append(p + Vector3(0, low, 0))
		under.append(q + Vector3(0, low, 0))
	_flat(st, xf, under, Vector3.DOWN, paint.darkened(0.2))
	# What the glass behind it keeps in the shade.
	if lean:
		pane(st, xf, Vector3(0, 1.35, FACE + 0.05), w * 0.66, 2.2, Color("#4c6072"), Models.LIT_WINDOW)
		pane(st, xf, Vector3(0, 1.35, FACE + 0.08), 0.1, 2.2, Color("#eceae4"))
		return
	box(st, xf, Vector3(0, 1.35, FACE + 0.02), Vector3(w * 0.66, 2.2, 0.06), Color("#4c6072"), Models.LIT_WINDOW)
	box(st, xf, Vector3(0, 1.35, FACE + 0.06), Vector3(0.1, 2.2, 0.05), Color("#eceae4"))


## A steep tiled roof `w` wide and `h` high whose foot stands over the wall's edge: courses of tile, a slanted hip
## at the ends named in `hips` ("left", "right"), round-headed dormers at `dormers` (shares of the width).
static func _tiled_roof(st: SurfaceTool, xf: Transform3D, w: float, h: float, paint: Color, frame: Color, e: Dictionary) -> void:
	var low := FACE + 0.55
	var high := FACE - 0.42
	var hips: Array = e.get("hips", [])
	var l0 := -w * 0.5
	var r0 := w * 0.5
	var l1 := l0 + (0.75 if "left" in hips else 0.0)
	var r1 := r0 - (0.75 if "right" in hips else 0.0)
	var n := maxi(3, roundi(h / 0.5))
	for i in n:
		var a := float(i) / n
		var b := float(i + 1) / n
		var za := lerpf(low, high, a)
		var zb := lerpf(low, high, b)
		quad(st, xf, Vector3(lerpf(l0, l1, a), h * a, za), Vector3(lerpf(r0, r1, a), h * a, za), Vector3(lerpf(r0, r1, b), h * b, zb), Vector3(lerpf(l0, l1, b), h * b, zb), paint.lightened(0.07 * (i % 2)))
		# The lip of each course of tiles.
		box(st, xf, Vector3((lerpf(l0, l1, a) + lerpf(r0, r1, a)) * 0.5, h * a + 0.03, za + 0.02), Vector3(lerpf(r0, r1, a) - lerpf(l0, l1, a), 0.07, 0.07), paint.darkened(0.25))
	for s: String in hips:
		var x0 := l0 if s == "left" else r0
		var x1 := l1 if s == "left" else r1
		_flat(st, xf, [Vector3(x0, 0, low), Vector3(x1, h, high), Vector3(x1, h, -0.6), Vector3(x0, 0, -0.6)], Vector3(-1.0 if s == "left" else 1.0, 0.3, 0), paint.darkened(0.12))
	box(st, xf, Vector3((l1 + r1) * 0.5, h + 0.05, high - 0.05), Vector3(r1 - l1 + 0.1, 0.2, 0.34), paint.darkened(0.3))
	for at: float in e.get("dormers", []):
		var x := w * (at - 0.5)
		var z := FACE + 0.22
		box(st, xf, Vector3(x, h * 0.36, z - 0.35), Vector3(1.5, h * 0.52, 0.9), paint.darkened(0.2))
		box(st, xf, Vector3(x, h * 0.36, z + 0.12), Vector3(1.0, h * 0.42, 0.06), Color("#4c6072"), Models.LIT_WINDOW)
		for dx: float in [-0.5, 0.0, 0.5]:
			box(st, xf, Vector3(x + dx, h * 0.36, z + 0.17), Vector3(0.09, h * 0.42, 0.06), frame)
		box(st, xf, Vector3(x, h * 0.16, z + 0.17), Vector3(1.1, 0.1, 0.08), frame)
		# Its round lid.
		var last := Vector2(-0.95, 0.0)
		for i in range(1, 6):
			var a := PI * i / 5.0
			var now := Vector2(-cos(a) * 0.95, sin(a) * 0.5)
			var mid := (last + now) * 0.5
			box(st, xf * Transform3D(Basis(Vector3.BACK, (now - last).angle()), Vector3(x + mid.x, h * 0.62 + mid.y, z - 0.28)), Vector3.ZERO, Vector3(last.distance_to(now) + 0.05, 0.12, 1.15), paint.darkened(0.3))
			_flat(st, xf, [Vector3(x + last.x, h * 0.62 + last.y, z + 0.12), Vector3(x + now.x, h * 0.62 + now.y, z + 0.12), Vector3(x, h * 0.6, z + 0.12)], Vector3.BACK, paint.darkened(0.1))
			last = now


## Floors of loggias (a zone's look "loggias"): deep cells between white fins, each with a solid piece of its front and
## iron bars beside it, from `y` to `top`, `n` floors of `cols` cells.
static func loggias(st: SurfaceTool, xf: Transform3D, long: float, y: float, top: float, cols: int, n: int, paint: Color, deep: float) -> void:
	var storey := (top - y) / n
	var pitch := long / cols
	box(st, xf, Vector3(long * 0.5, (y + top) * 0.5, 0.1), Vector3(long, top - y, 0.2), paint.darkened(0.3))
	for r in n:
		var foot := y + storey * r
		box(st, xf, Vector3(long * 0.5, foot, (FACE + deep) * 0.5), Vector3(long, 0.26, FACE + deep), paint)
		for c in cols:
			var x := pitch * (c + 0.5)
			var side := -1.0 if (c + r) % 3 == 0 else 1.0
			var lit := (r * 5 + c * 3) % 5 == 0
			box(st, xf, Vector3(x, foot + 1.35, 0.23), Vector3(pitch * 0.8, 2.1, 0.08), Color("#e6cf9c").darkened(0.1) if lit else Color("#6d808d"), Models.LIT_WINDOW if lit else Models.FIXED)
			for k: float in [-0.2, 0.12]:
				box(st, xf, Vector3(x + pitch * k, foot + 1.35, 0.29), Vector3(0.1, 2.1, 0.05), Color("#eceae4"))
			var solid := pitch * 0.62
			box(st, xf, Vector3(x + side * (pitch - solid) * 0.5, foot + 0.55, FACE + deep), Vector3(solid, 0.86, 0.1), paint.lightened(0.06))
			for k in 3 if r < 4 else 1:
				box(st, xf, Vector3(x - side * solid * 0.5, foot + 1.0 - k * 0.3, FACE + deep), Vector3(pitch - solid, 0.06, 0.06), Color("#33373b"))
	for c in cols + 1:
		box(st, xf, Vector3(clampf(pitch * c, 0.1, long - 0.1), (y + top) * 0.5, (FACE + deep) * 0.5 - 0.04), Vector3(0.2, top - y, FACE + deep), paint)
	box(st, xf, Vector3(long * 0.5, top, (FACE + deep) * 0.5 + 0.1), Vector3(long + 0.1, 0.36, FACE + deep + 0.2), paint)


# --- yards, a building site and old trees beside the street ------------------------------------

## More kinds of `stand`: a house in green net, an old street tree, yard fences, a wooden hut (from `stand_more`).
static func stand_yard(st: SurfaceTool, xf: Transform3D, kind: String, long: float, tint: Color) -> bool:
	match kind:
		"scaffold":
			# A house being done up: net over poles and decks, 17 m high and 9 m back from its foot.
			var tall := 16.5
			box(st, xf, Vector3(0, tall * 0.5, -4.5), Vector3(long - 0.7, tall, 8.4), Color("#d9d5c8"))
			for r in 5:
				for c in 3:
					box(st, xf, Vector3(long * (c / 3.0 - 0.33), 2.0 + r * 3.2, -0.28), Vector3(1.2, 1.7, 0.06), Color("#5a6a74"))
			var n := maxi(2, roundi(long / 2.6))
			for i in n:
				for r in 5:
					if (i + r) % 4 == 3:
						continue
					var shade := tint.lightened(0.1 * ((i * 2 + r) % 3))
					box(st, xf, Vector3(long * ((i + 0.5) / n - 0.5), 2.4 + r * 3.2, 0.62), Vector3(long / n - 0.05, 2.9, 0.05), shade)
			for i in 3:
				for r in 5:
					box(st, xf, Vector3(long * 0.5 + 0.5, 2.4 + r * 3.2, -1.4 - i * 2.8), Vector3(0.05, 2.9, 2.75), tint.darkened(0.08 * ((i + r) % 3)))
			for i in n + 1:
				box(st, xf, Vector3(long * (float(i) / n - 0.5), tall * 0.5 + 0.4, 0.72), Vector3(0.09, tall + 0.8, 0.09), STEEL)
			for r in 6:
				box(st, xf, Vector3(0, 0.75 + r * 3.2, 0.3), Vector3(long, 0.1, 0.9), Color("#a98a5c"))
		"plane":
			# An old street tree: a leaning trunk, two boughs, the crown high over the road's edge.
			var lean := xf * Transform3D(Basis(Vector3.BACK, 0.06), Vector3.ZERO)
			box(st, lean, Vector3(0, 2.8, 0), Vector3(0.36, 5.8, 0.36), Color("#574a40"))
			for s: float in [-1.0, 1.0]:
				box(st, lean * Transform3D(Basis(Vector3.BACK, -s * 0.5), Vector3(s * 0.75, 6.5, 0)), Vector3.ZERO, Vector3(0.2, 3.0, 0.2), Color("#574a40"))
			_blob(st, xf * Transform3D(Basis.IDENTITY, Vector3(0, 9.2, 0)), Vector3(long * 0.5, 2.6, long * 0.5), tint)
			_blob(st, xf * Transform3D(Basis(Vector3.UP, 0.5), Vector3(-long * 0.26, 7.6, 0.2)), Vector3(long * 0.34, 1.7, long * 0.34), tint.darkened(0.1))
			_blob(st, xf * Transform3D(Basis(Vector3.UP, 0.9), Vector3(long * 0.27, 8.0, -0.2)), Vector3(long * 0.33, 1.8, long * 0.33), tint.lightened(0.07))
			box(st, xf, Vector3(0, 0.05, 0), Vector3(1.5, 0.14, 1.5), Color("#6d5b48"))
		"matfence":
			# A nursery's yard: reed mats between green posts, dark green shrubs looking over.
			var n := maxi(2, roundi(long / 2.4))
			for i in n:
				var x := long * ((i + 0.5) / n - 0.5)
				box(st, xf, Vector3(x, 0.95, 0), Vector3(long / n - 0.1, 1.5, 0.08), tint.darkened(0.08 * (i % 2)))
				for y: float in [0.5, 1.4]:
					box(st, xf, Vector3(x, y, 0.05), Vector3(long / n - 0.1, 0.06, 0.05), tint.darkened(0.3))
				box(st, xf, Vector3(x, 1.5, -0.9), Vector3(long / n * 0.9, [1.2, 1.9, 1.5][i % 3], 0.9), LEAF.darkened(0.12).lightened(0.09 * (i % 3)))
			for i in n + 1:
				box(st, xf, Vector3(long * (float(i) / n - 0.5), 0.95, 0.02), Vector3(0.12, 1.9, 0.12), Color("#2e6b46"))
			box(st, xf, Vector3(0, 0.12, 0), Vector3(long, 0.28, 0.3), Color("#a7a49b"))
		"hut":
			# The yard's wooden shed under its low gable.
			box(st, xf, Vector3(0, 1.1, -1.4), Vector3(long, 2.2, 2.6), tint)
			for i in roundi(long / 0.45):
				box(st, xf, Vector3(long * ((i + 0.5) / roundf(long / 0.45) - 0.5), 1.1, -0.08), Vector3(0.06, 2.2, 0.05), tint.darkened(0.25))
			var edge := long * 0.5 + 0.35
			for s: float in [-1.0, 1.0]:
				_flat(st, xf, [Vector3(s * edge, 2.15, 0.3), Vector3(0, 3.15, 0.3), Vector3(0, 3.15, -3.0), Vector3(s * edge, 2.15, -3.0)], Vector3(s * 0.3, 1.0, 0), Color("#9c5b34").lightened(0.08 if s > 0.0 else 0.0))
			_flat(st, xf, [Vector3(-edge, 2.15, 0.02), Vector3(0, 3.15, 0.02), Vector3(edge, 2.15, 0.02)], Vector3.BACK, tint.lightened(0.1))
		"rustgate":
			# A yard behind rust-red bars, its sheet gate painted over by the street.
			var gate := minf(5.0, long * 0.4)
			var n := maxi(4, roundi(long / 0.42))
			for i in n + 1:
				box(st, xf, Vector3(long * (float(i) / n - 0.5), 1.0, 0), Vector3(0.06, 1.9, 0.06), tint)
			for y: float in [0.35, 1.7]:
				box(st, xf, Vector3(0, y, 0), Vector3(long, 0.09, 0.08), tint)
			for s: float in [-1.0, 1.0]:
				box(st, xf, Vector3(s * gate * 0.5, 1.2, 0.02), Vector3(0.24, 2.4, 0.24), tint.darkened(0.15))
			box(st, xf, Vector3(0, 0.45, 0.05), Vector3(gate, 0.75, 0.06), Color("#a8432f"))
			for i in 5:
				box(st, xf * Transform3D(Basis(Vector3.BACK, [0.4, -0.5, 0.2, -0.2, 0.6][i]), Vector3(gate * (i / 5.0 - 0.4), 0.46, 0.1)), Vector3.ZERO, Vector3(0.6, 0.14, 0.04), Color(str(["#e9e4d8", "#7a5bb0", "#e9e4d8", "#7fb8c9", "#e9e4d8"][i])))
		"bistro":
			# Folding tables and chairs out on the pavement, no parasol.
			var n := maxi(1, roundi(long / 2.4))
			for i in n:
				var x := long * ((i + 0.5) / n - 0.5)
				box(st, xf, Vector3(x, 0.74, 0), Vector3(1.0, 0.07, 0.7), tint)
				for s: float in [-1.0, 1.0]:
					box(st, xf * Transform3D(Basis(Vector3.BACK, s * 0.5), Vector3(x, 0.37, 0)), Vector3.ZERO, Vector3(0.06, 0.8, 0.5), Color("#26282c"))
					box(st, xf, Vector3(x + s * 0.88, 0.45, 0), Vector3(0.42, 0.06, 0.45), tint.lightened(0.1))
					box(st, xf * Transform3D(Basis(Vector3.BACK, -s * 0.2), Vector3(x + s * 1.12, 0.7, 0)), Vector3.ZERO, Vector3(0.06, 0.55, 0.45), tint.lightened(0.1))
		"siteoffice":
			# The building site's blue office boxes behind their fence of plastic leaves, the hirer's yellow
			# lettering between the rows and the fat heating pipes.
			stand(st, xf, "containers", long, tint)
			for k in 2:
				letters(st, xf, "BLASZAK-POL", Vector3(long * (k * 0.5 - 0.25), 3.0, 1.36), Vector3.RIGHT, 9.5, 0.12, Color("#f2c81e"))
			box(st, xf, Vector3(0, 5.5, 0), Vector3(long + 0.1, 0.14, 2.6), tint.darkened(0.25))
			box(st, xf, Vector3(0, 3.6, 1.42), Vector3(0.26, 3.2, 0.26), STEEL)
			box(st, xf, Vector3(0.9, 5.1, 1.42), Vector3(2.0, 0.26, 0.26), STEEL.darkened(0.08))
			var n := maxi(2, roundi(long / 1.5))
			for i in n:
				var leaf: Color = [Color("#4d5a38"), Color("#5f6b41"), Color("#434f33")][(i * 5) % 3]
				box(st, xf, Vector3(long * ((i + 0.5) / n - 0.5), 0.95, 2.2), Vector3(long / n + 0.02, 1.75 + 0.1 * (i % 3), 0.22 + 0.08 * (i % 2)), leaf)
				if i % 5 == 2:
					box(st, xf, Vector3(long * ((i + 0.5) / n - 0.5), 1.25, 2.38), Vector3(1.0, 0.7, 0.05), Color("#f0c02c"))
			for i in n * 2:
				box(st, xf, Vector3(long * ((i + 0.5) / (n * 2.0) - 0.5), 1.98, 2.24), Vector3(long / (n * 2.0), 0.2, 0.2), Color("#c9282d") if i % 2 == 0 else Color("#f1eee6"))
		"drum":
			# A cable drum on its pallet by the electrician's door.
			box(st, xf, Vector3(0, 0.1, 0), Vector3(long + 0.3, 0.2, 1.2), Color("#a98a5c"))
			for y: float in [0.28, 0.98]:
				for a: float in [0.0, PI * 0.25]:
					box(st, xf * Transform3D(Basis(Vector3.UP, a), Vector3(0, y, 0)), Vector3.ZERO, Vector3(long * 0.7, 0.1, long * 0.7), tint)
			box(st, xf, Vector3(0, 0.62, 0), Vector3(long * 0.5, 0.6, long * 0.5), Color("#d4d0c2"))
		_:
			return stand_poz(st, xf, kind, long, tint)
	return true


# --- Poznanska's parts (2026-12-24): office strips, paired windows, colonnades, round bays ------

## One flat pane or panel `w` by `h` round `at`, seen from the street: 2 triangles where a box takes 12.
static func pane(st: SurfaceTool, xf: Transform3D, at: Vector3, w: float, h: float, colour: Color, part := Models.FIXED) -> void:
	var a := Vector3(w * 0.5, 0, 0)
	var b := Vector3(0, h * 0.5, 0)
	quad(st, xf, at - a - b, at + a - b, at + a + b, at - a + b, colour, part)


## A zone of tall window strips let into a light wall (the white offices, Norway House): `fields` [[middle, width]
## in m along the wall], or `cols` even ones with `pier` m of wall between; `foot` and `cap` m of wall under and over.
static func strips(st: SurfaceTool, xf: Transform3D, long: float, low: float, high: float, n: int, look: Dictionary) -> void:
	var wall := Color(str(look["wall"]))
	var glass := Color(str(look.get("glass", "#4a7ba0")))
	var bar := Color(str(look.get("bar", "#8d989e")))
	var foot := low + float(look.get("foot", 0.5))
	var head := high - float(look.get("cap", 0.5))
	var fields: Array = look.get("fields", [])
	if fields.is_empty():
		var cols := int(look["cols"])
		var pier := float(look.get("pier", 1.0))
		for c in cols:
			fields.append([long / cols * (c + 0.5), long / cols - pier])
	if foot > low:
		box(st, xf, Vector3(long * 0.5, (low + foot) * 0.5, FACE * 0.5), Vector3(long, foot - low, FACE), wall)
	if high > head:
		box(st, xf, Vector3(long * 0.5, (head + high) * 0.5, FACE * 0.5), Vector3(long, high - head, FACE), wall)
	var x := 0.0
	for i in fields.size() + 1:
		var next := long if i == fields.size() else float(fields[i][0]) - float(fields[i][1]) * 0.5
		if next - x > 0.02:
			box(st, xf, Vector3((x + next) * 0.5, (foot + head) * 0.5, FACE * 0.5), Vector3(next - x, head - foot, FACE), wall)
		if i < fields.size():
			x = float(fields[i][0]) + float(fields[i][1]) * 0.5
	for i in fields.size():
		var cx := float(fields[i][0])
		var w := float(fields[i][1])
		var parts := maxi(1, roundi(w / float(look.get("split", 1.6))))
		for r in n:
			var a := foot + (head - foot) * r / n
			var b := foot + (head - foot) * (r + 1) / n
			for k in parts:
				var pick := (i * 5 + r * 3 + k * 7) % 9
				var tint := glass.lightened(0.25) if pick < 2 else glass.darkened(0.22) if pick > 6 else glass
				var lit := (i * 3 + r * 5 + k + int(long)) % 6 == 0
				pane(st, xf, Vector3(cx + w * ((k + 0.5) / parts - 0.5), (a + b) * 0.5, PANE), w / parts, b - a, tint, Models.LIT_WINDOW if lit else Models.FIXED)
			if r > 0:
				box(st, xf, Vector3(cx, a, PANE + 0.05), Vector3(w, float(look.get("rib", 0.3)), 0.1), bar.darkened(0.18))
		for k in range(1, parts):
			box(st, xf, Vector3(cx + w * (float(k) / parts - 0.5), (foot + head) * 0.5, PANE + 0.06), Vector3(0.09, head - foot, 0.12), bar)


## A zone of windows in pairs, each pair in its pale stone frame, on a wall ruled into squares (the 1950s school).
static func pairs(st: SurfaceTool, xf: Transform3D, long: float, low: float, high: float, n: int, look: Dictionary) -> void:
	var wall := Color(str(look["wall"]))
	var stone := Color(str(look.get("trim", "#cfc6b4")))
	var cols := int(look["cols"])
	var pitch := long / cols
	var storey := (high - low) / n
	var w := float(look.get("win_w", 0.86))
	var h := float(look.get("win_h", 1.7))
	var skip: Array = look.get("skip", [])
	box(st, xf, Vector3(long * 0.5, (low + high) * 0.5, FACE * 0.5), Vector3(long, high - low, FACE), wall)
	# `plain`: no ruled squares on the wall; `single`: one window a field (both 2026-12-24, the cheap far house).
	var plain := bool(look.get("plain", false))
	var one := bool(look.get("single", false))
	# `gone`: columns left out on every floor (a bay stands there); `flat_from`: from this floor of the zone up a pair's
	# stone frame lies flat and has no ledge, a fifth of its cost.
	var gone: Array = look.get("gone", [])
	var flat_from := int(look.get("flat_from", 99))
	for c in 0 if plain else cols + 1:
		box(st, xf, Vector3(clampf(pitch * c, 0.1, long - 0.1), (low + high) * 0.5, FACE + 0.03), Vector3(0.2, high - low, 0.12), wall.lightened(0.1))
	for r in n:
		if not plain or r == 0:
			box(st, xf, Vector3(long * 0.5, low + storey * r + 0.1, FACE + 0.03), Vector3(long, 0.2, 0.12), wall.lightened(0.1))
		for c in cols:
			if gone.has(c) or gone.has(float(c)):
				continue
			if one:
				var field := Vector3(pitch * (c + 0.5), low + storey * (r + 0.5), FACE)
				var hue := (c * 5 + r * 3) % 7
				if r < flat_from:
					box(st, xf, field + Vector3(0, -h * 0.5 - 0.1, 0.06), Vector3(w + 0.3, 0.14, 0.16), stone)
				pane(st, xf, field + Vector3(0, 0, 0.02), w + 0.1, h + 0.1, Color(str(look.get("frame", "#eeece6"))))
				for s: float in [-1.0, 1.0]:
					pane(st, xf, field + Vector3(s * w * 0.25, 0, 0.03), w * 0.5 - 0.1, h - 0.1, Color("#e6cf9c") if hue == 0 else Color("#465563") if hue % 2 == 0 else Color("#5b6f80"), Models.LIT_WINDOW if hue == 0 else Models.FIXED)
				continue
			if r == 0 and (skip.has(c) or skip.has(float(c))):
				continue
			var at := Vector3(pitch * (c + 0.5), low + storey * (r + 0.54), FACE + 0.05)
			if r >= flat_from:
				pane(st, xf, at + Vector3(0, 0, 0.07), w * 2.0 + 0.9, h + 0.42, stone)
				pane(st, xf, at + Vector3(0, -h * 0.5 - 0.16, 0.075), w * 2.0 + 0.6, 0.14, stone.darkened(0.3))
			else:
				box(st, xf, at, Vector3(w * 2.0 + 0.9, h + 0.42, 0.14), stone)
				box(st, xf, at + Vector3(0, -h * 0.5 - 0.16, 0.14), Vector3(w * 2.0 + 0.6, 0.14, 0.2), stone.darkened(0.3))
			for k in 2:
				var s := k * 2.0 - 1.0
				var pick := (c * 5 + r * 3 + k * 4) % 7
				var lit := pick == 0
				var tint := Color("#e6cf9c") if lit else Color("#d9dcd8") if pick == 3 else Color("#465563") if pick % 2 == 0 else Color("#5b6f80")
				var spot := at + Vector3(s * (w * 0.5 + 0.17), 0.02, 0.08)
				pane(st, xf, spot, w, h, Color("#eeece6"))
				pane(st, xf, spot + Vector3(0, 0, 0.01), w - 0.16, h - 0.16, tint, Models.LIT_WINDOW if lit else Models.FIXED)


## What a house's row adds to its walls, after its floors (metres along the wall, up from the ground):
## posts [[x, low, high, r, out, colour, "stone", block height]] round columns, or square ones of rough blocks;
## ledges [{x, y, w, deep, front, paint}] balconies anywhere; bows [{at, w, deep, low, storey, n, wall, trim}] bays;
## gable {at, w, low, h, wall, trim}; gallery {from, to, low, high, deep, paint, panes}; eave {deep, h, paint};
## ends {left, right, paint} m of wall that closes the ends of a front; discs [[x, y, r, colour, out]]; flags [[x, y, colour]].
static func extras(st: SurfaceTool, xf: Transform3D, long: float, row: Dictionary) -> void:
	for m: Dictionary in row.get("masonry", []):
		masonry(st, xf, long, row, m)
	for p: Array in row.get("posts", []):
		var own := xf * Transform3D(Basis.IDENTITY, Vector3(float(p[0]), 0, FACE + float(p[4])))
		if p.size() > 6:
			_stone_post(st, own, float(p[1]), float(p[2]), float(p[3]), Color(str(p[5])), float(p[7]) if p.size() > 7 else 0.7)
		else:
			_drum(st, own, float(p[1]), float(p[2]), float(p[3]), Color(str(p[5])))
	for l: Dictionary in row.get("ledges", []):
		balcony(st, xf * Transform3D(Basis.IDENTITY, Vector3(float(l["x"]), 0, 0)), float(l["y"]), float(l["w"]), float(l.get("deep", 0.9)), str(l.get("front", "iron")), Color(str(l.get("paint", "#e4e0d6"))))
	for b: Dictionary in row.get("bows", []):
		_round_bay(st, xf, b)
	if row.has("gable"):
		_gable(st, xf, row["gable"])
	if row.has("gallery"):
		_gallery(st, xf, row["gallery"])
	if row.has("eave"):
		var e: Dictionary = row["eave"]
		var deep := float(e["deep"])
		box(st, xf, Vector3(long * 0.5, float(row["h"]) + float(e["h"]) * 0.5, (FACE + deep) * 0.5), Vector3(long + 0.3, float(e["h"]), FACE + deep), Color(str(e["paint"])))
		box(st, xf, Vector3(long * 0.5, float(row["h"]) - 0.1, FACE + deep * 0.35), Vector3(long, 0.2, deep * 0.7), Color(str(e["paint"])).darkened(0.25))
	if row.has("ends"):
		var e: Dictionary = row["ends"]
		for side: String in ["left", "right"]:
			var back := float(e.get(side, 0.0))
			if back > 0.0:
				var x := 0.1 if side == "left" else long - 0.1
				box(st, xf, Vector3(x, float(row["gf"]) * 0.5, FACE * 0.5 - back * 0.5), Vector3(0.2, float(row["gf"]), back + FACE - 0.04), Color(str(row["wall"])))
				box(st, xf, Vector3(x, (float(row["gf"]) + float(row["h"])) * 0.5, FACE * 0.5 - back * 0.5), Vector3(0.2, float(row["h"]) - float(row["gf"]), back + FACE - 0.04), Color(str(e.get("paint", row["wall"]))))
	for d: Array in row.get("discs", []):
		var out := FACE + float(d[4])
		for i in 10:
			var a := TAU * i / 10.0
			var b := TAU * (i + 1) / 10.0
			var mid := Vector3(float(d[0]), float(d[1]), out)
			tri(st, xf, mid, mid + Vector3(cos(a), sin(a), 0) * float(d[2]), mid + Vector3(cos(b), sin(b), 0) * float(d[2]), Color(str(d[3])), Models.LIT_SIGN)
	for f: Array in row.get("flags", []):
		var own := xf * Transform3D(Basis(Vector3.RIGHT, -0.9), Vector3(float(f[0]), float(f[1]), FACE))
		box(st, own, Vector3(0, 0, 1.1), Vector3(0.07, 0.07, 2.2), STEEL)
		box(st, xf, Vector3(float(f[0]), float(f[1]) + 0.75, FACE + 1.2), Vector3(0.05, 1.25, 1.1), Color(str(f[2])))


## A round column of eight faces.
static func _drum(st: SurfaceTool, xf: Transform3D, low: float, high: float, r: float, colour: Color) -> void:
	for i in 8:
		var a := TAU * i / 8.0
		var b := TAU * (i + 1) / 8.0
		var p := Vector3(cos(a) * r, 0, sin(a) * r)
		var q := Vector3(cos(b) * r, 0, sin(b) * r)
		var n := xf.basis * (p + q).normalized()
		var up := Vector3(0, high, 0)
		var down := Vector3(0, low, 0)
		var tint := colour.lightened(0.1) if i % 4 == 1 else colour
		Props.tri(st, xf * (q + down), xf * (p + down), xf * (p + up), n, tint)
		Props.tri(st, xf * (q + down), xf * (p + up), xf * (q + up), n, tint)


## A square pillar of rough stone blocks.
static func _stone_post(st: SurfaceTool, xf: Transform3D, low: float, high: float, r: float, colour: Color, course := 0.7) -> void:
	box(st, xf, Vector3(0, (low + high) * 0.5, 0), Vector3(r * 1.7, high - low, r * 1.7), colour.darkened(0.3))
	var n := maxi(2, roundi((high - low) / course))
	var step := (high - low) / n
	for i in n:
		box(st, xf, Vector3(0, low + step * (i + 0.5), 0), Vector3(r * 2.0, step - 0.12, r * 2.0), colour.lightened(0.06 * (i % 2)))


## A bay that stands out over the street in three faces, a window in each on every floor.
static func _round_bay(st: SurfaceTool, xf: Transform3D, b: Dictionary) -> void:
	var at := float(b["at"])
	var w := float(b["w"])
	var deep := float(b.get("deep", 1.0))
	var low := float(b["low"])
	var storey := float(b["storey"])
	var n := int(b["n"])
	var top := low + storey * n
	var wall := Color(str(b["wall"]))
	var trim := Color(str(b["trim"]))
	var pts: Array[Vector2] = [Vector2(at - w * 0.5, FACE - 0.05), Vector2(at - w * 0.27, FACE + deep), Vector2(at + w * 0.27, FACE + deep), Vector2(at + w * 0.5, FACE - 0.05)]
	for f in 3:
		var p := pts[f]
		var q := pts[f + 1]
		var right := Vector3(q.x - p.x, 0, q.y - p.y).normalized()
		var out := Vector3(-right.z, 0, right.x)
		var wide := p.distance_to(q)
		var own := xf * Transform3D(Basis(right, Vector3.UP, out), Vector3((p.x + q.x) * 0.5, 0, (p.y + q.y) * 0.5))
		pane(st, own, Vector3(0, (low + top) * 0.5, 0), wide, top - low, wall)
		var ww := wide * (0.66 if f == 1 else 0.56)
		for r in n:
			var y := low + storey * r
			box(st, own, Vector3(0, y + 0.1, 0.04), Vector3(wide + 0.1, 0.24, 0.24), trim)
			var mid := Vector3(0, y + storey * 0.54, 0.0)
			var lit := (r * 2 + f + int(at)) % 5 == 0
			pane(st, own, mid + Vector3(0, 0, 0.02), ww + 0.2, storey * 0.62 + 0.2, Color("#efece4"))
			pane(st, own, mid + Vector3(0, 0, 0.04), ww, storey * 0.62, Color("#e6cf9c") if lit else Color("#465867"), Models.LIT_WINDOW if lit else Models.FIXED)
			for k in (2 if f == 1 else 1):
				box(st, own, mid + Vector3(ww * (0.0 if f != 1 else k / 3.0 - 1.0 / 6.0), 0, 0.05), Vector3(0.1, storey * 0.62, 0.05), Color("#efece4"))
			box(st, own, mid + Vector3(0, storey * 0.14, 0.05), Vector3(ww, 0.08, 0.05), Color("#efece4"))
		box(st, own, Vector3(0, top + 0.1, 0.1), Vector3(wide + 0.25, 0.32, 0.4), trim)
	# Its underside, drawn in to the wall, and its flat top.
	var foot := Vector3(at, low - 0.9, FACE)
	for f in 3:
		tri(st, xf, Vector3(pts[f].x, low, pts[f].y), Vector3(pts[f + 1].x, low, pts[f + 1].y), foot, wall.darkened(0.22))
	quad(st, xf, Vector3(pts[0].x, top + 0.25, pts[0].y), Vector3(pts[1].x, top + 0.25, pts[1].y), Vector3(pts[2].x, top + 0.25, pts[2].y), Vector3(pts[3].x, top + 0.25, pts[3].y), trim.darkened(0.15))


## A gable over the eaves with its three arched windows in a row.
static func _gable(st: SurfaceTool, xf: Transform3D, g: Dictionary) -> void:
	var at := float(g["at"])
	var half := float(g["w"]) * 0.5
	var low := float(g["low"])
	var h := float(g["h"])
	var trim := Color(str(g["trim"]))
	tri(st, xf, Vector3(at - half, low, FACE), Vector3(at + half, low, FACE), Vector3(at, low + h, FACE), Color(str(g["wall"])))
	for s: float in [-1.0, 1.0]:
		var p := Vector2(at + s * half, low)
		var q := Vector2(at, low + h)
		var mid := (p + q) * 0.5
		var turn := (q - p).angle() if s < 0.0 else (p - q).angle()
		box(st, xf * Transform3D(Basis(Vector3.BACK, turn), Vector3(mid.x, mid.y + 0.1, FACE + 0.1)), Vector3.ZERO, Vector3(p.distance_to(q) + 0.3, 0.3, 0.8), trim)
	for k in 3:
		var x := at + (k - 1) * 0.95
		pane(st, xf, Vector3(x, low + h * 0.36, FACE + 0.03), 0.66, 1.3 if k == 1 else 1.05, Color("#465867"))
		box(st, xf, Vector3(x, low + h * 0.36 + (0.72 if k == 1 else 0.6), FACE + 0.05), Vector3(0.86, 0.14, 0.1), trim)


## A glazed gallery hung on the wall, white bars and two rows of panes, its stone rim round it.
static func _gallery(st: SurfaceTool, xf: Transform3D, g: Dictionary) -> void:
	var a := float(g["from"])
	var b := float(g["to"])
	var low := float(g["low"])
	var high := float(g["high"])
	var deep := float(g["deep"])
	var stone := Color(str(g["paint"]))
	var mid := (a + b) * 0.5
	box(st, xf, Vector3(mid, low + 0.3, FACE + deep * 0.5), Vector3(b - a, 0.6, deep), stone)
	box(st, xf, Vector3(mid, high - 0.2, FACE + deep * 0.5 + 0.1), Vector3(b - a + 0.2, 0.4, deep + 0.2), stone.lightened(0.08))
	for s: float in [a + 0.2, b - 0.2]:
		box(st, xf, Vector3(s, (low + high) * 0.5, FACE + deep * 0.5), Vector3(0.4, high - low, deep), stone)
	var foot := low + 0.6
	var head := high - 0.4
	var n := int(g["panes"])
	var w := (b - a - 0.8) / n
	for i in n:
		var x := a + 0.4 + w * (i + 0.5)
		var pick := (i * 5) % 7
		pane(st, xf, Vector3(x, (foot + head) * 0.5, FACE + deep - 0.1), w, head - foot, Color("#e6cf9c") if pick < 2 else Color("#6f8a99") if pick < 5 else Color("#a9bcc4"), Models.LIT_WINDOW)
	for i in n + 1:
		box(st, xf, Vector3(a + 0.4 + w * i, (foot + head) * 0.5, FACE + deep - 0.03), Vector3(0.14 if i % 4 else 0.26, head - foot, 0.12), Color("#eeece6"))
	box(st, xf, Vector3(mid, lerpf(foot, head, 0.62), FACE + deep - 0.03), Vector3(b - a - 0.8, 0.12, 0.12), Color("#eeece6"))


## A head with a fine head of hair (`hair`) on the poster in a window: a hairdresser's, a clinic's.
static func portrait(st: SurfaceTool, xf: Transform3D, ow: float, foot: float, tall: float, hair: Color) -> void:
	var x := ow * 0.12
	var y := foot + tall * 0.4
	var s := minf(ow, tall) * 0.5
	box(st, xf, Vector3(x, y - s * 0.52, PANE + 0.08), Vector3(s * 0.95, s * 0.34, 0.03), Color("#c98f6c"))
	box(st, xf, Vector3(x, y + s * 0.18, PANE + 0.09), Vector3(s * 0.78, s * 0.8, 0.04), hair)
	box(st, xf, Vector3(x, y - s * 0.06, PANE + 0.115), Vector3(s * 0.54, s * 0.68, 0.04), Color("#dca67f"))
	box(st, xf, Vector3(x, y - s * 0.32, PANE + 0.13), Vector3(s * 0.56, s * 0.2, 0.03), hair.darkened(0.1))
	for k: float in [-0.13, 0.13]:
		box(st, xf, Vector3(x + s * k, y + s * 0.02, PANE + 0.13), Vector3(s * 0.09, s * 0.07, 0.02), Color("#26282c"))
	box(st, xf, Vector3(0, foot + tall * 0.9, PANE + 0.06), Vector3(ow * 0.86, tall * 0.1, 0.03), Color("#eceae4"))


## More of what stands on a pavement.
static func stand_poz(st: SurfaceTool, xf: Transform3D, kind: String, long: float, tint: Color) -> bool:
	match kind:
		"crook":
			# Warsaw's old lamp: a tall cast post, its head bent over like a shepherd's crook, a bell for a shade.
			box(st, xf, Vector3(0, 0.55, 0), Vector3(0.42, 1.1, 0.42), tint)
			box(st, xf, Vector3(0, 1.25, 0), Vector3(0.3, 0.3, 0.3), tint.lightened(0.08))
			box(st, xf, Vector3(0, 4.2, 0), Vector3(0.17, 5.9, 0.17), tint)
			box(st, xf, Vector3(0, 5.0, 0), Vector3(0.26, 0.16, 0.26), tint)
			var last := Vector3(0, 7.1, 0)
			for k in 7:
				var a := PI * (1.0 - (k + 1) / 6.0)
				var next := Vector3(0, 7.1 + sin(a) * 0.75, 0.75 + cos(a) * 0.75)
				Props.beam(st, xf * last, xf * next, 0.11, 0.11, tint, xf.basis.x)
				last = next
			var bell := xf * Transform3D(Basis.IDENTITY, Vector3(0, 6.35, 1.42))
			box(st, bell, Vector3(0, 0.3, 0), Vector3(0.22, 0.3, 0.22), tint)
			for k in 6:
				var a := TAU * k / 6.0
				var b := TAU * (k + 1) / 6.0
				var p := Vector3(cos(a) * 0.42, -0.1, sin(a) * 0.42)
				var q := Vector3(cos(b) * 0.42, -0.1, sin(b) * 0.42)
				Props.tri(st, bell * q, bell * p, bell * Vector3(0, 0.25, 0), bell.basis * (p + q + Vector3.UP * 0.6).normalized(), tint)
			box(st, bell, Vector3(0, -0.18, 0), Vector3(0.46, 0.2, 0.46), Color("#f6e6b4"), Models.LIT_WINDOW)
		"tables":
			# Folding wooden tables and chairs in a row by the wall.
			var n := maxi(1, roundi(long / 2.4))
			for i in n:
				var x := long * ((i + 0.5) / n - 0.5)
				box(st, xf, Vector3(x, 0.74, 0), Vector3(0.95, 0.08, 0.75), tint)
				box(st, xf, Vector3(x, 0.36, 0), Vector3(0.5, 0.7, 0.06), Color("#2b2d30"))
				for s: float in [-1.0, 1.0]:
					box(st, xf, Vector3(x + s * 0.78, 0.46, 0), Vector3(0.42, 0.06, 0.45), tint.darkened(0.1))
					box(st, xf, Vector3(x + s * 1.0, 0.72, 0), Vector3(0.06, 0.4, 0.45), tint.darkened(0.1))
					box(st, xf, Vector3(x + s * 0.8, 0.22, 0), Vector3(0.36, 0.44, 0.06), Color("#2b2d30"))
		"deck":
			# A restaurant's garden on its low dark deck: crates of greens on the edge, tables, pots of flowers.
			box(st, xf, Vector3(0, 0.17, 0), Vector3(long, 0.34, 3.0), Color("#33363a"))
			var n := maxi(1, roundi(long / 2.5))
			for i in n:
				var x := long * ((i + 0.5) / n - 0.5)
				box(st, xf, Vector3(x - 0.45, 0.62, 1.15), Vector3(1.15, 0.56, 0.55), Color("#c08a3e"))
				var up: float = [0.7, 1.15, 0.5][i % 3]
				box(st, xf, Vector3(x - 0.45, 0.9 + up * 0.5, 1.15), Vector3(0.95, up, 0.5), LEAF.lightened(0.07 * (i % 3)))
				box(st, xf, Vector3(x + 0.7, 1.12, 1.15), Vector3(0.34, 0.26, 0.34), [Color("#d9572c"), Color("#e6b02e"), Color("#c23b4e")][i % 3])
				box(st, xf, Vector3(x + 0.7, 0.68, 1.15), Vector3(0.3, 0.62, 0.3), Color("#2b2d30"))
				box(st, xf, Vector3(x, 1.06, -0.3), Vector3(0.95, 0.07, 0.8), Color("#d3b98a"))
				for s: float in [-1.0, 1.0]:
					box(st, xf, Vector3(x + s * 0.8, 0.85, -0.3), Vector3(0.42, 0.5, 0.45), tint)
			box(st, xf, Vector3(0, 1.5, 1.42), Vector3(long, 0.07, 0.07), Color("#e4e0d6"))
		"shrubs":
			# A bed of low bushes, no two the same height, behind its little iron rail.
			var n := maxi(2, roundi(long / 0.9))
			for i in n:
				var h: float = [0.5, 0.8, 0.62, 0.95][i % 4]
				var own := xf * Transform3D(Basis(Vector3.UP, i * 0.5), Vector3(long * ((i + 0.5) / n - 0.5), h * 0.5, 0.25 * (i % 2) - 0.1))
				box(st, own, Vector3.ZERO, Vector3(0.95, h, 0.9), tint.lightened(0.05 * (i % 3)))
				box(st, own, Vector3(0.1, h * 0.5, 0), Vector3(0.6, 0.3, 0.55), tint.lightened(0.12))
			box(st, xf, Vector3(0, 0.5, 0.95), Vector3(long, 0.06, 0.06), Color("#26282c"))
			for s: float in [-0.5, 0.0, 0.5]:
				box(st, xf, Vector3(long * s, 0.27, 0.95), Vector3(0.07, 0.54, 0.07), Color("#26282c"))
		_:
			return stand_hairpin(st, xf, kind, long, tint)
	return true


# --- the hairpin at the Nobu Hotel: planted ledges, plaster bays, a temple front, a mural ------

## More `extras` (from `extra`): "block" sides and roof for a house higher than the city's own box, "ledge" grasses along
## a terrace, "wires" gold lines over dark glass, "swell" a plaster bay swelling out of the wall, "temple" a gable over
## pilasters, "rays" the stones round an arch, "oval" a barred oval window, "bulbs" a string of lamps, "tags" the
## street's spray paint, "ramp" a door's steps with its iron rail.
static func extra_more(st: SurfaceTool, xf: Transform3D, e: Dictionary, w: float, h: float, deep: float, paint: Color, ink: Color) -> void:
	match str(e["k"]):
		"block":
			# `deep` m back from the face, `h` high, a hipped roof `up` m over it in `ink`.
			var up := float(e.get("up", 1.2))
			var out := float(e.get("eave", 0.35))
			var z0 := FACE + out
			var z1 := FACE - deep - out
			for s: float in [-1.0, 1.0]:
				_flat(st, xf, [Vector3(s * w * 0.5, 0, FACE - 0.02), Vector3(s * w * 0.5, 0, FACE - deep), Vector3(s * w * 0.5, h, FACE - deep), Vector3(s * w * 0.5, h, FACE - 0.02)], Vector3(s, 0, 0), paint)
			_flat(st, xf, [Vector3(-w * 0.5, 0, FACE - deep), Vector3(w * 0.5, 0, FACE - deep), Vector3(w * 0.5, h, FACE - deep), Vector3(-w * 0.5, h, FACE - deep)], Vector3.FORWARD, paint)
			var half := w * 0.5 + out
			var ridge := maxf(0.05, half - (z0 - z1) * 0.5)
			var mid := (z0 + z1) * 0.5
			box(st, xf, Vector3(0, h - 0.06, mid), Vector3(half * 2.0, 0.16, z0 - z1), paint.darkened(0.12))
			var peak := h + up
			_flat(st, xf, [Vector3(-half, h, z0), Vector3(half, h, z0), Vector3(ridge, peak, mid), Vector3(-ridge, peak, mid)], Vector3(0, 1, 0.6), ink)
			_flat(st, xf, [Vector3(-half, h, z1), Vector3(half, h, z1), Vector3(ridge, peak, mid), Vector3(-ridge, peak, mid)], Vector3(0, 1, -0.6), ink.darkened(0.1))
			for s: float in [-1.0, 1.0]:
				_flat(st, xf, [Vector3(s * half, h, z0), Vector3(s * half, h, z1), Vector3(s * ridge, peak, mid)], Vector3(s * 0.6, 1, 0), ink.lightened(0.07))
		"ledge":
			# Clumps of grass and low shrubs leaning over a terrace's edge, `deep` m out of the wall.
			var n := maxi(2, roundi(w / 0.62))
			for i in n:
				var dice := (i * 7 + roundi(w)) % 9
				if dice == 0:
					continue
				var tall: float = h * [0.55, 1.0, 0.7, 0.45, 0.85][i % 5]
				var x := w * ((i + 0.5) / n - 0.5)
				var green: Color = [Color("#7f9a3e"), Color("#a9a24a"), Color("#557a38"), Color("#93ad4c")][dice % 4]
				var wide := w / n * (0.75 + 0.1 * (dice % 4))
				for s: float in [-1.0, 1.0]:
					tri(st, xf, Vector3(x - wide * 0.5, 0, deep), Vector3(x + wide * 0.5, 0, deep), Vector3(x + s * wide * 0.75, tall * (0.8 if s > 0.0 else 1.0), deep + 0.25), green.lightened(0.1 if s > 0.0 else 0.0))
				tri(st, xf, Vector3(x - wide * 0.62, 0, deep + 0.05), Vector3(x + wide * 0.62, 0, deep + 0.05), Vector3(x + 0.05, tall * 0.62, deep + 0.4), green.darkened(0.12))
		"wires":
			# Loose gold curves on the glass, flat to it: low hills one inside the other at its foot, and a long line
			# that swings from the ceiling to the floor and up again behind them.
			var gold := func(pts: Array, z: float) -> void:
				for i in pts.size() - 1:
					var along: Vector2 = pts[i + 1] - pts[i]
					var off := Vector2(-along.y, along.x).normalized() * 0.028
					var p: Vector2 = pts[i] - along.normalized() * 0.01
					var q: Vector2 = pts[i + 1] + along.normalized() * 0.01
					_flat(st, xf, [Vector3(p.x - off.x, p.y - off.y, z), Vector3(q.x - off.x, q.y - off.y, z), Vector3(q.x + off.x, q.y + off.y, z), Vector3(p.x + off.x, p.y + off.y, z)], Vector3.BACK, paint, Models.LIT_SIGN)
			var turns := maxi(1, roundi(w / 7.0))
			var span := w / turns
			for t in turns:
				var left := -w * 0.5 + span * t
				for k in 2:
					var arc: Array = []
					var half: float = span * [0.2, 0.13][k]
					var mid: float = left + span * ([0.34, 0.6, 0.42][t % 3] + k * 0.05)
					for i in 8:
						var ang := PI * (1.0 - i / 7.0)
						arc.append(Vector2(mid + cos(ang) * half, sin(ang) * h * [0.62, 0.36][k]))
					gold.call(arc, deep + 0.005 * k)
				var swing: Array = []
				var dip: float = h * [0.12, 0.3, 0.2][t % 3]
				for i in 11:
					var u := i / 10.0
					swing.append(Vector2(left + span * u, lerpf(dip, h, pow(0.5 + 0.5 * cos(TAU * u), 1.4))))
				gold.call(swing, deep + 0.012)
		"glasshood":
			# An old glass canopy over a ground floor: panes on iron arms, `deep` m out, its wall edge `h` over its
			# front edge; `ml`, `mr` how much its front edge runs on past its ends, to meet the next wall's round a corner.
			var ml := float(e.get("ml", 0.0))
			var mr := float(e.get("mr", 0.0))
			var n := maxi(2, roundi(w / 0.95))
			for i in n + 1:
				var t := float(i) / n
				var back := Vector3(w * (t - 0.5), h, FACE + 0.02)
				var front := Vector3(lerpf(-w * 0.5 - ml, w * 0.5 + mr, t), 0, FACE + deep)
				quad(st, xf, back + Vector3(-0.035, 0.05, 0), back + Vector3(0.035, 0.05, 0), front + Vector3(0.035, 0.05, 0.06), front + Vector3(-0.035, 0.05, 0.06), ink)
				if i < n:
					var t2 := float(i + 1) / n
					quad(st, xf, back, Vector3(w * (t2 - 0.5), h, FACE + 0.02), Vector3(lerpf(-w * 0.5 - ml, w * 0.5 + mr, t2), 0, FACE + deep), front, paint.lightened(0.1 * (i % 3)))
				if i % 3 == 0:
					# The arm under it, back to the wall.
					var foot := Vector3(back.x, -0.75, FACE)
					_flat(st, xf, [foot, foot + Vector3(0, 0.09, 0), front + Vector3(0, -0.02, -0.15), front + Vector3(0, -0.1, -0.15)], Vector3.RIGHT, ink)
					_flat(st, xf, [foot, foot + Vector3(0, 0.09, 0), front + Vector3(0, -0.02, -0.15), front + Vector3(0, -0.1, -0.15)], Vector3.LEFT, ink)
			box(st, xf, Vector3((mr - ml) * 0.5, 0, FACE + deep), Vector3(w + ml + mr, 0.09, 0.06), ink)
			box(st, xf, Vector3(0, h, FACE + 0.04), Vector3(w, 0.08, 0.08), ink)
		"swell":
			_swell(st, xf, w, h, deep, int(e.get("n", 2)), paint, ink)
		"temple":
			# Four flat pilasters over the ground floor and a gable with its carving: `h` to the gable's foot, `up` its rise.
			var up := float(e.get("up", 3.2))
			for i in 4:
				var x := w * (i / 3.0 - 0.5) * 0.86
				box(st, xf, Vector3(x, h * 0.5, FACE + deep * 0.5), Vector3(0.85, h, deep), paint.lightened(0.05))
				box(st, xf, Vector3(x, h - 0.3, FACE + deep * 0.6), Vector3(1.15, 0.5, deep * 1.2), paint.lightened(0.1))
			box(st, xf, Vector3(0, h + 0.35, FACE + deep * 0.5 + 0.1), Vector3(w + 0.5, 0.7, deep + 0.4), paint)
			var foot := h + 0.7
			_flat(st, xf, [Vector3(-w * 0.5, foot, FACE + deep), Vector3(w * 0.5, foot, FACE + deep), Vector3(0, foot + up, FACE + deep)], Vector3.BACK, paint.darkened(0.12))
			for s: float in [-1.0, 1.0]:
				var a := Vector2(s * (w * 0.5 + 0.35), foot)
				var b := Vector2(0, foot + up + 0.12)
				var mid := (a + b) * 0.5
				box(st, xf * Transform3D(Basis(Vector3.BACK, atan2(b.y - a.y, b.x - a.x)), Vector3(mid.x, mid.y + 0.12, FACE + deep * 0.5 + 0.2)), Vector3.ZERO, Vector3(a.distance_to(b) + 0.2, 0.46, deep + 0.7), paint.lightened(0.05))
				_flat(st, xf, [Vector3(s * (w * 0.5 + 0.35), foot + 0.4, FACE + deep), Vector3(0, foot + up + 0.5, FACE + deep), Vector3(0, foot + up + 0.5, FACE - 7.0), Vector3(s * (w * 0.5 + 0.35), foot + 0.4, FACE - 7.0)], Vector3(s * 0.4, 1, 0), ink)
			# The carving: figures round a shield, as humps of stone.
			for i in 7:
				var x := w * (i - 3) * 0.095
				var tall := up * (0.62 - absi(i - 3) * 0.15)
				box(st, xf * Transform3D(Basis(Vector3.BACK, (i - 3) * -0.13), Vector3(x, foot + 0.25 + tall * 0.5, FACE + deep + 0.1)), Vector3.ZERO, Vector3(w * 0.06, tall, 0.22), paint.lightened(0.12 if i % 2 == 0 else 0.0))
		"rays":
			# The stones round an arch, each a little out of the wall: `w` the opening, its spring at the row's `y`.
			var n := int(e.get("n", 7))
			for i in n:
				var a := PI * (i + 0.5) / n
				var r := w * 0.5 + 0.1 + h * 0.5
				box(st, xf * Transform3D(Basis(Vector3.BACK, a), Vector3(cos(a) * r, sin(a) * r, FACE + deep * 0.5)), Vector3.ZERO, Vector3(h * (1.3 if i == n / 2 else 1.0), PI * r / n * 0.8, deep * (1.6 if i == n / 2 else 1.0)), paint.lightened(0.07 * (i % 2)))
		"oval":
			disc(st, xf, Vector2.ZERO, Vector2(w * 0.5 + 0.16, h * 0.5 + 0.16), FACE + 0.03, ink, 12)
			disc(st, xf, Vector2.ZERO, Vector2(w * 0.5, h * 0.5), FACE + 0.05, paint, 12, Models.LIT_WINDOW)
			for i in 3:
				box(st, xf, Vector3(w * (i - 1) * 0.28, 0, FACE + 0.08), Vector3(0.05, h * (0.95 if i == 1 else 0.75), 0.04), Color("#26282c"))
			box(st, xf, Vector3(0, 0, FACE + 0.08), Vector3(w * 0.95, 0.05, 0.04), Color("#26282c"))
		"mirror":
			# A strip of old mirror glass up a front, pane by pane, a plain window in every storey.
			var n := maxi(3, roundi(h / 1.12))
			for i in n:
				var y := h * (i + 0.5) / n
				box(st, xf, Vector3(0, y, FACE + 0.05), Vector3(w, h / n - 0.05, 0.08), paint.lerp(ink, [0.1, 0.7, 0.35, 0.9, 0.0][i % 5]))
				if i % 3 == 1:
					box(st, xf, Vector3(0, y, FACE + 0.1), Vector3(w * 0.6, h / n * 1.35, 0.06), Color("#3f5263"), Models.LIT_WINDOW)
					box(st, xf, Vector3(0, y, FACE + 0.14), Vector3(0.08, h / n * 1.35, 0.05), Color("#eceae4"))
			quad(st, xf, Vector3(-w * 0.5, h * 0.1, FACE + 0.11), Vector3(-w * 0.2, h * 0.1, FACE + 0.11), Vector3(w * 0.5, h * 0.42, FACE + 0.11), Vector3(w * 0.2, h * 0.42, FACE + 0.11), ink.lightened(0.25))
		"rings":
			# Three linked rings in the plaster.
			for i in 3:
				var at := Vector2(w * (i - 1) * 0.27, 0)
				disc(st, xf, at, Vector2(w * 0.24, h * 0.5), FACE + 0.03 + i * 0.02, paint.darkened(0.25), 8)
				disc(st, xf, at, Vector2(w * 0.17, h * 0.34), FACE + 0.04 + i * 0.02, paint, 8)
		"bricks":
			# A pier in dark glazed brick: its joints as fine lines.
			box(st, xf, Vector3(0, h * 0.5, FACE + 0.05), Vector3(w, h, 0.12), paint)
			for i in range(1, roundi(h / 0.36)):
				box(st, xf, Vector3(0, i * 0.36, FACE + 0.115), Vector3(w, 0.05, 0.02), ink)
		"dish":
			# A satellite dish on its arm, as on every house of this kind.
			box(st, xf, Vector3(0, 0, FACE + 0.2), Vector3(0.07, 0.07, 0.4), Color("#6d7174"))
			disc(st, xf * Transform3D(Basis(Vector3.UP, 0.35), Vector3(0, 0, 0.1)), Vector2.ZERO, Vector2(w * 0.5, w * 0.55), FACE + 0.36, paint, 9)
			disc(st, xf * Transform3D(Basis(Vector3.UP, 0.35), Vector3(0, 0, 0.1)), Vector2.ZERO, Vector2(w * 0.24, w * 0.26), FACE + 0.38, ink, 7)
		"bulbs":
			var n := maxi(3, roundi(w / 0.55))
			box(st, xf, Vector3(0, 0.1, FACE + deep), Vector3(w, 0.04, 0.04), Color("#26282c"))
			for i in n:
				box(st, xf, Vector3(w * ((i + 0.5) / n - 0.5), 0.0, FACE + deep), Vector3(0.12, 0.14, 0.12), Color("#ffdf94"), Models.LIT_SIGN)
		"tags":
			# Two sprayed scrawls, strokes only: no word.
			var n := maxi(4, roundi(w / 0.3))
			for i in n:
				var turn: float = [0.35, -0.5, 1.45, -1.2, 0.1, 1.1, -0.25][i % 7]
				box(st, xf * Transform3D(Basis(Vector3.BACK, turn), Vector3(w * ((i + 0.5) / n - 0.5), h * [0.4, 0.62, 0.5, 0.35][i % 4], FACE + 0.02)), Vector3.ZERO, Vector3(h * 0.62, 0.075, 0.03), paint if i < n * 0.6 else ink)
		"ramp":
			# Steps up to a raised door from the street's side, a pale stone cheek and a bent iron rail each side.
			for i in 3:
				box(st, xf, Vector3(0, h * (i + 0.5) / 3.0, FACE + deep * (3 - i) / 6.0), Vector3(w, h / 3.0 + 0.02, deep * (3 - i) / 3.0), paint.lightened(0.05 * i))
			for s: float in [-1.0, 1.0]:
				for z: float in [0.12, deep]:
					box(st, xf, Vector3(s * w * 0.5, h * (0.5 if z > 1.0 else 1.0) + 0.45, FACE + z), Vector3(0.06, 1.0 + h * (0.0 if z > 1.0 else 0.0), 0.06), ink)
				quad(st, xf, Vector3(s * w * 0.5 - 0.04, h + 0.98, FACE + 0.1), Vector3(s * w * 0.5 + 0.04, h + 0.98, FACE + 0.1), Vector3(s * w * 0.5 + 0.04, h * 0.5 + 0.98, FACE + deep), Vector3(s * w * 0.5 - 0.04, h * 0.5 + 0.98, FACE + deep), ink)
				box(st, xf, Vector3(s * w * 0.5, h * 0.75 + 0.92, FACE + deep * 0.5), Vector3(0.06, 0.07, deep), ink)
		_:
			extra_wilcza(st, xf, e, w, h, deep, paint, ink)


## A plaster bay of 1910 swelling out of the wall: a rounded foot, slanted cheeks, `n` storeys of a wide window with an
## iron rail before each. `h` high over its foot, the foot hangs 1 m under it.
static func _swell(st: SurfaceTool, xf: Transform3D, w: float, h: float, deep: float, n: int, wall: Color, frame: Color) -> void:
	# Its outline at each height: [y, how far out (share)].
	var line := [[-1.05, 0.12], [-0.85, 0.5], [-0.45, 0.84], [0.0, 1.0], [h, 1.0], [h + 0.25, 1.08], [h + 0.3, 0.0]]
	for i in line.size() - 1:
		var y0: float = line[i][0]
		var y1: float = line[i + 1][0]
		var a := _swell_ring(w, deep * float(line[i][1]), y0)
		var b := _swell_ring(w, deep * float(line[i + 1][1]), y1)
		var lift := 0.0 if absf(float(line[i][1]) - float(line[i + 1][1])) < 0.01 else 0.7 if y0 > 0.5 * h else -0.7
		for k in 5:
			var side: float = [-1.0, -0.6, 0.0, 0.6, 1.0][k]
			var nrm := Vector3(side, lift, 1.0 - absf(side) * 0.6)
			_flat(st, xf, [a[k], a[k + 1], b[k + 1], b[k]], nrm, wall.darkened(0.1) if y0 < -0.1 else wall.lightened(0.05) if k == 2 else wall.darkened(0.03 * k))
	var face := FACE + deep
	var ww := w * 0.46
	for r in n:
		var y := h * (r + 0.5) / n + 0.05
		var tall := h / n * 0.62
		box(st, xf, Vector3(0, y, face + 0.02), Vector3(ww, tall, 0.06), Color("#4c6072"), Models.LIT_WINDOW if r % 2 == 1 else Models.FIXED)
		for x: float in [-0.5, -0.17, 0.17, 0.5]:
			box(st, xf, Vector3(ww * x, y, face + 0.06), Vector3(0.09, tall, 0.07), frame)
		for t: float in [-0.5, 0.18, 0.5]:
			box(st, xf, Vector3(0, y + tall * t, face + 0.06), Vector3(ww + 0.1, 0.1, 0.07), frame)
		for t: float in [0.0, 0.36]:
			box(st, xf, Vector3(0, y - tall * 0.5 + t, face + 0.2), Vector3(ww + 0.35, 0.06, 0.06), Color("#26282c"))
		for i in 7:
			box(st, xf, Vector3((ww + 0.3) * (i / 6.0 - 0.5), y - tall * 0.5 + 0.18, face + 0.2), Vector3(0.05, 0.36, 0.05), Color("#26282c"))


static func _swell_ring(w: float, out: float, y: float) -> Array:
	return [Vector3(-w * 0.5, y, FACE - 0.02), Vector3(-w * 0.42, y, FACE + out * 0.62), Vector3(-w * 0.29, y, FACE + out), Vector3(w * 0.29, y, FACE + out), Vector3(w * 0.42, y, FACE + out * 0.62), Vector3(w * 0.5, y, FACE - 0.02)]


## More pictures for a sign's `mark` (from `mark`).
static func mark_more(st: SurfaceTool, xf: Transform3D, kind: String, w: float, h: float) -> void:
	match kind:
		"bolonez":
			# The big car on its big poster: a boxy hatchback in the sand, a low sun behind it.
			var z := 0.54
			disc(st, xf, Vector2(w * 0.23, h * 0.1), Vector2(h * 0.36, h * 0.36), z + 0.02, Color("#f2b45a"), 14)
			patch(st, xf, [Vector2(-w * 0.5, -h * 0.5), Vector2(w * 0.5, -h * 0.5), Vector2(w * 0.5, -h * 0.1), Vector2(w * 0.24, -h * 0.02), Vector2(-w * 0.12, -h * 0.14), Vector2(-w * 0.5, -h * 0.04)], z + 0.04, Color("#a8683a"))
			patch(st, xf, [Vector2(-w * 0.5, -h * 0.5), Vector2(w * 0.5, -h * 0.5), Vector2(w * 0.5, -h * 0.28), Vector2(w * 0.05, -h * 0.2), Vector2(-w * 0.5, -h * 0.3)], z + 0.06, Color("#7e4a2c"))
			var k := h * 0.2
			var at := func(x: float, y: float) -> Vector2: return Vector2(w * 0.23 + x * k, -h * 0.28 + y * k)
			patch(st, xf, [at.call(-3.1, 0.1), at.call(3.1, 0.1), at.call(3.15, 0.75), at.call(2.9, 1.15), at.call(1.5, 1.3), at.call(-3.0, 1.35), at.call(-3.15, 0.8)], z + 0.1, Color("#d9452f"))
			patch(st, xf, [at.call(-3.0, 1.33), at.call(1.55, 1.3), at.call(0.55, 2.25), at.call(-1.6, 2.3), at.call(-2.4, 1.95)], z + 0.1, Color("#c23a27"))
			for g: Array in [[at.call(-2.2, 1.4), at.call(-1.05, 1.4), at.call(-1.05, 2.1), at.call(-1.55, 2.12)], [at.call(-0.9, 1.4), at.call(1.2, 1.38), at.call(0.5, 2.08), at.call(-0.9, 2.1)]]:
				patch(st, xf, g, z + 0.13, Color("#2c3a46"))
			box(st, xf, Vector3(at.call(0, 0.6).x, at.call(0, 0.62).y, z + 0.12), Vector3(6.1 * k, 0.12 * k, 0.03), Color("#23262a"))
			box(st, xf, Vector3(at.call(2.9, 0).x, at.call(0, 0.95).y, z + 0.13), Vector3(0.36 * k, 0.26 * k, 0.04), Color("#fff1c8"), Models.LIT_SIGN)
			for x: float in [-1.95, 1.95]:
				disc(st, xf, at.call(x, 0.12), Vector2(0.68, 0.68) * k, z + 0.14, Color("#1d1f22"), 12)
				disc(st, xf, at.call(x, 0.12), Vector2(0.36, 0.36) * k, z + 0.16, Color("#c9ced2"), 8)
			# Dust behind it.
			for i in 4:
				disc(st, xf, at.call(-3.6 - i * 0.8, 0.2 + i * 0.12), Vector2(0.75, 0.5) * k * (1.0 + i * 0.12), z + 0.08 + i * 0.005, Color("#d8a873").lightened(0.06 * i), 8)
		"mural":
			# A kiosk's painted wall: a man in a cap, the town's shield, a man in a scarf with his fist up.
			var skin := Color("#d8a47c")
			var z := 0.14
			for i in 5:
				patch(st, xf, [Vector2(w * (i / 5.0 - 0.5), -h * 0.5), Vector2(w * (i / 5.0 - 0.36), -h * 0.5), Vector2(w * (i / 5.0 - 0.3), h * 0.5), Vector2(w * (i / 5.0 - 0.44), h * 0.5)], z, Color("#c2342c") if i % 2 == 0 else Color("#2f7a45"))
			var a := func(x: float, y: float) -> Vector2: return Vector2(x * h, y * h)
			# The shield: white, a red field under it, a gold crown, three letters.
			patch(st, xf, [a.call(-0.4, 0.42), a.call(0.4, 0.42), a.call(0.38, -0.12), a.call(0.0, -0.46), a.call(-0.38, -0.12)], z + 0.03, Color("#f6f2e6"))
			patch(st, xf, [a.call(-0.33, 0.12), a.call(0.33, 0.12), a.call(0.31, -0.1), a.call(0.0, -0.38), a.call(-0.31, -0.1)], z + 0.05, Color("#c2282d"))
			patch(st, xf, [a.call(-0.13, 0.07), a.call(0.13, 0.07), a.call(0.09, -0.12), a.call(0.16, -0.24), a.call(-0.05, -0.29), a.call(-0.1, -0.1)], z + 0.07, Color("#eab63a"))
			letters(st, xf, "WWA", Vector3(0, h * 0.27, z + 0.08), Vector3.RIGHT, h * 0.6, 0.09, Color("#23262a"))
			for s: float in [-1.0, 1.0]:
				var x := s * 0.98
				patch(st, xf, [a.call(x - 0.36, -0.5), a.call(x + 0.36, -0.5), a.call(x + 0.26, -0.18), a.call(x - 0.26, -0.18)], z + 0.03, Color("#2c4a38") if s < 0.0 else Color("#e9e4d8"))
				patch(st, xf, [a.call(x - 0.2, -0.22), a.call(x + 0.2, -0.22), a.call(x + 0.24, 0.12), a.call(x + 0.14, 0.3), a.call(x - 0.14, 0.3), a.call(x - 0.24, 0.12)], z + 0.05, skin)
				if s < 0.0:
					patch(st, xf, [a.call(x - 0.27, 0.13), a.call(x + 0.38, 0.1), a.call(x + 0.25, 0.2), a.call(x + 0.16, 0.42), a.call(x - 0.18, 0.42)], z + 0.07, Color("#3a444c"))
				else:
					patch(st, xf, [a.call(x - 0.25, 0.02), a.call(x + 0.25, 0.02), a.call(x + 0.2, -0.3), a.call(x - 0.2, -0.3)], z + 0.07, Color("#2f7a45"))
					patch(st, xf, [a.call(x - 0.23, 0.2), a.call(x + 0.23, 0.2), a.call(x + 0.13, 0.36), a.call(x - 0.13, 0.36)], z + 0.07, Color("#4a3226"))
					patch(st, xf, [a.call(x + 0.3, -0.5), a.call(x + 0.52, -0.5), a.call(x + 0.5, 0.12), a.call(x + 0.32, 0.12)], z + 0.06, Color("#e9e4d8"))
					disc(st, xf, a.call(x + 0.41, 0.2), Vector2(0.15, 0.15) * h, z + 0.08, skin, 7)
				for q: float in [-0.09, 0.09]:
					disc(st, xf, a.call(x + q, 0.1), Vector2(0.03, 0.03) * h, z + 0.09, Color("#23262a"), 5)
		"laurel":
			# A blue wreath painted over a cellar window.
			for i in 12:
				var a := PI * (0.62 + 1.76 * i / 11.0)
				box(st, xf * Transform3D(Basis(Vector3.BACK, a + 0.6), Vector3(cos(a) * h * 0.34, sin(a) * h * 0.34, 0.15)), Vector3.ZERO, Vector3(h * 0.17, h * 0.07, 0.03), Color("#3f7fd0"))
			box(st, xf, Vector3(0, 0, 0.15), Vector3(h * 0.07, h * 0.42, 0.03), Color("#3f7fd0"))
			box(st, xf, Vector3(0, h * 0.08, 0.15), Vector3(h * 0.24, h * 0.07, 0.03), Color("#3f7fd0"))


## More kinds of `stand` (from `stand_yard`): "ticketbox" the red ticket machine, "topiary" clipped
## trees in dark cubes, "porch" the hotel's canopy between two houses.
static func stand_hairpin(st: SurfaceTool, xf: Transform3D, kind: String, long: float, tint: Color) -> bool:
	match kind:
		"ticketbox":
			# The red ticket machine of a bus stop.
			box(st, xf, Vector3(0, 0.95, 0), Vector3(0.72, 1.9, 0.6), Color("#c9302b"))
			box(st, xf, Vector3(0, 1.45, 0.31), Vector3(0.5, 0.42, 0.04), Color("#2c3a46"))
			box(st, xf, Vector3(0, 0.95, 0.31), Vector3(0.5, 0.3, 0.04), Color("#e8e4da"))
			box(st, xf, Vector3(0, 2.02, 0), Vector3(0.78, 0.24, 0.66), Color("#f2c53a"))
		"topiary":
			var n := maxi(1, roundi(long / 1.6))
			for i in n:
				var own := xf * Transform3D(Basis.IDENTITY, Vector3(long * ((i + 0.5) / n - 0.5), 0, 0))
				box(st, own, Vector3(0, 0.34, 0), Vector3(0.72, 0.68, 0.72), Color("#3a3f45"))
				if i % 2 == 0:
					box(st, own, Vector3(0, 1.15, 0), Vector3(0.09, 1.1, 0.09), Color("#6b5a48"))
					_blob(st, own * Transform3D(Basis.IDENTITY, Vector3(0, 2.0, 0)), Vector3(0.52, 0.5, 0.52), tint)
				else:
					_blob(st, own * Transform3D(Basis.IDENTITY, Vector3(0, 0.95, 0)), Vector3(0.5, 0.42, 0.5), tint.lightened(0.08))
		"porch":
			# A black steel roof across the gap, its gold name, the lit way in under it.
			box(st, xf, Vector3(0, 4.35, -1.6), Vector3(long, 0.95, 3.6), Color("#30353a"))
			box(st, xf, Vector3(0, 3.84, -1.6), Vector3(long - 0.3, 0.08, 3.3), Color("#f0d79a"), Models.LIT_WINDOW)
			box(st, xf, Vector3(long * 0.5 - 0.15, 1.95, 0), Vector3(0.24, 3.9, 0.24), Color("#30353a"))
			box(st, xf, Vector3(0, 1.95, -4.4), Vector3(long, 3.9, 0.3), Color("#202428"))
			for i in 4:
				box(st, xf, Vector3(long * (i * 0.2 - 0.3), 1.8, -4.2), Vector3(long * 0.17, 3.3, 0.08), Color("#d8b77a") if i in [1, 2] else Color("#56666c"), Models.LIT_WINDOW)
			letters(st, xf, "NOBO HOTEL", Vector3(0, 4.36, 0.24), Vector3.RIGHT, long * 0.62, 0.09, Color("#ffcf86"))
		_:
			return stand_wilcza(st, xf, kind, long, tint)
	return true


# --- Poznanska and Wilcza, second round: carved windows, a revolving door, young limes, a tarp --

## More `extras`: "carved" a rich window's stone (`y` the window's head, `w` `h` the opening: `top` pediment or round
## over a mask, its frame, a garland under the sill), "consoles" the two stone brackets under a balcony, "revolving"
## a drum door in dark glass under a steel ring, "panes" `rows` by `cols` flat windows for a blind zone far from the lens
## (18 triangles each where a real one takes 100; `w` `h` the whole field, `skip` columns left out).
static func extra_wilcza(st: SurfaceTool, xf: Transform3D, e: Dictionary, w: float, h: float, deep: float, paint: Color, ink: Color) -> void:
	match str(e["k"]):
		"carved":
			for s: float in [-1.0, 1.0]:
				box(st, xf, Vector3(s * (w * 0.5 + 0.12), -h * 0.5, FACE + 0.07), Vector3(0.24, h + 0.1, 0.16), paint)
			head_piece(st, xf * Transform3D(Basis.IDENTITY, Vector3(0, 0.12, 0.16)), str(e.get("top", "pediment")), w + 0.2, 0.0, paint)
			# The mask between two leaves.
			box(st, xf, Vector3(0, 0.12, FACE + 0.2), Vector3(0.36, 0.5, 0.3), paint.lightened(0.12))
			for s: float in [-1.0, 1.0]:
				box(st, xf * Transform3D(Basis(Vector3.BACK, s * 0.35), Vector3(s * 0.42, 0.1, FACE + 0.1)), Vector3.ZERO, Vector3(0.5, 0.18, 0.16), paint.darkened(0.14))
			if bool(e.get("garland", true)):
				var y := -h - 0.36
				for s: float in [-1.0, 1.0]:
					box(st, xf, Vector3(s * w * 0.46, y + 0.1, FACE + 0.09), Vector3(0.2, 0.34, 0.2), paint)
					box(st, xf * Transform3D(Basis(Vector3.BACK, s * 0.42), Vector3(s * w * 0.26, y + 0.02, FACE + 0.08)), Vector3.ZERO, Vector3(w * 0.36, 0.15, 0.18), ink)
				box(st, xf, Vector3(0, y - 0.08, FACE + 0.1), Vector3(w * 0.26, 0.2, 0.22), ink)
		"consoles":
			for s: float in [-0.36, 0.36]:
				box(st, xf, Vector3(s * w, -0.2, FACE + deep * 0.42), Vector3(0.3, 0.34, deep * 0.84), paint)
				box(st, xf, Vector3(s * w, -0.52, FACE + deep * 0.22), Vector3(0.24, 0.42, deep * 0.44), paint.darkened(0.1))
		"panes":
			var cols := int(e["cols"])
			var rows := int(e["rows"])
			var ww := float(e.get("win_w", 1.35))
			var wh := float(e.get("win_h", 1.7))
			var skip: Array = e.get("skip", [])
			for r in rows:
				for c in cols:
					if skip.has(float(c)):
						continue
					var at := Vector3(w * ((c + 0.5) / cols - 0.5), h * (r + 0.52) / rows, FACE + 0.03)
					var lit := (r * 5 + c * 3 + int(w)) % 4 == 0
					pane(st, xf, at, ww + 0.26, wh + 0.26, paint)
					for k: float in [-1.0, 1.0]:
						pane(st, xf, at + Vector3(k * (ww * 0.25 + 0.02), 0, 0.03), ww * 0.5 - 0.05, wh, Color("#cfbb8c") if lit else ink, Models.LIT_WINDOW if lit else Models.FIXED)
					if r < int(e.get("sills", rows)):
						box(st, xf, at + Vector3(0, -wh * 0.5 - 0.16, 0.06), Vector3(ww + 0.36, 0.12, 0.2), paint)
		"surrounds":
			# Flat stone frames standing out round windows, `cols` by `rows` of them over the field `w` by `h`: seen aslant they
			# are what gives a plain wall its depth.
			var skip: Array = e.get("skip", [])
			var ww := float(e["win_w"])
			var wh := float(e["win_h"])
			var cols := int(e["cols"])
			var rows := int(e["rows"])
			for r in rows:
				for c in cols:
					if skip.has(float(c)):
						continue
					var own := xf * Transform3D(Basis.IDENTITY, Vector3(w * ((c + 0.5) / cols - 0.5), h * r / rows + float(e.get("foot", 0.8)), FACE))
					var wide := float(e.get("wide", 0.2))
					for s: float in [-1.0, 1.0]:
						box(st, own, Vector3(s * (ww + wide) * 0.5, wh * 0.5, 0.06), Vector3(wide, wh + wide * 2.0, 0.2), paint)
						box(st, own, Vector3(0, wh * 0.5 + s * (wh + wide) * 0.5, 0.07), Vector3(ww + 0.1, wide, 0.22), paint)
		"yardfence":
			# A yard's black iron fence, `h` high, and thick shrubs behind it, `deep` m of them, that hide the low wall the
			# city draws there. `tall`: how high the shrubs grow.
			for y: float in [0.16, h - 0.12]:
				box(st, xf, Vector3(0, y, 0), Vector3(w, 0.06, 0.05), ink)
			var bars := maxi(2, roundi(w / 0.24))
			for i in bars:
				pane(st, xf, Vector3(w * ((i + 0.5) / bars - 0.5), h * 0.5, 0.03), 0.055, h, ink)
			for i in maxi(1, roundi(w / 3.0)) + 1:
				box(st, xf, Vector3(w * (i / float(maxi(1, roundi(w / 3.0))) - 0.5), h * 0.5 + 0.06, 0), Vector3(0.09, h + 0.12, 0.09), ink)
			var tall := float(e.get("tall", 1.7))
			box(st, xf, Vector3(0, tall * 0.4, -0.14 - deep * 0.5), Vector3(w, tall * 0.8, deep), paint.darkened(0.3))
			var n := maxi(1, roundi(w / 1.7))
			for i in n:
				var up: float = tall * [0.62, 0.8, 0.55, 0.72, 0.9][i % 5]
				var hue: Color = [paint, paint.lightened(0.09), Color("#66702e"), paint.darkened(0.1), paint, Color("#6f6a30"), Color("#6b5a34")][(i * 3) % 7]
				_crown(st, xf * Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(w * ((i + 0.5) / n - 0.5), tall * 0.62, -0.1 - deep * 0.5)), Vector3(minf(1.25, w / n * 0.72), up, deep * 0.5), hue)
		"picture":
			# One lit picture behind a gallery's dark glass, its middle at `y`: frame, ground `paint`, a shape in `ink`.
			pane(st, xf, Vector3(0, 0, PANE + 0.065), w + 0.14, h + 0.14, Color("#3a2a1c"))
			pane(st, xf, Vector3(0, 0, PANE + 0.075), w, h, paint, Models.LIT_SIGN)
			pane(st, xf, Vector3(w * 0.1, -h * 0.08, PANE + 0.085), w * 0.42, h * 0.5, ink, Models.LIT_SIGN)
		"revolving":
			var r := w * 0.5
			var own := xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, FACE + deep))
			for i in 8:
				var a := TAU * i / 8.0
				var face := own * Transform3D(Basis(Vector3.UP, a), Vector3.ZERO)
				pane(st, face, Vector3(0, h * 0.5, r * 0.9), r * 0.78, h, paint.lightened(0.14 * (i % 2)))
				box(st, face, Vector3(0, h + 0.2, r * 0.92), Vector3(r * 0.8, 0.4, 0.1), ink)
			for s: float in [-1.0, 1.0]:
				box(st, own, Vector3(s * r * 0.44, h * 0.5, r * 0.86), Vector3(0.09, h, 0.09), ink)
			box(st, own, Vector3(0, h * 0.5, r * 0.94), Vector3(0.07, h, 0.07), ink)


## More stands: "archtree" a big street tree whose loose crowns reach over the road; "lime" a slim street tree, bare to 4 m so that a shop shows under it; "bush" a yard's big light green
## bush; "baretree" a tall yard tree in April; "tarp" a building site's white sheet with its trades.
static func stand_wilcza(st: SurfaceTool, xf: Transform3D, kind: String, long: float, tint: Color) -> bool:
	match kind:
		"lime":
			box(st, xf, Vector3(0, 2.5, 0), Vector3(0.2, 5.0, 0.2), Color("#5a4a3c"))
			_crown(st, xf * Transform3D(Basis(Vector3.UP, long), Vector3(0, 6.7, 0)), Vector3(long * 0.5, 2.4, long * 0.5), tint)
			box(st, xf, Vector3(0, 0.05, 0), Vector3(1.1, 0.12, 1.1), Color("#6d5b48"))
		"oldplane":
			# One of Wilcza's old trees: a thick trunk that leans to the road and forks, three crowns high over pavement and
			# rail, none lower than 6 m; `long` across. Its lower crown hangs to the houses, away from the lens.
			var bark := Color("#4b4038")
			_bough(st, xf, Vector3(0, -0.1, 0), Vector3(0.25, 3.2, -0.12), 0.46, bark)
			_bough(st, xf, Vector3(0.25, 3.1, -0.12), Vector3(-0.1, 6.0, 0.1), 0.38, bark)
			_bough(st, xf, Vector3(-0.1, 5.8, 0.1), Vector3(-long * 0.24, 8.4, 0.2), 0.24, bark)
			_bough(st, xf, Vector3(-0.05, 5.5, 0.05), Vector3(long * 0.26, 8.0, -0.9), 0.22, bark)
			_bough(st, xf, Vector3(-0.1, 5.9, 0.1), Vector3(long * 0.06, 9.4, 0.3), 0.24, bark)
			_crown(st, xf * Transform3D(Basis(Vector3.UP, 0.4), Vector3(-long * 0.14, 11.0, 0.1)), Vector3(long * 0.46, 2.6, long * 0.4), tint)
			_crown(st, xf * Transform3D(Basis(Vector3.UP, 1.5), Vector3(long * 0.3, 9.0, -1.2)), Vector3(long * 0.33, 2.1, long * 0.36), tint.darkened(0.08))
			_crown(st, xf * Transform3D(Basis(Vector3.UP, 2.3), Vector3(-long * 0.34, 8.5, -1.4)), Vector3(long * 0.27, 1.8, long * 0.27), tint.lightened(0.05))
			box(st, xf, Vector3(0, 0.05, 0), Vector3(1.6, 0.12, 1.4), Color("#6d5b48"))
		"archtree":
			# A big street tree in young leaf that reaches over the road: five boughs in a fan and seven loose crowns with sky
			# between them, `long` across. No leaf hangs under 7.6 m, so the shops show under it and the lens passes.
			var bark := Color("#54483c")
			_bough(st, xf, Vector3(0, -0.1, 0), Vector3(0.12, 4.2, 0.1), 0.44, bark)
			_bough(st, xf, Vector3(0.12, 4.1, 0.1), Vector3(0, 7.4, 0.3), 0.34, bark)
			for b: Array in [[-0.36, 9.2, 0.2], [0.34, 9.0, 0.7], [-0.12, 10.6, 1.6], [0.14, 10.8, -0.8], [0.0, 9.4, 2.6]]:
				_bough(st, xf, Vector3(0.04, 5.6 + 0.12 * float(b[1]), 0.25), Vector3(long * float(b[0]), b[1], b[2]), 0.18, bark)
			for c: Array in [[-0.36, 9.5, 0.2, 0.25, 1.7], [0.35, 9.3, 0.7, 0.26, 1.6], [-0.14, 11.2, 1.6, 0.29, 1.9], [0.16, 11.4, -0.7, 0.28, 1.8],
					[0.0, 9.6, 3.2, 0.26, 1.5], [0.02, 12.9, 0.5, 0.24, 1.4], [-0.2, 9.8, -1.6, 0.22, 1.4]]:
				var r := long * float(c[3])
				var hue := tint.lightened(0.1) if float(c[1]) > 11.0 else tint.darkened(0.05) if float(c[2]) < 0.5 else tint
				_crown(st, xf * Transform3D(Basis(Vector3.UP, float(c[0]) * 9.0), Vector3(long * float(c[0]), c[1], c[2])), Vector3(r, c[4], r * 0.92), hue)
			box(st, xf, Vector3(0, 0.05, 0), Vector3(1.5, 0.12, 1.4), Color("#6d5b48"))
		"bush":
			_crown(st, xf * Transform3D(Basis.IDENTITY, Vector3(0, 1.7, 0)), Vector3(long * 0.42, 1.9, long * 0.4), tint)
			_crown(st, xf * Transform3D(Basis(Vector3.UP, 0.5), Vector3(-long * 0.28, 1.2, 0.3)), Vector3(long * 0.3, 1.3, long * 0.3), tint.darkened(0.12))
			_crown(st, xf * Transform3D(Basis(Vector3.UP, 0.9), Vector3(long * 0.27, 1.35, 0.1)), Vector3(long * 0.3, 1.5, long * 0.3), tint.lightened(0.1))
		"baretree":
			box(st, xf, Vector3(0, long * 0.5, 0), Vector3(0.32, long, 0.32), tint)
			for i in 9:
				var s := 1.0 if i % 2 == 0 else -1.0
				var bough := long * (0.26 - i * 0.017)
				var turn := Basis(Vector3.UP, i * 0.7) * Basis(Vector3.BACK, -s * 0.75)
				box(st, xf * Transform3D(turn, Vector3(0, long * (0.34 + i * 0.07), 0)) * Transform3D(Basis.IDENTITY, Vector3(0, bough * 0.5, 0)), Vector3.ZERO, Vector3(0.13, bough, 0.13), tint.lightened(0.05 * (i % 3)))
		"tarp":
			box(st, xf, Vector3(0, 6.5, 0), Vector3(long, 13.0, 0.3), Color("#eceeee"))
			for i in 3:
				letters(st, xf, ["TYNKI", "FARBY", "OCIEPLENIA"][i], Vector3(0, 10.6 - i * 1.7, 0.2), Vector3.RIGHT, long * 0.8, 0.13, tint)
		_:
			return false
	return true


# --- Koszykowa east, second round: masonry with its openings left out, carved balconies, doors --

## Where a front has its openings, as [middle, half its width, foot, head, spring] in metres of the wall: the ground
## floor's units and the windows of its `zones`. For what covers a wall and must stop at its windows.
static func openings(row: Dictionary, long: float) -> Array:
	var got: Array = []
	var sum := 0.0
	for u: Dictionary in row["ground"]:
		sum += float(u["w"])
	var x := 0.0
	for u: Dictionary in row["ground"]:
		var w := float(u["w"]) * long / maxf(sum, 0.01)
		var kind := str(u["k"])
		if kind != "wall" and kind != "open":
			var ow := minf(float(u.get("open", 1.4 if kind == "win" else 1.25 if kind == "door" else w - 0.7)), w - 0.2)
			var head := float(u.get("head", 3.0))
			var spring := head - (minf(ow * 0.5, float(u.get("rise", 1.5))) if bool(u.get("arch", false)) else 0.0)
			got.append([x + w * 0.5, ow * 0.5, float(u.get("foot", 1.45 if kind == "win" else 0.0)), head, spring])
		x += w
	var y := float(row["gf"])
	for z: Dictionary in row.get("zones", []):
		var storey := float(z.get("storey", 3.3))
		for r in int(z["n"]):
			if str(z.get("look", "windows")) == "windows":
				var wh := float(z.get("win_h", row.get("win_h", 1.75)))
				var foot := y + (storey - wh) * 0.45
				var cols := int(z.get("cols", row.get("cols", 1)))
				for c in cols:
					got.append([long * (c + 0.5) / cols, float(z.get("win_w", row.get("win_w", 1.35))) * 0.5, foot, foot + wh, foot + wh])
			y += storey
	return got


## A wall's stones, round its openings: a house's `masonry`, a list of {low, high, course, tints}. Without `len` each
## course is one long stone `out` m proud of the wall (deep plaster courses); with `len` it is laid in blocks that long,
## `fill` of them drawn in the `tints` (rough stone, old brick). `pad`: m left bare round an opening. `skip`: [[x, x, y, y]].
## `joint`: the colour seen between the stones.
static func masonry(st: SurfaceTool, xf: Transform3D, long: float, row: Dictionary, m: Dictionary) -> void:
	var holes := openings(row, long)
	for s: Array in m.get("skip", []):
		holes.append([(float(s[0]) + float(s[1])) * 0.5, (float(s[1]) - float(s[0])) * 0.5, float(s[2]), float(s[3]), float(s[3])])
	var course := float(m.get("course", 0.55))
	var gap := float(m.get("gap", 0.08))
	var out := float(m.get("out", 0.1))
	var each := float(m.get("len", 0.0))
	var pad := float(m.get("pad", 0.1))
	var fill := float(m.get("fill", 1.0))
	var tints: Array = m["tints"]
	var y := float(m["low"])
	var r := 0
	while y + course <= float(m["high"]) + 0.05:
		var low := y + gap * 0.5
		var high := y + course - gap * 0.5
		var free: Array = [[0.0, long]]
		for h: Array in holes:
			if high < float(h[2]) - pad or low > float(h[3]) + pad:
				continue
			var half := float(h[1])
			if low > float(h[4]):
				half *= sqrt(maxf(0.05, 1.0 - pow((low - float(h[4])) / maxf(0.1, float(h[3]) + pad - float(h[4])), 2.0)))
			var a := float(h[0]) - half - pad
			var b := float(h[0]) + half + pad
			var next: Array = []
			for f: Array in free:
				if b <= f[0] or a >= f[1]:
					next.append(f)
					continue
				if a > f[0]:
					next.append([f[0], a])
				if b < f[1]:
					next.append([b, f[1]])
			free = next
		for f: Array in free:
			if f[1] - f[0] < 0.18:
				continue
			if m.has("joint"):
				_flat(st, xf, [Vector3(f[0], y, FACE + 0.015), Vector3(f[1], y, FACE + 0.015), Vector3(f[1], y + course, FACE + 0.015), Vector3(f[0], y + course, FACE + 0.015)], Vector3.BACK, Color(str(m["joint"])))
			if each <= 0.0:
				_stone(st, xf, f[0], f[1], low, high, out, Color(str(tints[r % tints.size()])))
				continue
			var shift: float = each * [0.0, 0.5, 0.22][r % 3]
			for k in range(floori((f[0] - shift) / each), ceili((f[1] - shift) / each)):
				var a := maxf(f[0], k * each + shift)
				var b := minf(f[1], (k + 1) * each + shift) - gap
				var dice := posmod(k * 37 + r * 61 + k * k * 5 + r * k * 11, 97)
				if b - a > 0.12 and dice < fill * 97.0:
					_stone(st, xf, a, b, low, high, out, Color(str(tints[dice % tints.size()])))
		y += course
		r += 1


## One stone's seen faces: its front, and where it stands out of the wall its top, underside and ends.
static func _stone(st: SurfaceTool, xf: Transform3D, a: float, b: float, low: float, high: float, out: float, colour: Color) -> void:
	var z := FACE + out
	_flat(st, xf, [Vector3(a, low, z), Vector3(b, low, z), Vector3(b, high, z), Vector3(a, high, z)], Vector3.BACK, colour)
	if out < 0.05:
		return
	_flat(st, xf, [Vector3(a, high, FACE), Vector3(b, high, FACE), Vector3(b, high, z), Vector3(a, high, z)], Vector3.UP, colour.lightened(0.06))
	_flat(st, xf, [Vector3(a, low, FACE), Vector3(b, low, FACE), Vector3(b, low, z), Vector3(a, low, z)], Vector3.DOWN, colour.darkened(0.3))
	for s: float in [-1.0, 1.0]:
		var x := a if s < 0.0 else b
		_flat(st, xf, [Vector3(x, low, FACE), Vector3(x, low, z), Vector3(x, high, z), Vector3(x, high, FACE)], Vector3(s, 0, 0), colour.darkened(0.08))


## Koszykowa's own `extras` (their names begin with kos_).
static func extra_kos(st: SurfaceTool, xf: Transform3D, e: Dictionary, w: float, h: float, deep: float, paint: Color, ink: Color) -> void:
	match str(e["k"]):
		"kos_balcony":
			# A heavy stone balcony of the 1890s: a stepped slab on two carved scrolls, balusters on three sides with the
			# light between them; `flowers`: boxes of them along its rail.
			box(st, xf, Vector3(0, -0.09, FACE + deep * 0.5), Vector3(w, 0.18, deep), paint.lightened(0.05))
			box(st, xf, Vector3(0, -0.26, FACE + deep * 0.45), Vector3(w - 0.24, 0.17, deep * 0.9), paint.darkened(0.1))
			for s: float in [-1.0, 1.0]:
				var x := s * (w * 0.5 - 0.45)
				box(st, xf, Vector3(x, -0.5, FACE + deep * 0.36), Vector3(0.36, 0.34, deep * 0.72), paint)
				box(st, xf, Vector3(x, -0.78, FACE + deep * 0.22), Vector3(0.32, 0.28, deep * 0.44), paint.darkened(0.08))
				box(st, xf, Vector3(x, -1.02, FACE + deep * 0.11), Vector3(0.28, 0.24, deep * 0.22), paint.darkened(0.14))
				box(st, xf, Vector3(s * (w * 0.5 - 0.13), 0.46, FACE + deep - 0.13), Vector3(0.26, 0.92, 0.26), paint)
				box(st, xf, Vector3(s * (w * 0.5 - 0.13), 0.94, FACE + deep * 0.5), Vector3(0.24, 0.14, deep), paint.lightened(0.05))
				for i in 2:
					box(st, xf, Vector3(s * (w * 0.5 - 0.13), 0.44, FACE + deep * (0.18 + 0.3 * i)), Vector3(0.14, 0.88, 0.14), paint.darkened(0.06))
			box(st, xf, Vector3(0, 0.94, FACE + deep - 0.13), Vector3(w, 0.14, 0.28), paint.lightened(0.05))
			var n := maxi(3, roundi((w - 0.5) / 0.36))
			for i in n:
				box(st, xf, Vector3((w - 0.5) * ((i + 0.5) / n - 0.5), 0.44, FACE + deep - 0.13), Vector3(0.16, 0.88, 0.15), paint.darkened(0.04))
			# The shade in it, behind the balusters and on its floor: without it the whole reads as one pale box.
			var shade := paint.darkened(0.5)
			_flat(st, xf, [Vector3(-w * 0.5 + 0.2, 0.0, FACE + deep - 0.24), Vector3(w * 0.5 - 0.2, 0.0, FACE + deep - 0.24), Vector3(w * 0.5 - 0.2, 0.87, FACE + deep - 0.24), Vector3(-w * 0.5 + 0.2, 0.87, FACE + deep - 0.24)], Vector3.BACK, shade)
			_flat(st, xf, [Vector3(-w * 0.5 + 0.25, 0.02, FACE), Vector3(w * 0.5 - 0.25, 0.02, FACE), Vector3(w * 0.5 - 0.25, 0.02, FACE + deep - 0.24), Vector3(-w * 0.5 + 0.25, 0.02, FACE + deep - 0.24)], Vector3.UP, shade.lightened(0.12))
			for s: float in [-1.0, 1.0]:
				var x := s * (w * 0.5 - 0.2)
				_flat(st, xf, [Vector3(x, 0.0, FACE), Vector3(x, 0.0, FACE + deep - 0.2), Vector3(x, 0.87, FACE + deep - 0.2), Vector3(x, 0.87, FACE)], Vector3(s, 0, 0), shade)
			if bool(e.get("flowers", false)):
				_flower_boxes(st, xf * Transform3D(Basis.IDENTITY, Vector3(0, 1.0, FACE + deep - 0.08)), w - 0.1, ink)
		"kos_balusters":
			# A heavy stone balcony read from down the street: its balusters are light shapes flat on deep shade, so that
			# they stay apart at any angle, its cheeks as well as its front. `flowers` as `kos_balcony`.
			box(st, xf, Vector3(0, -0.09, FACE + deep * 0.5), Vector3(w, 0.18, deep), paint.lightened(0.05))
			box(st, xf, Vector3(0, -0.26, FACE + deep * 0.45), Vector3(w - 0.24, 0.17, deep * 0.9), paint.darkened(0.1))
			box(st, xf, Vector3(0, 0.45, FACE + deep * 0.5 - 0.07), Vector3(w - 0.24, 0.9, deep - 0.14), paint.darkened(0.72))
			box(st, xf, Vector3(0, 0.95, FACE + deep * 0.5), Vector3(w, 0.15, deep), paint.lightened(0.08))
			for s: float in [-1.0, 1.0]:
				var x := s * (w * 0.5 - 0.45)
				box(st, xf, Vector3(x, -0.5, FACE + deep * 0.36), Vector3(0.36, 0.34, deep * 0.72), paint)
				box(st, xf, Vector3(x, -0.82, FACE + deep * 0.2), Vector3(0.32, 0.34, deep * 0.4), paint.darkened(0.1))
				box(st, xf, Vector3(s * (w * 0.5 - 0.13), 0.44, FACE + deep - 0.13), Vector3(0.26, 0.88, 0.26), paint)
			for side: float in [-1.0, 0.0, 1.0]:
				var run := w - 0.52 if side == 0.0 else deep - 0.26
				var turn := Basis(Vector3.UP, side * PI * 0.5)
				var at := Vector3(0, 0, FACE + deep - 0.12) if side == 0.0 else Vector3(side * (w * 0.5 - 0.1), 0, FACE + run * 0.5)
				var own := xf * Transform3D(turn, at)
				var n := maxi(2, roundi(run / 0.34))
				for i in n:
					var x := run * ((i + 0.5) / n - 0.5)
					# Slim at its head, fat at its belly, on a little foot.
					_flat(st, own, [Vector3(x - 0.05, 0.42, 0), Vector3(x + 0.05, 0.42, 0), Vector3(x + 0.05, 0.88, 0), Vector3(x - 0.05, 0.88, 0)], Vector3.BACK, paint.lightened(0.12))
					_flat(st, own, [Vector3(x - 0.05, 0.0, 0), Vector3(x + 0.05, 0.0, 0), Vector3(x + 0.1, 0.24, 0), Vector3(x + 0.05, 0.46, 0), Vector3(x - 0.05, 0.46, 0), Vector3(x - 0.1, 0.24, 0)], Vector3.BACK, paint.lightened(0.12))
			if bool(e.get("flowers", false)):
				_flower_boxes(st, xf * Transform3D(Basis.IDENTITY, Vector3(0, 1.0, FACE + deep - 0.08)), w - 0.1, ink)
		"kos_rails":
			# Light iron rails before a floor's windows, for the floors over the second: `w` the wall, `n` its columns, `on`
			# those that have one (all without it), each `h` wide and `deep` out; `slab` its floor's colour. Bars are flat.
			var n := int(e.get("n", 1))
			var on: Array = e.get("on", [])
			for c in n:
				if not on.is_empty() and not on.has(c) and not on.has(float(c)):
					continue
				var own := xf * Transform3D(Basis.IDENTITY, Vector3(w * ((c + 0.5) / n - 0.5), 0, 0))
				box(st, own, Vector3(0, 0.98, FACE + deep), Vector3(h, 0.07, 0.07), ink)
				pane(st, own, Vector3(0, 0.12, FACE + deep), h, 0.05, ink)
				var bars := maxi(4, roundi(h / 0.42))
				for i in bars + 1:
					pane(st, own, Vector3((h - 0.05) * (float(i) / bars - 0.5), 0.53, FACE + deep), 0.05, 0.86, ink)
				if e.has("slab"):
					box(st, own, Vector3(0, -0.1, FACE + deep * 0.5), Vector3(h, 0.2, deep), Color(str(e["slab"])))
					for s: float in [-0.5, 0.5]:
						_flat(st, own, [Vector3(s * h, 0.94, FACE), Vector3(s * h, 0.94, FACE + deep), Vector3(s * h, 1.01, FACE + deep), Vector3(s * h, 1.01, FACE)], Vector3(signf(s), 0, 0), ink)
		"kos_patch":
			# Where a wall's plaster has come off: a ragged flat piece, `w` by `h`, `deep` m out of the wall's face.
			patch(st, xf, [Vector2(-w * 0.5, h * 0.12), Vector2(-w * 0.18, 0.0), Vector2(w * 0.33, h * 0.07), Vector2(w * 0.5, h * 0.5), Vector2(w * 0.2, h * 0.72), Vector2(w * 0.05, h), Vector2(-w * 0.3, h * 0.8)], FACE + deep, paint)
		"kos_mirror":
			# Hala Koszyki's gate mirrored in the glass over the road: pylons, stepped gable and arched window as three flat
			# tones, thinner than the mullions before them. `paint` the stone, `ink` the window.
			var top := h * 0.82
			for step: Array in [[0.72, 0.0, 0.62], [0.5, 0.62, 0.77], [0.3, 0.77, 0.88], [0.2, 0.88, 1.0]]:
				pane(st, xf, Vector3(0, h * (float(step[1]) + float(step[2])) * 0.5, FACE), w * float(step[0]), h * (float(step[2]) - float(step[1])), paint)
			for s: float in [-1.0, 1.0]:
				pane(st, xf, Vector3(s * w * 0.43, top * 0.5, FACE), w * 0.14, top, paint.lightened(0.12))
				pane(st, xf, Vector3(s * w * 0.43, top + h * 0.03, FACE + 0.004), w * 0.17, h * 0.06, paint.lightened(0.22))
			var arc: Array = [Vector2(-w * 0.27, h * 0.06)]
			for i in 9:
				arc.append(Vector2(-cos(PI * i / 8.0) * w * 0.27, h * (0.34 + 0.36 * sin(PI * i / 8.0))))
			arc.append(Vector2(w * 0.27, h * 0.06))
			patch(st, xf, arc, FACE + 0.004, ink)
			for x: float in [-0.1, 0.1]:
				pane(st, xf, Vector3(x * w, h * 0.33, FACE + 0.008), w * 0.03, h * 0.54, paint)
			pane(st, xf, Vector3(0, h * 0.34, FACE + 0.008), w * 0.54, h * 0.035, paint)
		"kos_flowers":
			_flower_boxes(st, xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, FACE + deep)), w, ink)
		"kos_leaf":
			# A shop's wooden door in its opening, `h` high, glazed, its panes over it up to `up` m.
			var z := PANE + 0.2
			box(st, xf, Vector3(0, h * 0.5, z), Vector3(w, h, 0.1), paint)
			box(st, xf, Vector3(0, h * 0.6, z + 0.05), Vector3(w * 0.66, h * 0.62, 0.05), Color("#34424c"), Models.LIT_WINDOW)
			box(st, xf, Vector3(w * 0.4, h * 0.45, z + 0.08), Vector3(0.05, 0.4, 0.08), STEEL)
			var up := float(e.get("up", 0.0))
			if up > h:
				box(st, xf, Vector3(0, (h + up) * 0.5, PANE + 0.12), Vector3(w, up - h, 0.08), Color("#4c5c66"), Models.LIT_WINDOW)
				_panes(st, xf, w, h, up, 2, 2, paint)
		"kos_panes":
			# A window's wooden bars: `cols` lights under a stout transom at `at_y`, small panes over it, `rows` of them.
			_panes(st, xf, w, float(e.get("at_y", h * 0.62)), h, int(e.get("cols", 3)), int(e.get("rows", 2)), paint)
			for s: float in [-0.5, 0.5]:
				box(st, xf, Vector3(s * (w - 0.12), h * 0.5, PANE + 0.2), Vector3(0.14, h, 0.12), paint)
			box(st, xf, Vector3(0, 0.07, PANE + 0.2), Vector3(w, 0.14, 0.14), paint)
		"kos_lantern":
			box(st, xf, Vector3(0, 0, FACE + 0.3), Vector3(0.07, 0.07, 0.6), ink)
			box(st, xf, Vector3(0, -0.2, FACE + 0.12), Vector3(0.06, 0.4, 0.2), ink)
			box(st, xf, Vector3(0, 0.34, FACE + 0.55), Vector3(0.36, 0.5, 0.36), paint, Models.LIT_WINDOW)
			box(st, xf, Vector3(0, 0.66, FACE + 0.55), Vector3(0.48, 0.12, 0.48), ink)
			box(st, xf, Vector3(0, 0.79, FACE + 0.55), Vector3(0.2, 0.16, 0.2), ink)
			box(st, xf, Vector3(0, 0.07, FACE + 0.55), Vector3(0.3, 0.08, 0.3), ink)
		"kos_basket":
			# A low iron flower basket before a window.
			box(st, xf, Vector3(0, 0.05, FACE + 0.2), Vector3(w, 0.08, 0.4), ink)
			box(st, xf, Vector3(0, 0.36, FACE + 0.38), Vector3(w, 0.06, 0.06), ink)
			var n := maxi(4, roundi(w / 0.3))
			for i in n + 1:
				box(st, xf, Vector3(w * (float(i) / n - 0.5), 0.2, FACE + 0.38), Vector3(0.05, 0.34, 0.05), ink)
			box(st, xf, Vector3(0, 0.2, FACE + 0.16), Vector3(w * 0.9, 0.24, 0.26), paint)


## Boxes of trailing green and flowers along an edge `w` m long.
static func _flower_boxes(st: SurfaceTool, xf: Transform3D, w: float, bloom: Color) -> void:
	var n := maxi(3, roundi(w / 0.55))
	box(st, xf, Vector3(0, 0.1, 0), Vector3(w * 0.94, 0.2, 0.26), Color("#9a5a3c"))
	for i in n:
		var x := w * 0.94 * ((i + 0.5) / n - 0.5)
		var up: float = [0.3, 0.42, 0.24, 0.36][i % 4]
		box(st, xf, Vector3(x, 0.18 + up * 0.5, 0.02), Vector3(w / n * 0.9, up, 0.34), LEAF.lightened(0.1 * (i % 3)))
		if i % 3 != 1:
			box(st, xf, Vector3(x + 0.06, 0.12 + up, 0.12), Vector3(w / n * 0.55, 0.2, 0.26), bloom.lightened(0.18 * (i % 2)))
		else:
			box(st, xf, Vector3(x, -0.02, 0.17), Vector3(w / n * 0.6, 0.36, 0.1), LEAF.darkened(0.08))


## Bars over a transom at `low`, up to `high`.
static func _panes(st: SurfaceTool, xf: Transform3D, w: float, low: float, high: float, cols: int, rows: int, paint: Color) -> void:
	var z := PANE + 0.2
	box(st, xf, Vector3(0, low, z), Vector3(w, 0.16, 0.14), paint)
	box(st, xf, Vector3(0, high - 0.05, z), Vector3(w, 0.1, 0.12), paint)
	for i in range(1, cols):
		box(st, xf, Vector3(w * (float(i) / cols - 0.5), (low + high) * 0.5, z), Vector3(0.07, high - low, 0.08), paint)
	for i in range(1, rows):
		box(st, xf, Vector3(0, lerpf(low, high, float(i) / rows), z), Vector3(w, 0.06, 0.08), paint)


## A slim crown in three bands of seven flat faces, wide low down.
static func _crown(st: SurfaceTool, xf: Transform3D, r: Vector3, colour: Color) -> void:
	var rings: Array[Vector2] = [Vector2(0.3, -1.0), Vector2(0.92, -0.55), Vector2(1.0, 0.1), Vector2(0.62, 0.72), Vector2(0.0, 1.0)]
	# Each ring is turned a little on the one under it; both sides of a joint use the same corners, so no light shows.
	var at := func(k: int, i: int) -> Vector3:
		var a := TAU * (i % 7 + 0.25 * k) / 7.0
		return Vector3(cos(a) * r.x * rings[k].x, r.y * rings[k].y, sin(a) * r.z * rings[k].x)
	var foot: Array = []
	for i in 7:
		foot.append(at.call(0, i))
	_flat(st, xf, foot, Vector3.DOWN, colour.darkened(0.3))
	for k in rings.size() - 1:
		for i in 7:
			var a := TAU * (i + 0.5 + 0.25 * k) / 7.0
			var n := Vector3(cos(a), 0.9 * (k - 1.2), sin(a)).normalized()
			# Patches of yellow and of deep olive, as on the city's own trees.
			var tint := colour.darkened(0.14 - 0.07 * k).lightened(0.05 * (i % 3))
			var pick := (i * 5 + k * 3) % 8
			if pick == 1 or pick == 6:
				tint = tint.lerp(Color("#c9a22c"), 0.34)
			elif pick == 3:
				tint = tint.lerp(Color("#4e5420"), 0.38)
			var pts: Array = [at.call(k, i), at.call(k, i + 1), at.call(k + 1, i + 1), at.call(k + 1, i)]
			_flat(st, xf, pts if k < 3 else pts.slice(0, 3), n, tint)


## A bough or a piece of trunk from `a` to `b`, `thick` m square.
static func _bough(st: SurfaceTool, xf: Transform3D, a: Vector3, b: Vector3, thick: float, colour: Color) -> void:
	var up := (b - a).normalized()
	var side := up.cross(Vector3.BACK).normalized()
	box(st, xf * Transform3D(Basis(side, up, side.cross(up)), (a + b) * 0.5), Vector3.ZERO, Vector3(thick, a.distance_to(b), thick), colour)
