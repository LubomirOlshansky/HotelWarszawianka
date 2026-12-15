extends RefCounted
## The UI kit (F 2026-11-19, docs/design/ui-kit.md): the one look of every interface surface, so
## the HUD, the full map, QUESTS, the garage, the notebook, calls, photo mode and the title read as
## one game. It holds the colours, the type scale, the corners and spacing, and makes the card,
## button, chip and label styles from them; `theme(pt)` turns the same tokens into a Godot Theme
## for the whole window, so a plain Button or PanelContainer already wears the kit.
##
## Rules (the design doc's section 2):
## - Gold means "you can press this" or "this is chosen": PRIMARY buttons, SELECTED tabs, toggles
##   and rows, screen titles and labels. Never a decoration.
## - ALERT, GO, POLICE and HEAT appear only when the colour says something (new / quit, won, police,
##   a timer). NEON_PINK and NEON_CYAN are the brand (title, radio, stars, portrait rings), never a
##   button. One named exception: the player's mark on the maps (hud.gd player_mark) wears a
##   NEON_CYAN halo and an ALERT arrow (F 2026-11-28), so it stands apart from the gold and pink quest marks.
## - Corners: R_SMALL for chips, tiles and rows, R_CARD for cards and buttons, a pill for round
##   things. Button words in capitals; card titles gold capitals at T_TITLE.
## - A UI script uses these constants and builders instead of its own Color literals; the ratchet
##   tools/check_ui_kit.py counts the literals each UI script still has and only lets them fall.
##
## Everything here is static and pure (no node, no state): a caller passes its `pt` (points to
## pixels, hud.gd `pt`).

# --- colours ---

## Surfaces. CARD is every card and panel: near-black violet, opaque enough that the street never
## tints it (loop 2e's recipe, hud.gd CARD_BG before the kit).
const CARD := Color(0.07, 0.06, 0.1, 0.94)
## The same, fully opaque (a page under a scrolling list).
const CARD_SOLID := Color(0.07, 0.06, 0.1, 1.0)
## Buttons, rows and tiles inside a card.
const RAISED := Color(0.118, 0.102, 0.157, 1.0)
## Only for controls over the road (pedals, the steering strip, map zoom): the city shows through.
const GLASS := Color(0.07, 0.06, 0.1, 0.34)
const GLASS_EDGE := Color(1, 1, 1, 0.42)
## Screens v3 (14 Dec): the pedals: darker than GLASS with a bright rim and a dark ring outside it,
## so they read on white roofs too (Astra: GLASS pedals were ~2:1 there).
const PEDAL := Color(0.08, 0.06, 0.13, 0.62)
const PEDAL_EDGE := Color(1, 1, 1, 0.78)
const PEDAL_RING := Color(0.08, 0.06, 0.13, 0.55)
## A key inside a raised plate (the radio's next key, a stepper's face).
const RAISED_HI := Color(0.184, 0.145, 0.278, 1.0)
## A card's and a button's thin border; STRONG on hover and for a raised button.
const EDGE := Color(1, 1, 1, 0.16)
const EDGE_STRONG := Color(1, 1, 1, 0.30)
## The dim over the game behind a modal card (settings, the garage).
const SCRIM := Color(0.02, 0.01, 0.05, 0.55)
## A faint fill (an empty slot, a bar's track).
const DIM := Color(1, 1, 1, 0.07)

## Text.
const INK := Color("#fbf7ee")
const SUB := Color("#c9c2d8")
const FAINT := Color("#8e879e")
## The outline under text drawn straight over the city.
const OUTLINE := Color("#1d1b19")

## Action. The one gold (replaces #f0b429, #ffe27a, #f2d34a).
const GOLD := Color("#ffd23f")
const GOLD_PRESS := Color("#d9b235")
## A chosen tab, toggle or row: gold at 22 % under a gold edge.
const GOLD_TINT := Color(1.0, 0.824, 0.247, 0.22)
## Text and marks on a gold fill.
const ON_GOLD := Color("#1a1622")

## Meaning, only when the colour says something.
const ALERT := Color("#ff4f6d")   # NEW badges, quit, wrong way, a rescue
const GO := Color("#5fd38a")      # won, delivered, safe, hidden
const POLICE := Color("#3d7bff")  # police and the chase
const HEAT := Color("#ffb020")    # timers and hot food

## The brand neon (the title's sunset, KEBAB FM, stars, portrait rings, photo mode's frame).
const NEON_PINK := Color("#ff4fd8")
const NEON_CYAN := Color("#5fd4ff")
## Navigation (nav rethink 2026-12-13, Balanced look; nav-only tokens agreed with the design-system
## thread): the route line and turn tip amber, its dark outline, the warm white of turn text.
const NAV_AMBER := Color("#FFB83E")
const NAV_OUTLINE := Color("#211B29")
const NAV_WHITE := Color("#FBF7EE")

# --- type, corners, spacing (points) ---

const T_BANNER := 44.0
const T_CLOCK := 22.0
const T_HINT := 18.0
const T_TITLE := 17.0
const T_BODY := 15.0
const T_META := 14.0
const T_SUB := 13.0
const T_LABEL := 11.0

const R_SMALL := 6.0
const R_CARD := 12.0
## A pill: big enough to round any HUD-sized box fully.
const R_PILL := 999.0

const PAD := 12.0
const GAP := 8.0
const TOUCH := 44.0
const HIT_MIN := TOUCH
const BUTTON_H := 48.0
## The border's width (points); never under one pixel.
const EDGE_W := 0.5

# --- design system v2 "Night ticket" (docs/design/ui-kit.md section 6, F 2026-12-13) ---
# Phase 1 foundation: the tokens and the font are here before any screen moves onto them, so each
# screen's own PR only swaps its literals. Nothing below changes a screen until that screen's PR.

## Words in the meaning colours: the saturated ALERT and POLICE stay for fills and icons, these
## lighter ones read as text on CARD (4.5:1 and up).
const ALERT_TEXT := Color("#ff8094")
const POLICE_TEXT := Color("#8fb0ff")
## Text and marks on an ALERT fill: dark ink (5.9:1), never white (3.0:1, Astra round 2).
const ON_ALERT := Color("#1a1622")
## The ticket's signature: a RAIL pt rail from NEON_PINK to NEON_CYAN on top of a mission, call,
## offer or reward card, and one corner clipped by CUT pt. Never on a plain card or a button.
const RAIL := 2.0
const CUT := 9.0
## Navigation only: the turn tip and the car's arrow. The route's NAV_AMBER, NAV_OUTLINE and NAV_WHITE
## come with the navigation thread's PR (#1566), which owns them. Its outlined street names are the
## one exception to "no words over the city without a band".
const NAV_TIP := Color("#ffbf47")
const NAV_CAR := Color("#ff4f6d")

## v2 type sizes (points). T_META (14, the floor for any reading text) and T_HINT (18, anything read
## while driving) are declared once, above; T_LABEL (11) stays only for caps labels of one to three words.
const T_NAME := 17.0
const T_SCREEN := 20.0
const T_SPEED := 26.0

## v2 geometry (points): HIT_MIN (the smallest hit area) and BUTTON_H are declared once, above; the one main action:
const PRIMARY_H := 52.0

## The UI font (IBM Plex Sans, OFL, game/fonts/ui with its licence; it has every Polish and
## Ukrainian letter). Game-owned: addons/autopilot is left out of every export, so a UI font
## there would vanish on the phone (Astra round 2). Weights: 400 Regular, 500 Medium, 600 SemiBold.
const FONT_DIR := "res://fonts/ui/"
const FONT_FILES := {400: "IBMPlexSans-Regular.ttf", 500: "IBMPlexSans-Medium.ttf", 600: "IBMPlexSans-SemiBold.ttf"}


## The UI font at `weight` (400, 500 or 600; others take the nearest). The engine caches the load,
## so every caller shares one FontFile. The engine's own font backs it for glyphs Plex lacks (★ ☀).
static func font_for(weight := 500) -> Font:
	var best := 500
	for w: int in FONT_FILES:
		if absi(w - weight) < absi(best - weight):
			best = w
	var f := load(FONT_DIR + str(FONT_FILES[best])) as FontFile
	if f == null:
		return ThemeDB.fallback_font
	if f.fallbacks.is_empty() and ThemeDB.fallback_font != null and ThemeDB.fallback_font != f:
		f.fallbacks = [ThemeDB.fallback_font]
	return f


## The title font (Pixelify Sans, OFL, game/fonts/title with its licence; Polish and Ukrainian
## letters): capital titles and the big speed only (screens v3, 14 Dec), never a price or a sum
## (its 5 reads as S). Draw it through a Label: an imported font drawn with draw_string before a
## Label used it shows as solid blocks (check_ui_kit IMMEDIATE_FONT).
const TITLE_FONT := "res://fonts/title/PixelifySans.ttf"


static func title_font() -> Font:
	var f := load(TITLE_FONT) as FontFile
	if f == null:
		return ThemeDB.fallback_font
	if f.fallbacks.is_empty() and ThemeDB.fallback_font != null and ThemeDB.fallback_font != f:
		f.fallbacks = [ThemeDB.fallback_font]
	return f


## The ticket card (v2's signature) drawn on `ci` over `size` pixels: CARD with one clipped corner
## (CUT), a thin EDGE, and the RAIL from NEON_PINK to NEON_CYAN along the top when `rail` (story,
## offer, call and reward cards only). Call it from the card's own draw callback.
static func draw_ticket(ci: CanvasItem, size: Vector2, pt: float, rail := true, fill := CARD) -> void:
	var cut := CUT * pt
	var poly := PackedVector2Array([Vector2(cut, 0), Vector2(size.x, 0), size, Vector2(0, size.y), Vector2(0, cut)])
	ci.draw_colored_polygon(poly, fill)
	poly.append(poly[0])
	ci.draw_polyline(poly, EDGE, maxf(pt * 0.75, 1.0), true)
	if rail:
		var r := RAIL * pt
		ci.draw_polygon(PackedVector2Array([Vector2(cut, 0), Vector2(size.x - 14.0 * pt, 0),
				Vector2(size.x - 14.0 * pt, r), Vector2(cut, r)]),
				PackedColorArray([NEON_PINK, NEON_CYAN, NEON_CYAN, NEON_PINK]))


## Screens v3: small capitals with air between the letters (kickers, the radio's name, button
## words): the UI font at `weight` with `spacing_pt` points added after every glyph. One variation
## per weight and spacing, shared.
static var _caps := {}


static func caps_font(weight: int, spacing_pt: float, pt: float) -> Font:
	var key := "%d:%d" % [weight, roundi(spacing_pt * pt * 4.0)]
	if not _caps.has(key):
		var v := FontVariation.new()
		v.base_font = font_for(weight)
		v.spacing_glyph = roundi(spacing_pt * pt)
		_caps[key] = v
	return _caps[key]


## Screens v3's segmented pill (mocks 8 and 9): a dark rounded bar the options sit in.
static func pill_bar(pt: float) -> PanelContainer:
	var p := PanelContainer.new()
	var b := box(CARD_SOLID, EDGE_STRONG, pt, TOUCH * 0.5, 1.0, 0.0)
	b.content_margin_left = 3.0 * pt
	b.content_margin_right = 3.0 * pt
	b.content_margin_top = 0.0
	b.content_margin_bottom = 0.0
	p.add_theme_stylebox_override("panel", b)
	return p


## One option in a `pill`: its word in capitals (a Label child, upper-cased, so the source keeps the
## word's own case); chosen (button_pressed), a gold pill inset by a 4 pt ring of the bar's colour, so
## the touch target stays TOUCH tall. `pad_pt` is the room on each side of the word.
static func pill_button(word: String, pt: float, size_pt: float, spacing: float, pad_pt: float) -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.set_meta("pill", true)
	var r := TOUCH * 0.5
	var off := box(Color(CARD_SOLID, 0.0), Color(CARD_SOLID, 0.0), pt, r, 0.0, 0.0)
	var on := box(GOLD, CARD_SOLID, pt, r, 4.0, 0.0)
	for st in ["normal", "hover"]:
		b.add_theme_stylebox_override(st, off)
	for st in ["pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(st, on)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var l := Label.new()
	l.text = word
	l.uppercase = true
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var f := caps_font(700, spacing, pt)
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", px(size_pt, pt))
	l.add_theme_color_override("font_color", INK)
	b.add_child(l)
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var w := f.get_string_size(word.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, px(size_pt, pt)).x
	b.custom_minimum_size = Vector2(maxf(TOUCH * pt, w + pad_pt * 2.0 * pt), TOUCH * pt)
	b.toggled.connect(func(_on: bool) -> void: pill_ink(b))
	return b


## A `pill_button`'s words as shown (capitals); any other button's own text.
static func pill_text(b: Button) -> String:
	if b.has_meta("pill") and b.get_child_count() > 0:
		return (b.get_child(0) as Label).text.to_upper()
	return b.text


## A `pill_button`'s words: dark on the chosen gold, `ink` on the others.
static func pill_ink(b: Button, ink := INK) -> void:
	if b.has_meta("pill") and b.get_child_count() > 0:
		(b.get_child(0) as Label).add_theme_color_override("font_color", ON_GOLD if b.button_pressed else ink)


## Screens v3's ticket (mock 4-6, F 14 Dec): CARD_SOLID with 14 pt corners, the top-right corner cut
## off (16 pt) with a hairline across the cut, an EDGE_STRONG border and the RAIL along the top.
static func draw_ticket_v3(ci: CanvasItem, size: Vector2, pt: float, rail := true, fill := CARD_SOLID) -> void:
	var r := 14.0 * pt
	var cut := 16.0 * pt
	var poly := PackedVector2Array()
	for k in 7:  # top-left corner
		var a := PI + PI * 0.5 * k / 6.0
		poly.append(Vector2(r, r) + Vector2(cos(a), sin(a)) * r)
	poly.append(Vector2(size.x - cut, 0))
	poly.append(Vector2(size.x, cut))
	for k in 7:  # bottom-right
		var a := PI * 0.5 * k / 6.0
		poly.append(Vector2(size.x - r, size.y - r) + Vector2(cos(a), sin(a)) * r)
	for k in 7:  # bottom-left
		var a := PI * 0.5 + PI * 0.5 * k / 6.0
		poly.append(Vector2(r, size.y - r) + Vector2(cos(a), sin(a)) * r)
	ci.draw_colored_polygon(poly, fill)
	if rail:
		var h := 3.0 * pt  # the mock's 3 px rail
		var x0 := r * 0.35
		ci.draw_polygon(PackedVector2Array([Vector2(x0, 0), Vector2(size.x - cut, 0), Vector2(size.x - cut + h, h), Vector2(x0, h)]),
				PackedColorArray([NEON_PINK, NEON_CYAN, NEON_CYAN, NEON_PINK]))
	poly.append(poly[0])
	ci.draw_polyline(poly, EDGE_STRONG, maxf(pt * 0.75, 1.0), true)


## Map hub v3 (14 Dec): the side sheet's corner radius, the rail along its top.
const R_SHEET := 16.0


## The side sheet (map hub v3): a solid card with R_SHEET corners, the thin EDGE, and the RAIL from
## NEON_PINK to NEON_CYAN across its top when `rail` (a place, a quest, an offer).
static func draw_sheet(ci: CanvasItem, size: Vector2, pt: float, rail := true, fill := CARD_SOLID) -> void:
	var b := box(fill, EDGE, pt, R_SHEET)
	ci.draw_style_box(b, Rect2(Vector2.ZERO, size))
	if rail:
		var r := (RAIL + 1.0) * pt
		var x0 := R_SHEET * pt * 0.7
		ci.draw_polygon(PackedVector2Array([Vector2(x0, 0), Vector2(size.x - x0, 0), Vector2(size.x - x0, r), Vector2(x0, r)]),
				PackedColorArray([NEON_PINK, NEON_CYAN, NEON_CYAN, NEON_PINK]))


## The one text-measuring path: the size `text` takes in `font` at `size_pt` points (pt = points
## to pixels), as drawn, so a layout never measures one string or font and draws another (UI-F19).
static func measure_text(text: String, size_pt: float, pt: float, font: Font = null) -> Vector2:
	var f := font if font != null else font_for()
	return f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px(size_pt, pt))


## Button kinds.
enum Kind { SECONDARY, PRIMARY, SELECTED, DANGER }


static func px(points: float, pt: float) -> int:
	return maxi(1, roundi(points * pt))


## A rounded box: `bg` with an `edge` border `width` points wide (at least a pixel), `radius`
## points, `margin` points of content margin.
static func box(bg: Color, edge: Color, pt: float, radius := R_CARD, width := EDGE_W, margin := 4.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(roundi(radius * pt))
	s.border_color = edge
	s.set_border_width_all(maxi(1, roundi(width * pt)) if edge.a > 0.0 else 0)
	s.set_content_margin_all(margin * pt)
	s.anti_aliasing = true
	return s


## The card: every panel in the game.
static func card(pt: float, margin := PAD, radius := R_CARD) -> StyleBoxFlat:
	return box(CARD, EDGE, pt, radius, EDGE_W, margin)


## A row or tile inside a card; `chosen` gives it the SELECTED look.
static func row(pt: float, chosen := false, margin := GAP) -> StyleBoxFlat:
	if chosen:
		return box(GOLD_TINT, GOLD, pt, R_SMALL, 1.0, margin)
	return box(RAISED, Color(0, 0, 0, 0), pt, R_SMALL, 0.0, margin)


## A small pill with a coloured edge and words in the same colour (a status chip: NEW, rescue
## call, delivered).
static func chip(colour: Color, pt: float) -> StyleBoxFlat:
	var s := box(CARD, colour, pt, R_PILL, 1.0, 4.0)
	s.content_margin_left = 9.0 * pt
	s.content_margin_right = 9.0 * pt
	return s


## The HUD's round readouts (speed, the wallet, the radio).
static func pill(pt: float) -> StyleBoxFlat:
	var s := box(CARD, EDGE, pt, R_PILL, EDGE_W, 4.0)
	s.content_margin_left = 12.0 * pt
	s.content_margin_right = 12.0 * pt
	return s


## A control over the road.
static func glass(pt: float, radius := R_CARD) -> StyleBoxFlat:
	return box(GLASS, GLASS_EDGE, pt, radius, 0.75, 4.0)


## The text colour of a button of `kind`.
static func button_ink(kind: int) -> Color:
	match kind:
		Kind.PRIMARY:
			return ON_GOLD
		Kind.DANGER:
			return ALERT
	return INK


## The style boxes of a button of `kind`, by state (normal, hover, pressed, hover_pressed,
## disabled, focus). `radius` R_PILL makes a round button.
static func button_boxes(kind: int, pt: float, radius := R_CARD) -> Dictionary:
	var normal: StyleBoxFlat
	var pressed: StyleBoxFlat
	match kind:
		Kind.PRIMARY:
			normal = box(GOLD, GOLD, pt, radius, 1.0)
			pressed = box(GOLD_PRESS, GOLD_PRESS, pt, radius, 1.0)
		Kind.SELECTED:
			normal = box(GOLD_TINT, GOLD, pt, radius, 1.0)
			pressed = box(Color(GOLD, 0.32), GOLD, pt, radius, 1.0)
		Kind.DANGER:
			normal = box(RAISED, Color(ALERT, 0.6), pt, radius, 1.0)
			pressed = box(Color(ALERT, 0.22), ALERT, pt, radius, 1.0)
		_:
			normal = box(RAISED, EDGE, pt, radius, EDGE_W)
			pressed = box(GOLD_TINT, GOLD, pt, radius, 1.0)
	var hover := normal.duplicate() as StyleBoxFlat
	if kind == Kind.SECONDARY:
		hover.border_color = EDGE_STRONG
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(disabled.bg_color, disabled.bg_color.a * 0.5)
	disabled.border_color = Color(disabled.border_color, disabled.border_color.a * 0.5)
	var focus := box(Color(0, 0, 0, 0), GOLD, pt, radius, 1.5)
	focus.draw_center = false
	return {"normal": normal, "hover": hover, "pressed": pressed, "hover_pressed": pressed,
			"disabled": disabled, "focus": focus}


## Dresses a Button as a kit button of `kind`: its boxes, its word colours (capitals: the kit
## writes button words upper case) and its font size `font_pt`. `focus` false keeps the focus ring
## off (touch-only buttons).
static func style_button(b: Button, kind: int, pt: float, font_pt := T_SUB, radius := R_CARD, focus := false) -> void:
	var boxes := button_boxes(kind, pt, radius)
	for state in boxes:
		if state == "focus" and not focus:
			b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
			continue
		b.add_theme_stylebox_override(state, boxes[state])
	var ink := button_ink(kind)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, ink)
	b.add_theme_color_override("font_disabled_color", Color(ink, 0.45))
	b.add_theme_font_size_override("font_size", px(font_pt, pt))
	b.text = b.text.to_upper()


## A label's colours for the kit's text roles: "title" (gold, a card or screen title), "label"
## (gold, the small capitals over a group), "body" (ink), "sub" (sub), "faint".
static func role_colour(role: String) -> Color:
	match role:
		"title", "label":
			return GOLD
		"sub":
			return SUB
		"faint":
			return FAINT
	return INK


## The point size of a text role.
static func role_size(role: String) -> float:
	match role:
		"title":
			return T_TITLE
		"label":
			return T_LABEL
		"sub":
			return T_SUB
		"faint":
			return T_LABEL
	return T_BODY


## Dresses a Label in a text role (and upper-cases title and label words).
static func style_label(l: Label, role: String, pt: float, size_pt := -1.0) -> void:
	l.add_theme_color_override("font_color", role_colour(role))
	l.add_theme_font_size_override("font_size", px(role_size(role) if size_pt < 0.0 else size_pt, pt))
	if role == "title" or role == "label":
		l.uppercase = true


## The kit as a Godot Theme for the whole window (main.gd sets it on the root viewport): a plain
## Button is a SECONDARY kit button, a Label is ink body text, a PanelContainer or Panel is a card,
## a LineEdit, a slider and a scroll bar use the same surfaces. Scripts that override styles keep
## them; this is the default the overrides now agree with.
static func theme(pt: float) -> Theme:
	var t := Theme.new()  # no default font size: labels without a size keep the engine's
	var boxes := button_boxes(Kind.SECONDARY, pt)
	for state in boxes:
		t.set_stylebox(state, "Button", boxes[state])
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		t.set_color(c, "Button", INK)
	t.set_color("font_disabled_color", "Button", Color(INK, 0.45))
	t.set_color("font_color", "Label", INK)
	t.set_color("font_outline_color", "Label", OUTLINE)
	t.set_stylebox("panel", "PanelContainer", card(pt))
	t.set_stylebox("panel", "Panel", card(pt))
	t.set_stylebox("normal", "LineEdit", box(RAISED, EDGE, pt, R_SMALL, EDGE_W, 6.0))
	t.set_stylebox("focus", "LineEdit", box(Color(0, 0, 0, 0), GOLD, pt, R_SMALL, 1.0, 6.0))
	t.set_color("font_color", "LineEdit", INK)
	t.set_color("caret_color", "LineEdit", GOLD)
	t.set_color("selection_color", "LineEdit", GOLD_TINT)
	var track := box(DIM, Color(0, 0, 0, 0), pt, R_PILL, 0.0, 2.0)
	var grab := box(Color(1, 1, 1, 0.35), Color(0, 0, 0, 0), pt, R_PILL, 0.0, 2.0)
	var grab_on := box(GOLD, Color(0, 0, 0, 0), pt, R_PILL, 0.0, 2.0)
	for bar in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", bar, track)
		t.set_stylebox("grabber", bar, grab)
		t.set_stylebox("grabber_highlight", bar, grab_on)
		t.set_stylebox("grabber_pressed", bar, grab_on)
	t.set_stylebox("slider", "HSlider", track)
	t.set_stylebox("grabber_area", "HSlider", box(GOLD, Color(0, 0, 0, 0), pt, R_PILL, 0.0, 2.0))
	t.set_stylebox("grabber_area_highlight", "HSlider", box(GOLD, Color(0, 0, 0, 0), pt, R_PILL, 0.0, 2.0))
	t.set_stylebox("background", "ProgressBar", track)
	t.set_stylebox("fill", "ProgressBar", box(GOLD, Color(0, 0, 0, 0), pt, R_PILL, 0.0, 0.0))
	t.set_color("font_color", "ProgressBar", INK)
	return t
