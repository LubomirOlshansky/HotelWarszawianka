extends "res://scripts/place.gd"
## Multimedialny Park Fontann at Podzamcze (N1 of the north-east area, F 2026-12-03/04: "the
## fountain should be interactive", "the fountains and animation on them with all the show and
## the surroundings"). Plan: /mnt/project-files/park-fontann/plan.md; spec docs/design/park-fontann.md.
##
## The real park (2011; Cesium 3D Tiles top and orbit views, Street View and Mapillary photos of
## 2018-2026, the city's facts page): four fountains with 2,850 m2 of water between the Old Town's
## escarpment and Wybrzeże Gdańskie. The main pool (2,200 m2) is a treble-clef curl: a round head
## to the north-west with the crown of jets in its middle, a spiral of nozzles circling the crown
## and running down the neck into the small curl of the tail; a thick rounded rim of grey-white
## mosaic that people sit on. Two narrow linear fountains (600 m2) run north-west along the
## boulevard with rows of jets; concentric paving bands fan round the head like an amphitheatre;
## a steel lattice light-and-sound tower stands by the lower channel; curved red benches hug the
## tail; W. H. Lindley (who built the city's waterworks) sits on his bench by the west path.
##
## Built at runtime on both city paths as a place. The pool outlines are the map's own water
## rings (OSM; copied here, because the prebuilt city's index does not keep `areas`), so the rims
## sit on the water the bake already draws. Everything static is poured (no draw call of its
## own); the LED lips, nozzles and bollards glow at night through LIT_SIGN (no lights).
##
## The water that moves is ONE mesh of jets from the jet kit (fountain_jets.gd and its shader,
## shared with the Warsaw Spire; `part`, own 1): the shader works out every jet's height and colour
## from its vertex data, TIME and a handful of uniforms this script writes while the car is near
## (the light garden's way: no per-jet script, no buffer upload). By day the jets idle in a slow swell and leap up round the car and in its
## wake as it rolls past; the horn (buses.gd `honk` through `Places.honk`) fires every jet at once.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const FountainJets := preload("res://scripts/fountain_jets.gd")
const Show := preload("res://scripts/fountain_show.gd")
const Pacer := preload("res://scripts/pacer.gd")
const Sfx := preload("res://scripts/sfx.gd")

const MOSAIC := Color("#c7cac6")
const MOSAIC_TOP := Color("#dcdeda")
const MOSAIC_DARK := Color("#9ea3a1")
const LED := Color("#bfe4ff")
const NOZZLE := Color("#eef6ff")
const BAND := Color("#e9e6de")
const PAVING := Color("#bdbab2")
const BENCH_WALL := Color("#8c4636")
const TIMBER := Color("#8a6a48")
const STEEL := Color("#5d6166")
const STEEL_DARK := Color("#34373b")
const BRONZE := Color("#4a4a3e")
const BRONZE_HI := Color("#66665a")
const BOLLARD := Color("#3d4044")
const BOLLARD_LAMP := Color("#fff1d2")

## The main pool's water ring (OSM, all 104 points), game metres x, z.
const POOL: Array[Vector2] = [
	Vector2(-848.6, -2179.2), Vector2(-846.9, -2177.6), Vector2(-845.5, -2175.9), Vector2(-844.2, -2174.1),
	Vector2(-843.2, -2172.3), Vector2(-842.0, -2169.9), Vector2(-841.2, -2168.6), Vector2(-840.2, -2167.6),
	Vector2(-839.1, -2166.8), Vector2(-838.0, -2166.3), Vector2(-836.5, -2165.8), Vector2(-835.0, -2165.8),
	Vector2(-833.5, -2166.0), Vector2(-832.2, -2166.4), Vector2(-831.0, -2167.1), Vector2(-829.9, -2168.0),
	Vector2(-829.1, -2169.0), Vector2(-828.5, -2170.0), Vector2(-828.1, -2171.2), Vector2(-827.8, -2172.6),
	Vector2(-827.8, -2174.4), Vector2(-828.0, -2176.3), Vector2(-828.4, -2178.6), Vector2(-829.0, -2180.9),
	Vector2(-829.8, -2182.8), Vector2(-830.8, -2184.8), Vector2(-831.9, -2186.6), Vector2(-833.1, -2188.1),
	Vector2(-835.0, -2190.1), Vector2(-836.9, -2191.6), Vector2(-838.9, -2193.0), Vector2(-840.9, -2194.0),
	Vector2(-843.6, -2195.2), Vector2(-845.3, -2196.2), Vector2(-846.9, -2197.4), Vector2(-848.3, -2198.7),
	Vector2(-849.8, -2200.4), Vector2(-850.9, -2202.1), Vector2(-852.0, -2203.8), Vector2(-852.6, -2205.2),
	Vector2(-853.3, -2207.1), Vector2(-853.8, -2209.1), Vector2(-854.1, -2211.5), Vector2(-854.1, -2213.7),
	Vector2(-854.0, -2215.9), Vector2(-853.6, -2217.8), Vector2(-852.8, -2220.2), Vector2(-851.8, -2222.3),
	Vector2(-850.7, -2224.4), Vector2(-849.9, -2226.6), Vector2(-849.6, -2228.1), Vector2(-849.3, -2229.4),
	Vector2(-849.2, -2231.2), Vector2(-849.3, -2233.1), Vector2(-849.5, -2234.6), Vector2(-849.9, -2236.0),
	Vector2(-850.3, -2237.4), Vector2(-850.9, -2238.8), Vector2(-851.9, -2240.5), Vector2(-853.1, -2242.2),
	Vector2(-854.2, -2243.4), Vector2(-855.8, -2244.8), Vector2(-857.5, -2245.9), Vector2(-859.1, -2246.8),
	Vector2(-860.9, -2247.4), Vector2(-862.5, -2247.9), Vector2(-864.4, -2248.2), Vector2(-866.5, -2248.3),
	Vector2(-868.4, -2248.2), Vector2(-870.1, -2247.9), Vector2(-871.8, -2247.4), Vector2(-873.6, -2246.7),
	Vector2(-875.5, -2245.6), Vector2(-876.9, -2244.6), Vector2(-878.5, -2243.1), Vector2(-879.9, -2241.5),
	Vector2(-880.8, -2240.0), Vector2(-881.7, -2238.1), Vector2(-882.5, -2236.2), Vector2(-883.0, -2233.9),
	Vector2(-883.5, -2230.6), Vector2(-883.7, -2228.1), Vector2(-883.8, -2225.6), Vector2(-883.8, -2223.0),
	Vector2(-883.6, -2220.3), Vector2(-883.2, -2217.4), Vector2(-882.6, -2214.4), Vector2(-881.7, -2211.5),
	Vector2(-880.8, -2209.1), Vector2(-879.8, -2206.7), Vector2(-878.7, -2204.3), Vector2(-877.4, -2202.0),
	Vector2(-875.8, -2199.5), Vector2(-873.2, -2196.1), Vector2(-871.3, -2194.1), Vector2(-869.7, -2192.4),
	Vector2(-866.9, -2190.0), Vector2(-864.2, -2188.1), Vector2(-861.7, -2186.4), Vector2(-859.4, -2185.2),
	Vector2(-857.2, -2184.4), Vector2(-855.4, -2183.6), Vector2(-853.1, -2182.5), Vector2(-850.6, -2180.9)]
## The two linear fountains (OSM quads): the lower (388 m2, by the pool) and the upper (255 m2).
const CHANNELS := [
	[Vector2(-822.3, -2202.0), Vector2(-817.6, -2205.0), Vector2(-855.3, -2263.9), Vector2(-860.0, -2261.0)],
	[Vector2(-862.7, -2265.2), Vector2(-858.0, -2268.1), Vector2(-883.1, -2307.3), Vector2(-887.7, -2304.4)]]
## The head's middle (the crown) and the tail's curl (circle fits of the ring, 3D Tiles top view).
const HEAD := Vector2(-866.9, -2228.5)
const TAIL := Vector2(-836.4, -2177.6)
## The amphitheatre bands: arcs round the head from AMPHI_A0 to AMPHI_A1 (radians, atan2 of z, x:
## the west path to the lower channel's north end), radii AMPHI_R0 + k * AMPHI_STEP.
const AMPHI_A0 := deg_to_rad(205.0)
const AMPHI_A1 := deg_to_rad(272.0)
const AMPHI_R0 := 22.0
const AMPHI_STEP := 4.2
const AMPHI_N := 5
## The steel light-and-sound tower (by the lower channel, towards the boulevard).
const TOWER := Vector2(-836.5, -2254.4)
const TOWER_H := 12.5
## Lindley on his bench, by the west path beside the head, facing the pool (yaw from +x; the spot is
## a guess from the photos, the 3D Tiles do not show the figure).
const LINDLEY := Vector2(-889.0, -2219.0)
const LINDLEY_YAW := 0.0

## Rim profiles, (metres out from the water's edge, height over the ground) from the water to the
## paving: the main pool's thick rounded seat and the channels' lower kerb.
## Both start 0.55 m out on the water, over the map's granite shore edge (map_builder
## `_build_shore_stone`: 0.5 m wide, 0.45 m up on the water's side of every pond's edge), so the
## mosaic seat replaces it on screen; the edge's collider stays as it is (no wading yet).
const POOL_RIM: Array[Vector2] = [Vector2(-0.57, 0.06), Vector2(-0.55, 0.40), Vector2(-0.43, 0.54),
	Vector2(0.4, 0.54), Vector2(0.52, 0.40), Vector2(0.56, -0.02)]
const CHANNEL_RIM: Array[Vector2] = [Vector2(-0.57, 0.05), Vector2(-0.55, 0.47), Vector2(-0.47, 0.52),
	Vector2(0.0, 0.52), Vector2(0.08, 0.40), Vector2(0.12, -0.02)]

## Jet kinds (the kit's): the crown's middle, the crown's rings, the spiral, the channels' rows.
const K_CROWN := FountainJets.CROWN
const K_RING := FountainJets.RING
const K_SPIRAL := FountainJets.LINE
const K_CHANNEL := FountainJets.CHANNEL
## The most metres the shader may add to a jet (the horn's 8, the show's bloom 8 over the crown).
const GROW_M := 9.0
## The jets' night glow without a show (the kit's default is the Spire's brighter plaza lamps).
const GLOW := Vector3(0.11, 0.22, 0.42)
## How far round the car (m) the jets answer: from the rim walk to the spiral is 8-10 m.
const REACH := 16.0
## The metres a jet leaps round the car (the kit's default 3.2 is for a fountain the car can reach).
const LEAP := 4.5
## How near (metres from the pool's middle) the car must be for the jets to hear it.
const NEAR_FROM := Vector2(-855.0, -2225.0)
const NEAR_R := 150.0
## The wake: the jets also answer where the car was this many seconds ago.
const TRAIL_S := 0.6
## A horn is heard within this many metres; the burst fades over BURST_S seconds.
const HONK_R := 70.0
const BURST_S := 2.2
## The viewing arc (the amphitheatre's middle, north of the head) and how near the parked car must
## stand to it for the evening show; the mist screen's middle over the head and its size.
const VIEW := Vector2(-883.0, -2257.0)
const VIEW_R := 22.0
const SCREEN_AT := Vector2(-868.5, -2225.5)
const SCREEN_W := 24.0
const SCREEN_H := 11.0
## Real seconds between shows (pacing.json, the 30x clock's evening is only ~10-15 real minutes).
static var COOLDOWN: float = Pacer.num("fountain_show", "cooldown")

var _st: SurfaceTool
## The jets' mesh (the kit's SurfaceTool while building, then one MeshInstance3D) and their feet.
var _jst: SurfaceTool
var _jets := 0
var _lo := Vector3(INF, INF, INF)
var _hi := -Vector3(INF, INF, INF)
var _tallest := 0.0
var jets: MeshInstance3D
var _mat: ShaderMaterial
var _vehicle: Callable
## The car's recent ground points [time, x, z] for the wake (a few entries).
var _track: Array = []
var _burst := 0.0
var _sent := -1.0
var _clock := 0.0
## The evening show: the mist screen and its material, the music, seconds into the show (-1: none),
## how long the car has stood at the viewing arc, and when the last show ended (ticks, ms).
var screen: MeshInstance3D
var _screen_mat: ShaderMaterial
var _music: AudioStreamPlayer3D
var show_t := -1.0
var _parked := 0.0
var _show_end_ms := -1000000


func build() -> void:
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_jst = SurfaceTool.new()
	_jst.begin(Mesh.PRIMITIVE_TRIANGLES)
	_rim(POOL, POOL_RIM)
	for ch: Array in CHANNELS:
		var ring: Array[Vector2] = []
		ring.assign(ch)
		_rim(ring, CHANNEL_RIM)
	_crown()
	_spiral()
	_channel_rows()
	_amphitheatre()
	_tail_benches()
	_tower()
	_lindley()
	pour(_st.commit(), true, "ParkFontann")
	_jets_mesh()
	_screen()


func _g(p: Vector2) -> float:
	return map.ground_height(p.x, p.y)


func _v(p: Vector2, up := 0.0) -> Vector3:
	return Vector3(p.x, _g(p) + up, p.y)


## One quad a, b, c, d (in order round it) facing `n`.
func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, colour: Color, part_k := Props.FIXED) -> void:
	Props.tri(_st, a, b, c, n, colour, part_k)
	Props.tri(_st, a, c, d, n, colour, part_k)
	tris += 2


## The outward normal at each point of closed ring `ring` (a mitred average of its two edges).
static func _outward(ring: Array[Vector2]) -> Array[Vector2]:
	var n := ring.size()
	var s := 0.0
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		s += a.x * b.y - b.x * a.y
	var out: Array[Vector2] = []
	for i in n:
		var t0 := (ring[i] - ring[(i - 1 + n) % n]).normalized()
		var t1 := (ring[(i + 1) % n] - ring[i]).normalized()
		var t := (t0 + t1).normalized()
		# In x, z with +z south a ring of positive area runs clockwise seen from above: its
		# outside is to the left of travel, (t.y, -t.x).
		var o := Vector2(t.y, -t.x) * (1.0 if s > 0.0 else -1.0)
		var miter := 1.0 / maxf(0.5, o.dot(Vector2(t1.y, -t1.x) * (1.0 if s > 0.0 else -1.0)))
		out.append(o * miter)
	return out


## A rim swept round closed ring `ring` with `profile`, the inner lip lit at night (LED).
func _rim(ring: Array[Vector2], profile: Array[Vector2]) -> void:
	var outs := _outward(ring)
	var n := ring.size()
	for i in n:
		var j := (i + 1) % n
		for k in profile.size() - 1:
			var p0 := profile[k]
			var p1 := profile[k + 1]
			var a := _v(ring[i] + outs[i] * p0.x, p0.y)
			var b := _v(ring[j] + outs[j] * p0.x, p0.y)
			var c := _v(ring[j] + outs[j] * p1.x, p1.y)
			var d := _v(ring[i] + outs[i] * p1.x, p1.y)
			var along := (b - a).normalized()
			var nrm := along.cross(d - a).normalized()
			var mid := (a + b + c + d) * 0.25
			# Faces look away from the rim's middle line (inside out of the sweep).
			var core := Vector3(ring[i].x + outs[i].x * 0.5, mid.y - 0.3, ring[i].y + outs[i].y * 0.5)
			if nrm.dot(mid - core) < 0.0:
				nrm = -nrm
			var top := absf(p1.y - p0.y) < 0.05
			var col := MOSAIC_TOP if top else (MOSAIC_DARK if p0.x < 0.01 and p1.x < 0.01 else MOSAIC)
			_quad(a, b, c, d, nrm, col)
		# The LED lip: a thin lit band just inside the rim over the water.
		var l0 := _v(ring[i] - outs[i] * 0.03, 0.12)
		var l1 := _v(ring[j] - outs[j] * 0.03, 0.12)
		var into := -Vector3(outs[i].x, 0.0, outs[i].y).normalized()
		_quad(l0, l1, l1 + Vector3.UP * 0.07, l0 + Vector3.UP * 0.07, into, LED, Models.LIT_SIGN)


## A jet nozzle (a small lit plate) at `p` and its jet: `kind`, `s` its place along its line,
## `base_h` m tall and `r` m round (the kit's cone is 1.6 r round at its foot). Jets are kept at
## least 0.25 m round: the camera shows 5-8 px a metre, so a thinner one is a pixel wide.
func _nozzle(p: Vector2, kind: float, s: float, base_h: float, r := 0.25) -> void:
	var y := _g(p) + 0.1
	var size := r * 1.2
	Props.box(_st, Vector3(p.x, y, p.y), Vector3(size, 0.05, size), NOZZLE, Models.LIT_SIGN)
	tris += 12
	count += 1
	var foot := Vector3(p.x, y, p.y)
	FountainJets.add(_jst, foot, base_h, maxf(r, 0.25), randf_seeded(_jets) * TAU, kind, s, 1.0)
	_jets += 1
	_lo = _lo.min(foot)
	_hi = _hi.max(foot)
	_tallest = maxf(_tallest, base_h * 1.1 + GROW_M)


## A cheap fixed hash 0..1 for jet `i`'s phase (the same on both city paths).
static func randf_seeded(i: int) -> float:
	return fposmod(sin(float(i) * 12.9898) * 43758.5453, 1.0)


## The crown in the head: one tall middle jet, a ring of 12 at 2.4 m and 20 at 4.6 m, on a dark
## round nozzle plate.
func _crown() -> void:
	var y := _g(HEAD) + 0.06
	var segs := 20
	for k in segs:
		var a0 := TAU * k / segs
		var a1 := TAU * (k + 1) / segs
		var c := Vector3(HEAD.x, y, HEAD.y)
		var p0 := c + Vector3(cos(a0), 0.0, sin(a0)) * 5.4
		var p1 := c + Vector3(cos(a1), 0.0, sin(a1)) * 5.4
		Props.tri(_st, c, p0, p1, Vector3.UP, STEEL_DARK)
		tris += 1
	_nozzle(HEAD, K_CROWN, 0.0, 7.5, 0.55)
	for k in 12:
		var a := TAU * k / 12.0
		_nozzle(HEAD + Vector2(cos(a), sin(a)) * 2.4, K_RING, k / 12.0, 3.6, 0.32)
	for k in 20:
		var a := TAU * (k + 0.5) / 20.0
		_nozzle(HEAD + Vector2(cos(a), sin(a)) * 4.6, K_RING, k / 20.0, 2.2, 0.28)


## The spiral (the top view's dark line): it winds once round the crown, widening from 8.4 to
## 10.6 m, and leaves the head towards the tail, runs down the neck and winds into the tail's
## curl; a dark line of tiles with a nozzle every SPIRAL_STEP m.
const SPIRAL_STEP := 1.35
func _spiral_points() -> Array[Vector2]:
	var pts: Array[Vector2] = []
	var out_a := (TAIL - HEAD).angle()
	var n := 90
	for k in n + 1:
		var f := float(k) / n
		var a := out_a - TAU + f * TAU
		pts.append(HEAD + Vector2(cos(a), sin(a)) * lerpf(8.4, 10.6, f))
	# Down the neck: a gentle curve from the head's edge to the tail's curl.
	var start := pts[pts.size() - 1]
	var end := TAIL + (HEAD - TAIL).normalized().rotated(0.5) * 6.0
	var c1 := start.lerp(end, 0.5) + (end - start).orthogonal().normalized() * 3.0
	for k in range(1, 31):
		var t := k / 30.0
		pts.append(start.lerp(c1, t).lerp(c1.lerp(end, t), t))
	# Into the tail's curl.
	var a0 := (end - TAIL).angle()
	for k in range(1, 41):
		var f := k / 40.0
		var a := a0 + f * TAU * 0.95
		pts.append(TAIL + Vector2(cos(a), sin(a)) * lerpf(6.0, 1.6, f))
	return pts


func _spiral() -> void:
	var pts := _spiral_points()
	var total := 0.0
	for i in range(1, pts.size()):
		total += pts[i].distance_to(pts[i - 1])
	# One strip with shared, mitred edges (separate quads overlapped at the bends: z-fighting).
	var sides: Array[Vector2] = []
	for i in pts.size():
		var t := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		sides.append(Vector2(-t.y, t.x) * 0.18)
	var run := 0.0
	var next := 0.0
	for i in range(1, pts.size()):
		var a := pts[i - 1]
		var b := pts[i]
		_quad(_v(a - sides[i - 1], 0.07), _v(b - sides[i], 0.07), _v(b + sides[i], 0.07), _v(a + sides[i - 1], 0.07),
				Vector3.UP, STEEL_DARK)
		run += a.distance_to(b)
		if run >= next:
			_nozzle(b, K_SPIRAL, run / total, 1.4)
			next += SPIRAL_STEP


## A row of jets down each channel's middle, every 2.2 m.
func _channel_rows() -> void:
	for ci in CHANNELS.size():
		var q: Array = CHANNELS[ci]
		var a: Vector2 = (q[0] + q[1]) * 0.5
		var b: Vector2 = (q[2] + q[3]) * 0.5
		var length := a.distance_to(b)
		var steps := int(length / 2.2)
		for k in steps + 1:
			var t := (0.5 + k) / (steps + 1)
			_nozzle(a.lerp(b, t), K_CHANNEL, ci * 0.5 + t * 0.5, 1.8)


## The amphitheatre: pale stone bands laid on the paving round the head, a bollard light at
## every other band's ends.
func _amphitheatre() -> void:
	var segs := 28
	# The paving under the bands (the map has grass there): an annular sector from the head's
	# rim walk out past the last band, in the paving's pale grey.
	var r_in := 19.0
	var r_out := AMPHI_R0 + (AMPHI_N - 1) * AMPHI_STEP + 2.6
	for s in segs:
		var a0 := lerpf(AMPHI_A0 - 0.12, AMPHI_A1 + 0.06, float(s) / segs)
		var a1 := lerpf(AMPHI_A0 - 0.12, AMPHI_A1 + 0.06, float(s + 1) / segs)
		var d0 := Vector2(cos(a0), sin(a0))
		var d1 := Vector2(cos(a1), sin(a1))
		_quad(_v(HEAD + d0 * r_in, 0.11), _v(HEAD + d1 * r_in, 0.11), _v(HEAD + d1 * r_out, 0.11),
				_v(HEAD + d0 * r_out, 0.11), Vector3.UP, PAVING)
	for k in AMPHI_N:
		var r := AMPHI_R0 + k * AMPHI_STEP
		for s in segs:
			var a0 := lerpf(AMPHI_A0, AMPHI_A1, float(s) / segs)
			var a1 := lerpf(AMPHI_A0, AMPHI_A1, float(s + 1) / segs)
			var d0 := Vector2(cos(a0), sin(a0))
			var d1 := Vector2(cos(a1), sin(a1))
			var w := 0.35
			_quad(_v(HEAD + d0 * (r - w), 0.15), _v(HEAD + d1 * (r - w), 0.15),
					_v(HEAD + d1 * (r + w), 0.15), _v(HEAD + d0 * (r + w), 0.15), Vector3.UP, BAND)
		if k % 2 == 1:
			for a: float in [AMPHI_A0, AMPHI_A1]:
				_bollard(HEAD + Vector2(cos(a), sin(a)) * (r + 1.2))


## A bollard light: a dark post with a lit band under its cap.
func _bollard(p: Vector2) -> void:
	var y := _g(p)
	Props.box(_st, Vector3(p.x, y + 0.45, p.y), Vector3(0.16, 0.9, 0.16), BOLLARD)
	Props.box(_st, Vector3(p.x, y + 0.82, p.y), Vector3(0.18, 0.1, 0.18), BOLLARD_LAMP, Models.LIT_SIGN)
	tris += 24
	count += 1


## The curved red benches (the 3D Tiles top view): low brick-red walls with a timber seat, one hugging
## the tail's south-west side 3.2 m out from the rim (ring points TAIL_BENCH), one along the path east
## of the tail (EAST_BENCH).
const TAIL_BENCH := [94, 104]
const EAST_BENCH: Array[Vector2] = [Vector2(-824.0, -2190.0), Vector2(-818.6, -2184.6), Vector2(-813.8, -2178.0),
	Vector2(-809.5, -2170.6), Vector2(-805.6, -2162.8), Vector2(-802.0, -2155.5)]
## The bench's profile (out from its middle line, up): the brick wall and the timber seat on it.
const BENCH_WALL_P: Array[Vector2] = [Vector2(-0.28, -0.02), Vector2(-0.28, 0.44), Vector2(0.28, 0.44), Vector2(0.28, -0.02)]
const BENCH_SEAT_P: Array[Vector2] = [Vector2(-0.3, 0.44), Vector2(-0.3, 0.5), Vector2(0.3, 0.5), Vector2(0.3, 0.44)]
func _tail_benches() -> void:
	var outs := _outward(POOL)
	var line: Array[Vector2] = []
	for i in range(TAIL_BENCH[0], TAIL_BENCH[1] + 1):
		var k := i % POOL.size()
		line.append(POOL[k] + outs[k] * 3.2)
	for l: Array[Vector2] in [line, EAST_BENCH]:
		_sweep(l, BENCH_WALL_P, false, BENCH_WALL, BENCH_WALL)
		_sweep(l, BENCH_SEAT_P, false, TIMBER, TIMBER)
	count += 2



## The evening crowd's places (Crowds' `fontann` site; the people are Crowds'): standing on the
## amphitheatre's bands and round the head's rim, facing the jets, and sitting on the tail's bench
## facing the pool. Each entry is [where, the way they face, height of the feet or seat over the
## ground, sitting]. Seeded, so the same people stand in the same places every evening.
static func crowd_plan() -> Array:
	var out: Array = []
	var i := 0
	for k in AMPHI_N:
		var r := AMPHI_R0 + k * AMPHI_STEP
		var n := int((AMPHI_A1 - AMPHI_A0) * r / 1.6)
		for j in n:
			var a := lerpf(AMPHI_A0, AMPHI_A1, (j + 0.5 + 0.3 * (randf_seeded(i) - 0.5)) / n)
			var p := HEAD + Vector2(cos(a), sin(a)) * (r + 0.4 * (randf_seeded(i + 7) - 0.5))
			out.append([p, (HEAD - p).normalized(), 0.0, false])
			i += 1
	var outs := _outward(POOL)
	for k in POOL.size():
		if POOL[k].distance_to(HEAD) < 18.0:
			var p: Vector2 = POOL[k] + outs[k].normalized() * 2.2
			out.append([p, -outs[k].normalized(), 0.0, false])
	for k in range(TAIL_BENCH[0], TAIL_BENCH[1], 2):
		var q := k % POOL.size()
		var p: Vector2 = POOL[q] + outs[q] * 3.2 + outs[q].normalized() * 0.05
		out.append([p, -outs[q].normalized(), BENCH_SEAT_P[1].y, true])
	return out

## A profile swept along open polyline `line` (no LED, no ends): `side` the colour of the faces,
## `top` of the flat ones.
func _sweep(line: Array[Vector2], profile: Array[Vector2], _closed: bool, side: Color, top: Color) -> void:
	for i in line.size() - 1:
		var t0 := (line[i + 1] - line[maxi(i - 1, 0)]).normalized()
		var t1 := (line[mini(i + 2, line.size() - 1)] - line[i]).normalized()
		var o0 := Vector2(t0.y, -t0.x)
		var o1 := Vector2(t1.y, -t1.x)
		for k in profile.size() - 1:
			var p0 := profile[k]
			var p1 := profile[k + 1]
			var a := _v(line[i] + o0 * p0.x, p0.y)
			var b := _v(line[i + 1] + o1 * p0.x, p0.y)
			var c := _v(line[i + 1] + o1 * p1.x, p1.y)
			var d := _v(line[i] + o0 * p1.x, p1.y)
			var mid := (a + b + c + d) * 0.25
			var core := _v((line[i] + line[i + 1]) * 0.5, (p0.y + p1.y) * 0.25)
			var nrm := (b - a).cross(d - a).normalized()
			if nrm.dot(mid - core) < 0.0:
				nrm = -nrm
			_quad(a, b, c, d, nrm, top if absf(p1.y - p0.y) < 0.05 else side)


## The light-and-sound tower: four steel legs 1.8 m apart, X-braces every 2.5 m, a deck at the
## top with speaker boxes and four light heads (lit at night).
func _tower() -> void:
	var y := _g(TOWER)
	var h := 0.9
	var corners: Array[Vector3] = []
	for c: Vector2 in [Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)]:
		corners.append(Vector3(TOWER.x + c.x, y, TOWER.y + c.y))
	for c in corners:
		Props.beam(_st, c, c + Vector3.UP * (TOWER_H + 0.08), 0.14, 0.14, STEEL)
	var lv := 0.0
	while lv + 2.5 <= TOWER_H:
		for k in 4:
			var a := corners[k] + Vector3.UP * lv
			var b := corners[(k + 1) % 4] + Vector3.UP * (lv + 2.5)
			var c := corners[(k + 1) % 4] + Vector3.UP * lv
			var d := corners[k] + Vector3.UP * (lv + 2.5)
			Props.beam(_st, a, b, 0.06, 0.06, STEEL)
			Props.beam(_st, c, d, 0.06, 0.06, STEEL)
			Props.beam(_st, d, b, 0.08, 0.08, STEEL)
		lv += 2.5
	var top := Vector3(TOWER.x, y + TOWER_H, TOWER.y)
	Props.box(_st, top + Vector3.UP * 0.06, Vector3(2.4, 0.12, 2.4), STEEL_DARK)
	Props.box(_st, top + Vector3(0.0, 0.86, 0.0), Vector3(1.4, 1.6, 1.4), STEEL_DARK)
	for k in 4:
		var a := TAU * k / 4.0 + PI * 0.25
		var o := Vector3(cos(a), 0.0, sin(a)) * 1.05
		Props.box(_st, top + o + Vector3.UP * 0.33, Vector3(0.4, 0.35, 0.4), Color("#202224"))
		Props.box(_st, top + o * 1.18 + Vector3.UP * 0.36, Vector3(0.18, 0.18, 0.18), Color("#fff6e6"), Models.LIT_SIGN)
	tris += 600
	count += 1


## W. H. Lindley on his bench (the city's bronze, 2011-ish): a cast-iron bench and a standing
## gentleman in a frock coat and top hat beside it, all dark bronze; no likeness beyond the period
## clothes.
func _lindley() -> void:
	var y := _g(LINDLEY)
	var fwd := Vector3(cos(LINDLEY_YAW), 0.0, sin(LINDLEY_YAW))
	var side := Vector3(-fwd.z, 0.0, fwd.x)
	var basis := Basis(side, Vector3.UP, fwd)
	var c := Vector3(LINDLEY.x, y, LINDLEY.y)
	Props.obox(_st, c + Vector3.UP * 0.42, basis, Vector3(1.6, 0.06, 0.45), BRONZE)
	Props.obox(_st, c + Vector3.UP * 0.73 - fwd * 0.22, basis, Vector3(1.6, 0.5, 0.05), BRONZE)
	for sx: float in [-0.75, 0.75]:
		Props.obox(_st, c + side * sx + Vector3.UP * 0.21, basis, Vector3(0.06, 0.42, 0.38), BRONZE)
	var m := c + side * 1.15
	Props.obox(_st, m + Vector3.UP * 0.42, basis, Vector3(0.36, 0.84, 0.26), BRONZE)
	Props.obox(_st, m + Vector3.UP * 1.18, basis, Vector3(0.46, 0.72, 0.3), BRONZE)
	Props.obox(_st, m + Vector3.UP * 1.62, basis, Vector3(0.2, 0.24, 0.22), BRONZE_HI)
	Props.obox(_st, m + Vector3.UP * 1.8, basis, Vector3(0.3, 0.04, 0.3), BRONZE)
	Props.obox(_st, m + Vector3.UP * 1.97, basis, Vector3(0.2, 0.22, 0.2), BRONZE)
	tris += 108
	count += 1


## The jets: the kit's one mesh, its AABB as tall as the horn and the show can make them.
func _jets_mesh() -> void:
	if _jets == 0:
		return
	jets = FountainJets.instance(_jst, "ParkFontannJets", _lo, _hi, _tallest)
	_mat = jets.material_override as ShaderMaterial
	_mat.set_shader_parameter("glow", GLOW)
	# The car can't drive into the pools (their stone edge), so the jets hear it from the rim walk.
	_mat.set_shader_parameter("reach", REACH)
	_mat.set_shader_parameter("leap", LEAP)
	_vehicle = ctx.get("vehicle", Callable())
	part(jets)


## The mist screen: one quad over the head, in fountain_screen.gdshader (additive, turned to the
## camera), hidden but during a show.
func _screen() -> void:
	var y := _g(SCREEN_AT)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h := SCREEN_W * 0.5
	var v := [[Vector3(-h, 0.0, 0.0), Vector2(0, 0)], [Vector3(h, 0.0, 0.0), Vector2(1, 0)],
			[Vector3(h, SCREEN_H, 0.0), Vector2(1, 1)], [Vector3(-h, SCREEN_H, 0.0), Vector2(0, 1)]]
	for i in [0, 2, 1, 0, 3, 2]:
		st.set_normal(Vector3.BACK)
		st.set_uv(Vector2(v[i][1].x, v[i][1].y))
		st.add_vertex(v[i][0])
	screen = MeshInstance3D.new()
	screen.name = "ParkFontannScreen"
	screen.mesh = st.commit()
	screen.position = Vector3(SCREEN_AT.x, y + 0.6, SCREEN_AT.y)
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The quad turns to the camera in its shader: its AABB must hold it from every side.
	screen.custom_aabb = AABB(Vector3(-h, 0.0, -h), Vector3(SCREEN_W, SCREEN_H, SCREEN_W))
	_screen_mat = ShaderMaterial.new()
	_screen_mat.shader = load("res://shaders/fountain_screen.gdshader")
	_screen_mat.render_priority = 1
	screen.material_override = _screen_mat
	screen.visible = false
	part(screen)


## The horn (Places.honk from buses.gd `honk`): every jet bursts when the car is near.
func honk(at: Vector3) -> void:
	if Vector2(at.x, at.z).distance_to(NEAR_FROM) < HONK_R:
		_burst = 1.0


## The sensors: the car's point now and TRAIL_S ago to the shader while it is near (not from the
## helicopter), and the horn's burst fading; nothing written while the car is far.
func _process(dt: float) -> void:
	if _mat == null or not _vehicle.is_valid():
		return
	_clock += dt
	var v: Array = _vehicle.call()
	var at: Vector3 = v[0]
	var on := not bool(v[2]) and Vector2(at.x, at.z).distance_to(NEAR_FROM) < NEAR_R
	if not on:
		if show_t >= 0.0:
			_end_show()
		if _sent != 0.0:
			_mat.set_shader_parameter("visitor", Vector4.ZERO)
			_mat.set_shader_parameter("trail", Vector4.ZERO)
			_mat.set_shader_parameter("burst", 0.0)
			_burst = 0.0
			_track.clear()
			_sent = 0.0
		return
	_track.append([_clock, at.x, at.z])
	while _track.size() > 2 and float(_track[1][0]) <= _clock - TRAIL_S:
		_track.pop_front()
	var old: Array = _track[0]
	var kmh := clampf(float(v[1]) / 60.0, 0.0, 1.0)
	_mat.set_shader_parameter("visitor", Vector4(at.x, at.z, kmh, 1.0))
	_mat.set_shader_parameter("trail", Vector4(float(old[1]), float(old[2]), kmh, 1.0))
	if _burst > 0.0:
		_burst = maxf(0.0, _burst - dt / BURST_S)
		_mat.set_shader_parameter("burst", _burst)
	_sent = 1.0
	_show_frame(dt, at, float(v[1]))


## The evening show: starts when the car has stood at the viewing arc (FountainShow.may_start, or
## at once with --fountain-show), plays the data's cues on the jets and the screen with the music
## (the radio ducked), and ends at its length or when the car leaves the park.
func _show_frame(dt: float, at: Vector3, kmh: float) -> void:
	if show_t < 0.0:
		var here := kmh < 3.0 and Vector2(at.x, at.z).distance_to(VIEW) < VIEW_R
		_parked = _parked + dt if here else 0.0
		var since := float(Time.get_ticks_msec() - _show_end_ms) / 1000.0
		if Show.force_now or Show.may_start(_hour(), _dark(), _parked, since, COOLDOWN):
			Show.force_now = false
			_start_show()
		return
	show_t += dt
	if show_t > Show.length():
		_end_show()
		return
	var s: Dictionary = Show.at(show_t)
	var a: Color = s["a"]
	var b: Color = s["b"]
	var state := Vector4(float(s["on"]), float(s["beat"]), show_t, 0.0)
	_mat.set_shader_parameter("show", state)
	_mat.set_shader_parameter("pat", s["pat"])
	_mat.set_shader_parameter("col_a", Vector3(a.r, a.g, a.b))
	_mat.set_shader_parameter("col_b", Vector3(b.r, b.g, b.b))
	_screen_mat.set_shader_parameter("show", state)
	_screen_mat.set_shader_parameter("motif", s["screen"])
	_screen_mat.set_shader_parameter("col_a", Vector3(a.r, a.g, a.b))
	_screen_mat.set_shader_parameter("col_b", Vector3(b.r, b.g, b.b))


func _start_show() -> void:
	show_t = 0.0
	screen.visible = true
	Sfx.duck("fountain_show")
	if DisplayServer.get_name() == "headless" or not ResourceLoader.exists(Show.track()):
		return
	if _music == null:
		_music = AudioStreamPlayer3D.new()
		_music.bus = &"SFX"
		_music.unit_size = 40.0
		_music.max_distance = NEAR_R
		_music.position = Vector3(SCREEN_AT.x, _g(SCREEN_AT) + 4.0, SCREEN_AT.y)
		add_child(_music)
		_music.stream = load(Show.track())
	_music.play()


func _end_show() -> void:
	show_t = -1.0
	_parked = 0.0
	_show_end_ms = Time.get_ticks_msec()
	screen.visible = false
	_mat.set_shader_parameter("show", Vector4.ZERO)
	Sfx.release("fountain_show")
	if _music != null:
		_music.stop()


## The local hour (ctx "clock": TimeOfDay.local_clock), 12 without one (a check's stand-in).
func _hour() -> float:
	var c: Callable = ctx.get("clock", Callable())
	if not c.is_valid():
		return 12.0
	return float((c.call() as Dictionary).get("hour", 12.0))


## Whether the city's lights are on: time_of_day.gd's `lights_on`, read from the object behind ctx
## "clock" (tod.local_clock). Not the `lights_on` shader global: reading a global back is
## editor-only (an error and null in the game). False without a clock (a check's stand-in).
func _dark() -> bool:
	var c: Callable = ctx.get("clock", Callable())
	var tod: Object = c.get_object() if c.is_valid() else null
	return tod != null and "lights_on" in tod and float(tod.get("lights_on")) > 0.5
