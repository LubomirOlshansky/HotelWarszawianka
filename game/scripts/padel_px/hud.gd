## What lies over the pixel court while you play: the scoreboard with the two power bars, the thumb's stick
## and the three buttons, the big callouts and the line under them, the rally counter, the how-to card.
## It only draws; padel_match.gd decides what is up and reads the thumbs.
extends RefCounted

const PadelSim := preload("res://scripts/padel_sim.gd")
const PixelKit := preload("res://scripts/pixel_kit.gd")
const Shapes := preload("res://scripts/padel_px/shapes.gd")
const Words := preload("res://scripts/padel_px/words.gd")

const INK := Color8(22, 24, 40)
const PLATE := Color8(34, 38, 62)
const PLATE_L := Color8(66, 72, 108)
const WHITE := Color8(250, 246, 236)
const MUTED := Color8(170, 176, 204)
const GOLD := Color8(255, 206, 72)
const US := Color8(255, 116, 38)
const US_D := Color8(206, 78, 30)
const THEM := Color8(39, 196, 220)
const HOT := Color8(238, 66, 46)
const LIME := Color8(228, 242, 58)
## The scoreboard's half width, its height, the row it starts at.
const HALF := 142
const TALL := 27
const TOP := 3
## A closing ring on the HIT button starts this many points outside it.
const RING := 26.0

var flip := 0.0
## The bars as drawn: they run after the real ones, so a gain is seen.
var _bars := [0.0, 0.0]
var _blink := 0.0


func reset() -> void:
	flip = 0.0
	_bars = [0.0, 0.0]


func tick(dt: float, sim: PadelSim) -> void:
	flip = maxf(flip - dt * 3.0, 0.0)
	_blink += dt
	for k in 2:
		_bars[k] = move_toward(float(_bars[k]), float(sim.bars[k]), dt * (3.0 if sim.bars[k] < _bars[k] else 0.7))


## The names either side, the points in the middle, the games as gold squares, the bars along the foot.
func board(pen: PixelKit, w: int, sim: PadelSim, names: Array) -> void:
	var x := roundf(w * 0.5 - HALF)
	pen.card(x, TOP, HALF * 2, TALL, INK, INK)
	pen.rect(x + 1, TOP + 1, HALF * 2 - 2, TALL - 2, PLATE)
	for k in 2:
		var left := k == 0
		var col := US if left else THEM
		pen.rect(x + 1 if left else x + HALF * 2 - 4, TOP + 1, 3, TALL - 2, col)
		var name := " + ".join(names[k])
		if PixelKit.text_w(name) > HALF - 40:
			name = "+".join(names[k])
		pen.stamp(name, x + 8 if left else x + HALF * 2 - 8 - PixelKit.text_w(name), TOP + 1, WHITE)
		var serving := sim.players[sim.server].team == k and not sim.warming()
		for g in PadelSim.GAMES_TO_WIN:
			var gx := x + 8 + g * 8 if left else x + HALF * 2 - 14 - g * 8
			pen.rect(gx, TOP + 13, 6, 4, GOLD if g < int(sim.games[k]) else INK)
		if serving:
			pen.rect(x + 27 if left else x + HALF * 2 - 30, TOP + 14, 3, 3, LIME)
		_bar(pen, x + 8 if left else x + HALF * 2 - 104, TOP + 20, 96, float(_bars[k]), not left, sim.armed and left)
	# The points: the side that has just scored drops in from above.
	pen.rect(x + HALF - 31, TOP + 1, 62, TALL - 2, INK)
	for k in 2:
		var drop := roundf(flip * 2.0) if sim.point_team == k else 0.0
		var call := sim.call_of(k)
		pen.stamp(call, x + HALF - 17 + k * 34, TOP + 2 - drop, GOLD if flip > 0.0 and sim.point_team == k else WHITE, 2, true)
	pen.rect(x + HALF - 1, TOP + 10, 2, 2, MUTED)
	pen.rect(x + HALF - 1, TOP + 16, 2, 2, MUTED)


func _bar(pen: PixelKit, x: float, y: float, w: float, share: float, right: bool, armed: bool) -> void:
	pen.rect(x, y, w, 4, INK)
	var full := share >= 0.999
	var on := roundf((w - 2) * clampf(share, 0.0, 1.0))
	var col := GOLD if not full else (WHITE if fmod(_blink, 0.36) < 0.12 else HOT)
	if armed:
		col = HOT if fmod(_blink, 0.2) < 0.1 else GOLD
	pen.rect(x + 1 if not right else x + w - 1 - on, y + 1, on, 2, col)


## The stick (`knob` from its middle, in points), HIT, LOB and the flame, at canvas points `at` {hit, lob,
## flame, stick} with radii `r`. `state`: glow, hit, lob (0..1 pressed), ring (-1 none, 0 closed .. 1), clean,
## smash, held (the thumb is on the stick).
func pads(pen: PixelKit, at: Dictionary, r: Dictionary, knob: Vector2, sim: PadelSim, state: Dictionary) -> void:
	var held: bool = state["held"]
	Shapes.ring(pen, at["stick"], int(r["stick"]), int(r["stick"]), WHITE if held else MUTED, 1)
	# The knob comes with the thumb: a player may stand where it rests.
	if held:
		Shapes.button(pen, (at["stick"] as Vector2) + knob, int(r["stick"] * 0.45), PLATE_L, true)
	var hit: Vector2 = at["hit"]
	var hr := int(r["hit"])
	var face := HOT if sim.armed else US
	Shapes.button(pen, hit, hr, face.lightened(0.2) if state["glow"] > 0.5 and not sim.armed else face, state["hit"] > 0.4)
	var ring: float = state["ring"]
	if ring >= 0.0:
		var rr := hr + int(round(RING * ring))
		Shapes.ring(pen, hit, rr, rr, GOLD if state["clean"] else WHITE, 3 if state["clean"] else 2)
	var word := "smash" if state["smash"] else "hit"
	Shapes.word(pen, Words.shared("w_petarda") if sim.armed else Words.one(word).trim_suffix("!"), hit.x, hit.y - 5 + (2 if state["hit"] > 0.4 else 0), WHITE)
	var lob: Vector2 = at["lob"]
	Shapes.button(pen, lob, int(r["lob"]), THEM.darkened(0.1), state["lob"] > 0.4)
	Shapes.word(pen, Words.one("lob"), lob.x, lob.y - 5 + (2 if state["lob"] > 0.4 else 0), WHITE)
	if sim.power_on and not sim.warming():
		var f: Vector2 = at["flame"]
		var ready := sim.flame_ready()
		var fr := int(r["flame"])
		Shapes.button(pen, f, fr, (GOLD if fmod(_blink, 0.5) < 0.25 else US) if ready and not sim.armed else (HOT.darkened(0.3) if sim.armed else PLATE), sim.armed)
		Shapes.flame(pen, f + Vector2(0, 2 if sim.armed else 0), float(_bars[0]))


func cross(pen: PixelKit, c: Vector2, r: int, armed: bool) -> void:
	Shapes.button(pen, c, r, HOT if armed else PLATE, armed)
	Shapes.word(pen, "×", c.x, c.y - 6, WHITE)


func skip(pen: PixelKit, c: Vector2, r: int) -> void:
	pen.card(c.x - 22, c.y - 8, 44, 17, PLATE, GOLD)
	pen.stamp(Words.one("skip"), c.x, c.y - 5, WHITE, 1, true)


## The callout: it lands one size too big, then sits. `left` seconds are still to go.
func callout(pen: PixelKit, w: int, text: String, col: Color, age: float, left: float) -> void:
	var scale := 3
	while scale > 1 and PixelKit.text_w(text, scale) > w - 60:
		scale -= 1
	if left < 0.12:
		scale = 1
	var pop := 4.0 if age < 0.05 else (2.0 if age < 0.1 else 0.0)
	Shapes.word(pen, text, w * 0.5, 36 - pop, col if age > 0.08 else WHITE, scale)


## A line of talk in a dark card under the callout; a gold tab when somebody says it ("DOMINIK: ...").
func talk(pen: PixelKit, w: int, text: String, y: float) -> void:
	var lines := PixelKit.wrap(text, mini(w - 60, 300))
	var wide := 0
	for l in lines:
		wide = maxi(wide, PixelKit.text_w(l))
	var x := roundf(w * 0.5 - wide * 0.5) - 6
	var tall := lines.size() * 11 + 4
	pen.card(x, y, wide + 12, tall, INK, INK)
	pen.rect(x + 1, y + 1, 2, tall - 2, GOLD)
	for i in lines.size():
		pen.stamp(lines[i], w * 0.5 + 1, y + 1 + i * 11, WHITE, 1, true)


func rally(pen: PixelKit, w: int, n: int) -> void:
	Shapes.word(pen, Words.one("rally") % n, w * 0.5, TOP + TALL + 2, GOLD if n >= 10 else WHITE)


## The how-to: five rows, each with its moving picture. Its zone is the whole screen; `go` is the line that
## says what a tap does.
func howto(pen: PixelKit, w: int, h: int, t: float, go: String) -> void:
	var rows := Words.lines("howto")
	var pw := minf(w - 90.0, 330.0)
	var tall := 26.0 + rows.size() * 27.0 + 18.0
	var x := roundf(w * 0.5 - pw * 0.5)
	var y := roundf(maxf(4.0, h * 0.5 - tall * 0.5))
	pen.card(x, y, pw, tall, INK, INK)
	pen.card(x + 1, y + 1, pw - 2, tall - 2, PLATE, GOLD)
	Shapes.word(pen, Words.one("howto_title"), w * 0.5, y + 4, GOLD, 2)
	for i in rows.size():
		var ry := y + 26.0 + i * 27.0
		_howto_picture(pen, i, Vector2(x + 24, ry + 12), t)
		var lines := PixelKit.wrap(Words.one("howto", i), int(pw - 58))
		var off := 6 if lines.size() == 1 else 0
		for j in mini(lines.size(), 2):
			pen.stamp(lines[j], x + 48, ry + 1 + off + j * 11, WHITE)
	pen.stamp(Words.one(go), w * 0.5, y + tall - 15, GOLD if fmod(t, 1.0) < 0.7 else WHITE, 1, true)


func _howto_picture(pen: PixelKit, i: int, c: Vector2, t: float) -> void:
	var k := fmod(t, 1.4) / 1.4
	match i:
		0:
			var closed := k > 0.78
			Shapes.ring(pen, c, 5 if closed else 5 + int(9.0 * (1.0 - k / 0.78)), 5 if closed else 5 + int(9.0 * (1.0 - k / 0.78)), GOLD if closed else WHITE, 2 if closed else 1)
			Shapes.ball(pen, c)
		1:
			for d in 5:
				pen.rect(c.x - 12 + d * 5, c.y + 6 - d * 3, 3, 2, US)
				pen.rect(c.x - 12 + d * 5, c.y + 9, 3, 2, THEM)
			Shapes.ball(pen, c + Vector2(-12 + 24 * k, (6 - 13 * k) if fmod(t, 2.8) < 1.4 else 9.0))
		2:
			Shapes.ring(pen, c, 11, 11, MUTED, 1)
			Shapes.button(pen, c + Vector2(roundf(cos(t * 2.2) * 5.0), roundf(sin(t * 2.2) * 5.0)), 5, PLATE_L)
		3:
			pen.rect(c.x - 1, c.y - 2, 2, 13, WHITE)
			var side := -1.0 if k < 0.5 else 1.0
			Shapes.ball(pen, c + Vector2(-12 + 24 * k, 8.0 - 18.0 * sin(k * PI)))
			pen.rect(c.x + side * 9, c.y + 9, 5, 2, US if side < 0 else THEM)
		4:
			Shapes.flame(pen, c, k * 1.2)
