extends RefCounted
## Warsaw's two low-floor trams use three meshes with four visible joints. CLASSIC has a
## rounded red roof edge and SMILE a yellow arch around its glass. The two high-floor pairs
## keep their flat ends, two coupled bodies and grey roofs. Each car uses one actor surface.

const Models := preload("res://scripts/models.gd")
const OldTram := preload("res://scripts/old_tram.gd")

enum Kind { CLASSIC, SMILE, PAIR, PAIR_NEW }

## The old pair's car length (m) and its coupler gap.
const PAIR_CAR := 13.5
const PAIR_JOINT := 0.9

const YELLOW := Color("#f2bf1a")
const RED := Color("#c8262b")
const ROOF_GREY := Color("#8d8a84")


static var _made := {}


## The meshes of kind `kind`, front car first (made once; the same objects every call).
static func meshes(kind: Kind) -> Array:
	if not _made.has(kind):
		match kind:
			Kind.SMILE:
				_made[kind] = [smile_mesh(0), smile_mesh(1), smile_mesh(2)]
			Kind.PAIR:
				_made[kind] = [pair_mesh(false, true), pair_mesh(false, false)]
			Kind.PAIR_NEW:
				_made[kind] = [pair_mesh(true, true), pair_mesh(true, false)]
			_:
				_made[kind] = [Models.tram_mesh(true), Models.tram_mesh(false), Models.tram_mesh(true, true)]
	return _made[kind]


## The parody name of a kind, for the logs and the checks.
static func label(kind: Kind) -> String:
	return ["ŻÓŁTY", "UŚMIECH", "AKWARIUM", "AKWARIUM NOWE"][kind]


## SMILE shares the low-floor shell and has its own glazing, arch and apron.
static func smile_mesh(part: int) -> ArrayMesh:
	return Models._low_floor_tram(part != 1, part == 2, true)


## The rave tram places trim on both the upright chin and the raked face of its own shell.
static func _lift_pane(s: Models.Shape, a: Vector2, b: Vector2, y0: float, y1: float,
		f: Array, margin: float, lift: float) -> void:
	s.pane(_pair_wall(a, b, y0, y1), margin, 1.0 - margin, 0, 1, f, lift)


## Place a rave pane at actual heights along the windscreen rake.
static func _rake_pane(s: Models.Shape, a: Vector2, b: Vector2, top_a: Vector2, top_b: Vector2,
		y0: float, y1: float, f: Array, margin: float, lift: float) -> void:
	var face := _pair_wall(a, b, 1.0, 2.96)
	face[2] = Vector3(top_b.x, 2.96, top_b.y)
	face[3] = Vector3(top_a.x, 2.96, top_a.y)
	s.pane(face, margin, 1.0 - margin, (y0 - 1.0) / 1.96, (y1 - 1.0) / 1.96, f, lift)


## The high-floor pair has a tall black window band. Only the rebuilt body has a yellow
## roof hood and a black front apron, which replaces the red panel on those facets.
static func pair_mesh(rebuilt: bool, lead: bool) -> ArrayMesh:
	var s := Models.Shape.new()
	var yellow := Models.fin(YELLOW)
	var red := Models.fin(RED)
	var dark := Models.fin(Color("#141416"))
	var roof := Models.fin(ROOF_GREY)
	var glass := Models.fin(Models.PANE_BLUE, Models.LIT_WINDOW)
	var w := 1.2
	var hl := PAIR_CAR * 0.5
	var n := 6
	var rf := 0.50 if rebuilt else 0.34
	var rb := 0.30
	var ol := OldTram._outline(w, hl, rf, rb, n)
	var foot := OldTram._inset(ol, 0.08)
	OldTram._band(s, foot, ol, 0.32, 0.50, dark)
	var r1 := OldTram._inset(ol, 0.10)
	var r2 := OldTram._inset(ol, 0.30)
	OldTram._band(s, ol, r1, 3.0, 3.12, roof)
	OldTram._band(s, r1, r2, 3.12, 3.18, roof)
	OldTram._cap(s, r2, 3.18, roof)
	for i in range(1, foot.size() - 1):
		s.tri(Models._tram_at(foot[0], 0.32), Models._tram_at(foot[i], 0.32),
				Models._tram_at(foot[i + 1], 0.32), dark, Vector3.DOWN)
	for side: float in [-1.0, 1.0]:
		var start := -hl + rf
		var end := hl - rb
		var doors := PackedFloat32Array([-hl + rf + 0.8, -1.7, 1.9, hl - rb - 0.85] if side > 0 else [])
		s.side_rect(side * w, side, 0.5, 0.98, start, end, red)
		s.side_rect(side * w, side, 2.72, 3.0, start, end, yellow)
		for z in doors:
			_pair_windows(s, side * w, side, start, z - 0.62, yellow, dark, glass)
			var x := w
			s.side_rect(x, side, 0.98, 2.72, z - 0.62, z + 0.62, dark)
			for offset: float in [-0.30, 0.30]:
				var at := z + offset
				s.side_rect(x + 0.022, side, 1.0, 1.58, at - 0.26, at + 0.26, yellow)
				s.side_rect(x + 0.022, side, 1.60, 2.66, at - 0.26, at + 0.26, glass)
			start = z + 0.62
		_pair_windows(s, side * w, side, start, end, yellow, dark, glass)
	for k in n:
		var a := ol[1 + k]
		var b := ol[2 + k]
		var ba := ol[n + 2 + k]
		var bb := ol[(n + 3 + k) % ol.size()]
		for rear: bool in [false, true]:
			var face := _pair_wall(ba if rear else a, bb if rear else b, 0.50, 3.0)
			s.pane(face, 0, 1, 0, 0.192, dark if rebuilt and not rear else red, 0.0)
			s.pane(face, 0, 1, 0.192, 0.368, yellow, 0.0)
			var outer := k == 0 or k == n - 1
			var u0 := (0.44 if outer and k == 0 else 0.0)
			var u1 := (0.56 if outer and k == n - 1 else 1.0)
			if u0 > 0:
				s.pane(face, 0, u0, 0.368, 0.888, yellow, 0.0)
			if u1 < 1:
				s.pane(face, u1, 1, 0.368, 0.888, yellow, 0.0)
			var top := 0.888 if rear or rebuilt else 0.805
			var base := 1.42
			var brow := lerpf(0.50, 3.0, top)
			var band := lerpf(0.368, top, 0.63)
			Models._windscreen(s, face, Rect2(u0, 0.368, u1 - u0, band - 0.368), base, brow)
			Models._windscreen(s, face, Rect2(u0, band, u1 - u0, top - band), base, brow)
			if rear and not outer:
				Models._windscreen(s, face, Rect2(0.01, 0.405, 0.98, 0.172), base, brow, true, 0.024)
			if rear or not rebuilt:
				if k == 2 or k == 3:
					var u := 0.43 if k == 2 else 0.57
					s.pane(face, u - 0.022, u + 0.022, 0.368, top, dark, 0.048)
			elif k == 1 or k == 4:
				var u := 0.06 if k == 1 else 0.94
				s.pane(face, u - 0.035, u + 0.035, 0.368, top, dark, 0.024)
			if not rear and k == 2:
				Models._windscreen_wiper(s, face, 0.12, 0.416, 0.72, 0.094)
			if top < 0.888:
				s.pane(face, u0, u1, top, 0.888, dark, 0.0)
				if k == 2:
					Models._tram_letters(s, face, "24", Rect2(0.23, 0.823, 0.54, 0.053))
			elif rebuilt and not rear and k == 2:
				Models._tram_letters(s, face, "24", Rect2(0.22, 0.78, 0.56, 0.076))
			s.pane(face, 0, 1, 0.888, 1, yellow, 0.0)
			if k == 1 or k == n - 2:
				var lamp := Models.fin(Models.TAIL, Models.FIXED if lead else Models.TAIL_LAMP) if rear else (
					Models.fin(Models.HEADLIGHT, Models.HEAD_LAMP if lead else Models.FIXED))
				_pair_lamp(s, face, lamp, dark, rebuilt, rear)
	## A short drawhead keeps the old pair's gap legible without hiding the rear apron.
	s.box(Vector3(0, 0.59, hl + 0.11), Vector3(0.30, 0.17, 0.25), dark, true)
	s.box(Vector3(0, 0.59, -hl - 0.11), Vector3(0.30, 0.17, 0.25), dark, true)
	var zp := -hl + 3.6
	if rebuilt:
		Models._tram_roof_box(s, -hl + 1.35, 3.18, Vector2(2.11, 2.45), yellow, dark, 0.024)
		Models._tram_single_arm(s, zp, 3.18, dark, roof)
	else:
		s.box(Vector3(0.0, 3.24, zp), Vector3(1.2, 0.08, 1.1), dark)
		for xs: float in [-0.3, 0.3]:
			var corners := PackedVector3Array([Vector3(xs, 3.26, zp), Vector3(xs, 3.62, zp - 0.45),
					Vector3(xs, 3.98, zp), Vector3(xs, 3.62, zp + 0.45)])
			for i in corners.size():
				OldTram._strut(s, corners[i], corners[(i + 1) % corners.size()], 0.05, dark)
		s.box(Vector3(0.0, 4.01, zp), Vector3(1.3, 0.05, 0.1), dark)
	for z: float in [0.6, hl - 1.6]:
		Models._tram_roof_box(s, z, 3.18, Vector2(0.74, 0.81), roof, dark, 0.024)
	for z: float in [-hl + 3.4, hl - 3.4]:
		s.box(Vector3(0.0, 0.24, z), Vector3(2.0, 0.4, 2.2), dark, true)
	return s.mesh()


## Black posts and top lights break up the glass with the yellow confined to the waist.
static func _pair_windows(s: Models.Shape, x: float, side: float, a: float, b: float,
		yellow: Array, frame: Array, glass: Array) -> void:
	s.side_rect(x, side, 0.98, 1.42, a, b, yellow)
	s.side_rect(x, side, 1.42, 2.72, a, b, frame)
	var count := maxi(1, roundi((b - a) / 1.27))
	var width := (b - a) / count
	for i in count:
		var p := a + i * width + 0.023
		var q := p + width - 0.046
		s.side_rect(x + side * 0.022, side, 1.45, 2.26, p, q, glass)
		s.side_rect(x + side * 0.022, side, 2.29, 2.69, p, q, glass)


## A wall facet follows the rounded plan and orients any lamps mounted on it.
static func _pair_wall(a: Vector2, b: Vector2, y0: float, y1: float) -> Array:
	var n := OldTram._normal(a, b)
	return [Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y),
			Vector3(a.x, y1, a.y), Vector3(n.x, 0, n.y)]


## Twin stacked rear lenses, square rebuilt headlamps and round original headlamps.
static func _pair_lamp(s: Models.Shape, face: Array, lamp: Array, frame: Array, rebuilt: bool, rear: bool) -> void:
	if rebuilt or rear:
		var bottom := 0.10 if not rear else 0.165
		var top := 0.172 if not rear else 0.318
		s.pane(face, 0.12, 0.88, bottom, top, frame, 0.022)
		s.pane(face, 0.21, 0.79, top - 0.053, top - 0.010, lamp, 0.044)
		if rear:
			s.pane(face, 0.26, 0.74, 0.183, 0.225, lamp, 0.044)
		return
	var centre := Vector2(0.50, 0.275)
	var metric := Vector2(0.108 / (face[0] as Vector3).distance_to(face[1]), 0.043)
	var normal := Models.Shape.face_normal(face)
	var at := Models.Shape.face_point(face, centre, 0.049)
	for k in 8:
		var a := Vector2.from_angle(TAU * k / 8.0) * metric
		var b := Vector2.from_angle(TAU * (k + 1) / 8.0) * metric
		var p := Models.Shape.face_point(face, centre + a * 0.76, 0.049)
		var q := Models.Shape.face_point(face, centre + b * 0.76, 0.049)
		s.quad(Models.Shape.face_point(face, centre + a, 0.025),
				Models.Shape.face_point(face, centre + b, 0.025), q, p, frame, normal)
		s.tri(at, p, q, lamp, normal)
