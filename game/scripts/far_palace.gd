extends MeshInstance3D
## The Palace of Culture over the roofs, for the driver behind the car on Marszałkowska between Królewska and the museum
## (F 2027-01-01, the new first two minutes: "so that the person sees where they are"). The lens there draws 140 to 440 m
## (tiers.gd `lens_sight`) and the Palace stands 560 to 300 m away, so the city's own one never shows on this road.
##
## One small mesh without a shadow, put before the lens's far end every frame of the corridor (camera_shots.gd
## `street_frame`, after the camera has its pose) and made as small as it has to be there. The haze of post.gdshader goes
## by depth, so a mesh near the far end is almost sky: that is also how it fades in and out. It hides in every other view,
## in the flight between two views, and where the real Palace comes within reach of the lens.
##
## Two things are not as on a map, on purpose: the spire is let down until it fits under the picture's top, and the bearing
## is drawn towards the road, out from behind the tower at the corner and from under the job's panel (HUD, top right).

const AT := Vector2(-1214.0, 247.0)
const TALL := 237.0
## The corridor: the road's middle from Królewska to the museum, and how far off it still counts.
const ROAD_A := Vector2(-1178.0, -440.0)
const ROAD_B := Vector2(-1012.0, 20.0)
const ROAD_WIDE := 45.0
const EASE_M := 45.0
## The museum's wall on this road: it stands before the Palace for the driver, but this mesh is nearer than it. So the
## Palace has gone by the time the haze (post.gdshader) lets this much of the museum through.
const MUSEUM := Vector2(-1022.0, 24.0)
const MUSEUM_SEEN := Vector2(0.08, 0.25)
## Farther than this (m) the tower at the corner hides the museum, however far the lens sees.
const MUSEUM_HID := 310.0
## Shares of the lens's far end: where it stands, and where the haze has all of it.
const STAND := 0.68
const STAND_SHOT := 0.56
const GONE := 0.96
## The spire's top over the horizon while driving (degrees), and how much of the true angle off the road is kept.
const TOP_DEG := 7.2
const ASIDE := 0.2
const STONE := Color("#a98f63")
const STONE_DARK := Color("#7d6a50")

## The day's own light on the stone; at night it gives way to the picture of `_night`, as the street's lamps come up.
const DAY_GLOW := Color("#c98a45")
const DAY_ENERGY := 0.34
## The night picture: a row for each FLOOR_M of a step's height, column 0 the stone, the others the strips of windows.
const FLOOR_M := 5.0
const ROWS := 26
const COLUMNS := 32

## --far-palace=0 (a test run): the same road without it, for its cost.
static var on := true

var _stamp := -1
var _day: StandardMaterial3D
var _night: StandardMaterial3D


func _ready() -> void:
	name = "FarPalace"
	visible = false
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	mesh = _make_mesh()
	_day = _material()
	_day.emission = DAY_GLOW
	_day.emission_energy_multiplier = DAY_ENERGY
	_night = _material()
	_night.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	_night.emission = Color.WHITE
	_night.emission_texture = _night_picture()
	_night.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material_override = _day


static func _material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 1.0
	m.emission_enabled = true
	return m


## Floodlights that fade up each step of the tower, and some of its windows lit.
static func _night_picture() -> ImageTexture:
	var img := Image.create_empty(COLUMNS, ROWS, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1955  # the year it opened
	for y in ROWS:
		var stone := Color(0.80, 0.58, 0.33) * lerpf(1.0, 0.5, smoothstep(0.0, 9.0, y))
		for x in COLUMNS:
			img.set_pixel(x, y, Color(1.0, 0.87, 0.63) if x > 0 and rng.randf() < 0.42 else stone)
	return ImageTexture.create_from_image(img)


## The street's lamps, 0 by day, 1 at night (time_of_day.gd `lights_on`).
func lamps(on_share: float) -> void:
	material_override = _night if on_share > 0.35 else _day
	_night.emission_energy_multiplier = on_share


## Nobody placed it for the frame before: the view is another one.
func _process(_dt: float) -> void:
	if visible and Engine.get_process_frames() - _stamp > 1:
		visible = false


## How much of it shows with the lens at `p` seeing `far` metres: 0 out of the corridor, 1 well inside it.
static func share(p: Vector2, far: float) -> float:
	if not on:
		return 0.0
	var road := ROAD_B - ROAD_A
	var long := road.length()
	var along := (p - ROAD_A).dot(road / long)
	var off := absf((p - ROAD_A).cross(road / long))
	var ends := clampf(minf(along, long - along) / EASE_M, 0.0, 1.0)
	var near := clampf((p.distance_to(AT) - far) / EASE_M, 0.0, 1.0)
	var museum := 1.0 - smoothstep(0.45, 0.97, p.distance_to(MUSEUM) / far)
	near = minf(near, maxf(1.0 - smoothstep(MUSEUM_SEEN.x, MUSEUM_SEEN.y, museum), (p.distance_to(MUSEUM) - MUSEUM_HID) / EASE_M))
	return smoothstep(0.0, 1.0, ends * near * clampf((ROAD_WIDE - off) / 15.0, 0.0, 1.0))


## Puts it before `cam`, `shown` of it out of the haze; `ground`: the street's height there. `tall`: 0 let down as the driver
## sees it, 1 its true size (a shot with a pitch of its own). `true_way`: in its own direction, not the driver's.
func follow(cam: Camera3D, shown: float, ground: float, tall := 0.0, true_way := false) -> void:
	_stamp = Engine.get_process_frames()
	visible = shown > 0.01 and cam.projection == Camera3D.PROJECTION_PERSPECTIVE
	if not visible:
		return
	var p := cam.global_position
	var to := AT - Vector2(p.x, p.z)
	var road := (ROAD_B - ROAD_A).angle()
	var way := Vector2.from_angle(road + angle_difference(road, to.angle()) * (1.0 if true_way else ASIDE))
	var ahead := -cam.global_basis.z
	var facing := maxf(Vector2(ahead.x, ahead.z).normalized().dot(way), 0.35)
	var reach := cam.far * lerpf(GONE, lerpf(STAND, STAND_SHOT, tall), shown) / facing
	var real := reach / to.length()
	var up := p.y - ground
	var low := (up + reach * tan(deg_to_rad(TOP_DEG))) / TALL
	var k := lerpf(minf(low, real), real, tall)
	# The ground it stands on goes down with the size, as far ground does.
	global_transform = Transform3D(Basis(Vector3.UP, 0.352).scaled(Vector3.ONE * k), Vector3(p.x + way.x * reach, ground + lerpf(0.0, up * (1.0 - k), tall), p.z + way.y * reach))


## Steps and widths measured against a 3D view of the real one from Marszałkowska (2027-01-01).
static func _make_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_block(st, 0.0, 0.0, 66.0, 50.0, 0.0, 28.0, STONE)
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		_block(st, s.x * 23.0, s.y * 23.0, 8.5, 8.5, 28.0, 63.0, STONE)
		_block(st, s.x * 15.5, s.y * 15.5, 3.5, 3.5, 134.0, 139.0, STONE_DARK)
	_block(st, 0.0, 0.0, 19.0, 19.0, 28.0, 134.0, STONE)
	var strip := 0.0
	for i in 4:  # the dark strips of windows that draw it tall
		for x: float in [-13.0, -7.8, -2.6, 2.6, 7.8, 13.0]:
			strip += 1.0
			_block(st, x if i < 2 else (19.1 if i == 2 else -19.1), (19.1 if i == 0 else -19.1) if i < 2 else x,
					1.4 if i < 2 else 0.2, 0.2 if i < 2 else 1.4, 34.0, 118.0, STONE_DARK, 1.0, strip)
	_block(st, 0.0, 0.0, 8.2, 8.2, 134.0, 164.0, STONE)
	_block(st, 0.0, 0.0, 5.2, 5.2, 164.0, 183.0, STONE)  # the clock's floor
	_block(st, 0.0, 0.0, 5.2, 5.2, 183.0, 197.0, STONE_DARK, 0.35)  # no wider than its floor: from below an overhang is a gap
	_block(st, 0.0, 0.0, 1.8, 1.8, 197.0, TALL, STONE_DARK, 0.3)
	return st.commit()


## A block with half sides `hx`, `hz` from `y0` to `y1`, its top `top` of its foot; `strip` numbers a strip of windows.
static func _block(st: SurfaceTool, x: float, z: float, hx: float, hz: float, y0: float, y1: float, col: Color, top := 1.0, strip := 0.0) -> void:
	var c: Array[Vector2] = [Vector2(-hx, -hz), Vector2(hx, -hz), Vector2(hx, hz), Vector2(-hx, hz)]
	st.set_color(col)
	for i in 4:
		var a := c[i]
		var b := c[(i + 1) % 4]
		var n := Vector3(a.x + b.x, 0.0, a.y + b.y).normalized()
		var q: Array[Vector3] = [Vector3(x + a.x, y0, z + a.y), Vector3(x + b.x, y0, z + b.y),
				Vector3(x + b.x * top, y1, z + b.y * top), Vector3(x + a.x * top, y1, z + a.y * top)]
		for k: int in [0, 1, 2, 0, 2, 3]:
			st.set_normal(n)
			st.set_uv(_uv(0.0 if k < 2 else y1 - y0, strip))
			st.add_vertex(q[k])
	for k: int in [0, 1, 2, 0, 2, 3]:
		st.set_normal(Vector3.UP)
		st.set_uv(_uv(y1 - y0, strip))
		st.add_vertex(Vector3(x + c[k].x * top, y1, z + c[k].y * top))


## Where a point `up` metres over its step's foot lies in the night picture.
static func _uv(up: float, strip: float) -> Vector2:
	return Vector2((strip + 0.5) / COLUMNS, minf(up / (FLOOR_M * ROWS), 0.999))
