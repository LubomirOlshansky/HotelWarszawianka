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

## Loop 3c: the tile keys kept (empty: all of them); `none` keeps nothing (the roof pass).
var only := Rect2i()
var none := false

var _tools := {}  # Vector2i -> SurfaceTool
var _extra := {}  # Vector2i -> Array of mesh arrays added whole
var _attachments: Dictionary[Vector2i, int] = {}
var _overlays: Dictionary[Vector2i, Array] = {}  # dress in existing tiles, outside the tile split heuristic
var _covers: Dictionary[Vector2i, Array] = {}  # as `_overlays`, but drawn before the tile's own triangles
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
## UV, UV2), for the tile `key`. Attached corners share a host's batch without changing its
## split threshold. The caller files them under a tile already occupied by the host.
func add_arrays(key: Vector2i, arrays: Array, attached_vertices := 0) -> void:
	if none or (only.has_area() and not only.has_point(key)):
		return
	vertex_count += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	if not _extra.has(key):
		_extra[key] = []
	(_extra[key] as Array).append(arrays)
	if attached_vertices > 0:
		_attachments[key] = _attachments.get(key, 0) + attached_vertices


## Keep a wall's dress together in its middle's sector, even when the wall crosses a tile edge.
## Only existing tiles can take an overlay. Preserve the original light-block decision in meshes().
func add_overlay(key: Vector2i, arrays: Array, into := _overlays) -> bool:
	if none or (only.has_area() and not only.has_point(key)):
		return false
	var tile := key
	if not _tools.has(tile) and not _extra.has(tile):
		var start := Vector2i(floori(float(key.x) / PER_SECTOR), floori(float(key.y) / PER_SECTOR)) * PER_SECTOR
		var best := INF
		for x in range(start.x, start.x + PER_SECTOR):
			for z in range(start.y, start.y + PER_SECTOR):
				var at := Vector2i(x, z)
				var distance := key.distance_squared_to(at)
				if distance < best and (_tools.has(at) or _extra.has(at)):
					tile = at
					best = distance
		if best == INF:
			return false
	(into.get_or_add(tile, []) as Array).append(arrays)
	vertex_count += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	return true


## Attach a staged triangle surface that covers these tiles' own (it must lie clear above them), without changing
## their split threshold. It goes first in the mesh, so the depth test throws the covered ground out: drawn
## last, those pixels ran the ground shader twice, which cost a weak phone under Sawa's forecourt.
func add_tile_covers(surface: RefCounted) -> void:
	for key: Vector2i in surface._tools:
		add_overlay(key, (surface._tools[key] as SurfaceTool).commit_to_arrays(), _covers)


static func tile_of(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / TILE), floori(p.z / TILE))


## The city builder surveys the drawn wall triangles, including the temporary sector halo.
func triangle_batches() -> Array[PackedVector3Array]:
	var batches: Array[PackedVector3Array] = []
	for st: SurfaceTool in _tools.values():
		batches.append(st.commit_to_arrays()[Mesh.ARRAY_VERTEX])
	for tiles in [_extra, _overlays, _covers]:
		for parts: Array in tiles.values():
			for arrays: Array in parts:
				batches.append(arrays[Mesh.ARRAY_VERTEX])
	return batches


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
		if only.has_area() and not only.has_point(key):
			continue  # wall triangles temporarily kept for the sector's sign survey
		var parts := []
		if _tools.has(key):
			parts.append((_tools[key] as SurfaceTool).commit_to_arrays())
		parts.append_array(_extra.get(key, []))
		var base := _joined(parts)
		var arrays := base
		if _overlays.has(key) or _covers.has(key):
			var with_dress: Array = _covers.get(key, []).duplicate()
			with_dress.append(base)
			with_dress.append_array(_overlays.get(key, []))
			arrays = _joined(with_dress)
		var block := Vector2i(floori(key.x * TILE / WHOLE), floori(key.y * TILE / WHOLE))
		if not blocks.has(block):
			blocks[block] = [[], 0]
		(blocks[block][0] as Array).append(arrays)
		blocks[block][1] += (base[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() - _attachments.get(key, 0)
	var out: Array[ArrayMesh] = []
	for block: Array in blocks.values():
		var tiles: Array = block[0]
		if int(block[1]) <= LIGHT * 3:
			tiles = [_joined(tiles)]
		for arrays: Array in tiles:
			var mesh := ArrayMesh.new()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, index_arrays(arrays) if indexed else arrays)
			out.append(mesh)
	return out


## Keep one indexed mesh per 512 m sector for an alternate drawing, even in the
## monolithic comparison city. Tile ownership is already applied to these triangles.
func sector_meshes() -> Array[ArrayMesh]:
	var sectors := {}
	var keys := _tools.keys()
	for key in _extra:
		if not _tools.has(key):
			keys.append(key)
	for key: Vector2i in keys:
		var sector := Vector2i((Vector2(key) / PER_SECTOR).floor())
		if not sectors.has(sector):
			sectors[sector] = []
		if _tools.has(key):
			sectors[sector].append((_tools[key] as SurfaceTool).commit_to_arrays())
		sectors[sector].append_array(_extra.get(key, []))
	var out: Array[ArrayMesh] = []
	for parts: Array in sectors.values():
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, index_arrays(_joined(parts)))
		out.append(mesh)
	return out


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
