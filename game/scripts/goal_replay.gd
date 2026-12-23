extends TextureRect
## The late striker's goal as a little pixel film on his result card (striker_lift.gd, F 2026-12-23: "when you bring
## him, a pixel scene from the football pitch: he arrives, scores a goal"): the sofa swings in on its rope, Oskar
## hops off, runs, shoots into the top corner past the keeper, and the stands go up. It plays round and round while
## the card is up. By day under a blue sky, after dark under floodlights.
## Everything is drawn in code into one GRID image, a picture FPS times a second; a card is its only cost.

const PixelFont := preload("res://scripts/pixel_font.gd")
const Access := preload("res://scripts/access.gd")
const Lang := preload("res://scripts/lang.gd")

const GRID := Vector2i(120, 68)
const FPS := 15.0
## One picture pixel on the card, in points.
const PIXEL := 1.5

## The film (s): the sofa lands, he is off it, he is at the ball, the ball is in, and round again.
const LANDS := 1.3
const OFF := 1.7
const KICK := 2.7
const GOAL := 3.35
const ENDS := 7.0

## The grass under their feet, where the sofa lands, the ball lies, and the goal: line, back, bar height.
const TURF := 58
const SOFA_X := 26
const BALL_X := 58
const GOAL_X := 98
const GOAL_BACK := 111
const BAR := 34
const STANDS := Vector2i(9, 33)

const GREEN := Color("#2bb365")
const SKIN := Color("#e8b48a")
const HAIR := Color("#c2542a")
const RED := Color("#d8335f")
const WHITE := Color("#f4f1ea")
const INK := Color("#17202b")
const GOLD := Color("#ffd15a")

## The minute on the scoreboard ("1'", "90+2'"), and whether it is dark over the stadium.
var minute := "1'"
var night := false

var _t := 0.0
var _shown := -1
var _img: Image


func _init() -> void:
	name = "GoalReplay"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_img = Image.create(GRID.x, GRID.y, false, Image.FORMAT_RGBA8)


## `pt`: the hud's pixels in a point. A picture pixel is a whole number of the screen's, or they come out uneven.
func fit(pt: float) -> void:
	custom_minimum_size = Vector2(GRID) * maxf(1.0, roundf(PIXEL * pt))


func _ready() -> void:
	texture = ImageTexture.create_from_image(_img)
	_process(0.0)


func _process(dt: float) -> void:
	_t = fmod(_t + dt, ENDS)
	var n := int(_t * FPS)
	if n == _shown:
		return
	_shown = n
	paint(n / FPS)
	(texture as ImageTexture).update(_img)


## Where the ball is `t` seconds in: on the grass, then in a curl into the top corner, then down the net.
static func ball(t: float) -> Vector2:
	var from := Vector2(BALL_X, TURF - 2)
	var corner := Vector2(GOAL_BACK - 5, BAR + 5)
	if t < KICK:
		return from
	if t < GOAL:
		var k := (t - KICK) / (GOAL - KICK)
		return from.lerp(corner, k) - Vector2(0, 10.0 * k * (1.0 - k))
	return Vector2(corner.x, minf(corner.y + 60.0 * pow(t - GOAL, 2.0), TURF - 2))


## Draws the film's picture at `t`.
func paint(t: float) -> void:
	var won := t >= GOAL
	_sky(t, won)
	_pitch()
	_goal_net(won and t < GOAL + 0.5)
	_keeper(t)
	_sofa(t)
	_oskar(t)
	var b := ball(t)
	_box(int(b.x) - 1, int(b.y) - 1, 3, 3, WHITE)
	_box(int(b.x), int(b.y), 1, 1, INK)
	if won:
		_party(t - GOAL)
	_board(won)


func _box(x: int, y: int, w: int, h: int, c: Color) -> void:
	_img.fill_rect(Rect2i(x, y, w, h).intersection(Rect2i(Vector2i.ZERO, GRID)), c)


# --- the picture, back to front -----------------------------------------------------------------

## Sky, the roof's edge, and the stands: a head and a shirt each, hopping once the ball is in.
func _sky(t: float, won: bool) -> void:
	_box(0, 0, GRID.x, GRID.y, Color("#16204a") if night else Color("#7cc4ee"))
	_box(0, STANDS.x, GRID.x, STANDS.y - STANDS.x, Color("#1c3a34"))
	for row in 4:
		for i in 31:
			var roll := (i * 7 + row * 13 + i * row * 3) % 10
			if roll == 9:
				continue
			var x := i * 4 + (row % 2) * 2 - 2
			var hop := 0
			if won:
				hop = int(2.5 * absf(sin(t * 9.0 + i * 1.7 + row)))
			elif sin(t * 3.0 - i * 0.35) > 0.93:
				hop = 1
			var y := STANDS.x + 4 + row * 6 - hop
			var shirt := GREEN if roll < 6 else (WHITE if roll < 8 else GOLD)
			_box(x, y + 2, 3, 4, shirt.darkened(0.12 * (3 - row)))
			_box(x + 1, y, 1, 2, SKIN)
			if won:
				_box(x, y - 1, 1, 3, SKIN)
				_box(x + 2, y - 1, 1, 3, SKIN)
	_box(0, 6, GRID.x, 3, WHITE.darkened(0.25 if night else 0.05))
	for x: int in [14, 58, 102]:
		_box(x, 7, 8, 1, Color("#fffbe0") if night else Color("#b9c4c9"))


func _pitch() -> void:
	# The boards along the touchline.
	_box(0, STANDS.y, GRID.x, 5, INK)
	for i in 6:
		_box(i * 21 + 2, STANDS.y + 1, 17, 3, [GREEN, GOLD, Color("#4fe3d4")][i % 3])
		for k in 5:
			_box(i * 21 + 4 + k * 3, STANDS.y + 2, 2, 1, INK)
	for i in 8:
		_box(i * 15, STANDS.y + 5, 15, GRID.y, Color("#3f9a45") if i % 2 == 0 else Color("#46a84c"))
	_box(0, STANDS.y + 7, GRID.x, 1, WHITE.darkened(0.1))
	_box(GOAL_X, TURF, 1, 10, WHITE)


func _goal_net(bulge: bool) -> void:
	var back := GOAL_BACK + (2 if bulge else 0)
	var net := Color(0.85, 0.92, 0.9)
	for x in range(GOAL_X + 2, back, 3):
		_box(x, BAR + 1, 1, TURF - BAR - 1, net.darkened(0.25))
	for y in range(BAR + 3, TURF, 3):
		_box(GOAL_X + 2, y, back - GOAL_X - 2, 1, net.darkened(0.25))
	_box(back, BAR, 1, TURF - BAR, net)
	_box(GOAL_X, BAR, back - GOAL_X, 1, net)
	_box(GOAL_X, BAR - 1, 2, TURF - BAR + 1, WHITE)


## KISIEL's keeper: hops on the line, dives when it is too late, and stays down.
func _keeper(t: float) -> void:
	var shirt := Color("#54c6e8")
	if t < KICK + 0.25:
		var y := TURF - 12 - int(1.5 * absf(sin(t * 7.0)))
		_box(GOAL_X - 7, y, 3, 3, SKIN)
		_box(GOAL_X - 8, y + 3, 5, 5, shirt)
		_box(GOAL_X - 10, y + 3, 2, 1, SKIN)
		_box(GOAL_X - 3, y + 3, 2, 1, SKIN)
		_box(GOAL_X - 8, y + 8, 2, 4, INK)
		_box(GOAL_X - 5, y + 8, 2, 4, INK)
		return
	var k := clampf((t - KICK - 0.25) / 0.45, 0.0, 1.0)
	var at := TURF - 4 - int(9.0 * sin(k * PI))
	_box(GOAL_X - 12, at, 3, 3, SKIN)
	_box(GOAL_X - 15, at, 3, 1, SKIN)
	_box(GOAL_X - 9, at, 6, 3, shirt)
	_box(GOAL_X - 3, at + 1, 4, 2, INK)


## The sofa on its rope, let down from the left; then it stands there with nobody on it.
func _sofa(t: float) -> void:
	var at := _sofa_at(t)
	var x := int(at.x)
	var y := int(at.y)
	if t < LANDS + 0.2:
		for s: int in [-9, 9]:
			for k in 12:
				_box(x + int(s * (1.0 - k / 12.0)), y - 6 - k, 1, 1, Color("#ff7a2e"))
		for k in range(0, y - 17):
			_box(x + int((SOFA_X - x) * 0.05 * (y - 17 - k)), k, 1, 1, INK if not night else WHITE)
	_box(x - 10, y - 9, 21, 6, WHITE)
	_box(x - 11, y - 6, 3, 6, WHITE.darkened(0.12))
	_box(x + 9, y - 6, 3, 6, WHITE.darkened(0.12))
	_box(x - 8, y - 4, 17, 3, WHITE.darkened(0.2))
	_box(x - 10, y - 1, 21, 1, GOLD)


static func _sofa_at(t: float) -> Vector2:
	var k := clampf(t / LANDS, 0.0, 1.0)
	return Vector2(SOFA_X + 7.0 * cos(k * 7.0) * (1.0 - k), lerpf(6.0, TURF, 1.0 - (1.0 - k) * (1.0 - k)))


## Oskar: lying with his smoothie, a hop off, a run, a kick, and on his knees with his arms up.
func _oskar(t: float) -> void:
	if t < LANDS + 0.15:
		var s := _sofa_at(t)
		var x := int(s.x)
		var y := int(s.y)
		_box(x - 7, y - 9, 3, 3, SKIN)
		_box(x - 8, y - 10, 4, 2, HAIR)
		_box(x - 4, y - 7, 6, 3, GREEN)
		_box(x + 2, y - 6, 6, 2, SKIN)
		_box(x + 8, y - 8, 2, 3, GOLD)
		_box(x - 1, y - 10, 2, 3, Color("#ff8fc0"))
		return
	if t < OFF:
		var k := (t - LANDS - 0.15) / (OFF - LANDS - 0.15)
		_man(SOFA_X + int(16 * k), TURF - int(4.0 * (1.0 - k) + 12.0 * k * (1.0 - k)), 0, true)
	elif t < KICK:
		var k := (t - OFF) / (KICK - OFF)
		_man(int(lerpf(SOFA_X + 16, BALL_X - 5, k)), TURF, 1 + int(t * 10.0) % 2, false)
	elif t < GOAL:
		_man(BALL_X - 4, TURF, 3, false)
	else:
		# To the corner on his knees.
		var x := BALL_X - 4 + int(22.0 * (1.0 - exp(-3.0 * (t - GOAL))))
		_man(x, TURF + 3, 4, true)


## A footballer with his feet at (x, y). `legs`: 0 together, 1 and 2 a stride, 3 a kick, 4 kneeling.
func _man(x: int, y: int, legs: int, arms_up: bool) -> void:
	match legs:
		0:
			_box(x - 2, y - 5, 2, 5, SKIN)
			_box(x + 1, y - 5, 2, 5, SKIN)
		1:
			_box(x - 4, y - 4, 2, 3, SKIN)
			_box(x + 2, y - 5, 3, 2, SKIN)
			_box(x + 4, y - 4, 2, 3, GOLD)
		2:
			_box(x - 1, y - 5, 2, 4, SKIN)
			_box(x - 1, y - 1, 3, 1, GOLD)
		3:
			_box(x - 2, y - 5, 2, 5, SKIN)
			_box(x + 1, y - 5, 4, 2, SKIN)
			_box(x + 5, y - 6, 2, 3, GOLD)
		4:
			_box(x - 5, y - 2, 7, 2, SKIN)
			_box(x - 6, y - 2, 2, 2, GOLD)
			y += 3
	_box(x - 2, y - 7, 5, 3, WHITE)
	_box(x - 2, y - 13, 5, 6, GREEN)
	_box(x - 1, y - 17, 4, 4, SKIN)
	_box(x - 2, y - 19, 5, 3, HAIR)
	if arms_up:
		_box(x - 5, y - 21, 2, 9, SKIN)
		_box(x + 4, y - 21, 2, 9, SKIN)
		_box(x - 4, y - 13, 9, 2, GREEN)
	else:
		_box(x - 4, y - 12, 2, 4, SKIN)
		_box(x + 3, y - 12, 3, 2, SKIN)


## The word over it all, and paper in the air.
func _party(t: float) -> void:
	for i in 34:
		var y := int(fmod(i * 23.0 + t * (13.0 + i % 5 * 3.0), 66.0))
		_box(int(fmod(i * 37.0 + 3.0 * sin(t * 3.0 + i), GRID.x)), y, 1, 2, [GOLD, GREEN, WHITE, Color("#ff5fa2")][i % 4])
	var word := Lang.pick("GOOOL!", "GOAL!")
	if PixelFont.missing(word) != "":
		word = "GOOOL!"
	var grow := 2 if t < 0.12 else 3
	var wide := PixelFont.width(word) * grow
	var from := Vector2i((GRID.x - wide) / 2, 14)
	var flash := WHITE if int(t * 5.0) % 2 == 0 and t < 1.5 and not Access.calm else GOLD
	_box(from.x - 3, from.y - 3, wide + 6, 7 * grow + 6, INK)
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
		_box(from.x + x * grow, from.y + (row - PixelFont.BODY) * grow, grow, grow, flash))


## The television's corner: the score and the minute.
func _board(won: bool) -> void:
	var text := "LEG %d-0 KIS  %s" % [1 if won else 0, minute]
	_box(0, 0, PixelFont.width(text) + 6, 11, INK)
	PixelFont.draw(_img, text, 3, 0, WHITE)
