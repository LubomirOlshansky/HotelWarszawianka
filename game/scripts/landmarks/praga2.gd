extends "res://scripts/landmarks/shared.gd"
## Praga, second part (the north-east area, 2026-12-05): Sobór św. Marii Magdaleny, Dworzec and
## Galeria Wileńska, Koneser, the Bazylika on Kawęczyńska (dormant east of the map edge), the zoo's
## Ratuszowa gate, and the street fronts of Ząbkowska, Targowa east and Brzeska. Moved as it was
## from praga.gd, which is over the 10,000-line area limit. One link of landmarks.gd's base chain
## (TD-10): it may use this file, praga.gd, common.gd and the facade kit, never another area.


# --- Sobór św. Marii Magdaleny (docs/landmarks/specs/sobor_magdaleny.md) ------------------------

const SOBOR_ORIGIN := Vector2(630.6, -2301.0)
const SOBOR_AXIS := Vector2(0.850, -0.527)  # Porch to apse, along the OSM axis.
# The 2024 renovation's colours: warm yellow walls with paler yellow cornices, columns and
# mouldings, a grey granite plinth and steps, dark wood frames. Hue from the photos (fix round 1,
# PIL on neutral-light wall): the 2024 dpa photo ~39 degrees, the Street View photosphere 44-45; the
# wall sits between (42.6) so the gilt bulbs (41.6, metallic) part from the drums.
const SOBOR_WALL := Color("#e8c05e")
const SOBOR_TRIM := Color("#f4dea0")
const SOBOR_BASE := Color("#9d9b95")      # granite plinth
const SOBOR_GRANITE := Color("#c9c7c0")   # the chapel porch's pale granite foot (Street View)
const SOBOR_FRAME := Color("#3a2e28")
const SOBOR_GLASS := Color("#3b464e")
const SOBOR_DOOR := Color("#4a3022")
const SOBOR_ROOF := Color("#45545e")
const SOBOR_CAP := Color("#4a4f55")       # dark metal flashing on cornice tops and under the bulbs
const SOBOR_RECESS := Color("#5a4a30")    # the shadowed ground between the drum's kokoshniks
# F's decision (2026-12-19, a Praga tester's wish): all five bulbs gilded. The real ones are dark
# patinated scaled copper; crosses and orbs are gold in the photos.
const SOBOR_GOLD := Color("#d6a943")
const SOBOR_STEP := Color("#96938a")
const SOBOR_EAVE := 11.2
const SOBOR_PLINTH := 1.7
const SOBOR_BELFRY_FOOT := 15.35  # the corner drums stand on their square bases here
const SOBOR_DRUM_RADIUS := 4.57
const SOBOR_TOWER_RADIUS := 2.17
const SOBOR_TOWERS := [
	Vector2(-8.75, -8.4), Vector2(-8.75, 8.4), Vector2(8.55, -8.4), Vector2(8.55, 8.4),
]
# The four corner bays (u0, v0, width, depth in the plan): each carries its tower on a square base
# flush with the bay's outer walls (2024 photo, 3D Tiles h225, face148).
const SOBOR_BAYS := [
	Rect2(-11.2, -10.9, 5.6, 5.7), Rect2(-11.2, 5.2, 5.6, 5.7),
	Rect2(5.6, -10.9, 5.6, 5.7), Rect2(5.6, 5.2, 5.6, 5.7),
]
# The bulb's profile (fix round 1, dpa and tipio photos: height about 0.64 of the width): height
# as a fraction of the bulb's rise, radius as a fraction of its widest. A fitted foot, the full
# swell low, a round crown closing on a short neck under the orb.
const SOBOR_ONION := [
	Vector2(0.00, 0.75), Vector2(0.09, 0.92), Vector2(0.25, 1.00), Vector2(0.425, 0.966),
	Vector2(0.59, 0.866), Vector2(0.81, 0.574), Vector2(0.915, 0.26), Vector2(0.955, 0.10),
	Vector2(1.00, 0.08),
]
const SOBOR_ONION_RISE := 1.3  # rise over the widest radius: 0.65 of the width


func _build_sobor_magdaleny(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_flood(FLOOD_CREAM)
	kit_front(SOBOR_ORIGIN, SOBOR_ORIGIN + SOBOR_AXIS * 16.0)
	var shell := _lpoly([[-15.55, -5.2], [-11.2, -5.2], [-11.2, -10.9],
		[-5.6, -10.9], [-5.6, -14.0], [5.6, -14.0], [5.6, -10.9], [11.2, -10.9],
		[11.2, 10.9], [5.6, 10.9], [5.6, 14.0], [-5.6, 14.0], [-5.6, 10.9],
		[-11.2, 10.9], [-11.2, 5.2], [-15.55, 5.2]])
	_prism(shell, _g - 0.85, _g + SOBOR_PLINTH, SOBOR_BASE, Color.TRANSPARENT)
	_prism(shell, _g + SOBOR_PLINTH, _g + SOBOR_EAVE, SOBOR_WALL, SOBOR_ROOF)
	_collide(shell)
	var apse := _sobor_apse()

	# Four short barrels extend from the hipped crossing roof to their rounded end gables.
	_sobor_vault(_w(-15.58, 0.0), _a, 11.0, 5.2, SOBOR_EAVE, 5.5)
	_sobor_vault(_w(11.23, 0.0), -_a, 6.6, 5.35, SOBOR_EAVE, 5.4)
	_sobor_vault(_w(0.0, -14.03), _b, 9.4, 5.6, SOBOR_EAVE, 5.6)
	_sobor_vault(_w(0.0, 14.03), -_b, 9.4, 5.6, SOBOR_EAVE, 5.6)
	_frustum(_rect(0.0, 0.0, 8.5, 8.5), _g + SOBOR_EAVE,
			_rect(0.0, 0.0, 4.25, 4.25), _g + 18.3, SOBOR_ROOF, SOBOR_ROOF)

	# The entrance frontispiece (2024 and 2025 photos): two granite-footed pylons under the column
	# pairs, the door recessed between them under a flat entablature, the full width of the west arm.
	var porch := _lrect(Rect2(-16.8, -5.2, 1.3, 10.4))
	_collide(porch)
	var kiot := _w(-11.2, -8.05)  # the small chapel porch before the north-west side bay

	# The corner bays rise as square tower bases to the belfry feet: no dark shoulder shows
	# between the bay's gable and the drum (2024 photo, 3D Tiles h225 and face148).
	for bay: Rect2 in SOBOR_BAYS:
		_prism(_lrect(bay), _g + SOBOR_EAVE, _g + SOBOR_BELFRY_FOOT, SOBOR_WALL, SOBOR_CAP)

	var towers: Array[Vector2] = []
	for position: Vector2 in SOBOR_TOWERS:
		var at := _wl(position)
		towers.append(at)
		var west := position.x < 0.0
		var drum_top := 22.0 if west else 21.7
		_sobor_drum(at, SOBOR_BELFRY_FOOT, drum_top, SOBOR_TOWER_RADIUS)
		var tip := _sobor_onion(at, drum_top, 2.20 if west else 2.06, 12)
		_sobor_orb(at, tip + 0.2, 0.3)
		_sobor_cross(at, tip + 0.45, 1.28)

	_sobor_drum(SOBOR_ORIGIN, 18.3, 27.7, SOBOR_DRUM_RADIUS)
	var top := _sobor_onion(SOBOR_ORIGIN, 27.7, 5.35, 24)
	_sobor_orb(SOBOR_ORIGIN, top + 0.36, 0.46)
	_sobor_cross(SOBOR_ORIGIN, top + 0.75, 1.75)
	var bases: Array[PackedVector2Array] = []
	for bay: Rect2 in SOBOR_BAYS:
		bases.append(_lrect(bay))
	_sobor_facades(shell, apse, kiot)
	for base in bases:
		_sobor_tower_base(base)
	_sobor_drum_register(SOBOR_ORIGIN, SOBOR_DRUM_RADIUS, true)
	for i in towers.size():
		_sobor_drum_register(towers[i], SOBOR_TOWER_RADIUS, false, SOBOR_TOWERS[i].x < 0.0)


## Rounded end gable and cylindrical metal roof. The inboard end meets the crossing.
func _sobor_vault(front: Vector2, inward: Vector2, depth: float, half: float,
		spring: float, rise: float) -> void:
	var right := Vector2(-inward.y, inward.x)
	var foot := Vector3(front.x, _g + spring, front.y)
	var back := Vector3(inward.x, 0.0, inward.y) * depth
	var out := -back.normalized()
	var previous := foot + Vector3(right.x * half, 0.0, right.y * half)
	for i in range(1, 9):
		var angle := PI * i / 8.0
		var across := half * cos(angle)
		var next := foot + Vector3(right.x * across, rise * sin(angle), right.y * across)
		var up := (next - previous).cross(back).normalized()
		_quad(previous, next, next + back, previous + back, up if up.y > 0.0 else -up, SOBOR_ROOF)
		_tri(foot, previous, next, out, SOBOR_WALL, Vector2(0.0, spring),
				Vector2(0.0, previous.y - _g), Vector2(0.0, next.y - _g), spring + rise)
		var rim := out * 0.035
		var inset := 0.92 if rise > 2.0 else 0.86
		_quad(foot.lerp(previous, 0.99) + rim, foot.lerp(next, 0.99) + rim, foot.lerp(next, inset) + rim,
				foot.lerp(previous, inset) + rim, out, SOBOR_TRIM)
		previous = next


## The sanctuary projects past the east arm with a lower, round-ended roof.
func _sobor_apse() -> PackedVector2Array:
	var centre := _w(11.0, 0.0)
	var base := PackedVector2Array()
	for i in range(9):
		var angle := -PI * 0.5 + PI * i / 8.0
		base.append(centre + _a * (5.25 * cos(angle)) + _b * (5.1 * sin(angle)))
	_prism(base, _g - 0.85, _g + SOBOR_PLINTH, SOBOR_BASE, Color.TRANSPARENT)
	_prism(base, _g + SOBOR_PLINTH, _g + 9.7, SOBOR_WALL, Color.TRANSPARENT)
	_collide(base)
	var ring := base
	var y := _g + 9.7
	for tier: Vector2 in [Vector2(0.88, 1.7), Vector2(0.63, 3.0), Vector2(0.32, 3.8)]:
		var upper := PackedVector2Array()
		for p in base:
			upper.append(centre.lerp(p, tier.x))
		_frustum(ring, y, upper, _g + 9.7 + tier.y, SOBOR_ROOF)
		ring = upper
		y = _g + 9.7 + tier.y
	_pyramid(ring, y, _g + 13.82, SOBOR_ROOF)
	return base


## Octagonal drum with a short sloping cap below the onion's overhang.
func _sobor_drum(at: Vector2, foot: float, spring: float, radius: float) -> void:
	var ring := _circle(at, radius, 8)
	var cap := _circle(at, radius * 0.80, 8)
	var shoulder := _g + spring - 0.56
	_prism(ring, _g + foot, shoulder, SOBOR_WALL, Color.TRANSPARENT)
	_frustum(ring, shoulder, cap, _g + spring, SOBOR_ROOF)


## A gilded onion (M_GOLD: it shines by day and glows warm at night, like the Palace's spire) on
## a dark metal ring 0.3 m tall (the band under each bulb in the 2024 photo). Returns the height
## (over the ground) of the neck's top, where the orb sits.
func _sobor_onion(at: Vector2, spring: float, radius: float, sides: int) -> float:
	var foot := _circle(at, radius * SOBOR_ONION[0].y, sides)
	_prism(foot, _g + spring, _g + spring + 0.3, SOBOR_CAP, Color.TRANSPARENT)
	var base := spring + 0.3
	var rise := radius * SOBOR_ONION_RISE
	var keep := _mode
	_mode = M_GOLD
	var ring := foot
	var y := _g + base
	for i in range(1, SOBOR_ONION.size()):
		var sample: Vector2 = SOBOR_ONION[i]
		var upper := _circle(at, radius * sample.y, sides)
		var next := _g + base + rise * sample.x
		_frustum(ring, y, upper, next, SOBOR_GOLD, SOBOR_GOLD if i == SOBOR_ONION.size() - 1 else Color.TRANSPARENT)
		ring = upper
		y = next
	_mode = keep
	return base + rise


## The gilt ball on the onion's tip that carries each cross (2025 west front photo).
func _sobor_orb(at: Vector2, centre: float, radius: float) -> void:
	var keep := _mode
	_mode = M_GOLD
	var ring := _circle(at, radius * 0.25, 8)
	var y := _g + centre - radius * 0.97
	for angle: float in [PI * 0.25, PI * 0.5, PI * 0.75]:
		var upper := _circle(at, radius * sin(angle), 8)
		var next := _g + centre - radius * cos(angle)
		_frustum(ring, y, upper, next, SOBOR_GOLD)
		ring = upper
		y = next
	_pyramid(ring, y, _g + centre + radius, SOBOR_GOLD)
	_mode = keep


## Three crossbars at different depths from the upright prevent coplanar faces.
func _sobor_cross(at: Vector2, foot: float, height: float) -> void:
	var p := _local(at)
	var y := _g + foot
	_lbox(p.x, p.y, height * 0.065, height * 0.068, y - 0.19, y + height, SOBOR_GOLD, M_GOLD)
	for bar: Vector2 in [Vector2(0.30, 0.18), Vector2(0.57, 0.32), Vector2(0.80, 0.15)]:
		var mid := y + height * bar.x
		_lbox(p.x, p.y, height * 0.043, height * bar.y, mid - 0.055, mid + 0.055, SOBOR_GOLD, M_GOLD)


## A flat half ring (an archivolt, a zakomara's moulding) on the current front at v, its foot at
## the spring (absolute): outer half axes `outer`, inner `inner` (x across, y up). `inner` zero
## fills it as a half disc (a tympanum).
func _sobor_arch(u: float, spring: float, outer: Vector2, inner: Vector2, v: float, col: Color, segments := 8) -> void:
	for k in segments:
		var a0 := PI * k / segments
		var a1 := PI * (k + 1) / segments
		var o0 := Vector2(u + cos(a0) * outer.x, spring + sin(a0) * outer.y)
		var o1 := Vector2(u + cos(a1) * outer.x, spring + sin(a1) * outer.y)
		var i0 := Vector2(u + cos(a0) * inner.x, spring + sin(a0) * inner.y)
		var i1 := Vector2(u + cos(a1) * inner.x, spring + sin(a1) * inner.y)
		_ktri(i0.x, i0.y, o0.x, o0.y, o1.x, o1.y, v, col)
		if inner.x > 0.0:
			_ktri(i0.x, i0.y, o1.x, o1.y, i1.x, i1.y, v, col)


## A round medallion on the current front at u, centre height y (absolute): a pale ring round a
## wall-coloured boss (the gables' roundels in the 2024 photo).
func _sobor_roundel(u: float, y: float, r: float, v: float) -> void:
	var at := _w(u, v)
	var n := Vector3(_b.x, 0.0, _b.y)
	_disc(Vector3(at.x, y, at.y), n, r, 10, SOBOR_TRIM)
	_disc(Vector3(at.x, y, at.y) + n * 0.03, n, r * 0.62, 10, SOBOR_WALL)


## The paired nave bays and the single shoulder bays follow the exposed cross-plan faces.
func _sobor_facades(shell: PackedVector2Array, apse: PackedVector2Array, kiot: Vector2) -> void:
	for i: int in [1, 2, 4, 6, 7, 8, 10, 12, 13, 15]:
		var a := shell[i]
		var b := shell[(i + 1) % shell.size()]
		var width := kit_front_out(a, b, _out(shell, a, b))
		kit_night("public_dark")  # Profile: public_dark (spec "Night and hours")
		if i == 15:
			_sobor_west_front(width)
			continue
		if i == 1 or i == 13:
			_sobor_side_bay(width, kiot if i == 1 else Vector2.INF)
			continue
		if i == 7:
			var bays := kit_rhythm(0.65, width - 0.65, [1, -2, 1])
			kit_casements(bays, [_g + 5.05], 3.7, 0.62, SOBOR_FRAME, SOBOR_GLASS, Bars.TEE, true, SOBOR_TRIM)
			# The east gable over the apse: its cornice between the tower bases, the archivolt and
			# a roundel above the apse's half-dome (3D Tiles h090, h135).
			kit_ledge(5.7, width - 5.7, _g + 10.95, 0.25, SOBOR_TRIM, 0.3, SOBOR_CAP)
			_sobor_gable(width * 0.5, 5.35, 5.4, _g + 14.0, 0.62)
			continue
		var paired := i in [4, 10]
		var bays := kit_rhythm(0.45, width - 0.45, [-1, 1, 1, -1] if paired else [-1.25, 1, -1.25])
		for u in bays:
			# The transept pair's heads sit about half a metre under the spring cornice (3D face148).
			kit_tenement_window(u, _g + (5.5 if paired else 4.8), 4.2 if paired else 3.6,
					0.73 if paired else 0.59, SOBOR_FRAME, SOBOR_TRIM, Head.ARCH, SOBOR_GLASS)
		kit_ledge(0.0, width, _g + SOBOR_PLINTH, 0.22, SOBOR_BASE.lightened(0.08), 0.1)
		kit_shade(0.23, width - 0.23, _g + 10.93, 0.2, SOBOR_WALL)
		if paired:
			kit_lesenes(0.34, width - 0.34, _g + SOBOR_PLINTH, _g + 10.75, 2, SOBOR_TRIM, 0.42)
			kit_lesenes(width * 0.5 - 0.16, width * 0.5 + 0.16,
					_g + 5.40, _g + 10.68, 1, SOBOR_TRIM, 0.32)
			kit_ledge(0.0, width, _g + 10.95, 0.25, SOBOR_TRIM, 0.3, SOBOR_CAP)
			_sobor_gable(width * 0.5, 5.6, 5.6, _g + 13.5, 0.8)

	# Two narrow curved flank bays, with a blind span across the centre of the apse.
	for i: int in [1, 6]:
		var a := apse[i]
		var b := apse[i + 1]
		var width := kit_front_out(a, b, _out(apse, a, b))
		kit_night("public_dark")
		kit_casements(kit_rhythm(0.0, width, [-1, 2, -1]), [_g + 4.75],
				2.9, 0.43, SOBOR_FRAME, SOBOR_GLASS, Bars.TEE, true, SOBOR_TRIM)


## A barrel's end gable on the current front, centred at u: an inner archivolt inside the barrel's
## own rim (`half` and `rise` are the barrel's) and a roundel at roundel_y (absolute).
func _sobor_gable(u: float, half: float, rise: float, roundel_y: float, roundel_r: float) -> void:
	var outer := Vector2(half * 0.78, rise * 0.78)
	_sobor_arch(u, _g + SOBOR_EAVE, outer, outer - Vector2(0.32, 0.32), 0.07, SOBOR_TRIM, 10)
	_sobor_roundel(u, roundel_y, roundel_r, 0.08)


## A corner bay's square tower base (plan ring): the cornice under the belfry on every face; on
## each outer face but the west side bays' (their gable is lower, `_sobor_side_bay`) the bay's
## cornice at the nave's spring and a small gable with its roundel (3D Tiles face148, face328).
func _sobor_tower_base(ring: PackedVector2Array) -> void:
	for k in ring.size():
		var a := ring[k]
		var b := ring[(k + 1) % ring.size()]
		var out := _out(ring, a, b)
		var outer := out.dot((a + b) * 0.5 - SOBOR_ORIGIN) > 0.0
		var west := out.dot(SOBOR_AXIS) < -0.9
		var width := kit_front_out(a, b, out)
		kit_night("public_dark")
		kit_ledge(0.0, width, _g + 15.0, 0.28, SOBOR_TRIM, 0.3, SOBOR_CAP)
		if outer and not west:
			kit_ledge(0.0, width, _g + 10.95, 0.25, SOBOR_TRIM, 0.3, SOBOR_CAP)
			_sobor_arch(width * 0.5, _g + 11.27, Vector2(2.35, 2.3), Vector2(2.1, 2.05), 0.05, SOBOR_TRIM)
			_sobor_roundel(width * 0.5, _g + 12.35, 0.5, 0.06)


## A point on the current front: u along it, y absolute, v out of its line.
func _sobor_at(u: float, y: float, v: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


## The west front (2024 photo straight on, 2025 photo close): pylons with paired Corinthian columns,
## the recessed door between small columns under a flat entablature, the broad granite steps, the
## portal arch with its roundel, two tall arched windows, and the big zakomara gable with its
## stepped rings, blind arcade and roundel.
func _sobor_west_front(width: float) -> void:
	var c := width * 0.5
	var deep := 1.25        # the pylons' and entablature's depth out of the wall
	var recess := 2.4       # half width of the door recess
	var sill := _g + 1.2    # the door's threshold, the top of the steps
	var beam := _g + 3.9    # the entablature over the door
	var deck := _g + 4.7    # its top, where the column pairs stand
	for s: float in [-1.0, 1.0]:
		var u0 := 0.0 if s < 0.0 else c + recess
		var u1 := c - recess if s < 0.0 else width
		_kbox(u0, u1, 0.0, deep, _g - 0.85, _g + SOBOR_PLINTH, SOBOR_BASE)
		_kbox(u0, u1, 0.0, deep, _g + SOBOR_PLINTH, beam, SOBOR_WALL)
	_lbox(c, deep * 0.5, c, deep * 0.5, beam, deck, SOBOR_TRIM, M_STONE, SOBOR_CAP)
	kit_face(deep)
	kit_shade(0.05, width - 0.05, beam - 0.02, 0.2, SOBOR_WALL)
	for s: float in [-1.0, 1.0]:
		var mid := c + s * (recess + (c - recess) * 0.5)
		_kbox(mid - 0.55, mid + 0.55, deep, deep + 0.04, _g + SOBOR_PLINTH + 0.3, beam - 0.45, SOBOR_WALL.darkened(0.08))

	# The broad granite flight (Street View h000, h030): the whole frontispiece wide before the
	# pylons, 2.5 m out past them, and on into the door recess.
	_kbox(c - recess + 0.02, c + recess - 0.02, 0.0, deep, _g - 0.25, sill - 0.01, SOBOR_STEP)
	for tread in 7:
		var top := _g + 0.17 * (tread + 1)
		var out := deep + 2.5 * (7 - tread) / 7.0
		_kbox(0.05, width - 0.05, deep - 0.02, out, _g - 0.25, top, SOBOR_STEP)

	# The door and its two small columns a side, on the wall at the back of the recess.
	kit_face(0.0)
	kit_door(c, sill, 2.55, 1.05, SOBOR_TRIM, SOBOR_DOOR)
	for s: float in [-1.0, 1.0]:
		_kbox(c + s * 0.52 - 0.05, c + s * 0.52 + 0.05, 0.05, 0.09, sill + 1.2, sill + 1.75, SOBOR_GOLD, M_GOLD)
		_kbox(c + s * 0.52 - 0.2, c + s * 0.52 + 0.2, 0.05, 0.09, sill + 1.53, sill + 1.61, SOBOR_GOLD, M_GOLD)
		for k in 2:
			kit_column(c + s * (1.5 + 0.48 * k), 0.4, sill, beam, SOBOR_TRIM, 0.13, Order.CORINTHIAN)

	# The portal arch over the entablature, and the window pair above it on a capped sill band.
	_sobor_arch(c, deck, Vector2(2.5, 2.4), Vector2(2.15, 2.05), 0.05, SOBOR_TRIM)
	_sobor_arch(c, deck, Vector2(2.15, 2.05), Vector2.ZERO, 0.02, SOBOR_WALL.darkened(0.06))
	_sobor_roundel(c, deck + 0.95, 0.55, 0.06)
	kit_ledge(c - recess, c + recess, _g + 7.0, 0.22, SOBOR_TRIM, 0.28, SOBOR_CAP)
	for s: float in [-1.0, 1.0]:
		kit_tenement_window(c + s * 1.12, _g + 7.3, 2.55, 0.66, SOBOR_FRAME, SOBOR_TRIM, Head.ARCH,
				SOBOR_GLASS, Bars.GRID)
	kit_column(c, 0.2, _g + 7.22, _g + 10.35, SOBOR_TRIM, 0.15, Order.CORINTHIAN)

	# The paired columns on the pylons, each pair under its own forward break of the entablature.
	for s: float in [-1.0, 1.0]:
		var mid := c + s * (recess + (c - recess) * 0.5)
		for k: float in [-0.55, 0.55]:
			kit_column(mid + k, 0.62, deck, _g + 10.5, SOBOR_TRIM, 0.33, Order.CORINTHIAN)
		_kbox(mid - 1.15, mid + 1.15, -0.02, 1.1, _g + 10.5, _g + 11.15, SOBOR_TRIM)
		_kbox(mid - 1.18, mid + 1.18, -0.02, 1.15, _g + 11.15, _g + 11.22, SOBOR_CAP)
	kit_ledge(0.0, width, _g + 10.85, 0.3, SOBOR_TRIM, 0.45, SOBOR_CAP)

	# The zakomara (2024 and 2025 photos): inside the barrel's own rim a band of nine blind arches,
	# then two stepped half rings, and the big roundel in its own ring.
	var spring := _g + SOBOR_EAVE
	var half := 5.2
	var rise := 5.5
	for k in 9:
		var mid := PI * (k + 0.5) / 9.0
		var spread := PI / 9.0 * 0.36
		var p0 := Vector2(c + cos(mid - spread) * half * 0.79, spring + sin(mid - spread) * rise * 0.79)
		var p1 := Vector2(c + cos(mid + spread) * half * 0.79, spring + sin(mid + spread) * rise * 0.79)
		var p2 := Vector2(c + cos(mid + spread) * half * 0.86, spring + sin(mid + spread) * rise * 0.86)
		var p3 := Vector2(c + cos(mid - spread) * half * 0.86, spring + sin(mid - spread) * rise * 0.86)
		var tip := Vector2(c + cos(mid) * half * 0.905, spring + sin(mid) * rise * 0.905)
		var shade := SOBOR_WALL.darkened(0.16)
		_ktri(p0.x, p0.y, p1.x, p1.y, p2.x, p2.y, 0.07, shade)
		_ktri(p0.x, p0.y, p2.x, p2.y, p3.x, p3.y, 0.07, shade)
		_ktri(p3.x, p3.y, p2.x, p2.y, tip.x, tip.y, 0.07, shade)
	_sobor_arch(c, spring, Vector2(half * 0.775, rise * 0.775), Vector2(half * 0.775 - 0.35, rise * 0.775 - 0.35),
			0.08, SOBOR_TRIM, 10)
	_sobor_arch(c, spring, Vector2(half * 0.775 - 0.7, rise * 0.775 - 0.7),
			Vector2(half * 0.775 - 1.05, rise * 0.775 - 1.05), 0.13, SOBOR_TRIM, 10)
	var at := _w(c, 0.0)
	var n := Vector3(_b.x, 0.0, _b.y)
	var centre := Vector3(at.x, spring + 2.2, at.y)
	_disc(centre + n * 0.17, n, 1.35, 12, SOBOR_TRIM)
	_disc(centre + n * 0.21, n, 1.17, 12, SOBOR_WALL.darkened(0.08))
	_disc(centre + n * 0.25, n, 1.0, 12, SOBOR_TRIM)
	_disc(centre + n * 0.29, n, 0.62, 10, SOBOR_WALL)


## A west side bay under a belfry (2024 photo, Street View at the porch): a granite plinth, one
## tall arched window between pilasters, a capped cornice level with the pylons' capitals, and a
## small zakomara with its roundel on the tower base above. `kiot` (plan point, or INF) is where the
## small chapel porch stands before it.
func _sobor_side_bay(width: float, kiot: Vector2) -> void:
	var c := width * 0.5
	kit_ledge(0.0, width, _g + SOBOR_PLINTH, 0.22, SOBOR_BASE.lightened(0.08), 0.1)
	for u: float in [0.4, width - 0.4]:
		kit_pilaster(u, _g + SOBOR_PLINTH + 0.22, _g + 10.0, SOBOR_TRIM, 0.62, 0.16)
	# The window's sill at 4.5 m (the 2024 photo): above the ground floor, so public_dark leaves
	# it dark at night as the night photo shows.
	kit_tenement_window(c, _g + 4.5, 2.7, 0.6, SOBOR_FRAME, SOBOR_TRIM, Head.ARCH, SOBOR_GLASS, Bars.GRID)
	kit_shade(0.05, width - 0.05, _g + 9.98, 0.16, SOBOR_WALL)
	kit_ledge(0.0, width, _g + 10.0, 0.3, SOBOR_TRIM, 0.32, SOBOR_CAP)
	_sobor_arch(c, _g + 10.37, Vector2(2.55, 2.45), Vector2(2.3, 2.2), 0.05, SOBOR_TRIM)
	_sobor_roundel(c, _g + 11.5, 0.5, 0.06)
	if kiot == Vector2.INF:
		return
	# The small chapel porch (Street View at the porch, the night photo): a pale granite foot, an
	# arched opening between two columns in front and a second on the side toward the steps, a
	# half-round gable with its roundel under the dark curved hood, a gilt cross.
	var u := _local(kiot).x
	var deep := 1.9
	_kbox(u - 1.45, u + 1.45, 0.0, deep, _g - 0.3, _g + 0.55, SOBOR_GRANITE)
	_kbox(u - 1.45, u + 1.45, 0.0, deep, _g + 0.55, _g + 3.1, SOBOR_WALL)
	kit_face(deep)
	kit_gateway(u, _g + 0.55, 1.55, 0.72, SOBOR_TRIM)
	for s: float in [-1.0, 1.0]:
		kit_column(u + s * 1.12, deep + 0.16, _g + 0.55, _g + 2.85, SOBOR_TRIM, 0.13)
	kit_face(0.0)
	_sobor_vault(_w(u, deep + 0.12), -_b, deep + 0.12, 1.55, 3.1, 1.3)
	_sobor_roundel(u, _g + 3.65, 0.36, deep + 0.17)
	_sobor_cross(_w(u, deep * 0.5), 4.3, 0.7)
	# The side opening, on the porch's side nearer the west arm.
	var mid := _w(u, deep * 0.5)
	var side := -1.0 if _w(u - 1.45, deep * 0.5).distance_to(SOBOR_ORIGIN) < _w(u + 1.45, deep * 0.5).distance_to(SOBOR_ORIGIN) else 1.0
	var a := _w(u + side * 1.45, 0.0)
	var b := _w(u + side * 1.45, deep)
	kit_front_out(a, b, (_w(u + side * 1.45, deep * 0.5) - mid).normalized())
	kit_night("public_dark")
	kit_gateway(deep * 0.5, _g + 0.55, 1.3, 0.45, SOBOR_TRIM)


## One tall arched register around the middle drum, four bays on each corner drum. The west
## pair are belfries: their arches are open onto the bells (dark, 2025 photo).
func _sobor_drum_register(at: Vector2, radius: float, central: bool, belfry := false) -> void:
	var ring := _circle(at, radius, 8)
	var radial := (at - SOBOR_ORIGIN).normalized()
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		if not central and absf(out.dot(radial)) < 0.73:
			continue
		var width := kit_front_out(a, b, out)
		kit_night("public_dark")
		var bays := kit_rhythm(0.0, width, [-1, 2, -1])
		if central:
			kit_tenement_window(bays[0], _g + 19.9, 4.08, 0.92, SOBOR_FRAME, SOBOR_TRIM, Head.ARCH, SOBOR_GLASS)
			_sobor_frieze(width)
		else:
			kit_tenement_window(bays[0], _g + 16.1, 3.54, 0.55, SOBOR_FRAME,
					SOBOR_TRIM, Head.ARCH, KIT_SHADE if belfry else SOBOR_GLASS, Bars.MULLION)


## The kokoshnik crown under the central onion (2025 photo, 3D Tiles h225): two pointed arches
## to each of the eight drum faces, standing 0.35 m proud of a dark recess so they read in relief.
func _sobor_frieze(width: float) -> void:
	_kquad(0.03, width - 0.03, _g + 25.3, _g + 26.83, 0.04, SOBOR_RECESS)
	for k in 2:
		_sobor_kokoshnik(width * k * 0.5 + 0.08, width * (k + 1) * 0.5 - 0.08, _g + 25.35, _g + 26.0, _g + 26.9, 0.35)
	kit_shade(0.05, width - 0.05, _g + 27.02, 0.18, SOBOR_WALL)


## One pointed kokoshnik from u0 to u1 on the current front: an upright foot to ys, a peak at yp
## (absolute), its front `depth` out of the wall with sides and sloped tops back to the wall.
func _sobor_kokoshnik(u0: float, u1: float, y0: float, ys: float, yp: float, depth: float) -> void:
	var um := (u0 + u1) * 0.5
	_ktri(u0, y0, u1, y0, u1, ys, depth, SOBOR_TRIM)
	_ktri(u0, y0, u1, ys, u0, ys, depth, SOBOR_TRIM)
	_ktri(u0, ys, u1, ys, um, yp, depth, SOBOR_TRIM)
	var along := Vector3(_a.x, 0.0, _a.y)
	var back := 0.04
	var shade := SOBOR_TRIM.darkened(0.12)
	_quad(_sobor_at(u0, y0, back), _sobor_at(u0, y0, depth), _sobor_at(u0, ys, depth), _sobor_at(u0, ys, back), -along, shade)
	_quad(_sobor_at(u1, y0, depth), _sobor_at(u1, y0, back), _sobor_at(u1, ys, back), _sobor_at(u1, ys, depth), along, shade)
	var left := (along * -(yp - ys) + Vector3.UP * (um - u0)).normalized()
	var right := (along * (yp - ys) + Vector3.UP * (u1 - um)).normalized()
	_quad(_sobor_at(u0, ys, back), _sobor_at(u0, ys, depth), _sobor_at(um, yp, depth), _sobor_at(um, yp, back), left, SOBOR_TRIM)
	_quad(_sobor_at(um, yp, back), _sobor_at(um, yp, depth), _sobor_at(u1, ys, depth), _sobor_at(u1, ys, back), right, SOBOR_TRIM)


# --- Dworzec Wileński (docs/landmarks/specs/galeria_wilenska.md) ----------------------------

const WILENSKA_ORIGIN := Vector2(801.0, -2283.0)
const WILENSKA_AXIS := Vector2(0.8192, -0.5736)
# Limestone, blue-green office glass and the roof colours from the top and face references.
const WILENSKA_WALL := Color("#cbbfae")
const WILENSKA_CREAM := Color("#e6d9bd")
const WILENSKA_WHITE := Color("#eef0f1")
const WILENSKA_OFFICE := Color("#465e65")
const WILENSKA_DECK := Color("#c6cbd0")
const WILENSKA_OFFICE_ROOF := Color("#878b91")
const WILENSKA_SHED := Color("#53575e")
const WILENSKA_ROOFLIGHT := Color("#4d6d8c")
const WILENSKA_RED := Color("#c3203a")
const WILENSKA_BLUE := Color("#1f3f9e")
const WILENSKA_NIGHT_LINE := Color("#dfe9f2")
const WILENSKA_FRAME := Color("#edf1ee")
const WILENSKA_GLASS := Color("#395b63")
const WILENSKA_INK := Color("#314249")
const WILENSKA_RETURN := Color("#a3a5a6")
const WILENSKA_RAIL_WORD := "DWORZEC WILEŃSKI"  # Vilnius Station
const WILENSKA_HYPER_WORD := "MEGASAM"  # the hypermarket: Praga's old word for a very big self-service shop
const WILENSKA_MALL_TOP := 15.7
const WILENSKA_WING_TOP := 22.6


func _build_galeria_wilenska(site: Dictionary) -> void:
	kit_front(WILENSKA_ORIGIN, WILENSKA_ORIGIN + WILENSKA_AXIS)
	# Keep the connected roof elevations on one datum, but sink the shell feet below the
	# lower ground along Solidarności and the service streets.
	_g = map.terrain_height(WILENSKA_ORIGIN.x, WILENSKA_ORIGIN.y)
	var foot := _ground_under(site["zone"][0]) - 0.8
	_mode = M_STONE
	_wilenska_mall(foot)
	kit_front(WILENSKA_ORIGIN, WILENSKA_ORIGIN + WILENSKA_AXIS)
	_wilenska_west_ranges(foot)
	kit_front(WILENSKA_ORIGIN, WILENSKA_ORIGIN + WILENSKA_AXIS)
	_wilenska_atrium(foot)
	kit_front(WILENSKA_ORIGIN, WILENSKA_ORIGIN + WILENSKA_AXIS)
	_wilenska_rail_shed(foot)


## The low retail deck and the exposed parking gallery along Białostocka.
func _wilenska_mall(foot: float) -> void:
	var outline := _lpoly([[111.0, -15.4], [231.4, -15.0], [231.0, 116.7],
			[223.0, 116.7], [223.0, 119.0], [111.0, 118.8]])
	var base := _lpoly([[111.0, -15.4], [231.4, -15.0], [231.0, 109.7],
			[145.0, 109.7], [145.0, 118.8], [111.0, 118.8]])
	var parking_soffit := _g + 6.3
	var deck := _g + WILENSKA_MALL_TOP
	_prism(base, foot, parking_soffit, WILENSKA_WALL.darkened(0.13), Color.TRANSPARENT)
	_prism(outline, parking_soffit, deck + 0.7, WILENSKA_WALL, Color.TRANSPARENT)
	_cap(outline, deck, WILENSKA_DECK)
	_wilenska_parapet(outline, deck, 0.7)
	var overhang := _lpoly([[145.0, 109.7], [231.0, 109.7], [231.0, 116.7],
			[223.0, 116.7], [223.0, 119.0], [145.0, 118.8]])
	_soffit(overhang, parking_soffit, WILENSKA_WALL.darkened(0.20))
	_collide(base)
	for i in 12:
		var pier := _rect(146.5 + 7.45 * i, 117.3 if i < 11 else 115.9, 0.55, 0.65)
		_prism(pier, foot, parking_soffit, WILENSKA_WALL.lightened(0.07), Color.TRANSPARENT)
		_collide(pier)
	_prism(_lpoly([[147.0, 101.0], [230.7, 101.0], [230.5, 116.4],
			[222.6, 116.4], [222.6, 118.3], [147.0, 118.3]]), deck, _g + 18.9,
			WILENSKA_WALL, WILENSKA_DECK.darkened(0.06))
	# The membrane's welded seams, then the white air handlers standing on it.
	for v: float in [21.5, 63.0]:
		_wilenska_seam(112.0, v, 230.4, v, deck)
	for u: float in [140.0, 170.0, 200.0]:
		_wilenska_seam(u, -14.6, u, 100.6, deck)
	_lbox(218.0, 91.0, 6.2, 5.0, deck, deck + 2.1, WILENSKA_OFFICE_ROOF, M_STONE, WILENSKA_SHED)
	for unit: Array in [[130, 20, 2.4], [151, 11, 2.2], [175, 27, 2.6], [194, 34, 2.2],
			[182, 67, 2.4], [160, 76, 2.2], [136, 88, 2.6], [206, 78, 2.2], [122, 48, 2.0], [214, 8, 2.4]]:
		_wilenska_unit(unit[0], unit[1], unit[2], 1.3, deck, 1.9)
	# Smoke hatches: a grey frame under a darker leaf, in the real roof's rows of eight.
	for i in 9:
		for j in 8:
			var u := 117.5 + 13.0 * i
			var v := -7.2 + 14.1 * j
			if (i in [2, 5] and j in [1, 6]) or (i == 7 and j == 7):
				continue
			_lbox(u, v, 1.05, 0.8, deck, deck + 0.5, WILENSKA_DECK.darkened(0.12), M_STONE,
					WILENSKA_OFFICE_ROOF.darkened(0.12))
	_wilenska_mall_fronts(outline, base)


## A parapet's inner face, so a roof edge reads as a rim and not as a cut slab.
func _wilenska_parapet(ring: PackedVector2Array, deck: float, height: float) -> void:
	var inner := PackedVector2Array()
	for grown in Geometry2D.offset_polygon(ring, -0.35):
		if grown.size() > inner.size():
			inner = grown
	if inner.size() < 3:
		return
	for i in inner.size():
		var a := inner[i]
		var b := inner[(i + 1) % inner.size()]
		_wall(a, b, deck, deck + height, -_out(inner, a, b), WILENSKA_DECK.darkened(0.10))
	_cap_holes(ring, [inner], deck + height, WILENSKA_FRAME.darkened(0.06))


## One weld of the roof membrane, a flat darker strip.
func _wilenska_seam(u0: float, v0: float, u1: float, v1: float, y: float) -> void:
	var half := 0.16
	var along_u := absf(u1 - u0) > absf(v1 - v0)
	var strip := _rect((u0 + u1) * 0.5, (v0 + v1) * 0.5,
			absf(u1 - u0) * 0.5 if along_u else half, half if along_u else absf(v1 - v0) * 0.5)
	# The two directions lie a hand's breadth apart in height, so crossing welds don't flicker.
	_cap_piece(strip, y + (0.05 if along_u else 0.10), WILENSKA_DECK.darkened(0.24))


## A white air handler on a dark skid, its fan side darker.
func _wilenska_unit(u: float, v: float, half_u: float, half_v: float, y: float, height: float) -> void:
	_lbox(u, v, half_u + 0.25, half_v + 0.2, y, y + 0.35, WILENSKA_SHED, M_STONE, WILENSKA_SHED)
	_lbox(u, v, half_u, half_v, y + 0.35, y + height, WILENSKA_FRAME.darkened(0.08), M_STONE, WILENSKA_FRAME)
	_lbox(u - half_u * 0.4, v, 0.55, 0.55, y + height, y + height + 0.3, WILENSKA_SHED, M_STONE,
			WILENSKA_OFFICE_ROOF)


## The Targowa side: the white rounded corner under its overhanging roof, the dark glass wing along
## Solidarności, the limestone front with the doors, and the taller cream return to Białostocka.
func _wilenska_west_ranges(foot: float) -> void:
	_wilenska_corner(foot)
	kit_front(WILENSKA_ORIGIN, WILENSKA_ORIGIN + WILENSKA_AXIS)
	_wilenska_glass_wing(foot)
	kit_front(WILENSKA_ORIGIN, WILENSKA_ORIGIN + WILENSKA_AXIS)
	_wilenska_targowa(foot)
	kit_front(WILENSKA_ORIGIN, WILENSKA_ORIGIN + WILENSKA_AXIS)
	var wing := _lpoly([[62.1, 35.6], [69.8, 29.0], [111.0, 29.0], [111.0, 118.8],
			[91.6, 118.8], [91.4, 115.3], [62.2, 118.4]])
	var top := _g + WILENSKA_WING_TOP
	for i in wing.size():
		var a := wing[i]
		var b := wing[(i + 1) % wing.size()]
		_wall(a, b, foot, top + 0.7, _out(wing, a, b), WILENSKA_RETURN if i in [3, 4, 5] else WILENSKA_CREAM)
	_cap(wing, top, WILENSKA_DECK.darkened(0.05))
	_wilenska_parapet(wing, top, 0.7)
	_collide(wing)
	for ridge: Array in [[76.0, 57.0, 90.0, 57.0], [95.0, 74.0, 104.0, 74.0], [74.0, 96.0, 92.0, 96.0]]:
		kit_rooflight(PackedVector2Array([_w(ridge[0], ridge[1]), _w(ridge[2], ridge[3])]), top + 0.6,
				4.2, 2.0, 2.2, WILENSKA_ROOFLIGHT, WILENSKA_FRAME)
		_lbox((ridge[0] + ridge[2]) * 0.5, ridge[1], (ridge[2] - ridge[0]) * 0.5 + 0.1, 4.3, top, top + 0.58,
				WILENSKA_FRAME.darkened(0.12), M_STONE, WILENSKA_SHED)
	for unit: Array in [[98, 40, 2.2], [80, 40, 1.8], [71, 72, 2.0], [102, 90, 2.4], [70, 110, 2.0], [98, 106, 2.0]]:
		_wilenska_unit(unit[0], unit[1], unit[2], 1.4, top, 2.3)
	_wilenska_seam(63.0, 47.0, 110.4, 47.0, top)
	_wilenska_seam(63.0, 84.0, 110.4, 84.0, top)
	_wilenska_office_return(wing)


## The corner's plan from the door on Targowa round the nose and along Solidarności (u, v), the
## straight facet that carries the signs last but one.
const WILENSKA_NOSE := [[3.4, 4.8], [1.5, 4.3], [0.7, 2.6], [0.9, 0.6], [1.9, -1.2], [3.7, -2.8],
		[6.3, -4.6], [9.2, -6.4], [20.8, -9.9], [24.0, -10.2]]
## Facets the window ribbons wrap; the sign facet has five single windows a storey instead.
const WILENSKA_NOSE_RIBBONS := 7
const WILENSKA_WHITE_TOP := 22.8
const WILENSKA_SLAB := 25.2


## White cladding in four storeys with wrapping ribbons, black glass at the pavement, a recessed glass
## storey on top and the big grey roof slab that comes to a point over the square.
func _wilenska_corner(foot: float) -> void:
	var ring := _lpoly(WILENSKA_NOSE + [[24.0, 4.8]])
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		_wall(a, b, _g + 3.5, _g + WILENSKA_WHITE_TOP, _out(ring, a, b), WILENSKA_WHITE)
	_cap(ring, _g + WILENSKA_WHITE_TOP, WILENSKA_DECK)
	# The shop floor stands 0.6 m back under the cladding.
	var shop := _lpoly([[3.6, 4.6], [2.0, 3.9], [1.4, 2.5], [1.6, 0.9], [2.5, -0.7], [4.2, -2.2],
			[6.7, -4.0], [9.5, -5.7], [20.9, -9.2], [24.0, -9.5], [24.0, 4.6]])
	_prism(shop, foot, _g + 3.5, WILENSKA_INK, Color.TRANSPARENT)
	_soffit(ring, _g + 3.5, WILENSKA_SHED)
	_collide(shop)
	# The glass storey and the roof slab over it, its edge leaning outward like the real one.
	var attic := _lpoly([[4.4, 4.2], [2.6, 3.4], [2.3, 2.0], [3.0, 0.2], [4.8, -1.6], [7.3, -3.5],
			[10.0, -5.2], [15.5, -7.4], [21.5, -8.6], [30.0, -9.2], [47.2, -8.0], [47.2, 4.2]])
	_prism(attic, _g + WILENSKA_WHITE_TOP - 0.2, _g + WILENSKA_SLAB, WILENSKA_OFFICE, Color.TRANSPARENT)
	var slab_pts := [[3.3, 5.0], [0.3, 3.6], [-0.1, 1.8], [0.6, -0.8], [2.6, -2.9], [4.9, -4.6], [9.7, -7.7],
			[15.3, -9.9], [22.0, -11.0], [29.8, -11.3], [48.7, -9.6], [49.2, 5.0]]
	var under: Array = []
	for q: Array in slab_pts:
		under.append([lerpf(q[0], 25.0, 0.028), lerpf(q[1], -1.0, 0.10)])
	var slab := _lpoly(slab_pts)
	_soffit(_lpoly(under), _g + WILENSKA_SLAB, WILENSKA_SHED)
	_frustum(_lpoly(under), _g + WILENSKA_SLAB, slab, _g + WILENSKA_SLAB + 1.1, WILENSKA_SHED.lightened(0.10))
	_prism(slab, _g + WILENSKA_SLAB + 1.1, _g + WILENSKA_SLAB + 1.5, WILENSKA_FRAME.darkened(0.22), WILENSKA_DECK)
	# The plant yard at the slab's back end.
	var roof := _g + WILENSKA_SLAB + 1.5
	_lbox(39.5, -3.0, 6.8, 4.6, roof, roof + 0.4, WILENSKA_SHED, M_STONE, WILENSKA_SHED)
	_lbox(40.5, -4.0, 3.0, 2.4, roof + 0.4, roof + 3.1, WILENSKA_FRAME.darkened(0.10), M_STONE, WILENSKA_OFFICE_ROOF)
	for unit: Array in [[35.2, -4.6, 1.2], [35.4, 0.0, 1.4], [44.6, -0.4, 1.3], [26.0, -5.6, 1.7]]:
		_wilenska_unit(unit[0], unit[1], unit[2], 1.0, roof + (0.4 if unit[0] > 33.0 else 0.0), 1.9)
	_lbox(18.0, -5.2, 4.6, 0.35, roof, roof + 0.8, WILENSKA_OFFICE_ROOF, M_STONE, WILENSKA_DECK.darkened(0.1))

	for i in WILENSKA_NOSE.size() - 1:
		var a := ring[i]
		var b := ring[i + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("retail_podium", WILENSKA_WHITE_TOP)
		if i < WILENSKA_NOSE_RIBBONS:
			for row: Array in [[9.3, 2.3], [14.0, 1.9], [18.0, 1.7]]:
				kit_ribbon(0.0, width, _g + float(row[0]), row[1], 1.05, WILENSKA_INK, WILENSKA_GLASS)
		elif i == WILENSKA_NOSE_RIBBONS:
			_wilenska_corner_signs(width)
		# Hairline joints between the cladding cassettes, and the four white light lines of the night.
		for y: float in [5.4, 8.4, 13.2, 17.2, 21.2]:
			_kquad(0.0, width, _g + y, _g + y + 0.05, 0.04, WILENSKA_WHITE.darkened(0.16))
		for y: float in [3.62, 13.78, 17.78, 22.55]:
			kit_edge_line(Vector2(0.0, _g + y), Vector2(width, _g + y), WILENSKA_NIGHT_LINE, 0.17)
	for i in shop.size() - 1:
		var width := kit_front_out(shop[i], shop[i + 1], _out(shop, shop[i], shop[i + 1]))
		if width > 1.0:
			kit_night("retail_podium")
			kit_shop_band(0.05, width - 0.05, _g + 0.15, _g + 3.0, 1.9, WILENSKA_GLASS)
	for i in attic.size() - 1:
		var width := kit_front_out(attic[i], attic[i + 1], _out(attic, attic[i], attic[i + 1]))
		kit_night("office_rows", WILENSKA_SLAB)
		kit_ribbon(0.0, width, _g + WILENSKA_WHITE_TOP + 0.35, 1.9, 1.7, WILENSKA_INK, WILENSKA_GLASS.lightened(0.06))


## The straight facet: five windows a storey, the blue hypermarket word and the red mall sign.
## Seen from the street the nose is the right-hand end (u = width), so the windows sit against it.
func _wilenska_corner_signs(width: float) -> void:
	var near := width - 6.9
	for row: Array in [[9.3, 2.3], [14.0, 1.9], [18.0, 1.7]]:
		for k in 5:
			var u := near + 0.6 + 1.25 * k
			_kquad(u - 0.45, u + 0.45, _g + float(row[0]), _g + float(row[0]) + float(row[1]), 0.045,
					WILENSKA_GLASS.darkened(0.25), _lit(u, _g + float(row[0]), 1.2))
	kit_letters(WILENSKA_HYPER_WORD, width * 0.5, _g + 12.05, 1.55, WILENSKA_BLUE, M_LAMP, true)
	_kquad(width * 0.5 - 5.0, width * 0.5 - 3.2, _g + 5.6, _g + 7.9, 0.05, WILENSKA_RED, M_LAMP)
	kit_letters("PRASKI", width * 0.5 + 0.9, _g + 6.85, 1.15, WILENSKA_RED, M_LAMP)
	kit_letters("PASAŻ", width * 0.5 + 0.9, _g + 5.45, 1.15, WILENSKA_RED, M_LAMP)


## Five floors of blue-green glass along Solidarności, standing out over the pavement on round piers.
func _wilenska_glass_wing(foot: float) -> void:
	var ring := _lpoly([[24.0, -12.2], [72.0, -12.6], [69.8, -7.4], [69.8, 5.0], [24.0, 5.0]])
	var base := _lpoly([[24.0, -8.8], [70.3, -8.8], [69.8, -7.4], [69.8, 5.0], [24.0, 5.0]])
	var top := _g + 22.6
	_prism(base, foot, _g + 4.3, WILENSKA_INK, Color.TRANSPARENT)
	_collide(base)
	_soffit(ring, _g + 4.3, WILENSKA_SHED)
	_prism(ring, _g + 4.3, top, WILENSKA_OFFICE, WILENSKA_DECK)
	for u: float in [27.0, 35.4, 43.8, 52.2, 60.6, 68.4]:
		var pier := _circle(_w(u, -11.4), 0.42, 8)
		_prism(pier, foot, _g + 4.3, WILENSKA_WALL.lightened(0.10), Color.TRANSPARENT)
		_collide(pier)
	for u: float in [52.5, 60.5]:
		_wilenska_seam(u, -12.0, u, 4.6, top)
	_wilenska_unit(66.0, 1.0, 1.6, 1.1, top, 1.8)
	var width := kit_front_out(ring[0], ring[1], _out(ring, ring[0], ring[1]))
	kit_night("office_rows", 22.6)
	var field := WILENSKA_OFFICE.darkened(0.30)
	_kquad(0.0, width, _g + 4.35, top - 0.05, 0.03, field)
	for row in 5:
		var y := _g + 5.0 + 3.52 * row
		var bays := 24
		var bay := width / bays
		for k in bays:
			# Lighter open blinds here and there, as the photos show; the third floor is almost all light.
			var pale := (k * 7 + row * 5) % 11 == 0 or (row == 2 and k % 9 != 4)
			_kquad(bay * k + 0.05, bay * (k + 1) - 0.05, y, y + 2.15, 0.055,
					WILENSKA_GLASS.lightened(0.22) if pale else WILENSKA_GLASS.darkened(0.12), _lit(bay * (k + 0.5), y, bay))
		_kquad(0.0, width, y + 2.75, y + 2.87, 0.06, WILENSKA_OFFICE.lightened(0.10))
	for y: float in [4.55, 8.35, 11.87, 15.39, 18.91, 22.35]:
		kit_edge_line(Vector2(0.0, _g + y), Vector2(width, _g + y), WILENSKA_NIGHT_LINE, 0.15)
	# The glass turns the corner to the white part.
	width = kit_front_out(ring[4], ring[0], _out(ring, ring[4], ring[0]))
	for row in 5:
		var y := _g + 5.0 + 3.52 * row
		_kquad(0.1, 2.0, y, y + 2.15, 0.055, WILENSKA_GLASS, _lit(1.0, y, 1.9))
	width = kit_front_out(base[0], base[1], _out(base, base[0], base[1]))
	kit_night("retail_podium")
	for group: float in kit_rhythm(1.0, width - 1.0, [1, 1, 1, 1, 1]):
		kit_shop_band(group - 4.0, group + 4.0, _g + 0.1, _g + 3.5, 2.0, WILENSKA_GLASS)


## The front on the square: limestone with the deep doorway, the mall signs and the red shop panels,
## a white storey of small windows, and the glass top floor under its own overhanging roof round a court.
func _wilenska_targowa(foot: float) -> void:
	var stone := _lpoly([[3.4, 5.0], [24.0, 5.0], [69.8, 5.0], [62.3, 35.6], [62.2, 42.0], [6.3, 38.4], [3.9, 24.6]])
	var door := _lpoly([[3.4, 5.0], [24.0, 5.0], [69.8, 5.0], [62.3, 35.6], [62.2, 42.0], [6.3, 38.4],
			[4.9, 23.4], [9.4, 22.9], [8.6, 6.4], [3.5, 6.4]])
	var sill := _g + 12.4
	_prism(door, foot, _g + 5.0, WILENSKA_CREAM.darkened(0.06), Color.TRANSPARENT)
	_prism(stone, _g + 5.0, sill, WILENSKA_CREAM, Color.TRANSPARENT)
	_soffit(_lpoly([[3.4, 6.4], [8.6, 6.4], [9.4, 22.9], [4.0, 23.4]]), _g + 5.0, WILENSKA_SHED)
	_collide(door)
	var column := _circle(_w(4.9, 14.6), 0.75, 10)
	_prism(column, foot, _g + 5.0, WILENSKA_DECK, Color.TRANSPARENT)
	_collide(column)
	var well := _rect(31.8, 12.8, 7.1, 7.1)
	_cap_holes(stone, [well], sill, WILENSKA_DECK)
	var white := _lpoly([[3.8, 5.1], [69.6, 5.1], [63.0, 35.4], [6.9, 34.4]])
	for i in white.size():
		var a := white[i]
		var b := white[(i + 1) % white.size()]
		_wall(a, b, sill, _g + 16.7, _out(white, a, b), WILENSKA_WHITE)
	_cap_holes(white, [well], _g + 16.7, WILENSKA_DECK)
	var attic := _lpoly([[6.0, 5.2], [69.0, 5.2], [62.6, 33.2], [8.4, 32.2]])
	_prism(attic, _g + 16.7, _g + 20.5, WILENSKA_WHITE, Color.TRANSPARENT)
	var slab := _lpoly([[3.8, 5.05], [69.7, 5.05], [63.4, 35.0], [6.2, 34.0]])
	var under := _lpoly([[4.6, 5.05], [69.6, 5.05], [63.2, 34.2], [7.0, 33.2]])
	# Only the overhang's own strip: a whole underside would close the court below.
	for i in under.size():
		var next := (i + 1) % under.size()
		_soffit(PackedVector2Array([under[i], under[next], attic[next], attic[i]]), _g + 20.5, WILENSKA_SHED)
	_frustum(under, _g + 20.5, slab, _g + 21.2, WILENSKA_SHED.lightened(0.10))
	for i in slab.size():
		_wall(slab[i], slab[(i + 1) % slab.size()], _g + 21.2, _g + 21.6,
				_out(slab, slab[i], slab[(i + 1) % slab.size()]), WILENSKA_FRAME.darkened(0.22))
	var roof := _g + 21.6
	_cap_holes(slab, [well], roof, WILENSKA_DECK)
	_cap(well, _g + 11.8, WILENSKA_SHED.darkened(0.25))
	for i in well.size():
		var a := well[i]
		var b := well[(i + 1) % well.size()]
		var inward := -_out(well, a, b)
		_wall(a, b, _g + 11.8, roof, inward, WILENSKA_CREAM)
		var span := kit_front_out(a, b, inward)
		kit_night("office_rows")
		kit_panes(_spread(1.6, span - 1.6, 5), [_g + 13.3, _g + 17.4], 1.25, 1.9, WILENSKA_GLASS)
	kit_front(WILENSKA_ORIGIN, WILENSKA_ORIGIN + WILENSKA_AXIS)
	kit_rooflight(PackedVector2Array([_w(48.6, 12.4), _w(63.2, 12.4)]), roof + 1.5, 5.6, 2.3, 2.1,
			WILENSKA_ROOFLIGHT, WILENSKA_FRAME)
	_lbox(55.9, 12.4, 7.4, 5.7, roof, roof + 1.48, WILENSKA_FRAME.darkened(0.12), M_STONE, WILENSKA_SHED)
	for unit: Array in [[17.0, 13.5, 1.5], [13.5, 29.0, 1.6], [24.0, 26.0, 2.4], [45.5, 27.5, 2.4], [35.0, 30.6, 1.5], [64.0, 24.0, 1.8]]:
		_wilenska_unit(unit[0], unit[1], unit[2], 1.1, roof, 1.8)
	_wilenska_seam(8.0, 23.4, 63.0, 23.4, roof)

	var width := kit_front_out(attic[3], attic[0], _out(attic, attic[3], attic[0]))
	kit_night("office_rows", 21.6)
	kit_ribbon(0.3, width - 0.3, _g + 17.4, 2.3, 2.2, WILENSKA_FRAME, WILENSKA_GLASS)
	width = kit_front_out(white[3], white[0], _out(white, white[3], white[0]))
	kit_panes(_spread(1.6, width - 1.6, 14), [_g + 13.5], 1.15, 2.0, WILENSKA_GLASS)
	kit_edge_line(Vector2(0.1, _g + 16.45), Vector2(width - 0.1, _g + 16.45), WILENSKA_NIGHT_LINE, 0.15)
	width = kit_front_out(white[2], white[3], _out(white, white[2], white[3]))
	kit_panes(_spread(2.0, width - 2.0, 24), [_g + 13.5], 1.15, 2.0, WILENSKA_GLASS)

	# Doors end of the limestone: signs over the canopy. Far end: four red panels and a shop window.
	width = kit_front_out(stone[6], stone[0], _out(stone, stone[6], stone[0]))
	kit_night("retail_podium", 12.4)
	_kquad(width * 0.5 - 7.6, width * 0.5 - 5.2, _g + 9.0, _g + 11.6, 0.05, WILENSKA_RED, M_LAMP)
	kit_face(0.03)
	kit_letters("PRASKI", width * 0.5 + 0.2, _g + 10.4, 1.4, WILENSKA_RED, M_LAMP)
	kit_letters("PASAŻ", width * 0.5 - 0.5, _g + 8.45, 1.4, WILENSKA_RED, M_LAMP)
	kit_letters(WILENSKA_HYPER_WORD, width * 0.5, _g + 6.25, 1.6, WILENSKA_BLUE, M_LAMP, true)
	kit_face(0.0)
	_kbox(0.4, width - 0.4, 0.0, 3.2, _g + 5.0, _g + 5.45, WILENSKA_SHED.lightened(0.15))
	width = kit_front_out(stone[5], stone[6], _out(stone, stone[5], stone[6]))
	kit_night("retail_podium", 12.4)
	for k in 4:
		var u := width * 0.5 + (k - 1.5) * 3.1
		_kquad(u - 1.3, u + 1.3, _g + 7.6, _g + 11.0, 0.05, WILENSKA_RED, M_LAMP)
		kit_face(0.08)
		kit_letters(["MODA", "BUTY", "KINO", "DOM"][k], u, _g + 9.0, 0.66, WILENSKA_WHITE, M_LAMP)
		kit_face(0.0)
	kit_shop_band(width * 0.5 - 3.4, width * 0.5 + 3.4, _g + 0.2, _g + 3.4, 1.7, WILENSKA_GLASS)
	width = kit_front_out(door[7], door[8], _out(door, door[7], door[8]))
	kit_night("retail_podium")
	kit_lobby(0.4, width - 0.4, 4.20, Color("#c5ad8f"), true)
	kit_face(0.135)
	kit_lesenes(0.45, width - 0.45, _g + 0.1, _g + 4.30, 6, WILENSKA_FRAME.darkened(0.20), 0.12)
	kit_face(0.0)


## The atrium's round glass roof in its pit, and the slanted clock tower over the station door.
func _wilenska_atrium(foot: float) -> void:
	var hall := _lpoly([[69.8, 4.7], [72.4, 4.7], [95.5, -6.8], [92.0, -15.6], [111.0, -15.4],
			[111.0, 29.0], [69.8, 29.0]])
	var base := _lpoly([[69.8, 4.7], [72.4, 4.7], [95.5, -6.8], [92.0, -12.6], [111.0, -12.6],
			[111.0, 29.0], [69.8, 29.0]])
	_prism(base, foot, _g + 6.0, WILENSKA_WALL.darkened(0.30), Color.TRANSPARENT)
	_prism(hall, _g + 6.0, _g + 15.9, WILENSKA_WALL, Color.TRANSPARENT)
	_cap(hall, _g + 15.2, WILENSKA_DECK.darkened(0.08))
	_soffit(hall, _g + 6.0, WILENSKA_WALL.darkened(0.25))
	_collide(base)
	var centre := _w(89.0, 13.0)
	var rim := _circle(centre, 13.0, 24)
	_prism(rim, _g + 15.2, _g + 15.9, WILENSKA_SHED, Color.TRANSPARENT)
	var shoulder := _circle(centre, 8.6, 24)
	var crown := _circle(centre, 1.5, 24)
	_mode = M_GLASS_ROOF + 0.75
	_frustum(rim, _g + 15.9, shoulder, _g + 18.0, WILENSKA_ROOFLIGHT.darkened(0.10))
	_frustum(shoulder, _g + 18.0, crown, _g + 19.2, WILENSKA_ROOFLIGHT)
	_mode = M_STONE
	_prism(crown, _g + 19.1, _g + 19.7, WILENSKA_FRAME, WILENSKA_FRAME)
	_wilenska_unit(104.0, -8.0, 2.4, 1.2, _g + 15.2, 1.9)
	# The posters and the wide glass doors of the shopping side, left of the tower.
	var width := kit_front_out(hall[3], hall[4], _out(hall, hall[3], hall[4]))
	for k in 5:
		var u := 3.0 + 3.1 * k
		_kquad(u - 1.2, u + 1.2, _g + 9.8, _g + 14.6, 0.05, WILENSKA_RED if k in [0, 4] else WILENSKA_INK)
		_kquad(u - 0.7, u + 0.7, _g + 11.0, _g + 13.6, 0.09, WILENSKA_FRAME.darkened(0.08 + 0.1 * (k % 3)))
	width = kit_front_out(base[3], base[4], _out(base, base[3], base[4]))
	kit_night("retail_podium")
	kit_lobby(0.6, width - 0.6, 5.2, Color("#7b8d9c"))
	_wilenska_clock_tower(foot)


## The station's front turns out of the street line: limestone with the clock and the station's name
## over the open doorway, a dark glass slot beside it, and a sloping glazed roof behind a pale rim.
func _wilenska_clock_tower(foot: float) -> void:
	kit_front(WILENSKA_ORIGIN, WILENSKA_ORIGIN + WILENSKA_AXIS)
	var ring := _lpoly([[67.1, -5.7], [90.0, -17.4], [95.5, -6.8], [72.4, 4.7]])
	var low := _g + 23.6
	var high := _g + 26.6
	var tops := [low, high, high, low]
	var soffit := _g + 5.8
	for i in 4:
		var a := ring[i]
		var b := ring[(i + 1) % 4]
		_wall(a, b, soffit, low, _out(ring, a, b), WILENSKA_WALL)
		var out := _out(ring, a, b)
		var ta: float = tops[i]
		var tb: float = tops[(i + 1) % 4]
		var n := Vector3(out.x, 0.0, out.y).normalized()
		if ta > low or tb > low:
			# The two sloping sides are triangles: one of their upper corners stays on the eave.
			var foot_a := Vector3(a.x, low, a.y)
			var foot_b := Vector3(b.x, low, b.y)
			var none := Vector2(-1, -1)
			if ta > low and tb > low:
				_quad(foot_a, foot_b, Vector3(b.x, tb, b.y), Vector3(a.x, ta, a.y), n, WILENSKA_WALL)
			else:
				_tri(foot_a, foot_b, Vector3(b.x, tb, b.y) if tb > low else Vector3(a.x, ta, a.y), n, WILENSKA_WALL,
						none, none, none, -1.0)
	_soffit(ring, soffit, WILENSKA_WALL.darkened(0.28))
	var p: Array[Vector3] = []
	for i in 4:
		p.append(Vector3(ring[i].x, float(tops[i]), ring[i].y))
	var up := (p[1] - p[0]).cross(p[3] - p[0]).normalized()
	if up.y < 0.0:
		up = -up
	_mode = M_GLASS_ROOF + 0.75
	_quad(p[0], p[1], p[2], p[3], up, WILENSKA_ROOFLIGHT.darkened(0.25))
	_mode = M_STONE
	for i in 4:
		_beam(p[i] + up * 0.15, p[(i + 1) % 4] + up * 0.15, 0.7, WILENSKA_FRAME.darkened(0.10), false)
	for k in range(1, 5):
		var t := k / 5.0
		_beam(p[0].lerp(p[1], t) + up * 0.12, p[3].lerp(p[2], t) + up * 0.12, 0.42, WILENSKA_FRAME.darkened(0.08), false)
	for k in range(1, 8):
		var t := k / 8.0
		_beam(p[0].lerp(p[3], t) + up * 0.08, p[1].lerp(p[2], t) + up * 0.08, 0.14, WILENSKA_FRAME.darkened(0.12), false)

	# Seen from the street the glass wing is at the right-hand end: `at` measures from there.
	var width := kit_front_out(ring[0], ring[1], _out(ring, ring[0], ring[1]))
	var at := func(s: float) -> float: return width - s
	var slot0 := minf(at.call(18.2), at.call(25.4))
	kit_night("office_rows", 24.0)
	kit_curtain(slot0, slot0 + 7.2, _g + 6.4, _g + 23.0, 1.8, 3.3, WILENSKA_GLASS, WILENSKA_OFFICE.darkened(0.25),
			WILENSKA_FRAME.darkened(0.45))
	for y: float in [9.0, 12.2, 15.4, 18.6, 21.8]:
		_kquad(minf(at.call(5.0), at.call(18.0)), maxf(at.call(5.0), at.call(18.0)), _g + y, _g + y + 0.06, 0.04,
				WILENSKA_WALL.darkened(0.14))
	var sign_u: float = at.call(11.9)
	kit_letters("DWORZEC", sign_u, _g + 7.95, 1.05, WILENSKA_INK, M_STONE)
	kit_letters("WILEŃSKI", sign_u, _g + 6.45, 1.05, WILENSKA_INK, M_STONE)
	_wilenska_clock(at.call(14.6), _g + 19.6, 1.35)
	for s: float in [6.6, 12.2, 17.8, 24.6]:
		var pier := _rect(at.call(s), -0.8, 0.5, 0.5)
		_prism(pier, foot, soffit, WILENSKA_WALL.lightened(0.11), Color.TRANSPARENT)
		_collide(pier)
	# The glass doors stand back in the shade of the tower.
	kit_front(WILENSKA_ORIGIN, WILENSKA_ORIGIN + WILENSKA_AXIS)
	var inner := _lpoly([[70.6, -2.4], [92.4, -13.2], [94.6, -7.2], [72.4, 4.2]])
	_prism(inner, foot, soffit, WILENSKA_WALL.darkened(0.35), Color.TRANSPARENT)
	_collide(inner)
	width = kit_front_out(inner[0], inner[1], _out(inner, inner[0], inner[1]))
	kit_night("retail_podium")
	kit_lobby(0.5, width - 0.5, 4.9, Color("#7b8d9c"))
	kit_face(0.135)
	kit_lesenes(0.55, width - 0.55, _g + 0.15, _g + 4.9, 9, WILENSKA_FRAME.darkened(0.24), 0.13)
	kit_face(0.0)


## The station clock: a white dial in a dark rim, hands at ten past ten.
func _wilenska_clock(u: float, y: float, radius: float) -> void:
	var keep := _mode
	var normal := Vector3(_b.x, 0.0, _b.y)
	for disc: Array in [[radius, 0.10, WILENSKA_INK, M_STONE], [radius * 0.86, 0.13, Color("#f4f3ec"), M_LAMP]]:
		_mode = disc[3]
		for i in 16:
			var a0 := TAU * i / 16.0
			var a1 := TAU * (i + 1) / 16.0
			var pts: Array[Vector3] = []
			for q: Vector2 in [Vector2.ZERO, Vector2(cos(a0), sin(a0)) * disc[0], Vector2(cos(a1), sin(a1)) * disc[0]]:
				var at := _w(u + q.x, disc[1])
				pts.append(Vector3(at.x, y + q.y, at.y))
			var none := Vector2(-1, -1)
			_tri(pts[0], pts[1], pts[2], normal, disc[2], none, none, none, -1.0)
	_mode = keep
	for hand: Array in [[deg_to_rad(150.0), radius * 0.48], [deg_to_rad(30.0), radius * 0.72]]:
		var dir := Vector2(cos(hand[0]), sin(hand[0]))
		var tip := _w(u + dir.x * float(hand[1]), 0.17)
		var mid := _w(u, 0.17)
		_beam(Vector3(mid.x, y, mid.y), Vector3(tip.x, y + dir.y * float(hand[1]), tip.y), 0.10, WILENSKA_INK, false)


## Open platforms beneath the railway hall's shallow steel barrel roof.
func _wilenska_rail_shed(foot: float) -> void:
	const START := 231.2
	const END := 318.5
	const SIDE := -14.9
	const WIDTH := 40.8
	const SEGMENTS := 10
	var eave := _g + 13.8
	var rise := 2.5
	var opening := _g + 7.8
	var width := WIDTH / float(SEGMENTS)
	var along := Vector3(_a.x, 0.0, _a.y)
	var across := Vector3(_b.x, 0.0, _b.y)
	var start := Vector3(_o.x, 0.0, _o.y) + along * START
	var end := start + along * (END - START)
	for i in SEGMENTS:
		var v0 := SIDE + width * i
		var v1 := v0 + width
		var y0 := eave + rise * sin(PI * float(i) / SEGMENTS)
		var y1 := eave + rise * sin(PI * float(i + 1) / SEGMENTS)
		var a := start + across * v0 + Vector3.UP * y0
		var b := end + across * v0 + Vector3.UP * y0
		var c := end + across * v1 + Vector3.UP * y1
		var d := start + across * v1 + Vector3.UP * y1
		_quad(a, b, c, d, (c - a).cross(b - a).normalized(), WILENSKA_SHED)
		# The portal's dark end closes the barrel above the pale beam.
		_quad(end + across * v0 + Vector3.UP * (opening + 1.7),
				end + across * v1 + Vector3.UP * (opening + 1.7), c, b, along, WILENSKA_SHED.darkened(0.18))
	_soffit(_lrect(Rect2(START, SIDE, END - START, WIDTH)), eave - 0.10, WILENSKA_SHED.darkened(0.25))
	var pale := Color("#d6d6d2")
	var pier_top := _g + 5.1
	_lbox(END - 0.55, SIDE + WIDTH * 0.5, 0.55, WIDTH * 0.5 - 0.3,
			opening, opening + 1.7, pale, M_STONE, pale)
	for side: float in [SIDE + 0.85, SIDE + WIDTH - 0.85]:
		_lbox((START + END) * 0.5, side, (END - START) * 0.5 - 0.18, 0.85,
				pier_top, eave, pale.darkened(0.08), M_STONE, WILENSKA_SHED)
		for i in 9:
			var pier := _rect(START + 4.1 + i * 9.02, side, 0.62, 0.78)
			_prism(pier, foot, pier_top, pale, Color.TRANSPARENT)
			_collide(pier)
		var end_pier := _rect(END - 1.20, side, 1.18, 0.84)
		_prism(end_pier, foot, pier_top, pale, Color.TRANSPARENT)
		_collide(end_pier)
	for u: float in [235.8, 241.5]:
		for v: float in [1.3, 8.6]:
			var rise_at := rise * sin(PI * (v - SIDE) / WIDTH)
			_lbox(u, v, 1.25, 0.95, eave + rise_at - 0.3, eave + rise_at + 0.28,
					WILENSKA_SHED, M_STONE, WILENSKA_DECK.darkened(0.18))
	var portal_start := _w(END, SIDE + 0.3)
	var portal_end := _w(END, SIDE + WIDTH - 0.3)
	var portal_width := kit_front_out(portal_start, portal_end, _a)
	_kquad(4.0, portal_width - 4.0, opening + 0.18, opening + 1.52, 0.035, WILENSKA_INK)
	_wilenska_fascia_text(WILENSKA_RAIL_WORD, portal_width * 0.5, opening + 1.42, 0.125,
			Color("#e0e6eb"))


## Pale retail wall above the Solidarności shop strip, with quiet loading slots around the back.
func _wilenska_mall_fronts(outline: PackedVector2Array, base: PackedVector2Array) -> void:
	var width := kit_front_out(outline[0], outline[1], _out(outline, outline[0], outline[1]))
	var groups := kit_rhythm(2.0, width - 2.0, [-1, 2, 2, 2, 2, -1, 3])
	var unit := (width - 4.0) / 13.0
	for i in groups.size():
		var half_run := unit * (1.5 if i == 4 else 1.0) - 0.4
		kit_night("industrial")
		kit_shop_band(groups[i] - half_run, groups[i] + half_run, _g - 0.6, _g + 3.75,
				unit * 0.5, WILENSKA_GLASS)
		kit_night("office_rows")
		kit_ribbon(groups[i] - half_run, groups[i] + half_run, _g + 4.20, 1.38,
				unit * 0.5, WILENSKA_FRAME, WILENSKA_OFFICE)
	kit_shade(0.5, width - 0.5, _g + 6.18, 0.28, WILENSKA_INK)

	# The south wall stands behind the existing piers. The two groups split at the blind stair bay.
	width = kit_front_out(base[2], base[3], _out(base, base[2], base[3]))
	kit_night("industrial")
	var parking := kit_rhythm(1.2, width - 1.2, [2, 2, 2, 2, 2, -1, 2, 2, 2, 2, 2, 2])
	for u: float in parking:
		kit_curtain(u - 2.78, u + 2.78, _g + 0.35, _g + 5.85, 5.56, 2.75,
				WILENSKA_INK, WILENSKA_INK.darkened(0.24), WILENSKA_FRAME.darkened(0.28))
	kit_shade(0.3, width - 0.3, _g + 6.18, 0.28, WILENSKA_INK)

	width = kit_front_out(outline[4], outline[5], _out(outline, outline[4], outline[5]))
	kit_night("office_rows")
	for u: float in kit_rhythm(2.0, width - 2.0, [3, -0.6, 3]):
		kit_ribbon(u - 15.0, u + 15.0, _g + 13.1, 1.24, 3.0, WILENSKA_FRAME, WILENSKA_GLASS)
	kit_lesenes(55.0, 55.0, _g + 6.3, _g + 15.55, 1, WILENSKA_INK.lightened(0.28), 2.3)

	width = kit_front_out(outline[1], outline[2], _out(outline, outline[1], outline[2]))
	kit_night("public_dark")
	kit_panes(_spread(3.0, width - 36.0, 8), [_g + 3.0, _g + 5.6], 3.3, 1.5, WILENSKA_INK, 0.05, false)


## The cream return: two rows of short window groups over a blank service wall, small square windows
## towards the atrium.
func _wilenska_office_return(wing: PackedVector2Array) -> void:
	var width := kit_front_out(wing[6], wing[0], _out(wing, wing[6], wing[0]))
	kit_night("office_rows")
	for u: float in kit_rhythm(2.0, width - 2.0, [1, 1, 1, -1.3, 1, 1, 1, -0.8]):
		for y: float in [14.6, 18.7]:
			kit_ribbon(u - 3.4, u + 3.4, _g + y, 1.55, 1.36, WILENSKA_FRAME, WILENSKA_GLASS)
	width = kit_front_out(wing[1], wing[2], _out(wing, wing[1], wing[2]))
	kit_night("office_rows")
	kit_panes(_spread(1.8, width - 1.8, 15), [_g + 16.6, _g + 19.7], 1.0, 1.5, WILENSKA_GLASS)
	for edge: int in [3, 5]:
		width = kit_front_out(wing[edge], wing[edge + 1], _out(wing, wing[edge], wing[edge + 1]))
		kit_night("office_rows")
		for y: float in [15.6, 19.2]:
			kit_ribbon(0.8, width - 0.8, _g + y, 1.2, 3.1, WILENSKA_FRAME, WILENSKA_GLASS)


## Merge adjacent font pixels into rectangles so signs stay on the same city mesh as the fascia.
func _wilenska_fascia_text(word: String, centre: float, top: float, pixel: float, colour: Color) -> void:
	var width := PixelFont.width(word)
	var ink := PackedByteArray()
	ink.resize(width * PixelFont.ROWS)
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void: ink[row * width + x] = 1)
	var left := centre - width * pixel * 0.5
	for row in PixelFont.ROWS:
		for x in width:
			if ink[row * width + x] == 0:
				continue
			var end := x + 1
			while end < width and ink[row * width + end] != 0:
				end += 1
			var bottom := row + 1
			while bottom < PixelFont.ROWS and _wilenska_ink_run(ink, bottom * width + x, bottom * width + end):
				bottom += 1
			for y in range(row, bottom):
				for col in range(x, end):
					ink[y * width + col] = 0
			_kquad(left + x * pixel, left + end * pixel, top - bottom * pixel, top - row * pixel,
					0.068, colour, M_LAMP)


func _wilenska_ink_run(ink: PackedByteArray, start: int, end: int) -> bool:
	for i in range(start, end):
		if ink[i] == 0:
			return false
	return true
# --- Koneser, the historic works (docs/landmarks/specs/koneser_works.md) ----------------------

enum KoneserBuilding { REKTYFIKACJA, DYREKCJA, SKARBOWY, FILTRACJA, STARY, WARSZTAT, NOWY }

# Interior points of the seven outlines in the north-east graft, in KoneserBuilding order.
const KONESER_ANCHORS := [
	Vector2(1494, -2387), Vector2(1346, -2291), Vector2(1391, -2308), Vector2(1458, -2317),
	Vector2(1441, -2384), Vector2(1317, -2434), Vector2(1471, -2443),
]
const KONESER_ORIGIN := Vector2(1400, -2350)
const KONESER_AXIS := Vector2(0.9686, -0.2486)
const KONESER_CROSS := Vector2(0.2486, 0.9686)
const KONESER_BRICK := Color("#a45b44")
const KONESER_ARCH_BRICK := Color("#ba775c")
const KONESER_STONE := Color("#c9aa91")
const KONESER_FRAME := Color("#3b3937")
const KONESER_GLASS := Color("#526976")
const KONESER_AMBER := Color("#edaa63")
const KONESER_SHOP := Color("#dfbc8b")
const KONESER_ZINC := Color("#65747c")
const KONESER_SLATE := Color("#56616b")
const KONESER_FLAT := Color("#484e53")


## Separate replacement rings drop the original LoD2 runs and OSM shells. On the old map
## the works lie beyond the north-east edge and the first probe has no outline.
func _find_koneser_works() -> void:
	var outlines: Array[PackedVector2Array] = []
	for at: Vector2 in KONESER_ANCHORS:
		var outline := _outline_at(at)
		if outline.is_empty():
			return
		outlines.append(outline)
	_add_site("koneser_works", outlines)


func _build_koneser_works(site: Dictionary) -> void:
	var outlines: Array[PackedVector2Array] = site["zone"]
	_mode = M_STONE
	_koneser_rektyfikacja(outlines[KoneserBuilding.REKTYFIKACJA])
	_koneser_gate(outlines[KoneserBuilding.DYREKCJA])
	_koneser_street(outlines[KoneserBuilding.SKARBOWY], outlines[KoneserBuilding.FILTRACJA])
	_koneser_warehouses(outlines)
	for outline in outlines:
		_collide(outline)


## The pitched roof runs along the current frame's u-axis.
func _koneser_gabled_mass(plan: Rect2, eave: float, ridge: float, roof: Color) -> void:
	_prism(_lrect(plan), _g - 0.85, _g + eave, KONESER_BRICK, Color.TRANSPARENT)
	_gable(plan.position.x, plan.end.x, plan.get_center().y, plan.size.y * 0.5,
			_g + eave, ridge - eave, KONESER_BRICK, roof)


func _koneser_hipped_mass(plan: Rect2, eave: float, ridge: float, roof: Color) -> void:
	_prism(_lrect(plan), _g - 0.85, _g + eave, KONESER_BRICK, Color.TRANSPARENT)
	var centre := plan.get_center()
	_hip(centre.x, centre.y, plan.size.x * 0.5, plan.size.y * 0.5, _g + eave, ridge - eave, roof)


func _koneser_face(ring: PackedVector2Array, edge: int) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	kit_front_out(a, b, _out(ring, a, b))
	kit_night("public_dark")


## The arched brick openings take the dressed kit part. Screened returns keep the bay rhythm
## with bare panes, saving the frames and arch surrounds for the public sides.
func _koneser_bays(rhythm: Array, sills: Array, hw: float, height: float, arched := true) -> void:
	var bays := kit_rhythm(0.48, _front_w - 0.48, rhythm)
	for sill: float in sills:
		if not arched:
			kit_panes(bays, [_g + sill], hw * 2.0, height, KONESER_GLASS)
			continue
		for u: float in bays:
			kit_tenement_window(u, _g + sill, height, hw, KONESER_FRAME, KONESER_ARCH_BRICK,
					Head.ARCH, KONESER_GLASS, Bars.MULLION)


func _koneser_courses(levels: Array, eave: float, plinth := 0.42) -> void:
	_kquad(0.04, _front_w - 0.04, _g + 0.04, _g + plinth, 0.055, KONESER_FRAME.lightened(0.09))
	for level: float in levels:
		_kquad(0.05, _front_w - 0.05, _g + level, _g + level + 0.20, 0.067, KONESER_STONE)
	kit_shade(0.05, _front_w - 0.05, _g + eave - 0.16, 0.18, KONESER_BRICK)
	_kquad(0.04, _front_w - 0.04, _g + eave - 0.16, _g + eave - 0.01, 0.065, KONESER_ARCH_BRICK)


## The tall cross-range sits between the low wings. The chimney has its own foot in the
## narrow service gap east of the boiler hall.
func _koneser_rektyfikacja(outline: PackedVector2Array) -> void:
	_g = _ground_under(outline)
	kit_front(KONESER_ORIGIN, KONESER_ORIGIN + KONESER_AXIS)
	var core_plan := Rect2(87.9, -16.7, 24.0, 12.6)
	var core := _lrect(core_plan)
	# The first wall takes only the low wash. The shared wall builder clips this part out of the
	# mass behind it, leaving the upper brick and the service faces in ordinary stone.
	kit_flood(FLOOD_CREAM)
	_wall(core[3], core[0], _g - 0.85, _g + 4.56, -KONESER_AXIS, KONESER_BRICK)
	_flood = false
	_koneser_gabled_mass(core_plan, 20.2, 22.8, KONESER_ZINC)
	_lbox(99.9, -10.4, 7.5, 1.25, _g + 22.15, _g + 23.45, KONESER_SLATE)
	kit_front(KONESER_ORIGIN, KONESER_ORIGIN + KONESER_CROSS)
	var receiving := _lrect(Rect2(-35.9, -112.0, 19.2, 24.0))
	_prism(receiving, _g - 0.85, _g + 9.5, KONESER_BRICK, Color.TRANSPARENT)
	_frustum(receiving, _g + 9.5, _rect(-26.3, -100.0, 7.5, 0.15), _g + 12.3, KONESER_ZINC, KONESER_ZINC)
	var boiler_plan := Rect2(-4.1, -111.8, 19.1, 23.9)
	var boiler := _lrect(boiler_plan)
	_koneser_gabled_mass(boiler_plan, 9.6, 13.3, KONESER_ZINC.lightened(0.06))
	_koneser_museum_fronts(core, receiving, boiler)

	kit_front(KONESER_ORIGIN, KONESER_ORIGIN + KONESER_AXIS)
	var chimney_at := Vector2(1512.0, -2399.0)
	_g = map.terrain_height(chimney_at.x, chimney_at.y)
	var chimney_local := _local(chimney_at)
	var foot := _rect(chimney_local.x, chimney_local.y, 1.95, 1.95)
	var brick := Color("#814d3e")
	_prism(foot, _g - 0.85, _g + 3.3, brick, brick)
	_collide(foot)
	var base := _circle(chimney_at, 1.51, 8)
	var neck := _circle(chimney_at, 0.98, 8)
	_frustum(base, _g + 3.3, neck, _g + 34.1, brick)
	_frustum(neck, _g + 34.1, _circle(chimney_at, 1.08, 8), _g + 35.0,
			brick.darkened(0.10), brick.darkened(0.55))


func _koneser_museum_fronts(core: PackedVector2Array, receiving: PackedVector2Array,
		boiler: PackedVector2Array) -> void:
	_koneser_face(core, 3)
	_koneser_bays([1, 1], [5.0, 9.45, 14.05], 0.83, 2.65)
	kit_gateway(_front_w * 0.5, _g + 0.28, 2.20, 1.55, KONESER_ARCH_BRICK)
	_koneser_courses([4.36, 13.37], 20.2, 0.08)
	_koneser_face(core, 1)
	_koneser_bays([1, 1], [1.12, 5.0, 9.45, 14.05], 0.77, 2.65, false)
	_koneser_courses([4.36, 13.37], 20.2)
	for edge: int in [0, 2]:
		_koneser_face(core, edge)
		_koneser_bays([1, 1, 1.25, 1, 1], [10.32, 14.57], 0.75, 2.50, false)
		_koneser_courses([14.1], 20.2)

	_koneser_face(receiving, 2)
	_koneser_bays([1, 1, 1.12, 1, 1, 1.15, 1], [0.95, 5.02], 0.60, 2.15)
	_koneser_courses([4.18], 9.5)
	_koneser_face(boiler, 2)
	_koneser_bays([1.15, 1, 1, 1, 1.13], [1.03, 5.06], 0.71, 2.18)
	_koneser_courses([4.18], 9.6)
	for ring: PackedVector2Array in [receiving, boiler]:
		_koneser_face(ring, 0)
		_koneser_bays([1, 1, -0.95, 1, 1], [1.01, 5.1], 0.65, 2.18, false)
		_koneser_courses([4.18], 9.5)
	_koneser_face(receiving, 3)
	_koneser_bays([1, 1, 1.2, 1, 1], [1.03, 5.08], 0.67, 2.15, false)
	_koneser_courses([4.18], 9.5)

	# The tall window and its glazed entrance read as one axis on the southern gable.
	_koneser_face(boiler, 1)
	_koneser_bays([1, 1, -2, 1, 1], [1.03, 5.05], 0.71, 2.14)
	var centre := _front_w * 0.5
	kit_tenement_window(centre, _g + 0.34, 6.25, 1.72, KONESER_FRAME,
			KONESER_ARCH_BRICK, Head.ARCH, KONESER_GLASS, Bars.THIRDS)
	kit_face(0.07)
	kit_lobby(centre - 1.18, centre + 1.18, 2.88, KONESER_AMBER)
	_kquad(centre - 0.045, centre + 0.045, _g + 0.15, _g + 2.83, 0.217, KONESER_FRAME)
	kit_face(0.145)
	kit_shade(centre - 1.45, centre + 1.45, _g + 3.06, 0.15, KONESER_BRICK)
	kit_face(0.0)
	_koneser_courses([], 9.6, 0.08)


func _koneser_gate(outline: PackedVector2Array) -> void:
	_g = _ground_under(outline)
	var lodge_at := Vector2(1365, -2273)
	var range_axis := Vector2(-0.734, -0.679)
	kit_front(lodge_at, lodge_at + range_axis)
	var dyrekcja := Rect2(8.6, -2.8, 41.7, 14.6)
	var range_ring := _lrect(dyrekcja)
	_koneser_hipped_mass(dyrekcja, 10.0, 13.2, KONESER_SLATE)
	_lbox(31.0, 4.5, 12.0, 0.67, _g + 12.75, _g + 13.8, KONESER_ZINC)
	var lodge := Rect2(-4.1, -1.9, 13.0, 9.5)
	var lodge_ring := _lrect(lodge)
	_koneser_gabled_mass(lodge, 7.4, 10.7, KONESER_SLATE)
	# The steep roof behind the lodge's gable and the small corner turret.
	_hip(1.4, 3.1, 2.3, 2.8, _g + 8.9, 5.8, KONESER_SLATE)
	var turret_at := _w(-1.6, -1.55)
	var turret := _circle(turret_at, 1.08, 8)
	_prism(turret, _g - 0.85, _g + 6.4, KONESER_BRICK.darkened(0.08), Color.TRANSPARENT)
	_pyramid(turret, _g + 6.4, _g + 9.8, KONESER_SLATE)
	# A transverse gable above the administrative wing's west entrance.
	kit_front(lodge_at, lodge_at + Vector2(0.679, -0.734))
	_gable(-2.86, 4.5, -15.8, 4.45, _g + 10.0, 3.55, KONESER_BRICK, KONESER_SLATE, false)

	_koneser_gate_fronts(range_ring, lodge_ring)
	kit_front(Vector2(1370.3, -2271.4), Vector2(1370.3, -2271.4) + KONESER_AXIS)
	for u: float in [0.0, 9.4]:
		var pier := _rect(u, 0.0, 0.59, 0.66)
		_prism(pier, _g - 0.85, _g + 3.25, KONESER_BRICK.darkened(0.12), KONESER_SLATE)
		_collide(pier)
		_lbox(u, 0.0, 0.64, 0.71, _g + 2.83, _g + 3.00, KONESER_STONE)
		_lbox(u, 0.0, 0.13, 0.15, _g + 3.22, _g + 5.14, KONESER_FRAME)
		kit_face(0.66)
		_kquad(u - 0.24, u + 0.24, _g + 2.08, _g + 2.52, 0.73, KONESER_FRAME)
		kit_edge_line(Vector2(u - 0.16, _g + 2.30), Vector2(u + 0.16, _g + 2.30),
				KONESER_AMBER, 0.22)
	# The gate is open. Only its overhead ironwork and the lanterns span the entrance.
	for y: float in [3.84, 4.44, 5.07]:
		_lbox(4.7, 0.0, 4.7, 0.105, _g + y, _g + y + 0.10, KONESER_FRAME)
	for u: float in [0.84, 1.71, 2.58, 3.45, 4.32, 5.08, 5.95, 6.82, 7.69, 8.56]:
		_lbox(u, 0.0, 0.039, 0.08, _g + 3.94, _g + 5.07, KONESER_FRAME)


func _koneser_gate_fronts(range_ring: PackedVector2Array, lodge: PackedVector2Array) -> void:
	_koneser_face(range_ring, 0)
	_koneser_bays([1, 1, 1, 1, 1.12, 1, 1, 1, 1.65, 1],
			[1.35, 5.4], 0.64, 2.17)
	_koneser_courses([4.53, 9.03], 10.0)
	_koneser_face(range_ring, 2)
	_koneser_bays([1, 1, 1, 1, 1.15, 1, 1, 1, 1.25, 1], [1.38, 5.55], 0.69, 2.22, false)
	_koneser_courses([4.53], 10.0)
	_koneser_face(range_ring, 1)
	_koneser_bays([1, -0.75, 1, 1], [1.38, 5.55], 0.68, 2.12, false)
	_koneser_courses([4.53], 10.0)
	for edge: int in [0, 2]:
		_koneser_face(lodge, edge)
		_koneser_bays([1, 1, -0.72, 1], [1.32], 0.59, 1.83)
		_koneser_courses([4.7], 7.4)

	_koneser_face(lodge, 3)
	var bays := kit_rhythm(0.65, _front_w - 0.65, [-0.95, 2.1, 1.3])
	var door := bays[0]
	kit_gateway(door, _g + 0.30, 2.92, 1.11, KONESER_STONE, false)
	_ktri(door - 1.41, _g + 3.52, door + 1.41, _g + 3.52, door, _g + 5.24,
			0.03, KONESER_STONE)
	_ktri(door - 1.11, _g + 3.22, door + 1.11, _g + 3.22, door, _g + 4.91,
			0.055, KONESER_FRAME.darkened(0.36))
	_kquad(door - 0.035, door + 0.035, _g + 0.40, _g + 3.19, 0.104, KONESER_FRAME.lightened(0.24))
	kit_casement(bays[1], _g + 1.54, 1.59, 0.37, KONESER_FRAME,
			KONESER_GLASS, Bars.MULLION, true, KONESER_ARCH_BRICK)
	kit_shade(0.06, _front_w - 0.06, _g + 6.03, 0.15, KONESER_BRICK)
	kit_ledge(0.04, _front_w - 0.04, _g + 6.04, 0.23, KONESER_STONE, 0.15)
	_koneser_courses([], 7.4, 0.08)


func _koneser_street(skarbowy: PackedVector2Array, filtracja: PackedVector2Array) -> void:
	kit_front(KONESER_ORIGIN, KONESER_ORIGIN + KONESER_AXIS)
	_g = _ground_under(skarbowy)
	var west_yard := Rect2(-38.5, 19.3, 14.5, 20.8)
	var east_yard := Rect2(-5.0, 19.5, 14.7, 20.6)
	var west_hip := _lrect(west_yard)
	var east_hip := _lrect(east_yard)
	_koneser_hipped_mass(west_yard, 10.7, 14.3, KONESER_ZINC)
	_koneser_hipped_mass(east_yard, 10.7, 14.3, KONESER_ZINC)
	var connector := _lrect(Rect2(-24.0, 19.9, 19.0, 20.25))
	_prism(connector, _g - 0.85, _g + 10.5, KONESER_BRICK, Color("#827d74"))
	var street := _lpoly([[-38.7, 40.15], [15.25, 40.15], [15.02, 58.25], [-38.7, 58.25]])
	_prism(street, _g - 0.85, _g + 16.1, KONESER_BRICK.darkened(0.06), KONESER_FLAT)
	var attic := _ring_out(street, -1.5)
	_prism(attic, _g + 16.1, _g + 19.8, KONESER_FLAT, KONESER_FLAT)
	_koneser_hotel_fronts(street, attic, connector, west_hip, east_hip)

	_g = _ground_under(filtracja)
	var body := _simplify(filtracja, 0.22)
	_prism(body, _g - 0.85, _g + 17.8, KONESER_BRICK.darkened(0.11), Color("#73787a"))
	kit_front(KONESER_ORIGIN, KONESER_ORIGIN + KONESER_AXIS)
	_lbox(43.5, 47.8, 22.7, 5.9, _g + 17.8, _g + 19.6, KONESER_FLAT)
	_koneser_filtracja_fronts(body)


func _koneser_hotel_fronts(street: PackedVector2Array, attic: PackedVector2Array,
		connector: PackedVector2Array, west_hip: PackedVector2Array, east_hip: PackedVector2Array) -> void:
	for shoulder: PackedVector2Array in [west_hip, east_hip]:
		_koneser_face(shoulder, 0)
		_koneser_bays([1, 1.4, 1], [1.0, 5.25], 0.72, 2.30)
		_koneser_courses([4.21, 9.25], 10.7)
	_koneser_face(west_hip, 3)
	_koneser_bays([1, 1, -0.75, 1, 1], [1.0, 5.25], 0.70, 2.15, false)
	_koneser_courses([4.21], 10.7)
	_koneser_face(east_hip, 1)
	_koneser_bays([1, 1, 1, 1], [1.0, 5.25], 0.70, 2.15, false)
	_koneser_courses([4.21], 10.7)
	_koneser_face(connector, 0)
	_koneser_bays([1, 1, 1.4, 1, 1], [1.15, 5.3], 0.64, 2.42, false)
	_koneser_courses([4.21], 10.5)

	_koneser_face(street, 2)
	kit_night("hotel_grid")
	var bays := kit_rhythm(2.1, _front_w - 1.35, [1, 1, 1.07, 1, -0.85, 1, 1, 1, 1.13])
	kit_casements(bays, [_g + 4.85, _g + 8.45, _g + 12.02], 2.34, 0.72,
			KONESER_FRAME, KONESER_GLASS, Bars.NONE, false)
	for u: float in bays:
		if absf(u - _front_w * 0.5) > 4.2:
			kit_shopfront(u, _g + 0.43, _g + 3.39, 1.14, KONESER_FRAME, KONESER_GLASS,
					KONESER_BRICK.darkened(0.12))
	var mid := _front_w * 0.5 - 1.4
	kit_gateway(mid, _g + 0.1, 3.38, 1.60, KONESER_FRAME, false)
	kit_lobby(mid - 1.32, mid + 1.32, 3.04, KONESER_AMBER)
	kit_shade(0.8, _front_w - 0.8, _g + 4.32, 0.17, KONESER_BRICK)
	_koneser_courses([], 16.1, 0.08)
	_koneser_face(street, 3)
	kit_night("hotel_grid")
	kit_casements(kit_rhythm(1.25, _front_w - 1.05, [1, -0.8, 1, 1, 1]),
			[_g + 4.85, _g + 8.45, _g + 12.02], 2.3, 0.64, KONESER_FRAME, KONESER_GLASS,
			Bars.NONE, false)
	_koneser_courses([], 16.1)

	for edge: int in [2, 3]:
		_koneser_face(attic, edge)
		kit_ribbon(0.55, _front_w - 0.55, _g + 16.68, 2.41, 2.17, KONESER_FRAME,
				KONESER_GLASS.darkened(0.23))


func _koneser_filtracja_fronts(body: PackedVector2Array) -> void:
	var street_edge := _edge_facing(body, KONESER_CROSS, 35.0)
	_koneser_face(body, street_edge)
	kit_night("office_rows")
	var bays := kit_rhythm(1.35, _front_w - 1.35,
			[1, 1, 1.1, 1, 1, -0.88, 1, 1, 1, 1.1, 1])
	kit_casements(bays, [_g + 5.1, _g + 8.87, _g + 12.64], 2.74, 0.95,
			KONESER_FRAME, KONESER_GLASS, Bars.NONE, false)
	for u: float in bays:
		kit_shopfront(u, _g + 0.45, _g + 3.53, 1.36, KONESER_FRAME, KONESER_GLASS,
				KONESER_BRICK.darkened(0.16))
	kit_shade(0.7, _front_w - 0.7, _g + 4.42, 0.18, KONESER_BRICK)
	_koneser_courses([4.36], 17.8)

	# The glazed return and the upper back sit next to the newer square buildings.
	_koneser_face(body, _edge_facing(body, KONESER_AXIS, 11.0))
	kit_night("office_rows")
	kit_curtain(1.1, _front_w - 1.1, _g + 4.88, _g + 15.62, 2.7, 3.57,
			KONESER_GLASS.darkened(0.12), KONESER_FLAT, KONESER_FRAME)
	_koneser_courses([4.36], 17.8)
	_koneser_face(body, _edge_facing(body, -KONESER_CROSS, 12.0))
	kit_night("office_rows")
	for y: float in [8.05, 13.85]:
		kit_ribbon(0.65, _front_w - 0.65, _g + y, 1.70, 3.6, KONESER_FRAME,
				KONESER_GLASS.darkened(0.14))


func _koneser_warehouses(outlines: Array[PackedVector2Array]) -> void:
	_g = _ground_under(outlines[KoneserBuilding.STARY])
	kit_front(KONESER_ORIGIN, KONESER_ORIGIN + KONESER_CROSS)
	var old_plan := Rect2(-36.5, -60.2, 28.6, 20.7)
	var old_hall := _lrect(old_plan)
	var old_side := _lrect(Rect2(-36.5, -39.5, 28.6, 5.5))
	_koneser_gabled_mass(old_plan, 8.6, 12.0, KONESER_ZINC)
	_prism(old_side, _g - 0.85, _g + 7.3,
			KONESER_BRICK, KONESER_ZINC.darkened(0.1))
	_koneser_old_store_fronts(old_hall, old_side)

	_g = _ground_under(outlines[KoneserBuilding.WARSZTAT])
	var workshop := Vector2(1317, -2434)
	kit_front(workshop, workshop + Vector2(0.821, -0.571))
	var shop_plan := Rect2(-13.4, -9.85, 26.85, 14.1)
	var shop := _lrect(shop_plan)
	var shop_spur := _lrect(Rect2(-1.5, 4.25, 5.1, 3.1))
	_koneser_gabled_mass(shop_plan, 5.1, 7.2, KONESER_SLATE)
	_prism(shop_spur, _g - 0.85, _g + 4.5, KONESER_BRICK, KONESER_SLATE)
	_koneser_face(shop, 2)
	_koneser_bays([1, 1, -2, 1, 1], [1.0], 0.92, 2.45)
	_koneser_courses([4.42], 5.1)
	_koneser_face(shop_spur, 2)
	kit_gateway(_front_w * 0.5, _g + 0.16, 2.52, 0.92, KONESER_ARCH_BRICK)
	_koneser_courses([], 4.5, 0.08)
	_koneser_face(shop, 0)
	_koneser_bays([1, 1, 1.2, 1, 1], [1.1], 0.84, 2.38, false)
	_koneser_courses([4.42], 5.1)
	for edge: int in [1, 3]:
		_koneser_face(shop, edge)
		_koneser_bays([1, -0.6, 1], [1.04], 0.85, 2.42)
		_koneser_courses([4.42], 5.1)

	_g = _ground_under(outlines[KoneserBuilding.NOWY])
	var warehouse := Vector2(1471, -2446)
	kit_front(warehouse, warehouse + Vector2(0.527, 0.850))
	var newer_plan := Rect2(-21.8, -13.5, 44.6, 21.0)
	var annex_plan := Rect2(-21.8, 7.5, 44.4, 7.5)
	var newer := _lrect(newer_plan)
	var annex := _lrect(annex_plan)
	_koneser_gabled_mass(newer_plan, 10.6, 15.0, KONESER_ZINC)
	_koneser_gabled_mass(annex_plan, 7.6, 9.0, KONESER_ZINC.darkened(0.08))
	_koneser_new_store_fronts(newer, annex)


func _koneser_old_store_fronts(hall: PackedVector2Array, side: PackedVector2Array) -> void:
	_koneser_face(hall, 0)
	var rhythm := [1, 1, 1.12, 1, 1, 1.15]
	_koneser_bays(rhythm, [4.38], 0.92, 2.29)
	var bays := kit_rhythm(0.48, _front_w - 0.48, rhythm)
	for i in bays.size():
		var u: float = bays[i]
		if i == 1 or i == 4:
			kit_gateway(u, _g + 0.10, 2.46, 1.02, KONESER_ARCH_BRICK)
			kit_lobby(u - 0.76, u + 0.76, 2.40, KONESER_SHOP, true)
		else:
			kit_shopfront(u, _g + 0.43, _g + 2.95, 1.06, KONESER_FRAME,
					KONESER_GLASS, KONESER_BRICK)
	_koneser_courses([3.82], 8.6, 0.08)
	for edge: int in [1, 3]:
		_koneser_face(hall, edge)
		_koneser_bays([1, 1.74, 1], [0.91, 4.43], 0.77, 2.16)
		_koneser_courses([3.82], 8.6)
	_koneser_face(side, 2)
	_koneser_bays([1, 1, -0.75, 1, 1, 1], [1.02, 4.25], 0.68, 1.68, false)
	_koneser_courses([3.82], 7.3)


func _koneser_new_store_fronts(hall: PackedVector2Array, annex: PackedVector2Array) -> void:
	_koneser_face(annex, 2)
	var rhythm := [1, 1, 1, 1.25, 1, 1, 1, 1.15]
	_koneser_bays(rhythm, [4.18], 0.79, 1.88)
	var bays := kit_rhythm(0.48, _front_w - 0.48, rhythm)
	for i in bays.size():
		var u: float = bays[i]
		if i == 2 or i == 5:
			kit_gateway(u, _g + 0.12, 2.55, 0.95, KONESER_ARCH_BRICK)
			kit_lobby(u - 0.73, u + 0.73, 2.48, KONESER_SHOP, true)
		else:
			kit_tenement_window(u, _g + 0.52, 1.95, 0.75, KONESER_FRAME,
					KONESER_ARCH_BRICK, Head.ARCH, KONESER_GLASS, Bars.MULLION)
	_koneser_courses([3.76], 7.6, 0.08)
	_koneser_face(hall, 0)
	_koneser_bays([1, 1, 1, 1, -0.76, 1, 1, 1, 1], [1.08, 5.33], 0.73, 2.33, false)
	_koneser_courses([4.33, 9.71], 10.6)
	_koneser_face(hall, 1)
	_koneser_bays([1, 1.6, 1, 1], [1.02, 5.28], 0.84, 2.31)
	_koneser_courses([4.33, 9.71], 10.6)
	_koneser_face(hall, 3)
	_koneser_bays([1, 1.3, -1, 1, 1], [1.05, 5.31], 0.77, 2.32, false)
	_koneser_courses([4.33, 9.71], 10.6)
# --- Bazylika Najświętszego Serca Jezusowego (docs/landmarks/specs/bazylika_nsj.md) -----------

const NSJ_OSM_NAMES := ["Bazylika pw. Najświętszego Serca Jezusowego",
		"Bazylika Najświętszego Serca Jezusowego", "Bazylika Najświętszego Serca Jezusowego w Warszawie"]
const NSJ_ORIGIN := Vector2(2396.8, -2729.7)
const NSJ_AXIS := Vector2(0.904, -0.427)
const NSJ_CHAPEL := Rect2(39.5, -25.6, 16.8, 14.0)
const NSJ_SOUTH_RETURN := Rect2(41.65, 12.4, 17.15, 8.5)
const NSJ_TOWER := Rect2(32.3, 14.6, 9.4, 9.4)
const NSJ_WALL := Color("#d7cbab")
const NSJ_STONE := Color("#a18d70")
const NSJ_COPPER := Color("#91a78d")
const NSJ_DOME := Color("#6c9e95")
const NSJ_PORTICO_ROOF := Color("#545a60")
const NSJ_FRAME := Color("#484a44")
const NSJ_GLASS := Color("#566163")
const NSJ_CLERESTORY := [-0.65, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.65]


## Register only on a map that has the church. The smaller zones cover the chapel and tower
## even if a map gives those their own parts. Each zone masks both OSM and LoD2 by run centre.
func _find_bazylika_nsj() -> void:
	for name: String in NSJ_OSM_NAMES:
		var outline := _landmark_near(name, Vector2(2426.0, -2747.0), 48.0)
		if outline.size() >= 3:
			kit_front(NSJ_ORIGIN, NSJ_ORIGIN + NSJ_AXIS)
			_add_site("bazylika_nsj", [outline, _lrect(NSJ_CHAPEL), _lrect(NSJ_TOWER)])
			return


func _build_bazylika_nsj(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(NSJ_ORIGIN, NSJ_ORIGIN + NSJ_AXIS)
	var nave := _lrect(Rect2(6.5, -8.2, 56.5, 16.4))
	for i in nave.size():
		var a := nave[i]
		var b := nave[(i + 1) % nave.size()]
		if i == 3:
			kit_flood(FLOOD_CREAM)
		_wall(a, b, _g - 0.8, _g + 22.0, _out(nave, a, b), NSJ_WALL)
		_flood = false
	_gable(63.0, 6.5, 0.0, 8.2, _g + 22.0, 4.1, NSJ_WALL, NSJ_COPPER, false)
	_collide(nave)
	_nsj_aisle(-1.0, NSJ_COPPER.darkened(0.18).lerp(Color("#59676b"), 0.45))
	_nsj_aisle(1.0, NSJ_COPPER.darkened(0.09))

	var deck := _lrect(Rect2(0.0, -15.0, 6.9, 30.0))
	kit_flood(FLOOD_CREAM)
	_prism(deck, _g + 11.65, _g + 12.6, NSJ_WALL, NSJ_PORTICO_ROOF)
	_soffit(deck, _g + 11.65, NSJ_WALL.darkened(0.1))
	_flood = false
	for tier in 6:
		var front := -4.8 + 0.64 * tier
		var landing := _lrect(Rect2(front, -14.65, 6.5 - front, 29.3))
		var foot := _g - 0.68 if tier == 0 else _g + 0.58 + (tier - 1) * 0.404
		_prism(landing, foot, _g + 0.6 + tier * 0.404,
				NSJ_STONE, NSJ_STONE.lightened(0.08))
		if tier == 0:
			_collide_span(landing, _g - 0.68, _g + 0.6)
	kit_flood(FLOOD_CREAM)
	_nsj_entry(nave, deck)
	_flood = false
	kit_front(NSJ_ORIGIN, NSJ_ORIGIN + NSJ_AXIS)

	var return_c := NSJ_SOUTH_RETURN.get_center()
	var has_return := Geometry2D.is_point_in_polygon(_wl(return_c), outline)
	if has_return:
		var return_ring := _lrect(NSJ_SOUTH_RETURN)
		_prism(return_ring, _g - 0.7, _g + 12.0, NSJ_WALL, Color.TRANSPARENT)
		_hip(return_c.x, return_c.y, NSJ_SOUTH_RETURN.size.x * 0.5, NSJ_SOUTH_RETURN.size.y * 0.5,
				_g + 12.0, 2.4, NSJ_COPPER)
		_collide(return_ring)
	_nsj_rear_apse(62.7, 0.0, 5.5, 15.8, 21.0)
	for side: float in [-1.0, 1.0]:
		_nsj_rear_apse(58.5, side * 10.7, 3.1, 10.5, 13.0)
	_nsj_chapel()
	_nsj_tower()
	_nsj_aisle_faces(has_return)


## The steps, colonnade and two-level composition on Otwocka.
func _nsj_entry(nave: PackedVector2Array, deck: PackedVector2Array) -> void:
	var west := _out(deck, deck[3], deck[0])
	var width := kit_front_out(deck[3], deck[0], west)
	kit_colonnade(1.45, width - 1.45, 10, -0.62, _g + 2.61, _g + 11.7,
			NSJ_WALL.lightened(0.07), 0.52, Order.CORINTHIAN)
	kit_shade(0.12, width - 0.12, _g + 12.36, 0.19, NSJ_WALL)

	width = kit_front_out(nave[3], nave[0], west)
	kit_night("public_dark")
	kit_pediment(width * 0.5, width * 0.5, _g + 22.0, 4.1, NSJ_WALL.lightened(0.08),
			NSJ_COPPER, 0.15, NSJ_WALL.lerp(NSJ_STONE, 0.28))
	kit_shade(0.2, width - 0.2, _g + 21.95, 0.3, NSJ_WALL)
	kit_shade(0.2, width - 0.2, _g + 12.08, 0.45, NSJ_WALL)
	var upper := kit_rhythm(0.0, width, [-1.4, 1, 1, 1, -1.4])
	kit_shade(upper[0] - 1.13, upper[2] + 1.13, _g + 20.0, 4.7, NSJ_WALL)
	kit_casements(upper, [_g + 15.55], 4.15, 0.89, NSJ_FRAME, NSJ_GLASS, Bars.MULLION)
	var stone := NSJ_WALL.lerp(NSJ_STONE, 0.45)
	kit_face(0.02)
	kit_lesenes(upper[0] + 1.06, upper[2] - 1.06, _g + 15.25, _g + 20.35, 2, stone, 0.45)
	kit_face(0.0)
	for u: float in kit_rhythm(3.0, width - 3.0, [1, 1.35, 1]):
		kit_gateway(u, _g + 2.63, 3.9, 1.04, NSJ_STONE, false)
		_kquad(u - 0.94, u + 0.94, _g + 2.68, _g + 6.45, 0.08, NSJ_FRAME.darkened(0.13))


func _nsj_aisle_faces(has_return: bool) -> void:
	for side: float in [-1.0, 1.0]:
		kit_front(NSJ_ORIGIN, NSJ_ORIGIN + NSJ_AXIS)
		var out := _b * side
		var nave_start := _w(6.5, side * 8.2)
		var nave_end := _w(63.0, side * 8.2)
		var aisle_start := _w(6.7, side * 14.9)
		var aisle_end := _w(58.5, side * 14.9)
		var width := kit_front_out(nave_start, nave_end, out)
		kit_night("public_dark", 22.0)
		kit_shade(0.08, width - 0.08, _g + 21.94, 0.32, NSJ_WALL)
		var rhythm := NSJ_CLERESTORY.duplicate()
		if side < 0:
			rhythm.insert(rhythm.size() - 1, 1)
		for u: float in kit_rhythm(0.7, width - 0.7, rhythm):
			kit_round_window(_w(u, 0.0), _a, _b, _g + 16.23, _g + 19.28, 0.73,
					NSJ_WALL.lightened(0.11), NSJ_GLASS)
			if side > 0:
				_kquad(u - 0.065, u + 0.065, _g + 16.23, _g + 19.78, 0.13, NSJ_FRAME)

		width = kit_front_out(aisle_start, aisle_end, out)
		kit_night("public_dark", 11.8)
		var start := 1.4 if side > 0 else 12.1
		var end := 26.6 if side > 0 else width - 0.9
		var lower := [1, 1, 1, 1] if side > 0 else [1, 1, 1, 1, 1, 1]
		kit_shade(start, end, _g + 11.74, 0.3, NSJ_WALL)
		kit_shade(start, end, _g + 3.48, 0.18, NSJ_WALL)
		kit_lesenes(start, end, _g + 3.52, _g + 11.42, 7, NSJ_WALL.lerp(NSJ_STONE, 0.48), 0.66)
		for u: float in kit_rhythm(start, end, lower):
			_arch_panel(_w(u, 0.0), _a, _b, 0.72, _g + 0.78, _g + 1.94,
					NSJ_FRAME, 0.08, _lit(u, _g + 0.78))

	kit_front(NSJ_ORIGIN, NSJ_ORIGIN + NSJ_AXIS)
	var rear := _lrect(Rect2(6.5, -8.2, 56.5, 16.4))
	var span := kit_front_out(rear[1], rear[2], _a)
	kit_night("public_dark", 26.1)
	kit_panes(kit_rhythm(span * 0.35, span * 0.65, [0.7, 1, 0.7]), [_g + 22.49],
			0.53, 1.06, NSJ_FRAME, 0.07, false)
	if has_return:
		kit_front(NSJ_ORIGIN, NSJ_ORIGIN + NSJ_AXIS)
		var ring := _lrect(NSJ_SOUTH_RETURN)
		span = kit_front_out(ring[2], ring[3], _b)
		kit_night("public_dark", 12.0)
		var bays := kit_rhythm(0.4, span - 0.4, [0.8, 1, 1, 1, 0.9])
		var sash := NSJ_WALL.lightened(0.28)
		kit_casements(bays, [_g + 0.78, _g + 8.64], 1.35, 0.49, sash,
				NSJ_GLASS, Bars.NONE, false)
		kit_casements(bays, [_g + 4.08], 2.2, 0.56, sash, NSJ_GLASS, Bars.NONE, false)


## Lower aisle walls and the single roof plane running up to the clerestory.
func _nsj_aisle(side: float, roof: Color) -> void:
	var outer := 14.9 * side
	var inner := 8.08 * side
	var front := 6.7
	var back := 58.5
	var edge := _lrect(Rect2(front, minf(inner, outer), back - front, absf(outer - inner)))
	var low := _g + 11.8
	var high := _g + 15.7
	_prism(edge, _g - 0.8, low, NSJ_WALL, Color.TRANSPARENT)
	_collide(edge)
	var a := _w(front, outer)
	var b := _w(back, outer)
	var c := _w(back, inner)
	var d := _w(front, inner)
	var pa := Vector3(a.x, low, a.y)
	var pb := Vector3(b.x, low, b.y)
	var pc := Vector3(c.x, high, c.y)
	var pd := Vector3(d.x, high, d.y)
	var norm := (Vector3(_b.x * side, 0.0, _b.y * side) * (high - low)
			+ Vector3.UP * absf(outer - inner)).normalized()
	_quad(pa, pb, pc, pd, norm, roof)
	var along := Vector3(_a.x, 0.0, _a.y)
	_tri(pa, Vector3(d.x, low, d.y), pd, -along, NSJ_WALL, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)
	_tri(pb, Vector3(c.x, low, c.y), pc, along, NSJ_WALL, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)


## The sanctuary tapers to three semicircular volumes beneath the east gable.
func _nsj_rear_apse(u: float, v: float, radius: float, eave: float, peak: float) -> void:
	var ring := PackedVector2Array()
	for i in 9:
		var angle := -PI * 0.5 + i * PI / 8.0
		ring.append(_w(u + cos(angle) * radius, v + sin(angle) * radius))
	_prism(ring, _g - 0.7, _g + eave, NSJ_WALL, Color.TRANSPARENT)
	_collide(ring)
	var c := _w(u, v)
	var apex := Vector3(c.x, _g + peak, c.y)
	for i in 8:
		var a := Vector3(ring[i].x, _g + eave, ring[i].y)
		var b := Vector3(ring[i + 1].x, _g + eave, ring[i + 1].y)
		var normal := (b - a).cross(apex - a).normalized()
		if normal.y < 0.0:
			normal = -normal
		_tri(a, b, apex, normal, NSJ_DOME, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)


func _nsj_chapel() -> void:
	var shoulder := _lrect(NSJ_CHAPEL)
	var shoulder_c := NSJ_CHAPEL.get_center()
	var c := _w(47.9, -19.25)
	_prism(shoulder, _g - 0.7, _g + 15.2, NSJ_WALL, Color.TRANSPARENT)
	_hip(shoulder_c.x, shoulder_c.y, NSJ_CHAPEL.size.x * 0.5, NSJ_CHAPEL.size.y * 0.5,
			_g + 15.2, 1.55, NSJ_COPPER.darkened(0.09))
	_collide(shoulder)
	var drum := _circle(c, 6.1, 16)
	var drum_stone := NSJ_WALL.lightened(0.09).lerp(NSJ_DOME, 0.14)
	_prism(drum, _g + 15.2, _g + 22.3, drum_stone, Color.TRANSPARENT)
	kit_night("public_dark", 22.3)
	for i in range(0, drum.size(), 2):
		var a := drum[i]
		var b := drum[i + 1]
		kit_round_window((a + b) * 0.5, (b - a).normalized(), _out(drum, a, b),
				_g + 17.68, _g + 19.7, 0.56, drum_stone.lightened(0.13), NSJ_GLASS)
	var lower_curve := _circle(c, 5.75, 16)
	var upper_curve := _circle(c, 4.2, 16)
	var neck := _circle(c, 1.55, 16)
	_frustum(drum, _g + 22.3, lower_curve, _g + 24.1, NSJ_DOME)
	_frustum(lower_curve, _g + 24.1, upper_curve, _g + 26.6, NSJ_DOME)
	_frustum(upper_curve, _g + 26.6, neck, _g + 29.0, NSJ_DOME)
	_prism(neck, _g + 29.0, _g + 30.9, NSJ_DOME.darkened(0.18), Color.TRANSPARENT)
	_pyramid(neck, _g + 30.9, _g + 32.0, NSJ_DOME.darkened(0.12))

	var lobe := _circle(_w(47.9, -25.45), 3.7, 12)
	_prism(lobe, _g - 0.7, _g + 12.1, NSJ_WALL, Color.TRANSPARENT)
	_pyramid(lobe, _g + 12.1, _g + 14.8, NSJ_DOME)
	_collide(lobe)


func _nsj_tower() -> void:
	var c := NSJ_TOWER.get_center()
	_prism(_lrect(NSJ_TOWER), _g - 0.7, _g + 12.0, NSJ_WALL, NSJ_STONE)
	_lbox(c.x, c.y, 4.25, 4.25, _g + 12.0, _g + 34.8, NSJ_WALL)
	_lbox(c.x, c.y, 3.95, 3.95, _g + 34.8, _g + 43.0, NSJ_WALL.lightened(0.05))
	_lbox(c.x, c.y, 3.55, 3.55, _g + 43.0, _g + 48.8, NSJ_WALL.lightened(0.08))
	# Four structural piers frame the open belfry.
	for du: float in [-2.35, 2.35]:
		for dv: float in [-2.35, 2.35]:
			_lbox(c.x + du, c.y + dv, 0.9, 0.9, _g + 48.8, _g + 56.2, NSJ_WALL.lightened(0.08))
	_lbox(c.x, c.y, 3.45, 3.45, _g + 56.1, _g + 57.5, NSJ_WALL)
	var cupola := _circle(_wl(c), 2.05, 12)
	var cap := _circle(_wl(c), 0.9, 12)
	_frustum(_rect(c.x, c.y, 3.45, 3.45), _g + 57.5, _rect(c.x, c.y, 1.95, 1.95),
			_g + 59.0, NSJ_DOME, NSJ_DOME)
	_prism(cupola, _g + 59.0, _g + 61.6, NSJ_DOME.lerp(NSJ_WALL, 0.25), Color.TRANSPARENT)
	_frustum(cupola, _g + 61.6, cap, _g + 63.5, NSJ_DOME.darkened(0.21))
	_pyramid(cap, _g + 63.5, _g + 65.0, NSJ_DOME.darkened(0.25))
	var at := _wl(c)
	kit_aviation([Vector3(at.x, _g + 65.21, at.y)], 0.52)
	var base := _lrect(NSJ_TOWER)
	_collide(base)
	_nsj_campanile_faces(base, _rect(c.x, c.y, 4.25, 4.25),
			_rect(c.x, c.y, 3.95, 3.95), _rect(c.x, c.y, 3.55, 3.55),
			_rect(c.x, c.y, 3.25, 3.25), _a, _b)


## The finished tower’s arched stages, clock fields and stone belfry spandrels.
func _nsj_campanile_faces(base: PackedVector2Array, shaft: PackedVector2Array, upper: PackedVector2Array,
		clock: PackedVector2Array, belfry: PackedVector2Array, east: Vector2, street: Vector2) -> void:
	for i in shaft.size():
		var j := (i + 1) % shaft.size()
		var out := _out(shaft, shaft[i], shaft[j])
		var prominent := out.dot(street) > 0.7 or out.dot(east) > 0.7
		var width := kit_front_out(shaft[i], shaft[j], out)
		var mid := kit_rhythm(0.0, width, [-1, 1, -1])[0]
		var rows := [16.4, 26.7] if prominent else [26.7]
		for sill: float in rows:
			_arch_panel(_w(mid, 0.0), _a, _b, 0.99, _g + sill, _g + sill + 3.7,
					NSJ_FRAME, 0.08, M_STONE)
		for band: float in [24.95, 34.54]:
			kit_shade(0.09, width - 0.09, _g + band, 0.32, NSJ_STONE)

		width = kit_front_out(upper[i], upper[j], out)
		_arch_panel(_w(width * 0.5, 0.0), _a, _b, 1.07, _g + 35.68, _g + 41.1,
				NSJ_FRAME, 0.08, M_STONE)
		if prominent:
			kit_shade(0.09, width - 0.09, _g + 42.8, 0.26, NSJ_STONE)
			width = kit_front_out(clock[i], clock[j], out)
			var u := width * 0.5
			var at := _w(u, 0.08)
			var n := Vector3(_b.x, 0.0, _b.y)
			var y := _g + 46.35
			_disc(Vector3(at.x, y, at.y), n, 1.08, 8, Color("#a7b4b1"))
			_kquad(u - 0.045, u + 0.045, y, y + 0.72, 0.13, NSJ_FRAME)
			_kquad(u - 0.46, u, y - 0.045, y + 0.045, 0.13, NSJ_FRAME)

		# Set the frame slightly inboard so the arch has a positive outward local coordinate.
		width = kit_front_out(belfry[i] - out * 0.12, belfry[j] - out * 0.12, out)
		_arch(1.81, width - 1.81, 0.12, _g + 52.8, _g + 56.21, NSJ_WALL.lightened(0.08))

		if out.dot(street) > 0.7:
			width = kit_front_out(base[i], base[j], out)
			kit_gateway(width * 0.5, _g + 0.65, 3.72, 1.06, NSJ_STONE, false)
			kit_pediment(width * 0.5, 1.52, _g + 4.68, 0.66, NSJ_WALL, NSJ_STONE, 0.18)
# --- Ząbkowska, Targowa to Brzeska (docs/landmarks/specs/zabkowska_*.md) ----------------------------

const ZABKOWSKA_ORIGIN := Vector2(943.0, -2023.0)
const ZABKOWSKA_AXIS := Vector2(0.84, -0.5425864)
const ZABKOWSKA_BRICK := Color("#a47b69")
const ZABKOWSKA_SLATE := Color("#555962")
const ZABKOWSKA_ZINC := Color("#8d97a3")

## Interior anchors of the exact mapped ranges we replace, in street order by group.
const ZABKOWSKA_OUTLINES := {
	"zabkowska_north_targowa": [Vector2(995, -2081), Vector2(995, -2105), Vector2(974, -2105),
		Vector2(1012, -2096), Vector2(1006, -2113), Vector2(1015, -2116), Vector2(994, -2121),
		Vector2(1036, -2108), Vector2(1060, -2120)],
	"zabkowska_north_brzeska": [Vector2(1091, -2140), Vector2(1077, -2161), Vector2(1111, -2152),
		Vector2(1095, -2164), Vector2(1110, -2174), Vector2(1085, -2191)],
	"zabkowska_south_targowa": [Vector2(1008, -2050), Vector2(1024, -2060), Vector2(1036, -2054)],
	"zabkowska_south_brzeska": [Vector2(1089, -2099), Vector2(1110, -2080), Vector2(1100, -2062),
		Vector2(1108, -2117), Vector2(1136, -2121), Vector2(1153, -2105)],
}


func _find_zabkowska() -> void:
	kit_front(ZABKOWSKA_ORIGIN, ZABKOWSKA_ORIGIN + ZABKOWSKA_AXIS)
	for key: String in ZABKOWSKA_OUTLINES:
		var outlines: Array[PackedVector2Array] = []
		for anchor: Vector2 in ZABKOWSKA_OUTLINES[key]:
			var ring := _outline_at(anchor)
			if ring.size() < 3 or ring in outlines:
				break
			outlines.append(ring)
		if outlines.size() != ZABKOWSKA_OUTLINES[key].size():
			continue
		var keep: Array[PackedVector2Array] = []
		if key == "zabkowska_north_brzeska":
			# The LoD2 run for no. 11's U-shaped wing is centred in its court.
			outlines.append(_lrect(Rect2(182.0, -42.0, 3.0, 2.0)))
		if key == "zabkowska_south_targowa":
			# The rear U at no. 6 has both its LoD2 centre and its OSM centre in the court.
			outlines.append(_lrect(Rect2(87.0, 25.0, 4.0, 7.0)))
			# No. 4 has a full mapped ring with a separate low court fixture.
			keep.append(_outline_at(Vector2(1011, -2037)))
		_add_site(key, outlines, keep)
		sites[-1]["quiet"] = true


func _build_zabkowska(key: String) -> void:
	kit_front(ZABKOWSKA_ORIGIN, ZABKOWSKA_ORIGIN + ZABKOWSKA_AXIS)
	_mode = M_STONE
	match key:
		"zabkowska_north_targowa":
			_zabkowska_north_targowa()
		"zabkowska_north_brzeska":
			_zabkowska_north_brzeska()
		"zabkowska_south_targowa":
			_zabkowska_south_targowa()
		"zabkowska_south_brzeska":
			_zabkowska_south_brzeska()


func _zabkowska_grade(u: float, v: float) -> void:
	var p := _w(u, v)
	_g = map.terrain_height(p.x, p.y)


## Each range has four corners in street coordinates, first edge along the ridge.
## A short hip fraction draws a long ridge. Flat volumes use a zero rise.
func _zabkowska_range(plan: Array, height: float, rise: float, wall: Color, roof: Color, hip := 0.17) -> void:
	var ring := _lpoly(plan)
	var eave := _g + height
	_prism(ring, _g - 1.1, eave, wall, roof if rise == 0.0 else Color.TRANSPARENT)
	if rise > 0.0:
		var start := ring[0].lerp(ring[3], 0.5)
		var end := ring[1].lerp(ring[2], 0.5)
		var ridge_start := start.lerp(end, hip)
		var ridge_end := end.lerp(start, hip)
		var narrow := (ring[3] - ring[0]).normalized() * 0.10
		var ridge := PackedVector2Array([ridge_start - narrow, ridge_end - narrow,
				ridge_end + narrow, ridge_start + narrow])
		_frustum(ring, eave, ridge, eave + rise, roof, roof.darkened(0.06))
	_collide(ring)


## Roof ring around a light court. Corresponding corners define the four roof ranges.
func _zabkowska_court(outer: Array, inner: Array, height: float, rise: float, wall: Color,
		roof: Color, brick_end := false) -> void:
	var shell := _lpoly(outer)
	var court := _lpoly(inner)
	var eave := _g + height
	var ridge := PackedVector3Array()
	for i in shell.size():
		var p := shell[i].lerp(court[i], 0.5)
		ridge.append(Vector3(p.x, eave + rise, p.y))
	for i in shell.size():
		var j := (i + 1) % shell.size()
		var side_colour := ZABKOWSKA_BRICK if brick_end and i == 1 else wall
		_wall(shell[i], shell[j], _g - 1.1, eave, _out(shell, shell[i], shell[j]), side_colour)
		_wall(court[i], court[j], _g - 1.1, eave, -_out(court, court[i], court[j]),
				ZABKOWSKA_BRICK.lerp(wall, 0.44))
		_zabkowska_pitch(shell[i], shell[j], eave, ridge[i], ridge[j], roof)
		_zabkowska_pitch(court[i], court[j], eave, ridge[i], ridge[j], roof.darkened(0.09))
		_zabkowska_yard(court[i], court[j], -_out(court, court[i], court[j]), height, i == 2)
	_collide(shell)
	_collide(court)


func _zabkowska_pitch(a: Vector2, b: Vector2, eave: float, ridge_a: Vector3, ridge_b: Vector3,
		roof: Color) -> void:
	var p := Vector3(a.x, eave, a.y)
	var q := Vector3(b.x, eave, b.y)
	_zabkowska_roof_triangle(p, q, ridge_b, roof)
	_zabkowska_roof_triangle(p, ridge_b, ridge_a, roof)


func _zabkowska_roof_triangle(a: Vector3, b: Vector3, c: Vector3, roof: Color) -> void:
	var normal := (b - a).cross(c - a).normalized()
	var uv := Vector2(-1, -1)
	_tri(a, b, c, normal if normal.y > 0.0 else -normal, roof, uv, uv, uv, -1.0)


func _zabkowska_north_targowa() -> void:
	var plaster := Color("#bdb6a8")
	var light := Color("#d6c8b8")
	var yard := Color("#866353").lerp(plaster, 0.42)
	_zabkowska_grade(74.0, -10.0)
	# No. 3. Lower street house, narrow side range and a low transverse rear wing.
	_zabkowska_range([[64.2, -11.25], [86.46, -11.9], [84.94, -24.9], [62.7, -24.1]],
			10.9, 2.6, plaster, ZABKOWSKA_SLATE, 0.13)
	_zabkowska_range([[85.0, -24.95], [82.45, -49.5], [88.15, -50.05], [90.65, -25.5]],
			12.8, 2.3, yard, ZABKOWSKA_SLATE, 0.10)
	_zabkowska_range([[59.0, -50.5], [82.26, -51.4], [81.2, -59.25], [58.18, -57.0]],
			7.0, 1.65, yard, ZABKOWSKA_SLATE.lightened(0.14), 0.09)
	kit_chimney(74.0, -18.2, _g + 13.1, 0.90, yard, 0.9)
	kit_chimney(81.8, -18.4, _g + 12.8, 0.87, yard, 0.85)
	_zabkowska_street("3", Vector2(64.2, -11.25), Vector2(86.46, -11.9), Vector2.DOWN, 10.9, plaster)
	_zabkowska_yard(_w(85.0, -24.95), _w(82.45, -49.5), -_a, 12.8, true)
	_zabkowska_yard(_w(59.0, -50.5), _w(82.26, -51.4), _b, 7.0)

	_zabkowska_grade(97.0, -11.0)
	# No. 5. The pale front is deeper than the shallow sheet-metal crown.
	_zabkowska_range([[86.51, -11.91], [109.13, -12.37], [107.36, -28.9], [84.9, -28.32]],
			17.2, 0.0, light, Color("#737e80"))
	var crown := _lpoly([[88.6, -14.4], [106.9, -14.8], [105.9, -24.8], [87.6, -24.35]])
	_prism(crown, _g + 17.2, _g + 18.6, light.darkened(0.16), Color.TRANSPARENT)
	_frustum(crown, _g + 18.6, _ring_out(crown, -1.4), _g + 19.2, Color("#737e80"), Color("#737e80"))
	_zabkowska_range([[102.1, -28.9], [99.65, -51.72], [104.87, -52.45], [107.35, -29.05]],
			13.6, 1.7, yard, ZABKOWSKA_SLATE.lightened(0.18), 0.10)
	_zabkowska_range([[107.42, -28.8], [104.98, -52.57], [111.28, -53.02], [114.18, -27.77]],
			15.8, 1.8, yard, ZABKOWSKA_SLATE, 0.09)
	_zabkowska_range([[82.45, -51.55], [104.84, -52.55], [103.98, -61.39], [81.26, -59.3]],
			7.2, 1.4, yard, ZABKOWSKA_SLATE.lightened(0.15), 0.13)
	_zabkowska_street("5", Vector2(86.51, -11.91), Vector2(109.13, -12.37), Vector2.DOWN, 17.2, light)
	_zabkowska_yard(_w(84.9, -28.32), _w(107.36, -28.9), -_b, 17.2, true)
	_zabkowska_yard(_w(102.1, -28.9), _w(99.65, -51.72), -_a, 13.6)

	_zabkowska_grade(125.0, -11.1)
	_zabkowska_range([[109.23, -12.4], [140.17, -12.18], [139.05, -24.24], [107.84, -25.22]],
			15.8, 2.5, Color("#c4b9a8"), Color("#535660"), 0.12)
	kit_chimney(116.4, -18.55, _g + 17.96, 0.95, yard, 0.91)
	kit_chimney(129.0, -18.35, _g + 17.96, 0.95, yard, 0.91)
	_zabkowska_street("7", Vector2(109.23, -12.4), Vector2(140.17, -12.18),
			Vector2.DOWN, 15.8, Color("#c4b9a8"))
	_zabkowska_yard(_w(107.84, -25.22), _w(139.05, -24.24), -_b, 15.8)
	_zabkowska_grade(147.0, -11.0)
	_zabkowska_range([[140.23, -12.15], [154.05, -11.94], [154.22, -24.05], [139.12, -24.17]],
			9.8, 2.0, Color("#a48a76"), Color("#535660"), 0.21)
	_zabkowska_street("9", Vector2(140.23, -12.15), Vector2(154.05, -11.94),
			Vector2.DOWN, 9.8, Color("#a48a76"))


func _zabkowska_north_brzeska() -> void:
	var eleven := Color("#c6b8a4")
	var thirteen := Color("#b8ac93")
	var yard := Color("#82665b").lerp(eleven, 0.42)
	var grey := Color("#5e626c")
	_zabkowska_grade(185.0, -10.5)
	_zabkowska_range([[170.6, -11.55], [199.78, -11.24], [199.9, -24.28], [170.02, -24.37]],
			9.9, 2.2, eleven, grey, 0.12)
	_zabkowska_range([[170.0, -26.7], [168.61, -42.4], [175.95, -42.42], [176.34, -26.7]],
			11.4, 2.1, yard, grey, 0.13)
	_zabkowska_range([[193.55, -24.4], [193.87, -42.4], [200.03, -42.44], [199.91, -24.39]],
			11.4, 2.1, yard, grey, 0.13)
	_zabkowska_range([[168.61, -42.48], [200.02, -42.51], [200.01, -54.22], [168.53, -54.27]],
			12.0, 2.4, eleven.darkened(0.11), grey.lightened(0.08), 0.15)
	kit_chimney(181.0, -18.1, _g + 11.77, 0.75, yard, 0.95)
	kit_chimney(192.0, -18.1, _g + 11.78, 0.75, yard, 0.90)
	kit_chimney(181.5, -48.1, _g + 14.05, 0.75, yard, 0.94)
	_zabkowska_street("11", Vector2(170.6, -11.55), Vector2(199.78, -11.24),
			Vector2.DOWN, 9.9, eleven)
	_zabkowska_yard(_w(200.02, -42.51), _w(168.61, -42.48), _b, 12.0, true)
	_zabkowska_yard(_w(193.55, -24.4), _w(193.87, -42.4), -_a, 11.4)
	_zabkowska_yard(_w(175.95, -42.42), _w(176.34, -26.7), _a, 11.4)

	_zabkowska_grade(212.0, -9.8)
	_zabkowska_range([[199.87, -11.19], [225.45, -9.81], [225.93, -23.66], [199.97, -25.14]],
			7.3, 2.5, thirteen, Color("#575a62"), 0.16)
	_zabkowska_range([[200.14, -29.42], [200.19, -44.82], [206.95, -44.78], [205.61, -29.34]],
			6.4, 0.95, yard, grey, 0.13)
	_zabkowska_range([[219.66, -23.57], [218.75, -53.85], [226.44, -54.01], [225.98, -23.66]],
			5.5, 0.9, thirteen.darkened(0.12), grey, 0.10)
	_zabkowska_range([[211.48, -54.10], [226.48, -54.12], [226.56, -69.33], [211.05, -68.74]],
			12.7, 2.3, eleven.darkened(0.06), grey, 0.19)
	_zabkowska_range([[200.22, -61.75], [211.35, -62.16], [211.03, -68.76], [200.13, -68.32]],
			12.7, 1.7, eleven.darkened(0.06), grey, 0.18)
	kit_chimney(213.3, -17.3, _g + 9.5, 0.70, yard, 0.89)
	_zabkowska_street("13", Vector2(199.87, -11.19), Vector2(225.45, -9.81),
			Vector2.DOWN, 7.3, thirteen)
	_zabkowska_street("13_corner", Vector2(225.45, -9.81), Vector2(225.93, -23.66),
			Vector2.RIGHT, 7.3, thirteen)
	_zabkowska_street("13_service", Vector2(225.98, -23.66), Vector2(226.44, -54.01),
			Vector2.RIGHT, 5.5, thirteen.darkened(0.12))
	_zabkowska_yard(_w(211.48, -54.10), _w(226.48, -54.12), _b, 12.7)


func _zabkowska_south_targowa() -> void:
	_zabkowska_grade(64.0, 4.8)
	_zabkowska_court([[51.23, 5.2], [77.52, 4.5], [78.26, 38.58], [51.93, 37.01]],
			[[59.5, 19.3], [72.2, 19.6], [72.7, 30.7], [59.8, 30.3]],
			17.3, 2.9, Color("#bdb6a7"), Color("#62636b"))
	kit_chimney(63.3, 12.25, _g + 19.8, 0.88, ZABKOWSKA_BRICK, 0.91)
	kit_chimney(70.9, 12.2, _g + 19.8, 0.88, ZABKOWSKA_BRICK, 0.91)
	kit_chimney(64.2, 34.0, _g + 19.7, 0.90, ZABKOWSKA_BRICK, 0.91)
	_zabkowska_street("4", Vector2(51.23, 5.2), Vector2(77.52, 4.5),
			Vector2.UP, 17.3, Color("#bdb6a7"))

	_zabkowska_grade(89.5, 4.5)
	_zabkowska_court([[77.62, 4.38], [101.7, 4.0], [100.58, 39.23], [78.34, 38.62]],
			[[83.95, 16.9], [94.94, 18.5], [95.4, 32.05], [85.0, 33.1]],
			17.1, 3.1, Color("#bba894"), ZABKOWSKA_ZINC, true)
	kit_chimney(85.9, 10.7, _g + 19.84, 0.84, ZABKOWSKA_BRICK, 0.97)
	kit_chimney(94.0, 11.13, _g + 19.92, 0.85, ZABKOWSKA_BRICK, 0.98)
	kit_chimney(89.6, 35.6, _g + 19.8, 0.95, ZABKOWSKA_BRICK, 0.98)
	_zabkowska_street("6", Vector2(77.62, 4.38), Vector2(101.7, 4.0),
			Vector2.UP, 17.1, Color("#bba894"))


func _zabkowska_south_brzeska() -> void:
	var plaster := Color("#c0b5a4")
	var yard := Color("#906e60")
	var corner := Color("#c8c4b4")
	_zabkowska_grade(158.0, 5.25)
	_zabkowska_range([[143.42, 4.72], [178.55, 6.01], [178.22, 17.61], [142.95, 17.85]],
			15.6, 2.6, plaster, ZABKOWSKA_SLATE, 0.13)
	_zabkowska_range([[178.2, 17.68], [176.49, 59.31], [168.04, 59.24], [171.8, 17.72]],
			12.8, 2.25, yard.lerp(plaster, 0.45), ZABKOWSKA_SLATE, 0.14)
	_zabkowska_range([[141.93, 46.38], [169.11, 46.53], [167.99, 59.21], [141.49, 59.03]],
			8.6, 1.9, yard, ZABKOWSKA_SLATE.darkened(0.14), 0.17)
	kit_chimney(151.0, 11.36, _g + 17.80, 0.83, yard, 1.05)
	kit_chimney(164.0, 11.64, _g + 17.86, 0.89, yard, 0.97)
	kit_chimney(173.8, 37.0, _g + 14.67, 0.82, yard, 0.89)
	_zabkowska_street("12", Vector2(143.42, 4.72), Vector2(178.55, 6.01), Vector2.UP, 15.6, plaster)
	_zabkowska_yard(_w(142.95, 17.85), _w(178.22, 17.61), _b, 15.6)
	_zabkowska_yard(_w(168.04, 59.24), _w(171.8, 17.72), -_a, 12.8, true)
	_zabkowska_yard(_w(141.93, 46.38), _w(169.11, 46.53), -_b, 8.6)

	_zabkowska_grade(188.0, 7.0)
	_zabkowska_range([[178.61, 6.01], [198.82, 6.66], [198.38, 18.61], [178.2, 17.60]],
			4.4, 2.2, Color("#ccc2ae"), Color("#8396aa"), 0.10)
	_zabkowska_street("14", Vector2(178.61, 6.01), Vector2(198.82, 6.66),
			Vector2.UP, 4.4, Color("#ccc2ae"))

	_zabkowska_grade(214.0, 9.8)
	_zabkowska_brzeska_corner(corner)
	kit_chimney(207.3, 16.8, _g + 18.52, 0.88, yard, 0.95)
	kit_chimney(223.4, 38.5, _g + 18.57, 0.90, yard, 1.02)
	_zabkowska_street("29_street", Vector2(198.91, 8.63), Vector2(221.76, 11.64),
			Vector2.UP, 16.2, corner)
	_zabkowska_street("29_bevel", Vector2(224.52, 12.32), Vector2(226.41, 14.15),
			Vector2(1.0, -1.0), 16.2, corner)
	_zabkowska_street("29_return", Vector2(227.07, 16.74), Vector2(232.84, 53.64),
			Vector2.RIGHT, 16.2, corner)
	_zabkowska_yard(_w(219.34, 55.91), _w(214.72, 24.80), -_a, 16.2, true)


## The street and return share a ridge through the chamfered shoulder.
func _zabkowska_brzeska_corner(wall: Color) -> void:
	var roof := ZABKOWSKA_SLATE
	var eave := _g + 16.2
	var ring := _lpoly([[198.91, 8.63], [221.76, 11.64], [224.52, 12.32], [226.41, 14.15],
		[227.07, 16.74], [232.84, 53.64], [219.34, 55.91], [214.72, 24.80], [198.38, 21.85]])
	_prism(ring, _g - 1.1, eave, wall, Color.TRANSPARENT)
	var start := _w(203.1, 15.8)
	var bend := _w(220.1, 18.7)
	var end := _w(225.0, 49.0)
	var ridge_start := Vector3(start.x, eave + 2.8, start.y)
	var ridge_bend := Vector3(bend.x, eave + 2.8, bend.y)
	var ridge_end := Vector3(end.x, eave + 2.8, end.y)
	_zabkowska_pitch(ring[0], ring[1], eave, ridge_start, ridge_bend, roof)
	for i in range(1, 4):
		var a := ring[i]
		var b := ring[i + 1]
		_zabkowska_roof_triangle(Vector3(a.x, eave, a.y), Vector3(b.x, eave, b.y), ridge_bend, roof)
	_zabkowska_pitch(ring[4], ring[5], eave, ridge_bend, ridge_end, roof)
	_zabkowska_pitch(ring[6], ring[7], eave, ridge_end, ridge_bend, roof.darkened(0.07))
	_zabkowska_pitch(ring[7], ring[8], eave, ridge_bend, ridge_start, roof.darkened(0.07))
	_zabkowska_roof_triangle(Vector3(ring[5].x, eave, ring[5].y),
			Vector3(ring[6].x, eave, ring[6].y), ridge_end, roof)
	_zabkowska_roof_triangle(Vector3(ring[8].x, eave, ring[8].y),
			Vector3(ring[0].x, eave, ring[0].y), ridge_start, roof)
	_collide(ring)

const ZABKOWSKA_PALE_FRAME := Color("#ebe6dc")
const ZABKOWSKA_TIMBER := Color("#534841")
const ZABKOWSKA_IRON := Color("#413934")
const ZABKOWSKA_GLASS := Color("#576271")
const ZABKOWSKA_STAIR := Color("#b1a190")
const ZABKOWSKA_DISPLAY := Color("#8f7a64")

## Street elevations, read from Targowa to Brzeska and then along each return.
## Ground openings give their centre as a fraction of the frontage and their half-width in metres.
const ZABKOWSKA_FRONTS := {
	"3": {
		"rhythm": [1.14, 0.86, 1, 1, 1.14, 1, 1, 0.86, 1.14],
		"sills": [4.4, 7.75], "pane": Vector2(0.55, 1.72), "trim": Color("#8f8272"),
		"heads": {0: Head.LINTEL}, "shops": [Vector2(0.15, 1.0), Vector2(0.32, 1.17),
			Vector2(0.68, 1.03), Vector2(0.85, 1.1)], "gate": Vector2(0.50, 1.05),
	},
	"5": {
		"rhythm": [0.88, 0.92, 0.9, 1.08, 0.88, 1.06, 1, 0.96, 1.05, 0.9, 1.08, 0.88],
		"sills": [4.4, 7.42, 10.48, 13.53], "pane": Vector2(0.46, 2.08),
		"trim": Color("#986940"), "frame": Color("#5a473f"), "shop_frame": Color("#94633a"), "bars": Bars.MULLION,
		"shops": [Vector2(0.13, 1.45), Vector2(0.29, 1.54), Vector2(0.70, 1.55),
			Vector2(0.86, 1.55)], "gate": Vector2(0.48, 1.16), "square_gate": true,
	},
	"7": {
		"rhythm": [1.1, 0.9, 1, 1.1, 0.92, 1, -0.42, 1.08, 0.91, 1, 1.13, 0.89],
		"sills": [4.47, 7.98, 11.44], "pane": Vector2(0.64, 2.14), "trim": Color("#978571"),
		"heads": {0: Head.HOOD}, "balconies": [Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2),
			Vector2i(5, 0), Vector2i(5, 1), Vector2i(8, 0), Vector2i(8, 1), Vector2i(8, 2)],
		"shops": [Vector2(0.12, 1.35), Vector2(0.28, 1.3), Vector2(0.43, 1.45),
			Vector2(0.70, 1.28), Vector2(0.86, 1.35)], "gate": Vector2(0.56, 1.2),
		"warm_shop": 0, "word": "BAR",
	},
	"9": {
		"rhythm": [0.97, 0.87, 1.11, 0.91, 1.05, 0.94, 1.06],
		"sills": [3.92, 6.63], "pane": Vector2(0.46, 1.53), "trim": Color("#786357"),
		"shops": [Vector2(0.17, 0.85), Vector2(0.38, 0.91), Vector2(0.62, 0.88), Vector2(0.84, 0.9)],
	},
	"11": {
		"rhythm": [1.08, 0.93, 1, 0.92, 1, 1.16, 1, 0.92, 1, 0.93, 1, 1.08],
		"sills": [4.23, 7.18], "pane": Vector2(0.48, 1.62), "trim": Color("#95816d"),
		"frame": Color("#6d473b"), "heads": {0: Head.LINTEL}, "balconies": [Vector2i(5, 0)],
		"shops": [Vector2(0.11, 1.13), Vector2(0.25, 1.21), Vector2(0.38, 1.25),
			Vector2(0.61, 1.28), Vector2(0.75, 1.12), Vector2(0.89, 1.14)], "gate": Vector2(0.51, 1.12),
	},
	"13": {
		"rhythm": [1.1, 0.9, 1.07, 0.91, 1.17, 1.11, 0.91, 1, 0.9, 1.1],
		"sills": [4.1], "pane": Vector2(0.55, 1.67), "trim": Color("#897665"),
		"frame": Color("#50483f"), "balconies": [Vector2i(4, 0)],
		"shops": [Vector2(0.13, 1.33), Vector2(0.30, 1.43), Vector2(0.52, 1.79),
			Vector2(0.74, 1.35), Vector2(0.87, 1.15)], "warm_shop": 2, "word": "KAWA",
	},
	"13_corner": {
		"rhythm": [0.9, 1.12, 1, -0.85, 1.08],
		"sills": [4.05], "pane": Vector2(0.49, 1.65), "trim": Color("#897665"), "frame": Color("#50483f"),
		"shops": [Vector2(0.22, 1.08), Vector2(0.50, 1.26)], "gate": Vector2(0.77, 0.86),
	},
	"13_service": {
		"rhythm": [1.06, 0.92, -1.1, 0.85, 1.15, -1.18, 1],
		"sills": [1.65], "pane": Vector2(0.58, 1.36), "trim": Color("#897665"),
		"frame": Color("#50483f"), "no_cornice": true,
	},
	"4": {
		"rhythm": [1.15, 0.83, 0.98, 1.02, 1.2, 0.86, 0.93, 1.14, 0.9, 1.05],
		"sills": [4.43, 7.55, 10.63, 13.74], "pane": Vector2(0.50, 1.90), "trim": Color("#958273"),
		"heads": {0: Head.HOOD}, "balconies": [Vector2i(2, 0), Vector2i(2, 1), Vector2i(7, 0), Vector2i(7, 1)],
		"shops": [Vector2(0.11, 1.02), Vector2(0.26, 1.36), Vector2(0.41, 1.0),
			Vector2(0.68, 1.28), Vector2(0.85, 1.27)], "gate": Vector2(0.54, 1.09),
		"warm_shop": 1, "word": "CHLEB",
	},
	"6": {
		"rhythm": [1.14, 0.95, 0.98, 1.16, 0.95, 0.91, 1.06],
		"sills": [4.42, 7.63, 10.76, 13.91], "pane": Vector2(0.58, 1.91), "trim": Color("#8a6b59"),
		"heads": {0: Head.LINTEL}, "balconies": [Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2),
			Vector2i(5, 0), Vector2i(5, 1)],
		"shops": [Vector2(0.14, 1.29), Vector2(0.32, 1.45),
			Vector2(0.69, 1.35), Vector2(0.86, 1.28)], "gate": Vector2(0.50, 1.15),
	},
	"12": {
		"rhythm": [1.07, 0.92, 0.98, 1.12, 0.91, 1.04, 1.3, 0.96, 1, 1.03, 0.91, 1.09, 0.95],
		"sills": [4.24, 7.27, 10.22, 13.30], "pane": Vector2(0.51, 1.82), "trim": Color("#8d7c69"),
		"attic": true, "heads": {0: Head.LINTEL}, "balconies": [Vector2i(5, 0), Vector2i(7, 0)],
		"shops": [Vector2(0.11, 1.24), Vector2(0.23, 1.25), Vector2(0.37, 1.42),
			Vector2(0.67, 1.32), Vector2(0.82, 1.52)], "gate": Vector2(0.51, 1.27),
	},
	"14": {
		"rhythm": [1.28, 0.87, 1.04, -0.82, 1.08, 1.25],
		"trim": Color("#8d7966"), "frame": Color("#514942"), "shop_height": 2.66,
		"shops": [Vector2(0.11, 1.18), Vector2(0.27, 1.05), Vector2(0.42, 1.19),
			Vector2(0.72, 1.12), Vector2(0.88, 1.2)], "gate": Vector2(0.56, 0.86),
		"square_gate": true, "warm_shop": 3, "word": "SKLEP",
	},
	"29_street": {
		"rhythm": [1.12, 0.87, 1, 1.14, 0.91, 1, 0.88, 1.13],
		"sills": [4.19, 7.22, 10.21, 13.19], "pane": Vector2(0.61, 1.80), "trim": Color("#958977"),
		"balconies": [Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2), Vector2i(5, 0), Vector2i(5, 1)],
		"shops": [Vector2(0.13, 1.31), Vector2(0.29, 1.21), Vector2(0.45, 1.31),
			Vector2(0.64, 1.31), Vector2(0.83, 1.16)],
	},
	"29_bevel": {
		"rhythm": [1], "sills": [4.19, 7.22, 10.21, 13.19], "pane": Vector2(0.53, 1.80),
		"trim": Color("#958977"), "no_cornice": true,
	},
	"29_return": {
		"rhythm": [1.08, 0.9, 1.1, 0.94, 1.08, 0.93, -0.64, 1.05, 0.91, 1.04],
		"sills": [4.19, 7.22, 10.21, 13.19], "pane": Vector2(0.60, 1.80), "trim": Color("#958977"),
		"balconies": [Vector2i(2, 0), Vector2i(2, 1), Vector2i(6, 0)],
		"shops": [Vector2(0.09, 1.23), Vector2(0.23, 1.15), Vector2(0.41, 1.17),
			Vector2(0.56, 1.15), Vector2(0.88, 0.96)], "gate": Vector2(0.72, 1.02), "square_gate": true,
	},
}


## Fit the facade to the existing wall. Keep bay indices in the surveyed street order.
func _zabkowska_street(id: String, a: Vector2, b: Vector2, out: Vector2, height: float, wall: Color) -> void:
	var look: Dictionary = ZABKOWSKA_FRONTS[id]
	var p := _wl(a)
	var q := _wl(b)
	var width := kit_front_out(p, q, _a * out.x + _b * out.y)
	var reversed := _o != p
	var rhythm: Array = (look["rhythm"] as Array).duplicate()
	if reversed:
		rhythm.reverse()
	var bays := kit_rhythm(0.60, width - 0.60, rhythm)
	if reversed:
		bays.reverse()
	var trim: Color = look["trim"]
	var frame: Color = look.get("frame", ZABKOWSKA_PALE_FRAME)
	var window: Vector2 = look.get("pane", Vector2.ZERO)
	var sills: Array = look.get("sills", [])
	var heads: Dictionary = look.get("heads", {})
	var bars: int = look.get("bars", Bars.CROSS)
	kit_night("flats_warm", height)
	kit_flat(6.0)
	for floor_i in sills.size():
		var sill := _g + float(sills[floor_i])
		var pane_height := 1.18 if look.get("attic", false) and floor_i == sills.size() - 1 else window.y
		if heads.has(floor_i):
			for u: float in bays:
				kit_tenement_window(u, sill, pane_height, window.x, frame, trim, heads[floor_i],
						ZABKOWSKA_GLASS, bars)
		else:
			kit_casements(bays, [sill], pane_height, window.x, frame, ZABKOWSKA_GLASS, bars, true)
	for balcony: Vector2i in look.get("balconies", []):
		var centre := bays[balcony.x]
		var slab := _g + float(sills[balcony.y]) - 0.31
		kit_balcony_run(centre - 0.89, centre + 0.89, slab, Rail.SCREEN, ZABKOWSKA_IRON, trim, 0.77)
		var shadow_top := slab - 0.18
		var fascia_top := _g + float(look.get("shop_height", 3.02)) + 0.73
		var shadow_height := minf(0.36, shadow_top - fascia_top)
		if shadow_height > 0.06:
			kit_shade(centre - 0.89, centre + 0.89, shadow_top, shadow_height, wall)
	if not look.get("no_cornice", false):
		kit_cornice(0.56, width - 0.56, _g + height - 0.30, trim.lightened(0.18), 0.27, 0.29)
		kit_shade(0.27, width - 0.27, _g + height - 0.70, 0.22, wall)
	_zabkowska_ground(look, width, reversed, height)
	kit_front(ZABKOWSKA_ORIGIN, ZABKOWSKA_ORIGIN + ZABKOWSKA_AXIS)


func _zabkowska_ground(look: Dictionary, width: float, reversed: bool, height: float) -> void:
	var shops: Array = look.get("shops", [])
	if shops.is_empty():
		return
	var trim: Color = look["trim"]
	var timber: Color = look.get("shop_frame", ZABKOWSKA_TIMBER)
	var top := _g + float(look.get("shop_height", 3.02))
	var foot := _g + 0.22
	var gate: Vector2 = look.get("gate", Vector2.ZERO)
	var gate_u := width * (1.0 - gate.x if reversed else gate.x)
	var base := trim.darkened(0.26)
	if gate.y > 0.0:
		kit_ledge(0.08, gate_u - gate.y - 0.32, _g - 0.16, 0.34, base, 0.09)
		kit_ledge(gate_u + gate.y + 0.32, width - 0.08, _g - 0.16, 0.34, base, 0.09)
		var square: bool = look.get("square_gate", false)
		kit_gateway(gate_u, _g + 0.04, 2.62 if square else 2.24, gate.y, trim.lightened(0.18), not square)
	else:
		kit_ledge(0.08, width - 0.08, _g - 0.16, 0.34, base, 0.09)
	if top + 1.05 < _g + height - 0.70:
		kit_ledge(0.16, width - 0.16, top + 0.90, 0.15, trim, 0.13)
	var warm: int = look.get("warm_shop", -1)
	for i in shops.size():
		var shop: Vector2 = shops[i]
		var u := width * (1.0 - shop.x if reversed else shop.x)
		var hw := shop.y
		if gate.y > 0.0:
			hw = minf(hw, absf(u - gate_u) - gate.y - 0.48)
		var fascia := trim.darkened(0.32) if i == warm else trim.darkened(0.17 + 0.07 * (i % 2))
		kit_shopfront(u, foot, top, hw, timber, ZABKOWSKA_GLASS, fascia)
		# Overlay the kit's randomized panes so only the chosen display glows after dark.
		kit_panes([u + hw * 0.70 + 0.02], [foot + 0.05], hw * 0.6 - 0.12,
				top - foot - 0.13, ZABKOWSKA_GLASS, 0.09, false)
		if i == warm:
			var grade := _g
			_g = foot + 0.35
			kit_lobby(u - hw + 0.08, u + hw * 0.4 - 0.04, top - _g - 0.08, ZABKOWSKA_DISPLAY, true)
			_g = grade
			_zabkowska_fascia(look["word"], u - hw * 0.25, top + 0.17, hw * 1.34)
		else:
			kit_panes([u - hw * 0.30 + 0.02], [foot + 0.45], hw * 1.4 - 0.12,
					top - foot - 0.53, ZABKOWSKA_GLASS, 0.09, false)


## Painted lettering sits in the masonry surface and shares its material.
func _zabkowska_fascia(word: String, u: float, y: float, width: float) -> void:
	var pixels := PixelFont.width(word)
	var size := minf(width / float(pixels), 0.060)
	var start := u - float(pixels) * size * 0.5
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
		var left := start + x * size
		var bottom := y + (6 - (row - PixelFont.BODY)) * size
		_kquad(left, left + size, bottom, bottom + size, 0.09, ZABKOWSKA_PALE_FRAME))


## Quiet court openings. A fractional centre selects the stair bay when it is visible.
func _zabkowska_yard(a: Vector2, b: Vector2, out: Vector2, height: float, stair := false) -> void:
	var width := kit_front_out(a, b, out)
	var count := clampi(roundi(width / 4.4), 2, 7)
	var bays := _spread(0.64, width - 0.64, count)
	var stair_at := 0.0
	if stair:
		stair_at = bays.pop_at(count / 2)
	var sills: Array = []
	for sill: float in [1.45, 4.47, 7.52, 10.55, 13.58]:
		if sill + 2.0 < height:
			sills.append(_g + sill)
	kit_night("flats_warm", height)
	kit_panes(bays, sills, 1.02, 1.46, ZABKOWSKA_GLASS)
	if stair:
		for y: float in sills:
			kit_crown_band(y + 0.38, y + 1.52, ZABKOWSKA_STAIR, stair_at - 0.32, stair_at + 0.32)
	kit_front(ZABKOWSKA_ORIGIN, ZABKOWSKA_ORIGIN + ZABKOWSKA_AXIS)
# --- Warsaw Zoo, Ratuszowa entrance (docs/landmarks/specs/zoo_brama.md) -------------------

const ZOO_BRAMA_ORIGIN := Vector2(-10.1, -2258.4)
const ZOO_BRAMA_AXIS := Vector2(0.815, -0.580)
const ZOO_BRAMA_TIMBER := Color("#56382e")
const ZOO_BRAMA_STONE := Color("#a99b84")
const ZOO_BRAMA_IRON := Color("#303531")
const ZOO_BRAMA_FRAME := Color("#272623")
const ZOO_BRAMA_GLASS := Color("#59676a")
const ZOO_BRAMA_LAMP := Color("#ffe4b5")


## Use the two Ratuszowa booths. The named ZOO outline is a different building inside the grounds.
func _find_zoo_brama() -> void:
	var west := _outline_at(Vector2(-18.0, -2254.0))
	var east := _outline_at(Vector2(-3.0, -2264.0))
	if west.size() < 3 or east.size() < 3:
		return
	_add_site("zoo_brama", [_grown(west, 0.6), _grown(east, 0.6)])
	sites[-1]["quiet"] = true


## The two roofs cover recessed timber rooms and open side passages.
func _build_zoo_brama() -> void:
	_id = 0
	_mode = M_STONE
	kit_front(ZOO_BRAMA_ORIGIN, ZOO_BRAMA_ORIGIN + ZOO_BRAMA_AXIS)
	var west_room := Rect2(-13.55, -3.15, 7.3, 6.2)
	var east_room := Rect2(5.3, -2.85, 7.6, 6.4)
	_zoo_brama_pavilion(Rect2(-14.65, -4.0, 10.3, 8.3), west_room,
			[Vector2(-4.95, -2.7), Vector2(-4.95, 3.4)], 3.0, 4.9, Color("#a36c54"))
	_zoo_brama_booth(west_room, 3.0, false)
	_zoo_brama_pavilion(Rect2(2.65, -3.55, 12.9, 8.4), east_room,
			[Vector2(3.25, -2.65), Vector2(3.25, 3.95), Vector2(14.48, -2.65), Vector2(14.48, 3.95)],
			3.15, 5.15, Color("#a2614f"))
	_zoo_brama_booth(east_room, 3.15, true)
	_zoo_brama_gate()
	_zoo_brama_perimeter()


## Thin, two-sided ironwork stays in the building mesh, with the place name painted on the leaf.
func _zoo_brama_gate() -> void:
	# The mapped short fence finishes the span from the last upright to the east booth.
	_g = _ground_under(_rect(-1.62, 1.9, 3.1, 0.1))
	for u: float in [-4.65, -1.62, 1.41]:
		_lbox(u, 1.90, 0.065, 0.07, _g - 0.20, _g + 1.90, ZOO_BRAMA_IRON)
	for h: float in [0.22, 1.76]:
		_lbox(-1.62, 1.90, 2.98, 0.04, _g + h, _g + h + 0.09, ZOO_BRAMA_IRON)
	for hinge: float in [-4.65, -1.62]:
		for u: float in _spread(hinge + 0.14, hinge + 2.89, 7):
			_zoo_brama_iron_strip(Rect2(u - 0.046, 0.28, 0.092, 1.51), 1.90)
	var plaque := -2.82
	_lbox(plaque, 1.91, 0.96, 0.08, _g + 1.21, _g + 1.93, ZOO_BRAMA_IRON.darkened(0.14))
	var pixel := 0.085
	var start := plaque - PixelFont.width("ZOO") * pixel * 0.5
	PixelFont.each_pixel("ZOO", 0, func(x: int, row: int) -> void:
		var left := start + x * pixel
		var top := _g + 1.87 - (row - PixelFont.BODY) * pixel
		_kquad(left, left + pixel, top - pixel, top, 2.02, Color("#e6deca")))


func _zoo_brama_iron_strip(rect: Rect2, v: float) -> void:
	var a := _w(rect.position.x, v)
	var b := _w(rect.end.x, v)
	_two_sided(Vector3(a.x, _g + rect.position.y, a.y), Vector3(b.x, _g + rect.position.y, b.y),
			Vector3(b.x, _g + rect.end.y, b.y), Vector3(a.x, _g + rect.end.y, a.y), ZOO_BRAMA_IRON)


## The mapped fence continues past the gate. Its first three bays show the taller iron crest.
func _zoo_brama_perimeter() -> void:
	_g = _ground_under(_rect(25.2, 8.7, 6.5, 0.23))
	_lbox(25.2, 8.7, 6.5, 0.23, _g - 0.25, _g + 0.42, ZOO_BRAMA_STONE.darkened(0.13))
	for u: float in [19.0, 23.1, 27.2, 31.3]:
		_lbox(u, 8.7, 0.24, 0.29, _g + 0.18, _g + 2.75, ZOO_BRAMA_STONE)
	_zoo_brama_iron_strip(Rect2(19.0, 2.28, 12.3, 0.095), 8.7)
	for pier: float in [19.0, 23.1, 27.2]:
		for u: float in _spread(pier + 0.30, pier + 3.80, 4):
			_zoo_brama_iron_strip(Rect2(u - 0.052, 0.40, 0.104, 1.94), 8.7)


func _zoo_brama_pavilion(roof: Rect2, room: Rect2, piers: Array[Vector2], eave: float,
		ridge: float, tiles: Color) -> void:
	var roof_ring := _lrect(roof)
	var room_ring := _lrect(room)
	_g = _ground_under(roof_ring)
	var underside := _g + eave - 0.14
	_prism(room_ring, _g - 0.35, underside, ZOO_BRAMA_TIMBER, Color.TRANSPARENT)
	_collide(room_ring)
	for at: Vector2 in piers:
		var pier := _rect(at.x, at.y, 0.22, 0.25)
		_prism(pier, _g - 0.35, underside, ZOO_BRAMA_STONE, Color.TRANSPARENT)
		_collide(pier)
	var soffit := ZOO_BRAMA_TIMBER.darkened(0.22)
	_prism(roof_ring, underside, _g + eave, soffit, Color.TRANSPARENT)
	_soffit(roof_ring, underside, soffit)
	var centre := roof.get_center()
	_hip(centre.x, centre.y, roof.size.x * 0.5, roof.size.y * 0.5, _g + eave, ridge - eave, tiles)
	kit_chimney(centre.x, centre.y, _g + ridge - 0.34, 0.75, tiles.darkened(0.18), 0.25)


## Street rhythms include the voids where the roofs extend beyond the timber rooms.
func _zoo_brama_booth(room: Rect2, eave: float, east: bool) -> void:
	kit_night("public_dark", eave)
	kit_face(room.end.y)
	var sill := _g + 1.04
	var bays: Array[float]
	if east:
		bays = kit_rhythm(2.95, 14.85, [-1.65, 1, 1.1, 1, -1.35])
		for i in bays.size():
			kit_casement(bays[i], sill, 0.96, 0.77 if i == 1 else 0.63,
					ZOO_BRAMA_FRAME, ZOO_BRAMA_GLASS, Bars.MULLION)
		_kquad(12.05, 12.84, _g + 0.04, _g + 2.30, room.end.y + 0.055, ZOO_BRAMA_FRAME)
		kit_lobby(12.13, 12.76, 2.19, Color("#998470"), true)
	else:
		bays = kit_rhythm(-13.4, -4.55, [1, 1, 1, 1, 1.35, -1.65])
		kit_flat(8.85)  # public_dark: the four narrow panes light together in one ticket room.
		for i in 4:
			kit_casement(bays[i], sill, 0.86, 0.40, ZOO_BRAMA_FRAME, ZOO_BRAMA_GLASS, Bars.MULLION)
		kit_shopfront(bays[4], _g + 0.12, _g + 1.92, 0.56,
				ZOO_BRAMA_FRAME, ZOO_BRAMA_GLASS, ZOO_BRAMA_TIMBER.darkened(0.14))
	kit_shade(room.position.x, room.end.x, _g + eave - 0.15, 0.16, ZOO_BRAMA_TIMBER)
	var board_end := 12.01 if east else bays[4] - 0.60
	kit_joints(room.position.x, board_end, _g + 0.27, _g + 0.98, 100.0, 0.24, ZOO_BRAMA_TIMBER)

	# Two short warm faces below each eave, over the outside bays and the covered walk-throughs.
	kit_face(4.70 if east else 4.15)
	for u: float in ([4.55, 13.95] if east else [-12.95, -5.35]):
		kit_edge_line(Vector2(u - 0.22, _g + eave - 0.26),
				Vector2(u + 0.22, _g + eave - 0.26), ZOO_BRAMA_LAMP, 0.19)

	var street := _b
	var inner_u := room.position.x if east else room.end.x
	var a := _w(inner_u, room.position.y)
	var b := _w(inner_u, room.end.y)
	var rear_a := _w(room.position.x, room.position.y)
	var rear_b := _w(room.end.x, room.position.y)
	var return_width := kit_front_out(a, b, -_a if east else _a)
	kit_night("public_dark", eave)
	kit_casement(return_width * 0.61, _g + 1.05, 0.88, 0.46, ZOO_BRAMA_FRAME,
			ZOO_BRAMA_GLASS, Bars.MULLION, false)
	var rear_width := kit_front_out(rear_a, rear_b, -street)
	kit_panes(_spread(0.75, rear_width - 0.75, 2), [_g + 1.12], 0.83, 0.75, ZOO_BRAMA_GLASS, 0.05, false)
	kit_front(ZOO_BRAMA_ORIGIN, ZOO_BRAMA_ORIGIN + ZOO_BRAMA_AXIS)


# --- Targowa east frontage (docs/landmarks/specs/targowa_east.md) -----------------------

const TARGOWA_EAST_ORIGIN := Vector2(858.8, -2143.0)
const TARGOWA_EAST_AXIS := Vector2(0.568, 0.82302855)
const TARGOWA_RAIL_WALL := Color("#c2af97")
const TARGOWA_RAIL_TILE := Color("#a8614c")
const TARGOWA_INFILL_WALL := Color("#8b6656")
const TARGOWA_INFILL_TILE := Color("#a05e51")
const TARGOWA_INFILL_BACK := Color("#53545a")
const TARGOWA_PAIR_WALL := Color("#aaa597")
const TARGOWA_PAIR_TILE := Color("#96685c")
const TARGOWA_PLAIN_WALL := Color("#b7ad9a")
const TARGOWA_PLAIN_ROOF := Color("#575a62")
const TARGOWA_GABLED_WALL := Color("#c5ad8b")
const TARGOWA_GABLED_ROOF := Color("#79828b")
const TARGOWA_RAIL_ACCENT := Color("#817064")
const TARGOWA_RAIL_FRAME := Color("#f0e8d7")
const TARGOWA_INFILL_ACCENT := Color("#524238")
const TARGOWA_INFILL_FRAME := Color("#e4dcd0")
const TARGOWA_PAIR_ACCENT := Color("#716e65")
const TARGOWA_PAIR_FRAME := Color("#e5e0d4")
const TARGOWA_PLAIN_ACCENT := Color("#66696a")
const TARGOWA_PLAIN_FRAME := Color("#ece6db")
const TARGOWA_GABLED_ACCENT := Color("#655348")
const TARGOWA_GABLED_FRAME := Color("#f2ead8")
const TARGOWA_GLASS := Color("#4d575d")
const TARGOWA_YARD_GLASS := Color("#666260")
const TARGOWA_SHOP_GLASS := Color("#796753")

## Interior points of the mapped parcels, from no. 70 down to the tenement at Ząbkowska.
const TARGOWA_EAST_OUTLINES := [
	Vector2(856, -2214), Vector2(830, -2196), Vector2(868, -2142),
	Vector2(893, -2123), Vector2(912, -2110), Vector2(931, -2099), Vector2(949, -2069),
]


func _find_targowa_east() -> void:
	var outlines: Array[PackedVector2Array] = []
	for at: Vector2 in TARGOWA_EAST_OUTLINES:
		var ring := _outline_at(at)
		if ring.size() < 3 or ring in outlines:
			return
		outlines.append(ring)
	# No. 68's LoD2 run and its OSM vertex mean are just beyond the L's inside elbow.
	outlines.append(_square(Vector2(888.0, -2148.6), 1.8))
	# The south house at no. 66 bends away from its OSM vertex mean.
	outlines.append(_square(Vector2(909.8, -2111.6), 0.65))
	# The low shrine has its own outline inside no. 62's solid mapped shell.
	_add_site("targowa_east", outlines, [_square(Vector2(955.0, -2078.1), 1.5)])
	sites[-1]["quiet"] = true


func _build_targowa_east() -> void:
	_mode = M_STONE
	for part: Callable in [_targowa_railway, _targowa_infill, _targowa_pair, _targowa_courts, _targowa_court_facades]:
		kit_front(TARGOWA_EAST_ORIGIN, TARGOWA_EAST_ORIGIN + TARGOWA_EAST_AXIS)
		_b = -_b  # Local v runs inland from Targowa.
		part.call()


## One pitched range. The first edge is parallel to the ridge. For the 1990s block
## the first pitch is steeper and red, and the inward one is shallower and charcoal.
func _targowa_range(plan: Array, eave: float, rise: float, wall: Color, roof: Color,
		inward := Color.TRANSPARENT) -> void:
	var ring := _lpoly(plan)
	var eave_y := _g + eave
	_prism(ring, _g - 1.1, eave_y, wall, roof if rise == 0.0 else Color.TRANSPARENT)
	_collide(ring)
	if rise == 0.0:
		return
	var two_tone := inward.a > 0.0
	var across := 0.34 if two_tone else 0.5
	var start := ring[0].lerp(ring[3], across)
	var end := ring[1].lerp(ring[2], across)
	var along := end - start
	var hip := minf(0.25, ring[0].distance_to(ring[3]) * 0.42 / along.length())
	var a := start.lerp(end, hip)
	var b := end.lerp(start, hip)
	if not two_tone:
		var lip := (ring[3] - ring[0]).normalized() * 0.09
		var ridge := PackedVector2Array([a - lip, b - lip, b + lip, a + lip])
		_frustum(ring, eave_y, ridge, eave_y + rise, roof, roof)
		return
	var ridge_a := Vector3(a.x, eave_y + rise, a.y)
	var ridge_b := Vector3(b.x, eave_y + rise, b.y)
	var edge: Array[Vector3] = []
	for p: Vector2 in ring:
		edge.append(Vector3(p.x, eave_y, p.y))
	_targowa_roof_triangle(edge[0], edge[1], ridge_b, roof)
	_targowa_roof_triangle(edge[0], ridge_b, ridge_a, roof)
	_targowa_roof_triangle(edge[1], edge[2], ridge_b, roof.darkened(0.08))
	_targowa_roof_triangle(edge[2], edge[3], ridge_a, inward)
	_targowa_roof_triangle(edge[2], ridge_a, ridge_b, inward)
	_targowa_roof_triangle(edge[3], edge[0], ridge_a, roof.darkened(0.08))


func _targowa_roof_triangle(a: Vector3, b: Vector3, c: Vector3, colour: Color) -> void:
	var n := (b - a).cross(c - a).normalized()
	var uv := Vector2(-1.0, -1.0)
	_tri(a, b, c, n if n.y >= 0.0 else -n, colour, uv, uv, uv, -1.0)


func _targowa_railway() -> void:
	var pavement := _w(-59.0, 4.0)
	_g = map.terrain_height(pavement.x, pavement.y)
	# North, middle and Białostocka roofs run into the block. The crossbar sits
	# between the long outer ranges, behind the guardhouse and its front court.
	_targowa_range([[-92.2, 5.8], [-92.2, 84.0], [-79.2, 84.0], [-79.6, 5.8]],
			17.8, 4.3, TARGOWA_RAIL_WALL, TARGOWA_RAIL_TILE)
	_targowa_range([[-79.3, 29.4], [-40.3, 29.4], [-40.3, 41.6], [-79.3, 41.6]],
			17.8, 4.2, TARGOWA_RAIL_WALL, TARGOWA_RAIL_TILE)
	_targowa_range([[-66.2, 41.6], [-66.1, 67.4], [-53.4, 67.4], [-53.4, 41.6]],
			17.5, 3.9, TARGOWA_RAIL_WALL.darkened(0.06), TARGOWA_RAIL_TILE)
	_targowa_range([[-27.5, 2.5], [-27.3, 84.1], [-40.7, 84.1], [-40.2, 2.5]],
			18.0, 4.8, TARGOWA_RAIL_WALL, TARGOWA_RAIL_TILE)
	for v: float in [40.5, 64.0]:
		_gable(-27.38, -33.8, v, 3.3, _g + 18.0, 3.6, TARGOWA_RAIL_WALL, TARGOWA_RAIL_TILE, false)
	for v: float in [29.0, 57.0]:
		_gable(-92.2, -86.1, v, 3.1, _g + 17.8, 3.4, TARGOWA_RAIL_WALL, TARGOWA_RAIL_TILE, false)
	_targowa_range([[-72.2, 4.5], [-47.6, 4.5], [-47.6, 13.6], [-72.2, 13.6]],
			6.2, 4.3, TARGOWA_RAIL_WALL.lightened(0.08), TARGOWA_RAIL_TILE)
	# The shallow street-facing gable sits within the guardhouse's larger hip.
	# The shared gable runs perpendicular to the guardhouse's long roof.
	var middle := _w(-59.9, 4.38)
	kit_front(middle, middle + _b)
	_gable(0.0, 3.3, 0.0, 2.8, _g + 6.2, 2.9, TARGOWA_RAIL_WALL, TARGOWA_RAIL_TILE, false)
	_targowa_rail_facades()


func _targowa_infill() -> void:
	var pavement := _w(14.0, 0.0)
	_g = map.terrain_height(pavement.x, pavement.y)
	# Recess the corner stack at street level, below the two wings' roof junction.
	_targowa_range([[-1.3, 2.8], [31.0, 0.0], [31.0, 12.1], [-1.3, 12.1]],
			20.3, 4.8, TARGOWA_INFILL_WALL, TARGOWA_INFILL_TILE, TARGOWA_INFILL_BACK)
	_targowa_range([[-1.45, 12.1], [-1.45, 55.6], [10.8, 55.6], [10.8, 12.1]],
			20.3, 4.5, TARGOWA_INFILL_WALL, TARGOWA_INFILL_TILE, TARGOWA_INFILL_BACK)
	_targowa_range([[-1.45, 55.6], [-1.55, 63.2], [9.6, 63.2], [10.8, 55.6]],
			23.5, 0.0, TARGOWA_INFILL_WALL, TARGOWA_INFILL_BACK.lightened(0.16))
	# Broad bays are masonry volumes. Their glazing follows the projecting faces.
	for centre: float in [9.0, 19.4, 27.2]:
		var face := lerpf(2.8, 0.0, (centre + 1.3) / 32.3)
		_lbox(centre, face + 0.35, 1.9, 1.10, _g + 3.85, _g + 20.3,
				TARGOWA_INFILL_WALL.lightened(0.04), M_STONE, TARGOWA_INFILL_TILE)
	for centre: float in [19.0, 31.5, 44.0]:
		_lbox(-1.15, centre, 1.03, 2.9, _g + 3.85, _g + 20.3,
				TARGOWA_INFILL_WALL.lightened(0.04), M_STONE, TARGOWA_INFILL_TILE)
		_gable(-1.7, 2.85, centre, 2.35, _g + 20.3, 2.7, TARGOWA_INFILL_WALL, TARGOWA_INFILL_TILE, false)
	_targowa_infill_facades()


func _targowa_pair() -> void:
	var pavement := _w(44.0, 0.0)
	_g = map.terrain_height(pavement.x, pavement.y)
	# No. 66's two street houses face one another across a seven-metre alley.
	_targowa_range([[31.05, -0.65], [43.55, -0.45], [43.45, 16.15], [31.05, 16.15]],
			17.9, 3.1, TARGOWA_PAIR_WALL, TARGOWA_PAIR_TILE)
	_targowa_range([[31.0, 16.15], [31.0, 47.05], [37.3, 47.05], [37.8, 16.15]],
			16.0, 3.3, TARGOWA_PAIR_WALL.darkened(0.07), TARGOWA_PAIR_TILE)
	_targowa_range([[50.75, 0.05], [63.45, 0.15], [63.10, 16.45], [50.45, 16.45]],
			18.0, 3.1, TARGOWA_PAIR_WALL.lightened(0.025), TARGOWA_PAIR_TILE.lightened(0.05))
	_targowa_range([[55.9, 16.45], [55.15, 47.75], [62.25, 48.15], [63.10, 16.45]],
			16.0, 3.4, TARGOWA_PAIR_WALL.darkened(0.07), TARGOWA_PAIR_TILE)
	_targowa_pair_facades()


func _targowa_courts() -> void:
	var pavement := _w(82.0, 2.4)
	_g = map.terrain_height(pavement.x, pavement.y)
	_targowa_range([[63.65, 0.24], [95.65, 4.43], [94.55, 18.7], [63.28, 16.0]],
			15.1, 3.5, TARGOWA_PLAIN_WALL, TARGOWA_PLAIN_ROOF)
	_targowa_range([[63.28, 16.0], [62.4, 52.0], [69.0, 52.0], [69.75, 16.56]],
			14.5, 2.5, TARGOWA_PLAIN_WALL.darkened(0.08), TARGOWA_PLAIN_ROOF)
	_targowa_range([[88.5, 18.18], [85.9, 52.0], [91.9, 52.0], [94.55, 18.7]],
			14.7, 2.9, TARGOWA_PLAIN_WALL.darkened(0.04), TARGOWA_PLAIN_ROOF)
	_targowa_range([[62.4, 52.0], [91.9, 52.0], [91.35, 62.6], [62.0, 61.6]],
			14.0, 3.0, TARGOWA_PLAIN_WALL.darkened(0.10), TARGOWA_PLAIN_ROOF.lightened(0.05))

	pavement = _w(109.5, 6.5)
	_g = map.terrain_height(pavement.x, pavement.y)
	_targowa_range([[95.75, 4.45], [128.15, 8.86], [127.0, 22.0], [94.55, 18.8]],
			15.5, 3.5, TARGOWA_GABLED_WALL, TARGOWA_GABLED_ROOF)
	_targowa_range([[94.55, 18.8], [91.7, 56.2], [99.3, 57.0], [101.0, 19.44]],
			14.2, 2.8, Color("#aa7e65"), TARGOWA_GABLED_ROOF.darkened(0.12))
	_targowa_range([[121.3, 21.43], [118.8, 59.0], [124.65, 59.6], [127.0, 22.0]],
			14.7, 3.0, TARGOWA_GABLED_WALL.darkened(0.05), TARGOWA_GABLED_ROOF)
	_targowa_range([[91.7, 56.2], [124.65, 59.6], [124.2, 64.2], [91.4, 59.6]],
			14.0, 3.0, Color("#aa7e65"), TARGOWA_GABLED_ROOF.lightened(0.05))

	# The three restored stepped street gables are solid roof-line volumes.
	var face_a := _w(95.75, 4.45)
	var face_b := _w(128.15, 8.86)
	var width := kit_front_out(face_a, face_b, -_b)
	for fraction: float in [0.12, 0.5, 0.88]:
		var u := width * fraction
		_lbox(u, -0.76, 2.45, 0.81, _g + 15.47, _g + 17.1, TARGOWA_GABLED_WALL)
		_lbox(u, -0.76, 1.74, 0.79, _g + 17.1, _g + 18.0, TARGOWA_GABLED_WALL)
		_lbox(u, -0.76, 1.02, 0.74, _g + 18.0, _g + 18.85, TARGOWA_GABLED_WALL)
		_lbox(u, -0.76, 0.43, 0.70, _g + 18.85, _g + 19.5, TARGOWA_GABLED_WALL)


## Convert the surveyed plan to world positions independently of the current facade.
func _targowa_point(at: Vector2) -> Vector2:
	var inland := Vector2(TARGOWA_EAST_AXIS.y, -TARGOWA_EAST_AXIS.x)
	return TARGOWA_EAST_ORIGIN + TARGOWA_EAST_AXIS * at.x + inland * at.y


func _targowa_front(a: Vector2, b: Vector2, outward := Vector2.UP) -> float:
	var out := _targowa_point(outward) - TARGOWA_EAST_ORIGIN
	var width := kit_front_out(_targowa_point(a), _targowa_point(b), out)
	kit_night("flats_warm")
	kit_flat(6.0)
	return width


func _targowa_sills(first: float, step: float, count: int) -> Array[float]:
	var rows: Array[float] = []
	for i in count:
		rows.append(_g + first + step * i)
	return rows


func _targowa_yard(a: Vector2, b: Vector2, outward: Vector2, floors: int, columns: int) -> void:
	var width := _targowa_front(a, b, outward)
	kit_panes(_spread(0.8, width - 0.8, columns), _targowa_sills(2.0, 3.2, floors),
			0.95, 1.42, TARGOWA_YARD_GLASS)


## The warm shop panes use the ground-floor schedule, leaving fewer bays lit late.
func _targowa_shops(bays: Array, half_width: float, frame: Color, fascia: Color) -> void:
	kit_night("public_dark")
	_face = 0.045
	for u: float in bays:
		kit_shopfront(u, _g + 0.22, _g + 2.88, half_width, frame, TARGOWA_SHOP_GLASS, fascia)
	_face = 0.0
	kit_night("flats_warm")


func _targowa_rail_facades() -> void:
	var width := _targowa_front(Vector2(-79.3, 29.4), Vector2(-40.3, 29.4))
	var centre := width * 0.5
	var rails := kit_rhythm(0.8, width - 0.8, [1, 1, 1, 1.2, 1, 1, 1])
	kit_casements(rails, _targowa_sills(5.25, 3.18, 4), 1.67, 0.72,
			TARGOWA_RAIL_FRAME, TARGOWA_GLASS, Bars.MULLION, true)
	_kquad(0.1, width - 0.1, _g, _g + 4.02, 0.027, Color("#a07b68"))
	kit_lobby(centre - 1.0, centre + 1.0, 3.4, Color("#c49d73"))
	kit_ledge(0.15, width - 0.15, _g + 4.01, 0.17, TARGOWA_RAIL_ACCENT, 0.17)
	kit_shade(0.12, width - 0.12, _g + 17.72, 0.43, TARGOWA_RAIL_WALL)
	kit_panes([3.4, 8.1, 13.4, width - 13.4, width - 8.1, width - 3.4],
			[_g + 1.2], 1.15, 1.62, TARGOWA_GLASS)

	for edge: Array in [[Vector2(-92.2, 5.8), Vector2(-79.6, 5.8)], [Vector2(-40.2, 2.5), Vector2(-27.5, 2.5)]]:
		width = _targowa_front(edge[0], edge[1])
		var bays := kit_rhythm(0.58, width - 0.58, [1, 1.2, 1])
		kit_casements(bays, _targowa_sills(5.0, 3.2, 4), 1.76, 0.76,
				TARGOWA_RAIL_FRAME, TARGOWA_GLASS, Bars.TEE, true, TARGOWA_RAIL_ACCENT)
		kit_casements(bays, [_g + 1.1], 2.12, 0.78, TARGOWA_RAIL_FRAME, TARGOWA_GLASS, Bars.MULLION)
		kit_ledge(0.1, width - 0.1, _g + 3.98, 0.21, TARGOWA_RAIL_ACCENT, 0.20)
		kit_ledge(0.1, width - 0.1, _g + 17.16, 0.27, TARGOWA_RAIL_FRAME, 0.22)
		kit_shade(0.1, width - 0.1, _g + 17.13, 0.32, TARGOWA_RAIL_WALL)
		kit_balcony_run(bays[1] - 1.23, bays[1] + 1.23, _g + 4.78, Rail.SCREEN,
				TARGOWA_RAIL_ACCENT, TARGOWA_RAIL_WALL, 0.78, TARGOWA_RAIL_WALL)

	var long_rhythm := [1, 1, 1.2, 1, 1, 1, 1.2, 1, 1, 1.2, 1, 1, 1, 1.2, 1, 1, 1]
	for edge: Array in [
		[Vector2(-27.5, 2.5), Vector2(-27.3, 84.1), Vector2.RIGHT],
		[Vector2(-92.2, 5.8), Vector2(-92.2, 84.0), Vector2.LEFT],
	]:
		width = _targowa_front(edge[0], edge[1], edge[2])
		var bays := kit_rhythm(1.0, width - 1.0, long_rhythm)
		var street: bool = edge[2] == Vector2.RIGHT
		if street:
			kit_casements(bays, _targowa_sills(5.04, 3.23, 4), 1.7, 0.65,
					TARGOWA_RAIL_FRAME, TARGOWA_GLASS, Bars.NONE, false)
			kit_panes(bays, [_g + 1.26], 1.25, 1.8, TARGOWA_GLASS)
		else:
			kit_panes(bays, _targowa_sills(1.38, 3.42, 5), 1.2, 1.68, TARGOWA_YARD_GLASS)
		kit_ledge(0.12, width - 0.12, _g + 4.05, 0.16, TARGOWA_RAIL_ACCENT, 0.16)
		kit_shade(0.12, width - 0.12, _g + 17.68, 0.43, TARGOWA_RAIL_WALL)

	_targowa_yard(Vector2(-79.6, 5.8), Vector2(-79.47, 29.4), Vector2.RIGHT, 4, 5)
	_targowa_yard(Vector2(-40.2, 2.5), Vector2(-40.36, 29.4), Vector2.LEFT, 4, 5)
	_targowa_yard(Vector2(-79.42, 45.0), Vector2(-79.2, 84.0), Vector2.RIGHT, 4, 6)
	_targowa_yard(Vector2(-40.34, 44.0), Vector2(-40.7, 84.1), Vector2.LEFT, 4, 6)
	_targowa_yard(Vector2(-66.2, 41.6), Vector2(-66.1, 67.4), Vector2.LEFT, 4, 4)
	_targowa_yard(Vector2(-53.4, 41.6), Vector2(-53.4, 67.4), Vector2.RIGHT, 4, 4)
	_targowa_yard(Vector2(-66.1, 67.4), Vector2(-53.4, 67.4), Vector2.DOWN, 4, 2)
	_targowa_yard(Vector2(-79.2, 84.0), Vector2(-92.2, 84.0), Vector2.DOWN, 4, 3)
	_targowa_yard(Vector2(-40.7, 84.1), Vector2(-27.3, 84.1), Vector2.DOWN, 4, 3)

	width = _targowa_front(Vector2(-72.2, 4.5), Vector2(-47.6, 4.5))
	var guard := kit_rhythm(0.9, width - 1.15, [1, 1, 1.2, 1, 1, -0.45, 1])
	kit_ledge(0.12, width - 0.12, _g + 0.02, 0.38, TARGOWA_RAIL_ACCENT, 0.12)
	kit_ledge(0.12, width - 0.12, _g + 5.44, 0.35, TARGOWA_RAIL_ACCENT, 0.25)
	kit_shade(0.12, width - 0.12, _g + 5.43, 0.62, TARGOWA_RAIL_WALL)
	for i in guard.size():
		var u := guard[i]
		kit_tenement_window(u, _g + 0.94, 2.45, 0.66, TARGOWA_RAIL_FRAME,
				TARGOWA_RAIL_ACCENT, Head.ARCH, Color("#706458"), Bars.MULLION)
		_face = 0.085
		if i in [1, 5]:
			kit_lobby(u - 0.50, u + 0.50, 3.24, Color("#cba576"))
		elif i in [2, 3]:
			kit_crown_band(_g + 1.18, _g + 3.14, Color("#bd976a"), u - 0.49, u + 0.49)
		_face = 0.0
	_face = 0.13
	kit_casements(kit_rhythm(width * 0.5 - 2.05, width * 0.5 + 2.05, [1, 1.2, 1]),
			[_g + 6.39], 0.92, 0.32, TARGOWA_RAIL_FRAME, TARGOWA_GLASS, Bars.NONE, false)
	_targowa_yard(Vector2(-72.2, 13.6), Vector2(-47.6, 13.6), Vector2.DOWN, 1, 5)

	_targowa_chimneys([
		Vector3(-85.7, 17, 21.5), Vector3(-85.7, 41, 21.6), Vector3(-85.7, 68, 21.6),
		Vector3(-34.0, 19, 22.0), Vector3(-34.0, 49, 22.1), Vector3(-34.0, 73, 22.1),
		Vector3(-60.0, 35.5, 21.1), Vector3(-59.8, 59.0, 20.7), Vector3(-53.0, 9.0, 9.8),
	], TARGOWA_RAIL_FRAME)


func _targowa_infill_facades() -> void:
	var a := Vector2(-1.3, 2.8)
	var b := Vector2(31.0, 0.0)
	var width := _targowa_front(a, b)
	var bays := kit_rhythm(1.9, width - 2.2, [1.6, 1, 0.7, 1.25, -1, 1.4, 1.25, 1.13])
	_kquad(0.12, width - 0.12, _g, _g + 3.79, 0.027, TARGOWA_INFILL_ACCENT)
	_targowa_shops(kit_rhythm(0.7, width - 0.7, [1.25, 1, 0.9, -0.85, 1.2, 1.2, 1.1]),
			1.15, TARGOWA_INFILL_ACCENT, Color("#6b4546"))
	kit_ledge(0.12, width - 0.12, _g + 3.78, 0.16, TARGOWA_INFILL_WALL.darkened(0.15), 0.18)
	var floors := _targowa_sills(4.0, 3.22, 5)
	for y: float in floors:
		kit_loggia(bays[0], y + 0.09, 2.64, 1.86, Rail.SOLID, TARGOWA_INFILL_ACCENT,
				TARGOWA_INFILL_WALL, TARGOWA_GLASS)
		kit_balcony_run(bays[0] - 2.12, bays[0] + 2.10, y, Rail.SOLID, TARGOWA_INFILL_ACCENT,
				TARGOWA_INFILL_WALL, 1.55)
	for i: int in [1, 3, 5]:
		kit_casements([bays[i]], _targowa_sills(4.85, 3.22, 5), 1.43, 0.56,
				TARGOWA_INFILL_FRAME, TARGOWA_GLASS, Bars.MULLION, false)
	var dormers := [bays[1], bays[3], bays[5], bays[6]]
	for u: float in dormers:
		_kbox(u - 0.86, u + 0.86, -1.64, -0.65, _g + 19.96, _g + 22.10, TARGOWA_INFILL_WALL)
		_face = -0.65
		kit_casement(u, _g + 20.48, 1.03, 0.57, TARGOWA_INFILL_FRAME, TARGOWA_GLASS, Bars.MULLION, false)
		_face = 0.0

	for centre: float in [9.0, 19.4, 27.2]:
		var v := lerpf(2.8, 0.0, (centre + 1.3) / 32.3) - 0.75
		width = _targowa_front(Vector2(centre - 1.9, v), Vector2(centre + 1.9, v))
		kit_casements([width * 0.5], _targowa_sills(4.73, 3.22, 5), 1.48, 1.08,
				TARGOWA_INFILL_FRAME, TARGOWA_GLASS, Bars.THIRDS, false)

	# Białostocka's rhythm runs from the street corner towards the courtyard end.
	width = _targowa_front(Vector2(-1.45, 2.8), Vector2(-1.45, 63.2), Vector2.LEFT)
	var side_rhythm := [1.6, 1, 1, -0.45, 1, 1.1, 1, 1, -0.45, 1.15, 1, 1, 1, 0.85, 1.1, 1]
	side_rhythm.reverse()
	var side_bays := kit_rhythm(1.0, width - 0.8, side_rhythm)
	for i in side_bays.size():
		var u := side_bays[i]
		var v := 63.2 - u
		_face = 0.0
		for projection: float in [19.0, 31.5, 44.0]:
			if absf(v - projection) < 2.68:
				_face = 0.73
		if i == side_bays.size() - 1:
			for y: float in floors:
				kit_loggia(u, y, 2.52, 1.13, Rail.SOLID, TARGOWA_INFILL_ACCENT,
						TARGOWA_INFILL_WALL, TARGOWA_GLASS)
		else:
			kit_casements([u], _targowa_sills(4.84, 3.22, 5), 1.46,
					0.73 if _face > 0.1 else 0.56, TARGOWA_INFILL_FRAME, TARGOWA_GLASS, Bars.NONE, false)
	_face = 0.0
	_targowa_shops(kit_rhythm(width - 13.8, width - 0.85, [1, 1.1, 1.5]), 1.1,
			TARGOWA_INFILL_ACCENT, Color("#674341"))
	for depth: float in [19.0, 31.5, 44.0]:
		_face = 0.25
		kit_casement(63.2 - depth, _g + 20.5, 1.2, 0.63, TARGOWA_INFILL_FRAME,
				TARGOWA_GLASS, Bars.MULLION, false)
	_face = 0.0
	kit_shade(0.24, width - 0.24, _g + 20.15, 0.32, TARGOWA_INFILL_WALL)

	width = _targowa_front(Vector2(10.8, 12.1), Vector2(10.8, 55.6), Vector2.RIGHT)
	for u: float in _spread(1.3, width - 1.3, 4):
		kit_stair_strip(u, _g + 1.15, _g + 17.7, 0.40, TARGOWA_INFILL_FRAME, Color("#77706b"), 3.2)
		kit_panes([u - 2.5, u + 2.5], _targowa_sills(4.8, 3.2, 5), 1.1, 1.46, TARGOWA_YARD_GLASS)
	_targowa_yard(Vector2(11.1, 12.1), Vector2(31.0, 12.1), Vector2.DOWN, 6, 6)
	_targowa_yard(Vector2(-1.55, 63.2), Vector2(9.6, 63.2), Vector2.DOWN, 6, 3)


func _targowa_pair_facades() -> void:
	for edge: Array in [
		[Vector2(31.05, -0.65), Vector2(43.55, -0.45)],
		[Vector2(50.75, 0.05), Vector2(63.45, 0.15)],
	]:
		var width := _targowa_front(edge[0], edge[1])
		var bays := kit_rhythm(0.52, width - 0.52, [0.9, 1.15, 1.15, 0.9])
		kit_casements(bays, _targowa_sills(5.04, 3.22, 4), 1.76, 0.62,
				TARGOWA_PAIR_FRAME, TARGOWA_GLASS, Bars.MULLION, false)
		_kquad(0.1, width - 0.1, _g, _g + 4.08, 0.028, TARGOWA_PAIR_ACCENT)
		_targowa_shops(kit_rhythm(0.55, width - 0.55, [0.95, 1.15, 0.95]), 1.35,
				TARGOWA_PAIR_ACCENT.darkened(0.25), Color("#695a4a"))
		kit_ledge(0.12, width - 0.12, _g + 3.95, 0.15, TARGOWA_PAIR_FRAME, 0.19)
		kit_ledge(0.12, width - 0.12, _g + 17.67, 0.21, TARGOWA_PAIR_ACCENT, 0.24)
		kit_shade(0.12, width - 0.12, _g + 17.59, 0.35, TARGOWA_PAIR_WALL)
		for y: float in _targowa_sills(4.65, 3.22, 4):
			kit_balcony_run(bays[1] - 0.8, bays[2] + 0.8, y, Rail.SCREEN,
					TARGOWA_PAIR_ACCENT, TARGOWA_PAIR_WALL, 0.94,
					TARGOWA_PAIR_WALL if y > _g + 5.0 else Color.TRANSPARENT)
		for y: float in _targowa_sills(7.16, 3.22, 3):
			kit_shade(0.12, width - 0.12, y, 0.085, TARGOWA_PAIR_WALL)

	_targowa_yard(Vector2(43.55, -0.45), Vector2(43.45, 16.15), Vector2.RIGHT, 5, 4)
	_targowa_yard(Vector2(50.75, 0.05), Vector2(50.45, 16.45), Vector2.LEFT, 5, 4)
	_targowa_yard(Vector2(37.8, 16.15), Vector2(37.3, 47.05), Vector2.RIGHT, 4, 7)
	_targowa_yard(Vector2(55.9, 16.45), Vector2(55.15, 47.75), Vector2.LEFT, 4, 7)
	_targowa_chimneys([Vector3(37.0, 8.0, 20.1), Vector3(56.7, 8.4, 20.2),
			Vector3(34.1, 36.0, 18.5), Vector3(59.3, 37.2, 18.5)], TARGOWA_PAIR_ACCENT)


func _targowa_court_facades() -> void:
	var pavement := _targowa_point(Vector2(82.0, 2.4))
	_g = map.terrain_height(pavement.x, pavement.y)
	var width := _targowa_front(Vector2(63.65, 0.24), Vector2(95.65, 4.43))
	var bays := kit_rhythm(0.67, width - 0.67, [0.8, 0.8, 1, 1.15, 1, 1.15, 1, 1.15, 1, 0.8, 0.8])
	for i in bays.size():
		var hw := 0.53 if i in [0, 1, 9, 10] else 0.68
		kit_tenement_window(bays[i], _g + 5.0, 1.68, hw, TARGOWA_PLAIN_FRAME,
				TARGOWA_PLAIN_WALL.darkened(0.21), Head.HOOD if i in [0, 1, 3, 7, 9, 10] else Head.LINTEL,
				TARGOWA_GLASS)
		kit_casements([bays[i]], _targowa_sills(8.35, 3.12, 2), 1.57, hw,
				TARGOWA_PLAIN_FRAME, TARGOWA_GLASS, Bars.MULLION, false)
	_kquad(0.1, width - 0.1, _g, _g + 4.07, 0.027, TARGOWA_PLAIN_ACCENT)
	var shops := kit_rhythm(0.6, width - 0.6, [1, 1, 1, 1, -1.15, 1, 1, 1])
	_targowa_shops(shops, 1.36, Color("#434958"), Color("#3f584c"))
	_face = 0.045
	kit_gateway(width * 0.549, _g + 0.04, 2.53, 1.18, Color("#a9a395"))
	_face = 0.0
	kit_ledge(0.12, width - 0.12, _g + 4.11, 0.18, TARGOWA_PLAIN_FRAME, 0.2)
	kit_ledge(0.12, width - 0.12, _g + 10.87, 0.17, Color("#998d79"), 0.18)
	kit_cornice(0.65, width - 0.65, _g + 14.82, Color("#978c79"), 0.22, 0.34)
	kit_shade(0.14, width - 0.14, _g + 14.34, 0.29, TARGOWA_PLAIN_WALL)
	for u: float in [bays[3], bays[7]]:
		for y: float in _targowa_sills(4.78, 3.35, 2):
			kit_balcony_run(u - 1.02, u + 1.02, y, Rail.SCREEN, TARGOWA_PLAIN_ACCENT,
					TARGOWA_PLAIN_WALL, 0.79, TARGOWA_PLAIN_WALL)
	_targowa_yard(Vector2(69.82, 16.57), Vector2(88.48, 18.18), Vector2.DOWN, 4, 5)
	_targowa_yard(Vector2(69.75, 16.56), Vector2(69.0, 52.0), Vector2.RIGHT, 4, 6)
	_targowa_yard(Vector2(88.5, 18.18), Vector2(85.9, 52.0), Vector2.LEFT, 4, 6)
	_targowa_yard(Vector2(69.05, 52.0), Vector2(85.85, 52.0), Vector2.UP, 4, 3)
	_targowa_yard(Vector2(62.0, 61.6), Vector2(91.35, 62.6), Vector2.DOWN, 3, 5)
	_targowa_chimneys([Vector3(73.0, 9.6, 17.8), Vector3(87.0, 11.6, 17.9),
			Vector3(66.0, 36.0, 16.3)], Color("#8c7763"))

	pavement = _targowa_point(Vector2(109.5, 6.5))
	_g = map.terrain_height(pavement.x, pavement.y)
	width = _targowa_front(Vector2(95.75, 4.45), Vector2(128.15, 8.86))
	bays = kit_rhythm(0.52, width - 0.52,
			[0.85, 1.2, 0.85, 0.85, 0.85, 0.85, 1, 1.4, 1, 0.85, 0.85, 0.85, 0.85, 1.2, 0.85])
	var trim := TARGOWA_GABLED_WALL.darkened(0.24)
	for i in bays.size():
		var major := i in [1, 7, 13]
		var u := bays[i]
		kit_casements([u], _targowa_sills(5.05, 3.19, 2), 1.7, 0.70 if major else 0.46,
				TARGOWA_GABLED_FRAME, TARGOWA_GLASS, Bars.MULLION, false, trim if major else Color.TRANSPARENT)
		kit_tenement_window(u, _g + 11.57, 1.28, 0.54 if major else 0.45,
				TARGOWA_GABLED_FRAME, trim, Head.ARCH if i in [0, 1, 2, 6, 7, 8, 12, 13, 14] else Head.LINTEL,
				TARGOWA_GLASS, Bars.MULLION)
	_kquad(0.08, width - 0.08, _g, _g + 4.11, 0.027, TARGOWA_GABLED_ACCENT)
	_targowa_shops(kit_rhythm(0.62, width - 0.62, [1, 1, 1.1, -1.2, 1.05, 1, 1, 1]),
			1.29, Color("#574c44"), Color("#655749"))
	_face = 0.045
	kit_gateway(width * 0.45, _g + 0.04, 2.45, 1.23, Color("#a48b72"))
	_face = 0.0
	kit_ledge(0.12, width - 0.12, _g + 4.09, 0.18, TARGOWA_GABLED_FRAME, 0.16)
	kit_ledge(0.12, width - 0.12, _g + 11.0, 0.14, trim, 0.16)
	kit_shade(0.12, width - 0.12, _g + 15.33, 0.30, TARGOWA_GABLED_WALL)
	for u: float in [bays[1], bays[7], bays[13]]:
		kit_balcony_run(u - 0.94, u + 0.94, _g + 8.01, Rail.SCREEN, TARGOWA_GABLED_ACCENT,
				TARGOWA_GABLED_WALL, 0.72, TARGOWA_GABLED_WALL)
	for fraction: float in [0.12, 0.5, 0.88]:
		_face = 0.05
		kit_tenement_window(width * fraction, _g + 15.76, 1.08, 0.57,
				TARGOWA_GABLED_FRAME, trim, Head.ARCH, TARGOWA_GLASS, Bars.MULLION)

	width = _targowa_front(Vector2(128.15, 8.86), Vector2(127.0, 22.0), Vector2.RIGHT)
	kit_casements(kit_rhythm(0.55, width - 0.4, [-1.7, 1, 1]), _targowa_sills(5.1, 3.22, 3), 1.69,
			0.64, TARGOWA_GABLED_FRAME, TARGOWA_GLASS, Bars.MULLION, true)
	width = _targowa_front(Vector2(127.0, 22.0), Vector2(124.65, 59.6), Vector2.RIGHT)
	kit_casements(kit_rhythm(1.2, width - 1.1, [-1, 1, 1, 1, -0.8]), _targowa_sills(4.81, 3.18, 3), 1.54,
			0.63, TARGOWA_GABLED_FRAME, TARGOWA_GLASS, Bars.MULLION, false)
	_targowa_yard(Vector2(101.06, 19.45), Vector2(121.20, 21.43), Vector2.DOWN, 4, 5)
	_targowa_yard(Vector2(101.0, 19.44), Vector2(99.3, 57.0), Vector2.RIGHT, 4, 6)
	_targowa_yard(Vector2(121.3, 21.43), Vector2(118.8, 59.0), Vector2.LEFT, 4, 6)
	_targowa_yard(Vector2(99.36, 57.0), Vector2(118.73, 59.0), Vector2.UP, 4, 4)
	_targowa_yard(Vector2(91.4, 59.6), Vector2(124.2, 64.2), Vector2.DOWN, 3, 5)
	_targowa_chimneys([Vector3(104.0, 13.2, 18.0), Vector3(120.0, 15.1, 18.0)],
			Color("#977460"))


## Stacks are positioned in the surveyed plan. Their bases sit inside the pitched roof.
func _targowa_chimneys(stacks: Array, colour: Color) -> void:
	kit_front(TARGOWA_EAST_ORIGIN, TARGOWA_EAST_ORIGIN + TARGOWA_EAST_AXIS)
	for stack: Vector3 in stacks:
		kit_chimney(stack.x, -stack.y, _g + stack.z, 2.15, colour, 0.88)


# --- Ząbkowska, Brzeska to Markowska (docs/landmarks/specs/zabkowska_east_*.md) ---------------------

const ZABKOWSKA_EAST_ORIGIN := Vector2(1140.0, -2151.0)
const ZABKOWSKA_EAST_AXIS := Vector2(0.901, -0.4338)
const ZABKOWSKA_EAST_GREEN := Color("#698979")
const ZABKOWSKA_EAST_SLATE := Color("#60616a")

## Interior points select the same unnamed outlines from the full map and the sector index.
const ZABKOWSKA_EAST_OUTLINES := {
	"zabkowska_east_north": [Vector2(1179.48, -2188.87), Vector2(1199.83, -2234.19),
		Vector2(1218.29, -2241.97), Vector2(1238.48, -2246.14), Vector2(1240.95, -2231.79)],
	"zabkowska_east_south_brzeska": [Vector2(1191.96, -2156.04)],
	"zabkowska_east_south_middle": [Vector2(1256.80, -2185.04)],
	"zabkowska_east_south_markowska": [Vector2(1294.14, -2199.68), Vector2(1317.56, -2210.96),
		Vector2(1352.34, -2203.29), Vector2(1312.39, -2194.05), Vector2(1310.05, -2187.37)],
}

## Concave shells can have OSM or LoD2 centres in a yard. Suppress those centre points only.
const ZABKOWSKA_EAST_COURT_CENTRES := {
	"zabkowska_east_north": Rect2(1229.7, -2226.9, 2.0, 1.8),
	"zabkowska_east_south_brzeska": Rect2(1195.8, -2147.4, 2.0, 4.0),
	"zabkowska_east_south_middle": Rect2(1265.8, -2162.1, 1.8, 1.8),
}


func _find_zabkowska_east() -> void:
	for key: String in ZABKOWSKA_EAST_OUTLINES:
		var outlines: Array[PackedVector2Array] = []
		var anchors: Array = ZABKOWSKA_EAST_OUTLINES[key]
		for anchor: Vector2 in anchors:
			var ring := _outline_at(anchor)
			if ring.size() < 3 or ring in outlines:
				break
			outlines.append(ring)
		if outlines.size() != anchors.size():
			continue
		if ZABKOWSKA_EAST_COURT_CENTRES.has(key):
			var court: Rect2 = ZABKOWSKA_EAST_COURT_CENTRES[key]
			outlines.append(_pts([court.position.x, court.position.y, court.end.x, court.position.y,
				court.end.x, court.end.y, court.position.x, court.end.y]))
		_add_site(key, outlines)
		sites[-1]["quiet"] = true


func _build_zabkowska_east(site: Dictionary) -> void:
	kit_front(ZABKOWSKA_EAST_ORIGIN, ZABKOWSKA_EAST_ORIGIN + ZABKOWSKA_EAST_AXIS)
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	match site["key"]:
		"zabkowska_east_north":
			_zabkowska_east_north()
			_zabkowska_east_north_dress()
		"zabkowska_east_south_brzeska":
			_zabkowska_east_brzeska()
			_zabkowska_east_brzeska_dress()
		"zabkowska_east_south_middle":
			_zabkowska_east_middle(site["zone"][0])
			_zabkowska_east_middle_dress()
		"zabkowska_east_south_markowska":
			_zabkowska_east_markowska()
			_zabkowska_east_markowska_dress()


## Roof on four corners. The first edge runs along the ridge.
func _zabkowska_east_hip(ring: PackedVector2Array, eave: float, ridge_y: float, roof: Color,
		hip: float = 0.19, mansard := false) -> void:
	var start := ring[0].lerp(ring[3], 0.5)
	var end := ring[1].lerp(ring[2], 0.5)
	var left := start.lerp(end, hip)
	var right := end.lerp(start, hip)
	var half_ridge := (ring[3] - ring[0]).normalized() * 0.15
	var ridge := PackedVector2Array([left - half_ridge, right - half_ridge,
		right + half_ridge, left + half_ridge])
	var slope_foot := ring
	var slope_y := eave
	if mansard:
		var shoulder := PackedVector2Array()
		for i in ring.size():
			shoulder.append(ring[i].lerp(ridge[i], 0.37))
		slope_y = lerpf(eave, ridge_y, 0.68)
		_frustum(ring, _g + eave, shoulder, _g + slope_y, roof.darkened(0.08))
		slope_foot = shoulder
	_frustum(slope_foot, _g + slope_y, ridge, _g + ridge_y, roof, roof.darkened(0.07))


func _zabkowska_east_range(plan: Array, eave: float, ridge: float, wall: Color, roof: Color,
		hip: float = 0.19, mansard := false) -> void:
	var ring := _lpoly(plan)
	_prism(ring, _g - 1.0, _g + eave, wall, roof if ridge == eave else Color.TRANSPARENT)
	if ridge > eave:
		_zabkowska_east_hip(ring, eave, ridge, roof, hip, mansard)
	_collide(ring)


func _zabkowska_east_north() -> void:
	var wall := Color("#d2cdc1")
	var roof := ZABKOWSKA_EAST_GREEN
	var corner := _lpoly([[30.10, -11.30], [31.70, -11.18], [62.95, -12.52], [62.87, -23.85],
		[41.45, -22.26], [40.82, -38.27], [28.65, -38.19], [29.30, -15.00],
		[29.47, -12.65]])
	_prism(corner, _g - 1.0, _g + 17.5, wall, roof)
	_collide(corner)
	# Rounded street prow at Brzeska, above the recessed ground entrance.
	var prow := _lpoly([[29.65, -14.88], [35.2, -14.91], [35.22, -11.07], [34.23, -9.94],
		[32.32, -9.29], [30.54, -9.70], [29.32, -11.05], [29.02, -12.82]])
	_prism(prow, _g + 3.55, _g + 19.55, wall, Color.TRANSPARENT)
	_frustum(prow, _g + 19.55, _ring_out(prow, -0.42), _g + 20.45, roof, roof)
	_zabkowska_east_hip(_lpoly([[30.10, -11.30], [62.95, -12.52], [62.87, -23.85],
		[29.65, -22.30]]), 17.5, 21.1, roof, 0.19, true)
	_zabkowska_east_hip(_lpoly([[29.64, -22.41], [28.70, -38.18], [40.81, -38.26],
		[41.41, -22.43]]), 17.5, 20.7, roof, 0.19, true)
	_zabkowska_east_range([[33.25, -38.04], [63.52, -38.94], [62.87, -53.22], [33.11, -51.88]],
		18.0, 22.1, wall, roof, 0.19, true)

	# The rebuilt house fronts sit beneath the recessed mid levels and the continuous green crown.
	var street := _lpoly([[63.21, -12.62], [88.85, -12.17], [88.92, -14.18], [119.2, -14.52],
		[119.3, -13.71], [142.87, -12.71], [142.96, -10.93], [151.94, -10.65],
		[152.12, -23.62], [122.20, -24.45], [91.00, -24.99], [63.14, -23.88]])
	_prism(street, _g - 1.0, _g + 11.2, wall, Color.TRANSPARENT)
	_collide(street)
	var upper_street := _lpoly([[63.21, -12.62], [88.85, -12.17], [89.02, -12.03], [119.2, -12.30],
		[121.23, -11.70], [142.87, -12.71], [142.96, -10.93], [151.94, -10.65],
		[152.12, -23.62], [122.20, -24.45], [91.00, -24.99], [63.14, -23.88]])
	_prism(upper_street, _g + 11.2, _g + 18.5, wall, roof)
	_soffit(upper_street, _g + 11.2, wall.darkened(0.15))
	_zabkowska_east_range([[87.8, -12.25], [110.65, -12.42], [111.12, -15.9], [87.77, -15.83]],
		4.7, 6.7, Color("#c1b7a4"), Color("#73847b"))
	_zabkowska_east_range([[133.4, -11.12], [150.88, -10.53], [150.85, -14.62], [133.39, -14.83]],
		4.7, 6.5, Color("#c1b7a4"), Color("#73847b"))
	var west_crown := _lpoly([[63.21, -12.62], [91.00, -12.56], [90.94, -24.90], [63.14, -23.88]])
	var mid_crown := _lpoly([[91.08, -12.73], [121.18, -12.20], [121.25, -24.46], [91.05, -24.91]])
	var east_crown := _lpoly([[121.28, -12.25], [151.94, -10.65], [152.02, -23.59], [121.32, -24.46]])
	_prism(west_crown, _g + 18.49, _g + 19.5, wall, Color.TRANSPARENT)
	_prism(mid_crown, _g + 18.49, _g + 21.5, wall, Color.TRANSPARENT)
	_prism(east_crown, _g + 18.49, _g + 22.3, wall, Color.TRANSPARENT)
	_zabkowska_east_hip(west_crown, 19.5, 23.2, roof, 0.13, true)
	_zabkowska_east_hip(mid_crown, 21.5, 25.1, roof, 0.12, true)
	_zabkowska_east_hip(east_crown, 22.3, 26.5, roof, 0.12, true)

	# The arc is broken into three roof ranges around the east court.
	_zabkowska_east_range([[151.95, -11.00], [156.21, -27.21], [148.07, -33.66], [141.19, -22.80]],
		21.6, 25.4, wall, roof, 0.19, true)
	_zabkowska_east_range([[156.3, -27.32], [166.77, -31.84], [163.69, -41.62], [148.14, -33.76]],
		22.0, 26.1, wall, roof)
	_zabkowska_east_range([[166.87, -31.94], [173.43, -11.85], [185.9, -11.48], [173.15, -42.91],
		[163.79, -41.73]], 22.3, 22.3, wall, roof)
	_zabkowska_east_hip(_lpoly([[173.14, -42.89], [185.86, -11.51], [173.47, -11.86],
		[163.81, -41.70]]), 22.3, 26.0, roof, 0.19, true)
	for head: Vector4 in [Vector4(35.7, -17.2, 18.0, 22.3), Vector4(52.5, -46.3, 18.5, 22.7),
			Vector4(69.2, -17.8, 20.0, 23.9), Vector4(115.1, -18.3, 21.9, 26.0),
			Vector4(140.2, -16.8, 23.0, 27.0), Vector4(169.9, -36.4, 22.9, 26.4)]:
		_prism(_lrect(Rect2(head.x - 2.45, head.y - 2.6, 4.9, 5.2)), _g + head.z,
			_g + head.w, wall, Color("#55575b"))

	# Two old grey-roofed houses end at the white link of the modern court wing.
	var brick := Color("#9b6752")
	var rear := Color("#b9ad9e")
	var slate := ZABKOWSKA_EAST_SLATE
	_zabkowska_east_range([[79.12, -54.49], [101.66, -55.47], [102.57, -42.40], [79.69, -41.31]],
		15.8, 19.0, rear, slate, 0.12)
	_zabkowska_east_range([[101.73, -55.49], [121.09, -54.40], [121.79, -41.06], [102.66, -42.42]],
		17.2, 20.2, brick, slate, 0.11)
	_zabkowska_east_range([[121.33, -53.16], [137.70, -52.52], [137.20, -34.76], [122.03, -35.10]],
		19.1, 23.0, wall, roof, 0.28, true)
	_zabkowska_east_range([[121.99, -35.03], [123.52, -24.53], [130.46, -24.26], [130.67, -34.91]],
		18.5, 21.4, wall, roof, 0.16, true)


func _zabkowska_east_brzeska() -> void:
	var blue := Color("#8a9aa2")
	var sage := Color("#91a096")
	var roof := Color("#555b65")
	var west := _lpoly([[12.28, 18.10], [15.90, 12.87], [37.75, 12.88], [37.75, 24.96],
		[27.25, 25.01], [32.76, 44.88], [20.15, 45.73]])
	_prism(west, _g - 1.0, _g + 22.6, blue, roof)
	_collide(west)
	_zabkowska_east_hip(_lpoly([[12.47, 18.15], [20.24, 45.51], [32.54, 44.78], [24.65, 17.79]]),
		22.6, 26.6, roof)
	_zabkowska_east_hip(_lpoly([[16.02, 12.92], [37.72, 12.92], [37.72, 24.82], [25.14, 24.90]]),
		22.6, 27.4, roof, 0.16)
	_zabkowska_east_range([[37.81, 12.91], [69.65, 12.92], [69.62, 24.83], [37.81, 24.98]],
		23.0, 28.2, sage, roof, 0.13)
	var east := _lpoly([[69.71, 12.93], [81.66, 12.93], [83.13, 14.30], [83.07, 43.63],
		[70.38, 43.09], [70.74, 24.84], [69.71, 24.88]])
	var yard_roof := Color("#746660")
	_prism(east, _g - 1.0, _g + 22.0, Color("#b5a08a"), yard_roof)
	_collide(east)
	_zabkowska_east_hip(_lpoly([[70.01, 14.0], [70.44, 42.97], [83.02, 43.53], [83.03, 14.32]]),
		22.0, 26.1, yard_roof)
	for head: Vector2 in [Vector2(23.5, 16.3), Vector2(49.2, 16.4), Vector2(65.7, 16.0)]:
		_prism(_lrect(Rect2(head.x - 2.46, head.y - 1.12, 4.92, 3.32)), _g + 22.4,
			_g + 27.8, blue, roof.darkened(0.05))


func _zabkowska_east_middle(outline: PackedVector2Array) -> void:
	var wall := Color("#d0c7b8")
	var roof := Color("#688b76")
	_prism(outline, _g - 1.0, _g + 21.0, wall, roof)
	_collide(outline)
	var west_tower := _lpoly([[94.1, 13.15], [99.4, 13.3], [100.12, 14.29], [100.08, 18.15],
		[93.97, 17.98]])
	_prism(west_tower, _g + 20.0, _g + 23.3, wall, Color.TRANSPARENT)
	_frustum(west_tower, _g + 23.3, _ring_out(west_tower, -0.92), _g + 25.65, roof, roof)
	var west_front := _lpoly([[93.95, 13.0], [122.14, 13.87], [122.14, 26.94], [104.10, 26.43],
		[102.13, 24.04], [93.59, 24.03]])
	_prism(west_front, _g + 20.99, _g + 21.2, wall, roof)
	_zabkowska_east_hip(_lpoly([[93.95, 13.0], [122.14, 13.87], [122.14, 24.79], [93.59, 24.03]]),
		21.2, 24.6, roof, 0.19, true)
	var east_front := _lpoly([[122.22, 13.87], [149.92, 14.80], [151.36, 27.91], [122.22, 26.94]])
	_prism(east_front, _g + 20.99, _g + 22.2, wall, Color.TRANSPARENT)
	_zabkowska_east_hip(east_front, 22.2, 25.5, roof, 0.18, true)
	_zabkowska_east_hip(_lpoly([[136.52, 27.49], [135.84, 53.47], [142.93, 51.59], [143.71, 27.82]]),
		21.0, 24.1, roof, 0.19, true)

	var rear_bar := _lpoly([[83.85, 72.99], [143.69, 59.88], [142.92, 52.90], [82.31, 63.29]])
	_prism(rear_bar, _g + 20.72, _g + 22.0, wall, Color.TRANSPARENT)
	_zabkowska_east_hip(rear_bar, 22.0, 25.5, roof, 0.13, true)
	var west_finger := _lpoly([[88.60, 72.01], [95.27, 103.34], [107.52, 100.73], [101.43, 73.36]])
	_prism(west_finger, _g + 20.96, _g + 21.8, wall, Color.TRANSPARENT)
	_zabkowska_east_hip(west_finger, 21.8, 25.3, roof, 0.19, true)
	var east_finger := _lpoly([[132.18, 66.93], [138.12, 94.38], [150.48, 91.79], [143.96, 60.10]])
	_prism(east_finger, _g + 20.96, _g + 23.0, wall, Color.TRANSPARENT)
	_zabkowska_east_hip(east_finger, 23.0, 26.9, roof, 0.19, true)
	for head: Vector4 in [Vector4(127.0, 19.8, 22.25, 26.6), Vector4(112.4, 65.4, 22.15, 26.3),
			Vector4(99.0, 91.0, 22.0, 25.9), Vector4(141.7, 81.0, 23.4, 28.4)]:
		_prism(_lrect(Rect2(head.x - 2.35, head.y - 3.05, 4.7, 6.1)), _g + head.z,
			_g + head.w, wall, Color("#777377"))


func _zabkowska_east_markowska() -> void:
	var grey := Color("#b4aa96")
	var salmon := Color("#c3a38e")
	var wall := Color("#cbc9c3")
	var roof := Color("#777b7e")
	_zabkowska_east_range([[150.05, 14.85], [170.07, 15.29], [170.84, 30.43], [151.54, 28.15]],
		17.7, 20.9, grey, ZABKOWSKA_EAST_SLATE, 0.22)
	_zabkowska_east_range([[165.65, 30.60], [168.12, 50.83], [173.20, 51.88], [170.84, 30.55]],
		11.3, 13.1, grey.darkened(0.10), ZABKOWSKA_EAST_SLATE)
	_zabkowska_east_range([[170.14, 15.32], [201.84, 17.28], [202.59, 30.16], [170.90, 30.42]],
		17.6, 19.0, salmon, Color("#66666b"), 0.08)
	_zabkowska_east_range([[172.10, 31.10], [175.18, 30.46], [176.20, 42.03], [173.26, 42.90]],
		3.8, 3.8, grey, roof)

	# The 2024 corner was built after this area's LoD2 survey. The roofline follows the 2026 photos.
	var new_wing := _lpoly([[201.92, 17.28], [218.21, 18.15], [220.25, 19.93], [219.57, 85.82],
		[206.59, 88.43], [205.81, 84.63], [205.19, 72.63], [207.10, 71.99],
		[207.03, 30.44], [202.66, 30.19]])
	var attic := _ring_out(new_wing, -0.82)
	_prism(new_wing, _g - 1.0, _g + 3.5, Color("#555657"), Color.TRANSPARENT)
	_prism(new_wing, _g + 3.5, _g + 17.0, wall, roof)
	_prism(attic, _g + 17.0, _g + 20.2, wall.lightened(0.04), roof)
	_collide(new_wing)

	# The reconstructed wing and its two low links leave the street court open.
	var inner := _lpoly([[172.47, 43.15], [177.01, 42.50], [178.47, 43.66], [180.00, 42.01],
		[195.87, 39.96], [197.75, 41.32], [199.29, 39.14], [207.00, 38.57],
		[207.04, 50.99], [174.10, 55.51]])
	_prism(inner, _g - 1.0, _g + 17.1, wall.darkened(0.08), roof)
	_collide(inner)
	_zabkowska_east_hip(_lpoly([[174.02, 45.00], [206.96, 40.41], [206.94, 50.91], [174.10, 55.41]]),
		17.1, 18.5, roof)
	_zabkowska_east_range([[173.88, 55.61], [176.24, 74.34], [186.92, 72.14], [184.94, 53.87]],
		16.2, 17.7, wall.darkened(0.08), roof)
	var rear := _lpoly([[163.81, 76.88], [205.02, 68.71], [205.81, 84.63], [166.99, 92.29]])
	_prism(rear, _g - 1.0, _g + 18.0, wall.darkened(0.05), roof)
	_collide(rear)


const ZABKOWSKA_EAST_WALL := Color("#d2cdc1")
const ZABKOWSKA_EAST_FRAME := Color("#eeeae0")
const ZABKOWSKA_EAST_GLASS := Color("#59666c")
const ZABKOWSKA_EAST_RAIL := Color("#7d645d")
const ZABKOWSKA_EAST_SHOP := Color("#58514a")


## Set a street edge from the surveyed range coordinates. Bays below keep the order from a to b
## even when the kit turns the frame to face the pavement.
func _zabkowska_east_edge(a: Vector2, b: Vector2, out: Vector2) -> float:
	var along := ZABKOWSKA_EAST_AXIS.normalized()
	var across := Vector2(-along.y, along.x)
	var from := ZABKOWSKA_EAST_ORIGIN + along * a.x + across * a.y
	var to := ZABKOWSKA_EAST_ORIGIN + along * b.x + across * b.y
	return kit_front_out(from, to, along * out.x + across * out.y)


func _zabkowska_east_face(a: Vector2, b: Vector2, out: Vector2, rhythm: Array, sills: Array,
		look: Dictionary = {}) -> void:
	var width := _zabkowska_east_edge(a, b, out)
	var forward := _a.dot((b - a).rotated(ZABKOWSKA_EAST_AXIS.angle())) > 0.0
	var ordered := rhythm.duplicate()
	if not forward:
		ordered.reverse()
	var margin := minf(0.48, width * 0.1)
	var bays := kit_rhythm(margin, width - margin, ordered)
	if not forward:
		bays.reverse()
	var wall: Color = look.get("wall", ZABKOWSKA_EAST_WALL)
	var frame: Color = look.get("frame", ZABKOWSKA_EAST_FRAME)
	var accent: Color = look.get("accent", ZABKOWSKA_EAST_RAIL)
	var hw: float = look.get("hw", 0.63)
	var pane_h: float = look.get("pane_h", 1.40)
	var runs: Array = look.get("runs", [])
	var loggias: Array = look.get("loggias", [])
	var oriels: Array = look.get("oriels", [])
	var head_row: int = look.get("head_row", -1)
	var rail: int = look.get("rail", Rail.SCREEN)
	var flat_top: bool = look.get("flat_top", false)
	kit_face(look.get("offset", 0.0))
	kit_night("flats_warm")
	kit_flat(6.0)
	for col in bays.size():
		var u := bays[col]
		for row in sills.size():
			var y := _g + float(sills[row])
			if col in oriels and row in [1, 2, 3, 4]:
				continue
			if col in loggias:
				var opening_h := pane_h + 0.74
				if row + 1 < sills.size():
					opening_h = minf(opening_h, float(sills[row + 1]) - float(sills[row]) - 0.10)
				kit_loggia(u, y - 0.52, opening_h, hw + 0.29, rail, accent, wall, ZABKOWSKA_EAST_GLASS)
			elif row == head_row:
				kit_tenement_window(u, y, pane_h, hw, frame, accent, Head.LINTEL, ZABKOWSKA_EAST_GLASS, Bars.MULLION)
			elif flat_top and row == sills.size() - 1:
				kit_panes([u], [y], hw * 2.0, pane_h, ZABKOWSKA_EAST_GLASS)
			else:
				var bars: int = look.get("base_bars", Bars.NONE) if row == 0 else Bars.NONE
				kit_casement(u, y, pane_h, hw, frame, ZABKOWSKA_EAST_GLASS, bars, bars != Bars.NONE)
			if col in runs:
				var half_run: float = look.get("half_run", 0.97)
				kit_balcony_run(u - half_run, u + half_run, y - 0.57, rail, accent, wall.lightened(0.04),
					look.get("depth", 0.9))
				kit_shade(u - half_run, u + half_run, y - 0.77, 0.25, wall)
		if col in oriels:
			kit_oriel(u, _g + 7.85, _g + 20.55, 0.94, wall.lightened(0.07), frame, ZABKOWSKA_EAST_GLASS, 3.17)
	if look.has("eave"):
		kit_shade(margin, width - margin, _g + float(look["eave"]), look.get("shade_h", 0.29), wall)
	if look.has("stair"):
		var pos: float = look["stair"]
		kit_night("glass_lantern")
		kit_stair_strip(width * (pos if forward else 1.0 - pos), _g + 4.15,
			_g + float(look.get("stair_top", 18.3)), 0.36, accent, Color("#7a8588"), 3.05)
	kit_night("office_rows")
	var shops: Array = look.get("shops", [])
	var shop_top: float = look.get("shop_top", 2.9)
	var shop_hw: float = look.get("shop_hw", 1.30)
	var shop_glass := Color("#536369")
	var warm_shop: int = look.get("warm", -1)
	for i in shops.size():
		var fraction: float = shops[i]
		var u := width * (fraction if forward else 1.0 - fraction)
		kit_shopfront(u, _g + 0.15, _g + shop_top, shop_hw,
			look.get("shop_frame", ZABKOWSKA_EAST_SHOP), shop_glass, accent.darkened(0.22))
		# The stock shopfront lights its door and display together. Keep the door and the other
		# shop displays dark so each site has one scheduled warm pane.
		kit_panes([u + shop_hw * 0.70 - 0.02], [_g + 0.20], shop_hw * 0.60 - 0.12,
			shop_top - 0.28, shop_glass, 0.09, false)
		if i == warm_shop:
			var grade := _g
			_g += 0.50
			kit_lobby(u - shop_hw + 0.08, u + shop_hw * 0.4 - 0.04, shop_top - 0.58,
				Color("#ac8f6d"), true)
			_g = grade
		else:
			kit_panes([u - shop_hw * 0.30 + 0.02], [_g + 0.60], shop_hw * 1.40 - 0.12,
				shop_top - 0.68, shop_glass, 0.09, false)
	if look.has("gate"):
		var fraction: float = look["gate"]
		kit_gateway(width * (fraction if forward else 1.0 - fraction), _g + 0.10,
			look.get("gate_h", 2.75), look.get("gate_hw", 1.22), accent, look.get("arched", false))


func _zabkowska_east_plain(a: Vector2, b: Vector2, out: Vector2, count: int, levels: Array,
		stair := false) -> void:
	var width := _zabkowska_east_edge(a, b, out)
	kit_night("flats_warm")
	kit_flat(6.0)
	var sills: Array = []
	for level: float in levels:
		sills.append(_g + level)
	kit_panes(_spread(0.85, width - 0.85, count), sills, 1.01, 1.33, ZABKOWSKA_EAST_GLASS)
	if stair:
		kit_night("glass_lantern")
		kit_stair_strip(width - 0.65, _g + 4.0, _g + 16.8, 0.25, Color("#7e776e"), Color("#737d82"), 3.2)


## Small roof dormers use the same shallow casement as the levels below. The body starts inside
## the steep pitch and the cap is inset, so the row reads at the overhead driving angle.
func _zabkowska_east_dormers(positions: Array, out: Vector2, roof: Color) -> void:
	for pos: Vector3 in positions:
		var centre := Vector2(pos.x, pos.y)
		_zabkowska_east_edge(centre - Vector2(0.59, 0), centre + Vector2(0.59, 0), out)
		var body := _lrect(Rect2(0.0, -1.16, 1.18, 1.16))
		var cap := _lrect(Rect2(0.12, -1.05, 0.94, 0.85))
		_prism(body, _g + pos.z - 0.95, _g + pos.z + 0.88, Color("#a7afa1"), Color.TRANSPARENT)
		_frustum(body, _g + pos.z + 0.88, cap, _g + pos.z + 1.26, roof, roof)
		kit_night("flats_warm")
		kit_casement(0.59, _g + pos.z + 0.10, 0.65, 0.36, ZABKOWSKA_EAST_FRAME,
			ZABKOWSKA_EAST_GLASS, Bars.NONE, false)


func _zabkowska_east_north_dress() -> void:
	var rows := [4.75, 7.83, 10.89, 13.98, 15.97]
	var upper := [5.2, 8.35, 11.5, 14.62, 17.75]
	_zabkowska_east_face(Vector2(28.72, -36.88), Vector2(29.30, -15.00), Vector2.LEFT,
		[1.3, 1, 0.9, 1.2, 1, 1.1, 1.5], rows, {"eave": 17.35, "pane_h": 1.22})
	_zabkowska_east_face(Vector2(30.54, -9.70), Vector2(32.32, -9.29), Vector2.DOWN,
		[1], rows, {"runs": [0], "half_run": 0.95, "hw": 0.60, "depth": 0.96, "rail": Rail.GLASS})
	_zabkowska_east_face(Vector2(31.70, -11.18), Vector2(62.95, -12.52), Vector2.DOWN,
		[1.7, 1, 1.05, 1, 0.85, 1.1, 1, 1.25, 1, 1.7], rows,
		{"loggias": [8], "flat_top": true, "accent": Color("#7a6c67"), "shops": [0.22, 0.39, 0.53, 0.67, 0.81],
			"warm": 2, "shop_frame": Color("#617664"), "shop_hw": 1.53, "pane_h": 1.22})
	_zabkowska_east_face(Vector2(63.21, -12.62), Vector2(88.85, -12.17), Vector2.DOWN,
		[1.4, 1, 1.1, 0.9, 1.15, 1, 1.1, 1.2, 1.45], upper,
		{"loggias": [0], "flat_top": true, "gate": 0.54, "gate_hw": 1.48,
			"shops": [0.12, 0.28, 0.72, 0.88], "shop_hw": 1.47})
	var narrow := [1.4, 1, 1.1, 1, 0.95, 1, -0.8, 1, 1.2, 1, 1.35]
	_zabkowska_east_face(Vector2(88.92, -14.18), Vector2(119.2, -14.52), Vector2.DOWN,
		narrow, [7.13, 9.33], {"wall": Color("#c1b7a4"), "pane_h": 1.18})
	_zabkowska_east_face(Vector2(89.02, -12.03), Vector2(119.2, -12.30), Vector2.DOWN,
		narrow, [12.23, 15.5], {"eave": 18.12})
	_zabkowska_east_face(Vector2(91.08, -12.73), Vector2(121.18, -12.20), Vector2.DOWN,
		narrow, [19.0], {"pane_h": 1.22})
	_zabkowska_east_face(Vector2(87.8, -12.25), Vector2(110.65, -12.42), Vector2.DOWN,
		[1.04, 1, 1.07, 0.9, 1.1, -1.08], [1.18],
		{"base_bars": Bars.MULLION, "frame": Color("#758776"), "accent": Color("#877d6b"),
			"pane_h": 2.25, "hw": 0.82, "gate": 0.89, "gate_hw": 0.67})
	_zabkowska_east_face(Vector2(133.4, -11.12), Vector2(150.88, -10.53), Vector2.DOWN,
		[1.2, 1, 0.9, 1, 1.25], [1.14],
		{"head_row": 0, "frame": Color("#798979"), "accent": Color("#9c9080"), "pane_h": 2.17, "hw": 0.73})
	_zabkowska_east_face(Vector2(121.23, -11.70), Vector2(142.87, -12.71), Vector2.DOWN,
		[1.45, 1, 0.95, 1.2, 1, 0.9, 1.1, 1.2], [12.02, 15.16, 17.82],
		{"loggias": [0, 7]})
	_zabkowska_east_face(Vector2(121.28, -12.25), Vector2(151.94, -10.65), Vector2.DOWN,
		[1.45, 1, 0.95, 1.2, 1, 0.9, 1.1, 1.2, 1.15, 1, 1.3], [20.10], {"flat_top": true})
	_zabkowska_east_face(Vector2(142.96, -10.93), Vector2(151.94, -10.65), Vector2.DOWN,
		[1.2, 1, 1.3], [7.42, 10.12, 12.98, 16.12], {"pane_h": 1.17})
	_zabkowska_east_face(Vector2(173.43, -11.85), Vector2(185.9, -11.48), Vector2.DOWN,
		[1.1, 1, 1.15, 1.3], [4.8, 7.86, 10.99, 14.13, 17.30, 20.40],
		{"loggias": [0], "eave": 22.26, "shade_h": 0.19})
	_zabkowska_east_face(Vector2(173.15, -42.91), Vector2(185.9, -11.48), Vector2.RIGHT,
		[1.4, 1, 1.15, 0.9, 1, 1.15, 1, 1.1], [4.8, 7.86, 10.99, 14.13, 17.30, 20.40],
		{"stair": 0.96, "eave": 22.26, "shade_h": 0.19})
	_zabkowska_east_plain(Vector2(64.1, -23.92), Vector2(90.94, -24.90), Vector2.UP,
		5, [5.2, 8.4, 11.55, 14.7, 17.77], true)
	_zabkowska_east_plain(Vector2(79.69, -41.31), Vector2(102.57, -42.40), Vector2.DOWN,
		4, [4.67, 7.93, 11.15, 14.15])
	_zabkowska_east_plain(Vector2(33.11, -51.88), Vector2(62.87, -53.22), Vector2.UP,
		4, [6.10, 9.25, 12.40])
	_zabkowska_east_face(Vector2(119.3, -13.71), Vector2(142.87, -12.71), Vector2.DOWN,
		[], [], {"shops": [0.19, 0.38], "shop_hw": 1.42})
	_zabkowska_east_dormers([Vector3(42.4, -13.14, 18.75), Vector3(51.0, -13.58, 18.8),
		Vector3(68.2, -14.0, 20.55), Vector3(98.8, -14.17, 22.62)], Vector2.DOWN, ZABKOWSKA_EAST_GREEN)


func _zabkowska_east_brzeska_dress() -> void:
	var blue := Color("#8a9aa2")
	var sage := Color("#91a096")
	var gold := Color("#a48259")
	var rows := [4.94, 8.07, 11.19, 14.30, 17.43, 20.42]
	_zabkowska_east_face(Vector2(15.90, 12.87), Vector2(37.75, 12.88), Vector2.UP,
		[1.4, 1, 1, 1.2, 1.4, 1, 0.95], rows,
		{"wall": blue, "accent": gold, "loggias": [4], "shops": [0.17, 0.36, 0.61, 0.83],
			"shop_hw": 1.60, "shop_frame": gold, "warm": 2, "base_bars": Bars.CROSS, "eave": 22.52})
	_zabkowska_east_face(Vector2(37.81, 12.91), Vector2(69.65, 12.92), Vector2.UP,
		[1.15, 1, 1.12, 0.92, 1.15, 1, 1.18, 0.95, 1.35], rows,
		{"wall": sage, "accent": Color("#6c796c"), "shops": [0.10, 0.24, 0.36, 0.72, 0.87],
			"gate": 0.53, "gate_hw": 1.85, "gate_h": 3.35, "base_bars": Bars.CROSS, "eave": 22.7})
	_zabkowska_east_face(Vector2(69.71, 12.93), Vector2(81.66, 12.93), Vector2.UP,
		[1.1, 1.3, 0.9, 1.05], rows, {"wall": Color("#b5a08a"), "shops": [0.20, 0.72], "eave": 21.8})
	_zabkowska_east_face(Vector2(12.28, 18.10), Vector2(20.15, 45.73), Vector2.LEFT,
		[1.45, 1, 1, 1.5, 1, 0.95, 1.2], rows,
		{"wall": blue, "accent": gold, "runs": [2], "base_bars": Bars.MULLION, "shop_hw": 1.45,
			"shops": [0.15, 0.36, 0.57, 0.82], "eave": 22.3})
	_zabkowska_east_face(Vector2(12.28, 18.10), Vector2(15.90, 12.87), Vector2.LEFT,
		[-1], [], {"stair": 0.5, "stair_top": 21.9, "accent": gold, "shops": [0.50], "shop_hw": 1.37})
	_zabkowska_east_plain(Vector2(37.81, 24.98), Vector2(69.62, 24.83), Vector2.DOWN,
		7, [5.1, 8.3, 11.4, 14.55, 17.75, 20.55])
	_zabkowska_east_plain(Vector2(27.25, 25.01), Vector2(32.76, 44.88), Vector2.RIGHT,
		4, [5.0, 8.2, 11.35, 14.5, 17.66])
	_zabkowska_east_plain(Vector2(70.74, 24.84), Vector2(70.38, 43.09), Vector2.LEFT,
		4, [5.1, 8.3, 11.4, 14.55, 17.75])
	_zabkowska_east_plain(Vector2(83.13, 14.30), Vector2(83.07, 43.63), Vector2.RIGHT,
		6, [5.1, 8.3, 11.4, 14.55, 17.75, 20.38])
	var width := _zabkowska_east_edge(Vector2(37.81, 12.91), Vector2(69.65, 12.92), Vector2.UP)
	kit_ledge(0.42, width - 0.42, _g + 22.72, 0.18, Color("#9c755d"), 0.19)
	_zabkowska_east_edge(Vector2(15.90, 12.87), Vector2(69.65, 12.92), Vector2.DOWN)
	for u: float in [12.2, 24.9, 31.0, 40.4, 50.8]:
		kit_chimney(u, 5.2, _g + 25.4, 1.35, Color("#8a807a"), 0.86)


func _zabkowska_east_middle_dress() -> void:
	var wall := Color("#d0c7b8")
	var ochre := Color("#988459")
	var rows := [4.70, 7.88, 11.06, 14.24, 17.42, 19.35]
	_zabkowska_east_face(Vector2(93.89, 12.91), Vector2(122.11, 13.80), Vector2.UP,
		[1.3, 1, 1.45, 1, 0.95, 1.4, 1, 1.2], rows,
		{"wall": wall, "accent": ochre, "oriels": [2, 5], "loggias": [0], "base_bars": Bars.MULLION,
			"shops": [0.13, 0.27, 0.43, 0.68, 0.87], "warm": 2, "shop_hw": 1.63})
	_zabkowska_east_face(Vector2(122.11, 13.80), Vector2(150.01, 14.84), Vector2.UP,
		[1, 1.48, 1, 1.05, 1.48, 1, 1.12, 1.48, 1, 1, 0.9, 1.45, 1.1], rows,
		{"wall": wall, "accent": ochre, "oriels": [1, 4, 7, 11], "hw": 0.53, "base_bars": Bars.MULLION,
			"shops": [0.13, 0.30, 0.69, 0.85], "gate": 0.49, "shop_hw": 1.53, "eave": 20.95})
	_zabkowska_east_face(Vector2(93.52, 24.05), Vector2(93.89, 12.91), Vector2.LEFT,
		[1.4, 1, -0.8, 1.15, 1.4], rows,
		{"wall": wall, "accent": ochre, "loggias": [0], "stair": 0.51, "stair_top": 19.5, "hw": 0.53})
	_zabkowska_east_plain(Vector2(103.1, 25.96), Vector2(136.51, 27.44), Vector2.DOWN,
		8, [4.8, 7.97, 11.1, 14.24, 17.4])
	_zabkowska_east_plain(Vector2(135.8, 48.96), Vector2(136.51, 27.44), Vector2.LEFT,
		5, [4.8, 7.97, 11.1, 14.24, 17.4], true)
	_zabkowska_east_plain(Vector2(83.2, 63.36), Vector2(135.70, 54.01), Vector2.UP,
		11, [4.9, 8.03, 11.2, 14.35, 17.55])
	_zabkowska_east_plain(Vector2(95.25, 103.46), Vector2(88.34, 72.17), Vector2.LEFT,
		6, [4.9, 8.03, 11.2, 14.35, 17.55])
	_zabkowska_east_plain(Vector2(150.58, 91.81), Vector2(144.02, 60.02), Vector2.RIGHT,
		6, [4.9, 8.03, 11.2, 14.35, 17.55])
	_zabkowska_east_plain(Vector2(101.96, 74.06), Vector2(107.64, 100.77), Vector2.RIGHT,
		5, [4.9, 8.03, 11.2, 14.35, 17.55])
	_zabkowska_east_plain(Vector2(122.11, 69.56), Vector2(101.96, 74.06), Vector2.DOWN,
		4, [4.9, 8.03, 11.2, 14.35, 17.55])
	_zabkowska_east_plain(Vector2(143.43, 38.65), Vector2(143.81, 27.73), Vector2.RIGHT,
		3, [4.8, 7.97, 11.1, 14.24, 17.4])
	_zabkowska_east_dormers([Vector3(105.1, 14.5, 22.5), Vector3(115.3, 14.8, 22.5),
		Vector3(132.4, 15.4, 23.45), Vector3(139.3, 15.55, 23.50), Vector3(145.1, 16.05, 23.38)],
		Vector2.UP, Color("#688b76"))
	_zabkowska_east_dormers([Vector3(110.2, 65.1, 23.9), Vector3(119.0, 63.16, 23.65),
		Vector3(127.1, 61.6, 23.62), Vector3(133.6, 60.35, 23.55)], Vector2.UP, Color("#688b76"))


func _zabkowska_east_markowska_dress() -> void:
	var old_rows := [4.94, 8.16, 11.37, 14.61]
	var new_rows := [4.24, 7.43, 10.64, 13.82]
	var dark := Color("#42484c")
	var grey := Color("#b4aa96")
	var salmon := Color("#c3a38e")
	var wall := Color("#cbc9c3")
	var return_rhythm := [1.1, 1, 1.05, 1, 1.16, 1.5, 1, 1.05, 1, 1, 1.18, 1.5, 1, 1, 1.15, 1, 1.1]
	var front_rhythm := [1, 1.18, 1.05, 1, 1.15, 1.1]
	_zabkowska_east_face(Vector2(150.05, 14.85), Vector2(170.07, 15.29), Vector2.UP,
		[1.05, 1, 1.3, 1, 1.15, 1.3, 0.95], old_rows,
		{"wall": grey, "accent": Color("#746a5e"), "head_row": 0, "runs": [3], "eave": 17.45,
			"shops": [0.14, 0.34, 0.67, 0.87], "gate": 0.50, "arched": true, "gate_h": 2.18})
	_zabkowska_east_face(Vector2(170.14, 15.32), Vector2(201.84, 17.28), Vector2.UP,
		[1.25, 0.9, 1, 1.05, 1.25, 1, 1, 1.25, 1, 0.95, 1.15, 1.2], old_rows,
		{"wall": salmon, "accent": Color("#796b5f"), "runs": [1, 5, 9], "base_bars": Bars.MULLION,
			"shops": [0.10, 0.23, 0.36, 0.53, 0.70, 0.87], "shop_hw": 1.42, "eave": 17.36})
	_zabkowska_east_face(Vector2(201.92, 17.28), Vector2(218.21, 18.15), Vector2.UP,
		front_rhythm, new_rows, {"wall": wall, "frame": dark, "accent": dark, "base_bars": Bars.MULLION,
			"shop_hw": 1.95, "shops": [0.20, 0.52, 0.82], "shop_top": 2.71})
	_zabkowska_east_face(Vector2(218.21, 18.15), Vector2(220.25, 19.93), Vector2.UP,
		[1], new_rows, {"wall": wall, "frame": dark, "accent": dark, "hw": 0.46})
	_zabkowska_east_face(Vector2(220.25, 19.93), Vector2(219.57, 85.82), Vector2.RIGHT,
		return_rhythm, new_rows, {"wall": wall, "frame": dark, "accent": dark, "loggias": [5, 11],
			"shops": [0.071, 0.145, 0.225, 0.30, 0.47, 0.56], "shop_hw": 2.08, "shop_top": 2.71,
			"warm": 2, "gate": 0.385, "gate_hw": 1.74, "gate_h": 3.10, "eave": 16.75,
			"base_bars": Bars.MULLION})
	_zabkowska_east_face(Vector2(201.92, 17.28), Vector2(218.21, 18.15), Vector2.UP,
		front_rhythm, [17.70], {"wall": wall, "frame": dark, "offset": -0.82, "pane_h": 1.42})
	_zabkowska_east_face(Vector2(220.25, 19.93), Vector2(219.57, 85.82), Vector2.RIGHT,
		return_rhythm, [17.70], {"wall": wall, "frame": dark, "offset": -0.82, "pane_h": 1.42})
	_zabkowska_east_plain(Vector2(174.10, 55.51), Vector2(207.04, 50.99), Vector2.DOWN,
		8, [4.7, 7.9, 11.0, 14.15], true)
	_zabkowska_east_plain(Vector2(170.90, 30.42), Vector2(202.59, 30.16), Vector2.DOWN,
		8, [4.7, 7.9, 11.0, 14.15])
	_zabkowska_east_plain(Vector2(166.99, 92.29), Vector2(205.81, 84.63), Vector2.DOWN,
		9, [4.7, 7.9, 11.0, 14.15])
	_zabkowska_east_plain(Vector2(174.94, 53.87), Vector2(176.24, 74.34), Vector2.LEFT,
		4, [4.6, 7.7, 10.8, 13.9])
	_zabkowska_east_edge(Vector2(150.05, 14.85), Vector2(170.07, 15.29), Vector2.DOWN)
	for chimney: Vector2 in [Vector2(3.3, 6.1), Vector2(8.5, 7.4), Vector2(15.2, 7.1),
			Vector2(25.7, 8.9), Vector2(31.3, 9.1), Vector2(39.4, 9.2), Vector2(47.4, 10.6)]:
		var height := 18.7 if chimney.x < 20.0 else 18.47
		kit_chimney(chimney.x, chimney.y, _g + height, 1.05, Color("#7f736c"), 0.83)
# --- Brzeska, from Ząbkowska to Kijowska (docs/landmarks/specs/brzeska_*.md) -----------------

const BRZESKA_ORIGIN := Vector2(1139.6, -2150.7)
const BRZESKA_AXIS := Vector2(0.672, 0.740)
const BRZESKA_SLATE := Color("#62646c")
const BRZESKA_ZINC := Color("#74777f")
const BRZESKA_BRICK := Color("#996953")
const BRZESKA_YARD := Color("#9f7460")
const BRZESKA_FRAME := Color("#ded8c6")
const BRZESKA_DARK_FRAME := Color("#44423c")
const BRZESKA_GLASS := Color("#5d6265")
const BRZESKA_IRON := Color("#454847")
const BRZESKA_LANDING := Color("#ab8b69")
const BRZESKA_WARM := Color("#b59971")

## Counts from the address photographs, in north-to-south street order. Gate
## and shop pairs give their position along the edge and their half width.
const BRZESKA_FRONTS := {
	"23": {"rhythm": [1, -0.55, 1.45, 1], "accent": Color("#504942"),
		"shop": Vector2(0.61, 2.0), "warm_shop": true, "shutters": [0.22, 0.82]},
	"21": {"rhythm": [1, 1, 1, 1, 1.2, 1, 1, 1, 1], "rows": [4.35, 7.38, 10.37],
		"accent": Color("#796051"), "gate": Vector2(0.53, 1.18), "overlight": true,
		"weathered": true, "brick": true, "stacks": [0.23, 0.78]},
	"19": {"rhythm": [1, 1, 1.25, 1, 1, 1.25, 1, 1], "rows": [4.30, 7.32, 10.35, 13.38],
		"accent": Color("#736451"), "gate": Vector2(0.51, 1.16), "overlight": true,
		"balconies": {2: [0, 1, 2], 5: [0, 1, 2]}, "stone": [2, 5], "weathered": true, "brick": true,
		"stacks": [0.25, 0.74]},
	"17A": {"rhythm": [1, 1, 1, 1.3, 1, 1, 1, 1], "rows": [4.62, 7.91, 11.18, 14.63],
		"accent": Color("#7f766c"), "gate": Vector2(0.48, 1.22), "square": true,
		"pane": Vector2(0.60, 1.73), "stacks": [0.31, 0.69]},
	"15/17": {"rhythm": [1, 1, 1.25, 1, 1, 1.25, 1, 1], "rows": [4.62, 7.76, 10.78],
		"accent": Color("#967261"), "gate": Vector2(0.51, 1.22),
		"balconies": {2: [0, 1, 2], 5: [0, 1]}, "stone": [0, 2, 5, 7],
		"weathered": true, "brick": true, "stacks": [0.26, 0.66]},
	"13": {"bars": Bars.NONE, "first_bars": Bars.MULLION, "rhythm": [1, 1, 1, 1, 1.3, 1, 1, 1, 1, 1], "rows": [4.26, 7.33, 10.45],
		"accent": Color("#805b4c"), "gate": Vector2(0.48, 1.19), "shutters": [0.15, 0.26, 0.69, 0.82],
		"balconies": {4: [1]}, "weathered": true, "brick": true, "stacks": [0.24, 0.72]},
	"11": {"rhythm": [1, 1, 1.2, 1, 1, 1.4, 1, 1, 1.2, 1, 1], "rows": [4.42, 7.52, 10.68],
		"accent": Color("#a48872"), "gate": Vector2(0.50, 1.14), "shutters": [0.15, 0.28, 0.68, 0.83],
		"balconies": {2: [0, 1, 2], 5: [0, 1], 8: [0, 1, 2]},
		"stone": [0, 2, 5, 8, 10], "weathered": true, "stacks": [0.31, 0.74]},
	"9": {"bars": Bars.NONE, "rhythm": [1, 1, 1.2, 1, 1.2, 1, 1], "rows": [4.41, 7.54, 10.62],
		"accent": Color("#a28976"), "profile": "public_dark", "gate": Vector2(0.48, 1.17),
		"shutters": [0.21, 0.77],
		"balconies": {2: [0, 1], 4: [0, 1]}, "stone": [0, 1, 2, 3, 4, 5, 6],
		"boarded": true, "weathered": true, "stacks": [0.29, 0.79]},
	"7": {"rhythm": [1, 1, 1.25, 1, 1, 1.25, 1, 1, 1], "rows": [4.92, 8.35, 11.60],
		"accent": Color("#886b56"), "gate": Vector2(0.49, 1.28), "shutters": [0.18, 0.79],
		"balconies": {2: [0, 1], 5: [0, 1], 7: [0]}, "stone": [2, 4, 5, 7],
		"weathered": true, "brick": true, "stacks": [0.23, 0.72]},
	"5": {"bars": Bars.MULLION, "rhythm": [1, 1, 1, 1, 1.3, 1, 1, 1, 1], "rows": [4.78, 8.0, 11.24, 14.46],
		"accent": Color("#9a7650"), "gate": Vector2(0.50, 1.35), "shutters": [0.18, 0.78],
		"balconies": {2: [0, 1], 6: [0, 1]}, "weathered": true, "brick": true, "stacks": [0.22, 0.78]},
	"K3_Brzeska": {"rhythm": [1, 1, 1.2, 1, 1, 1.2, 1, 1, 1.3], "rows": [4.61, 7.81, 11.2],
		"accent": Color("#a1835e"), "profile": "office_rows", "shutters": [0.21, 0.38, 0.67],
		"balconies": {2: [0, 1], 5: [0, 1]}, "stone": [0, 2, 5, 8], "cornice": true},
	"K3_Kijowska": {"rhythm": [1.3, 1, 1, 1, 1], "rows": [4.61, 7.81, 11.2],
		"accent": Color("#a1835e"), "profile": "office_rows", "lobby": Vector2(0.52, 0.88),
		"pane": Vector2(0.51, 1.66), "stone": [0, 2, 4], "cornice": true},
	"K3_podium": {"rhythm": [-0.6, 1, 1, 1.25, 1, 1, -0.6], "rows": [4.05, 7.18, 10.25],
		"accent": Color("#827863"), "profile": "office_rows", "pane": Vector2(1.13, 1.56)},
	"20": {"bars": Bars.MULLION, "rhythm": [1, 1.2, 1, 1, 1.15, 1, 1.2, 1], "rows": [4.30, 7.30, 10.30, 13.30, 16.25],
		"accent": Color("#786f59"), "gate": Vector2(0.52, 1.18), "square": true, "shutters": [0.16],
		"balconies": {1: [0, 1, 2, 3, 4], 4: [0, 1, 2, 3], 6: [1, 2, 3, 4]},
		"rail": Rail.SOLID, "stacks": [0.27, 0.73]},
	"18": {"rhythm": [1, 1, 1, 1.45, 1, 1, 1], "rows": [4.89, 8.20, 11.53, 14.77],
		"accent": Color("#94704b"), "gate": Vector2(0.51, 1.24), "shutters": [0.19, 0.81],
		"stone": [0, 2, 3, 4, 6], "head": Head.GABLE, "balconies": {2: [0, 1], 4: [0, 1]},
		"cornice": true, "stacks": [0.29, 0.78]},
	"16": {"rhythm": [-1, 1.8, 1], "accent": Color("#51483f"), "shop": Vector2(0.62, 1.58)},
	"14A": {"bars": Bars.NONE, "rhythm": [1, 1, 1, 1.25, 1, 1, 1, 1], "rows": [4.44, 7.62, 10.83],
		"accent": Color("#b49a7d"), "gate": Vector2(0.55, 1.19), "shutters": [0.19, 0.81],
		"stone": [1, 3, 6], "balconies": {2: [0], 5: [1]}, "weathered": true, "brick": true, "stacks": [0.22, 0.76]},
	"14": {"bars": Bars.NONE, "rhythm": [1, 1, 1, 1.2, 1, 1, 1, 1], "rows": [4.42, 7.6, 10.81],
		"accent": Color("#b1977c"), "gate": Vector2(0.48, 1.21), "shutters": [0.23],
		"stone": [0, 3, 7], "weathered": true, "brick": true, "stacks": [0.32, 0.78]},
	"12": {"rhythm": [1, 1, 1.1, 1.25, 1.1, 1, 1], "rows": [4.58, 8.49], "pane": Vector2(0.67, 1.92),
		"accent": Color("#9a764f"), "profile": "public_dark", "lobby": Vector2(0.51, 0.82),
		"stone": [0, 1, 2, 3, 4, 5, 6], "head": Head.ARCH, "cornice": true},
	"12_wing": {"bars": Bars.NONE, "rhythm": [1, 1, -0.7, 1, 1], "rows": [4.44, 7.74, 11.1],
		"accent": Color("#80735c"), "profile": "public_dark", "pane": Vector2(0.84, 1.58)},
	"10": {"rhythm": [1.3, 1, 1, -0.55, 1, 1.3], "rows": [3.96, 6.96, 9.96, 12.96, 15.96],
		"accent": Color("#606361"), "frame": BRZESKA_DARK_FRAME, "pane": Vector2(0.92, 1.72),
		"loggias": [0, 4], "gate": Vector2(0.51, 1.15), "square": true, "shutters": [0.19, 0.81]},
	"8": {"rhythm": [1, 1.2, 1, 1.2, 1], "rows": [4.90, 7.68, 10.36, 13.10, 15.81],
		"accent": Color("#686661"), "frame": BRZESKA_DARK_FRAME, "pane": Vector2(0.76, 1.61),
		"loggias": [1, 3], "gate": Vector2(0.36, 1.05), "square": true},
	"8_mill": {"rhythm": [1, -0.8, 1], "accent": Color("#6b4e3e"), "shutters": [0.24, 0.74]},
	"6": {"rhythm": [1, 1, 1.2, 1, 1, 1, 1.2, 1, 1], "rows": [4.62, 7.78, 10.99, 14.18],
		"accent": Color("#796958"), "gate": Vector2(0.51, 1.10), "shop": Vector2(0.23, 1.50), "transom": true,
		"balconies": {2: [0, 1, 2], 6: [0, 1, 2]}, "rail": Rail.SOLID, "weathered": true, "brick": true,
		"stacks": [0.31, 0.78]},
	"4": {"rhythm": [1, 1.25, 1, 1, 1.15, 1, 1.25, 1], "rows": [4.27, 7.42, 10.59, 13.76],
		"accent": Color("#847361"), "gate": Vector2(0.43, 1.09), "shutters": [0.17, 0.76],
		"balconies": {1: [0, 1, 2], 6: [0, 1, 2, 3]}, "rail": Rail.SOLID, "weathered": true,
		"stacks": [0.26, 0.73]},
	"2_Brzeska": {"rhythm": [1, 1, 1.3, 1, 1, 1.3, 1, 1], "rows": [4.5, 7.85, 11.21, 14.59],
		"accent": Color("#536362"), "frame": BRZESKA_DARK_FRAME, "profile": "office_rows",
		"pane": Vector2(1.00, 1.95), "lobby": Vector2(0.77, 0.98)},
	"2_Kijowska": {"rhythm": [1, 1, 1, 1.3, 1, 1], "rows": [4.5, 7.85, 11.21, 14.59],
		"accent": Color("#536362"), "frame": BRZESKA_DARK_FRAME, "profile": "office_rows",
		"pane": Vector2(1.03, 2.12), "glass_corner": true},
	"5_Kijowska": {"rhythm": [1, 1, 1, 1, 1.25, 1, 1, 1, 1], "rows": [3.8, 7.0, 10.2, 13.5],
		"accent": Color("#997e61"), "frame": Color("#efdecb"), "profile": "office_rows",
		"pane": Vector2(0.61, 1.68), "stone": [0, 2, 4, 6, 8], "cornice": true},
}


## Turn each authored edge outward, then restore Brzeska's survey frame for the next range.
func _brzeska_faces(ring: PackedVector2Array, height: float, wall: Color, faces: Dictionary) -> void:
	for i: int in faces:
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var id: String = faces[i]
		match id:
			"yard", "stairs", "ward", "party":
				_brzeska_rear(id, width, height, wall)
			"bridge":
				kit_night("office_rows", height)
				kit_curtain(0.22, width - 0.22, _g + 8.52, _g + 17.74, 1.36, 3.06,
						Color("#567775"), Color("#536462"), BRZESKA_DARK_FRAME)
			_:
				_brzeska_frontage(BRZESKA_FRONTS[id], width, height, wall, not _o.is_equal_approx(a))
	kit_front(BRZESKA_ORIGIN, BRZESKA_ORIGIN + BRZESKA_AXIS)
	_b = -_b


func _brzeska_frontage(look: Dictionary, width: float, height: float, wall: Color, reversed: bool) -> void:
	var rhythm: Array = look["rhythm"].duplicate()
	if reversed:
		rhythm.reverse()
	var bays := kit_rhythm(0.64, width - 0.64, rhythm)
	if reversed:
		bays.reverse()
	var frame: Color = look.get("frame", BRZESKA_FRAME)
	var accent: Color = look["accent"]
	var pane: Vector2 = look.get("pane", Vector2(0.57, 1.68))
	var rows: Array = look.get("rows", [])
	var stone: Array = look.get("stone", [])
	var loggias: Array = look.get("loggias", [])
	var balconies: Dictionary = look.get("balconies", {})
	var profile: String = look.get("profile", "flats_warm")
	kit_night(profile, height)
	if profile == "flats_warm":
		kit_flat(6.0)
	if look.get("glass_corner", false):
		kit_face(0.035)
		_kquad(0.14, width - 0.14, _g + 0.25, _g + height - 0.38, 0.027, accent.darkened(0.12))
	for floor_i in rows.size():
		var y := _g + float(rows[floor_i])
		for bay_i in bays.size():
			var u := bays[bay_i]
			if bay_i in loggias:
				kit_loggia(u, y - 0.54, 2.28, pane.x + 0.14, Rail.GLASS, accent, wall, BRZESKA_GLASS)
			elif floor_i == 0 and bay_i in stone:
				kit_tenement_window(u, y, pane.y, pane.x, frame, accent.lightened(0.18),
						look.get("head", Head.HOOD), BRZESKA_GLASS, Bars.MULLION)
			else:
				var bars: int = look.get("bars", Bars.MULLION if profile == "office_rows" else Bars.CROSS)
				if floor_i == 0:
					bars = look.get("first_bars", bars)
				kit_casement(u, y, pane.y, pane.x, frame, BRZESKA_GLASS, bars)
			if look.get("boarded", false):
				_kquad(u - pane.x - 0.015, u + pane.x + 0.015, y, y + pane.y,
						0.18, accent.lightened(0.16 if (bay_i + floor_i) % 3 == 0 else 0.04))
			if floor_i in balconies.get(bay_i, []):
				var bottom := y - 0.22
				kit_balcony_run(u - 0.90, u + 0.90, bottom, look.get("rail", Rail.SCREEN),
						BRZESKA_IRON, accent, 0.76)
				if floor_i > 0:
					kit_shade(u - 0.89, u + 0.89, bottom - 0.19, 0.18, wall)
	if look.get("cornice", false):
		kit_cornice(0.59, width - 0.59, _g + height - 0.25, accent.lightened(0.14), 0.23, 0.24)
	kit_shade(0.22, width - 0.22, _g + height - 0.45, 0.21, wall)
	if look.get("weathered", false):
		# Patch silhouettes stay on the solid spandrels between the taller windows.
		_brzeska_plaster(width * 0.14, _g + 3.37, width * 0.19, 0.63, Color("#b09a82").lerp(accent, 0.27))
		_brzeska_plaster(width * 0.70, _g + height - 1.34, width * 0.17, 0.58, Color("#9b8c7b"))
	if look.get("brick", false):
		_brzeska_courses(width * 0.05, _g + 2.63, minf(width * 0.14, 2.85), wall)
	_brzeska_base(look, width, accent, reversed)
	kit_face(0.0)


func _brzeska_base(look: Dictionary, width: float, accent: Color, reversed: bool) -> void:
	var gate: Vector2 = look.get("gate", Vector2.ZERO)
	var u := width * (1.0 - gate.x if reversed else gate.x)
	var base := accent.darkened(0.27)
	if gate.y > 0.0:
		kit_ledge(0.20, u - gate.y - 0.33, _g - 0.18, 0.31, base)
		kit_ledge(u + gate.y + 0.33, width - 0.20, _g - 0.18, 0.31, base)
		var arched: bool = not look.get("square", false)
		kit_gateway(u, _g + 0.04, 2.28 if arched else 2.71, gate.y, accent.lightened(0.14), arched)
		# Two timber leaves and the seam are confined to the rectangular part of the gate.
		_kquad(u - gate.y + 0.11, u - 0.035, _g + 0.12, _g + 2.14, _face + 0.083, BRZESKA_DARK_FRAME)
		_kquad(u + 0.035, u + gate.y - 0.11, _g + 0.12, _g + 2.14, _face + 0.083, BRZESKA_DARK_FRAME)
		if look.get("overlight", false):
			kit_crown_band(_g + 2.29, _g + 2.70, BRZESKA_WARM, u - 0.63, u + 0.63)
	else:
		kit_ledge(0.2, width - 0.2, _g - 0.18, 0.31, base)
	for position: float in look.get("shutters", []):
		var centre := width * (1.0 - position if reversed else position)
		var transition := minf(0.87, width * 0.10)
		kit_gateway(centre, _g + 0.16, 1.95, transition, accent.darkened(0.08), false)
		_kquad(centre - transition + 0.04, centre + transition - 0.04, _g + 0.23, _g + 2.00,
				_face + 0.083, accent.darkened(0.23))
	var lobby: Vector2 = look.get("lobby", Vector2.ZERO)
	if lobby.y > 0.0:
		var centre := width * (1.0 - lobby.x if reversed else lobby.x)
		kit_gateway(centre, _g + 0.03, 2.72, lobby.y + 0.16, accent.lightened(0.08), false)
		kit_lobby(centre - lobby.y, centre + lobby.y, 2.52, BRZESKA_WARM)
	var shop: Vector2 = look.get("shop", Vector2.ZERO)
	if shop.y > 0.0:
		var centre := width * (1.0 - shop.x if reversed else shop.x)
		var hw := shop.y
		kit_shopfront(centre, _g + 0.22, _g + 2.56, hw, BRZESKA_DARK_FRAME, BRZESKA_GLASS, accent)
		# The photographed openings are mostly dark. Cover the kit's random shop
		# panes, then light only the chosen small display or transom.
		var dark := pack_pane(1, 0.99, 0.74)
		_kquad(centre - hw + 0.04, centre + hw * 0.4 - 0.01, _g + 0.62, _g + 2.51,
				_face + 0.086, BRZESKA_GLASS, dark)
		_kquad(centre + hw * 0.4 + 0.01, centre + hw - 0.04, _g + 0.25, _g + 2.51,
				_face + 0.086, BRZESKA_GLASS, dark)
		if look.get("warm_shop", false):
			var ground := _g
			_g += 0.66
			kit_lobby(centre - hw + 0.19, centre + hw * 0.30, 1.69, BRZESKA_WARM, true)
			_g = ground
		elif look.get("transom", false):
			kit_crown_band(_g + 2.13, _g + 2.43, BRZESKA_WARM,
					centre - hw + 0.15, centre + hw * 0.32)


## Simple sash panes, exposed masonry and a narrow amber stair bay where the
## courtyard photos show one. Blank party walls only get weathering.
func _brzeska_rear(kind: String, width: float, height: float, wall: Color) -> void:
	if kind == "party":
		_brzeska_plaster(width * 0.12, _g + height * 0.42, width * 0.43, height * 0.24, Color("#a89780"))
		_brzeska_plaster(width * 0.54, _g + 1.08, width * 0.27, height * 0.19, Color("#ae9a7f"))
		return
	var wards := kind == "ward"
	var count := clampi(roundi(width / (6.0 if wards else 4.2)), 1, 7 if wards else 12)
	var bays := _spread(0.35, width - 0.35, count)
	var stair := 0.0
	if kind == "stairs":
		stair = bays.pop_at(count / 2)
	var rows: Array = []
	for sill: float in [1.33, 4.40, 7.50, 10.65, 13.78, 16.89]:
		if sill + 1.60 < height - 0.38 and (not wards or sill > 2.0):
			rows.append(_g + sill)
	kit_night("public_dark" if kind == "ward" else "flats_warm", height)
	kit_flat(6.0)
	kit_panes(bays, rows, 0.91 if kind != "ward" else 1.12, 1.42, BRZESKA_GLASS)
	kit_shade(0.18, width - 0.18, _g + height - 0.19, 0.19, wall)
	if kind != "ward":
		_brzeska_plaster(width * 0.18, _g + 3.18, width * 0.19, 0.81, Color("#b29a82"))
		_brzeska_plaster(width * 0.63, _g + height - 1.30, width * 0.17, 0.66, Color("#987f68"))
	if kind == "stairs":
		# Keep each landing mostly dark and light only a short amber pane.
		var bottom := _g + 3.94
		var top := _g + height - 1.20
		kit_night("public_dark", height)
		kit_stair_strip(stair, bottom, top, 0.29, BRZESKA_LANDING, BRZESKA_GLASS)
		var flights := maxi(1, roundi((top - bottom) / 2.8))
		var step := (top - bottom) / flights
		for i in range(0, flights, 2):
			var y := bottom + i * step + 0.46
			_kquad(stair - 0.24, stair + 0.24, y, y + 0.64, 0.09, BRZESKA_WARM,
					pack_pane(0, 0.0, 0.58))


## Ragged remnants of lime plaster over the shared brick-coloured stone surface.
func _brzeska_plaster(u: float, y: float, w: float, h: float, colour: Color) -> void:
	var outline := PackedVector2Array([Vector2(u, y + h * 0.25), Vector2(u + w * 0.37, y),
		Vector2(u + w * 0.54, y + h * 0.18), Vector2(u + w, y + h * 0.26),
		Vector2(u + w * 0.84, y + h * 0.67), Vector2(u + w * 0.62, y + h * 0.57),
		Vector2(u + w * 0.35, y + h), Vector2(u + w * 0.08, y + h * 0.71)])
	var triangles := Geometry2D.triangulate_polygon(outline)
	for i in range(0, triangles.size(), 3):
		var a := outline[triangles[i]]
		var b := outline[triangles[i + 1]]
		var c := outline[triangles[i + 2]]
		_ktri(a.x, a.y, b.x, b.y, c.x, c.y, 0.027, colour.darkened(0.03 * float((i / 3) % 3)))


## Surviving mortar lines in a small exposed brick panel near the pavement.
func _brzeska_courses(u: float, y: float, w: float, wall: Color) -> void:
	var joint := wall.lerp(Color("#a08d7a"), 0.48)
	for course in 4:
		var x := u + (course % 2) * 0.16
		var low := y + course * 0.125
		var right := x + w - (course % 3) * 0.24
		_kquad(x, right, low, low + 0.040, 0.028, joint)
		for fraction: float in [0.31, 0.68]:
			var cut := lerpf(x, right, fraction) + (course % 2) * 0.08
			_kquad(cut, cut + 0.032, low + 0.043, low + 0.123, 0.028, joint)


## Interior points of the individual plots. The Ząbkowska-addressed corner and
## Brzeska 29/31 keep their existing models. The market uses only no. 23's hall.
const BRZESKA_OUTLINES := {
	"brzeska_west_north": [Vector2(1206, -2054), Vector2(1226, -2030), Vector2(1181, -2022),
		Vector2(1240, -2014), Vector2(1209, -2006), Vector2(1257, -1996), Vector2(1218, -1978),
		Vector2(1269, -1982), Vector2(1242, -1951)],
	"brzeska_west_south": [Vector2(1265, -1943), Vector2(1310, -1937), Vector2(1285, -1934),
		Vector2(1304, -1917), Vector2(1309, -1903), Vector2(1343, -1901), Vector2(1363, -1879),
		Vector2(1346, -1879), Vector2(1349, -1850), Vector2(1334, -1840), Vector2(1382, -1858),
		Vector2(1366, -1842)],
	"brzeska_east_north": [Vector2(1193, -2112), Vector2(1214, -2097), Vector2(1218, -2081),
		Vector2(1248, -2051), Vector2(1259, -2039), Vector2(1280, -2017), Vector2(1335, -2069)],
	"brzeska_east_south": [Vector2(1309, -1984), Vector2(1333, -1956), Vector2(1362, -1927),
		Vector2(1380, -1906), Vector2(1410, -1873), Vector2(1434, -1891)],
}

## Vertex means of bent OSM plots and bounding-box centres of LoD2 runs
## can land in empty yards. Only those individual centres need extra cuts.
const BRZESKA_COURT_CUTS := {
	"brzeska_west_north": [Vector2(1210.19, -2027.13), Vector2(1207.78, -2025.42),
		Vector2(1244.40, -1991.13), Vector2(1262.87, -1975.03), Vector2(1259.70, -1971.70)],
	"brzeska_west_south": [Vector2(1334.18, -1897.34), Vector2(1331.45, -1897.83)],
	"brzeska_east_north": [Vector2(1200.88, -2118.08), Vector2(1253.38, -2063.98),
		Vector2(1249.44, -2061.76), Vector2(1268.67, -2038.95), Vector2(1331.65, -2043.62)],
	"brzeska_east_south": [Vector2(1316.83, -1995.29), Vector2(1367.11, -1934.57)],
}


func _find_brzeska() -> void:
	for key: String in BRZESKA_OUTLINES:
		var outlines: Array[PackedVector2Array] = []
		for at: Vector2 in BRZESKA_OUTLINES[key]:
			var ring := _outline_at(at)
			if ring.size() < 3 or ring in outlines:
				break
			outlines.append(ring)
		if outlines.size() != BRZESKA_OUTLINES[key].size():
			continue
		for at: Vector2 in BRZESKA_COURT_CUTS[key]:
			outlines.append(_square(at, 0.65))
		var keep: Array[PackedVector2Array] = []
		if key == "brzeska_west_south":
			# Freestanding fixture in no. 13's court.
			keep.append(_outline_at(Vector2(1274.8, -1946.3)))
		_add_site(key, outlines, keep)
		sites[-1]["quiet"] = true


func _build_brzeska(key: String) -> void:
	kit_front(BRZESKA_ORIGIN, BRZESKA_ORIGIN + BRZESKA_AXIS)
	_b = -_b  # Positive v goes east, positive u goes toward Kijowska.
	_mode = M_STONE
	match key:
		"brzeska_west_north":
			_brzeska_west_north()
		"brzeska_west_south":
			_brzeska_west_south()
		"brzeska_east_north":
			_brzeska_east_north()
		"brzeska_east_south":
			_brzeska_east_south()


func _brzeska_grade(u: float, v: float) -> void:
	var p := _w(u, v)
	_g = map.terrain_height(p.x, p.y)


## Four eave corners in street coordinates, with the first edge parallel to the ridge.
func _brzeska_range(plan: Array, height: float, rise: float, wall: Color,
		roof := BRZESKA_SLATE, rear_roof := Color.TRANSPARENT, faces := {}) -> void:
	var ring := _lpoly(plan)
	var eave := _g + height
	_prism(ring, _g - 1.4, eave, wall, Color.TRANSPARENT)
	_collide(ring)
	var start := ring[0].lerp(ring[3], 0.5)
	var end := ring[1].lerp(ring[2], 0.5)
	var hip := minf(0.24, ring[0].distance_to(ring[3]) * 0.42 / start.distance_to(end))
	var a := start.lerp(end, hip)
	var b := end.lerp(start, hip)
	var lip := (ring[3] - ring[0]).normalized() * 0.09
	var ridge := PackedVector2Array([a - lip, b - lip, b + lip, a + lip])
	var street: Dictionary = BRZESKA_FRONTS.get(faces.get(0, ""), {})
	for fraction: float in street.get("stacks", []):
		var stack := _local(a.lerp(b, fraction))
		kit_chimney(stack.x, stack.y, eave + rise - 0.34, 1.35, BRZESKA_BRICK.darkened(0.12))
	_brzeska_faces(ring, height, wall, faces)
	if rear_roof.a == 0.0:
		_frustum(ring, eave, ridge, eave + rise, roof, roof)
		return
	var peak := eave + rise
	var colours := [roof, rear_roof, rear_roof, rear_roof]
	for i in ring.size():
		var next := (i + 1) % ring.size()
		var low_a := Vector3(ring[i].x, eave, ring[i].y)
		var low_b := Vector3(ring[next].x, eave, ring[next].y)
		var high_a := Vector3(ridge[i].x, peak, ridge[i].y)
		var high_b := Vector3(ridge[next].x, peak, ridge[next].y)
		var normal := (low_b - low_a).cross(high_a - low_a).normalized()
		_quad(low_a, low_b, high_b, high_a, normal if normal.y > 0.0 else -normal, colours[i])
	_cap(ridge, peak, rear_roof)


## A flat range, a setback block or a raised connector. At grade it also carries the car walls.
func _brzeska_deck(plan: Array, height: float, wall: Color, roof: Color, base := -1.4, faces := {}) -> void:
	var ring := _lpoly(plan)
	_prism(ring, _g + base, _g + height, wall, roof)
	if base <= 0.0:
		_collide(ring)
	_brzeska_faces(ring, height, wall, faces)


func _brzeska_west_north() -> void:
	var putty := Color("#9c7560")
	var dark := Color("#886652")
	# No. 23's hall belongs to the frontage; the separate market stalls stay in the city.
	_brzeska_grade(113.0, -12.0)
	_brzeska_deck([[94.3, -10.3], [128.4, -10.3], [125.6, -21.4], [94.7, -21.4]],
			4.2, Color("#aaa299"), Color("#55565b"), -1.4,
			{0: "23"})
	# No. 21 has a long return at either side of the courtyard, with an open rear.
	_brzeska_grade(143.0, -11.0)
	_brzeska_range([[131.8, -10.3], [156.35, -10.4], [153.5, -23.5], [127.9, -23.5]],
			13.4, 2.1, putty, BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "21", 2: "yard", 3: "party"})
	_brzeska_range([[127.8, -23.6], [120.6, -57.9], [125.3, -59.0], [134.7, -23.6]],
			12.2, 2.2, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "party", 2: "yard"})
	_brzeska_range([[147.5, -23.6], [143.3, -50.9], [149.4, -51.8], [153.45, -23.6]],
			12.5, 2.1, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	# No. 19's street bar and narrow rear return.
	_brzeska_grade(166.5, -12.0)
	_brzeska_range([[156.3, -11.2], [177.36, -11.1], [174.9, -23.75], [153.6, -23.9]],
			16.0, 3.0, dark, BRZESKA_SLATE.darkened(0.09), Color.TRANSPARENT,
			{0: "19", 2: "stairs"})
	_brzeska_range([[153.5, -24.05], [149.55, -51.8], [156.05, -52.7], [159.2, -24.0]],
			15.5, 2.0, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	# No. 17A: an open light court between the front and the substantial rear crosswing.
	_brzeska_grade(192.0, -11.0)
	_brzeska_range([[177.72, -10.5], [204.12, -10.64], [197.85, -23.6], [174.98, -23.72]],
			18.0, 3.1, Color("#bcb7ac"), BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "17A", 2: "yard"})
	_brzeska_range([[174.99, -23.84], [169.91, -47.86], [176.62, -48.67], [181.18, -23.84]],
			16.4, 2.7, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "stairs"})
	_brzeska_range([[198.0, -23.73], [195.76, -53.22], [189.52, -51.51], [194.76, -23.76]],
			16.4, 2.7, BRZESKA_YARD, BRZESKA_ZINC, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[169.87, -48.0], [195.73, -53.4], [192.96, -67.42], [167.07, -62.0]],
			16.0, 3.5, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "yard", 2: "yard"})
	# No. 15/17: two lower wings and a short service tail.
	_brzeska_grade(216.0, -11.0)
	_brzeska_range([[204.5, -10.58], [226.88, -10.88], [224.92, -23.83], [202.0, -23.5]],
			14.0, 2.2, BRZESKA_BRICK, BRZESKA_SLATE.darkened(0.06), Color.TRANSPARENT,
			{0: "15/17", 2: "yard"})
	_brzeska_range([[202.0, -23.63], [196.52, -50.1], [202.7, -51.38], [208.05, -23.65]],
			13.5, 2.0, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[224.93, -23.98], [220.35, -53.25], [214.28, -52.08], [219.47, -23.97]],
			13.8, 2.2, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_deck([[214.25, -52.25], [220.31, -53.4], [218.0, -66.25], [212.5, -65.75]],
			5.0, Color("#a08e7e"), BRZESKA_SLATE)


func _brzeska_west_south() -> void:
	var putty := Color("#ad9987")
	var pale := Color("#c2b39e")
	# No. 13's filled-in mapped polygon contains a wide, open light court.
	_brzeska_grade(242.0, -11.0)
	_brzeska_range([[227.3, -10.82], [257.02, -10.89], [255.92, -23.72], [225.3, -23.72]],
			13.8, 3.2, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "13", 2: "yard"})
	_brzeska_range([[225.24, -23.83], [219.18, -54.65], [226.3, -55.75], [232.05, -23.83]],
			14.6, 2.3, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[255.87, -23.87], [253.47, -53.45], [246.38, -54.7], [248.9, -23.87]],
			14.0, 2.4, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[219.13, -54.81], [253.45, -53.62], [252.65, -65.79], [217.9, -66.47]],
			14.0, 2.8, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "yard"})
	# No. 11's opposite wings meet the lower range across the far end of the court.
	_brzeska_grade(270.0, -11.0)
	_brzeska_range([[257.13, -10.85], [286.0, -10.99], [286.35, -24.03], [256.12, -23.75]],
			14.0, 3.3, putty, BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "11", 2: "yard"})
	_brzeska_range([[256.1, -23.94], [254.01, -50.88], [259.96, -51.43], [262.03, -23.94]],
			15.5, 2.1, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{2: "stairs"})
	_brzeska_range([[286.33, -24.16], [286.98, -51.93], [280.77, -51.84], [280.07, -24.15]],
			15.0, 2.3, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[254.28, -51.58], [280.64, -51.96], [280.81, -63.6], [253.57, -63.6]],
			14.0, 2.7, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "yard"})
	# No. 9's compact front court and offset rear ranges.
	_brzeska_grade(296.0, -11.0)
	_brzeska_range([[286.52, -10.82], [306.74, -10.66], [306.98, -23.82], [286.59, -24.08]],
			13.8, 3.1, Color("#a0816e"), BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "9", 2: "yard"})
	_brzeska_range([[286.57, -24.2], [287.15, -51.89], [293.25, -52.0], [293.1, -24.2]],
			13.4, 2.4, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[306.97, -24.02], [307.5, -51.36], [301.44, -51.56], [301.19, -24.02]],
			13.6, 2.4, BRZESKA_YARD, BRZESKA_ZINC, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[287.2, -52.16], [307.54, -51.58], [307.88, -59.07], [287.42, -59.6]],
			13.4, 1.9, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "yard"})
	_brzeska_range([[287.51, -64.84], [308.06, -64.34], [308.31, -70.52], [287.62, -71.01]],
			13.0, 1.6, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "yard"})
	# No. 7's L and no. 5's deeper court with separate rear crosswing.
	_brzeska_grade(322.0, -11.0)
	_brzeska_range([[307.09, -10.55], [336.14, -10.6], [336.31, -23.8], [307.18, -23.88]],
			15.0, 2.8, Color("#92715d"), BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "7", 2: "stairs"})
	_brzeska_range([[307.18, -24.02], [307.73, -56.67], [314.81, -56.58], [313.3, -24.12]],
			13.6, 2.3, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard", 1: "party"})
	_brzeska_grade(351.0, -11.0)
	_brzeska_range([[336.64, -10.57], [366.52, -10.6], [366.5, -23.9], [336.5, -23.87]],
			18.0, 3.2, Color("#8f6751"), BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "5", 2: "yard"})
	_brzeska_range([[336.49, -24.01], [336.32, -53.98], [342.8, -53.9], [342.98, -23.98]],
			17.0, 2.4, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[366.55, -24.08], [367.01, -54.84], [360.24, -55.02], [360.25, -24.08]],
			16.4, 2.4, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "stairs"})
	_brzeska_range([[336.34, -58.24], [367.0, -55.12], [367.29, -71.65], [336.22, -71.25]],
			17.5, 2.3, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "yard"})
	# The reconstructed building and the stepped deck behind it are both on Kijowska 3.
	_brzeska_grade(386.0, -12.0)
	_brzeska_range([[366.62, -10.6], [400.96, -10.61], [401.03, -23.97], [366.64, -23.99]],
			14.8, 1.9, pale, BRZESKA_SLATE.darkened(0.1), Color.TRANSPARENT,
			{0: "K3_Brzeska", 1: "K3_Kijowska", 2: "ward"})
	_brzeska_deck([[366.7, -24.18], [393.75, -24.18], [393.82, -30.46], [396.12, -30.76],
		[393.91, -47.22], [390.04, -69.26], [387.76, -77.05], [373.71, -77.47],
		[373.59, -71.80], [367.44, -71.69]], 14.5, Color("#b6ab99"), Color("#908a7b"), -1.4,
			{4: "K3_podium"})
	_brzeska_deck([[370.0, -48.0], [375.1, -47.7], [387.15, -49.4], [384.15, -69.6], [370.2, -69.8]],
			21.0, Color("#aba59a"), BRZESKA_ZINC, 14.48)


func _brzeska_east_north() -> void:
	var old_red := Color("#a26953")
	var ochre := Color("#c99d63")
	# Nos. 20 and 18 each retain their own roof and courtyard profile.
	_brzeska_grade(63.0, 8.0)
	_brzeska_range([[49.66, 6.81], [76.46, 6.7], [78.9, 19.21], [52.45, 19.17]],
			19.2, 3.0, Color("#ada99f"), BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "20", 2: "yard"})
	_brzeska_range([[52.5, 19.32], [55.9, 34.23], [61.5, 33.1], [58.7, 19.31]],
			17.6, 2.0, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "stairs"})
	_brzeska_range([[73.05, 19.34], [74.1, 33.47], [79.62, 32.81], [78.93, 19.34]],
			17.6, 2.2, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "yard"})
	_brzeska_grade(88.0, 8.0)
	_brzeska_range([[76.61, 6.72], [100.35, 6.74], [101.5, 20.38], [79.3, 20.22]],
			18.5, 3.2, ochre, BRZESKA_ZINC.darkened(0.09), Color.TRANSPARENT,
			{0: "18", 2: "yard"})
	_brzeska_range([[79.43, 20.43], [82.84, 43.72], [89.13, 42.28], [85.77, 20.47]],
			18.2, 2.6, Color("#a58065"), BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "stairs"})
	_brzeska_range([[101.52, 20.55], [103.85, 43.42], [97.12, 44.54], [95.9, 20.54]],
			17.6, 2.4, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[82.94, 43.9], [104.02, 43.61], [104.21, 47.24], [84.01, 52.05]],
			17.8, 2.1, BRZESKA_YARD, BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "yard"})
	# The broad gable is the one pronounced rise on the restored street crest.
	var gable := _lrect(Rect2(86.6, 6.6, 5.1, 2.65))
	var shoulder := _lrect(Rect2(87.28, 6.62, 3.74, 2.56))
	var crest := _lrect(Rect2(88.28, 6.66, 1.78, 2.41))
	_frustum(gable, _g + 18.4, shoulder, _g + 21.35, ochre)
	_frustum(shoulder, _g + 21.35, crest, _g + 22.35, ochre, BRZESKA_ZINC)
	_lbox(96.4, 16.1, 2.0, 1.1, _g + 19.5, _g + 21.7, BRZESKA_YARD)
	# One-storey pavilion at 16 and the two brick houses beyond the opening.
	_brzeska_grade(105.0, 8.0)
	_brzeska_deck([[100.52, 6.84], [107.12, 6.62], [108.83, 34.93], [103.15, 35.35]],
			4.0, Color("#9c9281"), Color("#565659"), -1.4,
			{0: "16"})
	_brzeska_grade(141.0, 8.0)
	_brzeska_range([[130.1, 6.81], [153.94, 6.35], [153.96, 19.62], [131.05, 20.0]],
			14.2, 2.7, old_red, BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "14A", 2: "yard", 3: "party"})
	_brzeska_range([[131.07, 20.17], [133.18, 45.19], [139.84, 44.65], [137.7, 20.04]],
			12.8, 2.4, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "party", 2: "yard"})
	_brzeska_grade(165.0, 8.0)
	_brzeska_range([[154.08, 6.35], [179.33, 6.42], [179.62, 19.68], [154.07, 19.63]],
			14.4, 2.5, old_red.lightened(0.08), BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "14", 2: "yard"})
	_brzeska_range([[179.65, 19.79], [180.12, 33.13], [173.76, 33.26], [173.31, 19.81]],
			13.2, 2.3, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	# The former railway school fronts Brzeska. The later hospital spans the deep yard.
	_brzeska_grade(191.5, 8.0)
	_brzeska_range([[179.48, 6.4], [204.24, 6.11], [204.48, 21.63], [179.75, 21.98]],
			12.5, 3.1, Color("#baa17d"), Color("#a86750"), Color("#685650"),
			{0: "12", 2: "ward"})
	_brzeska_range([[204.34, 6.1], [221.65, 6.08], [222.01, 18.7], [204.53, 21.64]],
			14.8, 2.7, Color("#b2a89a"), BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "12_wing", 2: "ward"})
	_brzeska_deck([[206.62, 21.82], [216.1, 18.8], [220.94, 139.85], [210.11, 142.96]],
			14.0, Color("#b7afa2"), BRZESKA_SLATE, -1.4,
			{1: "ward"})
	_brzeska_range([[165.89, 46.72], [207.52, 45.61], [208.08, 61.65], [166.34, 62.35]],
			15.7, 2.9, Color("#bcb19f"), BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "ward", 2: "ward"})
	_brzeska_deck([[167.26, 82.02], [208.28, 80.78], [208.87, 97.31], [179.72, 97.55],
		[179.78, 106.83], [168.14, 107.26]], 15.5, Color("#c4b5a0"), BRZESKA_ZINC, -1.4,
			{0: "ward", 2: "ward"})
	_brzeska_deck([[209.21, 116.2], [218.91, 115.88], [219.58, 133.39], [209.73, 133.74]],
			16.0, Color("#b9b2a5"), BRZESKA_ZINC, 13.98)
	_brzeska_deck([[207.72, 26.6], [215.3, 26.31], [215.52, 32.31], [208.02, 32.51]],
			16.4, Color("#b9b2a5"), BRZESKA_ZINC, 13.97)
	_brzeska_deck([[209.52, 69.0], [217.08, 68.81], [217.14, 76.33], [209.81, 76.72]],
			16.6, Color("#b9b2a5"), BRZESKA_ZINC, 13.97)
	_brzeska_deck([[169.69, 85.08], [177.13, 84.82], [177.55, 103.37], [170.16, 103.83]],
			17.6, Color("#b9b2a5"), BRZESKA_ZINC, 15.47)


func _brzeska_east_south() -> void:
	var pale := Color("#cac6bc")
	var deck := Color("#858784")
	# The surveyed orbit predates these two infills. The finished walls and flat decks
	# use the later street evidence on the modern footprints.
	_brzeska_grade(234.0, 8.0)
	_brzeska_deck([[221.76, 6.1], [243.97, 6.21], [243.79, 44.36], [232.97, 44.24],
		[232.98, 19.18], [222.14, 18.84]], 19.2, pale, deck, -1.4,
			{0: "10", 1: "stairs", 3: "yard"})
	_brzeska_deck([[233.93, 21.26], [242.65, 21.19], [242.54, 40.24], [234.04, 40.21]],
			21.2, pale.darkened(0.09), deck, 19.18)
	_brzeska_grade(274.0, 8.0)
	_brzeska_deck([[268.11, 6.24], [285.39, 6.21], [285.65, 17.34], [277.15, 17.53],
		[277.43, 33.59], [265.49, 33.85], [265.01, 11.94], [268.23, 11.87]], 19.2, pale, deck, -1.4,
			{0: "8", 1: "stairs", 4: "yard"})
	_brzeska_deck([[269.8, 8.03], [283.78, 8.02], [283.87, 15.84], [275.5, 16.0],
		[275.78, 32.07], [267.11, 32.14], [266.87, 13.18], [269.84, 13.13]],
			21.4, pale.lightened(0.08), BRZESKA_ZINC, 19.18)
	_brzeska_deck([[277.18, 5.98], [285.31, 5.97], [285.31, 6.14], [277.18, 6.17]],
			4.4, BRZESKA_BRICK, BRZESKA_ZINC, -1.4,
			{0: "8_mill"})
	# Nos. 6 and 4 have separate low returns around their own courts.
	_brzeska_grade(312.0, 8.0)
	_brzeska_range([[299.42, 6.31], [325.04, 6.39], [325.41, 21.95], [299.77, 21.2]],
			17.8, 2.8, Color("#b4aa9b"), BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "6", 2: "yard"})
	_brzeska_range([[299.79, 21.31], [299.92, 28.14], [306.72, 28.14], [306.68, 21.36]],
			16.5, 1.9, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "stairs"})
	_brzeska_range([[319.5, 22.0], [319.24, 29.5], [325.62, 29.25], [325.47, 22.04]],
			16.0, 2.0, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "yard"})
	_brzeska_grade(338.0, 8.0)
	_brzeska_range([[325.22, 6.43], [351.45, 6.21], [351.57, 20.27], [325.58, 20.3]],
			17.0, 2.8, Color("#bdb4a7"), BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "4", 2: "yard"})
	_brzeska_range([[325.6, 20.44], [325.93, 34.02], [331.53, 33.36], [330.87, 20.42]],
			15.3, 2.3, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "stairs"})
	_brzeska_range([[351.59, 20.42], [351.82, 33.73], [346.66, 33.69], [345.4, 20.42]],
			15.1, 2.2, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	# Brzeska 2's upper link clears the side street; the low collision starts at the corner body.
	_brzeska_grade(384.0, 8.0)
	var corner := Color("#b9b8b0")
	_brzeska_deck([[367.74, 6.62], [394.73, 6.88], [395.03, 25.24], [382.75, 25.18],
		[382.72, 18.64], [367.73, 19.53]], 19.0, corner, Color("#a5a5a0"), -1.4,
			{0: "2_Brzeska", 1: "2_Kijowska", 4: "ward"})
	var link := [[351.66, 10.12], [367.63, 10.06], [367.64, 19.5], [351.67, 19.48]]
	_brzeska_deck(link, 18.4, Color("#68777b"), deck, 8.2, {0: "bridge", 2: "bridge"})
	_soffit(_lpoly(link), _g + 8.2, Color("#6d7576"))
	_brzeska_deck([[381.21, 8.37], [392.41, 8.49], [392.52, 16.07], [381.23, 16.04]],
			21.0, corner, BRZESKA_ZINC, 18.98)
	_brzeska_range([[382.8, 25.35], [383.06, 59.73], [397.12, 59.64], [397.05, 25.4]],
			17.2, 3.1, Color("#c6baaa"), BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "5_Kijowska", 0: "ward"})




# --- Dawna Dyrekcja Okręgowa Kolei Państwowych, Targowa 74 (docs/landmarks/specs/targowa74.md) ---
# Two U-shaped wings of four 5-storey bars under green copper hips with pointed dormers, joined by
# an 8-storey flat-roofed spine; the west court is closed toward Targowa by a free Doric portico,
# the east court by a low gatehouse. Local frame: u from the Targowa end (SW) toward the NE,
# v from Wileńska (NW, v = 0) toward Solidarności (SE, v = 60), all metres (outline fit to the
# 3D Tiles top view, 2026-12-19).

const T74_ORIGIN := Vector2(726.196, -2378.630)
const T74_AXIS := Vector2(0.821945, -0.569566)
## The colours are today's (Street View 2023-24 and the 3D view, sampled in sun and shade).
const T74_WALL := Color("#d6d5d0")  # white / light grey render (Street View 2023-24 reads it neutral)
const T74_LIGHT := Color("#e0dfdb")  # the pilasters and upper piers, a shade lighter
const T74_ACCENT := Color("#a9a69d")  # the plinth, the pilasters' flutes and the cartouche
const T74_FRAME := Color("#f2f0ea")  # white window frames
const T74_GLASS := Color("#3a434a")
const T74_COPPER := Color("#7d8b78")  # the patinated copper roofs (one step greyer than the first build's)
const T74_FLAT := Color("#858a8c")  # the flat roofs: grey membrane (#8d8d88 in the 3D view; cooler so the sun leaves it grey)
const T74_PLANT := Color("#9c9d99")  # the spine's roof plant boxes
const T74_PENT := Color("#aeb0b0")  # the roof penthouses' grey render
const T74_RAIL := Color("#a9adae")  # the garden railing, painted light grey (Street View 09eds)
const T74_GATE := Color("#4a4d4f")  # the portico's iron gates
const T74_BRICK := Color("#5a3f36")  # the chimneys' dark brick crowns
const T74_SIGN := Color("#f4f6f8")  # the white rooftop letters, lit all night
const T74_DOOR := Color("#c9a66e")  # the lit entrance doors in the courts (warm lobby light)
const T74_BASE := 9.4  # top of the two-storey giant-order base (frieze 8.2 to 9.4)
const T74_EAVE := 21.45  # the bars' eave (cornice ring from 21.0)
const T74_RISE := 5.5  # the bars' hips: eave to ridge
const T74_SPINE := 29.6  # the spine's wall top (parapet over it)
const T74_UPPER := [10.9, 14.4, 17.9]  # sills of the three upper storeys
## The four bars: u0, u1, outer pavilion v, outer mid v, inner mid v, inner pavilion v, the u
## where the first pavilion ends and the last begins, and whether the outer face is a hero side.
const T74_BARS := [
	[0.0, 50.9, 0.8, 2.7, 17.2, 19.15, 6.5, 44.4, false],
	[0.0, 51.2, 59.45, 57.5, 42.95, 41.0, 6.4, 44.8, true],
	[106.3, 157.5, 0.1, 2.1, 16.5, 18.5, 112.6, 151.0, false],
	[106.3, 157.5, 59.9, 58.0, 43.5, 41.5, 112.8, 151.1, true],
]


func _find_targowa74() -> void:
	_add_site("targowa74", [_outline_at(Vector2(808.0, -2400.0))])


## The site's own frame; every kit_front resets the night profile, so it is set again here.
func _t74_frame() -> void:
	kit_front(T74_ORIGIN, T74_ORIGIN + T74_AXIS)
	kit_night("office_late")  # Profile: office_late (a state office after hours: a few runs lit late)


## A front from local (u0, v0) to (u1, v1); v of the new frame points out to the left of that run.
func _t74_face(u0: float, v0: float, u1: float, v1: float) -> float:
	var n := Vector2(-T74_AXIS.y, T74_AXIS.x)
	var w := kit_front(T74_ORIGIN + T74_AXIS * u0 + n * v0, T74_ORIGIN + T74_AXIS * u1 + n * v1)
	kit_night("office_late")  # Profile: office_late
	return w


func _build_targowa74(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	for bar: Array in T74_BARS:
		_t74_bar(bar)
	_t74_spine()
	_t74_portico()
	_t74_gatehouse()
	_t74_garden_fence()
	_mode = M_STONE


## One bar: walls (plinth band, base, and the court's and Wileńska's upper floors on the plaster
## window grid), the base cornice, the eave cornice, the copper hip with its pavilion noses,
## dormers and chimneys, then the dressed fronts.
func _t74_bar(bar: Array) -> void:
	var u0: float = bar[0]
	var u1: float = bar[1]
	var vo: float = bar[2]
	var vm: float = bar[3]
	var im: float = bar[4]
	var ip: float = bar[5]
	var p0: float = bar[6]
	var p1: float = bar[7]
	var hero: bool = bar[8]
	var g := _g
	_t74_frame()
	var ring := kit_ccw(_lpoly([[u0, vo], [p0, vo], [p0, vm], [p1, vm], [p1, vo], [u1, vo],
		[u1, ip], [p1, ip], [p1, im], [p0, im], [p0, ip], [u0, ip]]))
	var run := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var la := _local(a)
		var lb := _local(b)
		var court := absf(la.y - lb.y) < 0.05 and (absf(la.y - im) < 0.05 or absf(la.y - ip) < 0.05)
		# Wileńska's mid front (not a hero side) keeps its three upper rows on the plaster grid too.
		var street_grid := not hero and absf(la.y - vm) < 0.05 and absf(lb.y - vm) < 0.05
		_mode = M_STONE
		_wall(a, b, g - 0.6, g + 0.7, out, T74_ACCENT, run)
		if court or street_grid:
			_wall(a, b, g + 0.7, g + 9.8, out, T74_WALL, run)
			_mode = M_STONE + 0.125  # building.gdshader court_grid: three upper rows at 0 triangles
			# The grid's 3.2 m bays from the pavilion's corner (the front's own bay is 3.16 m).
			_wall(a, b, g + 9.8, g + T74_EAVE, out, T74_WALL, 0.0 if street_grid else run)
		else:
			_wall(a, b, g + 0.7, g + T74_EAVE, out, T74_WALL, run)
		run += a.distance_to(b)
	_mode = M_STONE
	_collide(ring)
	# The base cornice over the giant order: deep, with a dark shadow band under it.
	kit_ledge_ring(ring, g + T74_BASE - 0.16, 0.16, T74_WALL.darkened(0.3), 0.36)
	kit_ledge_ring(ring, g + T74_BASE, 0.4, T74_LIGHT, 0.6)
	kit_cornice_ring(ring, g + 21.0, T74_LIGHT, 0.45, 0.6)
	# The hip over the bar's body, and a small hip nose over each pavilion's projection.
	var lo := minf(vm, im)
	var hi := maxf(vm, im)
	var cu := (u0 + u1) * 0.5
	var cv := (lo + hi) * 0.5
	var hv := (hi - lo) * 0.5
	var eave := g + T74_EAVE
	var pitch := T74_RISE / (hv - 0.15)
	_hip(cu, cv, (u1 - u0) * 0.5, hv, eave, T74_RISE, T74_COPPER)
	for pu: Array in [[u0, p0], [p1, u1]]:
		var mu := (float(pu[0]) + float(pu[1])) * 0.5
		var hu := (float(pu[1]) - float(pu[0])) * 0.5
		for edge: Array in [[vo, vm], [ip, im]]:
			var e0: float = edge[0]
			var e1: float = edge[1]
			var d := absf(e1 - e0)
			# A steeper pitch than the body's: an equal one lays its end on the body's end slope.
			_hip(mu, e1, hu, d, eave, (d - 0.15) * pitch * 1.15, T74_COPPER.lightened(0.03))
	# Six pointed dormers on each long slope, and two chimneys with dark brick crowns on the ridge.
	var mid_u := kit_rhythm(p0, p1, [1, 1, 1, 1, 1, 1])
	for slope: Array in [[lo, 1.0], [hi, -1.0]]:
		var ev: float = slope[0]
		var s: float = slope[1]
		var out := -_b * s
		for du: float in mid_u:
			kit_peak_dormer(_w(du, ev + s * 1.7), out, eave + 1.7 * pitch, 1.6, 2.0, pitch, T74_COPPER)
	for f: float in [0.3, 0.7]:
		var ch := lerpf(u0, u1, f)
		kit_chimney(ch, cv - 2.0, eave + (hv - 2.0) * pitch - 0.3, 2.2, T74_WALL.darkened(0.1), 0.9, T74_BRICK)
	# The fronts: the outer long side, both ends, the court side.
	var s_out := 1.0 if vo > im else -1.0
	var length := u1 - u0
	if s_out > 0.0:
		_t74_face(u0, vm, u1, vm)
	else:
		_t74_face(u1, vm, u0, vm)
	_t74_long(length, p0 - u0, absf(vo - vm), 2 if hero else 1)
	# The two ends: the Targowa end (u0 of the west bars) is a hero side.
	var west := u0 < 1.0
	var v_a := minf(vo, ip)
	var v_b := maxf(vo, ip)
	_t74_face(u0, v_a, u0, v_b)
	_t74_end(v_b - v_a, 2 if west else 0)
	_t74_face(u1, v_b, u1, v_a)
	_t74_end(v_b - v_a, 0)
	# The court side: the two base rows as panes (the plaster grid draws the upper three).
	if s_out > 0.0:
		_t74_face(u1, im, u0, im)
	else:
		_t74_face(u0, im, u1, im)
	var cols := kit_rhythm(p0 - u0, p1 - u0, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	kit_panes(cols, [g + 1.1], 1.4, 2.3, T74_GLASS)
	kit_panes(cols, [g + 4.65], 1.4, 2.9, T74_GLASS)


## A long outer front on the current frame (face 0 = the mid wall, u 0..length): a pavilion of
## `pw` at each end standing `proud` out, one window column each, and twelve columns between.
## The piers stand between the window columns (Street View 7_VCoq: a pilaster a window wide
## between every two windows), so none at the pavilions' inner corners. A stone ball stands on
## the pavement at the foot of every pier of the long street fronts.
func _t74_long(length: float, pw: float, proud: float, level: int) -> void:
	var mid := kit_rhythm(pw, length - pw, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	var bay := (length - 2.0 * pw) / 12.0
	var piers: Array[float] = []
	for k in range(1, 12):
		piers.append(pw + bay * k)
	kit_face(0.0)
	_t74_dress(mid, piers, pw, length - pw, level, level == 2)
	_t74_balls(piers, 0.0)
	for side: Array in [[0.0, pw], [length - pw, length]]:
		var a: float = side[0]
		var b: float = side[1]
		kit_face(proud)
		var pp: Array[float] = [a + 0.75, b - 0.75]
		_t74_dress([(a + b) * 0.5], pp, a, b, level, true)
		_t74_balls(pp, proud)
	kit_face(0.0)


## The stone balls along the plinth (Street View 7_VCoq, j0lXB): one 0.5 m ball at the foot of each
## pier, on the pavement in front of the plinth.
func _t74_balls(piers: Array, face: float) -> void:
	for c: float in piers:
		kit_stone_ball(c, face + 0.6, _g, 0.26, T74_LIGHT.darkened(0.04))


## A bar's end front (five window columns across `width`); piers between the columns.
func _t74_end(width: float, level: int) -> void:
	var bay := width / 5.0
	var cols := kit_rhythm(0.0, width, [1, 1, 1, 1, 1])
	var piers: Array[float] = []
	for k in range(1, 5):
		piers.append(bay * k)
	_t74_dress(cols, piers, 0.0, width, level, true)


## The dress of one stretch of front: the giant order of the base (fluted pilasters a window wide
## and 0.2 m proud, grilled ground windows, French balconies on the first floor) under a frieze of
## shields over the pilasters and the windows, and three upper storeys of white-framed casements in
## window columns set back between continuous piers (`level` 2, the hero sides). Level 1 (Wileńska,
## a street side that is not a hero) keeps the rhythm in plain casements and flat piers, its upper
## rows on the plaster grid unless `uppers` (the pavilions); level 0 (the ends seen past the courts
## and the yard) bare panes.
func _t74_dress(cols: Array, piers: Array, u0: float, u1: float, level: int, uppers := true) -> void:
	var g := _g
	# The frieze: a shield over every pilaster and every window (two a bay), on a band a shade
	# darker than the wall; the hero sides add the triglyphs between them.
	var at: Array = []
	for c in cols:
		at.append(float(c))
	for c in piers:
		at.append(float(c))
	at.sort()
	kit_shield_frieze(u0, u1, g + 8.2, 1.2, at, 0.9, T74_WALL.darkened(0.06), T74_LIGHT, level == 2)
	var upper: Array = []
	for y: float in T74_UPPER:
		upper.append(g + y)
	if level < 2:
		for c: float in piers:
			kit_lesenes(c - 0.55, c + 0.55, g + 0.7, g + 8.2, 1, T74_LIGHT, 1.1)
	if level == 0:
		kit_panes(cols, [g + 1.1], 1.4, 2.3, T74_GLASS)
		kit_panes(cols, [g + 4.65], 1.4, 2.9, T74_GLASS)
		kit_panes(cols, upper, 1.3, 2.0, T74_GLASS)
		return
	if level == 1:
		# A street side that is not a hero (Wileńska): white frames without bars or sills
		# (facade-kit.md section 9: drop the bars, then the sill, before a window).
		kit_casements(cols, [g + 1.1], 2.3, 0.7, T74_FRAME, T74_GLASS, Bars.NONE, false)
		kit_casements(cols, [g + 4.65], 2.9, 0.7, T74_FRAME, T74_GLASS, Bars.MULLION, false)
		if uppers:
			kit_casements(cols, upper, 2.0, 0.65, T74_FRAME, T74_GLASS, Bars.NONE, false)
		return
	# The giant order: pilasters about a window wide, 0.2 m proud, four dark flutes on the light pier.
	kit_fluted_lesenes(piers, g + 0.7, g + 8.2, 1.4, T74_LIGHT, 4, 0.2, T74_ACCENT)
	# The upper storeys: the window columns are a recessed strip (its spandrels a shade darker)
	# between piers running from the base cornice to the eave cornice.
	var edges: Array[float] = [u0]
	for c: float in piers:
		edges.append(c)
	edges.append(u1)
	edges.sort()
	for k in edges.size() - 1:
		var a := edges[k] + (0.0 if k == 0 else 0.45)
		var b := edges[k + 1] - (0.0 if k == edges.size() - 2 else 0.45)
		_kquad(a, b, g + 9.8, g + 20.6, _face + 0.025, T74_WALL.darkened(0.06))
	kit_proud_lesenes(piers, g + 9.8, g + 20.6, 0.9, 0.15, T74_LIGHT)
	for c: float in cols:
		kit_casement(c, g + 1.1, 2.3, 0.7, T74_FRAME, T74_GLASS, Bars.GRID, false)
		kit_french_balcony(c, g + 4.65, 2.9, 0.7, T74_FRAME, PAL_IRON, T74_GLASS)
		for y: float in upper:
			kit_casement(c, y, 2.0, 0.65, T74_FRAME, T74_GLASS, Bars.CROSS, false)


## The 8-storey spine between the two U's, its SE risalit, the low NW frontispiece, the four
## links to the bars, the two pedimented entrance blocks in the courts, the roof plant and
## penthouses and the white rooftop letters over the Targowa court.
func _t74_spine() -> void:
	var g := _g
	_t74_frame()
	var top := g + T74_SPINE
	var ring := kit_ccw(_lpoly([[42.4, 22.3], [115.1, 22.3], [115.1, 37.8], [87.3, 37.8], [87.3, 38.3],
		[70.0, 38.3], [70.0, 37.8], [42.4, 37.8]]))
	var run := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var la := _local(a)
		var lb := _local(b)
		# The NW face (to Wileńska's forecourt) and the NE face (the east court) take the plaster
		# window grid; the SW and SE faces are dressed below.
		var grid := (absf(la.y - 22.3) < 0.05 and absf(lb.y - 22.3) < 0.05) or (absf(la.x - 115.1) < 0.05 and absf(lb.x - 115.1) < 0.05)
		_mode = M_STONE
		_wall(a, b, g - 0.6, g + 0.7, _out(ring, a, b), T74_ACCENT, run)
		_mode = M_STONE + 0.125 if grid else M_STONE
		_wall(a, b, g + 0.7, top, _out(ring, a, b), T74_WALL, run)
		run += a.distance_to(b)
	_mode = M_STONE
	_cap(ring, top, T74_FLAT)
	_parapet(ring, top, 0.7, T74_WALL.darkened(0.04))
	_collide(ring)
	# The roof (3D Tiles top view and h045 / h315): a one-storey penthouse near each end and two
	# rows of grey plant boxes along the centreline between them.
	for pu: float in [47.2, 110.3]:
		_kbox(pu - 3.0, pu + 3.0, 25.5, 34.5, top, top + 3.2, T74_PENT)
	var plant := 0
	for row: Array in [[53.0, 4], [74.5, 2], [93.0, 4]]:
		var start: float = row[0]
		var n: int = row[1]
		for k in n:
			var pu := start + 2.7 * k
			var h := 1.6 if plant % 2 == 0 else 2.3
			var tone := T74_PLANT if plant % 3 != 1 else T74_PLANT.darkened(0.14)
			_kbox(pu, pu + 2.0, 28.5, 31.5, top, top + h, tone)
			plant += 1
	# Links to the bars (as tall as the bars, flat-roofed).
	for r: Rect2 in [Rect2(46.1, 19.1, 3.4, 3.3), Rect2(46.3, 37.8, 3.5, 3.3), Rect2(107.7, 18.6, 3.5, 3.7),
			Rect2(107.7, 37.8, 3.5, 3.7)]:
		var link := _lrect(r)
		# A little under the eave: level with it, the roof meets the cornice ring's top strip.
		_prism(link, g - 0.6, g + T74_EAVE - 0.4, T74_WALL, T74_FLAT, M_STONE, M_STONE)
		_collide(link)
	# The NW frontispiece, four storeys.
	var front := _lrect(Rect2(70.0, 18.5, 17.3, 3.9))
	_prism(front, g - 0.6, g + 15.0, T74_WALL, T74_FLAT, M_STONE, M_STONE)
	_collide(front)
	kit_ledge_ring(front, g + 15.0, 0.4, T74_LIGHT, 0.3)
	_t74_face(87.3, 18.5, 70.0, 18.5)
	var fcols := kit_rhythm(0.0, 17.3, [1, 1, 1, 1, 1])
	kit_panes(fcols, [g + 1.2, g + 4.8, g + 8.4, g + 12.0], 1.3, 2.2, T74_GLASS)
	# The entrance blocks in the courts: two storeys under a pediment, the door lit at night (the
	# portico's court lamp: the gate reads as an opening).
	_t74_frame()
	for e: Array in [[37.0, 42.4], [120.5, 115.1]]:
		var uf: float = e[0]
		var ub: float = e[1]
		var block := _lrect(Rect2(minf(uf, ub), 24.0, 5.4, 12.0))
		_prism(block, g - 0.6, g + 8.5, T74_WALL, Color.TRANSPARENT, M_STONE, M_STONE)
		_gable(uf, ub, 30.0, 6.0, g + 8.5, 2.6, T74_WALL, T74_FLAT, false)
		_collide(block)
	_t74_face(37.0, 24.0, 37.0, 36.0)
	_t74_court_door()
	_t74_face(120.5, 36.0, 120.5, 24.0)
	_t74_court_door()
	# The SW face over the Targowa court: four columns of offices round a tall stair window, and
	# the white letters on the roof's edge.
	_t74_face(42.4, 22.3, 42.4, 37.8)
	var rows: Array = []
	for k in 8:
		rows.append(g + 1.2 + 3.6 * k)
	var sw := kit_rhythm(0.0, 15.5, [1, 1, 1.2, 1, 1])
	kit_panes([sw[0], sw[1], sw[3], sw[4]], rows.slice(3), 1.3, 2.1, T74_GLASS)
	kit_stair_strip(sw[2], g + 11.6, top - 0.8, 0.7, T74_FRAME, T74_GLASS, 3.6)
	kit_wall(3.6, 11.9, top + 0.7, top + 2.7, T74_GATE)  # the letters' rack on the roof's edge
	kit_letters("KOLEJ", 7.75, top + 0.9, 1.6, T74_SIGN, M_LAMP, true)
	# The SE face over the garden (Street View 09eds): strong piers with the windows in pairs
	# between them, the SW section's top row round-headed.
	for seg: Array in [[49.8, 70.0, true], [87.3, 107.7, false]]:
		var sw0: float = seg[0]
		var sw1: float = seg[1]
		var arched: bool = seg[2]
		_t74_face(sw0, 37.8, sw1, 37.8)
		var span := sw1 - sw0
		kit_proud_lesenes([0.45, span / 3.0, span * 2.0 / 3.0, span - 0.45], g + 0.7, top, 0.9, 0.15, T74_LIGHT)
		var pairs: Array = []
		for k in 3:
			var c := span * (k + 0.5) / 3.0
			pairs.append(c - 1.35)
			pairs.append(c + 1.35)
		kit_panes(pairs, rows.slice(0, 7), 1.3, 2.1, T74_GLASS)
		if arched:
			kit_panes(pairs, [rows[7]], 1.3, 1.6, T74_GLASS)
			for c: float in pairs:
				var y: float = rows[7] + 1.6
				for k in 4:
					var a0 := PI * k / 4.0
					var a1 := PI * (k + 1) / 4.0
					_ktri(c, y, c + cos(a0) * 0.65, y + sin(a0) * 0.65, c + cos(a1) * 0.65, y + sin(a1) * 0.65, _face + 0.05, T74_GLASS)
		else:
			kit_panes(pairs, [rows[7]], 1.3, 2.1, T74_GLASS)
	_t74_face(70.0, 38.3, 87.3, 38.3)
	var rcols := kit_rhythm(0.0, 17.3, [1, 1, 1.2, 1, 1])
	kit_panes([rcols[0], rcols[1], rcols[3], rcols[4]], rows, 1.3, 2.1, T74_GLASS)
	kit_stair_strip(rcols[2], g + 1.0, top - 0.8, 0.7, T74_FRAME, T74_GLASS, 3.6)


## An entrance block's front on the current frame (12 m wide): a tall door between two windows a
## floor, under the frieze band. The door glows warm all night and throws a pool on the court.
func _t74_court_door() -> void:
	var g := _g
	kit_shield_frieze(0.0, 12.0, g + 7.3, 1.2, [1.2, 3.6, 6.0, 8.4, 10.8], 0.9, T74_WALL.darkened(0.06), T74_LIGHT)
	kit_gateway(6.0, g, 3.6, 1.2, T74_LIGHT, false)
	kit_lobby(5.0, 7.0, 3.2, T74_DOOR)
	kit_paving_spill(3.0, 9.0, 0.3, 7.0, T74_DOOR)
	kit_panes([2.4, 9.6], [g + 1.2, g + 4.5], 1.3, 2.2, T74_GLASS)


## The free-standing portico closing the west court toward Targowa: a two-step stylobate, two rows
## of six round fluted Doric columns with a wider middle opening, the entablature with its frieze of
## shields and triglyphs, a projecting horizontal cornice, the pediment framed by raking cornices
## round an oval cartouche, and see-through iron gates between the back columns.
func _t74_portico() -> void:
	var g := _g
	_t74_frame()
	var vs: Array[float] = [20.5, 23.95, 27.4, 32.6, 36.05, 39.5]
	_kbox(-1.0, 7.0, 18.8, 41.3, g - 0.4, g + 0.12, T74_ACCENT)
	_kbox(-0.6, 7.0, 19.2, 40.9, g + 0.12, g + 0.3, T74_ACCENT.lightened(0.08))
	for u: float in [0.75, 5.9]:
		for v: float in vs:
			# 1.4 m across (Street View wYto: the shafts about 1.3-1.4 m, the openings about 1.5
			# diameters); round, 16 faces in light and shade.
			kit_column(u, v, g + 0.3, g + 8.1, T74_LIGHT, 0.7, Order.DORIC)
			_collide(_rect(u, v, 0.75, 0.75))
	_kbox(-0.3, 6.9, 19.3, 40.8, g + 8.1, g + 9.65, T74_WALL)
	# The horizontal cornice, 0.4 m proud all round.
	_kbox(-0.7, 7.3, 18.9, 41.2, g + 9.65, g + 9.95, T74_LIGHT)
	_gable(-0.3, 6.9, 30.05, 11.0, g + 9.95, 4.35, T74_WALL, T74_COPPER.darkened(0.2))
	# The gates between the back columns: iron bars every quarter metre, the court behind shows.
	for k in vs.size() - 1:
		_t74_face(5.9, vs[k] + 0.7, 5.9, vs[k + 1] - 0.7)
		kit_railing(0.0, vs[k + 1] - vs[k] - 1.4, g + 0.3, g + 3.4, T74_GATE, 0.25, 0.1)
		# R20-M1: the gate is closed iron; a car must not pass between the columns (the service
		# approach from Targowa ends here).
		# (World points: the face above moved the frame.)
		var gn := Vector2(-T74_AXIS.y, T74_AXIS.x)
		var g0 := T74_ORIGIN + T74_AXIS * 5.8 + gn * (vs[k] + 0.7)
		var g1 := T74_ORIGIN + T74_AXIS * 5.8 + gn * (vs[k + 1] - 0.7)
		var gw := T74_AXIS * 0.2
		_collide(PackedVector2Array([g0, g1, g1 + gw, g0 + gw]))
	_t74_face(-0.3, 19.3, -0.3, 40.8)
	var at: Array = []
	for k in 12:
		at.append(0.9 + k * 1.79)
	kit_shield_frieze(0.0, 21.5, g + 8.5, 1.1, at, 0.8, T74_WALL.darkened(0.06), T74_LIGHT, true)
	# The pediment's front: raking cornices 0.4 m out over the gable, the tympanum in shade.
	kit_pediment(10.75, 11.4, g + 9.95, 4.56, T74_LIGHT, T74_COPPER.darkened(0.2), 0.4,
			T74_WALL.darkened(0.08), 0.45)
	kit_face(0.4)
	kit_cartouche(10.75, g + 10.75, 1.8, 2.2, T74_ACCENT)
	kit_face(0.0)


## The east court's low gatehouse toward the yard: one storey under a copper hip. No street
## photo shows its yard side, so it stays plain.
func _t74_gatehouse() -> void:
	var g := _g
	_t74_frame()
	var house := _lrect(Rect2(151.5, 19.0, 6.0, 22.0))
	_prism(house, g - 0.6, g + 6.5, T74_WALL, Color.TRANSPARENT, M_STONE, M_STONE)
	_hip(154.5, 30.0, 3.0, 11.0, g + 6.5, 2.0, T74_COPPER)
	_collide(house)


## The garden front on al. Solidarności between the two SE bars (Street View 09eds h293): a 2.4 m
## iron railing on a low concrete plinth at the back of the pavement, a double drive gate with a
## white foot plate and a wicket beside it near the NE bar. The lawn and the big trees behind it
## are the map's (the ground bake and the GUGiK tree layer), not the site's.
func _t74_garden_fence() -> void:
	var g := _g
	var v := 59.6
	var w := _t74_face(51.2, v, 106.3, v)
	# The gates (local u from the SW bar's end): the drive gate 44.8 to 50.3, the wicket to 54.1.
	var drive0 := 44.8
	var drive1 := 50.3
	var wicket1 := 54.1
	_kbox(0.0, drive0, -0.15, 0.15, g - 0.3, g + 0.45, T74_WALL.darkened(0.12))
	_kbox(drive1, w, -0.15, 0.15, g - 0.3, g + 0.45, T74_WALL.darkened(0.12))
	kit_railing(0.0, drive0, g + 0.45, g + 2.4, T74_RAIL)
	kit_railing(drive0 + 0.15, drive1 - 0.15, g + 0.05, g + 2.4, T74_RAIL)
	_kbox(drive0 + 0.15, drive1 - 0.15, -0.3, -0.05, g - 0.3, g + 0.55, T74_LIGHT)  # the gate's white foot plate
	kit_railing(drive1, wicket1, g + 0.45, g + 2.55, T74_RAIL)
	kit_railing(wicket1, w, g + 0.45, g + 2.4, T74_RAIL)
	for u: float in [drive0, drive1, wicket1]:
		_kbox(u - 0.12, u + 0.12, -0.12, 0.12, g - 0.3, g + 2.7, T74_RAIL)
	_t74_frame()
	_collide(_lrect(Rect2(51.2, v - 0.15, 55.1, 0.3)))
