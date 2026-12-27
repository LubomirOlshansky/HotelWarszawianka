extends RefCounted
## Collects triangles with the same calls as a SurfaceTool, but files each one
## into a square tile by its centre. The city then becomes many small meshes,
## and the renderer skips the tiles that are off screen.
##
## 128 m tiles (2026-12-22, docs/architecture/graphics.md "Tiles"). Loop 2b made them 256 m, when
## the map was a fraction of today's and the iPhone's draw calls were measured with Xcode's Metal
## validation on (graphics.md 1.2): a draw costs about 1 µs, and the driving view (40 to 80 m
## tall) filled about 1 % of the house triangles it sent, twice with the sun's shadows. A quarter of
## the tile sends about half of them for some 15 more draws. `add_arrays` files ready-made
## triangles (the LoD2 buildings) into a tile, so they share its mesh and draw call.
##
## Loop 3c: while one 512 m sector is built (map_builder.gd build_sector), `only` holds its
## PER_SECTOR x PER_SECTOR tiles and every triangle filed elsewhere is dropped: a feature crossing a border is
## built whole in both sectors, and each keeps the triangles whose centre lies in it.

const TILE := 128.0
## Tiles along a side of a 512 m sector.
const PER_SECTOR := 4
## A block of WHOLE m with at most LIGHT triangles stays one mesh: cut as well, the quiet blocks
## would double the city's meshes (3,000 against 1,800) to save 3 % of the triangles sent.
const WHOLE := 256.0
const LIGHT := 10000
## A block or tile with more than HEAVY triangles is halved both ways, and so on down to CELL m: the driving view is
## about 40 m wide, so of a dense 128 m tile it shows a tenth. Most squares stay whole; the few dense ones (the
## Christmas market, the Palace, a square's tactile paving) sent most of the triangles, and cutting only them
## costs about five draws a view for half of the triangles (2026-12-26). Fewer than 6000 would cut the sent triangles by
## another quarter, for 1,700 more meshes to load.
const HEAVY := 6000
const CELL := 32.0

## Loop 3c: the tile keys kept (empty: all of them); `none` keeps nothing (the roof pass).
var only := Rect2i()
var none := false

var _tools := {}  # Vector2i -> SurfaceTool
var _extra := {}  # Vector2i -> Array of mesh arrays added whole
var vertex_count := 0
var _colour := Color.WHITE
var _normal := Vector3.UP
var _uv := Vector2.ZERO
var _uv2 := Vector2.ZERO
var _count := 0
var _v: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var _c: Array[Color] = [Color.WHITE, Color.WHITE, Color.WHITE]
var _n: Array[Vector3] = [Vector3.UP, Vector3.UP, Vector3.UP]
var _u: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var _u2: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]


func begin(_primitive: int) -> void:
	pass


func set_color(colour: Color) -> void:
	_colour = colour


func set_normal(normal: Vector3) -> void:
	_normal = normal


func set_uv(uv: Vector2) -> void:
	_uv = uv


func set_uv2(uv2: Vector2) -> void:
	_uv2 = uv2


func add_vertex(vertex: Vector3) -> void:
	_v[_count] = vertex
	_c[_count] = _colour
	_n[_count] = _normal
	_u[_count] = _uv
	_u2[_count] = _uv2
	_count += 1
	if _count < 3:
		return
	_count = 0
	var centre := (_v[0] + _v[1] + _v[2]) / 3.0
	var key := Vector2i(floori(centre.x / TILE), floori(centre.z / TILE))
	if none or (only.has_area() and not only.has_point(key)):
		return
	vertex_count += 3
	var st: SurfaceTool = _tools.get(key)
	if st == null:
		st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_tools[key] = st
	for k in 3:
		st.set_color(_c[k])
		st.set_normal(_n[k])
		st.set_uv(_u[k])
		st.set_uv2(_u2[k])
		st.add_vertex(_v[k])


## Non-indexed triangles with the same attributes this tool writes (vertex, normal, colour,
## UV, UV2), for the tile `key`.
func add_arrays(key: Vector2i, arrays: Array) -> void:
	if none or (only.has_area() and not only.has_point(key)):
		return
	vertex_count += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	if not _extra.has(key):
		_extra[key] = []
	(_extra[key] as Array).append(arrays)


static func tile_of(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / TILE), floori(p.z / TILE))


## A mesh per tile, or one for a WHOLE-sized block of tiles that is light enough not to need the
## cut. `indexed`: corners equal in every attribute are stored once and the triangles name them (the
## city's meshes: a third of the ground's vertices, two thirds of the houses', so as much less
## vertex work in every pass and less memory; the same triangles in the same order). The checks
## read plain triangles.
func meshes(indexed := false) -> Array[ArrayMesh]:
	var keys := _tools.keys()
	for key in _extra:
		if not _tools.has(key):
			keys.append(key)
	var blocks := {}  # block key -> [[tile's arrays, ...], vertices]
	for key: Vector2i in keys:
		var parts := []
		if _tools.has(key):
			parts.append((_tools[key] as SurfaceTool).commit_to_arrays())
		parts.append_array(_extra.get(key, []))
		var arrays := _joined(parts)
		var block := Vector2i(floori(key.x * TILE / WHOLE), floori(key.y * TILE / WHOLE))
		if not blocks.has(block):
			blocks[block] = [[], 0]
		(blocks[block][0] as Array).append(arrays)
		blocks[block][1] += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var out: Array[ArrayMesh] = []
	for block: Array in blocks.values():
		var tiles: Array = block[0]
		if int(block[1]) <= LIGHT * 3:
			tiles = [_joined(tiles)]
		if indexed:
			tiles = cut_heavy(tiles)
		for arrays: Array in tiles:
			var mesh := ArrayMesh.new()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, index_arrays(arrays) if indexed else arrays)
			out.append(mesh)
	return out


## `tiles` (plain triangles) with each one over HEAVY triangles in smaller squares of the map (HEAVY, CELL), by where
## its triangles' centres lie; every triangle stays in exactly one, in its order. Also for a mesh built elsewhere.
static func cut_heavy(tiles: Array) -> Array:
	var out := []
	for arrays: Array in tiles:
		var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		if v.size() <= HEAVY * 3:
			out.append(arrays)
			continue
		var cells := {}  # CELL square -> its corners' places in `arrays`
		for i in range(0, v.size(), 3):
			var c := (v[i] + v[i + 1] + v[i + 2]) / 3.0
			var key := Vector2i(floori(c.x / CELL), floori(c.z / CELL))
			if not cells.has(key):
				cells[key] = PackedInt32Array()
			var cell: Variant = cells[key]  # a cast or a typed variable would fill a copy
			for k in 3:
				cell.append(i + k)
		for at: PackedInt32Array in _squares(cells, roundi(WHOLE / CELL)):
			var cut := arrays.duplicate()
			for a in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]:
				if arrays[a] != null:
					cut[a] = _picked(arrays[a], at)
			out.append(cut)
	return out


## The `cells` joined into the largest squares, from `side` cells down to one, that hold at most HEAVY triangles (one
## cell may hold more); each square is its corners' places.
static func _squares(cells: Dictionary, side: int) -> Array[PackedInt32Array]:
	var squares := {}
	for key: Vector2i in cells:
		var at := Vector2i(floori(key.x / float(side)), floori(key.y / float(side)))
		if not squares.has(at):
			squares[at] = {}
		squares[at][key] = cells[key]
	var out: Array[PackedInt32Array] = []
	for square: Dictionary in squares.values():
		var all := PackedInt32Array()
		for part: PackedInt32Array in square.values():
			all.append_array(part)
		if side > 1 and all.size() > HEAVY * 3:
			out.append_array(_squares(square, side / 2))
			continue
		all.sort()
		out.append(all)
	return out


## The entries of `from` (a packed array) at `at`, in a new array of its type.
static func _picked(from: Variant, at: PackedInt32Array) -> Variant:
	var to: Variant = from.duplicate()
	to.resize(at.size())
	for i in at.size():
		to[i] = from[at[i]]
	return to


## Several plain triangle lists as one, in order.
static func _joined(parts: Array) -> Array:
	var arrays: Array = (parts[0] as Array).duplicate()
	for more: Array in parts.slice(1):
		for a in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]:
			arrays[a] = arrays[a] + more[a]
	return arrays


## Plain triangles' arrays with their equal corners shared (safe on a worker: no renderer calls).
static func index_arrays(arrays: Array) -> Array:
	var st := SurfaceTool.new()
	st.create_from_arrays(arrays, Mesh.PRIMITIVE_TRIANGLES)
	st.index()
	return st.commit_to_arrays()
