## The pixel padel's two courts: the baked pictures (tools/pixel_padel/court.py, one sheet a light), the
## projection they were drawn with, the crowd behind the fence and the small shapes on the ground. The
## camera moves whole points only, so no layer ever shimmers.
extends RefCounted

const PadelSim := preload("res://scripts/padel_sim.gd")
const PixelKit := preload("res://scripts/pixel_kit.gd")

const SHEET := "res://art/padel_px/court_%s.png"
const CROWD := "res://art/padel_px/crowd.png"
## The layers on a sheet, and the projection: the same numbers as in court.py.
const SKY := Rect2(0, 0, 704, 152)
const FAR := Rect2(0, 152, 704, 72)
const GROUND := Rect2(0, 224, 704, 192)
const BACK := Rect2(0, 416, 480, 200)
const FRONT := Rect2(0, 616, 480, 200)
const SHEET_SIZE := Vector2i(704, 816)
const CENTRE := Vector2(240, 180)
const KX := 16.0
const DY := 8.2
const KZ := 16.0
const NARROW := 0.17
## The horizon is this many points above the court's near line.
const HORIZON := 108.0
const MAN := Vector2(20, 28)
const FANS := 32
## How far the court slides after the ball (points a metre), and the far view with it.
const FOLLOW := 3.4
const FAR_SHARE := 0.3
## The court stands this far left of the middle, away from the thumb's buttons.
const ASIDE := 24.0
const INK := Color8(22, 24, 40)
const NIGHT_TINT := Color(0.62, 0.62, 0.86)

var light := ""
var size := Vector2i(468, 216)
var near_y := 196.0
var cam := 0.0
var jolt := Vector2.ZERO
var _tex: Texture2D
var _crowd_tex: Texture2D
var _fans: Array = []


## The light of an hour: day, golden hour, night; the hall's lamps after dark.
static func light_at(hour: float, indoor: bool) -> String:
	if indoor:
		return "hall_night" if hour >= 17.0 or hour < 7.0 else "hall_day"
	if hour >= 19.75 or hour < 6.0:
		return "night"
	return "golden" if hour >= 17.25 else "day"


func open(hour: float, indoor: bool) -> void:
	var want := light_at(hour, indoor)
	if want != light:
		light = want
		_tex = load(SHEET % light)
	if _crowd_tex == null:
		_crowd_tex = load(CROWD)
	cam = -ASIDE
	var r := RandomNumberGenerator.new()
	r.seed = 31
	_fans.clear()
	for i in FANS:
		_fans.append([-1.0 + 22.0 * (i + r.randf() * 0.5) / FANS, i % 2, (i * 7 + i / 5) % 12, r.randf() * TAU])


func close() -> void:
	_tex = null
	light = ""


## The canvas is `w` x `h`: the court sits low enough to leave the sky, high enough to clear the thumbs.
func resize(w: int, h: int) -> void:
	size = Vector2i(w, h)
	near_y = roundf(190.0 + (h - 216) * 0.45)


## A court point (x along, y across, z up, m) on the canvas.
func at(p: Vector3) -> Vector2:
	var f := 1.0 - NARROW * p.y / PadelSim.WID
	return Vector2(size.x * 0.5 + roundf(cam) + (p.x - PadelSim.NET_X) * KX * f, near_y - p.y * DY - p.z * KZ * f) + jolt


func follow(ball_x: float, dt: float) -> void:
	cam = lerpf(cam, -(ball_x - PadelSim.NET_X) * FOLLOW - ASIDE, minf(dt * 2.5, 1.0))


## The sky, the far view and the ground.
func draw_far(pen: PixelKit) -> void:
	var y := near_y - HORIZON + jolt.y
	var mid := roundf((size.x - SKY.size.x) * 0.5)
	var up := minf(y, SKY.size.y)
	# A tall screen (a tablet, a folding phone) sees more sky and more ground than was drawn.
	if y > up:
		pen.ci.draw_texture_rect_region(_tex, Rect2(mid, 0, SKY.size.x, y - up), Rect2(0, 0, SKY.size.x, 1))
	if y + GROUND.size.y < size.y:
		pen.ci.draw_texture_rect_region(_tex, Rect2(mid, y + GROUND.size.y, SKY.size.x, size.y - y - GROUND.size.y), Rect2(0, GROUND.end.y - 1, SKY.size.x, 1))
	pen.sprite(_tex, Rect2(0, SKY.size.y - up, SKY.size.x, up), mid, y - up)
	pen.sprite(_tex, FAR, mid + roundf(cam * FAR_SHARE) + jolt.x, y - FAR.size.y)
	pen.sprite(_tex, GROUND, mid, y)


func draw_back(pen: PixelKit) -> void:
	_layer(pen, BACK)


func draw_front(pen: PixelKit) -> void:
	_layer(pen, FRONT)


func _layer(pen: PixelKit, src: Rect2) -> void:
	pen.sprite(_tex, src, size.x * 0.5 - CENTRE.x + roundf(cam) + jolt.x, near_y - CENTRE.y + jolt.y)


## The crowd: `cheer` and `ooh` are seconds left of each, `wave` the seconds since a wave began (< 0 none).
func draw_crowd(pen: PixelKit, t: float, cheer: float, ooh: float, wave: float, clap: bool) -> void:
	var tint := NIGHT_TINT if light == "night" else Color.WHITE
	for row in [1, 0]:
		for fan: Array in _fans:
			if int(fan[1]) != row:
				continue
			var beat := int(t * 8.0 + float(fan[3])) % 2
			var pic := 0
			var since := wave - float(fan[0]) * 0.08
			if cheer > 0.0:
				pic = 2 + beat
			elif since > 0.0 and since < 0.5:
				pic = 3
			elif ooh > 0.0:
				pic = 4
			elif clap:
				pic = beat
			var who := int(fan[2])
			var p := at(Vector3(float(fan[0]), PadelSim.WID + 1.5 + row * 0.9, 0.0))
			pen.sprite(_crowd_tex, Rect2((who / 6 * 5 + pic) * MAN.x, who % 6 * MAN.y, MAN.x, MAN.y), p.x - 10.0, p.y - 26.0, 1.0, tint)


## Pani Basia's dog runs along the fence with a lost ball, `k` 0..1 of the way.
func draw_dog(pen: PixelKit, k: float, t: float) -> void:
	var p := at(Vector3(-2.0 + 24.0 * k, PadelSim.WID + 0.9, 0.0))
	pen.sprite(_crowd_tex, Rect2(200, 28 * (int(t * 12.0) % 2), 24, 28), p.x - 10.0, p.y - 26.0)


## The flat shadow under feet or the ball: the only see-through thing in the picture.
static func shadow(pen: PixelKit, c: Vector2, half: int) -> void:
	var col := Color(INK, 0.4)
	pen.rect(c.x - half + 1, c.y - 1, half * 2 - 1, 1, col)
	pen.rect(c.x - half, c.y, half * 2 + 1, 1, col)
	if half > 2:
		pen.rect(c.x - half + 1, c.y + 1, half * 2 - 1, 1, col)
