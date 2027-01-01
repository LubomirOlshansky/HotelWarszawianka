extends Node3D
## The player's first kebab on the Museum of Modern Art: the thing itself, house high, held to the north wall over
## Marszałkowska by one strip of silver tape, with the museum's small label under it (F 2027-01-01: no adverts on this
## museum, so it is an exhibit and not a banner). It slams on the wall in museum_reveal.gd's shot and stays in the city
## for good: jobs.gd keeps the delivery's seconds in `wallet.keep` (EXHIBIT_KEY) and hangs it again when the game starts.
##
## Two surfaces: the kebab with its tape (flat facets coloured from one small palette), and the label.

const PixelFont := preload("res://scripts/pixel_font.gd")

## The museum's north wall (landmarks/centre.gd MSN: its middle, its long axis, half its length), and the exhibit on it:
## how far along the wall, and its middle over the ground.
const MIDDLE := Vector2(-1022.4, 100.15)
const AXIS := Vector2(0.3445, 0.9388)
const HALF := 51.85
const ALONG := 2.0
const HIGH := 19.6
const OFF := 0.12
## The kebab leans this much on the wall; rings from its foil end to its mouth: how far along it (m), and how wide.
const LEAN := -0.62
## Times its plain size below, so that it reads from across the street.
const BIG := 1.28
const FOIL: Array[Vector2] = [Vector2(-8.2, 1.5), Vector2(-7.3, 2.7), Vector2(-4.6, 3.3), Vector2(-1.6, 3.65)]
const BREAD: Array[Vector2] = [Vector2(-1.9, 3.35), Vector2(1.8, 3.75), Vector2(5.4, 4.15), Vector2(5.7, 3.7)]
const SIDES := 12
## Its depth against its width: it lies pressed to the wall.
const FLAT := 0.5
## The tape across it: half its width, and how far its ends reach over the wall.
const TAPE_HALF := 1.5
const TAPE_REACH := 8.3
## The label: its size in letters' points, metres a point, its middle over the ground.
const LABEL := Vector2i(68, 31)
const POINT := 0.2
const LABEL_HIGH := 6.9

const PALETTE: Array[Color] = [
	Color("#c3d0e4"), Color("#93a3c4"), Color("#eef3fb"),  # foil
	Color("#e8b06a"), Color("#d6954f"), Color("#f2c98a"),  # bread
	Color("#8a3b2a"), Color("#a84f35"), Color("#6c2b22"),  # meat
	Color("#8fb84a"), Color("#6d9a3a"),  # lettuce
	Color("#d8402f"), Color("#fff4e0"),  # tomato, sauce
	Color("#6f7682"), Color("#8b929e"), Color("#565c68"),  # tape
]
enum { FOIL_C = 0, BREAD_C = 3, MEAT_C = 6, GREEN_C = 9, RED_C = 11, SAUCE_C = 12, TAPE_C = 13 }

var _kebab := MeshInstance3D.new()
var _tape := MeshInstance3D.new()
var _label := MeshInstance3D.new()
var _down := -1.0


static func wall() -> Vector2:
	var a := AXIS.normalized()
	return MIDDLE - a * (HALF + OFF) + Vector2(-a.y, a.x) * ALONG


static func out() -> Vector2:
	return -AXIS.normalized()


func hang(ground: float, seconds: int) -> void:
	name = "MuseumExhibit"
	var at := wall()
	var n := out()
	global_transform = Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(at.x, ground + HIGH, at.y))
	var colours := Image.create_empty(PALETTE.size(), 1, false, Image.FORMAT_RGB8)
	for i in PALETTE.size():
		colours.set_pixel(i, 0, PALETTE[i])
	var paint := _paint(ImageTexture.create_from_image(colours), 0.42)
	_kebab.mesh = _make_kebab()
	_kebab.material_override = paint
	_tape.mesh = _make_tape()
	_tape.material_override = paint
	var card := QuadMesh.new()
	card.size = Vector2(LABEL) * POINT
	_label.mesh = card
	_label.material_override = _paint(_written(seconds), 0.5)
	_label.position = Vector3(0.0, LABEL_HIGH - HIGH, 0.35)
	for part: MeshInstance3D in [_kebab, _tape, _label]:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(part)
	stick(1.0, 1.0)


## `glow`: the museum's wall is floodlit, so what hangs on it is never black.
static func _paint(picture: Texture2D, glow: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = picture
	m.emission_enabled = true
	m.emission_texture = picture
	m.emission_energy_multiplier = glow
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## `down` 0 still in the air over the street, 1 on the wall; `taped` how much of the strip is pressed on.
func stick(down: float, taped: float) -> void:
	_kebab.visible = down > 0.0
	_tape.visible = taped > 0.0
	_label.visible = taped >= 1.0
	_kebab.position = Vector3(0.0, 5.0, 24.0) * (1.0 - down)
	_kebab.rotation.z = LEAN + (1.0 - down) * 2.6
	_kebab.scale = Vector3.ONE * BIG
	_tape.rotation.z = LEAN * 0.55
	_tape.scale = Vector3(maxf(taped, 0.01), 1.0, 1.0) * BIG


static func _make_kebab() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_rings(st, FOIL, FOIL_C, 3, 0.55)
	_rings(st, BREAD, BREAD_C, 3, 0.0)
	# The mouth: what is in it stands out of the bread in lumps.
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	for i in 9:
		var a := TAU * i / 9.0
		_lump(st, _at(5.7, 3.3, a), Vector3(1.4, rng.randf_range(0.9, 1.5), 1.1), GREEN_C + i % 2, rng)
	for i in 8:
		var a := TAU * (i + 0.4) / 8.0
		_lump(st, _at(6.7, 2.3, a) + Vector3(0.0, 0.0, 0.7), Vector3(1.5, rng.randf_range(1.4, 2.0), 1.3), RED_C if i % 4 == 1 else MEAT_C + i % 3, rng)
	for i in 3:
		_lump(st, _at(7.9, 0.9, TAU * i / 3.0 + 0.5), Vector3(1.6, 1.6, 1.3), MEAT_C + i, rng)
	for s: Vector2 in [Vector2(-2.1, 6.9), Vector2(-0.8, 7.7), Vector2(0.6, 7.2), Vector2(1.9, 8.0)]:
		_lump(st, Vector3(s.x, s.y, 4.1), Vector3(1.05, 0.5, 0.6), SAUCE_C, rng)
	return st.commit()


## A point on the kebab's skin: `y` along it, `r` from its axis, `a` round it. Its back lies on the wall.
static func _at(y: float, r: float, a: float) -> Vector3:
	return Vector3(cos(a) * r, y, (sin(a) * r + 3.9) * FLAT)


## Facets between rings; `shades` colours from `col` on, mixed; `torn`: how far the last edge jumps up and down.
static func _rings(st: SurfaceTool, rings: Array[Vector2], col: int, shades: int, torn: float) -> void:
	for k in rings.size() - 1:
		for i in SIDES:
			var a := TAU * i / SIDES
			var b := TAU * (i + 1) / SIDES
			var last := torn if k == rings.size() - 2 else 0.0
			var q: Array[Vector3] = [_at(rings[k].x, rings[k].y, a), _at(rings[k].x, rings[k].y, b),
					_at(rings[k + 1].x + last * (1.0 if (i + 1) % 2 == 0 else -1.0), rings[k + 1].y, b),
					_at(rings[k + 1].x + last * (1.0 if i % 2 == 0 else -1.0), rings[k + 1].y, a)]
			_face(st, q[0], q[1], q[2], col + (i * 2 + k) % shades)
			_face(st, q[0], q[2], q[3], col + (i * 2 + k + (1 if shades > 2 and i % 3 == 0 else 0)) % shades)


## An eight-sided stone, a little crooked.
static func _lump(st: SurfaceTool, at: Vector3, size: Vector3, col: int, rng: RandomNumberGenerator) -> void:
	var turn := Basis(Vector3(rng.randf() - 0.5, 1.0, rng.randf() - 0.5).normalized(), rng.randf() * TAU)
	var p: Array[Vector3] = []
	for d: Vector3 in [Vector3.RIGHT, Vector3.BACK, Vector3.LEFT, Vector3.FORWARD]:
		p.append(at + turn * (d * size))
	for i in 4:
		for end: float in [-1.0, 1.0]:
			_face(st, p[i], p[(i + 1) % 4], at + turn * Vector3(0.0, end * size.y, 0.0), col)


## The strip: flat on the wall, over the kebab, flat on the wall again, its ends torn.
static func _make_tape() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var way: Array[Vector2] = [Vector2(-TAPE_REACH, 0.3), Vector2(-5.6, 0.35), Vector2(-4.0, 2.2), Vector2(-2.8, 3.4), Vector2(-1.0, 4.0),
			Vector2(1.0, 4.0), Vector2(2.8, 3.4), Vector2(4.0, 2.2), Vector2(5.6, 0.35), Vector2(TAPE_REACH, 0.3)]
	for i in way.size() - 1:
		var a := way[i]
		var b := way[i + 1]
		var col: int = TAPE_C + [0, 1, 2, 0, 1, 0, 2, 1, 0][i]
		_face(st, Vector3(a.x, -TAPE_HALF, a.y), Vector3(b.x, -TAPE_HALF, b.y), Vector3(b.x, TAPE_HALF, b.y), col)
		_face(st, Vector3(a.x, -TAPE_HALF, a.y), Vector3(b.x, TAPE_HALF, b.y), Vector3(a.x, TAPE_HALF, a.y), col)
	for end: float in [-1.0, 1.0]:
		for i in 4:
			var y := -TAPE_HALF + i * TAPE_HALF * 0.5
			_face(st, Vector3(end * TAPE_REACH, y, 0.3), Vector3(end * (TAPE_REACH + 0.6), y + TAPE_HALF * 0.25, 0.3),
					Vector3(end * TAPE_REACH, y + TAPE_HALF * 0.5, 0.3), TAPE_C)
	return st.commit()


## One flat facet, its light from outside whichever way it was wound.
static func _face(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: int) -> void:
	var n := (c - a).cross(b - a).normalized()
	if n.z < 0.0:
		n = -n
		var swap := b
		b = c
		c = swap
	for v: Vector3 in [a, b, c]:
		st.set_normal(n)
		st.set_uv(Vector2((col + 0.5) / PALETTE.size(), 0.5))
		st.add_vertex(v)


## The museum's label with the delivery's own time.
static func _written(seconds: int) -> ImageTexture:
	var im := Image.create_empty(LABEL.x, LABEL.y, false, Image.FORMAT_RGB8)
	var ink := Color("#22182f")
	im.fill(ink)
	im.fill_rect(Rect2i(1, 1, LABEL.x - 2, LABEL.y - 2), Color("#f4f1e8"))
	var y := 4
	for line: String in ["KEBAB, 2026", clock(seconds).replace(":", " : ")]:
		PixelFont.draw(im, line, LABEL.x / 2 - PixelFont.width(line) / 2, y, ink)
		y += 13
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


static func clock(seconds: int) -> String:
	var s := clampi(seconds, 0, 99 * 60 + 59)
	return "%d:%02d" % [s / 60, s % 60]
