extends RefCounted
## The facade kit: what every landmark, building front and street block in landmarks.gd is
## built from. Three layers, lowest first:
##   1. the emitting core: material codes (M_*, S_*), one triangle / quad / wall / prism into the
##      city's building surface, the roof grid and the picking grid;
##   2. the local frame (`_o`, `_a`, `_b`, `_w`, `_lbox`, `_rect` ...): a front's own u (along),
##      v (out) and y;
##   3. the shared facade parts (`kit_*`) and the palette (`PAL_*`): docs/design/facade-kit.md.
## landmarks.gd extends this script, so a site calls all of it without a prefix.

const PixelFont := preload("res://scripts/pixel_font.gd")
const GlassProfiles := preload("res://scripts/glass_profiles.gd")

# --- material codes ---

## Material codes for building.gdshader (UV2.x); the fraction is a parameter.
const M_MONUMENT := 2.0   # stone, tall windows between piers, pilasters (the Palace)
const M_STONE := 3.0      # plain stone: pinnacles, plinths, columns
const M_COURT_GRID := M_STONE + 0.125  # shop-free plaster and windows (building.gdshader court_grid)
const M_GOLD := 4.0       # the Palace's spire
const M_DIAL := 5.0       # clock dials: lit at night
const M_WEAVE := 6.0      # Stadion Narodowy's red-and-white skin
const M_GLASS_ROOF := 7.0 # Złote Tarasy's wave
const M_PAVILION := 8.0   # glass lit from inside: + 0 warm (the Rotunda), + 0.5 cool (Varso's crown)
const OPENING_DOOR_CLEARANCE := 2.05
const OPENING_DOOR_FRAME := 0.075
const M_CLUB_GLASS := M_PAVILION + 0.40625
const M_ATTIC := 9.0      # a parapet cut into merlons; fraction = its height / 10 m
const M_LAMP := 10.0      # glows at night
const M_NIGHT_LAMP := M_LAMP + 0.125
const M_PAVING_TRACE := M_LAMP + 0.140625
const M_PAVING_SPILL := M_LAMP + 0.1875
const M_MEMBRANE := 11.0  # the stadium's roof membrane
const M_GLASS := 12.0     # curtain wall with mullions (Varso)
const M_SKIN := 13.0      # a tower's own skin; fraction = style / 16 (S_*, building.gdshader skin())
const M_GOTHIC := 14.0    # brick Gothic: buttresses and pointed lancets (the Cathedral, the Barbican)
const M_PANE := 15.0      # one real pane of a modelled block: fraction = its number; lit by chance at night
const M_ICE := 16.0       # a rink's ice: mirrors the sky, skate scratches, never takes snow (Old Town Christmas)

## The skins (building.gdshader S_*): Złota 44's white banded cladding, Warsaw Spire's diamonds,
## silver floor bands, vertical fins, a white grid, balcony slabs, dark glass, gold glass,
## and an open frame (its panes cut away).
const S_SAIL := 0
const S_SCALES := 1  # Warsaw UNIT's Dragon Skin: loose silver plates, light slits, pink at night (2026-11-19)
const S_BANDS := 2
const S_FINS := 3
const S_GRID := 4
const S_RIBBON := 5
const S_DARK := 6
const S_GOLD := 7
const S_FRAME := 8
const S_TILE := 9   # Novotel's white tiled shaft (the Rondo photos, 2026-10-31)
const S_EASTWALL := 10  # the Eastern Wall stores: pale glass in a light silver grid, 3 m by 2.7 m
const S_PUNCHED := 11   # a re-clad point block: light horizontal cladding, punched windows in bands
const S_MIRROR := 13    # the Blue Skyscraper's blue reflective float glass
const S_SLAB := 12      # a 1960s slab's long face: plaster and loggia bands
const S_ESTATE := 14    # Osiedle Za Żelazną Bramą: large-panel bays, ribbon windows, coloured loggia stacks
const S_KEYS := 15      # Piano House: white plaster, dark window strips in a keyboard's 2-and-3 rhythm

const CLOCKWISE_FRONT := true
const M_STEEL := M_GOLD + 0.5
## Floodlit at night (F, 2026-11-26, the Cathedral's night photo): brick Gothic washed warm from the
## ground, and stone washed the same (building.gdshader gothic() `lit`, the M_STONE branch).
const M_GOTHIC_LIT := M_GOTHIC + 0.5
const M_STONE_LIT := M_STONE + 0.5
## A statue in a white floodlight at night (the Powisle Syrenka, street photos): pale over the dark square, its
## facets still told apart (building.gdshader, the M_STONE branch).
const M_STATUE_LIT := M_STONE + 0.25
## A palace washed by floodlights from the pavement at night (F's Krakowskie Przedmieście night
## photos, 2026-11-26: Bristol, Europejski, the Presidential Palace, the Potocki Palace all stand
## cream-white in the dark): the stone and monument walls of a site in FLOODLIT_SITES take these
## (building.gdshader palace_flood()); every other part keeps its own mode.
const M_STONE_FLOOD := M_STONE + 0.75
const M_MONUMENT_FLOOD := M_MONUMENT + 0.5
## Krakowskie Przedmieście's floodlit palaces, churches and monuments (F's night photos,
## 2026-11-26), and from night plan C5 the other floodlit stone landmarks: their stone walls glow
## cream-white at night (facade_kit.gd M_STONE_FLOOD).
const FLOODLIT_SITES := ["bristol", "europejski", "prezydencki", "potocki", "kordegarda", "karmelici", "wessel",
		"wizytki", "staszic", "zamoyski", "czapski", "kazimierzowski", "uruski", "brama_uw", "sw_krzyz", "mickiewicz", "kopernik",
		"mostowski",
		# Night plan C5, first part: the floodlit stone landmarks off Krakowskie (Teatr Wielki, the Royal
		# Castle and Zygmunt's Column on Plac Zamkowy, Politechnika's main hall, the Sejm). Dom Poselski,
		# an office block, stays unlit: washed it read as a cream outline round lit panes.
		"teatr", "zamek", "zygmunt", "politechnika", "sejm",
		# C5 second part: Corazzi's Plac Bankowy (the Ratusz, the Voivode's office and the Bank and Exchange), Zachęta, and the
		# churches of the Saviour and St Alexander. MDM on Plac Konstytucji is lit by its candelabra
		# lamps, not floodlit, and stays as it is.
		"ratusz", "wojewodzki", "gielda", "zacheta", "zbawiciela", "aleksander", "plac3krzyzy_crosses", "nepomuk",
		"branicki_ns", "poniatowski"]


# --- state ---

var map  # map_builder.gd: terrain, roof grid, wall faces
var st  # the city's building surface (chunked_surface.gd)
# Emitter state.
var _mode := M_STONE
var _no_roof := false  # true: triangles go into the mesh but not the roof grid (glass the cassette must not pick)
var _g := 0.0          # the landmark's ground height
## The city objects plan, step 4: the site being built, the hint its colliders hand map_builder's
## `_solid` (game/tools/check_colliders.gd names the site in a finding).
var _r2 := {}
## World-space beacon centres for map_builder's halo and automatic placement pass.
## Landmarks clears this with the other per-build state.
var aviation := PackedVector3Array()
## Keep custom head colours with the same centres the city uses for its existing halos.
var aviation_colours: Dictionary[Vector3, Color] = {}
var _flood := false    # the current site is floodlit at night (landmarks.gd FLOODLIT_SITES, `kit_flood`)
var _flood_frac := 0.75  # its preset (FLOOD_*): the M_STONE fraction its stone walls take
var _flood_top := 0.0    # > 0: the whole floodlit wall's top over _g, for a wall drawn in pieces (`kit_flood_wall`)
var _id := 0           # landmark id for the picking grid (0: none)
var _pick := PackedByteArray()  # 16-bit landmark ids, two bytes a cell (257 sites by 2026-11-08)
## Walls already drawn by the current site, to cut a later coplanar wall back to what shows
## (z-fighting fix, 2026-10-31): [ax, az, bx, bz, y0, y1, nx, nz] per wall.
var _walls: Array[PackedFloat32Array] = []
## A grid over _walls for `_wall`'s coplanar test (2026-11-27, the Jarmark's ~20,800 walls made the
## plain scan O(n^2): 26 s of the site's 30 s build): cell -> indices of the walls whose line passes
## through it. Kept in step lazily (`_wall_grid_sync`), since sites clear and append _walls directly.
var _wall_grid := {}
var _wall_grid_n := 0
var _wall_grid_first := PackedFloat32Array()  # _walls[0] when indexed: a clear and refill shows as a new first wall
const WALL_CELL := 4.0
## Flat tops already drawn by the current site: [height, outline] (same fix, see _cap).
var _caps: Array = []
## The current site's courts while it builds (`_cap` leaves them open).
var _holes: Array[PackedVector2Array] = []
# A landmark's own plan axes (its local u, v in world metres).
var _o := Vector2.ZERO
var _a := Vector2.RIGHT
var _b := Vector2.DOWN


## A front that stands on higher ground than its site's lowest corner: (top, scale). Every height under
## `top` (absolute) is drawn `scale` of its distance below it, so the storeys start at the street and the
## measured roof stays where it is (Hotel Bristol, 3.6 m of slope down Karowa). Zero: off.
var _squeeze := Vector2.ZERO


# --- emitting ---

## The mode a triangle is written with: on a floodlit site, plain stone and monument walls become
## their floodlit variants.
func _flooded(mode: float) -> float:
	if not _flood:
		return mode
	if mode == M_STONE:
		return M_STONE + _flood_frac
	if mode == M_MONUMENT:
		return M_MONUMENT_FLOOD
	return mode


## Set while a site is built whose drawn low walls all have to stop a car (landmarks/common.gd `_close_low_walls`).
var _close_low := false
## Set while a ground floor is drawn: an upright face given no wall coordinates still gets its height over
## the street, so the lamps light it. Without it a carved stone or a mannequin is black against a lit wall at night.
var _lamp_uv := false
## Lowest height over the street that stone walls report to the lamps. On a pale house the full light at
## the pavement burns the shops and signs out to white, so the wall below this line is lit as if at it.
var _lamp_floor := 0.0
var _low_walls := PackedVector3Array()


## One triangle into the city mesh, the roof grid and the picking grid. `top` is the
## wall top above the ground (UV2.y), uv the shader's wall coordinates (x < 0 on tops).
func _tri(a: Vector3, b: Vector3, c: Vector3, n: Vector3, col: Color, ua: Vector2, ub: Vector2, uc: Vector2,
		top: float, roof := true) -> void:
	if _squeeze.y > 0.0:
		a.y = _squeezed(a.y)
		b.y = _squeezed(b.y)
		c.y = _squeezed(c.y)
	if ((b - a).cross(c - a).dot(n) > 0.0) == CLOCKWISE_FRONT:
		var t := b
		b = c
		c = t
		var tu := ub
		ub = uc
		uc = tu
	if _flood and _flood_top > 0.0 and top > 0.0:
		top = _flood_top
	if _lamp_uv and ua == Vector2(-1, -1) and absf(n.y) < 0.75:
		ua = Vector2(0.0, a.y - _g)
		ub = Vector2(0.0, b.y - _g)
		uc = Vector2(0.0, c.y - _g)
		top = maxf(a.y, maxf(b.y, c.y)) - _g
	if _lamp_floor > 0.0 and ua.x >= 0.0 and floorf(_mode) == M_STONE:
		ua.y = maxf(ua.y, _lamp_floor)
		ub.y = maxf(ub.y, _lamp_floor)
		uc.y = maxf(uc.y, _lamp_floor)
		if top > 0.0:  # the stone's bright top edge is counted from here too
			top = maxf(top, _lamp_floor + 0.6)
	var uv2 := Vector2(_flooded(_mode), top)
	st.set_color(col)
	st.set_normal(n)
	st.set_uv(ua)
	st.set_uv2(uv2)
	st.add_vertex(a)
	st.set_uv(ub)
	st.add_vertex(b)
	st.set_uv(uc)
	st.add_vertex(c)
	if roof and not _no_roof:
		map._roof_triangle(a, b, c, absf(n.y) >= 0.3)
	if _close_low and absf(n.y) < 0.3:
		_low_walls.append_array(PackedVector3Array([a, b, c]))
	if _id > 0:
		_mark_pick(a, b, c)


func _squeezed(y: float) -> float:
	return y if y >= _squeeze.x else _squeeze.x - (_squeeze.x - y) * _squeeze.y


func _mark_pick(a: Vector3, b: Vector3, c: Vector3) -> void:
	var cell: float = map.ROOF_CELL
	var i0 := floori((minf(a.x, minf(b.x, c.x)) - map._roof_x0) / cell)
	var i1 := floori((maxf(a.x, maxf(b.x, c.x)) - map._roof_x0) / cell)
	var j0 := floori((minf(a.z, minf(b.z, c.z)) - map._roof_z0) / cell)
	var j1 := floori((maxf(a.z, maxf(b.z, c.z)) - map._roof_z0) / cell)
	if (i1 - i0 + 1) * (j1 - j0 + 1) > 400:
		return  # a long thin piece (a cable): not worth the cells
	for j in range(maxi(j0, 0), mini(j1, map._roof_nz - 1) + 1):
		for i in range(maxi(i0, 0), mini(i1, map._roof_nx - 1) + 1):
			_pick.encode_u16((j * map._roof_nx + i) * 2, _id)


## A quad a-b-c-d (in order round its edge).
func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color,
		ua := Vector2(-1, -1), ub := Vector2(-1, -1), uc := Vector2(-1, -1), ud := Vector2(-1, -1), top := -1.0) -> void:
	_tri(a, b, c, n, col, ua, ub, uc, top)
	_tri(a, c, d, n, col, ua, uc, ud, top)


## A vertical wall along a→b (plan) from y0 to y1 (absolute), facing `out`. `run` is the
## distance along the facade already covered (keeps the window rhythm continuous).
func _wall(a: Vector2, b: Vector2, y0: float, y1: float, out: Vector2, col: Color, run := 0.0) -> void:
	var length := a.distance_to(b)
	if length < 0.02 or y1 <= y0:
		return
	var n := Vector3(out.x, 0.0, out.y).normalized()
	# Cut away what an earlier wall of this site already covers in the same plane, facing the
	# same way: two coplanar faces z-fight (flicker) on the phone. Pieces are (t0, t1, y0, y1)
	# in metres along a→b and absolute height.
	var d := (b - a) / length
	var pieces: Array[Vector4] = [Vector4(0.0, length, y0, y1)]
	_wall_grid_sync()
	# Only the walls whose line passes a cell next to this one's can share its plane and span;
	# taken in the order they were drawn, so the cut comes out as the full scan made it.
	var near := {}
	for c: Vector2i in _wall_cells(a, b):
		for dz in range(-1, 2):
			for dx in range(-1, 2):
				for i: int in _wall_grid.get(c + Vector2i(dx, dz), []):
					near[i] = true
	var order: Array = near.keys()
	order.sort()
	for i: int in order:
		var w := _walls[i]
		if w[6] * n.x + w[7] * n.z < 0.9995:
			continue
		var wa := Vector2(w[0], w[1])
		var wb := Vector2(w[2], w[3])
		if absf((wa - a).dot(Vector2(-d.y, d.x))) > 0.03 or absf((wb - a).dot(Vector2(-d.y, d.x))) > 0.03:
			continue
		var e0 := (wa - a).dot(d)
		var e1 := (wb - a).dot(d)
		var t_lo := minf(e0, e1)
		var t_hi := maxf(e0, e1)
		var next: Array[Vector4] = []
		for pc in pieces:
			if t_hi <= pc.x + 0.01 or t_lo >= pc.y - 0.01 or w[5] <= pc.z + 0.01 or w[4] >= pc.w - 0.01:
				next.append(pc)
				continue
			if t_lo > pc.x + 0.01:
				next.append(Vector4(pc.x, t_lo, pc.z, pc.w))
			if t_hi < pc.y - 0.01:
				next.append(Vector4(t_hi, pc.y, pc.z, pc.w))
			var m0 := maxf(pc.x, t_lo)
			var m1 := minf(pc.y, t_hi)
			if w[4] > pc.z + 0.01:
				next.append(Vector4(m0, m1, pc.z, w[4]))
			if w[5] < pc.w - 0.01:
				next.append(Vector4(m0, m1, w[5], pc.w))
		pieces = next
	_walls.append(PackedFloat32Array([a.x, a.y, b.x, b.y, y0, y1, n.x, n.z]))
	_wall_grid_sync()
	for pc in pieces:
		var pa := a + d * pc.x
		var pb := a + d * pc.y
		var h0 := pc.z - _g
		var h1 := pc.w - _g
		var r0 := run + pc.x
		var r1 := run + pc.y
		_quad(Vector3(pa.x, pc.z, pa.y), Vector3(pb.x, pc.z, pb.y), Vector3(pb.x, pc.w, pb.y), Vector3(pa.x, pc.w, pa.y), n, col,
				Vector2(r0, h0), Vector2(r1, h0), Vector2(r1, h1), Vector2(r0, h1), h1)


## The grid cells a wall's line a→b passes (sampled every half cell, both ends).
func _wall_cells(a: Vector2, b: Vector2) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var n := maxi(1, ceili(a.distance_to(b) / (WALL_CELL * 0.5)))
	var last := Vector2i(1 << 30, 0)
	for k in n + 1:
		var p := a.lerp(b, float(k) / n)
		var c := Vector2i(floori(p.x / WALL_CELL), floori(p.y / WALL_CELL))
		if c != last:
			out.append(c)
			last = c
	return out


## Brings _wall_grid in step with _walls: rebuilt after a clear, the new walls added after appends.
func _wall_grid_sync() -> void:
	if _walls.size() < _wall_grid_n or (_wall_grid_n > 0 and _walls[0] != _wall_grid_first):
		_wall_grid.clear()
		_wall_grid_n = 0
	if _wall_grid_n == 0 and not _walls.is_empty():
		_wall_grid_first = _walls[0]
	while _wall_grid_n < _walls.size():
		var w := _walls[_wall_grid_n]
		for c: Vector2i in _wall_cells(Vector2(w[0], w[1]), Vector2(w[2], w[3])):
			if not _wall_grid.has(c):
				_wall_grid[c] = []
			(_wall_grid[c] as Array).append(_wall_grid_n)
		_wall_grid_n += 1


## The outward normal of edge a→b of a polygon (plan).
func _out(poly: PackedVector2Array, a: Vector2, b: Vector2) -> Vector2:
	var e := (b - a).normalized()
	var n := Vector2(e.y, -e.x)
	return -n if Geometry2D.is_polygon_clockwise(poly) else n


## `_tri` with a normal and optional colour per corner; `fn` the face normal for winding.
func _tri_smooth(p: Array[Vector3], n: Array[Vector3], fn: Vector3, col: Color, u: Array[Vector2], top: float,
		corner_colors := PackedColorArray()) -> void:
	var a := p[0]
	var b := p[1]
	var c := p[2]
	var na := n[0]
	var nb := n[1]
	var nc := n[2]
	var ua := u[0]
	var ub := u[1]
	var uc := u[2]
	var flip := ((b - a).cross(c - a).dot(fn) > 0.0) == CLOCKWISE_FRONT
	if flip:
		var t := b
		b = c
		c = t
		var tn := nb
		nb = nc
		nc = tn
		var tu := ub
		ub = uc
		uc = tu
	var varied := not corner_colors.is_empty()
	st.set_color(corner_colors[0] if varied else col)
	st.set_uv2(Vector2(_flooded(_mode), top))
	st.set_normal(na)
	st.set_uv(ua)
	st.add_vertex(a)
	if varied:
		st.set_color(corner_colors[2 if flip else 1])
	st.set_normal(nb)
	st.set_uv(ub)
	st.add_vertex(b)
	if varied:
		st.set_color(corner_colors[1 if flip else 2])
	st.set_normal(nc)
	st.set_uv(uc)
	st.add_vertex(c)
	if not _no_roof:
		map._roof_triangle(a, b, c, absf(fn.y) >= 0.3)
	if _id > 0:
		_mark_pick(a, b, c)


## A flat top over a polygon.
func _cap(poly: PackedVector2Array, y: float, col: Color) -> void:
	# Two flat tops at the same height that overlap z-fight: the later one keeps only what the
	# earlier ones leave bare.
	var pieces: Array[PackedVector2Array] = [poly]
	for c in _caps:
		if absf(float(c[0]) - y) > 0.03:
			continue
		var next: Array[PackedVector2Array] = []
		for pc in pieces:
			var cut := Geometry2D.clip_polygons(pc, c[1])
			for q in cut:
				if q.size() >= 3 and not Geometry2D.is_polygon_clockwise(q):
					next.append(q)
		pieces = next
	_caps.append([y, poly])
	if not _holes.is_empty():
		var open: Array[PackedVector2Array] = []
		for pc in pieces:
			open.append_array(_minus_holes(pc))
		pieces = open
	for pc in pieces:
		# Mapped outlines that double back on themselves triangulate into overlapping
		# triangles; Clipper's union untangles them (a hole comes back clockwise: skipped).
		for q in Geometry2D.merge_polygons(pc, PackedVector2Array()):
			if q.size() >= 3 and not Geometry2D.is_polygon_clockwise(q):
				_cap_piece(q, y, col)


## The mark of a flat slab that people walk on under street lamps: the shader reads the lamp map (lights.bin)
## on it, as on the ground beside it. A plain cap stays a roof, dark at night. Metres up a wall in the shader's
## terms, where its lamp wash is about as strong as the ground's.
const LAMPLIT := Vector2(0.0, 5.0)


## A flat piece at height y; `uv` LAMPLIT for paving, else a roof.
func _cap_piece(poly: PackedVector2Array, y: float, col: Color, uv := Vector2(-1, -1)) -> void:
	var idx := Geometry2D.triangulate_polygon(poly)
	if idx.is_empty():
		idx = Geometry2D.triangulate_delaunay(poly)
	for i in range(0, idx.size(), 3):
		var a := poly[idx[i]]
		var b := poly[idx[i + 1]]
		var c := poly[idx[i + 2]]
		if absf((b - a).cross(c - a)) < 0.001:
			continue  # a sliver with a repeated corner: no area, nothing to draw
		_tri(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y), Vector3.UP, col, uv, uv, uv, -1.0)


## Courtyards (F, 2026-11-03): `poly` less the current site's courts (`_holes`), in pieces
## that hold no hole (a piece left round a whole court is cut in two by a north-south line
## through a point inside that court, then each half again). Counter-clockwise pieces only.
func _minus_holes(poly: PackedVector2Array, depth := 0) -> Array[PackedVector2Array]:
	var parts: Array[PackedVector2Array] = [poly]
	for h in _holes:
		var next: Array[PackedVector2Array] = []
		for p in parts:
			for q in Geometry2D.clip_polygons(p, h):
				next.append(q)
		parts = next
	var out: Array[PackedVector2Array] = []
	var enclosed := -1
	for q in parts:
		if q.size() < 3:
			continue
		if Geometry2D.is_polygon_clockwise(q):
			enclosed = 0  # a court left whole inside a piece
		else:
			out.append(q)
	if enclosed < 0 or depth > 6:
		return out
	# Split the piece at a point inside a court it holds whole, and take the courts from each half.
	var lo := poly[0]
	var hi := poly[0]
	for q in poly:
		lo = lo.min(q)
		hi = hi.max(q)
	var cut := INF
	for h in _holes:
		var idx := Geometry2D.triangulate_polygon(h)
		if idx.size() < 3:
			continue
		var inner := (h[idx[0]] + h[idx[1]] + h[idx[2]]) / 3.0
		if inner.x > lo.x and inner.x < hi.x and Geometry2D.is_point_in_polygon(inner, poly):
			cut = inner.x
			break
	if cut == INF:
		return out
	var result: Array[PackedVector2Array] = []
	for half in [PackedVector2Array([Vector2(lo.x - 1.0, lo.y - 1.0), Vector2(cut, lo.y - 1.0), Vector2(cut, hi.y + 1.0), Vector2(lo.x - 1.0, hi.y + 1.0)]),
			PackedVector2Array([Vector2(cut, lo.y - 1.0), Vector2(hi.x + 1.0, lo.y - 1.0), Vector2(hi.x + 1.0, hi.y + 1.0), Vector2(cut, hi.y + 1.0)])]:
		for piece in Geometry2D.intersect_polygons(poly, half):
			if piece.size() >= 3 and not Geometry2D.is_polygon_clockwise(piece):
				result.append_array(_minus_holes(piece, depth + 1))
	return result


## A flat top or soffit over a polygon with holes: cut into vertical slabs through every hole,
## so no piece holds a hole, then each piece is filled on its own.
func _cap_holes(outer: PackedVector2Array, holes: Array, y: float, col: Color, soffit := false) -> void:
	if holes.is_empty():
		if soffit:
			_soffit(outer, y, col)
		else:
			_cap(outer, y, col)
		return
	var lo := outer[0]
	var hi := outer[0]
	for q in outer:
		lo = lo.min(q)
		hi = hi.max(q)
	var cuts: Array[float] = [lo.x - 1.0]
	for h: PackedVector2Array in holes:
		cuts.append(_centre(h).x)
	cuts.append(hi.x + 1.0)
	cuts.sort()
	for k in cuts.size() - 1:
		var slab := PackedVector2Array([Vector2(cuts[k], lo.y - 1.0), Vector2(cuts[k + 1], lo.y - 1.0),
				Vector2(cuts[k + 1], hi.y + 1.0), Vector2(cuts[k], hi.y + 1.0)])
		for piece in Geometry2D.intersect_polygons(outer, slab):
			var parts: Array = [piece]
			for h: PackedVector2Array in holes:
				var next: Array = []
				for p: PackedVector2Array in parts:
					next.append_array(Geometry2D.clip_polygons(p, h))
				parts = next
			for p: PackedVector2Array in parts:
				if p.size() >= 3:
					if soffit:
						_soffit(p, y, col)
					else:
						_cap(p, y, col)


# --- local frame ---

## A rectangle in a landmark's local plan (centre, half sizes, turned by `turn`).
func _rect(cu: float, cv: float, hu: float, hv: float) -> PackedVector2Array:
	return PackedVector2Array([_w(cu - hu, cv - hv), _w(cu + hu, cv - hv), _w(cu + hu, cv + hv), _w(cu - hu, cv + hv)])


func _w(u: float, v: float) -> Vector2:
	return _o + _a * u + _b * v


func _wl(p: Vector2) -> Vector2:
	return _o + _a * p.x + _b * p.y


func _local(p: Vector2) -> Vector2:
	var d := p - _o
	return Vector2(d.dot(_a), d.dot(_b))


## A box in the local plan: walls and a top.
func _lbox(cu: float, cv: float, hu: float, hv: float, y0: float, y1: float, col: Color, mode := M_STONE, top_col := Color(0, 0, 0, 0)) -> void:
	_prism(_rect(cu, cv, hu, hv), y0, y1, col, top_col if top_col.a > 0.0 else col.darkened(0.1), mode, M_STONE)


## A local rectangle (u0, v0, width, depth) as a world ring.
func _lrect(r: Rect2, grow := 0.0) -> PackedVector2Array:
	return _rect(r.position.x + r.size.x * 0.5, r.position.y + r.size.y * 0.5, r.size.x * 0.5 + grow, r.size.y * 0.5 + grow)


func _lpoly(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q in pts:
		out.append(_w(q[0], q[1]))
	return out


# --- solids ---

## Walls round a polygon from y0 to y1, then (if roof_col.a > 0) its flat top.
func _prism(poly: PackedVector2Array, y0: float, y1: float, wall: Color, roof: Color,
		wall_mode := -1.0, roof_mode := -1.0, run := 0.0) -> void:
	if poly.size() < 3:
		return
	var keep := _mode
	if wall_mode >= 0.0:
		_mode = wall_mode
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		_wall(a, b, y0, y1, _out(poly, a, b), wall, run)
		run += a.distance_to(b)
	_mode = roof_mode if roof_mode >= 0.0 else keep
	if roof.a > 0.0:
		_cap(poly, y1, roof)
	_mode = keep


## Sides from ring0 (at y0) to ring1 (at y1), same number of corners, then a top.
func _frustum(ring0: PackedVector2Array, y0: float, ring1: PackedVector2Array, y1: float, col: Color,
		top_col := Color(0, 0, 0, 0), reference := PackedVector2Array()) -> void:
	var n := ring0.size()
	var c0 := _centre(ring0)
	var run := 0.0
	for i in n:
		var a0 := ring0[i]
		var b0 := ring0[(i + 1) % n]
		var a1 := ring1[i]
		var b1 := ring1[(i + 1) % n]
		var p0 := Vector3(a0.x, y0, a0.y)
		var p1 := Vector3(b0.x, y0, b0.y)
		var p2 := Vector3(b1.x, y1, b1.y)
		var p3 := Vector3(a1.x, y1, a1.y)
		var nrm := (p1 - p0).cross(p3 - p0).normalized()
		var mid := (a0 + b0) * 0.5 - c0
		if Vector2(nrm.x, nrm.z).dot(mid) < 0.0:
			nrm = -nrm
		var h0 := y0 - _g
		var h1 := y1 - _g
		# The reference ring keeps one bay phase around a profiled shaft as its rings shrink.
		var l := a0.distance_to(b0) if reference.is_empty() else reference[i].distance_to(reference[(i + 1) % n])
		var end := run + l
		_quad(p0, p1, p2, p3, nrm, col, Vector2(run, h0), Vector2(end, h0), Vector2(end, h1), Vector2(run, h1), h1)
		if not reference.is_empty():
			run = end
	if top_col.a > 0.0:
		_cap(ring1, y1, top_col)


## A pyramid over a ring, to an apex above its centre.
func _pyramid(ring: PackedVector2Array, y0: float, apex_y: float, col: Color) -> void:
	var c := _centre(ring)
	var apex := Vector3(c.x, apex_y, c.y)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var pa := Vector3(a.x, y0, a.y)
		var pb := Vector3(b.x, y0, b.y)
		var nrm := (pb - pa).cross(apex - pa).normalized()
		if Vector2(nrm.x, nrm.z).dot((a + b) * 0.5 - c) < 0.0:
			nrm = -nrm
		_tri(pa, pb, apex, nrm, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## A crenellated parapet (zero thickness, seen from both sides) round a ring.
func _attic(ring: PackedVector2Array, y: float, height: float, col: Color, closed := true) -> void:
	var keep := _mode
	_mode = M_ATTIC + clampf(height / 10.0, 0.0, 0.99)
	var run := 0.0
	var n := ring.size()
	for i in (n if closed else n - 1):
		var a := ring[i]
		var b := ring[(i + 1) % n]
		_wall(a, b, y, y + height, _out(ring, a, b), col, run)
		run += a.distance_to(b)
	_mode = keep


## A pinnacle: a square shaft with a pointed cap, on a local spot.
func _pinnacle(cu: float, cv: float, w: float, y: float, h: float, col: Color) -> void:
	var r := w * 0.5
	_prism(_rect(cu, cv, r, r), y, y + h * 0.62, col, Color(0, 0, 0, 0), M_STONE)
	_mode = M_STONE
	_pyramid(_rect(cu, cv, r * 1.15, r * 1.15), y + h * 0.62, y + h, col.lightened(0.08))


## A ring of `n` points round `c`.
func _circle(c: Vector2, r: float, n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in n:
		out.append(c + Vector2.from_angle(TAU * (k + 0.5) / n) * r)
	return out


## An axis-aligned square round `c`, half-width `r`.
func _square(c: Vector2, r: float) -> PackedVector2Array:
	return PackedVector2Array([c + Vector2(-r, -r), c + Vector2(r, -r), c + Vector2(r, r), c + Vector2(-r, r)])


## A column on a local spot: a square plinth, an octagonal shaft and a square capital (Tuscan).
func _column(cu: float, cv: float, r: float, y0: float, y1: float, col: Color) -> void:
	var none := Color(0, 0, 0, 0)
	var base := minf(0.45, (y1 - y0) * 0.05)
	_prism(_rect(cu, cv, r * 1.35, r * 1.35), y0, y0 + base, col.darkened(0.04), col.darkened(0.08), M_STONE, M_STONE)
	_prism(_circle(_w(cu, cv), r, 8), y0 + base, y1 - base, col, none, M_STONE)
	_prism(_rect(cu, cv, r * 1.4, r * 1.4), y1 - base, y1, col.lightened(0.05), none, M_STONE)


## A gable in the local frame: the pediment's triangle on the plane u = uf (facing away from
## ub), from v = cv - hv to cv + hv, base y, apex y + h, and its two roof slopes back to u = ub,
## closed there by a second triangle when `back` (none when it ends inside a wall).
func _gable(uf: float, ub: float, cv: float, hv: float, y: float, h: float, face: Color, roof: Color, back := true) -> void:
	var keep := _mode
	_mode = M_STONE
	var s := signf(uf - ub)
	var at := func(u: float, v: float, yy: float) -> Vector3:
		var p := _w(u, v)
		return Vector3(p.x, yy, p.y)
	var front := Vector3(_a.x * s, 0.0, _a.y * s)
	var top := y + h - _g
	var y0 := y - _g
	var l: Vector3 = at.call(uf, cv - hv, y)
	var rr: Vector3 = at.call(uf, cv + hv, y)
	var apex: Vector3 = at.call(uf, cv, y + h)
	var lb: Vector3 = at.call(ub, cv - hv, y)
	var rb: Vector3 = at.call(ub, cv + hv, y)
	var apex_b: Vector3 = at.call(ub, cv, y + h)
	_tri(l, rr, apex, front, face, Vector2(0, y0), Vector2(hv * 2.0, y0), Vector2(hv, top), top)
	if back:
		_tri(lb, rb, apex_b, -front, face, Vector2(0, y0), Vector2(hv * 2.0, y0), Vector2(hv, top), top)
	for side: float in [-1.0, 1.0]:
		var e: Vector3 = l if side < 0.0 else rr
		var eb: Vector3 = lb if side < 0.0 else rb
		var n := (Vector3(_b.x, 0.0, _b.y) * side * h + Vector3.UP * hv).normalized()
		_quad(e, eb, apex_b, apex, n, roof)
	_mode = keep


## A flat round (n-sided) disc at c facing n: an oculus, a clock face.
func _disc(c: Vector3, n: Vector3, r: float, sides: int, col: Color) -> void:
	var side := Vector3.UP.cross(n).normalized()
	var top := c.y + r - _g
	for k in sides:
		var a0 := TAU * k / sides
		var a1 := TAU * (k + 1) / sides
		var p0 := c + (side * cos(a0) + Vector3.UP * sin(a0)) * r
		var p1 := c + (side * cos(a1) + Vector3.UP * sin(a1)) * r
		_tri(c, p0, p1, n, col, Vector2(r, c.y - _g), Vector2(r + cos(a0) * r, p0.y - _g),
				Vector2(r + cos(a1) * r, p1.y - _g), top)


## A standing-seam roof pitch in the local plan, with absolute heights. Endpoints run in
## the same order along the eave and ridge; for a triangular hip, repeat its ridge point.
## The narrow folded seam has two faces, so it still casts a line against snow on the pan.
func kit_seamed_pitch(eave_a: Vector3, eave_b: Vector3, ridge_a: Vector3, ridge_b: Vector3,
		copper: Color, spacing := 0.85) -> void:
	var keep := _mode
	_mode = M_STONE
	var a2 := _w(eave_a.x, eave_a.z)
	var b2 := _w(eave_b.x, eave_b.z)
	var c2 := _w(ridge_b.x, ridge_b.z)
	var d2 := _w(ridge_a.x, ridge_a.z)
	var a := Vector3(a2.x, eave_a.y, a2.y)
	var b := Vector3(b2.x, eave_b.y, b2.y)
	var c := Vector3(c2.x, ridge_b.y, c2.y)
	var d := Vector3(d2.x, ridge_a.y, d2.y)
	var n := (b - a).cross(d - a).normalized()
	if n.y < 0.0:
		n = -n
	if c.is_equal_approx(d):
		var uv := Vector2(-1.0, -1.0)
		_tri(a, b, c, n, copper, uv, uv, uv, -1.0)
	else:
		_quad(a, b, c, d, n, copper)
	var count := maxi(1, roundi(a.distance_to(b) / spacing))
	var axis := (b - a).normalized()
	var upslope_edges: Array[Vector3] = [a, d, c, b]
	for i in range(1, count):
		var toe := a.lerp(b, float(i) / count)
		var head := toe
		for j in 3:
			var left := upslope_edges[j]
			var right := upslope_edges[j + 1]
			var span := (right - left).dot(axis)
			if absf(span) < 0.001:
				continue
			var t := (toe - left).dot(axis) / span
			if t >= 0.0 and t <= 1.0:
				head = left.lerp(right, t)
				break
		if toe.distance_to(head) < 0.32:
			continue
		var fall := (head - toe).normalized()
		var side := fall.cross(n).normalized() * 0.040
		var p := toe + fall * 0.06
		var q := head - fall * 0.13
		var lift := n * 0.045
		var fold := (side + lift).cross(q - p).normalized()
		var opposite := (side - lift).cross(q - p).normalized()
		_quad(p - side, q - side, q + lift, p + lift, fold, copper.darkened(0.2))
		_quad(p + lift, q + lift, q + side, p + side, opposite, copper.darkened(0.08))
	_mode = keep


## A roof face bounded by eave, ridge and valley vertices in the local plan, with absolute heights.
func kit_pitch_polygon(points: PackedVector3Array, copper: Color) -> void:
	var plan := PackedVector2Array()
	for p in points:
		plan.append(Vector2(p.x, p.z))
	var indices := Geometry2D.triangulate_polygon(plan)
	var keep := _mode
	_mode = M_STONE
	var uv := Vector2(-1.0, -1.0)
	for i in range(0, indices.size(), 3):
		var corners := PackedVector3Array()
		for j in 3:
			var p := points[indices[i + j]]
			var at := _w(p.x, p.z)
			corners.append(Vector3(at.x, p.y, at.y))
		var n := (corners[1] - corners[0]).cross(corners[2] - corners[0]).normalized()
		_tri(corners[0], corners[1], corners[2], n if n.y > 0.0 else -n, copper, uv, uv, uv, -1.0)
	_mode = keep


## A low framed skylight follows a roof pitch in local plan. The centre stores the roof
## height at its centre, and the gradient gives the vertical rise per metre in u and v.
func kit_pitch_rooflight(centre: Vector3, size: Vector2, gradient: Vector2,
		frame: Color, glass: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var n2 := _a * -gradient.x + _b * -gradient.y
	var up := Vector3(n2.x, 1.0, n2.y).normalized()
	for layer in 2:
		var inset := Vector2.ONE * (minf(0.12, minf(size.x, size.y) * 0.25) * layer)
		var half := size * 0.5 - inset
		var lift := 0.10 + 0.03 * layer
		var points := PackedVector3Array()
		for p: Vector2 in [-half, Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)]:
			var at := _w(centre.x + p.x, centre.z + p.y)
			points.append(Vector3(at.x, centre.y + p.dot(gradient) + lift, at.y))
		_quad(points[0], points[1], points[2], points[3], up, frame if layer == 0 else glass)
	_mode = keep


## A shallow barrel roof along local u. Its six curved strips close against
## the end walls, with an optional taller shoulder above the original wall top.
func kit_barrel_roof(plan: Rect2, base: float, rise: float, shoulder: float,
		wall: Color, roof: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var sides := PackedVector2Array([_w(plan.position.x, plan.position.y), _w(plan.end.x, plan.position.y),
			_w(plan.end.x, plan.end.y), _w(plan.position.x, plan.end.y)])
	if shoulder > 0.0:
		_wall(sides[0], sides[1], base, base + shoulder, -_b, wall)
		_wall(sides[2], sides[3], base, base + shoulder, _b, wall)
	for i in 6:
		var t0 := float(i) / 6.0
		var t1 := float(i + 1) / 6.0
		var h0 := base + shoulder + rise * sin(PI * t0)
		var h1 := base + shoulder + rise * sin(PI * t1)
		var a := sides[0].lerp(sides[3], t0)
		var b := sides[1].lerp(sides[2], t0)
		var c := sides[1].lerp(sides[2], t1)
		var d := sides[0].lerp(sides[3], t1)
		var pa := Vector3(a.x, h0, a.y)
		var pb := Vector3(b.x, h0, b.y)
		var pc := Vector3(c.x, h1, c.y)
		var pd := Vector3(d.x, h1, d.y)
		var n := (pb - pa).cross(pd - pa).normalized()
		_quad(pa, pb, pc, pd, n if n.y > 0.0 else -n, roof)
		for end: Array in [[pa, pd, -_a], [pb, pc, _a]]:
			var p: Vector3 = end[0]
			var q: Vector3 = end[1]
			var out: Vector2 = end[2]
			var foot_p := Vector3(p.x, base, p.z)
			var foot_q := Vector3(q.x, base, q.z)
			var normal := Vector3(out.x, 0, out.y)
			if p.distance_squared_to(foot_p) > 0.0001:
				_tri(foot_p, p, q, normal, wall, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)
			if q.distance_squared_to(foot_q) > 0.0001:
				_tri(foot_p, q, foot_q, normal, wall, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)
	_mode = keep


## A rooflight field of staggered raised and low panes on a shared metal curb.
func kit_rooflight_grid(rect: Rect2, y: float, cells: Vector2i, frame: Color, glass: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var pitch := rect.size / (Vector2(cells) + Vector2.ONE * 0.7)
	var mid := rect.get_center()
	_lbox(mid.x, mid.y, rect.size.x * 0.5, rect.size.y * 0.5, y, y + 0.35,
			frame.darkened(0.22), M_STONE, frame)
	for row in cells.y:
		for col in cells.x:
			var at := rect.position + Vector2(col + 0.85, row + 0.85) * pitch
			var half := pitch * 0.5 - Vector2.ONE * 0.125
			var raised := (row + col) % 2 == 0
			var top := y + 0.35
			if raised:
				top = y + 0.92
				_lbox(at.x, at.y, half.x, half.y, y + 0.32, top,
						frame.darkened(0.28), M_STONE, frame)
			_cap_piece(_rect(at.x, at.y, half.x - 0.12, half.y - 0.12),
					top + 0.06, glass.lightened(0.32) if raised else glass)
	_mode = keep


## A hipped roof over a local rectangle: from the eaves at y up `rise` to a ridge along the
## longer side.
func _hip(cu: float, cv: float, hu: float, hv: float, y: float, rise: float, col: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var short := minf(hu, hv) - 0.15
	_frustum(_rect(cu, cv, hu, hv), y, _rect(cu, cv, hu - short, hv - short), y + rise, col, col.darkened(0.06))
	_mode = keep


## A round-headed panel on a wall: a rectangle up to the spring line and a four-segment half
## disc above it. `at` is the foot centre in plan, `along` the wall's direction, `out` its
## outward normal, `proud` how far it stands off the wall (against z-fighting).
func _arch_panel(at: Vector2, along: Vector2, out: Vector2, hw: float, y0: float, spring: float, col: Color,
		proud: float, mode: float, segments := 4) -> void:
	var keep := _mode
	_mode = mode
	var p := at + out * proud
	_wall(p - along * hw, p + along * hw, y0, spring, out, col)
	var n := Vector3(out.x, 0.0, out.y)
	var t := Vector3(along.x, 0.0, along.y)
	var c := Vector3(p.x, spring, p.y)
	var top := spring + hw - _g
	var prev := c + t * hw
	for k in range(1, segments + 1):
		var ang := PI * k / segments
		var q := c + (t * cos(ang) + Vector3.UP * sin(ang)) * hw
		var a0 := PI * (k - 1) / segments
		_tri(c, prev, q, n, col, Vector2(hw, spring - _g),
				Vector2(hw + cos(a0) * hw, spring - _g + sin(a0) * hw),
				Vector2(hw + cos(ang) * hw, spring - _g + sin(ang) * hw), top)
		prev = q
	_mode = keep


## The upper half of a round (n-sided) disc at c facing n: an arch's head over a flat opening.
func _arch_cap(c: Vector3, n: Vector3, r: float, sides: int, col: Color) -> void:
	var side := Vector3.UP.cross(n).normalized()
	var top := c.y + r - _g
	for k in sides:
		var a0 := PI * k / sides
		var a1 := PI * (k + 1) / sides
		var p0 := c + (side * cos(a0) + Vector3.UP * sin(a0)) * r
		var p1 := c + (side * cos(a1) + Vector3.UP * sin(a1)) * r
		_tri(c, p0, p1, n, col, Vector2(r, c.y - _g), Vector2(r + cos(a0) * r, p0.y - _g),
				Vector2(r + cos(a1) * r, p1.y - _g), top)


## A pane's material: its night rank from where it stands (the current `kit_night` profile), so
## night lights each window whole, by the hour (building.gdshader typed_pane, night build plan B1).
func _lit(u: float, y: float, bay_width := 1.6, storey := NIGHT_STOREY) -> float:
	return _night_pane(u, y, _hash01(u, y), bay_width, storey)


## A pane's material from a place on the wall (a pane is lit whole at night), the homes' hours.
func _pane_at(a: float, b: float) -> float:
	return pack_pane(0, _hash01(a, b), _hash01(b + 3.1, a - 1.7))


## The old pane number: a hash of where the pane stands on the current front, 0..1.
func _hash01(a: float, b: float) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233 + _o.x) * 437.585, 1.0)


# --- the night kit (docs/design/night-build-plan.md B1) ---

## Use values agree with the profile ledger. Mixed sites resolve their occupied parts in the builder
## or by storey when office and hotel floors share one unbroken wall.
enum Use { LEGACY, FLAT, OFFICE, RETAIL, SERVICE, HOTEL, LOBBY, MIXED }
const USES := ["", "flat", "office", "retail", "service", "hotel", "lobby", "mixed"]
## A pane's night in M_PANE's fraction: 1 home/work bit, 5 rank bits and 6 room-colour
## bits. Each of the 4096 bins uses its midpoint for legacy panes. Other uses take exact
## binary offsets within those same bins. The shader reads the value from flat UV2.x.
const PANE_HOME := 0
const PANE_OFFICE := 1
const PANE_HOTEL := 2
const PANE_RETAIL := 3
const PANE_LOBBY := 4
const PANE_OFFICE_ROOM := 5
const PANE_RANKS := 32
const PANE_PICKS := 64
## The profiles `kit_night` takes; each only says how the ranks are dealt.
const NIGHT_PROFILES := ["flats_warm", "panel_estate", "office_rows", "hotel_grid", "public_dark",
		"retail_podium", "glass_lantern", "industrial", "palace_warm", "office_late", "service", "retail", "lobby",
		"hotel_late", "flats_late", "night_shift", "office_panes", "flats_rooms"]
## Storey height the profiles count floors by (metres).
const NIGHT_STOREY := 3.5
var _night := ""
var _night_top := 0.0
var _night_use := Use.LEGACY
var _legacy_night_panes := false
var _night_site := Vector2.INF
var _front_w := 0.0


## The M_PANE material for a PANE_* class, night rank `rank` (0..1: 0 lit
## whenever any light is on, 1 never) and room colour pick `pick` (0..1).
static func pack_pane(cls: int, rank: float, pick: float) -> float:
	# Office runs trade one colour bit for finer ranks, so Saturday Evening is
	# distinguishable from Dawn. The exact subcode identifies the layout.
	var ranks := PANE_RANKS * (2 if cls == PANE_OFFICE_ROOM else 1)
	var picks := PANE_RANKS * PANE_PICKS / ranks
	var r := clampi(int(rank * ranks), 0, ranks - 1)
	var p := clampi(int(pick * picks), 0, picks - 1)
	# Older home/work bins retain their centres and existing colour picks.
	var offset: float = [0.5, 0.5, 0.25, 0.75, 0.125, 0.375][cls]
	var work := int(cls in [PANE_OFFICE, PANE_OFFICE_ROOM])
	return M_PANE + (float(work * PANE_RANKS * PANE_PICKS + r * picks + p) + offset) / float(2 * PANE_RANKS * PANE_PICKS)


## The other way: Vector3(class, rank as the shader compares it, pick) from an M_PANE material.
static func unpack_pane(m: float) -> Vector3:
	var f := m - M_PANE
	var cls := 1.0 if f >= 0.5 else 0.0
	var ranks := PANE_RANKS
	match fposmod(f * float(2 * PANE_RANKS * PANE_PICKS), 1.0):
		0.25: cls = PANE_HOTEL
		0.75: cls = PANE_RETAIL
		0.125: cls = PANE_LOBBY
		0.375:
			cls = PANE_OFFICE_ROOM
			ranks *= 2
	var pick_bins := PANE_RANKS * PANE_PICKS / ranks
	var r := fposmod(f * 2.0, 1.0) * ranks
	var pick := fposmod(r, 1.0) * pick_bins
	return Vector3(cls, (floorf(r) + 0.5) / ranks, (floorf(pick) + 0.5) / pick_bins)


## Sets the pane pattern until the next profile or site: one of
## NIGHT_PROFILES (the spec's "Profile:" line). `top` is the front's top over the ground, for the
## profiles that treat the top floors apart (panel_estate), or the height of the busy floor's windows
## (night_shift); 0 = not known. Costs nothing.
func kit_night(profile: String, top := 0.0) -> void:
	assert(profile in NIGHT_PROFILES, "kit_night: no profile %s" % profile)
	_night = profile
	_night_top = top
	_night_use = Use.LEGACY


## Set the use of a group of already modelled fronts. Each face can still set its own pattern.
func kit_use(use: int) -> void:
	assert(use > Use.LEGACY and use < Use.MIXED)
	kit_night(["", "flats_warm", "office_rows", "retail", "service", "hotel_grid", "lobby"][use])
	_night_use = use


## The low three bits inside each legacy skin's 1/16 slot carry its use.
static func skin_use(skin: int, use: int) -> float:
	assert(use >= Use.LEGACY and use <= Use.MIXED)
	return M_SKIN + float(skin * 8 + use) / 128.0


# --- light parts (night build plan B2): existing material codes, merged into the site's mesh ---

## `kit_flood` presets: the M_STONE fraction a floodlit site's stone walls take (building.gdshader's
## M_STONE branch). CREAM is Krakowskie Przedmieście's palaces (F's night photos, 2026-11-26).
const FLOOD_SOFT := 0.65  # a low wash on the rotunda and small outdoor monuments
const FLOOD_RED := 0.625  # nightclub uplights
const FLOOD_CREAM := 0.75
const FLOOD_WARM := 0.85
const FLOOD_COOL := 0.95


## Washes the current site's stone walls (`kit_wall`, M_STONE, M_MONUMENT) with floodlight at night,
## brightest low, the cornice caught at the top. Presets range from FLOOD_SOFT to the full cream,
## amber and cool white washes. Only stone: panes, skins and the ordinary houses' walls don't take it. Lasts the site.
func kit_flood(preset := FLOOD_CREAM) -> void:
	_flood = true
	_flood_frac = preset


## Says that the floodlit wall being drawn is one wall `top` metres high over `_g`, however many
## pieces it is built from: without it every piece takes its own cornice glow at its own top, and a
## tower built stage by stage shows a bright seam at each stage. 0 ends it.
func kit_flood_wall(top: float) -> void:
	_flood_top = top


## An LED line on the current front from a to b (each Vector2(u, y): along the front, absolute
## height), `w` metres wide, just proud of the wall: a lit edge or a tower's corner line. Glows its
## own colour at night (M_LAMP); by day it reads as a thin trim in that colour.
func kit_edge_line(a: Vector2, b: Vector2, colour: Color, w := 0.25, mode := M_LAMP) -> void:
	var d := b - a
	if d.length() < 0.05:
		return
	var side := Vector2(-d.y, d.x).normalized() * w * 0.5
	var v := _face + 0.13  # proud of the panes (up to _face + 0.105) and their frames
	var keep := _mode
	_mode = mode
	var p := []
	for q in [a - side, b - side, b + side, a + side]:
		var xz := _w(q.x, v)
		p.append(Vector3(xz.x, q.y, xz.y))
	var top := maxf(a.y, b.y) - _g + w
	_quad(p[0], p[1], p[2], p[3], Vector3(_b.x, 0.0, _b.y), colour,
			Vector2(a.x, p[0].y - _g), Vector2(b.x, p[1].y - _g), Vector2(b.x, p[2].y - _g), Vector2(a.x, p[3].y - _g), top)
	_mode = keep


## A row of shallow neon scallops below an eave.
func kit_scalloped_line(u0: float, u1: float, y: float, count: int, colour: Color) -> void:
	var span := (u1 - u0) / count
	for i in count:
		var start := u0 + i * span
		var a := Vector2(start, y)
		for j in range(1, 4):
			var t := j / 3.0
			var b := Vector2(start + span * t, y - span * 0.24 * sin(PI * t))
			kit_edge_line(a, b, colour, 0.078, M_NIGHT_LAMP)
			a = b


## A thin paved patch. Clip each tile to the local plan so a court can follow the terrain
## without a level slab above it. The tile colour varies slightly between groups of setts.
func kit_terrain_paving(plan: PackedVector2Array, colour: Color) -> void:
	const SIZE := 3.0
	var bounds := Rect2(plan[0], Vector2.ZERO)
	for p in plan:
		bounds = bounds.expand(p)
	var keep := _mode
	_mode = M_STONE
	var uv := Vector2(-1.0, -1.0)
	for j in range(floori(bounds.position.y / SIZE), ceili(bounds.end.y / SIZE)):
		for i in range(floori(bounds.position.x / SIZE), ceili(bounds.end.x / SIZE)):
			var a := Vector2(i, j) * SIZE
			var tile := PackedVector2Array([a, a + Vector2(SIZE, 0), a + Vector2(SIZE, SIZE), a + Vector2(0, SIZE)])
			var tint := colour.darkened(0.035 * _hash01(i, j))
			for piece in Geometry2D.intersect_polygons(plan, tile):
				var idx := Geometry2D.triangulate_polygon(piece)
				var vertices := PackedVector3Array()
				for p in piece:
					var at := _wl(p)
					vertices.append(Vector3(at.x, map.terrain_height(at.x, at.y) + 0.08, at.y))
				for k in range(0, idx.size(), 3):
					var p := vertices[idx[k]]
					var q := vertices[idx[k + 1]]
					var r := vertices[idx[k + 2]]
					_tri(p, q, r, Vector3.UP, tint, uv, uv, uv, -1.0, false)
	_mode = keep


## A feathered night wash on existing paving. Each section follows the terrain at its corners.
func kit_paving_spill(u0: float, u1: float, v0: float, v1: float, colour: Color) -> void:
	var keep := _mode
	var keep_roof := _no_roof
	_mode = M_PAVING_SPILL
	_no_roof = true
	var sections := ceili((u1 - u0) / 1.5)
	for i in sections:
		var s0 := float(i) / sections
		var s1 := float(i + 1) / sections
		var x0 := lerpf(u0, u1, s0)
		var x1 := lerpf(u0, u1, s1)
		var points: Array[Vector3] = []
		for q: Vector2 in [_w(x0, v0), _w(x1, v0), _w(x1, v1), _w(x0, v1)]:
			points.append(Vector3(q.x, map.terrain_height(q.x, q.y) + 0.055, q.y))
		_quad(points[0], points[1], points[2], points[3], Vector3.UP, colour,
				Vector2(s0, 0), Vector2(s1, 0), Vector2(s1, 1), Vector2(s0, 1))
	_mode = keep
	_no_roof = keep_roof


## A projected stroke made from ground-following quads. The offsets at bends are mitred so
## adjoining strips share an edge. Points are in the current front's (u, v) plan.
func kit_paving_trace(points: PackedVector2Array, width: float, colour: Color) -> void:
	var keep := _mode
	var keep_roof := _no_roof
	_mode = M_PAVING_TRACE
	_no_roof = true
	var left: Array[Vector3] = []
	var right: Array[Vector3] = []
	for i in points.size():
		var before := points[i] - points[maxi(0, i - 1)]
		var after := points[mini(i + 1, points.size() - 1)] - points[i]
		var n0 := before.orthogonal().normalized()
		var n1 := after.orthogonal().normalized()
		var miter := (n0 + n1).normalized()
		var side := miter * (width * 0.5 / maxf(0.4, miter.dot(n0 if i > 0 else n1)))
		var a := _wl(points[i] + side)
		var b := _wl(points[i] - side)
		left.append(Vector3(a.x, map.terrain_height(a.x, a.y) + 0.085, a.y))
		right.append(Vector3(b.x, map.terrain_height(b.x, b.y) + 0.085, b.y))
	for i in points.size() - 1:
		_quad(left[i], right[i], right[i + 1], left[i + 1], Vector3.UP, colour)
	_mode = keep
	_no_roof = keep_roof


## A lit band round the top of the current front from y0 to y1 (absolute), u0 to u1 (u1 < 0: the
## front's whole width): lit glass (M_PAVILION, warm or cool by the colour, on all night), or with
## `lamp` an LED band in its own colour (M_LAMP, brighter).
func kit_crown_band(y0: float, y1: float, colour: Color, u0 := 0.0, u1 := -1.0, lamp := false) -> void:
	var mode := M_LAMP if lamp else M_PAVILION + (0.5 if colour.b > colour.r else 0.0)
	_kquad(u0, _front_w if u1 < 0.0 else u1, y0, y1, _face + 0.12, colour, mode)


## Tall lit glass at the foot of the current front, warm or cool by colour. A closing lobby
## follows the evening-to-dead-of-night pane schedule, including on weekends.
func kit_lobby(u0: float, u1: float, h: float, colour: Color, closes := false, bright := false) -> void:
	var cool := colour.b > colour.r
	var mode := M_PAVILION + (0.5 if cool else 0.0)
	if closes:
		mode = pack_pane(PANE_LOBBY if _night_use != Use.LEGACY else PANE_HOME, 0.25, 0.8 if cool else 0.7)
	elif bright:
		mode = _retail_glass((u0 + u1) * 0.5, _g + h)
	_kquad(u0, u1, _g + 0.1, _g + h, _face + 0.12, colour, mode)


## Steady aviation heads at world `points`, drawn with the merged lamp material. Each head
## goes through `_register_aviation` first: the landmark base (common.gd) overrides it so every
## head enters one registry (halos, roof-lamp exclusion) and a head already placed is skipped.
func kit_aviation(points: Array, size := 0.5, colour := Color.TRANSPARENT) -> void:
	for at: Vector3 in points:
		if _register_aviation(at):
			if colour.a > 0.0:
				aviation_colours[at] = colour
			_draw_aviation_head(at, size)


## The kit alone keeps no registry: every head is drawn. common.gd overrides this.
func _register_aviation(_at: Vector3) -> bool:
	return true


## Draw a registered head using the merged landmark lamp material.
func _draw_aviation_head(at: Vector3, size: float) -> void:
	var keep := _no_roof
	_no_roof = true
	var h := size * 0.5
	var ring := PackedVector2Array([Vector2(at.x - h, at.z - h), Vector2(at.x + h, at.z - h),
			Vector2(at.x + h, at.z + h), Vector2(at.x - h, at.z + h)])
	var colour: Color = aviation_colours.get(at, Color("#b3202a"))
	var mode := M_LAMP if aviation_colours.has(at) else M_LAMP + 0.75
	_prism(ring, at.y - h, at.y + h, colour, colour, mode, mode)
	_no_roof = keep


## Stable ranks for an office floor and an independent run of three to seven bays.
func _office_pane(bay: float, level: float) -> float:
	var seed := _o.y * 0.831
	var building := _night_site if _night_site.is_finite() else _o
	var whole := fposmod(sin(building.dot(Vector2(7.31, 2.17)) + level * 12.9898) * 437.585, 1.0)
	var span := 3.0 + floorf(5.0 * _hash01(level + seed, 2.0))
	var run := floorf((bay + floorf(span * _hash01(level + seed, 5.1))) / span)
	var rank := minf(whole / 0.4, _hash01(run + seed + 11.7, level) / 0.6)
	return pack_pane(PANE_OFFICE_ROOM, rank, _hash01(run + seed + 3.3, level))


## A pane's material at (u, y) on the current front under the current profile; `h` its own hash.
func _night_pane(u: float, y: float, h: float, bay_width: float, storey: float) -> float:
	var floor_i := floorf((y - _g) / NIGHT_STOREY)
	var h2 := _hash01(floor_i + 7.3, u * 0.37 + 1.9)
	match _night:
		"panel_estate":
			# the top two floors go to bed later (fewer lit early, the same at 03:00)
			var high := _night_top > 0.0 and y - _g > _night_top - 2.0 * NIGHT_STOREY
			return pack_pane(0, (1.0 - (1.0 - h) * 0.8) if high else h, h2)
		"office_rows":
			if not _legacy_night_panes:
				return _office_pane(floorf(u / bay_width), floorf((y - _g + 0.01) / storey))
			# a floor shares one rank; a run of three bays breaks out of it, one low floor is the cleaners'
			var whole := _hash01(floor_i * 3.7 + 11.0, 5.3)
			var run := floorf(u / 4.5)
			var breakout := _hash01(run + 2.2, floor_i * 1.3) > 0.75
			var rank := _hash01(run * 1.9 + 4.4, floor_i) if breakout else whole
			if floor_i == 1.0 + floorf(_hash01(0.5, 9.1) * 3.0):
				rank = 0.05
			return pack_pane(1, rank, 0.2 + 0.5 * h2)
		"office_panes":
			return pack_pane(PANE_OFFICE_ROOM, h, h2)
		"flats_rooms":
			return pack_pane(PANE_HOME, h, lerpf(0.42, 0.76, h2))
		"hotel_grid":
			var bay := floorf(u / bay_width)
			var seed := _o.y * 0.831
			var pair := floorf(bay * 0.5)
			var level := floorf((y - _g + 0.01) / storey)
			var room := pair + 991.0 if _hash01(pair + seed, level + 2.0) < 0.23 else bay
			return pack_pane(PANE_HOTEL, _hash01(room + seed, level + 7.7),
					_hash01(room + seed, level + 3.3))
		"flats_warm":
			if _flat <= 0.0 and not _legacy_night_panes:
				var pair := floorf(u / (2.0 * bay_width)) + _o.y * 0.831
				return pack_pane(PANE_HOME, _hash01(pair, floor_i + 7.7), 0.76 * _hash01(pair, floor_i + 3.3))
		"retail":
			return pack_pane(PANE_RETAIL, h, 0.75)
		"lobby":
			return pack_pane(PANE_LOBBY, h * 0.45, 0.75)
		"service":
			return M_STONE
		"public_dark":
			return pack_pane(1, h * 0.3 if y - _g < 4.5 else 0.99, 0.75)
		"office_late":
			# a state office after hours: dark but for a few runs of two or three windows where
			# someone works late, scattered over the floors (Targowa 74, 2026-12-19)
			var late := floorf(u / 5.0)
			if _hash01(late * 1.3 + 3.1, floor_i * 2.3 + 0.7) > 0.86:
				return pack_pane(PANE_OFFICE_ROOM, _hash01(late + 0.9, floor_i) * 0.45, h2)
			return pack_pane(1, 0.99, 0.2 + 0.5 * h2)
		"retail_podium":
			# Legacy podium panes retain their authored lower rows. Shop curtains select Use.RETAIL.
			return pack_pane(1, 0.0 if y - _g < 2.0 * NIGHT_STOREY else 0.99, 0.75)
		"glass_lantern":
			return pack_pane(0, 0.0, h2)
		"hotel_late":
			# a full hotel at two in the morning: about a third of the rooms still lit, whole rooms
			# (Hotel Warszawa's night photo, 2026-12-23); the rest keep the hotel's own hours
			var guest := _hash01(floorf(u / bay_width) + 3.7, floor_i * 1.9 + 0.4)
			return pack_pane(PANE_HOTEL, 0.0 if guest < 0.3 else guest, 0.4 + 0.5 * h2)
		"flats_late":
			# a house over a lit square: about four windows in ten are up all night, the others go to bed
			return pack_pane(PANE_HOME, 0.0 if h < 0.42 else h, 0.76 * h2)
		"night_shift":
			# a newsroom that never closes: one floor lit almost whole, a few windows on the others
			var busy := absf(y - _g - _night_top) < NIGHT_STOREY * 0.5
			return pack_pane(PANE_OFFICE, 0.0 if h < (0.85 if busy else 0.16) else 0.3 + 0.7 * h, 0.72 + 0.25 * h2)
		"palace_warm":
			# a floodlit museum or palace front: nearly every window lit, one warm pale tone
			return pack_pane(0, h * 0.12, 0.66 + 0.08 * h2)
		"industrial":
			return pack_pane(1, 0.1 + 0.8 * h if y - _g < 2.0 * NIGHT_STOREY else 0.99, 0.2 + 0.5 * h2)
	return pack_pane(0, h, h2)


## Evenly spaced centres between a and b, n of them (bay middles).
func _spread(a: float, b: float, n: int) -> Array:
	var out := []
	for k in n:
		out.append(a + (b - a) * (k + 0.5) / n)
	return out


## A thin parapet (zero thickness, both sides drawn) round a ring, from y up `height`.
func _parapet(ring: PackedVector2Array, y: float, height: float, col: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var run := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		_wall(a, b, y, y + height, _out(ring, a, b), col, run)
		run += a.distance_to(b)
	_mode = keep


## Solid parapet and flat coping around a recessed rectangular deck. The outer face starts
## at the cornice (base_y), the shaded inner face at the deck. 24 triangles.
func kit_roof_parapet(rect: Rect2, base_y: float, deck_y: float, top_y: float,
		stone: Color, coping: Color, thickness := 0.55) -> void:
	kit_roof_parapet_ring(_lrect(rect), _lrect(rect, -thickness), base_y, deck_y, top_y, stone, coping, true)


## Coping along a shaped roof. A rectangular pair can use a single strip of matched corners.
func kit_roof_parapet_ring(outer: PackedVector2Array, inner: PackedVector2Array,
		base_y: float, deck_y: float, top_y: float, stone: Color, coping: Color, matched := false) -> void:
	var keep := _mode
	_mode = M_STONE
	_prism(outer, base_y, top_y, stone, Color.TRANSPARENT)
	for i in inner.size():
		var a := inner[i]
		var b := inner[(i + 1) % inner.size()]
		_wall(a, b, deck_y, top_y, -_out(inner, a, b), stone.darkened(0.28))
	if matched:
		_strip(inner, outer, top_y, coping)
	else:
		_cap_holes(outer, [inner], top_y, coping)
	_mode = keep


## Silver grid skin with a measured bay count and a taller top storey. Map the physical
## rows onto the existing S_GRID module (1.6 x 3.8 m) for office hours and sky reflections.
func kit_grid_skin(u0: float, u1: float, y0: float, y1: float, bays: int, rows: int,
		crown: float, glass: Color, top: float) -> void:
	var keep := _mode
	_mode = skin_use(S_GRID, Use.OFFICE)
	var a := _w(u0, _face)
	var b := _w(u1, _face)
	var n := Vector3(_b.x, 0.0, _b.y)
	var span := bays * 1.6
	var bottom := Vector3(a.x, y0, a.y)
	var bottom_end := Vector3(b.x, y0, b.y)
	var head := Vector3(a.x, y1 - crown, a.y)
	var head_end := Vector3(b.x, y1 - crown, b.y)
	var course := rows * 3.8
	_quad(bottom, bottom_end, head_end, head, n, glass, Vector2.ZERO, Vector2(span, 0.0),
			Vector2(span, course), Vector2(0.0, course), top)
	if crown > 0.0:
		_quad(head, head_end, Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), n, glass,
				Vector2(0.0, course), Vector2(span, course), Vector2(span, course + 3.8),
				Vector2(0.0, course + 3.8), top)
	_mode = keep


## A solid upstand on a flat, irregular roof. Both faces start on the deck.
func kit_shaded_parapet_ring(ring: PackedVector2Array, y: float, height: float, width: float, stone: Color) -> void:
	var inside := _largest(Geometry2D.offset_polygon(ring, -width, Geometry2D.JOIN_MITER))
	if inside.size() < 3:
		return
	var keep := _mode
	_mode = M_STONE
	_prism(ring, y, y + height, stone, Color.TRANSPARENT)
	for i in inside.size():
		var a := inside[i]
		var b := inside[(i + 1) % inside.size()]
		_wall(a, b, y, y + height, -_out(inside, a, b), stone.darkened(0.27))
	_cap_holes(ring, [inside], y + height, stone.lightened(0.08))
	_mode = keep


## UV2.x curtain tag. The zero tag is the ordinary M_GLASS code.
static func kit_glass_mode(profile_id: int) -> float:
	if profile_id < 0 or profile_id >= GlassProfiles.COUNT:
		push_error("facade kit: glass profile ID outside the ledger: %d" % profile_id)
		return M_GLASS
	return M_GLASS + float(profile_id) / 128.0


## Tall window bays along a ring's walls: a pane `w` wide every `step` metres (the walls'
## piers between them), from h0 to h1 over the ground, 0.07 m proud of the wall, in the
## curtain-wall glass (M_GLASS: a transom every 4 m, some lit at night); none where a bay's
## foot falls in `skip` (a block standing in front of that wall).
func _bays(ring: PackedVector2Array, h0: float, h1: float, step: float, w: float, col: Color,
		skip := PackedVector2Array(), mode := M_GLASS) -> void:
	var keep := _mode
	var along := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var length := a.distance_to(b)
		along += length
		var n := floori((length - 1.5) / step)
		if n < 1:
			continue
		var e := (b - a) / length
		var out := _out(ring, a, b)
		var t0 := (length - n * step) * 0.5 + step * 0.5
		for k in n:
			var p := a + e * (t0 + k * step) + out * 0.07
			if skip.size() >= 3 and Geometry2D.is_point_in_polygon(p, skip):
				continue
			# UV.x centred on a pane of the shader's 1.5 m grid (so its mullions frame the bay), at
			# the bay's distance round the ring (so each bay draws its own lit rooms at night).
			var pane := floorf((along + t0 + k * step) / 1.5) * 1.5
			_mode = _lit(pane, _g + h0) if mode == M_PANE else mode
			_wall(p - e * w * 0.5, p + e * w * 0.5, _g + h0, _g + h1, out, col, pane + 0.75 - w * 0.5)
	_mode = keep


## A square beam from a to b, `w` wide (masts, cables). Cables stay out of the roof grid.
## `profiled` encodes the distance along a cable in UV.y, below the wall shading range.
## Set end_w for a prop that narrows where it meets the suspension cables.
func _beam(a: Vector3, b: Vector3, w: float, col: Color, solid := true, mode := M_STONE,
		profiled := false, end_w := 0.0) -> void:
	var taper := end_w / w if end_w > 0.0 else 1.0
	var z := (b - a).normalized()
	var x := Vector3.UP.cross(z)
	if x.length_squared() < 0.001:
		x = Vector3.RIGHT
	x = x.normalized() * w * 0.5
	var y := z.cross(x).normalized() * w * 0.5
	var keep := _mode
	_mode = mode
	var corners := [x + y, -x + y, -x - y, x - y]
	var uv_a := Vector2(-1, -2 if profiled else -1)
	var uv_b := Vector2(-1, -1)
	for k in 4:
		var c0: Vector3 = corners[k]
		var c1: Vector3 = corners[(k + 1) % 4]
		var nrm := (c0 + c1).normalized()
		var p0 := a + c0
		var p1 := a + c1
		var p2 := b + c1 * taper
		var p3 := b + c0 * taper
		if end_w > 0.0:
			nrm = (nrm + z * ((w - end_w) * 0.5 / a.distance_to(b))).normalized()
		_tri(p0, p1, p2, nrm, col, uv_a, uv_a, uv_b, -1.0, solid)
		_tri(p0, p2, p3, nrm, col, uv_a, uv_b, uv_b, -1.0, solid)
	_mode = keep


## A capped tube following a planar curve. Consecutive segments share
## the joint's cross section so the ribs read in silhouette without seams or elbows.
func kit_profile_tube(path: PackedVector3Array, across: Vector3, diameter: float, metal: Color, sides := 6) -> void:
	const UV_NONE := Vector2(-1, -1)
	var keep := _mode
	_mode = M_STONE
	var last := PackedVector3Array()
	for i in path.size():
		var tangent := (path[mini(i + 1, path.size() - 1)] - path[maxi(0, i - 1)]).normalized()
		var side := tangent.cross(across).normalized()
		var ring := PackedVector3Array()
		for j in sides:
			var angle := (float(j) + 0.5) * TAU / sides
			ring.append(path[i] + (across * cos(angle) + side * sin(angle)) * diameter * 0.5)
		for j in sides:
			var k := (j + 1) % sides
			if not last.is_empty():
				var normal := (ring[j] + ring[k] - path[i] * 2.0).normalized()
				_tri(last[j], last[k], ring[k], normal, metal, UV_NONE, UV_NONE, UV_NONE, -1.0, false)
				_tri(last[j], ring[k], ring[j], normal, metal, UV_NONE, UV_NONE, UV_NONE, -1.0, false)
			if i == 0 or i == path.size() - 1:
				_tri(path[i], ring[j], ring[k], -tangent if i == 0 else tangent,
						metal, UV_NONE, UV_NONE, UV_NONE, -1.0, false)
		last = ring
	_mode = keep


## A fine tension wire reads as one two-sided ribbon at driving zoom. Keep it out of
## the roof grid so a car or camera under the wire still sees the actual roof.
func kit_stay(a: Vector3, b: Vector3, facing: Vector3, width: float, metal: Color, finish := M_STONE) -> void:
	var axis := (b - a).normalized()
	var side := axis.cross(facing).normalized() * width * 0.5
	var normal := side.cross(axis).normalized()
	var uv := Vector2(-1, -1)
	var keep := _mode
	_mode = finish
	_tri(a - side, a + side, b + side, normal, metal, uv, uv, uv, -1.0, false)
	_tri(a - side, b + side, b - side, normal, metal, uv, uv, uv, -1.0, false)
	_mode = keep


## Give each facet its own normal so a taut sheet catches the sun even at low angles.
func _kit_fabric_face(a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var normal := (b - a).cross(c - a).normalized()
	var uv := Vector2(-1, -1)
	_tri(a, b, c, normal if normal.y > 0.0 else -normal, col, uv, uv, uv, -1.0)


## A membrane between two straight cable valleys, with a darker strip at the throat.
## Each cross-bow rises above the cables and the fabric lifts again between bows.
## Return the outer arch's high point for the caller to close the eave against it.
func kit_tensile_bay(a: Vector3, b: Vector3, inner_a: Vector3, inner_b: Vector3,
		rows: int, band: float, cloth: Color, glazing: Color) -> Vector3:
	var keep := _mode
	## The stadium fabric catches only sky light after dusk. Leave the
	## ordinary membrane mode on the glazed strip and other buildings.
	_mode = M_MEMBRANE + 0.125
	var ga := inner_a.move_toward(a, band)
	var gb := inner_b.move_toward(b, band)
	var out := ((a + b) - (ga + gb)).normalized()
	var edge := (a + b) * 0.5 + Vector3.UP * 1.05 + out * 0.65
	var l := a
	var r := b
	var bow := edge
	for i in range(1, rows + 1):
		var t := float(i) / rows
		var ln := a.lerp(ga, t)
		var rn := b.lerp(gb, t)
		var arch := (ln + rn) * 0.5 + Vector3.UP * minf(1.12, ln.distance_to(rn) * 0.12)
		if i == rows:
			arch += out * 0.75
		var peak := (bow + arch) * 0.5 + Vector3.UP * 1.1
		_kit_fabric_face(l, bow, peak, cloth)
		_kit_fabric_face(bow, r, peak, cloth)
		_kit_fabric_face(r, rn, peak, cloth)
		_kit_fabric_face(rn, arch, peak, cloth)
		_kit_fabric_face(arch, ln, peak, cloth)
		_kit_fabric_face(ln, l, peak, cloth)
		l = ln
		r = rn
		bow = arch
	## Keep the opening's plan unchanged. The scallop is in the height and outer seam.
	_mode = M_MEMBRANE
	var lip := (inner_a + inner_b) * 0.5 + Vector3.UP * 0.32
	_kit_fabric_face(ga, bow, lip, glazing)
	_kit_fabric_face(ga, lip, inner_a, glazing)
	_kit_fabric_face(bow, gb, inner_b, glazing)
	_kit_fabric_face(bow, inner_b, lip, glazing)
	_mode = keep
	return edge


## A two-colour flag with two folds, so the fly stays visible when viewed down the pole.
func kit_bicolour_flag(hoist: Vector3, fly: Vector2, height: float, upper: Color, lower: Color) -> void:
	var across := Vector3(fly.x, 0.0, fly.y)
	var fold := Vector3.UP.cross(across)
	var prev := hoist
	var half := Vector3.DOWN * height * 0.5
	for i in range(1, 4):
		var t := float(i) / 3.0
		var tip := hoist + across * t + fold * (0.12 if i == 1 else -0.06 if i == 2 else 0.04) + half * t * 0.35
		var normal := (tip - prev).cross(half).normalized()
		_quad(prev, tip, tip + half, prev + half, normal, upper)
		_quad(prev + half, tip + half, tip + half * 2.0, prev + half * 2.0, normal, lower)
		prev = tip


## The underside of a box at y over its whole outline, facing down (an overhang's soffit; the part
## over the inner floor is its ceiling, never seen).
func _soffit(outer: PackedVector2Array, y: float, col: Color) -> void:
	var idx := Geometry2D.triangulate_polygon(outer)
	for i in range(0, idx.size() - 2, 3):
		var p0 := outer[idx[i]]
		var p1 := outer[idx[i + 1]]
		var p2 := outer[idx[i + 2]]
		_tri(Vector3(p0.x, y, p0.y), Vector3(p1.x, y, p1.y), Vector3(p2.x, y, p2.y), Vector3.DOWN, col,
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)


## Vertical mullions every `step` m round `poly` between y0 and y1, `proud` m out from it.
func _mullions(poly: PackedVector2Array, y0: float, y1: float, step: float, proud: float, col: Color) -> void:
	_mode = M_STONE
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var len := a.distance_to(b)
		if len < 1.0:
			continue
		var o := _out(poly, a, b)
		var d := (b - a) / len
		var n := maxi(1, roundi(len / step))
		for k in range(1, n):
			var c := a + d * len * k / n + o * proud
			var p0 := c - d * 0.07
			var p1 := c + d * 0.07
			_quad(Vector3(p0.x, y0, p0.y), Vector3(p1.x, y0, p1.y), Vector3(p1.x, y1, p1.y), Vector3(p0.x, y1, p0.y),
					Vector3(o.x, 0.0, o.y), col)


## A thin band round a ring, `proud` metres out of it, from y0 to y1 (walls only).
func _band(ring: PackedVector2Array, proud: float, y0: float, y1: float, col: Color, mode := M_STONE) -> void:
	var r := _largest(Geometry2D.offset_polygon(ring, proud, Geometry2D.JOIN_MITER))
	if r.size() >= 3:
		_prism(r, y0, y1, col, Color(0, 0, 0, 0), mode)


## A flat strip between two matched rings at y, facing up (or down).
func _strip(inner: PackedVector2Array, outer: PackedVector2Array, y: float, col: Color, down := false) -> void:
	var n := Vector3.DOWN if down else Vector3.UP
	for i in inner.size():
		var j := (i + 1) % inner.size()
		_quad(Vector3(inner[i].x, y, inner[i].y), Vector3(inner[j].x, y, inner[j].y), Vector3(outer[j].x, y, outer[j].y),
				Vector3(outer[i].x, y, outer[i].y), n, col)


func _centre(poly: PackedVector2Array) -> Vector2:
	var c := Vector2.ZERO
	for q in poly:
		c += q
	return c / maxf(poly.size(), 1)


func _area(poly: PackedVector2Array) -> float:
	var a := 0.0
	for i in poly.size():
		var p := poly[i]
		var q := poly[(i + 1) % poly.size()]
		a += p.x * q.y - q.x * p.y
	return a * 0.5


## The biggest of some polygons (an offset ring can break into pieces).
func _largest(polys: Array) -> PackedVector2Array:
	var best := PackedVector2Array()
	var size := 0.0
	for p: PackedVector2Array in polys:
		if absf(_area(p)) > size:
			size = absf(_area(p))
			best = p
	return best


# --- palette ---

## The 33 named colours of docs/design/facade-kit.md section 4: the most typical of the colours
## landmarks.gd already used for each role. A landmark takes a name the next time it is reworked.
const PAL_WHITE_STONE := Color("#ebe8df")  # white plaster, pale stone, columns, trim
const PAL_CREAM_STONE := Color("#e2d8c4")  # cream plaster and stone
const PAL_SANDSTONE := Color("#d9c3a0")  # sandstone, warm plaster
const PAL_OCHRE := Color("#d8b67a")  # ochre plaster, yellow brick
const PAL_GREY_STONE := Color("#a8a49c")  # grey stone and render
const PAL_PALE_CONCRETE := Color("#d4d0c6")  # copings, pale concrete, paving stone
const PAL_WARM_GRANITE := Color("#b9b2a2")  # plinths and bases
const PAL_GREY_GRANITE := Color("#8e8a82")  # granite, grey bases
const PAL_DARK_GRANITE := Color("#4a4744")  # dark plinths, polished stone
const PAL_RED_BRICK := Color("#a1503a")  # red brick
const PAL_DARK_BRICK := Color("#8a3a28")  # dark and burnt brick
const PAL_BROWN_RENDER := Color("#7a4a3d")  # brown render and piers
const PAL_ROOF_GREY := Color("#6d7470")  # zinc and sheet roofs
const PAL_ROOF_PALE := Color("#9a9c9c")  # lead, pale sheet, flat roofs
const PAL_ROOF_DARK := Color("#4d5256")  # slate, tar, dark zinc
const PAL_ROOF_TILE := Color("#a8503c")  # red tile
const PAL_ROOF_GRAVEL := Color("#b9b7b1")  # gravel and pale membrane
const PAL_PATINA_COPPER := Color("#6f9a8a")  # green copper
const PAL_NEW_COPPER := Color("#b26a3a")  # brown copper
const PAL_IRON := Color("#2a2c2f")  # wrought iron, dark frames
const PAL_DARK_STEEL := Color("#4a4e52")  # steel, dark metal
const PAL_ALUMINIUM := Color("#c3c7ca")  # aluminium, pale rails and frames
const PAL_BRONZE := Color("#4f4a40")  # bronze statues, doors
const PAL_GOLD := Color("#c9a24c")  # gilding
const PAL_GLASS_DARK := Color("#323a40")  # windows of old houses
const PAL_GLASS_NAVY := Color("#3e4d5a")  # office glass, dark
const PAL_GLASS_STEEL := Color("#5d717c")  # office glass, mid
const PAL_GLASS_PALE := Color("#8fa9b6")  # pale curtain wall
const PAL_GLASS_BLUE := Color("#4a74a6")  # blue glass
const PAL_DARK_DOOR := Color("#34393d")  # painted doors and gates
const PAL_OAK := Color("#5e432f")  # wooden doors
const PAL_TIMBER := Color("#a37a52")  # decks, planks, pale wood
const PAL_SIGNAL_RED := Color("#c8322e")  # red paint


# --- facade parts ---

## Window styles of `kit_window`: what surrounds the pane (docs/design/facade-kit.md section 3).
enum Win { PLAIN, SILL, SILL_HEAD, FRAMED, HOODED, PEDIMENT, ARCHED }
## Dormers of `kit_dormer`: a small hip, a pale gable (Krakowskie Przedmieście 41), a low metal hood (Senatorska 34).
enum Dormer { HIP, GABLE, SEGMENT }
## Balcony kinds of `kit_balcony`: iron rail and bars, solid stone balustrade, parapet wall.
enum Balcony { IRON, STONE, PARAPET, ROUND }
## What stands on a cornice (`kit_attic`): a plain parapet or a balustrade with piers.
enum Attic { WALL, BALUSTRADE }
## Column orders of `kit_column`, `kit_colonnade`, `kit_portico`.
enum Order { TUSCAN, CORINTHIAN, DORIC, FLUTED_CORINTHIAN, ARCADE, BELL_CORINTHIAN, ROUND }

## Where the current front's wall surface is in v (`kit_face`); every kit part stands on it.
var _face := 0.0


## Starts a front: u runs from `from` to `to` (plan, metres), v points out to the left of that
## direction, `_face` back to 0. Returns the front's width.
func kit_front(from: Vector2, to: Vector2) -> float:
	_o = from
	_a = (to - from).normalized()
	_b = Vector2(-_a.y, _a.x)
	_face = 0.0
	_flat = 0.0
	_flat_warm = false
	_flat_dark = 0.0
	_front_w = from.distance_to(to)
	return _front_w


## `kit_front` along the edge a-b, turned so that v points the way `out` does (a plan direction
## out of the building): for walking a mapped outline whose winding is not known. Returns the
## front's width; u then runs from whichever end puts `out` on the left.
func kit_front_out(a: Vector2, b: Vector2, out: Vector2) -> float:
	var dir := (b - a).normalized()
	if Vector2(-dir.y, dir.x).dot(out) < 0.0:
		return kit_front(b, a)
	return kit_front(a, b)


## A copy of `ring` wound counter-clockwise, as `_prism`, `_cap` and the ring parts expect it.
func kit_ccw(ring: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array(ring)
	if Geometry2D.is_polygon_clockwise(out):
		out.reverse()
	return out


## Says where the wall's surface is in v (metres out of the frame's line); parts stand on it.
func kit_face(v: float) -> void:
	_face = v


## A box between two u, two v (local metres) and two heights (absolute).
func _kbox(u0: float, u1: float, v0: float, v1: float, y0: float, y1: float, col: Color,
		mode := M_STONE) -> void:
	_lbox((u0 + u1) * 0.5, (v0 + v1) * 0.5, (u1 - u0) * 0.5, (v1 - v0) * 0.5, y0, y1, col, mode)


## A ring `d` metres out of `ring` (mitred corners), vertex for vertex, so a strip can join them.
func _ring_out(ring: PackedVector2Array, d: float) -> PackedVector2Array:
	var n := ring.size()
	var out := PackedVector2Array()
	for i in n:
		var p := ring[i]
		var n1 := _out(ring, ring[(i + n - 1) % n], p)
		var n2 := _out(ring, p, ring[(i + 1) % n])
		out.append(p + (n1 + n2) * (d / maxf(1.0 + n1.dot(n2), 0.2)))
	return out


## A slab round `ring` from y0 to y1, `proud` metres out of it: its outer walls and a top strip
## from the ring to the outer edge (the inside is the building's own).
func _ring_slab(ring: PackedVector2Array, y0: float, y1: float, proud: float, col: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var outer := _ring_out(ring, proud)
	_prism(outer, y0, y1, col, Color(0, 0, 0, 0), M_STONE)
	_strip(ring, outer, y1, col.darkened(0.1))
	_mode = keep


## The wall slab of a front from u0 to u1, y0 to y1 (absolute), its front on the face.
## Use a zero thickness when adjacent geometry already supplies the sides and the top.
func kit_wall(u0: float, u1: float, y0: float, y1: float, col: Color, thickness := 0.4) -> void:
	if thickness <= 0.0:
		_wall(_w(u0, _face), _w(u1, _face), y0, y1, _b, col)
	else:
		_kbox(u0, u1, _face - thickness, _face, y0, y1, col)


## A single wall face that closes a raked eave or height step. Heights at each end are absolute.
func kit_wall_profile(u0: float, u1: float, low: Vector2, high: Vector2, col: Color) -> void:
	var a := _w(u0, _face)
	var b := _w(u1, _face)
	var al := Vector3(a.x, low.x, a.y)
	var ah := Vector3(a.x, high.x, a.y)
	var bl := Vector3(b.x, low.y, b.y)
	var bh := Vector3(b.x, high.y, b.y)
	var n := Vector3(_b.x, 0.0, _b.y)
	var ua := Vector2(u0, low.x - _g)
	var ub := Vector2(u1, low.y - _g)
	var uc := Vector2(u1, high.y - _g)
	var ud := Vector2(u0, high.x - _g)
	var top := maxf(high.x, high.y) - _g
	var keep := _mode
	_mode = M_STONE
	if high.y - low.y > 0.001:
		_tri(al, bl, bh, n, col, ua, ub, uc, top)
	if high.x - low.x > 0.001:
		_tri(al, bh, ah, n, col, ua, uc, ud, top)
	_mode = keep


## Rustication: a groove line (3 cm proud, 9 cm tall, in `col` darkened) every `step` metres of
## height between y0 and y1 (absolute), from u0 to u1. Use a flat joint on far-reaching plinths
## where the end faces of the groove strips would add triangles without changing the read.
func kit_bands(u0: float, u1: float, y0: float, y1: float, step: float, col: Color, flat := false) -> void:
	if step < 0.2:
		return
	var line := col.darkened(0.14)
	var y := y0 + step
	while y + 0.09 < y1:
		if flat:
			_kquad(u0, u1, y, y + 0.082, _face + 0.035, line)
		else:
			_kbox(u0, u1, _face - 0.03, _face + 0.03, y, y + 0.09, line)
		y += step


## A string course or sill band from u0 to u1: a box `proud` metres out of the face, `h` tall,
## its foot at y (absolute). `flash` (alpha > 0) lays a dark metal flashing 7 cm thick on its top,
## a little proud of its front and ends (the sheet-metal cornice tops of a renovated plaster front,
## Sobór św. Marii Magdaleny): 10 triangles more.
func kit_ledge(u0: float, u1: float, y: float, h: float, col: Color, proud := 0.08, flash := Color(0, 0, 0, 0)) -> void:
	_kbox(u0, u1, _face - 0.04, _face + proud, y, y + h, col)
	if flash.a > 0.0:
		_kbox(u0 - 0.03, u1 + 0.03, _face - 0.04, _face + proud + 0.05, y + h, y + h + 0.07, flash)


## The main cornice from u0 to u1: a frieze band 0.14 m proud and 0.4 m tall under y (absolute),
## and the slab `proud` out of the face and `h` tall on it, running 0.5 m past each end.
func kit_cornice(u0: float, u1: float, y: float, col: Color, h := 0.5, proud := 1.0) -> void:
	_kbox(u0, u1, _face - 0.14, _face + 0.14, y - 0.4, y, col)
	_kbox(u0 - 0.5, u1 + 0.5, _face - 0.17, _face + proud, y, y + h, col)


## `kit_ledge` round a whole plan ring (a free-standing block), foot at y (absolute).
func kit_ledge_ring(ring: PackedVector2Array, y: float, h: float, col: Color, proud := 0.08) -> void:
	_ring_slab(ring, y, y + h, proud, col)


## A solid parapet set inside a roof edge, with an inner face and a mitred coping.
func kit_parapet_ring(ring: PackedVector2Array, y: float, h: float, w: float, stone: Color, coping: Color) -> void:
	var inner := _ring_out(ring, -w)
	var keep := _mode
	_mode = M_STONE
	for i in ring.size():
		var j := (i + 1) % ring.size()
		_wall(ring[i], ring[j], y, y + h, _out(ring, ring[i], ring[j]), stone)
		_wall(inner[i], inner[j], y, y + h, -_out(inner, inner[i], inner[j]), stone)
	_strip(inner, ring, y + h, coping)
	_mode = keep


## `kit_cornice` round a whole plan ring: a frieze ring 0.14 m proud under y, the slab ring
## `proud` out and `h` tall on it. The ring's inside is left to the building's own roof.
func kit_cornice_ring(ring: PackedVector2Array, y: float, col: Color, h := 0.5, proud := 1.0) -> void:
	_prism(_ring_out(ring, 0.14), y - 0.4, y, col, Color(0, 0, 0, 0), M_STONE)
	_ring_slab(ring, y, y + h, proud, col)


## What stands on the cornice from u0 to u1, foot at y (absolute), `h` tall: `WALL` a plain
## parapet with a coping; `BALUSTRADE` a plinth, a shaded baluster field, a rail and a pier
## about every 3 m (two at the ends).
func kit_attic(u0: float, u1: float, y: float, col: Color, h := 1.0, kind := Attic.BALUSTRADE) -> void:
	var vc := _face - 0.02
	if kind == Attic.WALL:
		_kbox(u0, u1, vc - 0.14, vc + 0.14, y, y + h - 0.2, col)
		_kbox(u0, u1, vc - 0.18, vc + 0.18, y + h - 0.2, y + h, col.lightened(0.05))
		return
	_kbox(u0, u1, vc - 0.18, vc + 0.18, y, y + 0.2, col)
	_kbox(u0, u1, vc - 0.1, vc + 0.1, y + 0.2, y + h - 0.2, col.darkened(0.12))
	_kbox(u0, u1, vc - 0.16, vc + 0.16, y + h - 0.2, y + h, col)
	var n := maxi(1, roundi((u1 - u0) / 3.0))
	for k in n + 1:
		var c := u0 + 0.2 + (u1 - u0 - 0.4) * float(k) / float(n)
		_kbox(c - 0.2, c + 0.2, vc - 0.2, vc + 0.2, y, y + h + 0.1, col)


## A flat pilaster at u, from y0 to y1 (absolute), `w` wide and `proud` out of the face, with a
## base and a capital block each a little wider and prouder.
func kit_pilaster(u: float, y0: float, y1: float, col: Color, w := 0.6, proud := 0.12) -> void:
	var hw := w * 0.5
	_kbox(u - hw, u + hw, _face - 0.04, _face + proud, y0, y1 - 0.3, col)
	_kbox(u - hw - 0.06, u + hw + 0.06, _face - 0.04, _face + proud + 0.04, y0, y0 + 0.3, col)
	_kbox(u - hw - 0.06, u + hw + 0.06, _face - 0.04, _face + proud + 0.04, y1 - 0.3, y1, col.lightened(0.05))


## Plain square gallery piers. The wall between them is the back of the slots, with room for
## recessed casements or lobby glazing. `axes` are the pier centres along the current front.
func kit_pier_slots(axes: Array, y0: float, y1: float, width: float, depth: float, stone: Color,
		capped := true) -> void:
	var keep := _mode
	_mode = M_STONE
	for u: float in axes:
		var lo := u - width * 0.5
		var hi := u + width * 0.5
		var proud := _face + depth
		_kquad(lo, hi, y0, y1, proud, stone)
		_wall(_w(lo, _face - 0.04), _w(lo, proud), y0, y1, -_a, stone)
		_wall(_w(hi, _face - 0.04), _w(hi, proud), y0, y1, _a, stone)
		if capped:
			var top := _rect(u, (_face + proud) * 0.5, width * 0.5, depth * 0.5)
			_quad(Vector3(top[0].x, y1, top[0].y), Vector3(top[1].x, y1, top[1].y),
					Vector3(top[2].x, y1, top[2].y), Vector3(top[3].x, y1, top[3].y), Vector3.UP, stone)
	_mode = keep


## Every flight `kit_stair_flight` built since the kit was made (its record, see there): the checks read
## them (game/tools/check_mesh_quality.gd `_judge_flights`, check_site_ground.gd).
var kit_flights: Array[Dictionary] = []

## Sides of a `kit_stair_flight`: none (a wall of the building stands there), a closed stone side
## down to the ground, or a solid parapet wall outside the treads.
enum StairSide { NONE, CLOSED, PARAPET }


## A straight stone flight (Kino Muranów, 2026-12-20: its boxes stacked 0.41 m risers from the
## ground and its rails floated off the treads). In plan from `foot` (the middle of the first
## riser's line) up to `top` (the middle of the flight's top end), `width` across, from y0 (the
## ground at the foot) to y1 (the landing at the top) in `risers` equal risers: riser k stands at
## k goings from the foot, tread k on it, the last tread is the top landing's first strip (so a
## ground that ramps from foot to top under it stays under every tread). Each tread is one quad at
## its level and each riser one quad (no boxes down to the ground). `left` and `right` (seen
## going up) say what closes each side (StairSide): a PARAPET is a solid wall `cheek_w` thick
## outside the treads, its top `parapet_h` over the nosing line and level along the landing
## strip, its foot at `base` (the ground's lowest point beside it less 0.3, by default y0 - 0.3);
## CLOSED a stone face from `base` up to each tread. `rails` (1 left, 2 right, 4 the middle)
## adds steel tube rails `rail_h` over the nosing line on posts at most 1.5 m apart, each post
## standing on a tread. `channel` > 0 lays a pram ramp's concrete channel that far left of the
## middle (OSM `rp`). `land` is the height the landing beyond the top has (the checks compare).
## Returns the flight's record (also kept in `kit_flights`): foot, top, dir, width, y0, y1, land,
## rise, going, risers, treads [[d0, d1, y]], parapets [[d, top]] and rails [[d, y]] at every
## nosing, posts [[d, foot_y]], and `plan` (its footprint with the parapets) for colliders.
func kit_stair_flight(foot: Vector2, top: Vector2, y0: float, y1: float, width: float, risers: int,
		stone: Color, left := StairSide.NONE, right := StairSide.NONE, parapet_h := 0.95,
		parapet_col := Color(0, 0, 0, 0), base := NAN, rails := 0, rail_h := 0.9, cheek_w := 0.35,
		channel := 0.0, land := NAN) -> Dictionary:
	var length := foot.distance_to(top)
	var n := maxi(1, risers)
	var dir := (top - foot) / maxf(length, 0.001)
	var lft := Vector2(-dir.y, dir.x)
	var hw := width * 0.5
	var rise := (y1 - y0) / float(n)
	var going := length / float(n)
	var low := y0 - 0.3 if is_nan(base) else base
	var wall := parapet_col if parapet_col.a > 0.0 else stone.darkened(0.06)
	var riser_col := stone.darkened(0.2)
	var keep := _mode
	_mode = M_STONE
	var rec := {"foot": foot, "top": top, "dir": dir, "width": width, "y0": y0, "y1": y1,
			"land": y1 if is_nan(land) else land, "rise": rise, "going": going, "risers": n,
			"treads": [], "parapets": [], "rails": [], "posts": []}
	var p3 := func(d: float, s: float, y: float) -> Vector3:
		var q := foot + dir * d + lft * s
		return Vector3(q.x, y, q.y)
	var up3 := Vector3(dir.x, 0.0, dir.y)
	var l3 := Vector3(lft.x, 0.0, lft.y)
	for k in n:
		var d0 := going * k
		var d1 := going * (k + 1)
		var y := y0 + rise * (k + 1)
		var yb := y0 + rise * k
		# The riser (facing down the flight) and the tread on it.
		_quad(p3.call(d0, -hw, yb), p3.call(d0, hw, yb), p3.call(d0, hw, y), p3.call(d0, -hw, y), -up3, riser_col)
		_quad(p3.call(d0, -hw, y), p3.call(d0, hw, y), p3.call(d1, hw, y), p3.call(d1, -hw, y), Vector3.UP,
				stone if k % 2 == 0 else stone.darkened(0.03))
		(rec["treads"] as Array).append([d0, d1, y])
		# A closed side: the stone face from the ground up to this tread.
		for sd: int in [0, 1]:
			var side: int = left if sd == 0 else right
			if side != StairSide.CLOSED:
				continue
			var s := hw if sd == 0 else -hw
			_quad(p3.call(d0, s, low), p3.call(d1, s, low), p3.call(d1, s, y), p3.call(d0, s, y), l3 * (1.0 if sd == 0 else -1.0), wall)
	# The nosing line: rise over going from the first nosing (d 0, y0 + rise) to the landing strip.
	var d_land := going * (n - 1)
	var nose := func(d: float) -> float:
		return y1 if d >= d_land else y0 + rise + (y1 - y0 - rise) * d / maxf(d_land, 0.001)
	for k in n:
		(rec["parapets"] as Array).append([going * k, nose.call(going * k)])
	# Solid parapets: outer and inner faces, the sloped and the level coping, both ends.
	for sd: int in [0, 1]:
		var side: int = left if sd == 0 else right
		if side != StairSide.PARAPET:
			continue
		var sg := 1.0 if sd == 0 else -1.0
		var si := hw * sg
		var so := (hw + cheek_w) * sg
		var t0: float = nose.call(0.0) + parapet_h
		var t1 := y1 + parapet_h
		for face: Array in [[so, l3 * sg], [si, -l3 * sg]]:
			var fs: float = face[0]
			var fn: Vector3 = face[1]
			_tri(p3.call(0.0, fs, low), p3.call(length, fs, low), p3.call(d_land, fs, t1), fn, wall,
					Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
			_tri(p3.call(0.0, fs, low), p3.call(d_land, fs, t1), p3.call(0.0, fs, t0), fn, wall,
					Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
			_tri(p3.call(d_land, fs, t1), p3.call(length, fs, low), p3.call(length, fs, t1), fn, wall,
					Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		var cop := wall.lightened(0.08)
		var slope_n := Vector3(-dir.x * (t1 - t0), maxf(d_land, 0.001), -dir.y * (t1 - t0)).normalized()
		_quad(p3.call(0.0, si, t0), p3.call(0.0, so, t0), p3.call(d_land, so, t1), p3.call(d_land, si, t1), slope_n, cop)
		_quad(p3.call(d_land, si, t1), p3.call(d_land, so, t1), p3.call(length, so, t1), p3.call(length, si, t1), Vector3.UP, cop)
		_quad(p3.call(0.0, si, low), p3.call(0.0, so, low), p3.call(0.0, so, t0), p3.call(0.0, si, t0), -up3, wall)
		_quad(p3.call(length, si, low), p3.call(length, so, low), p3.call(length, so, t1), p3.call(length, si, t1), up3, wall)
		for k in n:
			(rec["parapets"] as Array)[k] = [going * k, nose.call(going * k) + parapet_h]
	if left != StairSide.PARAPET and right != StairSide.PARAPET:
		rec["parapets"] = []
	# Tube rails on posts that stand on the treads (at most 1.5 m apart along the pitch).
	for bit: int in [1, 2, 4]:
		if (rails & bit) == 0:
			continue
		var s := (hw - 0.15) if bit == 1 else (-(hw - 0.15) if bit == 2 else 0.0)
		var posts := maxi(2, ceili(length / 1.5) + 1)
		var prev := Vector3.ZERO
		for i in posts:
			var d := lerpf(going * 0.5, length - going * 0.5, float(i) / float(posts - 1))
			var k := clampi(floori(d / going), 0, n - 1)
			var ty := y0 + rise * (k + 1)
			var ry: float = nose.call(d) + rail_h
			_beam(p3.call(d, s, ty), p3.call(d, s, ry + 0.03), 0.05, PAL_IRON, false)
			var at: Vector3 = p3.call(d, s, ry)
			if i > 0:
				_beam(prev, at, 0.05, PAL_IRON, false)
			prev = at
			(rec["posts"] as Array).append([d, ty])
			(rec["rails"] as Array).append([d, ry])
	# A pram ramp's channel: a concrete strip from the foot to the landing on the nosing line.
	if channel > 0.0:
		var c0 := channel - 0.12
		var c1 := channel + 0.12
		var cn := Vector3(-dir.x * (y1 - y0), length, -dir.y * (y1 - y0)).normalized()
		_quad(p3.call(-0.05, c0, y0 + 0.02), p3.call(-0.05, c1, y0 + 0.02), p3.call(d_land, c1, y1 + 0.02),
				p3.call(d_land, c0, y1 + 0.02), cn, stone.darkened(0.12))
	_mode = keep
	var plan := PackedVector2Array([foot - lft * hw, top - lft * hw, top + lft * hw, foot + lft * hw])
	if right == StairSide.PARAPET:
		plan[0] = foot - lft * (hw + cheek_w)
		plan[1] = top - lft * (hw + cheek_w)
	if left == StairSide.PARAPET:
		plan[2] = top + lft * (hw + cheek_w)
		plan[3] = foot + lft * (hw + cheek_w)
	rec["plan"] = plan
	kit_flights.append(rec)
	return rec


## A ribbed glass rooflight over a straight or bent ridge in world plan. The eaves follow the
## path at `y`, with mitred bends and glazed hips at the two ends. Returns meet on the ridge.
func kit_rooflight(path: PackedVector2Array, y: float, half_width: float, rise: float,
		rib_pitch: float, glass: Color, metal: Color) -> void:
	var last := path.size() - 1
	var edges: Array[Vector2] = []
	var ridges: Array[Vector3] = []
	for i in path.size():
		var before := (path[i] - path[maxi(i - 1, 0)]).normalized() if i > 0 else (path[1] - path[0]).normalized()
		var after := (path[mini(i + 1, last)] - path[i]).normalized() if i < last else before
		var miter := (before + after).orthogonal() * (half_width / maxf(1.0 + before.dot(after), 0.25))
		edges.append(miter)
		var crest := path[i]
		if i == 0:
			crest += after * minf(half_width, path[0].distance_to(path[1]) * 0.45)
		elif i == last:
			crest -= before * minf(half_width, path[last].distance_to(path[last - 1]) * 0.45)
		ridges.append(Vector3(crest.x, y + rise, crest.y))
	var keep := _mode
	for i in last:
		var r0 := ridges[i]
		var r1 := ridges[i + 1]
		for side: float in [-1.0, 1.0]:
			var p0 := path[i] + edges[i] * side
			var p1 := path[i + 1] + edges[i + 1] * side
			var e0 := Vector3(p0.x, y, p0.y)
			var e1 := Vector3(p1.x, y, p1.y)
			var n := (r0 - e0).cross(e1 - e0).normalized()
			if n.y < 0.0:
				n = -n
			_mode = M_GLASS_ROOF + 0.75
			_quad(e0, e1, r1, r0, n, glass)
			var count := maxi(1, roundi(e0.distance_to(e1) / rib_pitch))
			var along := (e1 - e0).normalized() * 0.048
			var lift := n * 0.038
			_mode = M_STONE
			for j in range(1, count):
				var fraction := float(j) / count
				var low := e0.lerp(e1, fraction) + lift
				var high := r0.lerp(r1, fraction) + lift
				_quad(low - along, low + along, high + along, high - along, n, metal)
			_beam(e0, e1, 0.14, metal, false)
		_beam(r0, r1, 0.14, metal, false)
	for i: int in [0, last]:
		var a := path[i] - edges[i]
		var b := path[i] + edges[i]
		var p0 := Vector3(a.x, y, a.y)
		var p1 := Vector3(b.x, y, b.y)
		var crest := ridges[i]
		var n := (p1 - p0).cross(crest - p0).normalized()
		if n.y < 0.0:
			n = -n
		_mode = M_GLASS_ROOF + 0.75
		var uv := Vector2(-1.0, -1.0)
		_tri(p0, p1, crest, n, glass, uv, uv, uv, -1.0)
		_beam(p0, p1, 0.14, metal, false)
		_beam(p0, crest, 0.14, metal, false)
		_beam(p1, crest, 0.14, metal, false)
	_mode = keep


## A shallow barrel of glass over a rectangular terrace conservatory. `plan` is local,
## with the ridge along u. The existing gallery glass mode supplies the daylight hue.
func kit_glazed_barrel(plan: Rect2, spring: float, rise: float, glass: Color, frame: Color) -> void:
	var keep := _mode
	const SEGS := 6
	var ribs := maxi(2, roundi(plan.size.x / 1.15))
	var mid := plan.get_center().y
	var half_width := plan.size.y * 0.5
	for i in SEGS:
		var a0 := PI * float(i) / SEGS
		var a1 := PI * float(i + 1) / SEGS
		var v0 := mid + half_width * cos(a0)
		var v1 := mid + half_width * cos(a1)
		var h0 := spring + rise * sin(a0)
		var h1 := spring + rise * sin(a1)
		var side := _b * (h1 - h0)
		var normal := Vector3(side.x, v0 - v1, side.y).normalized()
		var a := _w(plan.position.x, v0)
		var b := _w(plan.end.x, v0)
		var c := _w(plan.end.x, v1)
		var d := _w(plan.position.x, v1)
		_mode = M_GLASS_ROOF + 0.75
		_quad(Vector3(a.x, h0, a.y), Vector3(b.x, h0, b.y),
				Vector3(c.x, h1, c.y), Vector3(d.x, h1, d.y), normal, glass)
		for end: float in [plan.position.x, plan.end.x]:
			var middle := _w(end, mid)
			var p0 := _w(end, v0)
			var p1 := _w(end, v1)
			var along := _a if end == plan.end.x else -_a
			_tri(Vector3(middle.x, spring, middle.y), Vector3(p0.x, h0, p0.y), Vector3(p1.x, h1, p1.y),
					Vector3(along.x, 0.0, along.y), glass, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)
		_mode = M_STONE
		for j in ribs + 1:
			var u := lerpf(plan.position.x, plan.end.x, float(j) / ribs)
			var p0 := _w(u - 0.055, v0)
			var p1 := _w(u + 0.055, v0)
			var p2 := _w(u + 0.055, v1)
			var p3 := _w(u - 0.055, v1)
			_quad(Vector3(p0.x, h0 + 0.1, p0.y), Vector3(p1.x, h0 + 0.1, p1.y),
					Vector3(p2.x, h1 + 0.1, p2.y), Vector3(p3.x, h1 + 0.1, p3.y), normal, frame)
	_mode = keep


## A rectangular open roof or terrace frame. Four square posts carry a continuous header
## and `rafters` crossbars. The caller supplies the supporting roof or deck.
func kit_pergola(plan: Rect2, y: float, height: float, colour: Color, rafters := 0) -> void:
	const WIDTH := 0.22
	var x0 := plan.position.x
	var x1 := plan.end.x
	var v0 := plan.position.y
	var v1 := plan.end.y
	var head := y + height - WIDTH
	for u: float in [x0, x1 - WIDTH]:
		for v: float in [v0, v1 - WIDTH]:
			_kbox(u, u + WIDTH, v, v + WIDTH, y, head + 0.06, colour)
	for v: float in [v0, v1 - WIDTH]:
		_kbox(x0 - 0.035, x1 + 0.035, v - 0.035, v + WIDTH + 0.035, head, head + WIDTH, colour)
	for i in rafters + 2:
		var u := lerpf(x0, x1 - WIDTH, float(i) / float(rafters + 1))
		_kbox(u, u + WIDTH, v0 + WIDTH + 0.035, v1 - WIDTH - 0.035, head, head + WIDTH, colour)


## Round pier or wall lamp: a dark octagonal backing and a warm face 9 cm off the wall.
func kit_round_sconce(u: float, y: float, radius: float, metal: Color, bulb: Color) -> void:
	for i in 8:
		var a := Vector2.from_angle(TAU * float(i) / 8.0) * radius
		var b := Vector2.from_angle(TAU * float(i + 1) / 8.0) * radius
		_ktri(u, y, u + a.x, y + a.y, u + b.x, y + b.y, _face + 0.04, metal, M_STONE)
		_ktri(u, y, u + a.x * 0.77, y + a.y * 0.77, u + b.x * 0.77, y + b.y * 0.77,
				_face + 0.09, bulb, M_LAMP)


## A free column at u, v (local metres), from y0 to y1 (absolute), shaft radius `r`: `TUSCAN` a
## square plinth, an 8-sided shaft and a square capital; `CORINTHIAN` a 6-sided shaft with a
## flared capital under a square abacus; `DORIC` no base, an 8-sided fluted shaft tapering to 0.82 r
## (its faces alternate light and shade, so the flutes read from the camera), a flared echinus and a
## square abacus (the railway directorate's portico on Targowa, 2026-12-19).
## FLUTED_CORINTHIAN has a square plinth, a shaded shaft and a pleated capital.
## ARCADE is a tapered shaft between a step and a slab. BELL_CORINTHIAN has shaded facets and a
## bell capital that can take a contrasting stone colour (`capital`). ROUND is an eight-sided
## shaft without a base or capital, between the pavement and a soffit.
func kit_column(u: float, v: float, y0: float, y1: float, col: Color, r := 0.4, order := Order.TUSCAN,
		capital := Color.TRANSPARENT) -> void:
	if order == Order.ARCADE or order == Order.BELL_CORINTHIAN:
		var old_mode := _mode
		_mode = M_STONE
		if order == Order.ARCADE:
			var centre := _w(u, v)
			_frustum(_circle(centre, r, 6), y0, _circle(centre, r * 0.86, 6), y1, col)
		else:
			_kit_bell_corinthian(u, v, y0, y1, col, r, capital)
		_mode = old_mode
		return
	if order == Order.ROUND:
		_prism(_circle(_w(u, v), r, 8), y0, y1, col, Color.TRANSPARENT, M_STONE)
		return
	if order == Order.TUSCAN:
		_column(u, v, r, y0, y1, col)
		return
	if order == Order.DORIC:
		_doric_shaft(u, v, y0, y1, col, r)
		return
	var keep := _mode
	_mode = M_STONE
	var h := y1 - y0
	var base := minf(0.45, h * 0.05)
	var cap := minf(0.9, h * 0.12)
	var c := _w(u, v)
	_prism(_rect(u, v, r * 1.35, r * 1.35), y0, y0 + base, col.darkened(0.04), col.darkened(0.08), M_STONE, M_STONE)
	if order == Order.FLUTED_CORINTHIAN:
		# Twelve alternating flutes continue up into the pleated bell under the abacus.
		var shaft := _circle(c, r, 24)
		var rim := _circle(c, r * 1.48, 24)
		for i in shaft.size():
			var a := shaft[i]
			var b := shaft[(i + 1) % shaft.size()]
			_wall(a, b, y0 + base, y1 - cap, _out(shaft, a, b), col if i % 2 == 0 else col.darkened(0.16))
			if i % 2 == 1:
				rim[i] = c.lerp(rim[i], 0.74)
		_frustum(shaft, y1 - cap, rim, y1 - cap * 0.22, col)
		var abacus := _rect(u, v, r * 1.55, r * 1.55)
		_soffit(abacus, y1 - cap * 0.22, col.darkened(0.12))
		_prism(abacus, y1 - cap * 0.22, y1, col, col.darkened(0.06))
		_mode = keep
		return
	_prism(_circle(c, r, 6), y0 + base, y1 - cap, col, Color.TRANSPARENT, M_STONE)
	_frustum(_circle(c, r, 6), y1 - cap, _circle(c, r * 1.5, 6), y1 - cap * 0.3, col.lightened(0.03))
	_lbox(u, v, r * 1.55, r * 1.55, y1 - cap * 0.3, y1, col.lightened(0.05))
	_mode = keep


## Shaded facets and a bell capital flush to the entablature. A contrasting capital
## gets two more facets on both the shaft and the bell.
func _kit_bell_corinthian(u: float, v: float, y0: float, y1: float, col: Color, r: float, capital: Color) -> void:
	var centre := _w(u, v)
	var facets := 8 if capital.a > 0.0 else 6
	var foot := _circle(centre, r, facets)
	var neck := _circle(centre, r * 0.9, facets)
	var stop := y1 - minf(0.87, (y1 - y0) * 0.14)
	for i in facets:
		var j := (i + 1) % facets
		var outward := ((foot[i] + foot[j]) * 0.5 - centre).normalized()
		_quad(Vector3(foot[i].x, y0, foot[i].y), Vector3(foot[j].x, y0, foot[j].y),
				Vector3(neck[j].x, stop, neck[j].y), Vector3(neck[i].x, stop, neck[i].y),
				Vector3(outward.x, 0.0, outward.y), col.darkened(0.12 if i % 2 else 0.0),
				Vector2(0, y0 - _g), Vector2(r, y0 - _g), Vector2(r, stop - _g),
				Vector2(0, stop - _g), y1 - _g)
	var bell := 6 if capital.a > 0.0 else 4
	_frustum(_circle(centre, r * 0.98, bell), stop - 0.05, _circle(centre, r * 1.38, bell), y1,
			capital if capital.a > 0.0 else col.lightened(0.03))


## The Doric column of `kit_column`: a round 16-sided shaft whose faces alternate light and shade
## (eight flutes that read from the driving camera), an 8-sided echinus flaring to 1.22 r and a
## square abacus 1.3 diameters wide. 58 triangles.
func _doric_shaft(u: float, v: float, y0: float, y1: float, col: Color, r: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var cap := minf(0.8, (y1 - y0) * 0.1)
	var top := y1 - cap
	var c := _w(u, v)
	var foot := _circle(c, r, 16)
	var neck := _circle(c, r * 0.82, 16)
	var shade := col.darkened(0.11)
	for i in 16:
		var a0 := foot[i]
		var b0 := foot[(i + 1) % 16]
		var a1 := neck[i]
		var b1 := neck[(i + 1) % 16]
		var p0 := Vector3(a0.x, y0, a0.y)
		var p1 := Vector3(b0.x, y0, b0.y)
		var p2 := Vector3(b1.x, top, b1.y)
		var p3 := Vector3(a1.x, top, a1.y)
		var mid := (a0 + b0) * 0.5 - c
		var nrm := Vector3(mid.x, 0.0, mid.y).normalized()
		var l := a0.distance_to(b0)
		_quad(p0, p1, p2, p3, nrm, col if i % 2 == 0 else shade, Vector2(0, y0 - _g), Vector2(l, y0 - _g),
				Vector2(l, top - _g), Vector2(0, top - _g), top - _g)
	_frustum(_circle(c, r * 0.82, 8), top, _circle(c, r * 1.22, 8), y1 - cap * 0.4, col.lightened(0.03))
	_lbox(u, v, r * 1.3, r * 1.3, y1 - cap * 0.4, y1, col.lightened(0.05))
	_mode = keep


## `n` columns evenly from u0 to u1 (the first on u0, the last on u1), `v` out of the frame's
## line, from y0 to y1 (absolute), shaft radius `r`. Returns their u.
func kit_colonnade(u0: float, u1: float, n: int, v: float, y0: float, y1: float, col: Color, r := 0.4,
		order := Order.TUSCAN) -> Array[float]:
	var out: Array[float] = []
	for k in n:
		var u := (u0 + u1) * 0.5 if n == 1 else u0 + (u1 - u0) * float(k) / float(n - 1)
		kit_column(u, v, y0, y1, col, r, order)
		out.append(u)
	return out


## A giant order across a front: n flat pilasters 2 * `r` wide, or with `free` round Corinthian
## columns of radius `r`, evenly from u0 to u1 and `proud` out of the face, from y0 to y1, under one
## stone band 0.35 m high that runs a little past the outer ones.
func kit_order(u0: float, u1: float, n: int, y0: float, y1: float, col: Color, r := 0.32, proud := 0.18,
		free := false) -> void:
	var edge := r * (1.55 if free else 1.2)
	if free:
		kit_colonnade(u0, u1, n, _face + proud, y0, y1, col, r, Order.CORINTHIAN)
	else:
		for k in n:
			kit_pilaster(lerpf(u0, u1, float(k) / maxi(1, n - 1)), y0, y1, col, r * 2.0, proud)
	kit_ledge(u0 - edge, u1 + edge, y1, 0.35, col, proud + (edge if free else 0.16))


## A small round window (an oculus) centred at (u, y): the glass of radius `r` in a rim 0.10 m wider, the
## rim `proud` out of the face and the glass 3 cm in front of it; twelve sides, dark at night.
func kit_oculus(u: float, y: float, r: float, trim: Color, proud := 0.06, glass := PAL_GLASS_DARK) -> void:
	for layer: Array in [[r + 0.10, _face + proud, trim], [r, _face + proud + 0.03, glass]]:
		for i in 12:
			var a := Vector2.from_angle(TAU * i / 12.0) * float(layer[0])
			var b := Vector2.from_angle(TAU * (i + 1) / 12.0) * float(layer[0])
			_ktri(u, y, u + a.x, y + a.y, u + b.x, y + b.y, layer[1], layer[2])


## One window at u: sill at y (absolute), the pane `h` tall and 2 * `hw` wide in `glass` (lit by
## chance at night), `style` (`Win`) the surround in `trim`. Proportions are the kit's:
## pane 5 cm proud; sill hw + 0.28 half wide, 0.30 deep, 0.16 tall under the pane; head hw + 0.20
## half wide, 0.17 tall just over it; jambs 0.2 square at hw + 0.08; a hood hw + 0.28 half
## wide to 0.30 over the pane; a two-step pediment on the head; an arched head of glass and trim.
func kit_window(u: float, y: float, h: float, style: Win, trim: Color, glass := PAL_GLASS_DARK, hw := 0.7,
		sash := Color(0, 0, 0, 0)) -> void:
	var f := _face
	var top := y + h
	_lbox(u, f + 0.02, hw, 0.03, y, top, glass, _lit(u, y))
	if sash.a > 0.0:
		# the sash cross: a mullion and a transom two thirds up, flat on the pane
		var keep := _mode
		_mode = M_STONE
		_wall(_w(u - 0.035, f + 0.06), _w(u + 0.035, f + 0.06), y, top, _b, sash)
		var ty := y + h * 0.66
		_wall(_w(u - hw, f + 0.06), _w(u + hw, f + 0.06), ty - 0.035, ty + 0.035, _b, sash)
		_mode = keep
	if style == Win.PLAIN:
		return
	if style == Win.FRAMED or style == Win.HOODED:
		for s: float in [-1.0, 1.0]:
			_lbox(u + s * (hw + 0.08), f + 0.02, 0.1, 0.1, y - 0.1, top + 0.1, trim)
	_lbox(u, f + 0.0575, hw + 0.28, 0.15, y - 0.20, y - 0.06, trim)  # the sill
	if style == Win.SILL:
		return
	if style == Win.HOODED:
		_lbox(u, f + 0.08, hw + 0.28, 0.18, top + 0.05, top + 0.30, trim)
		return
	_lbox(u, f + 0.0675, hw + 0.20, 0.1125, top + 0.05, top + 0.22, trim)  # the head
	if style == Win.PEDIMENT:
		_lbox(u, f + 0.08, hw + 0.12, 0.12, top + 0.22, top + 0.34, trim)
		_lbox(u, f + 0.08, hw - 0.23, 0.12, top + 0.34, top + 0.50, trim)
	elif style == Win.ARCHED:
		_lbox(u, f + 0.02, hw * 0.67, 0.03, top, top + 0.30, glass)
		_lbox(u, f + 0.08, hw * 0.86, 0.12, top + 0.24, top + 0.50, trim)


## A round-headed window anywhere on a wall (plan point `at` its foot's middle, the wall running
## `along`, facing `out`): a surround in `trim` `band` m wider round the arch, 0.2 m under the sill,
## and the glass from `y0` to the spring and round the half disc, lit by chance at night; a `mode`
## (M_GLASS for a hall's big windows) replaces the chance.
func kit_round_window(at: Vector2, along: Vector2, out: Vector2, y0: float, spring: float, hw: float, trim: Color,
		glass := PAL_GLASS_DARK, band := 0.22, mode := -1.0, segments := 4) -> void:
	var l := _local(at)
	_arch_panel(at, along, out, hw + band, y0 - 0.2, spring, trim, 0.03, M_STONE, segments)
	_arch_panel(at, along, out, hw, y0, spring, glass, 0.09, mode if mode >= 0.0 else _lit(l.x + l.y, y0), segments)


## A semicircular fanlight with a stepped stone surround and radial glazing bars.
## The concentric lower arc ties the spokes together in Pałac Staszica's attic.
func kit_fanlight(u: float, spring: float, radius: float, trim: Color, frame: Color, glass: Color) -> void:
	var outer := radius + 0.25
	var inner := radius * 0.39
	var v := _face
	for i in 12:
		var a := Vector2.from_angle(PI * i / 12.0)
		var b := Vector2.from_angle(PI * (i + 1) / 12.0)
		_ktri(u, spring, u + a.x * outer, spring + a.y * outer, u + b.x * outer, spring + b.y * outer, v + 0.04, trim)
		var reveal := radius + 0.12
		_ktri(u, spring, u + a.x * reveal, spring + a.y * reveal, u + b.x * reveal, spring + b.y * reveal, v + 0.075, trim.darkened(0.28))
		_ktri(u, spring, u + a.x * radius, spring + a.y * radius, u + b.x * radius, spring + b.y * radius, v + 0.11, glass, M_GLASS)
		_kdiag(u + a.x * inner, spring + a.y * inner, u + b.x * inner, spring + b.y * inner, 0.039, v + 0.18, frame)
	for i in range(1, 8):
		var p := Vector2.from_angle(PI * i / 8.0)
		_kdiag(u + p.x * 0.20, spring + p.y * 0.20, u + p.x * radius * 0.985, spring + p.y * radius * 0.985, 0.035, v + 0.145, frame)
	kit_ledge(u - outer - 0.10, u + outer + 0.10, spring - 0.15, 0.14, trim, 0.27)


## A window in every bay (bay centres evenly between u0 and u1) on every sill height in `sills`
## (absolute); `h` a float or an array with one per sill; `skip` holds `Vector2i(bay, floor)` to
## leave out. Returns the bay centres.
func kit_window_grid(u0: float, u1: float, bays: int, sills: Array, h: Variant, style: Win, trim: Color,
		glass: Color, hw: float, skip: Array = []) -> Array[float]:
	var centres: Array[float] = []
	for c: float in _spread(u0, u1, bays):
		centres.append(c)
	for i in sills.size():
		var height := float(h[i]) if h is Array else float(h)
		for k in bays:
			if skip.has(Vector2i(k, i)):
				continue
			kit_window(centres[k], float(sills[i]), height, style, trim, glass, hw)
	return centres


## Flat panes with no surround, one quad each, `proud` metres out of the face: a pane `w`
## wide and `h` tall at every u in `cols` (centres) and every sill height in `rows` (absolute).
## `lights` controls whether the panes can glow at night.
func kit_panes(cols: Array, rows: Array, w: float, h: float, glass: Color, proud := 0.05, lights := true) -> void:
	var keep := _mode
	for r in rows:
		var y := float(r)
		for c in cols:
			var u := float(c)
			_mode = _lit(u, y) if lights else pack_pane(1, 0.99, 0.75)
			_wall(_w(u - w * 0.5, _face + proud), _w(u + w * 0.5, _face + proud), y, y + h, _b, glass)
	_mode = keep


## Two bare panes per bay on a yard face. Both leaves use the same flat's night rank.
func kit_paired_panes(cols: Array, rows: Array, w: float, h: float, glass: Color) -> void:
	for y: float in rows:
		for u: float in cols:
			var mode := _lit_flat(u, y)
			_kquad(u - w * 0.5, u - 0.04, y, y + h, _face + 0.05, glass, mode)
			_kquad(u + 0.04, u + w * 0.5, y, y + h, _face + 0.05, glass, mode)


## One opening between u0 and u1 filled with `count` equal panes, `gap` apart so that the dark frame behind shows between
## them, on the face `v` metres out (Warszawa Śródmieście's iron bays).
func kit_split_panes(u0: float, u1: float, y0: float, y1: float, v: float, count: int, glass: Color, gap: float, mode: float) -> void:
	var pitch := (u1 - u0 + gap) / count
	for i in count:
		var u := u0 + i * pitch
		_kquad(u, u + pitch - gap, y0, y1, v, glass, mode)


## One pane that shows a single sample of the pavilion glass, inside the shader's mullions (`mode`: M_PAVILION and its
## shares), so a small or coloured pane never has a bar drawn across it (Domy Towarowe Centrum's stair towers).
func kit_pavilion_pane(u0: float, u1: float, y0: float, y1: float, v: float, colour: Color, mode: float) -> void:
	var a := _w(u0, v)
	var b := _w(u1, v)
	var keep := _mode
	_mode = mode
	_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y),
			Vector3(_b.x, 0.0, _b.y), colour, Vector2(0.24, 0.47), Vector2(0.84, 0.47),
			Vector2(0.84, 3.7), Vector2(0.24, 3.7), y1 - _g)
	_mode = keep


## A leaning wall panel (a, b at the foot, c, d at the top) facing `out`, with the facade UVs the
## glazing shader reads for glass and warm rooms: raked pavilion glass, chamfered glass corners.
func kit_raked_pane(a: Vector2, b: Vector2, c: Vector2, d: Vector2, y0: float, y1: float, out: Vector2, col: Color) -> void:
	var p0 := Vector3(a.x, y0, a.y)
	var p1 := Vector3(b.x, y0, b.y)
	var p2 := Vector3(c.x, y1, c.y)
	var p3 := Vector3(d.x, y1, d.y)
	var n := (p1 - p0).cross(p3 - p0).normalized()
	if Vector2(n.x, n.z).dot(out) < 0.0:
		n = -n
	var width := a.distance_to(b)
	var h0 := y0 - _g
	var h1 := y1 - _g
	_quad(p0, p1, p2, p3, n, col, Vector2(0.0, h0), Vector2(width, h0), Vector2(width, h1), Vector2(0.0, h1), h1)


## Tall windows between stone piers across a front `width` wide (a lean part: flat panes, two
## triangles each): at each of `rows` (absolute y) a pane `h` tall, in the turn wide (`wide` m),
## narrow, narrow (`narrow` m) with a 0.6 m pier between, as on a stone-clad office front whose
## windows run two floors high (Gdański Business Center's stone house, 2026-11-28).
func kit_pier_windows(width: float, rows: Array, h: float, glass: Color, wide := 2.0, narrow := 1.1) -> void:
	var wides: Array = []
	var narrows: Array = []
	var u := 0.7
	var k := 0
	while u + wide <= width - 0.5:
		if k % 3 == 0:
			wides.append(u + wide * 0.5)
			u += wide + 0.6
		else:
			narrows.append(u + narrow * 0.5)
			u += narrow + 0.6
		k += 1
	kit_panes(wides, rows, wide, h, glass)
	kit_panes(narrows, rows, narrow, h, glass)


## A ground-floor opening at u, 2 * `hw` wide: dark glass from y0 to y1 (absolute) and a lintel
## band in `trim` over it.
func kit_shop_bay(u: float, y0: float, y1: float, hw: float, trim: Color, glass: Color) -> void:
	_kbox(u - hw, u + hw, _face - 0.01, _face + 0.05, y0, y1, glass)
	_kbox(u - hw - 0.12, u + hw + 0.12, _face - 0.03, _face + 0.15, y1, y1 + 0.2, trim)


## Fills a cut in the wall with a 0.30 m reveal and recessed joinery. Returns the clear head
## below the frame or fixed transom. The caller fits the wall and any pavement step to the sill.
func kit_recessed_opening(span: Vector2, sill: float, head: float, stone: Color, frame: Color,
		details: Dictionary) -> float:
	var kind: String = details["kind"]
	var access := kind in ["door", "shop"]
	var front := _face
	var back := front - 0.30
	var a := _w(span.x, front)
	var b := _w(span.y, front)
	var c := _w(span.x, back)
	var d := _w(span.y, back)
	_wall(c, a, sill, head, _a, stone.darkened(0.20))
	_wall(b, d, sill, head, -_a, stone.darkened(0.30))
	for y: float in [sill, head]:
		_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(d.x, y, d.y), Vector3(c.x, y, c.y),
				Vector3.UP if y == sill else Vector3.DOWN,
				PAL_DARK_STEEL if y == sill and access else stone.darkened(0.25))

	var centre := (span.x + span.y) * 0.5
	var pane := _lit_flat(centre, sill) if kind == "window" else M_GLASS
	var glazing := PAL_GLASS_DARK
	if kind == "shop" or (kind == "door" and details.get("lit", false)):
		pane = M_PAVILION
		glazing = Color("#5e5247")
	elif kind == "vent" or details.has("leaf"):
		pane = M_STONE
		glazing = Color(details.get("leaf", PAL_IRON))
	_kquad(span.x, span.y, sill, head, back, glazing, pane)
	var rim := minf(OPENING_DOOR_FRAME, minf((span.y - span.x) * 0.18, (head - sill) * 0.18))
	var u0 := span.x + rim
	var u1 := span.y - rim
	var clear_head := head - rim
	var rail := minf(0.40, (head - sill) * 0.25) if kind == "shop" else rim
	_kquad(span.x, span.y, sill, sill + rail, back + 0.035, frame)
	_kquad(span.x, span.y, clear_head, head, back + 0.035, frame)
	_kquad(span.x, u0, sill + rail, clear_head, back + 0.035, frame)
	_kquad(u1, span.y, sill + rail, clear_head, back + 0.035, frame)
	if details.get("transom", false):
		var y := lerpf(sill, head, 0.69)
		if kind == "door":
			y = maxf(y, sill + OPENING_DOOR_CLEARANCE + 0.03)
		if y + 0.03 < clear_head:
			_kquad(u0, u1, y - 0.03, y + 0.03, back + 0.035, frame)
			if kind == "door":
				clear_head = y - 0.03
	if kind == "door":
		_kbox(u1 - 0.13, u1 - 0.075, back - 0.01, back + 0.10, sill + 0.94, sill + 1.10, PAL_ALUMINIUM)
		if details.get("hood", false):
			_kit_opening_hood(centre, (span.y - span.x) * 0.5 + 0.09, head + 0.07, frame)
	elif kind == "vent":
		for i in range(1, 4):
			var y := lerpf(sill + rail, clear_head, i * 0.25)
			_kquad(u0, u1, y - 0.013, y + 0.013, back + 0.065, frame)
	elif details.get("barred", false):
		var bars := maxi(2, roundi((u1 - u0) / 0.18))
		for i in range(1, bars):
			var u := lerpf(u0, u1, float(i) / bars)
			_kquad(u - 0.015, u + 0.015, sill + rail, clear_head, back + 0.065, PAL_DARK_STEEL)
		var y := (sill + rail + clear_head) * 0.5
		_kquad(u0, u1, y - 0.019, y + 0.019, back + 0.095, PAL_DARK_STEEL)
	elif kind == "shop":
		_kquad(centre - 0.027, centre + 0.027, sill + rail, clear_head, back + 0.065, frame)
	return clear_head


## The shallow curved metal hood above a street door, thick enough for the lip to read from below.
func _kit_opening_hood(u: float, half: float, y: float, col: Color) -> void:
	var p := _w(u, _face)
	var origin := Vector3(p.x, y, p.y)
	var along := Vector3(_a.x, 0.0, _a.y)
	var out := Vector3(_b.x, 0.0, _b.y)
	var reach := out * 0.48
	var rim := Vector3.UP * 0.05
	for i in 6:
		var t0 := float(i) / 6.0
		var t1 := float(i + 1) / 6.0
		var a := origin + along * lerpf(-half, half, t0) + Vector3.UP * sin(PI * t0) * 0.22
		var b := origin + along * lerpf(-half, half, t1) + Vector3.UP * sin(PI * t1) * 0.22
		var up := out.cross(b - a).normalized()
		_quad(a, b, b + reach, a + reach, up, col)
		_quad(a - rim, b - rim, b + reach - rim, a + reach - rim, -up, col.darkened(0.2))
		_quad(a + reach, b + reach, b + reach - rim, a + reach - rim, out, col)
	var left := origin - along * half
	var right := origin + along * half
	_quad(left, left + reach, left + reach - rim, left - rim, -along, col)
	_quad(right, right + reach, right + reach - rim, right - rim, along, col)


## One shop window or glass door from y0 to y1 (absolute), 2 * `hw` wide: flat `joinery` round one
## pane that stays dark inside at night, unlike `kit_shopfront`'s. An opaque `room` is the colour a
## bar's or shop's room glows behind the pane from dusk to dawn, whatever the street's hours say.
## A transom puts a narrow horizontal bar across the upper third of the joinery.
func kit_shop_pane(u: float, y0: float, y1: float, hw: float, joinery: Color, glass: Color,
		room := Color.TRANSPARENT, transom := false) -> void:
	_kquad(u - hw, u + hw, y0, y1, _face + 0.055, joinery)
	_kquad(u - hw + 0.11, u + hw - 0.11, y0 + 0.09, y1 - 0.11, _face + 0.08, glass, M_PAVILION + 0.96875)
	if room.a > 0.0:
		_kquad(u - hw + 0.11, u + hw - 0.11, y0 + 0.09, y1 - 0.11, _face + 0.105, room, M_NIGHT_LAMP)
	if transom:
		var y := lerpf(y0, y1, 0.71)
		_kquad(u - hw, u + hw, y - 0.045, y + 0.045, _face + 0.135, joinery)


## Blind stone lunette above rectangular joinery, with a flat spring and a proud keystone.
func kit_blind_lunette(u: float, spring: float, half_width: float, trim: Color, stone: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var out := Vector3(_b.x, 0.0, _b.y)
	var rim := _w(u, _face + 0.065)
	var panel := _w(u, _face + 0.095)
	_arch_cap(Vector3(rim.x, spring, rim.y), out, half_width + 0.10, 8, trim)
	_arch_cap(Vector3(panel.x, spring, panel.y), out, half_width - 0.045, 8, stone)
	var crown := spring + half_width
	kit_proud_block(u - 0.12, u + 0.12, 0.16, crown - 0.13, crown + 0.25, trim, 1)
	_mode = keep


## A door leaf at u, foot at y (absolute), `h` tall and 2 * `hw` wide in `leaf`, in a surround of
## `trim`: a flat head, or when `arched` a round head with a keystone (`h` then counts the arch).
func kit_door(u: float, y: float, h: float, hw: float, trim: Color, leaf: Color, arched := false,
		fanlight := Color.TRANSPARENT) -> void:
	var f := _face
	if not arched:
		_kbox(u - hw, u + hw, f - 0.01, f + 0.05, y, y + h, leaf)
		_kbox(u - hw - 0.2, u + hw + 0.2, f - 0.06, f + 0.14, y + h, y + h + 0.25, trim)
		return
	var spring := y + h - hw
	var at := _w(u, f)
	_arch_panel(at, _a, _b, hw + 0.15, y, spring, trim, 0.03, M_STONE)
	_arch_panel(at, _a, _b, hw, y, spring, leaf, 0.07, M_STONE)
	_kbox(u - 0.18, u + 0.18, f - 0.02, f + 0.12, y + h + 0.02, y + h + 0.32, trim)
	if fanlight.a > 0.0:
		_arch_panel(at, _a, _b, hw - 0.10, spring + 0.035, spring + 0.035, fanlight, 0.11, M_PAVILION)


## A balcony at u on the storey whose sill is at y (absolute), 2 * `hw` wide and `depth` out of
## the face: `IRON` a slab 0.20 thick, a top rail 0.85 to 0.92 over it on the front and both
## sides, a bar every 0.42 m or closer; `STONE` a slab 0.28 thick, a solid balustrade 1.0 high
## and 0.14 thick on the front and both sides, two brackets under it; `PARAPET` a slab and a
## solid front wall 0.86 high with a coping, no sides; `ROUND` a half-ellipse rim 0.28 thick
## (`depth` out, 2 * `hw` wide) over a dish 72 % its size and 0.46 deep, and a solid rail 0.96 high round its curve (Niecała 7's
## stacks, 2026-11-26). `rail` is the railing, balustrade or wall.
func kit_balcony(u: float, y: float, hw: float, kind: Balcony, rail: Color, slab: Color, depth := 1.0) -> void:
	var v0 := _face + 0.01
	var vf := v0 + depth
	match kind:
		Balcony.IRON:
			var vm := v0 + depth * 0.5
			_lbox(u, vm, hw, depth * 0.5, y - 0.26, y - 0.06, slab)
			_lbox(u, v0 + depth - 0.05, hw, 0.03, y + 0.85, y + 0.92, rail)
			var n := maxi(1, ceili(2.0 * hw / 0.42))
			for j in n + 1:
				_lbox(u - hw + 2.0 * hw * float(j) / float(n), v0 + depth - 0.05, 0.03, 0.03, y - 0.06, y + 0.85, rail)
			for s: float in [-1.0, 1.0]:
				_lbox(u + s * hw, vm, 0.025, depth * 0.5 - 0.02, y + 0.85, y + 0.92, rail)
		Balcony.STONE:
			_kbox(u - hw, u + hw, v0, vf, y - 0.34, y - 0.06, slab)
			_kbox(u - hw, u + hw, vf - 0.14, vf, y - 0.06, y + 0.94, rail)
			for s: float in [-1.0, 1.0]:
				var c := u + s * (hw - 0.07)
				_kbox(c - 0.07, c + 0.07, v0, vf - 0.14, y - 0.06, y + 0.94, rail)
				var b := u + s * (hw - 0.3)
				_kbox(b - 0.12, b + 0.12, v0, v0 + depth * 0.6, y - 0.74, y - 0.34, slab)
		Balcony.ROUND:
			var poly := PackedVector2Array()
			for t in 9:
				var ang := PI * float(t) / 8.0
				poly.append(_w(u - cos(ang) * hw, v0 + 0.01 + sin(ang) * depth))
			var keep := _mode
			_mode = M_STONE
			var c := _w(u, _face)
			# The rim, then a narrower bowl under it, so the underside reads as a dish.
			_prism(poly, y - 0.34, y - 0.06, slab.lightened(0.06), slab.lightened(0.1), M_STONE, M_STONE)
			var bowl := PackedVector2Array()
			for p in poly:
				bowl.append(c + (p - c) * 0.72)
			_prism(bowl, y - 0.8, y - 0.34, slab.darkened(0.06), slab, M_STONE, M_STONE)
			_soffit(poly, y - 0.34, slab.darkened(0.1))
			_soffit(bowl, y - 0.8, slab.darkened(0.16))
			for t in 8:
				var a := poly[t]
				var b := poly[t + 1]
				_wall(a, b, y - 0.06, y + 0.9, ((a + b) * 0.5 - c).normalized(), rail)
			_mode = keep
		_:
			_kbox(u - hw, u + hw, v0, vf, y - 0.28, y - 0.06, slab)
			_kbox(u - hw, u + hw, vf - 0.14, vf, y - 0.06, y + 0.80, rail)
			_kbox(u - hw, u + hw, vf - 0.18, vf, y + 0.80, y + 0.92, slab)


## A triangular gable over u +- hw standing `depth` out of the face, its base at y (absolute) and
## apex `h` over it; its two roof slopes in `roof` run back into the wall. A darker triangle of
## `relief` on the face of it when `relief` is opaque; with `frame` (metres) that triangle is the
## tympanum inside a cornice band of that width along the foot and both slopes.
func kit_pediment(u: float, hw: float, y: float, h: float, col: Color, roof: Color, depth := 0.45,
		relief := Color(0, 0, 0, 0), frame := 0.0) -> void:
	var keep := _mode
	_mode = M_STONE
	var vf := _face + depth
	var at := func(uu: float, vv: float, yy: float) -> Vector3:
		var p := _w(uu, vv)
		return Vector3(p.x, yy, p.y)
	var out := Vector3(_b.x, 0.0, _b.y)
	var along := Vector3(_a.x, 0.0, _a.y)
	var y0 := y - _g
	var top := y + h - _g
	var l: Vector3 = at.call(u - hw, vf, y)
	var r: Vector3 = at.call(u + hw, vf, y)
	var apex: Vector3 = at.call(u, vf, y + h)
	var lb: Vector3 = at.call(u - hw, _face, y)
	var rb: Vector3 = at.call(u + hw, _face, y)
	var apex_b: Vector3 = at.call(u, _face, y + h)
	_tri(l, r, apex, out, col, Vector2(0, y0), Vector2(hw * 2.0, y0), Vector2(hw, top), top)
	if relief.a > 0.0 and frame > 0.0:
		# The tympanum inside a cornice band `frame` wide: the horizontal cornice along the foot and
		# the raking cornices along both slopes stay `col`, the field inside is `relief`.
		var k := sqrt(1.0 + (h / hw) * (h / hw))
		var ih := h - frame * k
		var iw := hw * (1.0 - (frame + frame * k) / h)
		if ih > frame and iw > 0.1:
			var li: Vector3 = at.call(u - iw, vf + 0.03, y + frame)
			var ri: Vector3 = at.call(u + iw, vf + 0.03, y + frame)
			var ai: Vector3 = at.call(u, vf + 0.03, y + ih)
			_tri(li, ri, ai, out, relief, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	elif relief.a > 0.0:
		var li: Vector3 = at.call(u - hw * 0.7, vf + 0.03, y + h * 0.12)
		var ri: Vector3 = at.call(u + hw * 0.7, vf + 0.03, y + h * 0.12)
		var ai: Vector3 = at.call(u, vf + 0.03, y + h * 0.72)
		_tri(li, ri, ai, out, relief, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	var nl := (-along * h + Vector3.UP * hw).normalized()
	var nr := (along * h + Vector3.UP * hw).normalized()
	_quad(l, lb, apex_b, apex, nl, roof)
	_quad(r, rb, apex_b, apex, nr, roof)
	_mode = keep


## A portico at u (half width `hw`): steps from y0 (absolute, the ground), `n` columns of `order`
## `depth` out of the face standing on the top step up to y1, an entablature on them back to the
## wall and a pediment a quarter of its width tall in `roof`. Column radius follows the height.
func kit_portico(u: float, hw: float, y0: float, y1: float, n: int, col: Color, roof: Color, depth := 3.0,
		steps := 3, order := Order.TUSCAN) -> void:
	var f := _face
	var rise := 0.2
	for k in steps:
		var run := 0.4 * float(steps - 1 - k)
		_kbox(u - hw - 0.45 - run, u + hw + 0.45 + run, f - 0.04, f + depth + 0.3 + run,
				y0 + k * rise, y0 + (k + 1) * rise, col.darkened(0.03))
	var top := y0 + steps * rise
	var r := clampf((y1 - top) / 12.0, 0.25, 0.7)
	var edge := r * 1.6
	kit_colonnade(u - hw + edge, u + hw - edge, n, f + depth - edge, top, y1, col, r, order)
	_kbox(u - hw, u + hw, f - 0.04, f + depth, y1, y1 + 0.5, col)
	_kbox(u - hw - 0.25, u + hw + 0.25, f - 0.04, f + depth + 0.25, y1 + 0.5, y1 + 0.75, col)
	kit_pediment(u, hw + 0.25, y1 + 0.75, (hw + 0.25) * 0.5, col, roof, depth + 0.25)


## A roof lantern at u, v (local metres) standing on y (absolute): a `sides`-sided drum `h` * 0.7
## tall and `r` in radius with a lit pane in each face, a ledge, a pointed cap in `roof` and a
## finial. The drum and ledge are `wall`, the panes `glass`.
func kit_lantern(u: float, v: float, y: float, h: float, r: float, wall: Color, roof: Color,
		glass := PAL_GLASS_DARK, sides := 8) -> void:
	var keep := _mode
	_mode = M_STONE
	var c := _w(u, v)
	var drum := _circle(c, r, sides)
	var y_top := y + h * 0.7
	_prism(drum, y, y_top, wall, Color(0, 0, 0, 0), M_STONE)
	for i in sides:
		var a := drum[i]
		var b := drum[(i + 1) % sides]
		var out := _out(drum, a, b)
		var mid := (a + b) * 0.5 + out * 0.04
		var half := (b - a) * 0.3
		_mode = _lit(float(i) * 1.7 + u, y)
		_wall(mid - half, mid + half, y + h * 0.12, y + h * 0.58, out, glass)
	_mode = M_STONE
	var ledge := wall.lightened(0.05)
	_prism(_circle(c, r * 1.18, sides), y_top, y_top + h * 0.06, ledge, ledge.darkened(0.1), M_STONE, M_STONE)
	_pyramid(_circle(c, r * 1.25, sides), y_top + h * 0.06, y + h * 0.94, roof)
	var pin := roof.lightened(0.1)
	_prism(_circle(c, 0.07, 4), y + h * 0.94 - 0.1, y + h, pin, pin, M_STONE, M_STONE)
	_mode = keep


## A dormer standing on a roof slope: a box `out`-ward facing (a unit plan step down the slope), its
## front on the plan point `at` where the slope is `y` (absolute) high, 1.3 m wide and 1.5 m over the
## slope at the front, its base 0.8 m under it and 1.8 m deep up the slope, in `body`; a small hip cap
## over it; and a framed window 0.8 x 1.0 m in `trim` and `glass` (lit by chance at night). Cheeks are
## the box's sides. `cover` is a GABLE's roof; SEGMENT is a wider cross sash under a low metal hood.
## Keeps the caller's frame.
func kit_dormer(at: Vector2, out: Vector2, y: float, body: Color, trim: Color, glass := PAL_GLASS_DARK,
		style := Dormer.HIP, cover := PAL_ROOF_DARK) -> void:
	var keep_o := _o
	var keep_a := _a
	var keep_b := _b
	var keep_face := _face
	var keep_mode := _mode
	_mode = M_STONE
	_o = at
	_b = out.normalized()
	_a = Vector2(-_b.y, _b.x)
	_face = 0.0
	if style == Dormer.SEGMENT:
		# A shallow three-facet metal hood over a white cross sash (Senatorska 34).
		var spring := y + 1.72
		_prism(_rect(0.0, -1.1, 0.84, 1.1), y - 0.45, spring, body, Color.TRANSPARENT)
		var hood := _rect(0.0, -1.0, 1.0, 1.2)
		_soffit(hood, spring, body.darkened(0.2))
		_frustum(hood, spring, _rect(0.0, -1.0, 0.4, 1.2), spring + 0.25, body, body.lightened(0.08))
		kit_casement(0.0, y + 0.17, 1.35, 0.5, trim, glass, Bars.CROSS, true, trim)
	else:
		var top := y + 1.5
		_prism(_rect(0.0, -0.9, 0.65, 0.9), y - 0.8, top, body, Color(0, 0, 0, 0), M_STONE)
		if style == Dormer.GABLE:
			var along := _a
			var outward := _b
			_a = outward
			_b = -along
			_gable(0.0, -1.8, 0.0, 0.65, top, 0.55, trim, cover)
			_a = along
			_b = outward
		else:
			_frustum(_rect(0.0, -0.9, 0.78, 1.05), top, _rect(0.0, -0.9, 0.05, 0.55), top + 0.55, body.darkened(0.12),
					body.darkened(0.16))
		kit_window(0.0, y + 0.2, 1.0, Win.FRAMED, trim, glass, 0.4)
	_o = keep_o
	_a = keep_a
	_b = keep_b
	_face = keep_face
	_mode = keep_mode


## A zinc-clad round dormer at Oboźna. The barrel curves down around the head of the
## window and runs back into the tile pitch. Pitch is the main roof's rise per plan metre.
func kit_barrel_dormer(at: Vector2, out: Vector2, y: float, width: float, rise: float, pitch: float,
		metal: Color, glass := PAL_GLASS_DARK) -> void:
	var keep := _mode
	_mode = M_STONE
	var norm := out.normalized()
	var along := Vector2(-norm.y, norm.x)
	var forward := Vector3(norm.x, 0.0, norm.y)
	var sideways := Vector3(along.x, 0.0, along.y)
	var radius := width * 0.5
	var spring := y + rise - radius
	var centre := Vector3(at.x, spring, at.y)
	var foot := Vector3(at.x, y - 0.18, at.y)
	var reach := 1.0 / maxf(pitch, 0.1)
	var skin := metal.darkened(0.14)
	const UV := Vector2(-1.0, -1.0)
	_quad(foot - sideways * radius, foot + sideways * radius, centre + sideways * radius,
			centre - sideways * radius, forward, skin)
	for side: float in [-1.0, 1.0]:
		var top := centre + sideways * radius * side
		var meet := top - forward * ((top.y - y) * reach + 0.14)
		_tri(foot + sideways * radius * side, top, meet, sideways * side, metal, UV, UV, UV, -1.0)
	for i in 8:
		var a := Vector2.from_angle(PI * i / 8.0)
		var b := Vector2.from_angle(PI * (i + 1) / 8.0)
		var p := centre + (sideways * a.x + Vector3.UP * a.y) * radius
		var q := centre + (sideways * b.x + Vector3.UP * b.y) * radius
		var p_back := p - forward * ((p.y - y) * reach + 0.14)
		var q_back := q - forward * ((q.y - y) * reach + 0.14)
		var normal := (sideways * (a.x + b.x) + Vector3.UP * (a.y + b.y)).normalized()
		_tri(centre, p, q, forward, skin, UV, UV, UV, -1.0)
		_quad(p, q, q_back, p_back, normal, metal)
	kit_round_window(at, along, norm, y + 0.16, spring - 0.035, radius * 0.56,
			metal.lightened(0.22), glass, radius * 0.14)
	_mode = keep


## A pointed dormer of a copper roof: a vertical triangle `w` wide and `h` tall standing on the
## slope at the plan point `at` (the slope `y` high there, `out` the plan step down the slope,
## `pitch` the slope's rise per plan metre), its two roof faces running back into the slope in
## `roof`, the front in `roof` darkened and a small lit window in `glass`. 6 triangles: the rows of
## triangular dormers on the Targowa directorate's roofs (2026-12-19). Keeps the caller's frame.
func kit_peak_dormer(at: Vector2, out: Vector2, y: float, w: float, h: float, pitch: float, roof: Color,
		glass := PAL_GLASS_DARK, face := Color.TRANSPARENT) -> void:
	var keep := _mode
	_mode = M_STONE
	var o := out.normalized()
	var a := Vector2(-o.y, o.x)
	var l := at - a * w * 0.5
	var r := at + a * w * 0.5
	var back := at - o * (h / maxf(pitch, 0.1))
	var pl := Vector3(l.x, y, l.y)
	var pr := Vector3(r.x, y, r.y)
	var pa := Vector3(at.x, y + h, at.y)
	var pb := Vector3(back.x, y + h, back.y)
	var front := Vector3(o.x, 0.0, o.y)
	var top := y + h - _g
	_tri(pl, pr, pa, front, face if face.a > 0.0 else roof.darkened(0.25),
			Vector2(0, y - _g), Vector2(w, y - _g), Vector2(w * 0.5, top), top)
	for side in [[pl, pa, -a], [pa, pr, a]]:
		var p0: Vector3 = side[0]
		var p1: Vector3 = side[1]
		var s: Vector2 = side[2]
		var nrm := (p1 - p0).cross(pb - p0).normalized()
		if nrm.dot(Vector3(s.x, 0.0, s.y)) + nrm.y < 0.0:
			nrm = -nrm
		_tri(p0, p1, pb, nrm, roof.lightened(0.04) if s == a else roof, Vector2(-1, -1), Vector2(-1, -1),
				Vector2(-1, -1), -1.0)
	var gw := w * 0.17
	var g0 := y + h * 0.12
	var g1 := y + h * 0.5
	var q0 := at - a * gw + o * 0.03
	var q1 := at + a * gw + o * 0.03
	_mode = _lit(at.x + at.y, y)
	_quad(Vector3(q0.x, g0, q0.y), Vector3(q1.x, g0, q1.y), Vector3(q1.x, g1, q1.y), Vector3(q0.x, g1, q0.y),
			front, glass, Vector2(0, g0 - _g), Vector2(gw * 2.0, g0 - _g), Vector2(gw * 2.0, g1 - _g),
			Vector2(0, g1 - _g), g1 - _g)
	_mode = keep


## A gabled dormer with straight cheeks and an upright casement (Krakowskie Przedmieście 1).
## Its pitched cap and cheeks run back into the parent roof at the supplied slope.
func kit_gabled_dormer(at: Vector2, out: Vector2, y: float, width: float, height: float, pitch: float,
		body: Color, roof: Color, frame: Color) -> void:
	var keep_o := _o
	var keep_a := _a
	var keep_b := _b
	var keep_face := _face
	var keep_mode := _mode
	_o = at
	_b = out.normalized()
	_a = Vector2(_b.y, -_b.x)
	_face = 0.0
	_mode = M_STONE
	var half := width * 0.5
	var rise := width * 0.29
	var head := y + height
	var ridge := Vector3(at.x, head + rise, at.y)
	var inward := Vector3(-_b.x, 0.0, -_b.y)
	var ridge_end := ridge + inward * ((height + rise + 0.05) / pitch)
	var uv := Vector2(-1.0, -1.0)
	_kquad(-half, half, y - 0.13, head, 0.0, body)
	_ktri(-half, head, half, head, 0.0, head + rise, 0.0, body)
	for sign_u: float in [-1.0, 1.0]:
		var cheek := _w(half * sign_u, 0.0)
		var front := Vector3(cheek.x, head, cheek.y)
		var back := front + inward * ((height + 0.05) / pitch)
		var normal := Vector3(_a.x * sign_u, 0.0, _a.y * sign_u)
		_tri(front + Vector3.DOWN * (height + 0.13), front, back, normal,
				body.darkened(0.16), uv, uv, uv, -1.0)
		var verge := normal * 0.10 - inward * 0.10
		var n := (normal * rise + Vector3.UP * half).normalized()
		_quad(front + verge, back + normal * 0.10, ridge_end, ridge - inward * 0.10, n, roof)
	kit_casement(0.0, y + 0.19, height * 0.69, half * 0.62, frame, PAL_GLASS_DARK, Bars.MULLION, true)
	_o = keep_o
	_a = keep_a
	_b = keep_b
	_face = keep_face
	_mode = keep_mode


## A small round-topped dormer. Its barrel dies into the pitch and its white arched front
## carries one small pane. Leaves the caller's roof frame intact.
func kit_small_barrel_dormer(at: Vector2, out: Vector2, y: float, pitch: float,
		roof: Color, face: Color, glass: Color) -> void:
	var side := Vector2(-out.y, out.x)
	var normal := Vector3(out.x, 0.0, out.y)
	var far := -normal * (1.1 / pitch)
	var uv := Vector2(-1.0, -1.0)
	var centre := Vector3(at.x, y + 0.51, at.y)
	var last := centre + Vector3(side.x, 0.0, side.y) * 0.58
	_arch_panel(at, side, out, 0.58, y - 0.08, y + 0.51, face, 0.0, M_STONE)
	for j in range(1, 5):
		var angle := PI * j / 4.0
		var step := 0.58 * cos(angle)
		var next := centre + Vector3(side.x * step, 0.58 * sin(angle), side.y * step)
		var n := (next - last).cross(far).normalized()
		if n.y < 0.0:
			n = -n
		_quad(last, next, next + far, last + far, n, roof)
		last = next
	for sign: float in [-1.0, 1.0]:
		var horizontal := Vector3(side.x, 0.0, side.y) * sign
		var eave := centre + horizontal * 0.58
		var back := eave - normal * (0.51 / pitch)
		_tri(eave, back, eave - Vector3.UP * 0.53, horizontal, face.darkened(0.11), uv, uv, uv, -1.0)
	var pane := at + out * 0.035
	_arch_panel(pane, side, out, 0.30, y + 0.13, y + 0.49, glass, 0.0, _lit(at.x + at.y, y))


# --- lean parts (2026-11-28): the recognisable window, balcony and loggia in flat layers ----------
# The box parts above spend 10 triangles a box, most of them on sides nobody sees. From the game's
# camera a window is read by four things: a frame in the building's own colour, a shaded lip under
# its head, glazing bars, and its place in the floor's rhythm. These parts draw exactly those as
# flat quads 2.5 cm apart (never through `_wall`: no coplanar cut, no wall-grid cost),
# so a whole dressed window costs 6 to 14 triangles (docs/design/facade-kit.md section 3b).

## Glazing bars of `kit_casement`: none; a mullion; a mullion and a transom two thirds up; a
## transom with a mullion under it; two mullions (three leaves); a 3 by 2 grid of small panes;
## diagonal leaded lozenges (diamond lattice).
enum Bars { NONE, MULLION, CROSS, TEE, THIRDS, GRID, DIAMOND, QUARTERS }
## Lean balcony kinds of `kit_balcony_run`: a pale glass balustrade; a solid plaster or panel
## parapet; a dark metal screen (bars read as one veil); open iron pickets; a raked wire screen;
## open metal pickets; stone balusters; `PICKETS` a light screen of bars on a shallow balcony.
enum Rail { GLASS, SOLID, SCREEN, IRON, RAKED_WIRE, PICKET, STONE_BALUSTERS, PICKETS }

## The reveal's shade: the darkness under a window's head and beside its jamb.
const KIT_SHADE := Color("#1d2126")
## How wide a flat is for the night lights (`kit_flat`): 0 lights every window by itself.
var _flat := 0.0
var _flat_warm := false
var _flat_dark := 0.0


## Says how wide one flat is along the current front (metres; 0 = every window by itself): the
## windows of one flat on one floor then share their night light, on or off together in one room
## colour, as lived-in blocks really light up. Warm flats can use the pale amber tone throughout.
## `dark` keeps that share of the flats that would light up unlit: a house glazed from wall to wall
## (19. Dzielnica) otherwise glows as one lamp, since each lit pane is a whole room wide.
## Costs nothing. `kit_front` resets it.
func kit_flat(width: float, warm_only := false, dark := 0.0) -> void:
	_flat = maxf(width, 0.0)
	_flat_warm = warm_only
	_flat_dark = clampf(dark, 0.0, 1.0)


## A pane's material at u, y on the current front, by flat when `kit_flat` is set.
func _lit_flat(u: float, y: float, bay_width := 1.6) -> float:
	if _flat <= 0.0:
		return _lit(u, y, bay_width)
	var mode := _lit(floorf(u / _flat) * _flat + 0.37, floorf((y - _g) / 2.6) * 2.6)
	if not _flat_warm or int(mode) != int(M_PANE):
		return mode
	var pane := unpack_pane(mode)
	return pack_pane(int(pane.x), lerpf(_flat_dark, 1.0, pane.y), 0.70)


## The light table of a filmed building (the Młotek light reel, 2026-12-22). A reel puts a site's key
## in here before the city builds: `FacadeKit.reel_sites["smolna_10"] = []`. That site's windows,
## shop glass and sign are then built dark, and each glowing pane is listed in the key's array:
## {kind ("window", "shop" or "sign"), face, floor, flat, leaf, look (HomeLight), centre,
## right, up, out, w, h} in world space, on the glass itself, so frames and mullions stay clear.
## Empty in the game: nothing is listed and every light is built as always.
static var reel_sites := {}
var _reel: Variant = null
var _reel_tag := {"face": "", "floor": 0, "flat": 0, "look": 0, "leaf": 0}


## Start (or, with "", end) a site that a reel may light: see `reel_sites`.
func kit_reel_site(key: String) -> void:
	_reel = reel_sites.get(key)


## Names what the next panes belong to in the reel's table: the face, the storey (0 = the ground
## floor) and the flat, counted along the face. The leaves count from 0 again.
func kit_reel_tag(face: String, storey: int, flat: int) -> void:
	_reel_tag = {"face": face, "floor": storey, "flat": flat, "look": 0, "leaf": 0}


## A glowing pane's material: as given in the game; for a filmed site the pane is listed and comes
## back dark. `a` to `d` are its corners from the bottom left, anticlockwise.
func _reel_pane(a: Vector3, b: Vector3, d: Vector3, mode: float) -> float:
	if _reel == null or mode < M_PAVILION or (mode >= M_ATTIC and mode < M_LAMP) or (mode >= M_LAMP + 1.0 and mode < M_PANE) or mode >= M_ICE:
		return mode
	var row: Dictionary = _reel_tag.duplicate()
	var lamp := mode >= M_LAMP and mode < M_LAMP + 1.0
	row["kind"] = "sign" if lamp else ("shop" if mode < M_ATTIC or String(_reel_tag["face"]).begins_with("shop") else "window")
	row["right"] = (b - a).normalized()
	row["up"] = (d - a).normalized()
	row["out"] = Vector3(_b.x, 0.0, _b.y)
	row["w"] = a.distance_to(b)
	row["h"] = a.distance_to(d)
	row["centre"] = (b + d) * 0.5
	(_reel as Array).append(row)
	_reel_tag["leaf"] += 1
	return M_STONE if lamp else (M_PAVILION + 0.96875 if mode < M_ATTIC else pack_pane(1, 0.99, 0.5))


## One flat quad on the current front from u0 to u1 and y0 to y1 (absolute), `v` metres out of
## the frame's line, facing out, in material `mode`. Never cut and never registered as a wall.
func _kquad(u0: float, u1: float, y0: float, y1: float, v: float, col: Color, mode := M_STONE) -> void:
	if u1 - u0 < 0.005 or y1 - y0 < 0.005:
		return
	var keep := _mode
	var a := _w(u0, v)
	var b := _w(u1, v)
	_mode = _reel_pane(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(a.x, y1, a.y), mode)
	_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y),
			Vector3(_b.x, 0.0, _b.y), col,
			Vector2(u0, y0 - _g), Vector2(u1, y0 - _g), Vector2(u1, y1 - _g), Vector2(u0, y1 - _g), y1 - _g)
	_mode = keep


## Bay centres between u0 and u1 from a rhythm of relative widths, so a front keeps its real
## grouping instead of an even grid: `kit_rhythm(0, 24, [2, 1, 1, 2, 1, 1, 2])` gives seven
## centres, the wide bays twice the narrow ones. A negative width is a gap with no window (a
## stairwell, a blind pier): it takes its room and gives no centre.
func kit_rhythm(u0: float, u1: float, widths: Array) -> Array[float]:
	var total := 0.0
	for w in widths:
		total += absf(float(w))
	var out: Array[float] = []
	if total <= 0.0:
		return out
	var at := u0
	for w in widths:
		var span := (u1 - u0) * absf(float(w)) / total
		if float(w) > 0.0:
			out.append(at + span * 0.5)
		at += span
	return out


## A dressed window in flat layers at u, sill at y (absolute), the glass `h` tall and 2 * `hw`
## wide: the frame in `frame` (7 cm round the glass: white PVC, dark aluminium, brown wood), a
## shaded lip under the head and down the left jamb (reads as the reveal), the pane lit by chance
## at night (by flat after `kit_flat`), glazing `bars` in the frame's colour, a pale sill line when
## `sill`, and a flat surround band 0.16 m wide in `trim` when it is opaque. Set `lights` false
## for unoccupied panes that keep their daytime glass. 6 triangles bare,
## +2 the sill, +2 the surround, +2 to +6 the bars.
func kit_casement(u: float, y: float, h: float, hw: float, frame: Color, glass := PAL_GLASS_DARK,
		bars := Bars.CROSS, sill := true, trim := Color(0, 0, 0, 0), lights := true) -> void:
	var f := _face
	var top := y + h
	if trim.a > 0.0:
		_kquad(u - hw - 0.23, u + hw + 0.23, y - 0.23, top + 0.23, f + 0.03, trim)
	_kquad(u - hw - 0.07, u + hw + 0.07, y - 0.07, top + 0.07, f + 0.055, frame)
	_kquad(u - hw, u + hw, y, top, f + 0.08, KIT_SHADE)
	var lip := minf(0.14, h * 0.12)
	var jamb := minf(0.07, hw * 0.2)
	var pane := _lit_flat(u, y) if lights else pack_pane(1, 0.99, 0.5)
	_kquad(u - hw + jamb, u + hw, y, top - lip, f + 0.105, glass, pane)
	var v := f + 0.13
	var t := 0.03  # half a bar
	match bars:
		Bars.MULLION:
			_kquad(u - t, u + t, y, top - lip, v, frame)
		Bars.CROSS:
			_kquad(u - t, u + t, y, top - lip, v, frame)
			_kquad(u - hw + jamb, u + hw, y + h * 0.66 - t, y + h * 0.66 + t, v, frame)
		Bars.TEE:
			_kquad(u - t, u + t, y, y + h * 0.66, v, frame)
			_kquad(u - hw + jamb, u + hw, y + h * 0.66 - t, y + h * 0.66 + t, v, frame)
		Bars.THIRDS:
			for s: float in [-1.0, 1.0]:
				_kquad(u + s * hw / 3.0 - t, u + s * hw / 3.0 + t, y, top - lip, v, frame)
		Bars.QUARTERS:
			for s: float in [-0.5, 0.0, 0.5]:
				_kquad(u + s * hw - t, u + s * hw + t, y, top - lip, v, frame)
		Bars.GRID:
			for s: float in [-1.0, 1.0]:
				_kquad(u + s * hw / 3.0 - t, u + s * hw / 3.0 + t, y, top - lip, v, frame)
			_kquad(u - hw + jamb, u + hw, y + h * 0.5 - t, y + h * 0.5 + t, v, frame)
		Bars.DIAMOND:
			var ym := (y + top - lip) * 0.5
			_kdiag(u - hw + jamb, y, u + hw, ym, 0.025, v, frame)
			_kdiag(u - hw + jamb, ym, u + hw, y, 0.025, v, frame)
			_kdiag(u - hw + jamb, ym, u + hw, top - lip, 0.025, v, frame)
			_kdiag(u - hw + jamb, top - lip, u + hw, ym, 0.025, v, frame)
	if sill:
		_kquad(u - hw - 0.14, u + hw + 0.14, y - 0.15, y - 0.07, f + 0.155, frame.lerp(Color.WHITE, 0.35))


## A framed pane in two layers, with an optional straight stone hood. A wide strip of
## dark joinery forms the recess at driving zoom. The hood casts a darker line below it.
func kit_hooded_pane(u: float, y: float, h: float, hw: float, frame: Color, glass: Color,
		hood := Color.TRANSPARENT, mullion := false) -> void:
	_kquad(u - hw - 0.09, u + hw + 0.09, y - 0.09, y + h + 0.12, _face + 0.035, frame)
	_kquad(u - hw, u + hw, y, y + h, _face + 0.07, glass, _lit_flat(u, y))
	if hood.a > 0.0:
		_kquad(u - hw - 0.2, u + hw + 0.2, y + h + 0.12, y + h + 0.26, _face + 0.105, hood)
	if mullion:
		_kquad(u - 0.035, u + 0.035, y, y + h, _face + 0.105, frame)


## A `kit_casement` at every u in `cols` (centres, e.g. from `kit_rhythm`) on every sill height in
## `rows` (absolute); `skip` holds `Vector2i(col, row)` to leave out (a door, a sign, a stair).
func kit_casements(cols: Array, rows: Array, h: float, hw: float, frame: Color, glass := PAL_GLASS_DARK,
		bars := Bars.CROSS, sill := true, trim := Color(0, 0, 0, 0), skip: Array = [], lights := true) -> void:
	for r in rows.size():
		for c in cols.size():
			if skip.has(Vector2i(c, r)):
				continue
			kit_casement(float(cols[c]), float(rows[r]), h, hw, frame, glass, bars, sill, trim, lights)


## Dresses the walls of `ring` that no street photograph shows: rows of ordinary windows on every wall
## long enough, so a yard side seen from above is never a blank slab. A wall that passes within a metre
## of a point in `done` is left alone (it has its own front, or a neighbour leans on it). `rows` are the
## sill heights (absolute). `look` holds `h`, `hw`, `pitch` (metres between windows), `frame`, and if
## wanted `glass`, `bars`, `sill`, `flat` (`kit_flat`; 0 = by itself), `margin`, `lights`, or `lean`
## (a frame and a pane only, 4 triangles a window: a big block far from the street); with
## `every` = n each n-th window is a balcony door behind a `rail` (Rail) in `rail_colour` on a `slab`,
## `depth` deep, from the row `first` on. The same triangles as the parts it calls.
func kit_plain_sides(ring: PackedVector2Array, rows: Array, look: Dictionary, done: Array = []) -> void:
	var h: float = look["h"]
	var hw: float = look["hw"]
	var frame: Color = look["frame"]
	var glass: Color = look.get("glass", PAL_GLASS_DARK)
	var bars: Bars = look.get("bars", Bars.MULLION)
	var every: int = look.get("every", 0)
	var margin: float = look.get("margin", 0.7)
	var sill: bool = look.get("sill", false)
	var lights: bool = look.get("lights", true)
	var bare := Color(0, 0, 0, 0)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var taken := false
		for at: Vector2 in done:
			taken = taken or Geometry2D.get_closest_point_to_segment(at, a, b).distance_to(at) < 1.0
		var room := a.distance_to(b) - margin * 2.0
		if taken or room < hw * 2.0:
			continue
		kit_front_out(a, b, _out(ring, a, b))
		kit_flat(look.get("flat", 0.0), true)
		var n := maxi(1, roundi(room / float(look["pitch"])))
		for c in n:
			var u := margin + room * (c + 0.5) / n
			var door := every > 0 and n > 1 and c % every == every / 2
			for r in rows.size():
				var y: float = rows[r]
				var opens := door and r >= int(look.get("first", 0))
				var low := y - (0.72 if opens else 0.0)
				if look.get("lean", false):
					_kquad(u - hw - 0.08, u + hw + 0.08, low - 0.08, y + h + 0.08, _face + 0.055, frame)
					_kquad(u - hw, u + hw, low, y + h, _face + 0.09, glass, _lit_flat(u, y) if lights else pack_pane(1, 0.99, 0.5))
				else:
					kit_casement(u, low, y + h - low, hw, frame, glass, bars, sill and not opens, bare, lights)
				if opens:
					var half := minf(float(look.get("balcony", hw + 0.55)), room / n * 0.5 - 0.05)
					kit_balcony_run(u - half, u + half, y - 0.82, look["rail"], look["rail_colour"], look["slab"],
							look.get("depth", 1.0))


## How a home's window looks when the room is lit (`kit_home_window`): AUTO deals one by hash.
enum HomeLight { AUTO, OPEN, SIDES, DRAWN, BLIND, TV, COOL }
## Middle of each room-colour band of the shader's `typed_pane` for homes: amber, pale warm, cool, TV.
const HOME_AMBER := 0.30
const HOME_PALE := 0.69
const HOME_COOL := 0.81
const HOME_TV := 0.93


## A lived-in home's window at u, sill at y (absolute), the opening `h` tall and 2 * `hw` wide, in
## casements side by side of the relative widths in `sashes` ([1, 1, 1, 1], [1, 2, 1, 2]) (F,
## 2026-12-22: lit windows must read as homes, not as an office). Each sash is its own pane, all on
## one night rank, so a room comes on whole. The shader (building.gdshader lived_in_room) draws the room
## across the sashes: the lamp's pool, a bright ceiling, furniture on the sill, and what `light`
## (HomeLight, by hash when AUTO) hangs there: nothing, side curtains, drawn ones, a half-lowered
## blind, a TV, rarely a cool lamp; cloth shows pale by day. `rank` pins when it is lit (0 with the
## first lamps, 1 never; below 0 by hash) and `seed` (0..1, below 0 by hash) the lamp's warmth and the
## cloth: pass the same two for the windows of one flat. The frame shows between the sashes.
## 4 triangles + 2 a sash, + 2 with a `sill`.
func kit_home_window(u: float, y: float, h: float, hw: float, sashes: Array, frame: Color,
		glass := PAL_GLASS_DARK, rank := -1.0, light := HomeLight.AUTO, sill := false, seed := -1.0) -> void:
	var f := _face
	var deal := _hash01(u * 1.7 + 3.1, y * 0.61 + 0.7)
	var at := _hash01(y * 1.3 + 5.9, u * 0.43 + 2.3) if rank < 0.0 else rank
	var state := light
	if state == HomeLight.AUTO:
		state = HomeLight.OPEN if deal < 0.32 else (HomeLight.SIDES if deal < 0.60
				else (HomeLight.DRAWN if deal < 0.77 else (HomeLight.BLIND if deal < 0.90
				else (HomeLight.TV if deal < 0.95 else HomeLight.COOL))))
	_reel_tag["look"] = state
	_kquad(u - hw - 0.07, u + hw + 0.07, y - 0.07, y + h + 0.07, f + 0.03, frame)
	var total := 0.0
	for part: float in sashes:
		total += part
	var head := y + h - minf(0.12, h * 0.1)
	var last := sashes.size() - 1
	var pick := HOME_TV if state == HomeLight.TV else (HOME_COOL if state == HomeLight.COOL else HOME_PALE)
	var own := _hash01(u * 3.7 + 1.9, y * 0.83 + 4.1) if seed < 0.0 else seed
	# The room's code for the shader, in the pane's height, which a pane doesn't use: -100 - (kind + seed).
	var room := -100.0 - (float(state - HomeLight.OPEN) + clampf(own, 0.02, 0.98))
	# The street lamps' wash and the night sky's lift read a wall's height from uv.y, so the pane keeps
	# its whole metres up there and its own bottom-to-top runs in the fraction, 0.25 to 0.75.
	var up := floorf(y - _g)
	var out := Vector3(_b.x, 0.0, _b.y)
	var keep := _mode
	var edge := u - hw
	for k in sashes.size():
		var next := edge + 2.0 * hw * float(sashes[k]) / maxf(total, 0.01)
		var from := edge + (0.0 if k == 0 else 0.035)
		var to := next - (0.0 if k == last else 0.035)
		var a := _w(from, f + 0.055)
		var b := _w(to, f + 0.055)
		var q0 := (from - u + hw) / (2.0 * hw)
		var q1 := (to - u + hw) / (2.0 * hw)
		_mode = _reel_pane(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(a.x, head, a.y), pack_pane(0, at, pick))
		_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b.x, head, b.y), Vector3(a.x, head, a.y), out, glass,
				Vector2(q0, up + 0.25), Vector2(q1, up + 0.25), Vector2(q1, up + 0.75), Vector2(q0, up + 0.75), room)
		edge = next
	_mode = keep
	_kquad(u - hw, u + hw, head, y + h, f + 0.055, KIT_SHADE)
	if sill:
		_kquad(u - hw - 0.14, u + hw + 0.14, y - 0.15, y - 0.07, f + 0.105, frame.lerp(Color.WHITE, 0.35))


## A home window (`kit_home_window`, same `sashes`, `glass` and `rank`) in a surround that really stands
## `proud` out of the wall: jambs, head and sill are blocks, so the row reads from along the street, where
## a flat frame vanishes (Mokotowska, 2026-12-23). A `hood` over 0 adds a cornice block that deep on the head.
## Under 5 cm `proud` only the sill is drawn. 34 triangles + 2 a sash, + 8 with a hood.
func kit_proud_window(u: float, y: float, h: float, hw: float, sashes: Array, frame: Color, glass: Color,
		trim: Color, proud := 0.09, hood := 0.0, rank := -1.0) -> void:
	kit_home_window(u, y, h, hw, sashes, frame, glass, rank)
	var bar := y + h * 0.68
	_kquad(u - hw, u + hw, bar - 0.03, bar + 0.03, _face + 0.08, frame)
	kit_proud_block(u - hw - 0.21, u + hw + 0.21, proud + 0.06, y - 0.2, y - 0.07, trim, 1)
	if proud < 0.05:
		return
	for side: float in [-1.0, 1.0]:
		var c := u + side * (hw + 0.14)
		kit_proud_block(c - 0.07, c + 0.07, proud, y - 0.07, y + h + 0.07, trim)
	kit_proud_block(u - hw - 0.21, u + hw + 0.21, proud + 0.02, y + h + 0.07, y + h + 0.32, trim, -1)
	if hood > 0.0:
		kit_proud_block(u - hw - 0.4, u + hw + 0.4, hood, y + h + 0.32, y + h + 0.48, trim.lightened(0.06), -1)


## A block standing `proud` out of the face from u0 to u1: its front and both cheeks, and its top (`lid` 1)
## or its underside (`lid` -1), whichever the street can see. 6 triangles, 8 with a lid (a box: 10).
func kit_proud_block(u0: float, u1: float, proud: float, y0: float, y1: float, col: Color, lid := 0) -> void:
	var keep := _mode
	_mode = M_STONE
	var back := _face
	var front := _face + proud
	_kquad(u0, u1, y0, y1, front, col)
	_wall(_w(u0, back), _w(u0, front), y0, y1, -_a, col)
	_wall(_w(u1, back), _w(u1, front), y0, y1, _a, col)
	if lid != 0:
		var y := y1 if lid > 0 else y0
		var a := _w(u0, back)
		var b := _w(u1, back)
		var c := _w(u1, front)
		var d := _w(u0, front)
		_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y), Vector3(d.x, y, d.y), Vector3.UP * lid,
				col.darkened(0.08) if lid > 0 else col.darkened(0.3))
	_mode = keep


## A band of shade on the face from u0 to u1, `h` tall with its top at y (absolute): what a
## cornice, a balcony slab or an overhang throws on the wall under it. `wall` is the wall's colour.
func kit_shade(u0: float, u1: float, y: float, h: float, wall: Color, proud := 0.03) -> void:
	_kquad(u0, u1, y - h, y, _face + proud, wall.darkened(0.3))


## A balcony run from u0 to u1 on the storey whose floor is at y (absolute), `depth` out of the
## face: one slab 0.18 thick with its soffit, the shade it throws on the wall under it, and one
## balustrade 1.05 high on the front and both ends: `GLASS` pale panels under a thin top rail,
## `SOLID` a plaster or panel parapet with a coping line (bars when it is dark), `SCREEN` a row of dark bars, or `PICKET`
## open metalwork with individual uprights, or `STONE_BALUSTERS` with shaped stone supports.
## `rail` is the balustrade's colour, `slab` the slab's
## edge. 20 triangles, plus up to six and two per upright for `PICKET`. `PICKETS` is open bars
## at 0.25 m intervals with a thin handrail.
func kit_balcony_run(u0: float, u1: float, y: float, kind: Rail, rail: Color, slab: Color,
		depth := 1.2, wall := Color(0, 0, 0, 0)) -> void:
	var v0 := _face + 0.01
	var vf := v0 + depth
	_kbox(u0, u1, v0, vf, y - 0.18, y, slab)
	if wall.a > 0.0:
		var pickets := kind == Rail.PICKET
		kit_shade(u0, u1, y - 0.18, 0.29 if pickets else 0.45, wall, 0.055 if pickets else 0.03)
	if kind == Rail.IRON or kind == Rail.RAKED_WIRE:
		_kit_open_rail(u0, u1, y, vf, rail, kind == Rail.RAKED_WIRE)
		return
	var top := y + 1.05
	# A dark balustrade is bars, never a plate: closed, it read as a black box on the wall by day and by night
	# (F, 2026-12-31).
	if kind == Rail.SCREEN or (kind == Rail.SOLID and rail.get_luminance() < RAIL_DARK):
		_kit_veil(u0, u1, y, top, v0, vf, rail, wall)
		return
	if kind == Rail.PICKETS:
		var n := maxi(2, roundi((u1 - u0) / 0.25))
		for k in n + 1:
			var u := lerpf(u0, u1, float(k) / n)
			_kquad(u - 0.024, u + 0.024, y, top, vf, rail)
		_kquad(u0 - 0.025, u1 + 0.025, top - 0.048, top + 0.016, vf + 0.03, rail)
		for end: float in [u0, u1]:
			var normal := -_a if end == u0 else _a
			_wall(_w(end, v0), _w(end, vf), top - 0.048, top + 0.016, normal, rail)
			var count := maxi(1, roundi(depth / 0.25))
			for k in range(1, count):
				var v := lerpf(v0, vf, float(k) / count)
				_wall(_w(end, v - 0.024), _w(end, v + 0.024), y, top - 0.048, normal, rail)
		return
	var body := rail
	if kind == Rail.GLASS:
		body = rail.lerp(Color.WHITE, 0.25)
	var keep := _mode
	_mode = M_STONE
	var a := _w(u0, vf)
	var b := _w(u1, vf)
	var a0 := _w(u0, v0)
	var b0 := _w(u1, v0)
	if kind == Rail.STONE_BALUSTERS:
		_stone_baluster_panel(a, b, _b, y, rail)
		_stone_baluster_panel(a0, a, -_a, y, rail)
		_stone_baluster_panel(b, b0, _a, y, rail)
		_mode = keep
		return
	if kind == Rail.PICKET:
		_picket_panel(a, b, _b, y, top, rail)
		_picket_panel(a0, a, -_a, y, top, rail)
		_picket_panel(b, b0, _a, y, top, rail)
		_mode = keep
		return
	_wall(a, b, y, top, _b, body)
	_wall(a0, a, y, top, -_a, body.darkened(0.08))
	_wall(b, b0, y, top, _a, body.darkened(0.08))
	_mode = keep
	# the top rail or coping: one bright or dark line that draws the balcony's edge
	var line := PAL_ALUMINIUM if kind == Rail.GLASS else (rail.lightened(0.18) if kind == Rail.SOLID else rail.darkened(0.3))
	_kquad(u0, u1, top - 0.07, top, vf + 0.03, line)


## Below this luminance a `Rail.SOLID` balustrade is drawn as bars too.
const RAIL_DARK := 0.36
## m between the bars of a `SCREEN` and half a bar's width: few and broad enough to stay bars from the street.
const VEIL_STEP := 0.55
const VEIL_HALF := 0.04
## m over the site's ground from where the bars are a plate in the colour bars and wall give together: up there a bar is
## thinner than a pixel, and bars on every floor put eleven houses over their triangle budget.
const VEIL_HIGH := 6.5
const VEIL_WALL := Color("#b9b3a8")  # where a call names no wall
## Sites with no room for bars in their triangle budget (check_mesh_quality.gd): the plate on every floor.
const PLATE_SITES := {
	"aleje21_33": true, "babka": true, "bazar_polna": true, "brzeska_west_south": true,
	"inzynierska_east_listopada": true, "jamnik": true, "listopada_east": true, "marszalkowska_87": true,
	"neofilologii": true, "niecala_blok": true, "pokorna2": true, "radoslawa_osiedle": true,
	"restaura_gorskiego": true, "sf_bankowy_solidarnosci_2129": true, "sf_centrum_blocks_75": true, "solec_residence": true, "stalowa_north": true, "stalowa_south_east": true,
	"targowa_east": true,
}


## Whether a dark rail at height `y` is a plate in the bars' and the wall's shared colour instead of bars.
func _veil_plate(y: float) -> bool:
	return y - _g > VEIL_HIGH or PLATE_SITES.has(str(_r2.get("site", "")))


## What a dark rail of bars looks like from too far to see them.
static func _veil_far(rail: Color, wall: Color) -> Color:
	return rail.lerp(wall if wall.a > 0.0 else VEIL_WALL, 0.68)


## A `SCREEN`'s three sides: a handrail and upright bars with the wall and glass between them (22 triangles on a balcony of
## 3 m), or high up a handrail over a plate (8).
func _kit_veil(u0: float, u1: float, y: float, top: float, v0: float, vf: float, rail: Color, wall: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var corners := [_w(u0, v0), _w(u0, vf), _w(u1, vf), _w(u1, v0)]
	var outs := [-_a, _b, _a]
	var far := _veil_plate(y)
	if far:
		_kquad(u0, u1, top - 0.08, top, vf + 0.03, rail)
	for i in 3:
		var a: Vector2 = corners[i]
		var b: Vector2 = corners[i + 1]
		if far:
			_wall(a, b, y, top, outs[i], _veil_far(rail, wall))
			continue
		_wall(a, b, top - 0.08, top, outs[i], rail)
		var count := maxi(1, roundi(a.distance_to(b) / VEIL_STEP))
		var half := (b - a).normalized() * VEIL_HALF
		for k in count:
			var at := a.lerp(b, (k + 0.5) / count)
			_wall(at - half, at + half, y, top - 0.08, outs[i], rail)
	_mode = keep


## Thin pickets and two rails keep the wall and glass visible behind an iron balcony.
## Raked braces and a fine upper wire make the taller black safety screen.
func _kit_open_rail(u0: float, u1: float, y: float, front: float, rail: Color, raked: bool) -> void:
	var height := 0.77 if raked else 0.94
	_kquad(u0, u1, y + height - 0.055, y + height, front, rail)
	_kquad(u0, u1, y + 0.10, y + 0.145, front, rail)
	var bars := maxi(1, roundi((u1 - u0) / 0.29))
	for i in bars + 1:
		var u := lerpf(u0, u1, float(i) / bars)
		_kquad(u - 0.019, u + 0.019, y + 0.145, y + height - 0.055, front, rail)
	if raked:
		_kquad(u0, u1, y + 2.48, y + 2.52, front + 0.43, rail)
		var spans := maxi(1, roundi((u1 - u0) / 3.48))
		for i in spans + 1:
			var u := lerpf(u0 + 0.025, u1 - 0.025, float(i) / spans)
			var foot := _w(u, front - 0.025)
			var top := _w(u, front + 0.43)
			_beam(Vector3(foot.x, y - 0.05, foot.y), Vector3(top.x, y + 2.5, top.y), 0.043, rail, false)
	else:
		for u in [u0, u1]:
			var foot := _w(u, _face + 0.01)
			var end := _w(u, front)
			_beam(Vector3(foot.x, y + height, foot.y), Vector3(end.x, y + height, end.y),
					0.055, rail, false)


## One edge of the open balcony rail, with a continuous handrail and a row of thin uprights.
func _picket_panel(a: Vector2, b: Vector2, out: Vector2, y: float, top: float, colour: Color) -> void:
	_wall(a, b, top - 0.07, top, out, colour)
	_wall(a, b, y + 0.10, y + 0.145, out, colour)
	var count := maxi(1, roundi(a.distance_to(b) / 0.22))
	var edge := (b - a).normalized() * 0.026
	for i in count:
		var at := a.lerp(b, (float(i) + 0.5) / float(count))
		_wall(at - edge, at + edge, y + 0.145, top - 0.07, out, colour)


## Short stone rails carry a solid coping and turned balusters with daylight between them.
func _stone_baluster_panel(a: Vector2, b: Vector2, out: Vector2, y: float, colour: Color) -> void:
	_wall(a, b, y + 0.04, y + 0.22, out, colour.darkened(0.07))
	_wall(a, b, y + 0.82, y + 1.03, out, colour)
	var count := maxi(1, roundi(a.distance_to(b) / 0.40))
	var axis := (b - a).normalized()
	var normal := Vector3(out.x, 0.0, out.y)
	for i in count:
		var p := a.lerp(b, (float(i) + 0.5) / float(count))
		var left := p - axis * 0.10
		var right := p + axis * 0.10
		var waist_l := p - axis * 0.055
		var waist_r := p + axis * 0.055
		_quad(Vector3(left.x, y + 0.22, left.y), Vector3(right.x, y + 0.22, right.y),
				Vector3(waist_r.x, y + 0.58, waist_r.y), Vector3(waist_l.x, y + 0.58, waist_l.y), normal, colour)
		_quad(Vector3(waist_l.x, y + 0.58, waist_l.y), Vector3(waist_r.x, y + 0.58, waist_r.y),
				Vector3(right.x, y + 0.82, right.y), Vector3(left.x, y + 0.82, left.y), normal, colour)


## A shallow half-elliptic stone slab with an open iron rail, for a single curved balcony.
## Five facets share one slab. Cost follows the pickets along the curve.
func kit_curved_balcony_run(u: float, y: float, hw: float, depth: float, rail: Color, slab: Color) -> void:
	var arc := PackedVector2Array()
	for index in 6:
		var angle := PI * float(index) / 5.0
		arc.append(_w(u - cos(angle) * hw, _face + 0.02 + sin(angle) * depth))
	_prism(arc, y - 0.22, y, slab, slab, M_STONE, M_STONE)
	var middle := _w(u, _face)
	var keep := _mode
	_mode = M_STONE
	for index in 5:
		var a := arc[index]
		var b := arc[index + 1]
		_picket_panel(a, b, ((a + b) * 0.5 - middle).normalized(), y, y + 0.94, rail)
	_mode = keep


## A continuous glass balustrade wrapping a plan ring at `y` (absolute), `h` tall:
## reflective glass panels standing `inset` inboard of the ring edge under a slim metal cap rail.
## 4 triangles per edge of `ring` (The Form's stepped terraces, 2026-12-20).
func kit_terrace_rail(ring: PackedVector2Array, y: float, h: float, glass: Color,
		cap := PAL_ALUMINIUM, inset := 0.12, only_edges: Array = []) -> void:
	if ring.size() < 3:
		return
	var r := kit_ccw(ring)
	var line := _ring_out(r, -inset)
	var keep := _mode
	var keep_roof := _no_roof
	_no_roof = true
	_mode = M_GLASS
	for i in line.size():
		if not only_edges.is_empty() and not (i in only_edges):
			continue
		var a := line[i]
		var b := line[(i + 1) % line.size()]
		_wall(a, b, y, y + h - 0.06, _out(line, a, b), glass)
	_mode = M_STONE
	for i in line.size():
		if not only_edges.is_empty() and not (i in only_edges):
			continue
		var a := line[i]
		var b := line[(i + 1) % line.size()]
		_wall(a, b, y + h - 0.06, y + h, _out(line, a, b), cap)
	_mode = keep
	_no_roof = keep_roof


## A shop floor's glazing from u0 to u1, y0 to y1 (absolute): a pane of glass in every bay of
## about `step` metres, lit by chance at night like the rooms over it, with 0.5 m of the wall
## showing between panes as piers, and a shade line under the lintel. 2 triangles a bay + 2: the
## ground floor of a block without a shop bay box per opening. A nonnegative `late_share` keeps
## that share of bays brightly lit from dusk to dawn, with a stable distribution along each face.
func kit_shop_band(u0: float, u1: float, y0: float, y1: float, step: float, glass: Color,
		late_share := -1.0, sill_for_bay := Callable()) -> void:
	if u1 - u0 < 1.0:
		return
	var n := maxi(1, roundi((u1 - u0) / maxf(step, 1.0)))
	var bay := (u1 - u0) / float(n)
	for k in n:
		var c := u0 + bay * (float(k) + 0.5)
		var left := c - bay * 0.5 + 0.25
		var right := c + bay * 0.5 - 0.25
		var sill := float(sill_for_bay.call(Vector2(left, right), y0, y1)) if sill_for_bay.is_valid() else y0
		var pane: float
		if late_share < 0.0:
			pane = _lit(c, sill) if _night_use == Use.LEGACY or _night_use == Use.SERVICE else _retail_glass(c, sill)
		else:
			# Distribute closed bays through the run without losing the seed from this front.
			var rank := fposmod(float(k) * 0.618034 + _hash01(u0, y0), 1.0)
			var open := rank < late_share or (n == 1 and late_share >= 0.5)
			pane = _retail_glass(c, y1) if open else M_PAVILION + 0.96875
		_kquad(left, right, sill, y1, _face + 0.03, glass, pane)
	_kquad(u0, u1, y1 - 0.12, y1, _face + 0.055, KIT_SHADE)


## Shop glass. Classified fronts use the shared retail clock, while older architectural
## displays retain their palette of pavilion glass.
func _retail_glass(u: float, y: float) -> float:
	var tone := _hash01(u, y)
	if _night_use != Use.LEGACY:
		return pack_pane(PANE_RETAIL, tone * 0.5, 0.68 + tone * 0.12)
	return M_PAVILION + (0.875 if tone < 0.29 else (0.90625 if tone < 0.92 else 0.9375))


## A loggia at u on the storey whose floor is at y (absolute), 2 * `hw` wide and `h` tall: the
## recess painted as a shaded opening in the wall's colour, a glazed door-window deep in it (lit
## by chance at night, by flat after `kit_flat`), and a parapet 1.0 high across its front (`GLASS`,
## `SOLID` or `SCREEN` as `kit_balcony_run`). 10 triangles; nothing is cut into the wall.
func kit_loggia(u: float, y: float, h: float, hw: float, kind: Rail, rail: Color, wall: Color,
		glass := PAL_GLASS_DARK, recess_shade := 0.42, lights := true, sill_for_bay := Callable()) -> void:
	var f := _face
	_kquad(u - hw, u + hw, y, y + h, f + 0.03, wall.darkened(recess_shade))
	var pane := _lit_flat(u, y) if lights else pack_pane(1, 0.99, 0.5)
	var span := Vector2(u - hw * 0.62, u + hw * 0.62)
	var head := y + h - 0.35
	var sill := float(sill_for_bay.call(span, y + 0.05, head)) if sill_for_bay.is_valid() else y + 0.05
	_kquad(u - hw * 0.62, u + hw * 0.62, sill, head, f + 0.055, glass, pane)
	_kquad(u - 0.03, u + 0.03, sill, head, f + 0.08, wall.darkened(0.55))
	if kind == Rail.SCREEN or (kind == Rail.SOLID and rail.get_luminance() < RAIL_DARK):
		# bars, never a dark plate (see kit_balcony_run)
		if _veil_plate(y):
			_kquad(u - hw, u + hw, y, y + 0.94, f + 0.105, _veil_far(rail, wall))
		else:
			var count := maxi(1, roundi(hw * 2.0 / VEIL_STEP))
			for k in count:
				var at := u - hw + hw * 2.0 * (k + 0.5) / count
				_kquad(at - VEIL_HALF, at + VEIL_HALF, y, y + 0.94, f + 0.105, rail)
		_kquad(u - hw, u + hw, y + 0.92, y + 1.0, f + 0.13, rail)
		return
	var body := rail.lerp(Color.WHITE, 0.25) if kind == Rail.GLASS else rail
	_kquad(u - hw, u + hw, y, y + 1.0, f + 0.105, body)
	_kquad(u - hw, u + hw, y + 0.94, y + 1.0, f + 0.13, PAL_ALUMINIUM if kind == Rail.GLASS else body.lightened(0.18))


## A loggia that is a real hole: the cheeks and the back wall of a recess from u0 to u1 and y0 to
## y1 (absolute), from the wall's plane at `front` in to `back` (both v), with a glazed door-window in
## `frame` to the right on the back wall, its night light in `pane` (`_lit_flat`). The caller leaves
## the opening in its wall and draws the floor and the ceiling (the boxes over and under it at
## Karowa 18a). For a block whose dark gaps are its look from above; elsewhere `kit_loggia`. 10 triangles.
func kit_deep_loggia(u0: float, u1: float, y0: float, y1: float, front: float, back: float, recess: Color,
		frame: Color, glass: Color, pane: float, sill_for_bay := Callable()) -> void:
	var keep := _mode
	_mode = M_STONE
	_wall(_w(u0, back), _w(u1, back), y0, y1, _b, recess, u0)
	_wall(_w(u0, back), _w(u0, front), y0, y1, _a, recess, u0)
	_wall(_w(u1, front), _w(u1, back), y0, y1, -_a, recess, u1)
	var sill := y0 + 0.2
	var head := y1 - 0.15
	if sill_for_bay.is_valid() and u1 - u0 > 1.1:
		sill = float(sill_for_bay.call(Vector2(u0 + 0.9, u1 - 0.2), sill, head))
	_kquad(u0 + 0.8, u1 - 0.1, y0 + 0.1 + (sill - (y0 + 0.2)), y1 - 0.05, back + 0.04, frame)
	_kquad(u0 + 0.9, u1 - 0.2, sill, head, back + 0.09, glass, pane)
	_mode = keep


## A warm-lined recessed loggia at u on the storey whose floor is at y (absolute), 2 * `hw` wide
## and `h` tall: a recess backing in `lining` with a shaded top soffit, floor-to-ceiling glazing in
## a `frame` split into `panes` leaves (lit by flat after `kit_flat`), and a flush 1.02 m
## balustrade (`GLASS`, `SOLID` or `SCREEN`) with its top rail. 12 triangles + 2 per mullion
## (`panes - 1`); flat layers 2.5 cm apart, never cut into the wall (19. Dzielnica, 2026-12-20).
func kit_framed_loggia(u: float, y: float, h: float, hw: float, lining: Color, frame: Color,
		rail: Color, glass := PAL_GLASS_DARK, panes := 2, kind := Rail.GLASS, lights := true) -> void:
	var f := _face
	var soffit_h := clampf(h * 0.16, 0.24, 0.42)
	var win_top := y + h - soffit_h
	var win_hw := maxf(hw - clampf(hw * 0.16, 0.16, 0.34), hw * 0.65)
	var frame_t := 0.07
	_kquad(u - hw, u + hw, y, y + h, f + 0.03, lining)
	_kquad(u - hw, u + hw, win_top, y + h, f + 0.055, lining.darkened(0.32))
	_kquad(u - win_hw, u + win_hw, y + 0.04, win_top, f + 0.055, frame)
	var pane := _lit_flat(u, y) if lights else pack_pane(1, 0.99, 0.5)
	var g_hw := maxf(win_hw - frame_t, 0.15)
	_kquad(u - g_hw, u + g_hw, y + 0.04 + frame_t, win_top - frame_t, f + 0.08, glass, pane)
	var n := maxi(panes, 1)
	for k in range(1, n):
		var mu := lerpf(u - g_hw, u + g_hw, float(k) / float(n))
		_kquad(mu - 0.03, mu + 0.03, y + 0.04 + frame_t, win_top - frame_t, f + 0.105, frame)
	var rail_h := minf(1.02, h * 0.44)
	var body := rail.lerp(Color.WHITE, 0.22) if kind == Rail.GLASS else (rail.lerp(lining, 0.35) if kind == Rail.SCREEN else rail)
	_kquad(u - hw, u + hw, y, y + rail_h, f + 0.13, body)
	var top_col := PAL_ALUMINIUM if kind == Rail.GLASS else body.lightened(0.18)
	_kquad(u - hw, u + hw, y + rail_h - 0.07, y + rail_h, f + 0.155, top_col)


## A deep loggia cut into a stone lattice, at u on the storey whose floor is at y (absolute),
## 2 * `hw` wide and `h` tall (one bay or a merged wide bay): the opening shows its `reveal` stone
## as cheeks `cheek` m wide at both sides and as a deep soffit band across its top (the `soffit`
## share of h, a shade darker: the ceiling of a deep recess read from the street), floor-to-
## ceiling glazing in pale `frame`s between them split into `panes` leaves (lit by flat after
## `kit_flat`), and a clear glass balustrade the full width (`rail`, pale, the room greyed through
## it) with a thin aluminium top rail. Unlike `kit_framed_loggia` (a framed window in a lined
## niche), the opening here is light and warm, so the front reads as a lattice of deep openings,
## not as dark windows (Kolejowa 43, 2026-12-20). 12 triangles + 2 per mullion (`panes - 1`);
## Flat layers 2.5 cm apart by default. With a positive depth, the caller leaves the
## opening in the wall and the kit draws its reveals, floor and ceiling.
func kit_lattice_loggia(u: float, y: float, h: float, hw: float, reveal: Color, frame: Color,
		rail: Color, glass := PAL_GLASS_DARK, panes := 2, cheek := 0.3, soffit := 0.28,
		lights := true, depth := 0.0) -> void:
	var f := _face - depth
	if depth > 0.0:
		var left := u - hw
		var right := u + hw
		var ring := kit_ccw(PackedVector2Array([_w(left, f), _w(right, f),
			_w(right, _face), _w(left, _face)]))
		_wall(_w(left, f), _w(left, _face), y, y + h, _a, reveal)
		_wall(_w(right, _face), _w(right, f), y, y + h, -_a, reveal.darkened(0.20))
		var keep_roof := _no_roof
		_no_roof = true
		_cap(ring, y, reveal)
		_soffit(ring, y + h, reveal.darkened(0.25))
		_no_roof = keep_roof
	var c := clampf(cheek, 0.05, hw * 0.4)
	var top := y + h - clampf(h * soffit, 0.2, h * 0.45)
	var frame_t := 0.06
	_kquad(u - hw, u + hw, y, y + h, f + 0.03, reveal)
	_kquad(u - hw, u + hw, top, y + h, f + 0.055, reveal.darkened(0.16))
	_kquad(u - hw + c, u + hw - c, y, top, f + 0.055, frame)
	var pane := _lit_flat(u, y) if lights else pack_pane(1, 0.99, 0.5)
	var g0 := u - hw + c + frame_t
	var g1 := u + hw - c - frame_t
	_kquad(g0, g1, y + frame_t, top - frame_t, f + 0.08, glass, pane)
	var n := maxi(panes, 1)
	for k in range(1, n):
		var mu := lerpf(g0, g1, float(k) / float(n))
		_kquad(mu - 0.035, mu + 0.035, y + frame_t, top - frame_t, f + 0.105, frame)
	var rail_h := minf(1.0, h * 0.4)
	_kquad(u - hw, u + hw, y, y + rail_h, _face + 0.13, rail)
	_kquad(u - hw, u + hw, y + rail_h - 0.06, y + rail_h, _face + 0.155, PAL_ALUMINIUM)


## Stacked panel-block loggias. One backing wall and full-height returns share the 0.95 m
## recess across the floors. Large panes and solid panels keep the group legible from above.
## The caller supplies the plinth and roof. `side_windows` alternates in an adjacent pane.
func kit_panel_loggias(width: float, base: float, floors: int, storey: float, bays: int,
		wall: Color, rail: Color, glass: Color, side_windows: bool) -> void:
	var top := base + floors * storey
	var pitch := (width - 1.2) / bays
	var front := _face
	var back := front - 0.95
	var recess := wall.darkened(0.31)
	var keep := _mode
	_mode = M_STONE
	_kquad(0.0, width, base, top, back, recess)
	kit_flat(pitch, true)
	var edge := 0.0
	for bay in bays:
		var left := 0.6 + (bay + 0.12) * pitch
		var right := left + 0.54 * pitch
		_kquad(edge, left, base, top, front, wall)
		_wall(_w(left, back), _w(left, front), base, top, _a, recess)
		_wall(_w(right, front), _w(right, back), base, top, -_a, recess.darkened(0.10))
		var mid := 0.5 * (left + right)
		for floor in floors:
			var y := base + floor * storey
			var pane := _lit_flat(mid - 0.6, y + 1.0)
			_kquad(left + 0.22, right - 0.22, y + 0.84, y + storey - 0.45, back + 0.06, glass, pane)
			_kquad(left + 0.06, right - 0.06, y + 0.27, y + 1.07, front + 0.06, rail)
			if side_windows and bay % 2 == 0:
				_kquad(right + 0.21, right + 0.34 * pitch, y + 1.11, y + storey - 0.48, front + 0.06, glass, pane)
		edge = right
	_kquad(edge, width, base, top, front, wall)
	var deck := PackedVector2Array([_w(0.06, back), _w(width - 0.06, back),
		_w(width - 0.06, front + 0.12), _w(0.06, front + 0.12)])
	for floor in floors:
		var y := base + floor * storey
		_kquad(0.06, width - 0.06, y, y + 0.25, front + 0.12, wall.lightened(0.13))
		_cap(deck, y + 0.25, wall.darkened(0.20))
	_mode = keep


## One panel-block loggia column, with full-height cheeks and a lit pane behind each solid rail.
## The caller leaves this strip open between the base and the wall above the last storey.
func kit_panel_loggia_stack(u0: float, u1: float, y0: float, floors: int, storey: float,
		depth: float, wall: Color, frame: Color, rail: Color, ground_sill := Callable()) -> void:
	var front := _face
	var back := maxf(-0.26, front - depth)
	var top := y0 + floors * storey
	var recess := wall.darkened(0.30)
	_wall(_w(u0, back), _w(u1, back), y0, top, _b, recess, u0)
	_wall(_w(u0, back), _w(u0, front), y0, top, _a, recess, u0)
	_wall(_w(u1, front), _w(u1, back), y0, top, -_a, recess, u1)
	var deck := PackedVector2Array([_w(u0, back), _w(u1, back), _w(u1, front), _w(u0, front)])
	_soffit(deck, top, recess.darkened(0.12))
	for i in floors:
		var y := y0 + i * storey
		_cap(deck, y + 0.26, recess)
		_kquad(u0, u1, y, y + 0.26, front, wall.lightened(0.11))
		var sill := y + 0.53
		var head := y + storey - 0.35
		if i == 0 and ground_sill.is_valid():
			sill = float(ground_sill.call(Vector2(u0 + 0.32, u1 - 0.32), sill, head))
		_kquad(u0 + 0.24, u1 - 0.24, y + 0.45 + (sill - (y + 0.53)), y + storey - 0.27, back + 0.06, frame)
		_kquad(u0 + 0.32, u1 - 0.32, sill, head, back + 0.09, PAL_GLASS_DARK, _lit_flat((u0 + u1) * 0.5, sill))
		_kquad(u0 + 0.06, u1 - 0.06, y + 0.26, y + 1.10, front + 0.06, rail)


# --- lean parts II (2026-11-28): Warsaw's building types in flat layers --------------------------
# The tenement, the socialist-realist block, the PRL panel block, the curtain-wall office, the
# shop floor and the roof each get the few parts that say which they are, by the rules of the
# lean parts above: flat quads 2.5 cm apart, never through `_wall`, no new material, 2 to 24
# triangles a part (docs/design/facade-kit.md section 3, "Lean parts II"; the archetype table in
# section 9 says which parts make which kind of building).

## Heads of `kit_tenement_window`: none; a flat lintel block; a lintel under a cornice line; a
## lintel, cornice and a triangular pediment; a round arch of glass in a round surround; a deep
## recessed round arch with continuous glass, shaded reveal and shadowed sill; a projecting
## square hood on two stone brackets; a plain projecting hood under sheet metal, in the colour `cap`.
enum Head { NONE, LINTEL, HOOD, GABLE, ARCH, ARCH_HOOD, BRACKET_HOOD, SEGMENTAL, METAL_HOOD, LEAN_BRACKET_HOOD }


## One diagonal bar quad on the current front from (u0, y0) to (u1, y1), half-width `hw`, at `v`.
func _kdiag(u0: float, y0: float, u1: float, y1: float, hw: float, v: float, col: Color) -> void:
	var du := u1 - u0
	var dy := y1 - y0
	var length := sqrt(du * du + dy * dy)
	if length < 0.01:
		return
	var pu := -dy / length * hw
	var py := du / length * hw
	_ktri(u0 - pu, y0 - py, u1 - pu, y1 - py, u1 + pu, y1 + py, v, col)
	_ktri(u0 - pu, y0 - py, u1 + pu, y1 + py, u0 + pu, y0 + py, v, col)


## One flat triangle on the current front through three (u, y) points, `v` out of the frame's
## line, facing out, in material `mode`. The lean parts' pediments and arches.
func _ktri(u0: float, y0: float, u1: float, y1: float, u2: float, y2: float, v: float, col: Color,
		mode := M_STONE, front := true) -> void:
	var keep := _mode
	_mode = mode
	var a := _w(u0, v)
	var b := _w(u1, v)
	var c := _w(u2, v)
	var normal := _b if front else -_b
	_tri(Vector3(a.x, y0, a.y), Vector3(b.x, y1, b.y), Vector3(c.x, y2, c.y), Vector3(normal.x, 0.0, normal.y), col,
			Vector2(u0, y0 - _g), Vector2(u1, y1 - _g), Vector2(u2, y2 - _g), maxf(y0, maxf(y1, y2)) - _g)
	_mode = keep


## A quad on the current front between two heights at each end (a trapezoid): (u0, y0a..y1a) to
## (u1, y0b..y1b), `v` out of the frame's line, facing out, or in with `front` false.
func _ktrap(u0: float, y0a: float, y1a: float, u1: float, y0b: float, y1b: float, v: float, col: Color,
		front := true) -> void:
	if y1a - y0a > 0.002:
		_ktri(u0, y0a, u1, y0b, u0, y1a, v, col, M_STONE, front)
	if y1b - y0b > 0.002:
		_ktri(u1, y0b, u1, y1b, u0, y1a, v, col, M_STONE, front)


## A flat stone band around an arch from its foot y0 over the springing. The projection clears the wall.
func kit_archivolt(u: float, y0: float, spring: float, rad: float, w: float, proud: float, col: Color, segs := 6) -> void:
	var v := _face + proud
	for s: float in [-1.0, 1.0]:
		_kquad(u + s * (rad + w * 0.5) - w * 0.5, u + s * (rad + w * 0.5) + w * 0.5, y0, spring, v, col)
	for k in segs:
		var a0 := PI * k / segs
		var a1 := PI * (k + 1) / segs
		var i0 := Vector2(u + cos(a0) * rad, spring + sin(a0) * rad)
		var i1 := Vector2(u + cos(a1) * rad, spring + sin(a1) * rad)
		var o0 := Vector2(u + cos(a0) * (rad + w), spring + sin(a0) * (rad + w))
		var o1 := Vector2(u + cos(a1) * (rad + w), spring + sin(a1) * (rad + w))
		_ktri(i0.x, i0.y, o0.x, o0.y, o1.x, o1.y, v, col)
		_ktri(i0.x, i0.y, o1.x, o1.y, i1.x, i1.y, v, col)


## The two cheeks of an opening from y0 to y1, `depth` back from the face.
func kit_arch_jambs(u: float, hw: float, y0: float, y1: float, depth: float, col: Color) -> void:
	_mode = M_STONE
	for s: float in [-1.0, 1.0]:
		var f := _w(u + s * hw, _face)
		var b := _w(u + s * hw, _face - depth)
		_quad(Vector3(f.x, y0, f.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(f.x, y1, f.y),
				Vector3(_a.x, 0.0, _a.y) * -s, col,
				Vector2(0.0, y0 - _g), Vector2(depth, y0 - _g), Vector2(depth, y1 - _g), Vector2(0.0, y1 - _g), y1 - _g)


## A wrought-iron bracket and hooded lamp. The ties reach back into the stone at `at`.
func kit_bracket_lantern(at: Vector2, out: Vector2, y: float, glass: Color, glass_base := 0.60) -> void:
	kit_front(at + out * 0.02, at + out * 2.0)
	var p := func(u: float, h: float) -> Vector3:
		var q := _w(u, 0.0)
		return Vector3(q.x, y + h, q.y)
	_beam(p.call(0.1, -0.15), p.call(0.1, 1.95), 0.07, PAL_IRON)
	for h: float in [0.15, 1.45]:
		_beam(p.call(-0.06, h), p.call(0.16, h), 0.12, PAL_IRON)
	var arm := [Vector2(0.1, 0.2), Vector2(0.5, 0.62), Vector2(0.85, 1.22), Vector2(1.25, 1.45), Vector2(1.45, 1.12)]
	for i in arm.size() - 1:
		_beam(p.call(arm[i].x, arm[i].y), p.call(arm[i + 1].x, arm[i + 1].y), 0.065, PAL_IRON)
	# Scrolls: the big one inside the arm, a small one on the wall rod.
	for s: Array in [[0.48, 1.18, 0.3, 9], [0.3, 1.72, 0.17, 7]]:
		for k in int(s[3]):
			var a0 := TAU * 1.2 * k / float(s[3])
			var a1 := TAU * 1.2 * (k + 1) / float(s[3])
			var r0 := float(s[2]) * (1.0 - 0.55 * k / float(s[3]))
			var r1 := float(s[2]) * (1.0 - 0.55 * (k + 1) / float(s[3]))
			_kdiag(float(s[0]) + cos(a0) * r0, y + float(s[1]) + sin(a0) * r0, float(s[0]) + cos(a1) * r1, y + float(s[1]) + sin(a1) * r1, 0.024, 0.0, PAL_IRON)
	var lamp := _w(1.45, 0.0)
	_frustum(_circle(lamp, 0.27, 5), y + 0.86, _circle(lamp, 0.07, 5), y + 1.14, PAL_IRON)
	var keep := _mode
	_mode = M_STONE if lights_out else M_LAMP
	_frustum(_circle(lamp, 0.1, 5), y + glass_base, _circle(lamp, 0.19, 5), y + 0.86, glass, Color(0, 0, 0, 0))
	_soffit(_circle(lamp, 0.1, 5), y + glass_base, glass)
	_mode = keep


## A shallow oculus, with a stone ring around a dark six-sided pane.
func kit_hex_oculus(u: float, y: float, r: float, trim: Color, glass: Color) -> void:
	for ring: Array in [[r + 0.13, 0.04, trim], [r, 0.07, glass]]:
		for k in 6:
			var a0 := TAU * k / 6.0
			var a1 := TAU * (k + 1) / 6.0
			_ktri(u, y, u + cos(a0) * float(ring[0]), y + sin(a0) * float(ring[0]),
					u + cos(a1) * float(ring[0]), y + sin(a1) * float(ring[0]), _face + float(ring[1]), ring[2])


## Round-headed glazing in a built reveal: sit the pane behind its lattice and the stone face.
func kit_arch_glass(u: float, y0: float, spring: float, hw: float, proud: float, col: Color,
		mode := M_STONE) -> void:
	_arch_panel(_w(u, _face), _a, _b, hw, y0, spring, col, proud, mode)


## The wall over a row of round arches, really cut: spandrels from `spring` to `top` between u0 and
## u1 with a half-round opening of radius `rad` over each u of `centres`, its front on the face, the
## curved soffits `depth` deep behind it, and the rear face with `back` (an open gallery seen from
## both sides). What carries it (piers, columns) is the caller's.
func kit_arch_wall(centres: Array, u0: float, u1: float, spring: float, top: float, rad: float,
		depth: float, col: Color, soffit: Color, segs := 4, back := false) -> void:
	var sides: Array[bool] = [true]
	if back:
		sides.append(false)
	for front: bool in sides:
		var v := _face if front else _face - depth
		var left := u0
		for c: float in centres:
			if c - rad - left > 0.01:
				_ktrap(left, spring, top, c - rad, spring, top, v, col, front)
			for k in segs:
				var a0 := PI - PI * k / segs
				var a1 := PI - PI * (k + 1) / segs
				_ktrap(c + cos(a0) * rad, spring + sin(a0) * rad, top,
						c + cos(a1) * rad, spring + sin(a1) * rad, top, v, col, front)
			left = c + rad
		if u1 - left > 0.01:
			_ktrap(left, spring, top, u1, spring, top, v, col, front)
	var keep := _mode
	_mode = M_STONE
	for c: float in centres:
		for k in segs:
			var a0 := PI * k / segs
			var a1 := PI * (k + 1) / segs
			var am := (a0 + a1) * 0.5
			var p0 := Vector2(c + cos(a0) * rad, spring + sin(a0) * rad)
			var p1 := Vector2(c + cos(a1) * rad, spring + sin(a1) * rad)
			var f0 := _w(p0.x, _face)
			var f1 := _w(p1.x, _face)
			var b0 := _w(p0.x, _face - depth)
			var b1 := _w(p1.x, _face - depth)
			_quad(Vector3(f0.x, p0.y, f0.y), Vector3(b0.x, p0.y, b0.y), Vector3(b1.x, p1.y, b1.y), Vector3(f1.x, p1.y, f1.y),
					Vector3(-_a.x * cos(am), -sin(am), -_a.y * cos(am)), soffit,
					Vector2(p0.x, p0.y - _g), Vector2(p0.x, p0.y - _g), Vector2(p1.x, p1.y - _g), Vector2(p1.x, p1.y - _g), top - _g)
	_mode = keep


## An iron or leaded lozenge lattice filling a round-headed opening (foot y0, springing at `spring`,
## half width `hw`): bars both ways every `step` metres across, `rise` metres up for each metre
## across, each `bar` wide, `proud` out of the face. 2 triangles a bar.
func kit_arch_lattice(u: float, y0: float, spring: float, hw: float, step: float, rise: float, bar: float,
		proud: float, col: Color) -> void:
	var reach := (spring + hw - y0) / rise + 2.0 * hw
	var n := ceili(reach / step)
	for s: float in [-1.0, 1.0]:
		for i in range(0, n + 1):
			# the bar passes the foot line at x = c (measured in the bar's own leaning direction)
			var c := -hw - (spring + hw - y0) / rise + (i + 0.5) * step
			var p0 := Vector2.INF
			var p1 := Vector2.INF
			for k in 41:
				var x := -hw + 2.0 * hw * k / 40.0
				var y := y0 + (x - c) * rise
				var lid := spring + sqrt(maxf(hw * hw - x * x, 0.0))
				if y < y0 or y > lid:
					continue
				if p0 == Vector2.INF:
					p0 = Vector2(x, y)
				p1 = Vector2(x, y)
			if p0 != Vector2.INF and p0.distance_to(p1) > 0.12:
				_kdiag(u + s * p0.x, p0.y, u + s * p1.x, p1.y, bar * 0.5, _face + proud, col)


## Where every single light of a site that lists them is (`kit_light`): {id, at, out, w, h, arched},
## `at` the middle in world metres, `out` the way it faces. A reel plays them one by one from here, a
## check counts them; the builder is the one place that knows them. Rewritten by each build.
var site_lights: Array[Dictionary] = []
var _light_count := {}  # id stem -> how many so far
## True builds the sites that list their lights with every lamp and lit pane dark (the walls' wash
## stays): where a reel that lights the list itself starts from (`--lights-out`).
static var lights_out := false


## Forgets the lights of site `key` before it is built again.
func kit_lights_reset(key: String) -> void:
	site_lights.assign(site_lights.filter(func(l: Dictionary) -> bool: return not l["id"].begins_with(key + "/")))
	for stem: String in _light_count.keys():
		if stem.begins_with(key + "/"):
			_light_count.erase(stem)


## Lists one light of the current front: centred at u, from y0 to y1 (absolute), `hw` its half width,
## `proud` out of the face, `arched` a round head. `stem` is "site/part/kind/side"; the id adds a number.
func kit_light(stem: String, u: float, y0: float, y1: float, hw: float, proud: float, arched := false) -> void:
	var p := _w(u, _face + proud)
	var n: int = _light_count.get(stem, 0)
	_light_count[stem] = n + 1
	site_lights.append({"id": "%s/%d" % [stem, n], "at": Vector3(p.x, (y0 + y1) * 0.5, p.y),
			"out": Vector3(_b.x, 0.0, _b.y), "w": hw * 2.0, "h": y1 - y0, "arched": arched})


## A pane of light in an opening that only exists at night: a round-headed (`hw` over `spring`) or,
## with `arched` false, a square one from y0 to `spring`. By day the shader cuts it away and the dark
## glass behind it shows (M_NIGHT_LAMP). Give a dim colour: the lamp mode multiplies it by 2.4.
func kit_night_pane(u: float, y0: float, spring: float, hw: float, proud: float, col: Color, arched := true) -> void:
	var v := _face + proud
	_kquad(u - hw, u + hw, y0, spring, v, col, M_NIGHT_LAMP)
	if arched:
		for k in 4:
			var a0 := PI * k / 4.0
			var a1 := PI * (k + 1) / 4.0
			_ktri(u, spring, u + cos(a0) * hw, spring + sin(a0) * hw, u + cos(a1) * hw, spring + sin(a1) * hw, v, col, M_NIGHT_LAMP)


## A parapet cut to a silhouette: `pts` (u ascending, y absolute) from the base line y0 up, its front
## on the face and `thick` deep, both faces, the top strip in `coping` and the two ends. A scrolled
## gable, a volute running down from a post, a tower's carved crown. 6 triangles a segment.
func kit_silhouette(pts: Array[Vector2], y0: float, thick: float, col: Color, coping: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var up := Vector3.UP
	for i in pts.size() - 1:
		var p := pts[i]
		var q := pts[i + 1]
		if q.x - p.x > 0.004:
			_ktrap(p.x, y0, p.y, q.x, y0, q.y, _face, col)
			_ktrap(p.x, y0, p.y, q.x, y0, q.y, _face - thick, col, false)
		var d := (q - p).normalized()
		var f0 := _w(p.x, _face)
		var f1 := _w(q.x, _face)
		var b0 := _w(p.x, _face - thick)
		var b1 := _w(q.x, _face - thick)
		var n := Vector3(-d.y * _a.x, d.x, -d.y * _a.y)
		_quad(Vector3(f0.x, p.y, f0.y), Vector3(f1.x, q.y, f1.y), Vector3(b1.x, q.y, b1.y), Vector3(b0.x, p.y, b0.y),
				n if n.y > 0.0 or absf(d.x) < 0.01 else up, coping)
	for e: Array in [[pts[0], -1.0], [pts[pts.size() - 1], 1.0]]:
		var p: Vector2 = e[0]
		var f := _w(p.x, _face)
		var b := _w(p.x, _face - thick)
		if p.y - y0 > 0.02:
			_quad(Vector3(f.x, y0, f.y), Vector3(b.x, y0, b.y), Vector3(b.x, p.y, b.y), Vector3(f.x, p.y, f.y),
					Vector3(_a.x, 0.0, _a.y) * float(e[1]), col)
	_mode = keep


## The scrolled merlons of Szyller's viaduct along the current front: a low wall from u0 to u1 and
## `n` merlons on it, each a short post under a wider capping stone with a volute's slope on both
## sides; `every` > 0 sets a stone ball on every that many-th one. `h` is the merlons' full height.
func kit_scroll_crest(u0: float, u1: float, y: float, n: int, h: float, thick: float, col: Color, trim: Color,
		every := 0) -> void:
	var low := h * 0.32
	_kbox(u0, u1, _face - thick, _face, y, y + low, col)
	var step := (u1 - u0) / n
	var hw := minf(0.24, step * 0.2)
	for i in n:
		var u := u0 + (i + 0.5) * step
		var vm := _face - thick * 0.5
		var foot := _rect(u, vm, hw + step * 0.17, thick * 0.5 - 0.03)
		_frustum(foot, y + low, _rect(u, vm, hw - 0.04, thick * 0.5 - 0.03), y + h * 0.8, col)
		_kbox(u - hw - 0.1, u + hw + 0.1, _face - thick - 0.05, _face + 0.05, y + h * 0.8, y + h, trim)
		if every > 0 and i % every == every / 2:
			kit_finial_ball(u, vm, y + h, 0.2, col)


## A moulded cornice round a whole plan ring from y0, `h` tall and `proud` out: a sloping bed, a
## fascia and a weathered top that runs back `inset` m behind the wall under it (past a narrower
## stage standing on it). 6 triangles a corner.
func kit_moulded_cornice_ring(ring: PackedVector2Array, y0: float, h: float, proud: float, bed: Color, fascia: Color,
		top: Color, inset := 0.05) -> void:
	var keep := _mode
	_mode = M_STONE
	_frustum(_ring_out(ring, 0.05), y0, _ring_out(ring, proud), y0 + h * 0.55, bed)
	_prism(_ring_out(ring, proud), y0 + h * 0.55, y0 + h * 0.8, fascia, Color(0, 0, 0, 0), M_STONE)
	_frustum(_ring_out(ring, proud), y0 + h * 0.8, _ring_out(ring, -inset), y0 + h, top)
	_mode = keep


## A small square-headed window in a thick wall (a stair, a tower): a flat stone surround, a sill
## strip and dark glass. Set `lights` to light the pane on the current profile. 6 triangles.
func kit_slot_window(u: float, y0: float, y1: float, hw: float, trim: Color,
		glass := PAL_GLASS_DARK, lights := false) -> void:
	_kquad(u - hw - 0.14, u + hw + 0.14, y0 - 0.12, y1 + 0.16, _face + 0.04, trim)
	_kquad(u - hw - 0.2, u + hw + 0.2, y0 - 0.24, y0 - 0.1, _face + 0.08, trim)
	_kquad(u - hw, u + hw, y0, y1, _face + 0.07, glass, _lit_flat(u, y0) if lights else M_STONE)


## A flat segmental opening with a shallow masonry surround and an unlit infill.
## Use for industrial glazing, boards or blocked doors. 12 triangles plus two per mullion.
func kit_segmental_panel(u: float, y: float, spring: float, hw: float, rise: float,
		surround: Color, infill: Color, mullions := 0) -> void:
	for layer in 2:
		var half := hw + (0.13 if layer == 0 else 0.0)
		var arch := rise + (0.12 if layer == 0 else 0.0)
		var v := _face + 0.035 + layer * 0.04
		var colour := surround if layer == 0 else infill
		_kquad(u - half, u + half, y, spring, v, colour)
		for k in 4:
			var a := PI * k / 4.0
			var b := PI * (k + 1) / 4.0
			_ktri(u, spring, u + half * cos(a), spring + arch * sin(a),
					u + half * cos(b), spring + arch * sin(b), v, colour)
	for k in range(1, mullions + 1):
		var mid := u - hw + 2.0 * hw * k / (mullions + 1)
		_kquad(mid - 0.022, mid + 0.022, y, spring + rise * 0.55, _face + 0.115, surround.darkened(0.55))


## A stone ball on a parapet or a post at a local spot, its foot at y: a five-sided cup and cap, round
## from every side at the driving zoom. 25 triangles.
func kit_finial_ball(u: float, v: float, y: float, r: float, col: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var p := _w(u, v)
	_frustum(_circle(p, r * 0.5, 5), y, _circle(p, r, 5), y + r * 0.85, col)
	_frustum(_circle(p, r, 5), y + r * 0.85, _circle(p, r * 0.6, 5), y + r * 1.6, col.lightened(0.03))
	_pyramid(_circle(p, r * 0.6, 5), y + r * 1.6, y + r * 1.85, col.lightened(0.05))
	_mode = keep


## A tenement's window in flat layers at u, sill at y (absolute), glass `h` tall and 2 * `hw`
## wide: a `kit_casement` (frame, shaded lip, lit pane, `bars`, sill) in a surround band in
## `trim`, under a `head`: LINTEL a block over the surround, HOOD a block under a cornice line
## with its shade, GABLE the same under a triangular pediment, ARCH a round head of glass in a
## round surround. 14 triangles with Bars.TEE and no head, 16 LINTEL, 20 HOOD, 24 GABLE, 22 ARCH
## (the box `kit_window` spends 54 on HOODED).
func kit_tenement_window(u: float, y: float, h: float, hw: float, frame: Color, trim: Color,
		head := Head.HOOD, glass := PAL_GLASS_DARK, bars := Bars.TEE, cap := PAL_ROOF_DARK) -> void:
	var f := _face
	var top := y + h
	var w := hw + 0.23
	if head == Head.ARCH:
		# its own surround: the band stops at the springing, the round head carries on
		_kquad(u - w, u + w, y - 0.23, top, f + 0.03, trim)
		kit_casement(u, y, h, hw, frame, glass, bars, true)
		var lit := _lit_flat(u, y)
		for k in 4:
			var a0 := PI * k / 4.0
			var a1 := PI * (k + 1) / 4.0
			_ktri(u, top, u + cos(a0) * w, top + sin(a0) * w, u + cos(a1) * w, top + sin(a1) * w, f + 0.03, trim)
			_ktri(u, top + 0.07, u + cos(a0) * hw, top + 0.07 + sin(a0) * (hw - 0.07), u + cos(a1) * hw,
					top + 0.07 + sin(a1) * (hw - 0.07), f + 0.105, glass, lit)
		return
	if head == Head.ARCH_HOOD:
		# Deeply recessed round-arched window: pale arched surround, dark arched reveal, continuous
		# arched glass (no transom break at the springing), glazing bars and shadowed pale sill.
		var sw := hw + 0.20
		var rv := hw + 0.07
		var lit := _lit_flat(u, y)
		_kquad(u - sw, u + sw, y - 0.16, top, f + 0.03, trim)
		_kquad(u - rv, u + rv, y, top, f + 0.055, KIT_SHADE)
		_kquad(u - sw - 0.04, u + sw + 0.04, y - 0.26, y - 0.16, f + 0.055, trim.darkened(0.32))
		_kquad(u - hw, u + hw, y, top, f + 0.08, glass, lit)
		for k in 4:
			var a0 := PI * k / 4.0
			var a1 := PI * (k + 1) / 4.0
			_ktri(u, top, u + cos(a0) * sw, top + sin(a0) * sw, u + cos(a1) * sw, top + sin(a1) * sw, f + 0.03, trim)
			_ktri(u, top, u + cos(a0) * rv, top + sin(a0) * rv, u + cos(a1) * rv, top + sin(a1) * rv, f + 0.055, KIT_SHADE)
			_ktri(u, top, u + cos(a0) * hw, top + sin(a0) * hw, u + cos(a1) * hw, top + sin(a1) * hw, f + 0.08, glass, lit)
		var vb := f + 0.105
		var bt := 0.025
		match bars:
			Bars.MULLION:
				_kquad(u - bt, u + bt, y, top + hw * 0.9, vb, frame)
			Bars.CROSS:
				_kquad(u - bt, u + bt, y, top + hw * 0.9, vb, frame)
				_kquad(u - hw, u + hw, top - bt, top + bt, vb, frame)
			Bars.TEE:
				_kquad(u - bt, u + bt, y, top, vb, frame)
				_kquad(u - hw, u + hw, top - bt, top + bt, vb, frame)
			Bars.THIRDS:
				for s: float in [-1.0, 1.0]:
					_kquad(u + s * hw / 3.0 - bt, u + s * hw / 3.0 + bt, y, top + hw * 0.75, vb, frame)
			Bars.GRID:
				for s: float in [-1.0, 1.0]:
					_kquad(u + s * hw / 3.0 - bt, u + s * hw / 3.0 + bt, y, top + hw * 0.75, vb, frame)
				_kquad(u - hw, u + hw, y + h * 0.5 - bt, y + h * 0.5 + bt, vb, frame)
			Bars.DIAMOND:
				var y_arch := top + hw * 0.58
				var ym := (y + y_arch) * 0.5
				var dt := 0.032
				_kdiag(u - hw, y, u + hw, ym, dt, vb, frame)
				_kdiag(u + hw, y, u - hw, ym, dt, vb, frame)
				_kdiag(u - hw, ym, u + hw * 0.70, y_arch, dt, vb, frame)
				_kdiag(u + hw, ym, u - hw * 0.70, y_arch, dt, vb, frame)
		_kquad(u - sw - 0.04, u + sw + 0.04, y - 0.16, y - 0.01, f + 0.13, trim.lightened(0.08))
		return
	if head == Head.LEAN_BRACKET_HOOD:
		# Studio rows of the Academy: a thin sill and surround under a projecting hood on two short brackets.
		kit_slot_window(u, y, top, hw, frame, glass)
		kit_proud_block(u - hw - 0.25, u + hw + 0.25, 0.27, top + 0.20, top + 0.36, trim, 1)
		for side: float in [-1.0, 1.0]:
			var bracket := u + side * (hw + 0.13)
			_kquad(bracket - 0.09, bracket + 0.09, top - 0.12, top + 0.20, f + 0.10, trim.darkened(0.15))
		return
	kit_casement(u, y, h, hw, frame, glass, bars, true, trim)
	if head == Head.NONE:
		return
	if head == Head.METAL_HOOD:
		# The sheet-metal top is what shows from above (Zamek Ujazdowski, 2026-12-24).
		_kbox(u - w - 0.19, u + w + 0.19, f - 0.02, f + 0.3, top + 0.3, top + 0.46, cap)
		return
	if head == Head.BRACKET_HOOD:
		_kbox(u - w - 0.14, u + w + 0.14, f - 0.04, f + 0.34, top + 0.25, top + 0.43,
				trim.lightened(0.12))
		for side: float in [-1.0, 1.0]:
			var bracket := u + side * (hw + 0.19)
			_kbox(bracket - 0.095, bracket + 0.095, f - 0.04, f + 0.22, top - 0.10, top + 0.25,
					trim.darkened(0.14))
		return
	var pale := trim.lightened(0.1)
	_kquad(u - w - 0.06, u + w + 0.06, top + 0.23, top + 0.47, f + 0.055, pale)
	if head == Head.LINTEL:
		return
	_kquad(u - w - 0.06, u + w + 0.06, top + 0.4, top + 0.47, f + 0.08, trim.darkened(0.3))
	_kquad(u - w - 0.22, u + w + 0.22, top + 0.47, top + 0.6, f + 0.055, trim.lightened(0.18))
	if head == Head.SEGMENTAL:
		# Segmental hood (Pałac Kossakowskich's first floor, alternating with GABLE): a shallow
		# arc of stone over the cornice line. 3 triangles.
		var span := w + 0.22
		var arc: Array[Vector2] = []
		for k in 5:
			var x := -span + 2.0 * span * k / 4.0
			arc.append(Vector2(u + x, top + 0.6 + span * 0.30 * (1.0 - (x / span) * (x / span))))
		for k in range(1, 4):
			_ktri(arc[0].x, arc[0].y, arc[k].x, arc[k].y, arc[k + 1].x, arc[k + 1].y, f + 0.055, pale)
		return
	if head == Head.GABLE:
		var rise := (w + 0.22) * 0.42
		_ktri(u - w - 0.22, top + 0.6, u + w + 0.22, top + 0.6, u, top + 0.6 + rise, f + 0.055, pale)
		_ktri(u - w + 0.1, top + 0.66, u + w - 0.1, top + 0.66, u, top + 0.6 + rise - 0.16, f + 0.08, trim.darkened(0.18))


## A French balcony at u: a glazed door from the floor at y (absolute), `h` tall and 2 * `hw`
## wide (a `kit_casement` with a mullion, in a surround when `trim` is opaque), and an iron rail
## 0.95 high flat across it: top and bottom rails and three uprights in `rail`. 18 triangles
## (20 with the surround); nothing stands out of the face.
func kit_french_balcony(u: float, y: float, h: float, hw: float, frame: Color, rail: Color,
		glass := PAL_GLASS_DARK, trim := Color(0, 0, 0, 0)) -> void:
	kit_casement(u, y, h, hw, frame, glass, Bars.MULLION, false, trim)
	var v := _face + 0.155
	_kquad(u - hw - 0.08, u + hw + 0.08, y + 0.89, y + 0.95, v, rail)
	_kquad(u - hw - 0.08, u + hw + 0.08, y + 0.08, y + 0.13, v, rail)
	for s: float in [-0.66, 0.0, 0.66]:
		_kquad(u + s * hw - 0.025, u + s * hw + 0.025, y + 0.13, y + 0.89, v, rail)


## A contemporary projecting glass-and-steel French balcony at u, sill at y (absolute), window `h`
## tall and 2 * `hw` wide (Nowowiejska 37A Internat, 2026-12-20): a 2-leaf casement in a reveal,
## a slim steel shoe bar projecting 0.34 m from the face, a pale glass front guard with side glass
## returns, four horizontal brushed-steel rails and three vertical posts. 38 triangles (40 with trim).
func kit_french_balcony_glass(u: float, y: float, h: float, hw: float, frame: Color, rail: Color,
		glass := PAL_GLASS_DARK, guard := PAL_GLASS_PALE, trim := Color(0, 0, 0, 0)) -> void:
	kit_casement(u, y, h, hw, frame, glass, Bars.MULLION, false, trim)
	var f := _face
	var u0 := u - hw - 0.16
	var u1 := u + hw + 0.16
	# Slim projecting steel base shoe anchored into the wall face (0.34 m out).
	_kbox(u0 - 0.02, u1 + 0.02, f, f + 0.34, y - 0.04, y + 0.05, rail)
	# Glass guard front panel and both outward-facing glass side returns.
	var v_glass := f + 0.31
	_kquad(u0, u1, y + 0.07, y + 0.95, v_glass, guard)
	var p_li := _w(u0, f + 0.02)
	var p_lo := _w(u0, v_glass)
	var p_ri := _w(u1, f + 0.02)
	var p_ro := _w(u1, v_glass)
	var n_l := Vector3(-_a.x, 0.0, -_a.y)
	var n_r := Vector3(_a.x, 0.0, _a.y)
	_quad(Vector3(p_li.x, y + 0.06, p_li.y), Vector3(p_lo.x, y + 0.06, p_lo.y),
			Vector3(p_lo.x, y + 0.96, p_lo.y), Vector3(p_li.x, y + 0.96, p_li.y), n_l, guard)
	_quad(Vector3(p_ro.x, y + 0.06, p_ro.y), Vector3(p_ri.x, y + 0.06, p_ri.y),
			Vector3(p_ri.x, y + 0.96, p_ri.y), Vector3(p_ro.x, y + 0.96, p_ro.y), n_r, guard)
	# Brushed-steel horizontal rails (v + 2.5 cm) and vertical posts (v + 5 cm) with zero overlap.
	var v_rail := f + 0.335
	_kquad(u0 - 0.02, u1 + 0.02, y + 0.94, y + 1.01, v_rail, rail)
	_kquad(u0 - 0.02, u1 + 0.02, y + 0.66, y + 0.70, v_rail, rail)
	_kquad(u0 - 0.02, u1 + 0.02, y + 0.38, y + 0.42, v_rail, rail)
	_kquad(u0 - 0.02, u1 + 0.02, y + 0.06, y + 0.12, v_rail, rail)
	var v_post := f + 0.36
	for pu: float in [u0 + 0.03, u, u1 - 0.03]:
		_kquad(pu - 0.03, pu + 0.03, y + 0.05, y + 1.01, v_post, rail)


## An oriel (wykusz) at u from y0 to y1 (absolute), 2 * `hw` wide and `depth` out of the face:
## one box in `wall` with a darker cap, and on its front a `kit_casement` with a mullion on every
## floor of `floor` metres. 12 triangles the box + 8 a floor.
func kit_oriel(u: float, y0: float, y1: float, hw: float, wall: Color, frame: Color,
		glass := PAL_GLASS_DARK, floor := 3.0, depth := 0.9) -> void:
	var keep := _face
	_kbox(u - hw, u + hw, keep + 0.01, keep + depth, y0, y1, wall)
	_face = keep + depth
	for k in maxi(1, floori((y1 - y0) / floor)):
		kit_casement(u, y0 + floor * k + 0.85, minf(1.6, floor - 1.3), maxf(hw - 0.4, 0.3), frame, glass, Bars.MULLION, false)
	_face = keep


## One storey of a shallow bowed oriel. Three window faces follow the curve, with stone returns
## at the wall. Consecutive storeys share the outline. Only the ends of the stack need caps.
func kit_bowed_oriel(u: float, y0: float, y1: float, hw: float, depth: float, wall: Color,
		frame: Color, bars: Bars, first: bool, last: bool, sill_for_bay := Callable()) -> void:
	var origin := _o
	var along := _a
	var out := _b
	var face := _face
	var span := _front_w
	var flat := _flat
	var warm := _flat_warm
	var ring := PackedVector2Array()
	for i in 6:
		var angle := i * PI / 5.0
		ring.append(_w(u - cos(angle) * hw, face + sin(angle) * depth))
	if first:
		_soffit(ring, y0, wall)
	if last:
		_cap(ring, y1, wall)
	for i in ring.size() - 1:
		var a := ring[i]
		var b := ring[i + 1]
		var normal := _out(ring, a, b)
		_wall(a, b, y0, y1, normal, wall)
		if i > 0 and i < ring.size() - 2:
			var width := kit_front_out(a, b, normal)
			var centre := width * 0.5
			var half := width * 0.38
			var sill := y0 + 0.76
			var height := minf(1.8, y1 - y0 - 1.17)
			if sill_for_bay.is_valid():
				var adjusted := float(sill_for_bay.call(Vector2(centre - half, centre + half), sill, sill + height))
				height -= adjusted - sill
				sill = adjusted
			kit_casement(centre, sill, height, half, frame, PAL_GLASS_DARK, bars, false)
	_o = origin
	_a = along
	_b = out
	_face = face
	_front_w = span
	_flat = flat
	_flat_warm = warm


## A gateway (brama) at u from the pavement at y (absolute), `h` tall to its head or springing
## and 2 * `hw` wide: the dark passage, a surround band 0.3 wide in `trim`, and when `arched` a
## round head on both, in `parts` straight pieces. 4 triangles square, 12 arched.
func kit_gateway(u: float, y: float, h: float, hw: float, trim: Color, arched := true, parts := 4) -> void:
	var f := _face
	var dark := KIT_SHADE.lightened(0.04)
	var w := hw + 0.3
	_kquad(u - w, u + w, y, y + h + (0.0 if arched else 0.3), f + 0.03, trim)
	_kquad(u - hw, u + hw, y, y + h, f + 0.055, dark)
	if not arched:
		return
	for k in parts:
		var a0 := PI * k / parts
		var a1 := PI * (k + 1) / parts
		_ktri(u, y + h, u + cos(a0) * w, y + h + sin(a0) * w, u + cos(a1) * w, y + h + sin(a1) * w, f + 0.03, trim)
		_ktri(u, y + h, u + cos(a0) * hw, y + h + sin(a0) * hw, u + cos(a1) * hw, y + h + sin(a1) * hw, f + 0.055, dark)


## A six-segment round arch through a wall. The spring and lintel heights are absolute. The
## piers run full height, and the two faces share a real barrel soffit. The caller collides the
## piers. Opaque trim adds an archivolt and imposts. An iron fan can fill the curved head above
## the springing while the lower passage stays open.
func kit_open_portal(u: float, y: float, spring: float, top: float, half_open: float,
		half_wall: float, depth: float, wall: Color, trim := Color.TRANSPARENT, iron_fan := false) -> void:
	var front := _face
	var back := front - depth
	var left := u - half_open
	var right := u + half_open
	_kbox(u - half_wall, left, back, front, y, top, wall)
	_kbox(right, u + half_wall, back, front, y, top, wall)
	_cap(_lrect(Rect2(left, back, 2.0 * half_open, depth)), top, wall)
	for i in 6:
		var angle0 := PI - PI * i / 6.0
		var angle1 := PI - PI * (i + 1) / 6.0
		var a := Vector2(u + cos(angle0) * half_open, spring + sin(angle0) * half_open)
		var b := Vector2(u + cos(angle1) * half_open, spring + sin(angle1) * half_open)
		for face: float in [front, back]:
			_ktri(a.x, a.y, b.x, b.y, a.x, top, face, wall, M_STONE, face == front)
			_ktri(a.x, top, b.x, b.y, b.x, top, face, wall, M_STONE, face == front)
		var af := _w(a.x, front)
		var bf := _w(b.x, front)
		var ab := _w(a.x, back)
		var bb := _w(b.x, back)
		var normal := (b - a).orthogonal().normalized()
		var n := Vector3(_a.x * normal.x, normal.y, _a.y * normal.x)
		_quad(Vector3(af.x, a.y, af.y), Vector3(bf.x, b.y, bf.y),
				Vector3(bb.x, b.y, bb.y), Vector3(ab.x, a.y, ab.y), n, wall.darkened(0.21),
				Vector2(0.0, a.y - _g), Vector2(0.0, b.y - _g),
				Vector2(depth, b.y - _g), Vector2(depth, a.y - _g), top - _g)
		if trim.a > 0.0:
			var r := half_open + 0.24
			var outer_a := Vector2(u + cos(angle0) * r, spring + sin(angle0) * r)
			var outer_b := Vector2(u + cos(angle1) * r, spring + sin(angle1) * r)
			_ktri(a.x, a.y, b.x, b.y, outer_a.x, outer_a.y, front + 0.055, trim)
			_ktri(outer_a.x, outer_a.y, b.x, b.y, outer_b.x, outer_b.y, front + 0.055, trim)
	if trim.a > 0.0:
		_kquad(left - 0.24, left, y, spring, front + 0.055, trim)
		_kquad(right, right + 0.24, y, spring, front + 0.055, trim)
		kit_ledge(left - 0.38, left + 0.04, spring - 0.14, 0.14, trim, 0.11)
		kit_ledge(right - 0.04, right + 0.38, spring - 0.14, 0.14, trim, 0.11)
	if iron_fan:
		var inset := front - depth * 0.28
		_kquad(left, right, spring - 0.055, spring + 0.025, inset, PAL_IRON)
		for spoke in range(1, 6):
			var angle := PI * spoke / 6.0
			_kdiag(u, spring, u + cos(angle) * half_open, spring + sin(angle) * half_open, 0.026, inset, PAL_IRON)


## An arcade from u0 to u1, y0 to y1 (absolute), of `n` openings (the ground floor of MDM and of
## Muranów's socialist-realist blocks): the recess as one band of shade, a shop pane deep in every
## opening (lit when `lights`), `n` + 1 piers 0.8 wide and a lintel 0.6 tall in `pier`, and when `arched` two
## corner pieces in every opening that turn its head into an arch. 4 + 4 an opening (6 arched).
func kit_arcade(u0: float, u1: float, y0: float, y1: float, n: int, pier: Color, wall: Color,
		glass := PAL_GLASS_DARK, arched := false, lights := true, bright := false) -> void:
	if n < 1 or u1 - u0 < 1.5:
		return
	var f := _face
	var bay := (u1 - u0 - 0.8) / float(n)
	var head := y1 - 0.6
	_kquad(u0, u1, y0, head, f + 0.03, wall.darkened(0.55))
	_kquad(u0, u1, head, y1, f + 0.055, pier)
	for k in n + 1:
		var p := u0 + bay * k
		_kquad(p, p + 0.8, y0, head, f + 0.055, pier)
	for k in n:
		var a := u0 + bay * k + 0.8
		var b := u0 + bay * (k + 1)
		var pane := _lit((a + b) * 0.5, y0) if lights else pack_pane(1, 0.99, 0.75)
		if lights and bright:
			pane = _retail_glass((a + b) * 0.5, y1)
		_kquad(a + 0.25, b - 0.25, y0 + 0.3, head - (0.2 if bright else 0.9), f + 0.08, glass, pane)
		if arched:
			var r := minf((b - a) * 0.3, head - y0 - 0.5)
			_ktri(a, head, a, head - r, a + r, head, f + 0.055, pier)
			_ktri(b, head, b - r, head, b, head - r, f + 0.055, pier)


## Footprints of the `n + 1` front piers `kit_open_arcade` draws for the same arguments, as
## Vector4(u0, u1, v0, v1) in the frame (v is metres out of the face, so negative: the piers stand
## `pier_d` behind it). The one place the pier size is worked out: the drawing and a caller that
## wants the piers solid (a street-level arcade a car can reach) both read it.
func kit_arcade_piers(u0: float, u1: float, n: int, depth: float, pier_w: float) -> Array[Vector4]:
	var out: Array[Vector4] = []
	if n < 1:
		return out
	var bay := (u1 - u0 - pier_w) / float(n)
	var pier_d := clampf(depth * 0.38, 0.75, 1.5)
	for k in n + 1:
		var px0 := u0 + bay * k
		out.append(Vector4(px0, px0 + pier_w, -pier_d, 0.0))
	return out


## A deep 3D open round-arched arcade along the current front from u0 to u1, y0 to y1 (absolute),
## of `n` bays and `depth` m deep behind the face: real 3D piers, a continuous spandrel fascia,
## curved arch corners in every bay, a shaded back wall with dark door recesses, end walls,
## ceiling soffit, optional horizontal ashlar rustication (`rusticated`) and warm night interior
## vault glow (`warm_night`, M_PAVILION). About 14 + 26 * n triangles.
func kit_open_arcade(u0: float, u1: float, y0: float, y1: float, n: int, depth: float,
		pier_w: float, pier: Color, back: Color, trim := Color(0, 0, 0, 0),
		rusticated := false, warm_night := true) -> void:
	if n < 1 or u1 - u0 < 1.5 or y1 - y0 < 2.2:
		return
	var f := _face
	var bay := (u1 - u0 - pier_w) / float(n)
	var clear := maxf(bay - pier_w, 0.8)
	var hw := clear * 0.5
	var piers := kit_arcade_piers(u0, u1, n, depth, pier_w)
	var pier_d := -piers[0].z
	var r := minf(hw, (y1 - y0) * 0.34)
	var arch_top := y1 - maxf(0.55, (y1 - y0) * 0.14)
	var arch_spring := arch_top - r
	var groove_col := pier.darkened(0.24)
	# Continuous spandrel fascia over the arches and ceiling slab behind it (non-overlapping in v).
	_kbox(u0, u1, f - pier_d, f, arch_top, y1, pier)
	if depth > pier_d + 0.12:
		_kbox(u0, u1, f - depth + 0.04, f - pier_d - 0.03, y1 - 0.35, y1, pier.darkened(0.18))
		# Close both ends of the recessed gallery so side angles stay solid.
		_kbox(u0, u0 + minf(pier_w * 0.4, 0.35), f - depth + 0.04, f - pier_d - 0.03, y0, y1 - 0.35, pier.darkened(0.12))
		_kbox(u1 - minf(pier_w * 0.4, 0.35), u1, f - depth + 0.04, f - pier_d - 0.03, y0, y1 - 0.35, pier.darkened(0.12))
	# Recessed back wall of the vaulted passage (3 cm off the host wall at f - depth).
	_kquad(u0, u1, y0, y1 - 0.35, f - depth + 0.03, back.darkened(0.32))
	# 3D square piers up to arch_top, with optional ashlar rustication and impost bands.
	for k in n + 1:
		var px0 := piers[k].x
		var px1 := piers[k].y
		_kbox(px0, px1, f - pier_d, f, y0, arch_top, pier)
		if rusticated:
			var ry := y0 + 0.85
			while ry < arch_spring - 0.25:
				_kquad(px0 + 0.02, px1 - 0.02, ry, ry + 0.06, f + 0.03, groove_col)
				ry += 0.78
		if trim.a > 0.0:
			_kquad(px0 - 0.04, px1 + 0.04, arch_spring - 0.14, arch_spring + 0.02, f + 0.055, trim)
	# Per-bay curved arch spandrels, dark inner door niche and optional warm night vault glow.
	var door_col := PAL_DARK_DOOR
	var warm_col := Color("#e4c48a")
	for k in n:
		var a := u0 + bay * k + pier_w
		var b := u0 + bay * (k + 1)
		var cm := (a + b) * 0.5
		for s in 4:
			var t0 := PI * float(s) / 4.0
			var t1 := PI * float(s + 1) / 4.0
			var p0u := cm + cos(t0) * hw
			var p0y := arch_spring + sin(t0) * r
			var p1u := cm + cos(t1) * hw
			var p1y := arch_spring + sin(t1) * r
			var cu := b if s < 2 else a
			_ktri(cu, arch_top, p1u, p1y, p0u, p0y, f, pier)
		_kquad(cm - hw * 0.58, cm + hw * 0.58, y0, minf(arch_spring + 0.2, y1 - 0.6), f - depth + 0.06, door_col)
		if warm_night:
			_kquad(cm - hw * 0.46, cm + hw * 0.46, maxf(y0 + 1.4, arch_spring - 0.45),
					minf(arch_top - 0.25, y1 - 0.55), f - depth + 0.09, warm_col, M_PAVILION)


## Lesenes: `n` flat strips `w` wide in `col` from y0 to y1 (absolute), spread from u0 to u1 with
## one at each end: the vertical order of a socialist-realist front, or the piers of a 1960s
## office. 2 triangles each (the box `kit_pilaster` spends 10).
func kit_lesenes(u0: float, u1: float, y0: float, y1: float, n: int, col: Color, w := 0.5) -> void:
	for k in n:
		var c := (u0 + u1) * 0.5 if n == 1 else lerpf(u0 + w * 0.5, u1 - w * 0.5, float(k) / float(n - 1))
		_kquad(c - w * 0.5, c + w * 0.5, y0, y1, _face + 0.03, col)


## A Doric frieze from u0 to u1: a band `h` tall from y (absolute) in `col`, a shade line along
## its foot, and every `step` metres a square metope `relief` (a carved shield or panel, lighter or
## darker than the band) proud of it. 4 triangles and 2 a metope: the frieze over the giant order of
## an interwar public building (Targowa 74, 2026-12-19).
func kit_metope_frieze(u0: float, u1: float, y: float, h: float, step: float, col: Color, relief: Color) -> void:
	var v := _face + 0.03
	_kquad(u0, u1, y, y + h, v, col)
	_kquad(u0, u1, y, y + minf(0.08, h * 0.15), v + 0.025, KIT_SHADE.lerp(col, 0.55))
	var n := maxi(1, floori((u1 - u0) / maxf(step, 0.5)))
	var pad := ((u1 - u0) - n * step) * 0.5
	var side := minf(h * 0.62, step * 0.55)
	for k in n:
		var c := u0 + pad + step * (k + 0.5)
		_kquad(c - side * 0.5, c + side * 0.5, y + (h - side) * 0.55, y + (h - side) * 0.55 + side, v + 0.025,
				relief)


## Fluted pilasters: at each u of `cols` a flat strip `w` wide in `col` from y0 to y1 (absolute),
## a capital band over its top 0.35 m, a shade line down its right edge and `flutes` dark lines
## along it: the giant order of an interwar classical front. 6 triangles and 2 a flute each.
## `proud` stands it that far out of the face with a side face (cheek) each side (+4), `flute_col`
## the flutes' colour (default the strip's, darker). A first layer like `kit_lesenes`: never over
## another first layer.
func kit_fluted_lesenes(cols: Array, y0: float, y1: float, w: float, col: Color, flutes := 3, proud := 0.0,
		flute_col := Color(0, 0, 0, 0)) -> void:
	var v := _face + 0.03 + proud
	var flute := flute_col if flute_col.a > 0.0 else col.darkened(0.14)
	for c in cols:
		var u := float(c)
		_kquad(u - w * 0.5, u + w * 0.5, y0, y1, v, col)
		if proud > 0.0:
			_kcheek(u - w * 0.5, y0, y1, v, -1.0, col.darkened(0.1))
			_kcheek(u + w * 0.5, y0, y1, v, 1.0, col.darkened(0.16))
		_kquad(u - w * 0.5 - 0.06, u + w * 0.5 + 0.06, y1 - 0.35, y1, v + 0.025, col.lightened(0.05))
		_kquad(u + w * 0.5 - 0.06, u + w * 0.5, y0, y1 - 0.35, v + 0.025, col.darkened(0.12))
		for k in flutes:
			var fu := u - w * 0.5 + w * (k + 1) / float(flutes + 1)
			_kquad(fu - 0.025, fu + 0.025, y0 + 0.3, y1 - 0.45, v + 0.025, flute)


## A side face (cheek) of a strip standing proud of the front: at u, from the face out to `vf`,
## y0 to y1 (absolute), facing along +u (`side` 1) or -u (-1). 2 triangles.
func _kcheek(u: float, y0: float, y1: float, vf: float, side: float, col: Color) -> void:
	var a := _w(u, _face)
	var b := _w(u, vf)
	var n := _a * side
	_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y),
			Vector3(n.x, 0.0, n.y), col, Vector2(0, y0 - _g), Vector2(vf - _face, y0 - _g),
			Vector2(vf - _face, y1 - _g), Vector2(0, y1 - _g), y1 - _g)


## Piers standing `proud` out of the face: at each u of `cols` a strip `w` wide from y0 to y1
## (absolute) with a cheek each side, so the window columns between read set back (the upper
## storeys of an interwar office front). 6 triangles each.
func kit_proud_lesenes(cols: Array, y0: float, y1: float, w: float, proud: float, col: Color) -> void:
	var v := _face + proud
	for c in cols:
		var u := float(c)
		_kquad(u - w * 0.5, u + w * 0.5, y0, y1, v, col)
		_kcheek(u - w * 0.5, y0, y1, v, -1.0, col.darkened(0.08))
		_kcheek(u + w * 0.5, y0, y1, v, 1.0, col.darkened(0.14))


## A recessed-looking blind arch on a solid wall, with a limestone field and a narrow archivolt.
## Both half discs use the same spring line. The inner field clears the trim by 6 cm.
func kit_blind_arch(u: float, y0: float, spring: float, hw: float, field: Color, trim: Color, band: float) -> void:
	var at := _w(u, _face)
	_arch_panel(at, _a, _b, hw + band, y0 - band, spring, trim, 0.03, M_STONE, 12)
	_arch_panel(at, _a, _b, hw, y0, spring, field, 0.09, M_STONE, 12)


## Shallow figure relief on a frieze or tympanum. Each Vector4 sets u, sill, height and pose
## (-1 to +1 lean). Drapery and the head read as two tones of the same stone.
func kit_figure_relief(figures: Array[Vector4], stone: Color) -> void:
	var v := _face + 0.035
	for f in figures:
		var u := f.x
		var y := f.y
		var h := f.z
		var lean := f.w * h * 0.17
		_ktri(u - h * 0.22, y, u + h * 0.24, y, u + lean, y + h * 0.81, v, stone)
		_ktri(u - h * 0.21, y + h * 0.43, u + h * 0.25, y + h * 0.57, u + lean, y + h * 0.78, v + 0.07, stone.lightened(0.08))
		_ktri(u + lean - h * 0.11, y + h * 0.80, u + lean + h * 0.11, y + h * 0.80,
				u + lean, y + h, v + 0.035, stone)


## A Doric frieze of shields: a band from u0 to u1, `h` tall from y (absolute) in `col`, a shade
## line along its foot, and at each u of `at` a carved shield `sw` wide in `relief` (a square top
## and a pointed foot), with a dark triglyph line halfway between neighbours when `triglyphs`.
## 4 triangles + 3 a shield (+2 a triglyph): the frieze of Targowa 74, whose metopes stand over
## the pilasters and the windows alike (Street View 7_VCoq, 2026-12-19).
func kit_shield_frieze(u0: float, u1: float, y: float, h: float, at: Array, sw: float, col: Color,
		relief: Color, triglyphs := false) -> void:
	var v := _face + 0.03
	_kquad(u0, u1, y, y + h, v, col)
	_kquad(u0, u1, y, y + minf(0.08, h * 0.15), v + 0.025, KIT_SHADE.lerp(col, 0.55))
	var sh := minf(h * 0.8, sw * 1.1)
	var y0 := y + (h - sh) * 0.5
	var knee := y0 + sh * 0.4
	var last := NAN
	for c in at:
		var u := float(c)
		if u - sw * 0.5 < u0 or u + sw * 0.5 > u1:
			continue
		_kquad(u - sw * 0.5, u + sw * 0.5, knee, y0 + sh, v + 0.025, relief)
		_ktri(u - sw * 0.5, knee, u, y0, u + sw * 0.5, knee, v + 0.025, relief)
		if triglyphs and not is_nan(last) and u - last > sw + 0.5:
			var m := (u + last) * 0.5
			_kquad(m - 0.11, m + 0.11, y + 0.12, y + h - 0.1, v + 0.045, col.darkened(0.16))
		last = u


## A cartouche: a flat oval shield centred at u, its foot at y (absolute), `w` wide and `h` tall,
## in `col` on the face with a darker rim. 8 + 8 triangles: the arms on a pediment's tympanum.
func kit_cartouche(u: float, y: float, w: float, h: float, col: Color) -> void:
	var v := _face + 0.06
	var cy := y + h * 0.5
	for ring: Array in [[1.0, col.darkened(0.15), v], [0.82, col, v + 0.03]]:
		var s: float = ring[0]
		var tone: Color = ring[1]
		var vv: float = ring[2]
		for k in 8:
			var a0 := TAU * k / 8.0
			var a1 := TAU * (k + 1) / 8.0
			_ktri(u, cy, u + cos(a0) * w * 0.5 * s, cy + sin(a0) * h * 0.5 * s,
					u + cos(a1) * w * 0.5 * s, cy + sin(a1) * h * 0.5 * s, vv, tone)


## An iron railing on the current front from u0 to u1, y0 to y1 (absolute): a bar `bar` wide every
## `step` metres, a bottom, a middle and a top rail, all flat in the face's plane (the surface
## draws both sides), so what stands behind shows through. 6 triangles + 2 a bar: a garden fence,
## a gate, the grilles between a portico's columns.
## On a continuous roof edge only the top wire and posts break the skyline.
## The following bay supplies the post at the far end.
func kit_railing(u0: float, u1: float, y0: float, y1: float, col: Color, step := 0.25, bar := 0.05,
		continuous_wire := false) -> void:
	var v := _face + 0.02
	var n := maxi(1, roundi((u1 - u0) / step))
	if continuous_wire:
		_kquad(u0, u1, y1 - bar, y1, v + 0.04, col)
		for k in n:
			var u := lerpf(u0, u1, float(k) / n)
			_kquad(u, u + bar, y0, y1, v, col)
		return
	for y: float in [y0 + 0.08, (y0 + y1) * 0.5, y1 - 0.1]:
		_kquad(u0, u1, y - 0.04, y + 0.04, v + 0.04, col)
	for k in n + 1:
		var u := lerpf(u0 + bar * 0.5, u1 - bar * 0.5, float(k) / float(n))
		_kquad(u - bar * 0.5, u + bar * 0.5, y0, y1, v, col)


## A stone ball on a plinth at u, v (local), its foot at y (absolute), radius `r`: one six-sided
## dome with a flat top. 16 triangles: the balls along an interwar plinth.
func kit_stone_ball(u: float, v: float, y: float, r: float, col: Color) -> void:
	var c := _w(u, v)
	var keep := _mode
	_mode = M_STONE
	_frustum(_circle(c, r * 0.95, 6), y, _circle(c, r * 0.45, 6), y + r * 1.9, col, col.lightened(0.06))
	_mode = keep


## The joints of a panel block (wielka płyta) from u0 to u1, y0 to y1 (absolute): a dark line
## 5 cm wide every `du` metres across and every `dy` metres up, in the wall's colour darkened.
## 2 triangles a line; windows drawn after it sit over the lines.
func kit_joints(u0: float, u1: float, y0: float, y1: float, du: float, dy: float, wall: Color) -> void:
	var line := wall.darkened(0.2)
	var v := _face + 0.03
	var nu := maxi(1, roundi((u1 - u0) / maxf(du, 0.5)))
	for k in range(1, nu):
		var c := lerpf(u0, u1, float(k) / float(nu))
		_kquad(c - 0.025, c + 0.025, y0, y1, v, line)
	var ny := maxi(1, roundi((y1 - y0) / maxf(dy, 0.5)))
	for k in range(1, ny):
		var c := lerpf(y0, y1, float(k) / float(ny))
		_kquad(u0, u1, c - 0.025, c + 0.025, v, line)


## A staircase's glazing at u from y0 to y1 (absolute), 2 * `hw` wide: one frame strip in
## `frame` and a pane on every `floor` metres, each lit by its own chance (stairs stay lit when
## the flats sleep). The cool option uses the existing steady blue-white pavilion tone.
## 2 triangles + 2 a floor: the mark of a block's entrance bay.
func kit_stair_strip(u: float, y0: float, y1: float, hw: float, frame: Color, glass := PAL_GLASS_DARK,
		floor := 2.8, cool := false, ground_sill := Callable()) -> void:
	var f := _face
	_kquad(u - hw - 0.08, u + hw + 0.08, y0, y1, f + 0.03, frame)
	var n := maxi(1, roundi((y1 - y0) / floor))
	var step := (y1 - y0) / float(n)
	for k in n:
		var y := y0 + step * k
		var mode := M_PAVILION + 0.5 if cool else _lit(u + 3.1, y)
		var sill := y + 0.08
		var head := y + step - 0.08
		if k == 0 and ground_sill.is_valid():
			sill = float(ground_sill.call(Vector2(u - hw, u + hw), sill, head))
		_kquad(u - hw, u + hw, sill, head, f + 0.055, glass, mode)


## Exposed yard and rear walls use the shop-free window grid, including on service wings.
static func district_wall_style(role: int, style: float) -> float:
	if role == HouseTypes.WallRole.NONE:
		return style
	if role == HouseTypes.WallRole.PARTY_WALL:
		return M_STONE
	return style if HouseTypes.street_wall(role) else M_COURT_GRID


## A ribbon window from u0 to u1, sill at y (absolute), `h` tall: a frame band in `frame`, a
## pane in every bay of about `step` metres with the frame showing between as mullions (lit by
## chance, by flat after `kit_flat`), and a shaded lip under the head. 4 triangles + 2 a bay: the
## 1960s office, the school, the modernist pavilion.
func kit_ribbon(u0: float, u1: float, y: float, h: float, step: float, frame: Color,
		glass := PAL_GLASS_DARK) -> void:
	if u1 - u0 < 0.6:
		return
	var f := _face
	_kquad(u0 - 0.07, u1 + 0.07, y - 0.07, y + h + 0.07, f + 0.03, frame)
	var n := maxi(1, roundi((u1 - u0) / maxf(step, 0.5)))
	var bay := (u1 - u0) / float(n)
	for k in n:
		var c := u0 + bay * (float(k) + 0.5)
		_kquad(c - bay * 0.5 + 0.04, c + bay * 0.5 - 0.04, y, y + h, f + 0.055, glass, _lit_flat(c, y, maxf(step, 0.5)))
	_kquad(u0, u1, y + h - minf(0.12, h * 0.1), y + h, f + 0.08, KIT_SHADE)


## Paired hotel glazing between opaque piers and spandrels (Emilii Plater 49). Set the
## full front first. u0/u1 clip it at an opening without restarting the bay rhythm.
## Each room maps to two PLATER49 skin modules. The spandrels hide the skin's taller
## glazing and leave its reflective panes, central mullion and hotel lighting visible.
func kit_hotel_curtain(u0: float, u1: float, y0: float, y1: float, bays: int,
		glass: Color, panel: Color, frame: Color) -> void:
	const ROOM_UV := 3.2
	const DATUM := 16.5
	const FLOOR := 3.8
	var bay := _front_w / bays
	var a := _w(u0, _face)
	var b := _w(u1, _face)
	var ua := ROOM_UV * u0 / bay
	var ub := ROOM_UV * u1 / bay
	var h0 := y0 - _g
	var h1 := y1 - _g
	var keep := _mode
	_mode = kit_glass_mode(GlassProfiles.PLATER49)
	_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), Vector3(_b.x, 0.0, _b.y),
			glass, Vector2(ua, h0), Vector2(ub, h0), Vector2(ub, h1), Vector2(ua, h1), h1)
	_mode = keep
	for k in bays + 1:
		var centre := bay * k
		_kquad(maxf(u0, centre - bay * 0.17), minf(u1, centre + bay * 0.17),
				y0, y1, _face + 0.06, panel)
	for floor_index in range(floori((h0 - DATUM) / FLOOR), ceili((h1 - DATUM) / FLOOR)):
		var y := _g + DATUM + floor_index * FLOOR
		_kquad(u0, u1, maxf(y0, y + 1.95), minf(y1, y + FLOOR), _face + 0.09, panel.lightened(0.10))
		_kquad(u0, u1, maxf(y0, y + 3.55), minf(y1, y + FLOOR), _face + 0.12, frame)


## Continuous dark ribbon glazing across a curved stone ring. Mitred strips stand 6 cm clear of
## the wall and carry the office glass mullions and hours. The stone between them is the back wall.
func kit_ribbon_ring(ring: PackedVector2Array, first: float, top: float, pitch: float, h: float, glass: Color) -> void:
	var outer := _ring_out(ring, 0.06)
	var keep := _mode
	_mode = M_GLASS
	var y := first
	while y + h <= top:
		var run := 0.0
		for i in outer.size():
			var j := (i + 1) % outer.size()
			_wall(outer[i], outer[j], y, y + h, _out(ring, ring[i], ring[j]), glass, run)
			run += outer[i].distance_to(outer[j])
		y += pitch
	_mode = keep


## A curtain wall from u0 to u1, y0 to y1 (absolute): the spandrel field in `spandrel`, a vision
## pane in every bay of about `bay` metres on every `floor` metres (lit by chance at night, pane
## by pane: an office after hours), and a mullion line 6 cm wide in `mullion` at every bay edge.
## The optional display bays on the lowest row stay lit after hours.
## 2 triangles + 2 a pane + 2 a mullion: where a tower skin's even grid is not enough (the low
## floors of an office, a block under 12 storeys).
func kit_curtain(u0: float, u1: float, y0: float, y1: float, bay: float, floor: float, glass: Color,
		spandrel: Color, mullion: Color, display_bays: Array[int] = [], ground_sill := Callable()) -> void:
	if u1 - u0 < 1.0 or y1 - y0 < 1.0:
		return
	var f := _face
	_kquad(u0, u1, y0, y1, f + 0.03, spandrel)
	var nb := maxi(1, roundi((u1 - u0) / maxf(bay, 0.8)))
	var nf := maxi(1, roundi((y1 - y0) / maxf(floor, 2.0)))
	var w := (u1 - u0) / float(nb)
	var fh := (y1 - y0) / float(nf)
	for r in nf:
		var y := y0 + fh * r
		for k in nb:
			var c := u0 + w * (float(k) + 0.5)
			var mode := M_PAVILION if r == 0 and k in display_bays else _lit(c, y, w, fh)
			var sill := y + fh * 0.3
			var head := y + fh
			if r == 0 and ground_sill.is_valid():
				sill = float(ground_sill.call(Vector2(c - w * 0.5, c + w * 0.5), sill, head))
			_kquad(c - w * 0.5, c + w * 0.5, sill, head, f + 0.055, glass, mode)
	for k in nb + 1:
		var c := u0 + w * k
		_kquad(c - 0.03, c + 0.03, y0, y1, f + 0.08, mullion)


## A contemporary double-skin steel-exoskeleton curtain wall (Pracownia Przewrotu Kopernikańskiego,
## 2026-12-20): a pale translucent spandrel backing (`spandrel`), vision glazing (`glass`) per bay
## and floor cut in `cuts` (rows listed in `solid_rows` mix in paler translucent solid interior bays),
## projecting 3D horizontal steel deck/fascia bands in `cage` at each floor cut, and slim 3D
## projecting vertical steel fins at every bay edge. Layers stay >= 2.5 cm apart (no z-fighting).
## 42 + 10 a bay triangles (for 2 storeys).
func kit_double_skin(u0: float, u1: float, cuts: Array, bay: float, glass: Color, spandrel: Color,
		cage: Color, solid_rows: Array = [], top_band := true) -> void:
	if u1 - u0 < 1.0 or cuts.size() < 2:
		return
	var f := _face
	var y_lo := float(cuts[0])
	var y_hi := float(cuts[cuts.size() - 1])
	var nb := maxi(1, roundi((u1 - u0) / maxf(bay, 0.8)))
	var bw := (u1 - u0) / float(nb)
	var keep := _mode
	# Continuous pale backing/spandrel veil behind the vision panes.
	_kquad(u0, u1, y_lo, y_hi, f + 0.03, spandrel)
	# Vision glazing per floor row and bay (upper 74% of each storey, leaving a crisp pale spandrel
	# strip at the foot of each floor; rows in solid_rows alternate opaque translucent panels).
	for r in cuts.size() - 1:
		var r0 := float(cuts[r])
		var r1 := float(cuts[r + 1])
		var fh := r1 - r0
		var py0 := r0 + fh * 0.24
		var py1 := r1 - 0.14
		var has_solid := r in solid_rows
		for k in nb:
			var c0 := u0 + bw * float(k) + 0.05
			var c1 := u0 + bw * float(k + 1) - 0.05
			var cx := (c0 + c1) * 0.5
			var hval := absf(sin(float(k) * 1.73 + float(r) * 3.17 + u0 * 0.41))
			if has_solid and (k % 5 == 1 or k % 5 == 2 or hval > 0.72):
				_kquad(c0, c1, py0, py1, f + 0.06, spandrel.lerp(glass, 0.34), M_STONE)
			else:
				_kquad(c0, c1, py0, py1, f + 0.06, glass, _lit(cx, r0))
	# Projecting 3D vertical steel fins at every bay edge (front + left/right cheeks = 6 tris each).
	var fin_y0 := y_lo + 0.125
	var fin_y1 := y_hi - (0.125 if top_band else 0.02)
	var v_in := f + 0.09
	var v_out := f + 0.31
	var n_front := Vector3(_b.x, 0.0, _b.y)
	var n_right := Vector3(_a.x, 0.0, _a.y)
	var fin_front := cage.lightened(0.06)
	var fin_l := cage.darkened(0.14)
	var fin_r := cage.darkened(0.24)
	_mode = M_STONE
	for k in nb + 1:
		var cu := u0 + bw * float(k)
		var fl := maxf(u0, cu - 0.04)
		var fr := minf(u1, cu + 0.04)
		var p_lo_l := _w(fl, v_out)
		var p_lo_r := _w(fr, v_out)
		var p_in_l := _w(fl, v_in)
		var p_in_r := _w(fr, v_in)
		_quad(Vector3(p_lo_l.x, fin_y0, p_lo_l.y), Vector3(p_lo_r.x, fin_y0, p_lo_r.y),
				Vector3(p_lo_r.x, fin_y1, p_lo_r.y), Vector3(p_lo_l.x, fin_y1, p_lo_l.y),
				n_front, fin_front)
		_quad(Vector3(p_in_l.x, fin_y0, p_in_l.y), Vector3(p_lo_l.x, fin_y0, p_lo_l.y),
				Vector3(p_lo_l.x, fin_y1, p_lo_l.y), Vector3(p_in_l.x, fin_y1, p_in_l.y),
				-n_right, fin_l)
		_quad(Vector3(p_lo_r.x, fin_y0, p_lo_r.y), Vector3(p_in_r.x, fin_y0, p_in_r.y),
				Vector3(p_in_r.x, fin_y1, p_in_r.y), Vector3(p_lo_r.x, fin_y1, p_lo_r.y),
				n_right, fin_r)
	# Projecting 3D horizontal steel deck/catwalk fascia bands at every floor cut.
	for r in cuts.size():
		if r == cuts.size() - 1 and not top_band:
			continue
		var cy := float(cuts[r])
		var band_v0 := f + (0.335 if r > 0 and r < cuts.size() - 1 else 0.09)
		var band_col := cage.lightened(0.05) if r == cuts.size() - 1 else cage
		_kbox(u0, u1, band_v0, f + 0.39, cy - 0.12, cy + 0.12, band_col)
		if r > 0 and r < cuts.size() - 1:
			_kquad(u0, u1, cy - 0.24, cy - 0.125, f + 0.085, KIT_SHADE)
	_mode = keep


## A raised open steel roof rack carrying `rows` parallel tilted photovoltaic (solar) panels in the
## current local frame (`u0..u1` across the rows, `v0..v1` along each panel's depth, standing on `y`
## up to `y + height`). Panels slope down toward +v (sunward) at `tilt` rise/run inside a slim steel
## gantry of vertical posts and horizontal rails (Pracownia Przewrotu Kopernikańskiego, 2026-12-20).
## 88 + 12 a panel triangles.
func kit_solar_rack(u0: float, u1: float, v0: float, v1: float, y: float, rows: int,
		panel_col: Color, frame_col: Color, height := 2.25, tilt := 0.45) -> void:
	var n := maxi(1, rows)
	var span_u := u1 - u0
	var span_v := v1 - v0
	if span_u < 1.0 or span_v < 1.0:
		return
	var keep := _mode
	_mode = M_STONE
	# Open steel gantry frame: 4 posts along the front (+v) and 4 along the back (-v), plus top and mid rails.
	var post_n := 4
	var pr := 0.11
	var rail_hi := y + height
	var rail_mid := y + height * 0.42
	for side_v: float in [v0 + 0.16, v1 - 0.16]:
		for i in post_n:
			var pu := lerpf(u0 + 0.16, u1 - 0.16, float(i) / float(post_n - 1))
			_kbox(pu - pr, pu + pr, side_v - pr, side_v + pr, y, rail_hi - 0.14, frame_col)
		_kbox(u0 + 0.06, u1 - 0.06, side_v - 0.11, side_v + 0.11, rail_hi - 0.14, rail_hi, frame_col.lightened(0.08))
		_kbox(u0 + 0.06, u1 - 0.06, side_v - 0.06, side_v + 0.06, rail_mid - 0.06, rail_mid + 0.06, frame_col.darkened(0.06))
	# `n` parallel tilted dark-slate solar panels sloping down from (v0, y_hi) to (v1, y_lo).
	var slot_w := span_u / float(n)
	var pad := minf(slot_w * 0.15, 0.34)
	var rise := clampf(span_v * tilt, 0.5, height * 0.64)
	var y_lo := rail_mid + 0.08
	var y_hi := y_lo + rise
	var thick := 0.12
	var n_u := Vector3(_a.x, 0.0, _a.y)
	var pv_dir := Vector3(_b.x * span_v, y_lo - y_hi, _b.y * span_v).normalized()
	var n_top := n_u.cross(pv_dir).normalized()
	if n_top.y < 0.0:
		n_top = -n_top
	var rim_col := frame_col.lightened(0.08)
	var back_col := panel_col.darkened(0.28)
	for i in n:
		var su0 := u0 + slot_w * float(i) + pad
		var su1 := u0 + slot_w * float(i + 1) - pad
		var p_bl := _w(su0, v0)
		var p_br := _w(su1, v0)
		var p_fl := _w(su0, v1)
		var p_fr := _w(su1, v1)
		var t_bl := Vector3(p_bl.x, y_hi, p_bl.y)
		var t_br := Vector3(p_br.x, y_hi, p_br.y)
		var t_fl := Vector3(p_fl.x, y_lo, p_fl.y)
		var t_fr := Vector3(p_fr.x, y_lo, p_fr.y)
		var b_bl := t_bl - Vector3(0.0, thick, 0.0)
		var b_br := t_br - Vector3(0.0, thick, 0.0)
		var b_fl := t_fl - Vector3(0.0, thick, 0.0)
		var b_fr := t_fr - Vector3(0.0, thick, 0.0)
		# Top photovoltaic face, shaded underside, and 4 thin aluminium rim edges.
		_quad(t_bl, t_br, t_fr, t_fl, n_top, panel_col)
		_quad(b_bl, b_fl, b_fr, b_br, -n_top, back_col)
		_quad(b_fl, b_fr, t_fr, t_fl, Vector3(_b.x, 0.0, _b.y), rim_col)
		_quad(b_br, b_bl, t_bl, t_br, Vector3(-_b.x, 0.0, -_b.y), rim_col)
		_quad(b_bl, b_fl, t_fl, t_bl, -n_u, rim_col.darkened(0.12))
		_quad(b_fr, b_br, t_br, t_fr, n_u, rim_col.darkened(0.12))
	_mode = keep


## A layered office curtain with deep wedge fins offset half a bay on alternate floors. Pass
## cumulative arclength in `run` to keep the pitch across successive facets of a curved front.
## The glass is drawn in runs of up to three fin bays for office lighting. Where a slab overhangs
## the fin, its soffit closes the top. The exposed tops each take a single triangle.
func kit_fin_curtain(width: float, run: float, y0: float, y1: float, floors: int, pitch: float,
		glass: Color, sky: Color, granite: Color, fascia: Color, finned := true,
		corners := Vector2.ZERO) -> void:
	var floor_h := (y1 - y0) / floors
	var keep := _mode
	for row in floors:
		var y := y0 + row * floor_h
		var bottom := y + 0.23
		var phase := pitch * (0.25 + 0.5 * (row % 2))
		var first := fposmod(phase - run, pitch)
		var cuts := PackedFloat32Array([0.0])
		for i in ceili(width / pitch):
			var u := first + i * pitch
			if u > 0.22 and u < width - 0.22:
				cuts.append(u)
		cuts.append(width)
		for i in range(0, cuts.size() - 1, 3):
			var end := mini(i + 3, cuts.size() - 1)
			var u := (cuts[i] + cuts[end]) * 0.5
			var bay := floori((run + u - phase) / pitch)
			var tint := glass.lerp(sky, [0.0, 0.14, 0.48, 0.08, 0.03, 0.8, 0.17][posmod(bay * 3 + row * 2, 7)])
			var mode := _lit(run + u - phase, bottom + 0.12, pitch, floor_h)
			_kquad(cuts[i], cuts[end], bottom, y + floor_h, _face, tint, mode)
		var overhang := finned and row > 0
		if overhang:
			var a := _w(0.0, _face)
			var b := _w(width, _face)
			var c := _w(width + corners.y, _face + 0.81)
			var d := _w(corners.x, _face + 0.81)
			_mode = M_STONE
			_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y), Vector3(d.x, y, d.y),
					Vector3.DOWN, fascia.darkened(0.13))
			var bevel := Vector3(_b.x * 0.23, 0.81, _b.y * 0.23).normalized()
			_quad(Vector3(d.x, y, d.y), Vector3(c.x, y, c.y), Vector3(b.x, bottom, b.y),
					Vector3(a.x, bottom, a.y), bevel, fascia)
		else:
			_kquad(0.0, width, y, bottom, _face, fascia)
		if not finned:
			continue
		_mode = M_STONE
		for i in range(1, cuts.size() - 1):
			var u := cuts[i]
			var a := _w(u - 0.19, _face - 0.025)
			var b := _w(u + 0.19, _face - 0.025)
			var tip := _w(u + 0.10, _face + 0.80)
			var exposed := row == floors - 1
			var top := y + floor_h - (0.035 if exposed else 0.0)
			var left := (tip - a).normalized()
			var right := (b - tip).normalized()
			_wall(a, tip, bottom - 0.055, top, Vector2(-left.y, left.x), granite)
			_wall(tip, b, bottom - 0.055, top, Vector2(-right.y, right.x), granite.lightened(0.26))
			if exposed:
				_tri(Vector3(a.x, top, a.y), Vector3(tip.x, top, tip.y), Vector3(b.x, top, b.y),
						Vector3.UP, granite.lightened(0.10), Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)
	_mode = keep


## A solid two-sided circular screen with a dark post at each panel seam.
## The coping and plinth are 0.5 m wide. Colours are in the shared unlit-at-night stone mode.
func kit_panel_screen_ring(centre: Vector2, radius: float, y0: float, y1: float, sides: int,
		exterior: Color, interior: Color, post: Color, rim: Color) -> void:
	var outer := _circle(centre, radius, sides)
	var inner := _circle(centre, radius - 0.50, sides)
	var panel_outer := _circle(centre, radius - 0.11, sides)
	var panel_inner := _circle(centre, radius - 0.23, sides)
	var bottom := y0 + 0.24
	var head := y1 - 0.26
	var keep := _mode
	_mode = M_STONE
	_strip(inner, outer, bottom, rim)
	_strip(inner, outer, head, rim.darkened(0.08), true)
	_strip(inner, outer, y1, rim)
	for i in sides:
		var j := (i + 1) % sides
		var out := _out(outer, outer[i], outer[j])
		var shade := 0.04 * (i % 2)
		for edge in 2:
			var rail := outer if edge == 0 else inner
			var panel := panel_outer if edge == 0 else panel_inner
			var normal := out if edge == 0 else -out
			var tint := exterior if edge == 0 else interior
			var seam := panel[i].move_toward(panel[j], 0.25)
			_wall(panel[i], seam, bottom, head, normal, post)
			_wall(seam, panel[j], bottom, head, normal, tint.darkened(shade))
			_wall(rail[i], rail[j], y0, bottom, normal, rim.darkened(0.07))
			_wall(rail[i], rail[j], head, y1, normal, rim)
	_mode = keep


## Glazing divided by straight mullions and transoms. Each pair of successive y cuts
## bounds a row, with panes indexed (column, row) from the bottom left. The frame is
## one backing plane, revealed between the panes. Selected cells can take lit glass.
func kit_curtain_grid(u0: float, u1: float, cuts: Array, bays: int, glass: Color, frame: Color,
		lit_cells: Array[Vector2i] = [], lit_mode := M_PAVILION, mullion := 0.084, transom := 0.11,
		all_lit := false, closed_mode := M_PAVILION + 0.96875, pane_gap := 0.025) -> void:
	_kquad(u0, u1, cuts.front(), cuts.back(), _face + 0.03, frame)
	var bay := (u1 - u0) / bays
	var half_mullion := clampf(mullion * 0.5, 0.0, bay * 0.45)
	var previous_mode := _mode
	var normal := Vector3(_b.x, 0.0, _b.y)
	var pane_face := _face + 0.03 + pane_gap
	# Sample within the vision glass of both pavilion modes. The backing plane
	# already draws the frame, so no shader mullion should divide a real pane.
	for row in cuts.size() - 1:
		var bottom := float(cuts[row])
		var top := float(cuts[row + 1])
		var half_transom := clampf(transom * 0.5, 0.0, (top - bottom) * 0.45)
		var y0 := bottom + half_transom
		var y1 := top - half_transom
		for column in bays:
			var x := u0 + bay * column
			var a := _w(x + half_mullion, pane_face)
			var b := _w(x + bay - half_mullion, pane_face)
			_mode = _reel_pane(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(a.x, y1, a.y),
					lit_mode if all_lit or Vector2i(column, row) in lit_cells else closed_mode)
			_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y),
					normal, glass, Vector2(0.24, 0.47), Vector2(0.84, 0.47),
					Vector2(0.84, 3.7), Vector2(0.24, 3.7), 3.8)
	_mode = previous_mode


## A leaning curtain wall (The Nest, Piękna 49, 2026-12-24): the glass skin of a storey block whose
## head line stands over a different line than its foot, so the wall really leans. `foot_a`-`foot_b`
## and `head_a`-`head_b` are plan points (walk the front with the street on your left); `cuts` the
## absolute heights of the transoms, foot and head included; `bays` the panes across, edge to edge
## and leaning with the wall. `glass` holds one colour a row, foot first. `fin` stands a mullion
## that far out at every bay edge (0: flat frame lines only). Each pane is lit by the profile set
## with `kit_night` after this front's own `kit_front`, which this part calls itself. An opaque `sky`
## mirrors clouds of that colour in every pane, in broad soft patches: the offices that light up at
## night look by day like the panes beside them, and mirrored glass takes no light from street lamps.
## `mirror` draws what stands over the road into the panes instead of soft clouds: called with a pane's middle
## (share of the width), its foot and head, it gives the pane's pieces from the foot up, [head, colour, bright].
## No office pane can be as pale by day as a bright piece, so most of those stay unlit at night.
## 2 for the backing (2 a bay when head and foot are not parallel) + 2 a pane + 6 a fin triangles.
func kit_raked_curtain(foot_a: Vector2, foot_b: Vector2, head_a: Vector2, head_b: Vector2, cuts: Array,
		bays: int, glass: Array, frame: Color, fin := 0.0, fin_w := 0.09, sky := Color(0, 0, 0, 0), mirror := Callable()) -> void:
	var y0 := float(cuts.front())
	var y1 := float(cuts.back())
	if bays < 1 or y1 - y0 < 0.05:
		return
	var width := kit_front(foot_a, foot_b)
	var corner := func(t: float, y: float) -> Vector3:
		var k := (y - y0) / (y1 - y0)
		var q := foot_a.lerp(foot_b, t).lerp(head_a.lerp(head_b, t), k)
		return Vector3(q.x, y, q.y)
	var p00: Vector3 = corner.call(0.0, y0)
	var p10: Vector3 = corner.call(1.0, y0)
	var p01: Vector3 = corner.call(0.0, y1)
	var p11: Vector3 = corner.call(1.0, y1)
	var n := (p11 - p00).cross(p01 - p10).normalized()
	if n.dot(Vector3(_b.x, 0.0, _b.y)) < 0.0:
		n = -n
	var keep := _mode
	_mode = M_STONE
	var uv := func(t: float, y: float) -> Vector2: return Vector2(t * width, y - _g)
	# A foot and a head that are not parallel make a twisted wall, and one flat backing would cut through its panes.
	var strips := 1 if absf((p11 - p00).dot((p10 - p00).cross(p01 - p00).normalized())) < 0.04 else bays
	for k in strips:
		var t0 := float(k) / strips
		var t1 := float(k + 1) / strips
		_quad(corner.call(t0, y0), corner.call(t1, y0), corner.call(t1, y1), corner.call(t0, y1), n, frame,
				uv.call(t0, y0), uv.call(t1, y0), uv.call(t1, y1), uv.call(t0, y1), y1 - _g)
	var bay := width / bays
	var mt := 0.045 / width
	for r in cuts.size() - 1:
		var lo := float(cuts[r]) + 0.05
		var hi := float(cuts[r + 1]) - 0.05
		for k in bays:
			var t0 := float(k) / bays + mt
			var t1 := float(k + 1) / bays - mt
			var a: Vector3 = corner.call(t0, lo) + n * 0.03
			var b: Vector3 = corner.call(t1, lo) + n * 0.03
			var c: Vector3 = corner.call(t1, hi) + n * 0.03
			var d: Vector3 = corner.call(t0, hi) + n * 0.03
			var pane := _lit((k + 0.5) * bay, float(cuts[r]) + 0.1, bay)
			var col: Color = glass[mini(r, glass.size() - 1)]
			var parts: Array = [[hi, col, false]]
			if hi - lo < 1.2:
				pane = M_PAVILION + 0.96875  # a strip of spandrel glass has no room behind it
			elif mirror.is_valid():
				parts = mirror.call((k + 0.5) / bays, lo, hi)
				# A pane lit deep into the night keeps its light and takes the greyer cloud; the others keep the white.
				var rank := unpack_pane(pane).y
				if rank > 0.45 or (rank > 0.22 and parts.any(func(q: Array) -> bool: return q[2])):
					pane = M_PAVILION + 0.96875
			elif sky.a > 0.0:
				var at := a.x * 0.55 - a.z * 0.4 + lo * 0.9
				col = col.lerp(sky, clampf(0.45 + 0.4 * sin(at * 0.31) + 0.3 * sin(at * 0.83 + 1.7), 0.0, 1.0))
				if unpack_pane(pane).y > 0.45:
					pane = M_PAVILION + 0.96875  # closed shop glass keeps its colour by day
				else:
					var twin := _pane_like_closed(pane, col)
					pane = twin[0]
					col = twin[1]
			var foot := lo
			for part: Array in parts:
				var top := float(part[0])
				var own := pane
				if mirror.is_valid():
					var twin := _pane_like_closed(pane, part[1]) if pane >= M_PANE else [pane, part[1]]
					own = twin[0]
					col = twin[1]
					a = corner.call(t0, foot) + n * 0.03
					b = corner.call(t1, foot) + n * 0.03
					c = corner.call(t1, top) + n * 0.03
					d = corner.call(t0, top) + n * 0.03
				_mode = _reel_pane(a, b, d, own)
				if own < M_PANE:
					# The uv holds the shader's own mullion off the pane. Its height stands over the street
					# lamps' wash (building.gdshader, gone at 12 m): on pale mirror glass that wash read as lit plaster.
					var v := Vector2(12.1, 12.8) if sky.a > 0.0 else Vector2(3.0, 3.7)
					_quad(a, b, c, d, n, col, Vector2(0.24, v.x), Vector2(0.84, v.x), Vector2(0.84, v.y), Vector2(0.24, v.y), v.y + 0.1)
				else:
					var up := Vector2(0.0, 12.0 if sky.a > 0.0 else 0.0)  # over the lamps' wash, as the closed panes
					_quad(a, b, c, d, n, col, uv.call(t0, foot) + up, uv.call(t1, foot) + up, uv.call(t1, top) + up, uv.call(t0, top) + up, y1 - _g + up.y)
				foot = top
	_mode = M_STONE
	if fin > 0.0:
		var along := (p10 - p00).normalized()
		for k in bays + 1:
			var t := clampf(float(k) / bays, fin_w * 0.5 / width, 1.0 - fin_w * 0.5 / width)
			var lo: Vector3 = corner.call(t, y0)
			var hi: Vector3 = corner.call(t, y1)
			var s := along * fin_w * 0.5
			var o := n * fin
			_quad(lo - s + o, lo + s + o, hi + s + o, hi - s + o, n, frame)
			_quad(lo - s, lo - s + o, hi - s + o, hi - s, -along, frame.darkened(0.22))
			_quad(lo + s + o, lo + s, hi + s, hi + s + o, along, frame.darkened(0.22))
	_mode = keep


## An office pane that shows by day what closed glass (M_PAVILION + 0.96875) in `col` shows beside it:
## [its material, its vertex colour]. building.gdshader typed_pane mixes 0.7 of a glass tone hashed
## from the pane's number with 0.135 of the vertex colour, so this takes the room pick (on the same
## side of the cool and warm split, the same night rank) whose tone comes nearest and lets the colour make up the rest.
func _pane_like_closed(pane: float, col: Color) -> Array:
	var was := unpack_pane(pane)
	if int(was.x) != PANE_OFFICE_ROOM:
		return [pane, col]
	const DAY_SKY := Color(0.66, 0.8, 0.91)  # time_of_day.gd's day `sky_colour`
	var want := col.srgb_to_linear().lerp(DAY_SKY.srgb_to_linear(), 0.16) * 0.98
	var dark := Color(0.22, 0.27, 0.34).srgb_to_linear()
	var pale := Color(0.55, 0.66, 0.77).srgb_to_linear()
	var best := [pane, col]
	var best_off := INF
	for k in 32:
		var pick := (k + 0.5) / 32.0
		if (pick >= 0.8) != (was.z >= 0.8):
			continue
		var code := pack_pane(PANE_OFFICE_ROOM, was.y, pick)
		var p := (floorf((code - M_PANE) * 4096.0) + 0.5) / 4096.0
		var tone := _shader_hash12(Vector2(floorf(p * 97.0) + p * 31.0, floorf(p * 311.0) + p * 31.0))
		var rest := (want - dark.lerp(pale, tone * tone) * 0.7) * (1.0 / 0.135)
		var paint := rest.clamp(Color(0, 0, 0, 0), Color(1, 1, 1, 1))
		var off := absf(rest.r - paint.r) + absf(rest.g - paint.g) + absf(rest.b - paint.b)
		if off < best_off - 0.001:
			best_off = off
			paint.a = 1.0
			best = [code, paint.linear_to_srgb()]
	return best


## common.gdshaderinc's hash12, for the few places that must know what the shader will draw.
static func _shader_hash12(p: Vector2) -> float:
	var q := Vector3(fposmod(p.x * 0.1031, 1.0), fposmod(p.y * 0.1031, 1.0), fposmod(p.x * 0.1031, 1.0))
	var d := q.dot(Vector3(q.y, q.z, q.x) + Vector3.ONE * 33.33)
	return fposmod((q.x + q.y + 2.0 * d) * (q.z + d), 1.0)


## Stone slab cladding (The Nest's stair core, 2026-12-24): courses about `course` metres tall of
## slabs of uneven length laid in a running bond, each slab in one of `tones` by where it lies, flat on
## the face with a hairline of the wall between them. 2 triangles a slab.
func kit_slab_cladding(u0: float, u1: float, y0: float, y1: float, course: float, slab: float, tones: Array) -> void:
	if u1 - u0 < 0.3 or tones.is_empty():
		return
	var rows := maxi(1, roundi((y1 - y0) / course))
	var h := (y1 - y0) / rows
	for r in rows:
		var u := u0
		var k := 0
		while u < u1 - 0.05:
			var hash := _hash01(float(r) * 1.7 + 0.3, float(k) * 2.9 + 1.1)
			var w := slab * (0.6 + 0.8 * hash)
			if k == 0 and r % 2 == 1:
				w *= 0.55
			var end := u + w
			if u1 - end < slab * 0.4:
				end = u1
			var tone: Color = tones[mini(int(_hash01(float(k) * 5.3 + 0.7, float(r) * 3.1) * tones.size()), tones.size() - 1)]
			_kquad(u + 0.02, end - 0.02, y0 + h * r + 0.02, y0 + h * (r + 1) - 0.02, _face + 0.03, tone)
			u = end
			k += 1


## Cut flagstones on a wall. Each strip has its own pitched joints and some
## stones split diagonally. The two halves share a cut, leaving a thin grout line.
## Set the front before calling so the bond varies with its world position.
func kit_flagstones(u0: float, u1: float, y0: float, y1: float, tones: Array) -> void:
	if u1 - u0 < 0.2 or y1 - y0 < 0.2 or tones.is_empty():
		return
	var cols := maxi(1, roundi((u1 - u0) / 0.82))
	var pitch := (u1 - u0) / cols
	var v := _face + 0.035
	var left := u0
	for k in cols:
		var right := u1 if k == cols - 1 else u0 + pitch * (k + 0.73 + 0.54 * _hash01(k, 9.1))
		var rows := maxi(1, roundi((y1 - y0) / (0.53 + 0.43 * _hash01(k, 1.4))))
		var rise := (y1 - y0) / rows
		var a := y0
		var b := y0
		for r in rows:
			var c := y1 if r == rows - 1 else y0 + rise * (r + 0.65 + 0.7 * _hash01(k, r + 0.2))
			var d := y1 if r == rows - 1 else y0 + rise * (r + 0.65 + 0.7 * _hash01(k, r + 0.6))
			var i := int(_hash01(k + 0.3, r + 0.7) * tones.size())
			var l := left + 0.012
			var h := right - 0.012
			if _hash01(k + 0.7, r) < 0.28:
				_ktri(l, a + 0.012, h - 0.02, b + 0.012, l, c - 0.032, v, tones[i])
				_ktri(h, b + 0.032, l + 0.02, c - 0.012, h, d - 0.012, v, tones[(i + 1) % tones.size()])
			else:
				_ktrap(l, a + 0.012, c - 0.012, h, b + 0.012, d - 0.012, v, tones[i])
			a = c
			b = d
		left = right


## Two shaded facets per square give diamond-cut ashlar a readable grain at street distance.
func kit_faceted_ashlar(u0: float, u1: float, y0: float, y1: float, cell: float, stone: Color) -> void:
	var columns := maxi(1, roundi((u1 - u0) / cell))
	var courses := maxi(1, roundi((y1 - y0) / cell))
	var w := (u1 - u0) / columns
	var h := (y1 - y0) / courses
	for r in courses:
		for c in columns:
			var a := u0 + c * w
			var y := y0 + r * h
			_ktri(a, y, a + w, y, a, y + h, _face + 0.025, stone.darkened(0.13))
			_ktri(a, y + h, a + w, y, a + w, y + h, _face + 0.025, stone.lightened(0.15))


## Patterned shop film (The Nest's hairdresser, 2026-12-24): a coarse check of `col` over the glass
## from u0 to u1, y0 to y1 (absolute), squares of about `cell` metres. One layer over a pane.
## 2 triangles a coloured square.
func kit_check_film(u0: float, u1: float, y0: float, y1: float, cell: float, col: Color) -> void:
	var nu := maxi(2, roundi((u1 - u0) / cell))
	var ny := maxi(2, roundi((y1 - y0) / cell))
	var w := (u1 - u0) / nu
	var h := (y1 - y0) / ny
	for r in ny:
		for k in nu:
			if (r + k) % 2 == 0:
				_kquad(u0 + w * k, u0 + w * (k + 1), y0 + h * r, y0 + h * (r + 1), _face + 0.085, col)


## A full-height cladding face from u0 to u1, y0 to y1 (absolute) with 3D piers standing `depth`
## proud of recessed full-height glass openings (`slots`: array of [s0, s1] in local u, sorted).
## Draws solid piers, a top header band `head_h` tall, optional base band `sill_h` tall, reveal
## cheeks into each slot, and glass panes at _face + 0.04 in `glass_mode`. Zero internal overlap.
## 12 triangles + 10 per slot (12 with sill_h > 0).
func kit_slotted_wall(u0: float, u1: float, y0: float, y1: float, slots: Array, wall: Color,
		glass: Color, glass_mode := M_GLASS, head_h := 3.0, sill_h := 0.0, depth := 0.45) -> void:
	if u1 - u0 < 0.2 or y1 - y0 < 0.5:
		return
	var f := _face
	var vf := f + depth
	var vg := f + 0.04
	var ym0 := y0 + maxf(sill_h, 0.0)
	var ym1 := y1 - maxf(head_h, 0.0)
	var n_front := Vector3(_b.x, 0.0, _b.y)
	var n_right := Vector3(_a.x, 0.0, _a.y)
	var shade_cheek := wall.darkened(0.14)
	var shade_soffit := wall.darkened(0.28)
	var shade_top := wall.darkened(0.08)
	var keep := _mode
	_mode = M_STONE
	# Top header and optional base band across the whole width.
	if head_h > 0.05 and ym1 < y1:
		_kquad(u0, u1, ym1, y1, vf, wall)
	if sill_h > 0.05 and ym0 > y0:
		_kquad(u0, u1, y0, ym0, vf, wall)
	# Outer left, right and top returns closing the pier plane back to `_face`.
	var l0 := _w(u0, f)
	var l1 := _w(u0, vf)
	var r0 := _w(u1, f)
	var r1 := _w(u1, vf)
	_quad(Vector3(l0.x, y0, l0.y), Vector3(l1.x, y0, l1.y), Vector3(l1.x, y1, l1.y), Vector3(l0.x, y1, l0.y),
			-n_right, shade_cheek)
	_quad(Vector3(r1.x, y0, r1.y), Vector3(r0.x, y0, r0.y), Vector3(r0.x, y1, r0.y), Vector3(r1.x, y1, r1.y),
			n_right, shade_cheek)
	_quad(Vector3(l0.x, y1, l0.y), Vector3(r0.x, y1, r0.y), Vector3(r1.x, y1, r1.y), Vector3(l1.x, y1, l1.y),
			Vector3.UP, shade_top)
	# Piers and recessed glass slots between ym0 and ym1.
	var cur := u0
	for sl in slots:
		var s0 := clampf(float(sl[0]), cur, u1)
		var s1 := clampf(float(sl[1]), s0, u1)
		if s0 - cur > 0.05:
			_kquad(cur, s0, ym0, ym1, vf, wall)
		if s1 - s0 > 0.05 and ym1 - ym0 > 0.1:
			_kquad(s0, s1, ym0, ym1, vg, glass, glass_mode)
			var sa0 := _w(s0, vg)
			var sa1 := _w(s0, vf)
			var sb0 := _w(s1, vg)
			var sb1 := _w(s1, vf)
			_quad(Vector3(sa1.x, ym0, sa1.y), Vector3(sa0.x, ym0, sa0.y), Vector3(sa0.x, ym1, sa0.y), Vector3(sa1.x, ym1, sa1.y),
					n_right, shade_cheek)
			_quad(Vector3(sb0.x, ym0, sb0.y), Vector3(sb1.x, ym0, sb1.y), Vector3(sb1.x, ym1, sb1.y), Vector3(sb0.x, ym1, sb0.y),
					-n_right, shade_cheek)
			if head_h > 0.05:
				_quad(Vector3(sa0.x, ym1, sa0.y), Vector3(sb0.x, ym1, sb0.y), Vector3(sb1.x, ym1, sb1.y), Vector3(sa1.x, ym1, sa1.y),
						Vector3.DOWN, shade_soffit)
			if sill_h > 0.05:
				_quad(Vector3(sa0.x, ym0, sa0.y), Vector3(sb0.x, ym0, sb0.y), Vector3(sb1.x, ym0, sb1.y), Vector3(sa1.x, ym0, sa1.y),
						Vector3.UP, shade_top)
		cur = s1
	if u1 - cur > 0.05:
		_kquad(cur, u1, ym0, ym1, vf, wall)
	_mode = keep


## Overhanging horizontal ring spandrels along a curved or polygonal `arc` (world points, centred
## round `centre`) from y0 to y1 (absolute): `bands` solid rings `band_h` tall standing `proud`
## metres radially out from `arc`, with shaded soffits, top ledges, closed ends and recessed glass
## strips between them in `glass` / `glass_mode`. 12 + (6 * bands + 2 * (bands - 1)) per segment.
func kit_ring_spandrels(arc: PackedVector2Array, centre: Vector2, y0: float, y1: float,
		bands: int, band_h: float, col: Color, proud := 0.45,
		glass := PAL_GLASS_NAVY, glass_mode := M_SKIN + float(S_MIRROR) / 16.0) -> void:
	var n := arc.size()
	if n < 2 or bands < 1 or y1 <= y0:
		return
	var total_h := y1 - y0
	var gap := (total_h - float(bands) * band_h) / float(maxi(bands - 1, 1)) if bands > 1 else 0.0
	var inner_pts := PackedVector2Array()
	var outer_pts := PackedVector2Array()
	var rads := PackedVector2Array()
	for p in arc:
		var r := (p - centre).normalized()
		rads.append(r)
		inner_pts.append(p + r * 0.04)
		outer_pts.append(p + r * proud)
	var shade_soffit := col.darkened(0.28)
	var shade_top := col.darkened(0.08)
	var shade_end := col.darkened(0.14)
	var keep := _mode
	var run := 0.0
	for i in n - 1:
		var ai := inner_pts[i]
		var bi := inner_pts[i + 1]
		var ao := outer_pts[i]
		var bo := outer_pts[i + 1]
		var seg_l := ai.distance_to(bi)
		var out_n := ((rads[i] + rads[i + 1]) * 0.5).normalized()
		var n3 := Vector3(out_n.x, 0.0, out_n.y)
		for b in bands:
			var ry0 := y0 + float(b) * (band_h + gap)
			var ry1 := minf(ry0 + band_h, y1)
			_mode = M_STONE
			_quad(Vector3(ao.x, ry0, ao.y), Vector3(bo.x, ry0, bo.y), Vector3(bo.x, ry1, bo.y), Vector3(ao.x, ry1, ao.y),
					n3, col)
			_quad(Vector3(ai.x, ry0, ai.y), Vector3(bi.x, ry0, bi.y), Vector3(bo.x, ry0, bo.y), Vector3(ao.x, ry0, ao.y),
					Vector3.DOWN, shade_soffit)
			_quad(Vector3(ai.x, ry1, ai.y), Vector3(bi.x, ry1, bi.y), Vector3(bo.x, ry1, bo.y), Vector3(ao.x, ry1, ao.y),
					Vector3.UP, shade_top)
			if b < bands - 1 and gap > 0.05:
				var gy0 := ry1
				var gy1 := minf(ry1 + gap, y1)
				_mode = glass_mode
				_quad(Vector3(ai.x, gy0, ai.y), Vector3(bi.x, gy0, bi.y), Vector3(bi.x, gy1, bi.y), Vector3(ai.x, gy1, ai.y),
						n3, glass, Vector2(run, gy0 - _g), Vector2(run + seg_l, gy0 - _g),
						Vector2(run + seg_l, gy1 - _g), Vector2(run, gy1 - _g), y1 - _g)
		run += seg_l
	# End caps closing each overhanging ring cleanly at both arc ends.
	_mode = M_STONE
	for b in bands:
		var ry0 := y0 + float(b) * (band_h + gap)
		var ry1 := minf(ry0 + band_h, y1)
		var t0 := (arc[0] - arc[1]).normalized()
		var t1 := (arc[n - 1] - arc[n - 2]).normalized()
		_quad(Vector3(inner_pts[0].x, ry0, inner_pts[0].y), Vector3(outer_pts[0].x, ry0, outer_pts[0].y),
				Vector3(outer_pts[0].x, ry1, outer_pts[0].y), Vector3(inner_pts[0].x, ry1, inner_pts[0].y),
				Vector3(t0.x, 0.0, t0.y), shade_end)
		_quad(Vector3(outer_pts[n - 1].x, ry0, outer_pts[n - 1].y), Vector3(inner_pts[n - 1].x, ry0, inner_pts[n - 1].y),
				Vector3(inner_pts[n - 1].x, ry1, inner_pts[n - 1].y), Vector3(outer_pts[n - 1].x, ry1, outer_pts[n - 1].y),
				Vector3(t1.x, 0.0, t1.y), shade_end)
## A multi-storey curtain wall with projecting horizontal louvre bands at each floor line and
## optional coloured vertical accent glass strips (Dobra 55, 2026-12-20): panes at +0.03 (lit by
## the current night profile), slim vertical mullions at +0.06, and a projecting 3D louvre band
## with a shadow strip underneath at each interior cut (and at the top when `top_band`).
## `cuts` holds the absolute Y heights of the floor lines from foot to crown.
## 2 triangles a pane + 2 a mullion + 14 a louvre band.
func kit_louvre_curtain(u0: float, u1: float, cuts: Array, bay: float, glass: Color, mullion: Color,
		louvre: Color, accents: Array = [], accent_rate := 0.0, top_band := true) -> void:
	if u1 - u0 < 0.8 or cuts.size() < 2:
		return
	var f := _face
	var nb := maxi(1, roundi((u1 - u0) / maxf(bay, 0.8)))
	var w := (u1 - u0) / float(nb)
	var y_bot := float(cuts[0])
	var y_top := float(cuts[cuts.size() - 1])
	for r in cuts.size() - 1:
		var yb := float(cuts[r])
		var yt := float(cuts[r + 1])
		for k in nb:
			var c := u0 + w * (float(k) + 0.5)
			var col_h := _hash01(float(k) * 1.73 + 0.41, u0 * 0.13 + 2.9)
			var cell_h := _hash01(float(k) * 2.17 + 5.1, float(r) * 3.11 + u0 * 0.07)
			var p_col := glass
			var is_accent := not accents.is_empty() and accent_rate > 0.0 and col_h * 0.55 + cell_h * 0.45 < accent_rate
			if is_accent:
				var pick := clampi(int(floorf(_hash01(float(k) * 3.7 + float(r) * 1.3, 9.7) * float(accents.size()))), 0, accents.size() - 1)
				p_col = accents[pick]
			elif cell_h > 0.72:
				p_col = glass.lightened(0.08)
			elif cell_h < 0.22:
				p_col = glass.darkened(0.08)
			# Coloured double-skin accent panels use M_STONE so their vibrant hue holds in daylight;
			# clear vision panes use M_PANE so they reflect sky by day and light up by night profile.
			_kquad(c - w * 0.5, c + w * 0.5, yb, yt, f + 0.03, p_col, M_STONE if is_accent else _lit(c, yb))
	for k in nb + 1:
		var c := u0 + w * float(k)
		_kquad(c - 0.024, c + 0.024, y_bot, y_top, f + 0.06, mullion)
	for r in range(1, cuts.size() - 1):
		var y := float(cuts[r])
		_kbox(u0, u1, f + 0.07, f + 0.48, y - 0.16, y + 0.30, louvre)
		_kquad(u0 + 0.04, u1 - 0.04, y + 0.02, y + 0.11, f + 0.505, louvre.darkened(0.32))
		_kquad(u0, u1, y - 0.38, y - 0.16, f + 0.085, KIT_SHADE)
	if top_band:
		_kbox(u0, u1, f + 0.07, f + 0.40, y_top - 0.20, y_top + 0.16, louvre.lightened(0.06))
		_kquad(u0 + 0.04, u1 - 0.04, y_top - 0.06, y_top + 0.02, f + 0.425, louvre.darkened(0.28))


## Vertical standing-seam sheet cladding from u0 to u1, y0 to y1 (absolute), in random-width
## strips averaging `strip_w` metres with subtle tone variation `vary` and dark vertical standing
## seams between them (patinated copper on Dobra 55, 2026-12-20). Sits on layers +0.03 (seam
## backing) and +0.055 (strips), so deep windows at +0.085 sit cleanly over it. 2 + 2 a strip.
func kit_standing_seam(u0: float, u1: float, y0: float, y1: float, col: Color,
		strip_w := 1.4, vary := 0.10) -> void:
	if u1 - u0 < 0.3 or y1 - y0 < 0.3:
		return
	var f := _face
	_kquad(u0, u1, y0, y1, f + 0.03, col.darkened(0.28))
	var u := u0
	var i := 0
	var base_w := maxf(strip_w, 0.45)
	while u < u1 - 0.05:
		var sw := base_w * (0.65 + 0.70 * _hash01(float(i) * 2.31 + u0 * 0.17, y0 * 0.13 + 4.7))
		var u_next := u + sw
		if u1 - u_next < base_w * 0.45:
			u_next = u1
		var t := (_hash01(float(i) * 4.13 + 1.1, u0 * 0.29 + 7.3) - 0.5) * 2.0 * vary
		var sc := col.lightened(t) if t >= 0.0 else col.darkened(-t)
		var a := u + (0.03 if u > u0 + 0.01 else 0.0)
		var b := u_next - (0.03 if u_next < u1 - 0.01 else 0.0)
		if b - a > 0.05:
			_kquad(a, b, y0, y1, f + 0.055, sc)
		u = u_next
		i += 1


## A deep-reveal punched window at u, sill at y (absolute), opening `h` tall and 2 * `hw` wide,
## with 3D reveal cheeks and optional coloured lining `accent` (e.g. bright yellow reveals on
## Dobra 55's copper wall, 2026-12-20). Sits proud of standing-seam cladding (+0.085), with a
## framed rim at +0.085 + `depth` and four angled reveal cheeks back to the recessed pane.
## 26 triangles.
func kit_deep_window(u: float, y: float, h: float, hw: float, reveal: Color,
		glass := PAL_GLASS_DARK, frame := PAL_DARK_STEEL, depth := 0.24,
		accent := Color(0, 0, 0, 0), lights := true) -> void:
	var vb := _face + 0.085
	var vf := vb + maxf(depth, 0.12)
	var has_accent := accent.a > 0.0
	var rim := 0.18 if has_accent else 0.06
	var rim_r := 0.34 if has_accent else 0.06
	var uo0 := u - hw - rim
	var uo1 := u + hw + rim_r
	var yo0 := y - rim
	var yo1 := y + h + rim
	var ui0 := u - hw
	var ui1 := u + hw
	var yi0 := y
	var yi1 := y + h
	var inset := minf(0.16, minf(hw * 0.32, h * 0.12))
	var ug0 := ui0 + inset
	var ug1 := ui1 - inset
	var yg0 := yi0 + inset
	var yg1 := yi1 - inset
	var fcol := accent if has_accent else reveal
	var pane := _lit_flat(u, y) if lights else pack_pane(1, 0.99, 0.5)
	_kquad(ug0, ug1, yg0, yg1, vb, glass, pane)
	_kquad(uo0, uo1, yo0, yi0, vf, fcol)
	_kquad(uo0, uo1, yi1, yo1, vf, fcol)
	_kquad(uo0, ui0, yi0, yi1, vf, fcol)
	_kquad(ui1, uo1, yi0, yi1, vf, fcol)
	var keep := _mode
	_mode = M_STONE
	var pt := func(uu: float, yy: float, vv: float) -> Vector3:
		var q := _w(uu, vv)
		return Vector3(q.x, yy, q.y)
	var along := Vector3(_a.x, 0.0, _a.y)
	var out := Vector3(_b.x, 0.0, _b.y)
	_quad(pt.call(uo0, yo0, vb), pt.call(uo0, yo0, vf), pt.call(uo0, yo1, vf), pt.call(uo0, yo1, vb), -along, fcol.darkened(0.16))
	_quad(pt.call(uo1, yo0, vf), pt.call(uo1, yo0, vb), pt.call(uo1, yo1, vb), pt.call(uo1, yo1, vf), along, fcol.darkened(0.12))
	_quad(pt.call(uo0, yo1, vf), pt.call(uo1, yo1, vf), pt.call(uo1, yo1, vb), pt.call(uo0, yo1, vb), Vector3.UP, fcol.lightened(0.08))
	_quad(pt.call(uo0, yo0, vb), pt.call(uo1, yo0, vb), pt.call(uo1, yo0, vf), pt.call(uo0, yo0, vf), Vector3.DOWN, fcol.darkened(0.28))
	var emit_reveal := func(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
		var n := (b - a).cross(d - a).normalized()
		if n.dot(out) < 0.0:
			n = -n
		_quad(a, b, c, d, n, col)
	var sill_col := fcol.lightened(0.12) if has_accent else frame.lightened(0.22)
	var head_col := fcol.darkened(0.28) if has_accent else reveal.darkened(0.50)
	var left_col := fcol.darkened(0.18) if has_accent else reveal.darkened(0.45)
	var right_col := fcol if has_accent else reveal.darkened(0.26)
	emit_reveal.call(pt.call(ui0, yi0, vf), pt.call(ui1, yi0, vf), pt.call(ug1, yg0, vb), pt.call(ug0, yg0, vb), sill_col)
	emit_reveal.call(pt.call(ui1, yi1, vf), pt.call(ui0, yi1, vf), pt.call(ug0, yg1, vb), pt.call(ug1, yg1, vb), head_col)
	emit_reveal.call(pt.call(ui0, yi1, vf), pt.call(ui0, yi0, vf), pt.call(ug0, yg0, vb), pt.call(ug0, yg1, vb), left_col)
	emit_reveal.call(pt.call(ui1, yi0, vf), pt.call(ui1, yi1, vf), pt.call(ug1, yg1, vb), pt.call(ug1, yg0, vb), right_col)
	_mode = keep


## A tall dark ground-floor window with thin upright bars and a transom and, with `motif`, a U of
## two strips joined by a half round (the white glazing of Karowa 18's old theatre union hall).
func kit_u_window(u: float, y0: float, y1: float, hw: float, frame: Color, glass: Color, motif := true) -> void:
	var f := _face
	_kquad(u - hw - 0.09, u + hw + 0.09, y0 - 0.09, y1 + 0.09, f + 0.03, frame)
	_kquad(u - hw, u + hw, y0, y1, f + 0.055, glass, _lit(u, y0))
	for x: float in [-hw / 3.0, hw / 3.0]:
		_kquad(u + x - 0.035, u + x + 0.035, y0, y1, f + 0.08, frame)
	_kquad(u - hw, u + hw, y0 + 1.05, y0 + 1.13, f + 0.08, frame)
	if not motif:
		return
	var r := hw * 0.66
	var mid := y0 + 2.3
	for x: float in [-r, r]:
		_kquad(u + x - 0.09, u + x + 0.09, mid, y1 - 0.2, f + 0.11, frame)
	var centre := Vector2(u, mid)
	for k in 4:
		var a0 := Vector2.from_angle(PI + PI * k / 4.0)
		var a1 := Vector2.from_angle(PI + PI * (k + 1) / 4.0)
		var p := centre + a0 * (r + 0.09)
		var q := centre + a1 * (r + 0.09)
		var pi := centre + a0 * (r - 0.09)
		var qi := centre + a1 * (r - 0.09)
		_ktri(p.x, p.y, q.x, q.y, qi.x, qi.y, f + 0.11, frame)
		_ktri(p.x, p.y, qi.x, qi.y, pi.x, pi.y, f + 0.11, frame)


## A shop front at u from y0 to y1 (absolute), 2 * `hw` wide: a frame in `frame`, a shop window
## and a door leaf (lit together by chance), a fascia band 0.7 tall over it in `fascia` (where
## the sign goes), and when `awning` is opaque a sloped awning 1.1 m out under the fascia.
## 8 triangles, 10 with the awning.
func kit_shopfront(u: float, y0: float, y1: float, hw: float, frame: Color, glass: Color, fascia: Color,
		awning := Color(0, 0, 0, 0), independent := false) -> void:
	var f := _face
	var lit := _lit(u, y0)
	if _night_use != Use.LEGACY and _night_use != Use.SERVICE:
		lit = _retail_glass(u, y0)
	var door := lit
	if independent:
		var leaf := u + hw * 0.7
		door = _retail_glass(leaf, y0) if _night_use != Use.LEGACY and _night_use != Use.SERVICE else _lit(leaf, y0)
	_kquad(u - hw, u + hw, y0, y1, f + 0.03, frame)
	_kquad(u - hw + 0.08, u + hw * 0.4 - 0.04, y0 + 0.45, y1 - 0.08, f + 0.055, glass, lit)
	_kquad(u + hw * 0.4 + 0.04, u + hw - 0.08, y0 + 0.05, y1 - 0.08, f + 0.055, glass, door)
	_kquad(u - hw - 0.1, u + hw + 0.1, y1, y1 + 0.7, f + 0.03, fascia)
	if awning.a > 0.0:
		kit_shop_awning(u, y1, hw, awning)


## A sloping blind above an independently placed shop pane. It projects 1.1 metres.
func kit_shop_awning(u: float, y: float, hw: float, cloth: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var a := _w(u - hw, _face + 0.06)
	var b := _w(u + hw, _face + 0.06)
	var c := _w(u + hw, _face + 1.1)
	var d := _w(u - hw, _face + 1.1)
	var n := Vector3(_b.x * 0.5, 0.87, _b.y * 0.5)
	_quad(Vector3(a.x, y - 0.05, a.y), Vector3(b.x, y - 0.05, b.y), Vector3(c.x, y - 0.65, c.y),
			Vector3(d.x, y - 0.65, d.y), n, cloth)
	_mode = keep


## A tall display window behind a stone pier line, with a deep frame and a high transom.
## The lower display can take the golden pavilion tone from dusk to dawn; the transom stays dark.
## Six triangles, two more for the door's mullion.
func kit_display_window(u: float, y0: float, y1: float, hw: float, frame: Color, glass: Color,
		display := false, door := false) -> void:
	var v := _face
	var dark := M_PAVILION + 0.96875
	var pane := M_PAVILION + 0.75 if display else dark
	var transom := lerpf(y0, y1, 0.69)
	_kquad(u - hw, u + hw, y0, y1, v + 0.03, frame)
	_kquad(u - hw + 0.11, u + hw - 0.11, y0 + 0.11, transom - 0.043, v + 0.055, glass, pane)
	_kquad(u - hw + 0.11, u + hw - 0.11, transom + 0.043, y1 - 0.11, v + 0.055, glass, dark)
	if door:
		_kquad(u - 0.04, u + 0.04, y0 + 0.11, transom - 0.043, v + 0.08, frame)


## Two shelves with a box on each, seen through a kit_display_window's lower pane. `sill` is the
## window's foot. Eight triangles.
func kit_display_shelves(u: float, sill: float, hw: float, shelf: Color, goods: Color) -> void:
	var v := _face + 0.084
	for y: float in [0.47, 0.88]:
		_kquad(u - hw + 0.21, u + hw - 0.21, sill + y, sill + y + 0.055, v, shelf)
		_kquad(u - 0.37, u + 0.30, sill + y + 0.055, sill + y + 0.18, v, goods)


## One line of the shared sign font, centred at u. Each rectangle merges adjacent
## pixels into the facade mesh. Heavy lettering adds half a pixel to each stroke. A nonzero
## slope raises the baseline by that many metres for each metre to the right of the centre.
func kit_letters(text: String, u: float, y: float, h: float, colour: Color, mode := M_STONE,
		heavy := false, slope := 0.0) -> void:
	var pixel := h / 7.0
	var left := u - float(PixelFont.width(text)) * pixel * 0.5
	var top := y + h
	var scale := 4 if heavy else 1
	var cell := pixel / scale
	for ch: String in text:
		var pixels := PixelFont.pixels(ch)
		if heavy:
			# Union the expanded cells before making quads so touching strokes share a seam.
			var expanded: Dictionary[Vector2i, bool] = {}
			for p: Vector2i in pixels:
				for dy in range(-1, scale + 1):
					for dx in range(-1, scale + 1):
						expanded[p * scale + Vector2i(dx, dy)] = true
			pixels.assign(expanded.keys())
			pixels.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
		while not pixels.is_empty():
			var p := pixels[0]
			var w := 1
			while pixels.has(p + Vector2i(w, 0)):
				w += 1
			var rows := 1
			while range(w).all(func(x: int) -> bool: return pixels.has(p + Vector2i(x, rows))):
				rows += 1
			for dy in rows:
				for dx in w:
					pixels.erase(p + Vector2i(dx, dy))
			var y1 := top - float(p.y - PixelFont.BODY * scale) * cell
			var u0 := left + p.x * cell
			var u1 := left + (p.x + w) * cell
			if is_zero_approx(slope):
				_kquad(u0, u1, y1 - rows * cell, y1, _face + 0.04, colour, mode)
			else:
				var a := _w(u0, _face + 0.04)
				var b := _w(u1, _face + 0.04)
				var a_top := Vector3(a.x, y1 + slope * (u0 - u), a.y)
				var b_top := Vector3(b.x, y1 + slope * (u1 - u), b.y)
				var drop := Vector3.UP * rows * cell
				var keep := _mode
				_mode = mode
				_quad(a_top - drop, b_top - drop, b_top, a_top,
						Vector3(_b.x, 0.0, _b.y), colour)
				_mode = keep
		left += (PixelFont.char_width(ch) + PixelFont.GAP) * pixel


## A canopy over an entrance at u, its underside at y (absolute), 2 * `hw` wide and `depth` out:
## one slab 0.18 thick in `col` and the shade it throws on `wall` under it. 14 triangles.
## Seat the thin metal gate hood in the glazing so it meets the facade.
func kit_canopy(u: float, y: float, hw: float, depth: float, col: Color, wall: Color, thin := false,
		shade := true) -> void:
	var back := _face - 0.04 if thin else _face + 0.01
	_kbox(u - hw, u + hw, back, _face + depth, y, y + (0.10 if thin else 0.18), col)
	if shade:
		kit_shade(u - hw, u + hw, y, 0.24 if thin else 0.5, wall)


## A run of tapering brackets beneath a projecting cornice or canopy. Centres are in the current
## front. The bracket's upper arm reaches out from the face, with a tall foot against the wall.
func kit_corbel_run(cols: Array, y: float, depth: float, col: Color) -> void:
	var hw := 0.11
	var drop := minf(0.82, depth * 0.62)
	var keep := _mode
	_mode = M_STONE
	for u: float in cols:
		var a := _w(u - hw, _face + 0.01)
		var b := _w(u + hw, _face + 0.01)
		var c := _w(u - hw, _face + depth)
		var d := _w(u + hw, _face + depth)
		var heel_l := Vector3(a.x, y - drop, a.y)
		var heel_r := Vector3(b.x, y - drop, b.y)
		var tip_l := Vector3(c.x, y, c.y)
		var tip_r := Vector3(d.x, y, d.y)
		var along := Vector3(_a.x, 0.0, _a.y)
		var uv := Vector2(-1.0, -1.0)
		_tri(heel_l, tip_l, Vector3(a.x, y, a.y), -along, col, uv, uv, uv, -1.0)
		_tri(heel_r, tip_r, Vector3(b.x, y, b.y), along, col, uv, uv, uv, -1.0)
		_quad(heel_l, heel_r, tip_r, tip_l, (heel_r - heel_l).cross(tip_l - heel_l).normalized(), col)
	_mode = keep


## A shallow metal entrance canopy raked down from the wall, with fascia, soffit and shade.
func kit_sloped_canopy(u0: float, u1: float, y: float, depth: float, col: Color, wall: Color,
		fascia := Color.TRANSPARENT) -> void:
	var v := _face + depth
	var a := _w(u0, _face + 0.01)
	var b := _w(u1, _face + 0.01)
	var c := _w(u1, v)
	var d := _w(u0, v)
	var rise := depth * 0.21
	var thick := Vector3.UP * 0.16
	var p := Vector3(a.x, y + rise, a.y)
	var q := Vector3(b.x, y + rise, b.y)
	var r := Vector3(c.x, y, c.y)
	var s := Vector3(d.x, y, d.y)
	var n := (q - p).cross(s - p).normalized()
	var keep := _mode
	_mode = M_STONE
	_quad(p + thick, q + thick, r + thick, s + thick, -n, col)
	_quad(p, q, r, s, n, col.darkened(0.20))
	var out := Vector3(_b.x, 0.0, _b.y)
	if fascia.a > 0.0:
		var line := thick * 0.67
		_quad(s, r, r + line, s + line, out, fascia)
		_quad(s + line, r + line, r + thick, s + thick, out, PAL_WHITE_STONE)
	else:
		_quad(s, r, r + thick, s + thick, out, col)
	var along := Vector3(_a.x, 0.0, _a.y)
	_quad(p, s, s + thick, p + thick, -along, col)
	_quad(q, r, r + thick, q + thick, along, col)
	kit_shade(u0, u1, y + rise, 0.46, wall)
	_mode = keep


## Glazed saw-tooth canopy with a long sloping pane and a steep metal return per bay
## (Emilii Plater 49). Each folded bay stands forward of the pier line. The outer
## glass apron and the two end plates close the folds when seen from the pavement.
func kit_pleated_canopy(u0: float, u1: float, y: float, bays: int, depth: float,
		rise: float, glass: Color, frame: Color) -> void:
	var step := (u1 - u0) / bays
	var depth_axis := Vector3(_b.x, 0.0, _b.y)
	var side := Vector3(_a.x, 0.0, _a.y)
	var keep := _mode
	for k in bays:
		var u := u0 + k * step
		var root := _w(u, _face - 0.08)
		var a := Vector3(root.x, y, root.y)
		var b := a + side * step * 0.78 + Vector3.UP * rise
		var c := a + side * step
		var d := a + depth_axis * depth
		var e := b + depth_axis * depth
		var f := c + depth_axis * depth
		var up := depth_axis.cross(b - a).normalized()
		var return_up := depth_axis.cross(c - b).normalized()
		_mode = M_GLASS_ROOF + 0.75
		_quad(a, b, e, d, up, glass)
		_mode = M_STONE
		_quad(b, c, f, e, return_up, frame)
		var drop := Vector3.UP * 0.28
		_quad(d - drop, e - drop, e, d, depth_axis, glass.darkened(0.16))
		_quad(e - drop, f - drop, f, e, depth_axis, frame)
		if k == 0:
			_quad(a - drop, d - drop, d, a, -side, frame)
		if k == bays - 1:
			_quad(c - drop, f - drop, f, c, side, frame)
		_quad(d - drop, f - drop, c - drop, a - drop, Vector3.DOWN, glass.darkened(0.27))
	_mode = keep


## The raked nightclub canopy: open steel longitudinals with arched luminous cross ribs.
## The outer edge rises by half its projection. The tube strips share the building mesh.
func kit_raked_lattice_canopy(u: float, y: float, hw: float, depth: float, steel: Color, tube: Color) -> void:
	var root := _face + 0.06
	var rise := depth * 0.5
	for i in 5:
		var across := -1.0 + i * 0.5
		var x := u + hw * across
		var h := y + hw * 0.22 * (1.0 - across * across) - 0.055
		var a := _w(x, root)
		var b := _w(x, root + depth)
		var w := Vector3(_a.x, 0.0, _a.y) * 0.043
		var p := Vector3(a.x, h, a.y)
		var q := Vector3(b.x, h + rise, b.y)
		for n: Vector3 in [Vector3.UP, Vector3.DOWN]:
			_quad(p - w, p + w, q + w, q - w, n, steel)
	var keep := _mode
	_mode = M_LAMP
	for i in 6:
		var v := depth * (0.18 + i * 0.164)
		var offset := Vector3(_b.x, 0.5, _b.y) * 0.045
		for j in 4:
			var s0 := -1.0 + j * 0.5
			var s1 := s0 + 0.5
			var a := _w(u + hw * s0, root + v)
			var b := _w(u + hw * s1, root + v)
			var p := Vector3(a.x, y + v * 0.5 + hw * 0.22 * (1.0 - s0 * s0), a.y)
			var q := Vector3(b.x, y + v * 0.5 + hw * 0.22 * (1.0 - s1 * s1), b.y)
			_quad(p - offset, q - offset, q + offset, p + offset, Vector3.UP, tube)
			_quad(p - offset - Vector3.UP * 0.02, q - offset - Vector3.UP * 0.02,
					q + offset - Vector3.UP * 0.02, p + offset - Vector3.UP * 0.02, Vector3.DOWN, tube)
	_mode = keep


## Rooftop cooling units on a continuous service curb, each with a dark fan on its lid.
func kit_cooling_row(u: float, v: float, y: float, count: int, spacing: float, size: Vector2, metal: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var half := size * 0.5
	_lbox(u, v, spacing * (count - 1) * 0.5 + half.x + 0.13, half.y + 0.14, y - 0.08, y + 0.24, PAL_DARK_STEEL)
	for k in count:
		var at := u + (k - (count - 1) * 0.5) * spacing
		_lbox(at, v, half.x, half.y, y + 0.24, y + 1.08, metal)
		_cap(_circle(_w(at, v), minf(half.x, half.y) * 0.68, 8), y + 1.112, PAL_IRON)
	_mode = keep


## A flat roof with an open, rectangular mechanical well. The caller fits the well within the ring.
func kit_roof_service_well(ring: PackedVector2Array, well: Rect2, top: float, depth: float,
		membrane: Color, lining: Color) -> void:
	var extent := Rect2()
	for p: Vector2 in ring:
		var d := p - _o
		extent = extent.expand(Vector2(d.dot(_a), d.dot(_b)))
	extent = extent.grow(1.0)
	var keep := _mode
	_mode = M_STONE
	# The four pieces meet the opening edge to edge and leave the pit genuinely below the roof.
	for r: Rect2 in [Rect2(extent.position, Vector2(well.position.x, extent.end.y) - extent.position),
			Rect2(Vector2(well.end.x, extent.position.y), extent.end - Vector2(well.end.x, extent.position.y)),
			Rect2(Vector2(well.position.x, extent.position.y), Vector2(well.size.x, well.position.y - extent.position.y)),
			Rect2(Vector2(well.position.x, well.end.y), Vector2(well.size.x, extent.end.y - well.end.y))]:
		var middle := r.get_center()
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(ring,
				_rect(middle.x, middle.y, r.size.x * 0.5, r.size.y * 0.5)):
			_cap(piece, top, membrane)
	var c := well.get_center()
	var inner := kit_ccw(_rect(c.x, c.y, well.size.x * 0.5, well.size.y * 0.5))
	_cap(inner, top - depth, lining)
	for i in inner.size():
		var a := inner[i]
		var b := inner[(i + 1) % inner.size()]
		_wall(a, b, top - depth, top, -_out(inner, a, b), lining)
	_mode = keep


## A rectangular planter with a clipped hedge.
func kit_hedge_planter(u: float, v: float, y: float, size: Vector2, wall: Color, leaves: Color) -> void:
	var half := size * 0.5
	var keep := _mode
	_mode = M_STONE
	_lbox(u, v, half.x, half.y, y - 0.06, y + 0.42, wall)
	var crown := _rect(u, v, half.x - 0.18, half.y - 0.16)
	_frustum(_rect(u, v, half.x - 0.09, half.y - 0.08), y + 0.39, crown, y + 0.82, leaves)
	_cap(crown, y + 0.82, leaves.lightened(0.12))
	_mode = keep


## Compact roof-deck play area: impact mat, four posts, platform and one downhill chute.
func kit_play_deck(at: Vector2, y: float) -> void:
	var keep := _mode
	_mode = M_STONE
	_cap(_rect(at.x, at.y, 2.4, 2.45), y + 0.038, Color("#b88f75"))
	for u: float in [-0.62, 0.62]:
		for v: float in [-1.13, 0.07]:
			_lbox(at.x + u, at.y + v, 0.074, 0.074, y + 0.02, y + 1.55, PAL_DARK_STEEL)
	_lbox(at.x, at.y - 0.53, 0.58, 0.57, y + 1.12, y + 1.31, PAL_TIMBER)
	var from := _w(at.x, at.y + 0.04)
	var to := _w(at.x, at.y + 2.04)
	_beam(Vector3(from.x, y + 1.29, from.y), Vector3(to.x, y + 0.20, to.y), 0.69, Color("#638085"), false)
	_mode = keep


## A round silver duct fixed to a wall, with a quarter bend from the upright to its horizontal run.
## A negative run puts the horizontal section to the left.
func kit_bent_duct(u: float, y: float, run: float, height: float, radius: float, colour: Color) -> void:
	var side := signf(run)
	var bend := radius * 2.0
	var path: Array[Vector2] = [Vector2(u, y)]
	var axis: Array[Vector2] = [Vector2(side, 0)]
	for i in 4:
		var angle := PI * i / 6.0
		var n := Vector2(side * cos(angle), -sin(angle))
		path.append(Vector2(u + side * bend, y + height - bend) - n * bend)
		axis.append(n)
	path.append(Vector2(u + run, y + height))
	axis.append(Vector2(0, -1))
	var rings: Array[PackedVector3Array] = []
	for i in path.size():
		var ring := PackedVector3Array()
		for j in 6:
			var angle := TAU * j / 6.0
			var section := path[i] + axis[i] * (radius * cos(angle))
			var q := _w(section.x, _face + radius + 0.025 + radius * sin(angle))
			ring.append(Vector3(q.x, section.y, q.y))
		rings.append(ring)
	var keep := _mode
	_mode = M_STEEL
	for i in rings.size() - 1:
		var a := rings[i]
		var b := rings[i + 1]
		var centre := (a[0] + a[3] + b[0] + b[3]) * 0.25
		for j in 6:
			var k := (j + 1) % 6
			var normal := ((a[j] + a[k] + b[j] + b[k]) * 0.25 - centre).normalized()
			_quad(a[j], a[k], b[k], b[j], normal, colour)
	_mode = keep


## A balcony run split into `n` flats' balconies (the PRL block's long gallery of balconies): a
## `kit_balcony_run` from u0 to u1 on the floor at y (absolute) and `n` - 1 partition screens
## 2.3 high between neighbours, in `rail` darkened. 20 triangles + 4 a partition.
func kit_balcony_cells(u0: float, u1: float, y: float, n: int, kind: Rail, rail: Color, slab: Color,
		depth := 1.2, wall := Color(0, 0, 0, 0)) -> void:
	kit_balcony_run(u0, u1, y, kind, rail, slab, depth, wall)
	var keep := _mode
	_mode = M_STONE
	var screen := rail.darkened(0.12)
	for k in range(1, maxi(n, 1)):
		var c := lerpf(u0, u1, float(k) / float(n))
		var a := _w(c, _face + 0.02)
		var b := _w(c, _face + depth - 0.02)
		_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b.x, y + 2.3, b.y), Vector3(a.x, y + 2.3, a.y),
				Vector3(_a.x, 0.0, _a.y), screen)
		_quad(Vector3(b.x, y, b.y), Vector3(a.x, y, a.y), Vector3(a.x, y + 2.3, a.y), Vector3(b.x, y + 2.3, b.y),
				Vector3(-_a.x, 0.0, -_a.y), screen)
	_mode = keep


## One storey of a balcony stack whose outer edge is the front itself and whose rooms stand `depth`
## behind it (Młotek's ends): the slab's edge, floor and underside at y (absolute), and a solid rail
## up to 0.38 over the floor, low because a `kit_trough` stands on it. Draw the back wall yourself. 8 triangles.
func kit_balcony_flush(u0: float, u1: float, y: float, depth: float, rail: Color, slab: Color, under: Color) -> void:
	_kquad(u0, u1, y - 0.45, y - 0.18, 0.0, slab)
	_kquad(u0, u1, y - 0.18, y + 0.38, 0.0, rail)
	var keep := _mode
	_mode = M_STONE
	var ring := PackedVector2Array([_w(u0, -depth), _w(u1, -depth), _w(u1, 0.0), _w(u0, 0.0)])
	_soffit(ring, y - 0.45, under)
	_quad(Vector3(ring[0].x, y, ring[0].y), Vector3(ring[1].x, y, ring[1].y), Vector3(ring[2].x, y, ring[2].y),
			Vector3(ring[3].x, y, ring[3].y), Vector3.UP, slab)
	_mode = keep


## A flower trough along a balcony's rail from u0 to u1, its underside at y (absolute), `h` tall and
## 0.2 out from the face: front, top and a darker underside, no ends. 6 triangles.
func kit_trough(u0: float, u1: float, y: float, h: float, col: Color) -> void:
	_kquad(u0, u1, y, y + h, 0.2, col)
	var keep := _mode
	_mode = M_STONE
	var ring := PackedVector2Array([_w(u0, -0.05), _w(u1, -0.05), _w(u1, 0.2), _w(u0, 0.2)])
	_soffit(ring, y, col.darkened(0.35))
	_quad(Vector3(ring[0].x, y + h, ring[0].y), Vector3(ring[1].x, y + h, ring[1].y),
			Vector3(ring[2].x, y + h, ring[2].y), Vector3(ring[3].x, y + h, ring[3].y), Vector3.UP, col)
	_mode = keep


## A chimney stack on a roof at u, `v` behind the front's line (negative v is into the building),
## from y (absolute) `h` tall, `w` along the front and 0.6 deep, in `col` with a darker cap.
## 12 triangles: three or four along a tenement's party wall say "old house" from above. An opaque
## `cap` draws the stack's top 0.35 m in that colour (a brick crown on a rendered stack, +8).
func kit_chimney(u: float, v: float, y: float, h: float, col: Color, w := 0.9, cap := Color(0, 0, 0, 0)) -> void:
	if cap.a > 0.0 and h > 0.6:
		_kbox(u - w * 0.5, u + w * 0.5, v - 0.3, v + 0.3, y, y + h - 0.35, col)
		_kbox(u - w * 0.5 - 0.04, u + w * 0.5 + 0.04, v - 0.34, v + 0.34, y + h - 0.35, y + h, cap)
		return
	_kbox(u - w * 0.5, u + w * 0.5, v - 0.3, v + 0.3, y, y + h, col)


## A row of `n` tall rectangular depot portals (tram depot, fire station, railway shed) from u0
## to u1, y0 to y1 (absolute), with dark interior recess (warm M_PAVILION night glow for bay
## indices listed in `open_bays`), folding double door leaves in `door`, piers in `pier`, a
## projecting lintel cornice at `y1`, optional white track-number plaques in `plaque`, and when
## `attic_top > y1 + 0.5` an articulated panelled attic parapet up to `attic_top`.
## About 14 + 16 * n triangles (14 + 22 * n with attic parapet).
func kit_depot_bays(u0: float, u1: float, y0: float, y1: float, n: int, pier: Color,
		door: Color, dark: Color, attic_top := 0.0, plaque := Color(0, 0, 0, 0),
		open_bays: Array = []) -> void:
	if n < 1 or u1 - u0 < 2.0 or y1 - y0 < 2.0:
		return
	var f := _face
	var pw := clampf((u1 - u0) / (float(n) * 6.0), 0.48, 0.72)
	var bay := (u1 - u0 - pw) / float(n)
	var head := y1 - 0.62
	var lintel_bot := y1 - 0.20
	for k in n:
		var a := u0 + bay * float(k) + pw
		var b := u0 + bay * float(k + 1)
		var mid := (a + b) * 0.5
		var is_open := open_bays.has(k)
		_kquad(a - 0.02, b + 0.02, y0, head, f + 0.03, dark, M_STONE)
		if is_open:
			var leaf_w := minf(0.46, (b - a) * 0.16)
			_kquad(a, a + leaf_w, y0, head, f + 0.055, door)
			_kquad(b - leaf_w, b, y0, head, f + 0.055, door)
			var gx0 := a + leaf_w + 0.20
			var gx1 := b - leaf_w - 0.20
			if gx1 - gx0 > 0.4:
				_kquad(gx0, gx1, y0 + 0.30, head - 0.85, f + 0.055, dark.darkened(0.25), M_PAVILION + 0.75)
		else:
			_kquad(a + 0.02, mid - 0.04, y0, head, f + 0.055, door)
			_kquad(mid + 0.04, b - 0.02, y0, head, f + 0.055, door)
		_kquad(a, b, head - 0.18, head, f + 0.08, KIT_SHADE)
		if plaque.a > 0.0:
			_kquad(mid - 0.22, mid + 0.22, head + 0.06, lintel_bot - 0.04, f + 0.105, plaque)
	for k in n + 1:
		var p := u0 + bay * float(k)
		_kquad(p, p + pw, y0, head, f + 0.08, pier)
	_kquad(u0, u1, head, lintel_bot, f + 0.08, pier.lightened(0.03))
	_kbox(u0 - 0.05, u1 + 0.05, f + 0.01, f + 0.22, lintel_bot, y1, pier.lightened(0.05))
	if attic_top > y1 + 0.5:
		var cop_bot := attic_top - 0.22
		for k in n:
			var a := u0 + bay * float(k) + pw
			var b := u0 + bay * float(k + 1)
			_kquad(a + 0.14, b - 0.14, y1 + 0.34, cop_bot - 0.22, f + 0.03, pier.darkened(0.09))
			_kquad(a + 0.14, b - 0.14, cop_bot - 0.36, cop_bot - 0.22, f + 0.055, KIT_SHADE)
		for k in n + 1:
			var p := u0 + bay * float(k)
			_kquad(p + 0.06, p + pw - 0.06, y1, cop_bot, f + 0.055, pier)
		_kbox(u0 - 0.05, u1 + 0.05, f + 0.01, f + 0.20, cop_bot, attic_top, pier.lightened(0.05))


## Blind service intake. The steel blades sit proud of a continuous dark backing.
func kit_intake(u0: float, u1: float, y0: float, y1: float, blades: int, steel: Color) -> void:
	_kquad(u0, u1, y0, y1, _face + 0.06, PAL_IRON)
	var pitch := (y1 - y0) / blades
	for i in blades:
		var y := y0 + i * pitch
		_kquad(u0 + 0.12, u1 - 0.12, y, y + pitch * 0.42, _face + 0.1, steel)


## A sloping café awning, with a shaded underside and hanging valance.
func kit_cafe_awning(u: float, y: float, width: float, cloth: Color) -> void:
	var p := _w(u, _face)
	var mid := Vector3(p.x, y, p.y)
	var side := Vector3(_a.x, 0.0, _a.y) * (width * 0.5)
	var out := Vector3(_b.x, 0.0, _b.y)
	var lip := mid + out * 3.0 - Vector3.UP * 0.9
	var up := (Vector3.UP + out * 0.3).normalized()
	var drop := Vector3.UP * 0.05
	var keep := _mode
	_mode = M_STONE
	_quad(mid - side, mid + side, lip + side, lip - side, up, cloth)
	_quad(mid - side - drop, mid + side - drop, lip + side - drop, lip - side - drop, -up, cloth.darkened(0.25))
	_quad(lip - side, lip + side, lip + side - drop * 8, lip - side - drop * 8, out, cloth.darkened(0.08))
	_mode = keep


## Ribbed barrel light, or a straight gable with two facets. The ribs follow the arch
## a little above the warm glazing. Solid end cheeks close the vault down to the curb.
func kit_glass_vault(start: Vector2, end: Vector2, y: float, half_width: float, rise: float,
		ribs: int, glass: Color, trim: Color, gabled := false) -> void:
	var keep := _mode
	var run := Vector3(end.x - start.x, 0.0, end.y - start.y)
	var axis := run.normalized()
	var across := axis.cross(Vector3.UP)
	var foot := Vector3(start.x, y, start.y)
	var count := 2 if gabled else 6
	var uv := Vector2(-1, -1)
	for i in count:
		var t := 2.0 * i / count - 1.0
		var s := 2.0 * (i + 1) / count - 1.0
		var a := foot + across * (t * half_width) + Vector3.UP * (rise * (1.0 - t * t))
		var b := foot + across * (s * half_width) + Vector3.UP * (rise * (1.0 - s * s))
		var n := (b - a).cross(axis).normalized()
		_mode = M_GLASS_ROOF
		_quad(a, b, b + run, a + run, n, glass)
		_mode = M_STONE
		_tri(foot, a, b, -axis, trim, uv, uv, uv, -1.0)
		_tri(foot + run, a + run, b + run, axis, trim, uv, uv, uv, -1.0)
		for j in ribs:
			var off := run * ((j + 0.5) / ribs) + Vector3.UP * 0.065
			var w := axis * (0.09 if gabled else 0.18)
			_quad(a + off - w, b + off - w, b + off + w, a + off + w, n, trim)
	_mode = keep


## A pitched hipped industrial roof skylight lantern standing on a flat or sloped roof in the
## current local frame (`_o`, `_a`, `_b`): centred at `(cu, cv)` with half-sizes `(hu, hv)`,
## sitting on `y_base + (u - cu) * slope_u + (v - cv) * slope_v`, rising `rise` m above the deck.
## Ridge runs along the longer axis; metal curb sinks 0.18 m into the slope so nothing floats.
## 22 triangles per lantern.
func kit_shed_lantern(cu: float, cv: float, hu: float, hv: float, y_base: float, rise: float,
		slope_u: float, slope_v: float, glass: Color, metal: Color) -> void:
	if hu < 0.2 or hv < 0.2 or rise < 0.2:
		return
	var keep := _mode
	var curb_h := minf(0.26, rise * 0.28)
	var sink := 0.18
	var c_uv: Array[Vector2] = [
		Vector2(cu - hu, cv - hv), Vector2(cu + hu, cv - hv),
		Vector2(cu + hu, cv + hv), Vector2(cu - hu, cv + hv),
	]
	var bot: Array[Vector3] = []
	var top: Array[Vector3] = []
	for p: Vector2 in c_uv:
		var wp := _w(p.x, p.y)
		var yr := y_base + (p.x - cu) * slope_u + (p.y - cv) * slope_v
		bot.append(Vector3(wp.x, yr - sink, wp.y))
		top.append(Vector3(wp.x, yr + curb_h, wp.y))
	var centre_w := _w(cu, cv)
	var centre_v := Vector3(centre_w.x, y_base, centre_w.y)
	_mode = M_STONE
	for i in 4:
		var a := bot[i]
		var b := bot[(i + 1) % 4]
		var c := top[(i + 1) % 4]
		var d := top[i]
		var mid := (a + b) * 0.5 - centre_v
		var out := Vector3(mid.x, 0.0, mid.z).normalized()
		var n := (b - a).cross(d - a).normalized()
		if n.dot(out) < 0.0:
			_quad(b, a, d, c, -n, metal)
		else:
			_quad(a, b, c, d, n, metal)
	var ridge_along_v := hv >= hu
	var ins := minf(hu * 0.80, hv * 0.38) if ridge_along_v else minf(hv * 0.80, hu * 0.38)
	var r0_uv := Vector2(cu, cv - hv + ins) if ridge_along_v else Vector2(cu - hu + ins, cv)
	var r1_uv := Vector2(cu, cv + hv - ins) if ridge_along_v else Vector2(cu + hu - ins, cv)
	var r0_w := _w(r0_uv.x, r0_uv.y)
	var r1_w := _w(r1_uv.x, r1_uv.y)
	var r0 := Vector3(r0_w.x, y_base + (r0_uv.x - cu) * slope_u + (r0_uv.y - cv) * slope_v + rise, r0_w.y)
	var r1 := Vector3(r1_w.x, y_base + (r1_uv.x - cu) * slope_u + (r1_uv.y - cv) * slope_v + rise, r1_w.y)
	var slopes: Array = [
		[top[0], top[3], r1, r0], [top[1], top[2], r1, r0],
	] if ridge_along_v else [
		[top[0], top[1], r1, r0], [top[3], top[2], r1, r0],
	]
	var hips: Array = [
		[top[0], top[1], r0], [top[2], top[3], r1],
	] if ridge_along_v else [
		[top[0], top[3], r0], [top[1], top[2], r1],
	]
	var uv := Vector2(-1.0, -1.0)
	for s: Array in slopes:
		var e0: Vector3 = s[0]
		var e1: Vector3 = s[1]
		var rr1: Vector3 = s[2]
		var rr0: Vector3 = s[3]
		var n := (e1 - e0).cross(rr0 - e0).normalized()
		if n.y < 0.0:
			n = -n
		_mode = M_GLASS_ROOF + 0.75
		if (e1 - e0).cross(rr0 - e0).dot(n) >= 0.0:
			_quad(e0, e1, rr1, rr0, n, glass)
		else:
			_quad(e1, e0, rr0, rr1, n, glass)
		_mode = M_STONE
		var along := (e1 - e0).normalized() * 0.055
		var lift := n * 0.04
		for frac: float in [0.33, 0.67]:
			var lo := e0.lerp(e1, frac) + lift
			var hi := rr0.lerp(rr1, frac) + lift
			var q0 := lo - along
			var q1 := lo + along
			var q2 := hi + along
			var q3 := hi - along
			if (q1 - q0).cross(q3 - q0).dot(n) >= 0.0:
				_quad(q0, q1, q2, q3, n, metal)
			else:
				_quad(q1, q0, q3, q2, n, metal)
	_mode = M_GLASS_ROOF + 0.75
	for hp: Array in hips:
		var a: Vector3 = hp[0]
		var b: Vector3 = hp[1]
		var c: Vector3 = hp[2]
		var n := (b - a).cross(c - a).normalized()
		if n.y < 0.0:
			_tri(b, a, c, -n, glass, uv, uv, uv, -1.0)
		else:
			_tri(a, b, c, n, glass, uv, uv, uv, -1.0)
	_mode = keep


# --- the sampler ---

## One street front and one free-standing pavilion that use every kit part and style once
## (docs/design/facade-kit.md section 6): the test of `check_mesh_quality.gd` and the picture of
## the kit (`--solo=kit_sampler`). Stands at a fixed spot in the city's west.
func kit_sampler() -> void:
	var x0 := -1180.0
	var z0 := 330.0
	_g = map.terrain_height(x0, z0)
	_mode = M_STONE
	var g := _g
	var glass := PAL_GLASS_DARK
	# --- the street front: 30 m, seven bays, a banded ground floor under four storeys ---
	var wide := kit_front(Vector2(x0, z0), Vector2(x0 + 30.0, z0))
	var top := g + 19.4
	var bays := 7
	var bay := wide / bays
	kit_glass_vault(_w(2.0, -9.0), _w(8.0, -9.0), top, 1.5, 0.9, 1, PAL_GLASS_NAVY, PAL_ALUMINIUM)
	kit_cafe_awning(2.1, g + 4.6, 3.2, PAL_OCHRE)
	kit_front(Vector2(x0 + 30.0, z0 - 12.4), Vector2(x0, z0 - 12.4))
	kit_intake(1.0, 5.0, g + 1.0, g + 4.0, 6, PAL_DARK_STEEL)
	kit_front(Vector2(x0, z0), Vector2(x0 + 30.0, z0))
	var sampler_roof := _rect(wide * 0.5, -6.4, wide * 0.5, 6.0)
	_prism(sampler_roof, g, top, PAL_SANDSTONE, Color.TRANSPARENT, M_STONE)
	kit_roof_service_well(sampler_roof, Rect2(20.0, -11.6, 4.8, 2.1), top, 1.3, PAL_ROOF_GREY, PAL_DARK_STEEL)
	kit_cooling_row(wide * 0.5, -6.4, top, 3, 1.75, Vector2(1.35, 1.0), PAL_ALUMINIUM)
	kit_hedge_planter(wide * 0.5, -9.7, top, Vector2(5.0, 1.1), PAL_PALE_CONCRETE, Color("#627047"))
	kit_play_deck(Vector2(wide * 0.81, -6.4), top)
	_gable(10.0, 16.0, -7.0, 2.5, top, 1.5, PAL_CREAM_STONE, PAL_ROOF_TILE)
	kit_barrel_dormer(_w(13.0, -5.3), _b, top + 0.48, 1.35, 1.23, 0.60, PAL_ALUMINIUM)
	var centres := _spread(0.0, wide, bays)
	var recessed := Vector2(centres[5] - 0.95, centres[5] + 0.95)
	kit_wall(0.0, recessed.x, g - 0.3, g + 5.0, PAL_GREY_STONE, 0.0)
	kit_wall(recessed.y, wide, g - 0.3, g + 5.0, PAL_GREY_STONE, 0.0)
	kit_wall(recessed.x, recessed.y, g - 0.3, g + 0.2, PAL_GREY_STONE, 0.0)
	kit_wall(recessed.x, recessed.y, g + 3.6, g + 5.0, PAL_GREY_STONE, 0.0)
	kit_recessed_opening(recessed, g + 0.2, g + 3.6, PAL_GREY_STONE, PAL_OAK,
			{"kind": "door", "transom": true, "hood": true})
	kit_wall(0.0, wide, g + 5.0, top, PAL_CREAM_STONE)
	# High in the long side return, above the test shops.
	kit_front(Vector2(x0 + 30.0, z0 - 12.4), Vector2(x0 + 30.0, z0))
	_b = Vector2.RIGHT
	kit_fanlight(6.0, g + 14.0, 1.25, PAL_WHITE_STONE, PAL_ALUMINIUM, glass)
	kit_front(Vector2(x0, z0), Vector2(x0 + 30.0, z0))
	# Ground floor: shop bays, the door in the middle bay; the grooves only on the piers between.
	var spans: Array[Vector2] = []
	for k in bays:
		var c: float = centres[k]
		if k == 3:
			kit_door(c, g, 3.6, 0.95, PAL_WHITE_STONE, PAL_OAK, true)
			spans.append(Vector2(c - 1.2, c + 1.2))
		elif k == 5:
			spans.append(Vector2(recessed.x - 0.14, recessed.y + 0.14))
		else:
			kit_shop_bay(c, g + 0.5, g + 3.7, 1.5, PAL_WHITE_STONE, glass)
			spans.append(Vector2(c - 1.65, c + 1.65))
	var at := 0.0
	for s in spans:
		if s.x - at > 0.5:
			kit_bands(at + 0.1, s.x - 0.1, g, g + 4.7, 1.15, PAL_GREY_STONE)
		at = s.y
	if wide - at > 0.5:
		kit_bands(at + 0.1, wide - 0.1, g, g + 4.7, 1.15, PAL_GREY_STONE, true)
	kit_ledge(0.0, wide, g + 4.9, 0.35, PAL_WHITE_STONE)
	# Four storeys, a different window style on each; the top one mixes the plain styles.
	kit_window_grid(0.0, wide, bays, [g + 5.7], 2.4, Win.PEDIMENT, PAL_WHITE_STONE, glass, 0.7)
	kit_window_grid(0.0, wide, bays, [g + 9.7], 2.4, Win.HOODED, PAL_WHITE_STONE, glass, 0.7)
	kit_window_grid(0.0, wide, bays, [g + 13.2], 2.2, Win.FRAMED, PAL_WHITE_STONE, glass, 0.7)
	kit_ledge(0.0, wide, g + 15.8, 0.25, PAL_WHITE_STONE)
	kit_window_grid(0.0, wide, bays, [g + 16.5], 1.9, Win.ARCHED, PAL_WHITE_STONE, glass, 0.7,
			[Vector2i(0, 0), Vector2i(1, 0), Vector2i(5, 0), Vector2i(6, 0)])
	kit_window(centres[0], g + 16.5, 1.9, Win.PLAIN, PAL_WHITE_STONE, glass, 0.7)
	kit_window(centres[1], g + 16.5, 1.9, Win.SILL, PAL_WHITE_STONE, glass, 0.7)
	kit_window(centres[5], g + 16.5, 1.9, Win.SILL_HEAD, PAL_WHITE_STONE, glass, 0.7)
	kit_window(centres[6], g + 16.5, 1.9, Win.PLAIN, PAL_WHITE_STONE, glass, 0.7)
	# One balcony of each kind.
	kit_balcony(centres[1], g + 5.7, 1.2, Balcony.IRON, PAL_IRON, PAL_WHITE_STONE)
	kit_balcony(centres[5], g + 9.7, 1.2, Balcony.STONE, PAL_WHITE_STONE, PAL_PALE_CONCRETE, 1.1)
	kit_balcony(centres[2], g + 13.2, 1.2, Balcony.PARAPET, PAL_WARM_GRANITE, PAL_PALE_CONCRETE, 0.9)
	# Pilasters at the corners and either side of the door bay, the cornice and the attic.
	for pu: float in [0.35, wide - 0.35, wide * 0.5 - bay * 0.5, wide * 0.5 + bay * 0.5]:
		kit_pilaster(pu, g + 5.25, g + 18.95, PAL_WHITE_STONE)
	kit_cornice(0.0, wide, top, PAL_WHITE_STONE)
	kit_attic(0.0, wide, top + 0.5, PAL_WHITE_STONE, 1.0, Attic.BALUSTRADE)
	# --- the pavilion: 10 by 8 m, a portico on its front, 8 m east of the front ---
	var pw := kit_front(Vector2(x0 + 38.0, z0), Vector2(x0 + 48.0, z0))
	var ring := _rect(pw * 0.5, -4.0, pw * 0.5, 4.0)
	var wall_top := g + 8.0
	_prism(ring, g, wall_top, PAL_CREAM_STONE, PAL_ROOF_GREY, M_STONE, M_STONE)
	kit_ledge_ring(ring, g, 0.5, PAL_WARM_GRANITE, 0.12)
	kit_ledge_ring(ring, g + 4.7, 0.2, PAL_WHITE_STONE, 0.08)
	kit_cornice_ring(ring, g + 7.5, PAL_WHITE_STONE, 0.5, 0.7)
	kit_portico(pw * 0.5, 3.2, g, g + 4.5, 4, PAL_WHITE_STONE, PAL_ROOF_GREY, 3.0, 3, Order.TUSCAN)
	kit_door(pw * 0.5, g + 0.6, 3.4, 1.1, PAL_WHITE_STONE, PAL_OAK, true)
	kit_face(-8.0)  # the back wall: a plain parapet on the cornice
	kit_attic(0.0, pw, wall_top, PAL_WHITE_STONE, 0.9, Attic.WALL)
	kit_face(0.0)
	# The lantern on a roof slab.
	_lbox(pw * 0.5, -4.0, 2.4, 2.4, wall_top, wall_top + 0.4, PAL_ROOF_PALE)
	kit_lantern(pw * 0.5, -4.0, wall_top + 0.4, 2.4, 1.3, PAL_WHITE_STONE, PAL_PATINA_COPPER, glass, 8)
	kit_rooflight(PackedVector2Array([_w(1.0, -6.3), _w(2.1, -6.3), _w(2.1, -4.1)]),
			wall_top, 0.45, 0.38, 0.45, PAL_GLASS_PALE, PAL_ALUMINIUM)
	kit_dormer(_w(8.8, -1.2), _b, wall_top, PAL_CREAM_STONE, PAL_WHITE_STONE, glass, Dormer.GABLE)
	kit_pier_slots([2.0, 8.0], g + 0.02, g + 3.6, 0.55, 0.3, PAL_WHITE_STONE)
	kit_bracket_lantern(_w(0.84, 0.0), _b, g + 5.14, Color("#ffe090"))
	# The west side: flat lit panes.
	kit_front(Vector2(x0 + 38.0, z0 - 8.0), Vector2(x0 + 38.0, z0))
	kit_panes([1.5, 3.2, 4.8, 6.5], [g + 1.2, g + 5.1], 1.0, 1.6, glass)
	kit_segmental_panel(2.0, g + 3.05, g + 4.05, 0.65, 0.24, PAL_SANDSTONE, glass, 2)
	kit_segmental_panel(6.0, g + 3.05, g + 4.05, 0.65, 0.24, PAL_SANDSTONE, PAL_OAK)
	# The yard sides of a small house: two window rows and a stack of balconies.
	var yard := kit_ccw(PackedVector2Array([Vector2(x0 + 254.0, z0 - 8.0), Vector2(x0 + 262.0, z0 - 8.0),
			Vector2(x0 + 262.0, z0), Vector2(x0 + 254.0, z0)]))
	_prism(yard, g - 0.3, g + 6.4, PAL_CREAM_STONE, PAL_ROOF_GRAVEL, M_STONE, M_STONE)
	kit_plain_sides(yard, [g + 1.2, g + 4.1], {"h": 1.4, "hw": 0.6,
			"pitch": 2.4, "frame": PAL_WHITE_STONE, "every": 3, "rail": Rail.GLASS, "rail_colour": PAL_GLASS_PALE,
			"slab": PAL_PALE_CONCRETE}, [Vector2(x0 + 262.0, z0 - 4.0)])
	# The east side: a Corinthian colonnade under a beam.
	kit_front(Vector2(x0 + 48.0, z0), Vector2(x0 + 48.0, z0 - 8.0))
	kit_colonnade(1.2, 6.8, 2, 1.4, g, g + 4.4, PAL_WHITE_STONE, 0.3, Order.CORINTHIAN)
	kit_column(4.0, 1.4, g, g + 4.4, PAL_WHITE_STONE, 0.3, Order.FLUTED_CORINTHIAN)
	kit_ledge(0.4, 7.6, g + 4.4, 0.45, PAL_WHITE_STONE, 2.0)
	kit_front(Vector2(x0 + 48.0, z0 - 8.0), Vector2(x0 + 38.0, z0 - 8.0))
	kit_archivolt(4.0, g + 2.0, g + 3.2, 0.68, 0.14, 0.21, PAL_WHITE_STONE, 4)
	kit_arch_jambs(4.0, 0.68, g + 2.0, g + 3.2, 0.09, PAL_GREY_STONE)
	kit_arch_glass(4.0, g + 2.0, g + 3.2, 0.68, 0.06, glass)
	kit_hex_oculus(4.0, g + 5.75, 0.27, PAL_WHITE_STONE, glass)
	# --- the lean parts: a modern apartment front, 24 m and five storeys, 8 m east of the pavilion ---
	var mw := kit_front(Vector2(x0 + 56.0, z0), Vector2(x0 + 80.0, z0))
	var mtop := g + 16.6
	var plaster := PAL_WHITE_STONE
	_lbox(mw * 0.5, -5.0, mw * 0.5, 5.0, g, mtop, plaster, M_STONE, PAL_ROOF_GRAVEL)
	kit_ledge(0.0, mw, g, 0.6, PAL_DARK_GRANITE, 0.04)
	kit_flat(6.0)
	var cols := kit_rhythm(0.0, mw, [2, 1, -1, 1, 2, 2, 1, -1, 1, 2])
	var floors: Array = [g + 4.4, g + 7.3, g + 10.2, g + 13.1]
	# every bars style once on the ground floor, then the upper floors in the front's rhythm
	var styles: Array = [Bars.NONE, Bars.MULLION, Bars.CROSS, Bars.TEE, Bars.THIRDS, Bars.GRID, Bars.CROSS, Bars.NONE]
	for k in cols.size():
		kit_casement(cols[k], g + 1.2, 1.7, 0.8, PAL_DARK_STEEL, glass, styles[k], true, PAL_GREY_STONE)
	kit_casements(cols, floors, 1.5, 0.75, PAL_WHITE_STONE, glass, Bars.CROSS, true, Color(0, 0, 0, 0),
			[Vector2i(0, 1), Vector2i(0, 2), Vector2i(3, 1), Vector2i(4, 1),
			Vector2i(7, 1), Vector2i(7, 2), Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3)])
	# a lived-in home's window in each of its states
	for k in 3:
		kit_home_window(cols[3 + k], g + 13.1, 1.4, 0.8, [1, 2, 1], PAL_WHITE_STONE, glass, 0.1, k * 2 as HomeLight, true)
	kit_loggia(cols[0], g + 6.5, 2.5, 1.5, Rail.SOLID, PAL_OCHRE, plaster, glass)
	kit_loggia(cols[0], g + 9.4, 2.5, 1.5, Rail.GLASS, PAL_GLASS_PALE, plaster, glass)
	kit_loggia(cols[7], g + 6.5, 2.5, 1.5, Rail.SCREEN, PAL_IRON, plaster, glass)
	kit_loggia(cols[7], g + 9.4, 2.5, 1.5, Rail.SOLID, PAL_SIGNAL_RED, plaster, glass)
	kit_framed_loggia(cols[3], g + 6.5, 2.5, 1.4, PAL_SANDSTONE, PAL_OAK, PAL_GLASS_PALE, glass, 2)
	kit_lattice_loggia(cols[4], g + 6.5, 2.5, 1.4, PAL_SANDSTONE, PAL_ALUMINIUM, PAL_GLASS_PALE, glass, 2)
	kit_balcony_run(cols[3] - 1.4, cols[4] + 1.4, g + 12.3, Rail.GLASS, PAL_GLASS_PALE, PAL_PALE_CONCRETE, 1.2, plaster)
	kit_balcony_run(cols[1] - 1.0, cols[2] + 1.0, g + 9.4, Rail.SCREEN, PAL_IRON, PAL_PALE_CONCRETE, 1.0, plaster)
	kit_balcony_run(cols[5] - 1.0, cols[6] + 1.0, g + 6.5, Rail.SOLID, PAL_CREAM_STONE, PAL_PALE_CONCRETE, 1.0, plaster)
	kit_balcony_run(0.5, 4.5, g + 15.25, Rail.PICKET, PAL_IRON, PAL_PALE_CONCRETE, 1.5, plaster)
	kit_balcony_run(cols[0] - 0.75, cols[0] + 0.75, g + 12.6, Rail.PICKETS, PAL_IRON, PAL_PALE_CONCRETE, 0.65)
	kit_shade(0.0, mw, mtop, 0.5, plaster)
	kit_balcony_run(8.6, 12.0, g + 3.5, Rail.RAKED_WIRE, PAL_IRON, PAL_PALE_CONCRETE, 0.45)
	kit_balcony_run(16.0, 19.4, g + 3.5, Rail.IRON, PAL_IRON, PAL_PALE_CONCRETE, 0.65)
	# the block's east side: a shop floor's glazing band between piers
	kit_front(Vector2(x0 + 80.0, z0), Vector2(x0 + 80.0, z0 - 10.0))
	kit_shop_band(0.5, 9.5, g + 0.7, g + 3.6, 3.0, glass)
	kit_ledge(0.0, mw, mtop, 0.25, PAL_ALUMINIUM, 0.3)
	# --- lean parts II: three Warsaw fronts in one 42 m block, 10 m east of the modern block ---
	var ww := kit_front(Vector2(x0 + 90.0, z0), Vector2(x0 + 132.0, z0))
	var wtop := g + 17.0
	_lbox(ww * 0.5, -5.0, ww * 0.5, 5.0, g, wtop, PAL_CREAM_STONE, M_STONE, PAL_ROOF_GREY)
	kit_wall(14.0, 28.0, g - 0.3, wtop, PAL_SANDSTONE)
	kit_wall(28.0, 42.0, g - 0.3, wtop, PAL_PALE_CONCRETE)
	# the tenement (0 to 14 m): a gateway between two shops, a window head per floor, an oriel,
	# a French balcony, chimneys on the roof
	kit_gateway(7.0, g, 2.9, 1.3, PAL_WHITE_STONE, true)
	kit_shopfront(2.7, g + 0.3, g + 3.3, 1.9, PAL_DARK_STEEL, glass, PAL_OCHRE, PAL_SIGNAL_RED)
	kit_shopfront(11.3, g + 0.3, g + 3.3, 1.9, PAL_OAK, glass, PAL_DARK_GRANITE)
	kit_seamed_pitch(Vector3(2.0, wtop, -0.7), Vector3(8.0, wtop, -0.7),
			Vector3(3.0, wtop + 1.2, -3.7), Vector3(7.0, wtop + 1.2, -3.7), PAL_ROOF_GREY)
	kit_pitch_rooflight(Vector3(5.0, wtop + 0.62, -2.25), Vector2(1.1, 1.0),
			Vector2(0.0, -0.4), PAL_GREY_STONE, glass)
	kit_rooflight_grid(Rect2(9.0, -4.2, 4.0, 3.0), wtop, Vector2i(2, 2), PAL_PATINA_COPPER, glass)
	var heads: Array = [Head.GABLE, Head.HOOD, Head.LINTEL, Head.ARCH]
	var tcols: Array = [2.0, 5.3, 8.7, 12.0]
	for r in 4:
		var wy := g + 5.4 + 2.9 * r
		for c in 4:
			if c == 1 and r < 3:
				continue  # the oriel's column
			if c == 2 and r == 0:
				kit_french_balcony(tcols[c], wy - 0.8, 2.5, 0.7, PAL_WHITE_STONE, PAL_IRON, glass, PAL_WHITE_STONE)
			elif c == 3 and r == 3:
				kit_tenement_window(tcols[c], wy, 1.7, 0.6, PAL_OAK, PAL_WHITE_STONE, Head.ARCH_HOOD, glass, Bars.DIAMOND)
			else:
				var head: Head = Head.LEAN_BRACKET_HOOD if c == 3 and r == 1 else heads[r]
				kit_tenement_window(tcols[c], wy, 1.7, 0.6, PAL_OAK, PAL_WHITE_STONE, head, glass, Bars.TEE)
	kit_oriel(5.3, g + 4.5, g + 13.2, 1.3, PAL_CREAM_STONE, PAL_OAK, glass, 2.9)
	for cu: float in [1.6, 7.0, 12.4]:
		kit_chimney(cu, -2.6, wtop, 1.7, PAL_SIGNAL_RED.darkened(0.35))
	# the socialist-realist block (14 to 28 m): an arcade under lesenes
	kit_arcade(14.3, 27.7, g, g + 4.6, 4, PAL_GREY_STONE, PAL_SANDSTONE, glass, true)
	kit_lesenes(14.3, 27.7, g + 4.9, wtop - 0.6, 5, PAL_WHITE_STONE, 0.5)
	for r in 4:
		for c in 4:
			kit_casement(16.16 + 3.225 * c, g + 5.6 + 2.9 * r, 1.8, 0.7, PAL_WHITE_STONE, glass, Bars.TEE)
	# the panel block (28 to 42 m): a ribbon by the door, a canopy, the stair strip, panel
	# joints, balconies in cells
	kit_ribbon(28.6, 31.4, g + 1.0, 1.5, 0.95, PAL_WHITE_STONE, glass)
	kit_canopy(33.25, g + 2.5, 1.2, 1.4, PAL_GREY_STONE, PAL_PALE_CONCRETE)
	kit_pleated_canopy(24.0, 28.5, g + 3.9, 2, 1.45, 0.85, glass, PAL_ALUMINIUM)
	kit_raked_lattice_canopy(35.7, g + 4.9, 1.0, 1.4, PAL_IRON, Color("#9ccaff"))
	kit_scalloped_line(34.5, 37.0, g + 7.7, 2, Color("#e23cf5"))
	kit_paving_spill(34.65, 36.8, 0.22, 1.65, Color("#aa37b1"))
	kit_bent_duct(37.2, g + 0.12, 0.92, 2.66, 0.115, PAL_ALUMINIUM)
	kit_paving_trace(PackedVector2Array([Vector2(37.2, 0.45), Vector2(38.5, 0.45),
			Vector2(38.7, 1.33)]), 0.10, Color("#b9cdc5"))
	kit_stair_strip(33.25, g + 3.1, wtop - 0.4, 0.7, PAL_WHITE_STONE, glass, 2.8)
	kit_joints(28.0, 32.3, g + 3.0, wtop, 2.15, 2.8, PAL_PALE_CONCRETE)
	kit_joints(34.2, 42.0, g + 3.0, wtop, 2.6, 2.8, PAL_PALE_CONCRETE)
	for r in 5:
		var py := g + 3.9 + 2.8 * r
		kit_casement(29.1, py, 1.4, 0.7, PAL_WHITE_STONE, glass, Bars.MULLION, false)
		kit_casement(31.2, py, 1.4, 0.7, PAL_WHITE_STONE, glass, Bars.MULLION, false)
		for du: float in [35.8, 38.1, 40.4]:
			kit_casement(du, py - 0.6, 2.0, 0.6, PAL_WHITE_STONE, glass, Bars.NONE, false)
		kit_balcony_cells(34.6, 41.6, py - 0.7, 3, Rail.SOLID, PAL_OCHRE, PAL_PALE_CONCRETE, 1.1)
	# the block's east side: a curtain wall
	kit_front(Vector2(x0 + 132.0, z0), Vector2(x0 + 132.0, z0 - 10.0))
	kit_curtain(0.5, 9.5, g + 0.5, wtop - 0.5, 1.5, 3.3, PAL_GLASS_STEEL, PAL_DARK_STEEL, PAL_ALUMINIUM)
	# the block's north side: a deep 3D open round-arched arcade
	kit_front(Vector2(x0 + 132.0, z0 - 10.0), Vector2(x0 + 118.0, z0 - 10.0))
	kit_face(1.8)
	kit_open_arcade(0.5, 13.5, g, g + 5.2, 3, 1.8, 1.0, PAL_CREAM_STONE, PAL_SANDSTONE, PAL_WHITE_STONE, true, true)
	kit_face(0.0)
	# The tenement's west return: a tall lit display under a bowed bay.
	kit_front(Vector2(x0 + 90.0, z0 - 10.0), Vector2(x0 + 90.0, z0))
	kit_display_window(5.0, g + 0.22, g + 3.7, 1.22, PAL_IRON, glass, true, true)
	kit_bowed_oriel(5.0, g + 4.5, g + 7.9, 1.42, 0.68, PAL_CREAM_STONE, PAL_OAK, Bars.TEE, true, true)
	kit_front(Vector2(x0 + 133.0, z0), Vector2(x0 + 139.0, z0))
	kit_open_portal(3.0, g, g + 2.81, g + 4.76, 1.45, 2.66, 1.16,
			PAL_SANDSTONE, PAL_CREAM_STONE, true)
	# The interwar public front (142 to 152 m): fluted pilasters under a metope frieze, a Doric
	# column before them and a pointed dormer on a copper slope behind (Targowa 74, 2026-12-19).
	kit_front(Vector2(x0 + 142.0, z0), Vector2(x0 + 152.0, z0))
	_kbox(0.0, 10.0, -6.0, 0.0, g, g + 10.0, PAL_WHITE_STONE)
	kit_fluted_lesenes([1.0, 5.0, 9.0], g + 0.6, g + 7.8, 0.8, PAL_WHITE_STONE)
	kit_metope_frieze(0.0, 10.0, g + 8.0, 1.1, 2.0, PAL_WHITE_STONE, PAL_GREY_STONE)
	kit_column(5.0, 2.5, g, g + 7.0, PAL_WHITE_STONE, 0.4, Order.DORIC)
	kit_dormer(_w(2.0, -1.0), _b, g + 10.0, PAL_ROOF_DARK, PAL_WHITE_STONE, glass, Dormer.SEGMENT)
	kit_peak_dormer(Vector2(x0 + 147.0, z0 - 3.0), Vector2(0, 1), g + 10.0, 1.6, 2.0, 0.72, Color("#8a9a84"))
	kit_gabled_dormer(Vector2(x0 + 150.0, z0 - 2.9), Vector2(0, 1), g + 9.96,
			1.3, 0.97, 0.55, PAL_CREAM_STONE, PAL_ROOF_GREY, PAL_WHITE_STONE)
	# Its back: proud piers, a frieze of shields, a cartouche, a railing and a stone ball before it.
	kit_front(Vector2(x0 + 152.0, z0 - 6.0), Vector2(x0 + 142.0, z0 - 6.0))
	kit_proud_lesenes([2.0, 8.0], g + 0.6, g + 9.0, 0.9, 0.15, PAL_WHITE_STONE)
	kit_shield_frieze(0.0, 10.0, g + 9.1, 0.8, [1.0, 3.0, 5.0, 7.0, 9.0], 0.6, PAL_WHITE_STONE, PAL_GREY_STONE, true)
	kit_cartouche(5.0, g + 3.0, 1.2, 1.5, PAL_GREY_STONE)
	kit_stone_ball(5.0, 0.8, g, 0.25, PAL_WHITE_STONE)
	kit_face(1.5)
	kit_railing(0.0, 10.0, g, g + 1.8, PAL_IRON)
	kit_face(0.0)
	kit_terrace_rail(PackedVector2Array([Vector2(x0 + 142.0, z0), Vector2(x0 + 152.0, z0),
			Vector2(x0 + 152.0, z0 - 6.0), Vector2(x0 + 142.0, z0 - 6.0)]), g + 10.0, 1.05, PAL_GLASS_PALE)
	# Modern tower cladding sample (Atlas Tower, 2026-12-20): slotted pier wall and curved ring spandrels.
	kit_front(Vector2(x0 + 152.0, z0), Vector2(x0 + 152.0, z0 - 6.0))
	kit_slotted_wall(0.5, 5.5, g + 0.5, g + 9.5, [[1.5, 2.5], [3.5, 4.5]], PAL_WHITE_STONE, PAL_GLASS_NAVY, M_GLASS, 1.4, 0.0, 0.35)
	var arc_c := Vector2(x0 + 156.5, z0 - 3.0)
	var arc := PackedVector2Array()
	for k in 4:
		var ang := -PI * 0.35 + PI * 0.7 * float(k) / 3.0
		arc.append(arc_c + Vector2(cos(ang), sin(ang)) * 2.2)
	_prism(_circle(arc_c, 2.2, 8), g, g + 6.5, PAL_GLASS_NAVY, PAL_ROOF_GREY, M_SKIN + float(S_MIRROR) / 16.0, M_STONE)
	kit_ring_spandrels(arc, arc_c, g + 6.5, g + 9.8, 2, 0.9, PAL_WHITE_STONE, 0.35, PAL_GLASS_NAVY)
	# Contemporary university front (170 to 180 m): louvred curtain wall on the front, standing-seam
	# copper cladding with deep-reveal windows (plain and yellow-lined) on the back (Dobra 55, 2026-12-20).
	kit_front(Vector2(x0 + 170.0, z0), Vector2(x0 + 180.0, z0))
	_kbox(0.0, 10.0, -6.0, 0.0, g, g + 10.0, PAL_DARK_STEEL)
	kit_louvre_curtain(0.4, 9.6, [g + 0.2, g + 3.5, g + 6.7, g + 9.9], 2.0, PAL_GLASS_PALE, PAL_ALUMINIUM,
			PAL_ROOF_PALE, [Color("#a9c93a"), Color("#5fae5a")], 0.30)
	kit_front(Vector2(x0 + 180.0, z0 - 6.0), Vector2(x0 + 170.0, z0 - 6.0))
	kit_standing_seam(0.0, 10.0, g, g + 10.0, PAL_PATINA_COPPER, 1.5, 0.09)
	kit_deep_window(3.0, g + 4.5, 2.0, 0.65, PAL_PATINA_COPPER, PAL_GLASS_DARK, PAL_DARK_STEEL)
	kit_deep_window(7.0, g + 4.5, 2.0, 0.65, PAL_PATINA_COPPER, PAL_GLASS_DARK, PAL_DARK_STEEL, 0.24, Color("#e8c514"))
	# Contemporary glass-and-steel French balcony on the university block's west return (Nowowiejska 37A).
	kit_front(Vector2(x0 + 170.0, z0 - 6.0), Vector2(x0 + 170.0, z0))
	kit_french_balcony_glass(3.0, g + 4.2, 2.2, 0.8, PAL_WHITE_STONE, PAL_ALUMINIUM, glass, PAL_GLASS_PALE)
	# Industrial depot bay sample and pitched shed skylight sample (Kaweczynska 16A, 2026-12-20).
	kit_front(Vector2(x0 + 186.0, z0), Vector2(x0 + 198.0, z0))
	_kbox(0.0, 12.0, -6.0, 0.0, g, g + 8.4, PAL_CREAM_STONE)
	kit_depot_bays(0.0, 12.0, g, g + 5.8, 3, PAL_CREAM_STONE, PAL_OAK, PAL_IRON, g + 8.4, PAL_WHITE_STONE, [1])
	kit_shed_lantern(6.0, -3.0, 1.5, 2.2, g + 8.4, 1.1, 0.0, 0.0, PAL_GLASS_PALE, PAL_DARK_STEEL)
	# Contemporary double-skin research front (204 to 214 m) with a rooftop solar array (pwt, 2026-12-20).
	kit_front(Vector2(x0 + 204.0, z0), Vector2(x0 + 214.0, z0))
	_kbox(0.0, 10.0, -6.0, 0.0, g, g + 10.0, PAL_DARK_STEEL)
	kit_double_skin(0.4, 9.6, [g + 3.0, g + 6.5, g + 10.0], 1.5, PAL_GLASS_STEEL, PAL_ROOF_PALE,
			PAL_ALUMINIUM, [1])
	kit_solar_rack(1.0, 9.0, -5.0, -1.0, g + 10.0, 4, PAL_GLASS_DARK, PAL_ALUMINIUM, 1.8, 0.4)
	# A leaning glass front beside a slab-clad stone core, with a filmed shop pane (The Nest, 2026-12-24).
	_g = g
	kit_night("office_rows")
	kit_raked_curtain(Vector2(x0 + 220.0, z0), Vector2(x0 + 228.0, z0), Vector2(x0 + 219.0, z0 + 0.6),
			Vector2(x0 + 228.0, z0 + 0.6), [g, g + 3.0, g + 6.0], 5, [PAL_GLASS_STEEL, PAL_GLASS_PALE], PAL_ALUMINIUM, 0.16)
	kit_front(Vector2(x0 + 228.0, z0), Vector2(x0 + 234.0, z0))
	_kbox(0.0, 6.0, -5.0, 0.0, g, g + 8.0, PAL_DARK_GRANITE)
	kit_slab_cladding(0.0, 3.0, g + 0.2, g + 7.8, 1.2, 1.6, [PAL_GREY_STONE, PAL_GREY_GRANITE, PAL_DARK_STEEL])
	_kquad(3.4, 5.6, g + 0.2, g + 2.8, 0.05, PAL_GLASS_DARK, pack_pane(1, 0.99, 0.5))
	kit_check_film(3.4, 5.6, g + 0.2, g + 2.8, 0.45, PAL_DARK_STEEL)
	kit_face(0.06)
	kit_hotel_curtain(3.18, 5.85, g + 3.1, g + 7.9, 2, glass, PAL_PATINA_COPPER, PAL_ALUMINIUM)
	kit_face(0.0)
	# Stacked loggias of a panel block and a solid upstand on its flat roof.
	kit_front(Vector2(x0 + 238.0, z0), Vector2(x0 + 248.0, z0))
	var panel_roof := _rect(5.0, -2.4, 5.0, 2.4)
	_prism(panel_roof, g, g + 1.0, PAL_CREAM_STONE, Color.TRANSPARENT, M_STONE)
	_prism(panel_roof, g + 9.4, g + 10.1, PAL_CREAM_STONE, PAL_ROOF_DARK, M_STONE, M_STONE)
	kit_night("panel_estate", 10.1)
	kit_panel_loggias(10.0, g + 1.0, 3, 2.8, 2, PAL_WHITE_STONE, PAL_OCHRE, glass, true)
	kit_shaded_parapet_ring(panel_roof, g + 10.1, 0.32, 0.25, PAL_CREAM_STONE)
	# The Słomińskiego roof frames and round base lamp.
	kit_glazed_barrel(Rect2(0.6, -4.45, 3.0, 1.7), g + 8.0, 0.52, PAL_GLASS_PALE, PAL_ALUMINIUM)
	kit_pergola(Rect2(3.95, -4.45, 1.65, 2.6), g + 8.0, 1.0, PAL_WHITE_STONE, 1)
	kit_front(Vector2(x0 + 234.0, z0 - 5.0), Vector2(x0 + 228.0, z0 - 5.0))
	kit_round_sconce(2.65, g + 2.45, 0.19, PAL_DARK_STEEL, Color("#d6ab76"))
	kit_flagstones(3.2, 5.8, g + 3.0, g + 5.2, [PAL_SANDSTONE, PAL_CREAM_STONE, PAL_WARM_GRANITE])
