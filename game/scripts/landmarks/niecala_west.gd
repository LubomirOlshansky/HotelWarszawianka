extends "res://scripts/landmarks/shared.gd"
## Whole houses round Niecała and Moliera from the 2026-12-26 lane's 3D-view inventory.
## The mapped plans own replacement. The roof levels and facade rhythms come from the site specs.

const NW_WHITE := Color("#f1eee6")
const WIEZA_WALL := Color("#e6dfcf")
const WIEZA_FRAME := Color("#5a4a42")
const WIEZA_ROOF := Color("#6c7480")
const WIEZA_GREEN := Color("#8fb498")
const WIEZA_PINK := Color("#ded6d6")
const WIEZA_APRICOT := Color("#dfba92")
const WIEZA_PLINTH := Color("#86888b")
const WIEZA_MILK := Color("#b2c2c7")
const WIEZA_N := Vector2(-1054.5, -923.4)
const WIEZA_N_JOINT := Vector2(-1061.6, -914.2)
const WIEZA_S_JOINT := Vector2(-1072.9, -899.8)
const WIEZA_S := Vector2(-1080.6, -890.1)

const MOL_WALL := Color("#e9e8e3")
const MOL_SHADOW := Color("#3b3f45")
const MOL_ROOF := Color("#585c61")
const MOL_N := Vector2(-885.4, -1210.8)
const MOL_S := Vector2(-850.9, -1148.8)

const PARK_STONE := Color("#d2ccbf")
const PARK_GLASS := Color("#3a3432")
const PARK_CLAY := Color("#b9775a")
const PARK_ROOF := Color("#7d868c")
const PARK_POST := Color("#644638")

const SCHOOL_WALL := Color("#ddd6c4")
const SCHOOL_ROOF := Color("#5d6268")
const SCHOOL_OCHRE := Color("#bd9a63")
const SCHOOL_CONCRETE := Color("#a4a6a5")


func _find_niecala_west() -> void:
	# The supplied middle and school points graze their re-entrant courts. Probe inside the wings.
	_nw_take("niecala_wieza", [Vector2(-1067, -926), Vector2(-1075, -916), Vector2(-1085, -903)])
	_nw_take("moliera8", [Vector2(-856, -1181)])
	_nw_take("niecala_park", [Vector2(-1069, -860)])
	_nw_take("niecala_szkola", [Vector2(-1140, -894), Vector2(-1157, -922)])


func _nw_take(key: String, probes: Array[Vector2]) -> void:
	var plans: Array[PackedVector2Array] = []
	var coverage: Array[PackedVector2Array] = []
	for at in probes:
		var plan := _tallest_at(at)
		if plan.is_empty() or plans.has(plan):
			return
		plans.append(plan)
		coverage.append(plan)
		# The OSM fallback tests the mean of the vertices, even for a concave building.
		var mean := _centre(plan)
		if not Geometry2D.is_point_in_polygon(mean, plan):
			coverage.append(_box_poly(Rect2(mean - Vector2(0.1, 0.1), Vector2(0.2, 0.2))))
	_add_site(key, coverage)
	sites[-1]["plans"] = plans
	sites[-1]["quiet"] = true


## Sample each wall at its corners and along its length, with a sill datum at the entrance side.
func _nw_base(ring: PackedVector2Array) -> float:
	var foot := _ground_under(ring)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var steps := ceili(a.distance_to(b) / 4.0)
		for j in range(1, steps):
			var p := a.lerp(b, float(j) / steps)
			foot = minf(foot, map.terrain_height(p.x, p.y))
	return foot - 0.35


func _nw_set_ground(a: Vector2, b: Vector2, out: Vector2) -> void:
	_g = 0.0
	for t: float in [0.2, 0.5, 0.8]:
		var at := a.lerp(b, t) + out * 1.5
		_g += map.terrain_height(at.x, at.y) / 3.0


func _nw_rows(first: float, pitch: float, count: int) -> Array:
	var rows := []
	for i in count:
		rows.append(_g + first + i * pitch)
	return rows


func _build_niecala_wieza(site: Dictionary) -> void:
	var plans: Array[PackedVector2Array] = site["plans"]
	_nw_set_ground(WIEZA_N, WIEZA_S, Vector2(0.79, 0.62))
	var top: Array[float] = [_g + 27.4, _g + 24.1, _g + 27.4]
	var street: Array[Vector2] = [WIEZA_N, WIEZA_N_JOINT, WIEZA_S_JOINT, WIEZA_S]
	kit_night("flats_warm")

	for volume in plans.size():
		var ring := plans[volume]
		var foot := _nw_base(ring)
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var out := _out(ring, a, b)
			var party := false
			for other in plans.size():
				if other == volume:
					continue
				var neighbour := plans[other]
				for j in neighbour.size():
					if b.is_equal_approx(neighbour[j]) and a.is_equal_approx(neighbour[(j + 1) % neighbour.size()]):
						party = true
						_wall(a, b, top[other], top[volume], out, WIEZA_WALL)
						break
			if party:
				continue
			var east := a.is_equal_approx(street[volume]) and b.is_equal_approx(street[volume + 1])
			var north_end := volume == 0 and out.y < -0.70
			if (east or north_end) and volume != 1:
				var transition := _g + 6.42
				_wall(a, b, foot, _g + 0.83, out, WIEZA_PLINTH)
				_wall(a, b, _g + 0.83, transition, out, WIEZA_APRICOT)
				_wall(a, b, transition, top[volume], out, WIEZA_PINK)
			else:
				_wall(a, b, foot, top[volume], out, WIEZA_PINK if east else WIEZA_WALL)
			_collide(PackedVector2Array([a, b]), false)
			if east:
				continue
			var w := kit_front_out(a, b, out)
			if w < 3.4:
				continue
			if volume == 2 and a.is_equal_approx(WIEZA_S):
				_nw_south_loggias(w)
				continue
			kit_flat(5.4, true) # Profile: flats_warm
			var rows := _nw_rows(1.25, 3.24, 8) if volume != 1 else _nw_rows(4.4, 2.94, 7)
			var rhythm := _spread(0.35, w - 0.35, maxi(1, roundi(w / 4.0)))
			if volume == 0 and out.x < -0.7 and w > 7.0:
				for y: float in rows:
					kit_balcony_run(w * 0.5 - 0.95, w * 0.5 + 0.95, y - 0.36, Rail.GLASS,
							Color("#c8c1b3"), NW_WHITE, 0.86)
			kit_casements(rhythm, rows, 1.42, 0.68, NW_WHITE if north_end else WIEZA_FRAME,
					PAL_GLASS_DARK, Bars.NONE, false)

		if volume == 0:
			var end_width := kit_front_out(WIEZA_N, Vector2(-1070.9, -935.9), Vector2.UP)
			# Broad translucent panels face the green corner. Upper slabs are narrower.
			for floor_index in range(1, 8):
				var width_scale := 0.31 if floor_index == 1 else 0.22
				kit_balcony_run(0.20, end_width * width_scale, _g + 0.52 + floor_index * 3.24,
						Rail.GLASS, WIEZA_MILK, NW_WHITE, 1.24)

		var width := kit_front_out(street[volume], street[volume + 1], Vector2.RIGHT)
		kit_flat(width / (5.0 if volume == 1 else 3.0), true) # Profile: flats_warm
		kit_shade(0.1, width - 0.1, top[volume] - 0.12, 0.20, WIEZA_PINK)
		if volume == 1:
			var cols := kit_rhythm(0.55, width - 0.55, [1, 1, 1, 1, 1])
			kit_casements(cols, _nw_rows(5.55, 2.74, 7), 1.76, 0.66, NW_WHITE, PAL_GLASS_DARK,
					Bars.MULLION, true)
			for floor_index in 4:
				kit_curved_balcony_run(cols[1], _g + 5.22 + floor_index * 2.74, 1.04, 0.77,
						PAL_DARK_STEEL, WIEZA_PINK)
			kit_ledge(0.22, width - 0.22, foot, _g - foot + 0.47, WIEZA_PLINTH, 0.11)
			for bay in [1, 2, 3]:
				kit_display_window(cols[bay], _g + 0.57, _g + 4.29, 1.48, Color("#343638"),
						Color("#626866"), false, bay == 2)
			for bay in [0, 4]:
				kit_display_window(cols[bay], _g + 0.16, _g + 4.13, 0.97, Color("#373535"),
						Color("#363633"), false, true)
				var canopy := PackedVector2Array()
				for k in 7:
					var angle := PI * float(k) / 6.0
					canopy.append(_w(cols[bay] - cos(angle) * 1.22, sin(angle) * 0.76 - 0.05))
				_hang(canopy, _g + 4.32, _g + 4.62, WIEZA_PINK, WIEZA_PINK, WIEZA_PINK.darkened(0.25))
			var pipe := Color("#232629")
			for u: float in [0.14, width - 0.14]:
				_lbox(u, 0.08, 0.055, 0.058, _g + 0.09, top[volume] - 0.17, pipe)
			_cap(ring, top[volume], WIEZA_GREEN)
			_kbox(0.55, width - 0.55, -7.66, -7.43, top[volume], top[volume] + 0.19,
					WIEZA_GREEN.darkened(0.14))
		else:
			var cols := kit_rhythm(0.5, width - 0.5, [1, 1, 1])
			kit_casements(cols, _nw_rows(1.35, 3.24, 8), 1.56, 0.77, NW_WHITE,
					PAL_GLASS_DARK, Bars.MULLION if volume == 0 else Bars.NONE, true)
			_rimmed(ring, top[volume], NW_WHITE, WIEZA_ROOF)
			for u: float in _spread(1.2, width - 1.2, 3):
				for v: float in [-5.7, -10.3]:
					_lbox(u, v, 0.49, 0.55, top[volume] + 0.05, top[volume] + 0.66,
							Color("#879198"), M_STONE, Color("#75808b"))
			if volume == 2:
				var mast := _w(width * 0.63, -7.9)
				var crown := Vector3(mast.x, top[volume] + 2.30, mast.y)
				_beam(Vector3(mast.x, top[volume] + 0.05, mast.y), crown, 0.11, PAL_DARK_STEEL)
				_beam(crown - Vector3(0.85, 0.21, 0), crown + Vector3(0.85, -0.21, 0), 0.067,
						PAL_ALUMINIUM)


## The loggia cells sit behind real white floor edges and full-height posts.
func _nw_south_loggias(width: float) -> void:
	var pitch := width / 3.0
	var first := _g + 0.77
	var step := 3.24
	kit_flat(pitch, true) # Profile: flats_warm
	for row in 8:
		var y := first + row * step
		for u: float in kit_rhythm(0.0, width, [1, 1, 1]):
			kit_loggia(u, y, 2.95, pitch * 0.5 - 0.25, Rail.GLASS, Color("#d0c6b5"),
					WIEZA_WALL, PAL_GLASS_DARK, 0.69)
		kit_ledge(0.10, width - 0.10, y - 0.20, 0.20, NW_WHITE, 0.40)
	for u: float in [0.11, pitch, pitch * 2.0, width - 0.11]:
		kit_proud_block(u - 0.10, u + 0.10, 0.35, first - 0.20, first + 8 * step - 0.19, NW_WHITE)
	kit_ledge(0.1, width - 0.1, first + 8 * step - 0.19, 0.24, NW_WHITE, 0.40)


func _build_moliera8(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["plans"][0]
	_nw_set_ground(MOL_N, MOL_S, Vector2(-0.87, 0.48))
	var foot := _nw_base(ring)
	var first := _g + 2.65
	var step := 2.82
	var top := first + 7 * step
	kit_night("flats_warm")

	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		_wall(a, b, foot, top, out, MOL_WALL)
		if a.is_equal_approx(MOL_S) and b.is_equal_approx(MOL_N):
			continue
		var w := kit_front_out(a, b, out)
		if out.x < 0.35 or w < 4.0:
			continue
		kit_flat(w * 0.55, true) # Profile: flats_warm
		var rows := _nw_rows(3.28, step, 7)
		kit_casements([w * 0.31, w * 0.69], rows, 1.64, minf(w * 0.13, 0.97),
				PAL_DARK_STEEL, PAL_GLASS_DARK, Bars.NONE, false)
		if w > 9.0:
			for y: float in rows:
				kit_balcony_run(w * 0.50, w * 0.88, y - 0.36, Rail.SCREEN, Color("#9c9d98"),
						MOL_WALL, 0.82)

	_collide_span(ring, foot, top)
	_rimmed(ring, top, NW_WHITE, MOL_ROOF)
	# Four teeth and the south return, measured in the Moliera frontage frame. Each blade
	# crosses its wall return and carries into the roof, separating the dark deck fields.
	var width := kit_front(MOL_N, MOL_S)
	for blade: Vector2 in [Vector2(7.30, 15.39), Vector2(24.90, 15.55), Vector2(42.45, 15.40),
			Vector2(59.70, 15.76), Vector2(68.28, 12.47)]:
		_kbox(blade.x - 0.13, blade.x + 0.15, -blade.y - 0.29, -1.00, top + 0.05,
				top + 1.0, NW_WHITE)
		_kbox(blade.x - 0.13, blade.x + 0.15, -blade.y - 0.48, -blade.y + 3.2,
				foot, top + 0.05, NW_WHITE)
		_collide_span(_lrect(Rect2(blade.x - 0.13, -blade.y - 0.48, 0.28, 3.68)), foot, top + 0.05)
	for u: float in [3.2, 17.9, 35.7, 51.7, 63.2]:
		_lbox(u, -6.6, 0.57, 0.53, top + 0.05, top + 0.56, Color("#787d81"))
	var dish := _w(51.7, -7.65)
	var hub := Vector3(dish.x, top + 0.93, dish.y)
	var facing := Vector3(-0.6, 0.0, 0.8)
	_beam(Vector3(dish.x, top + 0.05, dish.y), hub, 0.10, PAL_ALUMINIUM)
	_disc(hub, facing, 0.65, 10, NW_WHITE)
	_disc(hub - facing * 0.03, -facing, 0.65, 10, PAL_PALE_CONCRETE)

	kit_flat(width / 24.0, true) # Profile: flats_warm
	var pitch := width / 24.0
	var bays := _spread(0.0, width, 24)
	kit_ledge(0.05, width - 0.05, foot, first - foot - 0.19, MOL_SHADOW, 0.09)
	kit_shade(0.05, width - 0.05, first - 0.20, 0.25, MOL_SHADOW, 0.15)
	for row in 7:
		var y := first + row * step
		kit_ledge(0.05, width - 0.05, y - 0.19, 0.19, MOL_WALL, 0.75)
		kit_shade(0.05, width - 0.05, y + step - 0.19, step - 0.19, MOL_SHADOW, 0.027)
		kit_proud_block(0.08, width - 0.08, 0.57, y, y + 0.77, Color("#a6a8a5"), 1)
		for u: float in bays:
			kit_casement(u, y + 0.31, 1.95, pitch * 0.31, Color("#777b7f"), MOL_SHADOW, Bars.NONE, false)
	for col in 25:
		var u := clampf(col * pitch, 0.10, width - 0.10)
		kit_proud_block(u - 0.085, u + 0.085, 0.68, first - 0.19, top - 0.19, NW_WHITE)
	kit_ledge(0.05, width - 0.05, top - 0.19, 0.24, NW_WHITE, 0.75)


func _build_niecala_park(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["plans"][0]
	var street_n := Vector2(-1079.3, -865.0)
	var corner_w := Vector2(-1087.0, -855.0)
	var corner_s := Vector2(-1084.2, -850.6)
	var south := Vector2(-1083.3, -849.7)
	var garden := Vector2(-1060.0, -848.8)
	_nw_set_ground(street_n, corner_w, Vector2.LEFT)
	var foot := _nw_base(ring)
	var terrace := _g + 22.0
	var top := _g + 27.4
	kit_night("flats_warm")
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var colour := Color("#e2dce2") if out.y < -0.58 else PARK_STONE
		_wall(a, b, foot, terrace, out, colour)
		if out.x > 0.55 and a.distance_to(b) > 3.0:
			var w := kit_front_out(a, b, out)
			kit_flat(5.6, true) # Profile: flats_warm
			kit_casements([w * 0.5], _nw_rows(4.0, 2.90, 6), 1.78, 0.66, PARK_POST, PARK_GLASS,
					Bars.NONE, false)
	_collide_span(ring, foot, terrace)
	_cap(ring, terrace, PARK_CLAY)
	kit_ledge_ring(ring, terrace - 0.34, 0.27, PARK_STONE.lightened(0.12), 0.14)
	var rim := _largest(Geometry2D.offset_polygon(ring, -0.22, Geometry2D.JOIN_MITER))
	for i in rim.size():
		var a := rim[i]
		var b := rim[(i + 1) % rim.size()]
		var w := kit_front_out(a, b, _out(rim, a, b))
		if w > 0.44:
			kit_ledge(0.06, w - 0.06, terrace, 0.68, NW_WHITE, 0.07)

	var width := kit_front_out(street_n, corner_w, Vector2.LEFT)
	_nw_park_grid(width)
	width = kit_front_out(south, garden, Vector2.DOWN)
	_nw_park_grid(width)

	width = kit_front_out(corner_w, corner_s, Vector2(-1.0, 1.0))
	kit_flat(width, true) # Profile: flats_warm
	for y: float in _nw_rows(4.00, 2.90, 6):
		kit_casement(width * 0.5, y, 2.19, 1.04, PARK_POST, PARK_GLASS, Bars.MULLION)
		kit_balcony(width * 0.5, y, 1.75, Balcony.ROUND, PARK_CLAY, NW_WHITE, 1.42)

	# One recessed 2-storey body leaves the terracotta deck open in an L to its south and east.
	kit_front(Vector2(-1078.0, -864.6), Vector2(-1063.5, -864.6))
	var upper := _lrect(Rect2(0, 0, 12.5, 9.6))
	_prism(upper, terrace, top, PARK_STONE, PARK_ROOF, M_STONE, M_STONE)
	_collide_span(upper, terrace, top)
	_lbox(2.25, 2.05, 1.52, 1.30, top, top + 1.58, Color("#a39f99"), M_STONE, PARK_ROOF)
	_lbox(8.40, 2.02, 1.39, 0.65, top, top + 0.54, Color("#939da3"))
	_lbox(10.36, 2.02, 0.47, 0.64, top, top + 0.82, Color("#8e999f"))
	for u: float in [2.75, 8.81]:
		kit_solar_rack(u - 1.40, u + 1.40, 4.80, 7.60, top, 2, Color("#344252"),
				Color("#858f96"), 0.53, 0.13)

	for i in [1, 2, 3]:
		var a := upper[i]
		var b := upper[(i + 1) % upper.size()]
		var out := _out(upper, a, b)
		width = kit_front_out(a, b, out)
		kit_flat(width / 4.0, true) # Profile: flats_warm
		var cols := kit_rhythm(0.6, width - 0.6, [1, 1, 1, 1])
		if out.x > 0.5 or out.y > 0.5:
			kit_casements(cols, [terrace + 0.34], 2.17, width / 8.0 - 0.24,
					PARK_POST, PARK_GLASS, Bars.MULLION, false)
		else:
			kit_casements(cols, [terrace + 0.36], 1.61, 0.50, PARK_POST, PARK_GLASS, Bars.MULLION, false)
		kit_casements(cols, [terrace + 3.36], 1.61, 0.50, PARK_POST, PARK_GLASS, Bars.MULLION, false)


func _nw_park_grid(width: float) -> void:
	var pitch := width / 3.0
	kit_flat(pitch, true) # Profile: flats_warm
	var cols := kit_rhythm(0.0, width, [1, 1, 1])
	for u: float in cols:
		kit_casement(u, _g + 0.49, 2.45, pitch * 0.37, PARK_POST, PARK_GLASS, Bars.MULLION,
				false, Color.TRANSPARENT, false)
	for y: float in _nw_rows(3.93, 2.90, 6):
		kit_ledge(0.15, width - 0.15, y - 0.25, 0.25, PARK_STONE.lightened(0.11), 0.38)
		kit_casements(cols, [y + 0.10], 2.40, pitch * 0.5 - 0.31, PARK_POST, PARK_GLASS,
				Bars.MULLION, false)
		kit_shade(0.15, width - 0.15, y - 0.25, 0.12, PARK_STONE)
	for u: float in [0.15, pitch, pitch * 2.0, width - 0.15]:
		kit_proud_block(u - 0.13, u + 0.13, 0.35, _g + 3.68, _g + 21.20, PARK_STONE)


func _build_niecala_szkola(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["plans"][0]
	# The mapped main wing contains a 28 cm jog in the court. Keep the major wall runs.
	var main := PackedVector2Array()
	for at in ring:
		if at.distance_to(Vector2(-1122.6, -887.8)) > 0.1:
			main.append(at)
	var foot := _nw_base(main)
	_g = map.terrain_height(-1147.0, -891.0)
	var top := _g + 7.6
	kit_night("public_dark")
	_cap(main, top, SCHOOL_ROOF)
	_collide_span(main, foot, top)
	for i in main.size():
		var a := main[i]
		var b := main[(i + 1) % main.size()]
		var out := _out(main, a, b)
		var w := kit_front_out(a, b, out)
		if w > 65.0:
			_wall(a, b, foot, top, out, SCHOOL_OCHRE)
			kit_ledge(0.05, w - 0.05, top - 0.14, 0.14, SCHOOL_ROOF, 0.10)
			var bays := 18
			var pitch := (w - 0.42) / bays
			kit_lesenes(0.0, w, foot, top - 0.15, bays + 1, SCHOOL_CONCRETE, 0.42)
			for u: float in _spread(0.21, w - 0.21, bays):
				for y: float in _nw_rows(1.04, 3.43, 2):
					kit_curtain_grid(u - pitch * 0.5 + 0.24, u + pitch * 0.5 - 0.24,
							[y, y + 2.32], 2, PAL_GLASS_STEEL, NW_WHITE, [], M_PAVILION,
							0.14, 0.18, false, pack_pane(PANE_OFFICE, 0.99, 0.75))
			continue
		_wall(a, b, foot, top, out, SCHOOL_WALL)
		var count := maxi(1, roundi(w / 3.8))
		if w > 10.0:
			_kbox(0.18, w - 0.18, -0.29, -0.04, top, top + 0.37, NW_WHITE)
		var cols := _spread(0.40, w - 0.40, count)
		var rows := _nw_rows(1.21, 3.45, 2)
		var half := minf(w / count * 0.33, 1.27)
		if w > 14.0 and (out.y > 0.4 or out.x > 0.45):
			for u: float in cols:
				for y: float in rows:
					kit_casement(u, y, 1.77, half, PAL_DARK_STEEL, PAL_GLASS_STEEL, Bars.NONE, false,
							Color.TRANSPARENT, false)
		else:
			kit_panes(cols, rows, half * 2.0, 1.77, PAL_GLASS_STEEL, 0.055, false)

	# Set the pavilion back from the shared edge of the two mapped parts to leave a walkable gap.
	var pavilion: PackedVector2Array = site["plans"][1]
	kit_front(Vector2(-1156.7, -935.6), Vector2(-1141.6, -923.9))
	var hall := _lrect(Rect2(6.24, 0.22, 12.45, 19.62))
	var annex := _lrect(Rect2(0.25, 0.22, 5.99, 10.38))
	var plan := _lpoly([[0.25, 0.22], [18.69, 0.22], [18.69, 19.84], [6.24, 19.84],
			[6.24, 10.60], [0.25, 10.60]])
	var ridge_from := _w(6.24, 0.22)
	var ridge_to := _w(6.24, 19.84)
	_g = _ground_under(pavilion)
	var eave := _g + 6.50
	var base := _nw_base(plan)
	_prism(plan, base, eave - 0.45, NW_WHITE, Color.TRANSPARENT, M_STONE)
	_prism(hall, eave - 0.45, eave, NW_WHITE, Color.TRANSPARENT, M_STONE)
	_cap(annex, eave - 0.45, SCHOOL_ROOF)
	kit_front(ridge_from, ridge_to)
	_gable(0, 19.62, -6.225, 6.225, eave, 1.10, NW_WHITE, SCHOOL_ROOF)
	_collide_span(plan, base, eave - 0.45)
	var counts := [3, 5, 3, 2, 2, 3]
	for i in plan.size():
		var a := plan[i]
		var b := plan[(i + 1) % plan.size()]
		var w := kit_front_out(a, b, _out(plan, a, b))
		kit_flat(0.0) # Profile: public_dark
		for u: float in _spread(0.35, w - 0.35, counts[i]):
			for y: float in _nw_rows(1.03, 3.05, 2):
				kit_casement(u, y, 1.67, 0.78, PAL_DARK_STEEL, PAL_GLASS_STEEL, Bars.NONE, false,
						Color.TRANSPARENT, false)
