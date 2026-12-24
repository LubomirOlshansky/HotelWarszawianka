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
	tri(st, xf, a, b, c, colour, part)
	tri(st, xf, a, c, d, colour, part)


# --- glass -------------------------------------------------------------------------------------

## A shop's glass from `foot` to `head`, `ow` wide: a lit room with its goods on the sill, a slanted strip of sky
## across the pane, slim frames. `goods` a kind of GOODS ("" none).
static func shopfront(st: SurfaceTool, xf: Transform3D, ow: float, foot: float, head: float, fill: Color, frame: Color, goods: String, pitch := 1.7) -> void:
	var tall := head - foot
	box(st, xf, Vector3(0, foot + tall * 0.68, PANE), Vector3(ow, tall * 0.64, 0.06), fill, Models.LIT_WINDOW)
	box(st, xf, Vector3(0, foot + tall * 0.18, PANE), Vector3(ow, tall * 0.36, 0.06), fill.darkened(0.42), Models.LIT_WINDOW)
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
			return false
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
