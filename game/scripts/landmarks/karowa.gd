extends "res://scripts/landmarks/powisle2.gd"
## Karowa's serpentine (F, 2026-11-20; spec docs/landmarks/specs/wiadukt_markiewicza.md). One link of
## landmarks.gd's base chain (TD-10): it may use this file, common.gd and the facade kit, never
## another area.
##
## Wiadukt Markiewicza (1902-1904, Stefan Szyller, engineer Karol Sommer; sculpture Jan Woydyga):
## the curved viaduct that carries Karowa over itself on its way down the escarpment. Measured on
## the orthophoto and the map: every part of it is concentric round MK_C. The deck is a ring from
## MK_IN (the face over the pit inside the loop) to MK_OUT (the outer face over the lower road),
## from bearing MK_A0 to MK_A1 (degrees of atan2(z, x) round MK_C), and the two one-way passages
## under it are radial, at MK_ARCH, each MK_ARCH_HW either side of its line: a narrow pier between
## the arches on the inner face, a wide one on the outer face, as the old drawings give (3.76 m and
## 14.98 m). Built here, in the city's building surface (+0 draw calls): the cream sandstone faces
## with a granite plinth, pilasters at the arches, an impost band, the grey spandrels and the cream
## archivolt with its keystone, a frieze and the cornice; the barrel vaults through; the deck's
## paving and kerbs between the map's ribbons; the balustrade on both faces with its double-pitched
## rail; eight obelisk lamp posts with their lanterns (lit at night); Woydyga's Syrena on the inner
## face over the central pier, facing the pit, and the allegorical group (Warsaw with her mural
## crown and the book, Labour with the cogwheel, the Vistula's medallion and the torch over them)
## in the middle of the outer balustrade.
##
## map_builder.gd and city_barriers.gd leave the ring to this model (`mk_covers`): the bake's deck
## slab and parapets, the tunnel portals, the tunnel side walls, the deck's railings and lamps; the
## guard lines along the roadway keep their colliders and are drawn as kerbs here. The colliders
## of the faces, the passages' sides and the balustrades are filed here.
##
## And by the loop, the memorial to Krzysztof "Szaya" Szaykowski (died 2018), the voice of the
## Barbórka rally's Kryterium Asów on Karowa: a granite stone with a plaque (site `szaja`; where it
## stands and how it looks waits for F's photo, docs/QUESTIONS.md).

const MK_C := Vector2(-336.0, -939.0)
const MK_IN := 29.5
const MK_OUT := 50.4
const MK_A0 := 12.0
const MK_A1 := 92.0
const MK_ARCH: Array[float] = [37.9, 68.3]
const MK_ARCH_HW := 5.95
## How far from the ring the passages' approach walls are taken out (mk_approach).
const MK_APPROACH := 13.0
## The deck's walk height: MK_DECK.y at bearing MK_DECK.x, rising MK_DECK.z a degree westwards
## (the map's road piece, -3.43 at 16.2 to -2.46 at 88.6).
const MK_DECK := Vector3(16.2, -3.43, 0.0134)
## The lower road at each passage's two mouths [inner, outer] (the map's tunnel pieces).
const MK_FLOOR := [Vector2(-7.81, -8.53), Vector2(-7.75, -8.05)]
## The arches: spring over the road, crown under the deck's walk.
const MK_SPRING := 1.1
const MK_CROWN := 0.85
## The roadway's kerbs on the deck (the map's guard lines, the road ribbon's edges).
const MK_KERB := Vector2(36.95, 42.85)
## The obelisk lamp posts: [face (-1 inner, 1 outer), bearing].
const MK_OBELISKS := [[-1, 13.5], [-1, 24.0], [-1, 82.0], [-1, 90.5], [1, 19.0], [1, 44.0], [1, 62.0], [1, 86.0]]
## The bearing of the central pier (the Syrena inside, the group outside).
const MK_MID := 53.1
## Build steps (degrees): the faces and bands, and inside an arch.
const MK_STEP := 2.0
const MK_ARCH_STEP := 0.9

const MK_STONE := PAL_SANDSTONE
const MK_TRIM := PAL_CREAM_STONE
const MK_SPANDREL := Color("#b9b2a3")  # the grey render of the spandrels (F's photo 2)
const MK_PLINTH := PAL_WARM_GRANITE
const MK_VAULT := Color("#cfc4ad")
const MK_PAVING := Color("#b5afa4")
const MK_SETTS := Color("#8f8a83")
const MK_FIGURE := Color("#d6cab0")  # the sandstone figures, paler than the walls
const MK_GLASS := Color("#ffd9a0")

## The memorial to "Szaya": its spot (the loop's island, facing the viaduct) and facing.
const SZ_AT := Vector2(-321.5, -945.5)
const SZ_FACE := Vector2(0.45, 0.89)


# --- the plan, shared with map_builder.gd and city_barriers.gd ---------------------------------

## Whether plan point p lies on the viaduct's ring (grown by `grow` metres all round): the bake's
## own structures there are left to this model.
static func mk_covers(p: Vector2, grow := 0.0) -> bool:
	var d := p - MK_C
	var r := d.length()
	if r < MK_IN - 1.0 - grow or r > MK_OUT + 1.0 + grow:
		return false
	var a := rad_to_deg(atan2(d.y, d.x))
	var pad := rad_to_deg((1.0 + grow) / r)
	return a >= MK_A0 - pad and a <= MK_A1 + pad


## Whether plan line pts is one of the retaining walls the bake runs out of the passages' mouths
## (into the pit and along the lower road, within MK_APPROACH of the ring): F (2026-11-21) asked
## for them gone on both sides so the drive under the viaduct is easier; the slopes stay.
static func mk_approach(pts: PackedVector2Array) -> bool:
	if pts.is_empty():
		return false
	for p in pts:
		var d := p - MK_C
		var r := d.length()
		if r < MK_IN - MK_APPROACH or r > MK_OUT + MK_APPROACH:
			return false
		var a := rad_to_deg(atan2(d.y, d.x))
		var near := false
		for phi: float in MK_ARCH:
			if absf(a - phi) < 12.0:
				near = true
		if not near:
			return false
	return true


## Whether every point of a flat [x, z, x, z ...] line lies on the ring.
static func mk_covers_line(flat: Array, grow := 0.0) -> bool:
	if flat.size() < 2:
		return false
	for i in range(0, flat.size() - 1, 2):
		if not mk_covers(Vector2(float(flat[i]), float(flat[i + 1])), grow):
			return false
	return true


static func _mk_p(r: float, a: float) -> Vector2:
	return MK_C + Vector2(cos(deg_to_rad(a)), sin(deg_to_rad(a))) * r


## The deck's walk height at bearing a.
static func _mk_y(a: float) -> float:
	return MK_DECK.y + (clampf(a, MK_A0 - 2.0, MK_A1 + 2.0) - MK_DECK.x) * MK_DECK.z


## The lower road's height by a face at bearing a (inner face: the pit; outer: the lower road).
static func _mk_floor(a: float, outer: bool) -> float:
	var f0: Vector2 = MK_FLOOR[0]
	var f1: Vector2 = MK_FLOOR[1]
	var t := clampf((a - MK_ARCH[0]) / (MK_ARCH[1] - MK_ARCH[0]), -0.3, 1.3)
	return lerpf(f0.y, f1.y, t) if outer else lerpf(f0.x, f1.x, t)


## The arch's soffit height at lateral offset x from its line, between spring and crown (a
## segment of a circle: the arches are wide and low).
static func _mk_arch_y(x: float, spring: float, crown: float) -> float:
	var rise := maxf(crown - spring, 0.3)
	var rs := (rise * rise + MK_ARCH_HW * MK_ARCH_HW) / (2.0 * rise)
	var ax := minf(absf(x), MK_ARCH_HW)
	return crown - rs + sqrt(maxf(rs * rs - ax * ax, 0.0))


## Which arch (index) the face at radius r crosses at bearing a, and the lateral offset there;
## [-1, 0] outside both.
static func _mk_in_arch(r: float, a: float) -> Array:
	for k in MK_ARCH.size():
		var x := r * sin(deg_to_rad(a - MK_ARCH[k]))
		if absf(x) < MK_ARCH_HW - 0.001 and absf(a - MK_ARCH[k]) < 30.0:
			return [k, x]
	return [-1, 0.0]


func _find_markiewicz() -> void:
	var inner := PackedVector2Array()
	var outer := PackedVector2Array()
	var a := MK_A0 - 1.0
	while a <= MK_A1 + 1.01:
		inner.append(_mk_p(MK_IN - 1.0, a))
		outer.append(_mk_p(MK_OUT + 1.6, a))
		a += 4.0
	outer.reverse()
	inner.append_array(outer)
	_add_site("wiadukt_markiewicza", [inner])


func _find_szaja() -> void:
	_add_site("szaja", [_square(SZ_AT, 1.4)])


# --- the viaduct ----------------------------------------------------------------------------

func _build_markiewicz(_site: Dictionary) -> void:
	_g = _mk_y(MK_MID)
	_mode = M_STONE
	for outer in [false, true]:
		_mk_face(outer)
	for k in MK_ARCH.size():
		_mk_vault(k)
	_mk_deck()
	for outer in [false, true]:
		_mk_balustrade(outer)
	for o: Array in MK_OBELISKS:
		_mk_obelisk(int(o[0]) > 0, float(o[1]))
	_mk_syrena()
	_mk_group()
	_mode = M_STONE


## The face's stations (degrees): every MK_STEP, finer inside the arches, and each arch's edges.
func _mk_stations(r: float) -> Array[float]:
	var ss: Array[float] = []
	var a := MK_A0
	while a < MK_A1:
		ss.append(a)
		a += MK_STEP
	ss.append(MK_A1)
	for phi: float in MK_ARCH:
		var half := rad_to_deg(asin(MK_ARCH_HW / r))
		var b := phi - half
		while b < phi + half:
			ss.append(b)
			b += MK_ARCH_STEP
		ss.append(phi + half)
	ss.sort()
	var out: Array[float] = []
	for v in ss:
		if out.is_empty() or v - out[-1] > 0.05:
			out.append(v)
	return out


## The radius a face stands at, the way out of it (plan, unit) at bearing a.
func _mk_out(outer: bool, a: float) -> Vector2:
	var d := Vector2(cos(deg_to_rad(a)), sin(deg_to_rad(a)))
	return d if outer else -d


## A band along a face at radius r (out of it `proud` metres, facing out) from bearing a0 to a1,
## from deck height + y0 to deck height + y1 (or absolute heights when `deck` is false): its front,
## its top and its underside.
func _mk_band(r: float, outer: bool, a0: float, a1: float, y0: float, y1: float, proud: float, col: Color, deck := true) -> void:
	var sgn := 1.0 if outer else -1.0
	var n := ceili((a1 - a0) / MK_STEP)
	for i in n:
		var b0 := a0 + (a1 - a0) * i / n
		var b1 := a0 + (a1 - a0) * (i + 1) / n
		var p0 := _mk_p(r + sgn * proud, b0)
		var p1 := _mk_p(r + sgn * proud, b1)
		var q0 := _mk_p(r, b0)
		var q1 := _mk_p(r, b1)
		var lo0 := y0 + (_mk_y(b0) if deck else 0.0)
		var lo1 := y0 + (_mk_y(b1) if deck else 0.0)
		var hi0 := y1 + (_mk_y(b0) if deck else 0.0)
		var hi1 := y1 + (_mk_y(b1) if deck else 0.0)
		var o := _mk_out(outer, (b0 + b1) * 0.5)
		_quad(Vector3(p0.x, lo0, p0.y), Vector3(p1.x, lo1, p1.y), Vector3(p1.x, hi1, p1.y), Vector3(p0.x, hi0, p0.y),
				Vector3(o.x, 0.0, o.y), col)
		_quad(Vector3(q0.x, hi0, q0.y), Vector3(q1.x, hi1, q1.y), Vector3(p1.x, hi1, p1.y), Vector3(p0.x, hi0, p0.y),
				Vector3.UP, col.lightened(0.04))
		_quad(Vector3(q0.x, lo0, q0.y), Vector3(q1.x, lo1, q1.y), Vector3(p1.x, lo1, p1.y), Vector3(p0.x, lo0, p0.y),
				Vector3.DOWN, col.darkened(0.2))


## Sets the local frame at the face point (r, a): u along the face (westwards), v out of it.
func _mk_frame(r: float, a: float, outer: bool) -> void:
	_o = _mk_p(r, a)
	var o := _mk_out(outer, a)
	_b = o
	_a = Vector2(-o.y, o.x)


## One face of the ring: the wall from its foot (or an arch's soffit) to the deck, the plinth, the
## impost band, the pilasters, the archivolts and keystones, the frieze and the cornice, and its
## colliders at the lower level.
func _mk_face(outer: bool) -> void:
	var r := MK_OUT if outer else MK_IN
	var ss := _mk_stations(r)
	var feet: Array[float] = []
	for a in ss:
		var o := _mk_out(outer, a)
		var p := _mk_p(r, a) + o * 1.2
		feet.append(minf(map.terrain_height(p.x, p.y), _mk_floor(a, outer)) - 0.4)
	for i in ss.size() - 1:
		var a0 := ss[i]
		var a1 := ss[i + 1]
		var am := (a0 + a1) * 0.5
		var hit: Array = _mk_in_arch(r, am)
		var k := int(hit[0])
		var p0 := _mk_p(r, a0)
		var p1 := _mk_p(r, a1)
		var o := _mk_out(outer, am)
		var n := Vector3(o.x, 0.0, o.y)
		var y0 := feet[i]
		var y1 := feet[i + 1]
		var col := MK_STONE
		if k >= 0:
			var fl := _mk_floor(MK_ARCH[k], outer)
			var crown := _mk_y(MK_ARCH[k]) - MK_CROWN
			y0 = _mk_arch_y(r * sin(deg_to_rad(a0 - MK_ARCH[k])), fl + MK_SPRING, crown)
			y1 = _mk_arch_y(r * sin(deg_to_rad(a1 - MK_ARCH[k])), fl + MK_SPRING, crown)
			col = MK_SPANDREL
		_quad(Vector3(p0.x, y0, p0.y), Vector3(p1.x, y1, p1.y), Vector3(p1.x, _mk_y(a1), p1.y), Vector3(p0.x, _mk_y(a0), p0.y), n, col)
		if k < 0:
			# The lower level can't drive into the ring (a metre under the deck at most).
			map._solid(&"struct_wall", PackedVector3Array([Vector3(p0.x, feet[i] - 0.6, p0.y), Vector3(p1.x, feet[i + 1] - 0.6, p1.y),
					Vector3(p1.x, _mk_y(a1) - 1.0, p1.y), Vector3(p0.x, feet[i] - 0.6, p0.y),
					Vector3(p1.x, _mk_y(a1) - 1.0, p1.y), Vector3(p0.x, _mk_y(a0) - 1.0, p0.y)]), _r2)
	# The bands, run by run between the arches (the plinth and the impost stop at each opening).
	var runs: Array = []
	var start := MK_A0
	for phi: float in MK_ARCH:
		var half := rad_to_deg(asin(MK_ARCH_HW / r))
		runs.append([start, phi - half])
		start = phi + half
	runs.append([start, MK_A1])
	for run: Array in runs:
		var b0 := float(run[0])
		var b1 := float(run[1])
		var fl := _mk_floor((b0 + b1) * 0.5, outer)
		_mk_band(r, outer, b0, b1, minf(fl, -8.6) - 0.4, fl + 0.9, 0.14, MK_PLINTH, false)
		_mk_band(r, outer, b0, b1, fl + MK_SPRING - 0.3, fl + MK_SPRING, 0.1, MK_TRIM, false)
	_mk_band(r, outer, MK_A0, MK_A1, -0.85, -0.5, 0.1, MK_TRIM)
	_mk_band(r, outer, MK_A0, MK_A1, -0.5, -0.06, 0.32, MK_TRIM)
	# The pilasters: either side of each arch and at the face's ends.
	var at: Array[float] = [MK_A0 + rad_to_deg(0.45 / r), MK_A1 - rad_to_deg(0.45 / r)]
	for phi: float in MK_ARCH:
		var w := rad_to_deg(asin((MK_ARCH_HW + 0.5) / r))
		at.append(phi - w)
		at.append(phi + w)
	for a in at:
		var fl := _mk_floor(a, outer)
		_mk_frame(r, a, outer)
		_lbox(0.0, 0.08, 0.42, 0.1, fl + 0.9, _mk_y(a) - 0.85, MK_TRIM)
		_lbox(0.0, 0.12, 0.5, 0.14, _mk_y(a) - 1.15, _mk_y(a) - 0.85, MK_TRIM.lightened(0.04))
	# The archivolts: a cream ring round each opening, its keystone at the crown; on the inner
	# face's narrow pier a cartouche, on the outer face's wide one a sunk panel with it.
	for k in MK_ARCH.size():
		_mk_archivolt(k, r, outer)
	_mk_frame(r, MK_MID, outer)
	var mid_y := (_mk_floor(MK_MID, outer) + _mk_y(MK_MID)) * 0.5 + 0.3
	if outer:
		_lbox(0.0, 0.03, 4.2, 0.04, _mk_floor(MK_MID, outer) + 1.6, _mk_y(MK_MID) - 1.3, MK_SPANDREL.darkened(0.04))
	_lbox(0.0, 0.1, 0.8, 0.1, mid_y - 0.95, mid_y + 0.95, MK_TRIM)
	_disc(Vector3(_o.x + _b.x * 0.22, mid_y, _o.y + _b.y * 0.22), Vector3(_b.x, 0.0, _b.y), 0.62, 10, MK_FIGURE)


## The cream ring round arch k on the face at r and its keystone, 0.14 m proud (in front of the frieze).
func _mk_archivolt(k: int, r: float, outer: bool) -> void:
	var phi: float = MK_ARCH[k]
	var fl := _mk_floor(phi, outer)
	var spring := fl + MK_SPRING
	var crown := _mk_y(phi) - MK_CROWN
	var sgn := 1.0 if outer else -1.0
	var steps := 10
	var prev_in := Vector3.ZERO
	var prev_out := Vector3.ZERO
	for s in steps + 1:
		var x := -MK_ARCH_HW + 2.0 * MK_ARCH_HW * s / steps
		var y := _mk_arch_y(x, spring, crown)
		# The ring's outer edge 0.55 m out along the arc's normal (in the face's x, y).
		var rise := maxf(crown - spring, 0.3)
		var rs := (rise * rise + MK_ARCH_HW * MK_ARCH_HW) / (2.0 * rise)
		var cy := crown - rs
		var nrm := Vector2(x, y - cy).normalized()
		var xo := x + nrm.x * 0.55
		var yo := y + nrm.y * 0.55
		var pa := _mk_p(r + sgn * 0.14, phi + rad_to_deg(asin(clampf(x / r, -1.0, 1.0))))
		var pb := _mk_p(r + sgn * 0.14, phi + rad_to_deg(asin(clampf(xo / r, -1.0, 1.0))))
		var cur_in := Vector3(pa.x, y, pa.y)
		var cur_out := Vector3(pb.x, yo, pb.y)
		if s > 0:
			var o := _mk_out(outer, phi + rad_to_deg(asin(x / r)))
			_quad(prev_in, cur_in, cur_out, prev_out, Vector3(o.x, 0.0, o.y), MK_TRIM)
			# The ring's soffit edge, so it doesn't read as paper from below.
			var qa := _mk_p(r, phi + rad_to_deg(asin(clampf(x / r, -1.0, 1.0))))
			var xp := -MK_ARCH_HW + 2.0 * MK_ARCH_HW * (s - 1) / steps
			var qb := _mk_p(r, phi + rad_to_deg(asin(clampf(xp / r, -1.0, 1.0))))
			_quad(prev_in, cur_in, Vector3(qa.x, y, qa.y), Vector3(qb.x, prev_in.y, qb.y), Vector3.DOWN, MK_TRIM.darkened(0.12))
		prev_in = cur_in
		prev_out = cur_out
	_mk_frame(r, phi, outer)
	_lbox(0.0, 0.12, 0.38, 0.12, crown - 0.15, crown + 0.75, MK_TRIM.lightened(0.05))


## The barrel vault through the ring over passage k: the soffit in strips from the inner mouth to
## the outer one, the side walls under its springs, the walks either side of the road, and the
## colliders of its sides.
func _mk_vault(k: int) -> void:
	var phi: float = MK_ARCH[k]
	var ur := Vector2(cos(deg_to_rad(phi)), sin(deg_to_rad(phi)))
	var ut := Vector2(-ur.y, ur.x)
	var fi := _mk_floor(phi, false)
	var fo := _mk_floor(phi, true)
	var crown := _mk_y(phi) - MK_CROWN
	var at := func(x: float, outer: bool) -> Vector2:
		var r := MK_OUT if outer else MK_IN
		return MK_C + ur * sqrt(maxf(r * r - x * x, 0.0)) + ut * x
	var steps := 10
	for s in steps:
		var x0 := -MK_ARCH_HW + 2.0 * MK_ARCH_HW * s / steps
		var x1 := -MK_ARCH_HW + 2.0 * MK_ARCH_HW * (s + 1) / steps
		var a0: Vector2 = at.call(x0, false)
		var b0: Vector2 = at.call(x0, true)
		var a1: Vector2 = at.call(x1, false)
		var b1: Vector2 = at.call(x1, true)
		var ya0 := _mk_arch_y(x0, fi + MK_SPRING, crown)
		var yb0 := _mk_arch_y(x0, fo + MK_SPRING, crown)
		var ya1 := _mk_arch_y(x1, fi + MK_SPRING, crown)
		var yb1 := _mk_arch_y(x1, fo + MK_SPRING, crown)
		var xm := (x0 + x1) * 0.5
		var nrm := (-ut * signf(xm) * absf(xm) / MK_ARCH_HW)
		var n := Vector3(nrm.x, -1.0, nrm.y).normalized()
		_quad(Vector3(a0.x, ya0, a0.y), Vector3(b0.x, yb0, b0.y), Vector3(b1.x, yb1, b1.y), Vector3(a1.x, ya1, a1.y), n,
				MK_VAULT.darkened(0.06 if s % 2 == 0 else 0.0))
	for side: float in [-1.0, 1.0]:
		var x := side * MK_ARCH_HW
		var a: Vector2 = at.call(x, false)
		var b: Vector2 = at.call(x, true)
		var inward := Vector3(-ut.x * side, 0.0, -ut.y * side)
		_quad(Vector3(a.x, fi - 0.4, a.y), Vector3(b.x, fo - 0.4, b.y), Vector3(b.x, fo + MK_SPRING, b.y),
				Vector3(a.x, fi + MK_SPRING, a.y), inward, MK_VAULT.darkened(0.1))
		map._solid(&"struct_wall", PackedVector3Array([Vector3(a.x, fi - 1.0, a.y), Vector3(b.x, fo - 1.0, b.y),
				Vector3(b.x, crown - 0.2, b.y), Vector3(a.x, fi - 1.0, a.y), Vector3(b.x, crown - 0.2, b.y),
				Vector3(a.x, crown - 0.2, a.y)]), _r2)
		# The walk along the side, a kerb's height over the road, from 2.6 m off the line to the wall.
		var c: Vector2 = at.call(side * 2.6, false)
		var d: Vector2 = at.call(side * 2.6, true)
		_quad(Vector3(c.x, fi + 0.12, c.y), Vector3(d.x, fo + 0.12, d.y), Vector3(b.x, fo + 0.12, b.y),
				Vector3(a.x, fi + 0.12, a.y), Vector3.UP, MK_PAVING.darkened(0.05))
		_quad(Vector3(c.x, fi - 0.3, c.y), Vector3(d.x, fo - 0.3, d.y), Vector3(d.x, fo + 0.12, d.y),
				Vector3(c.x, fi + 0.12, c.y), -inward, MK_PLINTH)


## The deck between the map's ribbons: the walks' paving out to the balustrades, the setts by the
## kerbs, and the kerb stones along the roadway (where the map's guard lines keep the cars).
func _mk_deck() -> void:
	var bands := [[MK_IN, MK_KERB.x - 0.25, MK_PAVING], [MK_KERB.x - 0.25, MK_KERB.x, MK_TRIM],
			[MK_KERB.y, MK_KERB.y + 0.25, MK_TRIM], [MK_KERB.y + 0.25, MK_OUT, MK_PAVING]]
	var n := ceili((MK_A1 - MK_A0) / MK_STEP)
	for i in n:
		var a0 := MK_A0 + (MK_A1 - MK_A0) * i / n
		var a1 := MK_A0 + (MK_A1 - MK_A0) * (i + 1) / n
		for b: Array in bands:
			var r0 := float(b[0])
			var r1 := float(b[1])
			var lift := 0.06 if r1 - r0 < 0.3 else -0.05
			var p00 := _mk_p(r0, a0)
			var p01 := _mk_p(r0, a1)
			var p10 := _mk_p(r1, a0)
			var p11 := _mk_p(r1, a1)
			_quad(Vector3(p00.x, _mk_y(a0) + lift, p00.y), Vector3(p01.x, _mk_y(a1) + lift, p01.y),
					Vector3(p11.x, _mk_y(a1) + lift, p11.y), Vector3(p10.x, _mk_y(a0) + lift, p10.y), Vector3.UP, b[2])
		# The kerbs' faces to the roadway.
		for side: int in [0, 1]:
			var r := MK_KERB.x if side == 0 else MK_KERB.y
			var o := -1.0 if side == 0 else 1.0
			var q0 := _mk_p(r, a0)
			var q1 := _mk_p(r, a1)
			var d := _mk_out(true, (a0 + a1) * 0.5) * -o
			_quad(Vector3(q0.x, _mk_y(a0) - 0.05, q0.y), Vector3(q1.x, _mk_y(a1) - 0.05, q1.y),
					Vector3(q1.x, _mk_y(a1) + 0.06, q1.y), Vector3(q0.x, _mk_y(a0) + 0.06, q0.y), Vector3(d.x, 0.0, d.y), MK_TRIM.darkened(0.08))


## The balustrade on a face: a plinth, the pierced panels (a darker field), the rail with its two
## slopes, and a die every 2.4 m (left out where a lamp post or a statue's pedestal stands); its
## collider over the drop.
func _mk_balustrade(outer: bool) -> void:
	var sgn := 1.0 if outer else -1.0
	var r := (MK_OUT if outer else MK_IN) - sgn * 0.3
	var n := ceili((MK_A1 - MK_A0) / MK_STEP)
	for i in n:
		var a0 := MK_A0 + (MK_A1 - MK_A0) * i / n
		var a1 := MK_A0 + (MK_A1 - MK_A0) * (i + 1) / n
		_mk_ringbox(r, 0.22, a0, a1, 0.0, 0.2, MK_TRIM)
		_mk_ringbox(r, 0.09, a0, a1, 0.2, 0.86, MK_TRIM.darkened(0.2))
		_mk_ringbox(r, 0.2, a0, a1, 0.86, 1.0, MK_TRIM)
		# The rail's two slopes up to its ridge.
		for s: float in [-1.0, 1.0]:
			var e0 := _mk_p(r + s * 0.2, a0)
			var e1 := _mk_p(r + s * 0.2, a1)
			var m0 := _mk_p(r, a0)
			var m1 := _mk_p(r, a1)
			var o := _mk_out(true, (a0 + a1) * 0.5) * s
			_quad(Vector3(e0.x, _mk_y(a0) + 1.0, e0.y), Vector3(e1.x, _mk_y(a1) + 1.0, e1.y), Vector3(m1.x, _mk_y(a1) + 1.08, m1.y),
					Vector3(m0.x, _mk_y(a0) + 1.08, m0.y), Vector3(o.x, 1.4, o.y).normalized(), MK_TRIM.lightened(0.05))
		var g0 := _mk_p(r, a0)
		var g1 := _mk_p(r, a1)
		map._solid(&"guard_deck", PackedVector3Array([Vector3(g0.x, _mk_y(a0) - 0.2, g0.y), Vector3(g1.x, _mk_y(a1) - 0.2, g1.y),
				Vector3(g1.x, _mk_y(a1) + 1.6, g1.y), Vector3(g0.x, _mk_y(a0) - 0.2, g0.y), Vector3(g1.x, _mk_y(a1) + 1.6, g1.y),
				Vector3(g0.x, _mk_y(a0) + 1.6, g0.y)]), _r2)
	var face := 1 if outer else -1
	var step := rad_to_deg(2.4 / r)
	var a := MK_A0 + step * 0.5
	while a < MK_A1:
		var clear := absf(a - MK_MID) > rad_to_deg((3.0 if outer else 1.2) / r)
		for o: Array in MK_OBELISKS:
			if int(o[0]) == face and absf(a - float(o[1])) < rad_to_deg(1.0 / r):
				clear = false
		if clear:
			_mk_frame(r, a, outer)
			_lbox(0.0, 0.0, 0.25, 0.25, _mk_y(a), _mk_y(a) + 1.12, MK_TRIM)
		a += step


## An annular box on the ring: centre radius r, half width hw (across), from bearing a0 to a1,
## from deck height + y0 to + y1: its two sides and its top.
func _mk_ringbox(r: float, hw: float, a0: float, a1: float, y0: float, y1: float, col: Color) -> void:
	for s: float in [-1.0, 1.0]:
		var p0 := _mk_p(r + s * hw, a0)
		var p1 := _mk_p(r + s * hw, a1)
		var o := _mk_out(true, (a0 + a1) * 0.5) * s
		_quad(Vector3(p0.x, _mk_y(a0) + y0, p0.y), Vector3(p1.x, _mk_y(a1) + y0, p1.y), Vector3(p1.x, _mk_y(a1) + y1, p1.y),
				Vector3(p0.x, _mk_y(a0) + y1, p0.y), Vector3(o.x, 0.0, o.y), col)
	var i0 := _mk_p(r - hw, a0)
	var i1 := _mk_p(r - hw, a1)
	var o0 := _mk_p(r + hw, a0)
	var o1 := _mk_p(r + hw, a1)
	_quad(Vector3(i0.x, _mk_y(a0) + y1, i0.y), Vector3(i1.x, _mk_y(a1) + y1, i1.y), Vector3(o1.x, _mk_y(a1) + y1, o1.y),
			Vector3(o0.x, _mk_y(a0) + y1, o0.y), Vector3.UP, col.lightened(0.04))


## An obelisk lamp post on the balustrade of a face at bearing a: the pedestal with its cap, the
## tapering shaft, its cap and finial, the iron arms with a lantern either side along the
## balustrade and one on top (the glass lights at night).
func _mk_obelisk(outer: bool, a: float) -> void:
	var sgn := 1.0 if outer else -1.0
	var r := (MK_OUT if outer else MK_IN) - sgn * 0.3
	var y := _mk_y(a)
	_mk_frame(r, a, outer)
	_lbox(0.0, 0.0, 0.5, 0.5, y - 0.05, y + 1.25, MK_TRIM)
	_lbox(0.0, 0.0, 0.58, 0.58, y + 1.25, y + 1.4, MK_TRIM.lightened(0.05))
	var c := _w(0.0, 0.0)
	_frustum(_square(c, 0.36), y + 1.4, _square(c, 0.22), y + 4.4, MK_TRIM)
	_lbox(0.0, 0.0, 0.3, 0.3, y + 4.4, y + 4.55, MK_TRIM.lightened(0.05))
	_pyramid(_square(c, 0.2), y + 4.55, y + 4.85, MK_TRIM)
	var keep := _mode
	for s: float in [-1.0, 1.0]:
		var arm := _w(s * 0.85, 0.0)
		_beam(Vector3(c.x, y + 3.9, c.y), Vector3(arm.x, y + 4.05, arm.y), 0.07, PAL_IRON, false)
		_lbox(s * 0.85, 0.0, 0.05, 0.05, y + 3.55, y + 4.05, PAL_IRON)
		_mode = M_LAMP
		_lbox(s * 0.85, 0.0, 0.15, 0.15, y + 3.15, y + 3.55, MK_GLASS)
		_mode = keep
		_lbox(s * 0.85, 0.0, 0.18, 0.18, y + 3.55, y + 3.62, PAL_IRON)
	_lbox(0.0, 0.0, 0.05, 0.05, y + 4.85, y + 5.0, PAL_IRON)
	_mode = M_LAMP
	_lbox(0.0, 0.0, 0.16, 0.16, y + 5.0, y + 5.42, MK_GLASS)
	_mode = keep
	_pyramid(_square(c, 0.2), y + 5.42, y + 5.65, PAL_IRON)


## Woydyga's Syrena over the central pier on the inner face, facing the pit (north-west): the
## pedestal breaking the balustrade, the scaly tail coiled under her, the draped body, the shield
## on her left arm, the right arm raised over her head with the sword, the hair down her back.
func _mk_syrena() -> void:
	var r := MK_IN + 0.3
	var y := _mk_y(MK_MID)
	_mk_frame(r, MK_MID, false)
	_lbox(0.0, 0.1, 0.85, 0.7, y - 0.05, y + 1.35, MK_TRIM)
	_lbox(0.0, 0.1, 0.95, 0.8, y + 1.35, y + 1.5, MK_TRIM.lightened(0.05))
	var f := MK_FIGURE
	var b := y + 1.5
	var c := _w(0.0, 0.15)
	_frustum(_circle(c, 0.5, 8), b, _circle(_w(0.0, 0.1), 0.34, 8), b + 0.55, f.darkened(0.05))
	_beam(Vector3(_w(0.3, -0.2).x, b + 0.15, _w(0.3, -0.2).y), Vector3(_w(0.62, -0.35).x, b + 0.75, _w(0.62, -0.35).y), 0.2, f.darkened(0.05))
	_frustum(_circle(_w(0.0, 0.1), 0.32, 8), b + 0.55, _circle(_w(0.0, 0.08), 0.21, 8), b + 1.45, f)
	_frustum(_circle(_w(0.0, 0.08), 0.21, 8), b + 1.45, _circle(_w(0.0, 0.08), 0.16, 8), b + 1.6, f)
	_prism(_circle(_w(0.0, 0.1), 0.12, 8), b + 1.6, b + 1.9, f, f)
	_lbox(0.0, -0.08, 0.12, 0.06, b + 1.15, b + 1.8, f.darkened(0.08))
	var sh := _w(0.22, 0.08)
	var hand := _w(0.05, 0.02)
	_beam(Vector3(sh.x, b + 1.42, sh.y), Vector3(hand.x, b + 2.1, hand.y), 0.1, f)
	var tip := _w(-0.35, -0.1)
	_beam(Vector3(hand.x, b + 2.1, hand.y), Vector3(tip.x, b + 2.75, tip.y), 0.05, f.lightened(0.04))
	var sc := _w(-0.36, 0.22)
	_disc(Vector3(sc.x, b + 1.05, sc.y), Vector3(_b.x * 0.8 - _a.x * 0.6, 0.0, _b.y * 0.8 - _a.y * 0.6).normalized(), 0.36, 10, f.darkened(0.03))
	_disc(Vector3(sc.x, b + 1.05, sc.y), -Vector3(_b.x * 0.8 - _a.x * 0.6, 0.0, _b.y * 0.8 - _a.y * 0.6).normalized(), 0.36, 10, f.darkened(0.08))


## The allegorical group in the middle of the outer balustrade, carved both ways: a pedestal
## standing out of the face, the stele with the Vistula's medallion each side, the torch over it in
## its oak leaves, Warsaw seated with her mural crown and the book, Labour with the cogwheel.
func _mk_group() -> void:
	var r := MK_OUT - 0.3
	var y := _mk_y(MK_MID)
	_mk_frame(r, MK_MID, true)
	_lbox(0.0, 0.15, 2.7, 0.75, y - 0.05, y + 1.1, MK_TRIM)
	_lbox(0.0, 0.15, 2.8, 0.85, y + 1.1, y + 1.25, MK_TRIM.lightened(0.05))
	var f := MK_FIGURE
	var b := y + 1.25
	_lbox(0.0, 0.15, 0.55, 0.3, b - 0.05, b + 1.6, f)
	_disc(Vector3(_w(0.0, 0.5).x, b + 1.0, _w(0.0, 0.5).y), Vector3(_b.x, 0.0, _b.y), 0.38, 10, f.darkened(0.06))
	_disc(Vector3(_w(0.0, -0.2).x, b + 1.0, _w(0.0, -0.2).y), Vector3(-_b.x, 0.0, -_b.y), 0.38, 10, f.darkened(0.06))
	var tc := _w(0.0, 0.15)
	_frustum(_circle(tc, 0.32, 8), b + 1.6, _circle(tc, 0.2, 8), b + 1.85, f.darkened(0.04))
	_prism(_circle(tc, 0.1, 6), b + 1.85, b + 2.45, f, f)
	_pyramid(_circle(tc, 0.2, 6), b + 2.45, b + 2.95, f.lightened(0.05))
	for s: float in [-1.0, 1.0]:
		var c := _w(s * 1.45, 0.15)
		# Seated: the lap and the legs down the front of the plinth, the body, the head.
		_lbox(s * 1.45, 0.25, 0.42, 0.5, b, b + 0.55, f.darkened(0.04))
		_frustum(_circle(c, 0.36, 8), b + 0.55, _circle(c, 0.24, 8), b + 1.35, f)
		_prism(_circle(_w(s * 1.45, 0.2), 0.14, 8), b + 1.35, b + 1.65, f, f)
		if s < 0.0:
			# Warsaw: the mural crown and the book on her knee.
			_prism(_circle(_w(s * 1.45, 0.2), 0.16, 8), b + 1.65, b + 1.78, f.darkened(0.06), f.darkened(0.1))
			_lbox(s * 1.2, 0.55, 0.2, 0.14, b + 0.55, b + 0.7, f.darkened(0.12))
		else:
			# Labour: the cogwheel stood at his side.
			var g := _w(s * 2.15, 0.15)
			_disc(Vector3(g.x, b + 0.55, g.y), Vector3(_b.x, 0.0, _b.y), 0.45, 12, f.darkened(0.1))
			_disc(Vector3(g.x, b + 0.55, g.y), -Vector3(_b.x, 0.0, _b.y), 0.45, 12, f.darkened(0.14))


# --- the memorial ------------------------------------------------------------------------------

## Krzysztof "Szaya" Szaykowski's memorial: a rough granite stone on a low step, a dark bronze
## plaque on its face towards the viaduct (the default until F's photo: docs/QUESTIONS.md).
func _build_szaja(_site: Dictionary) -> void:
	_g = map.terrain_height(SZ_AT.x, SZ_AT.y)
	_mode = M_STONE
	_o = SZ_AT
	_b = SZ_FACE.normalized()
	_a = Vector2(-_b.y, _b.x)
	_lbox(0.0, 0.0, 0.95, 0.75, _g - 0.3, _g + 0.15, PAL_GREY_GRANITE.lightened(0.1))
	var foot := PackedVector2Array([_w(-0.6, -0.4), _w(0.1, -0.5), _w(0.62, -0.25), _w(0.55, 0.35), _w(-0.15, 0.42), _w(-0.62, 0.2)])
	var top := PackedVector2Array([_w(-0.45, -0.3), _w(0.05, -0.38), _w(0.4, -0.18), _w(0.38, 0.22), _w(-0.1, 0.3), _w(-0.42, 0.12)])
	_frustum(foot, _g + 0.15, top, _g + 1.35, PAL_GREY_GRANITE, PAL_GREY_GRANITE.darkened(0.06))
	_lbox(0.0, 0.36, 0.3, 0.02, _g + 0.75, _g + 1.1, PAL_BRONZE)
	_collide(_square(SZ_AT, 0.9))


# --- Polskie Towarzystwo Higieniczne (docs/landmarks/specs/pth_higieniczne.md) ----------------

const PTH_WING_AT := Vector2(-381.0, -928.0)
const PTH_EAVE := 14.7
const PTH_WALL := Color("#d8cfbf")
const PTH_BASE := Color("#82675b")
const PTH_ORDER := Color("#b7a589")
const PTH_FRAME := Color("#f1eee6")
const PTH_GLASS := Color("#546371")
const PTH_WING_FRAME := Color("#75625c")
const PTH_WING_GLASS := Color("#607780")
const PTH_STREET_TILE := Color("#825451")
const PTH_COURT_TILE := Color("#a66b55")
const PTH_ZINC := Color("#687c88")
# Cross sections from the uphill gable through the bend. The last section is the join to 31A.
const PTH_STREET := [
	Vector2(-430.9, -938.4), Vector2(-413.8, -949.8), Vector2(-408.8, -952.2),
	Vector2(-404.5, -952.9), Vector2(-398.5, -952.6), Vector2(-393.8, -950.2),
	Vector2(-390.0, -947.5), Vector2(-386.8, -944.1), Vector2(-385.0, -941.2),
]
const PTH_COURT := [
	Vector2(-424.6, -927.0), Vector2(-410.8, -936.8), Vector2(-409.0, -934.3),
	Vector2(-407.9, -933.0), Vector2(-405.0, -931.2), Vector2(-401.8, -930.8),
	Vector2(-398.3, -932.0), Vector2(-395.3, -934.1), Vector2(-390.7, -931.3),
]
# Vector3 holds x, rise above the eave, z.
const PTH_RIDGE := [
	Vector3(-427.75, 3.4, -932.7), Vector3(-410.0, 3.4, -944.9), Vector3(-405.7, 4.6, -944.3),
	Vector3(-401.7, 5.6, -942.3), Vector3(-400.5, 5.2, -942.5), Vector3(-396.2, 4.35, -941.7),
	Vector3(-393.2, 3.65, -940.1), Vector3(-390.85, 3.3, -938.7), Vector3(-387.85, 3.25, -936.25),
]
const PTH_WING_STREET := [
	Vector2(-382.7, -938.4), Vector2(-376.4, -929.6), Vector2(-368.0, -918.0), Vector2(-364.8, -913.4),
]
const PTH_WING_COURT := [
	Vector2(-388.2, -927.8), Vector2(-391.3, -920.9), Vector2(-375.5, -913.9), Vector2(-368.3, -910.7),
]
const PTH_WING_RIDGE := [
	Vector3(-385.45, 3.8, -933.1), Vector3(-382.2, 3.6, -925.8),
	Vector3(-371.75, 3.3, -915.95), Vector3(-366.55, 0.0, -912.05),
]
const PTH_HISTORIC_BAYS := [
	[1, 1, 1, 1, 1, 1, -0.55], [1], [1], [1, 1], [1.25, 1.25], [1], [1], [1, 1, -0.5],
]
const PTH_WING_BAYS := [[1.15], [1, 1, 1], [1, 1, 1, 1], [0.8]]


func _find_pth_higieniczne() -> void:
	var outline := _landmark("Polskie Towarzystwo Higieniczne")
	if outline.size() < 3:
		return
	var wing := _outline_at(PTH_WING_AT)
	if wing.size() < 3:
		# Earlier sector indices omit Karowa 31A from site_parts. Its model still has the footprint.
		var court := PTH_WING_COURT.duplicate()
		court.reverse()
		wing = PackedVector2Array([PTH_STREET[-1]] + PTH_WING_STREET + court + [PTH_COURT[-1]])
	_add_site("pth_higieniczne", [outline, wing])


## The tiled bend and the connected downhill wing share an eave and have a single outer wall.
func _build_pth_higieniczne(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var eave := _g + PTH_EAVE
	var street := PTH_STREET + PTH_WING_STREET
	var court := PTH_COURT + PTH_WING_COURT
	var ridge := PTH_RIDGE + PTH_WING_RIDGE
	var reverse_court := court.duplicate()
	reverse_court.reverse()
	var shell := PackedVector2Array(street + reverse_court)
	var extension := PTH_WALL.lerp(Color("#a9a9a7"), 0.22)
	var prior_flood := _flood
	for i in street.size() - 1:
		var wing := i >= PTH_STREET.size() - 1
		var wall := extension if wing else PTH_WALL
		var r0: Vector3 = ridge[i] + Vector3.UP * eave
		var r1: Vector3 = ridge[i + 1] + Vector3.UP * eave
		var zinc := i == street.size() - 2
		for on_street: bool in [true, false]:
			var side := street if on_street else court
			var a: Vector2 = side[i]
			var b: Vector2 = side[i + 1]
			var out := _out(shell, a, b) if on_street else _out(shell, b, a)
			var width := kit_front_out(a, b, out)
			kit_night("public_dark")
			if on_street:
				if not wing and i > 0:
					kit_flood(FLOOD_CREAM)
				_wall(a, b, _g - 0.9, _g + 3.60, out, PTH_BASE if not wing else wall.darkened(0.33))
				_wall(a, b, _g + 3.60, eave, out, wall)
				if wing:
					_pth_annex_front(width, PTH_WING_BAYS[i - PTH_HISTORIC_BAYS.size()], wall)
				else:
					_pth_historic_front(width, i)
				_flood = prior_flood
			else:
				_wall(a, b, _g - 0.9, eave, out, wall)
				if width > 2.4 and i < 10:
					var cols := _spread(0.16, width - 0.16, maxi(1, roundi(width / 3.3)))
					kit_panes(cols, [_g + 6.2, _g + 9.05, _g + 12.0], 0.88, 1.32, PTH_GLASS)
			var top := PTH_ZINC if zinc else (PTH_STREET_TILE if on_street else PTH_COURT_TILE)
			var pa := Vector3(a.x, eave, a.y)
			var pb := Vector3(b.x, eave, b.y)
			_pth_roof_triangle(pa, pb, r1, top)
			_pth_roof_triangle(pa, r1, r0, top)
	var gable_out := _out(shell, court[0], street[0])
	_wall(court[0], street[0], _g - 0.9, eave, gable_out, PTH_WALL)
	_tri(Vector3(street[0].x, eave, street[0].y), Vector3(court[0].x, eave, court[0].y),
			ridge[0] + Vector3.UP * eave, Vector3(gable_out.x, 0.0, gable_out.y), PTH_WALL,
			Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), PTH_EAVE)
	_wall(street[-1], court[-1], _g - 0.9, eave, _out(shell, street[-1], court[-1]), extension)
	_collide(shell)
	var plant := Vector2(-386.7, -930.0)
	kit_front(plant, plant + Vector2(0.58, 0.82))
	_lbox(0.0, 0.0, 2.45, 1.95, eave - 0.03, eave + 3.65,
			PTH_WALL.darkened(0.14), M_STONE, PTH_ZINC.darkened(0.12))
	for i: int in [1, 2, 3, 5, 7, 9, 10, 11]:
		var at: Vector3 = ridge[i]
		var pos := Vector2(at.x, at.z)
		var next: Vector3 = ridge[i + 1]
		kit_front(pos, Vector2(next.x, next.z))
		kit_chimney(0.0, 0.0, eave + at.y - 0.38, 1.53, PTH_COURT_TILE.lightened(0.17), 0.86)


## The local front of each facet runs downhill to uphill so its normal faces Karowa.
func _pth_historic_front(width: float, facet: int) -> void:
	var rhythm: Array = PTH_HISTORIC_BAYS[facet].duplicate()
	rhythm.reverse()
	var bays := kit_rhythm(0.12, width - 0.12, rhythm)
	var half_glass := minf(0.62, (width - 0.24) / rhythm.size() * 0.24)
	for u: float in bays:
		kit_tenement_window(u, _g + 4.02, 2.01, half_glass,
				PTH_FRAME, PTH_ORDER, Head.LINTEL, PTH_GLASS, Bars.CROSS)
		kit_tenement_window(u, _g + 7.67, 2.19, half_glass,
				PTH_FRAME, PTH_ORDER, Head.LINTEL, PTH_GLASS, Bars.CROSS)
		kit_tenement_window(u, _g + 12.28, 0.83, half_glass * 0.73,
				PTH_FRAME, PTH_ORDER, Head.ARCH, PTH_GLASS, Bars.MULLION)
		if facet > 0:
			var column := clampf(u - width * 0.5 / rhythm.size(), 0.39, width - 0.39)
			kit_column(column, 0.23, _g + 3.70, _g + 10.77, PTH_ORDER, 0.24)
		else:
			kit_lesenes(u - 1.13, u - 1.13, _g + 3.70, _g + 10.52, 1, PTH_ORDER, 0.30)
		if facet >= 2 and facet != 4:
			kit_casement(u, _g + 1.98, 0.92, half_glass * 0.68,
					PTH_FRAME, PTH_GLASS.darkened(0.24), Bars.MULLION, false)
	kit_ledge(0.035, width - 0.035, _g + 10.78, 0.40, PTH_ORDER, 0.20)
	kit_shade(0.06, width - 0.06, _g + 10.76, 0.20, PTH_WALL)
	kit_shade(0.05, width - 0.05, _g + 14.44, 0.23, PTH_WALL)
	if facet == 4:
		var entry := width * 0.50
		kit_gateway(entry, _g + 0.88, 2.52, 0.82, PTH_ORDER, false)
		var ground := _g
		_g = ground + 0.88
		kit_lobby(entry - 0.70, entry + 0.70, 2.30, Color("#cda780"))
		_g = ground


func _pth_annex_front(width: float, rhythm: Array, wall: Color) -> void:
	var bays := kit_rhythm(0.14, width - 0.14, rhythm)
	var half_glass := minf(0.83, (width - 0.28) / bays.size() * 0.34)
	kit_casements(bays, [_g + 4.11, _g + 7.82], 2.54, half_glass,
			PTH_WING_FRAME, PTH_WING_GLASS, Bars.MULLION, true)
	kit_ribbon(0.14, width - 0.14, _g + 12.24, 1.05,
			(width - 0.28) / bays.size(), PTH_WING_FRAME, PTH_WING_GLASS)
	kit_ledge(0.035, width - 0.035, _g + 10.78, 0.23, wall.darkened(0.16), 0.12)
	kit_shade(0.07, width - 0.07, _g + 14.43, 0.22, wall)
	if rhythm.size() == 3:
		kit_gateway(bays[1], _g + 0.48, 2.52, 0.82, PTH_WING_FRAME, false)


func _pth_roof_triangle(a: Vector3, b: Vector3, c: Vector3, colour: Color) -> void:
	var normal := (b - a).cross(c - a).normalized()
	if normal.y < 0.0:
		normal = -normal
	_tri(a, b, c, normal, colour, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


# --- Wydział Socjologii, Karowa 18 ----------------------------------------------------------

const SOCJOLOGII_WALL := Color("#e3e2da")
const SOCJOLOGII_ACCENT := Color("#918b80")
const SOCJOLOGII_FRAME := Color("#fbfcf5")
const SOCJOLOGII_GLASS := Color("#53616a")
const SOCJOLOGII_DECK := Color("#666770")
const SOCJOLOGII_PLANT := Color("#bab9b2")


func _find_socjologii() -> void:
	var outline := _landmark("Wydział Socjologii")
	if outline.size() >= 3:
		# The LoD2 bounds centre lands in the open court, outside the named walls.
		var main_run := _square(Vector2(-443.60, -979.13), 0.45)
		# The small north return has a separate LoD2 run inside the outline's hook.
		var low_return := _square(Vector2(-448.0, -998.4), 0.75)
		_add_site("socjologii", [outline, main_run], [low_return])
		sites[-1]["replaces_photo_front"] = "b369"


## The slightly higher street bar meets the spine and rear bar around the open court.
func _build_socjologii(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(Vector2(-439.3, -959.1), Vector2(-422.6, -970.7))
	var walls := _simplify(outline, 0.45)
	var deck := _g + 22.25
	var street_deck := _g + 22.8
	_prism(walls, _g - 1.0, deck, SOCJOLOGII_WALL, SOCJOLOGII_DECK)
	var street := _largest(Geometry2D.intersect_polygons(walls, _rect(10.0, -7.25, 18.0, 8.35)))
	_prism(street, deck, street_deck, SOCJOLOGII_WALL, SOCJOLOGII_DECK)
	_collide(walls)

	_lbox(3.5, -9.4, 2.65, 2.3, street_deck, street_deck + 2.8,
			SOCJOLOGII_PLANT, M_STONE, SOCJOLOGII_DECK.lightened(0.14))
	var service := _rect(-0.9, -26.4, 2.1, 3.1)
	_prism(service, deck, deck + 0.65, SOCJOLOGII_PLANT, Color.TRANSPARENT)
	var low := deck + 0.65
	var high := deck + 2.65
	var a := Vector3(service[0].x, low, service[0].y)
	var b := Vector3(service[1].x, low, service[1].y)
	var c := Vector3(service[2].x, high, service[2].y)
	var d := Vector3(service[3].x, high, service[3].y)
	var across := Vector3(_a.x, 0.0, _a.y)
	_tri(a, Vector3(d.x, low, d.z), d, -across, SOCJOLOGII_PLANT,
			Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, high - _g)
	_tri(b, c, Vector3(c.x, low, c.z), across, SOCJOLOGII_PLANT,
			Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, high - _g)
	_wall(service[2], service[3], low, high, _b, SOCJOLOGII_PLANT)
	_quad(a, b, c, d, (d - a).cross(b - a).normalized(), SOCJOLOGII_DECK.lightened(0.13))
	_lbox(1.8, -17.9, 1.45, 1.45, deck, deck + 0.55, SOCJOLOGII_PLANT)
	_hip(1.8, -17.9, 1.45, 1.45, deck + 0.55, 0.8, Color("#4b7489"))
	for u: float in [1.8, 13.65]:
		_lbox(u, -36.65, 1.25, 0.65, deck, deck + 1.2,
				SOCJOLOGII_PLANT, M_STONE, SOCJOLOGII_PLANT.darkened(0.12))
	_socjologii_facades(walls)


func _socjologii_facades(walls: PackedVector2Array) -> void:
	kit_face(0.055)
	kit_flat(3.82)
	kit_night("office_rows")
	var street := kit_rhythm(0.55, 19.65, [1.0, 1.0, 1.0, 1.0, 1.0])
	kit_casements(street, [_g + 7.15, _g + 10.75, _g + 14.4, _g + 18.03],
			2.6, 1.02, SOCJOLOGII_FRAME, SOCJOLOGII_GLASS, Bars.GRID, true, SOCJOLOGII_ACCENT)
	kit_shade(-0.2, 19.98, _g + 6.85, 0.08, SOCJOLOGII_ACCENT)
	for y: float in [10.5, 14.13, 17.76, 21.58, 22.43]:
		kit_shade(-0.2, 19.98, _g + y, 0.16, SOCJOLOGII_ACCENT)
	var entry_datum := _g
	_g += 2.65
	var door := street[0]
	var timber := Color("#765d49")
	kit_gateway(door, _g + 0.12, 3.32, 1.32, timber, false)
	kit_lobby(door - 1.20, door + 1.20, 3.32, Color("#a5bcc5"), true)
	_kquad(door - 0.05, door + 0.05, _g + 0.12, _g + 2.53, _face + 0.15, timber)
	_kquad(door - 1.20, door + 1.20, _g + 2.53, _g + 2.64, _face + 0.15, timber)
	var notices := [Color("#798c8b"), Color("#886c6b"), Color("#697f90"), Color("#777485")]
	for i in range(1, street.size()):
		var u := street[i]
		kit_shopfront(u, _g + 0.44, _g + 3.39, 1.38, SOCJOLOGII_FRAME, SOCJOLOGII_GLASS, SOCJOLOGII_ACCENT)
		_kquad(u - 1.1, u + 0.03, _g + 1.04, _g + 2.72, _face + 0.085, notices[i - 1])
		_kquad(u - 0.98, u - 0.11, _g + 2.35, _g + 2.48, _face + 0.12, SOCJOLOGII_FRAME)
	_g = entry_datum

	var court := [
		[Vector2(-442.1, -993.9), Vector2(-453.5, -985.7), 5],
		[Vector2(-453.5, -985.7), Vector2(-445.2, -974.4), 4],
		[Vector2(-445.2, -974.4), Vector2(-431.7, -983.8), 6],
	]
	var rows := [_g + 3.45, _g + 6.6, _g + 10.05, _g + 13.5, _g + 16.95, _g + 19.8]
	var rear_axis := _a
	var street_origin := _o
	for i in court.size():
		var edge: Array = court[i]
		var width := kit_front_out(edge[0], edge[1], _out(walls, edge[0], edge[1]))
		kit_face(0.07)
		kit_night("office_rows")
		var columns: Array[float] = []
		for j in int(edge[2]):
			columns.append(1.1 + (width - 2.2) * (j + 0.5) / int(edge[2]))
		if i == 1:
			kit_stair_strip(width - 1.35, _g + 4.1, _g + 21.14, 0.52, SOCJOLOGII_ACCENT,
					Color("#969487"), 3.4)
		kit_panes(columns, rows, 1.20, 1.28, SOCJOLOGII_GLASS)
	var street_normal := Vector2(-rear_axis.y, rear_axis.x)
	for i in walls.size():
		var a := walls[i]
		var b := walls[(i + 1) % walls.size()]
		var normal := _out(walls, a, b)
		if ((a + b) * 0.5 - street_origin).dot(street_normal) > -33.0 or normal.dot(street_normal) > -0.75:
			continue
		var width := kit_front_out(a, b, normal)
		if width >= 4.0:
			kit_night("office_rows")
			var columns := _spread(1.15, width - 1.15, maxi(2, roundi(width / 3.3)))
			kit_panes(columns, rows, 1.25, 1.3, SOCJOLOGII_GLASS)
