extends TextureRect
## Static pictures from the game's own meshes for the shop and gift trays. Mirek's invitation
## needs the player's specific car and paint, so its small viewport draws that picture once.

const Models := preload("res://scripts/models.gd")
const Upgrades := preload("res://scripts/upgrades.gd")

## Metres between two pictures' middles; the models never reach the next one.
const STEP := 12.0
## The view: from a little above, and how the models are turned under it.
const PITCH := -20.0
const TURN_CAR := 142.0
## The room round a model, as a share of its size.
const MARGIN := 1.06

## The tray's pictures, loaded where they are drawn: a `preload` here leaves an engine load token at exit (TD-22).
const CARD_ART := "res://art/ui/garage_cards.png"
## Atlas order is fixed by the artwork, independent of the shop's browsing order.
const ART_IDS := ["hatch", "bolonez", "paszat", "mjata", "kadilak", "gr86", "tt", "porsza",
	"bawarka", "mruczelago", "engine", "tyres", "nitro", "bag", "seat", "wing", "neon",
	"roof_taxi", "roof_tree", "roof_kebab", "roof_sofa", Upgrades.BOAR]
const ART_COLUMNS := 6
const ART_SIZE := Vector2(128, 68)

## The player's car `id` in `paint` (a garage.gd PAINTS row) with load `roof` on.
static func car(id: String, paint: Dictionary, roof: String, pixels: Vector2) -> TextureRect:
	var kind := str(Models.PLAYER_BODIES.get(id, "player"))
	var out := new() as TextureRect
	out.custom_minimum_size = pixels
	out.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	out.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var meshes := Models.player_meshes(Models.fin(paint["paint"], Models.HERO, 1.0), Models.fin(paint["stripe"], Models.HERO, 0.3),
			kind, false, Models.rich_road, roof)
	out.texture = _draw_row(out, [meshes], pixels, [TURN_CAR]).get_texture()
	return out


## One cell from the tray atlas. Map by item id so the shelf can change its browsing order.
static func card(id: String) -> Texture2D:
	var index := ART_IDS.find(id)
	if index < 0:
		return null
	var picture := AtlasTexture.new()
	picture.atlas = load(CARD_ART) as Texture2D
	picture.region = Rect2(Vector2(index % ART_COLUMNS, index / ART_COLUMNS) * ART_SIZE, ART_SIZE)
	picture.filter_clip = true
	return picture


## Draws `row` (each the meshes of one model: body, head lamps, tail lamps) side by side, each filling its
## own cell of `pixels`.
static func _draw_row(owner: Node, row: Array, pixels: Vector2, turns: Array) -> SubViewport:
	var cell := pixels.floor()
	var vp := SubViewport.new()
	vp.name = "picture"
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.size = Vector2i(int(cell.x) * row.size(), int(cell.y))
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	owner.add_child(vp)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#b9b4d0")
	env.ambient_light_energy = 1.0
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("#fff0dc")
	sun.light_energy = 2.0
	sun.rotation_degrees = Vector3(-48.0, 30.0, 0.0)
	vp.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.size = STEP * row.size()
	cam.rotation_degrees.x = PITCH
	vp.add_child(cam)
	cam.position = cam.basis.z * 40.0
	cam.current = true
	var body := StandardMaterial3D.new()
	body.vertex_color_use_as_albedo = true
	body.vertex_color_is_srgb = true
	body.roughness = 0.6
	var room := Vector2(STEP, STEP * cell.y / cell.x)
	for i in row.size():
		var basis := Basis(Vector3.UP, deg_to_rad(float(turns[i])))
		var meshes: Array = row[i]
		var seen := _seen(meshes[0], cam.basis.inverse() * basis)
		var fit := minf(room.x / seen.size.x, room.y / seen.size.y) / MARGIN
		var mid := cam.basis * Vector3(seen.get_center().x, seen.get_center().y, 0.0) * fit
		var root := Node3D.new()
		root.transform = Transform3D(basis.scaled(Vector3.ONE * fit), Vector3((i - (row.size() - 1) * 0.5) * STEP, 0.0, 0.0) - mid)
		vp.add_child(root)
		for k in meshes.size():
			var mi := MeshInstance3D.new()
			mi.mesh = meshes[k]
			mi.material_override = body if k == 0 else _lamp(k)
			root.add_child(mi)
	return vp


## What of `mesh` the camera sees under `turned`: its box on the picture.
static func _seen(mesh: Mesh, turned: Basis) -> Rect2:
	var points: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var out := Rect2()
	for i in points.size():
		var p := turned * points[i]
		out = Rect2(p.x, p.y, 0.0, 0.0) if i == 0 else out.expand(Vector2(p.x, p.y))
	return out


static func _lamp(k: int) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color("#fff6d8") if k == 1 else Color("#ff3a2a")
	return m
