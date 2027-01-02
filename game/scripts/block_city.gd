extends RefCounted
## The Blocks level (tiers.gd): the city as stacked blocks, for phones too weak for Low. Turns one
## of a sector's building meshes into columns on a 2 m grid with steps of 2 m, the grid turned to the streets of
## the centre (GRID): a wall at another angle becomes a staircase, a pitched roof a stepped one, a tower a stack. Any mesh of the city will do (houses,
## landmarks), so nothing is modelled twice. What is low (steps, plinths, kerbs) or thin (poles) keeps
## its own triangles: a block there would stand in the road.
##
## The result has one surface: COLOR the wall's or roof's colour (sRGB), NORMAL the face's axis,
## UV.x TAG less the kind of wall (KIND_*), UV.y the height of its foot.
## blocks/building.gdshader draws the windows and the grain from the world position.

const Models := preload("res://scripts/models.gd")
const LandmarksShared := preload("res://scripts/landmarks/shared.gd")

const CELL := 2.0         ## a block's width, metres
const STEP := 2.0         ## a block's height
const LOW := 2.6          ## what rises less than this over its surroundings stays as modelled
const THIN := 1.3         ## a cell with less wall than this (metres of plan length) and no roof stays too
const SLIM := 0.45        ## a triangle narrower than this makes no block
const EMPTY := -1e6
## The grid's turn from the map's axes: 82 % of the wall length within 900 m of the Palace runs within 3 degrees
## of it (measured on centrum.json, 2026-12-25). shaders/blocks/blocks.gdshaderinc GRID is the same.
const TURN := deg_to_rad(-19.3)
const SMALL_CELLS := 40    ## a free-standing thing of fewer cells and lower than SMALL_HIGH stays as modelled: kiosks,
const SMALL_HIGH := 8.5    ## metro entrances, stairs
const LOW_HIGH := 4.6      ## so does anything lower than this however long: walls of a passage, sheds
const RISER := 2           ## steps: a rise from one block to the next up to this is roof
const GROUNDED := 8        ## added to the kind of a wall that goes down into the ground
const BURIED := 2.5        ## how far that wall's foot is under the street, metres, on average (2 to 4)
const ALIKE := 0.16        ## walls (or roofs) closer in colour than this are one house's
const HOUSE_CELLS := 6     ## a patch of colour smaller than this takes its neighbour's
const ROOF_DARK := 0.34    ## no roof is darker: it reads as a hole
const WALL_DARK := 0.26
## What UV.x starts from, so blocks/building.gdshader tells these meshes from the others with its material.
const TAG := -4000.0

const QUAD := 8            ## numbers a face (`faces`)
const KEPT := 10          ## numbers a kept triangle
const FINE := 32.0        ## a kept corner's steps in a metre
const WIRE_UV := Vector2(-20.0, -9000.0)  ## a contact wire's corner carries its way from the middle round this (map_builder.gd WIRE_UV)
const WIRE_UNDER := -8000.0  ## no other face has a UV.y under it
const WIRE_HALVES: Array[float] = [6.0, 5.0, 2.5]  ## half a wire's width there, centimetres: map_builder.gd's three wires
const WIRE_AT := 18       ## the bits of a kept triangle's colour that say so (`_pack_wire`)
const FACES: Array[Vector3] = [Vector3.UP, Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(-1, 0, 0)]
## Whether a face's corners run counter-clockwise seen from outside, (size a) x (size b) along its normal.
const TURNED: Array[bool] = [false, true, false, false, true]

## Marks a mesh that is blocks already.
const BUILT := &"blocks"

const KIND_BLANK := 0     ## a roof, a windowless wall
const KIND_HOUSE := 1
const KIND_GLASS := 2
const KIND_STONE := 3     ## a landmark's stone: tall narrow windows
const KIND_KEPT := 4      ## a triangle kept as modelled

## building.gdshader's landmark modes (M_*) that are not plain.
const M_LAMP := 10
const M_PANE := 15
const GLASS_MODES := [6, 7, 8, 12, 13]
const STONE_MODES := [2, 3, 9, 14]


## The blocks of `mesh` (null when it has no triangles). Reads the mesh on the main thread.
static func build(mesh: Mesh) -> ArrayMesh:
	if mesh == null or mesh.get_surface_count() == 0:
		return null
	var arrays := mesh.surface_get_arrays(0)
	var f := faces(arrays)
	return mesh_of(f) if not f.is_empty() else null


## The faces of a building mesh as a resource to save (null when nothing is left), and the mesh of one loaded.
static func pack(mesh: Mesh) -> Resource:
	var f := faces(mesh.surface_get_arrays(0))
	if f.is_empty():
		return null
	var out := Resource.new()
	for k: String in f:
		out.set_meta(k, f[k])
	return out


static func unpack(from: Resource) -> ArrayMesh:
	return mesh_of({"quads": from.get_meta("quads"), "kept": from.get_meta("kept")})


## Whether a sector's node is drawn with the building material, so has blocks in place of its mesh.
static func is_building(mi: MeshInstance3D, building: Material) -> bool:
	return mi != null and mi.mesh != null and mi.mesh.get_surface_count() > 0 \
			and (mi.material_override == building or mi.mesh.surface_get_material(0) == building)


## Where tools/bake_city.gd saves the blocks of a sector's piece (`<n>.res`): turning a mesh into blocks takes
## most of a second on a desktop, so the phone only loads them (sector_streamer.gd `_make`).
static func piece_path(path: String) -> String:
	return path.trim_suffix(".res") + "b.res"


## A sector's nodes as blocks: turn the building meshes and remove the painted wall slogans.
## Chain fronts are shop geometry, including the kebab stands that have no separate booth.
## The streamer does this on the main thread before the nodes join the tree.
static func convert(root: Node3D, building: Material) -> void:
	for node in root.get_children():
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null or mi.mesh.get_surface_count() == 0:
			continue
		if mi.name == &"Slogans":
			root.remove_child(mi)
			mi.free()
		elif is_building(mi, building):
			if not mi.mesh.has_meta(BUILT):
				mi.mesh = build(mi.mesh)
			mi.material_override = building


## A building mesh's faces as numbers: `quads`, QUAD a face (which way it looks, 0 up and 1 to 4 the sides; its
## corner in blocks x, y, z; its two sizes; kind; colour), and `kept`, KEPT a triangle that stays as modelled
## (nine coordinates in 1 / FINE m; colour). Each column stands together: that is what compresses to a tenth of
## the mesh's size (`pack`), and tools/bake_city.gd saves it so.
static func faces(arrays: Array) -> Dictionary:
	var quads := PackedInt32Array()
	var kept := PackedInt32Array()
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	if pos.is_empty():
		return {}
	pos = Transform3D(grid(), Vector3.ZERO) * pos
	var col: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var uv2 := PackedVector2Array()
	if arrays[Mesh.ARRAY_TEX_UV2] != null:
		uv2 = arrays[Mesh.ARRAY_TEX_UV2]
	var idx := PackedInt32Array()
	if arrays[Mesh.ARRAY_INDEX] != null:
		idx = arrays[Mesh.ARRAY_INDEX]
	else:
		idx.resize(pos.size())
		for i in pos.size():
			idx[i] = i

	var box := AABB(pos[0], Vector3.ZERO)
	for p in pos:
		box = box.expand(p)
	# The grid is the city's, so neighbouring meshes' blocks line up.
	var x0 := floori(box.position.x / CELL) - 2
	var z0 := floori(box.position.z / CELL) - 2
	var w := floori(box.end.x / CELL) + 3 - x0
	var d := floori(box.end.z / CELL) + 3 - z0
	var n := w * d
	var porch := _hotel_porch_cells().intersection(Rect2i(x0, z0, w, d))
	var exact := PackedByteArray()
	if porch.has_area():
		exact.resize(n)
		for z in range(porch.position.y, porch.end.y):
			for x in range(porch.position.x, porch.end.x):
				exact[(x - x0) + (z - z0) * w] = 1
	var lo := PackedFloat32Array()
	var hi := PackedFloat32Array()
	var roof := PackedFloat32Array()      # the roof's height at the cell's middle
	var run := PackedFloat32Array()       # metres of wall in the cell, in plan
	for a: PackedFloat32Array in [lo, hi, roof, run]:
		a.resize(n)
	lo.fill(1e6)
	hi.fill(EMPTY)
	roof.fill(EMPTY)
	run.fill(0.0)
	var wall_col := PackedVector3Array()
	var roof_col := PackedVector3Array()
	var wall_w := PackedFloat32Array()
	var roof_w := PackedFloat32Array()
	var kinds := PackedFloat32Array()     # four weights a cell
	wall_col.resize(n)
	roof_col.resize(n)
	wall_w.resize(n)
	roof_w.resize(n)
	kinds.resize(n * 4)
	var home := PackedInt32Array()        # the cell each triangle belongs to (-1: not drawn)
	home.resize(idx.size() / 3)
	var thin := PackedByteArray()          # its poles and wires
	thin.resize(home.size())

	for t in range(0, idx.size() - 2, 3):
		var i0 := idx[t]
		var a := pos[i0]
		var b := pos[idx[t + 1]]
		var c := pos[idx[t + 2]]
		var mid := (a + b + c) / 3.0
		home[t / 3] = floori(mid.x / CELL) - x0 + (floori(mid.z / CELL) - z0) * w
		var style := uv2[i0].x if not uv2.is_empty() else 0.0
		var mode := int(style) if style >= 2.0 else 0
		if mode == M_LAMP:
			home[t / 3] = -1
			continue
		var cr := (b - a).cross(c - a)
		var twice := cr.length()
		if twice < 1e-4:
			home[t / 3] = -1
			continue
		# A pole, a wire, a rail: never a block, and as modelled where no block swallows it.
		if twice < SLIM * sqrt(maxf(a.distance_squared_to(b), maxf(b.distance_squared_to(c), c.distance_squared_to(a)))):
			thin[t / 3] = 1
			continue
		var up := absf(cr.y) / twice
		var colour := Vector3(col[i0].r, col[i0].g, col[i0].b)
		var is_wall := up < 0.3
		var windowed := uv[i0].x >= 0.0 or uv[i0].y > -0.5
		var kind := KIND_BLANK
		if is_wall and windowed:
			if mode == 0:
				kind = KIND_GLASS if (style < 1.0 and col[i0].a < 0.75) or (style >= 1.0 and int((style - 1.0) * 16.0 + 0.004) == 14) else KIND_HOUSE
			elif mode in GLASS_MODES:
				kind = KIND_GLASS
			elif mode in STONE_MODES:
				kind = KIND_STONE
		if mode == M_PANE:
			kind = KIND_HOUSE
		# The edges carry a wall's whole height at every point of its run, and a roof's rim.
		var in_x := 0.0
		var in_z := 0.0
		if is_wall:
			# a touch inwards, so a wall on a grid line falls on its own building's side
			var flat := Vector2(cr.x, cr.z).normalized() * 0.05
			in_x = -flat.x
			in_z = -flat.y
		var corners := [a, b, c]
		for e in 3:
			var p: Vector3 = corners[e]
			var q: Vector3 = corners[(e + 1) % 3]
			var length := Vector2(q.x - p.x, q.z - p.z).length()
			var steps := maxi(1, ceili(length / (CELL * 0.45)))
			for s in steps + 1:
				var at := p.lerp(q, float(s) / steps)
				var k := floori((at.x + in_x) / CELL) - x0 + (floori((at.z + in_z) / CELL) - z0) * w
				if at.y < lo[k]:
					lo[k] = at.y
				if at.y > hi[k]:
					hi[k] = at.y
				if is_wall:
					var weight := (length / steps) * (0.2 + absf(c.y - a.y) + absf(b.y - a.y))
					run[k] += length / steps * 0.5
					kinds[k * 4 + kind] += weight
					if mode != M_PANE:
						wall_col[k] += colour * weight
						wall_w[k] += weight
		if not is_wall:
			var from_x := floori(minf(a.x, minf(b.x, c.x)) / CELL)
			var to_x := floori(maxf(a.x, maxf(b.x, c.x)) / CELL)
			var from_z := floori(minf(a.z, minf(b.z, c.z)) / CELL)
			var to_z := floori(maxf(a.z, maxf(b.z, c.z)) / CELL)
			var den := (b.z - c.z) * (a.x - c.x) + (c.x - b.x) * (a.z - c.z)
			if absf(den) > 1e-6:
				for gz in range(from_z, to_z + 1):
					for gx in range(from_x, to_x + 1):
						var px := (gx + 0.5) * CELL
						var pz := (gz + 0.5) * CELL
						var u := ((b.z - c.z) * (px - c.x) + (c.x - b.x) * (pz - c.z)) / den
						var v := ((c.z - a.z) * (px - c.x) + (a.x - c.x) * (pz - c.z)) / den
						if u < -0.001 or v < -0.001 or u + v > 1.001:
							continue
						var y := a.y * u + b.y * v + c.y * (1.0 - u - v)
						var k := gx - x0 + (gz - z0) * w
						lo[k] = minf(lo[k], y)
						hi[k] = maxf(hi[k], y)
						if y > roof[k] + 0.1:
							roof[k] = y
							roof_col[k] = colour
							roof_w[k] = 1.0

	# The ground a cell stands on: the lowest point of the mesh within three cells.
	var base := _spread_min(lo, w, d, 3)
	var solid := PackedByteArray()
	solid.resize(n)
	for k in n:
		if hi[k] > EMPTY and hi[k] - base[k] > LOW and (run[k] > THIN or roof[k] > EMPTY) \
				and (exact.is_empty() or exact[k] == 0):
			solid[k] = 1
	_leave_small(solid, hi, base, w, d)
	# Round the outside at street level: a roof cell it reaches hangs over a passage or a forecourt and
	# stays a slab; one it can't reach is the inside of a house and goes down to the ground.
	var open := PackedByteArray()
	open.resize(n)
	var todo := PackedInt32Array([0])
	open[0] = 1
	while not todo.is_empty():
		var k := todo[todo.size() - 1]
		todo.resize(todo.size() - 1)
		var cx := k % w
		for o: int in [1, -1, w, -w]:
			var m := k + o
			if m < 0 or m >= n or open[m] == 1 or (absi(o) == 1 and absi(m % w - cx) != 1):
				continue
			if solid[m] == 0 or lo[m] - base[m] > LOW:
				open[m] = 1
				todo.append(m)
	var foot := PackedInt32Array()
	var top := PackedInt32Array()
	var side := PackedInt32Array()        # packed colour, kind
	var lid := PackedInt32Array()
	foot.resize(n)
	top.resize(n)
	side.resize(n)
	lid.resize(n)
	var walls := _houses(wall_col, wall_w, solid, w, d, kinds)
	var roofs := _houses(roof_col, roof_w, solid, w, d)
	for k in n:
		if solid[k] == 0:
			continue
		var y := hi[k]
		if roof[k] > EMPTY and hi[k] - roof[k] < 2.5:
			y = roof[k]
		foot[k] = floori(lo[k] / STEP) if open[k] == 1 else floori(base[k] / STEP) - 1
		top[k] = maxi(roundi(y / STEP), foot[k] + 1)
		var best := KIND_BLANK
		for m: int in [KIND_HOUSE, KIND_GLASS, KIND_STONE]:
			if kinds[k * 4 + m] > kinds[k * 4 + best] * (0.3 if best == KIND_BLANK else 1.0):
				best = m
		var wc := walls[k]
		if wc.x < 0.0:
			wc = roofs[k] * 0.9 if roofs[k].x >= 0.0 else Vector3(0.6, 0.6, 0.6)
		var rc := roofs[k] if roofs[k].x >= 0.0 else wc
		side[k] = _pack(_plain(wc, WALL_DARK if best != KIND_GLASS else 0.0)) | (best << 24)
		lid[k] = _pack(_plain(rc, ROOF_DARK))

	# Lids: rectangles of one height and colour.
	var done := PackedByteArray()
	done.resize(n)
	for gz in d:
		for gx in w:
			var k := gx + gz * w
			if solid[k] == 0 or done[k] == 1:
				continue
			var wide := 1
			while gx + wide < w and _same_lid(k, k + wide, solid, done, top, lid):
				wide += 1
			var deep := 1
			while gz + deep < d:
				var whole := true
				for s in wide:
					if not _same_lid(k, k + s + deep * w, solid, done, top, lid):
						whole = false
						break
				if not whole:
					break
				deep += 1
			for dz in deep:
				for dx in wide:
					done[k + dx + dz * w] = 1
			quads.append_array([0, gx + x0, top[k], gz + z0, wide, deep, KIND_BLANK, lid[k]])
	# Sides: for each of the four directions, runs of one span and look along the wall.
	for dir in 4:
		var along := 1 if dir < 2 else w          # the step along the wall
		var across: int = [w, -w, 1, -1][dir]     # the cell the wall looks at
		var far := 1 if dir == 0 or dir == 2 else 0
		var lines := d if dir < 2 else w
		var cells := w if dir < 2 else d
		for line in range(1, lines - 1):
			for part in 2:   # 0 what stands over the neighbour, 1 what shows under a hanging one
				var start := -1
				var span := Vector2i.ZERO
				var look := 0
				for s in cells + 1:
					var now := Vector2i.ZERO
					var its := 0
					if s < cells:
						var k := (s + line * w) if dir < 2 else (line + s * w)
						if solid[k] == 1:
							now = _span(k, k + across, part, solid, foot, top)
							its = side[k]
							if part == 0 and solid[k + across] == 1:
								if now.y - now.x <= RISER:
									its = lid[k]   # a step of a pitched roof, not a wall with windows
							elif open[k] == 0:
								its |= GROUNDED << 24
					if start >= 0 and (now != span or its != look):
						var gx := start if dir < 2 else line + far
						var gz := line + far if dir < 2 else start
						quads.append_array([dir + 1, gx + x0, span.x, gz + z0, s - start, span.y - span.x, look >> 24, look & 0xffffff])
						start = -1
					if start < 0 and now.y > now.x:
						start = s
						span = now
						look = its
	# What stays as it was modelled. A cornice or a balcony beside a block would hang in the air as a shard.
	for t in home.size():
		var k := home[t]
		if k < 0 or solid[k] == 1:
			continue
		if (exact.is_empty() or exact[k] == 0) and thin[t] == 0 \
				and minf(pos[idx[t * 3]].y, minf(pos[idx[t * 3 + 1]].y, pos[idx[t * 3 + 2]].y)) - base[k] > LOW \
				and (solid[k + 1] == 1 or solid[k - 1] == 1 or solid[k + w] == 1 or solid[k - w] == 1):
			continue
		for e in 3:
			var p := (pos[idx[t * 3 + e]] - _wire_off(uv[idx[t * 3 + e]])) * FINE  # a wire's corners are kept as its middle
			kept.append_array([roundi(p.x), roundi(p.y), roundi(p.z)])
		var c := col[idx[t * 3]]
		kept.append(_pack(Vector3(c.r, c.g, c.b)) | _pack_wire(uv[idx[t * 3]], uv[idx[t * 3 + 1]], uv[idx[t * 3 + 2]]))
	if quads.is_empty() and kept.is_empty():
		return {}
	return {"quads": _columns(quads, QUAD), "kept": _columns(kept, KEPT)}


## The hotel's steps and lintel fall in the same columns. Keep the model through
## the porch's whole depth so there is open space between them at car height.
static func _hotel_porch_cells() -> Rect2i:
	var axis := LandmarksShared.HW_A
	var out := Vector2(-axis.y, axis.x)
	var corner_a := LandmarksShared.HW_O + axis * (LandmarksShared.HW_PORCH.x - 1.0) - out * 0.25
	var corner_b := LandmarksShared.HW_O + axis * (LandmarksShared.HW_PORCH.y + 1.0) + out * (LandmarksShared.HW_PORCH_DEPTH + 1.8)
	var a := grid() * Vector3(corner_a.x, 0.0, corner_a.y) / CELL
	var b := grid() * Vector3(corner_b.x, 0.0, corner_b.y) / CELL
	var first := Vector2i(floori(minf(a.x, b.x)), floori(minf(a.z, b.z)))
	var last := Vector2i(ceili(maxf(a.x, b.x)), ceili(maxf(a.z, b.z)))
	return Rect2i(first, last - first)


## Rows of `width` numbers turned to columns.
static func _columns(rows: PackedInt32Array, width: int) -> PackedInt32Array:
	var n := rows.size() / width
	var out := PackedInt32Array()
	out.resize(rows.size())
	for i in n:
		for c in width:
			out[c * n + i] = rows[i * width + c]
	return out


## The mesh of `faces`.
static func mesh_of(f: Dictionary) -> ArrayMesh:
	var quads: PackedInt32Array = f["quads"]
	var kept: PackedInt32Array = f["kept"]
	var n := quads.size() / QUAD
	var m := kept.size() / KEPT
	var o_pos := PackedVector3Array()
	var o_nrm := PackedVector3Array()
	var o_col := PackedColorArray()
	var o_uv := PackedVector2Array()
	var o_idx := PackedInt32Array()
	var verts := n * 4 + m * 3
	o_pos.resize(verts)
	o_nrm.resize(verts)
	o_col.resize(verts)
	o_uv.resize(verts)
	o_idx.resize(n * 6 + m * 3)
	var at := 0
	var ix := 0
	for i in n:
		var face := quads[i]
		var foot := quads[n * 2 + i] * STEP
		var p := Vector3(quads[n + i] * CELL, foot, quads[n * 3 + i] * CELL)
		var a := quads[n * 4 + i] * CELL
		var u := Vector3(a, 0, 0) if face < 3 else Vector3(0, 0, a)
		var v := Vector3(0, 0, quads[n * 5 + i] * CELL) if face == 0 else Vector3(0, quads[n * 5 + i] * STEP, 0)
		var normal := FACES[face]
		var colour := _unpack(quads[n * 7 + i])
		var kind := quads[n * 6 + i]
		colour.a = clampf((quads[n * 5 + i] * STEP - (BURIED if kind & GROUNDED else 0.0)) / 510.0, 0.0, 1.0) if face > 0 else 1.0   # the wall's height, for its cornice
		var tag := Vector2(TAG - (kind & 7), foot + (BURIED if kind & GROUNDED else 0.0))
		o_pos[at] = p
		o_pos[at + 1] = p + u
		o_pos[at + 2] = p + u + v
		o_pos[at + 3] = p + v
		for k in range(at, at + 4):
			o_nrm[k] = normal
			o_col[k] = colour
			o_uv[k] = tag
		# Godot's front faces are clockwise.
		var turn := 1 if TURNED[face] else 0
		o_idx[ix] = at
		o_idx[ix + 1] = at + 1 + turn
		o_idx[ix + 2] = at + 2 - turn
		o_idx[ix + 3] = at
		o_idx[ix + 4] = at + 2 + turn
		o_idx[ix + 5] = at + 3 - turn
		at += 4
		ix += 6
	# What stays as modelled is drawn from both sides (its winding is not to be trusted).
	var kept_tag := Vector2(TAG - KIND_KEPT, 0.0)
	for i in m:
		var a := Vector3(kept[i], kept[m + i], kept[m * 2 + i]) / FINE
		var b := Vector3(kept[m * 3 + i], kept[m * 4 + i], kept[m * 5 + i]) / FINE
		var c := Vector3(kept[m * 6 + i], kept[m * 7 + i], kept[m * 8 + i]) / FINE
		var normal := (c - a).cross(b - a).normalized()
		var colour := _unpack(kept[m * 9 + i])
		o_pos[at] = a
		o_pos[at + 1] = b
		o_pos[at + 2] = c
		var wire := (kept[m * 9 + i] >> WIRE_AT) != 0
		for k in 3:
			o_nrm[at + k] = Vector3.UP if wire else normal
			o_col[at + k] = colour
			o_uv[at + k] = _wire_uv(kept[m * 9 + i], k) if wire else kept_tag
			if wire:
				o_pos[at + k] += _wire_off(o_uv[at + k])
			o_idx[ix + k] = at + k
		at += 3
		ix += 3
	var back := Transform3D(grid().transposed(), Vector3.ZERO)
	o_pos = back * o_pos
	o_nrm = back * o_nrm
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = o_pos
	out[Mesh.ARRAY_NORMAL] = o_nrm
	out[Mesh.ARRAY_COLOR] = o_col
	out[Mesh.ARRAY_TEX_UV] = o_uv
	out[Mesh.ARRAY_INDEX] = o_idx
	var made := ArrayMesh.new()
	made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	made.set_meta(BUILT, true)
	return made


static func _spread_min(values: PackedFloat32Array, w: int, d: int, reach: int) -> PackedFloat32Array:
	var flat := values.duplicate()
	for z in d:
		for x in w:
			var best := 1e6
			for o in range(maxi(0, x - reach), mini(w, x + reach + 1)):
				best = minf(best, values[o + z * w])
			flat[x + z * w] = best
	var out := flat.duplicate()
	for z in d:
		for x in w:
			var best := 1e6
			for o in range(maxi(0, z - reach), mini(d, z + reach + 1)):
				best = minf(best, flat[x + o * w])
			out[x + z * w] = best
	return out


## From the map's axes to the grid's.
static func grid() -> Basis:
	return Basis(Vector3.UP, TURN)


## 6 bits a channel.
static func _pack(c: Vector3) -> int:
	return (clampi(roundi(c.x * 63.0), 0, 63) << 12) | (clampi(roundi(c.y * 63.0), 0, 63) << 6) | clampi(roundi(c.z * 63.0), 0, 63)


static func _unpack(p: int) -> Color:
	return Color(((p >> 12) & 63) / 63.0, ((p >> 6) & 63) / 63.0, (p & 63) / 63.0)


## A contact wire's corners (map_builder.gd `_wire`: UV = the way from the middle) in the bits over the colour:
## its direction across in 64 steps of a turn, its width, which corners lie that way, and a bit that says wire. 0 for the rest.
static func _pack_wire(a: Vector2, b: Vector2, c: Vector2) -> int:
	if a.y > WIRE_UNDER:
		return 0
	var across := a - WIRE_UV
	var wide := 0 if across.length() > 5.5 else 1 if across.length() > 3.75 else 2
	var out := 1 | (roundi(fposmod(across.angle(), TAU) / TAU * 64.0) % 64) << 4 | wide << 10
	for k in 2:
		if (([b, c][k] as Vector2) - WIRE_UV).dot(across) > 0.0:
			out |= 2 << k
	return out << WIRE_AT


## The way from a wire's middle to a corner with that UV, on the grid's axes. Zero for any other face.
static func _wire_off(uv: Vector2) -> Vector3:
	if uv.y > WIRE_UNDER:
		return Vector3.ZERO
	var off := (uv - WIRE_UV) * 0.01
	return grid() * Vector3(off.x, 0.0, off.y)


static func _wire_uv(packed: int, corner: int) -> Vector2:
	var bits := packed >> WIRE_AT
	var way := 1.0 if corner == 0 or bits & (1 << corner) else -1.0
	return WIRE_UV + Vector2.from_angle(((bits >> 4) & 63) / 64.0 * TAU) * WIRE_HALVES[bits >> 10] * way


## A block's plain colour: a near-grey is grey (a big face of it reads as mint or lilac), anything else a step
## stronger, and none darker than `floor_at`.
static func _plain(c: Vector3, floor_at: float) -> Vector3:
	var grey := (c.x + c.y + c.z) / 3.0
	var most := maxf(c.x, maxf(c.y, c.z))
	var strength := most - minf(c.x, minf(c.y, c.z))
	var out := Vector3.ONE * grey
	if strength > 0.05:
		out += (c - out) * (1.25 if c.x >= c.z else 1.0)
	if most < floor_at:
		out += Vector3.ONE * (floor_at - most)
	return out.clampf(0.0, 1.0)


## Takes the blocks off what is small or low and stands free: as modelled it is still a kiosk, a metro entrance or a
## flight of steps, as blocks a lump on the pavement.
static func _leave_small(solid: PackedByteArray, hi: PackedFloat32Array, base: PackedFloat32Array, w: int, d: int) -> void:
	var seen := PackedByteArray()
	seen.resize(w * d)
	for from in w * d:
		if solid[from] == 0 or seen[from] == 1:
			continue
		var cells := PackedInt32Array([from])
		seen[from] = 1
		var tall := 0.0
		var i := 0
		while i < cells.size():
			var k := cells[i]
			i += 1
			tall = maxf(tall, hi[k] - base[k])
			for o: int in [1, -1, w, -w]:
				if solid[k + o] == 1 and seen[k + o] == 0:
					seen[k + o] = 1
					cells.append(k + o)
		if tall < LOW_HIGH or (cells.size() < SMALL_CELLS and tall < SMALL_HIGH):
			for k in cells:
				solid[k] = 0


## One colour a house: neighbouring cells of nearly the same colour (`sum` over `weight`) become one patch with its
## mean, a patch under HOUSE_CELLS takes the neighbour it touches most, and a cell with none (the inside of a house)
## the nearest. `kinds`, four weights a cell, is summed over each patch too, so a house has one sort of wall.
## (-1, -1, -1) where nothing near has a colour.
static func _houses(sum: PackedVector3Array, weight: PackedFloat32Array, solid: PackedByteArray, w: int, d: int,
		kinds := PackedFloat32Array()) -> PackedVector3Array:
	var n := w * d
	var steps: Array[int] = [1, -1, w, -w, w + 1, w - 1, 1 - w, -1 - w]
	var of := PackedInt32Array()          # the patch a cell is in
	of.resize(n)
	of.fill(-1)
	var patches: Array[PackedInt32Array] = []
	var means := PackedVector3Array()
	for from in n:
		if solid[from] == 0 or weight[from] <= 0.0 or of[from] >= 0:
			continue
		var id := patches.size()
		var cells := PackedInt32Array([from])
		var mean := sum[from] / weight[from]
		var total := sum[from]
		var mass := weight[from]
		of[from] = id
		var i := 0
		while i < cells.size():
			var k := cells[i]
			i += 1
			for o in steps:
				var m := k + o
				if solid[m] == 1 and of[m] < 0 and weight[m] > 0.0 and (sum[m] / weight[m]).distance_to(mean) < ALIKE:
					of[m] = id
					cells.append(m)
					total += sum[m]
					mass += weight[m]
					mean = total / mass
		patches.append(cells)
		means.append(mean)
	for id in patches.size():
		if patches[id].size() >= HOUSE_CELLS:
			continue
		var touch := {}
		for k in patches[id]:
			for o in steps:
				var other := of[k + o]
				if other >= 0 and other != id and patches[other].size() >= HOUSE_CELLS:
					touch[other] = int(touch.get(other, 0)) + 1
		var into := -1
		for other: int in touch:
			if into < 0 or int(touch[other]) > int(touch[into]):
				into = other
		if into >= 0:
			for k in patches[id]:
				of[k] = into
	if not kinds.is_empty():
		var votes := PackedFloat32Array()
		votes.resize(patches.size() * 4)
		for k in n:
			if of[k] >= 0:
				for m in 4:
					votes[of[k] * 4 + m] += kinds[k * 4 + m]
		for k in n:
			if of[k] >= 0:
				for m in 4:
					kinds[k * 4 + m] = votes[of[k] * 4 + m]
	var out := PackedVector3Array()
	out.resize(n)
	var todo := PackedInt32Array()
	for k in n:
		out[k] = means[of[k]] if of[k] >= 0 else -Vector3.ONE
		if of[k] >= 0:
			todo.append(k)
	var at := 0
	while at < todo.size():
		var k := todo[at]
		at += 1
		for o: int in [1, -1, w, -w]:
			var m := k + o
			if solid[m] == 1 and out[m].x < 0.0:
				out[m] = out[k]
				if not kinds.is_empty():
					for c in 4:
						kinds[m * 4 + c] = kinds[k * 4 + c]
				todo.append(m)
	return out


static func _same_lid(a: int, b: int, solid: PackedByteArray, done: PackedByteArray, top: PackedInt32Array, lid: PackedInt32Array) -> bool:
	return solid[b] == 1 and done[b] == 0 and top[b] == top[a] and lid[b] == lid[a]


static func _span(k: int, m: int, part: int, solid: PackedByteArray, foot: PackedInt32Array, top: PackedInt32Array) -> Vector2i:
	if solid[m] == 0:
		return Vector2i(foot[k], top[k]) if part == 0 else Vector2i.ZERO
	if part == 0:
		return Vector2i(maxi(foot[k], top[m]), top[k])
	return Vector2i(foot[k], mini(top[k], foot[m]))


## A tree crown of three cubes, in the plain crown's model space (map_builder.gd `_broadleaf_mesh`:
## its middle 4.3 m up, 2.4 m out). blocks/foliage.gdshader turns it to the world's axes.
static func crown() -> Array:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tiers: Array[Array] = [[Vector3(0, 3.1, 0), Vector3(5.0, 2.4, 5.0)], [Vector3(0, 5.0, 0), Vector3(3.6, 1.6, 3.6)],
			[Vector3(0, 6.3, 0), Vector3(1.8, 1.2, 1.8)]]
	for tier in tiers.size():
		var part := tiers[tier]
		var at: Vector3 = part[0]
		var h: Vector3 = (part[1] as Vector3) * 0.5
		for axis in 3:
			for sgn: float in [-1.0, 1.0]:
				if axis == 1 and sgn < 0.0 and tier > 0:
					continue  # only the lowest underside is exposed to a street camera
				var normal := Vector3.ZERO
				normal[axis] = sgn
				var u := Vector3.ZERO
				u[(axis + 1) % 3] = h[(axis + 1) % 3]
				var v := Vector3.ZERO
				v[(axis + 2) % 3] = h[(axis + 2) % 3]
				st.set_color(Color.WHITE)
				Models.box_face(st, at + normal * h[axis], u, v, normal)
	st.index()
	return st.commit_to_arrays()


const LAMPS := [3, 4, 7, 15]                  ## models.gd's parts that must not drown in the paint round them


## A vehicle's mesh (models.gd: boxes and lofts with the part's tag in UV) as small blocks, with the tags
## kept, so actor.gdshader paints, lights and flashes it as before. `shapes` is how many of a family's
## outlines to keep (models.gd family()): each gets blocks of its own, folded to a point while an instance
## shows another; with 1 every instance takes the first outline. `accent` is a colour to keep where it is thin
## (the player's stripes).
static func vehicle(mesh: ArrayMesh, cell := Models.BLOCK_CAR, shapes := 1, accent := Color(0, 0, 0, 0)) -> ArrayMesh:
	if mesh == null or mesh.get_surface_count() == 0:
		return mesh
	var arrays := mesh.surface_get_arrays(0)
	var family := arrays[Mesh.ARRAY_CUSTOM0] != null
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if family:
		for ch in 3:
			st.set_custom_format(ch, SurfaceTool.CUSTOM_RGBA_FLOAT)
	for shape in shapes if family else 1:
		_vehicle_blocks(st, arrays, cell, shape if shapes > 1 else -1, family, accent)
	st.index()
	var made := st.commit()
	if made.get_surface_count() == 0:
		return mesh
	var box := mesh.custom_aabb if mesh.custom_aabb.has_volume() else mesh.get_aabb()
	made.custom_aabb = box.grow(cell.x)
	return made


## The blocks of one outline of a vehicle; `shape` -1 when every instance shows this one.
static func _vehicle_blocks(st: SurfaceTool, arrays: Array, cell: Vector3, shape: int, family: bool, accent: Color) -> void:
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var col: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var idx := PackedInt32Array(range(pos.size()))
	if arrays[Mesh.ARRAY_INDEX] != null:
		idx = arrays[Mesh.ARRAY_INDEX]
	if shape > 0:
		var other: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0 + shape - 1]
		pos = pos.duplicate()
		for i in pos.size():
			pos[i] = Vector3(other[i * 4], other[i * 4 + 1], other[i * 4 + 2])
	var looks := {}        # the block and its face (Vector4i) -> how much of it each look covers, then the vertex whose look won
	var first := {}        # a look (colour and tag, hashed) -> the first vertex that has it
	var full := {}         # Vector3i -> true
	# Sample just inside the skin. A large inset can carry an inward-facing lip
	# through its narrow trim and put a dark block in front of the paint.
	var inset := minf(cell.x, minf(cell.y, cell.z)) * 0.2
	# A lamp stands a little proud of the body: it takes the body's own end face, no cube of its own.
	var nose := INF
	var tail := -INF
	for i in idx:
		var part := int(uv[i].x + 0.5) % 16
		if part <= 1:
			nose = minf(nose, pos[i].z)
			tail = maxf(tail, pos[i].z)
	nose += 0.05
	tail -= 0.05
	if tail <= nose:   # a mesh of lamps alone
		nose = -INF
		tail = INF
	for t in range(0, idx.size() - 2, 3):
		var i := idx[t]
		var a := pos[i]
		var b := pos[idx[t + 1]]
		var c := pos[idx[t + 2]]
		var cr := (c - a).cross(b - a)
		var area := cr.length() * 0.5
		if area < 1e-5:
			continue
		var n := cr / (area * 2.0)
		var part := int(uv[i].x + 0.5)
		if part >= 16:
			part -= 16
		var tag := int(-uv[i].y) - 16
		if family and part <= 1 and tag >= 8 and tag < 16:
			continue   # another cabin of the same car, folded away on most
		if family and (part == 9 or part == 10 or (part == 1 and uv[i].y <= -32.0)):
			continue   # the dressing of a few
		var steps := clampi(ceili(sqrt(area) * 2.0 / (cell.x * 0.35)), 1, 64)
		var weight := area / (steps * steps)
		# At this resolution the faces of recesses and trim share voxels with the
		# outer skin. Keep the paint and its narrow stripes legible alongside the glass and lamps.
		if part in LAMPS:
			weight *= 5.0
		elif part == Models.HERO or _is_glass(col[i]):
			weight *= 3.0
		if part == Models.HERO and accent.a > 0.0 and col[i].is_equal_approx(accent):
			weight *= 2.0
		var look_id := [col[i], uv[i]].hash()
		first.get_or_add(look_id, i)
		var axis := n.abs().max_axis_index()
		var face := axis * 2 + int(n[axis] < 0.0)
		for u in steps:
			for v in steps - u:
				for half in 2:
					if half == 1 and u + v >= steps - 1:
						continue
					var fu := (u + (0.333 if half == 0 else 0.667)) / steps
					var fv := (v + (0.333 if half == 0 else 0.667)) / steps
					var p := a + (b - a) * fu + (c - a) * fv - n * inset
					if part in LAMPS:
						p.z = clampf(p.z, nose, tail)
					var k := Vector3i(floori(p.x / cell.x + 0.5), floori(p.y / cell.y), floori(p.z / cell.z))
					full[k] = true
					var f := Vector4i(k.x, k.y, k.z, face)
					var votes: Dictionary = looks.get_or_add(f, {})
					votes[look_id] = float(votes.get(look_id, 0.0)) + weight
	if full.is_empty():
		return
	var stripes := _stripes(looks, first, col, accent) if accent.a > 0.0 else {}
	# the look with the most of a face wins it
	for f: Vector4i in looks.keys():
		var votes: Dictionary = looks[f]
		var best := -1.0
		var id: Variant = null
		for v: Variant in votes:
			if float(votes[v]) > best:
				best = votes[v]
				id = v
		looks[f] = first[id]
		if not stripes.is_empty() and f.w == 2 and id in [stripes["stripe"], stripes["body"]]:
			looks[f] = first[stripes["stripe"] if stripes["at"].has(f.x) else stripes["body"]]
	var low := Vector3i(1 << 20, 1 << 20, 1 << 20)
	var high := -low
	var spans := {}        # Vector2i -> Vector2i(lowest, highest block)
	for k: Vector3i in full:
		low = low.min(k)
		high = high.max(k)
		var s: Vector2i = spans.get(Vector2i(k.x, k.z), Vector2i(k.y, k.y))
		spans[Vector2i(k.x, k.z)] = Vector2i(mini(s.x, k.y), maxi(s.y, k.y))
	for face: int in [0, 1, 2, 4, 5]:     # nobody sees a car's floor
		var axis := face / 2
		var out := Vector3i.ZERO
		out[axis] = 1 if face % 2 == 0 else -1
		# runs along the car, or across it on its ends
		var along := 2 if axis != 2 else 0
		var other := 3 - axis - along
		for q in range(low[axis], high[axis] + 1):
			for r in range(low[other], high[other] + 1):
				var start := 0
				var look := -1
				for s in range(low[along], high[along] + 2):
					var k := Vector3i.ZERO
					k[axis] = q
					k[other] = r
					k[along] = s
					var now := -1
					if s <= high[along] and _filled(spans, k) and not _filled(spans, k + out):
						now = _look_at(looks, k, face, low, high)
					if look >= 0 and (now < 0 or col[now] != col[look] or uv[now] != uv[look]):
						_vehicle_face(st, face, q, r, start, s, axis, other, along, cell, col[look], uv[look], shape if family else -2)
						look = -1
					if look < 0 and now >= 0:
						look = now
						start = s


## Which rows of blocks along the car carry its stripes: those with at least half of the most any row has, so the
## stripes run whole from nose to tail. {"stripe", "body": the two looks, "at": the rows}, empty without stripes.
static func _stripes(looks: Dictionary, first: Dictionary, col: PackedColorArray, accent: Color) -> Dictionary:
	var rows := {}
	var under := {}
	var stripe: Variant = null
	for f: Vector4i in looks:
		if f.w != 2:
			continue
		for id: int in looks[f]:
			if col[first[id]].is_equal_approx(accent):
				stripe = id
				rows[f.x] = float(rows.get(f.x, 0.0)) + float(looks[f][id])
			elif not _is_glass(col[first[id]]):
				under[id] = float(under.get(id, 0.0)) + float(looks[f][id])
	if stripe == null or under.is_empty():
		return {}
	var most: float = rows.values().max()
	var at := {}
	for x: int in rows:
		if rows[x] >= most * 0.5:
			at[x] = true
	var body: int = under.keys()[under.values().find(under.values().max())]
	return {"stripe": stripe, "body": body, "at": at}


## The lamps of a car drawn apart from its body (models.gd player_meshes): their blocks, a little proud of it.
static func lamps(mesh: ArrayMesh, cell: Vector3) -> ArrayMesh:
	var made := vehicle(mesh, cell)
	if made == mesh:
		return mesh
	var arrays := made.surface_get_arrays(0)
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in pos.size():
		pos[i] = Vector3(pos[i].x * 1.02, pos[i].y + 0.02, pos[i].z + 0.12 * signf(pos[i].z))
	arrays[Mesh.ARRAY_VERTEX] = pos
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


## Window glass on a vehicle (models.gd GLASS and its shades): dark, a little blue.
static func _is_glass(c: Color) -> bool:
	return c.b > c.r * 1.2 and c.b < 0.45 and c.r < 0.3 and c.b > 0.1


static func _filled(spans: Dictionary, k: Vector3i) -> bool:
	var s: Variant = spans.get(Vector2i(k.x, k.z))
	return s != null and k.y >= (s as Vector2i).x and k.y <= (s as Vector2i).y


## The vertex whose look a block's face takes: its own, one of its other faces', or the nearest block's below.
static func _look_at(looks: Dictionary, k: Vector3i, face: int, low: Vector3i, high: Vector3i) -> int:
	for down in high.y - low.y + 1:
		for sgn: int in [1, -1]:
			var at := k + Vector3i(0, down * sgn, 0)
			var f: Variant = looks.get(Vector4i(at.x, at.y, at.z, face))
			if f != null:
				return int(f)
			for o in 6:
				f = looks.get(Vector4i(at.x, at.y, at.z, o))
				if f != null:
					return int(f)
	return 0


static func _vehicle_face(st: SurfaceTool, face: int, q: int, r: int, start: int, stop: int, axis: int, other: int,
		along: int, cell: Vector3, colour: Color, tag: Vector2, shape: int) -> void:
	var lo := Vector3.ZERO
	var hi := Vector3.ZERO
	lo[axis] = q
	hi[axis] = q + 1
	lo[other] = r
	hi[other] = r + 1
	lo[along] = start
	hi[along] = stop
	lo.x -= 0.5
	hi.x -= 0.5
	lo *= cell
	hi *= cell
	var normal := Vector3.ZERO
	normal[axis] = 1.0 if face % 2 == 0 else -1.0
	var mid := (lo + hi) * 0.5
	mid[axis] = hi[axis] if face % 2 == 0 else lo[axis]
	var u := Vector3.ZERO
	u[other] = (hi[other] - lo[other]) * 0.5
	var v := Vector3.ZERO
	v[along] = (hi[along] - lo[along]) * 0.5
	var q0 := mid - u - v
	var q1 := mid + u - v
	var q2 := mid + u + v
	var q3 := mid - u + v
	if (q1 - q0).cross(q2 - q0).dot(normal) > 0.0:
		var t := q1
		q1 = q3
		q3 = t
	st.set_normal(normal)
	st.set_color(colour)
	st.set_uv(tag)
	var packed := Models._pack_normal(normal)
	for p: Vector3 in [q0, q1, q2, q0, q2, q3]:
		if shape > -2:
			for ch in 3:
				var at := p if shape < 0 or shape == ch + 1 else Vector3.ZERO
				st.set_custom(ch, Color(at.x, at.y, at.z, packed))
		st.add_vertex(p if shape <= 0 else Vector3.ZERO)
