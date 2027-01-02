extends RefCounted
## The ordinary walls draw the openings. Use their fitted jambs for shop signs and for
## inserts that keep adjacent shops distinct, all in the same wall mesh. MapBuilder
## loads this script at build setup, before sector workers start.

const HouseRelief := preload("res://scripts/house_relief.gd")
const Neon := preload("res://scripts/neon_signs.gd")
const SHOP_HALF := 0.42  ## opening jambs as a fraction of the shader's bay width
const SHOP_LOOKS := 7
const SIGN_MODE := 17.0
const BOARD_TOP := 0.22  ## distance below the first-floor line, in facade UV metres
const BOARD_BOTTOM := 0.63
const BOARD_DEPTH := 0.033
const BLADE_DEPTH := 0.54
const BLADE_BACK := -0.12  ## into the wall, including the tolerance of a joined LoD2 plane
const BLADE_WIDTH := 0.085
const BLADE_HEIGHT := 0.46
const BLADE_CLEAR := 2.50
const BLADE_HEAD := 0.88
const CELL := 9.4
const STREET_CELL := 24.0
const ANCHOR_REACH := 16.0
const WORDS := [
	"CHLEB", "TKANINY", "BUTY", "KWIATY", "KAWA", "PRASA", "KRAWIEC", "PIZZA", "APTEKA", "FRYZJER", "NOCNY", "SOKI", "SERY", "MYDLO", "LODY", "ROWERY",
	"PIEC", "LNIANY", "OBCASY", "ROZE", "KAWKA", "KSIAZKI", "NICI", "PIEROGI", "LEKI", "SALON", "NOCNA", "CYTRUS", "NABIAL", "KREMY", "GELATO", "SERWIS",
	"BULKI", "WELNA", "TRZEWIK", "FLORA", "KAFE", "GAZETA", "SZYCIE", "OBIAD", "ZDROWIE", "LOKI", "DOBA", "NAPOJE", "MLEKO", "AROMAT", "DESERY", "CYKLO",
	"BAGIETA", "PLOTNO", "SZEWC", "BUKIET", "MOCCA", "PAPIER", "FASON", "KUCHNIA", "HERBATY", "BRZYTWA", "LAMPKA", "KOMPOT", "TWAROG", "PUDRY", "SORBET", "PEDALY",
	# Reserve words for unusually dense frontages, in the same trade and sector order.
	"PACZKI", "WELUR", "KAPCIE", "IRYS", "LATTE", "KIOSK", "ATELIER", "OBIADY", "PIGULKI", "BRODA", "NOCAMI", "JABLKA", "FETA", "OLEJKI", "LUKIER", "KOLO",
	"ROGALIK", "BATYST", "KLAPKI", "AZALIE", "KAKAO", "LITERKI", "KROJE", "ZUPA", "PLASTRY", "ZAROST", "ZMROK", "SYROPY", "KEFIR", "LOTION", "WAFLE", "RAMY",
	"BUCHTY", "SATYNA", "SANDALY", "FREZJE", "ARABIKA", "NOWINY", "IGIELKA", "KLUSKI", "ZIOLA", "STYL", "NOCLEG", "MALINY", "BRYNZA", "WONIE", "CIASTKA", "DZWONKI",
	"DROZDZE", "FIRANY", "CHODAKI", "LAWENDA", "ZIAREN", "CZYTNIK", "MASZYNA", "ROSOLEK", "MAZIDLO", "KOKI", "ZMIANA", "SODA", "SERKI", "KAPIELE", "PYSZNIE", "POMPKI",
]
const PAINTS := ["#504437", "#713d50", "#354951", "#4b5942", "#754834", "#285664", "#4b3f59", "#913f35", "#36605d", "#503d36", "#424a60", "#566640", "#655042", "#605263", "#405963", "#525039"]
const WORDS_PER_SECTOR := 16
const PRIMARY_WORDS := 64
const WORD_REACH := 40.0
const SECTOR_METRES := 512.0
const LIT := 0
const DARK := 1
const CLOSED := 2


## Query the drawn geometry once per build. Each triangle is indexed in just the nearby
## cells from which it could cross a chase-camera sight line to a shop.
class BoardSight:
	## Back and up of the two Behind cameras: eye_view.gd's BACK, UP, HIGH_BACK and HIGH_UP, held equal by
	## check_house_types.gd. That script pulls the whole game in, which a city build must not.
	const LENSES: Array[Vector2] = [Vector2(7.2, 3.1), Vector2(11.5, 6.5)]
	const STEP := 12.0
	const REACH := 41.0
	var _cells := {}
	var _vertices := PackedVector3Array()

	func _init(batches: Array[PackedVector3Array], shops: Array[Dictionary]) -> void:
		var bands := {}
		for shop in shops:
			var mid: Vector2 = shop.mid
			var lo := cell(mid - Vector2.ONE * REACH)
			var hi := cell(mid + Vector2.ONE * REACH)
			var level: float = shop.level
			for x in range(lo.x, hi.x + 1):
				for z in range(lo.y, hi.y + 1):
					var key := Vector2i(x, z)
					var band: Vector2 = bands.get(key, Vector2(INF, -INF))
					bands[key] = Vector2(minf(band.x, level - 9.0), maxf(band.y, level + 14.0))
		for batch in batches:
			for i in range(0, batch.size(), 3):
				var a := batch[i]
				var b := batch[i + 1]
				var c := batch[i + 2]
				var low := a.min(b).min(c)
				var high := a.max(b).max(c)
				var lo := cell(Vector2(low.x, low.z))
				var hi := cell(Vector2(high.x, high.z))
				var id := _vertices.size()
				var used := false
				for x in range(lo.x, hi.x + 1):
					for z in range(lo.y, hi.y + 1):
						var key := Vector2i(x, z)
						var band: Vector2 = bands.get(key, Vector2(INF, -INF))
						if high.y >= band.x and low.y <= band.y:
							(_cells.get_or_add(key, []) as Array).append(id)
							used = true
				if used:
					_vertices.append(a)
					_vertices.append(b)
					_vertices.append(c)

	static func cell(at: Vector2) -> Vector2i:
		return Vector2i((at / STEP).floor())

	func room(shop: Dictionary, street: Vector4, ground: Callable, heights: Vector2) -> float:
		var mid: Vector2 = shop.mid
		var normal: Vector2 = shop.normal
		var along := Vector2(normal.y, -normal.x)
		var at := mid + normal * BOARD_DEPTH
		var origin := Vector3(at.x, heights.x, at.y)
		var transform := Transform3D(Basis(Vector3(along.x, 0, along.y), Vector3.UP,
				Vector3(normal.x, 0, normal.y)), origin).inverse()
		var eyes := PackedVector3Array()
		var rooms := PackedFloat32Array()
		var first := 0  # eyes of the first approach
		var search := Rect2(mid, Vector2.ZERO)
		var reach: float = shop.half
		var centre := Vector2(street.x, street.y)
		var travel := Vector2(street.z, street.w)
		var ahead := Vector3(travel.x, 0, travel.y)
		var front_depth := 0.0
		for side: float in [-1.0, 1.0]:
			for distance: float in [6.0, 12.0, 20.0, 25.0]:
				# Each approach uses its own right-hand lane on the mapped street.
				var car := centre + side * (travel * distance + travel.orthogonal() * 1.6)
				var floor_y: float = ground.call(car.x, car.y)
				for lens: Vector2 in LENSES:
					var eye := Vector3(car.x, floor_y + lens.y, car.y) + ahead * side * lens.x
					var local := transform * eye
					if local.z < 1.2:
						continue  # the wall is back-facing or at the very edge of the lens
					search = search.expand(Vector2(eye.x, eye.z))
					eyes.append(local)
					rooms.append(shop.half)
					front_depth = maxf(front_depth, local.z)
			if side < 0.0:
				first = eyes.size()
		search = search.grow(reach)
		var lo := cell(search.position)
		var hi := cell(search.end)
		var seen := {}
		var range_y := Vector2(0.17, 0.83) * (heights.y - heights.x)
		for x in range(lo.x, hi.x + 1):
			for z in range(lo.y, hi.y + 1):
				for id: int in _cells.get(Vector2i(x, z), []):
					if seen.has(id):
						continue
					seen[id] = true
					var a := transform * _vertices[id]
					var b := transform * _vertices[id + 1]
					var c := transform * _vertices[id + 2]
					if maxf(a.z, maxf(b.z, c.z)) <= 0.006 or minf(a.z, minf(b.z, c.z)) >= front_depth:
						continue
					var face := Geometry3D.clip_polygon(PackedVector3Array([a, b, c]), Plane(Vector3.FORWARD, -0.006))
					for i in eyes.size():
						if rooms[i] > 0.0:
							rooms[i] = minf(rooms[i], shadow_room(face, eyes[i], range_y))
		return minf(_usual(rooms.slice(0, first), reach), _usual(rooms.slice(first), reach))

	## The room a driver has for most of one approach. An eye from which the middle of the board is
	## hidden reads no word at all, which is how a street is; a word cut at its end is the fault.
	static func _usual(rooms: PackedFloat32Array, whole: float) -> float:
		var cut: Array[float] = []
		for room in rooms:
			if room > 0.0:
				cut.append(room)
		cut.sort()
		return whole if cut.is_empty() else cut[(cut.size() - 1) / 2]

	## Project a blocker onto the lettering plane. Clip to the two rays through the
	## top and bottom of the lettering first, so an awning above it leaves the word alone.
	static func shadow_room(face: PackedVector3Array, eye: Vector3, lettering: Vector2) -> float:
		var cone := Geometry3D.clip_polygon(face, Plane(Vector3.BACK, eye.z - 0.015))
		if cone.is_empty():
			return INF
		cone = Geometry3D.clip_polygon(cone, Plane(Vector3(0.0, -1.0, (eye.y - lettering.x) / eye.z), -lettering.x).normalized())
		if cone.is_empty():
			return INF
		cone = Geometry3D.clip_polygon(cone, Plane(Vector3(0.0, 1.0, (lettering.y - eye.y) / eye.z), lettering.y).normalized())
		var left := INF
		var right := -INF
		for p in cone:
			var x := eye.x + (p.x - eye.x) * eye.z / (eye.z - p.z)
			left = minf(left, x)
			right = maxf(right, x)
		return maxf(0.0, maxf(left, -right) - 0.015)


static func word_half_width(letters: int, half: float) -> float:
	return minf(0.056 * (4 * letters - 1), 0.82 * half)


static func board_heights(shop: Dictionary) -> Vector2:
	return Vector2(wall_height(shop, float(shop.storey) - BOARD_BOTTOM), wall_height(shop, float(shop.storey) - BOARD_TOP))


## Exact jamb-to-jamb spans in wall metres. A pair can lose a display to a stair door, a blank
## axis or a house end. The centre is halfway between the two outer jambs that actually exist.
## Keep the partly clipped end bays out of the geometry, but retain a whole bay that can stand alone.
static func shops(length: float, fit: Vector2, style: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	style = HouseTypes.typed_style(style)
	var row := HouseTypes.facade_row(style)
	if row.size() < 19 or fit.y == 0.0 or float(row[8]) <= HouseEntrances.EDGE:
		return out
	var pitch := HouseTypes.facade_grid(style).z
	var seed := HouseEntrances.axis_seed(style)
	var end := fit.x + length * fit.y
	var first := floori(minf(fit.x, end) / pitch)
	var last := floori(maxf(fit.x, end) / pitch)
	for i in range(first, last + 1):
		if not HouseEntrances.is_shop(i, seed, row) or HouseEntrances.is_door(i, seed, row, 0.0):
			continue
		var lo := ((i + 0.5 - SHOP_HALF) * pitch - fit.x) / fit.y
		var hi := ((i + 0.5 + SHOP_HALF) * pitch - fit.x) / fit.y
		var jambs := Vector2(minf(lo, hi), maxf(lo, hi))
		if jambs.x < 0.01 or jambs.y > length - 0.01:
			continue
		var pair := floori(i * 0.5)
		if not out.is_empty() and out[-1]["pair"] == pair:
			var span: Vector2 = out[-1]["span"]
			out[-1]["span"] = Vector2(minf(span.x, jambs.x), maxf(span.y, jambs.y))
			(out[-1]["panes"] as Array).append(jambs)
		else:
			out.append({"span": jambs, "panes": [jambs], "pair": pair, "look": posmod(pair + floori(seed * 29.0), SHOP_LOOKS)})
	return out


## A blade uses an outer pier, with its head below the painted word. The foot stays in
## facade UV metres for mesh fitting, but clearance is measured after the house's vertical fit.
static func blade_foot(shop: Dictionary, ground: Callable, prefer_right: bool) -> Vector2:
	var section: RefCounted = shop.get("section")
	var head: float = shop.storey - BLADE_HEAD
	var clearance := wall_height(shop, float(shop.storey) - BOARD_BOTTOM) - 0.025
	var top := wall_height(shop, head)
	var mid: Vector2 = shop.mid
	var normal: Vector2 = shop.normal
	var tangent: Vector2 = shop.dir
	# Project back to the board plane from a low chase eye. A raised shop or a
	# lane sloping away can put the camera below the sign, reversing the parallax.
	for lane: float in [3.0, 6.0, 11.0, 20.0]:
		var eye_min := INF
		for approach: float in [-25.0, -12.0, 0.0, 12.0, 25.0]:
			var p := mid + normal * lane + tangent * approach
			eye_min = minf(eye_min, float(ground.call(p.x, p.y)) + 2.85)
		var reach := (BLADE_DEPTH - BOARD_DEPTH) / (lane - BOARD_DEPTH)
		top = minf(top, lerpf(clearance, eye_min, reach))
	head = top - float(shop.level)
	if section != null:
		head = section.uv_height(head)
	var foot := head - BLADE_HEIGHT
	var y := wall_height(shop, foot)
	var piers: Vector2 = shop.piers
	for along: float in [piers.y, piers.x] if prefer_right else [piers.x, piers.y]:
		if absf(along) < float(shop.half) + BLADE_WIDTH * 0.5:
			continue
		var axis: float = shop.along + along
		var blocked := false
		for awning: Vector2 in shop.awnings:
			if axis + BLADE_WIDTH * 0.5 > awning.x and axis - BLADE_WIDTH * 0.5 < awning.y:
				blocked = true
				break
		if blocked:
			continue
		var at := mid + tangent * along
		for depth: float in [BLADE_BACK, 0.0, BLADE_DEPTH * 0.5, BLADE_DEPTH]:
			for side: float in [-BLADE_WIDTH * 0.5, BLADE_WIDTH * 0.5]:
				var p := at + normal * depth + normal.orthogonal() * side
				blocked = blocked or y - float(ground.call(p.x, p.y)) < BLADE_CLEAR
		if not blocked:
			return Vector2(along, foot)
	return Vector2.INF


static func wall_height(shop: Dictionary, height: float) -> float:
	var section: RefCounted = shop.get("section")
	return float(shop.level) + (height if section == null else float(section.wall_height(height)))


## LoD2 fronts carry the joined source triangles in (along, world height). Remove each
## triangle from the proposed sign rectangle. A tall corner cannot vouch for a gap beside it.
## OSM fronts are solid rectangles and their shared-wall exclusions were applied at emission.
static func wall_backs(profile: PackedVector2Array, sign: Rect2) -> bool:
	if profile.is_empty():
		return true
	var a := sign.position
	var b := sign.end
	var exposed: Array[PackedVector2Array] = [PackedVector2Array([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)])]
	for i in range(0, profile.size(), 3):
		var p := profile[i]
		var q := profile[i + 1]
		var r := profile[i + 2]
		var box := Rect2(p, Vector2.ZERO).expand(q).expand(r)
		if not box.intersects(sign) or absf((q - p).cross(r - p)) < 0.001:
			continue
		var surface := PackedVector2Array([p, q, r])
		var next: Array[PackedVector2Array] = []
		for part in exposed:
			next.append_array(Geometry2D.clip_polygons(part, surface))
		exposed = next
		if exposed.is_empty():
			return true
	return false


## Preserve the old frontage picks and trade words as guides. The outline cannot
## tell us where a sign is backed, so these points never become visible geometry.
static func neon_anchors(outlines: Array[PackedVector2Array], roads: Array, replaced: Callable,
		roof: Callable, ground: Callable, chain: Callable, no_roof: float, scale: float) -> Array:
	var streets := {}
	for road: Dictionary in roads:
		if str(road.k) in ["service", "footway", "path", "track"]:
			continue
		var line: Array = road.p
		var half: float = float(road.w) * 0.5
		for i in range(0, line.size() - 3, 2):
			var a := Vector2(line[i], line[i + 1])
			var b := Vector2(line[i + 2], line[i + 3])
			var steps := maxi(1, ceili(a.distance_to(b) / 5.0))
			for j in steps + 1:
				var p := a.lerp(b, float(j) / steps)
				var cell := Vector2i((p / STREET_CELL).floor())
				(streets.get_or_add(cell, []) as Array).append(Vector3(p.x, p.y, half))
	var anchors := []
	for poly in outlines:
		if poly.size() < 3:
			continue
		var pick := fposmod(sin(poly[0].x * 12.9898 + poly[0].y * 78.233) * 43758.5453, 1.0)
		if pick > 0.36:
			continue
		var centre := Vector2.ZERO
		for p in poly:
			centre += p
		if replaced.call(centre / poly.size()):
			continue
		var best := 7.0
		var mid := Vector2.ZERO
		var normal := Vector2.ZERO
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			var length := a.distance_to(b)
			if length <= best:
				continue
			var at := (a + b) * 0.5
			var dir := a.direction_to(b)
			var n := Vector2(dir.y, -dir.x)
			if Geometry2D.is_point_in_polygon(at + n * 0.3, poly):
				n = -n
			var front := at + n * 4.5
			var inside := at - n * 2.5
			if float(roof.call(front.x, front.y)) != no_roof or not _street_ahead(streets, at, n) \
					or float(roof.call(inside.x, inside.y)) < float(ground.call(at.x, at.y)) + 6.0:
				continue
			best = length
			mid = at
			normal = n
		if normal == Vector2.ZERO or replaced.call(mid - normal):
			continue
		for attempt in 4:
			var word: String = Neon.WORDS[int(fposmod(pick * 97.0 + attempt * 3.0, 1.0) * Neon.WORDS.size())]
			var half := Neon.length_of(word) * scale * 0.5
			if half * 2.0 + 1.5 <= best:
				if not chain.call(mid, normal, half):
					anchors.append([mid, normal, word, poly])
				break
	return anchors


static func _street_ahead(streets: Dictionary, at: Vector2, normal: Vector2) -> bool:
	for reach: float in [3.0, 7.0, 11.0, 16.0]:
		var p := at + normal * reach
		var cell := Vector2i((p / STREET_CELL).floor())
		for x in range(-1, 2):
			for z in range(-1, 2):
				for road: Vector3 in streets.get(cell + Vector2i(x, z), []):
					if p.distance_to(Vector2(road.x, road.y)) < road.z + 2.5:
						return true
	return false


## Match each guide to its closest usable shop on the same side of the street.
## Two guides claiming one shop are resolved by distance, with no reassignment
## cascade across a sector edge. Both the search and the conflict stay local.
static func neon_slots(anchors: Array, shops: Array[Dictionary], fit_line: Callable) -> Dictionary:
	var grid := {}
	for i in shops.size():
		var at: Vector2 = shops[i].mid
		(grid.get_or_add(Vector2i((at / ANCHOR_REACH).floor()), []) as Array).append(i)
	var slots := {}
	for anchor: Array in anchors:
		var at: Vector2 = anchor[0]
		var n: Vector2 = anchor[1]
		var word: String = anchor[2]
		var footprint: PackedVector2Array = anchor[3]
		var cell := Vector2i((at / ANCHOR_REACH).floor())
		var nearest := -1
		var best := ANCHOR_REACH * ANCHOR_REACH
		var transform := Transform3D()
		for x in range(-1, 2):
			for z in range(-1, 2):
				for i: int in grid.get(cell + Vector2i(x, z), []):
					var shop := shops[i]
					var delta: Vector2 = shop.mid - at
					var distance := delta.length_squared()
					if distance >= best or n.dot(shop.normal) < 0.86 or absf(delta.dot(n)) > 3.5:
						continue
					if shop.kind == 4 or shop.kind == 6 or shop.kind == 3 and word != "KWIATY":
						continue
					var inside: Vector2 = shop.mid - shop.normal * 0.65
					if not Geometry2D.is_point_in_polygon(inside, footprint):
						continue
					var sign: Transform3D = fit_line.call(shop, word)
					if sign != Transform3D():
						nearest = i
						best = distance
						transform = sign
		if nearest >= 0:
			var previous: Array = slots.get(nearest, [])
			if previous.is_empty() or best < float(previous[0]) or best == float(previous[0]) and word < previous[1]:
				slots[nearest] = [best, word, transform]
	return slots


## Greedy colouring in four cell passes. Edge neighbours are within CELL, so cells of the
## same parity can be solved independently. At most four cells and one neighbour search
## are needed to answer at a sector edge, within the split's 48 m margin.
static func colour_shops(shops: Array[Dictionary]) -> void:
	shops.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ca := _cell(a.mid)
		var cb := _cell(b.mid)
		var pa := posmod(ca.x, 2) + 2 * posmod(ca.y, 2)
		var pb := posmod(cb.x, 2) + 2 * posmod(cb.y, 2)
		if pa != pb:
			return pa < pb
		var p: Vector2 = a.mid
		var q: Vector2 = b.mid
		return p < q or p == q and (a.normal as Vector2) < (b.normal as Vector2))
	var grid := {}
	var next: Array[Vector2i] = []
	for i in shops.size():
		(grid.get_or_add(_cell(shops[i].mid), []) as Array).append(i)
		next.append(Vector2i(-1, -1))
		shops[i]["kind"] = -1
	for i in shops.size():
		var shop := shops[i]
		var mid: Vector2 = shop.mid
		var n: Vector2 = shop.normal
		var cell := _cell(mid)
		var distances := Vector2(INF, INF)
		for x in range(-1, 2):
			for z in range(-1, 2):
				for j: int in grid.get(cell + Vector2i(x, z), []):
					var other := shops[j]
					var delta: Vector2 = other.mid - mid
					if delta.length_squared() >= CELL * CELL or absf(delta.dot(n)) > 1.2 or n.dot(other.normal) < 0.94:
						continue
					var along := delta.dot(n.orthogonal())
					var gap := absf(along) - float(shop.half) - float(other.half)
					if gap < -0.18 or gap > 2.0:
						continue  # openings on top of each other or across a blank stretch
					var side := int(along > 0.0)
					if absf(along) < distances[side]:
						distances[side] = absf(along)
						next[i][side] = j
	for i in shops.size():
		var shop := shops[i]
		var used := 0
		for j in [next[i].x, next[i].y]:
			if j >= 0 and (next[j].x == i or next[j].y == i):
				var kind: int = shops[j].kind
				if kind >= 0:
					used |= 1 << kind
		var kind: int = shop.look
		while used & (1 << kind):
			kind = (kind + 1) % SHOP_LOOKS
		shop["kind"] = kind


## Nearby neon candidates for one word elect a winner by position. Local priority avoids
## a chain of acceptance decisions propagating across a sector's survey margin.
static func unique_neons(shops: Array[Dictionary], candidates: Dictionary, fixed: Array[Dictionary] = []) -> Dictionary:
	var words := _neon_grid(shops, candidates, fixed)
	var accepted := {}
	for i: int in candidates:
		var shop := shops[i]
		var word: String = candidates[i][0]
		var at: Vector2 = shop.mid
		var rank := _rank(at)
		var keep := true
		for other in _nearby_neons(words, shop):
			if other.word != word or other.index == i:
				continue
			var p: Vector2 = other.mid
			var priority := _rank(p)
			if other.index < 0 or priority < rank or priority == rank and (p < at or p == at and other.index < i):
				keep = false
				break
		if keep:
			accepted[i] = candidates[i]
	return accepted


static func _neon_grid(shops: Array[Dictionary], neons: Dictionary, fixed: Array[Dictionary]) -> Dictionary:
	var grid := {}
	for sign in fixed:
		(grid.get_or_add(Vector2i((sign.mid / WORD_REACH).floor()), []) as Array).append(sign)
	for i: int in neons:
		var shop := shops[i]
		var row := {"mid": shop.mid, "normal": shop.normal, "word": neons[i][0], "index": i}
		(grid.get_or_add(Vector2i((shop.mid / WORD_REACH).floor()), []) as Array).append(row)
	return grid


static func _nearby_neons(grid: Dictionary, shop: Dictionary) -> Array[Dictionary]:
	var cell := Vector2i((shop.mid / WORD_REACH).floor())
	var out: Array[Dictionary] = []
	for x in range(-1, 2):
		for z in range(-1, 2):
			for sign: Dictionary in grid.get(cell + Vector2i(x, z), []):
				if same_front(shop, sign, WORD_REACH):
					out.append(sign)
	return out


## Each sector owns its complete trade assignment. Its words are disjoint from those of its
## neighbours. Neon words are positioned already and reserve their patch in every bank.
static func words_and_hours(shops: Array[Dictionary], neons: Dictionary, fixed: Array[Dictionary] = []) -> void:
	var signs := _neon_grid(shops, neons, fixed)
	var grid := {}
	for i in shops.size():
		var shop := shops[i]
		var at: Vector2 = shop.mid
		(grid.get_or_add(Vector2i((at / WORD_REACH).floor()), []) as Array).append(i)
		shop["trade"] = -1
		shop["rank"] = _rank(at)
		shop["night"] = LIT
	for i in shops.size():
		var shop := shops[i]
		var at: Vector2 = shop.mid
		var cell := Vector2i((at / WORD_REACH).floor())
		var sector := Vector2i((at / SECTOR_METRES).floor())
		var bank := WORDS_PER_SECTOR * (posmod(sector.x, 2) + 2 * posmod(sector.y, 2))
		var used := 0
		var close := float(shop.rank) < 0.098
		var n: Vector2 = shop.normal
		var neon_words := {}
		for sign in _nearby_neons(signs, shop):
			neon_words[sign.word] = true
		for x in range(-1, 2):
			for z in range(-1, 2):
				for j: int in grid.get(cell + Vector2i(x, z), []):
					var other := shops[j]
					if i == j or not same_front(shop, other, WORD_REACH):
						continue
					var trade: int = other.trade
					if trade >= bank and trade < bank + WORDS_PER_SECTOR:
						used |= 1 << (trade - bank)
					elif trade >= bank + PRIMARY_WORDS and trade < bank + PRIMARY_WORDS + WORDS_PER_SECTOR:
						used |= 1 << (trade - bank - PRIMARY_WORDS + WORDS_PER_SECTOR)
					var distance: Vector2 = other.mid - at
					var tangent: Vector2 = (other.normal as Vector2).orthogonal()
					if minf(absf(distance.dot(n.orthogonal())), absf(distance.dot(tangent))) - float(shop.half) - float(other.half) <= 4.0:
						close = close and (shop.rank < other.rank or shop.rank == other.rank and at < (other.mid as Vector2))
		var start := int(fposmod(float(shop.rank) * 101.73, 1.0) * WORDS_PER_SECTOR)
		for offset in WORDS_PER_SECTOR * 2:
			var reserve := offset >= WORDS_PER_SECTOR
			var slot := posmod(start + offset, WORDS_PER_SECTOR)
			var trade := bank + slot + PRIMARY_WORDS * int(reserve)
			var word: String = WORDS[trade]
			if (used & (1 << (slot + WORDS_PER_SECTOR * int(reserve)))) == 0 and not neon_words.has(word) \
					and word_half_width(word.length(), shop.half) <= float(shop.get("word_room", INF)):
				shop["trade"] = trade
				break
		var trade: int = shop.trade
		if neons.has(i) or trade >= 0 and trade < PRIMARY_WORDS and (trade % WORDS_PER_SECTOR in [8, 10]):
			continue
		if close:
			shop["night"] = CLOSED
		elif fposmod(float(shop.rank) * 313.17, 1.0) < 0.046:
			shop["night"] = DARK


static func same_front(a: Dictionary, b: Dictionary, reach: float) -> bool:
	var n: Vector2 = a.normal
	var m: Vector2 = b.normal
	var delta: Vector2 = b.mid - a.mid
	return delta.length_squared() < reach * reach and n.dot(m) >= 0.88 \
			and absf(delta.dot(n)) <= 6.0 and absf(delta.dot(m)) <= 6.0


static func _rank(at: Vector2) -> float:
	var key := Vector2i((at * 20.0).round())
	return float(hash(key) & 0xffff) / 65536.0


static func _cell(mid: Vector2) -> Vector2i:
	return Vector2i((mid / CELL).floor())


## One two-triangle board, an optional box, and inserts where neighbouring looks needed
## different colours. The inserts keep the original opening UVs and leave the piers exposed.
static func mesh(shop: Dictionary, trade: int, blade: Vector2, plain := false) -> Dictionary:
	var out := {"pos": [], "nrm": [], "col": [], "uv": [], "uv2": []}
	var mid: Vector2 = shop.mid
	var n: Vector2 = shop.normal
	var right := Vector2(n.y, -n.x)
	var frame := Transform3D(Basis(_v(right), Vector3.UP, _v(n)), _v(mid, shop.level))
	var half: float = shop.half
	var storey: float = shop.storey
	var paint := Color(PAINTS[trade % WORDS_PER_SECTOR])
	var night: int = shop.get("night", LIT)
	var blade_style := Vector2(SIGN_MODE + 0.5, trade)
	var mode := SIGN_MODE + (0.75 if plain else 0.0)
	_sign_face(out, frame, -half, half, storey - BOARD_TOP, storey - BOARD_BOTTOM, BOARD_DEPTH, paint, Vector2(mode, trade))
	if shop.kind != shop.look or night != LIT:
		var fit: Vector2 = shop.fit
		var hand := signf(right.dot(shop.dir))
		var slope := fit.y * hand
		var head := storey - 0.72
		var tint: Color = shop.plaster
		# A negative top marks the insert. Its vertex alpha carries the selected shop kind.
		tint.a = 1.0 - (float(shop.kind) + 1.0 + 7.0 * night) / 128.0
		for pane: Vector2 in shop.panes:
			var l := minf(pane.x * hand, pane.y * hand)
			var r := maxf(pane.x * hand, pane.y * hand)
			var rect := Rect2(float(shop.u) + l * slope, 0.0, (r - l) * slope, head)
			HouseRelief._quad(out, frame, Vector3(l, 0.0, 0.015), Vector3(r, 0.0, 0.015),
					Vector3(r, head, 0.015), Vector3(l, head, 0.015), Vector3.BACK,
					tint, Vector2(shop.style, -512.0 - float(shop.top)), rect)
	if blade.is_finite():
		# Front and back faces are in opposite reading directions, even on a mirrored wall.
		frame.origin += _v(shop.dir) * blade.x
		var y := blade.y
		var t := y + BLADE_HEIGHT
		var side := BLADE_WIDTH * 0.5
		var l := Transform3D(Basis(-_v(n), Vector3.UP, -_v(right)), frame.origin - _v(right) * side)
		var r := Transform3D(Basis(_v(n), Vector3.UP, _v(right)), frame.origin + _v(right) * side)
		_sign_face(out, l, -BLADE_DEPTH, -BLADE_BACK, t, y, 0.0, paint, blade_style)
		_sign_face(out, r, BLADE_BACK, BLADE_DEPTH, t, y, 0.0, paint, blade_style)
		var a := Vector3(-side, y, BLADE_DEPTH)
		var b := Vector3(side, y, BLADE_DEPTH)
		var lift := Vector3.UP * BLADE_HEIGHT
		var back := Vector3.FORWARD * (BLADE_DEPTH - BLADE_BACK)
		HouseRelief._quad(out, frame, a, b, b + lift, a + lift, Vector3.BACK, paint.darkened(0.2))
		HouseRelief._quad(out, frame, a + lift, b + lift, b + lift + back, a + lift + back, Vector3.UP, paint)
		HouseRelief._quad(out, frame, a + back, b + back, b, a, Vector3.DOWN, paint.darkened(0.25))
	return out


static func _sign_face(out: Dictionary, frame: Transform3D, l: float, r: float, top: float, bottom: float, depth: float,
		paint: Color, style: Vector2) -> void:
	var uv := Rect2(0.0, -1.0, 1.0, -1.0)
	style.y += (r - l) / 16.0
	HouseRelief._quad(out, frame, Vector3(l, top, depth), Vector3(r, top, depth), Vector3(r, bottom, depth),
			Vector3(l, bottom, depth), Vector3.BACK, paint, style, uv)


static func _v(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x, y, p.y)
