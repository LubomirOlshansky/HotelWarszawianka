extends RefCounted
## Colourful cars for the reels that could drive in the game too (F, 2026-12-23: detailed but low-poly,
## players must be able to meet what a reel shows, and it has to read from the reel's distance). One flat
## mesh each in the game's own material, from one data file, game/data/show_cars/ID.json:
##
##   body    stations nose to tail: [z, half width, sill y, crease y, wing-top y, middle y (, dip between the wings)]
##   cabin   stations: [z, half foot, foot y, half roof, roof y]
##   wheels  per axle [front, rear]: axle z, r, wide, flare (how far the arch stands out); rim and flare_ink,
##           spokes (0: a plain steel wheel), spoke (its half width), or holes: an alloy with that many
##           dark windows and a polished lip; sides, rim_r (of the tyre's), gap (tyre to arch), sill, steps
##   marks   colour laid on the shell, seen from `on` (side, left, right, top, front, back): a convex polygon in metres
##           ((z, y), (x, z) or (x, y)), "mx" for both halves, "lamp": "head" or "tail"
##   text    big block digits laid the same way: t, on, at, h, ink
##   add     solid extras: box (at, size, turn), disc (at, out, r, deep, ring, inner), cone (at, out, r, long),
##           wing (z, y, half, chord, foot, end)
##   inks    names for colours; paints: other sets of them, "calm" for a street that is loud already
##
## Fit it to a car 40 pixels long: one strong shape, two or three colours, parts no thinner than 15 cm.

const Models := preload("res://scripts/models.gd")
const DIR := "res://data/show_cars/"
## Over a car's shell, per layer of marks.
const LIFT := 0.005
## 3 x 5 block digits, a row a string.
const DIGITS := {"0": ["###", "#.#", "#.#", "#.#", "###"], "1": [".#.", "##.", ".#.", ".#.", "###"], "2": ["###", "..#", "###", "#..", "###"],
	"3": ["###", "..#", "###", "..#", "###"], "4": ["#.#", "#.#", "###", "..#", "..#"], "5": ["###", "#..", "###", "..#", "###"],
	"6": ["###", "#..", "###", "#.#", "###"], "7": ["###", "..#", "..#", "..#", "..#"], "8": ["###", "#.#", "###", "#.#", "###"],
	"9": ["###", "#.#", "###", "..#", "###"]}

static var _meshes := {}


static func ids() -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(DIR):
		if f.ends_with(".json"):
			out.append(f.get_basename())
	return out


## The car's mesh, nose at -z, standing on y = 0, for Models.material(). "rauta:calm" is the same car in
## another of its paints. Built once.
static func mesh(id: String) -> ArrayMesh:
	if not _meshes.has(id):
		var spec: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + id.get_slice(":", 0) + ".json"))
		var paint := id.get_slice(":", 1) if ":" in id else ""
		if not spec is Dictionary or (paint != "" and not spec.get("paints", {}).has(paint)):
			push_error("show_cars: no car %s" % id)
			return null
		if paint != "":
			(spec["inks"] as Dictionary).merge(spec["paints"][paint], true)
		_meshes[id] = _build(spec)
	return _meshes[id]


static func _build(spec: Dictionary) -> ArrayMesh:
	var s := Models.Shape.new()
	var inks: Dictionary = spec["inks"]
	var body: Array = spec["body"]
	_shell(s, _body_rings(body), _fin(inks, "paint"))
	_shell(s, _cabin_rings(spec["cabin"]), _fin(inks, "roof" if inks.has("roof") else "paint"))
	var shell := s.pos.size()
	for m: Dictionary in spec.get("marks", []):
		for flip: float in ([1.0, -1.0] if m.get("mx", false) else [1.0]):
			var poly := PackedVector2Array()
			for p: Array in m["p"]:
				poly.append(Vector2(p[0] * flip, p[1]))
			_mark(s, shell, str(m["on"]), poly, _fin(inks, str(m["ink"]), str(m.get("lamp", ""))), LIFT * int(m.get("up", 1)))
	for t: Dictionary in spec.get("text", []):
		_digits(s, shell, t, _fin(inks, str(t["ink"])))
	_wheels(s, spec["wheels"], body, inks)
	for d: Dictionary in spec.get("add", []):
		for flip: float in ([1.0, -1.0] if d.get("mx", false) else [1.0]):
			_add(s, d, flip, inks)
	return s.mesh(true)


static func _fin(inks: Dictionary, ink: String, lamp := "") -> Array:
	var c := Color(str(inks.get(ink, ink)))
	return Models.fin(c, Models.HEAD_LAMP if lamp == "head" else Models.TAIL_LAMP if lamp == "tail" else Models.FIXED)


# ---- the shell ----

## Each ring from the right sill over the top to the left one.
static func _body_rings(body: Array) -> Array[PackedVector3Array]:
	var rings: Array[PackedVector3Array] = []
	for b: Array in body:
		var z: float = b[0]
		var w: float = b[1]
		var half := [Vector2(w * 0.93, b[2]), Vector2(w, b[3]), Vector2(w * 0.90, b[4]), Vector2(w * 0.58, float(b[4]) - (float(b[6]) if b.size() > 6 else 0.0)), Vector2(0.0, b[5])]
		rings.append(_whole(half, z))
	return rings


static func _cabin_rings(cabin: Array) -> Array[PackedVector3Array]:
	var rings: Array[PackedVector3Array] = []
	for c: Array in cabin:
		var rise: float = maxf(float(c[4]) - float(c[2]), 0.0)
		var edge := minf(0.07, rise * 0.4)
		var half := [Vector2(c[1], c[2]), Vector2(lerpf(c[1], c[3], 0.93 if rise > 0.0 else 0.0), float(c[2]) + rise - edge), Vector2(float(c[3]) - edge * 0.9, c[4]), Vector2(0.0, float(c[4]) + edge * 0.3)]
		if rise == 0.0:
			half = [Vector2(c[1], c[2]), Vector2(c[1], c[2]), Vector2(float(c[1]) * 0.9, float(c[2]) + 0.004), Vector2(0.0, float(c[2]) + 0.012)]
		rings.append(_whole(half, c[0]))
	return rings


static func _whole(half: Array, z: float) -> PackedVector3Array:
	var ring := PackedVector3Array()
	for p: Vector2 in half:
		ring.append(Vector3(p.x, p.y, z))
	for i in range(half.size() - 2, -1, -1):
		ring.append(Vector3(-half[i].x, half[i].y, z))
	return ring


static func _shell(s: Models.Shape, rings: Array[PackedVector3Array], f: Array) -> void:
	for i in rings.size() - 1:
		var a := rings[i]
		var b := rings[i + 1]
		var core := Vector3(0.0, a[0].y, (a[0].z + b[0].z) * 0.5)
		for k in a.size() - 1:
			var mid := (a[k] + a[k + 1] + b[k] + b[k + 1]) * 0.25
			# The outward side of a face: away from the car's axis, and ahead or behind where it slopes.
			var n := (b[k] - a[k + 1]).cross(b[k + 1] - a[k])
			if n.dot(mid - core) < 0.0:
				n = -n
			if n.length_squared() > 1e-10:
				s.quad_flat(a[k], a[k + 1], b[k + 1], b[k], f, n)
	for end in [0, rings.size() - 1]:
		var r := rings[end]
		for k in range(1, r.size() - 1):
			s.tri(r[0], r[k], r[k + 1], f, Vector3(0, 0, -1 if end == 0 else 1))


# ---- colour on the shell ----

## The polygon laid on every face of the shell that looks its way: cut to each triangle, so it folds with the car.
static func _mark(s: Models.Shape, shell: int, on: String, poly: PackedVector2Array, f: Array, lift: float) -> void:
	if on == "side":
		_mark(s, shell, "left", poly, f, lift)
		_mark(s, shell, "right", poly, f, lift)
		return
	var look: Vector3 = {"left": Vector3.LEFT, "right": Vector3.RIGHT, "top": Vector3.UP, "front": Vector3.FORWARD, "back": Vector3.BACK}[on]
	if Geometry2D.is_polygon_clockwise(poly):
		poly.reverse()
	for i in range(0, shell, 3):
		# The triangle's own plane: its shading normal is shared with the other half of a slightly bent panel.
		var n := (s.pos[i + 1] - s.pos[i]).cross(s.pos[i + 2] - s.pos[i]).normalized()
		n = -n if n.dot(s.nrm[i]) < 0.0 else n
		if n.dot(look) < 0.35:
			continue
		var tri := PackedVector2Array()
		for k in 3:
			tri.append(_flat(s.pos[i + k], on))
		if Geometry2D.is_polygon_clockwise(tri):
			tri.reverse()
		for piece in Geometry2D.intersect_polygons(tri, poly):
			if piece.size() < 3 or _area(piece) < 1e-5:
				continue
			var at := PackedVector3Array()
			for q in piece:
				at.append(_back(q, on, s.pos[i], n) + look * lift)  # one way for the whole mark, so no seam opens at a fold
			s._flat = s.nrm[i]
			for k in range(1, at.size() - 1):
				s.tri(at[0], at[k], at[k + 1], f, n)
			s._flat = Vector3.ZERO


static func _area(p: PackedVector2Array) -> float:
	var sum := 0.0
	for i in p.size():
		sum += p[i].cross(p[(i + 1) % p.size()])
	return absf(sum) * 0.5


static func _flat(p: Vector3, on: String) -> Vector2:
	if on in ["left", "right"]:
		return Vector2(p.z, p.y)
	return Vector2(p.x, p.z) if on == "top" else Vector2(p.x, p.y)


## The point of the face's plane that shows at q.
static func _back(q: Vector2, on: String, p: Vector3, n: Vector3) -> Vector3:
	if on in ["left", "right"]:
		return Vector3(p.x - (n.y * (q.y - p.y) + n.z * (q.x - p.z)) / n.x, q.y, q.x)
	if on == "top":
		return Vector3(q.x, p.y - (n.x * (q.x - p.x) + n.z * (q.y - p.z)) / n.y, q.y)
	return Vector3(q.x, q.y, p.z - (n.x * (q.x - p.x) + n.y * (q.y - p.y)) / n.z)


## Block digits: runs of cells in a row are one strip.
static func _digits(s: Models.Shape, shell: int, t: Dictionary, f: Array) -> void:
	var text := str(t["t"])
	var cell := float(t["h"]) / 5.0
	var on := str(t["on"])
	for side: String in (["left", "right"] if on == "side" else [on]):
		# Which way the reader's right runs in the view's own axes (a roof is read from behind the car).
		var dir := -1.0 if side == "right" or side == "front" else 1.0
		var wide := (text.length() * 4 - 1) * cell
		for i in text.length():
			for bar: Rect2i in _bars(DIGITS[text[i]]):
				var up := -1.0 if side == "top" else 1.0
				var x0 := (-wide * 0.5 + (i * 4 + bar.position.x) * cell) * dir
				var x1 := x0 + bar.size.x * cell * dir
				var y0 := (2.5 - bar.position.y) * cell * up
				var y1 := y0 - bar.size.y * cell * up
				var at := Vector2(t["at"][0], t["at"][1])
				_mark(s, shell, side, PackedVector2Array([at + Vector2(x0, y0), at + Vector2(x1, y0), at + Vector2(x1, y1), at + Vector2(x0, y1)]), f, LIFT * 3)


## A digit's cells as few rectangles: each takes the longer way, down or across.
static func _bars(rows: Array) -> Array[Rect2i]:
	var left := {}
	for r in 5:
		for c in 3:
			if str(rows[r])[c] == "#":
				left[Vector2i(c, r)] = true
	var out: Array[Rect2i] = []
	while not left.is_empty():
		var best := Rect2i()
		for from: Vector2i in left:
			for step: Vector2i in [Vector2i.DOWN, Vector2i.RIGHT]:
				var n := 1
				while left.has(from + step * n):
					n += 1
				if n > maxi(best.size.x, best.size.y):
					best = Rect2i(from, Vector2i.ONE + step * (n - 1))
		for x in best.size.x:
			for y in best.size.y:
				left.erase(best.position + Vector2i(x, y))
		out.append(best)
	return out


# ---- wheels and arches ----

static func _width_at(body: Array, z: float) -> float:
	for i in body.size() - 1:
		if z <= float(body[i + 1][0]):
			return lerpf(body[i][1], body[i + 1][1], clampf(inverse_lerp(body[i][0], body[i + 1][0], z), 0.0, 1.0))
	return body[-1][1]


static func _wheels(s: Models.Shape, w: Dictionary, body: Array, inks: Dictionary) -> void:
	# Rounder, bigger rims in tight arches make a car look tuned and not like a toy.
	var sides := int(w.get("sides", 8))
	var tyre := Models.fin(Models.TYRE)
	var well := Models.fin(Models.WELL)
	var rim := _fin(inks, str(w.get("rim", "#d5d8dc")))
	var flare := _fin(inks, str(w.get("flare_ink", "paint")))
	for i in 2:
		var z: float = w["axle"][i]
		var r: float = w["r"][i]
		var wide: float = w["wide"][i]
		var skin := _width_at(body, z)
		var reach: float = float(w["flare"][i])
		var out := skin + reach - (0.015 if not w.has("holes") else 0.0)
		for side: float in [-1.0, 1.0]:
			var ring: Array[Vector2] = []
			for k in sides:
				var a := TAU * (k + 0.5) / sides - PI * 0.5
				ring.append(Vector2(cos(a), sin(a)))
			var hub := r * cos(PI / sides)
			var at := func(x: float, k: int, scale: float) -> Vector3:
				return Vector3(x * side, hub + ring[k % sides].y * scale, z + ring[k % sides].x * scale)
			var face := Vector3(side, 0, 0)
			var rr := r * float(w.get("rim_r", 0.70))
			for k in sides:
				var mid := (ring[k] + ring[(k + 1) % sides]) * 0.5
				if mid.y < 0.6:  # the top of the tread is up in the arch
					s.quad(at.call(out - wide, k, r), at.call(out, k, r), at.call(out, k + 1, r), at.call(out - wide, k + 1, r), tyre, Vector3(0, mid.y, mid.x))
				s.quad(at.call(out, k, r), at.call(out, k + 1, r), at.call(out - 0.004, k + 1, rr), at.call(out - 0.004, k, rr), tyre, face)
			if not w.has("holes"):
				for k in range(1, sides - 1):
					s.tri(at.call(out - 0.05, 0, rr), at.call(out - 0.05, k, rr), at.call(out - 0.05, k + 1, rr), well, face)
			# A few broad spokes: a wheel from far away, not a pattern.
			var spokes := int(w.get("spokes", 5))
			var holes := int(w.get("holes", 0))
			if holes > 0:  # a polished lip round a dished alloy with dark windows
				spokes = 0
				var lip_ink := _fin(inks, str(w.get("lip_ink", "chrome")))
				for k in sides:
					s.quad(at.call(out + 0.004, k, rr), at.call(out + 0.004, k + 1, rr), at.call(out - 0.012, k + 1, rr * 0.86), at.call(out - 0.012, k, rr * 0.86), lip_ink, face)
				for k in range(1, sides - 1):
					s.tri(at.call(out - 0.012, 0, rr * 0.86), at.call(out - 0.012, k, rr * 0.86), at.call(out - 0.012, k + 1, rr * 0.86), rim, face)
				var c := Vector3((out - 0.005) * side, hub, z)
				for k in holes:
					var a := TAU * k / holes + PI * 0.5
					var dir := Vector3(0, sin(a), cos(a)) * rr
					var across := Vector3(0, cos(a), -sin(a)) * rr * float(w.get("hole", 0.17))
					s.quad(c + dir * 0.36 - across * 0.35, c + dir * 0.36 + across * 0.35, c + dir * 0.76 + across, c + dir * 0.76 - across, well, face)
			elif spokes == 0:  # a plain steel wheel
				for k in range(1, sides - 1):
					s.tri(at.call(out - 0.02, 0, rr * 0.92), at.call(out - 0.02, k, rr * 0.92), at.call(out - 0.02, k + 1, rr * 0.92), rim, face)
				s.quad(at.call(out - 0.012, 0, rr * 0.38), at.call(out - 0.012, 2, rr * 0.38), at.call(out - 0.012, 4, rr * 0.38), at.call(out - 0.012, 6, rr * 0.38), well, face)
			for k in spokes:
				var a := TAU * k / spokes + PI * 0.5
				var dir := Vector3(0, sin(a), cos(a))
				var across := Vector3(0, cos(a), -sin(a)) * rr * float(w.get("spoke", 0.20))
				var c := Vector3(out * side, hub, z)
				s.quad(c - across - face * 0.02, c + across - face * 0.02, c + dir * rr + across * 1.25 - face * 0.008, c + dir * rr - across * 1.25 - face * 0.008, rim, face)
			# The dark opening, and the arch standing out over it.
			var ar := r + float(w.get("gap", 0.055))
			var sill: float = w.get("sill", 0.225)
			var a0 := asin(clampf((sill - hub) / ar, -1.0, 1.0))
			var steps := int(w.get("steps", 5))
			var arc: Array[Vector2] = []
			for k in steps + 1:
				var a := lerpf(a0, PI - a0, float(k) / steps)
				arc.append(Vector2(cos(a), sin(a)))
			var p := func(x: float, k: int, rad: float) -> Vector3:
				return Vector3(x * side, hub + arc[k].y * rad, z + arc[k].x * rad)
			for k in range(1, steps):
				s.tri(p.call(skin + 0.004, 0, ar), p.call(skin + 0.004, k, ar), p.call(skin + 0.004, k + 1, ar), well, face)
			if reach > 0.03:
				var lip := ar + float(w.get("lip", 0.075))
				for k in steps:
					var up := Vector3(0, arc[k].y + arc[k + 1].y, arc[k].x + arc[k + 1].x)
					s.quad(p.call(skin + reach, k, ar), p.call(skin + reach, k + 1, ar), p.call(skin + reach, k + 1, lip), p.call(skin + reach, k, lip), flare, face)
					s.quad(p.call(skin + reach, k, lip), p.call(skin + reach, k + 1, lip), p.call(skin - 0.03, k + 1, lip + reach * 0.9), p.call(skin - 0.03, k, lip + reach * 0.9), flare, up + face)


# ---- extras ----

static func _add(s: Models.Shape, d: Dictionary, flip: float, inks: Dictionary) -> void:
	var f := _fin(inks, str(d["ink"]), str(d.get("lamp", "")))
	match str(d["k"]):
		"box":
			var turn: Array = d.get("turn", [0, 0, 0])
			s.xform = Transform3D(Basis.from_euler(Vector3(deg_to_rad(turn[0]), deg_to_rad(turn[1]) * flip, deg_to_rad(turn[2]) * flip)), Vector3(d["at"][0] * flip, d["at"][1], d["at"][2]))
			s.box(Vector3.ZERO, Vector3(d["size"][0], d["size"][1], d["size"][2]), f, d.get("bottom", false))
			s.xform = Transform3D.IDENTITY
		"disc":
			var out := Vector3(d["out"][0] * flip, d["out"][1], d["out"][2]).normalized()
			_disc(s, Vector3(d["at"][0] * flip, d["at"][1], d["at"][2]), out, d["r"], float(d.get("deep", 0.05)), _fin(inks, str(d.get("ring", d["ink"]))), f, float(d.get("inner", 0.8)))
		"cone":
			var axis := Vector3(d["out"][0] * flip, d["out"][1], d["out"][2]).normalized()
			_cone(s, Vector3(d["at"][0] * flip, d["at"][1], d["at"][2]), axis, d["r"], d["long"], f)
		"wing":
			_wing(s, d, inks)
		_:
			push_error("show_cars: no such extra: %s" % d["k"])


## A short drum of eight sides standing on the shell: a round lamp, a spare tyre, a roof light.
static func _disc(s: Models.Shape, at: Vector3, out: Vector3, r: float, deep: float, ring: Array, face: Array, inner: float) -> void:
	var u := out.cross(Vector3.UP if absf(out.y) < 0.9 else Vector3.RIGHT).normalized()
	var v := out.cross(u)
	for k in 8:
		var a := u * cos(TAU * (k + 0.5) / 8.0) + v * sin(TAU * (k + 0.5) / 8.0)
		var b := u * cos(TAU * (k + 1.5) / 8.0) + v * sin(TAU * (k + 1.5) / 8.0)
		s.quad(at + a * r, at + b * r, at + b * r - out * deep, at + a * r - out * deep, ring, a + b)
		if inner < 1.0:
			s.quad(at + a * r, at + b * r, at + b * r * inner, at + a * r * inner, ring, out)
		s.tri(at, at + a * r * inner, at + b * r * inner, face, out)


## Six sides to a point, open at the foot's inside: a fir tree on a roof.
static func _cone(s: Models.Shape, at: Vector3, axis: Vector3, r: float, long: float, f: Array) -> void:
	var u := axis.cross(Vector3.UP if absf(axis.y) < 0.9 else Vector3.RIGHT).normalized()
	var v := axis.cross(u)
	for k in 6:
		var a := u * cos(TAU * k / 6.0) + v * sin(TAU * k / 6.0)
		var b := u * cos(TAU * (k + 1) / 6.0) + v * sin(TAU * (k + 1) / 6.0)
		s.tri(at + a * r, at + b * r, at + axis * long, f, a + b + axis * r / long)
		s.tri(at, at + a * r, at + b * r, f, -axis)


static func _wing(s: Models.Shape, d: Dictionary, inks: Dictionary) -> void:
	var f := _fin(inks, str(d["ink"]))
	var leg := _fin(inks, str(d.get("leg", "#17181a")))
	var z: float = d["z"]
	var y: float = d["y"]
	var half: float = d["half"]
	var chord: float = d["chord"]
	s.xform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(float(d.get("tilt", -8.0)))), Vector3(0, y, z))
	s.box(Vector3.ZERO, Vector3(half * 2.0, 0.055, chord), f, true)
	for side: float in [-1.0, 1.0]:
		s.box(Vector3(side * half, 0.0, 0.0), Vector3(0.06, float(d.get("end", 0.26)), chord * 1.15), _fin(inks, str(d.get("end_ink", d["ink"]))), true)
	s.xform = Transform3D.IDENTITY
	var foot: float = d["foot"]
	for side: float in [-1.0, 1.0]:
		s.box(Vector3(side * half * 0.55, (foot + y) * 0.5, z), Vector3(0.07, y - foot, chord * 0.45), leg)
