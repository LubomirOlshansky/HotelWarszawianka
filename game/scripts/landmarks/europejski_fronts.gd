extends "res://scripts/landmarks/shared.gd"
## The street fronts of Wronia 31 and the adjoining white flats and shops.
## Their shells and upper floors are built by the existing city paths.

const EF_OFFICE := Vector2(-2627.0, 193.0)
const EF_WHITE := Color("#eeede7")
const EF_GRAPHITE := Color("#3f4246")
const EF_HOMES := [
	[Vector2(-2610.0, 147.0), Vector2.RIGHT, "ZAKALEC", "piekarnia", Color("#aa713c")],
	[Vector2(-2619.0, 111.0), Vector2.RIGHT, "FASON", "fryzjer", Color("#357276")],
	[Vector2(-2633.0, 111.0), Vector2.LEFT, "KOREK", "wino", Color("#702e45")],
]


func _find_europejski_fronts() -> void:
	var office := _outline_at(EF_OFFICE)
	var plots: Array[PackedVector2Array] = []
	var homes: Array[Dictionary] = []
	if office.size() >= 3:
		plots.append(office)
	for home: Array in EF_HOMES:
		var outline := _outline_at(home[0])
		if outline.size() < 3:
			continue
		plots.append(outline)
		homes.append({"outline": outline, "face": home[1], "name": home[2], "trade": home[3], "cloth": home[4]})
	if plots.is_empty():
		return
	# The keep rings cover the overlays' zones, so the city still owns the host walls and roofs.
	_add_site("europejski_fronts", plots, plots)
	sites[-1]["quiet"] = true
	sites[-1]["office"] = office
	sites[-1]["homes"] = homes


func _build_europejski_fronts(site: Dictionary) -> void:
	var office: PackedVector2Array = site["office"]
	if office.size() >= 3:
		kit_use(Use.OFFICE)
		_ef_office(office)
	kit_use(Use.FLAT)
	for home: Dictionary in site["homes"]:
		_ef_home(home)


## Start from the same lower outline as Wronia 31. Leave a clear slot for the baked FROGS front.
func _ef_office(outline: PackedVector2Array) -> void:
	var ring := _wronia31_plinth(outline)
	_g = _ground_under(outline)
	var south := _edge_facing(ring, Vector2(0.27, 0.96), 20.0)
	var east := _edge_facing(ring, Vector2(0.98, -0.19), 25.0)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var outward := _out(ring, a, b)
		var width := kit_front_out(a, b, outward)
		if i == east:
			var frogs_a := (Vector2(-2603.46, 184.37) - _o).dot(_a)
			var frogs_b := (Vector2(-2602.10, 191.23) - _o).dot(_a)
			var left := minf(frogs_a, frogs_b) - 0.65
			var right := maxf(frogs_a, frogs_b) + 0.65
			_ef_row(0.05, left, _g + 4.5, EF_GRAPHITE, "MEDYK", "apteka")
			_ef_row(right, width - 0.05, _g + 4.5, EF_GRAPHITE)
		elif i == south:
			var lobby := _wronia31_lobby_span(width)
			_ef_row(0.06, lobby.x - 0.046, _g + 4.5, EF_GRAPHITE, "BISTRO", "restauracja")
			_ef_row(lobby.x, lobby.y, _g + 4.5, EF_GRAPHITE, "", "", true)
			_ef_row(lobby.y + 0.046, width - 0.06, _g + 4.5, EF_GRAPHITE, "BISTRO", "restauracja")
		elif width >= 4.0 and (outward.x < -0.54 or outward.x > 0.70):
			_ef_row(0.06, width - 0.06, _g + 4.5, EF_GRAPHITE)


## Street balconies rise only above the retail row, on the road or plaza side.
func _ef_home(home: Dictionary) -> void:
	var outline: PackedVector2Array = home.outline
	var ring := _simplify(outline, 0.27)
	_g = _ground_under(outline)
	var edge := _edge_facing(ring, home.face, 14.0)
	if edge < 0:
		return
	var top := _g + 4.2
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		if out.dot(home.face) < 0.85 or a.distance_to(b) < 2.4:
			continue
		var width := kit_front_out(a, b, out)
		if i == edge:
			_ef_row(0.25, width - 0.25, top, EF_WHITE, home.name, home.trade, false, home.cloth)
		else:
			_ef_row(0.12, width - 0.12, top, EF_WHITE)
		kit_face(0.05)
		var count := maxi(1, roundi((width - 1.1) / 11.0))
		var size := (width - 1.1) / count
		for k in count:
			var u := 0.55 + (k + 0.5) * size
			var half := size * 0.28
			# The two decks bear on a continuous white wall pier between the balcony doors.
			_kbox(u - 0.15, u + 0.15, -0.04, 0.60, top - 0.23, top + 2.55, EF_WHITE)
			for level: float in [top + 0.22, top + 2.55]:
				kit_balcony_run(u - half, u + half, level, Rail.GLASS,
					Color("#729ba2"), EF_WHITE, 0.85)


## A lifted datum puts the glass in front of the old wall, inside the new stone or render jambs.
func _ef_row(left: float, right: float, top: float, stone: Color, name := "", trade := "",
		lobby := false, cloth := Color(0, 0, 0, 0)) -> void:
	var width := right - left
	if width < 0.85:
		return
	var modern := stone == EF_WHITE
	var count := maxi(1, roundi(width / 6.45))
	var focus := floori(count * 0.5)
	var step := width / count
	var units: Array[Dictionary] = []
	for i in count:
		if i == focus and lobby:
			units.append({"k": "door", "w": step})
		elif i == focus and name != "":
			units.append({"k": "shop", "w": step, "name": "", "trade": trade, "sign": "letters",
				"awning": "", "blade": ""})
		else:
			units.append({"k": "window", "w": step})
	kit_face(0.42 if modern else 0.20)
	var rows := _pavement_shop_row(left, right, top, {"kit": "biuro", "units": units,
		"frame": stone, "plinth": stone.darkened(0.18), "stone": stone})
	var face := _face
	var mid := left + (focus + 0.5) * step
	if name != "":
		var half := minf(step * 0.44, 1.78)
		var fascia := Color("#262d32") if cloth.a == 0.0 else cloth.darkened(0.26)
		var dress := MeasuredGroundKit.on(self)
		dress.kit_face(face + 0.15)  # in front of the stone piers, which stand 0.11 proud
		dress.kit_shop_sign(mid - half, mid + half, top - 0.84, top - 0.22, name, "box", fascia, Color("#fff3dc"), true)
		if cloth.a > 0.0:
			var foot := -INF
			for u: float in [mid - half, mid, mid + half]:
				var p := _w(u, face + 1.1)
				foot = maxf(foot, map.terrain_height(p.x, p.y))
			kit_shop_awning(mid, maxf(top - 0.91, foot + 3.33), half, cloth)
			var symbol: String = "disc" if trade == "wino" else dress.kit_shop_trade(trade).blade
			dress.kit_shop_blade(mid + half + 0.16, foot + 3.55, symbol,
				"", fascia, Color("#fff3dc"), true)
	if lobby:
		_kbox(left + 0.09, right - 0.09, face - 0.12, face + 1.08, top - 0.68, top - 0.43, Color("#926844"))
		_kquad(left + 0.16, right - 0.16, top - 0.65, top - 0.58, face + 1.11, Color("#f5ca91"), M_LAMP)
	for i in count + 1:
		var u := left + i * step
		var a := maxf(left, u - 0.16)
		var b := minf(right, u + 0.16)
		var p := _w(u, face)
		var y: float = map.terrain_height(p.x, p.y)
		_kbox(a, b, -0.06, face + 0.11, y - 0.34, top - 0.025, stone)
		_collide_span(PackedVector2Array([_w(a, face - 0.1), _w(a, face + 0.11),
			_w(b, face + 0.11), _w(b, face - 0.1)]), y - 0.34, top - 0.025, false)
	var collision := PackedVector2Array([_w(left, face - 0.105)])
	for opening: Dictionary in rows:
		if opening.kind == "door":
			var span: Vector2 = opening.u
			collision.append_array(PackedVector2Array([_w(span.x, face - 0.105), _w(span.x, face + 0.38),
				_w(span.y, face + 0.38), _w(span.y, face - 0.105)]))
	collision.append(_w(right, face - 0.105))
	_collide(collision, false)
