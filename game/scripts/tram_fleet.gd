extends RefCounted
## The city's tram fleet (F, 2026-11-06, "new and old", from F's six photos): beside today's
## yellow five-section tram (models.gd tram_mesh, kind CLASSIC) the trams on the tracks now come in
## three more looks, our own shapes with no maker's or operator's name:
##
## - **SMILE** ("Uśmiech", the newest): a bidirectional low-floor tram, three bodies of trams.gd
##   CAR m (about 33 m in all, like the real ones) read as five sections (two dark joints painted
##   on the middle body). A yellow body under a red roof with a thin yellow line between them, big
##   dark windows and all-glass doors on both sides, and the face: a black glass mask wrapping the
##   rounded nose, its windscreen with the lit destination line on top, a yellow chin with a black
##   smile line and lamps at its corners, two camera arms in place of mirrors. The rear body is
##   the same cab turned round, with tail lamps.
## - **PAIR** (the old boxy high-floor pair, "akwarium" for its big windows): two coupled single-ended cars of PAIR_CAR
##   m (27 m in all), yellow over a red skirt, tall windows with a top light, four folding doors on
##   the right only and a flat face with a three-piece windscreen,
##   the dark route box with its lit line, round lamps, a yellow box on the roof and a diamond
##   pantograph on each car.
## - **PAIR_NEW** (the same pair rebuilt): one big framed windscreen with the route number in its
##   corner, a raised yellow hood over the cab, a black lower nose and square lamps.
##
## Every car is one surface on the one actor material, like the other trams (models.gd): a PAIR
## draws two car meshes where a SMILE or CLASSIC draws three (-1 draw call in view, never more).

const Models := preload("res://scripts/models.gd")
const OldTram := preload("res://scripts/old_tram.gd")

enum Kind { CLASSIC, SMILE, PAIR, PAIR_NEW }

## The old pair's car length (m) and its coupler gap.
const PAIR_CAR := 13.5
const PAIR_JOINT := 0.9

const YELLOW := Color("#f2bf1a")
const RED := Color("#c8262b")
const MASK := Color("#141619")
const DOOR_FRAME := Color("#2a2d33")
const ROOF_GREY := Color("#8d8a84")
const ROUTE := Color("#d9e24f")
const DEST := Color("#f0c674")
## The newest tram's face: its chin's top and how far back the top of its nose leans.
const CHIN := 1.0
const RAKE := 0.45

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


# --- the newest tram ----------------------------------------------------------------------------

## One body of the newest tram, CAR (10.5) m by 2.4 m, its front at -Z. `part` 0 is the front cab
## (head lamps), 1 the middle body (the pantograph, two painted joints), 2 the rear cab (the trams
## turn it round; tail lamps).
static func smile_mesh(part: int) -> ArrayMesh:
	var s := Models.Shape.new()
	var cab := part != 1
	var yellow := Models.fin(YELLOW)
	var red := Models.fin(RED)
	var mask := Models.fin(MASK)
	var dark := Models.fin(Color("#1c1c1e"))
	var glass := Models.fin(Models.GLASS, Models.LIT_WINDOW)
	var W := 1.2
	var hl := 5.25
	var rf := 1.05 if cab else 0.12
	var rb := 0.12
	var n := 8
	var ol := OldTram._outline(W, hl, rf, rb, n)
	OldTram._band(s, OldTram._inset(ol, 0.07), ol, 0.28, 0.42, dark)
	# A cab's face leans back above its chin (CHIN m up): the top of the nose is RAKE m further back.
	var top := ol
	if cab:
		top = ol.duplicate()
		for i in range(1, n + 2):
			top[i].y += RAKE
	OldTram._band(s, ol, ol, 0.42, CHIN, yellow)
	OldTram._band(s, ol, top, CHIN, 3.0, yellow)
	OldTram._band(s, top, top, 3.0, 3.06, yellow)
	var r1 := OldTram._inset(top, 0.12)
	var r2 := OldTram._inset(top, 0.34)
	OldTram._band(s, top, r1, 3.06, 3.3, red)
	OldTram._band(s, r1, r2, 3.3, 3.38, red)
	OldTram._cap(s, r2, 3.38, red)
	# Sides: all-glass doors on both (bidirectional) and big windows between, thin yellow pillars.
	var z0 := -hl + rf + 0.12
	var z1 := hl - rb - 0.15
	var doors: Array = [-hl + rf + 0.95, 2.35] if cab else [-3.45, 3.45]
	var joints: Array = [] if cab else [-1.75, 1.75]
	if part == 2:
		doors = [-hl + rf + 0.95, 2.35]
	for sgn: float in [-1.0, 1.0]:
		var x := sgn * (W + 0.012)
		var cuts: Array = []
		for dz: float in doors:
			cuts.append(Vector3(dz - 0.68, dz + 0.68, 0.0))
			s.side_rect(x, sgn, 0.4, 2.9, dz - 0.66, dz + 0.66, Models.fin(DOOR_FRAME))
			for half: float in [-1.0, 1.0]:
				var zc := dz + half * 0.31
				s.side_rect(x + sgn * 0.014, sgn, 0.55, 2.8, zc - 0.27, zc + 0.27, glass)
		for jz: float in joints:
			cuts.append(Vector3(jz - 0.16, jz + 0.16, 1.0))
			s.side_rect(x, sgn, 0.3, 3.3, jz - 0.13, jz + 0.13, dark)
		cuts.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.x < b.x)
		var from := z0
		for c: Vector3 in cuts:
			_windows(s, x, sgn, from, c.x, 1.08, 2.82, 1.45, glass)
			from = c.y
		_windows(s, x, sgn, from, z1, 1.08, 2.82, 1.45, glass)
	if cab:
		_smile_face(s, ol, top, n, part == 2, mask)
		# The camera arms where mirrors were, at the nose's shoulders.
		for sgn: float in [-1.0, 1.0]:
			s.box(Vector3(sgn * 1.27, 2.86, -hl + rf + 0.1), Vector3(0.16, 0.05, 0.05), mask)
			s.box(Vector3(sgn * 1.36, 2.72, -hl + rf + 0.1), Vector3(0.07, 0.3, 0.12), mask)
		# The air-conditioning box on the roof.
		s.box(Vector3(0.0, 3.52, 1.0), Vector3(1.5, 0.3, 2.6), Models.fin(Color("#9b9890")))
	else:
		# The roof's dark joint lines and the single-arm pantograph on its base.
		for jz: float in joints:
			s.box(Vector3(0.0, 3.36, jz), Vector3(2.0, 0.06, 0.26), dark)
		s.box(Vector3(0.0, 3.46, 0.0), Vector3(1.3, 0.16, 1.6), Models.fin(Color("#9b9890")))
		OldTram._strut(s, Vector3(0.0, 3.56, 0.6), Vector3(0.0, 4.05, -0.45), 0.07, dark)
		OldTram._strut(s, Vector3(0.0, 4.05, -0.45), Vector3(0.0, 4.5, 0.25), 0.05, dark)
		s.box(Vector3(0.0, 4.52, 0.25), Vector3(1.4, 0.05, 0.12), dark)
	# Gangway bellows at the joint ends (the next body is JOINT m back).
	s.box(Vector3(0.0, 1.75, hl + 0.17), Vector3(2.0, 2.8, 0.34), dark)
	if not cab:
		s.box(Vector3(0.0, 1.75, -hl - 0.17), Vector3(2.0, 2.8, 0.34), dark)
	# The bogies under the skirt.
	for z: float in ([-1.6] if cab else [0.0]):
		s.box(Vector3(0.0, 0.2, z), Vector3(2.0, 0.34, 2.0), dark)
	return s.mesh()


## A continuous black mask follows the rake. Shared edges keep its corners closed, and
## the deliberately dark mullions separate the windscreen panes from the destination line.
static func _smile_face(s: Models.Shape, ol: PackedVector2Array, top: PackedVector2Array, n: int, rear: bool, mask: Array) -> void:
	var glass := Models.fin(Color("#26323f"), Models.LIT_WINDOW)
	var dest := Models.fin(DEST, Models.LIT_SIGN)
	var lamp := Models.fin(Models.TAIL, Models.TAIL_LAMP) if rear else Models.fin(Models.HEADLIGHT, Models.HEAD_LAMP)
	var edge := OldTram._inset(ol, -0.021)
	var brow := OldTram._inset(top, -0.021)
	for k in n:
		var a := ol[1 + k]
		var b := ol[2 + k]
		var ra := edge[1 + k]
		var rb := edge[2 + k]
		var ta := brow[1 + k]
		var tb := brow[2 + k]
		var outer := k == 0 or k == n - 1
		var nrm := OldTram._normal(a, b)
		var normal := Vector3(nrm.x, 0.22, nrm.y)
		var face := [Vector3(ra.x, CHIN, ra.y), Vector3(rb.x, CHIN, rb.y),
				Vector3(tb.x, 3.0, tb.y), Vector3(ta.x, 3.0, ta.y), normal]
		s.pane(face, 0.0, 1.0, 0.0, 1.0, mask, 0.0)
		if outer:
			s.quad(Vector3(ra.x, 0.91, ra.y), Vector3(rb.x, 0.91, rb.y),
					Vector3(rb.x, CHIN, rb.y), Vector3(ra.x, CHIN, ra.y), mask, normal)
		else:
			Models._tram_glass(s, face, Rect2(0.045, 0.08, 0.91, 0.755 if k == 1 or k == n - 2 else 0.72), 0.014, glass)
			if k >= 2 and k <= n - 3:
				## The display has one shared offset as it follows the nose.
				var line := Vector3.FORWARD * 0.019
				s.quad(Models.Shape.face_point(face, Vector2(0.0, 0.848)) + line,
						Models.Shape.face_point(face, Vector2(1.0, 0.848)) + line,
						Models.Shape.face_point(face, Vector2(1.0, 0.945)) + line,
						Models.Shape.face_point(face, Vector2(0.0, 0.945)) + line, dest, normal)
		## The smile climbs towards the sides. Each end meets the next facet on the same point.
		var half := n * 0.5
		var y0 := 0.57 + 0.22 * pow((k - half) / half, 2.0)
		var y1 := 0.57 + 0.22 * pow((k + 1 - half) / half, 2.0)
		var left := Vector3(ra.x, y0, ra.y)
		var right := Vector3(rb.x, y1, rb.y)
		s.quad(left, right, right + Vector3.UP * 0.066, left + Vector3.UP * 0.066, mask, normal)
		if k == 1 or k == n - 2:
			var chin := _pair_wall(a, b, 0.66, 1.01)
			Models._tram_recess(s, chin, Rect2(0.04, 0.30, 0.92, 0.64), Vector2(0.13, 0.14), mask, lamp)


## Windows along a side from z a to b (y0..y1), split into panes about `step` m long.
static func _windows(s: Models.Shape, x: float, sgn: float, a: float, b: float, y0: float, y1: float, step: float, glass: Array) -> void:
	if b - a < 0.4:
		return
	var k := maxi(1, roundi((b - a) / step))
	var w := (b - a) / k
	for i in k:
		s.side_rect(x, sgn, y0, y1, a + i * w + 0.05, a + (i + 1) * w - 0.05, glass)


# --- the old pair -------------------------------------------------------------------------------

## One car of the old high-floor pair, PAIR_CAR m by 2.4 m, its front at -Z. `rebuilt`: the newer
## face (one framed windscreen, a hood, a black nose, square lamps). `lead`: the front car (lit
## head lamps); the second car, coupled behind it, shows the lit tail lamps.
static func pair_mesh(rebuilt: bool, lead: bool) -> ArrayMesh:
	var s := Models.Shape.new()
	var yellow := Models.fin(YELLOW)
	var red := Models.fin(RED)
	var dark := Models.fin(Color("#1c1c1e"))
	var frame := Models.fin(Color("#2b2c2f"))
	var roof := Models.fin(ROOF_GREY)
	var glass := Models.fin(Models.GLASS, Models.LIT_WINDOW)
	var W := 1.2
	var hl := PAIR_CAR * 0.5
	var n := 6
	var rf := 0.34 if not rebuilt else 0.5
	var rb := 0.3
	var ol := OldTram._outline(W, hl, rf, rb, n)
	OldTram._band(s, OldTram._inset(ol, 0.08), ol, 0.32, 0.5, dark)
	OldTram._band(s, ol, ol, 0.5, 0.98, red)
	OldTram._band(s, ol, ol, 0.98, 3.0, yellow)
	var r1 := OldTram._inset(ol, 0.1)
	var r2 := OldTram._inset(ol, 0.3)
	OldTram._band(s, ol, r1, 3.0, 3.12, roof)
	OldTram._band(s, r1, r2, 3.12, 3.18, roof)
	OldTram._cap(s, r2, 3.18, roof)
	# Sides: four folding doors on the right (+X) only, tall windows with a top light, the "t".
	var doors := [-hl + rf + 0.8, -1.7, 1.9, hl - rb - 0.85]
	var z0 := -hl + rf + 0.1
	var z1 := hl - rb - 0.1
	for sgn: float in [-1.0, 1.0]:
		var x := sgn * (W + 0.012)
		var from := z0
		if sgn > 0.0:
			for dz: float in doors:
				_pair_windows(s, x, sgn, from, dz - 0.66, frame, glass)
				from = dz + 0.66
				s.side_rect(x, sgn, 0.5, 2.72, dz - 0.64, dz + 0.64, frame)
				for leaf: float in [-0.31, 0.31]:
					var zc := dz + leaf
					s.side_rect(x + sgn * 0.014, sgn, 0.54, 2.68, zc - 0.28, zc + 0.28, yellow)
					s.side_rect(x + sgn * 0.028, sgn, 1.6, 2.58, zc - 0.21, zc + 0.21, glass)
					s.side_rect(x + sgn * 0.028, sgn, 0.72, 1.32, zc - 0.21, zc + 0.21, glass)
		_pair_windows(s, x, sgn, from, z1, frame, glass)
	## The older cars keep the three-part windscreen and the rebuilt cars keep a continuous
	## dark mask, but both now have framed glass and a lamp cluster over each corner.
	for k in n:
		var a := ol[1 + k]
		var b := ol[2 + k]
		var ba := ol[n + 2 + k]
		var bb := ol[(n + 3 + k) % ol.size()]
		var front := _pair_wall(a, b, 1.35, 2.97)
		var back := _pair_wall(ba, bb, 1.49, 2.70)
		var outer := k == 0 or k == n - 1
		if not outer:
			var rect := Rect2(0.03, 0.03, 0.94, 0.94)
			Models._tram_recess(s, back, rect, Vector2(0.075, 0.05), frame, glass, true)
			var wind := Rect2(0.03, 0.03 if rebuilt else 0.085, 0.94, 0.84 if rebuilt else 0.74)
			Models._tram_recess(s, front, wind, Vector2(0.06 if rebuilt else 0.09, 0.035),
					frame, glass, true)
			if not rebuilt:
				Models._tram_recess(s, front, Rect2(0.03, 0.846, 0.94, 0.143), Vector2(0.065, 0.021),
						dark, Models.fin(ROUTE, Models.LIT_SIGN))
			elif k == 1:
				s.pane(front, 0.20, 0.80, 0.67, 0.82, Models.fin(Color("#f4f1e6"), Models.LIT_SIGN), 0.032)
		elif rebuilt:
			s.pane(front, 0.0, 1.0, 0.09, 0.89, frame, 0.015)
		if rebuilt:
			OldTram._seg_pane(s, a, b, 0.5, 0.954, dark, 0.0)
		if k == 1 or k == n - 2:
			var head := Models.fin(Models.HEADLIGHT, Models.HEAD_LAMP if lead else Models.FIXED)
			var tail := Models.fin(Models.TAIL, Models.FIXED if lead else Models.TAIL_LAMP)
			_pair_lamp(s, a, b, head, dark, rebuilt, false)
			_pair_lamp(s, ba, bb, tail, dark, rebuilt, true)
	# A coupler shroud sits behind the rear apron, with the drawhead out in the original gap.
	var reach := 0.24 if rebuilt else 0.16
	var nose := PackedVector2Array([Vector2(-hl - reach + 0.06, 0.39), Vector2(-hl - reach + 0.08, 0.58),
			Vector2(-hl + 0.13, 0.73), Vector2(-hl + 0.13, 0.39)])
	s.loft(nose, PackedFloat32Array([0.99, 1.10, 1.14, 1.06]), [dark, dark, dark, dark], dark)
	s.box(Vector3(0, 0.62, hl + 0.09), Vector3(0.63, 0.27, 0.30), dark)
	s.box(Vector3(0, 0.62, hl + 0.30), Vector3(0.33, 0.17, 0.22), frame, true)
	s.box(Vector3(0, 0.62, -hl - reach + 0.08), Vector3(0.30, 0.15, 0.16), frame, true)
	Models._tram_roof_box(s, -hl + (1.35 if rebuilt else 0.9), 3.18,
			Vector2(2.11, 2.45) if rebuilt else Vector2(1.30, 1.14), yellow, frame)
	# The diamond pantograph on each car, two roof vents, the bogies.
	var zp := -hl + 3.6
	s.box(Vector3(0.0, 3.24, zp), Vector3(1.2, 0.08, 1.1), dark)
	for xs: float in [-0.3, 0.3]:
		var p0 := Vector3(xs, 3.26, zp)
		var pf := Vector3(xs, 3.62, zp - 0.45)
		var pt := Vector3(xs, 3.98, zp)
		var pr := Vector3(xs, 3.62, zp + 0.45)
		for pair: Array in [[p0, pf], [pf, pt], [pt, pr], [pr, p0]]:
			OldTram._strut(s, pair[0], pair[1], 0.05, dark)
	s.box(Vector3(0.0, 4.01, zp), Vector3(1.3, 0.05, 0.1), dark)
	for z: float in [0.6, hl - 1.6]:
		Models._tram_roof_box(s, z, 3.18, Vector2(0.74, 0.81), roof, frame)
	for z: float in [-hl + 3.4, hl - 3.4]:
		s.box(Vector3(0.0, 0.24, z), Vector3(2.0, 0.4, 2.2), dark)
	return s.mesh()


## Give the pair's tall side windows a lower pane and a separate top light, with the
## original dark transom. A single common sky colour keeps the long side calm.
static func _pair_windows(s: Models.Shape, x: float, sgn: float, a: float, b: float, frame: Array, glass: Array) -> void:
	if b - a < 0.5:
		return
	var k := maxi(1, roundi((b - a) / 1.25))
	var w := (b - a) / k
	for i in k:
		var p := a + i * w + 0.07
		var q := a + (i + 1) * w - 0.07
		var face := [Vector3(x, 1.50, p), Vector3(x, 1.50, q), Vector3(x, 2.68, q),
				Vector3(x, 2.68, p), Vector3.RIGHT * sgn]
		s.pane(face, 0.0, 1.0, 0.0, 1.0, frame, 0.0)
		s.pane(face, 0.06, 0.94, 0.06, 0.65, glass, 0.014)
		Models._tram_glass(s, face, Rect2(0.06, 0.705, 0.88, 0.24), 0.014, glass)


## A wall facet of the rounded end, for mounting its trim without moving the original body.
static func _pair_wall(a: Vector2, b: Vector2, y0: float, y1: float) -> Array:
	var n := OldTram._normal(a, b)
	return [Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y),
			Vector3(a.x, y1, a.y), Vector3(n.x, 0, n.y)]


## Round head lamps on the original pair, and square lenses on the rebuilt car and at the back.
## A dark bezel with a small inward return makes the lens readable next to the skirt.
static func _pair_lamp(s: Models.Shape, a: Vector2, b: Vector2, f: Array, frame: Array, rebuilt: bool, rear: bool) -> void:
	var face := _pair_wall(a, b, 1.045, 1.37)
	if rebuilt or rear:
		Models._tram_recess(s, face, Rect2(0.09, 0.06, 0.82, 0.77), Vector2(0.12, 0.13), frame, f)
		return
	var centre := Vector2(0.50, 0.49)
	var metric := Vector2(0.131 / a.distance_to(b), 0.131 / 0.325)
	var n := Models.Shape.face_normal(face)
	for k in 8:
		var t0 := TAU * k / 8.0
		var t1 := TAU * (k + 1) / 8.0
		var p := Vector2(cos(t0), sin(t0)) * metric
		var q := Vector2(cos(t1), sin(t1)) * metric
		var a0 := Models.Shape.face_point(face, centre + p, 0.017)
		var b0 := Models.Shape.face_point(face, centre + q, 0.017)
		var a1 := Models.Shape.face_point(face, centre + p * 0.76, 0.036)
		var b1 := Models.Shape.face_point(face, centre + q * 0.76, 0.036)
		s.quad(a0, b0, b1, a1, frame, n)
		s.tri(Models.Shape.face_point(face, centre, 0.036), a1, b1, f, n)
