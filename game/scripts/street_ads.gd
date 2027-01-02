extends RefCounted
## The city's parody ads (F 2026-12-31: "the ads we see"): two kinds Warsaw has, drawn with twelve posters
## of one texture (art/ads/posters.png, tools/ads_atlas.py).
##   sheets: a printed cloth over a house's end wall, with a dark frame and lamps on arms;
##   cases: a lit two-sided case on a foot by the kerb, and the same posters on the poster end of
##     every bus and tram shelter (map_builder.gd draws the case; only the pictures are added here).
## Where they stand is game/data/street_ads.json (tools/street_ads_place.py writes the cases; the sheets
## are chosen by hand). One MeshInstance3D a sector with any ad and one material: one draw call for a
## sector in view. The frames are vertex colour in the same mesh. A case is solid; a sheet hangs on a
## wall that already is.
## map_builder.gd makes the shared materials for regular ads and Sawa's illuminated campaign,
## then runs `build(self, shelters)` at the end of `_build_props` for the regular ads.

const PropRoom := preload("res://scripts/prop_room.gd")
const DATA := "res://data/street_ads.json"
const CASES_META := &"ad_cases"
const ATLAS := "res://art/ads/posters.png"
const SHADER := "res://shaders/street_ads.gdshader"
## The atlas's cells, in tools/ads_atlas.py's order: seven across and three down.
const POSTERS := 21
const ACROSS := 7
const CELL := Vector2(292.0, 438.0)
const ATLAS_SIZE := Vector2(2048.0, 1320.0)
## A sheet is this much taller than it is wide (the cells' shape), and stands this far off its wall.
const SHEET_SHAPE := 1.5
const SHEET_PROUD := 0.14
const SHEET_FRAME := 0.15
const FRAME := Color("#2b2e33")
const STEEL := Color("#8d9194")
const LAMP := Color("#f4f1e8")
## A case: its picture's size, the foot's height under the frame, the frame's depth.
const CASE_W := 1.2
const CASE_H := 1.8
const CASE_FOOT := 0.6
const CASE_DEPTH := 0.12
const CASE_SOLID := {"sector_owned": true}
## The shelter's poster end (map_builder.gd's shelter mesh): the case's middle and the picture over both faces.
const SHELTER_AT := Vector3(2.08, 1.32, 0.1)
## The deepest lit strip in FurnitureModels.shelter is 0.35 m deep and the widest face is 1.14 m wide.
const SHELTER_FACE := 0.35 * 0.5 + 0.008
const SHELTER_PICTURE := Vector2(1.16, 1.66)


## One sector's triangles.
class Tile:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colours := PackedColorArray()

	## A quad as its viewer reads it: a bottom left, b bottom right, c top right, d top left (clockwise
	## is the front in Godot). `tint.a` 1 draws the flat colour, 0 the atlas at `uv`.
	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, uv: Rect2, tint: Color) -> void:
		var ua := Vector2(uv.position.x, uv.end.y)
		var ub := uv.end
		var uc := Vector2(uv.end.x, uv.position.y)
		var ud := uv.position
		for p: Array in [[a, ua], [c, uc], [b, ub], [a, ua], [d, ud], [c, uc]]:
			verts.append(p[0])
			norms.append(n)
			uvs.append(p[1])
			colours.append(tint)

	## A picture or a flat face `w` x `h` round `mid`, facing `n` (level).
	func face(mid: Vector3, n: Vector3, w: float, h: float, uv: Rect2, tint := Color(0, 0, 0, 0)) -> void:
		var right := Vector3.UP.cross(n) * w * 0.5
		var up := Vector3.UP * h * 0.5
		quad(mid - right - up, mid + right - up, mid + right + up, mid - right + up, n, uv, tint)

	## A box's four sides and top, turned by `xf`.
	func box(xf: Transform3D, size: Vector3, tint: Color) -> void:
		for n: Vector3 in [Vector3.BACK, Vector3.FORWARD, Vector3.LEFT, Vector3.RIGHT]:
			var out := xf.basis * n
			var w := size.x if absf(n.z) > 0.5 else size.z
			var d := size.z if absf(n.z) > 0.5 else size.x
			face(xf.origin + out * d * 0.5, out, w, size.y, Rect2(), Color(tint, 1.0))
		var x := xf.basis.x * size.x * 0.5
		var z := xf.basis.z * size.z * 0.5
		var top := xf.origin + Vector3.UP * size.y * 0.5
		quad(top - x + z, top + x + z, top + x - z, top - x - z, Vector3.UP, Rect2(), Color(tint, 1.0))

	func mesh() -> ArrayMesh:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = norms
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		arrays[Mesh.ARRAY_COLOR] = colours
		var out := ArrayMesh.new()
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		return out


## Sheets can name a hand-built wall whose base replaces the terrain datum.
static func rows() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	if not parsed is Dictionary:
		push_error("street_ads: %s is missing or not an object" % DATA)
		return {"sheets": [], "cases": []}
	return parsed


## Poster `i`'s place in the atlas, a texel and a half in from its edges (the mipmaps).
static func cell(i: int) -> Rect2:
	var k := posmod(i, POSTERS)
	var at := Vector2(k % ACROSS, k / ACROSS) * CELL
	return Rect2((at + Vector2(1.5, 1.5)) / ATLAS_SIZE, (CELL - Vector2(3.0, 3.0)) / ATLAS_SIZE)


static func sector_of(x: float, z: float) -> Vector2i:
	return Vector2i(floori(x / 512.0), floori(z / 512.0))


static func _tile(tiles: Dictionary, key: Vector2i) -> Tile:
	if not tiles.has(key):
		tiles[key] = Tile.new()
	return tiles[key]


## One sheet on the wall from `a` to `b` (left to right as it is read), its foot `y0` over `ground`.
static func sheet(t: Tile, a: Vector2, b: Vector2, ground: float, y0: float, ad: int) -> void:
	var along := (b - a).normalized()
	var n := Vector3(-along.y, 0.0, along.x)
	var w := a.distance_to(b)
	var h := w * SHEET_SHAPE
	var m := (a + b) * 0.5
	var mid := Vector3(m.x, ground + y0 + h * 0.5, m.y) + n * SHEET_PROUD
	t.face(mid - n * 0.03, n, w + 2.0 * SHEET_FRAME, h + 2.0 * SHEET_FRAME, Rect2(), Color(FRAME, 1.0))
	t.face(mid, n, w, h, cell(ad))
	var right := Vector3.UP.cross(n)
	for k: float in [-0.32, 0.0, 0.32]:
		var top := mid + right * w * k + Vector3.UP * (h * 0.5 + 0.35)
		var turn := Basis(right, Vector3.UP, n)
		t.box(Transform3D(turn, top + n * 0.25), Vector3(0.08, 0.08, 0.6), STEEL)
		t.box(Transform3D(turn, top + n * 0.6 - Vector3.UP * 0.05), Vector3(0.45, 0.16, 0.2), LAMP)


## One case on its foot at `xf` (its two faces look along the local +-z).
static func case(t: Tile, xf: Transform3D, ad: int) -> void:
	var frame_mid := CASE_FOOT + CASE_H * 0.5 + 0.08
	t.box(Transform3D(xf.basis, xf.origin + Vector3.UP * CASE_FOOT * 0.5), Vector3(0.22, CASE_FOOT, 0.08), STEEL)
	t.box(Transform3D(xf.basis, xf.origin + Vector3.UP * frame_mid), Vector3(CASE_W + 0.16, CASE_H + 0.16, CASE_DEPTH), FRAME)
	for side: int in [1, -1]:
		var n := xf.basis.z * side
		t.face(xf.origin + Vector3.UP * frame_mid + n * (CASE_DEPTH * 0.5 + 0.006), n, CASE_W, CASE_H,
				cell(ad if side > 0 else ad + 3))


## The pictures on a shelter's poster end. The original map row keeps its atlas choice after a platform snap.
static func shelter_pictures(t: Tile, xf: Transform3D, mapped_at := Vector2.INF) -> void:
	var at := Vector2(xf.origin.x, xf.origin.z) if mapped_at == Vector2.INF else mapped_at
	var ad := posmod(roundi(at.x * 3.0) + roundi(at.y * 7.0), POSTERS)
	for side: int in [1, -1]:
		var n := xf.basis.x * side
		t.face(xf * (SHELTER_AT + Vector3(SHELTER_FACE * side, 0.0, 0.0)), n, SHELTER_PICTURE.x, SHELTER_PICTURE.y,
				cell(ad if side > 0 else ad + 1))


## A case's collider: the frame's footprint from the ground to its top.
static func case_faces(xf: Transform3D) -> Array:
	var x := xf.basis.x * (CASE_W * 0.5 + 0.08)
	var z := xf.basis.z * CASE_DEPTH * 0.5
	var c := [xf.origin - x - z, xf.origin + x - z, xf.origin + x + z, xf.origin - x + z]
	var up := Vector3.UP * (CASE_FOOT + CASE_H + 0.16)
	var out := []
	for k in 4:
		var a: Vector3 = c[k]
		var b: Vector3 = c[(k + 1) % 4]
		out.append([a, b, b + up, a, b + up, a + up])
	return out


## The cases this build draws, and their places in the prop room, so that a parked car, a bollard, a bench or
## a bin gives way. Called when the room holds the trunks, lamps, masts and fences: a case that would stand
## in one of those is left out (map data moves under the list, tools/street_ads_place.py chose it once).
static func settle(map) -> Array:
	var out := []
	for row: Array in rows().get("cases", []):
		var at := Vector2(row[0], row[1])
		if map._in_sector and not map._sector_rect.grow(6.0).has_point(at):
			continue
		var mine: bool = not map._in_sector or sector_of(at.x, at.y) == map._sector
		if mine and map._prop_room.taken(PropRoom.corners(at, float(row[2]), PropRoom.HALF[&"ad"] + Vector2.ONE * 0.06)):
			map._prop_room.dropped += 1
			continue
		map._prop_room.box(&"ad", at, float(row[2]))
		if mine:
			out.append(row)
	return out


static func material(atlas := ATLAS, picture_glow := 0.6) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(SHADER)
	m.set_shader_parameter("posters", load(atlas))
	m.set_shader_parameter("picture_glow", picture_glow)
	return m


## The ads of what map_builder.gd is building (the whole city, or one sector of the prebuilt one):
## `shelters` is the list `_build_props` draws, [x, z, yaw] in a row.
static func build(map, shelters: Array, wall_ground := {}) -> void:
	var tiles := {}
	var stand := {}  # sector -> its cases as x, z, yaw, for check_prop_room.gd
	var data := rows()
	var only: bool = map._in_sector
	var key: Vector2i = map._sector
	for i in range(0, shelters.size() - 2, 3):
		var x := float(shelters[i])
		var z := float(shelters[i + 1])
		var xf: Transform3D = map.shelter_transform(x, z, float(shelters[i + 2]))
		var sector := sector_of(xf.origin.x, xf.origin.z)
		if only and sector != key:
			continue
		shelter_pictures(_tile(tiles, sector), xf, Vector2(x, z))
	for row: Array in map._ad_cases:
		var x := float(row[0])
		var z := float(row[1])
		var xf := Transform3D(Basis(Vector3.UP, float(row[2])), Vector3(x, map.terrain_height(x, z), z))
		case(_tile(tiles, sector_of(x, z)), xf, int(row[3]))
		var spots: PackedFloat32Array = stand.get(sector_of(x, z), PackedFloat32Array())
		spots.append_array([x, z, float(row[2])])
		stand[sector_of(x, z)] = spots
		for faces: Array in case_faces(xf):
			map._solid(&"prop", faces, CASE_SOLID)
	for row: Dictionary in data.get("sheets", []):
		var a := Vector2(row["a"][0], row["a"][1])
		var b := Vector2(row["b"][0], row["b"][1])
		var m := (a + b) * 0.5
		if only and sector_of(m.x, m.y) != key:
			continue
		var wall := str(row.get("wall", ""))
		if not wall.is_empty() and not wall_ground.has(wall):
			continue
		var ground: float = float(wall_ground[wall]) if not wall.is_empty() else minf(map.terrain_height(a.x, a.y), map.terrain_height(b.x, b.y))
		sheet(_tile(tiles, sector_of(m.x, m.y)), a, b, ground, float(row["y0"]), int(row["ad"]))
	if tiles.is_empty():
		return
	for k: Vector2i in tiles:
		var mi := MeshInstance3D.new()
		mi.name = "StreetAds" if only else "StreetAds_%d_%d" % [k.x, k.y]
		mi.mesh = (tiles[k] as Tile).mesh()
		if stand.has(k):
			mi.set_meta(CASES_META, stand[k])
		mi.material_override = map._shared["street_ads"]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		map._out.add_child(mi)
