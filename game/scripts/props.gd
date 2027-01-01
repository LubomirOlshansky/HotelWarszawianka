extends RefCounted
## Box-built models for the side jobs and the easter eggs (v0.65), all drawn with
## the actors' material (models.gd, actor.gdshader): a kebab stand with a pixel
## KEBAB board that glows at night, the palm on Rondo de Gaulle'a with a neon ring,
## pigeons (on the ground and in the air), roadwork barriers, a REMONT sign, the
## Mermaid with her sword and shield, a billboard frame, and people standing about.
## Fronts face -Z, like the vehicles.

const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const FineParts := preload("res://scripts/fine_parts.gd")

const FIXED := Models.FIXED
const PAINT := Models.PAINT
const TROUSERS := Models.TROUSERS
const HEAD_LAMP := Models.HEAD_LAMP
const LIT_WINDOW := Models.LIT_WINDOW
const LIT_SIGN := Models.LIT_SIGN
const BLINK := Models.BLINK
## Loop couriers: the waiting courier's shape in pedzik_rider's morph family (INSTANCE_CUSTOM.a).
const PEDZIK_STANDING := 1.0
## Bikes phase B: a bumped courier's shapes (city_life.gd `pedzik_bump_pose`): stepping down off his
## tipping bike, then crouched by it lying on the road, both hands at his bag's straps.
const PEDZIK_DISMOUNT := 2.0
const PEDZIK_BAG := 3.0


static func _begin() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


static func box(st: SurfaceTool, centre: Vector3, size: Vector3, colour: Color, part := FIXED) -> void:
	Models.box(st, centre, size, colour, part)


## A box turned by `basis` (unit axes) about its centre.
static func obox(st: SurfaceTool, centre: Vector3, basis: Basis, size: Vector3, colour: Color, part := FIXED) -> void:
	var h := size * 0.5
	st.set_color(colour)
	st.set_uv(Vector2(part, 0.0))
	var fine: SurfaceTool = null  # a race set's thin faces (fine_parts.gd)
	if size[size.min_axis_index()] < FineParts.THIN and FineParts.splits(st):
		fine = FineParts.cell(centre)
		fine.set_color(colour)
		fine.set_uv(Vector2(part, 0.0))
	for axis in 3:
		var into := fine if fine != null and minf(size[(axis + 1) % 3], size[(axis + 2) % 3]) < FineParts.THIN else st
		for sgn in [-1.0, 1.0]:
			var n: Vector3 = basis[axis] * sgn
			var u: Vector3 = basis[(axis + 1) % 3] * h[(axis + 1) % 3]
			var v: Vector3 = basis[(axis + 2) % 3] * h[(axis + 2) % 3]
			Models.box_face(into, centre + n * h[axis], u, v, n)


## A box from a to b (its long axis), `w` wide and `t` thick; `side` sets which
## way its width lies.
static func beam(st: SurfaceTool, a: Vector3, b: Vector3, w: float, t: float, colour: Color, side := Vector3.UP, part := FIXED) -> void:
	var along := b - a
	var z := along.normalized()
	var x := side.cross(z).normalized()
	if x.length_squared() < 0.01:
		x = Vector3.RIGHT
	var y := z.cross(x).normalized()
	obox(st, (a + b) * 0.5, Basis(x, y, z), Vector3(w, t, along.length()), colour, part)


# --- the palm -------------------------------------------------------------------------

## The palm on Rondo de Gaulle'a as it stands today (F's photo, Aug 2026; Joanna Rajkowska's
## artificial date palm, its crown restored in Oct 2026): a straight trunk about 13 m tall
## clad in diamond-cut leaf bases in two browns, a full round crown of some forty stiff
## feathered fronds (upright ones in the middle, the lowest drooping), orange date clusters
## under the crown, on a low dark granite ring in its grass. No neon and no uplights (F,
## 2026-11-20: "remove this glowing from palma").
static func palm() -> ArrayMesh:
	var st := _begin()
	var granite := Color("#5d5c5a")
	for r in [Vector3(1.7, 0.3, 0.75), Vector3(0.75, 0.3, 1.7), Vector3(1.4, 0.3, 1.4)]:
		box(st, Vector3(0, 0.15, 0), r, granite)
	box(st, Vector3(0, 0.31, 0), Vector3(1.2, 0.04, 1.2), Color("#4a3a2a"))
	# The trunk: a core and, every 0.72 m, a ring of leaf bases turned 45 degrees from the one
	# below, so the sides read as the diamond pattern of a date palm.
	var segs := 18
	var top := Vector3.ZERO
	var core := Color("#6e5136")
	var scales := [Color("#9b7a52"), Color("#84653f")]
	for i in segs:
		var t := float(i) / segs
		var lean := Vector3(0.25 * t * t, 0, -0.1 * t * t)
		var y := 0.3 + i * 0.72
		box(st, Vector3(0, y + 0.36, 0) + lean, Vector3(0.6, 0.74, 0.6), core)
		var turn := Basis(Vector3.UP, PI * 0.25 * (i % 2))
		obox(st, Vector3(0, y + 0.4, 0) + lean, turn, Vector3(0.84, 0.62, 0.84), scales[i % 2])
		top = Vector3(0, y + 0.74, 0) + lean
	# The crown's heart: old frond bases, darker, a little wider than the trunk.
	box(st, top + Vector3(0, 0.25, 0), Vector3(1.0, 0.7, 1.0), Color("#5b4a2e"))
	box(st, top + Vector3(0, 0.7, 0), Vector3(0.7, 0.4, 0.7), Color("#3f5a2c"))
	# The dates: orange-brown clusters hanging under the crown.
	for k in 7:
		var a := TAU * k / 7.0 + 0.4
		var c := top + Vector3(cos(a) * 0.62, -0.25 - 0.15 * (k % 2), sin(a) * 0.62)
		box(st, c, Vector3(0.34, 0.55, 0.34), Color("#c8742a") if k % 2 == 0 else Color("#a85a22"))
	# The fronds: four rings, upright to drooping; each a flat feathered blade (wide, flat) and
	# its midrib keel (narrow, upright) in two segments, the outer one bending down.
	var greens := [Color("#2f5a2e"), Color("#3a6b34"), Color("#45793a"), Color("#36632f")]
	var rings := [[70.0, 7, 3.9], [40.0, 11, 4.4], [8.0, 12, 4.6], [-28.0, 10, 4.2]]
	var hub := top + Vector3(0, 0.6, 0)
	var n := 0
	for ring: Array in rings:
		var count := int(ring[1])
		for k in count:
			var az := TAU * (k + 0.5 * (n % 2)) / count + 0.15 * n
			var el := deg_to_rad(float(ring[0]) + 6.0 * sin(k * 2.3))
			var dir := Vector3(cos(az) * cos(el), sin(el), sin(az) * cos(el))
			var length := float(ring[2])
			var mid := hub + dir * length * 0.55
			var bent := (dir + Vector3(0, -0.45, 0)).normalized()
			var tip := mid + bent * length * 0.45
			var col: Color = greens[(k + n) % greens.size()]
			if float(ring[0]) < 0.0:
				col = col.lerp(Color("#6f7a3a"), 0.35)
			beam(st, hub, mid, 0.95, 0.05, col)
			beam(st, mid, tip, 0.7, 0.05, col.darkened(0.08))
			var keel := dir.cross(Vector3.UP).normalized()
			if keel.length_squared() < 0.01:
				keel = Vector3.RIGHT
			beam(st, hub, mid, 0.32, 0.05, col.darkened(0.15), keel)
			beam(st, mid, tip, 0.22, 0.05, col.darkened(0.2), keel)
		n += 1
	return st.commit()


## The island round the palm after its 2026 greening (ZDM, Sept-Nov 2026: about 500 m2 of
## concrete gave way to some 7,000 perennials and bulbs): a planted bed over each half of the
## island, low mounds of feather grass (pale gold) and verbena (violet), the rest catmint and
## sage (lavender, blue-violet) in drifts. `beds` are the islands' outlines (world x, z),
## `ground` gives the ground height under a point, `keep` (centre, radius) stays clear for the
## palm's grass ring. One mesh, the vertex-coloured material.
static func palm_garden(beds: Array, ground: Callable, keep: Vector3, seed_n: int) -> ArrayMesh:
	var st := _begin()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var soil := Color("#5a4a36")
	var leaf := Color("#6d8a52")
	var stipa := [Color("#d8c98e"), Color("#cdbb7c"), Color("#e2d6a2")]
	var violet := [Color("#8a5bb5"), Color("#7a68c4"), Color("#a07ccf"), Color("#6f5aa8")]
	for poly: PackedVector2Array in beds:
		var lift := 0.16
		var tris := Geometry2D.triangulate_polygon(poly)
		for k in range(0, tris.size(), 3):
			for j in [0, 1, 2]:
				var p := poly[tris[k + j]]
				st.set_color(soil.lerp(leaf, 0.55))
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(FIXED, 0.0))
				st.add_vertex(Vector3(p.x, float(ground.call(p)) + lift, p.y))
		# The kerb of the bed: a low dark edge round it.
		for k in poly.size():
			var a := poly[k]
			var b := poly[(k + 1) % poly.size()]
			var ya := float(ground.call(a))
			beam(st, Vector3(a.x, ya + 0.1, a.y), Vector3(b.x, ya + 0.1, b.y), 0.2, 0.2, Color("#8f8c86"))
		var box2 := Rect2(poly[0], Vector2.ZERO)
		for p in poly:
			box2 = box2.expand(p)
		var area := absf(_area(poly))
		# Mounds: a few low domes of feather grass with a verbena cap.
		for m in maxi(2, int(area / 60.0)):
			var c := _inside(poly, box2, rng, keep, 2.2)
			if c == Vector2.INF:
				continue
			var y := float(ground.call(c)) + lift
			var r := rng.randf_range(1.6, 2.6)
			for layer in 3:
				var rr := r * (1.0 - layer * 0.3)
				var hh := 0.22
				box(st, Vector3(c.x, y + hh * (layer + 0.5), c.y), Vector3(rr * 2.0, hh, rr * 1.6), leaf.darkened(0.05 * layer))
			for q in 14:
				var a := rng.randf() * TAU
				var d := sqrt(rng.randf()) * r * 0.9
				var p := c + Vector2(cos(a), sin(a) * 0.8) * d
				var top := y + 0.66 - d / r * 0.5
				var tuft: Color = stipa[q % 3] if q % 3 != 0 else violet[q % 4]
				box(st, Vector3(p.x, top + 0.2, p.y), Vector3(0.45, 0.4 + rng.randf() * 0.25, 0.45), tuft)
		# Drifts of catmint and sage over the rest, and some grass tufts.
		for q in int(area * 2.2):
			var p := _inside(poly, box2, rng, keep, 0.4)
			if p == Vector2.INF:
				continue
			var y := float(ground.call(p)) + lift
			var drift := sin(p.x * 0.35) * cos(p.y * 0.3)
			var col: Color = violet[rng.randi() % 4] if drift > -0.2 else stipa[rng.randi() % 3]
			if rng.randf() < 0.3:
				col = leaf.lightened(0.1)
			var h := rng.randf_range(0.2, 0.5)
			box(st, Vector3(p.x, y + h * 0.5, p.y), Vector3(0.42, h, 0.42), col)
	return st.commit()


## Deckchairs on the lawn by the de Gaulle statue, where people sit out the summer evenings
## by the Party House (F's photos, 2026-11-20): an orange folding frame and a black sling
## (the sponsor's logo left off), and in most of them someone lying back, in a summer shirt.
## `spots` are [x, z, yaw, ground y, sitter (0/1)] in world space, `seed_n` picks the shirts.
static func deckchairs(spots: Array, seed_n: int, sling := Color("#1e1f22")) -> ArrayMesh:
	var st := _begin()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var frame := Color("#e8742a")
	var shirts := [Color("#f2efe8"), Color("#2f6fb5"), Color("#e0b23a"), Color("#3b8f5a"), Color("#e57aa0"),
			Color("#d8432f"), Color("#5aa9c9"), Color("#2b2c2f"), Color("#f2d13a"), Color("#c96b2c")]
	var legs := [Color("#2b3a55"), Color("#3a3a3d"), Color("#c9b38c"), Color("#5a6a7a")]
	var skins := [Color("#e9c4a6"), Color("#d8a684"), Color("#b98262"), Color("#f0d2b8")]
	for sp: Array in spots:
		var b := Basis(Vector3.UP, float(sp[2]))
		var o := Vector3(float(sp[0]), float(sp[3]), float(sp[1]))
		var f := func(x: float, y: float, z: float) -> Vector3: return o + b * Vector3(x, y, z)
		# Frame: two side rails sloping from the back foot up to the top, the front legs.
		for side in [-0.3, 0.3]:
			beam(st, f.call(side, 0.0, 0.55), f.call(side, 0.95, -0.15), 0.06, 0.06, frame)
			beam(st, f.call(side, 0.0, -0.55), f.call(side, 0.45, 0.2), 0.06, 0.06, frame)
		beam(st, f.call(-0.3, 0.95, -0.15), f.call(0.3, 0.95, -0.15), 0.06, 0.06, frame)
		# The sling: a dark cloth from the top bar down to the seat's front.
		beam(st, f.call(0.0, 0.92, -0.12), f.call(0.0, 0.3, 0.45), 0.58, 0.04, sling)
		beam(st, f.call(0.0, 0.3, 0.45), f.call(0.0, 0.42, 0.72), 0.58, 0.04, sling)
		if int(sp[4]) == 0:
			continue
		# Someone lying back: the torso along the sling, the head at its top, the thighs to the
		# seat's front, the shins down to the grass.
		var shirt: Color = shirts[rng.randi() % shirts.size()]
		var trousers: Color = legs[rng.randi() % legs.size()]
		var skin: Color = skins[rng.randi() % skins.size()]
		beam(st, f.call(0.0, 0.5, 0.25), f.call(0.0, 1.02, -0.08), 0.44, 0.24, shirt)
		box(st, f.call(0.0, 1.18, -0.12), Vector3(0.24, 0.26, 0.24), skin)
		box(st, f.call(0.0, 1.31, -0.12), Vector3(0.25, 0.08, 0.25), Color("#3a2a20") if rng.randf() < 0.7 else Color("#d9c27a"))
		for side in [-0.11, 0.11]:
			beam(st, f.call(side, 0.45, 0.25), f.call(side, 0.5, 0.78), 0.17, 0.17, trousers)
			beam(st, f.call(side, 0.5, 0.78), f.call(side, 0.06, 1.0), 0.14, 0.14, trousers if rng.randf() < 0.5 else skin)
		# An arm on the rail, the other in the lap (a phone, a drink).
		beam(st, f.call(0.24, 0.92, -0.02), f.call(0.3, 0.62, 0.3), 0.11, 0.11, skin)
		beam(st, f.call(-0.24, 0.92, -0.02), f.call(-0.08, 0.58, 0.32), 0.11, 0.11, skin)
	return st.commit()


## People standing and waiting (the rondo's zebras, eggs.gd `_build_waiting`): legs, a summer
## shirt, arms down or a phone up, a head and hair; now and then a dog sitting at their side.
## `spots` are [x, z, yaw, ground y, dog (0/1)] in world space, facing their -Z after `yaw`.
static func standers(spots: Array, seed_n: int) -> ArrayMesh:
	var st := _begin()
	add_standers(st, spots, seed_n)
	return st.commit()


## The same people into a place's own surface (no mesh of their own, nothing read back from the chip).
static func add_standers(st: SurfaceTool, spots: Array, seed_n: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var shirts := [Color("#f2efe8"), Color("#2f6fb5"), Color("#e0b23a"), Color("#3b8f5a"), Color("#e57aa0"),
			Color("#d8432f"), Color("#5aa9c9"), Color("#2b2c2f"), Color("#f2d13a"), Color("#c96b2c"), Color("#7a4fa8")]
	var legs := [Color("#2b3a55"), Color("#3a3a3d"), Color("#c9b38c"), Color("#5a6a7a"), Color("#1e1f22")]
	var skins := [Color("#e9c4a6"), Color("#d8a684"), Color("#b98262"), Color("#f0d2b8")]
	var hairs := [Color("#3a2a20"), Color("#1e1a18"), Color("#d9c27a"), Color("#8a5a3a"), Color("#b0aaa0")]
	var dogs := [Color("#c9a26a"), Color("#2b2522"), Color("#8a5a3a"), Color("#e8e2d6")]
	for sp: Array in spots:
		var b := Basis(Vector3.UP, float(sp[2]))
		var o := Vector3(float(sp[0]), float(sp[3]), float(sp[1]))
		var k := rng.randf_range(0.92, 1.06)
		var shirt: Color = shirts[rng.randi() % shirts.size()]
		var leg: Color = legs[rng.randi() % legs.size()]
		var skin: Color = skins[rng.randi() % skins.size()]
		for x: float in [-0.1, 0.1]:
			obox(st, o + b * Vector3(x, 0.43 * k, 0.0), b, Vector3(0.14, 0.86 * k, 0.16), leg)
		obox(st, o + b * Vector3(0.0, 1.16 * k, 0.0), b, Vector3(0.42, 0.62 * k, 0.24), shirt)
		var phone := rng.randf() < 0.35
		obox(st, o + b * Vector3(-0.26, 1.13 * k, 0.0), b, Vector3(0.1, 0.58 * k, 0.11), shirt if rng.randf() < 0.5 else skin)
		if phone:
			obox(st, o + b * Vector3(0.18, 1.12 * k, -0.2), b, Vector3(0.1, 0.1, 0.34), skin)
			obox(st, o + b * Vector3(0.12, 1.2 * k, -0.36), b, Vector3(0.08, 0.14, 0.02), Color("#1e1f22"))
		else:
			obox(st, o + b * Vector3(0.26, 1.13 * k, 0.0), b, Vector3(0.1, 0.58 * k, 0.11), shirt if rng.randf() < 0.5 else skin)
		obox(st, o + b * Vector3(0.0, 1.61 * k, 0.0), b, Vector3(0.22, 0.26, 0.22), skin)
		obox(st, o + b * Vector3(0.0, 1.76 * k, 0.02), b, Vector3(0.24, 0.08, 0.25), hairs[rng.randi() % hairs.size()])
		if int(sp[4]) == 1:
			# A dog sitting at the left, looking the same way.
			var dc: Color = dogs[rng.randi() % dogs.size()]
			obox(st, o + b * Vector3(-0.55, 0.2, 0.1), b, Vector3(0.24, 0.4, 0.3), dc)
			obox(st, o + b * Vector3(-0.55, 0.45, -0.05), b, Vector3(0.18, 0.18, 0.24), dc)
			obox(st, o + b * Vector3(-0.55, 0.42, -0.2), b, Vector3(0.1, 0.09, 0.1), dc.darkened(0.25))
			beam(st, o + b * Vector3(-0.3, 0.95 * k, 0.0), o + b * Vector3(-0.55, 0.42, -0.02), 0.02, 0.02, Color("#d8432f"))


## The Party House plaza's lamp (F's photos, 2026-11-20): a tall pale grey-blue fluted post
## about 6 m, five black lanterns with white glass on a crown of curled arms (one in the
## middle, four round it), lit at night.
static func candelabra() -> ArrayMesh:
	var st := _begin()
	var post := Color("#a9b4bd")
	var lantern := Color("#232427")
	var glass := Color("#f3efe2")
	box(st, Vector3(0, 0.2, 0), Vector3(0.7, 0.4, 0.7), post.darkened(0.15))
	box(st, Vector3(0, 0.55, 0), Vector3(0.45, 0.3, 0.45), post)
	box(st, Vector3(0, 3.0, 0), Vector3(0.24, 4.8, 0.24), post)
	box(st, Vector3(0, 5.45, 0), Vector3(0.34, 0.2, 0.34), post.darkened(0.1))
	var heads := [Vector3(0, 6.3, 0)]
	for k in 4:
		var a := TAU * k / 4.0 + PI * 0.25
		var tip := Vector3(cos(a) * 0.95, 5.75, sin(a) * 0.95)
		beam(st, Vector3(0, 5.5, 0), tip + Vector3(0, -0.15, 0), 0.08, 0.08, post)
		heads.append(tip + Vector3(0, 0.25, 0))
	box(st, Vector3(0, 5.95, 0), Vector3(0.1, 0.5, 0.1), post)
	for h: Vector3 in heads:
		box(st, h + Vector3(0, -0.4, 0), Vector3(0.3, 0.1, 0.3), lantern)
		box(st, h, Vector3(0.38, 0.7, 0.38), glass, HEAD_LAMP)
		for cx in [-0.19, 0.19]:
			for cz in [-0.19, 0.19]:
				box(st, h + Vector3(cx, 0.0, cz), Vector3(0.05, 0.72, 0.05), lantern)
		box(st, h + Vector3(0, 0.42, 0), Vector3(0.5, 0.14, 0.5), lantern)
		box(st, h + Vector3(0, 0.58, 0), Vector3(0.14, 0.2, 0.14), lantern)
	return st.commit()


static func _area(poly: PackedVector2Array) -> float:
	var s := 0.0
	for k in poly.size():
		var a := poly[k]
		var b := poly[(k + 1) % poly.size()]
		s += a.x * b.y - b.x * a.y
	return s * 0.5


## A random point inside `poly`, `margin` in from its edge and clear of `keep` (x, z, radius);
## INF after a few misses.
static func _inside(poly: PackedVector2Array, box2: Rect2, rng: RandomNumberGenerator, keep: Vector3, margin: float) -> Vector2:
	for tries in 30:
		var p := Vector2(rng.randf_range(box2.position.x, box2.end.x), rng.randf_range(box2.position.y, box2.end.y))
		if not Geometry2D.is_point_in_polygon(p, poly):
			continue
		if p.distance_to(Vector2(keep.x, keep.y)) < keep.z + margin:
			continue
		var ok := true
		for k in poly.size():
			var q := Geometry2D.get_closest_point_to_segment(p, poly[k], poly[(k + 1) % poly.size()])
			if q.distance_to(p) < margin:
				ok = false
				break
		if ok:
			return p
	return Vector2.INF


# --- pigeons -----------------------------------------------------------------------------

## The lounge's silver tray, also carried by the Powiśle waiter.
static func serving_tray(st: SurfaceTool, at: Vector3) -> void:
	Models.box(st, at, Vector3(0.3, 0.02, 0.3), Color("#c9ccd1"), Models.FIXED)


## A pigeon about 0.7 m long (bigger than life, so it reads): grey body, a green
## and violet neck, dark wing bars. `flying` spreads the wings.
static func pigeon(flying: bool) -> ArrayMesh:
	return _pigeon_tool(flying).commit()


## The same bird for static, poured dressing.
static func pigeon_arrays(flying: bool) -> Array:
	return _pigeon_tool(flying, true).commit_to_arrays()


static func _pigeon_tool(flying: bool, compact := false) -> SurfaceTool:
	var st := _begin()
	var grey := Color("#9097a1")
	var dark := Color("#5f656e")
	box(st, Vector3(0, 0.32, 0.02), Vector3(0.34, 0.3, 0.56), grey)
	box(st, Vector3(0, 0.5, -0.24), Vector3(0.26, 0.22, 0.2), Color("#6e5a8f"))
	box(st, Vector3(0, 0.6, -0.32), Vector3(0.22, 0.22, 0.24), Color("#7b828c"))
	box(st, Vector3(0, 0.57, -0.47), Vector3(0.07, 0.06, 0.1), Color("#e8c9a8"))
	box(st, Vector3(0, 0.3, 0.38), Vector3(0.26, 0.08, 0.26), dark)
	if flying:
		for s in [-1.0, 1.0]:
			box(st, Vector3(s * 0.42, 0.42, 0.02), Vector3(0.55, 0.05, 0.36), grey)
			box(st, Vector3(s * 0.62, 0.42, 0.1), Vector3(0.2, 0.06, 0.24), dark)
	else:
		for s in [-1.0, 1.0]:
			if not compact:
				box(st, Vector3(s * 0.18, 0.36, 0.08), Vector3(0.04, 0.18, 0.4), dark)
		for s in [-0.07, 0.07]:
			box(st, Vector3(s, 0.08, -0.02), Vector3(0.04, 0.16, 0.04), Color("#d77a7a"))
	return st


# --- roadworks -------------------------------------------------------------------------

## A roadwork barrier 2 m long and 1.2 m tall, chunky enough to read at the default zoom
## (loop 1; the old 1.6 m one with 22 cm boards was a few stray pixels): a deep top board
## and a lower rail in red and white blocks, grey legs on dark feet, and an amber lamp on
## top that blinks at dusk and at night.
static func barrier() -> ArrayMesh:
	var st := _begin()
	var red := Color("#d8262b")
	var white := Color("#f6f3ec")
	for k in 5:
		box(st, Vector3(-0.8 + k * 0.4, 0.95, 0), Vector3(0.4, 0.46, 0.14), red if k % 2 == 0 else white)
		box(st, Vector3(-0.8 + k * 0.4, 0.39, 0), Vector3(0.4, 0.22, 0.12), white if k % 2 == 0 else red)
	for x in [-0.93, 0.93]:
		box(st, Vector3(x, 0.6, 0), Vector3(0.1, 1.2, 0.1), Color("#c9ccd0"))
		box(st, Vector3(x, 0.05, 0), Vector3(0.2, 0.1, 0.85), Color("#2f3034"))
	box(st, Vector3(-0.78, 1.24, 0), Vector3(0.08, 0.1, 0.08), Color("#2f3034"))
	box(st, Vector3(-0.78, 1.4, 0), Vector3(0.28, 0.24, 0.2), Color("#ffb21e"), BLINK)
	return st.commit()


## A traffic cone, 0.75 m: orange with a white band (loop 1: bigger, stepped like a cone).
static func cone() -> ArrayMesh:
	var st := _begin()
	var orange := Color("#ff6a13")
	box(st, Vector3(0, 0.03, 0), Vector3(0.6, 0.06, 0.6), Color("#2b2c2f"))
	box(st, Vector3(0, 0.18, 0), Vector3(0.44, 0.24, 0.44), orange)
	box(st, Vector3(0, 0.38, 0), Vector3(0.34, 0.16, 0.34), Color("#f6f3ec"))
	box(st, Vector3(0, 0.53, 0), Vector3(0.25, 0.14, 0.25), orange)
	box(st, Vector3(0, 0.67, 0), Vector3(0.15, 0.14, 0.15), orange)
	return st.commit()


## The dig the barriers fence off: a dark trench and a heap of sand.
static func dig(length: float, width: float) -> ArrayMesh:
	var st := _begin()
	box(st, Vector3(0, 0.04, 0), Vector3(width, 0.08, length), Color("#4a3a2c"))
	box(st, Vector3(0, 0.09, length * 0.25), Vector3(width * 0.6, 0.06, length * 0.3), Color("#2f251c"))
	box(st, Vector3(width * 0.15, 0.25, -length * 0.3), Vector3(width * 0.5, 0.5, 1.6), Color("#d8b77a"))
	box(st, Vector3(width * 0.15, 0.55, -length * 0.3), Vector3(width * 0.3, 0.2, 0.9), Color("#cfa96a"))
	return st.commit()


## A yellow roadworks sign on two posts with `word` in black pixel letters on both
## faces.
static func work_sign(word: String) -> ArrayMesh:
	var st := _begin()
	var px := 0.09
	var tw := PixelFont.width(word) * px
	var w := tw + 0.5
	var h := 1.1
	var y0 := 1.3
	for x in [-w * 0.5 + 0.2, w * 0.5 - 0.2]:
		box(st, Vector3(x, (y0 + 0.1) * 0.5, 0), Vector3(0.08, y0 + 0.1, 0.08), Color("#8c9096"))
	box(st, Vector3(0, y0 + h * 0.5, 0), Vector3(w, h, 0.06), Color("#f2c12e"))
	box(st, Vector3(0, y0 + h * 0.5, 0), Vector3(w + 0.12, h + 0.12, 0.04), Color("#1d1b19"))
	var top := y0 + h * 0.5 + (PixelFont.BODY + 3.5) * px
	var ink := Color("#1d1b19")
	PixelFont.add_quads(st, word, Vector3(tw * 0.5, top, -0.035), Vector3.LEFT, Vector3.DOWN, px, ink, FIXED)
	PixelFont.add_quads(st, word, Vector3(-tw * 0.5, top, 0.035), Vector3.RIGHT, Vector3.DOWN, px, ink, FIXED)
	box(st, Vector3(-w * 0.5 + 0.2, y0 + h + 0.12, 0), Vector3(0.16, 0.16, 0.12), Color("#ffb21e"), LIT_SIGN)
	return st.commit()


const RADAR_POLE := 3.5
const RADAR_SCALE := 1.4
const RADAR_HEAD := Vector3(1.46, 1.0, 0.62) * RADAR_SCALE
const RADAR_HEAD_Y := RADAR_POLE + 0.36 * RADAR_SCALE
const RADAR_FRONT := -RADAR_HEAD.z * 0.5
const RADAR_PLATE := Vector3(0, RADAR_POLE - 0.34, RADAR_FRONT - 0.015)
const RADAR_PLATE_WIDTH := 1.36


## FOTORADAR on one pole. The yellow face and dark lens read from the follow camera.
## The plate below the box uses the same pixel lettering as the other roadside signs.
static func speed_camera(word: String) -> ArrayMesh:
	var st := _begin()
	var grey := Color("#717981")
	var yellow := Color("#ffd129")
	var dark := Color("#263139")
	var head := Vector3(0, RADAR_HEAD_Y, 0)
	var face := head + Vector3(0, 0, RADAR_FRONT)
	box(st, Vector3(0, RADAR_POLE * 0.5, 0), Vector3(0.22, RADAR_POLE, 0.22), grey)
	box(st, Vector3(0, 0.08, 0), Vector3(0.32, 0.16, 0.32), dark)
	box(st, head, RADAR_HEAD, grey)
	box(st, face + Vector3(0, 0, 0.025) * RADAR_SCALE, RADAR_HEAD + Vector3(-0.04, -0.04, -0.5) * RADAR_SCALE, yellow)
	box(st, head + Vector3(0, 0.52, -0.19) * RADAR_SCALE, Vector3(1.46, 0.06, 0.41) * RADAR_SCALE, yellow)
	box(st, face + Vector3(-0.25, 0.07, -0.07) * RADAR_SCALE, Vector3(0.48, 0.44, 0.07) * RADAR_SCALE, dark)
	box(st, face + Vector3(-0.25, 0.07, -0.114) * RADAR_SCALE, Vector3(0.26, 0.25, 0.03) * RADAR_SCALE, Color("#485f73"))
	box(st, face + Vector3(0.36, 0.07, -0.07) * RADAR_SCALE, Vector3(0.30, 0.27, 0.07) * RADAR_SCALE, dark)
	box(st, face + Vector3(0.36, 0.07, -0.114) * RADAR_SCALE, Vector3(0.19, 0.16, 0.03) * RADAR_SCALE, Color("#ffedbd"))
	# The larger head overhangs the pole. Bring the plate forward so the view from above can see it.
	box(st, Vector3(0, RADAR_PLATE.y, RADAR_PLATE.z * 0.5), Vector3(0.14, 0.12, -RADAR_PLATE.z), grey)
	box(st, RADAR_PLATE + Vector3(0, 0, 0.037), Vector3(RADAR_PLATE_WIDTH, 0.32, 0.07), Color("#273c56"))
	var px := minf(0.033, 1.22 / maxf(1.0, PixelFont.width(word)))
	var tw := PixelFont.width(word) * px
	var text_at := RADAR_PLATE + Vector3(tw * 0.5, (PixelFont.BODY + 3.5) * px, 0)
	PixelFont.add_quads(st, word, text_at, Vector3.LEFT, Vector3.DOWN, px, Color("#f6fbff"), FIXED)
	return st.commit()


# --- the Mermaid -------------------------------------------------------------------------

## A small Mermaid (no particular statue): a stone plinth, a curled fish tail, her
## sword raised in the right hand and a round shield on the left arm, all in green
## patinated bronze. About 5 m tall with the plinth, so she reads from the street.
static func mermaid() -> ArrayMesh:
	var st := _begin()
	var stone := Color("#c3bcae")
	var bronze := Color("#4f8a76")
	var shade := Color("#3c6d5d")
	var deep := Color("#2c5246")
	box(st, Vector3(0, 0.15, 0), Vector3(2.2, 0.3, 2.2), Color("#a9a294"))
	box(st, Vector3(0, 0.95, 0), Vector3(1.6, 1.3, 1.6), stone)
	box(st, Vector3(0, 1.66, 0), Vector3(1.8, 0.14, 1.8), Color("#a9a294"))
	var base := 1.73
	# Tail: a coil on the plinth, rising into the hips, the fin flicked up behind.
	box(st, Vector3(0, base + 0.15, 0.1), Vector3(1.1, 0.3, 0.9), shade)
	box(st, Vector3(0.25, base + 0.42, 0.25), Vector3(0.6, 0.3, 0.6), bronze)
	box(st, Vector3(0.05, base + 0.75, 0.05), Vector3(0.5, 0.4, 0.45), bronze)
	beam(st, Vector3(-0.35, base + 0.2, 0.35), Vector3(-0.75, base + 0.8, 0.75), 0.35, 0.22, shade)
	beam(st, Vector3(-0.75, base + 0.8, 0.75), Vector3(-1.0, base + 1.25, 0.75), 0.6, 0.08, deep)
	beam(st, Vector3(-0.75, base + 0.8, 0.75), Vector3(-0.6, base + 1.3, 1.0), 0.6, 0.08, deep)
	# Torso, head and hair.
	box(st, Vector3(0, base + 1.25, 0), Vector3(0.52, 0.65, 0.34), bronze)
	box(st, Vector3(0, base + 1.66, 0), Vector3(0.3, 0.18, 0.26), shade)
	box(st, Vector3(0, base + 1.9, -0.02), Vector3(0.32, 0.34, 0.3), bronze)
	box(st, Vector3(0, base + 2.0, 0.14), Vector3(0.36, 0.32, 0.18), deep)
	# Right arm up, the sword above her head.
	beam(st, Vector3(0.3, base + 1.5, 0), Vector3(0.5, base + 2.2, -0.05), 0.15, 0.15, bronze)
	box(st, Vector3(0.52, base + 2.28, -0.05), Vector3(0.36, 0.08, 0.12), deep)
	beam(st, Vector3(0.52, base + 2.3, -0.05), Vector3(0.62, base + 3.55, -0.1), 0.14, 0.05, Color("#6fa592"))
	# Left arm forward with the round shield.
	beam(st, Vector3(-0.3, base + 1.5, 0), Vector3(-0.45, base + 1.2, -0.3), 0.15, 0.15, bronze)
	var shield := Vector3(-0.5, base + 1.25, -0.42)
	box(st, shield, Vector3(0.8, 0.56, 0.08), shade)
	box(st, shield, Vector3(0.56, 0.8, 0.08), shade)
	box(st, shield + Vector3(0, 0, -0.05), Vector3(0.2, 0.2, 0.06), Color("#6fa592"))
	return st.commit()


# --- people and things ---------------------------------------------------------------------

## A person standing, 1.75 m tall, in their own colours (no instance paint), so it
## can be a plain MeshInstance3D. `bags` adds two bags of jars and `smoking` raises one arm.
static func person(shirt: Color, trousers: Color, bags := false, smoking := false) -> ArrayMesh:
	return _person_tool(shirt, trousers, bags, smoking).commit()


## A person into a prop's or place's own surface at `xf` (no mesh of their own: Models.append_arrays).
static func add_person(st: SurfaceTool, xf: Transform3D, shirt: Color, trousers: Color, bags := false, smoking := false) -> void:
	Models.append_arrays(st, _person_tool(shirt, trousers, bags, smoking).commit_to_arrays(), xf)


static func _person_tool(shirt: Color, trousers: Color, bags: bool, smoking: bool) -> SurfaceTool:
	var st := _begin()
	for side in [-1.0, 1.0]:
		box(st, Vector3(0.11 * side, 0.43, 0), Vector3(0.17, 0.86, 0.22), trousers)
	box(st, Vector3(0, 1.15, 0), Vector3(0.46, 0.62, 0.28), shirt)
	for side in [-1.0, 1.0]:
		if smoking and side > 0.0:
			beam(st, Vector3(0.29, 1.39, 0), Vector3(0.33, 1.17, -0.08), 0.12, 0.14, shirt)
			beam(st, Vector3(0.33, 1.17, -0.08), Vector3(0.17, 1.48, -0.18), 0.1, 0.11, shirt)
			box(st, Vector3(0.15, 1.51, -0.19), Vector3(0.075, 0.08, 0.07), Color("#e2b48c"))
			box(st, Vector3(0.108, 1.54, -0.215), Vector3(0.085, 0.018, 0.018), Color("#e6e0d0"))
		else:
			box(st, Vector3(0.29 * side, 1.12, 0), Vector3(0.12, 0.56, 0.16), shirt)
	box(st, Vector3(0, 1.58, 0), Vector3(0.26, 0.26, 0.26), Color("#e2b48c"))
	box(st, Vector3(0, 1.72, 0.02), Vector3(0.28, 0.08, 0.3), Color("#4a3426"))
	if bags:
		for side in [-1.0, 1.0]:
			box(st, Vector3(0.48 * side, 0.55, 0), Vector3(0.34, 0.42, 0.24), Color("#e9e4d8"))
			for k in 2:
				box(st, Vector3(0.48 * side + (k - 0.5) * 0.14, 0.82, 0), Vector3(0.11, 0.14, 0.11), Color("#d9a441"))
				box(st, Vector3(0.48 * side + (k - 0.5) * 0.14, 0.9, 0), Vector3(0.12, 0.03, 0.12), Color("#c8282a"))
	return st


## A billboard's frame: two posts and a dark border round a board w × h metres whose
## bottom edge is `y0` up; the poster itself is a separate quad (poster.gdshader).
static func billboard_frame(w: float, h: float, y0: float) -> ArrayMesh:
	var st := _begin()
	var steel := Color("#4a4d52")
	for x in [-w * 0.3, w * 0.3]:
		box(st, Vector3(x, (y0 + 0.2) * 0.5, 0.12), Vector3(0.3, y0 + 0.2, 0.3), steel)
	box(st, Vector3(0, y0 + h * 0.5, 0.1), Vector3(w + 0.3, h + 0.3, 0.16), Color("#5b5f66"))
	# The back: steel panels with a few ribs.
	for k in 4:
		box(st, Vector3(0, y0 + h * (k + 0.5) / 4.0, 0.19), Vector3(w + 0.1, 0.06, 0.04), Color("#43464b"))
	# Lamps along the top that light the poster at night.
	for k in 3:
		box(st, Vector3((k - 1) * w * 0.33, y0 + h + 0.25, -0.35), Vector3(0.4, 0.12, 0.3), Color("#fff3c4"), HEAD_LAMP)
		box(st, Vector3((k - 1) * w * 0.33, y0 + h + 0.2, -0.12), Vector3(0.06, 0.06, 0.5), steel)
	return st.commit()


## A flat quad w × h facing -Z with UV 0..1 (u right, v down), for a poster texture.
static func poster_quad(w: float, h: float, y0: float) -> ArrayMesh:
	var st := _begin()
	var corners := [Vector3(w * 0.5, y0 + h, 0), Vector3(-w * 0.5, y0 + h, 0), Vector3(-w * 0.5, y0, 0), Vector3(w * 0.5, y0, 0)]
	var uvs := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for k in [0, 1, 2, 0, 2, 3]:
		st.set_normal(Vector3.FORWARD)
		st.set_uv(uvs[k])
		st.set_color(Color.WHITE)
		st.add_vertex(corners[k])
	return st.commit()


## A soft glow sprite `size` metres across in `colour` (alpha = brightness), for the
## glow material (glow.gdshader, billboard + radial): a halo round a sign at night.
static func halo(size: float, colour: Color) -> ArrayMesh:
	var st := _begin()
	var h := size * 0.5
	var corners := [Vector3(-h, h, 0), Vector3(h, h, 0), Vector3(h, -h, 0), Vector3(-h, -h, 0)]
	var uvs := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for k in [0, 1, 2, 0, 2, 3]:
		st.set_color(colour)
		st.set_uv(uvs[k])
		st.add_vertex(corners[k])
	return st.commit()


## The glow material for halos and light cones (night only, after the post pass).
static func glow_material(billboard: bool, lift := 1.5) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/glow.gdshader")
	m.set_shader_parameter("billboard", billboard)
	m.set_shader_parameter("radial", billboard)
	m.set_shader_parameter("lift", lift)
	m.render_priority = 1
	return m


# --- loop MW-2: storefronts and parodies (docs/design/parodies.md 2, 4, 5, 6.1; vision.md 3.5) --

## One triangle facing `n` (Godot's front faces are clockwise: swapped when needed).
static func tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3, colour: Color, part := FIXED, glow_gain := 0.0) -> void:
	var q := [a, b, c]
	if (b - a).cross(c - a).dot(n) > 0.0:
		q = [a, c, b]
	for v in q:
		st.set_color(colour)
		st.set_normal(n)
		st.set_uv(Vector2(part, glow_gain))
		st.add_vertex(v)


## A slim crown in three bands of seven flat faces, wide low down. It lives here, not in street_parts.gd: that
## file is a race street's, and a place that preloads it adds 23 MB to the start (check_load_memory.gd).
static func leaf_crown(st: SurfaceTool, xf: Transform3D, r: Vector3, colour: Color) -> void:
	var rings: Array[Vector2] = [Vector2(0.3, -1.0), Vector2(0.92, -0.55), Vector2(1.0, 0.1), Vector2(0.62, 0.72), Vector2(0.0, 1.0)]
	# Each ring is turned a little on the one under it; both sides of a joint use the same corners, so no light shows.
	var at := func(k: int, i: int) -> Vector3:
		var a := TAU * (i % 7 + 0.25 * k) / 7.0
		return Vector3(cos(a) * r.x * rings[k].x, r.y * rings[k].y, sin(a) * r.z * rings[k].x)
	var foot: Array = []
	for i in 7:
		foot.append(at.call(0, i))
	_flat_fan(st, xf, foot, Vector3.DOWN, colour.darkened(0.3))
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
			_flat_fan(st, xf, pts if k < 3 else pts.slice(0, 3), n, tint)


## A flat fan of corners with its normal given.
static func _flat_fan(st: SurfaceTool, xf: Transform3D, pts: Array, n: Vector3, colour: Color) -> void:
	for i in range(1, pts.size() - 1):
		tri(st, xf * (pts[0] as Vector3), xf * (pts[i] as Vector3), xf * (pts[i + 1] as Vector3), (xf.basis * n).normalized(), colour)


## A Frogs shop front (parodies.md 2.1), on a wall: x along the wall (to the reader's right), y
## up, z out of the wall (the wall's plane z = 0, the pavement y = 0). The frog-green fascia
## 5.0 × 0.9 m, 0.25 m deep at 3.2-4.1 m with FROGS in cream at a 0.12 m letter pixel (3.48 ×
## 0.84 m), the lily-pad blade sign (a 0.9 m octagon disc with a notch, "24" on both faces) on
## a bracket at 3.65 m, the 4.4 × 2.4 m window (LIT_WINDOW), a 1.0 m door with a dark frame and
## the floor strip. No frog figure: the lily pad is the mark (Open Question 3). ~430 triangles.
static func frogs_shop() -> ArrayMesh:
	var st := _begin()
	var green := Color("#4fae3b")
	var pad := Color("#2f6b2a")
	var cream := Color("#fbf7ee")
	var dark := Color("#1f3a22")
	var glass := Color("#cfe8c6")
	# The fascia and its text.
	box(st, Vector3(0, 3.65, 0.125), Vector3(5.0, 0.9, 0.25), green, LIT_SIGN)
	var px := 0.12
	var w := PixelFont.width("FROGS") * px
	var top := 3.65 + (PixelFont.BODY + 3.5) * px
	PixelFont.add_quads(st, "FROGS", Vector3(-w * 0.5, top, 0.252), Vector3.RIGHT, Vector3.DOWN, px, cream, LIT_SIGN)
	# The window, the door and the frame round them.
	box(st, Vector3(-0.55, 1.5, 0.03), Vector3(3.3, 2.4, 0.06), glass, LIT_WINDOW)
	box(st, Vector3(1.75, 1.2, 0.035), Vector3(0.9, 2.2, 0.07), glass, LIT_WINDOW)
	box(st, Vector3(1.75, 2.36, 0.06), Vector3(1.1, 0.12, 0.12), dark)
	for x in [-2.45, 1.2, 2.3, 2.45]:
		box(st, Vector3(x, 1.6, 0.06), Vector3(0.1, 3.2 if absf(x) > 2.4 else 2.4, 0.12), dark)
	box(st, Vector3(0, 2.97, 0.05), Vector3(5.0, 0.14, 0.1), dark)
	box(st, Vector3(0, 0.06, 0.1), Vector3(5.0, 0.12, 0.2), dark)
	# The blade sign: a bracket out from the fascia, the disc across it (faces ±x), "24" on both.
	var c := Vector3(2.2, 3.65, 0.85)
	box(st, Vector3(2.2, 4.06, 0.55), Vector3(0.05, 0.05, 0.6), Color("#3a3b3f"))
	var r := 0.45
	var half := 0.06
	var pts: Array[Vector3] = []
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		pts.append(Vector3(0.0, sin(a) * r, cos(a) * r))
	for side in [-1.0, 1.0]:
		var n := Vector3(side, 0, 0)
		for k in 8:
			if k == 1:
				continue  # the notch: a lily pad, not a coin
			tri(st, c + n * half, c + pts[k] + n * half, c + pts[(k + 1) % 8] + n * half, n, pad, LIT_SIGN)
	for k in 8:
		if k == 1:
			continue
		var a: Vector3 = c + pts[k]
		var b: Vector3 = c + pts[(k + 1) % 8]
		var n := ((a + b) * 0.5 - c).normalized()
		tri(st, a + Vector3(-half, 0, 0), b + Vector3(-half, 0, 0), b + Vector3(half, 0, 0), n, pad)
		tri(st, a + Vector3(-half, 0, 0), b + Vector3(half, 0, 0), a + Vector3(half, 0, 0), n, pad)
	var dpx := 0.06
	var dw := PixelFont.width("24") * dpx
	var dtop := c.y + (PixelFont.BODY + 3.5) * dpx
	# A reader on the +x side (looking -x) has -z on the right; on the -x side, +z.
	PixelFont.add_quads(st, "24", Vector3(c.x + half + 0.002, dtop, c.z + dw * 0.5), Vector3.FORWARD, Vector3.DOWN, dpx, cream, LIT_SIGN)
	PixelFont.add_quads(st, "24", Vector3(c.x - half - 0.002, dtop, c.z - dw * 0.5), Vector3.BACK, Vector3.DOWN, dpx, cream, LIT_SIGN)
	return st.commit()


## The coffee run's café front (storefronts.gd CAFE_FRONT_IDS; F 2026-11-08 with photos of the real
## ones: big dark-framed glazing, warm light inside, a reclaimed-wood bench at the window). Local
## frame: x along the wall, y up, +z out of it; 5.6 m wide, the fascia 2.75-3.65 m behind the
## venue's neon name (storefronts.gd puts it at 2.8 m, 0.14 m out). Glass and lamps lit at night
## (LIT_WINDOW, LIT_SIGN). About 300 triangles.
static func cafe_front() -> ArrayMesh:
	var st := _begin()
	var frame := Color("#2c2f33")
	var glass := Color("#f0cf96")
	var wood := Color("#8b6a48")
	var counter := Color("#6e4f35")
	# The fascia board, the plinth, the transom and the frame's posts.
	box(st, Vector3(0, 3.2, 0.06), Vector3(5.6, 0.9, 0.12), frame)
	box(st, Vector3(0, 0.12, 0.08), Vector3(5.6, 0.24, 0.16), frame)
	box(st, Vector3(0, 2.68, 0.07), Vector3(5.6, 0.14, 0.14), frame)
	for x in [-2.72, -0.42, 0.62, 2.72]:
		box(st, Vector3(x, 1.4, 0.07), Vector3(0.16, 2.56, 0.14), frame)
	# The glazing: the big window, the glass door, the side window; the counter and the pendant
	# lamps seen through them.
	box(st, Vector3(-1.57, 1.43, 0.03), Vector3(2.14, 2.38, 0.06), glass, LIT_WINDOW)
	box(st, Vector3(0.1, 1.33, 0.035), Vector3(0.88, 2.18, 0.07), glass, LIT_WINDOW)
	box(st, Vector3(0.1, 2.5, 0.06), Vector3(1.0, 0.1, 0.12), frame)
	box(st, Vector3(0.4, 1.15, 0.09), Vector3(0.04, 0.5, 0.04), Color("#c9c9c9"))
	box(st, Vector3(1.67, 1.43, 0.03), Vector3(1.94, 2.38, 0.06), glass, LIT_WINDOW)
	box(st, Vector3(-1.57, 0.95, 0.065), Vector3(2.14, 0.22, 0.02), counter)
	box(st, Vector3(1.67, 0.95, 0.065), Vector3(1.94, 0.22, 0.02), counter)
	for x in [-2.2, -1.0, 1.2, 2.2]:
		box(st, Vector3(x, 2.25, 0.065), Vector3(0.22, 0.12, 0.02), Color("#fff6dc"), LIT_SIGN)
	# The window sill bench (a reclaimed beam on two blocks) and a chalk A-board by the door.
	box(st, Vector3(-1.55, 0.48, 0.42), Vector3(1.9, 0.14, 0.42), wood)
	for x in [-2.25, -0.85]:
		box(st, Vector3(x, 0.21, 0.42), Vector3(0.3, 0.42, 0.36), wood.darkened(0.2))
	box(st, Vector3(1.1, 0.42, 0.75), Vector3(0.56, 0.84, 0.08), Color("#1d1f22"))
	for k in 3:
		box(st, Vector3(1.1, 0.62 - k * 0.16, 0.795), Vector3(0.36 - k * 0.06, 0.035, 0.01), Color("#f2efe6"))
	return st.commit()


const CHAIN_MESH_WIDTH := 8.0
const CHAIN_GLAZING_HEIGHT := 3.0
const CHAIN_FASCIA_HEIGHT := 1.0

## One chain front mesh, facing +z. The frame stands in front of the glass at z = 0.
## The same pane colours describe the interior by day and its lit surfaces at night.
static func chain_front() -> ArrayMesh:
	var st := _begin()
	var frame := Color("#28272a")
	var height := CHAIN_GLAZING_HEIGHT + CHAIN_FASCIA_HEIGHT
	var middle := CHAIN_GLAZING_HEIGHT + CHAIN_FASCIA_HEIGHT * 0.5
	# Deep side returns close the gap at bays recessed behind the building's trim.
	box(st, Vector3(0, height * 0.5, -0.18), Vector3(CHAIN_MESH_WIDTH, height, 0.32), frame, Models.SHOP_FRAME)
	box(st, Vector3(0, middle, 0.02), Vector3(CHAIN_MESH_WIDTH, CHAIN_FASCIA_HEIGHT, 0.08),
			Color.WHITE, Models.SHOP_FASCIA)
	box(st, Vector3(0, 1.5, -0.015), Vector3(CHAIN_MESH_WIDTH, CHAIN_GLAZING_HEIGHT, 0.03),
			Color("#b2b8bd"), Models.SHOP_GLASS)
	box(st, Vector3(0, 2.55, 0.002), Vector3(7.85, 0.55, 0.004),
			Color("#dce2e5"), Models.SHOP_GLASS)
	box(st, Vector3(0, 0.48, 0.002), Vector3(7.85, 0.72, 0.004),
			Color("#7d858c"), Models.SHOP_GLASS)
	for x in [-3.94, -1.08, 0.0, 1.08, 3.94]:
		box(st, Vector3(x, 1.51, 0.025), Vector3(0.12, 2.98, 0.05), frame, Models.SHOP_FRAME)
	for y in [0.07, 2.96]:
		box(st, Vector3(0, y, 0.025), Vector3(CHAIN_MESH_WIDTH, 0.14, 0.05), frame, Models.SHOP_FRAME)
	for x in [-0.21, 0.21]:
		box(st, Vector3(x, 1.24, 0.057), Vector3(0.052, 0.36, 0.04), Color("#9f9a90"), Models.SHOP_FRAME)
	# Three display silhouettes in the outer bays, clear of the entrance's central mullions.
	for x in [-2.88, -1.92, 2.61]:
		var y := 0.1 if x < -2.0 else 0.0
		var dark := Color("#29252c")
		box(st, Vector3(x, 0.45, 0.019), Vector3(0.68, 0.1, 0.035), dark, Models.SHOP_DISPLAY)
		for step in [-0.13, 0.13]:
			box(st, Vector3(x + step, 0.84 + y, 0.019), Vector3(0.17, 0.72, 0.035), dark, Models.SHOP_DISPLAY)
		box(st, Vector3(x, 1.53 + y, 0.02), Vector3(0.63, 0.71, 0.04), dark, Models.SHOP_DISPLAY)
		box(st, Vector3(x, 2.03 + y, 0.02), Vector3(0.31, 0.32, 0.04), dark, Models.SHOP_DISPLAY)
	return st.commit()


## A Leżak (parodies.md 5.1): a dumped e-scooter, ≤ 120 triangles, standing, its length along
## z: the violet deck 1.1 × 0.06 × 0.18 m, the dark stem 0.95 m and handlebar, two small
## wheels, a white front lamp. Lying on its side is the same mesh turned 90° about z.
static func lezak() -> ArrayMesh:
	var st := _begin()
	var violet := Color("#8e44d9")
	var dark := Color("#3a3b3f")
	box(st, Vector3(0, 0.12, 0), Vector3(0.18, 0.06, 1.1), violet)
	box(st, Vector3(0, 0.6, -0.5), Vector3(0.06, 0.95, 0.06), dark)
	box(st, Vector3(0, 1.06, -0.5), Vector3(0.5, 0.04, 0.05), dark)
	for z in [-0.48, 0.5]:
		box(st, Vector3(0, 0.1, z), Vector3(0.05, 0.2, 0.2), Models.TYRE)
	box(st, Vector3(0, 0.9, -0.54), Vector3(0.06, 0.05, 0.03), Color("#fbf7ee"), HEAD_LAMP)
	return st.commit()


## A Leżak parking zone (parodies.md 5.2): a painted white rectangle 3 × 1.5 m on the pavement
## (an outline 0.1 m wide, 2 cm up), centred on the origin, long along x.
static func add_scooter_zone(st: SurfaceTool, xf: Transform3D) -> void:
	var white := Color("#f2efe6")
	for b: Array in [[Vector3(0, 0.02, -0.7), Vector3(3.0, 0.02, 0.1)], [Vector3(0, 0.02, 0.7), Vector3(3.0, 0.02, 0.1)],
			[Vector3(-1.45, 0.02, 0), Vector3(0.1, 0.02, 1.5)], [Vector3(1.45, 0.02, 0), Vector3(0.1, 0.02, 1.5)]]:
		_xbox(st, xf, b[0], b[1], white)


## Loop jobs-2 (vision.md 3.9 T17, egg E40): the old card payphone at Plac Konstytucji, into the
## sector's street-prop mesh at `xf`: a grey post, the phone's box with a dark screen, a black
## handset on its hook and a cream card slot, under a small hood (no operator's colours or mark).
## The phone faces -z. 10 boxes, 120 triangles; 1.95 m tall; no shadow (the street-prop mesh).
static func add_payphone(st: SurfaceTool, xf: Transform3D) -> void:
	var steel := Color("#6b7079")
	var shell := Color("#aeb4bb")
	var dark := Color("#1d1f24")
	var hood := Color("#4d6178")
	_xbox(st, xf, Vector3(0, 0.03, 0), Vector3(0.3, 0.06, 0.3), steel)
	_xbox(st, xf, Vector3(0, 0.6, 0.02), Vector3(0.1, 1.2, 0.1), steel)
	_xbox(st, xf, Vector3(0, 1.42, 0), Vector3(0.38, 0.52, 0.2), shell)
	_xbox(st, xf, Vector3(0, 1.58, -0.105), Vector3(0.2, 0.09, 0.02), dark)
	_xbox(st, xf, Vector3(0.06, 1.42, -0.105), Vector3(0.1, 0.12, 0.02), Color("#3a3d44"))
	_xbox(st, xf, Vector3(0.06, 1.33, -0.112), Vector3(0.08, 0.012, 0.012), Color("#fbf7ee"))
	_xbox(st, xf, Vector3(-0.15, 1.44, -0.12), Vector3(0.06, 0.32, 0.06), dark)
	_xbox(st, xf, Vector3(-0.15, 1.3, -0.15), Vector3(0.05, 0.03, 0.07), dark)
	_xbox(st, xf, Vector3(0, 1.88, -0.04), Vector3(0.56, 0.05, 0.42), hood)
	_xbox(st, xf, Vector3(0, 1.82, 0.14), Vector3(0.56, 0.12, 0.05), hood)


## Loop jobs-2 (vision.md 3.7, egg E34): a 1960s armchair carried upside down on a man's head (his
## head's top at 1.75 m): the teal cushion on top, the back hanging down behind him (+z: he faces
## -z), the wooden arms, and four splayed legs in the air. 10 boxes, 120 triangles.
static func carried_armchair() -> ArrayMesh:
	var st := _begin()
	var teal := Color("#3f7f7a")
	var wood := Color("#8a5a34")
	box(st, Vector3(0, 1.84, 0.02), Vector3(0.66, 0.12, 0.6), teal)
	box(st, Vector3(0, 1.58, 0.33), Vector3(0.62, 0.5, 0.09), teal)
	for x in [-0.36, 0.36]:
		box(st, Vector3(x, 1.74, 0.02), Vector3(0.07, 0.1, 0.56), wood)
	for x in [-0.27, 0.27]:
		for z in [-0.22, 0.26]:
			beam(st, Vector3(x, 1.9, z), Vector3(x * 1.25, 2.16, z * 1.25), 0.045, 0.045, wood)
	return st.commit()


## A box through a transform (for the combined street-prop mesh of a sector).
static func _xbox(st: SurfaceTool, xf: Transform3D, centre: Vector3, size: Vector3, colour: Color, part := FIXED) -> void:
	obox(st, xf * centre, xf.basis.orthonormalized(), size, colour, part)


## A metro entrance (vision.md 3.5, M1 and M2 at the real stairs) into the sector's street-prop
## mesh at `xf` (open front at -z; the stairs go down towards +z, as the bake's `yaw` says). `form`
## is the bake's `f`: "canopy" (a barrel-vaulted glass canopy on steel ribs with a lit red fascia
## and a handrail down the middle), "steps" (an open stairwell behind a granite balustrade) or
## "footway" (a passage mouth between two stepped concrete retaining walls) or "tube" (Metro
## Centrum's blue half-barrel canopy) or "post" (just the M post). Every form has the
## step treads painted down the dark opening, a red M post (a pixel-font M in a red square, our
## own shape, not the operator's mark; lit at night) and, when `lift`, a glass lift shaft beside it.
## The numbered M2 butterflies and standalone lifts have their own sizes and glass colours.
## All forms stay in the sector's existing street-prop mesh.
static func add_metro_entrance(st: SurfaceTool, xf: Transform3D, form := "canopy", lift := false,
		size := Vector3.ZERO, colour := Color.TRANSPARENT) -> void:
	if form == "butterfly":
		_metro_butterfly(st, xf, Vector3(5.9, 7.2, 6.0) if size == Vector3.ZERO else size,
				Color("#6fb09a") if colour.a == 0.0 else colour)
		return
	if form == "lift":
		_metro_lift(st, xf, METRO_LIFT if size == Vector3.ZERO else size,
				METRO_LIFT_GLASS if colour.a == 0.0 else colour)
		return
	var steel := Color("#5b5f66")
	var rail := Color("#b9bec4")
	var glass := Color("#a8cde6")
	var granite := Color("#8d8b86")
	var concrete := Color("#9a978f")
	if form == "wedge":
		_metro_wedge(st, xf)
		return
	if form == "escalator_pit":
		_metro_escalator_pit(st, xf)
		return
	if form.begins_with("shard"):
		_metro_shard(st, xf, -1.0 if form == "shard_b" else 1.0, shard_half_width(form))
		return
	if form == "post":
		# Only the red M post: the stair and the glass belong to a landmark site (Metro Centrum's big
		# pavilion by the Palace's park, landmarks/centre.gd `_glass_pavilion`).
		_metro_post(st, xf, steel)
		return
	# The opening, its treads (light at the top, darker down) and the handrail posts.
	_xbox(st, xf, Vector3(0, 0.02, 0), Vector3(2.2, 0.03, 4.0), Color("#1d1f24"))
	for i in 9:
		var k := float(i) / 8.0
		var tone := Color("#7b7e84").lerp(Color("#2a2c31"), k)
		_xbox(st, xf, Vector3(0, 0.04, -1.8 + i * 0.42), Vector3(2.2, 0.02, 0.2), tone)
	for z in [-1.7, 0.0, 1.7]:
		_xbox(st, xf, Vector3(0, 0.5, z), Vector3(0.05, 1.0, 0.05), rail)
	_xbox(st, xf, Vector3(0, 0.98, 0), Vector3(0.06, 0.05, 3.7), rail)
	match form:
		"steps":
			# A balustrade of granite on three sides, a cap on its top.
			for x in [-1.2, 1.2]:
				_xbox(st, xf, Vector3(x, 0.45, 0.0), Vector3(0.22, 0.9, 4.2), granite)
				_xbox(st, xf, Vector3(x, 0.93, 0.0), Vector3(0.32, 0.06, 4.3), steel)
			_xbox(st, xf, Vector3(0, 0.45, 2.0), Vector3(2.66, 0.9, 0.22), granite)
			_xbox(st, xf, Vector3(0, 0.93, 2.0), Vector3(2.76, 0.06, 0.32), steel)
		"tube":
			# Metro Centrum's 1990s "tube" (F, 2026-11-02; redone from the Street View shots of
			# 2026-11-09): a long half barrel of milky polycarbonate on blue steel ribs over a wide
			# stair, between low walls of pink wall tile under a pale granite coping, a steel-and-rubber
			# escalator beside the treads, closed at the deep end (+z) by glass carrying the red
			# M roundel, a blue rim at the mouth. Rondo Dmowskiego's underpass stairs wear the same
			# (landmarks.gd). 7 m long, 3.2 m between the walls.
			var blue := Color("#2457a8")
			var skin := Color("#d6e4ee")
			var tile := Color("#c9a69b")
			var coping := Color("#d9cfc6")
			var half_w := 1.6
			var z0 := -3.4
			var z1 := 3.6
			var zc := (z0 + z1) * 0.5
			var zl := z1 - z0
			# The wider, longer stair under the base's opening: floor and treads, the left half an escalator.
			_xbox(st, xf, Vector3(0, 0.025, zc), Vector3(half_w * 2.0, 0.03, zl), Color("#1d1f24"))
			for i in 16:
				var k := float(i) / 15.0
				var zz := z0 + 0.25 + i * 0.44
				_xbox(st, xf, Vector3(0.7, 0.05, zz), Vector3(1.4, 0.02, 0.22), Color("#8a8d93").lerp(Color("#2a2c31"), k))
				_xbox(st, xf, Vector3(-0.75, 0.055, zz), Vector3(1.1, 0.02, 0.2), Color("#9ea3a8").lerp(Color("#34373c"), k))
			for x in [-1.38, -0.1]:
				_xbox(st, xf, Vector3(x, 0.5, zc), Vector3(0.28, 0.9, zl - 0.6), Color("#3b3e43"))
				_xbox(st, xf, Vector3(x, 0.97, zc), Vector3(0.12, 0.06, zl - 0.6), Color("#1c1d20"))
			for x in [-half_w - 0.12, half_w + 0.12]:
				_xbox(st, xf, Vector3(x, 0.52, zc), Vector3(0.24, 1.04, zl), tile)
				_xbox(st, xf, Vector3(x, 1.07, zc), Vector3(0.34, 0.06, zl + 0.1), coping)
			var arc: Array[Vector3] = []
			for i in 9:
				var a := PI * float(i) / 8.0
				arc.append(Vector3((half_w + 0.12) * cos(a), 1.1 + (half_w + 0.12) * sin(a), 0.0))
			# The closed deep end: three stacked panes, the M roundel on the middle one.
			for pane: Vector3 in [Vector3(3.4, 1.1, 1.8), Vector3(2.9, 1.8, 2.3), Vector3(1.8, 2.3, 2.7)]:
				_xbox(st, xf, Vector3(0, (pane.y + pane.z) * 0.5, z1 + 0.05), Vector3(pane.x, pane.z - pane.y, 0.04), skin, LIT_WINDOW)
			_xbox(st, xf, Vector3(0, 1.75, z1 - 0.02), Vector3(0.6, 0.6, 0.05), Color("#e4a21a"), LIT_SIGN)
			_xbox(st, xf, Vector3(0, 1.75, z1 - 0.06), Vector3(0.44, 0.44, 0.05), Color("#c8171f"), LIT_SIGN)
			for i in 8:
				_xbeam(st, xf, arc[i] + Vector3(0, 0, zc), arc[i + 1] + Vector3(0, 0, zc), zl + 0.1, 0.03, skin, LIT_WINDOW)
				for z in [z0 + 0.1, z0 + 1.7, z0 + 3.3, z0 + 5.0, z1 - 0.1]:
					var w := 0.18 if z < z0 + 0.2 else 0.1
					_xbeam(st, xf, arc[i] * 1.02 + Vector3(0, 0, z), arc[i + 1] * 1.02 + Vector3(0, 0, z), w, 0.1, blue)
		"footway":
			# Two retaining walls climbing from the mouth into the ground, handrails along them.
			for x in [-1.2, 1.2]:
				for j in 4:
					var hgt := 0.35 + j * 0.3
					_xbox(st, xf, Vector3(x, hgt * 0.5, -1.5 + j * 1.0), Vector3(0.24, hgt, 1.0), concrete)
				_xbox(st, xf, Vector3(x * 0.9, 1.0, -0.1), Vector3(0.05, 0.05, 3.7), rail)
			_xbox(st, xf, Vector3(0, 0.6, 2.05), Vector3(2.66, 1.2, 0.2), concrete)
		"crystal", "crystal_aqua":
			_metro_crystal(st, xf, form)
		"box":
			_metro_box(st, xf)
		"tent", "tent_green":
			_metro_tent(st, xf, form == "tent_green")
			return  # its roundel is on the post: no red M post, no lift
		"wings":
			_metro_wings(st, xf)
		"pavilion", "stone", "stone_steps":
			_metro_ratusz(st, xf, form)
			return
		_:
			# The canopy: steel sill and posts, glass sides and back, a vaulted glass roof on three
			# ribs (seven points on an ellipse 1.35 m out and 0.7 m up from the 2.2 m springing).
			for x in [-1.3, 1.3]:
				_xbox(st, xf, Vector3(x, 0.15, 0.0), Vector3(0.12, 0.3, 4.2), steel)
				_xbox(st, xf, Vector3(x, 1.25, 0.0), Vector3(0.05, 1.9, 4.1), glass, LIT_WINDOW)
				for z in [-2.05, 0.0, 2.05]:
					_xbox(st, xf, Vector3(x, 1.2, z), Vector3(0.1, 2.0, 0.1), steel)
			_xbox(st, xf, Vector3(0, 1.25, 2.1), Vector3(2.6, 1.9, 0.05), glass, LIT_WINDOW)
			_xbox(st, xf, Vector3(0, 0.15, 2.05), Vector3(2.6, 0.3, 0.12), steel)
			var pts: Array[Vector3] = []
			for i in 7:
				var a := PI * float(i) / 6.0
				pts.append(Vector3(1.35 * cos(a), 2.2 + 0.7 * sin(a), 0.0))
			for i in 6:
				var a: Vector3 = pts[i]
				var b: Vector3 = pts[i + 1]
				_xbeam(st, xf, a, b, 4.3, 0.04, glass, LIT_WINDOW)
				for z in [-2.1, 0.0, 2.1]:
					_xbeam(st, xf, a + Vector3(0, 0, z), b + Vector3(0, 0, z), 0.1, 0.1, steel)
			# The fascia over the open front: red, lit, with the M on it.
			_xbox(st, xf, Vector3(0, 2.62, -2.15), Vector3(2.8, 0.55, 0.14), Color("#c8171f"), LIT_SIGN)
			_metro_m(st, xf, Vector3(0, 2.62, -2.15), 0.06, [-1.0])
	_metro_post(st, xf, steel)
	if lift:
		if form == "wings":
			glass = Color("#b0202c")  # Rondo Daszyńskiego's lifts wear the same red glass
		# The lift: a steel frame round a lit glass shaft, a dark door on the open side (-z).
		var c := Vector3(-2.3, 0, -0.6)
		_xbox(st, xf, c + Vector3(0, 1.3, 0), Vector3(1.3, 2.5, 1.3), glass, LIT_WINDOW)
		for x in [-0.7, 0.7]:
			for z in [-0.7, 0.7]:
				_xbox(st, xf, c + Vector3(x, 1.35, z), Vector3(0.1, 2.7, 0.1), steel)
		_xbox(st, xf, c + Vector3(0, 2.72, 0), Vector3(1.5, 0.12, 1.5), steel)
		_xbox(st, xf, c + Vector3(0, 0.95, -0.67), Vector3(0.9, 1.9, 0.04), Color("#3a3e45"))



## How far the butterfly's concrete wedge runs out behind the glass; the cycle stands begin after it.
const METRO_WEDGE := 2.0
## The street lift's width, depth and height (m).
const METRO_LIFT := Vector3(2.2, 3.3, 4.0)
## Świętokrzyska's lime.
const METRO_LIFT_GLASS := Color("#a9bd1f")


## The boxes that stop a car at a street canopy or a lift, in the entrance's own frame: both glass
## sides and the wedge up to where it is half as high. The mouth is left open.
static func metro_solids(form: String, size := Vector3.ZERO) -> Array[AABB]:
	if form == "lift":
		var s := METRO_LIFT if size == Vector3.ZERO else size
		return [AABB(Vector3(-s.x * 0.5, -0.5, 0), Vector3(s.x, s.z, s.y))]
	var hw := size.x * 0.5
	var out: Array[AABB] = []
	for side: float in [-1.0, 1.0]:
		out.append(AABB(Vector3(side * (hw + 0.12) - 0.15, -0.5, 0), Vector3(0.30, 3.5, size.y)))
	out.append(AABB(Vector3(-hw - 0.27, -0.5, size.y), Vector3(size.x + 0.54, 2.0, METRO_WEDGE * 0.5)))
	return out


## The M2 entrance starts at the mouth. The two roof planes share the pitch down to the
## concrete tail, so each wing stays flat even where its front tip overhangs the pavement.
static func _metro_butterfly(st: SurfaceTool, xf: Transform3D, size: Vector3, colour: Color) -> void:
	var hw := size.x * 0.5
	var length := size.y
	var h := size.z
	var tip_y := h - 0.04
	var keel_front := Vector3(0, h * 0.62, 0)
	var keel_back := Vector3(0, 1.30, length)
	var pitch := (keel_front.y - keel_back.y) / length
	var zinc := Color("#b9c1c3")
	var dark := Color("#344045")
	var concrete := Color("#c4bfb2")
	_xbeam(st, xf, keel_front + Vector3(0, -0.12, -0.16), keel_back + Vector3(0, -0.07, 0), 0.23, 0.20, dark)
	var tail_x := hw
	for side: float in [-1.0, 1.0]:
		var eave_x := side * (hw + 0.33)
		var tip := Vector3(eave_x, tip_y, -0.5)
		var rear := Vector3(eave_x, tip_y - pitch * (length + 0.5), length)
		var seam := 0.022 / absf(eave_x)
		_metro_panel(st, xf, [keel_front.lerp(tip, seam), tip, rear, keel_back.lerp(rear, seam)], Vector3.DOWN * 0.06,
				colour.lightened(0.17 if side > 0.0 else 0.07), Models.HERO)
		_xbeam(st, xf, tip, rear, 0.10, 0.09, zinc)
		_xbeam(st, xf, keel_front, tip, 0.11, 0.09, zinc)
		_xbeam(st, xf, keel_back, rear, 0.10, 0.09, zinc)
		for t: float in [0.32, 0.66]:
			var under := Vector3.DOWN * 0.09
			_xbeam(st, xf, keel_front.lerp(keel_back, t) + under, tip.lerp(rear, t) + under, 0.09, 0.08, zinc)
		_metro_mouth_truss(st, xf, keel_front, tip, zinc)

		# The foot line stays in the plane of the wall as the kerb rises towards the tail.
		var top_front := tip + Vector3.DOWN * 0.07
		var top_back := rear + Vector3.DOWN * 0.07
		var lean := 0.30 / (top_front.y - 0.5 * pitch - 0.4)
		var low_front := Vector3(side * (hw + 0.03), 0.4, 0)
		var low_back := Vector3(eave_x - side * lean * (top_back.y - 1.30), 1.30, length)
		_metro_side_glass(st, xf, top_front, top_back, low_front, low_back, side, colour)
		var inside := Vector3(-side * 0.04, 0, 0)
		var kerb_end := low_back + Vector3.FORWARD * 0.025
		_metro_panel(st, xf, [low_front + inside, kerb_end + inside,
				Vector3(kerb_end.x, 0.025, kerb_end.z) + inside, Vector3(low_front.x, 0.025, 0) + inside],
				Vector3(side * 0.22, 0, 0), concrete.darkened(0.09))
		tail_x = absf(low_back.x) + 0.18
		_metro_lathe(st, xf, Vector3(low_front.x, 0, 0.04), [Vector2(0, 0.32), Vector2(0.39, 0.20)],
				6, Color("#292d2d"))

	# A closed ramp, with its lower edge meeting the pavement beyond the glass.
	var a := Vector3(-tail_x, 0, length)
	var b := Vector3(tail_x, 0, length)
	var c := a + Vector3(0, 0, METRO_WEDGE)
	var d := b + Vector3(0, 0, METRO_WEDGE)
	var high_a := a + Vector3.UP * 1.30
	var high_b := b + Vector3.UP * 1.30
	_metro_quad(st, xf, high_a, high_b, d, c, Vector3(0, METRO_WEDGE, 1.30).normalized(), concrete)
	_metro_quad(st, xf, a, b, high_b, high_a, Vector3.FORWARD, concrete.darkened(0.13))
	_metro_quad(st, xf, a, b, d, c, Vector3.DOWN, concrete)
	tri(st, xf * a, xf * high_a, xf * c, xf.basis * Vector3.LEFT, concrete.darkened(0.09))
	tri(st, xf * b, xf * high_b, xf * d, xf.basis * Vector3.RIGHT, concrete.darkened(0.09))
	_metro_stairwell(st, xf, hw, length)
	var sign_at := keel_front + Vector3(0, -0.15, -0.37)
	_xbeam(st, xf, sign_at + Vector3(0, 0.42, 0.027), keel_front + Vector3(0, -0.12, 0.08), 0.08, 0.07, dark)
	_metro_roundel(st, xf, sign_at, 0.55, [-1.0, 1.0], 12)


## Angle each crossing just below the fold. Shared mitres keep the four steel links closed.
static func _metro_mouth_truss(st: SurfaceTool, xf: Transform3D, keel: Vector3, tip: Vector3, steel: Color) -> void:
	var joints: Array[Vector3] = []
	for i in 5:
		var joint := keel.lerp(tip, i * 0.25) + Vector3(0, -0.11, 0.13)
		if i % 2 == 1:
			joint.y -= 0.68
		joints.append(joint)
	var rings: Array[PackedVector3Array] = []
	var depth := Vector3.BACK * 0.045
	for i in joints.size():
		var a := (joints[maxi(1, i)] - joints[maxi(0, i - 1)]).normalized()
		var b := (joints[mini(i + 1, 4)] - joints[mini(i, 3)]).normalized()
		var na := a.cross(Vector3.BACK).normalized()
		var nb := b.cross(Vector3.BACK).normalized()
		var bisector := (na + nb).normalized()
		var width := bisector * (0.045 / bisector.dot(na))
		var joint := joints[i]
		rings.append(PackedVector3Array([joint + width + depth, joint - width + depth,
				joint - width - depth, joint + width - depth]))
	for i in rings.size() - 1:
		for k in 4:
			var j := (k + 1) % 4
			var a := rings[i][k]
			var b := rings[i][j]
			var c := rings[i + 1][j]
			var d := rings[i + 1][k]
			_metro_quad(st, xf, a, b, c, d, (c - a).cross(b - a).normalized(), steel)
	for i in [0, 4]:
		var ring := rings[i]
		var normal := (ring[1] - ring[0]).cross(ring[2] - ring[0]).normalized()
		_metro_quad(st, xf, ring[0], ring[1], ring[2], ring[3], normal if i == 0 else -normal, steel)


## Coloured glazing and its light joints tile the same plane, with a second skin and edge
## returns. The bright seams share edges with the panes so there is no overlay to flicker.
static func _metro_side_glass(st: SurfaceTool, xf: Transform3D, t0: Vector3, t1: Vector3,
		b0: Vector3, b1: Vector3, side: float, glass: Color) -> void:
	var outside := (b1 - b0).cross(t0 - b0).normalized() * -side
	var depth := -outside * 0.044
	var joint := glass.lerp(Color("#c9d4d0"), 0.58)
	var x: Array[float] = [0.0]
	var seam := 0.033 / b0.distance_to(b1)
	for i in range(1, 4):
		x.append_array([i * 0.25 - seam, i * 0.25 + seam])
	x.append(1.0)
	for face in 2:
		var offset := depth * face
		var normal := outside if face == 0 else -outside
		for row in 2:
			var lo := 0.0 if row == 0 else 0.514
			var hi := 0.486 if row == 0 else 1.0
			for i in x.size() - 1:
				var low := b0.lerp(t0, lo).lerp(b1.lerp(t1, lo), x[i])
				var high := b0.lerp(t0, hi).lerp(b1.lerp(t1, hi), x[i])
				var next_low := b0.lerp(t0, lo).lerp(b1.lerp(t1, lo), x[i + 1])
				var next_high := b0.lerp(t0, hi).lerp(b1.lerp(t1, hi), x[i + 1])
				var tint := glass.lerp(Color("#263838"), 0.22) if row == 0 else glass.lightened(0.08)
				tint = joint if i % 2 == 1 else tint.lightened(0.032 * ((i / 2 + row) % 3))
				_metro_quad(st, xf, low + offset, next_low + offset, next_high + offset,
						high + offset, normal, tint, FIXED if i % 2 == 1 else Models.HERO)
		_metro_quad(st, xf, b0.lerp(t0, 0.486) + offset, b1.lerp(t1, 0.486) + offset,
				b1.lerp(t1, 0.514) + offset, b0.lerp(t0, 0.514) + offset, normal, joint)
	var rim: Array[Vector3] = [b0, b1, t1, t0]
	var middle := (b0 + b1 + t0 + t1) * 0.25
	for i in 4:
		var a := rim[i]
		var b := rim[(i + 1) % 4]
		var normal := (b - a).cross(depth).normalized()
		if normal.dot((a + b) * 0.5 - middle) < 0.0:
			normal = -normal
		_metro_quad(st, xf, a, b, b + depth, a + depth, normal, joint)


## The pavement is not cut, so the way down is drawn: treads and risers lie level with it and darken
## into a black landing, while the escalators' rubber rails sink from waist height to the ground.
static func _metro_stairwell(st: SurfaceTool, xf: Transform3D, hw: float, length: float) -> void:
	var w := hw * 0.94
	var black := Color("#0d0f12")
	var far_z := length - 0.03
	var stairs := 7
	var run := minf(0.52, length * 0.085)
	var z := 0.06
	for i in stairs:
		var t := float(i) / stairs
		var depth := run * (1.0 - 0.45 * t)
		var mid := z + depth * 0.62
		for strip: Array in [[z, mid, Color("#9a9c98").lerp(black, t)], [mid, z + depth, Color("#3c4042").lerp(black, t)]]:
			_metro_quad(st, xf, Vector3(-w, 0.03, strip[0]), Vector3(w, 0.03, strip[0]),
					Vector3(w, 0.03, strip[1]), Vector3(-w, 0.03, strip[1]), Vector3.UP, strip[2])
		z += depth
	_metro_quad(st, xf, Vector3(-w, 0.03, z), Vector3(w, 0.03, z),
			Vector3(w, 0.03, far_z), Vector3(-w, 0.03, far_z), Vector3.UP, black)
	# The foot of the wedge behind it is the dark mouth of the passage.
	_metro_quad(st, xf, Vector3(-w, 0.03, far_z), Vector3(w, 0.03, far_z),
			Vector3(w, 1.26, far_z), Vector3(-w, 1.26, far_z), Vector3.FORWARD, black)
	var rail_end := z + 0.5
	for side: float in [-1.0, 1.0]:
		for at: float in [0.40, 0.86]:
			var x := side * hw * at
			_metro_panel(st, xf, [Vector3(x, 0.03, 0.10), Vector3(x, 0.86, 0.34),
					Vector3(x, 0.86, 0.70), Vector3(x, 0.04, rail_end)], Vector3(side * 0.12, 0, 0), Color("#23272b"))


## Warsaw's glass street lift over any mapped outline: `centre` is the outline's middle on the ground,
## `facing` the way its door looks (x, z), `size` its width, depth and height. The glass takes the
## station's colour and glows softly in `Models.material()`; with `lit` false every face is a plain
## fixed one, for a mesh drawn by another shader (the sectors' building mesh). At most 180 triangles.
static func add_metro_lift(st: SurfaceTool, centre: Vector3, facing: Vector2, size := METRO_LIFT,
		glass := METRO_LIFT_GLASS, lit := true) -> void:
	var out := facing.normalized()
	var yaw := atan2(-out.x, -out.y)
	_metro_lift(st, Transform3D(Basis(Vector3.UP, yaw), centre + Vector3(out.x, 0, out.y) * size.y * 0.5), size, glass, lit)


## The lift opens on its -z face. The offset lime sheets rise independently above the steel
## roof and leave its darker upright core visible around the sliding doors.
static func _metro_lift(st: SurfaceTool, xf: Transform3D, size: Vector3, glass: Color, lit := true) -> void:
	var w := size.x
	var z := size.y
	var h := size.z
	var part := Models.HERO if lit else FIXED
	var door := minf(0.575, w * 0.5 - 0.45)  # half the doorway
	var metal := Color("#3e4544")
	_xbox(st, xf, Vector3(0, 0.125, z * 0.5), Vector3(w - 0.15, 0.25, z - 0.10), Color("#898683"))
	_xbox(st, xf, Vector3(0, h * 0.5, z * 0.5), Vector3(w - 0.40, h - 0.54, z - 0.46), glass.darkened(0.65))
	_xbox(st, xf, Vector3(0, h - 0.30, z * 0.5), Vector3(w - 0.38, 0.10, z - 0.41), metal)
	for side: float in [-1.0, 1.0]:
		var top := h if side > 0.0 else h - 0.09
		var x := side * (w * 0.5 - 0.03)
		# A bright sheet, and behind its middle the dark shaft, as the glass shows it in the street.
		var tone := glass if side > 0.0 else glass.darkened(0.10)
		_metro_panel(st, xf, [Vector3(x - side * 0.03, 0.18, 0.125), Vector3(x - side * 0.03, 0.18, z - 0.125),
				Vector3(x - side * 0.03, top, z - 0.125), Vector3(x - side * 0.03, top, 0.125)],
				Vector3(side * 0.06, 0, 0), tone, part)
		_metro_shaft(st, xf, Vector3(x + side * 0.045, 0, z * 0.5), Vector3.BACK * (z * 0.5 - 0.50), h, Vector3(side, 0, 0), glass, part)
		_xbox(st, xf, Vector3(side * (w * 0.5 - 0.18), (top + 0.32) * 0.5, 0.075),
				Vector3(0.27, top - 0.32, 0.05), glass.darkened(0.10))
		_xbox(st, xf, Vector3(side * (door + 0.065), (h - 0.02) * 0.5, 0.16), Vector3(0.14, h - 0.48, 0.13), metal)
		_xbox(st, xf, Vector3(side * door * 0.52, 1.26, 0.067),
				Vector3(door * 0.955, 2.08, 0.134), Color("#7c8180").darkened(0.07 if side > 0.0 else 0.0))
	_metro_panel(st, xf, [Vector3(0.055 - w * 0.5, 0.18, z - 0.06), Vector3(w * 0.5 - 0.055, 0.18, z - 0.06),
			Vector3(w * 0.5 - 0.055, h - 0.05, z - 0.06), Vector3(0.055 - w * 0.5, h - 0.05, z - 0.06)],
			Vector3.BACK * 0.06, glass.darkened(0.05), part)
	_metro_shaft(st, xf, Vector3(0, 0, z + 0.015), Vector3.RIGHT * (w * 0.5 - 0.35), h, Vector3.BACK, glass, part)
	_xbox(st, xf, Vector3(0, 2.42, 0.095), Vector3(door * 2.07, 0.18, 0.16), Color("#e3e7d0"), LIT_WINDOW if lit else FIXED)


## The lift's shaft through one sheet of glass: four dark panes, `half` either side of `at`, over a
## steel plinth.
static func _metro_shaft(st: SurfaceTool, xf: Transform3D, at: Vector3, half: Vector3, h: float, normal: Vector3,
		glass: Color, part: float) -> void:
	var gap := half.normalized() * 0.035
	for row: Array in [[0.42, h * 0.5 - 0.035], [h * 0.5 + 0.035, h - 0.42]]:
		for side: float in [-1.0, 1.0]:
			var low := at + Vector3.UP * float(row[0])
			var high := at + Vector3.UP * float(row[1])
			_metro_quad(st, xf, low + gap * side, low + half * side, high + half * side, high + gap * side, normal,
					glass.darkened(0.62 if side > 0.0 else 0.54), part)
	var foot := at + Vector3.UP * 0.02
	_metro_quad(st, xf, foot - half * 1.2, foot + half * 1.2, foot + half * 1.2 + Vector3.UP * 0.3, foot - half * 1.2 + Vector3.UP * 0.3,
			normal, Color("#8c8e8a"))


## A closed metro panel takes its thickness along `depth`, including the faces seen from below.
static func _metro_panel(st: SurfaceTool, xf: Transform3D, face: Array[Vector3], depth: Vector3,
		colour: Color, part := FIXED) -> void:
	var n := (face[1] - face[0]).cross(face[2] - face[0]).normalized()
	var hand := 1.0 if n.dot(depth) < 0.0 else -1.0
	n *= hand
	_metro_quad(st, xf, face[0], face[1], face[2], face[3], n, colour, part)
	_metro_quad(st, xf, face[0] + depth, face[1] + depth, face[2] + depth, face[3] + depth, -n, colour, part)
	for i in 4:
		var a := face[i]
		var b := face[(i + 1) % 4]
		_metro_quad(st, xf, a, b, b + depth, a + depth, depth.cross(b - a).normalized() * hand, colour, part)


## How much of its own colour a station's glass gives off (actor.gdshader's part 8): enough to read
## as lit from inside at night, below the roundel and the street lamps.
const METRO_GLASS_GLOW := 0.3


## A quad of a metro piece; the glass (Models.HERO) keeps the station's tint at night.
static func _metro_quad(st: SurfaceTool, xf: Transform3D, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		normal: Vector3, colour: Color, part := FIXED) -> void:
	var n := (xf.basis * normal).normalized()
	var gain := METRO_GLASS_GLOW if part == Models.HERO else 0.0
	tri(st, xf * a, xf * b, xf * c, n, colour, part, gain)
	tri(st, xf * a, xf * c, xf * d, n, colour, part, gain)


## Low-sided turned stock for footings and bollards. The profile is (height, radius).
static func _metro_lathe(st: SurfaceTool, xf: Transform3D, at: Vector3, profile: Array[Vector2],
		sides: int, colour: Color, pinched := false) -> void:
	for i in sides:
		var a := Vector3(cos(i * TAU / sides), 0, sin(i * TAU / sides))
		var b := Vector3(cos((i + 1) * TAU / sides), 0, sin((i + 1) * TAU / sides))
		for k in profile.size() - 1:
			var low := profile[k]
			var high := profile[k + 1]
			var p := at + a * low.y + Vector3.UP * low.x
			var q := at + b * low.y + Vector3.UP * low.x
			var r := at + b * high.y + Vector3.UP * high.x
			var t := at + a * high.y + Vector3.UP * high.x
			if pinched:
				# The six-sided ends join to a four-point waist, keeping the silhouette under 30 triangles.
				var waist_a := Vector3(0, 0, signf(a.z)) if i % 3 != 0 else a
				var waist_b := Vector3(0, 0, signf(b.z)) if (i + 1) % 3 != 0 else b
				if k == 0:
					r = at + waist_b * high.y + Vector3.UP * high.x
					t = at + waist_a * high.y + Vector3.UP * high.x
				else:
					p = at + waist_a * low.y + Vector3.UP * low.x
					q = at + waist_b * low.y + Vector3.UP * low.x
			if not p.is_equal_approx(q):
				tri(st, xf * p, xf * q, xf * r, xf.basis * (r - p).cross(q - p).normalized(), colour)
			if not r.is_equal_approx(t):
				tri(st, xf * p, xf * r, xf * t, xf.basis * (t - p).cross(r - p).normalized(), colour)
		if i > 0 and i < sides - 1:
			var low := profile[0]
			var high := profile[-1]
			var base := at + Vector3.UP * low.x
			var top := at + Vector3.UP * high.x
			tri(st, xf * (base + Vector3.RIGHT * low.y), xf * (base + a * low.y),
					xf * (base + b * low.y), xf.basis * Vector3.DOWN, colour)
			tri(st, xf * (top + Vector3.RIGHT * high.y), xf * (top + a * high.y),
					xf * (top + b * high.y), xf.basis * Vector3.UP, colour)


## Centrum Nauki Kopernik's entrance on the upper boulevard by the Syrenka (F's photo, 2026-11-21,
## and Street View of 2017; local frame as add_metro_entrance's, open front -z, down towards +z):
## a wide open pit of black granite, a stair with steel handrails on the +x side (towards the
## statue) and one escalator with a tall curled stainless balustrade on the -x side, the far end
## running in under a slab, a glass rail in green steel round it; on the -x side the lift's tall
## block of pale granite tiles (over OSM's elevator housing) with a rounded front, a vent grille
## and a glass fin, and on the +x side the roundel on its leaning pole beside a timber pillar.
static func _metro_escalator_pit(st: SurfaceTool, xf: Transform3D) -> void:
	var black := Color("#24262a")
	var steel := Color("#c3c8cd")
	var dark := Color("#1d1f24")
	var green := Color("#43574c")
	var glass := Color("#b6d6d8")
	var pale := Color("#c8c9c6")
	var pale_lo := Color("#aeb0ad")
	var hw := 2.6
	var z0 := -2.6
	var z1 := 6.0
	var zc := (z0 + z1) * 0.5
	var zl := z1 - z0
	# The well (Street View, 2017): a wide stair on the +x side (towards the statue) with steel
	# handrails at both walls and down its middle, one escalator on the -x side; the far end runs
	# in under a slab level with the paving, the station's dark mouth beneath it.
	_xbox(st, xf, Vector3(0, 0.02, zc), Vector3(hw * 2.0, 0.03, zl), dark)
	for i in 17:
		var k := float(i) / 16.0
		var zz := z0 + 0.25 + i * 0.44
		_xbox(st, xf, Vector3(1.0, 0.04, zz), Vector3(3.2, 0.02, 0.22), Color("#8d9095").lerp(Color("#2a2c31"), k))
		_xbox(st, xf, Vector3(-1.7, 0.045, zz), Vector3(1.1, 0.02, 0.16), Color("#9ea3a8").lerp(Color("#34373c"), k))
	_xbox(st, xf, Vector3(0, 0.12, z1 - 1.0), Vector3(hw * 2.0, 0.24, 2.2), Color("#3a3d42"))
	_xbox(st, xf, Vector3(0.0, 0.03, z1 - 2.15), Vector3(hw * 2.0 - 0.4, 0.04, 0.12), Color("#e3b23c"))
	for x in [hw - 0.12, 1.0, -0.6]:
		for z in [z0 + 0.4, zc - 0.6, z1 - 2.4]:
			_xbox(st, xf, Vector3(x, 0.45, z), Vector3(0.05, 0.9, 0.05), steel)
		_xbox(st, xf, Vector3(x, 0.92, zc - 1.0), Vector3(0.06, 0.05, zl - 3.0), steel)
		_xbox(st, xf, Vector3(x, 0.62, zc - 1.0), Vector3(0.05, 0.04, zl - 3.0), steel)
	# The escalator's stainless balustrade: a tall rounded rail on a black granite plinth, curling
	# down to the paving at the mouth; the pit's own walls are black granite with a flush coping.
	for x in [-hw + 0.15, -0.75]:
		_xbox(st, xf, Vector3(x, 0.45, zc), Vector3(0.28, 0.9, zl - 2.2), black)
		_xbox(st, xf, Vector3(x, 1.0, zc), Vector3(0.2, 0.2, zl - 2.2), steel)
		var curl: Array[Vector3] = []
		for j in 5:
			var a := PI * 0.5 * float(j) / 4.0
			curl.append(Vector3(x, 0.1 + 0.9 * cos(a), z0 + 1.1 - 0.9 * sin(a)))
		for j in 4:
			_xbeam(st, xf, curl[j], curl[j + 1], 0.2, 0.2, steel)
	for x in [-hw - 0.15, hw + 0.15]:
		_xbox(st, xf, Vector3(x, 0.02, zc), Vector3(0.3, 0.05, zl), black)
	# The glass rail round the far end and down both sides, in green steel.
	for seg: Array in [[Vector3(-hw - 0.15, 0, z0 + 2.2), Vector3(-hw - 0.15, 0, z1)],
			[Vector3(hw + 0.15, 0, z0 + 2.2), Vector3(hw + 0.15, 0, z1)],
			[Vector3(-hw - 0.15, 0, z1 + 0.1), Vector3(hw + 0.15, 0, z1 + 0.1)]]:
		var a: Vector3 = seg[0]
		var b: Vector3 = seg[1]
		_xbeam(st, xf, a + Vector3(0, 0.55, 0), b + Vector3(0, 0.55, 0), 0.04, 1.0, glass, LIT_WINDOW)
		_xbeam(st, xf, a + Vector3(0, 1.08, 0), b + Vector3(0, 1.08, 0), 0.08, 0.06, green)
		var n := maxi(2, int(a.distance_to(b) / 1.6) + 1)
		for i in n:
			var q := a.lerp(b, float(i) / float(n - 1))
			_xbox(st, xf, q + Vector3(0, 0.55, 0), Vector3(0.08, 1.1, 0.08), green)
	# The lift's tall block beside the pit (OSM's elevator housing, 6.4 x 3.8 m, 7 m off the stair's
	# line): pale granite tiles in courses, the front end rounded by two chamfers, a vent grille high
	# on the side facing the pit, and a glass fin on steel arms standing out at its far end.
	var sx := -7.0
	_xbox(st, xf, Vector3(sx, 3.5, 3.2), Vector3(3.8, 7.0, 6.0), pale)
	_xbox(st, xf, Vector3(sx, 3.45, -0.05), Vector3(3.0, 6.9, 0.5), pale_lo)
	_xbox(st, xf, Vector3(sx, 3.4, -0.4), Vector3(1.8, 6.8, 0.3), pale_lo)
	for y in [1.0, 2.0, 3.0, 4.0, 5.0, 6.0]:
		_xbox(st, xf, Vector3(sx, y, 3.2), Vector3(3.84, 0.03, 6.04), pale_lo)
	_xbox(st, xf, Vector3(sx + 1.92, 5.8, 1.6), Vector3(0.04, 0.6, 0.9), dark)
	_xbox(st, xf, Vector3(sx + 2.4, 2.2, 5.8), Vector3(0.9, 3.4, 0.05), glass, LIT_WINDOW)
	for y in [1.1, 2.2, 3.3]:
		_xbox(st, xf, Vector3(sx + 2.1, y, 5.78), Vector3(0.6, 0.06, 0.06), steel)
	# On the left: the timber pillar and the roundel on its leaning steel pole.
	var pole := Vector3(hw + 0.9, 0, -2.2)
	_xbox(st, xf, pole + Vector3(-0.55, 1.9, 0.1), Vector3(0.24, 3.8, 0.24), Color("#7a4a2c"))
	_xbeam(st, xf, pole, pole + Vector3(-0.2, 3.6, 0), 0.1, 0.1, steel)
	_xbeam(st, xf, pole + Vector3(0, 0.9, 0), pole + Vector3(0.4, 2.4, 0), 0.07, 0.07, steel)
	var sign := pole + Vector3(-0.2, 3.6, 0)
	var ring: Array[Vector3] = []
	for i in 9:
		var a := TAU * float(i) / 8.0
		ring.append(sign + Vector3(0.55 * cos(a), 0.55 * sin(a), 0))
	for i in 8:
		_xbeam(st, xf, ring[i], ring[i + 1], 0.12, 0.06, Color("#cfd3d6"))
	_xbox(st, xf, sign, Vector3(0.78, 0.78, 0.06), Color("#f2c418"), LIT_SIGN)
	_xbox(st, xf, sign + Vector3(0, 0, -0.035), Vector3(0.56, 0.56, 0.02), Color("#d22b22"), LIT_SIGN)
	_metro_m(st, xf, sign, 0.07, [-1.0, 1.0], 0.09)


## The M post at the front right of an entrance: a 3.4 m pole, a 0.9 m red square, the M on both faces.
static func _metro_post(st: SurfaceTool, xf: Transform3D, steel: Color) -> void:
	var post := Vector3(1.7, 0, -2.4)
	_xbox(st, xf, post + Vector3(0, 1.7, 0), Vector3(0.1, 3.4, 0.1), steel)
	_xbox(st, xf, post + Vector3(0, 3.3, 0), Vector3(0.9, 0.9, 0.08), Color("#c8171f"), LIT_SIGN)
	_metro_m(st, xf, post + Vector3(0, 3.3, 0), 0.095, [-1.0, 1.0], 0.08)


## Metro Ratusz-Arsenał's entrances (F's photos, 2026-11-07), local frame as add_metro_entrance's
## (open front -z, the stairs down towards +z; the treads and the handrail are already drawn):
##  - "pavilion": the glass escalator pavilion by the tram stop: a 9.6 m glass box on a pale stone
##    base, steel mullions every 1.2 m, a sloped glass lean-to roof on steel rafters, the glazing lit at
##    night,  the escalator's dark band and rails down the middle, stone cheek walls at the open
##    mouth, three white globe lamps on posts along its side and the roundel on a pole;
##  - "stone": an M1 entrance: a low stone rim (0.44 m) round the stairs with shrub beds (no lift towers: F, 2026-12-17, one stood on the tram track), and a white cantilevered canopy over the mouth with the yellow roundel (F, 2026-12-17:
##    "low fence and bushes", no tall grey walls);
##  - "stone_steps": an open stairwell in a low stone rim with shrub beds, a stone pylon at
##    the front corner carrying a station plan and the roundel on its pole.
## These forms carry no red M post (the roundel is their sign). Stays in the sector's one mesh.
## 250-700 triangles.
static func _metro_ratusz(st: SurfaceTool, xf: Transform3D, form: String) -> void:
	var stone := Color("#bfb39c")
	var stone_dark := Color("#a49884")
	var steel := Color("#8e949a")
	var white := Color("#ecebe6")
	var glass := Color("#a9c6d4")
	match form:
		"pavilion":
			# The base: stone walls along both sides of the stairs, a step of stone at the mouth.
			for x: float in [-1.75, 1.75]:
				_xbox(st, xf, Vector3(x, 0.45, 2.2), Vector3(0.35, 0.9, 9.6), stone)
			_xbox(st, xf, Vector3(0, 0.45, 6.95), Vector3(3.85, 0.9, 0.3), stone)
			for x: float in [-1.2, 1.2]:
				_xbox(st, xf, Vector3(x, 0.5, -2.75), Vector3(0.5, 1.0, 0.5), stone_dark)
			# The glass box on the base: both sides and the back, lit at night, mullions every 1.2 m.
			for x: float in [-1.75, 1.75]:
				_xbox(st, xf, Vector3(x, 2.05, 2.2), Vector3(0.04, 2.3, 9.4), glass, LIT_WINDOW)
				for k in 9:
					_xbox(st, xf, Vector3(x * 1.01, 2.05, -2.6 + k * 1.2), Vector3(0.07, 2.3, 0.07), steel)
				_xbox(st, xf, Vector3(x * 1.01, 1.4, 2.2), Vector3(0.06, 0.06, 9.6), steel)
			_xbox(st, xf, Vector3(0, 2.05, 6.95), Vector3(3.5, 2.3, 0.04), glass, LIT_WINDOW)
			# The front's frame and the flat white roof over everything.
			_xbox(st, xf, Vector3(0, 3.05, -2.6), Vector3(3.6, 0.3, 0.1), steel)
			# The roof is a sloped glass lean-to on a steel frame (3D Tiles), low on the -x side.
			_xbeam(st, xf, Vector3(-1.95, 3.12, 2.2), Vector3(1.95, 3.58, 2.2), 10.2, 0.08, glass, LIT_WINDOW)
			for z: float in [-2.9, -0.5, 1.9, 4.3, 6.7]:
				_xbeam(st, xf, Vector3(-2.0, 3.1, z), Vector3(2.0, 3.6, z), 0.1, 0.1, steel)
			# The two long edge beams sit on the glass's own edges (low side -x, high side +x).
			_xbox(st, xf, Vector3(-1.95, 3.12, 2.2), Vector3(0.12, 0.12, 10.3), white)
			_xbox(st, xf, Vector3(1.95, 3.58, 2.2), Vector3(0.12, 0.12, 10.3), white)
			# The escalator: a dark band and two rails down the middle, under the treads' handrail.
			_xbox(st, xf, Vector3(0.55, 0.05, 1.0), Vector3(0.9, 0.04, 6.0), Color("#26282c"))
			for x: float in [0.1, 1.0]:
				_xbox(st, xf, Vector3(x, 0.95, 1.0), Vector3(0.08, 0.08, 6.0), Color("#1d1e21"))
			# The globe lamps along the open side (+x), the roundel's pole at the mouth.
			for z: float in [-1.5, 2.2, 5.9]:
				_xbox(st, xf, Vector3(2.6, 1.75, z), Vector3(0.12, 3.5, 0.12), steel)
				_xbox(st, xf, Vector3(2.6, 3.7, z), Vector3(0.4, 0.4, 0.4), Color("#f6f3e8"), LIT_SIGN)
			_xbox(st, xf, Vector3(-2.4, 1.7, -2.9), Vector3(0.1, 3.4, 0.1), steel)
			_metro_roundel(st, xf, Vector3(-2.4, 3.3, -2.9), 0.42, [-1.0, 1.0])
		"stone":
			# F 2026-12-17 (Andersa and Plac Bankowy, 3D Tiles + photo): the real M1 mouths are open
			# stairwells with a LOW rim and shrub beds beside them, a white canopy only where OSM maps one,
			# So: a short stone rim, hedge beds, the canopy. No lift tower: F 2026-12-17 had one removed (it stood on the tram track, the review found two on traffic lanes).
			_ratusz_low_well(st, xf, stone, stone_dark, steel)
			_xbox(st, xf, Vector3(0.0, 2.85, -1.0), Vector3(3.4, 0.45, 2.6), white)
			_xbox(st, xf, Vector3(0.0, 2.6, -1.0), Vector3(3.2, 0.04, 2.4), Color("#f2f0e6"), LIT_WINDOW)
			for x: float in [-1.5, 1.5]:
				_xbox(st, xf, Vector3(x, 1.4, -1.9), Vector3(0.12, 2.8, 0.12), steel)
			_metro_roundel(st, xf, Vector3(0.2, 2.85, -2.34), 0.3, [-1.0])
		_:
			# The stairwell between a low rim and shrub beds, the plan pylon and the roundel.
			_ratusz_low_well(st, xf, stone, stone_dark, steel)
			_xbox(st, xf, Vector3(1.9, 1.0, -2.6), Vector3(0.6, 2.0, 0.4), stone)
			_xbox(st, xf, Vector3(1.9, 1.2, -2.81), Vector3(0.44, 0.7, 0.02), Color("#e8e4d6"), LIT_WINDOW)
			_xbox(st, xf, Vector3(1.9, 2.9, -2.6), Vector3(0.1, 1.8, 0.1), steel)
			_metro_roundel(st, xf, Vector3(1.9, 3.5, -2.6), 0.4, [-1.0, 1.0])


## Metro Ratusz-Arsenał's open stairwell as the 3D Tiles show it: a LOW stone rim (0.45 m with a
## coping, not a wall), a thin steel rail inside, and dense clipped shrub beds (0.8 m, two greens)
## hugging both sides (none across the flight: the real flight runs on under the street), the front (-z) open to the pavement. Local frame as
## add_metro_entrance's. About 60 triangles.
static func _ratusz_low_well(st: SurfaceTool, xf: Transform3D, stone: Color, stone_dark: Color, steel: Color) -> void:
	for x: float in [-1.25, 1.25]:
		_xbox(st, xf, Vector3(x, 0.22, 0.0), Vector3(0.26, 0.44, 4.3), stone)
		_xbox(st, xf, Vector3(x, 0.47, 0.0), Vector3(0.34, 0.06, 4.4), stone_dark)
		_xbox(st, xf, Vector3(x * 0.9, 0.95, 0.0), Vector3(0.04, 0.04, 4.1), steel)
		for z: float in [-1.8, 0.0, 1.8]:
			_xbox(st, xf, Vector3(x * 0.9, 0.5, z), Vector3(0.04, 0.9, 0.04), steel)
	_xbox(st, xf, Vector3(0, 0.22, 2.1), Vector3(2.76, 0.44, 0.26), stone)
	_xbox(st, xf, Vector3(0, 0.47, 2.1), Vector3(2.86, 0.06, 0.34), stone_dark)
	var soil := Color("#4a4034")
	var greens := [Color("#2f5a2c"), Color("#3c6b33"), Color("#4a7d3a")]
	for sd: float in [-1.0, 1.0]:
		_xbox(st, xf, Vector3(sd * 2.15, 0.12, 0.2), Vector3(1.1, 0.24, 4.9), soil)
		for k in 5:
			_xbox(st, xf, Vector3(sd * 2.15, 0.55 + 0.1 * float(k % 2), -1.7 + float(k) * 1.0), Vector3(0.95, 0.65 + 0.12 * float(k % 2), 0.9), greens[(k + (1 if sd > 0.0 else 0)) % 3])


## Metro Świętokrzyska's glass entrances (F's photos, 2026-11-09): a one-sided steel-truss lean-to
## over a concrete stair box. A single big panel of perforated glass slopes up from a low edge
## (0.9 m, -x) to a tall vertical post (4.6 m, +x), so the mouth shows a right-triangle truss
## with a vertical post carrying the yellow roundel, white tube rafters and purlins over the
## panel, a gold perforated back gable, a white name band (M1 blue and M2 red squares) hung in
## the mouth, and concrete walls round the stairs. `green` is the older M1 glass: the same
## frame in olive-green glass (the aerial's green roofs at the Marszałkowska crossing), the
## default is the white perforated mesh. Local frame as add_metro_entrance's (open front -z).
## About 330 triangles.
static func _metro_tent(st: SurfaceTool, xf: Transform3D, green := false) -> void:
	var tube := Color("#e4e7e6")
	var glass := Color("#c9d6cf") if not green else Color("#8fae78")
	var gold := Color("#d9cd96")
	var concrete := Color("#a4a19a")
	var hx := 1.8
	var z0 := -2.35
	var z1 := 2.35
	var low := 0.9
	var tall := 4.6
	var basis := xf.basis.orthonormalized()
	# The concrete box: a low wall on the low side and at the back, a taller wall under the post.
	_xbox(st, xf, Vector3(-hx, low * 0.5, 0.0), Vector3(0.3, low, z1 - z0 + 0.3), concrete)
	_xbox(st, xf, Vector3(0, low * 0.5, z1), Vector3(2 * hx + 0.3, low, 0.3), concrete)
	_xbox(st, xf, Vector3(hx, 0.75, 0.0), Vector3(0.3, 1.5, z1 - z0 + 0.3), concrete)
	# The sloped panel, both faces (the camera sees through it), and the gold back gable.
	var a := xf * Vector3(-hx, low, z0)
	var b := xf * Vector3(-hx, low, z1)
	var c := xf * Vector3(hx, tall, z1)
	var d := xf * Vector3(hx, tall, z0)
	var n := basis * Vector3(-(tall - low), 2.0 * hx, 0.0).normalized()
	for s: float in [1.0, -1.0]:
		tri(st, a, b, c, n * s, glass, LIT_WINDOW)
		tri(st, a, c, d, n * s, glass, LIT_WINDOW)
		tri(st, xf * Vector3(-hx, low, z1), xf * Vector3(hx, low, z1), xf * Vector3(hx, tall, z1),
				basis * Vector3(0, 0, s), gold, LIT_WINDOW)
	# The frame: the front and back trusses (hypotenuse, post, a W of braces), the rafters
	# up the slope every 1.2 m and the purlins across it.
	for z: float in [z0, z1]:
		_xbeam(st, xf, Vector3(-hx, low, z), Vector3(hx, tall, z), 0.14, 0.14, tube)
		_xbeam(st, xf, Vector3(hx, 1.5, z), Vector3(hx, tall, z), 0.18, 0.18, tube)
		var m0 := Vector3(-hx, low, z).lerp(Vector3(hx, tall, z), 0.33)
		var m1 := Vector3(-hx, low, z).lerp(Vector3(hx, tall, z), 0.66)
		_xbeam(st, xf, Vector3(hx * 0.45, 1.5, z), m1, 0.07, 0.07, tube)
		_xbeam(st, xf, Vector3(-hx * 0.1, 1.5, z), m0, 0.07, 0.07, tube)
		_xbeam(st, xf, Vector3(-hx, low, z), Vector3(hx, 1.5, z), 0.08, 0.08, tube)
	for k in 5:
		var z := lerpf(z0, z1, float(k) / 4.0)
		_xbeam(st, xf, Vector3(-hx, low, z), Vector3(hx, tall, z), 0.1, 0.1, tube)
	for k: float in [0.25, 0.5, 0.75]:
		var p := Vector3(-hx, low, 0.0).lerp(Vector3(hx, tall, 0.0), k)
		_xbeam(st, xf, p + Vector3(0, 0, z0), p + Vector3(0, 0, z1), 0.07, 0.07, tube)
	# The name band hung in the mouth (white, lit; M1 blue and M2 red squares, a blue name rule).
	_xbox(st, xf, Vector3(0.6, 1.9, z0 - 0.02), Vector3(2.0, 0.4, 0.08), Color("#f2f6f8"), LIT_SIGN)
	_xbox(st, xf, Vector3(-0.2, 1.9, z0 - 0.07), Vector3(0.24, 0.24, 0.03), Color("#2a6fc4"), LIT_SIGN)
	_xbox(st, xf, Vector3(0.1, 1.9, z0 - 0.07), Vector3(0.24, 0.24, 0.03), Color("#d3202a"), LIT_SIGN)
	_xbox(st, xf, Vector3(0.85, 1.9, z0 - 0.07), Vector3(1.0, 0.08, 0.03), Color("#2a5ea8"), LIT_SIGN)
	# The roundel high on the post: a yellow octagon (0.95 m) with the red M.
	_metro_roundel(st, xf, Vector3(1.4, 3.85, z0 - 0.14), 0.48, [-1.0])


## The station roundel faces ±z, with a red pixel M on the named faces. The butterfly uses
## a 12-sided disc with a closed rim. Older stations retain their octagonal plates.
static func _metro_roundel(st: SurfaceTool, xf: Transform3D, rc: Vector3, r: float, sides: Array, ring := 8) -> void:
	var basis := xf.basis.orthonormalized()
	var yellow := Color("#f6c813")
	for i in ring:
		var a0 := TAU * (i + 0.5) / ring
		var a1 := TAU * (i + 1.5) / ring
		var a := rc + Vector3(r * cos(a0), r * sin(a0), 0)
		var b := rc + Vector3(r * cos(a1), r * sin(a1), 0)
		for s: float in [-1.0, 1.0]:
			var face := Vector3(0, 0, 0.04 * s)
			tri(st, xf * (rc + face), xf * (a + face), xf * (b + face), basis * Vector3(0, 0, s), yellow, LIT_SIGN)
		if ring > 8:
			var edge := Vector3(0, 0, 0.04)
			_metro_quad(st, xf, a - edge, b - edge, b + edge, a + edge,
					((a + b) * 0.5 - rc).normalized(), yellow.darkened(0.18), LIT_SIGN)
	if ring <= 8:
		_metro_m(st, xf, rc, 0.07 * r / 0.48, sides, 0.08, Color("#d3202a"))
		return
	# The street canopies' disc is read from a moving car: a bold M of four strokes.
	for s: float in sides:
		var at := func(x: float, y: float) -> Vector3: return rc + Vector3(x * r, y * r, 0.055 * s)
		for stroke: Array in [[-0.62, -0.38, -0.62, -0.38], [0.38, 0.62, 0.38, 0.62], [-0.62, -0.34, -0.14, 0.14],
				[0.34, 0.62, -0.14, 0.14]]:
			var low := -0.5 if stroke[0] == stroke[2] else -0.22
			_metro_quad(st, xf, at.call(stroke[0], 0.5), at.call(stroke[1], 0.5), at.call(stroke[3], low),
					at.call(stroke[2], low), Vector3(0, 0, s), Color("#d3202a"), LIT_SIGN)


## Metro Rondo Daszyński's M2 entrances (F's photos, 2026-11-06): two wings of red glass on a
## steel frame folding up from a keel over the escalators, so the mouth reads as a wide M: the
## outer tips stand 5.6 m high and lean out past the opening, the keel runs from 2.6 m at the mouth
## down into the ground behind it; tube edges and two ribs a wing, both faces glazed (lit at
## night), dark red side walls to the opening, and the yellow roundel with the red M on the keel's
## front. Local frame as add_metro_entrance's (open front -z). ~250 triangles.
static func _metro_wings(st: SurfaceTool, xf: Transform3D) -> void:
	var red := Color("#d02634")
	var tube := Color("#9a9ea3")
	var wall := Color("#5a1d22")
	var basis := xf.basis.orthonormalized()
	var z0 := -2.3
	var z1 := 2.3
	# The opening's low side walls (the escalators' balustrades): dark red panels.
	for x in [-1.25, 1.25]:
		_xbox(st, xf, Vector3(x, 0.5, 0.0), Vector3(0.22, 1.0, z1 - z0), wall)
	var keel0 := Vector3(0, 2.6, z0)
	var keel1 := Vector3(0, 0.4, z1 + 0.6)
	for side: float in [-1.0, 1.0]:
		var tip := Vector3(side * 3.3, 5.6, z0 - 0.5)
		var foot := Vector3(side * 2.4, 0.5, z1)
		var n := basis * Vector3(side * 0.6, -0.8, 0.0).normalized()
		for s: float in [1.0, -1.0]:
			tri(st, xf * keel0, xf * tip, xf * foot, n * s, red, LIT_SIGN)
			tri(st, xf * keel0, xf * foot, xf * keel1, n * s, red, LIT_SIGN)
		_xbeam(st, xf, keel0, tip, 0.14, 0.14, tube)
		_xbeam(st, xf, tip, foot, 0.12, 0.12, tube)
		_xbeam(st, xf, foot, keel1, 0.12, 0.12, tube)
		for k: float in [0.35, 0.7]:
			_xbeam(st, xf, keel0.lerp(keel1, k), tip.lerp(foot, k), 0.08, 0.08, tube)
		# a strut from the side wall up to the wing
		_xbeam(st, xf, Vector3(side * 1.25, 1.0, z0 + 0.6), keel0.lerp(tip, 0.55), 0.1, 0.1, tube)
	_xbeam(st, xf, keel0, keel1, 0.22, 0.3, Color("#3a3d42"))
	# The roundel on the keel's front: a yellow octagon (0.9 m) with the red M.
	var rc := keel0 + Vector3(0, 0.6, -0.2)
	for i in 8:
		var a0 := TAU * (i + 0.5) / 8
		var a1 := TAU * (i + 1.5) / 8
		for s: float in [-1.0, 1.0]:
			tri(st, xf * (rc + Vector3(0, 0, 0.04 * s)), xf * (rc + Vector3(0.45 * cos(a0), 0.45 * sin(a0), 0.04 * s)),
					xf * (rc + Vector3(0.45 * cos(a1), 0.45 * sin(a1), 0.04 * s)), basis * Vector3(0, 0, s), Color("#f6c813"), LIT_SIGN)
	_metro_m(st, xf, rc, 0.065, [-1.0], 0.08, Color("#d3202a"))


## One glass pane (a quad, both faces) between four points of an entrance's local frame.
static func _xpane(st: SurfaceTool, xf: Transform3D, a: Vector3, b: Vector3, c: Vector3, d: Vector3, colour: Color, part := FIXED) -> void:
	var wa := xf * a
	var wb := xf * b
	var wc := xf * c
	var wd := xf * d
	var n := (wb - wa).cross(wc - wa).normalized()
	for s: float in [1.0, -1.0]:
		tri(st, wa, wb, wc, n * s, colour, part)
		tri(st, wa, wc, wd, n * s, colour, part)


## Dworzec Gdański, open towards -z. The glass above the opening leans back into
## the single pitch. Leave sightlines below the side reflections and through the
## two lamp slots in the roof, since the shared actor material is opaque.
static func _metro_wedge(st: SurfaceTool, xf: Transform3D) -> void:
	var steel := Color("#414d55")
	var glass := Color("#a4c1cf")
	var amber := Color("#ffdc7a")
	var half := 2.4
	var across := Vector3.RIGHT * half
	var head := Vector3(0, 4.5, -4.7)
	var foot := Vector3(0, 1.0, 5.5)
	var sill := Vector3(0, 0.32, -5.5)
	var end := Vector3(0, 0.32, 5.5)
	var lintel := sill.lerp(head, 0.52)
	_xpane(st, xf, lintel - across, lintel + across, head + across, head - across, glass)
	_xpane(st, xf, end - across, end + across, foot + across, foot - across, glass)
	_xbeam(st, xf, lintel - across, lintel + across, 0.16, 0.18, steel)
	_xpane(st, xf, head - Vector3.RIGHT, head + Vector3.RIGHT, foot + Vector3.RIGHT, foot - Vector3.RIGHT, glass)
	for s: float in [-1.0, 1.0]:
		var edge := across * s
		var inner := Vector3.RIGHT * (1.17 * s)
		_xpane(st, xf, head + inner, head + edge, foot + edge, foot + inner, glass.darkened(0.1))
		var light := Vector3(1.085 * s, -0.11, 0)
		_xbeam(st, xf, head + light, foot + light, 0.25, 0.07, amber, LIT_SIGN)
		_xbeam(st, xf, head + edge, foot + edge, 0.12, 0.13, steel)
		_xbeam(st, xf, sill + edge, head + edge, 0.12, 0.14, steel)
		_xpane(st, xf, sill + edge, end + edge, foot + edge, lintel + edge, Color("#7193a0"))
		_xpane(st, xf, sill + edge, end + edge, end + edge - Vector3.UP * 0.35,
				sill + edge - Vector3.UP * 0.35, Color("#85817c"))
		var post := Vector3(s * 0.84, 0, -0.05)
		_xpane(st, xf, lintel + post, head + post, head + post + Vector3.RIGHT * 0.08,
				lintel + post + Vector3.RIGHT * 0.08, steel)
	# Seven hoops. Flat straps keep the thin section without thirty solid steel boxes.
	for i in 7:
		var t := i / 6.0
		var top := head.lerp(foot, t) + Vector3.UP * 0.078
		var delta := (foot - head).normalized() * 0.06
		_xpane(st, xf, top - across - delta, top + across - delta, top + across + delta, top - across + delta, steel)
		for s: float in [-1.0, 1.0]:
			var a := top + Vector3.RIGHT * (s * (half + 0.045))
			var b := Vector3(a.x, 0.24, a.z - 0.65 * (1.0 - t))
			_xpane(st, xf, a, b, b + Vector3.BACK * 0.09, a + Vector3.BACK * 0.09, steel)
	# An open stair mouth with treads fading into the dark well.
	var stair := Vector3.RIGHT * 2.32
	for i in 11:
		var a := Vector3(0, 0.07, -5.5 + i * 0.5)
		var b := a + Vector3.BACK * 0.5
		var tone := Color("#898f94").darkened(0.065 * i + 0.14 * (i % 2))
		tri(st, xf * (a - stair), xf * (a + stair), xf * (b + stair), xf.basis.y, tone)
		tri(st, xf * (a - stair), xf * (b + stair), xf * (b - stair), xf.basis.y, tone)
	_xbeam(st, xf, Vector3(0, 1.0, -5.45), Vector3(0, 0.1, -1.5), 0.09, 0.09, steel)


## The "crystal" metro pavilions of Stadion Narodowy and Centrum Nauki Kopernik
## (street photos, Mapillary CC BY-SA, 2026-11-07): one big leaning glass prism over the escalators,
## its front lip low over the mouth and the roof climbing to a 4.3 m ridge before a steep back pane
## drops to the ground, glazed sides, a lattice of diagonal tubes on the roof, and low concrete
## ramp walls each side. `form` picks the glass: "crystal" Stadion Narodowy's teal, "crystal_aqua"
## Kopernik's pale aqua-green.
## Local frame as add_metro_entrance's (open front -z). ~120 triangles.
static func _metro_crystal(st: SurfaceTool, xf: Transform3D, form: String) -> void:
	var glass := Color("#46b3a3")
	var frame := Color("#cfd6d8")
	if form == "crystal_aqua":
		glass = Color("#9fd2d0")
		frame = Color("#e4e8ea")
	var concrete := Color("#8f8d88")
	var hw := 1.9
	var z0 := -2.3
	var z1 := 2.3
	var zt := 1.0
	var fl := Vector3(-hw, 1.7, z0)
	var fr := Vector3(hw, 1.7, z0)
	var tl := Vector3(-hw, 4.3, zt)
	var tr := Vector3(hw, 4.3, zt)
	var bl := Vector3(-hw, 0.5, z1)
	var br := Vector3(hw, 0.5, z1)
	# The concrete ramp walls beside the opening and the plinth behind the back pane.
	for x in [-hw - 0.15, hw + 0.15]:
		_xbox(st, xf, Vector3(x, 0.25, 0.0), Vector3(0.3, 0.5, z1 - z0 + 0.4), concrete)
	_xbox(st, xf, Vector3(0, 0.25, z1 + 0.15), Vector3(2 * hw + 0.6, 0.5, 0.3), concrete)
	# The panes: the roof, the back, and a side each (a trapezoid from the lip to the ridge to the plinth).
	_xpane(st, xf, fl, fr, tr, tl, glass, LIT_WINDOW)
	_xpane(st, xf, tl, tr, br, bl, glass, LIT_WINDOW)
	for side: float in [-1.0, 1.0]:
		var a := Vector3(side * hw, 0.5, z0)
		var f := Vector3(side * hw, 1.7, z0)
		var t := Vector3(side * hw, 4.3, zt)
		var b := Vector3(side * hw, 0.5, z1)
		_xpane(st, xf, a, f, t, b, glass, LIT_WINDOW)
	# The tubes: the lip, the ridge, the edges, and an X over the roof and over each side.
	_xbeam(st, xf, fl, fr, 0.12, 0.12, frame)
	_xbeam(st, xf, tl, tr, 0.14, 0.14, frame)
	_xbeam(st, xf, bl, br, 0.1, 0.1, frame)
	for side: float in [-1.0, 1.0]:
		var f := Vector3(side * hw, 1.7, z0)
		var t := Vector3(side * hw, 4.3, zt)
		var b := Vector3(side * hw, 0.5, z1)
		var a := Vector3(side * hw, 0.5, z0)
		_xbeam(st, xf, f, t, 0.12, 0.12, frame)
		_xbeam(st, xf, t, b, 0.12, 0.12, frame)
		_xbeam(st, xf, a, f, 0.12, 0.12, frame)
		_xbeam(st, xf, a, t, 0.07, 0.07, frame)
		_xbeam(st, xf, f, b, 0.07, 0.07, frame)
	_xbeam(st, xf, fl, tr, 0.07, 0.07, frame)
	_xbeam(st, xf, fr, tl, 0.07, 0.07, frame)
	_xbeam(st, xf, tl, br, 0.07, 0.07, frame)
	_xbeam(st, xf, tr, bl, 0.07, 0.07, frame)


## Half the width of a `shard` entrance's glass; its plinth stands 0.18 m further out.
static func shard_half_width(form: String) -> float:
	return 1.4 if form == "shard_slim" else 2.45


## Metro Dworzec Wilenski's entrances (3D Tiles view and Mapillary photos, 2026-12-22): a long folded
## shard of deep blue glass over the stair. Two wings rise from a pale steel spine down the middle to
## uneven points over the mouth, which leans out; the glass sinks towards the deep end and finishes in
## a low glass box, all on a pale stone plinth. `hand` 1 or -1 says which wing is the taller one.
## 10 m long, 5 m wide, 5.6 m at the tip. Local frame as add_metro_entrance's (open front -z).
## ~150 triangles.
static func _metro_shard(st: SurfaceTool, xf: Transform3D, hand: float, hw: float) -> void:
	# The sides glow blue at night (LIT_SIGN keeps its colour; LIT_WINDOW would turn them cream).
	var glass := Color("#12417e")
	var light := Color("#1e5a98")
	var deep := Color("#0f3666")
	var steel := Color("#22303f")
	var stone := Color("#cfc7b8")
	var z0 := -4.6
	var z1 := 2.7
	var z2 := 5.0
	var foot := 0.5
	var lean := 1.0
	var x_hi := hw * hand
	# The dark way down with its first treads, and the plinth round it.
	_xbox(st, xf, Vector3(0, 0.03, 0.0), Vector3(2.0 * hw, 0.03, z1 - z0), Color("#1d1f24"))
	for i in 7:
		_xbox(st, xf, Vector3(0, 0.05, z0 + 0.3 + i * 0.5), Vector3(2.0 * hw - 0.3, 0.02, 0.24),
				Color("#a8a49b").lerp(Color("#2a2c31"), float(i) / 6.0))
	for x: float in [-hw, hw]:
		_xbox(st, xf, Vector3(x, foot * 0.5, (z0 + z2) * 0.5), Vector3(0.36, foot, z2 - z0), stone)
	_xbox(st, xf, Vector3(0, foot * 0.5, z2), Vector3(2.0 * hw + 0.36, foot, 0.36), stone)
	# The roof's edges: the taller wing, the spine and the lower wing, at the mouth and at the back.
	var hi0 := Vector3(x_hi, 5.6, z0 - lean)
	var lo0 := Vector3(-x_hi, 4.7, z0 - lean * 0.4)
	var sp0 := Vector3(0.0, 3.7, z0 + 0.3)
	var hi1 := Vector3(x_hi, 3.5, z1)
	var lo1 := Vector3(-x_hi, 3.9, z1)
	var sp1 := Vector3(0.0, 2.8, z1)
	_xpane(st, xf, hi0, sp0, sp1, hi1, light)
	_xpane(st, xf, lo0, sp0, sp1, lo1, glass, LIT_SIGN)
	# The sides and the back wall behind the low box.
	_xpane(st, xf, Vector3(x_hi, foot, z0), hi0, hi1, Vector3(x_hi, foot, z1), glass, LIT_SIGN)
	_xpane(st, xf, Vector3(-x_hi, foot, z0), lo0, lo1, Vector3(-x_hi, foot, z1), deep)
	_xpane(st, xf, Vector3(x_hi, foot, z1), hi1, sp1, Vector3(0, foot, z1), deep)
	_xpane(st, xf, Vector3(-x_hi, foot, z1), lo1, sp1, Vector3(0, foot, z1), deep)
	# The low box over the deep end.
	var lid := 2.45
	_xpane(st, xf, Vector3(-hw, lid, z1), Vector3(hw, lid, z1), Vector3(hw, lid - 0.25, z2), Vector3(-hw, lid - 0.25, z2), light)
	_xpane(st, xf, Vector3(-hw, foot, z2), Vector3(hw, foot, z2), Vector3(hw, lid - 0.25, z2), Vector3(-hw, lid - 0.25, z2), glass, LIT_SIGN)
	for x: float in [-hw, hw]:
		_xpane(st, xf, Vector3(x, foot, z1), Vector3(x, lid, z1), Vector3(x, lid - 0.25, z2), Vector3(x, foot, z2), glass, LIT_SIGN)
	# The steel: the pale spine, the dark edges and the ribs across each wing.
	_xbeam(st, xf, sp0, sp1, 0.2, 0.16, Color("#d5dde4"))
	_xbeam(st, xf, hi0, hi1, 0.12, 0.12, steel)
	_xbeam(st, xf, lo0, lo1, 0.12, 0.12, steel)
	_xbeam(st, xf, hi0, sp0, 0.14, 0.14, steel)
	_xbeam(st, xf, lo0, sp0, 0.14, 0.14, steel)
	_xbeam(st, xf, Vector3(x_hi, foot, z0), hi0, 0.14, 0.14, steel)
	_xbeam(st, xf, Vector3(-x_hi, foot, z0), lo0, 0.14, 0.14, steel)
	var up := Vector3(0, 0.05, 0)
	for k: float in [0.33, 0.67]:
		_xbeam(st, xf, sp0.lerp(sp1, k) + up, hi0.lerp(hi1, k) + up, 0.07, 0.07, steel)
		_xbeam(st, xf, sp0.lerp(sp1, k) + up, lo0.lerp(lo1, k) + up, 0.07, 0.07, steel)
	# The metro's round sign over the way in, lit at night.
	_xbox(st, xf, Vector3(0, 3.15, z0 + 0.1), Vector3(0.9, 0.9, 0.1), Color("#f0c022"), LIT_SIGN)
	_metro_m(st, xf, Vector3(0, 3.15, z0 + 0.03), 0.06, [-1.0], 0.04, Color("#c8202a"))


## Metro Nowy Swiat-Uniwersytet's entrances (street photos, Mapillary CC BY-SA, 2026-11-07): a
## plain glass box on the pavement, violet-blue glass between slim steel mullions under a flat
## roof with a deep fascia, open at the front over the stairs. 2.7 m high. Local frame as
## add_metro_entrance's (open front -z). ~80 triangles.
static func _metro_box(st: SurfaceTool, xf: Transform3D) -> void:
	var glass := Color("#4b4a96")
	var steel := Color("#34363c")
	var hw := 1.6
	var z0 := -2.2
	var z1 := 2.2
	var h := 2.7
	# The side panes and the back pane, both faces, with a mullion every 1.1 m.
	for side: float in [-1.0, 1.0]:
		_xpane(st, xf, Vector3(side * hw, 0.3, z0), Vector3(side * hw, h, z0), Vector3(side * hw, h, z1), Vector3(side * hw, 0.3, z1), glass, LIT_WINDOW)
		for z in [z0, -1.1, 0.0, 1.1, z1]:
			_xbox(st, xf, Vector3(side * hw, h * 0.5 + 0.15, z), Vector3(0.08, h - 0.3, 0.08), steel)
		_xbox(st, xf, Vector3(side * hw, 0.15, 0.0), Vector3(0.14, 0.3, z1 - z0), steel)
	_xpane(st, xf, Vector3(-hw, 0.3, z1), Vector3(-hw, h, z1), Vector3(hw, h, z1), Vector3(hw, 0.3, z1), glass, LIT_WINDOW)
	_xbox(st, xf, Vector3(0, 0.15, z1), Vector3(2 * hw, 0.3, 0.14), steel)
	# The flat roof slab with its fascia, a lit band over the open mouth.
	_xbox(st, xf, Vector3(0, h + 0.08, 0.0), Vector3(2 * hw + 0.3, 0.16, z1 - z0 + 0.3), steel)
	_xbox(st, xf, Vector3(0, h - 0.18, z0 - 0.1), Vector3(2 * hw + 0.3, 0.36, 0.1), Color("#e9ecef"), LIT_SIGN)
	_metro_m(st, xf, Vector3(0, h - 0.18, z0 - 0.16), 0.032, [-1.0], 0.04, Color("#d3202a"))


## A beam between two points of an entrance's local frame, `w` wide along its z, through `xf`.
static func _xbeam(st: SurfaceTool, xf: Transform3D, a: Vector3, b: Vector3, w: float, t: float, colour: Color, part := FIXED) -> void:
	beam(st, xf * a, xf * b, w, t, colour, xf.basis * Vector3.UP, part)


## The cream pixel M facing -z (sides -1) and/or +z (1) on a plate centred at `c` (local frame).
## `thick` is the plate's thickness (the M stands 5 mm off each face).
static func _metro_m(st: SurfaceTool, xf: Transform3D, c: Vector3, px: float, sides: Array,
		thick := 0.14, ink := Color("#fbf7ee")) -> void:
	var cream := ink
	var w := PixelFont.width("M") * px
	var top := (PixelFont.BODY + 3.5) * px
	var basis := xf.basis.orthonormalized()
	for side: float in sides:
		# side -1 faces -z (its reader looks +z, -x on the right); side 1 the back.
		var right := basis * Vector3(side, 0, 0)
		var origin := xf * (c + Vector3(-side * w * 0.5, top, side * (thick * 0.5 + 0.005)))
		PixelFont.add_quads(st, "M", origin, right, Vector3.DOWN, px, cream, LIT_SIGN)


## A Pędzik rider (parodies.md 4.1), ≤ 300 triangles, facing -z: a dark bike (boxes), the rider
## in a white helmet, a magenta jacket and dark trousers, and the 0.45 m cube backpack in magenta
## with a cream band round its middle and our own mark (a wheel with three speed lines) on the
## sides in vertex-coloured pixels. No sun shadow (small_casters' rule: its own MultiMesh).
## Loop couriers: a two-shape family (actor.gdshader's morph, INSTANCE_CUSTOM.a): shape 0 riding,
## shape 1 (`PEDZIK_STANDING`) the courier waiting at a kebab stand, standing on the bike's right
## (+x) with his legs straight and his arms down, the bike parked beside him; shapes 2 and 3 his bump
## (PEDZIK_DISMOUNT, PEDZIK_BAG). A MeshInstance3D (the courier race's rider) draws shape 0.
static func pedzik_rider() -> ArrayMesh:
	return Models.figure(Models.family([_pedzik_pose(0), _pedzik_pose(1), _pedzik_pose(2), _pedzik_pose(3)]), "courier")


## One of pedzik_rider's shapes: the same parts in the same order (the family's rule): 0 riding, 1
## standing beside the bike, 2 stepping down off it as it tips 40 degrees away (his hips 0.38 m out,
## one foot down, the other knee still up by the saddle), 3 crouched (hips at 0.65 m) by it lying
## nearly flat, leaning in, both hands up at his bag's straps. The bike turns about its tyres' contact
## line, the courier's upper body about his hips; backpack, band and marks go with the torso.
static func _pedzik_pose(pose: int) -> Models.Shape:
	var standing := pose == 1
	var sh := Models.Shape.new()
	var dark := Models.fin(Color("#3a3b3f"))
	var magenta := Models.fin(Color("#c23a7e"))
	var cream := Models.fin(Color("#fbf7ee"))
	var legs := Models.fin(Color("#2d3442"))
	# The bike tips away from him (to -x) about its tyres' contact line; lying, lifted off the road
	# by the tyre's half width.
	if pose == 2:
		sh.xform = Transform3D(Basis(Vector3.BACK, 0.7), Vector3.ZERO)
	elif pose == 3:
		sh.xform = Transform3D(Basis(Vector3.BACK, 1.33), Vector3(0.0, 0.03, 0.0))
	for z in [-0.52, 0.52]:
		for q: Array in Models.tyre_ring(Vector3(0, 0.33, z), 0.64, 0.08):
			sh.box(q[0], q[1], Models.fin(Models.TYRE))
	sh.box(Vector3(0, 0.62, 0), Vector3(0.05, 0.06, 0.98), dark)
	sh.box(Vector3(0, 1.0, -0.46), Vector3(0.5, 0.04, 0.04), dark)
	sh.box(Vector3(0, 0.88, 0.25), Vector3(0.12, 0.05, 0.2), dark)
	# The rider: on the saddle, a step to the bike's right standing, stepping off, or crouched.
	sh.xform = Transform3D.IDENTITY
	if standing:
		sh.xform = Transform3D(Basis.IDENTITY, Vector3(0.62, 0.0, 0.12))
	elif pose == 2:
		sh.xform = Transform3D(Basis.IDENTITY, Vector3(0.38, 0.0, 0.05))
	elif pose == 3:
		sh.xform = Transform3D(Basis.IDENTITY, Vector3(0.45, 0.0, 0.1))
	for x in [-0.1, 0.1]:
		if standing or (pose == 2 and x > 0.0):
			sh.box(Vector3(x, 0.47, 0.0), Vector3(0.14, 0.94, 0.16), legs, true)
		elif pose == 2:
			sh.box(Vector3(x, 0.82, -0.12), Vector3(0.14, 0.5, 0.16), legs, true)
		elif pose == 3:
			sh.box(Vector3(x, 0.3, -0.1), Vector3(0.14, 0.6, 0.32), legs, true)
		else:
			sh.box(Vector3(x, 0.62, 0.0), Vector3(0.14, 0.56, 0.16), legs, true)
	# The upper body: as standing, lowered onto his hips and leant about them.
	if pose >= 2:
		var hip := Vector3(0.0, 0.94, 0.0)
		var lean := Basis(Vector3.BACK, -0.14) if pose == 2 else Basis(Vector3.RIGHT, -0.3)
		var drop := 0.0 if pose == 2 else 0.65 - 0.94
		sh.xform = sh.xform * Transform3D(Basis.IDENTITY, hip + Vector3(0.0, drop, 0.0)) * Transform3D(lean, Vector3.ZERO) * Transform3D(Basis.IDENTITY, -hip)
	sh.box(Vector3(0, 1.22, 0.1), Vector3(0.42, 0.55, 0.26), magenta)
	if standing:
		sh.box(Vector3(0, 1.12, 0.08), Vector3(0.52, 0.44, 0.12), magenta, true)
	elif pose == 3:
		sh.box(Vector3(0, 1.3, -0.08), Vector3(0.52, 0.3, 0.14), magenta, true)
	else:
		sh.box(Vector3(0, 1.1, -0.2), Vector3(0.52, 0.1, 0.42), magenta, true)
	sh.box(Vector3(0, 1.62, 0.02), Vector3(0.24, 0.24, 0.24), Models.fin(Color("#e2b48c")))
	sh.box(Vector3(0, 1.76, 0.03), Vector3(0.28, 0.1, 0.3), Models.fin(Color("#f4f4f0")), true)
	# The backpack and its band.
	sh.box(Vector3(0, 1.38, 0.45), Vector3(0.45, 0.45, 0.45), magenta, true)
	sh.box(Vector3(0, 1.38, 0.45), Vector3(0.47, 0.08, 0.47), cream, true)
	# The mark on both sides: a wheel (a ring of 8 pixels) and three speed lines, one-sided quads.
	var mark := [Vector2(1, 0), Vector2(2, 0), Vector2(0, 1), Vector2(3, 1), Vector2(0, 2), Vector2(3, 2), Vector2(1, 3), Vector2(2, 3)]
	var px := 0.035
	for side in [-1.0, 1.0]:
		var n := Vector3(side, 0, 0)
		for m: Vector2 in mark:
			_shape_face(sh, Vector3(0.227 * side, 1.56 - m.y * px, 0.5 - m.x * px), Vector3(0, 0, px * 0.5), Vector3(0, px * 0.5, 0), n, cream)
		for k in 3:
			_shape_face(sh, Vector3(0.227 * side, 1.56 - k * px * 1.4, 0.61), Vector3(0, 0, px), Vector3(0, px * 0.3, 0), n, cream)
	return sh


## A one-sided quad on a Shape, facing `n` (`u`, `v` its half sides).
static func _shape_face(sh: Models.Shape, c: Vector3, u: Vector3, v: Vector3, n: Vector3, f: Array) -> void:
	sh.quad(c - u - v, c + u - v, c + u + v, c - u + v, f, n)


# --- the first scene's street (first-scene.md items 4 and 5) -------------------------------------

## A newspaper kiosk, 2.6 m wide and 1.9 m deep, its front (the hatch) towards -z: a green steel
## box on a dark plinth, a wide hatch lit at night with a rack of magazines under it, a flat roof
## overhanging all round, and PRASA (press) in cream pixel letters on the front fascia. ~240 tris.
static func add_kiosk(st: SurfaceTool, xf: Transform3D, graphite_counter := false) -> void:
	if graphite_counter:
		# The shallow charcoal service kiosk has a flat cap and an unlettered dark hatch.
		var frame := Color("#303431")
		_xbox(st, xf, Vector3(0, 0.12, 0), Vector3(3.44, 0.24, 1.50), frame.darkened(0.16))
		_xbox(st, xf, Vector3(0, 1.21, 0), Vector3(3.38, 1.94, 1.42), frame)
		_xbox(st, xf, Vector3(0, 2.20, 0), Vector3(3.48, 0.16, 1.58), frame.lightened(0.16))
		_xbox(st, xf, Vector3(0.30, 1.35, -0.72), Vector3(1.7, 0.95, 0.08), Color("#202b30"))
		_xbox(st, xf, Vector3(-1.12, 1.30, -0.73), Vector3(0.52, 1.15, 0.05), Color("#6c6051"))
		return
	var green := Color("#2f6b4f")
	var cream := Color("#efe6cf")
	var dark := Color("#2b2730")
	_xbox(st, xf, Vector3(0, 0.1, 0), Vector3(2.6, 0.2, 1.9), dark)
	_xbox(st, xf, Vector3(0, 1.2, 0), Vector3(2.5, 2.0, 1.8), green)
	_xbox(st, xf, Vector3(0, 1.45, -0.91), Vector3(1.9, 0.75, 0.04), Color("#f3cf8a"), LIT_WINDOW)
	_xbox(st, xf, Vector3(0, 1.04, -1.02), Vector3(2.1, 0.06, 0.26), cream)
	# The rack: rows of magazine covers in the hatch's lower half and on the side.
	var covers := [Color("#e07a5f"), Color("#81b29a"), Color("#f2cc8f"), Color("#9db4d8"), Color("#e8a6b8"), Color("#f4f1de")]
	for k in 6:
		_xbox(st, xf, Vector3(-0.85 + k * 0.34, 0.68, -0.93), Vector3(0.26, 0.34, 0.03), covers[k])
		_xbox(st, xf, Vector3(1.27, 0.95 + (k % 3) * 0.36, -0.55 + floorf(k / 3.0) * 0.5), Vector3(0.03, 0.3, 0.4), covers[(k + 2) % 6])
	_xbox(st, xf, Vector3(0, 2.28, 0), Vector3(2.9, 0.16, 2.2), cream)
	_xbox(st, xf, Vector3(0, 2.02, -0.92), Vector3(2.5, 0.36, 0.04), cream)
	var px := 0.06
	var word := "PRASA"
	var tw := PixelFont.width(word) * px
	var top := 2.02 + (PixelFont.BODY + 3.5) * px
	PixelFont.add_quads(st, word, xf * Vector3(tw * 0.5, top, -0.95), xf.basis.orthonormalized() * Vector3.LEFT,
			Vector3.DOWN, px, Color("#1f4a36"), LIT_SIGN)


## A round concrete planter (Warsaw's street bowls), 1.2 m across and 0.6 m tall, full of
## flowers of one colour among green leaves. ~110 tris.
static func add_planter(st: SurfaceTool, xf: Transform3D, flower: Color, oblong := false) -> void:
	var stone := Color("#8f8b84")
	if oblong:
		_xbox(st, xf, Vector3(0, 0.25, 0), Vector3(1.55, 0.5, 0.73), stone)
		_xbox(st, xf, Vector3(0, 0.57, 0), Vector3(1.38, 0.2, 0.57), flower)
		return
	var turn := Basis(Vector3.UP, PI / 4.0)
	_xbox(st, xf, Vector3(0, 0.3, 0), Vector3(1.2, 0.6, 0.62), stone)
	_xbox(st, xf, Vector3(0, 0.3, 0), Vector3(0.62, 0.6, 1.2), stone)
	obox(st, xf * Vector3(0, 0.3, 0), (xf.basis * turn).orthonormalized(), Vector3(1.05, 0.6, 1.05), stone)
	_xbox(st, xf, Vector3(0, 0.66, 0), Vector3(0.95, 0.14, 0.95), Color("#4f7a3a"))
	for p: Vector3 in [Vector3(-0.25, 0, -0.2), Vector3(0.22, 0, -0.25), Vector3(0.0, 0, 0.05), Vector3(-0.22, 0, 0.27), Vector3(0.27, 0, 0.22)]:
		_xbox(st, xf, p + Vector3(0, 0.82, 0), Vector3(0.2, 0.16, 0.2), flower)


## A tapered oval bowl, `size` its measured plan, with a visible rim and evergreen leaves; add_planter_blooms adds the summer
## flowers. A single shell keeps the oval readable from above without intersecting box lids.
static func add_planter_bowl(st: SurfaceTool, xf: Transform3D, size: Vector2, stone: Color) -> void:
	var half := size * 0.5
	var leaves := Color("#435b38")
	var inner := half - Vector2(0.08, 0.08)
	var centre := xf * Vector3(0.0, 0.66, 0.0)
	for i in 8:
		var a := Vector3(cos(TAU * i / 8.0), 0.0, sin(TAU * i / 8.0))
		var b := Vector3(cos(TAU * (i + 1) / 8.0), 0.0, sin(TAU * (i + 1) / 8.0))
		var edge := Vector3(half.x, 0.0, half.y)
		var inset := Vector3(inner.x, 0.0, inner.y)
		var pa := xf * (a * edge + 0.57 * Vector3.UP)
		var pb := xf * (b * edge + 0.57 * Vector3.UP)
		var fa := xf * (a * edge * 0.84)
		var fb := xf * (b * edge * 0.84)
		var ia := xf * (a * inset + 0.57 * Vector3.UP)
		var ib := xf * (b * inset + 0.57 * Vector3.UP)
		var n := (pa - fa).cross(fb - fa).normalized()
		tri(st, fa, pa, pb, n, stone)
		tri(st, fa, pb, fb, n, stone)
		tri(st, pa, pb, ib, Vector3.UP, stone.lightened(0.15))
		tri(st, pa, ib, ia, Vector3.UP, stone.lightened(0.15))
		n = (centre - ia).cross(ib - ia).normalized()
		tri(st, ia, ib, centre, n, leaves.lightened(0.06 * (i % 3)))


## Three clumps of summer flowers. Their stems run down through the evergreen mound into the soil.
static func add_planter_blooms(st: SurfaceTool, xf: Transform3D, size: Vector2, flower: Color) -> void:
	for i in 3:
		var d := Vector2.from_angle(i * TAU / 3.0 + 0.46) * size * 0.21
		var bud := xf * Vector3(d.x, 0.64, d.y)
		var tip := bud + Vector3.UP * (0.11 + 0.025 * (i % 2))
		var u := xf.basis.x * 0.14
		var v := -xf.basis.z * 0.12
		for petals in [[u, v], [v, -u], [-u, -v], [-v, u]]:
			var a: Vector3 = bud + petals[0]
			var b: Vector3 = bud + petals[1]
			tri(st, a, b, tip, (b - a).cross(tip - a).normalized(), flower.lightened(0.10 * (i % 2)))
		var root := bud - Vector3.UP * 0.50
		tri(st, root - u * 0.16, tip, root + u * 0.16, xf.basis.z, Color("#51663a"))


## A café table for two under a square parasol, 2.6 m across: a round-ish table, two chairs,
## the pole and a two-tier canopy in `canopy` with a cream valance (none without `shade`). ~150 tris.
## A `span` of 0 or more gives lighter chairs and one pitched roof that wide (0: no roof).
static func add_cafe_set(st: SurfaceTool, xf: Transform3D, canopy: Color, span := -1.0,
		chair := Color("#8a5a34"), shade := true) -> void:
	var metal := Color("#3a3b3f")
	var top := Color("#e9e4d8")
	_xbox(st, xf, Vector3(0, 0.37, 0), Vector3(0.08, 0.74, 0.08), metal)
	_xbox(st, xf, Vector3(0, 0.75, 0), Vector3(0.7, 0.04, 0.7), top)
	if span < 0.0:
		for z: float in [-0.6, 0.6]:
			_xbox(st, xf, Vector3(0, 0.23, z), Vector3(0.42, 0.46, 0.4), chair)
			_xbox(st, xf, Vector3(0, 0.62, z + signf(z) * 0.18), Vector3(0.42, 0.42, 0.05), chair)
		if not shade:
			return
		_xbox(st, xf, Vector3(0, 1.3, 0), Vector3(0.06, 2.6, 0.06), metal)
		_xbox(st, xf, Vector3(0, 2.35, 0), Vector3(2.6, 0.08, 2.6), canopy)
		_xbox(st, xf, Vector3(0, 2.47, 0), Vector3(1.5, 0.16, 1.5), canopy.lightened(0.08))
		for k in 4:
			var side := Basis(Vector3.UP, k * PI / 2.0)
			obox(st, xf * (side * Vector3(0, 2.24, 1.29)), (xf.basis * side).orthonormalized(), Vector3(2.6, 0.16, 0.03), Color("#f4efe2"))
		return
	for z: float in [-0.69, 0.69]:
		_xbox(st, xf, Vector3(0, 0.22, z), Vector3(0.30, 0.44, 0.33), chair.darkened(0.12))
		_xbox(st, xf, Vector3(0, 0.45, z), Vector3(0.44, 0.075, 0.43), chair)
		_xbox(st, xf, Vector3(0, 0.68, z + signf(z) * 0.223), Vector3(0.35, 0.43, 0.10), chair)
	if span <= 0.0:
		return
	_xbox(st, xf, Vector3(0, 1.56, 0), Vector3(0.06, 1.60, 0.06), metal)
	var half := span * 0.5
	var peak := xf * Vector3(0, 2.74, 0)
	for k in 4:
		var side := Basis(Vector3.UP, k * PI / 2.0)
		var a := xf * (side * Vector3(-half, 2.35, half))
		var b := xf * (side * Vector3(half, 2.35, half))
		var n := (b - a).cross(peak - a).normalized()
		if n.y < 0.0:
			n = -n
		var colour := canopy.darkened(0.065 * (k % 3))
		tri(st, a, b, peak, n, colour)
		tri(st, a, b, peak, -n, colour.darkened(0.16))
		var edge := xf.basis * (side * Vector3.BACK)
		var lower := Vector3.UP * 0.16
		st.set_color(colour.darkened(0.09))
		st.set_uv(Vector2(FIXED, 0))
		Models.box_face(st, (a + b - lower) * 0.5, (b - a) * 0.5, lower * 0.5, edge)
		Models.box_face(st, (a + b - lower) * 0.5, (b - a) * 0.5, lower * 0.5, -edge)


## A square canvas parasol over a pedestal table and two chairs, with one pitched roof.
static func add_square_cafe(st: SurfaceTool, xf: Transform3D, canvas: Color) -> void:
	var metal := Color("#454544")
	var wood := Color("#8a705a")
	_xbox(st, xf, Vector3(0, 0.06, 0), Vector3(0.34, 0.12, 0.34), metal)
	_xbox(st, xf, Vector3(0, 1.34, 0), Vector3(0.065, 2.54, 0.065), metal)
	_xbox(st, xf, Vector3(0, 0.75, 0), Vector3(0.72, 0.065, 0.72), wood.lightened(0.24))
	for side: float in [-1.0, 1.0]:
		_xbox(st, xf, Vector3(0, 0.45, side * 0.63), Vector3(0.42, 0.08, 0.38), wood)
		_xbox(st, xf, Vector3(0, 0.72, side * 0.79), Vector3(0.39, 0.18, 0.05), wood)
		for x: float in [-0.156, 0.156]:
			_xbox(st, xf, Vector3(x, 0.21, side * 0.54), Vector3(0.045, 0.42, 0.045), metal)
			_xbox(st, xf, Vector3(x, 0.33, side * 0.765), Vector3(0.045, 0.75, 0.05), metal)
	var corners := [Vector3(-1.27, 2.30, -1.27), Vector3(1.27, 2.30, -1.27),
		Vector3(1.27, 2.30, 1.27), Vector3(-1.27, 2.30, 1.27)]
	var peak := xf * Vector3(0, 2.60, 0)
	for i in corners.size():
		var a: Vector3 = xf * corners[i]
		var b: Vector3 = xf * corners[(i + 1) % corners.size()]
		var normal := (peak - a).cross(b - a).normalized()
		tri(st, a, b, peak, normal, canvas.lightened(0.025 * float(i % 2)))
		var outward := Vector3.UP.cross(b - a).normalized()
		var hem := canvas.darkened(0.10)
		tri(st, a, b, b - Vector3.UP * 0.12, outward, hem)
		tri(st, a, b - Vector3.UP * 0.12, a - Vector3.UP * 0.12, outward, hem)


## An unlettered, octagonal poster column with a metal skirt and cap.
static func add_plain_ad_column(st: SurfaceTool, xf: Transform3D) -> void:
	var green := Color("#355146")
	var rings := [Vector2(0.0, 0.69), Vector2(0.27, 0.69), Vector2(0.38, 0.56),
		Vector2(2.48, 0.56), Vector2(2.58, 0.70), Vector2(2.73, 0.70), Vector2(3.02, 0.12),
		Vector2(3.12, 0.03)]
	for i in rings.size() - 1:
		var lo: Vector2 = rings[i]
		var hi: Vector2 = rings[i + 1]
		for side in 8:
			var u := Vector2.from_angle(TAU * side / 8.0)
			var v := Vector2.from_angle(TAU * (side + 1) / 8.0)
			var a := xf * Vector3(u.x * lo.y, lo.x, u.y * lo.y)
			var b := xf * Vector3(v.x * lo.y, lo.x, v.y * lo.y)
			var c := xf * Vector3(v.x * hi.y, hi.x, v.y * hi.y)
			var d := xf * Vector3(u.x * hi.y, hi.x, u.y * hi.y)
			var normal := (d - a).cross(b - a).normalized()
			var col := Color("#a49d8c").lightened(0.04 * float(side % 3)) if i == 2 else green
			tri(st, a, b, c, normal, col)
			tri(st, a, c, d, normal, col)


## A patio heater (a café garden's gas "mushroom", Nowy Świat pass 2): a round base, a 2.1 m steel
## pole, a reflector hood and the warm burner ring under it. ~50 tris.
static func add_patio_heater(st: SurfaceTool, xf: Transform3D) -> void:
	var steel := Color("#8e949a")
	_xbox(st, xf, Vector3(0, 0.03, 0), Vector3(0.46, 0.06, 0.46), Color("#3a3b3f"))
	_xbox(st, xf, Vector3(0, 1.06, 0), Vector3(0.07, 2.0, 0.07), steel)
	_xbox(st, xf, Vector3(0, 2.02, 0), Vector3(0.22, 0.14, 0.22), Color("#ff9a3c"))
	_xbox(st, xf, Vector3(0, 2.14, 0), Vector3(0.78, 0.05, 0.78), steel)
	_xbox(st, xf, Vector3(0, 2.2, 0), Vector3(0.44, 0.07, 0.44), steel.lightened(0.1))


## A flower stall (a kwiaciarnia's table on the pavement), 2.2 m wide: a green trestle with rows
## of buckets of flowers stepping up to the back, a striped awning on four posts, KWIATY on a
## board over the front. ~330 tris.
static func add_flower_stall(st: SurfaceTool, xf: Transform3D) -> void:
	var green := Color("#3e6b4a")
	var cream := Color("#f4efe2")
	var bucket := Color("#5d6b74")
	_xbox(st, xf, Vector3(0, 0.4, 0), Vector3(2.2, 0.8, 1.2), green)
	var blooms := [Color("#e63946"), Color("#f4a261"), Color("#ffd23f"), Color("#e8a6b8"), Color("#f4f1de"), Color("#9b5de5")]
	for row in 3:
		for k in 5:
			var p := Vector3(-0.84 + k * 0.42, 0.8 + row * 0.18, -0.4 + row * 0.38)
			_xbox(st, xf, p + Vector3(0, 0.12, 0), Vector3(0.3, 0.24, 0.3), bucket)
			_xbox(st, xf, p + Vector3(0, 0.34, 0), Vector3(0.36, 0.22, 0.34), blooms[(k + row * 2) % blooms.size()])
	for x: float in [-1.15, 1.15]:
		for z: float in [-0.7, 0.7]:
			_xbox(st, xf, Vector3(x, 1.1, z), Vector3(0.06, 2.2, 0.06), Color("#3a3b3f"))
	for k in 6:
		_xbox(st, xf, Vector3(-1.0 + k * 0.4, 2.2 + (0.05 if k % 2 == 0 else 0.0), -0.05), Vector3(0.4, 0.06, 1.7),
				Color("#c8282a") if k % 2 == 0 else cream)
	_xbox(st, xf, Vector3(0, 2.45, -0.88), Vector3(1.7, 0.4, 0.05), cream)
	var px := 0.07
	var word := "KWIATY"
	var tw := PixelFont.width(word) * px
	var top := 2.45 + (PixelFont.BODY + 3.5) * px
	PixelFont.add_quads(st, word, xf * Vector3(tw * 0.5, top, -0.92), xf.basis.orthonormalized() * Vector3.LEFT,
			Vector3.DOWN, px, Color("#c8282a"), LIT_SIGN)


## An advertising column (a litfaza): a green foot, an eight-sided drum of posters in `poster`
## with a pale band, and a dark green cap with a finial; 1.2 m across, 3.3 m tall. ~110 tris.
static func add_ad_column(st: SurfaceTool, xf: Transform3D, poster: Color) -> void:
	var green := Color("#28503c")
	var turn := (xf.basis * Basis(Vector3.UP, PI / 8.0)).orthonormalized()
	var turn2 := (xf.basis * Basis(Vector3.UP, -PI / 8.0)).orthonormalized()
	obox(st, xf * Vector3(0, 0.25, 0), turn, Vector3(1.3, 0.5, 1.3), green)
	obox(st, xf * Vector3(0, 1.55, 0), turn, Vector3(1.15, 2.1, 1.15), poster)
	obox(st, xf * Vector3(0, 1.55, 0), turn2, Vector3(1.15, 2.1, 1.15), poster.lightened(0.15))
	obox(st, xf * Vector3(0, 2.2, 0), turn, Vector3(1.18, 0.3, 1.18), Color("#f4f1de"))
	obox(st, xf * Vector3(0, 2.75, 0), turn2, Vector3(1.4, 0.2, 1.4), green)
	obox(st, xf * Vector3(0, 2.95, 0), turn, Vector3(1.0, 0.25, 1.0), green)
	_xbox(st, xf, Vector3(0, 3.25, 0), Vector3(0.12, 0.35, 0.12), Color("#c9a44a"))


## Pasaż Wiecha's lamp mast (the Mac photo report dt_pawilony, 2026-11-02): a single white pole
## that splits at 6 m into two flat arms climbing out along ±z, each ending in a long flat lamp
## blade (lit underneath at night), about 10 m tall. ~90 triangles.
static func add_y_mast(st: SurfaceTool, xf: Transform3D) -> void:
	# F's look check (2026-11-03): the white Y masts come first on the pasaż, so they stand as
	# in the photo: a stout pole to 7.4 m, two thick arms out to 11 m, long wide lamp blades.
	# F's Christmas photos (2026-11-22, the mast close up): a square pole on a grey concrete foot, a
	# pair of floodlights across the pasaż at 6.5 m on a short bar, a service hatch and a white
	# no-cycling plate low on the pole.
	var white := Color("#f2f2ee")
	_xbox(st, xf, Vector3(0, 0.3, 0), Vector3(0.8, 0.6, 0.8), Color("#9a9c98"))
	_xbox(st, xf, Vector3(0, 0.66, 0), Vector3(0.56, 0.12, 0.56), Color("#5d6166"))
	_xbox(st, xf, Vector3(0, 3.7, 0), Vector3(0.44, 7.4, 0.44), white)
	_xbox(st, xf, Vector3(0, 6.55, 0), Vector3(0.1, 0.1, 1.3), Color("#8d9196"))
	for side: float in [-1.0, 1.0]:
		_xbox(st, xf, Vector3(0, 6.55, side * 0.68), Vector3(0.32, 0.16, 0.28), Color("#3c4046"))
		_xbox(st, xf, Vector3(0, 6.46, side * 0.68), Vector3(0.26, 0.03, 0.22), Color("#fff6e0"), LIT_SIGN)
	_xbox(st, xf, Vector3(0.24, 1.5, 0), Vector3(0.04, 0.6, 0.3), Color("#d9d9d4"))
	_xbox(st, xf, Vector3(-0.235, 2.6, 0), Vector3(0.03, 0.4, 0.4), Color("#fafaf7"))
	_xbox(st, xf, Vector3(-0.27, 2.6, 0), Vector3(0.01, 0.26, 0.26), Color("#c8242b"))  # 2.5 cm proud of the white plate (no flicker)
	for side: float in [-1.0, 1.0]:
		_xbeam(st, xf, Vector3(0, 7.1, 0), Vector3(0, 11.0, side * 1.8), 0.24, 0.18, white)
		var tilt := Basis(Vector3.RIGHT, -side * 0.12)
		var c := xf * Vector3(0, 11.1, side * 2.7)
		obox(st, c, (xf.basis * tilt).orthonormalized(), Vector3(0.5, 0.14, 2.2), white)
		obox(st, c + xf.basis * Vector3(0, -0.08, 0), (xf.basis * tilt).orthonormalized(), Vector3(0.36, 0.03, 2.0),
				Color("#fff4dc"), LIT_SIGN)


## Slim black cast bollards, cast wider at the pavement and head. Keep the street's spacing.
static func add_bollards(st: SurfaceTool, xf: Transform3D, n := 4) -> void:
	var profile: Array[Vector2] = [Vector2(0, 0.07), Vector2(0.71, 0.045), Vector2(0.95, 0.065)]
	for k in n:
		var x := (k - (n - 1) * 0.5) * 1.5
		_metro_lathe(st, xf, Vector3(x, 0, 0), profile, 6, Color("#24282a"), true)


## One black cast-iron bollard with a shoulder and ball finial.
static func add_ball_top_bollard(st: SurfaceTool, xf: Transform3D, variant := "") -> void:
	# Height and radius of the foot, shaft, collar and finial.
	var profile := [Vector2(0.0, 0.095), Vector2(0.14, 0.095), Vector2(0.17, 0.06),
		Vector2(0.71, 0.048), Vector2(0.75, 0.066), Vector2(0.79, 0.034), Vector2(0.84, 0.061),
		Vector2(0.88, 0.042), Vector2(0.9, 0.0)]
	var iron := Color("#24282a")
	if variant == "granite":
		profile = [Vector2(0.0, 0.34), Vector2(0.11, 0.34), Vector2(0.57, 0.15),
			Vector2(0.63, 0.10), Vector2(0.65, 0.0)]
		iron = Color("#bcb6a9")
	elif variant == "hemisphere":
		profile = [Vector2(0.0, 0.34), Vector2(0.16, 0.30), Vector2(0.27, 0.22),
			Vector2(0.32, 0.11), Vector2(0.34, 0.0)]
		iron = Color("#bcb6a9")
	for side in 6:
		var left := Vector3(cos(TAU * side / 6.0), 0.0, sin(TAU * side / 6.0))
		var right := Vector3(cos(TAU * (side + 1) / 6.0), 0.0, sin(TAU * (side + 1) / 6.0))
		for row in profile.size() - 1:
			var low: Vector2 = profile[row]
			var high: Vector2 = profile[row + 1]
			var a := xf * (left * low.y + Vector3.UP * low.x)
			var b := xf * (right * low.y + Vector3.UP * low.x)
			var c := xf * (right * high.y + Vector3.UP * high.x)
			var d := xf * (left * high.y + Vector3.UP * high.x)
			var normal := (c - a).cross(b - a).normalized()
			tri(st, a, b, c, normal, iron)
			if high.y > 0.0:
				tri(st, a, c, d, normal, iron)


## Warsaw's street name plate (the city information system's: a navy plate, brown in the Old Town
## and on the Royal Route, the name in white capitals, a red strip along the foot) on a grey pole at
## a crossing. `along` is the street the plate runs along (its faces look at -z and +z), `across`
## the side street's, a plate lower down turned a quarter: a driver on `along` reads `across` face
## on. Sized to be read from the camera behind the car. Both faces carry the name; without `letters`
## (the Low level, whose picture breaks them into noise) the plate is the colours alone.
static func add_street_plates(st: SurfaceTool, xf: Transform3D, along: String, across: String,
		letters := true) -> void:
	_xbox(st, xf, Vector3(0, 2.05, 0), Vector3(0.08, 4.1, 0.08), Color("#8d939a"))
	_street_plate(st, xf, Vector3(0, 3.8, 0), along, letters)
	if across != "":
		var turned := Transform3D(xf.basis * Basis(Vector3.UP, PI * 0.5), xf.origin)
		_street_plate(st, turned, Vector3(0, 3.0, 0), across, letters)


## A plate is this tall, its red strip this much of it; a letter's pixel is this high and, the
## letters condensed, this wide.
const PLATE_HIGH := 0.72
const PLATE_STRIP := 0.16
const PLATE_PX := 0.056
const PLATE_PX_WIDE := 0.048
## The plate is this thick, round its pole; its letters stand clear of the face, or they flicker.
const PLATE_DEEP := 0.13
const PLATE_NAVY := Color("#1d2f5c")
const PLATE_BROWN := Color("#5b3a24")
## The streets of the Old Town and the Royal Route, whose plates are brown.
const PLATE_BROWN_STREETS: Array[String] = ["KRAKOWSKIE PRZEDMIEŚCIE", "NOWY ŚWIAT",
		"AL. UJAZDOWSKIE", "PL. ZAMKOWY", "ŚWIĘTOJAŃSKA", "PIWNA", "PIEKARSKA", "PODWALE"]


## One plate at `centre` (local to `xf`), its faces looking at -z and +z. The name may come as the
## map writes it: it is drawn in capitals, the only letters the font has.
static func _street_plate(st: SurfaceTool, xf: Transform3D, centre: Vector3, name: String,
		lettered := true) -> void:
	var text := name.to_upper()
	var letters := PixelFont.width(text) * PLATE_PX_WIDE
	var w := letters + 0.3
	var ground := PLATE_BROWN if PLATE_BROWN_STREETS.has(text) else PLATE_NAVY
	var foot := centre.y - PLATE_HIGH * 0.5
	# The navy above and the red strip under it, edge to edge: no face of one lies on the other's.
	_xbox(st, xf, Vector3(centre.x, foot + (PLATE_HIGH + PLATE_STRIP) * 0.5, centre.z), Vector3(w, PLATE_HIGH - PLATE_STRIP, PLATE_DEEP), ground)
	_xbox(st, xf, Vector3(centre.x, foot + PLATE_STRIP * 0.5, centre.z), Vector3(w, PLATE_STRIP, PLATE_DEEP), Color("#c8282a"))
	if not lettered:
		return
	var b := xf.basis.orthonormalized()
	var top := centre.y + PLATE_HIGH * 0.5
	for side in [-1.0, 1.0]:
		# A reader on the `side` face: their right is -X on the -z face and +X on the +z one.
		var right: Vector3 = b * Vector3(side, 0, 0)
		var at: Vector3 = xf * Vector3(centre.x + side * -0.5 * letters, top, centre.z + side * (PLATE_DEEP * 0.5 + 0.015))
		PixelFont.add_merged_quads(st, text, at, right * (PLATE_PX_WIDE / PLATE_PX), Vector3.DOWN, PLATE_PX, Color("#f2f2ee"), FIXED)


## Krajobraz K2 (ul. Chmielna, 2026-11-02): a memorial stone, a rough grey granite boulder about
## 1.2 m wide and 0.95 m tall (two offset blocks and a cap), a dark bronze plaque on its -z face.
## Ali's stone by Pasaż Wiecha (August Agbola Browne, 2019). ~60 triangles.
static func add_memorial_stone(st: SurfaceTool, xf: Transform3D) -> void:
	var granite := Color("#8e8b86")
	_xbox(st, xf, Vector3(0, 0.38, 0), Vector3(1.2, 0.76, 0.8), granite)
	_xbox(st, xf, Vector3(0.12, 0.7, 0.05), Vector3(0.86, 0.5, 0.66), granite.lightened(0.08))
	_xbox(st, xf, Vector3(-0.05, 0.9, 0.08), Vector3(0.5, 0.12, 0.42), granite.darkened(0.06))
	_xbox(st, xf, Vector3(0.02, 0.56, -0.41), Vector3(0.56, 0.36, 0.03), Color("#5a4630"))
	_xbox(st, xf, Vector3(0.02, 0.56, -0.425), Vector3(0.46, 0.04, 0.01), Color("#b08d57"))


## R7: a city bike dock (a parody of the city's hire bikes): a row of `n` docked bikes, mint
## mudguards on grey frames, in grey stands, and a terminal post at the -x end with the word
## ROWERY (bikes) on its head. The bikes lean along x, the riders' side at -z. ~110 triangles a bike.
static func add_bike_dock(st: SurfaceTool, xf: Transform3D, n := 6, hire := true, compact := false,
		open_wheels := false) -> void:
	var grey := Color("#7c838b")
	var mint := Color("#3fbfa0") if hire else Color("#694c37")
	var tyre := Color("#24272b")
	for k in n:
		var z := (k - (n - 1) * 0.5) * 0.85
		_xbox(st, xf, Vector3(0.83 if compact else 0.75, 0.4, z), Vector3(0.1, 0.8, 0.12), grey)
		if open_wheels:
			_dock_bike(st, xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, z)), mint, tyre)
			continue
		for x: float in [-0.45, 0.45]:
			_xbox(st, xf, Vector3(x, 0.33, z), Vector3(0.66, 0.66, 0.05), tyre)
			if compact:
				st.set_color(Color("#bfc8ca"))
				st.set_uv(Vector2(FIXED, 0))
				for side: float in [-1.0, 1.0]:
					Models.box_face(st, xf * Vector3(x, 0.33, z + side * 0.054),
							xf.basis.x * 0.235, Vector3.UP * 0.235, xf.basis.z * side)
			else:
				_xbox(st, xf, Vector3(x, 0.33, z), Vector3(0.5, 0.5, 0.06), Color("#cfd3d6"))
		if compact:
			for x: float in [-0.45, 0.45]:
				st.set_color(mint)
				st.set_uv(Vector2(FIXED, 0))
				Models.box_face(st, xf * Vector3(x, 0.6815, z), xf.basis.x * 0.28, xf.basis.z * 0.08, Vector3.UP)
			_xbox(st, xf, Vector3(0, 0.72, z), Vector3(0.86, 0.075, 0.13), grey)
			_xbox(st, xf, Vector3(-0.2, 0.88, z), Vector3(0.22, 0.09, 0.16), tyre)
			_xbox(st, xf, Vector3(-0.2, 0.78, z), Vector3(0.063, 0.15, 0.063), grey)
			_xbox(st, xf, Vector3(0.54, 0.81, z), Vector3(0.067, 0.36, 0.08), grey)
			_xbox(st, xf, Vector3(0.54, 0.99, z), Vector3(0.12, 0.065, 0.44), grey)
		else:
			_xbox(st, xf, Vector3(0.0, 0.6, z), Vector3(0.9, 0.08, 0.07), grey)
			_xbox(st, xf, Vector3(-0.45, 0.68, z), Vector3(0.55, 0.06, 0.12), mint)
			_xbox(st, xf, Vector3(0.45, 0.68, z), Vector3(0.5, 0.06, 0.12), mint)
			_xbox(st, xf, Vector3(-0.2, 0.92, z), Vector3(0.2, 0.06, 0.14), tyre)
			_xbox(st, xf, Vector3(0.55, 1.0, z), Vector3(0.06, 0.06, 0.5), grey)
			if hire:
				_xbox(st, xf, Vector3(0.7, 0.9, z), Vector3(0.3, 0.22, 0.26), mint)
	if not hire:
		_xbox(st, xf, Vector3(0.83, 0.11, 0), Vector3(0.17, 0.22, n * 0.85), grey)
		return
	var end := -(n - 1) * 0.5 * 0.85 - 0.9
	if open_wheels:
		_xbox(st, xf, Vector3(0.4, 0.8, end), Vector3(0.32, 1.6, 0.26), grey.darkened(0.40))
		_xbox(st, xf, Vector3(0.4, 1.65, end), Vector3(0.44, 0.26, 0.46), mint)
		return
	_xbox(st, xf, Vector3(0.4, 0.9, end), Vector3(0.4, 1.8, 0.3), Color("#2b2f36"))
	if not compact:
		_xbox(st, xf, Vector3(0.4, 1.35, end), Vector3(0.42, 0.3, 0.2), Color("#9fe0c8"), LIT_WINDOW)
	_xbox(st, xf, Vector3(0.4, 1.86, end), Vector3(0.5, 0.22, 0.85), mint)
	if compact:
		return
	var px := 0.022
	var word := "ROWERY"
	var tw := PixelFont.width(word) * px
	var b := xf.basis.orthonormalized()
	PixelFont.add_quads(st, word, xf * Vector3(0.66, 1.86 + 0.11, end + tw * 0.5), b * Vector3.FORWARD, Vector3.DOWN, px,
			Color("#f2f2ee"), LIT_SIGN)


## Open wheel rims and a single frame read as hire bikes on a clear, open pavement.
static func _dock_bike(st: SurfaceTool, xf: Transform3D, paint: Color, tyre: Color) -> void:
	for x: float in [-0.46, 0.46]:
		var hub := Vector3(x, 0.32, 0)
		for i in 6:
			var a := Vector2.from_angle(i * TAU / 6.0 - PI * 0.5)
			var b := Vector2.from_angle((i + 1) * TAU / 6.0 - PI * 0.5)
			var u := Vector3(a.x, a.y, 0)
			var v := Vector3(b.x, b.y, 0)
			var back := Vector3.BACK * 0.04
			var pa := xf * (hub + u * 0.32 - back)
			var pb := xf * (hub + v * 0.32 - back)
			var qa := xf * (hub + u * 0.32 + back)
			var qb := xf * (hub + v * 0.32 + back)
			var n := xf.basis * (u + v).normalized()
			tri(st, pa, pb, qb, n, tyre)
			tri(st, pa, qb, qa, n, tyre)
			for side: float in [-1.0, 1.0]:
				var h := hub + back * side
				var normal := xf.basis.z * side
				tri(st, xf * (h + u * 0.32), xf * (h + v * 0.32), xf * (h + v * 0.25), normal, tyre)
				tri(st, xf * (h + u * 0.32), xf * (h + v * 0.25), xf * (h + u * 0.25), normal, tyre)
	_xbeam(st, xf, Vector3(-0.47, 0.32, 0), Vector3(-0.20, 0.78, 0), 0.055, 0.056, paint)
	_xbeam(st, xf, Vector3(-0.40, 0.56, 0), Vector3(0.48, 0.54, 0), 0.076, 0.074, paint)
	_xbeam(st, xf, Vector3(0.46, 0.32, 0), Vector3(0.56, 0.91, 0), 0.053, 0.055, paint.darkened(0.15))
	_xbox(st, xf, Vector3(-0.22, 0.80, 0), Vector3(0.25, 0.06, 0.13), tyre)
	_xbox(st, xf, Vector3(0.56, 0.92, 0), Vector3(0.07, 0.06, 0.38), tyre)


## R7: Warsaw's glass tram shelter, as the map's shared shelter (map_builder.gd) but into a
## street-prop mesh: a flat roof with a red edge, red posts, clear glass at the back and one end (only
## its rails and frosted bands are drawn, so the street shows through), a bench and a lit poster
## case. The tracks are on its -z side. ~280 triangles.
static func add_tram_shelter(st: SurfaceTool, xf: Transform3D) -> void:
	var glass := Color("#b8d3df")
	var graphite := Color("#33363b")
	var silver := Color("#a9aeb4")
	var red := Color("#c8282a")
	_xbox(st, xf, Vector3(0, 2.5, 0.08), Vector3(4.3, 0.12, 1.95), graphite)
	_xbox(st, xf, Vector3(0, 2.57, 0.08), Vector3(4.0, 0.03, 1.7), Color("#a7c2cf"))
	_xbox(st, xf, Vector3(0, 2.42, -0.92), Vector3(4.38, 0.16, 0.06), red)
	for y: float in [0.24, 2.28]:
		_xbox(st, xf, Vector3(0, y, 0.75), Vector3(3.9, 0.06, 0.05), silver)
	for y: float in [0.62, 1.42]:
		_xbox(st, xf, Vector3(0, y, 0.75), Vector3(3.85, 0.07, 0.02), glass)
		_xbox(st, xf, Vector3(-1.95, y, 0.17), Vector3(0.02, 0.07, 1.15), glass)
	for x: float in [-1.95, 0.0, 1.95]:
		_xbox(st, xf, Vector3(x, 1.25, 0.78), Vector3(0.09, 2.5, 0.09), red)
	_xbox(st, xf, Vector3(-1.95, 1.25, -0.42), Vector3(0.07, 2.5, 0.07), red)
	# The network map in the back, and the poster case at the end: a sun over a two-tone ground.
	_xbox(st, xf, Vector3(0.95, 1.3, 0.79), Vector3(0.9, 1.24, 0.05), graphite)
	_xbox(st, xf, Vector3(0.95, 1.3, 0.79), Vector3(0.8, 1.12, 0.13), Color("#e7e4d6"))
	_xbox(st, xf, Vector3(0.95, 1.42, 0.79), Vector3(0.5, 0.05, 0.21), Color("#3f74b5"))
	_xbox(st, xf, Vector3(1.95, 1.2, 0.12), Vector3(0.14, 1.95, 1.3), graphite)
	_xbox(st, xf, Vector3(1.95, 1.28, 0.12), Vector3(0.22, 1.55, 1.13), Color("#e8603f"), LIT_WINDOW)
	_xbox(st, xf, Vector3(1.95, 0.74, 0.12), Vector3(0.3, 0.42, 1.05), Color("#27566f"), LIT_WINDOW)
	_xbox(st, xf, Vector3(1.95, 1.54, 0.12), Vector3(0.3, 0.5, 0.5), Color("#f1e7cf"), LIT_WINDOW)
	_xbox(st, xf, Vector3(-0.2, 0.46, 0.5), Vector3(2.2, 0.06, 0.38), Color("#8a6a45"))
	for x: float in [-1.1, 0.7]:
		_xbox(st, xf, Vector3(x, 0.22, 0.5), Vector3(0.06, 0.44, 0.3), graphite)


const SIGN_FACE_SCALE := 1.20


## D-6 with the W-Z crossing board's dimensions and symbol. Scale the face at its mount.
static func add_road_sign(st: SurfaceTool, xf: Transform3D) -> void:
	_sign_post(st, xf, 2.7)
	var face := xf * Transform3D(Basis.from_scale(Vector3.ONE * SIGN_FACE_SCALE), Vector3(0, 2.45, 0))
	_xbox(st, face, Vector3.ZERO, Vector3(0.6, 0.6, 0.03) * SIGN_FACE_SCALE, Color("#1f5aa6"), Models.LIT_SIGN)
	tri(st, face * Vector3(-0.24, -0.22, -0.04), face * Vector3(0.24, -0.22, -0.04),
			face * Vector3(0, 0.242, -0.04), xf.basis * Vector3.FORWARD, Color("#ecebe6"), Models.LIT_SIGN)
	var ink := Color("#1b1b1d")
	_xbox(st, face, Vector3(0, -0.06, -0.07), Vector3(0.04, 0.16, 0.01) * SIGN_FACE_SCALE, ink)
	_xbox(st, face, Vector3(0, 0.06, -0.07), Vector3(0.05, 0.05, 0.01) * SIGN_FACE_SCALE, ink)
	_xbox(st, face, Vector3(0, -0.18, -0.07), Vector3(0.36, 0.03, 0.01) * SIGN_FACE_SCALE, ink)


static func _sign_post(st: SurfaceTool, xf: Transform3D, height: float) -> void:
	_xbox(st, xf, Vector3(0, height * 0.5, 0.06), Vector3(0.07, height, 0.07), Color("#7b8087"))


## A stop post (a tram or bus stop's pole): a 2.6 m grey pole, a round yellow-green plate facing the
## street and a timetable box under it. ~70 triangles.
static func add_stop_post(st: SurfaceTool, xf: Transform3D) -> void:
	_xbox(st, xf, Vector3(0, 1.3, 0), Vector3(0.08, 2.6, 0.08), Color("#5d6168"))
	_xbox(st, xf, Vector3(0, 2.5, -0.06), Vector3(0.5, 0.5, 0.04), Color("#c9d94a"))
	_xbox(st, xf, Vector3(0, 2.5, -0.09), Vector3(0.3, 0.3, 0.03), Color("#2b2f36"))
	_xbox(st, xf, Vector3(0, 1.75, -0.08), Vector3(0.4, 0.55, 0.05), Color("#eeeadc"))


## A tram-stop bench (ławka): a 1.8 m slatted seat and back on two graphite feet, the back to
## +z (away from the street), like the stop kits. ~60 triangles.
static func add_stop_bench(st: SurfaceTool, xf: Transform3D, wood := Color("#8a6a45")) -> void:
	var graphite := Color("#33363b")
	_xbox(st, xf, Vector3(0, 0.46, 0.0), Vector3(1.8, 0.06, 0.42), wood)
	_xbox(st, xf, Vector3(0, 0.78, 0.22), Vector3(1.8, 0.34, 0.05), wood)
	for x in [-0.78, 0.78]:
		_xbox(st, xf, Vector3(x, 0.22, 0.0), Vector3(0.07, 0.44, 0.4), graphite)
		_xbox(st, xf, Vector3(x, 0.6, 0.22), Vector3(0.07, 0.6, 0.07), graphite)


## A ticket machine (BILETY, tickets): a 1.7 m grey-and-yellow box with a lit screen and the word in
## pixel letters on its head. ~120 triangles.
static func add_ticket_machine(st: SurfaceTool, xf: Transform3D) -> void:
	_xbox(st, xf, Vector3(0, 0.85, 0), Vector3(0.6, 1.7, 0.45), Color("#6d7076"))
	_xbox(st, xf, Vector3(0, 1.25, -0.23), Vector3(0.4, 0.3, 0.03), Color("#9fe0c8"), LIT_WINDOW)
	_xbox(st, xf, Vector3(0, 0.85, -0.23), Vector3(0.4, 0.12, 0.03), Color("#e6c23a"))
	_xbox(st, xf, Vector3(0, 1.62, -0.23), Vector3(0.52, 0.16, 0.03), Color("#e6c23a"))
	var px := 0.025
	var word := "BILETY"
	var tw := PixelFont.width(word) * px
	PixelFont.add_quads(st, word, xf * Vector3(tw * 0.5, 1.62 + (PixelFont.BODY + 3.5) * px * 0.5, -0.26),
			xf.basis.orthonormalized() * Vector3.LEFT, Vector3.DOWN, px, Color("#2b2f36"), LIT_SIGN)


## A car park's sign (D-18): a blue square with a white P on a 2.4 m grey pole, the plate towards -z.
## ~60 triangles.
static func add_parking_sign(st: SurfaceTool, xf: Transform3D) -> void:
	_xbox(st, xf, Vector3(0, 1.2, 0), Vector3(0.07, 2.4, 0.07), Color("#7c8087"))
	_xbox(st, xf, Vector3(0, 2.3, -0.05), Vector3(0.72, 0.72, 0.03), Color("#f2f2ee"))
	_xbox(st, xf, Vector3(0, 2.3, -0.075), Vector3(0.64, 0.64, 0.03), Color("#1f5fae"))
	var px := 0.07
	PixelFont.add_quads(st, "P", xf * Vector3(PixelFont.width("P") * px * 0.5, 2.3 + (PixelFont.BODY + 3.5) * px * 0.5, -0.1),
			xf.basis.orthonormalized() * Vector3.LEFT, Vector3.DOWN, px, Color("#f2f2ee"), FIXED)


## A parking meter (parkomat): a dark 1.5 m post box with a lit screen and a blue P band, front to
## -z. ~50 triangles.
static func add_parking_meter(st: SurfaceTool, xf: Transform3D) -> void:
	_xbox(st, xf, Vector3(0, 0.75, 0), Vector3(0.34, 1.5, 0.26), Color("#3a3e44"))
	_xbox(st, xf, Vector3(0, 1.2, -0.14), Vector3(0.22, 0.22, 0.03), Color("#8fd6ff"), LIT_WINDOW)
	_xbox(st, xf, Vector3(0, 1.6, 0), Vector3(0.38, 0.22, 0.3), Color("#1f5fae"))


## An ice-cream cart (LODY, ice cream): a white box on two wheels with a striped awning on two
## posts and the word on a board; 1.6 m wide. ~200 triangles.
static func add_ice_cream_cart(st: SurfaceTool, xf: Transform3D, awning: Color) -> void:
	var cream := Color("#f4efe2")
	_xbox(st, xf, Vector3(0, 0.75, 0), Vector3(1.6, 0.9, 1.0), cream)
	_xbox(st, xf, Vector3(0, 1.22, -0.05), Vector3(1.5, 0.06, 0.9), Color("#9db4d8"))
	for x: float in [-0.85, 0.85]:
		_xbox(st, xf, Vector3(x, 0.3, 0.1), Vector3(0.08, 0.6, 0.6), Color("#2b2f36"))
		_xbox(st, xf, Vector3(x * 0.55, 1.65, -0.45), Vector3(0.05, 1.0, 0.05), Color("#3a3b3f"))
	for k in 5:
		_xbox(st, xf, Vector3(-0.8 + k * 0.4, 2.2 + (0.04 if k % 2 == 0 else 0.0), -0.1), Vector3(0.4, 0.05, 1.4), awning if k % 2 == 0 else cream)
	_xbox(st, xf, Vector3(0, 0.95, -0.52), Vector3(1.0, 0.3, 0.03), awning.lightened(0.2))
	var px := 0.06
	var word := "LODY"
	var tw := PixelFont.width(word) * px
	PixelFont.add_quads(st, word, xf * Vector3(tw * 0.5, 0.95 + (PixelFont.BODY + 3.5) * px * 0.5, -0.55),
			xf.basis.orthonormalized() * Vector3.LEFT, Vector3.DOWN, px, Color("#2b2f36"), LIT_SIGN)


## A flat dark quad 2 cm over the paving, `half` (x, z) metres each way: the contact shadow of a
## tall prop whose mesh casts no sun shadow (street_details.gd draws it under kiosks, stalls,
## cafés, carts and columns). 2 triangles.
static func add_contact_pad(st: SurfaceTool, xf: Transform3D, half: Vector2) -> void:
	_xbox(st, xf, Vector3(0, 0.02, 0), Vector3(half.x * 2.0, 0.02, half.y * 2.0), Color("#6f6b68"))


## Skwer Linearny na Złotej (2026-11-02): a free-standing pale stone block on the lawn (people sit
## on them), `size` metres: the block, a slightly smaller top course set off it, chamfered by a
## turned middle course so it reads as cut stone, not a crate. 36 triangles.
static func add_stone_block(st: SurfaceTool, xf: Transform3D, size: Vector3, stone: Color) -> void:
	_xbox(st, xf, Vector3(0, size.y * 0.4, 0), Vector3(size.x, size.y * 0.8, size.z), stone)
	_xbox(st, xf, Vector3(0, size.y * 0.9, 0), Vector3(size.x * 0.88, size.y * 0.2, size.z * 0.88), stone.lightened(0.06))
	var turn := Basis(Vector3.UP, 0.12)
	obox(st, xf * Vector3(0.04, size.y * 0.5, 0), (xf.basis * turn).orthonormalized(),
			Vector3(size.x * 0.96, size.y * 0.7, size.z * 1.02), stone.darkened(0.04))


## A long park bench (Złota's square): `length` m of larch slats on three grey concrete feet, a low
## back on the +z side. ~60 triangles.
static func add_long_bench(st: SurfaceTool, xf: Transform3D, length: float) -> void:
	var concrete := Color("#a9a69e")
	var wood := Color("#a8743f")
	var feet := maxi(2, ceili(length / 2.2) + 1)
	for k in feet:
		var x := (k / float(feet - 1) - 0.5) * (length - 0.4)
		_xbox(st, xf, Vector3(x, 0.2, 0), Vector3(0.22, 0.4, 0.55), concrete)
	_xbox(st, xf, Vector3(0, 0.44, 0), Vector3(length, 0.08, 0.6), wood)
	_xbox(st, xf, Vector3(0, 0.72, 0.27), Vector3(length, 0.34, 0.06), wood.darkened(0.08))


## The rock fountain's water: a thin pale jet and the foam round its foot. 24 triangles.
static func add_spout(st: SurfaceTool, xf: Transform3D) -> void:
	var water := Color("#dfeef4")
	_xbox(st, xf, Vector3(0, 0.55, 0), Vector3(0.12, 1.1, 0.12), water)
	_xbox(st, xf, Vector3(0, 0.25, 0), Vector3(0.5, 0.5, 0.5), water.darkened(0.05))


## A slim park lamp (Złota's square): a 4.6 m graphite pole and a flat round head that glows warm
## white when the city's lights are on (LIT_SIGN). No light pool of its own (lights.bin is baked).
## 36 triangles.
static func add_park_lamp(st: SurfaceTool, xf: Transform3D) -> void:
	var pole := Color("#33373c")
	_xbox(st, xf, Vector3(0, 0.15, 0), Vector3(0.3, 0.3, 0.3), pole)
	_xbox(st, xf, Vector3(0, 2.35, 0), Vector3(0.1, 4.4, 0.1), pole)
	_xbox(st, xf, Vector3(0, 4.62, 0), Vector3(0.62, 0.14, 0.62), pole)
	_xbox(st, xf, Vector3(0, 4.52, 0), Vector3(0.5, 0.06, 0.5), Color("#fff1d0"), LIT_SIGN)
