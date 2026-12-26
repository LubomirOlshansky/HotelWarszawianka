extends "res://scripts/landmarks/shared.gd"
## Karowa's serpentine (F, 2026-11-20; spec docs/landmarks/specs/wiadukt_markiewicza.md). One link of
const MK_ARCH_HW := 5.95
## The deck's walk height: MK_DECK.y at bearing MK_DECK.x, rising MK_DECK.z a degree westwards
## (the 1 m survey: -2.42 at 16.2 to -1.97 at 88.6; tools/karowa_heights.py DECK, whose check compares them).
const MK_DECK := Vector3(16.2, -2.42, 0.0062)
## The lower road at each passage's two mouths [inner, outer] (the map's tunnel pieces).
const MK_FLOOR := [Vector2(-7.81, -8.53), Vector2(-7.75, -8.05)]
## The arches: spring over the road, crown under the deck's walk.
const MK_SPRING := 1.1
const MK_CROWN := 0.85
## The roadway's kerbs on the deck: the survey's 11.2 m (tools/karowa_road.py DECK_W; its check compares them).
const MK_KERB := Vector2(34.1, 45.3)
## The obelisk lamp posts: [face (-1 inner, 1 outer), bearing].
const MK_OBELISKS := [[-1, 23.0], [-1, 83.5], [1, 28.0], [1, 46.4], [1, 59.8], [1, 78.4]]
## The bearing of the central pier (the Syrena inside, the group outside).
const MK_MID := 53.1
## Build steps (degrees): the faces and bands, and inside an arch.
const MK_STEP := 2.0
## The vaults' ribs, as shares of a passage's length.
const MK_RIBS: Array[float] = [0.06, 0.35, 0.65, 0.94]
const MK_ARCH_STEP := 0.9

## The third opening, between the two passages on the outer face: a glazed gallery front with a
## reddish portal (3D view 2026-12-22, Mapillary 1521175582293279): half width, spring over the
## forecourt, crown under the deck, how deep the glass stands.
const MK_GAL_HW := 4.7
const MK_GAL_SPRING := 2.1
const MK_GAL_CROWN := 1.3
const MK_GAL_DEEP := 0.8

const MK_STONE := Color("#dcc08c")  # warm ochre plaster and stone (Mapillary 159382432691721, 2025)
const MK_TRIM := Color("#e8d2a4")
const MK_SPANDREL := Color("#6e625c")  # rough dark grey-brown stone in the arches' corners
const MK_PLINTH := Color("#cdb181")
const MK_VAULT := Color("#dfcaa6")
const MK_PAVING := Color("#99958e")  # the walks' small grey setts
const MK_TERRACE := Color("#cbb793")  # the sand-coloured slabs in front of the gallery
const MK_FIGURE := Color("#c8b797")  # the weathered sandstone figures
const MK_WASH := 11.0  # metres under the deck where the night wash starts: 4 m below the lower road, or it burns out
const MK_CONE := Color("#91867a")  # the stone-clad cones where the ring meets the embankment
const MK_PORTAL := Color("#8c4a3c")
const MK_PANES := Color("#5d727b")
const MK_GLASS := Color("#ffe2b0")

## The memorial to "Szaya": its spot (the loop's island, facing the viaduct) and facing.
const SZ_AT := Vector2(-321.5, -945.5)
const SZ_FACE := Vector2(0.45, 0.89)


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
static func _mk_arch_y(x: float, spring: float, crown: float, hw := MK_ARCH_HW) -> float:
	var rise := maxf(crown - spring, 0.3)
	var rs := (rise * rise + hw * hw) / (2.0 * rise)
	var ax := minf(absf(x), hw)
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
	_g = _mk_y(MK_MID) - MK_WASH  # heights in the night wash are measured from here
	_mode = M_STONE
	kit_flood(FLOOD_WARM)  # washed yellow from the ground at night (Mapillary 181361440403384)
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
	_mk_gallery()
	_mk_ground()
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
	if r > 40.0:
		var g := rad_to_deg(asin(MK_GAL_HW / r))
		for i in 9:
			ss.append(MK_MID - g + 2.0 * g * i / 8.0)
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


## A stone quad the floodlights reach: its uv carries the height over the lower road, which is what the
## night wash reads (a quad with no uv counts as a top and stays dark, building.gdshader M_STONE).
func _mk_washed(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	_quad(a, b, c, d, n, col, Vector2(0.0, a.y - _g), Vector2(0.0, b.y - _g), Vector2(0.0, c.y - _g),
			Vector2(0.0, d.y - _g), MK_WASH)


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
		_mk_washed(Vector3(p0.x, lo0, p0.y), Vector3(p1.x, lo1, p1.y), Vector3(p1.x, hi1, p1.y), Vector3(p0.x, hi0, p0.y),
				Vector3(o.x, 0.0, o.y), col)
		_quad(Vector3(q0.x, hi0, q0.y), Vector3(q1.x, hi1, q1.y), Vector3(p1.x, hi1, p1.y), Vector3(p0.x, hi0, p0.y),
				Vector3.UP, col.lightened(0.04))
		_mk_washed(Vector3(q0.x, lo0, q0.y), Vector3(q1.x, lo1, q1.y), Vector3(p1.x, lo1, p1.y), Vector3(p0.x, lo0, p0.y),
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
		elif outer and absf(am - MK_MID) < rad_to_deg(asin(MK_GAL_HW / r)):
			y0 = _mk_gallery_y(a0)
			y1 = _mk_gallery_y(a1)
			col = MK_STONE
		_mk_washed(Vector3(p0.x, y0, p0.y), Vector3(p1.x, y1, p1.y), Vector3(p1.x, _mk_y(a1), p1.y), Vector3(p0.x, _mk_y(a0), p0.y), n, col)
		if k < 0:
			# The lower level can't drive into the ring (a metre under the deck at most).
			map._solid(&"struct_wall", PackedVector3Array([Vector3(p0.x, feet[i] - 0.6, p0.y), Vector3(p1.x, feet[i + 1] - 0.6, p1.y),
					Vector3(p1.x, _mk_y(a1) - 1.0, p1.y), Vector3(p0.x, feet[i] - 0.6, p0.y),
					Vector3(p1.x, _mk_y(a1) - 1.0, p1.y), Vector3(p0.x, _mk_y(a0) - 1.0, p0.y)]), _r2)
	# The bands, run by run between the openings (the plinth and the impost stop at each).
	var runs: Array = []
	var start := MK_A0
	var gaps: Array = []
	for phi: float in MK_ARCH:
		gaps.append([phi, rad_to_deg(asin(MK_ARCH_HW / r))])
	if outer:
		gaps.insert(1, [MK_MID, rad_to_deg(asin(MK_GAL_HW / r))])
	for g: Array in gaps:
		runs.append([start, float(g[0]) - float(g[1])])
		start = float(g[0]) + float(g[1])
	runs.append([start, MK_A1])
	for run: Array in runs:
		var fl := _mk_floor((float(run[0]) + float(run[1])) * 0.5, outer)
		# A pier's foot takes the wall beside each passage: the bands end at it.
		var pad := rad_to_deg(1.6 / r)
		var b0 := float(run[0]) + (0.0 if is_equal_approx(float(run[0]), MK_A0) or run == runs[2] and outer else pad)
		var b1 := float(run[1]) - (0.0 if is_equal_approx(float(run[1]), MK_A1) or run == runs[1] and outer else pad)
		_mk_band(r, outer, b0, b1, minf(fl, -8.6) - 0.4, fl + 0.55, 0.14, MK_PLINTH, false)
		_mk_band(r, outer, b0, b1, fl + MK_SPRING + 0.75, fl + MK_SPRING + 0.95, 0.12, MK_TRIM, false)
	# The cornice: a fascia, the modillions and the corona over them.
	_mk_band(r, outer, MK_A0, MK_A1, -0.62, -0.42, 0.12, MK_TRIM)
	_mk_band(r, outer, MK_A0, MK_A1, -0.2, -0.02, 0.5, MK_TRIM)
	_mk_modillions(r, outer)
	# The piers: either side of each passage a rusticated foot, a tall pilaster and its capital; the
	# face's two ends close with a plain pilaster.
	for a: float in [MK_A0 + rad_to_deg(0.45 / r), MK_A1 - rad_to_deg(0.45 / r)]:
		_mk_frame(r, a, outer)
		_lbox(0.0, 0.08, 0.42, 0.1, _mk_floor(a, outer) + 0.5, _mk_y(a) - 0.62, MK_TRIM)
	for k in MK_ARCH.size():
		for side: float in [-1.0, 1.0]:
			_mk_pier(r, MK_ARCH[k], side, outer)
	for k in MK_ARCH.size():
		_mk_archivolt(k, r, outer)
	# The inner face's narrow pier: the relief in its niche under the Syrena.
	if not outer:
		_mk_frame(r, MK_MID, outer)
		var fl := _mk_floor(MK_MID, outer)
		_lbox(0.0, 0.16, 0.62, 0.16, fl + 0.35, fl + 2.0, MK_TRIM)
		_disc(Vector3(_w(0.0, 0.37).x, fl + 2.0, _w(0.0, 0.37).y), Vector3(_b.x, 0.0, _b.y), 0.62, 10, MK_TRIM)
		_lbox(0.0, 0.34, 0.38, 0.1, fl + 0.55, fl + 1.9, MK_FIGURE.darkened(0.12))
		_disc(Vector3(_w(0.0, 0.5).x, fl + 1.75, _w(0.0, 0.5).y), Vector3(_b.x, 0.0, _b.y), 0.3, 8, MK_FIGURE)


## The gallery opening's soffit at bearing a.
func _mk_gallery_y(a: float) -> float:
	return _mk_arch_y(MK_OUT * sin(deg_to_rad(a - MK_MID)), _mk_floor(MK_MID, true) + MK_GAL_SPRING, _mk_y(MK_MID) - MK_GAL_CROWN, MK_GAL_HW)


## The row of blocks under the cornice, one every 1.15 m: front, two sides and the underside.
func _mk_modillions(r: float, outer: bool) -> void:
	var step := rad_to_deg(1.15 / r)
	var a := MK_A0 + step * 0.5
	while a < MK_A1:
		_mk_frame(r, a, outer)
		var y := _mk_y(a)
		var p := [_w(-0.17, 0.1), _w(0.17, 0.1), _w(0.17, 0.42), _w(-0.17, 0.42)]
		var c := MK_TRIM.darkened(0.06)
		for e: Array in [[1, 2, _a], [2, 3, _b], [3, 0, -_a]]:
			var q0: Vector2 = p[e[0]]
			var q1: Vector2 = p[e[1]]
			var n: Vector2 = e[2]
			_mk_washed(Vector3(q0.x, y - 0.42, q0.y), Vector3(q1.x, y - 0.42, q1.y), Vector3(q1.x, y - 0.2, q1.y), Vector3(q0.x, y - 0.2, q0.y),
					Vector3(n.x, 0.0, n.y), c)
		_mk_washed(Vector3(p[0].x, y - 0.42, p[0].y), Vector3(p[1].x, y - 0.42, p[1].y), Vector3(p[2].x, y - 0.42, p[2].y),
				Vector3(p[3].x, y - 0.42, p[3].y), Vector3.DOWN, c.darkened(0.2))
		a += step


## One pier beside passage arch `phi` (side -1 or 1): four deep courses at its foot with the joints
## cut back between them, the pilaster with its capital, the garland on it where a lamp post stands
## over it, and the wall lantern on its arch edge.
func _mk_pier(r: float, phi: float, side: float, outer: bool) -> void:
	var a := phi + side * rad_to_deg(asin((MK_ARCH_HW + 0.8) / r))
	_mk_frame(r, a, outer)
	var fl := _mk_floor(phi, outer)
	var y := _mk_y(a)
	_lbox(0.0, 0.1, 0.72, 0.16, fl - 0.3, fl + 1.95, MK_STONE.darkened(0.16))
	for c in 4:
		_lbox(0.0, 0.16, 0.78, 0.2, fl + 0.04 + 0.46 * c, fl + 0.42 + 0.46 * c, MK_TRIM)
	_lbox(0.0, 0.1, 0.6, 0.12, fl + 1.8, y - 0.6, MK_TRIM.darkened(0.02))
	_lbox(0.0, 0.16, 0.72, 0.18, y - 1.0, y - 0.8, MK_TRIM.lightened(0.04))
	for o: Array in MK_OBELISKS:
		if (int(o[0]) > 0) == outer and absf(float(o[1]) - a) < 2.5:
			_disc(Vector3(_w(0.0, 0.36).x, y - 1.25, _w(0.0, 0.36).y), Vector3(_b.x, 0.0, _b.y), 0.4, 8, MK_FIGURE)
	# The lantern on its bracket, at the arch's edge of the pier (the frame's u runs westwards on the
	# outer face and eastwards on the inner one).
	var u := (-side if outer else side) * 0.5
	var at := _w(u, 0.75)
	var from := _w(u, 0.3)
	_beam(Vector3(from.x, fl + 2.35, from.y), Vector3(at.x, fl + 2.4, at.y), 0.07, PAL_IRON, false)
	_frustum(_square(at, 0.12), fl + 2.4, _square(at, 0.2), fl + 2.85, MK_GLASS)
	_pyramid(_square(at, 0.24), fl + 2.85, fl + 3.1, PAL_IRON)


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
			_mk_washed(prev_in, cur_in, cur_out, prev_out, Vector3(o.x, 0.0, o.y), MK_TRIM)
			# The ring's soffit edge, so it doesn't read as paper from below.
			var qa := _mk_p(r, phi + rad_to_deg(asin(clampf(x / r, -1.0, 1.0))))
			var xp := -MK_ARCH_HW + 2.0 * MK_ARCH_HW * (s - 1) / steps
			var qb := _mk_p(r, phi + rad_to_deg(asin(clampf(xp / r, -1.0, 1.0))))
			# Square to the arc there: straight down is over 60 degrees off beside the springs of an arch this tall.
			var xm := (x + xp) * 0.5
			var under := -Vector2(xm, sqrt(maxf(rs * rs - xm * xm, 0.0))) / rs
			var along := deg_to_rad(phi)
			_mk_washed(prev_in, cur_in, Vector3(qa.x, y, qa.y), Vector3(qb.x, prev_in.y, qb.y),
					Vector3(-sin(along) * under.x, under.y, cos(along) * under.x), MK_TRIM.darkened(0.12))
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
		var inner0: Vector2 = at.call(x0, false)
		var outer0: Vector2 = at.call(x0, true)
		var inner1: Vector2 = at.call(x1, false)
		var outer1: Vector2 = at.call(x1, true)
		var a0 := Vector3(inner0.x, _mk_arch_y(x0, fi + MK_SPRING, crown), inner0.y)
		var b0 := Vector3(outer0.x, _mk_arch_y(x0, fo + MK_SPRING, crown), outer0.y)
		var a1 := Vector3(inner1.x, _mk_arch_y(x1, fi + MK_SPRING, crown), inner1.y)
		var b1 := Vector3(outer1.x, _mk_arch_y(x1, fo + MK_SPRING, crown), outer1.y)
		var xm := (x0 + x1) * 0.5
		var nrm := (-ut * signf(xm) * absf(xm) / MK_ARCH_HW)
		var n := Vector3(nrm.x, -1.0, nrm.y).normalized()
		var crown0 := 0.16 * (1.0 - absf(x0) / MK_ARCH_HW)
		var crown1 := 0.16 * (1.0 - absf(x1) / MK_ARCH_HW)
		# Along the passage: plain bays between moulded ribs across it (Mapillary 2043743136515621).
		var t0 := 0.0
		for c in MK_RIBS.size() + 1:
			var ends: Array = [[t0, 1.0, false]]
			if c < MK_RIBS.size():
				ends = [[t0, MK_RIBS[c] - 0.02, false], [MK_RIBS[c] - 0.02, MK_RIBS[c] + 0.02, true]]
			for e: Array in ends:
				var e0 := float(e[0])
				var e1 := float(e[1])
				var stone := MK_TRIM.lightened(0.025) if e[2] else MK_VAULT
				_mk_vault_quad(PackedVector3Array([a0.lerp(b0, e0), a0.lerp(b0, e1), a1.lerp(b1, e1), a1.lerp(b1, e0)]),
						PackedColorArray([_mk_vault_colour(stone, e0, crown0), _mk_vault_colour(stone, e1, crown0),
								_mk_vault_colour(stone, e1, crown1), _mk_vault_colour(stone, e0, crown1)]), n)
				t0 = e1
	for side: float in [-1.0, 1.0]:
		var x := side * MK_ARCH_HW
		var a: Vector2 = at.call(x, false)
		var b: Vector2 = at.call(x, true)
		var inward := Vector3(-ut.x * side, 0.0, -ut.y * side)
		var start := Vector3(a.x, fi, a.y)
		var end := Vector3(b.x, fo, b.y)
		var depths := PackedFloat32Array([0.0, 0.04, 0.35, 0.65, 0.96, 1.0])
		# The walk is 0.12 m up. Damp stone fades back to the wall colour 0.4 m above it.
		var heights := PackedFloat32Array([-0.4, 0.40, 0.52, MK_SPRING])
		var wall := MK_VAULT.darkened(0.10)
		for i in depths.size() - 1:
			var p := start.lerp(end, depths[i])
			var q := start.lerp(end, depths[i + 1])
			var cp := _mk_vault_colour(wall, depths[i], 0.0)
			var cq := _mk_vault_colour(wall, depths[i + 1], 0.0)
			var shades_p := PackedColorArray([cp.darkened(0.25), cp.darkened(0.25), cp, cp])
			var shades_q := PackedColorArray([cq.darkened(0.25), cq.darkened(0.25), cq, cq])
			for j in heights.size() - 1:
				var low := Vector3.UP * heights[j]
				var high := Vector3.UP * heights[j + 1]
				_mk_vault_quad(PackedVector3Array([p + low, q + low, q + high, p + high]),
						PackedColorArray([shades_p[j], shades_q[j], shades_q[j + 1], shades_p[j + 1]]), inward)
		map._solid(&"struct_wall", PackedVector3Array([Vector3(a.x, fi - 1.0, a.y), Vector3(b.x, fo - 1.0, b.y),
				Vector3(b.x, crown - 0.2, b.y), Vector3(a.x, fi - 1.0, a.y), Vector3(b.x, crown - 0.2, b.y),
				Vector3(a.x, crown - 0.2, a.y)]), _r2)
		# The walk along the side, a kerb's height over the road, from its kerb (tools/karowa_road.py PASS_W) to the wall.
		var c: Vector2 = at.call(side * 3.0, false)
		var d: Vector2 = at.call(side * 3.0, true)
		_quad(Vector3(c.x, fi + 0.12, c.y), Vector3(d.x, fo + 0.12, d.y), Vector3(b.x, fo + 0.12, b.y),
				Vector3(a.x, fi + 0.12, a.y), Vector3.UP, MK_PAVING.darkened(0.05))
		_quad(Vector3(c.x, fi - 0.3, c.y), Vector3(d.x, fo - 0.3, d.y), Vector3(d.x, fo + 0.12, d.y),
				Vector3(c.x, fi + 0.12, c.y), -inward, MK_PLINTH)


static func _mk_vault_colour(stone: Color, depth: float, crown: float) -> Color:
	var shade := smoothstep(0.04, 0.42, minf(depth, 1.0 - depth))
	return stone.lightened(0.055 * (1.0 - shade)).darkened(0.23 * shade + crown * lerpf(0.24, 1.0, shade))


## The washed stone quad with a colour at each corner, keeping the kit's roof and picking grids.
func _mk_vault_quad(points: PackedVector3Array, colours: PackedColorArray, n: Vector3) -> void:
	st.set_normal(n)
	st.set_uv2(Vector2(_flooded(_mode), _flood_top if _flood and _flood_top > 0.0 else MK_WASH))
	for i in 2:
		var b := i + 1
		var c := i + 2
		if ((points[b] - points[0]).cross(points[c] - points[0]).dot(n) > 0.0) == CLOCKWISE_FRONT:
			var swap := b
			b = c
			c = swap
		for j: int in [0, b, c]:
			st.set_color(colours[j])
			st.set_uv(Vector2(0.0, points[j].y - _g))
			st.add_vertex(points[j])
		if not _no_roof:
			map._roof_triangle(points[0], points[b], points[c], absf(n.y) >= 0.3)
		if _id > 0:
			_mark_pick(points[0], points[b], points[c])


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


## The balustrade on a face: a plinth, the pierced panels (a darker field with carved wheels), the
## rail with its two slopes, and the scroll-topped posts (left out where a lamp post or a statue's
## pedestal stands); its collider over the drop.
func _mk_balustrade(outer: bool) -> void:
	var sgn := 1.0 if outer else -1.0
	var r := (MK_OUT if outer else MK_IN) - sgn * 0.3
	var n := ceili((MK_A1 - MK_A0) / MK_STEP)
	for i in n:
		var a0 := MK_A0 + (MK_A1 - MK_A0) * i / n
		var a1 := MK_A0 + (MK_A1 - MK_A0) * (i + 1) / n
		_mk_ringbox(r, 0.22, a0, a1, 0.0, 0.2, MK_TRIM)
		_mk_ringbox(r, 0.09, a0, a1, 0.2, 0.86, MK_STONE.darkened(0.42))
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
	# The posts, about 2.9 m apart, scroll-topped and higher than the rail; between two of them the
	# panel's three carved wheels on the pierced field, on both sides.
	var face := 1 if outer else -1
	var bays := roundi((MK_A1 - MK_A0) / rad_to_deg(2.9 / r))
	var step := (MK_A1 - MK_A0) / bays
	var free := func(a: float, pad: float) -> bool:
		if absf(a - MK_MID) < rad_to_deg(((7.0 if outer else 1.2) + pad) / r):
			return false
		for o: Array in MK_OBELISKS:
			if int(o[0]) == face and absf(a - float(o[1])) < rad_to_deg((0.8 + pad) / r):
				return false
		return true
	for i in bays + 1:
		var a := MK_A0 + step * i
		if i == 0:
			a += rad_to_deg(0.3 / r)
		elif i == bays:
			a -= rad_to_deg(0.3 / r)
		var y := _mk_y(a)
		if free.call(a, 0.2):
			_mk_frame(r, a, outer)
			_lbox(0.0, 0.0, 0.27, 0.27, y, y + 1.2, MK_TRIM)
			_mk_scroll(y + 1.2)
		if i == bays:
			break
		for k: float in [0.25, 0.5, 0.75]:
			var b := a + step * k
			if not free.call(b, 0.3):
				continue
			_mk_frame(r, b, outer)
			for s: float in [-1.0, 1.0]:
				var c := _w(0.0, s * 0.12)
				_mk_wheel(Vector3(c.x, _mk_y(b) + 0.53, c.y), Vector2(_b.x, _b.y) * s, 0.3, MK_TRIM.lightened(0.06))


## A plain triangle of the viaduct (no wall coordinates).
func _mk_tri(a: Vector3, b: Vector3, c: Vector3, n: Vector3, col: Color) -> void:
	_tri(a, b, c, n, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## A post's rounded top in the frame just set: a half drum lying across the balustrade.
func _mk_scroll(y: float) -> void:
	var prev := Vector2(-0.32, 0.0)
	for k in range(1, 6):
		var t := PI - PI * k / 5.0
		var cur := Vector2(cos(t) * 0.32, sin(t) * 0.3)
		var m := (prev + cur) * 0.5
		var p0 := _w(prev.x, -0.32)
		var p1 := _w(prev.x, 0.32)
		var q0 := _w(cur.x, -0.32)
		var q1 := _w(cur.x, 0.32)
		_mk_washed(Vector3(p0.x, y + prev.y, p0.y), Vector3(p1.x, y + prev.y, p1.y), Vector3(q1.x, y + cur.y, q1.y), Vector3(q0.x, y + cur.y, q0.y),
				Vector3(_a.x * m.x, m.y + 0.1, _a.y * m.x).normalized(), MK_TRIM.lightened(0.03))
		for s: float in [-1.0, 1.0]:
			var c := _w(0.0, s * 0.32)
			var e0 := p0 if s < 0.0 else p1
			var e1 := q0 if s < 0.0 else q1
			_mk_tri(Vector3(c.x, y, c.y), Vector3(e0.x, y + prev.y, e0.y), Vector3(e1.x, y + cur.y, e1.y), Vector3(_b.x * s, 0.0, _b.y * s), MK_TRIM)
		prev = cur


## A carved wheel (a hexagon, four triangles) facing `n` in plan.
func _mk_wheel(c: Vector3, n: Vector2, rad: float, col: Color) -> void:
	var side := Vector3(-n.y, 0.0, n.x)
	var at := func(k: int) -> Vector3:
		return c + (side * cos(TAU * k / 6.0) + Vector3.UP * sin(TAU * k / 6.0)) * rad
	var nn := Vector3(n.x, 0.0, n.y)
	_mk_washed(at.call(0), at.call(1), at.call(2), at.call(3), nn, col)
	_mk_washed(at.call(3), at.call(4), at.call(5), at.call(6), nn, col)


## An annular box on the ring: centre radius r, half width hw (across), from bearing a0 to a1,
## from deck height + y0 to + y1: its two sides and its top.
func _mk_ringbox(r: float, hw: float, a0: float, a1: float, y0: float, y1: float, col: Color) -> void:
	for s: float in [-1.0, 1.0]:
		var p0 := _mk_p(r + s * hw, a0)
		var p1 := _mk_p(r + s * hw, a1)
		var o := _mk_out(true, (a0 + a1) * 0.5) * s
		_mk_washed(Vector3(p0.x, _mk_y(a0) + y0, p0.y), Vector3(p1.x, _mk_y(a1) + y0, p1.y), Vector3(p1.x, _mk_y(a1) + y1, p1.y),
				Vector3(p0.x, _mk_y(a0) + y1, p0.y), Vector3(o.x, 0.0, o.y), col)
	var i0 := _mk_p(r - hw, a0)
	var i1 := _mk_p(r - hw, a1)
	var o0 := _mk_p(r + hw, a0)
	var o1 := _mk_p(r + hw, a1)
	_quad(Vector3(i0.x, _mk_y(a0) + y1, i0.y), Vector3(i1.x, _mk_y(a1) + y1, i1.y), Vector3(o1.x, _mk_y(a1) + y1, o1.y),
			Vector3(o0.x, _mk_y(a0) + y1, o0.y), Vector3.UP, col.lightened(0.04))


## An obelisk lamp post on the balustrade of a face at bearing a (Mapillary 170408941629760): the
## square pedestal, the bulging garlanded drum, the tapering shaft with its little crown, and two
## black iron arms with a lantern hanging from each (the glass lights at night).
func _mk_obelisk(outer: bool, a: float) -> void:
	var sgn := 1.0 if outer else -1.0
	var r := (MK_OUT if outer else MK_IN) - sgn * 0.3
	var y := _mk_y(a)
	_mk_frame(r, a, outer)
	var c := _w(0.0, 0.0)
	_lbox(0.0, 0.0, 0.62, 0.58, y - 0.05, y + 1.3, MK_TRIM)
	_lbox(0.0, 0.0, 0.72, 0.68, y + 1.3, y + 1.45, MK_TRIM.lightened(0.05))
	_frustum(_circle(c, 0.42, 8), y + 1.45, _circle(c, 0.6, 8), y + 1.8, MK_TRIM.darkened(0.05))
	_frustum(_circle(c, 0.6, 8), y + 1.8, _circle(c, 0.42, 8), y + 2.1, MK_TRIM)
	_frustum(_square(c, 0.36), y + 2.1, _square(c, 0.23), y + 4.75, MK_TRIM)
	_lbox(0.0, 0.0, 0.3, 0.3, y + 4.75, y + 4.9, MK_TRIM.lightened(0.05))
	_pyramid(_square(c, 0.24), y + 4.9, y + 5.25, MK_TRIM)
	var keep := _mode
	for s: float in [-1.0, 1.0]:
		var mid := _w(s * 0.5, 0.0)
		var arm := _w(s * 0.95, 0.0)
		_beam(Vector3(c.x, y + 3.75, c.y), Vector3(mid.x, y + 4.15, mid.y), 0.09, PAL_IRON, false)
		_beam(Vector3(mid.x, y + 4.15, mid.y), Vector3(arm.x, y + 4.0, arm.y), 0.09, PAL_IRON, false)
		_frustum(_square(arm, 0.24), y + 3.5, _square(arm, 0.08), y + 3.95, PAL_IRON)
		_mode = M_LAMP
		_frustum(_square(arm, 0.1), y + 3.12, _square(arm, 0.2), y + 3.5, MK_GLASS)
		_mode = keep


## Woydyga's Syrena over the central pier on the inner face, facing the pit (north-west): the
## pedestal breaking the balustrade, the scaly tail coiled under her, the draped body, the shield
## on her left arm, the right arm raised over her head with the sword, the hair down her back.
func _mk_syrena() -> void:
	var r := MK_IN + 0.3
	var y := _mk_y(MK_MID)
	_mk_frame(r, MK_MID, false)
	_lbox(0.0, 0.1, 1.05, 0.8, y - 0.05, y + 0.9, MK_TRIM)
	_lbox(0.0, 0.1, 0.8, 0.66, y + 0.9, y + 1.8, MK_TRIM)
	_lbox(0.0, 0.1, 0.95, 0.8, y + 1.8, y + 1.98, MK_TRIM.lightened(0.05))
	_disc(Vector3(_w(0.0, 0.79).x, y + 1.35, _w(0.0, 0.79).y), Vector3(_b.x, 0.0, _b.y), 0.34, 8, MK_FIGURE.darkened(0.08))
	var f := MK_FIGURE
	var b := y + 1.98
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
	_lbox(0.0, 0.15, 2.45, 0.8, y - 0.05, y + 0.55, MK_TRIM.darkened(0.03))
	_lbox(0.0, 0.15, 2.2, 0.7, y + 0.55, y + 1.75, MK_TRIM)
	_lbox(0.0, 0.15, 2.3, 0.78, y + 1.75, y + 1.95, MK_TRIM.lightened(0.05))
	# The wall sweeps down from the pedestal to the lamp posts either side of it.
	for s: float in [-1.0, 1.0]:
		var top := 1.75
		for k in 4:
			_lbox(s * (2.75 + 0.95 * k), 0.0, 0.5, 0.3, y - 0.05, y + top, MK_TRIM)
			top = maxf(1.14, top - 0.34)  # clear of the rail's ridge (1.08)
	var f := MK_FIGURE
	var b := y + 1.95
	# One tall mass of figures and stone cloth, as wide as the pedestal and higher than the lamp
	# posts' drums (Mapillary 170408941629760): the stele behind, two bodies leaning on it with their heads
	# together under the oak crown, the cloth swept off the right shoulder down to the wall.
	_mk_blob(Vector3(0.0, b + 0.75, 0.15), Vector3(1.75, 1.0, 0.72), f.darkened(0.1))
	_mk_blob(Vector3(0.0, b + 1.75, 0.08), Vector3(0.6, 1.25, 0.42), f.darkened(0.14))
	_mk_blob(Vector3(-0.62, b + 1.6, 0.2), Vector3(0.62, 1.2, 0.56), f)
	_mk_blob(Vector3(0.6, b + 1.5, 0.12), Vector3(0.66, 1.15, 0.58), f.darkened(0.05))
	_mk_blob(Vector3(-0.34, b + 2.72, 0.24), Vector3(0.3, 0.36, 0.3), f.lightened(0.04))
	_mk_blob(Vector3(0.32, b + 2.6, 0.2), Vector3(0.3, 0.34, 0.3), f)
	_mk_blob(Vector3(-0.04, b + 2.98, 0.14), Vector3(0.62, 0.3, 0.4), f.darkened(0.12))
	_mk_blob(Vector3(-1.65, b + 0.95, 0.3), Vector3(0.5, 0.75, 0.5), f.lightened(0.03))
	_mk_blob(Vector3(-1.6, b + 1.85, 0.3), Vector3(0.22, 0.27, 0.22), f)
	_mk_blob(Vector3(1.55, b + 0.95, 0.25), Vector3(0.8, 0.6, 0.55), f.darkened(0.03))
	_mk_blob(Vector3(2.2, b + 0.1, 0.25), Vector3(0.55, 0.8, 0.5), f.darkened(0.08))
	# The Vistula's medallion on each side of the stele, Labour's cogwheel at the foot.
	for s: float in [-1.0, 1.0]:
		var m := _w(0.0, 0.15 + s * 0.78)
		_disc(Vector3(m.x, b + 0.85, m.y), Vector3(_b.x, 0.0, _b.y) * s, 0.42, 10, f.lightened(0.05))


## A carved mass in the frame just set: an eight-sided blob at c (u, height, v) with radii `rad`.
func _mk_blob(c: Vector3, rad: Vector3, col: Color) -> void:
	var at := func(k: int, h: float) -> Vector3:
		var w := sqrt(maxf(0.0, 1.0 - h * h))
		var t := TAU * k / 8.0
		var p := _w(c.x + cos(t) * rad.x * w, c.z + sin(t) * rad.z * w)
		return Vector3(p.x, c.y + h * rad.y, p.y)
	var m := _w(c.x, c.z)
	var mid := Vector3(m.x, c.y, m.y)
	for k in 8:
		for h: Array in [[-0.6, 0.25], [0.25, 0.8]]:
			var p: Array = [at.call(k, h[0]), at.call(k + 1, h[0]), at.call(k + 1, h[1]), at.call(k, h[1])]
			var n: Vector3 = (p[2] - p[0]).cross(p[3] - p[1]).normalized()
			if n.dot((p[0] + p[2]) * 0.5 - mid) < 0.0:
				n = -n
			_mk_washed(p[0], p[1], p[2], p[3], n, col)
		_mk_tri(at.call(k, 0.8), at.call(k + 1, 0.8), Vector3(m.x, c.y + rad.y, m.y), Vector3(0.0, 1.0, 0.0), col.lightened(0.04))


## The gallery front under the group: the reveal round the opening, the glass set back in it with its
## posts and transom, the reddish portal in the middle. Lit from inside at night (M_PAVILION).
func _mk_gallery() -> void:
	var g := rad_to_deg(asin(MK_GAL_HW / MK_OUT))
	var fl := _mk_floor(MK_MID, true)
	var back := MK_OUT - MK_GAL_DEEP
	var keep := _mode
	for i in 8:
		var a0 := MK_MID - g + 2.0 * g * i / 8.0
		var a1 := MK_MID - g + 2.0 * g * (i + 1) / 8.0
		var y0 := _mk_gallery_y(a0)
		var y1 := _mk_gallery_y(a1)
		var p0 := _mk_p(MK_OUT, a0)
		var p1 := _mk_p(MK_OUT, a1)
		var q0 := _mk_p(back, a0)
		var q1 := _mk_p(back, a1)
		var o := _mk_out(true, (a0 + a1) * 0.5)
		_mk_washed(Vector3(p0.x, y0, p0.y), Vector3(p1.x, y1, p1.y), Vector3(q1.x, y1, q1.y), Vector3(q0.x, y0, q0.y), Vector3.DOWN, MK_TRIM.darkened(0.12))
		_mode = M_PAVILION
		_quad(Vector3(q0.x, fl - 0.3, q0.y), Vector3(q1.x, fl - 0.3, q1.y), Vector3(q1.x, y1, q1.y), Vector3(q0.x, y0, q0.y), Vector3(o.x, 0.0, o.y), MK_PANES)
		_mode = keep
		# The arch's cream ring, a hand proud of the wall.
		var e0 := _mk_p(MK_OUT + 0.1, a0)
		var e1 := _mk_p(MK_OUT + 0.1, a1)
		_mk_washed(Vector3(e0.x, y0, e0.y), Vector3(e1.x, y1, e1.y), Vector3(e1.x, y1 + 0.42, e1.y), Vector3(e0.x, y0 + 0.42, e0.y), Vector3(o.x, 0.0, o.y), MK_TRIM.lightened(0.04))
	for s: float in [-1.0, 1.0]:
		var a := MK_MID + s * g
		var p := _mk_p(MK_OUT, a)
		var q := _mk_p(back, a)
		var t := _mk_out(true, MK_MID).orthogonal() * s
		_quad(Vector3(p.x, fl - 0.3, p.y), Vector3(q.x, fl - 0.3, q.y), Vector3(q.x, fl + MK_GAL_SPRING, q.y), Vector3(p.x, fl + MK_GAL_SPRING, p.y),
				Vector3(t.x, 0.0, t.y), MK_TRIM.darkened(0.08))
	_mk_frame(back, MK_MID, true)
	for u: float in [-3.3, -2.0, 2.0, 3.3]:
		_lbox(u, 0.08, 0.06, 0.08, fl - 0.2, _mk_gallery_y(MK_MID + rad_to_deg(u / back)) - 0.02, PAL_IRON)
	for s: float in [-1.0, 1.0]:
		_lbox(s * 3.05, 0.08, 1.4, 0.07, fl + 2.05, fl + 2.17, PAL_IRON)
		_lbox(s * 1.25, 0.16, 0.28, 0.2, fl - 0.2, fl + 2.75, MK_PORTAL)
	_lbox(0.0, 0.16, 1.53, 0.22, fl + 2.4, fl + 2.95, MK_PORTAL.lightened(0.06))


## The ground round the piers: the walk's rounded nose before the inner pier, the terrace before the
## gallery, and the stone-clad cones where both faces meet the embankment at the ring's east end.
func _mk_ground() -> void:
	_flood = false  # the pavings and the cones stay dark at night (Mapillary 181361440403384)
	var slab := func(ring: PackedVector2Array, col: Color) -> void:
		# It follows the ground: laid flat over the slope, its low side stood 0.46 m over the forecourt.
		var top := func(p: Vector2) -> float: return map.terrain_height(p.x, p.y) + 0.24
		var low := 100.0
		for p in ring:
			low = minf(low, map.terrain_height(p.x, p.y))
		var c := _centre(ring)
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var o := (b - a).orthogonal().normalized()
			if o.dot((a + b) * 0.5 - c) < 0.0:
				o = -o
			var ya: float = top.call(a)
			var yb: float = top.call(b)
			_quad(Vector3(a.x, low - 0.3, a.y), Vector3(b.x, low - 0.3, b.y), Vector3(b.x, yb, b.y), Vector3(a.x, ya, a.y), Vector3(o.x, 0.0, o.y), MK_TRIM.darkened(0.1))
			_mk_tri(Vector3(c.x, top.call(c), c.y), Vector3(a.x, ya, a.y), Vector3(b.x, yb, b.y), Vector3.UP, col)
	var nose := PackedVector2Array()
	for k in 9:
		var t := -1.0 + k / 4.0
		nose.append(_mk_p(MK_IN - 0.05 - 2.9 * sqrt(maxf(0.0, 1.0 - t * t)), MK_MID + t * 5.2))
	slab.call(nose, MK_PAVING)
	var terrace := PackedVector2Array()
	for a: float in [46.0, 48.0, 50.4, 53.1, 55.8, 58.2, 60.2]:
		terrace.append(_mk_p(MK_OUT + 0.05, a))
	for a: float in [60.2, 58.2, 55.8, 53.1, 50.4, 48.0, 46.0]:
		terrace.append(_mk_p(MK_OUT + (2.2 if a > 60.0 or a < 47.0 else 3.0), a))
	slab.call(terrace, MK_TERRACE)
	for c: Array in [[_mk_p(MK_OUT - 2.2, MK_A0 - 0.5), 4.0, true], [_mk_p(MK_IN - 0.2, MK_A0 - 0.5), 2.8, false]]:
		var at: Vector2 = c[0]
		var y1 := _mk_y(MK_A0) - 0.35
		var y0 := _mk_floor(MK_A0, c[2]) - 0.5
		_g = y0 - 12.0  # over the street lamps' reach too
		_frustum(_circle(at, float(c[1]), 14), y0, _circle(at, float(c[1]) * 0.4, 14), y1, MK_CONE)
		# Solid only as high as the cone: the deck's own cars and walkers pass over its top.
		var foot := _circle(at, float(c[1]) * 0.8, 8)
		for i in foot.size():
			var p := foot[i]
			var q := foot[(i + 1) % foot.size()]
			map._solid(&"landmark", PackedVector3Array([Vector3(p.x, y0, p.y), Vector3(q.x, y0, q.y), Vector3(q.x, y1 - 0.6, q.y),
					Vector3(p.x, y0, p.y), Vector3(q.x, y1 - 0.6, q.y), Vector3(p.x, y1 - 0.6, p.y)]), _r2)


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
const PTH_WALL := Color("#ddd3c2")
const PTH_ORDER := Color("#f3ecde")
const PTH_RECESS := Color("#bfb3a0")  # the wall behind the columns, always in their shade
const PTH_COURT_WALL := Color("#ebe7dd")
const PTH_SHADE := Color("#8d8375")
const PTH_FRAME := Color("#f4f1ea")
const PTH_GLASS := Color("#46535f")
const PTH_ZINC := Color("#8f9694")
const PTH_TILE := Color("#a8675b")
const PTH_WING_STONE := Color("#c9c3b7")
const PTH_FIN := Color("#e0dacd")
const PTH_WING_GRANITE := Color("#97928a")
const PTH_WING_FRAME := Color("#7d3a33")
const PTH_WING_GLASS := Color("#7d939f")
const PTH_WING_SPANDREL := Color("#3f3f47")
const PTH_ROOF_GLASS := Color("#7fa3b8")
const PTH_STEEL := Color("#aba69d")
## The street front from the uphill gable: the straight west range (0-1), nine equal bays of the
## colonnade (1-10) and the end bay by 31A (10-11).
const PTH_STREET := [
	Vector2(-430.9, -938.4), Vector2(-413.8, -949.8), Vector2(-410.83, -951.53), Vector2(-407.59, -952.69),
	Vector2(-404.19, -953.24), Vector2(-400.75, -953.16), Vector2(-397.39, -952.44), Vector2(-394.21, -951.13),
	Vector2(-391.33, -949.25), Vector2(-388.84, -946.88), Vector2(-386.8, -944.1), Vector2(-384.9, -941.3),
]
const PTH_COURT := [
	Vector2(-424.6, -927.0), Vector2(-410.8, -936.8), Vector2(-409.0, -934.3),
	Vector2(-407.9, -933.0), Vector2(-405.0, -931.2), Vector2(-401.8, -930.8),
	Vector2(-398.3, -932.0), Vector2(-395.3, -934.1), Vector2(-390.7, -931.3),
]
# Vector3 holds x, rise above the eave, z. One ridge point stands behind each court point.
const PTH_RIDGE := [
	Vector3(-427.75, 3.4, -932.7), Vector3(-410.0, 3.4, -944.9), Vector3(-405.7, 4.6, -944.3),
	Vector3(-401.7, 5.6, -942.3), Vector3(-400.5, 5.2, -942.5), Vector3(-396.2, 4.35, -941.7),
	Vector3(-393.2, 3.65, -940.1), Vector3(-390.85, 3.3, -938.7), Vector3(-387.85, 3.25, -936.25),
]
## The ridge point each street station's roof strip leans on.
const PTH_STREET_RIDGE := [0, 1, 1, 2, 3, 3, 4, 5, 6, 7, 7, 8]
# Karowa 31A: the garden corner by the court, the inner corner, the tip by the viaduct, and where
# the glass pyramid starts on the garden and street eaves.
const PTH_WING_CORNER := Vector2(-391.3, -920.9)
const PTH_WING_INNER := Vector2(-388.2, -927.8)
const PTH_TIP_STREET := Vector2(-364.8, -913.4)
const PTH_TIP_GARDEN := Vector2(-368.3, -910.7)
const PTH_GLASS_GARDEN := Vector2(-376.5, -914.34)
const PTH_GLASS_STREET := Vector2(-370.63, -921.53)
# Its ridge: the inner edge of the street slope from the joint, where both slopes meet, the top of
# the court gable, and the pyramid's peak. Between them lie the machine deck and a glazed strip.
const PTH_WING_EDGE := Vector3(-386.7, 3.6, -933.4)
const PTH_WING_MEET := Vector3(-381.4, 3.95, -922.5)
const PTH_WING_PEAK := Vector3(-389.17, 4.0, -925.64)
const PTH_GLASS_APEX := Vector3(-373.4, 3.9, -917.4)


func _find_pth_higieniczne() -> void:
	var outline := _landmark("Polskie Towarzystwo Higieniczne")
	if outline.size() < 3:
		return
	var wing := _outline_at(PTH_WING_AT)
	if wing.size() < 3:
		# Earlier sector indices omit Karowa 31A from site_parts. Its model still has the footprint.
		wing = PackedVector2Array([PTH_STREET[-1], PTH_TIP_STREET, PTH_TIP_GARDEN, PTH_WING_CORNER,
				PTH_WING_INNER, PTH_COURT[-1]])
	_add_site("pth_higieniczne", [outline, wing])


## Karowa 31 (Heurich's bend with its colonnade) and 31A (the glazed wing of 2003 that runs down
## to the viaduct), rebuilt from the June 2026 street panoramas and the 3D view (2026-12-22).
func _build_pth_higieniczne(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var court := PTH_COURT + [PTH_WING_INNER, PTH_WING_CORNER, PTH_TIP_GARDEN]
	var back := court.duplicate()
	back.reverse()
	var shell := PackedVector2Array(PTH_STREET + [PTH_TIP_STREET] + back)
	_pth_roof()
	_pth_street(shell)
	_pth_court(shell, court)
	_pth_wing_street(shell)
	_collide(shell)


# --- roof ---

## A roof point: plan position with its rise over the eave.
func _pth_up(p: Variant, rise := 0.0) -> Vector3:
	if p is Vector3:
		return p + Vector3.UP * (_g + PTH_EAVE)
	return Vector3(p.x, _g + PTH_EAVE + rise, p.y)


func _pth_slope(a: Vector3, b: Vector3, c: Vector3, colour: Color, mode := M_STONE) -> void:
	var normal := (b - a).cross(c - a).normalized()
	if normal.y < 0.0:
		normal = -normal
	var keep := _mode
	_mode = mode
	_tri(a, b, c, normal, colour, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_mode = keep


## A flat strip lying 5 cm over a roof plane from a to b: glazing bars and sheet-metal flashings.
func _pth_bar(a: Vector3, b: Vector3, normal: Vector3, width: float, colour: Color) -> void:
	var side := (b - a).cross(normal).normalized() * width * 0.5
	var lift := normal * 0.05
	_quad(a - side + lift, b - side + lift, b + side + lift, a + side + lift, normal, colour)


## One face of the glass pyramid with its grid of pale bars.
func _pth_glass_face(tip: Vector3, eave: Vector3, apex: Vector3) -> void:
	_pth_slope(tip, eave, apex, PTH_ROOF_GLASS)
	var normal := (eave - tip).cross(apex - tip).normalized()
	if normal.y < 0.0:
		normal = -normal
	for k in range(1, 6):
		var t := k / 6.0
		_pth_bar(tip.lerp(eave, t), tip.lerp(apex, t), normal, 0.10, PTH_FRAME.darkened(0.12))
	for k in range(1, 4):
		var t := k / 4.0
		_pth_bar(tip.lerp(apex, t), eave.lerp(apex, t), normal, 0.10, PTH_FRAME.darkened(0.12))


func _pth_roof() -> void:
	var ridge: Array[Vector3] = []
	for r: Vector3 in PTH_RIDGE:
		ridge.append(_pth_up(r))
	# Karowa side: eave stations 0.4 m out of the wall, one tile colour with the court side.
	var eave := _pth_offset(PTH_STREET, 0.4)
	for i in PTH_STREET.size() - 1:
		var r0: int = PTH_STREET_RIDGE[i]
		var r1: int = PTH_STREET_RIDGE[i + 1]
		_pth_slope(_pth_up(eave[i]), _pth_up(eave[i + 1]), ridge[r1], PTH_TILE)
		if r1 > r0:
			_pth_slope(_pth_up(eave[i]), ridge[r1], ridge[r0], PTH_TILE)
	for i in PTH_COURT.size() - 1:
		var pa := _pth_up(PTH_COURT[i])
		var pb := _pth_up(PTH_COURT[i + 1])
		_pth_slope(pa, pb, ridge[i + 1], PTH_TILE)
		_pth_slope(pa, ridge[i + 1], ridge[i], PTH_TILE)
	# Ridge tiles, and the pale flashings of the two valleys beside the bow.
	for i in ridge.size() - 1:
		_beam(ridge[i], ridge[i + 1], 0.24, PTH_TILE.darkened(0.12), false)
	for i: int in [1, 7]:
		_beam(_pth_up(PTH_COURT[i]), ridge[i], 0.24, PTH_ORDER.darkened(0.06), false)
	# 31A: two tiled slopes, then the glass pyramid over the tip.
	var joint := _pth_up(PTH_STREET[-1])
	var peak := _pth_up(PTH_WING_PEAK)
	var edge_top := _pth_up(PTH_WING_EDGE)
	var meet := _pth_up(PTH_WING_MEET)
	var apex := _pth_up(PTH_GLASS_APEX)
	var tip_s := _pth_up(PTH_TIP_STREET)
	var tip_g := _pth_up(PTH_TIP_GARDEN)
	var glass_s := _pth_up(PTH_GLASS_STREET)
	var glass_g := _pth_up(PTH_GLASS_GARDEN)
	var corner := _pth_up(PTH_WING_CORNER)
	var inner := _pth_up(PTH_WING_INNER)
	_pth_slope(joint, edge_top, ridge[-1], PTH_TILE)
	_pth_slope(joint, meet, edge_top, PTH_TILE)
	_pth_slope(joint, glass_s, meet, PTH_TILE)
	_pth_slope(glass_s, apex, meet, PTH_TILE)
	_pth_slope(corner, glass_g, meet, PTH_TILE)
	_pth_slope(glass_g, apex, meet, PTH_TILE)
	_pth_slope(corner, meet, peak, PTH_TILE)
	_pth_glass_face(tip_s, glass_s, apex)
	_pth_glass_face(tip_g, glass_g, apex)
	_pth_slope(tip_s, tip_g, apex, PTH_ROOF_GLASS)
	for edge: Array in [[glass_s, apex], [glass_g, apex], [edge_top, meet], [meet, apex], [peak, meet], [corner, peak], [tip_s, apex], [tip_g, apex]]:
		_beam(edge[0], edge[1], 0.22, PTH_ZINC.lightened(0.1), false)
	# The machine deck in the notch between the two houses, and the fire wall up the street slope.
	var last := _pth_up(PTH_COURT[-1])
	_pth_slope(inner, last, edge_top, PTH_ZINC.darkened(0.25))
	_pth_slope(last, ridge[-1], edge_top, PTH_ZINC.darkened(0.25))
	_pth_slope(inner, edge_top, peak, PTH_ZINC.darkened(0.25))
	_pth_slope(edge_top, meet, peak, PTH_ROOF_GLASS)
	_beam(joint, ridge[-1], 0.5, PTH_ZINC.lightened(0.18), false)
	_pth_machines()
	_pth_roof_bits(ridge)


## The silver air handling units that stand over the joint of the two houses.
func _pth_machines() -> void:
	var y := _g + PTH_EAVE
	# The base is the stair tower's top: it rises straight from the court wall.
	kit_front(PTH_WING_INNER, PTH_COURT[-1])
	if _b.dot(Vector2(PTH_WING_EDGE.x, PTH_WING_EDGE.z) - PTH_WING_INNER) > 0.0:
		kit_front(PTH_COURT[-1], PTH_WING_INNER)
	_kbox(0.02, 4.28, -3.4, -0.02, y - 0.1, y + 3.7, PTH_COURT_WALL.darkened(0.05))
	var steel := PTH_STEEL.lightened(0.15)
	_kbox(0.3, 2.0, -1.9, -0.4, y + 3.6, y + 5.2, steel)
	_kbox(2.3, 3.9, -1.9, -0.4, y + 3.6, y + 4.9, steel.darkened(0.12))
	_kbox(0.5, 3.8, -3.1, -2.2, y + 3.6, y + 4.6, PTH_WING_SPANDREL.lightened(0.15))
	_kbox(4.0, 4.25, -2.6, -2.3, y + 3.6, y + 6.3, steel)
	for k in 3:
		_kquad(0.45 + k * 0.5, 0.78 + k * 0.5, y + 3.8, y + 5.0, -0.35, PTH_WING_SPANDREL)


## Chimneys, vents and dormers, read off the 3D view.
func _pth_roof_bits(ridge: Array[Vector3]) -> void:
	var y := _g + PTH_EAVE
	var white := PTH_COURT_WALL.darkened(0.04)
	kit_front(Vector2(ridge[0].x, ridge[0].z), Vector2(ridge[1].x, ridge[1].z))
	# Six little vents along the west ridge, all on the court side.
	for k in 6:
		var u := 3.4 + k * 2.7
		_kbox(u - 0.26, u + 0.26, 0.35, 0.95, y + 2.7, y + 3.75, PTH_ZINC.lightened(0.2))
	kit_chimney(1.6, 2.6, y + 1.6, 2.7, white, 0.9)
	_kbox(10.9, 12.1, 2.6, 4.2, y + 0.9, y + 2.7, white)
	_kquad(11.0, 12.0, y + 1.75, y + 2.5, 4.26, PTH_GLASS)
	for at: Array in [[-404.9, -936.4, 2.2, 1.6], [-401.3, -935.6, 2.0, 1.6], [-400.8, -939.0, 3.7, 2.0], [-395.2, -932.6, 0.0, 3.6]]:
		_lbox_at(Vector2(at[0], at[1]), 0.4, y + at[2], y + at[2] + at[3], white)
	# 31A's garden slope: a square roof light and a zinc dormer. The front's v points up the slope.
	kit_front(PTH_TIP_GARDEN, PTH_WING_CORNER)
	_kbox(18.9, 20.1, 1.9, 3.1, y + 1.2, y + 2.9, white)
	_kbox(11.4, 13.4, 0.7, 2.9, y + 0.2, y + 2.4, white)
	_kbox(11.2, 13.6, 0.5, 3.3, y + 2.4, y + 2.6, PTH_ZINC)


# --- mouldings ---

## `line` moved `d` metres out over Karowa, mitred at its corners.
func _pth_offset(line: Array, d: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in line.size():
		var before: Vector2 = (line[i] - line[maxi(i - 1, 0)]).normalized()
		var after: Vector2 = (line[mini(i + 1, line.size() - 1)] - line[i]).normalized()
		if i == 0:
			before = after
		elif i == line.size() - 1:
			after = before
		var n1 := Vector2(before.y, -before.x)
		var n2 := Vector2(after.y, -after.x)
		out.append(line[i] + (n1 + n2) * (d / (1.0 + n1.dot(n2))))
	return out


## A moulding along the street line from station i0 to i1 with an unbroken mitred face: front from
## y0 to y1 at `v1`, its top back to `v0` and its underside.
func _pth_moulding(i0: int, i1: int, v0: float, v1: float, y0: float, y1: float, colour: Color,
		under := true, top := Color(0, 0, 0, 0)) -> void:
	var line := PTH_STREET.slice(i0, i1 + 1)
	var inner := _pth_offset(line, v0)
	var outer := _pth_offset(line, v1)
	var lid := top if top.a > 0.0 else colour.darkened(0.08)
	for i in line.size() - 1:
		var a := outer[i]
		var b := outer[i + 1]
		var dir := (b - a).normalized()
		var n := Vector3(dir.y, 0.0, -dir.x)
		_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), n, colour,
				Vector2(0, y0 - _g), Vector2(a.distance_to(b), y0 - _g), Vector2(a.distance_to(b), y1 - _g), Vector2(0, y1 - _g), y1 - _g)
		var c := inner[i]
		var d := inner[i + 1]
		_quad(Vector3(a.x, y1, a.y), Vector3(b.x, y1, b.y), Vector3(d.x, y1, d.y), Vector3(c.x, y1, c.y), Vector3.UP, lid)
		if under:
			_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(d.x, y0, d.y), Vector3(c.x, y0, c.y),
					Vector3.DOWN, colour.darkened(0.25))
	for e: int in [0, line.size() - 1]:
		var p := outer[e]
		var q := inner[e]
		var dir: Vector2 = (line[1] - line[0]).normalized() * -1.0 if e == 0 else (line[-1] - line[-2]).normalized()
		_quad(Vector3(p.x, y0, p.y), Vector3(q.x, y0, q.y), Vector3(q.x, y1, q.y), Vector3(p.x, y1, p.y),
				Vector3(dir.x, 0.0, dir.y), colour)


## A pier or scroll bracket `w` wide at u whose face leans from `v0` at y0 to `v1` at y1: front, two
## cheeks and a cap. 7 triangles.
func _pth_lean(u: float, w: float, y0: float, y1: float, v0: float, v1: float, colour: Color) -> void:
	var at := func(uu: float, v: float, y: float) -> Vector3:
		var p := _w(uu, v)
		return Vector3(p.x, y, p.y)
	var l := u - w * 0.5
	var r := u + w * 0.5
	var out := Vector3(_b.x, 0.0, _b.y)
	var front := (out * (y1 - y0) + Vector3.UP * (v0 - v1)).normalized()
	_quad(at.call(l, v0, y0), at.call(r, v0, y0), at.call(r, v1, y1), at.call(l, v1, y1), front, colour,
			Vector2(l, y0 - _g), Vector2(r, y0 - _g), Vector2(r, y1 - _g), Vector2(l, y1 - _g), y1 - _g)
	for side: float in [-1.0, 1.0]:
		var uu := l if side < 0.0 else r
		_quad(at.call(uu, _face, y0), at.call(uu, v0, y0), at.call(uu, v1, y1), at.call(uu, _face, y1),
				Vector3(_a.x, 0.0, _a.y) * side, colour.darkened(0.12))
	_quad(at.call(l, _face, y1), at.call(r, _face, y1), at.call(r, v1, y1), at.call(l, v1, y1), Vector3.UP, colour)


# --- Karowa 31, the street side ---

func _pth_street(shell: PackedVector2Array) -> void:
	var y := _g
	var eave := y + PTH_EAVE
	var recess := _pth_offset(PTH_STREET.slice(1, 11), -0.5)
	for i in PTH_STREET.size() - 1:
		var a: Vector2 = PTH_STREET[i]
		var b: Vector2 = PTH_STREET[i + 1]
		var out := _out(shell, a, b)
		var colonnade := i >= 1 and i <= 9
		_wall(a, b, y - 0.9, y + 3.1, out, PTH_WALL)
		if colonnade:
			_wall(recess[i - 1], recess[i], y + 3.1, y + 9.7, out, PTH_RECESS)
			_wall(a, b, y + 11.4, eave, out, PTH_WALL)
		else:
			_wall(a, b, y + 3.1, eave, out, PTH_WALL)
		var width := kit_front_out(a, b, out)
		kit_night("office_late")
		if colonnade:
			_pth_bend_bay(width, i)
		else:
			_pth_plain_front(width, 7 if i == 0 else 1)
	# The colonnade's two returns, its floor, the beam on the columns, and the cornices.
	for e: int in [0, 9]:
		var p: Vector2 = PTH_STREET[1 + e]
		var dir: Vector2 = (PTH_STREET[2] - PTH_STREET[1] if e == 0 else PTH_STREET[9] - PTH_STREET[10]).normalized()
		_wall(p, recess[e], y + 3.1, y + 9.7, dir, PTH_RECESS)
	_pth_moulding(1, 10, -0.5, 0.06, y + 2.98, y + 3.14, PTH_ORDER, false)
	_pth_moulding(1, 10, -0.5, 0.10, y + 9.7, y + 10.3, PTH_ORDER)
	_pth_moulding(1, 10, -0.05, 0.05, y + 10.3, y + 11.0, PTH_WALL, false)
	_pth_moulding(0, 11, -0.05, 0.75, y + 11.0, y + 11.4, PTH_ORDER, true, PTH_SHADE)
	_pth_moulding(0, 11, -0.05, 0.42, y + 14.35, eave - 0.03, PTH_ORDER, true, PTH_ZINC)


## One of the nine bays: two tall windows behind a pair of half columns, a balustrade panel, an
## arched attic window between two scroll brackets. Bay 5 has the oak door.
func _pth_bend_bay(width: float, bay: int) -> void:
	var y := _g
	var mid := width * 0.5
	kit_face(-0.5)
	kit_casement(mid, y + 7.0, 2.3, 0.62, PTH_FRAME, PTH_GLASS, Bars.CROSS, true, PTH_ORDER)
	if bay == 5:
		kit_casement(mid, y + 5.0, 0.75, 0.62, PTH_FRAME, PTH_GLASS, Bars.MULLION, false, PTH_ORDER)
		_kquad(mid - 0.5, mid + 0.5, y + 4.0, y + 4.45, -0.44, PAL_GOLD)
	else:
		kit_casement(mid, y + 3.4, 2.3, 0.62, PTH_FRAME, PTH_GLASS, Bars.CROSS, false, PTH_ORDER)
	for u: float in [0.44, width - 0.44]:
		kit_column(u, -0.27, y + 3.14, y + 9.7, PTH_ORDER, 0.31)
	kit_face(0.0)
	if bay == 5:
		_kquad(mid - 0.75, mid + 0.75, y + 0.9, y + 3.6, 0.09, PAL_OAK)
		_kbox(mid - 1.0, mid + 1.0, 0.0, 0.7, y - 0.4, y + 1.0, PTH_WING_GRANITE)
		_kbox(mid - 0.95, mid + 0.95, -0.02, 0.16, y + 3.55, y + 3.8, PTH_ORDER)
		_kquad(mid - 0.28, mid + 0.28, y + 2.7, y + 3.4, 0.12, Color("#e4ebee"), M_PAVILION + 0.5)
	else:
		_kquad(mid - 0.78, mid + 0.78, y + 2.12, y + 2.92, 0.03, PTH_SHADE)
		for k in 5:
			var u := mid + (k - 2) * 0.33
			_kquad(u - 0.09, u + 0.09, y + 2.12, y + 2.92, 0.06, PTH_ORDER)
		if bay >= 6:
			kit_casement(mid, y + 0.65, 1.0, 0.55, PTH_ORDER.darkened(0.35), PTH_GLASS.darkened(0.2), Bars.THIRDS, false)
		elif bay >= 3:
			_kquad(mid - 0.45, mid + 0.45, y + 1.5, y + 1.85, 0.03, PTH_GLASS.darkened(0.3))
	# The attic: a low window with a segmental head, scrolls over the columns.
	kit_casement(mid, y + 12.0, 1.0, 0.6, PTH_FRAME, PTH_GLASS, Bars.THIRDS, false, PTH_ORDER)
	var top := y + 13.23
	_ktri(mid - 0.83, top, mid + 0.83, top, mid + 0.42, top + 0.33, 0.03, PTH_ORDER)
	_ktri(mid - 0.83, top, mid + 0.42, top + 0.33, mid - 0.42, top + 0.33, 0.03, PTH_ORDER)
	for u: float in [0.44, width - 0.44]:
		_pth_lean(u, 0.36, y + 11.55, y + 14.1, 0.14, 0.44, PTH_ORDER)


## The flat ends of the front: the seven-bay west range and the single bay by 31A.
func _pth_plain_front(width: float, count: int) -> void:
	var y := _g
	var bays := kit_rhythm(0.0, width, [-0.35, 1, 1, 1, 1, 1, 1, 1, -0.3] if count == 7 else [1])
	kit_casements(bays, [y + 3.75, y + 7.1], 2.05, 0.52, PTH_FRAME, PTH_GLASS, Bars.CROSS, true, PTH_ORDER)
	kit_casements(bays, [y + 12.1], 1.3, 0.52, PTH_FRAME, PTH_GLASS, Bars.MULLION, false, PTH_ORDER)
	kit_ledge(0.0, width, y + 3.0, 0.14, PTH_ORDER, 0.07)
	kit_ledge(0.0, width, y + 10.0, 0.16, PTH_ORDER, 0.08)
	if count == 1:
		kit_casement(width * 0.5, y + 0.65, 1.0, 0.6, PTH_ORDER.darkened(0.35), PTH_GLASS.darkened(0.2), Bars.THIRDS, false)


# --- the court and garden side ---

func _pth_court(shell: PackedVector2Array, court: Array) -> void:
	var y := _g
	var eave := y + PTH_EAVE
	for i in court.size() - 1:
		var a: Vector2 = court[i]
		var b: Vector2 = court[i + 1]
		var out := _out(shell, b, a)
		_wall(a, b, y - 0.9, eave, out, PTH_COURT_WALL)
		var width := kit_front_out(a, b, out)
		var flipped := _o.distance_to(a) > 0.01
		kit_night("office_late")
		var at := func(share: float) -> float:
			return width * (1.0 - share if flipped else share)
		if i != 8 and i != 9:
			kit_ledge(0.05, width - 0.05, eave - 0.2, 0.17, PTH_ZINC, 0.22)
		match i:
			0:
				# The west range: a loose row of small windows under the eave, fewer below.
				for w: Array in [[0.10, 0.45], [0.28, 0.45], [0.43, 0.22], [0.57, 0.22], [0.70, 0.45], [0.83, 0.45], [0.95, 0.45]]:
					kit_casement(at.call(w[0]), y + 12.0, 1.25, w[1], PTH_FRAME, PTH_GLASS, Bars.CROSS if w[1] > 0.4 else Bars.NONE, true)
				for w: Array in [[0.12, 0.48], [0.43, 0.22], [0.72, 0.48], [0.85, 0.28], [0.95, 0.48]]:
					kit_casement(at.call(w[0]), y + 8.3, 1.75, w[1], PTH_FRAME, PTH_GLASS, Bars.CROSS if w[1] > 0.4 else Bars.NONE, true)
				for share: float in [0.82, 0.95]:
					kit_casement(at.call(share), y + 5.0, 1.6, 0.45, PTH_FRAME, PTH_GLASS, Bars.CROSS, true)
			1:
				kit_casement(at.call(0.5), y + 11.8, 1.5, 0.42, PTH_FRAME, PTH_GLASS, Bars.CROSS, true)
				kit_casement(at.call(0.5), y + 8.0, 1.9, 0.42, PTH_FRAME, PTH_GLASS, Bars.CROSS, true)
			3, 4, 5:
				# The bow: a pair of sashes over a wide window of three lights.
				kit_casement(at.call(0.5), y + 11.8, 1.6, 0.5, PTH_FRAME, PTH_GLASS, Bars.CROSS, true)
				kit_casement(at.call(0.5), y + 7.7, 2.2, 0.82, PTH_FRAME, PTH_GLASS, Bars.GRID, true)
				if i == 5:
					kit_casement(at.call(0.5), y + 4.0, 1.5, 0.7, PTH_FRAME, PTH_GLASS, Bars.CROSS, true)
			6:
				# The ribbed air duct in the corner of the bow.
				var u: float = at.call(0.86)
				_kbox(u - 0.35, u + 0.35, 0.0, 0.62, y + 2.4, eave + 0.3, PTH_STEEL.lightened(0.12))
				for k in 9:
					_kquad(u - 0.35, u + 0.35, y + 3.4 + k * 1.2, y + 3.55 + k * 1.2, 0.65, PTH_SHADE)
			7:
				for sill: float in [4.6, 8.0, 11.8]:
					kit_casement(at.call(0.2), y + sill, 1.6, 0.45, PTH_FRAME, PTH_GLASS, Bars.CROSS, true)
				kit_casement(at.call(0.62), y + 9.9, 3.2, 0.34, PTH_FRAME, PTH_GLASS, Bars.NONE, true)
				kit_casement(at.call(0.62), y + 5.8, 1.5, 0.34, PTH_FRAME, PTH_GLASS, Bars.NONE, true)
				# The small red canopy over the court door.
				var u: float = at.call(0.24)
				_kbox(u - 1.2, u + 1.2, 0.0, 1.7, y + 4.0, y + 4.22, PTH_TILE.darkened(0.32))
				_kquad(u - 0.5, u + 0.5, y + 1.6, y + 3.8, 0.04, PAL_OAK)
			8, 9:
				# 31A's stair hall: brown-framed glass three storeys high, a ribbon above.
				kit_curtain_grid(0.35, width - 0.35, [y + 3.2, y + 5.2, y + 7.2, y + 9.2, y + 10.4],
						4 if i == 9 else 2, PTH_GLASS.lerp(PTH_WING_FRAME, 0.35), PTH_WING_FRAME.darkened(0.2))
				kit_ribbon(0.35, width - 0.35, y + 12.0, 1.1, 1.5, PTH_WING_FRAME.darkened(0.2), PTH_GLASS)
			10:
				# The garden wall is blank: one dark slot from end to end under a proud top storey.
				_kquad(0.0, width, y + 11.35, y + 12.0, 0.04, PTH_WING_SPANDREL.lightened(0.15))
				kit_ledge(0.05, width - 0.05, y + 12.0, 0.16, PTH_COURT_WALL, 0.24)
	# Two gables: the bare west end and the court end of 31A.
	var west: Vector2 = PTH_STREET[0]
	var west_out := _out(shell, court[0], west)
	_wall(court[0], west, y - 0.9, eave, west_out, PTH_WALL)
	_tri(_pth_up(west), _pth_up(court[0]), _pth_up(PTH_RIDGE[0]), Vector3(west_out.x, 0.0, west_out.y), PTH_WALL,
			Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), PTH_EAVE)
	var coping := Vector3(west_out.x * 0.06, 0.07, west_out.y * 0.06)
	for foot: Vector2 in [west, court[0]]:
		_beam(_pth_up(foot) + coping, _pth_up(PTH_RIDGE[0]) + coping, 0.35 if foot == west else 0.42, PTH_ORDER, false)
	var wing_out := _out(shell, PTH_WING_INNER, PTH_WING_CORNER)
	_tri(_pth_up(PTH_WING_CORNER), _pth_up(PTH_WING_INNER), _pth_up(PTH_WING_PEAK),
			Vector3(wing_out.x, 0.0, wing_out.y), PTH_COURT_WALL, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), PTH_EAVE)


# --- Karowa 31A, the street side ---

## The wing of 2003 from the tip (u = 0) up to the old house: a wide window, the entrance bay and
## nine narrow bays between leaning stone fins over a granite base; a steel sunshade gallery in
## red-brown frames on top.
func _pth_wing_street(shell: PackedVector2Array) -> void:
	var y := _g
	var eave := y + PTH_EAVE
	var a: Vector2 = PTH_STREET[-1]
	var out := _out(shell, a, PTH_TIP_STREET)
	_wall(a, PTH_TIP_STREET, y - 2.4, y + 3.0, out, PTH_WING_GRANITE)
	_wall(a, PTH_TIP_STREET, y + 3.0, eave, out, PTH_WING_STONE)
	var end_out := _out(shell, PTH_TIP_STREET, PTH_TIP_GARDEN)
	_wall(PTH_TIP_STREET, PTH_TIP_GARDEN, y - 2.4, eave, end_out, PTH_WING_STONE)
	var w := kit_front_out(a, PTH_TIP_STREET, out)
	kit_night("office_late")
	var fins: Array[float] = [0.6, 7.3, 11.2]
	for k in 9:
		fins.append(11.2 + (k + 1) * 2.32)
	# Glass between the fins: dark panels at the head, the middle and the foot of two tall panes.
	var cuts := [3.5, 4.0, 5.6, 6.9, 8.4, 9.8]
	for f in fins.size() - 1:
		var u0 := fins[f] + 0.36
		var u1 := fins[f + 1] - 0.36
		var lights: int = 5 if f == 0 else (4 if f == 1 else 1)
		_kquad(u0, u1, y + 3.5, y + 9.8, 0.03, PTH_WING_FRAME)
		var step := (u1 - u0) / lights
		for row in 5:
			var solid := row % 2 == 0
			var y0: float = y + cuts[row] + 0.05
			var y1: float = y + cuts[row + 1] - 0.05
			for k in lights:
				var c := u0 + step * (k + 0.5)
				var half := step * 0.5 - 0.055
				_kquad(c - half, c + half, y0, y1, 0.06, PTH_WING_SPANDREL if solid else PTH_WING_GLASS,
						M_STONE if solid else _lit(c, y0))
	for f in fins.size():
		_pth_lean(fins[f], 1.15 if f == 0 else 0.72, y + 3.3, y + 9.8, 0.62, 0.16, PTH_FIN)
	kit_ledge(0.0, w, y + 3.0, 0.32, PTH_WING_STONE.lightened(0.04), 0.66)
	# Granite base: the glazed entrance, long louvres, the garage and the last door by number 31.
	_kquad(7.8, 10.7, y - 0.6, y + 3.0, 0.05, PTH_WING_FRAME.darkened(0.15))
	_kquad(8.3, 10.2, y - 0.6, y + 2.3, 0.08, Color("#c79a66"), M_PAVILION)
	for k in 4:
		_kquad(12.0, 25.0, y + 1.45 + k * 0.24, y + 1.58 + k * 0.24, 0.06, PTH_STEEL.lightened(0.1))
	_kquad(12.0, 25.0, y + 1.4, y + 2.36, 0.03, PTH_WING_SPANDREL)
	_kquad(25.9, 29.2, y - 0.6, y + 2.1, 0.04, PTH_STEEL.lightened(0.12))
	_kquad(30.6, 31.9, y - 0.4, y + 2.5, 0.05, PTH_WING_SPANDREL)
	# The gallery: a steel edge, red-brown lattice windows, raking struts, the sunshade and glass above.
	var g1 := w - 1.3
	_kbox(0.0, g1, 0.0, 0.95, y + 9.8, y + 10.1, PTH_STEEL)
	_kquad(0.1, g1, y + 10.1, y + 12.2, 0.05, PTH_WING_FRAME)
	_kquad(0.1, g1, y + 12.2, y + 14.4, 0.05, PTH_WING_FRAME)
	for k in 22:
		var c := 0.85 + k * 1.47
		_kquad(c - 0.62, c - 0.04, y + 10.25, y + 12.1, 0.08, PTH_WING_GLASS.darkened(0.3), _lit(c, y + 10.3))
		_kquad(c + 0.06, c + 0.62, y + 10.25, y + 12.1, 0.08, PTH_WING_GLASS.darkened(0.3), _lit(c + 0.6, y + 10.3))
		_kquad(c - 0.62, c + 0.62, y + 12.65, y + 14.25, 0.08, PTH_WING_GLASS.lightened(0.18), _lit(c, y + 12.7))
	var place := func(u: float, v: float, yy: float) -> Vector3:
		var p := _w(u, v)
		return Vector3(p.x, yy, p.y)
	for k in 15:
		var u := 0.3 + k * (g1 - 0.6) / 14.0
		_beam(place.call(u, 0.88, y + 10.05), place.call(u, 1.35, y + 12.3), 0.10, PTH_STEEL, false)
	for k in 3:
		_kbox(0.0, g1, 0.35 + k * 0.42, 0.55 + k * 0.42, y + 12.3, y + 12.4, PTH_STEEL.lightened(0.08))
	_kquad(0.1, g1, y + 10.75, y + 10.85, 0.98, PTH_WING_FRAME)
	_kbox(0.0, w, 0.0, 0.5, y + 14.4, eave - 0.03, PTH_ZINC)
	# The garden end keeps the same dark slot turned round the corner.
	var e := kit_front_out(PTH_TIP_STREET, PTH_TIP_GARDEN, end_out)
	_kbox(0.0, e, 0.0, 0.2, eave - 0.2, eave - 0.03, PTH_ZINC)


# --- Wydział Socjologii, Karowa 18 ----------------------------------------------------------

const SOCJOLOGII_WALL := Color("#eeefec")
const SOCJOLOGII_ACCENT := Color("#918b80")
const SOCJOLOGII_FRAME := Color("#fbfcf5")
const SOCJOLOGII_GLASS := Color("#53616a")
const SOCJOLOGII_DARK := Color("#2b333a")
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
	kit_casements(street, [_g + 7.3, _g + 10.9, _g + 14.55, _g + 18.18],
			2.15, 0.76, SOCJOLOGII_FRAME, SOCJOLOGII_GLASS, Bars.CROSS)
	kit_shade(-0.2, 19.98, _g + 6.85, 0.08, SOCJOLOGII_ACCENT)
	var course := SOCJOLOGII_WALL.darkened(0.14)
	for y: float in [10.5, 14.13, 17.76, 21.58]:
		kit_shade(-0.2, 19.98, _g + y, 0.1, course)
	kit_shade(-0.2, 19.98, _g + 22.43, 0.16, SOCJOLOGII_ACCENT)
	var entry_datum := _g
	_g += 2.65
	# A dark doorway uphill, then four tall dark windows, three of them with the white U of the
	# old theatre union's glazing (street photos, 2026-12-23).
	var door := street[0]
	kit_gateway(door, _g + 0.12, 3.32, 1.12, SOCJOLOGII_WALL.darkened(0.08), false)
	kit_lobby(door - 0.95, door + 0.95, 3.0, SOCJOLOGII_DARK, true)
	_kquad(door - 0.05, door + 0.05, _g + 0.12, _g + 3.12, _face + 0.15, SOCJOLOGII_ACCENT)
	for i in range(1, street.size()):
		kit_u_window(street[i], _g + 0.3, _g + 3.95, 1.22, SOCJOLOGII_FRAME, SOCJOLOGII_DARK, i != 3)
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


# --- Karowa 20, the Bristol's cream neighbour ------------------------------------------------

const K20_AT := Vector2(-495.0, -935.0)
## The Karowa front, west end to east end.
const K20_FRONT := [Vector2(-504.6, -918.8), Vector2(-476.8, -934.9)]
const K20_WALL := Color("#d8d0bd")
const K20_TRIM := Color("#c2b9a3")
const K20_PLINTH := Color("#918b80")
const K20_FRAME := Color("#eeeadf")
const K20_GLASS := Color("#4d5a63")
const K20_GRILLE := Color("#35342f")
const K20_DECK := Color("#7b7d81")
## Parapet over the pavement; the rear range behind it is lower (LoD2 25 m against 28 to 30 m).
const K20_TOP := 26.0
const K20_REAR_TOP := 22.4


func _find_karowa20() -> void:
	var outline := _outline_at(K20_AT)
	if outline.size() >= 3:
		_add_site("karowa_20", [outline])


## A tall ground storey of barred windows under half-round lights, three floors between
## pilasters, a deep cornice and an attic (Street photos and the 3D view, 2026-12-22).
func _build_karowa20(site: Dictionary) -> void:
	var walls := kit_ccw(_simplify(site["zone"][0], 0.45))
	var foot := _ground_under(walls)
	var a: Vector2 = K20_FRONT[0]
	var b: Vector2 = K20_FRONT[1]
	var mid := (a + b) * 0.5
	_g = map.terrain_height(mid.x, mid.y)
	_mode = M_STONE
	var width := kit_front(a, b)
	var cut := _rect(width * 0.5, -7.3, width * 0.5 + 6.0, 8.3)
	var front_range := _largest(Geometry2D.intersect_polygons(walls, cut))
	var rear := _largest(Geometry2D.clip_polygons(walls, cut))
	_prism(front_range, foot - 1.0, _g + 2.6, K20_PLINTH, Color.TRANSPARENT)
	_prism(front_range, _g + 2.6, _g + K20_TOP, K20_WALL, K20_DECK)
	if rear.size() >= 3:
		_prism(rear, foot - 1.0, _g + K20_REAR_TOP, K20_WALL.darkened(0.08), K20_DECK.lightened(0.08))
	_collide(walls)
	# The lift house and two plant boxes, set back from the parapet.
	_lbox(9.0, -8.5, 1.5, 1.2, _g + K20_TOP, _g + K20_TOP + 1.2, K20_WALL.darkened(0.12), M_STONE, K20_DECK)
	_lbox(21.0, -7.0, 0.8, 0.7, _g + K20_TOP, _g + K20_TOP + 0.6, PAL_WARM_GRANITE)
	_lbox(26.0, -10.5, 0.6, 0.6, _g + K20_TOP, _g + K20_TOP + 0.5, PAL_WARM_GRANITE)

	# The rear and court faces: plain rows of work windows.
	var front_out := _b
	for ring: PackedVector2Array in [front_range, rear]:
		var top := K20_TOP if ring == front_range else K20_REAR_TOP
		for i in ring.size():
			var p := ring[i]
			var q := ring[(i + 1) % ring.size()]
			var out := _out(ring, p, q)
			if out.dot(front_out) > -0.5 or p.distance_to(q) < 4.0:
				continue
			var w := kit_front_out(p, q, out)
			kit_night("office_rows")
			var rows: Array = []
			var y := _g + 4.0
			while y < _g + top - 2.0:
				rows.append(y)
				y += 3.6
			kit_panes(_spread(0.8, w - 0.8, maxi(1, roundi(w / 3.4))), rows, 1.2, 1.7, K20_GLASS)
	kit_front(a, b)
	_karowa20_front(width, foot)


func _karowa20_front(width: float, foot: float) -> void:
	kit_night("office_rows")
	var bays := kit_rhythm(0.25, width - 0.25, [1, 1, 1, 1, 1, 1, 1])
	var bay := (width - 0.5) / bays.size()
	kit_ledge(0.06, width - 0.06, _g + 2.6, 0.28, K20_TRIM, 0.16)
	for i in bays.size():
		var u := bays[i]
		if i == 0:
			# The way in, at the Bristol end, under a flat canopy.
			kit_gateway(u, _g, 3.7, 1.15, K20_TRIM, false)
			_kbox(u - 1.8, u + 1.8, 0.01, 0.9, _g + 4.2, _g + 4.38, K20_GRILLE.lightened(0.15))
			kit_casement(u, _g + 5.1, 2.9, 1.2, K20_FRAME, K20_GLASS, Bars.THIRDS, false)
		else:
			kit_casement(u, _g + 0.75, 1.15, 0.95, K20_GRILLE, K20_GLASS.darkened(0.3), Bars.MULLION, false)
			kit_face(0.15)
			kit_railing(u - 1.02, u + 1.02, _g + 0.75, _g + 1.9, K20_GRILLE, 0.34, 0.055)
			kit_face(0.0)
			kit_casement(u, _g + 3.45, 4.55, 1.35, K20_FRAME, K20_GLASS, Bars.GRID)
			kit_face(0.15)
			kit_railing(u - 1.42, u + 1.42, _g + 3.45, _g + 8.0, K20_GRILLE, 0.4, 0.06)
			kit_face(0.0)
		_karowa20_lunette(u, _g + 8.95, 1.45)
		# The stone balustrade panel under the first of the upper windows.
		_kquad(u - 0.95, u + 0.95, _g + 11.5, _g + 12.4, 0.04, K20_TRIM.darkened(0.14))
		for k in 5:
			var x := u - 0.72 + 0.36 * k
			_kquad(x - 0.07, x + 0.07, _g + 11.55, _g + 12.25, 0.07, K20_WALL)
		_kquad(u - 1.0, u + 1.0, _g + 12.25, _g + 12.38, 0.09, K20_WALL.lightened(0.05))
		kit_tenement_window(u, _g + 12.7, 2.15, 0.66, K20_FRAME, K20_TRIM, Head.HOOD, K20_GLASS, Bars.CROSS)
		kit_tenement_window(u, _g + 16.2, 2.0, 0.66, K20_FRAME, K20_TRIM, Head.LINTEL, K20_GLASS, Bars.CROSS)
		kit_tenement_window(u, _g + 19.4, 1.65, 0.66, K20_FRAME, K20_TRIM, Head.NONE, K20_GLASS, Bars.CROSS)
		for s: float in [-0.95, 0.95]:
			kit_casement(u + s, _g + 23.35, 1.1, 0.46, K20_FRAME, K20_GLASS, Bars.MULLION, true)
	# Impost band, the belt over the arches, the deep main cornice and the parapet coping.
	kit_ledge(0.06, width - 0.06, _g + 8.4, 0.3, K20_TRIM, 0.12)
	kit_ledge(0.06, width - 0.06, _g + 10.8, 0.4, K20_TRIM, 0.26)
	kit_shade(0.1, width - 0.1, _g + 10.78, 0.12, K20_WALL, 0.035)
	for k in bays.size() + 1:
		var u := clampf(0.25 + bay * k, 0.34, width - 0.34)
		kit_pilaster(u, _g + 11.2, _g + 22.0, K20_WALL.lightened(0.04), 0.55, 0.14)
	kit_ledge(0.06, width - 0.06, _g + 22.0, 0.25, K20_TRIM, 0.25)
	kit_ledge(0.06, width - 0.06, _g + 22.25, 0.45, K20_TRIM.lightened(0.12), 0.65)
	kit_shade(0.1, width - 0.1, _g + 22.0, 0.4, K20_WALL, 0.035)
	kit_ledge(0.06, width - 0.06, _g + K20_TOP - 0.25, 0.3, K20_TRIM, 0.18)


## The half-round light over a tall window: stone archivolt, glass and three radial bars.
func _karowa20_lunette(u: float, y: float, r: float) -> void:
	var lit := _lit_flat(u, y)
	var outer := r + 0.24
	for k in 6:
		var a0 := PI * k / 6.0
		var a1 := PI * (k + 1) / 6.0
		_ktri(u, y, u + cos(a0) * outer, y + sin(a0) * outer, u + cos(a1) * outer, y + sin(a1) * outer,
				0.04, K20_TRIM)
		_ktri(u, y, u + cos(a0) * r, y + sin(a0) * r, u + cos(a1) * r, y + sin(a1) * r, 0.09, K20_GLASS, lit)
	_kquad(u - r, u + r, y - 0.06, y + 0.06, 0.12, K20_FRAME)
	for x: float in [-0.48, 0.0, 0.48]:
		_kquad(u + x * r - 0.04, u + x * r + 0.04, y, y + r * sqrt(1.0 - x * x) - 0.05, 0.12, K20_FRAME)


# --- Karowa 14/16, pale stone flats over the bend ---------------------------------------------

const K14_AT := Vector2(-413.0, -984.0)
## The Karowa front, west end to east end.
const K14_FRONT := [Vector2(-422.6, -970.7), Vector2(-400.6, -986.0)]
const K14_WALL := Color("#cbcbc6")
const K14_PLINTH := Color("#a7a6a1")
const K14_FRAME := Color("#eceae2")
const K14_GLASS := Color("#54626b")
const K14_RAIL := Color("#343438")
const K14_DECK := Color("#76787d")
const K14_TERRACE := Color("#97684c")
const K14_GLAZING := Color("#8fa4ad")
const K14_TOP := 22.0
const K14_BED := [Vector2(-398.4, -973.0), Vector2(-400.3, -976.8), Vector2(-403.2, -975.6), Vector2(-401.8, -973.2)]
const K14_WING_TOP := 18.8


func _find_karowa14() -> void:
	var outline := _outline_at(K14_AT)
	if outline.size() >= 3:
		_add_site("karowa_14_16", [outline])


## The street range of flats, and behind its east half the lower rear wing with a glazed slope
## and a brown terrace down the garden side.
func _build_karowa14(site: Dictionary) -> void:
	var walls := kit_ccw(_simplify(site["zone"][0], 0.45))
	var foot := _ground_under(walls)
	var a: Vector2 = K14_FRONT[0]
	var b: Vector2 = K14_FRONT[1]
	var mid := (a + b) * 0.5
	_g = map.terrain_height(mid.x, mid.y)
	_mode = M_STONE
	var width := kit_front(a, b)
	var cut := _rect(width * 0.5, -6.7, width * 0.5 + 8.0, 7.5)
	var bar := _largest(Geometry2D.intersect_polygons(walls, cut))
	var wing := _largest(Geometry2D.clip_polygons(walls, cut))
	var front_out := _b
	var along := _a
	_prism(bar, foot - 1.0, _g + 3.9, K14_PLINTH, Color.TRANSPARENT)
	_prism(bar, _g + 3.9, _g + K14_TOP, K14_WALL, K14_DECK)
	_collide(walls)
	# Roof boxes and the coping.
	_lbox(14.0, -7.0, 4.2, 1.7, _g + K14_TOP, _g + K14_TOP + 1.7, K14_WALL, M_STONE, K14_DECK)
	_lbox(22.0, -8.6, 1.2, 1.2, _g + K14_TOP, _g + K14_TOP + 2.4, K14_WALL.darkened(0.08), M_STONE, K14_DECK)
	_lbox(5.0, -6.0, 0.7, 0.7, _g + K14_TOP, _g + K14_TOP + 0.8, PAL_WARM_GRANITE)
	_parapet(bar, _g + K14_TOP, 0.45, K14_WALL)
	_karowa14_sides(bar, K14_TOP, foot, front_out, along, true)

	if wing.size() >= 3:
		# Under the glazed slope the walls stop at the eaves; the top storey stands back 2 m
		# from the garden (east) face.
		var eave := _g + K14_WING_TOP - 2.6
		_prism(wing, foot - 1.0, eave, K14_WALL, K14_DECK.lightened(0.1))
		_karowa14_sides(wing, K14_WING_TOP - 2.6, foot, front_out, along, false)
		var east := -1
		var best := 0.0
		for i in wing.size():
			var p := wing[i]
			var q := wing[(i + 1) % wing.size()]
			var score := _out(wing, p, q).dot(along) * p.distance_to(q)
			if score > best:
				best = score
				east = i
		if east >= 0:
			var p := wing[east]
			var q := wing[(east + 1) % wing.size()]
			var out := _out(wing, p, q)
			var top := _g + K14_WING_TOP
			var dir := (q - p).normalized()
			var pi := p - out * 2.0
			var qi := q - out * 2.0
			var west := wing.duplicate()
			west[east] = pi
			west[(east + 1) % wing.size()] = qi
			_prism(west, eave, top, K14_WALL, K14_TERRACE)
			var normal := Vector3(out.x * 0.8, 0.6, out.y * 0.8).normalized()
			_quad(Vector3(p.x, eave, p.y), Vector3(q.x, eave, q.y), Vector3(qi.x, top, qi.y),
					Vector3(pi.x, top, pi.y), normal, K14_GLAZING)
			# The glazing bars run up the slope.
			var n := maxi(2, roundi(p.distance_to(q) / 1.2))
			var lift := normal * 0.06
			for k in n + 1:
				var s := p.lerp(q, float(k) / n)
				var t := s - out * 2.0
				var half := dir * 0.05
				_quad(Vector3(s.x - half.x, eave, s.y - half.y) + lift, Vector3(s.x + half.x, eave, s.y + half.y) + lift,
						Vector3(t.x + half.x, top, t.y + half.y) + lift, Vector3(t.x - half.x, top, t.y - half.y) + lift,
						normal, K14_FRAME)
			kit_front_out(pi, qi, out)
			var w := pi.distance_to(qi)
			kit_railing(0.2, w - 0.2, top, top + 1.0, K14_RAIL, 0.9, 0.07)
			_lbox(w * 0.35, -3.6, 1.3, 1.2, top, top + 1.4, K14_WALL.darkened(0.14), M_STONE, K14_DECK)
			# The pergola frame on the terrace.
			for k in 4:
				var u := w * 0.55 + 1.6 * k
				if u < w - 0.6:
					_lbox(u, -3.4, 0.08, 2.4, top + 2.1, top + 2.25, K14_RAIL.lightened(0.25))
					for v: float in [-1.1, -5.7]:
						_lbox(u, v, 0.08, 0.08, top, top + 2.1, K14_RAIL.lightened(0.25))

	kit_front(a, b)
	_karowa14_front(width, foot)
	_karowa14_forecourt(width)


## Garden, gable and court faces: pairs of plain windows, down to the lower ground behind. The
## street bar's west end stands against its neighbour and stays blind.
func _karowa14_sides(ring: PackedVector2Array, top: float, foot: float, front_out: Vector2,
		along: Vector2, street_bar: bool) -> void:
	for i in ring.size():
		var p := ring[i]
		var q := ring[(i + 1) % ring.size()]
		var out := _out(ring, p, q)
		if out.dot(front_out) > 0.7 or p.distance_to(q) < 4.0 or (street_bar and out.dot(along) < -0.7):
			continue
		var w := kit_front_out(p, q, out)
		kit_night("flats_warm")
		kit_flat(3.4)
		var ground: float = map.terrain_height((p.x + q.x) * 0.5 + out.x, (p.y + q.y) * 0.5 + out.y)
		var y := _g + 4.9
		while y - 3.25 > maxf(ground, foot) + 0.6:
			y -= 3.25
		var rows: Array = []
		while y < _g + top - 2.0:
			rows.append(y)
			y += 3.25
		kit_casements(_spread(0.7, w - 0.7, maxi(1, roundi(w / 3.3))), rows, 1.55, 0.7,
				K14_FRAME, K14_GLASS, Bars.MULLION, false)


## Six bays: the gate and a plain column of windows at the west end, then five columns with a
## little iron balcony on each of the four upper floors.
func _karowa14_front(width: float, foot: float) -> void:
	kit_night("flats_warm")
	var bays := kit_rhythm(0.2, width - 0.2, [1, 1, 1, 1, 1, 1])
	kit_flat((width - 0.4) / bays.size())
	kit_ledge(0.05, width - 0.05, _g + 3.9, 0.27, K14_WALL.lightened(0.14), 0.18)
	kit_shade(0.1, width - 0.1, _g + 3.88, 0.2, K14_PLINTH, 0.05)
	for i in bays.size():
		var u := bays[i]
		if i == 0:
			kit_gateway(u, _g - 0.2, 3.35, 1.6, K14_WALL.lightened(0.14), false)
			for x: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
				_kquad(u + x - 0.03, u + x + 0.03, _g - 0.2, _g + 3.1, 0.1, K14_RAIL.lightened(0.18))
		else:
			kit_casement(u, _g + 1.15, 1.75, 0.82, K14_FRAME, K14_GLASS, Bars.GRID, true)
			if i == 2 or i == 5:
				var plaque := u - 2.1
				_kquad(plaque - 0.45, plaque + 0.45, _g + 2.15, _g + 2.75, 0.09, Color("#3f3d38"))
		for floor_i in 5:
			var y := _g + 5.0 + 3.3 * floor_i
			if i == 0 or floor_i == 0:
				kit_casement(u, y + 0.1, 1.65, 1.02, K14_FRAME, K14_GLASS, Bars.MULLION, true)
			else:
				kit_casement(u, y - 0.6, 2.35, 0.92, K14_FRAME, K14_GLASS, Bars.MULLION, false)
				kit_balcony_run(u - 1.2, u + 1.2, y - 0.66, Rail.PICKETS, K14_RAIL,
						K14_WALL.lightened(0.1), 0.45)
	kit_ledge(0.0, width, _g + K14_TOP - 0.38, 0.35, K14_WALL.lightened(0.14), 0.3)
	kit_shade(0.0, width, _g + K14_TOP - 0.38, 0.3, K14_WALL, 0.035)


## The viewpoint's planted bed, between the footways that cross it: a low stone wall and shrubs
## (street photos, 2026-12-23).
func _karowa14_viewpoint_bed() -> void:
	var ring := kit_ccw(PackedVector2Array(K14_BED))
	var low := INF
	var high := -INF
	var mid := Vector2.ZERO
	for p in ring:
		var y: float = map.terrain_height(p.x, p.y)
		low = minf(low, y)
		high = maxf(high, y)
		mid += p / ring.size()
	_prism(ring, low - 0.3, high + 0.35, K14_PLINTH, Color("#59663f"))
	_collide(ring)
	var shrub := PackedVector2Array()
	for q in 6:
		shrub.append(mid + Vector2.from_angle(TAU * q / 6.0) * 0.85)
	_prism(kit_ccw(shrub), high + 0.35, high + 0.85, Color("#4e6a3a"), Color("#5f7d45"))


## In front of the eastern bays: the raised bed with red flowers, three steps at its end and a
## row of bollards along the paved viewpoint.
func _karowa14_forecourt(width: float) -> void:
	var u0 := 9.0
	var u1 := width - 1.0
	var steps := 8
	for k in steps:
		var c := lerpf(u0, u1, (k + 0.5) / float(steps))
		var at := _w(c, 2.1)
		var y: float = map.terrain_height(at.x, at.y)
		_lbox(c, 2.1, (u1 - u0) * 0.5 / steps, 0.85, y - 0.4, y + 0.28, K14_PLINTH.darkened(0.08),
				M_STONE, Color("#59663f"))
		for j in 2:
			var x := c - 0.6 + 1.2 * j
			_lbox(x, 2.1 + 0.3 * (j * 2 - 1), 0.42, 0.28, y + 0.28, y + 0.52, Color("#9c3f3d"))
	for k in 3:
		var at := _w(u1 + 0.35 + 0.4 * k, 2.6)
		var y: float = map.terrain_height(at.x, at.y)
		_lbox(u1 + 0.35 + 0.4 * k, 2.6, 0.2, 1.5, y - 0.4, y + 0.48 - 0.14 * k, K14_PLINTH.lightened(0.12))
	for k in 5:
		var u := width - 5.0 + 2.2 * k
		var at := _w(u, 6.4)
		var y: float = map.terrain_height(at.x, at.y)
		_lbox(u, 6.4, 0.09, 0.09, y - 0.2, y + 0.85, K14_RAIL)
		_lbox(u, 6.4, 0.12, 0.12, y + 0.85, y + 0.97, K14_RAIL)
		var ring := PackedVector2Array()
		for q in 4:
			ring.append(at + Vector2.from_angle(TAU * q / 4.0) * 0.16)
		_collide(ring)
	_karowa14_viewpoint_bed()
