extends PixelScene
## The end of the new player's first delivery (F 2027-01-01): after the strip of tape indoors, the real museum from the
## street. His kebab slams on its white wall and a strip of tape holds it there, the Palace stands behind it, phones flash, and the pay
## comes up with it. A few seconds over the stopped game, like a pixel scene (activity.gd `_raise`), a tap ends it.
##
## It borrows the driver's own camera, so only a view from the street has it (`fits`); the game stands still under it and
## places the camera anew in its next frame, so nothing is given back but the lens's width and near end.

const MuseumExhibit := preload("res://scripts/museum_exhibit.gd")
const FarPalace := preload("res://scripts/far_palace.gd")
const Access := preload("res://scripts/access.gd")

const TIME := 4.8
const DROP := Vector2(0.55, 1.2)
const TAPED := Vector2(1.3, 1.52)
const SAY := Vector2(1.9, 4.7)
const FLASHES: Array[float] = [1.75, 2.15, 2.3, 2.9]
## Above the roofs of lorries, which may stand right under it. The lens: metres from the exhibit out from the wall and along it (towards Marszałkowska), its height, over the shot.
const FROM := Vector3(51.0, 49.5, 6.2)
const TO := Vector3(48.0, 48.5, 7.4)
## What it looks at: along the wall towards Marszałkowska, and how high.
const LOOK := Vector2(-6.5, 15.8)
const WIDE := 51.0
## The lens sees at least this far (m) in the shot, on the lowest level too: the Palace has to stand behind the museum.
const SIGHT := 240.0
## Farther from the wall than this the shot stays out (the order was moved to another street, its houses may not stand).
const REACH := 110.0

var pay := 0
var cue: Callable
var _exhibit: MuseumExhibit
var _cam: Camera3D
var _palace: FarPalace
var _ground := 0.0
var _kept := Vector3.ZERO
var _sum: Label
var _flash: ColorRect
var _heard := 0


## Whether the lens stands in the street near the museum: the driver's own view behind or inside the car.
static func fits(cam: Camera3D, car: Vector3) -> bool:
	return cam != null and cam.projection == Camera3D.PROJECTION_PERSPECTIVE \
			and MuseumExhibit.wall().distance_to(Vector2(car.x, car.z)) < REACH


func setup(exhibit: MuseumExhibit, cam: Camera3D, palace: FarPalace, ground: float) -> void:
	_exhibit = exhibit
	_cam = cam
	_palace = palace
	_ground = ground
	_kept = Vector3(cam.fov, cam.near, cam.far)
	_sums_up(cam, false)


## The sum over the car (money_pop.gd) would stand in the picture beside the shot's own, and once more after it.
static func _sums_up(cam: Camera3D, on: bool) -> void:
	cam.get_tree().call_group("money_pop", "drop")
	cam.get_tree().set_group("money_pop", "visible", on)


func _ready() -> void:
	process_priority = 1000
	super()
	_back.visible = false
	_flash = ColorRect.new()
	_flash.color = Color(1, 1, 1, 0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_flash)
	_sum = _label(self, 700)
	_sum.text = "+%d zł" % pay
	_sum.add_theme_color_override("font_color", UiKit.GOLD)
	_sum.add_theme_color_override("font_outline_color", BARS)
	_sum.visible = false
	_lay_out()
	_process(0.0)


## Its one scene is the shot itself.
func _next() -> void:
	id = "museum_wall"
	_says = [[SAY.x, "borys", "first_rule"]]
	_panel.visible = false


func _lay_out() -> void:
	super()
	if _sum == null:
		return
	var screen := get_viewport().get_visible_rect().size
	var at := ScreenPoints.measure(screen)
	var pt: float = at["pt"]
	_sum.add_theme_font_size_override("font_size", roundi(44.0 * pt))
	_sum.add_theme_constant_override("outline_size", roundi(8.0 * pt))
	_sum.reset_size()
	_sum.pivot_offset = _sum.size * 0.5
	_sum.position = Vector2((at["safe"] as Rect2).position.x + 22.0 * pt, (at["safe"] as Rect2).position.y + 18.0 * pt)


func _process(dt: float) -> void:
	if _over:
		return
	_age += minf(dt, 0.1)
	_t = _age
	if _t >= TIME:
		_end()
		return
	_pose(smoothstep(0.0, TIME, _t))
	_exhibit.stick(fallen(_t), smoothstep(TAPED.x, TAPED.y, _t))
	_hear(0, DROP.x, "carve")
	_hear(1, DROP.y - 0.08, "sting")
	_hear(2, FLASHES[0], "tick")
	_sum.visible = pay > 0 and _t >= DROP.y
	_sum.scale = Vector2.ONE * (1.0 + 0.5 * maxf(0.0, 1.0 - (_t - DROP.y) / 0.18))
	var light := 0.0
	for f in FLASHES:
		if _t >= f:
			light = maxf(light, 0.5 - (_t - f) * 4.0)
	_flash.color.a = 0.0 if Access.calm else light
	var talks := _t >= SAY.x and _t < SAY.y
	if talks != _panel.visible:
		_panel.visible = talks
		_said = 0
		_who.text = _words("who_borys").to_upper()
		_who.add_theme_color_override("font_color", TINTS.get("borys", UiKit.GOLD))
		_line.text = _words("first_rule")
		_lay_out()


func _hear(n: int, at: float, what: String) -> void:
	if _heard == n and _t >= at:
		_heard += 1
		if cue.is_valid():
			cue.call(what)


## How near the wall it is at `t`: it flies in faster and faster, and bounces off it a little.
static func fallen(t: float) -> float:
	var u := (t - DROP.x) / (DROP.y - DROP.x)
	if u <= 0.0:
		return 0.0
	if u < 1.0:
		return u * u
	var after := t - DROP.y
	return 1.0 - 0.03 * absf(sin(after * 14.0)) * exp(-after * 6.0) if after < 0.9 else 1.0


func _pose(u: float) -> void:
	var out := MuseumExhibit.out()
	var street := Vector2(-out.y, out.x)  # along the wall towards Marszałkowska
	var wall := MuseumExhibit.wall()
	var at := FROM.lerp(TO, u)
	var from := wall + out * at.x + street * at.y
	var to := wall + street * LOOK.x
	_cam.fov = WIDE
	_cam.near = 0.3
	_cam.far = maxf(_kept.z, SIGHT)
	_cam.global_transform = Transform3D(Basis.looking_at(Vector3(to.x - from.x, LOOK.y - at.z, to.y - from.y)), Vector3(from.x, _ground + at.z, from.y))
	if _palace != null:
		_palace.follow(_cam, 1.0, _ground, 1.0, true)


func _end() -> void:
	if _over:
		return
	_exhibit.stick(1.0, 1.0)
	if is_instance_valid(_cam):
		_cam.fov = _kept.x
		_cam.near = _kept.y
		_cam.far = _kept.z
		_sums_up(_cam, true)
	if is_instance_valid(_palace):
		_palace.visible = false
	super()
