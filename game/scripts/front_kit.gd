extends RefCounted
## The generic shop-front library, v0 (living-city phase 2, the fronts study; F 2026-12-11:
## "generic fronts ... work out a few different ones and understand how they integrate into the
## buildings, in different corners and places, whether there is room, a front or something more,
## a terrace"). One front is a set of elements in the street-prop mesh (Models.material(), the
## actors' shader: lit glass and signs glow at night), built on a wall frame:
##
##   xf: origin on the wall face at ground level in the middle of the front, basis.x along the
##   wall, basis.y up, basis.z out of the wall towards the street.
##
## Elements: the surround (posts, plinth, transom), the glazing (lit at night, an interior shade
## band behind), the door, the fascia board with its word in the pixel font, the awning (striped
## canvas and valance), the blade sign (projecting, for corners and the pharmacy cross), the
## display outside (flower buckets, bread board, newspaper rack) and the café terrace (tables,
## chairs, parasols, a low planter rail). A STYLE picks colours, word and which elements it wants;
## `night`: "open" (the glass and the word glow when the city's lights are on: the café, the
## 24-hour pharmacy, the corner shop) or "closed" (the bakery and the florist: the glass and word
## take the street's light like the wall, with one small night light at the back).
## the situation (front_study.gd and later the wall-slot bake) says what the spot has room for:
## `room` (m of pavement the front may use, beyond the walking strip), `arcade` (under a soffit:
## no awning), `corner` (a blade sign at the corner end), `terrace` (m of seating depth).
## Nothing here is solid: the terrace stays on the pavement, and the walking strip is left free by
## the caller.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const ChainCatalogue := preload("res://scripts/chain_catalogue.gd")

const FIXED := Models.FIXED
const LIT_WINDOW := Models.LIT_WINDOW
const LIT_SIGN := Models.LIT_SIGN
## A chain sign's face, badge or cube: its own colour, lit from within at night just enough to keep it
## (chain_front.gdshader SIGN_FACE). FIXED went mud brown and navy at night, LIT_WINDOW washed to white.
const SIGN_FACE := 8
## What a cube sign takes from the word's room at the sign box's right end: the cube stands out in front
## of it and covered the end of HEJ BEJBE on n3662130424 (out-V.md V-4).
const CUBE_ROOM := 1.2

## The ground-floor band every front uses (m): glazing to GLASS_TOP, the fascia over it.
const GLASS_TOP := 3.0
const FASCIA_Y := 3.08
const FASCIA_H := 0.72
## How far each element may stand out of the wall (m): the awning, the blade.
const AWNING_OUT := 1.3
const BLADE_OUT := 0.9

## The generic styles (shops the map knows by type but with no chain). No striped awnings: F
## 2026-12-11, "that is a Spanish thing, not Warsaw"; a Warsaw shop has a lit sign box (kaseton)
## over its glass, a blade sign, and a garden of plain parasols only at a café. Polish word on the fascia;
## the English gloss is for the sheet only (warsaw-tone: signs are Polish only, UPPERCASE).
const STYLES := {
	"piekarnia": {"word": "PIEKARNIA", "en": "bakery", "frame": "#5a3b26", "fascia": "#f2e3c4", "ink": "#7a3f1d",
			"glass": "#f3d39a", "awning": [], "display": "bread", "night": "closed"},
	"kwiaty": {"word": "KWIATY", "en": "flowers", "frame": "#2f4a33", "fascia": "#2f4a33", "ink": "#f6f1e3",
			"glass": "#e9efd8", "awning": [], "display": "flowers", "night": "closed"},
	"apteka": {"word": "APTEKA", "en": "pharmacy", "frame": "#e9ece8", "fascia": "#f7f8f5", "ink": "#1f7a4a",
			"glass": "#e6f2ee", "awning": [], "display": "", "blade": "cross", "night": "open"},
	"kawiarnia": {"word": "KAWIARNIA", "en": "café", "frame": "#22262b", "fascia": "#22262b", "ink": "#f0c76a",
			"glass": "#f0cf96", "awning": [], "display": "board", "terrace": true, "night": "open"},
	"pub": {"word": "PUB", "en": "pub", "frame": "#1b1c1e", "fascia": "#1b1c1e", "ink": "#e9c46a",
			"glass": "#f0b866", "awning": [], "display": "", "night": "open"},
	"restauracja": {"word": "RESTAURACJA", "en": "restaurant", "frame": "#3a2f27", "fascia": "#efe7d6", "ink": "#5a2a1e",
			"glass": "#f2d4a0", "awning": [], "display": "board", "night": "open"},
	"sklep": {"word": "SKLEP", "en": "shop", "frame": "#3a3d42", "fascia": "#d9d4c7", "ink": "#2b2e33",
			"glass": "#c9d3d9", "awning": [], "display": "news", "night": "open"},
}


## One front of `style` (a STYLES key), `w` metres wide, on the wall frame `xf`, given what the spot
## allows (`fit`: room, arcade, corner (-1 left end, 1 right end, 0 none), terrace depth, flush).
## Returns the elements it built, for the study sheet.
static func add_front(st: SurfaceTool, xf: Transform3D, style: String, w: float, fit: Dictionary) -> Array[String]:
	var s: Dictionary = STYLES[style]
	var frame := Color(s["frame"])
	var glass := Color(s["glass"])
	var room := float(fit.get("room", 0.0))
	var flush := bool(fit.get("flush", false))
	var arcade := bool(fit.get("arcade", false))
	var corner := int(fit.get("corner", 0))
	# `dress`: the host already has its shop glazing (a modelled ground floor): only the sign and what
	# hangs or stands outside. `piers`: an arcade's piers, so the signs hang as blades from them and
	# nothing covers the arches.
	var open := str(s.get("night", "open")) == "open"
	var glass_part := LIT_WINDOW if open else FIXED
	var sign_part := LIT_SIGN if open else FIXED
	var dress := bool(fit.get("dress", false))
	var piers := bool(fit.get("piers", false))
	var built: Array[String] = []
	# `top`: how high the host's own ground-floor glass goes (tools/front_walls.gd). The sign, the
	# awning and the blades hang there, not at GLASS_TOP: MDM's shop glass is 5.5 m tall (F 2026-12-11,
	# "the awning sits in the middle of the windows").
	var sxf := xf
	if fit.has("top"):
		sxf = xf * Transform3D(Basis.IDENTITY, Vector3(0.0, float(fit["top"]) - GLASS_TOP, 0.0))
	var door_u := (w * 0.5 - 0.9) * (-1.0 if corner > 0 else 1.0) if w > 3.6 else 0.0
	if not dress and not piers:
		_surround(st, xf, w, frame)
		_glazing(st, xf, -w * 0.5 + 0.22, w * 0.5 - 0.22, door_u, glass, frame, glass_part)
		_door(st, xf, door_u, frame, glass, glass_part)
		if not open:
			_b(st, xf, Vector3(-door_u * 0.5, 2.3, 0.025), Vector3(0.5, 0.25, 0.02), Color("#ffe2a8"), LIT_WINDOW)
		built.append_array(["surround", "glazing", "door"])
	if piers:
		for u in [-w * 0.5, w * 0.5]:
			_blade(st, sxf, u, str(s.get("blade", "word")), Color(s["fascia"]), Color(s["ink"]), str(s["word"]), sign_part)
		built.append("pier blades")
		arcade = true
		corner = 0
	elif bool(fit.get("plate", false)):
		_plate(st, sxf, minf(w - 0.4, 2.6), Color(s["fascia"]), Color(s["ink"]), str(s["word"]), sign_part)
		built.append("lintel plate")
	elif not bool(fit.get("no_sign", false)):
		_fascia(st, sxf, w, Color(s["fascia"]), Color(s["ink"]), str(s["word"]), sign_part)
		built.append("fascia")
	var awning: Array = s["awning"]
	if not awning.is_empty() and not arcade and not flush and room >= AWNING_OUT:
		_awning(st, sxf, w, Color(awning[0]), Color(awning[1]))
		built.append("awning")
	if (s.has("blade") or corner != 0) and not piers:
		var bu := (w * 0.5 - 0.35) * (1.0 if corner >= 0 else -1.0)
		if not flush and room >= BLADE_OUT:
			_blade(st, sxf, bu, str(s.get("blade", "word")), Color(s["fascia"]), Color(s["ink"]), str(s["word"]), sign_part)
			built.append("blade")
	var disp := str(s["display"])
	if disp != "" and not flush and room >= 1.0:
		_display(st, xf, -door_u * 0.6 if door_u != 0.0 else w * 0.3, disp)
		built.append("display:" + disp)
	var depth := float(fit.get("terrace", 0.0))
	if bool(s.get("terrace", false)) and depth >= 2.4 and not flush:
		_terrace(st, xf, w, minf(depth, 4.2), frame, Color(awning[0]) if not awning.is_empty() else frame)
		built.append("terrace %.1f m" % minf(depth, 4.2))
	built.append_array(_card_parts(st, xf, sxf, s, w, fit, sign_part))
	return built


## The parts a shop card asks for (a real shop seen in street photos, F 2026-12-12: look at each
## real shop before fitting it): `plate` a small sign on the lintel inside an arcade instead of the
## sign box, `foil` lettered window foil across the host's glass, `garden_awning` [colour, out]
## a plain one-colour retractable awning over a pavement garden (Warsaw's are plain, never striped),
## `barrels` standing tables.
static func _card_parts(st: SurfaceTool, xf: Transform3D, sxf: Transform3D, s: Dictionary, w: float, fit: Dictionary,
		sign_part: float) -> Array[String]:
	var out: Array[String] = []
	if bool(fit.get("foil", false)):
		var n := maxi(1, roundi(w / 2.6))
		for k in n:
			var u := -w * 0.5 + w * (k + 0.5) / n
			_b(st, xf, Vector3(u, 2.15, 0.035), Vector3(minf(2.0, w / n - 0.3), 0.5, 0.01), Color("#141416"))
			var word := str(s["word"])
			var px := minf(0.05, (w / n - 0.7) / float(PixelFont.width(word)))
			var tw := PixelFont.width(word) * px
			PixelFont.add_quads(st, word, xf * Vector3(u - tw * 0.5, 2.15 + 3.5 * px, 0.045), xf.basis.x.normalized(),
				-xf.basis.y.normalized(), px, Color(s["ink"]), sign_part)
		out.append("window foil")
	if fit.has("garden_awning"):
		var ga: Array = fit["garden_awning"]
		var col := Color(str(ga[0]))
		var reach := float(ga[1])
		var basis := xf.basis.orthonormalized()
		var tilt := Basis(basis.x, deg_to_rad(12.0)) * basis
		var top := minf(float(fit.get("top", GLASS_TOP)) - 0.6, 3.6)   # a garden awning hangs at 3-3.6 m whatever the glass
		var c := xf * Vector3(0, top - reach * 0.1, reach * 0.5 + 0.1)
		Props.obox(st, c, tilt, Vector3(w, 0.05, reach * 1.02), col)
		_b(st, xf, Vector3(0, top - reach * 0.21 - 0.12, reach + 0.1), Vector3(w, 0.24, 0.03), col.darkened(0.15))
		for u in [-w * 0.5 + 0.1, w * 0.5 - 0.1]:
			_b(st, xf, Vector3(u, (top - reach * 0.21) * 0.5, reach + 0.05), Vector3(0.06, top - reach * 0.21, 0.06), Color("#2a2b2d"))
		out.append("garden awning %.1f m" % reach)
	if int(fit.get("barrels", 0)) > 0:
		var nb := int(fit["barrels"])
		var reach2 := float((fit.get("garden_awning", [null, 2.4]) as Array)[1])
		for k in nb:
			var u := -w * 0.5 + w * (k + 0.5) / nb
			_b(st, xf, Vector3(u, 0.5, reach2 * 0.6), Vector3(0.6, 1.0, 0.6), Color("#151517"))
			_b(st, xf, Vector3(u, 0.62, reach2 * 0.6), Vector3(0.64, 0.06, 0.64), Color("#d9d5cc"))
			_b(st, xf, Vector3(u, 1.03, reach2 * 0.6), Vector3(0.8, 0.05, 0.8), Color("#3b2f25"))
		out.append("barrel tables")
	return out


static func _b(st: SurfaceTool, xf: Transform3D, c: Vector3, size: Vector3, col: Color, part := FIXED) -> void:
	Props._xbox(st, xf, c, size, col, part)


## Posts at both ends, the plinth, the transom under the fascia.
static func _surround(st: SurfaceTool, xf: Transform3D, w: float, frame: Color) -> void:
	for u in [-w * 0.5 + 0.11, w * 0.5 - 0.11]:
		_b(st, xf, Vector3(u, GLASS_TOP * 0.5, 0.08), Vector3(0.22, GLASS_TOP, 0.16), frame)
	_b(st, xf, Vector3(0, 0.16, 0.08), Vector3(w, 0.32, 0.16), frame.darkened(0.25))
	_b(st, xf, Vector3(0, GLASS_TOP + 0.03, 0.08), Vector3(w, 0.12, 0.16), frame)


## The glazing from u0 to u1 minus the door bay: lit panes over a dark sill band, mullions every
## ~1.6 m, an interior shade band (shelves, counter) seen through the glass.
static func _glazing(st: SurfaceTool, xf: Transform3D, u0: float, u1: float, door_u: float, glass: Color, frame: Color,
		part := LIT_WINDOW) -> void:
	var spans: Array = []
	if door_u == 0.0 and u1 - u0 < 3.6:
		spans = [[u0, u1]]
	else:
		spans = [[u0, door_u - 0.62], [door_u + 0.62, u1]]
	for sp: Array in spans:
		var a: float = sp[0]
		var b: float = sp[1]
		if b - a < 0.4:
			continue
		_b(st, xf, Vector3((a + b) * 0.5, 1.72, 0.03), Vector3(b - a, 2.5, 0.04), glass, part)
		_b(st, xf, Vector3((a + b) * 0.5, 1.05, 0.055), Vector3(b - a, 0.18, 0.02), glass.darkened(0.45))
		var n := maxi(1, roundi((b - a) / 1.6))
		for k in range(1, n):
			var u := a + (b - a) * k / n
			_b(st, xf, Vector3(u, 1.72, 0.07), Vector3(0.07, 2.5, 0.06), frame)
		_b(st, xf, Vector3((a + b) * 0.5, 0.44, 0.07), Vector3(b - a, 0.08, 0.1), frame)


## A glass door 1.1 m wide at u, a handle bar, a step.
static func _door(st: SurfaceTool, xf: Transform3D, u: float, frame: Color, glass: Color, part := LIT_WINDOW) -> void:
	_b(st, xf, Vector3(u, 1.3, 0.04), Vector3(1.1, 2.6, 0.05), glass.darkened(0.25), part)
	for e in [-0.58, 0.58]:
		_b(st, xf, Vector3(u + e, 1.3, 0.08), Vector3(0.08, 2.6, 0.08), frame)
	_b(st, xf, Vector3(u, 2.62, 0.08), Vector3(1.24, 0.08, 0.08), frame)
	_b(st, xf, Vector3(u + 0.35, 1.15, 0.1), Vector3(0.04, 0.6, 0.04), Color("#c8c8c4"))
	_b(st, xf, Vector3(u, 0.05, 0.28), Vector3(1.4, 0.1, 0.5), Color("#9d9a92"))


## The sign box over the glazing and its word, as big as fits (pixel-font letters, lit).
static func _fascia(st: SurfaceTool, xf: Transform3D, w: float, col: Color, ink: Color, word: String, part := LIT_SIGN) -> void:
	# a kaseton: a box 0.22 m deep with a dark rim, its face lit from inside when the shop is open
	_b(st, xf, Vector3(0, FASCIA_Y + FASCIA_H * 0.5, 0.11), Vector3(w, FASCIA_H, 0.2), col.darkened(0.55))
	_b(st, xf, Vector3(0, FASCIA_Y + FASCIA_H * 0.5, 0.215), Vector3(w - 0.1, FASCIA_H - 0.1, 0.02), col,
		LIT_WINDOW if part == LIT_SIGN else FIXED)
	var px := minf(FASCIA_H * 0.62 / 7.0, (w - 0.6) / float(PixelFont.width(word)))
	var tw := PixelFont.width(word) * px
	var top := FASCIA_Y + FASCIA_H * 0.5 + 3.5 * px + PixelFont.BODY * px
	var origin := xf * Vector3(-tw * 0.5, top, 0.235)
	PixelFont.add_quads(st, word, origin, xf.basis.x.normalized(), -xf.basis.y.normalized(), px, ink, part)


## A small sign plate on an arcade's lintel (0.44 m high, just over the glass), lit when open.
static func _plate(st: SurfaceTool, xf: Transform3D, w: float, col: Color, ink: Color, word: String, part := LIT_SIGN) -> void:
	var y := GLASS_TOP + 0.3
	_b(st, xf, Vector3(0, y, 0.05), Vector3(w, 0.44, 0.08), col.darkened(0.5))
	_b(st, xf, Vector3(0, y, 0.095), Vector3(w - 0.06, 0.38, 0.01), col, LIT_WINDOW if part == LIT_SIGN else FIXED)
	var px := minf(0.38 * 0.62 / 7.0, (w - 0.2) / float(PixelFont.width(word)))
	var tw := PixelFont.width(word) * px
	PixelFont.add_quads(st, word, xf * Vector3(-tw * 0.5, y + 3.5 * px, 0.105), xf.basis.x.normalized(), -xf.basis.y.normalized(), px, ink, part)


## A sloped striped awning over the glazing, AWNING_OUT deep, with a valance.
static func _awning(st: SurfaceTool, xf: Transform3D, w: float, c1: Color, c2: Color) -> void:
	var n := maxi(2, roundi(w / 0.55))
	var sw := w / n
	var basis := xf.basis.orthonormalized()
	var tilt := Basis(basis.x, deg_to_rad(28.0)) * basis
	for k in n:
		var u := -w * 0.5 + sw * (k + 0.5)
		var col := c1 if k % 2 == 0 else c2
		var c := xf * Vector3(u, FASCIA_Y - 0.28, AWNING_OUT * 0.5 + 0.08)
		Props.obox(st, c, tilt, Vector3(sw, 0.04, AWNING_OUT * 1.08), col)
		_b(st, xf, Vector3(u, FASCIA_Y - 0.72, AWNING_OUT + 0.06), Vector3(sw, 0.26, 0.03), col)


## A blade sign standing out of the wall at u: a board with the word or the pharmacy cross.
static func _blade(st: SurfaceTool, xf: Transform3D, u: float, kind: String, col: Color, ink: Color, word: String,
		part := LIT_SIGN) -> void:
	_b(st, xf, Vector3(u, 3.55, BLADE_OUT * 0.5), Vector3(0.06, 0.06, BLADE_OUT), Color("#2d2f33"))
	var c := Vector3(u, 3.0, BLADE_OUT * 0.55)
	if kind == "cross":
		_b(st, xf, c, Vector3(0.1, 0.78, 0.78), col)
		_b(st, xf, c, Vector3(0.14, 0.62, 0.2), ink, part)
		_b(st, xf, c, Vector3(0.14, 0.2, 0.62), ink, part)
		return
	_b(st, xf, c, Vector3(0.1, 0.7, 0.82), col)
	var short := word.substr(0, 1)
	_b(st, xf, c, Vector3(0.14, 0.42, 0.42), ink, part)
	PixelFont.add_quads(st, short, xf * (c + Vector3(0.08, 0.2, 0.12)), xf.basis.z.normalized(), -xf.basis.y.normalized(), 0.05, col, FIXED)


## What stands outside the window at u, against the wall.
static func _display(st: SurfaceTool, xf: Transform3D, u: float, kind: String) -> void:
	match kind:
		"flowers":
			_b(st, xf, Vector3(u, 0.25, 0.45), Vector3(1.8, 0.5, 0.5), Color("#6d5a43"))
			_b(st, xf, Vector3(u, 0.55, 0.3), Vector3(1.8, 0.1, 0.3), Color("#6d5a43"))
			var cols := [Color("#d6455d"), Color("#f2c84b"), Color("#f4f0ea"), Color("#b05ac8"), Color("#e8743b")]
			for k in 5:
				var x := u - 0.72 + k * 0.36
				_b(st, xf, Vector3(x, 0.66, 0.5), Vector3(0.26, 0.32, 0.26), Color("#3b4046"))
				_b(st, xf, Vector3(x, 0.92, 0.5), Vector3(0.32, 0.26, 0.32), cols[k])
				_b(st, xf, Vector3(x, 0.95, 0.28), Vector3(0.24, 0.32, 0.22), cols[(k + 2) % 5])
		"bread":
			_b(st, xf, Vector3(u, 0.5, 0.55), Vector3(0.6, 1.0, 0.06), Color("#1d1f22"))
			for k in 3:
				_b(st, xf, Vector3(u, 0.72 - k * 0.18, 0.585), Vector3(0.4 - k * 0.06, 0.04, 0.01), Color("#f2efe6"))
			_b(st, xf, Vector3(u + 0.9, 0.42, 0.35), Vector3(0.7, 0.84, 0.4), Color("#a77a4c"))
		"board":
			_b(st, xf, Vector3(u, 0.45, 0.7), Vector3(0.56, 0.9, 0.08), Color("#1d1f22"))
			for k in 3:
				_b(st, xf, Vector3(u, 0.66 - k * 0.16, 0.745), Vector3(0.36 - k * 0.06, 0.035, 0.01), Color("#f2efe6"))
		"news":
			_b(st, xf, Vector3(u, 0.6, 0.3), Vector3(0.9, 1.2, 0.36), Color("#4a4f55"))
			for k in 3:
				_b(st, xf, Vector3(u, 0.4 + k * 0.32, 0.49), Vector3(0.8, 0.22, 0.02), [Color("#e9e4d8"), Color("#d84a3a"), Color("#3b6fb0")][k])


## Café seating in front of the window: pairs of chairs at small tables, a parasol over each pair,
## a low planter rail at the outer edge. `depth` metres out of the wall (the caller has already
## kept the walking strip free).
static func _terrace(st: SurfaceTool, xf: Transform3D, w: float, depth: float, frame: Color, cloth: Color) -> void:
	var tables := maxi(1, floori((w - 0.6) / 2.2))
	var v := minf(depth * 0.5 + 0.2, depth - 0.9)
	for k in tables:
		var u := -w * 0.5 + 0.3 + (w - 0.6) * (k + 0.5) / tables
		_b(st, xf, Vector3(u, 0.72, v), Vector3(0.7, 0.04, 0.7), Color("#e8e4da"))
		_b(st, xf, Vector3(u, 0.36, v), Vector3(0.06, 0.72, 0.06), frame)
		for side in [-1.0, 1.0]:
			_b(st, xf, Vector3(u + side * 0.6, 0.45, v), Vector3(0.42, 0.06, 0.42), frame)
			_b(st, xf, Vector3(u + side * 0.8, 0.7, v), Vector3(0.05, 0.5, 0.42), frame)
		if k % 2 == 0:
			_b(st, xf, Vector3(u, 1.25, v), Vector3(0.05, 1.1, 0.05), Color("#d8d4cb"))
			_b(st, xf, Vector3(u, 2.3, v), Vector3(2.2, 0.12, 2.2), cloth)
			_b(st, xf, Vector3(u, 2.42, v), Vector3(1.2, 0.12, 1.2), cloth.lightened(0.1))
	var edge := depth - 0.25
	_b(st, xf, Vector3(0, 0.3, edge), Vector3(w - 0.4, 0.6, 0.4), Color("#5e6a52"))
	_b(st, xf, Vector3(0, 0.72, edge), Vector3(w - 0.5, 0.26, 0.34), Color("#4f7a3c"))


## A chain store's front (the BIEDRONIX pilot, F 2026-12-12: "some signs would be so small they
## are not even noticeable ... the Biedronkas first, with a big sign; place all of them and build
## the standalone ones"). Colours and word from the chain catalogue (`chain` id). Built-in
## (`pavilion` false): the host's ground floor, or our own glazing where the host draws none, a
## BIG lit sign box (1.2 m, letters ~0.13 m a pixel) with the chain's bug mark, and a lit cube sign
## standing out at one end so it reads from the driving camera along the street. Standalone
## (`pavilion` true, the store is its own low building of height `h`): a full glass front, an
## entrance canopy, the sign band along the parapet, and, when `parking` m lie between the wall and
## the road, a row of painted bays and a trolley shelter. `foil`: a colour band of window foil.
static func add_chain_front(st: SurfaceTool, xf: Transform3D, chain: String, w: float, fit: Dictionary) -> Array[String]:
	if chain == "kebab":
		return add_kebab_front(st, xf, w, fit)
	var word: String = ChainCatalogue.sign(chain)
	var col: Color = ChainCatalogue.fascia(chain)
	col.a = 1.0
	var ink: Color = ChainCatalogue.tube(chain)
	var frame := Color("#2b2d31")
	var glass := Color("#e4ecef")
	var built: Array[String] = []
	var room := float(fit.get("room", 0.0))
	var pavilion := bool(fit.get("pavilion", false))
	var dress := bool(fit.get("dress", false))
	var top := float(fit.get("top", GLASS_TOP))
	if pavilion:
		top = 3.6
	if str(fit.get("model", "")) == "podium_canopy":
		built.append_array(_podium_canopy(st, xf, w, fit, col, ink, word))
		return built
	var door_u := w * 0.5 - 1.6 if w > 4.0 else 0.0
	if not dress:
		# our own glazing, as tall as the host's ground floor allows (a pavilion's is 3.4 m)
		var gh := top
		for u in [-w * 0.5 + 0.11, w * 0.5 - 0.11]:
			_b(st, xf, Vector3(u, gh * 0.5, 0.08), Vector3(0.22, gh, 0.16), frame)
		_b(st, xf, Vector3(0, 0.12, 0.08), Vector3(w, 0.24, 0.16), frame.darkened(0.2))
		_b(st, xf, Vector3(0, gh * 0.5 + 0.12, 0.03), Vector3(w - 0.3, gh - 0.3, 0.04), glass, LIT_WINDOW)
		var n := maxi(1, roundi((w - 0.3) / 1.5))
		for k in range(1, n):
			_b(st, xf, Vector3(-w * 0.5 + 0.15 + (w - 0.3) * k / n, gh * 0.5, 0.07), Vector3(0.08, gh, 0.06), frame)
		_b(st, xf, Vector3(0, gh, 0.08), Vector3(w, 0.14, 0.16), frame)
		# the shelves seen through the glass: a dark band low, a warm band high
		_b(st, xf, Vector3(0, 0.9, -0.2), Vector3(w - 0.4, 1.2, 0.1), Color("#3a3f46"))
		_door(st, xf, door_u, frame, glass)
		built.append_array(["glazing %.1f m" % gh, "door"])
	if bool(fit.get("foil", false)):
		if chain == "frogs":
			# solid chain-green foil on the lower glass beside the door, a cream band at its top (cards: "solid green foil")
			_b(st, xf, Vector3(-door_u * 0.3, 1.0, 0.05), Vector3(maxf(1.0, w - 3.4), 1.4, 0.01), col)
			_b(st, xf, Vector3(-door_u * 0.3, 1.76, 0.055), Vector3(maxf(1.0, w - 3.4), 0.12, 0.01), ink)
			built.append("green window foil")
		else:
			_b(st, xf, Vector3(-door_u * 0.3, 1.5, 0.05), Vector3(maxf(1.0, w - 3.0), 1.6, 0.01), Color("#5fa83a"))
			_b(st, xf, Vector3(-door_u * 0.3, 1.0, 0.055), Vector3(maxf(1.0, w - 3.4), 0.3, 0.01), Color("#e8c13a"))
			built.append("fruit-and-veg foil")
	if pavilion:
		var h := maxf(float(fit.get("h", 5.0)), 4.6)
		# entrance canopy over the door: a flat slab on two posts, its edge in the chain colour
		var cw := minf(5.0, w * 0.5)
		_b(st, xf, Vector3(door_u - cw * 0.5 + 0.9, top + 0.1, 1.6), Vector3(cw, 0.25, 3.2), Color("#d9dbdc"))
		_b(st, xf, Vector3(door_u - cw * 0.5 + 0.9, top + 0.1, 3.21), Vector3(cw, 0.27, 0.04), col, SIGN_FACE)
		for e in [-cw * 0.5 + 0.15, cw * 0.5 - 0.15]:
			_b(st, xf, Vector3(door_u - cw * 0.5 + 0.9 + e, top * 0.5, 3.0), Vector3(0.14, top, 0.14), Color("#c9cbcd"))
		built.append("entrance canopy")
		# the sign band on the parapet: the whole front, the word as big as the band allows
		var bh := clampf(h - top - 0.3, 1.0, 1.6)
		var by := h - bh * 0.5 - 0.1
		_sign_box(st, xf, Vector3(0, by, 0.0), w, bh, col, ink, word, true, chain)
		built.append("parapet sign band %.1f m" % bh)
		var park := float(fit.get("parking", 0.0))
		if park >= 9.0:
			var bays := floori((w - 2.0) / 2.5)
			var v0 := 3.5
			for k in bays + 1:
				var u := -w * 0.5 + 1.0 + k * 2.5
				_b(st, xf, Vector3(u, 0.02, v0 + 2.5), Vector3(0.12, 0.02, 5.0), Color("#f2f2ee"))
			_b(st, xf, Vector3(0, 0.02, v0 + 5.0), Vector3(bays * 2.5, 0.02, 0.12), Color("#f2f2ee"))
			_b(st, xf, Vector3(0, 0.08, v0), Vector3(w - 1.0, 0.16, 0.25), Color("#a5a39d"))
			# a trolley shelter next to the door
			var tu := door_u - cw - 1.5
			_b(st, xf, Vector3(tu, 2.1, 1.6), Vector3(3.0, 0.08, 1.6), Color("#c9cbcd"))
			_b(st, xf, Vector3(tu, 1.05, 2.35), Vector3(3.0, 2.1, 0.04), Color("#b8c4c8"))
			_b(st, xf, Vector3(tu, 0.5, 1.6), Vector3(2.6, 1.0, 1.0), Color("#8f9499"))
			# its back towards the street: a steel frame, a kick plate and the chain's band
			for k in 3:
				_b(st, xf, Vector3(tu + (k - 1) * 1.47, 1.05, 2.38), Vector3(0.07, 2.1, 0.07), Color("#4b5157"))
			_b(st, xf, Vector3(tu, 0.25, 2.38), Vector3(3.0, 0.5, 0.05), Color("#6c737a"))
			_b(st, xf, Vector3(tu, 1.35, 2.38), Vector3(3.0, 0.22, 0.05), col)
			built.append("parking %d bays + trolleys" % bays)
		return built
	# built-in: the big sign box at the host's glass top, the bug mark at its left end
	var sh := 1.2 if top <= 4.6 else 1.4
	var corner := float(fit.get("corner_end", 0.0))
	var cube := room >= BLADE_OUT and corner == 0.0 and w >= 8.0   # on a narrow front it would cover the word
	_sign_box(st, xf, Vector3(0, top + sh * 0.5 + 0.05, 0.0), w, sh, col, ink, word, w >= 5.0, chain, CUBE_ROOM if cube else 0.0)
	built.append("sign box %.1f m" % sh)
	if corner != 0.0:
		# a corner shop: the sign turns the corner, a short return box on the side street's wall
		# (fit corner_end -1/+1 the a/b end, corner_turn the wall's turn there in radians)
		var rw := minf(2.4, float(fit.get("corner_len", 2.4)))
		var turn := float(fit.get("corner_turn", PI * 0.5))
		var cxf := xf * Transform3D(Basis(Vector3.UP, corner * turn), Vector3(corner * w * 0.5, 0.0, 0.0))
		_sign_box(st, cxf, Vector3(corner * (rw * 0.5 + 0.05), top + sh * 0.5 + 0.05, 0.0), rw, sh, col, ink, "", false, chain)
		if corner > 0.0:   # the main box's badge already stands at its left (-x) end
			_chain_mark(st, cxf, Vector3(corner * (rw * 0.5 + 0.05), top + sh * 0.5 + 0.05, 0.3), sh * 0.9, chain, col, ink)
		built.append("corner return %.1f m" % rw)
	if cube:
		# the lit cube sign out from the wall at the end away from the box's badge (the badge stands
		# at its -x end), seen down the street; a corner shop's return box does its job
		var cu := w * 0.5 - 0.6
		var cy := top + sh + 0.2
		_b(st, xf, Vector3(cu, cy + 0.45, 0.35), Vector3(0.08, 0.08, 0.7), frame)
		var c := Vector3(cu, cy, 0.95)
		_b(st, xf, c, Vector3(0.9, 0.9, 0.9), col, SIGN_FACE)
		_chain_mark(st, xf, c + Vector3(0, 0, 0.46), 0.75, chain, col, ink)
		for side in [-1.0, 1.0]:   # and on the two faces that look along the street
			var sxf := xf * Transform3D(Basis(Vector3.UP, side * PI * 0.5), Vector3(cu, 0.0, 0.95))
			_chain_mark(st, sxf, Vector3(0, cy, 0.46), 0.75, chain, col, ink)
		built.append("cube sign")
	return built


## A lit sign box centred at c (frame of xf), w wide and h high, with the word as big as fits and,
## when `mark`, the chain's badge at its left end: a round plate taller than the box (it stands out
## above and below it, F 2026-12-13: the logo must stand out and stick in the memory) with the bug.
## `keep` metres at the right end stay free of the word (a cube sign stands in front of them).
static func _sign_box(st: SurfaceTool, xf: Transform3D, c: Vector3, w: float, h: float, col: Color, ink: Color,
		word: String, mark: bool, chain := "biedronix", keep := 0.0) -> void:
	# the catalogue's own colours (BIEDRONIX: yellow box, red word, F 2026-12-13) on a white badge
	var face := col
	# a word lighter than its face glows; a darker one (BIEDRONIX red on yellow) keeps its colour and
	# reads against the lit face
	var dark_word := ink.get_luminance() < col.get_luminance()
	var letters := ink if dark_word else ink.lightened(0.15)
	var badge := Color("#f7f5f0")
	var bug_body := ink
	_b(st, xf, c + Vector3(0, 0, 0.12), Vector3(w, h, 0.24), col.darkened(0.55))
	# the face is lit just enough to keep its colour at night, the letters and the mark glow over it
	_b(st, xf, c + Vector3(0, 0, 0.245), Vector3(w - 0.12, h - 0.12, 0.02), face, SIGN_FACE)
	if word == "" and not mark:
		return   # a bare box (a corner return carries only the mark)
	var bd := h * 1.45 if mark else 0.0
	var room := w - 0.6 - bd - keep
	var px := minf(h * 0.72 / 7.0, room / float(PixelFont.width(word)))
	var tw := PixelFont.width(word) * px
	var x0 := -tw * 0.5 + bd * 0.5 - keep * 0.5
	if mark:
		var bc := c + Vector3(-w * 0.5 + bd * 0.5 + 0.1, 0, 0.3)
		if ChainCatalogue.mark(chain) == "lily_pad_24":
			# the pad is its own badge: no plate, it stands proud of the box above and below
			_lily_pad(st, xf, bc, bd, col, ink)
		else:
			# a round plate (three boxes make an octagon), rimmed in the dark frame colour
			for sz in [Vector2(bd, bd * 0.42), Vector2(bd * 0.42, bd), Vector2(bd * 0.84, bd * 0.84)]:
				_b(st, xf, bc + Vector3(0, 0, -0.03), Vector3(sz.x + 0.1, sz.y + 0.1, 0.04), col.darkened(0.55))
				_b(st, xf, bc, Vector3(sz.x, sz.y, 0.04), badge, SIGN_FACE)
			_chain_mark(st, xf, bc + Vector3(0, 0, 0.03), bd * 0.74, chain, col, bug_body)
		x0 = -w * 0.5 + bd + 0.3 + (w - bd - 0.4 - keep - tw) * 0.5
	var org := xf * Vector3(x0 + c.x, c.y + 3.5 * px + PixelFont.BODY * px, c.z + 0.265)
	PixelFont.add_quads(st, word, org, xf.basis.x.normalized(), -xf.basis.y.normalized(), px, letters, SIGN_FACE if dark_word else LIT_SIGN)


## Niemcewicza 26 from street photos (F 2026-12-13: "the standalone Biedronkas can be modelled to
## look like the real ones"): the white two-storey podium of a tower block, a flat white canopy
## cantilevered over the pavement on thin steel posts, red round columns along the glass, green
## framed glazing on both storeys, a brown tiled plinth at the end. The chain's sign box hangs on
## the canopy's edge band, where the street sees it. `podium` [height, canopy out, red columns].
static func _podium_canopy(st: SurfaceTool, xf: Transform3D, w: float, fit: Dictionary, col: Color, ink: Color,
		word: String) -> Array[String]:
	var pd: Array = fit.get("podium", [8.0, 3.0, 6])
	var h := float(pd[0])
	var out := float(pd[1])
	var nred := int(pd[2])
	var white := Color("#e9ebe6")
	var green := Color("#6fae3a")
	var glass := Color("#9fc4b4")
	var red := Color("#c8262b")
	var steel := Color("#c9ccd0")
	# the podium mass, 6 m deep behind the wall, so the low map box under it is covered
	_b(st, xf, Vector3(0, h * 0.5, -3.0), Vector3(w, h, 6.0), white)
	# two storeys of green-framed glass, a white spandrel band between them
	for row in [[0.3, 3.9], [4.6, 7.0]]:
		var y0: float = row[0]
		var y1: float = row[1]
		_b(st, xf, Vector3(0, (y0 + y1) * 0.5, 0.03), Vector3(w - 3.0, y1 - y0, 0.04), glass, LIT_WINDOW)
		var nm := maxi(2, roundi((w - 3.0) / 1.4))
		for k in nm + 1:
			_b(st, xf, Vector3(-w * 0.5 + 1.5 + (w - 3.0) * k / nm, (y0 + y1) * 0.5, 0.07), Vector3(0.1, y1 - y0, 0.06), green)
		_b(st, xf, Vector3(0, y1, 0.07), Vector3(w - 3.0, 0.12, 0.06), green)
	_b(st, xf, Vector3(0, 4.25, 0.05), Vector3(w - 3.0, 0.7, 0.1), white.darkened(0.05))
	# fruit-and-veg foil low on the ground-floor glass
	_b(st, xf, Vector3(0, 1.0, 0.05), Vector3(w - 3.4, 1.4, 0.01), Color("#8cc63f"))
	# the brown tiled plinth wall at the end with its small window pair
	_b(st, xf, Vector3(-w * 0.5 + 0.75, 2.2, 0.06), Vector3(1.5, 4.4, 0.12), Color("#8a6a4f"))
	# red round columns (8 sided) along the glass
	for k in nred:
		var u := -w * 0.5 + 1.5 + (w - 3.0) * (k + 0.5) / nred
		_b(st, xf, Vector3(u, 3.6, 0.45), Vector3(0.7, 7.2, 0.5), red)
		_b(st, xf, Vector3(u, 3.6, 0.45), Vector3(0.5, 7.2, 0.7), red)
	# the cantilevered canopy, its thick white edge band, the steel posts at the kerb side
	_b(st, xf, Vector3(0, h - 0.3, out * 0.5), Vector3(w + 0.4, 0.3, out + 0.2), white)
	_b(st, xf, Vector3(0, h - 0.55, out + 0.05), Vector3(w + 0.4, 1.1, 0.3), white.lightened(0.05))
	var np := maxi(2, roundi(w / 3.0))
	for k in np + 1:
		var u := -w * 0.5 + w * k / np
		_b(st, xf, Vector3(u, (h - 0.6) * 0.5, out - 0.4), Vector3(0.16, h - 0.6, 0.16), steel)
	# the chain's sign box on the canopy's edge band
	var sw := minf(w * 0.6, 12.0)
	_sign_box(st, xf, Vector3(w * 0.5 - sw * 0.5 - 0.6, h - 0.6, out + 0.2), sw, 1.0, col, ink, word, true)
	return ["podium %.0f m" % h, "two storeys of green-framed glass", "%d red columns" % nred, "canopy %.1f m on steel posts" % out, "sign on the canopy band"]


## The chain's mark d across at c (frame of xf), facing +z: the catalogue's `mark` (BIEDRONIX the
## butterfly in the letters' colour `b`, FROGS the lily pad on the fascia green `a` with `b` the cream 24).
static func _chain_mark(st: SurfaceTool, xf: Transform3D, c: Vector3, d: float, chain: String, a: Color, b: Color) -> void:
	match ChainCatalogue.mark(chain):
		"lily_pad_24":
			_lily_pad(st, xf, c, d, a, b)
		"butterfly":
			_butterfly(st, xf, c, d, b, Color("#2a2330"))
		"basket":
			_basket(st, xf, c, d, a)
		"paw":
			_paw(st, xf, c, d, a)
		"heart":
			_heart(st, xf, c, d, a)


## The FROGS mark (plan v2, F's parody rule: our name and our mark, the colours may echo the real
## chain): a dark green octagonal lily pad with a wedge cut out of its top right (the notch every
## lily pad has), a cream "24" on it. No frog face, no eyes, nothing of the real chain's frog. d
## across at c, facing +z; `green` the fascia, `cream` the letters. About 60 triangles.
static func _lily_pad(st: SurfaceTool, xf: Transform3D, c: Vector3, d: float, green: Color, cream: Color) -> void:
	var pad := green.darkened(0.5)
	for sz in [Vector2(d, d * 0.42), Vector2(d * 0.42, d), Vector2(d * 0.84, d * 0.84)]:
		_b(st, xf, c + Vector3(0, 0, -0.01), Vector3(sz.x + 0.08, sz.y + 0.08, 0.03), cream, SIGN_FACE)
		_b(st, xf, c, Vector3(sz.x, sz.y, 0.04), pad, SIGN_FACE)
	# the notch: a wedge out of the pad's top right, in the cream of the rim
	_b(st, xf, c + Vector3(d * 0.33, d * 0.33, 0.025), Vector3(d * 0.2, d * 0.2, 0.02), cream, SIGN_FACE)
	var px := d * 0.06
	var tw := PixelFont.width("24") * px
	var org := xf * Vector3(c.x - tw * 0.5 - d * 0.04, c.y + 3.5 * px + PixelFont.BODY * px - d * 0.06, c.z + 0.035)
	PixelFont.add_quads(st, "24", org, xf.basis.x.normalized(), -xf.basis.y.normalized(), px, cream, LIT_SIGN)


## The MIDL mark (plan v2: an original mark, nothing of the real chain's round logo): a shopping
## basket in the fascia colour `col` on the white badge, its body widening upward, two pale slats
## and a handle arch. d across, facing +z at c.
static func _basket(st: SurfaceTool, xf: Transform3D, c: Vector3, d: float, col: Color) -> void:
	for k in 3:   # the body: three bands, the top one widest
		_b(st, xf, c + Vector3(0, -d * 0.28 + k * d * 0.14, 0), Vector3(d * (0.5 + k * 0.08), d * 0.15, 0.02), col, LIT_SIGN)
	for k in 2:   # the slats between the bands
		_b(st, xf, c + Vector3(0, -d * 0.21 + k * d * 0.14, 0.012), Vector3(d * (0.44 + k * 0.08), d * 0.03, 0.01), Color("#f7f5f0"))
	for side in [-1.0, 1.0]:   # the handle: two posts and a bar over them
		_b(st, xf, c + Vector3(side * d * 0.2, d * 0.13, 0), Vector3(d * 0.06, d * 0.26, 0.02), col, LIT_SIGN)
	_b(st, xf, c + Vector3(0, d * 0.27, 0), Vector3(d * 0.46, d * 0.06, 0.02), col, LIT_SIGN)


## The ROSOMAK mark (ROSOMAK = wolverine; an original mark, not the real chain's): a paw print in
## the fascia colour `col` on the white badge, a broad pad under four toes on an arc. d across.
static func _paw(st: SurfaceTool, xf: Transform3D, c: Vector3, d: float, col: Color) -> void:
	_b(st, xf, c + Vector3(0, -d * 0.16, 0), Vector3(d * 0.42, d * 0.28, 0.02), col, LIT_SIGN)
	_b(st, xf, c + Vector3(0, -d * 0.16, 0), Vector3(d * 0.3, d * 0.36, 0.02), col, LIT_SIGN)
	for t in [[-0.27, 0.06], [-0.1, 0.22], [0.1, 0.22], [0.27, 0.06]]:
		_b(st, xf, c + Vector3(d * float(t[0]), d * float(t[1]), 0), Vector3(d * 0.14, d * 0.17, 0.02), col, LIT_SIGN)


## The HEJ BEJBE mark (an original mark): a heart in the fascia pink `col` on the white badge, two
## round lobes over stepped bands down to the point. d across, facing +z at c.
static func _heart(st: SurfaceTool, xf: Transform3D, c: Vector3, d: float, col: Color) -> void:
	for side in [-1.0, 1.0]:
		_b(st, xf, c + Vector3(side * d * 0.15, d * 0.14, 0), Vector3(d * 0.28, d * 0.22, 0.02), col, LIT_SIGN)
		_b(st, xf, c + Vector3(side * d * 0.15, d * 0.14, 0), Vector3(d * 0.2, d * 0.3, 0.02), col, LIT_SIGN)
	for k in 4:
		_b(st, xf, c + Vector3(0, d * (0.02 - k * 0.1), 0), Vector3(d * (0.58 - k * 0.14), d * 0.11, 0.02), col, LIT_SIGN)


## The BIEDRONIX mark (F 2026-12-13: keep the name, not the ladybird, "some other animal, a
## butterfly"): a butterfly in `wing` colour with `dark` body, antennae and wing spots, d across,
## facing +z at c. Our own mark: nothing like the real chain's ladybird.
static func _butterfly(st: SurfaceTool, xf: Transform3D, c: Vector3, d: float, wing: Color, dark: Color) -> void:
	for side in [-1.0, 1.0]:
		# upper wing (big, tipped up and out), lower wing (smaller, down)
		_b(st, xf, c + Vector3(side * d * 0.25, d * 0.14, 0), Vector3(d * 0.4, d * 0.42, 0.02), wing, LIT_SIGN)
		_b(st, xf, c + Vector3(side * d * 0.36, d * 0.3, 0), Vector3(d * 0.28, d * 0.26, 0.02), wing, LIT_SIGN)
		_b(st, xf, c + Vector3(side * d * 0.2, -d * 0.2, 0), Vector3(d * 0.3, d * 0.3, 0.02), wing.darkened(0.15), LIT_SIGN)
		_b(st, xf, c + Vector3(side * d * 0.3, d * 0.22, 0.012), Vector3(d * 0.1, d * 0.1, 0.01), Color("#f7f5f0"))
		_b(st, xf, c + Vector3(side * d * 0.2, -d * 0.22, 0.012), Vector3(d * 0.07, d * 0.07, 0.01), dark)
		_b(st, xf, c + Vector3(side * d * 0.08, d * 0.42, 0.01), Vector3(d * 0.03, d * 0.16, 0.01), dark)
	_b(st, xf, c + Vector3(0, 0.0, 0.014), Vector3(d * 0.08, d * 0.62, 0.012), dark)


## The kebab shops' looks (F 2026-12-22: "generically scattered booths ... integrate them with some
## building"; from street photos of the real ones: a lit sign box over the glass, food photos under it, a
## serving window with the spit, a stand-up table). `face` the box, `ink` KEBAB, `name` the
## shop's own name under it, `frame` the joinery, `side` what stands on the pavement ("table",
## "tables", "board", "" nothing).
const KEBAB_LOOKS := {
	"red": {"face": "#b3202a", "ink": "#ffe9b8", "name": "#ffffff", "frame": "#3a1d1c", "side": "table"},
	"green": {"face": "#14613a", "ink": "#ffd23f", "name": "#fff4d6", "frame": "#e8e4da", "side": "board"},
	"flame": {"face": "#1d3f86", "ink": "#ff9a2e", "name": "#ffe27a", "frame": "#26282d", "side": "tables"},
	"turquoise": {"face": "#12838a", "ink": "#ffffff", "name": "#ffe08a", "frame": "#d9dcdc", "side": "table"},
	"neon": {"face": "#1c1a20", "ink": "#ff4fb8", "name": "#ffd23f", "frame": "#1c1a20", "side": ""},
	"craft": {"face": "#26302b", "ink": "#f3e6c8", "name": "#e0a458", "frame": "#26302b", "side": "board"},
}
const KEBAB_SIGN_H := 1.25
const KEBAB_WORD := "KEBAB"
## The sign out over the pavement: how far out and how tall (m).
const KEBAB_BLADE := Vector2(2.9, 2.1)
## The serving window's ledge, the front's deepest part at a car's height: how far off the wall it ends (m).
const KEBAB_LEDGE := 0.5
## Two stand-up tables this far apart (m): each small furniture a car brushes aside, not one 3 m wall of it.
const KEBAB_TABLES := 2.9
## No part of a kebab shop's body is further than this from its wall's first point (m).
const KEBAB_REACH := 12.0


## What stops a car at a kebab shop `w` wide (m, in the front's wall frame, +z to the street): the whole
## width from the unit's back (or just behind the wall) to the ledge's edge, up to the sign.
static func kebab_body(w: float, fit: Dictionary) -> AABB:
	var back := maxf(float(fit.get("unit", 0.0)), 0.3)
	return AABB(Vector3(-w * 0.5, -0.5, -back), Vector3(w, 0.5 + float(fit.get("top", GLASS_TOP)), back + KEBAB_LEDGE))


## One kebab shop's front, `w` wide, on the wall frame `xf`. `fit`: look (a KEBAB_LOOKS key), name, top (where the
## sign starts), dress (the host draws its own shop glass: only the serving window, the photos and the sign),
## unit (a shop unit this deep, built under the house's overhang), sign_out (the floor above juts out by this: the
## signs hang on its face).
static func add_kebab_front(st: SurfaceTool, xf: Transform3D, w: float, fit: Dictionary) -> Array[String]:
	var s: Dictionary = KEBAB_LOOKS.get(str(fit.get("look", "red")), KEBAB_LOOKS["red"])
	var frame := Color(str(s["frame"]))
	var glass := Color("#f0d9a8")
	var top := float(fit.get("top", GLASS_TOP))
	var gh := minf(top, 3.2)
	var built: Array[String] = []
	var arcade := bool(fit.get("arcade", false))   # the sign alone, on the colonnade's outer face
	var hatch_w := minf(1.9, w * 0.45)
	var hatch_u := w * 0.5 - hatch_w * 0.5 - 0.3
	var unit := float(fit.get("unit", 0.0))
	if unit > 0.0:
		_b(st, xf, Vector3(0, (top + KEBAB_SIGN_H) * 0.5, -unit * 0.5), Vector3(w, top + KEBAB_SIGN_H, unit), frame.lightened(0.15))
		built.append("unit")
	if not arcade:
		if not bool(fit.get("dress", false)):
			for u in [-w * 0.5 + 0.1, w * 0.5 - 0.1]:
				_b(st, xf, Vector3(u, gh * 0.5, 0.08), Vector3(0.2, gh, 0.16), frame)
			_b(st, xf, Vector3(0, 0.3, 0.06), Vector3(w, 0.6, 0.12), frame.darkened(0.15))
			_b(st, xf, Vector3(0, gh * 0.5 + 0.3, 0.02), Vector3(w - 0.3, gh - 0.6, 0.04), glass, LIT_WINDOW)
			_b(st, xf, Vector3(0, gh, 0.08), Vector3(w, 0.12, 0.16), frame)
			_door(st, xf, -w * 0.5 + 0.95, frame, glass)
			built.append("glazing and door")
		# the serving window: warm light, the spit turning in it, a steel ledge to lean on
		var hy := 1.0
		var hh := minf(1.3, gh - 1.25)
		_b(st, xf, Vector3(hatch_u, hy + hh * 0.5, 0.05), Vector3(hatch_w + 0.16, hh + 0.16, 0.08), frame)
		_b(st, xf, Vector3(hatch_u, hy + hh * 0.5, 0.1), Vector3(hatch_w, hh, 0.02), Color("#ffdc96"), LIT_WINDOW)
		_doner(st, xf, Vector3(hatch_u + hatch_w * 0.24, hy + hh * 0.5, 0.15), hh * 0.92)
		_b(st, xf, Vector3(hatch_u, hy - 0.06, 0.28), Vector3(hatch_w + 0.3, 0.07, 0.45), Color("#b4b9bd"))
		# the food photos every kebab shop has: a lit strip between the door and the window
		var pw := hatch_u - hatch_w * 0.5 - (-w * 0.5 + 1.75)
		if pw > 0.7:
			var n := clampi(floori(pw / 0.62), 1, 3)
			for k in n:
				var u := -w * 0.5 + 1.75 + pw * (k + 0.5) / n
				_b(st, xf, Vector3(u, 1.72, 0.07), Vector3(0.54, 0.8, 0.05), Color("#f6efe0"), LIT_WINDOW)
				_b(st, xf, Vector3(u, 1.66, 0.105), Vector3(0.38, 0.2, 0.02), [Color("#c98b4a"), Color("#e0b36a"), Color("#d9a24e")][k])
				_b(st, xf, Vector3(u, 1.8, 0.105), Vector3(0.34, 0.1, 0.02), [Color("#6fa03a"), Color("#c8402e"), Color("#8a4a24")][k])
				_b(st, xf, Vector3(u, 2.02, 0.105), Vector3(0.42, 0.1, 0.02), Color(str(s["face"])))
		built.append("serving window with the spit")
		if float(fit.get("room", 0.0)) >= 1.8:
			var steel := Color("#5d5a57")
			match str(s["side"]):
				"table", "tables":
					for k in (2 if str(s["side"]) == "tables" and w >= 5.0 else 1):
						var u := hatch_u - k * KEBAB_TABLES
						_b(st, xf, Vector3(u, 0.55, 1.45), Vector3(0.08, 1.1, 0.08), steel)
						_b(st, xf, Vector3(u, 1.12, 1.45), Vector3(0.65, 0.05, 0.65), Color("#e3ded2"))
						_b(st, xf, Vector3(u - 0.12, 1.23, 1.4), Vector3(0.09, 0.18, 0.09), Color("#c8282a"))
				"board":
					_b(st, xf, Vector3(-w * 0.5 + 2.1, 0.5, 1.1), Vector3(0.62, 1.0, 0.12), frame.darkened(0.3))
					_b(st, xf, Vector3(-w * 0.5 + 2.1, 0.55, 1.17), Vector3(0.5, 0.74, 0.02), Color("#2a2d2b"))
					for k in 3:
						_b(st, xf, Vector3(-w * 0.5 + 2.1, 0.76 - k * 0.2, 1.185), Vector3(0.36 - k * 0.06, 0.05, 0.01), Color(str(s["name"])))
			built.append("pavement: %s" % str(s["side"]))
	xf = xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, float(fit.get("sign_out", 0.0))))
	_kebab_sign(st, xf, Vector3(0, top + KEBAB_SIGN_H * 0.5 + 0.06, 0.0), w, s, str(fit.get("name", "")))
	# The sign out over the pavement, the spit and KEBAB on both faces. The driving camera looks along the
	# street, so the wall is seen edge-on and this is what tells the driver which house it is
	# (play-test 2026-12-22: a 1 m sign was a red dot).
	var out := KEBAB_BLADE.x
	var tall := KEBAB_BLADE.y
	var bx := xf * Transform3D(Basis.IDENTITY, Vector3(w * 0.5 + 0.1, maxf(top + 0.1, 2.7) + tall * 0.5, 0.3 + out * 0.5))
	_b(st, bx, Vector3(0, 0, -out * 0.5 - 0.12), Vector3(0.06, tall * 0.7, 0.36), Color("#3a3b3f"))
	_b(st, bx, Vector3.ZERO, Vector3(0.14, tall, out), Color(str(s["ink"])).darkened(0.1), SIGN_FACE)
	_b(st, bx, Vector3.ZERO, Vector3(0.18, tall - 0.14, out - 0.14), Color(str(s["face"])), SIGN_FACE)
	var px := (out - 0.34) / PixelFont.width(KEBAB_WORD)
	for side in [-1.0, 1.0]:
		var face := bx * Transform3D(Basis(Vector3.UP, side * PI * 0.5), Vector3.ZERO)
		_doner(st, face, Vector3(0, tall * 0.5 - 0.72, 0.11), 1.05, LIT_SIGN)
		_word(st, face, KEBAB_WORD, Vector3(0, -tall * 0.5 + 0.16 + 7.0 * px, 0.105), px, Color(str(s["ink"])))
	built.append_array(["sign box", "blade sign"])
	return built


## The sign box centred at c: the spit at its left end, KEBAB as big as fits, the shop's name under it.
static func _kebab_sign(st: SurfaceTool, xf: Transform3D, c: Vector3, w: float, s: Dictionary, name: String) -> void:
	var h := KEBAB_SIGN_H
	var face := Color(str(s["face"]))
	var ink := Color(str(s["ink"]))
	_b(st, xf, c + Vector3(0, 0, 0.12), Vector3(w, h, 0.24), face.darkened(0.55))
	_b(st, xf, c + Vector3(0, 0, 0.245), Vector3(w - 0.12, h - 0.12, 0.02), face, SIGN_FACE)
	for side in [-1.0, 1.0]:   # a lit line along the top and the bottom edge
		_b(st, xf, c + Vector3(0, side * (h * 0.5 - 0.03), 0.25), Vector3(w, 0.05, 0.03), ink, LIT_SIGN)
	var mark := w >= 4.6
	var left := -w * 0.5 + (1.35 if mark else 0.2)
	if mark:
		_doner(st, xf, c + Vector3(-w * 0.5 + 0.72, 0, 0.3), h * 1.12, LIT_SIGN)
	var room := w * 0.5 - 0.2 - left
	var mid := (left + w * 0.5 - 0.2) * 0.5
	var px := minf(0.098, room / PixelFont.width(KEBAB_WORD)) if name != "" else minf(0.13, room / PixelFont.width(KEBAB_WORD))
	var y := c.y + (h * 0.5 - 0.13 if name != "" else 3.5 * px)
	_word(st, xf, KEBAB_WORD, Vector3(mid, y, c.z + 0.265), px, ink)
	if name != "":
		var pn := minf(0.045, room / PixelFont.width(name))
		_word(st, xf, name, Vector3(mid, c.y - h * 0.5 + 0.12 + 7.0 * pn, c.z + 0.265), pn, Color(str(s["name"])))


## A lit word centred on at.x whose letters' top is at.y (an accent goes above it).
static func _word(st: SurfaceTool, xf: Transform3D, word: String, at: Vector3, px: float, ink: Color) -> void:
	var org := xf * Vector3(at.x - PixelFont.width(word) * px * 0.5, at.y + PixelFont.BODY * px, at.z)
	PixelFont.add_quads(st, word, org, xf.basis.x.normalized(), -xf.basis.y.normalized(), px, ink, LIT_SIGN)


## The spit, h tall, centred at c, facing +z: the meat cone, wide at the top, on its rod.
static func _doner(st: SurfaceTool, xf: Transform3D, c: Vector3, h: float, part := FIXED) -> void:
	_b(st, xf, c, Vector3(h * 0.05, h, 0.03), Color("#d9d4c8"), part)
	var browns := [Color("#8a4522"), Color("#a65a2a"), Color("#8f4a24"), Color("#b5682f"), Color("#99502a")]
	for k in 5:
		_b(st, xf, c + Vector3(0, h * (-0.3 + k * 0.155), 0.02), Vector3(h * (0.24 + k * 0.075), h * 0.15, 0.06), browns[k], part)


## A booth of its own, for the few places where the real one stands free (a station's stairs, a tram
## roundabout): a glazed sales cabin 4.4 m long and 2 m deep under a flat roof, its sign box on the roof's
## front edge, facing -z (jobs.gd's kiosks do). ~900 triangles.
static func kebab_booth(name := "", look := "red") -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var s: Dictionary = KEBAB_LOOKS.get(look, KEBAB_LOOKS["red"])
	var steel := Color("#c9ccc9")
	var id := Transform3D.IDENTITY
	_b(st, id, Vector3(0, 1.3, 0), Vector3(BOOTH.x, 2.6, BOOTH.z), Color("#ece8de"))
	_b(st, id, Vector3(0, 0.12, 0), Vector3(BOOTH.x + 0.06, 0.24, BOOTH.z + 0.06), Color("#6a6865"))
	_b(st, id, Vector3(0, 2.68, -0.2), Vector3(BOOTH.x + 0.3, 0.16, BOOTH.z + 0.7), steel)
	_b(st, id, Vector3(1.2, 2.95, 0.5), Vector3(0.35, 0.5, 0.35), steel.darkened(0.2))   # the grill's flue
	var front := Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -BOOTH.z * 0.5))
	add_kebab_front(st, front, BOOTH.x, {"look": look, "name": name, "top": 2.6, "room": 2.0})
	return st.commit()


## The booth's body (m), jobs.gd's collision box too.
const BOOTH := Vector3(4.4, 2.7, 2.0)

const CART := Vector3(1.65, 2.15, 0.95)
## The board is drawn at 1.65 x 1.45 m and scaled up: at its own size it was a dot from the driving camera.
const CART_SIGN_SCALE := 1.8
const CART_SIGN_Y := 4.6
const CART_SIGN_WIDTH := 1.65 * CART_SIGN_SCALE
const CART_SIGN_HEIGHT := 1.45 * CART_SIGN_SCALE


## A small serving cart with a double-sided board above the awning. All colours, glass
## and lettering go into the sector's one surface, using the same kit as the shop.
static func add_kebab_cart(st: SurfaceTool, xf: Transform3D, name: String, look: String) -> void:
	var s: Dictionary = KEBAB_LOOKS.get(look, KEBAB_LOOKS["red"])
	var frame := Color(str(s["frame"]))
	var face := Color(str(s["face"]))
	var ink := Color(str(s["ink"]))
	_b(st, xf, Vector3(0, 0.51, 0), Vector3(1.54, 0.78, 0.85), face)
	_b(st, xf, Vector3(0, 0.96, 0), Vector3(CART.x, 0.12, CART.z), frame)
	_b(st, xf, Vector3(0, 1.48, -0.14), Vector3(1.43, 0.92, 0.42), Color("#ffdd9c"), LIT_WINDOW)
	for x: float in [-0.67, 0.67]:
		_b(st, xf, Vector3(x, 1.47, 0.28), Vector3(0.09, 0.95, 0.09), frame)
		_b(st, xf, Vector3(x, 0.17, 0), Vector3(0.17, 0.34, 0.64), Color("#29282a"))
	_b(st, xf, Vector3(0, 2.02, 0), Vector3(CART.x, 0.22, CART.z), face)
	_b(st, xf, Vector3(0, 2.72, 0), Vector3(0.18, 1.2, 0.18), frame)
	# Sizes are multiplied by hand: the box kit (props.gd _xbox) drops a basis's scale.
	var k := CART_SIGN_SCALE
	# Turn the board halfway between camera stops so both pairs of stops see a face.
	var at := xf * Transform3D(Basis(Vector3.UP, PI * 0.25), Vector3(0, CART_SIGN_Y, 0))
	_b(st, at, Vector3.ZERO, Vector3(CART_SIGN_WIDTH, CART_SIGN_HEIGHT, 0.2), frame)
	for yaw: float in [0.0, PI]:
		var side := at * Transform3D(Basis(Vector3.UP, yaw), Vector3.ZERO)
		_b(st, side, Vector3(0, 0, 0.11), Vector3(CART_SIGN_WIDTH - 0.12, CART_SIGN_HEIGHT - 0.12, 0.02), face, SIGN_FACE)
		_doner(st, side, Vector3(0, 0.41 * k, 0.16), 0.48 * k, LIT_SIGN)
		_word(st, side, KEBAB_WORD, Vector3(0, -0.02 * k, 0.16), 0.052 * k, ink)
		_word(st, side, name, Vector3(0, -0.47 * k, 0.16), minf(0.036 * k, (CART_SIGN_WIDTH - 0.3) / maxf(PixelFont.width(name), 1.0)), Color(str(s["name"])))
