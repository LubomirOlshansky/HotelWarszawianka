extends "res://scripts/landmarks/shared.gd"
## The block between Senatorska and Canaletta, north-west of Plac Teatralny: three tower blocks of
## two shoved halves, the white corner house with the mansard, and the low shop pavilion.
## Heights come from LoD2, the fronts from the 2026-12-26 street photos and 3D view (site specs).

const CA_LIGHT := Color("#e9e9e4")      ## window frames, slab edges, roof rims
const CA_DECK := Color("#5b5f65")
const CA_SLOT := Color("#5a524d")       ## the brown recessed strip down each broad front
const CA_STEP := 2.8                    ## one storey
const CA_FIRST := 4.3                   ## sill of the first floor of flats

## One tower: `at` inside its outline, its colours, and its two halves as rings with one role per
## edge: street and grid (balcony fronts), end (a blank panel wall with stair windows), back (one
## wide balcony stack), rooms (four window columns), side (a slot, a balcony stack and a window),
## "" (a bare return) and party (the seam between the halves). The first half is the taller one.
const CA_TOWERS := {
	"canaletta_sw": {"at": Vector2(-1163.0, -1169.0), "wall": Color("#b3b6b9"), "rail": Color("#e4e5e2"),
			"tall": [-1156.1, -1162.8, -1160.6, -1155.9, -1177.1, -1166.5, -1171.0, -1176.1, -1166.1, -1172.9],
			"tall_roles": ["end", "street", "back", "", "party"],
			"low": [-1166.1, -1172.9, -1158.2, -1185.0, -1145.0, -1176.6, -1154.6, -1161.8, -1156.1, -1162.8],
			"low_roles": ["rooms", "side", "grid", "", "party"]},
	"canaletta_se": {"at": Vector2(-1097.0, -1147.0), "wall": Color("#c9cac8"), "rail": Color("#ecebe6"),
			"tall": [-1094.7, -1137.5, -1101.4, -1132.9, -1113.8, -1150.5, -1104.7, -1156.9, -1101.6, -1152.6],
			"tall_roles": ["end", "street", "back", "", "party"],
			"low": [-1079.3, -1146.6, -1093.9, -1136.4, -1094.7, -1137.5, -1101.6, -1152.6, -1089.5, -1161.0],
			"low_roles": ["grid", "", "party", "rooms", "side"]},
	"canaletta_n": {"at": Vector2(-1091.0, -1204.0), "wall": Color("#ded4c4"), "rail": Color("#efe8dc"),
			"tall": [-1084.2, -1199.8, -1094.1, -1189.3, -1108.5, -1202.6, -1100.5, -1211.1, -1096.5, -1207.4],
			"tall_roles": ["end", "street", "back", "", "party"],
			"low": [-1074.7, -1206.8, -1082.6, -1198.4, -1084.2, -1199.8, -1096.5, -1207.4, -1086.7, -1217.9],
			"low_roles": ["grid", "", "party", "rooms", "side"], "grid_wall": Color("#cfa793")},
}

const SC_WALL := Color("#f2f0ea")
const SC_TRIM := Color("#fbfaf6")
const SC_SLATE := Color("#5e6664")
const SC_AT := Vector2(-1107.0, -1113.0)
## The mapped outline without the points that only split a straight front.
const SC_RING := [-1087.3, -1107.4, -1100.5, -1099.3, -1106.7, -1101.2, -1122.6, -1113.2, -1112.0, -1127.1,
		-1101.2, -1119.0, -1097.8, -1121.2]
const CP_AT := Vector2(-1140.0, -1146.0)


func _find_canaletta() -> void:
	for key: String in CA_TOWERS:
		_ca_take(key, CA_TOWERS[key]["at"])
	_ca_take("senatorska_corner", SC_AT)
	_ca_take("canaletta_pavilion", CP_AT)


func _ca_take(key: String, at: Vector2) -> void:
	var plan := _tallest_at(at)
	if plan.is_empty():
		return
	_add_site(key, [plan])
	sites[-1]["plan"] = plan
	sites[-1]["quiet"] = true


func _ca_ring(flat: Array) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for i in range(0, flat.size(), 2):
		ring.append(Vector2(flat[i], flat[i + 1]))
	return ring


func _build_canaletta_tower(site: Dictionary) -> void:
	var spec: Dictionary = CA_TOWERS[site["key"]]
	var tall := _ca_ring(spec["tall"])
	var low := _ca_ring(spec["low"])
	_g = map.terrain_height(spec["at"].x, spec["at"].y)
	var foot := _ground_under(site["plan"]) - 0.4
	var tall_top := _g + CA_FIRST - 0.9 + 13 * CA_STEP + 0.9
	var low_top := _g + CA_FIRST - 0.9 + 12 * CA_STEP + 0.4
	kit_night("flats_warm")
	_ca_half(spec, tall, spec["tall_roles"], foot, tall_top, low_top, 12)
	_ca_half(spec, low, spec["low_roles"], foot, low_top, low_top, 12)
	_ca_roof(tall, tall_top)
	_ca_roof(low, low_top)
	if site["key"] == "canaletta_sw":
		_ca_shop_strip(foot)


func _ca_half(spec: Dictionary, ring: PackedVector2Array, roles: Array, foot: float, top: float,
		seam: float, floors: int) -> void:
	var wall: Color = spec["wall"]
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var role: String = roles[i]
		if role == "party":
			if top > seam:
				_wall(a, b, seam, top, out, wall)
			continue
		var face: Color = spec.get("grid_wall", wall) if role == "grid" else wall
		_wall(a, b, foot, top, out, face)
		_collide(PackedVector2Array([a, b]), false)
		if role == "":
			continue
		var w := kit_front_out(a, b, out)
		kit_flat(w / 3.0, true)  # Profile: flats_warm
		var rail: Color = spec["rail"]
		match role:
			"street":
				_ca_flat_rows([w * 0.07, w * 0.20, w * 0.465, w * 0.80, w * 0.93], floors)
				_ca_stacks([w * 0.335, w * 0.685], 1.15, floors, rail)
				_ca_slot(w * 0.575, top)
				# The low top storey under the roof has one row of small lights.
				for t: float in [0.07, 0.20, 0.465, 0.80, 0.93]:
					kit_hooded_pane(w * t, top - 1.75, 0.62, 0.55, CA_LIGHT, PAL_GLASS_DARK)
			"grid":
				if w > 14.0:
					_ca_flat_rows([w * 0.215, w * 0.50, w * 0.785, w * 0.935], floors)
					_ca_stacks([w * 0.085, w * 0.36, w * 0.645], 1.05, floors, rail)
				else:
					_ca_flat_rows([w * 0.34, w * 0.85], floors)
					_ca_stacks([w * 0.13, w * 0.60], 1.15, floors, rail)
			"side":
				_ca_flat_rows([w * 0.28], floors, 0.5, 1.1)
				_ca_flat_rows([w * 0.88], floors)
				_ca_stacks([w * 0.70], 1.25, floors, rail)
				_ca_slot(w * 0.53, top)
			"back":
				_ca_flat_rows([w * 0.80], floors)
				_ca_stacks([w * 0.40], 2.3, floors, rail)
			"rooms":
				_ca_flat_rows([w * 0.14, w * 0.36, w * 0.60, w * 0.84], floors)
			"end":
				_ca_flat_rows([w * 0.80], floors, 0.42, 0.9)


func _ca_sill(level: int) -> float:
	return _g + CA_FIRST + level * CA_STEP


func _ca_flat_rows(cols: Array, floors: int, hw := 0.72, h := 1.4) -> void:
	for u: float in cols:
		for level in floors:
			kit_hooded_pane(u, _ca_sill(level), h, hw, CA_LIGHT, PAL_GLASS_DARK, Color.TRANSPARENT, hw > 0.6)


## Balcony stacks: the dark door and window behind, a solid pale front on a slab, its shade.
func _ca_stacks(cols: Array, hw: float, floors: int, rail: Color) -> void:
	for u: float in cols:
		for level in floors:
			var y := _ca_sill(level) - 0.85
			kit_panes([u], [y + 0.05], hw * 1.7, 2.2, PAL_GLASS_DARK)
			kit_balcony_run(u - hw, u + hw, y, Rail.SOLID, rail, CA_LIGHT, 1.05)


func _ca_slot(u: float, top: float) -> void:
	_kquad(u - 0.42, u + 0.42, _g + 3.4, top - 0.35, _face + 0.03, CA_SLOT)


func _ca_roof(ring: PackedVector2Array, top: float) -> void:
	_rimmed(ring, top, CA_LIGHT, CA_DECK)
	var mid := _centre(ring)
	for i in ring.size():
		if i % 2 == 1:
			_mode = M_STONE
			_prism(_box_poly(Rect2(mid.lerp(ring[i], 0.45) - Vector2(0.6, 0.45), Vector2(1.2, 0.9))),
					top + 0.05, top + 0.75, Color("#868b90"), Color("#73787e"))


## The one-storey row of shops along Senatorska at the foot of the south-west tower.
func _ca_shop_strip(foot: float) -> void:
	var ring := _ca_ring([-1160.6, -1155.9, -1162.1, -1153.6, -1178.7, -1164.2, -1177.1, -1166.5])
	var top := _g + 3.9
	for i in 3:
		var out := _out(ring, ring[i], ring[i + 1])
		_wall(ring[i], ring[i + 1], foot, top, out, Color("#77787a"))
		_collide(PackedVector2Array([ring[i], ring[i + 1]]), false)
	_cap(ring, top, CA_DECK)
	var w := kit_front_out(ring[1], ring[2], _out(ring, ring[1], ring[2]))
	kit_night("retail")  # Profile: retail_podium
	kit_shop_band(0.3, w - 0.3, _g + 0.35, _g + 2.75, 4.9, PAL_GLASS_STEEL, 0.4)
	kit_ledge(0.0, w, _g + 2.95, 0.62, Color("#e3e3df"), 0.12)
	_kquad(w * 0.04, w * 0.42, _g + 3.0, _g + 3.5, _face + 0.16, Color("#2e6fb0"), M_LAMP)


func _build_senatorska_corner(site: Dictionary) -> void:
	var ring := _ca_ring(SC_RING)
	_g = map.terrain_height(-1111.0, -1099.0)
	var foot := _ground_under(ring) - 0.4
	var eave := _g + 14.4
	kit_night("public_dark")  # Profile: public_dark
	kit_flood(FLOOD_SOFT)
	var sloped: Array[bool] = []
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var w := a.distance_to(b)
		var street := out.y > 0.4
		sloped.append(street or (out.y < 0.0 and out.x > 0.3 and w > 8.0))
		_flood = street  # only the two street fronts are washed
		_wall(a, b, foot, eave, out, SC_WALL)
		if w > 15.0 and out.x > 0.6 and out.y < 0.0:
			continue  # the party wall to the church
		_collide(PackedVector2Array([a, b]), false)
		w = kit_front_out(a, b, out)
		if street:
			_sc_street(w)
			_sc_dormers(w, eave, 2.2, 5.6)
		elif sloped[-1]:
			kit_casements(_spread(0.8, w - 0.8, maxi(2, roundi(w / 3.0))), [_g + 1.4, _g + 5.6, _g + 9.9], 1.9, 0.6,
					SC_TRIM, PAL_GLASS_DARK, Bars.NONE, false)
		elif w > 8.0:
			# The blank gable to the pavilion always carries one huge banner; ours has no words.
			_kquad(w * 0.16, w * 0.84, _g + 4.2, _g + 15.8, _face + 0.10, Color("#23508c"))
			_kquad(w * 0.16, w * 0.84, _g + 4.2, _g + 6.6, _face + 0.13, Color("#e9b53c"))
			_kquad(w * 0.30, w * 0.70, _g + 8.0, _g + 12.4, _face + 0.13, Color("#dfe8ee"))
	var look := {"wall": SC_WALL, "party": SC_WALL, "roof": SC_SLATE}
	_mf_slopes(ring, sloped, eave + 0.45, 5.6, 2.2, look)


## One street front: arched shop windows, two storeys between flat pilasters, a strong cornice.
func _sc_street(w: float) -> void:
	var bays := maxi(1, roundi(w / 3.3))
	var cols := _spread(0.0, w, bays) if bays > 1 else [w * 0.5]
	if bays > 1:
		cols = kit_rhythm(0.3, w - 0.3, _sc_ones(bays))
	var hw := 0.98 if bays > 1 else minf(w * 0.27, 0.8)
	for i in cols.size():
		var u: float = cols[i]
		kit_round_window(_w(u, _face), _a, _b, _g + 0.35, _g + 3.35, hw, SC_TRIM, PAL_GLASS_DARK, 0.2,
				_retail_glass(u, _g + i))
		kit_casement(u, _g + 5.75, 2.35, hw * 0.78, SC_TRIM, PAL_GLASS_DARK, Bars.CROSS, true)
		kit_ledge(u - hw - 0.1, u + hw + 0.1, _g + 8.4, 0.16, SC_TRIM, 0.2)
		kit_casement(u, _g + 9.9, 2.1, hw * 0.78, SC_TRIM, PAL_GLASS_DARK, Bars.CROSS, true)
	kit_ledge(0.0, w, _g + 4.75, 0.32, SC_TRIM, 0.22)
	kit_ledge(0.0, w, _g + 9.15, 0.18, SC_TRIM, 0.12)
	if w > 4.0:
		for u: float in [0.4, w - 0.4]:
			kit_pilaster(u, _g + 5.07, _g + 13.5, SC_TRIM, 0.62, 0.16)
	kit_cornice(0.0, w, _g + 13.95, SC_TRIM, 0.5, 0.75)


func _sc_ones(n: int) -> Array:
	var ones := []
	for i in n:
		ones.append(1)
	return ones


## Arched dormers in one row on the slope over the current front, one per bay.
func _sc_dormers(w: float, eave: float, inset: float, rise: float) -> void:
	var bays := maxi(1, roundi(w / 3.3))
	var out := _b
	var spots: Array[Vector2] = []
	for t in bays:
		spots.append(_w(w * (t + 0.5) / bays, -inset * 0.28))
	for at in spots:
		kit_dormer(at, out, eave + 0.45 + rise * 0.28, SC_SLATE.darkened(0.12), SC_TRIM)


func _build_canaletta_pavilion(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["plan"]
	_g = map.terrain_height(CP_AT.x, CP_AT.y)
	var foot := _ground_under(ring) - 0.4
	var top := _g + 4.6
	kit_night("retail")  # Profile: retail_podium
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		_wall(a, b, foot, top, out, Color("#c9c8c3"))
		_collide(PackedVector2Array([a, b]), false)
		var w := kit_front_out(a, b, out)
		if out.y > 0.6 and w > 20.0:
			kit_shop_band(0.4, w - 0.4, _g + 0.45, _g + 3.2, 3.3, PAL_GLASS_STEEL, 0.3)
			kit_ledge(0.0, w, _g + 3.55, 0.75, CA_LIGHT, 0.35)
		elif w > 8.0:
			kit_panes(_spread(1.5, w - 1.5, maxi(2, roundi(w / 5.0))), [_g + 2.3], 1.5, 0.9, PAL_GLASS_DARK)
	_rimmed(ring, top, CA_LIGHT, CA_DECK)
	for t: float in [0.3, 0.6]:
		var at := ring[1].lerp(ring[2], t).lerp(_centre(ring), 0.9)
		_prism(_box_poly(Rect2(at - Vector2(0.8, 0.6), Vector2(1.6, 1.2))), top + 0.05, top + 0.8,
				Color("#8b9094"), Color("#787d82"))
