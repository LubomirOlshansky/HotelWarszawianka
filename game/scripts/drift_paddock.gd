extends RefCounted
## Bokiem na Narodowym, the glow-up (F's ask 2026-12-04: "make the stadium feel more alive, things on the
## track"; the plan https://claude.ai/artifact/WzmZrsf8XX5yjK6ZCGNyiZ, board 2): the drift night round the
## track, so the floor reads as an event and not a grey slab. Static builders drift_stadium.gd calls once, on
## the first visit, next to drift_venue.gd's (nothing here runs per frame but the two shaders):
##   - `dress`: lit, into the floor's mesh (no draw call): old skid marks burned into the bends, the red and
##     white water barriers along the floor's edge, the META arch over the finish, the paddock on the far side
##     (three team tents with their parked cars and tyre racks, the DJ booth with its speaker stacks, the
##     zapiekanka truck, the camera crane), marshals with flags and photographers outside the track wall, the
##     pit crews.
##   - `prints`: the parody logos painted on the floor and the arch's banner, into the bowl's mesh (the venue
##     shader's PRINT part and atlas, drift_venue.gd `bowl_mesh`'s `extra`; no draw call).
##   - `fx`: one MultiMesh (drift_fx.gdshader, +1 draw call): the fans' red and white flare smoke over the far
##     stands (a loop) and the confetti over the floor (a burst on a zone and at a run's end: `burst_age`).
##   - `beams`: the roof ring's searchlights sweeping the floor at night (drift_beams.gdshader, +1 draw call,
##     hidden by day: drift_stadium.gd shows them with the floodlight).
##   - `items`: every solid thing's footprint, for check_drift V9 (none on the track, all on the floor).
## Sizes in metres, in the stadium's own coordinates (drift_stadium.gd PLACE is 0, 0, 0). Everything tall
## stands outside the track wall, on the far side (-z) or the far end (-x).

const DriftVenue := preload("res://scripts/drift_venue.gd")
const DriftLine := preload("res://scripts/drift_line.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")

const FX_SHADER := "res://shaders/drift_fx.gdshader"
const BEAM_SHADER := "res://shaders/drift_beams.gdshader"

## The far strip between the track wall and the floor's far edge (z), where the paddock stands.
const FAR_Z := -39.5
## The water barriers: inset from the floor's edge, a block's length and the gap between blocks.
const BARRIER_IN := 0.9
const BARRIER := Vector3(2.0, 0.8, 0.55)
const BARRIER_GAP := 0.2
## Old skid marks: two earlier runs, each a pair of tyre tracks (the rear's width) pushed to the bend's outside.
const MARK_RUNS := [0.7, -0.4]
const MARK_TRACK := 1.5
const MARK_W := 0.3
const MARK_STEP := 1.2
const MARK_KAPPA := 0.02
## Under the ideal line (0.017), over a painted road (drift_dress.gd ROAD_Y); lower, the depth buffer fought the floor.
const MARK_Y := 0.013
## The META arch over the finish: the pillars' distance from the line, their radius and height.
const ARCH_OFF := 7.4
const ARCH_R := 0.75
const ARCH_H := 6.2
const ARCH_BEAM := Vector2(1.6, 0.9)
## A painted logo's texel (m): big letters on the floor.
const DECAL_TEXEL := 0.5
## The arch banner's texel (m).
const BANNER_TEXEL := 0.13
## V9: nothing closer than this to the line.
const CLEAR := 4.4
## fx: the flare smoke's puffs (two flares, FLARE_PUFFS each) and the confetti's pieces.
const FLARE_PUFFS := 14
const CONFETTI := 260
const BURST_LIFE := 4.5
## The searchlights on the roof ring.
const BEAMS := 8

const MARK_A := Color("#2b2c30")
const MARK_B := Color("#323337")
const RED := Color("#d23a35")
const WHITE := Color("#f1ede4")
const ORANGE := Color("#ff7a1a")
const MAGENTA := Color("#b8186f")
const YELLOW := Color("#ffd23a")
const TEAL := Color("#14706e")
const DARK := Color("#1d1f24")
const STEEL := Color("#3d4046")
const TRUSS := Color("#9a9ca1")
const GLASS := Color("#20262f")
const TYRE := Color("#1c1c1f")
const SKIN := Color("#b98a6a")
const VEST := Color("#ff8a1e")
const DENIM := Color("#2b3550")
## The teams: their tent and car colour, then the car's stripe.
const TEAMS := [[ORANGE, Color("#2a1606")], [MAGENTA, WHITE], [YELLOW, Color("#111318")]]


# --- the lit dressing (the floor's mesh) ------------------------------------------------------------

static func dress(st: SurfaceTool, ln: RefCounted, glow: float) -> void:
	_marks(st, ln, glow)
	_barriers(st, glow)
	var arch := arch_feet(ln)
	for p: Vector2 in arch:
		DriftVenue.lit_prism(st, Vector3(p.x, 0, p.y), ARCH_R, ARCH_H, 8, ORANGE, ORANGE.lightened(0.2), glow)
	var mid: Vector2 = (arch[0] + arch[1]) * 0.5
	var across: Vector2 = arch[1] - arch[0]
	DriftVenue.lit_box(st, Vector3(mid.x, ARCH_H + ARCH_BEAM.x * 0.5 - 0.2, mid.y),
			Vector3(ARCH_BEAM.y, ARCH_BEAM.x, across.length() + ARCH_R * 2.0), atan2(across.x, across.y), ORANGE, glow)
	# The paddock: three teams' tents, each with its car parked in front, a tyre rack and two of its crew.
	for i in TEAMS.size():
		var x := -50.0 + 13.0 * i
		var team: Array = TEAMS[i]
		_tent(st, Vector2(x, FAR_Z - 1.0), team[0], glow)
		_car(st, Vector2(x + 0.8, FAR_Z + 4.2), PI * 0.5 + 0.25 * (i - 1), team[0], team[1], glow)
		for k in 4:
			for h in 3 + (k + i) % 2:
				DriftVenue.lit_prism(st, Vector3(x - 4.4, 0.3 * h, FAR_Z - 3.0 + 1.0 * k), 0.36, 0.3, 6, TYRE, TYRE.lightened(0.15), glow)
		_person(st, Vector2(x - 1.6, FAR_Z + 2.2), 0.4, team[0], glow)
		_person(st, Vector2(x + 2.6, FAR_Z + 2.6), -0.9, DARK, glow)
	_food_truck(st, Vector2(-64.0, FAR_Z), glow)
	_crane(st, Vector2(-14.0, FAR_Z - 2.0), Vector3(-9.0, 7.5, -31.0), glow)
	_dj(st, Vector2(26.0, FAR_Z - 0.5), glow)
	# The tyre wall of OPONY U MIRKA at the far side's east end.
	for k in 10:
		for h in 4:
			DriftVenue.lit_prism(st, Vector3(44.0 + 0.74 * k, 0.3 * h, FAR_Z - 1.5), 0.36, 0.3, 6,
					YELLOW if (k + h) % 4 == 0 else TYRE, TYRE.lightened(0.15), glow)
	for p: Array in marshals(ln):
		_marshal(st, p[0], p[1], glow)
	for p: Array in photographers(ln):
		_photographer(st, p[0], p[1], glow)


## The finish's arch: its two feet (the line's left and right at ARCH_OFF), at the finish's checker.
static func arch_feet(ln: RefCounted) -> Array[Vector2]:
	var s: float = ln.length - 0.9
	var p: Vector2 = ln.at(s)
	var l: Vector2 = DriftLine.left(ln.yaw_at(s))
	return [p + l * ARCH_OFF, p - l * ARCH_OFF]


## The marshals: a spot outside the track wall towards each of four sides, [Vector2, yaw facing the track].
static func marshals(ln: RefCounted) -> Array:
	var wp := DriftVenue.wall_path(ln)
	var out: Array = []
	for d: Vector2 in [Vector2(-1.0, -0.35), Vector2(0.15, -1.0), Vector2(1.0, 0.25), Vector2(-0.6, 1.0)]:
		var best := wp[0]
		for q in wp:
			if q.dot(d) > best.dot(d):
				best = q
		var p := best + d.normalized() * 2.4
		out.append([_on_floor(p, 2.4), atan2(-d.x, -d.y)])
	return out


## The photographers: two behind the wall at each far end (-x, +x), where the tyres are, crouched, facing in.
static func photographers(ln: RefCounted) -> Array:
	var wp := DriftVenue.wall_path(ln)
	var out: Array = []
	for end: float in [0.0, PI]:
		for da: float in [-0.55, 0.6]:
			var d := Vector2.from_angle(end + da)
			var best := wp[0]
			for q in wp:
				if q.dot(d) > best.dot(d):
					best = q
			out.append([_on_floor(best + d * 2.0, 2.0), atan2(d.x, d.y)])
	return out


## Pulls `p` onto the floor, `m` from its edges.
static func _on_floor(p: Vector2, m: float) -> Vector2:
	return Vector2(clampf(p.x, -DriftVenue.HALF.x + m, DriftVenue.HALF.x - m), clampf(p.y, -DriftVenue.HALF.y + m, DriftVenue.HALF.y - m))


## Old skid marks: MARK_RUNS earlier runs on every bend, two tyre tracks each, with gaps (seeded).
static func _marks(st: SurfaceTool, ln: RefCounted, glow: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026_12_04
	for run in MARK_RUNS.size():
		var off: float = MARK_RUNS[run]
		var col := MARK_A if run == 0 else MARK_B
		var prev: Array = []
		var gap := 0
		var s := 0.0
		while s < ln.length:
			var k: float = ln.kappa_at(s)
			var draw := absf(k) > MARK_KAPPA
			if draw and gap == 0 and rng.randf() < 0.07:
				gap = rng.randi_range(1, 3)
			if gap > 0:
				gap -= 1
				draw = false
			if not draw:
				prev = []
			else:
				var l: Vector2 = DriftLine.left(ln.yaw_at(s))
				var out_side := l * -signf(k)
				# A run's slide wanders a little across the bend (the marks swirl, never a painted lane).
				var c: Vector2 = ln.at(s) + out_side * (off + 0.6 + 0.45 * sin(s * 0.11 + run * 2.0))
				var now: Array = []
				for side in [-1.0, 1.0]:
					var t: Vector2 = c + l * float(side) * MARK_TRACK * 0.5
					now.append([t - l * MARK_W * 0.5, t + l * MARK_W * 0.5])
				if not prev.is_empty():
					for i in 2:
						var a: Array = prev[i]
						var b: Array = now[i]
						DriftVenue.lit_quad(st, [_v(a[0], MARK_Y), _v(b[0], MARK_Y), _v(b[1], MARK_Y), _v(a[1], MARK_Y)], Vector3.UP, col, glow)
				prev = now
			s += MARK_STEP


static func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


## The water barriers: red and white blocks all round the floor's edge, BARRIER_IN in.
static func _barriers(st: SurfaceTool, glow: float) -> void:
	var h := DriftVenue.HALF - Vector2(BARRIER_IN, BARRIER_IN)
	var corners := [Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(h.x, h.y), Vector2(-h.x, h.y)]
	var k := 0
	for i in 4:
		var a: Vector2 = corners[i]
		var b: Vector2 = corners[(i + 1) % 4]
		var n := int(a.distance_to(b) / (BARRIER.x + BARRIER_GAP))
		var d := (b - a).normalized()
		for j in n:
			var c := a.lerp(b, (j + 0.5) / n)
			k += 1
			DriftVenue.lit_box(st, Vector3(c.x, BARRIER.y * 0.5, c.y), Vector3(BARRIER.z, BARRIER.y, BARRIER.x), atan2(d.x, d.y),
					RED if k % 2 == 0 else WHITE, glow)


## A team's tent: four legs, a sloped roof in its colour, a table under it.
static func _tent(st: SurfaceTool, c: Vector2, col: Color, glow: float) -> void:
	var r := 3.0
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			DriftVenue.lit_box(st, Vector3(c.x + sx * (r - 0.1), 1.25, c.y + sz * (r - 0.1)), Vector3(0.12, 2.5, 0.12), 0.0, TRUSS, glow)
	var apex := Vector3(c.x, 3.7, c.y)
	var base := [Vector3(c.x - r, 2.5, c.y - r), Vector3(c.x + r, 2.5, c.y - r), Vector3(c.x + r, 2.5, c.y + r), Vector3(c.x - r, 2.5, c.y + r)]
	for i in 4:
		var a: Vector3 = base[i]
		var b: Vector3 = base[(i + 1) % 4]
		var n := (b - a).cross(apex - a).normalized()
		if n.y < 0.0:
			n = -n
		DriftVenue.lit_quad(st, [a, b, apex, apex.lerp(a, 0.001)], n, col if i % 2 == 0 else col.lightened(0.18), glow)
	# The valance round the roof's edge, white.
	for i in 4:
		var a: Vector3 = base[i]
		var b: Vector3 = base[(i + 1) % 4]
		var n := Vector3((a.x + b.x) * 0.5 - c.x, 0, (a.z + b.z) * 0.5 - c.y).normalized()
		DriftVenue.lit_quad(st, [a, b, b - Vector3(0, 0.35, 0), a - Vector3(0, 0.35, 0)], n, WHITE, glow)
	DriftVenue.lit_box(st, Vector3(c.x, 0.45, c.y - 0.6), Vector3(3.2, 0.9, 1.0), 0.0, WHITE.darkened(0.15), glow)


## A parked drift car: the body in its team colour, a stripe, the glass house.
static func _car(st: SurfaceTool, c: Vector2, yaw: float, body: Color, stripe: Color, glow: float) -> void:
	DriftVenue.lit_box(st, Vector3(c.x, 0.5, c.y), Vector3(1.8, 0.62, 4.3), yaw, body, glow)
	DriftVenue.lit_box(st, Vector3(c.x, 0.82, c.y), Vector3(0.5, 0.02, 4.32), yaw, stripe, glow)
	var b := Basis(Vector3.UP, yaw)
	var cab := Vector3(c.x, 0, c.y) + b * Vector3(0, 0, -0.3)
	DriftVenue.lit_box(st, cab + Vector3(0, 1.08, 0), Vector3(1.55, 0.55, 2.0), yaw, GLASS, glow)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			DriftVenue.lit_box(st, Vector3(c.x, 0.32, c.y) + b * Vector3(sx * 0.82, 0, sz * 1.35), Vector3(0.28, 0.64, 0.64), yaw, TYRE, glow)


## A standing person: legs, shirt, head (the pit crews, the queue at the truck).
static func _person(st: SurfaceTool, p: Vector2, yaw: float, shirt: Color, glow: float) -> void:
	DriftVenue.lit_box(st, Vector3(p.x, 0.42, p.y), Vector3(0.42, 0.84, 0.26), yaw, DENIM, glow)
	DriftVenue.lit_box(st, Vector3(p.x, 1.18, p.y), Vector3(0.52, 0.68, 0.3), yaw, shirt, glow)
	DriftVenue.lit_box(st, Vector3(p.x, 1.66, p.y), Vector3(0.26, 0.28, 0.26), yaw, SKIN, glow)


## A marshal in an orange vest, a yellow flag held up.
static func _marshal(st: SurfaceTool, p: Vector2, yaw: float, glow: float) -> void:
	_person(st, p, yaw, VEST, glow)
	var b := Basis(Vector3.UP, yaw)
	var hand := Vector3(p.x, 0, p.y) + b * Vector3(0.34, 0, 0)
	DriftVenue.lit_box(st, hand + Vector3(0, 1.75, 0), Vector3(0.05, 1.3, 0.05), yaw, TRUSS, glow)
	DriftVenue.lit_box(st, hand + b * Vector3(0.38, 0, 0) + Vector3(0, 2.15, 0), Vector3(0.72, 0.48, 0.03), yaw, YELLOW, glow)


## A photographer crouched behind the wall, a camera with its long lens towards the track.
static func _photographer(st: SurfaceTool, p: Vector2, yaw: float, glow: float) -> void:
	DriftVenue.lit_box(st, Vector3(p.x, 0.3, p.y), Vector3(0.48, 0.6, 0.5), yaw, DARK, glow)
	DriftVenue.lit_box(st, Vector3(p.x, 0.86, p.y), Vector3(0.52, 0.55, 0.34), yaw, DARK.lightened(0.1), glow)
	DriftVenue.lit_box(st, Vector3(p.x, 1.28, p.y), Vector3(0.26, 0.28, 0.26), yaw, SKIN, glow)
	var b := Basis(Vector3.UP, yaw)
	DriftVenue.lit_box(st, Vector3(p.x, 1.22, p.y) + b * Vector3(0, 0, -0.32), Vector3(0.2, 0.16, 0.22), yaw, Color("#0e0f12"), glow)
	DriftVenue.lit_box(st, Vector3(p.x, 1.22, p.y) + b * Vector3(0, 0, -0.62), Vector3(0.11, 0.11, 0.42), yaw, WHITE.darkened(0.2), glow)


## The zapiekanka truck: the box, its cab, the hatch's awning, a queue of three.
static func _food_truck(st: SurfaceTool, c: Vector2, glow: float) -> void:
	DriftVenue.lit_box(st, Vector3(c.x, 1.55, c.y), Vector3(2.4, 2.5, 5.6), 0.0, WHITE, glow)
	DriftVenue.lit_box(st, Vector3(c.x, 0.15, c.y), Vector3(2.4, 0.3, 5.6), 0.0, DARK, glow)
	DriftVenue.lit_box(st, Vector3(c.x, 1.15, c.y + 3.6), Vector3(2.3, 1.7, 1.6), 0.0, YELLOW, glow)
	DriftVenue.lit_box(st, Vector3(c.x + 1.21, 1.75, c.y - 0.4), Vector3(0.04, 0.9, 3.2), 0.0, Color("#ffcf8a"), glow * 2.0)
	DriftVenue.lit_box(st, Vector3(c.x + 1.75, 2.45, c.y - 0.4), Vector3(1.1, 0.06, 3.6), 0.0, RED, glow)
	for k in 3:
		_person(st, Vector2(c.x + 2.9 + 0.2 * k, c.y - 1.6 + 1.0 * k), -PI * 0.5, [TEAL, RED, DARK][k], glow)


## The camera crane: a dolly base, a post, the arm out over the wall to `head`, the camera at its end.
static func _crane(st: SurfaceTool, c: Vector2, head: Vector3, glow: float) -> void:
	DriftVenue.lit_box(st, Vector3(c.x, 0.35, c.y), Vector3(2.4, 0.7, 2.4), 0.0, DARK, glow)
	DriftVenue.lit_box(st, Vector3(c.x, 2.2, c.y), Vector3(0.45, 3.0, 0.45), 0.0, STEEL, glow)
	var pivot := Vector3(c.x, 3.7, c.y)
	var back := pivot + (pivot - head).normalized() * 3.0
	_bar(st, back, head, 0.32, STEEL.lightened(0.15), glow)
	DriftVenue.lit_box(st, back, Vector3(0.9, 0.9, 0.9), 0.0, DARK, glow)
	DriftVenue.lit_box(st, head - Vector3(0, 0.45, 0), Vector3(0.6, 0.5, 0.8), atan2(head.x - c.x, head.z - c.y), Color("#0e0f12"), glow)


## The DJ booth: a riser, the decks' table, two speaker stacks, a truss with a lamp bar, the DJ.
static func _dj(st: SurfaceTool, c: Vector2, glow: float) -> void:
	DriftVenue.lit_box(st, Vector3(c.x, 0.3, c.y), Vector3(8.0, 0.6, 4.0), 0.0, Color("#2c2d31"), glow * 0.5)
	DriftVenue.lit_box(st, Vector3(c.x, 1.1, c.y + 0.6), Vector3(3.2, 1.0, 0.9), 0.0, DARK, glow)
	DriftVenue.lit_box(st, Vector3(c.x, 1.62, c.y + 0.6), Vector3(3.0, 0.04, 0.7), 0.0, MAGENTA, glow * 2.0)
	for sx in [-1.0, 1.0]:
		for h in 3:
			DriftVenue.lit_box(st, Vector3(c.x + sx * 3.2, 0.6 + 0.6 + 1.2 * h, c.y + 0.4), Vector3(1.3, 1.15, 1.2), 0.0, DARK if h != 1 else STEEL, glow)
		DriftVenue.lit_box(st, Vector3(c.x + sx * 3.9, 2.8, c.y - 1.7), Vector3(0.25, 5.0, 0.25), 0.0, TRUSS, glow)
	DriftVenue.lit_box(st, Vector3(c.x, 5.3, c.y - 1.7), Vector3(8.0, 0.3, 0.3), 0.0, TRUSS, glow)
	DriftVenue.lit_box(st, Vector3(c.x, 5.05, c.y - 1.55), Vector3(6.4, 0.2, 0.2), 0.0, Color("#fff4d6"), glow * 2.5)
	_person(st, Vector2(c.x, c.y - 0.3), 0.0, Color("#e9e6df"), glow)


## A bar of width `w` from `a` to `b` (four long faces): the crane's arm.
static func _bar(st: SurfaceTool, a: Vector3, b: Vector3, w: float, col: Color, glow: float) -> void:
	var d := (b - a).normalized()
	var side := d.cross(Vector3.UP).normalized() * w * 0.5
	var up := side.cross(d).normalized() * w * 0.5
	for f in [[side, up], [up, -side], [-side, -up], [-up, side]]:
		var u: Vector3 = f[0]
		var v: Vector3 = f[1]
		DriftVenue.lit_quad(st, [a + u - v, b + u - v, b + u + v, a + u + v], u.normalized(), col, glow)


# --- the prints (the bowl's mesh: the venue shader's PRINT part) -------------------------------------

## The atlas rows the prints use: the floor logos (board rows by their words) and the arch's banner.
## A missing word falls back to row 0 (check_drift V9 fails on it).
static func print_rows() -> Dictionary:
	var rows := DriftVenue.atlas_rows()
	var out := {}
	for key in ["TURBO TUR", "KEBAB FM 87,3", "OPONY U MIRKA", "META"]:
		out[key] = -1
		for i in rows.size():
			if str(rows[i]["text"]) == key:
				out[key] = i
				break
	return out


## The painted logos on the near strip and the far end, and the banner on both sides of the arch's beam.
static func prints(st: SurfaceTool, ln: RefCounted) -> void:
	var rows := print_rows()
	var near_z := DriftVenue.HALF.y - BARRIER_IN - 6.2
	var wp := DriftVenue.wall_path(ln)
	_decal_beside(st, wp, Vector2(-32.0, near_z), Vector2(1, 0), int(rows["TURBO TUR"]), DECAL_TEXEL)
	_decal_beside(st, wp, Vector2(28.0, near_z), Vector2(1, 0), int(rows["KEBAB FM 87,3"]), DECAL_TEXEL)
	_decal_beside(st, wp, Vector2(DriftVenue.HALF.x - BARRIER_IN - 6.4, 0.0), Vector2(0, -1), int(rows["OPONY U MIRKA"]), DECAL_TEXEL * 0.8)
	var feet := arch_feet(ln)
	var across: Vector2 = (feet[1] - feet[0]).normalized()
	var mid: Vector2 = (feet[0] + feet[1]) * 0.5
	var along := Vector2(across.y, -across.x)
	var row := int(rows["META"])
	for side in [-1.0, 1.0]:
		var n: Vector3 = Vector3(along.x, 0, along.y) * float(side)
		var face: Vector2 = mid + along * float(side) * (ARCH_BEAM.y * 0.5 + 0.02)
		# The reader's right, looking at the face: -n × up.
		var right: Vector3 = (-n).cross(Vector3.UP)
		_banner(st, Vector3(face.x, ARCH_H - 0.17, face.y), right, n, row, BANNER_TEXEL)


## A logo moved along its own words until this track's wall doesn't stand on it; left out where it finds no room.
static func _decal_beside(st: SurfaceTool, wp: PackedVector2Array, c: Vector2, right: Vector2, row: int, texel: float) -> void:
	var sp := DriftVenue.word_span(maxi(row, 0))
	var half := right.abs() * (sp.y - sp.x) * texel * 0.5 + right.orthogonal().abs() * DriftVenue.ROW_PX * texel * 0.5
	for shift: float in [0.0, 8.0, -8.0, 16.0, -16.0, 24.0, -24.0]:
		var at := c + right * shift
		var room := Rect2(at - half, half * 2.0).grow(0.8)
		if room.position.abs().x < DriftVenue.HALF.x - 1.0 and absf(room.end.x) < DriftVenue.HALF.x - 1.0 \
				and not crossed(wp, room):
			_decal(st, at, right, row, texel)
			return


## The closed wall runs through the rectangle: a corner of it inside, or one of its straights across.
static func crossed(wp: PackedVector2Array, room: Rect2) -> bool:
	var a := room.position
	var c := room.end
	var sides := [[a, Vector2(c.x, a.y)], [Vector2(c.x, a.y), c], [c, Vector2(a.x, c.y)], [Vector2(a.x, c.y), a]]
	for i in wp.size():
		if room.has_point(wp[i]):
			return true
		for s: Array in sides:
			if Geometry2D.segment_intersects_segment(wp[i], wp[(i + 1) % wp.size()], s[0], s[1]) != null:
				return true
	return false


## A painted logo flat on the floor, its words' baseline along `right`, read from the near side.
static func _decal(st: SurfaceTool, c: Vector2, right: Vector2, row: int, texel: float) -> void:
	var sp := DriftVenue.word_span(maxi(row, 0))
	var w := (sp.y - sp.x) * texel
	var h := DriftVenue.ROW_PX * texel
	var r := Vector3(right.x, 0, right.y)
	var up := Vector3(right.y, 0, -right.x)  # towards the far side: the words' top
	var o := Vector3(c.x, 0.006, c.y)
	var q := [o - r * w * 0.5 - up * h * 0.5, o + r * w * 0.5 - up * h * 0.5, o + r * w * 0.5 + up * h * 0.5, o - r * w * 0.5 + up * h * 0.5]
	DriftVenue._face(st, q, Vector3.UP, Color.WHITE, DriftVenue.PRINT, float(maxi(row, 0)),
			[Vector2(sp.x / DriftVenue.ATLAS_PX, 0), Vector2(sp.y / DriftVenue.ATLAS_PX, 0), Vector2(sp.y / DriftVenue.ATLAS_PX, 1), Vector2(sp.x / DriftVenue.ATLAS_PX, 1)])


## A banner standing at `foot` (its middle's foot), facing `n`, the words along `right`.
static func _banner(st: SurfaceTool, foot: Vector3, right: Vector3, n: Vector3, row: int, texel: float) -> void:
	var sp := DriftVenue.word_span(maxi(row, 0))
	var w := (sp.y - sp.x) * texel
	var h := DriftVenue.ROW_PX * texel
	var l := foot - right * w * 0.5
	var r := foot + right * w * 0.5
	DriftVenue._face(st, [l, r, r + Vector3(0, h, 0), l + Vector3(0, h, 0)], n, Color.WHITE, DriftVenue.PRINT, float(maxi(row, 0)),
			[Vector2(sp.x / DriftVenue.ATLAS_PX, 0), Vector2(sp.y / DriftVenue.ATLAS_PX, 0), Vector2(sp.y / DriftVenue.ATLAS_PX, 1), Vector2(sp.x / DriftVenue.ATLAS_PX, 1)])


# --- V9's footprints -----------------------------------------------------------------------------------

## Every solid thing `dress` stands up: [Vector2 centre, radius, height, name]. The arch's feet are the only
## tall things allowed inside the track wall (they stand ARCH_OFF from the line, under CLEAR's rule too).
static func items(ln: RefCounted) -> Array:
	var out: Array = []
	for p: Vector2 in arch_feet(ln):
		out.append([p, ARCH_R, ARCH_H + ARCH_BEAM.x, "arch"])
	for i in TEAMS.size():
		var x := -50.0 + 13.0 * i
		out.append([Vector2(x, FAR_Z - 1.0), 4.3, 3.7, "tent"])
		out.append([Vector2(x + 0.8, FAR_Z + 4.2), 2.3, 1.4, "car"])
	out.append([Vector2(-64.0, FAR_Z), 3.5, 2.8, "truck"])
	out.append([Vector2(-14.0, FAR_Z - 2.0), 1.7, 3.7, "crane"])
	out.append([Vector2(-9.0, -31.0), 0.6, 7.5, "crane head"])
	out.append([Vector2(26.0, FAR_Z - 0.5), 4.5, 5.4, "dj"])
	out.append([Vector2(47.3, FAR_Z - 1.5), 3.4, 1.2, "tyres"])
	for p: Array in marshals(ln):
		out.append([p[0], 0.5, 2.4, "marshal"])
	for p: Array in photographers(ln):
		out.append([p[0], 0.5, 1.4, "photographer"])
	return out


# --- fx: the flares' smoke and the confetti (one MultiMesh) ---------------------------------------------

## Where the fans' two flares burn: on the far end's and the far side's lower tiers (the camera looks past them).
static func flare_spots() -> Array[Vector3]:
	return [Vector3(-DriftVenue.HALF.x - 14.0, 9.0, -14.0), Vector3(-18.0, 9.0, -DriftVenue.HALF.y - 14.0)]


## The fx MultiMesh: FLARE_PUFFS puffs at each flare (INSTANCE_CUSTOM r 0, g the puff's phase, b the flare: 0
## red, 1 white), then CONFETTI pieces (r 1, g a seed, b the colour's index); a unit quad each.
static func fx() -> MultiMesh:
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	var spots := flare_spots()
	mm.instance_count = spots.size() * FLARE_PUFFS + CONFETTI
	var rng := RandomNumberGenerator.new()
	rng.seed = 87_3_2
	var i := 0
	for f in spots.size():
		for k in FLARE_PUFFS:
			mm.set_instance_transform(i, Transform3D(Basis(), spots[f]))
			mm.set_instance_custom_data(i, Color(0.0, float(k) / FLARE_PUFFS, float(f), rng.randf()))
			i += 1
	for k in CONFETTI:
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3.ZERO))
		mm.set_instance_custom_data(i, Color(1.0, rng.randf(), float(rng.randi() % 5), rng.randf()))
		i += 1
	mm.custom_aabb = AABB(Vector3(-DriftVenue.HALF.x - 30.0, -1.0, -DriftVenue.HALF.y - 30.0),
			Vector3(DriftVenue.HALF.x * 2.0 + 60.0, 45.0, DriftVenue.HALF.y * 2.0 + 60.0))
	return mm


static func fx_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(FX_SHADER)
	m.render_priority = 1  # after the post-process quad, as the smoke and the flames
	return m


# --- the searchlights --------------------------------------------------------------------------------

## The searchlights: BEAMS lamps on the roof ring's inner edge, a camera-facing quad each (drift_beams.gdshader
## sweeps it over the floor). INSTANCE_CUSTOM.r is the lamp's seed.
static func beams() -> MultiMesh:
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	q.center_offset = Vector3(0, 0.5, 0)  # the quad from y 0 (the lamp) to 1 (the floor's end)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = BEAMS
	var rg := DriftVenue.ring()
	for i in BEAMS:
		var r: Vector4 = rg[(i * rg.size()) / BEAMS]
		var p := DriftVenue._at(r, DriftVenue.ROOF_IN)
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(p.x, DriftVenue.ROOF_Y0, p.y)))
		mm.set_instance_custom_data(i, Color(float(i) / BEAMS, 0, 0, 0))
	mm.custom_aabb = AABB(Vector3(-DriftVenue.HALF.x - 60.0, -1.0, -DriftVenue.HALF.y - 60.0),
			Vector3(DriftVenue.HALF.x * 2.0 + 120.0, DriftVenue.ROOF_Y1 + 4.0, DriftVenue.HALF.y * 2.0 + 120.0))
	return mm


static func beam_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(BEAM_SHADER)
	m.render_priority = 1
	return m
