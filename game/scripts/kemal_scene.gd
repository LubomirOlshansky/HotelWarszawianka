extends Control
## Kemal's place in pixels (F 2026-12-26: "more memey inside"): the one owner of its pictures
## (art/kemal, how they were made in tools/pixel_scenes/art/kemal/README.md), for the counter
## (kebab_stand_ui.gd) and the sticker at the window (kemal_window_ui.gd). The meat on the spit is
## the Palace of Culture; at the end only the spire is left.
##
## Four shots, one at a time (`shot`): the shop INSIDE, the POUR close up, Kemal through the GLASS,
## and the street OUTSIDE. The owner sets the fields below and calls `show_at(t)` a frame; this
## draws them in art pixels, scaled up whole (nearest) to fill the screen. Words are not drawn here,
## but for the signs in the pictures.
##
## Cost: 8 to 25 textured rects a frame, with the city's 3D off.

const ART := "res://art/kemal/%s.png"

enum Shot {INSIDE, POUR, GLASS, OUTSIDE}
## Kemal's poses inside (sheet "kemal"), his faces behind the glass ("bust") and the hands ("hand").
enum Pose {ARMS, LEAN, KNIFE_UP, KNIFE_DOWN, ROLL, HAND_OVER, PAPER, STAND}
enum Face {CALM, OPEN, DOWN, ASIDE, MOVED, TEAR}
enum Hand {STICKER, THROW, SLAP, AFTER, OPEN}

## Each shot's picture, and the rows of it that a phone's wide screen shows (a taller screen shows
## more, up to all of them): the picture's size, the first row.
const FRAMES := {
	Shot.INSIDE: [Vector2(480, 320), 40.0], Shot.OUTSIDE: [Vector2(480, 320), 98.0],
	Shot.POUR: [Vector2(300, 200), 45.0], Shot.GLASS: [Vector2(240, 160), 18.0],
}
## The sheets' cells and columns.
const CELLS := {
	"kemal": [Vector2(108, 141), 4], "carve": [Vector2(100, 152), 4], "far": [Vector2(30, 40), 4],
	"street": [Vector2(42, 60), 5], "riders": [Vector2(54, 63), 2], "boar": [Vector2(230, 214), 2],
	"bust": [Vector2(90, 83), 3], "hand": [Vector2(74, 138), 5], "dish": [Vector2(128, 120), 4],
	"bottle": [Vector2(136, 111), 1], "sleeve": [Vector2(122, 114), 3],
}
## The prices painted on the board (check_kebab_stand.gd holds them to data/kebab_stand.json).
const BOARD := {"bun": 24, "wrap": 26, "box": 27, "xxl": 39}
const DISHES := ["bun", "wrap", "box", "xxl"]
## What a finger can tap inside (art px): the flat on the menu, the flyer, the note, the tip jar.
const TOYS := {
	"flat": Rect2(334, 45, 70, 41), "flyer": Rect2(106, 161, 48, 26), "note": Rect2(106, 112, 48, 46),
	"tip": Rect2(268, 190, 16, 18),
}
const SAUCES := {"white": Color8(250, 244, 232), "pink": Color8(240, 150, 158), "red": Color8(206, 40, 44)}
const TEAR := Color8(190, 232, 250)
const INK := Color8(22, 24, 40)
const SPARK := Color8(255, 205, 60)
const GLINT := Color8(255, 250, 225)
## The dish's middle and foot in the pour, and the sauce's line on each dish (from its foot): it runs
## in a zigzag from the first point to the second as the bottle empties.
const DISH_AT := Vector2(128, 172)
const SAUCE_LINE := {
	"bun": [Vector2(-34, -38), Vector2(36, -66)], "wrap": [Vector2(-34, -34), Vector2(-8, -58)],
	"box": [Vector2(-28, -62), Vector2(28, -66)], "xxl": [Vector2(-30, -88), Vector2(32, -92)],
}
## The street's queue: who stands in it, from the door (the boar waits like everyone else).
const QUEUE := [1, 4, 2, 0, 9, 6, 3, 7, 8]
const QUEUE_W := [30, 23, 22, 25, 21, 24, 35, 21, 28, 41]
const QUEUE_FEET := 291.0

var shot := Shot.INSIDE
## Inside: his pose, or the frame of the carving (-1: he isn't carving); after the rush (`late`:
## only the spire is left, the note's NIE crossed out), the boar at the counter (-1 none, 0 or 1),
## the tip in the jar.
var pose := Pose.ARMS
var carving := -1
var late := false
var boar := -1
var tipped := false
## Two sparklers in the kebab he hands over (the one for the camera).
var sparklers := false
## The pour: the dish, the sauce's colour, how much of it is on the dish (1 = the green's top),
## whether it is running, and the sleeve after too much of it.
var dish := "bun"
var sauce := "white"
var poured := 0.0
var pouring := false
var on_sleeve := false
## The glass: his face, the hand on our side ([Hand, x, y] or empty; `theirs` Kebabulo's beside or
## instead of ours), the sticker on the glass, how far down the tear has run.
var face := Face.CALM
var ours: Array = []
var theirs: Array = []
var stuck := false
var tear := 0
## The street: the queue (else two riders pass), Kemal inside it.
var full := false
var far_pose := 0
## A nudge of the whole picture (art px), for the slap.
var shake := Vector2.ZERO
## A crash zoom (2x) on this point of the picture; ZERO: none.
var zoom_at := Vector2.ZERO

var _t := 0.0
var _art: Dictionary = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


## Reads the pictures now, so that no shot waits for one.
func load_art() -> void:
	for n: String in ["inside", "outside", "pour", "glass", "parts", "tv", "queue_far"] + CELLS.keys():
		_tex(n)


## Lays the picture out on the screen and draws it at time `t`.
func show_at(t: float, screen: Vector2) -> void:
	_t = t
	var f := frame_on(shot, screen)
	var z := 2.0 if zoom_at != Vector2.ZERO else 1.0
	size = (FRAMES[shot] as Array)[0]
	scale = Vector2.ONE * float(f[0]) * z
	var at: Vector2 = f[1]
	if z > 1.0:
		var want := screen * 0.5 - zoom_at * scale.x
		at = Vector2(clampf(want.x, screen.x - size.x * scale.x, 0.0), clampf(want.y, screen.y - size.y * scale.y, 0.0))
	position = (at + shake * scale.x).round()
	queue_redraw()


## A shot's scale and top left corner on a screen: the picture's whole width when the screen is as
## wide as a phone's, its rows from the frame's first one; never a bare edge.
static func frame_on(which: Shot, screen: Vector2) -> Array:
	var pic: Vector2 = (FRAMES[which] as Array)[0]
	var k := maxf(screen.x / pic.x, screen.y / pic.y)
	var rows := screen.y / k
	var base := pic.x * 222.0 / 480.0
	var top := clampf(float((FRAMES[which] as Array)[1]) - (rows - base) * 0.4, 0.0, pic.y - rows)
	return [k, Vector2((screen.x - pic.x * k) * 0.5, -top * k)]


## A point or rect of the picture on the screen now.
func on_screen(r: Rect2) -> Rect2:
	return Rect2(position + r.position * scale.x, r.size * scale.x)


# --- drawing --------------------------------------------------------------------------------------

func _tex(n: String) -> Texture2D:
	if not _art.has(n):
		_art[n] = load(ART % n)
	return _art[n]


## A piece of a picture at `at`.
func _piece(n: String, from: Rect2, at: Vector2) -> void:
	draw_texture_rect_region(_tex(n), Rect2(at, from.size), from)


## Cell `i` of a sheet, its bottom middle at `foot`; `cut` rows off its bottom.
func _cell(n: String, i: int, foot: Vector2, cut := 0.0) -> void:
	var c: Vector2 = (CELLS[n] as Array)[0]
	var cols := int((CELLS[n] as Array)[1])
	_piece(n, Rect2(Vector2(i % cols, i / cols) * c, c - Vector2(0, cut)), (foot - Vector2(c.x * 0.5, c.y)).floor())


## Cell `i` of a sheet, its top left at `at`.
func _cell_at(n: String, i: int, at: Vector2) -> void:
	var c: Vector2 = (CELLS[n] as Array)[0]
	_cell(n, i, at.floor() + Vector2(c.x * 0.5, c.y))


func _draw() -> void:
	match shot:
		Shot.INSIDE:
			_inside()
		Shot.POUR:
			_pour()
		Shot.GLASS:
			_glass()
		Shot.OUTSIDE:
			_outside()


## A strip of light dashes runs along: the picture's own rows, moved on by whole pixels.
func _led(n: String, x0: float, x1: float, y: float, h: float) -> void:
	var w := x1 - x0
	var o := fposmod(floorf(_t * 6.0) * 2.0, w)
	_piece(n, Rect2(x0, y, w - o, h), Vector2(x0 + o, y))
	if o > 0.0:
		_piece(n, Rect2(x1 - o, y, o, h), Vector2(x0, y))


func _inside() -> void:
	_piece("inside", Rect2(0, 0, 480, 320), Vector2.ZERO)
	# the gold boar beckons
	if int(_t * 2.5) % 2 == 1:
		_piece("parts", Rect2(98, 50, 48, 46), Vector2(366, 176))
	# the meat turns, until there is none
	if late:
		_piece("parts", Rect2(0, 0, 98, 150), Vector2(0, 88))
		_piece("parts", Rect2(98, 0, 48, 49), Vector2(106, 109))
	else:
		var m := int(_t * 6.0) % 3
		_piece("parts", Rect2(150 + 88 * (m % 2), 50 * (m / 2), 88, 50), Vector2(8, 164))
	_led("inside", 104, 250, 95, 2)
	_led("inside", 256, 299, 95, 2)
	_led("inside", 361, 406, 95, 2)
	# KEBAB TV: the cow's music video
	var tv := int(_t * 6.0) % 32
	_piece("tv", Rect2((tv % 8) * 54, (tv / 8) * 34, 54, 34), Vector2(420, 41))
	var breath := 1.0 if fmod(_t, 2.4) > 1.8 else 0.0
	if carving >= 0:
		_cell("carve", carving, Vector2(124, 227 + breath))
	else:
		_cell("kemal", pose, Vector2(192, 236 + breath))
		if sparklers and pose == Pose.HAND_OVER:
			_sparkler(Vector2(180, 154 + breath), Vector2(-19, -5), 0)
			_sparkler(Vector2(181, 152 + breath), Vector2(-13, -19), 3)
	# the counter in front of him
	_piece("inside", Rect2(101, 214, 189, 25), Vector2(101, 214))
	_piece("inside", Rect2(0, 239, 480, 81), Vector2(0, 239))
	_led("inside", 0, 238, 261, 2)
	_led("inside", 240, 480, 261, 2)
	_piece("parts", Rect2(170 if tipped else 150, 110, 16, 18), (TOYS["tip"] as Rect2).position)
	if boar >= 0:
		_cell("boar", boar, Vector2(367, 313 + breath))


## One sparkler: its wire from `from`, and a star at the end that changes its shape eight times a second.
func _sparkler(from: Vector2, reach: Vector2, seed: int) -> void:
	for i in 12:
		draw_rect(Rect2((from + reach * (i / 12.0)).round() - Vector2(1, 1), Vector2(2, 2)), INK)
	var at := (from + reach).round()
	var beat := int(_t * 8.0) + seed
	for i in 8:
		var way := Vector2.from_angle(TAU * i / 8.0 + beat * 0.4)
		var far := 6.0 + float((i * 5 + beat * 3) % 5)
		draw_rect(Rect2((at + way * far).round() - Vector2(1, 1), Vector2(2, 2)), SPARK)
		draw_rect(Rect2((at + way * far * 0.6).round() - Vector2(1, 1), Vector2(2, 2)), GLINT)
	draw_rect(Rect2(at - Vector2(3, 3), Vector2(6, 6)), SPARK)
	draw_rect(Rect2(at - Vector2(2, 2), Vector2(4, 4)), GLINT)


func _pour() -> void:
	_piece("pour", Rect2(0, 0, 300, 200), Vector2.ZERO)
	_led("pour", 0, 300, 88, 3)
	_cell("dish", DISHES.find(dish), DISH_AT)
	var nozzle := _sauce()
	var row := SAUCES.keys().find(sauce)
	if on_sleeve:
		_cell_at("sleeve", row, Vector2(179, 72))
		return
	# the arm holds the bottle over the end of the line it draws
	var tip := Vector2(28, 111)
	var hover := nozzle + Vector2(0, -20 if pouring else -34)
	if pouring:
		draw_rect(Rect2(nozzle.x - 2, hover.y - 2, 5, nozzle.y - hover.y + 2), INK)
		draw_rect(Rect2(nozzle.x - 1, hover.y - 2, 3, nozzle.y - hover.y + 3), SAUCES[sauce])
	var at := (hover - tip).floor()
	_cell_at("bottle", row, at)
	# the sleeve goes on to the picture's edge
	var x := at.x + 135.0
	while x < 300.0:
		_piece("bottle", Rect2(104, row * 111 + 8, 30, 58), Vector2(x, at.y + 8))
		x += 30.0


## The sauce on the dish; returns where its end is (the bottle follows it).
func _sauce() -> Vector2:
	var ends: Array = SAUCE_LINE[dish]
	var a: Vector2 = DISH_AT + (ends[0] as Vector2)
	var b: Vector2 = DISH_AT + (ends[1] as Vector2)
	var c: Color = SAUCES[sauce]
	var shade := c.darkened(0.16)
	var steps := 48
	var till := int(clampf(poured, 0.0, 1.0) * steps)
	var at := a
	for i in till + 1:
		var u := float(i) / steps
		at = (a.lerp(b, u) + Vector2(0, absf(fmod(u * 6.0, 2.0) - 1.0) * 10.0 - 5.0)).round()
		if poured > 0.0:
			draw_rect(Rect2(at.x - 2, at.y + 1, 5, 3), shade)
			draw_rect(Rect2(at.x - 2, at.y - 1, 5, 3), c)
	# too much: it runs down the sides
	var over := clampf((poured - 1.0) * 3.0, 0.0, 1.0)
	if over > 0.0:
		for i in 7:
			var u := (float(i) + 0.5) / 7.0
			var top := a.lerp(b, u).round()
			var h := roundf((16.0 + float((i * 5) % 9) * 3.0) * over)
			draw_rect(Rect2(top.x - 4, top.y - 3, 9, 7), c)
			draw_rect(Rect2(top.x - 2, top.y, 4, h), c)
			draw_rect(Rect2(top.x + 1, top.y + 2, 1, h - 2), shade)
			draw_rect(Rect2(top.x - 3, top.y + h - 2, 6, 4), c)
	return at


func _glass() -> void:
	_piece("glass", Rect2(0, 0, 240, 160), Vector2.ZERO)
	if late:
		_piece("parts", Rect2(260, 110, 41, 74), Vector2(16, 48))
	_cell("bust", face, Vector2(122, 122))
	if face == Face.TEAR and tear > 0:
		var eye := Vector2(122 - 7, 122 - 54 + 1)
		draw_rect(Rect2(eye, Vector2(1, tear)), TEAR)
		draw_rect(Rect2(eye + Vector2(0, tear - 1), Vector2(2, 2)), TEAR)
	_piece("glass", Rect2(60, 119, 137, 27), Vector2(60, 119))
	_piece("glass", Rect2(0, 146, 240, 14), Vector2(0, 146))
	if stuck:
		_piece("parts", Rect2(210, 110, 43, 43), Vector2(158, 53))
	if not theirs.is_empty():
		_cell_at("hand", 5 + int(theirs[0]), Vector2(theirs[1], theirs[2]))
	if not ours.is_empty():
		_cell_at("hand", int(ours[0]), Vector2(ours[1], ours[2]))


func _outside() -> void:
	_piece("outside", Rect2(0, 0, 480, 320), Vector2.ZERO)
	# he stands behind the counter: two rows of him are below it
	_cell("far", far_pose, Vector2(214, 252), 2.0)
	if not full:
		for r: Array in [[0, 520.0 - _t * 230.0], [1, 780.0 - _t * 210.0]]:
			_cell("riders", r[0], Vector2(r[1], QUEUE_FEET + 12.0))
		return
	_piece("parts", Rect2(190, 110, 17, 17), Vector2(262, 204))
	var x := 62.0
	for n in QUEUE.size():
		var who: int = QUEUE[n]
		x += QUEUE_W[who] / 2
		_cell("street", who, Vector2(x, QUEUE_FEET - (1.0 if sin(_t * 1.9 + n * 1.7) > 0.93 else 0.0)))
		x += QUEUE_W[who] / 2 + 7
	_piece("queue_far", Rect2(0, 0, 30, 71), Vector2(357, 216))
