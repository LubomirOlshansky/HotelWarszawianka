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
const PEDAL := Color("#140f22", 0.62)
const PEDAL_EDGE := Color(1, 1, 1, 0.78)
const PEDAL_RING := Color("#140f22", 0.55)
## A key inside a raised plate (the radio's next key, a stepper's face).
const RAISED_HI := Color(0.184, 0.145, 0.278, 1.0)
## A card's and a button's thin border; STRONG on hover and for a raised button.
const EDGE := Color(1, 1, 1, 0.16)
const EDGE_STRONG := Color(1, 1, 1, 0.30)
## The dim over the game behind a modal card (settings, the garage).
const SCRIM := Color(0.02, 0.01, 0.05, 0.55)
## A faint fill (an empty slot, a bar's track).
const DIM := Color(1, 1, 1, 0.07)

## A page of the city notebook (KOLEKCJA, F's go 2026-12-22): paper, its ruled lines, the ink on it, and
## the rubber stamps' inks (one a chapter, in turn). Only on that page.
const PAPER := Color("#f3ead2")
const PAPER_LINE := Color("#2f4a7a", 0.16)
const PAPER_INK := Color("#2a2433")
const PAPER_SUB := Color("#6a6070")
const STAMPS := [Color("#b3263e"), Color("#1f4e9c"), Color("#2d7a46"), Color("#7a3fa0"), Color("#b0561a")]

## Text.
const INK := Color("#fbf7ee")
const SUB := Color("#c9c2d8")
const FAINT := Color("#8e879e")
## The outline under text drawn straight over the city.
const OUTLINE := Color("#1d1b19")

## Action. The one gold (replaces #f0b429, #ffe27a, #f2d34a).
const GOLD := Color("#ffd23f")
## Circle Back’s overtime charge and ghost.
const OFFICE := Color("#a8f0dd")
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
## The toast's wrap width (points): hud.gd draws it, street_meet.gd fits its gap line to it.
const TOAST_W := 420.0
const T_BODY := 15.0
const T_META := 14.0
const T_SUB := 13.0
const T_LABEL := 13.0
## The smallest size there is (Apple's floor): a tile's caption where 13 would not fit (the phone's
## app names, the garage's prices, the chair race's fixed boxes) and the test cards. Everything else starts at T_LABEL.
const T_FINE := 11.0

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
## while driving) are declared once, above; T_LABEL (13) is for caps labels of one to three words.
const T_NAME := 17.0
const T_SCREEN := 20.0
const T_SPEED := 26.0
const T_WORDMARK := 36.0

## v2 geometry (points): HIT_MIN (the smallest hit area) and BUTTON_H are declared once, above; the one main action:
const PRIMARY_H := 52.0

## The UI font (IBM Plex Sans, OFL, game/fonts/ui with its licence; it has every Polish and
## Ukrainian letter). Game-owned: addons/autopilot is left out of every export, so a UI font
## there would vanish on the phone (Astra round 2). Weights: 400 Regular, 500 Medium, 600 SemiBold.
const FONT_DIR := "res://fonts/ui/"
const FONT_FILES := {400: "IBMPlexSans-Regular.ttf", 500: "IBMPlexSans-Medium.ttf", 600: "IBMPlexSans-SemiBold.ttf"}


const WORDMARK_FONT := "IBMPlexSerif-Bold.ttf"


## The UI font at `weight` (400, 500 or 600; others take the nearest). The engine caches the load,
## so every caller shares one FontFile. The engine's own font backs it for glyphs Plex lacks (★ ☀).
static func font_for(weight := 500, wordmark := false) -> Font:
	var best := 500
	for w: int in FONT_FILES:
		if absi(w - weight) < absi(best - weight):
			best = w
	var file := WORDMARK_FONT if wordmark else str(FONT_FILES[best])
	var f := load(FONT_DIR + file) as FontFile
	if f == null:
		return ThemeDB.fallback_font
	if f.fallbacks.is_empty() and ThemeDB.fallback_font != null and ThemeDB.fallback_font != f:
		f.fallbacks = [ThemeDB.fallback_font]
	return f


## Labels that draw the v2 font once in each weight, nearly clear, in the corner of `parent`: on the
## A56 an imported font drawn with draw_string showed solid blocks until a Label had used it (14 Dec).
## A script that paints Plex itself calls this first (check_ui_kit IMMEDIATE_FONT; phone check
## 22zzpadelfont1 confirms it on the phone).
static func warm_fonts(parent: Node, weights: Array, wordmark := "") -> void:
	if not wordmark.is_empty():
		_warm_font(parent, font_for(700, true), wordmark)
	for i in weights.size():
		_warm_font(parent, font_for(weights[i]), "Aa0" + String.chr(0x0105) + String.chr(0x0119), i)


static func _warm_font(parent: Node, font: Font, sample: String, place := 0) -> void:
	var l := Label.new()
	l.text = sample
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", 14)
	# The renderer skips anything fainter than 0.007; ten of these on one spot could be read, so they stand
	# in a row.
	l.modulate = Color(1, 1, 1, 0.008)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.position = Vector2(-2.0 + 52.0 * place, -2.0)
	parent.add_child(l)


## The title font (Pixelify Sans, OFL, game/fonts/title with its licence; Polish and Ukrainian
## letters): capital titles and the big speed only (screens v3, 14 Dec), never a price or a sum
## (Plex reads easier there). Its 5 is redrawn: fonts/title/FONTLOG.txt. Draw it through a
## Label: an imported font drawn with draw_string before a Label used it shows as solid blocks
## (check_ui_kit IMMEDIATE_FONT).
const TITLE_FONT := "res://fonts/title/PixelifySans.ttf"


static func title_font() -> Font:
	var f := load(TITLE_FONT) as FontFile
	if f == null:
		return ThemeDB.fallback_font
	if f.fallbacks.is_empty() and ThemeDB.fallback_font != null and ThemeDB.fallback_font != f:
		f.fallbacks = [ThemeDB.fallback_font]
	return f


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


## Round 3 Night palette and shared geometry. Legacy cards keep their original tokens.
const NIGHT_CARD := Color("#140f22", 0.94)
const SOLID := Color("#171126")
const FACE := Color("#251d38")
const FACE_HI := Color("#2f2547")
const WELL := Color("#100b1c")
const LINE := Color(1, 1, 1, 0.13)
const LINE2 := Color(1, 1, 1, 0.24)
const SECONDARY_INK := Color("#d4cbe6")
const MUTED := Color("#a198b6")
const TRACK := Color("#413854")
const LAVENDER := Color("#b698ef")
const PURPLE := Color("#b45cff")
const RAIL_STOP := 0.55
const R_TICKET := 14.0
const R_SHEET := 16.0
const INSET := 4.0
const HUD_EDGE := 10.0
const ICON := 24.0
const SMALL_ICON := 20.0
const TRACKING := 0.8
const BUTTON_TRACKING := 0.6
const RADIO_W := 156.0
const RADIO_LARGE_W := 180.0
const SPEED_UNIT_W := 36.0
const SPEED_UNIT_GAP := 5.0
const SPEED_NUMBER := [24.0, 40.0]
const WALLET_CASH := Rect2(27, 0, 43, 30)
const WALLET_STAR := Rect2(72, 7, 16, 16)
const WALLET_STARS := Rect2(91, 0, 22, 30)
const COIN_EDGE := Color("#b8901c")
const COIN := Vector2(16, 15)
const COIN_R := 6.0
const PEDAL_LABEL := 18.0
const PEDAL_BASE := 24.0
const DISABLED_ART := 0.35
const STATUS := Vector2(240, 60)
const STATUS_LARGE := Vector2(288, 72)
const STATUS_TITLE := [Rect2(8, 4, 172, 23), Rect2(8, 4, 220, 28)]
const STATUS_DISTANCE := [Rect2(8, 27, 68, 22), Rect2(8, 32, 90, 28)]
const STATUS_STATE := [Rect2(80, 28, 100, 21), Rect2(102, 34, 126, 26)]
const STATUS_TRACK := [Rect2(8, 51, 172, 3), Rect2(8, 63, 220, 3)]
const WELCOME := [Vector2(320, 116), Vector2(352, 132)]
const WELCOME_TITLE := [Rect2(12, 10, 296, 22), Rect2(12, 8, 328, 26)]
const WELCOME_LINE := [Rect2(12, 34, 296, 18), Rect2(12, 34, 328, 40)]
const BADGE_FILL := Color("#ff5a76")
const BADGE_D := 18.0
const BADGE_PAD := 6.0
const HUB_WIDTHS := [68, 100, 118]
const CLOCK_WIDTH := 112.0
const CLOCK_ART := Rect2(12, 13, 18, 18)
const CLOCK_WORDS := Rect2(34, 0, 66, 44)
const GAME_WIDTHS := {"tabs": [100, 72, 152, 86, 98, 58], "pads": [98, 90],
		"lane_assist": [60, 56], "season": [94, 90], "weather": [104, 60, 68]}
const GAME_ROW_LABEL := {"pads": 174.0, "lane_assist": 144.0, "season": 144.0, "weather": 144.0}
const GAME_TITLE := 126.0
const GAME_BODY_H := 242.0
const GAME_STEP_W := 116.0
const GAME_COL_GAP := 16.0
const SLIDER_H := 6.0
const SLIDER_THUMB := 9.0
const SLIDER_VALUE := Rect2(6, 2, 104, 19)
const SLIDER_Y := 27.0
const GAME_FOOT := 42.0
const GAME_BUILD_HIT := Rect2(0, -6, 188, 44)
const GAME_BUILD := Rect2(0, 12, 384, 22)
const GAME_RULE_Y := 7.0
const GAME_HINT_H := 20.0
const GAME_WIDE := 800.0
const GAME_SCRIM := Color("#05030d", 0.72)
## The paper bubble of people in the street (bubbles.gd, Behind and Inside): paper, ink, and the edge of a shout.
const STREET_PAPER := Color("#fff6dff5")
const STREET_PAPER_INK := Color("#241f29")
const STREET_PAPER_EDGE := Color("#c03b29")
const TITLE_TRACKING := 1.0
const TAB_TRACKING := 0.9
const GAME_STEP_LABEL := 18.0

## The mock-up paths use a common 24-unit view box. Cache one alpha mask per physical size.
const MARKS := {
	"pause": '<rect x="5.5" y="4" width="4" height="16" rx="1"/><rect x="14.5" y="4" width="4" height="16" rx="1"/>',
	"phone": '<rect x="5.5" y="2.5" width="13" height="19" rx="3" fill="none" stroke="white" stroke-width="2"/><rect x="10" y="17" width="4" height="1.8" rx=".9"/>',
	"call": '<path d="M6.6 6.4c.2 6 5 10.8 11 11" fill="none" stroke="white" stroke-width="3.2"/><rect x="3.6" y="3.4" width="6" height="5" rx="1.6" transform="rotate(-8 6.6 5.9)"/><rect x="15.2" y="14.6" width="5.4" height="6" rx="1.6" transform="rotate(8 17.9 17.6)"/>',
	"radio": '<path d="M8.5 5.2v9.6a3.3 3.3 0 1 0 2 3V9.1l7.5-1.7v5.4a3.3 3.3 0 1 0 2 3V2.6Z"/>',
	"skip": '<path d="M4 6v12l7-6v6l7-6-7-6v6zM18.5 6h2v12h-2z"/>',
	"moon": '<path d="M14 3A9 9 0 1 0 21 15A8 8 0 0 1 14 3Z"/>',
	"sun": '<circle cx="12" cy="12" r="4.5"/>',
	"snow": '<path d="M12 3v18M4.2 7.5l15.6 9M19.8 7.5l-15.6 9M9.5 4.5 12 6.5l2.5-2M9.5 19.5l2.5-2 2.5 2"/>',
	"star": '<path d="m12 1 3.2 7.1 7.8.9-5.8 5.4 1.6 7.6-6.8-4-6.8 4 1.6-7.6L1 9l7.8-.9Z"/>',
	"pin": '<path d="M8 2h8v2l-1.5 1v6l3.5 3v2h-5.2v6h-1.6v-6H6v-2l3.5-3V5L8 4Z"/>',
	"back": '<path d="M15.5 5l-7 7 7 7" stroke-linejoin="round"/>',
	"close": '<path d="M5.5 5.5l13 13M18.5 5.5l-13 13"/>',
	"plus": '<path d="M5 12h14M12 5v14"/>',
	"camera": '<path fill-rule="evenodd" d="M3 5H7L9 2H15L17 5H21Q23 5 23 7V19Q23 21 21 21H3Q1 21 1 19V7Q1 5 3 5M3 7V19H21V7Z"/><path d="M5 12Q7 6 15 9L17 7V12H12L13.6 10.5Q9 9 5 12M19 14Q17 20 9 17L7 19V14H12L10.4 15.5Q15 17 19 14"/>',
	"above": '<path fill-rule="evenodd" d="M6 5q0-4 4-4h4q4 0 4 4v14q0 4-4 4h-4q-4 0-4-4zM7 5h10l-1 4H8zm1 10h8l1 4H7z"/>',
	"behind": '<path fill-rule="evenodd" d="M2 11l3-7h14l3 7v10h-4v-2H6v2H2zM5 10h14l-2-4H7zm0 3v2h4v-2zm10 0v2h4v-2z"/>',
	"seat": '<circle cx="12" cy="12" r="9" fill="none" stroke="white" stroke-width="3"/><path d="M3 10h18v2l-7 3-1 6h-2l-1-6-7-3z"/>',
	"minus": '<path d="M5 12h14"/>',
}
static var _marks: Dictionary = {}


## Rasterise at the requested diameter, with round caps on the stroked paths.
static func mark(key: String, diameter: int) -> Texture2D:
	var id := key + str(diameter)
	if not _marks.has(id):
		var art: String = MARKS[key]
		if key == "sun":
			for i in 8:
				art += '<rect x="11" y="1.3" width="2" height="3.7" rx="1" transform="rotate(%d 12 12)"/>' % (i * 45)
		var style := 'fill="white"'
		if key in ["plus", "minus", "close", "back", "snow"]:
			style = 'fill="none" stroke="white" stroke-width="2" stroke-linecap="round"'
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" %s>%s</svg>' % [style, art]
		var img := Image.new()
		img.load_svg_from_string(svg, diameter / ICON)
		_marks[id] = ImageTexture.create_from_image(img)
	return _marks[id]


## A zero-padding hit with independent art. A negative expand margin keeps the painted face inset.
static func face(b: Button, pt: float, fill := NIGHT_CARD, edge := LINE2, radius := TOUCH * 0.5, inset := 0.0) -> void:
	clicks(b)
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		var focus := state == "focus"
		var rim := GOLD if focus or state in ["pressed", "hover_pressed"] else edge
		var style := box(Color.TRANSPARENT if focus else fill, rim, pt, radius, 1.0, 0.0)
		style.set_expand_margin_all(-inset * pt)
		b.add_theme_stylebox_override(state, style)


## What a kit button's press sounds like: sfx.gd puts its `tap` here (`setup_buses`), so the title, which is on
## screen before the sounds are loaded, doesn't load them for a tick.
static var press_sound := Callable()


## `b` ticks when it is pressed, once however often it is dressed. A button whose press
## must stay silent (Promo Mode, where the player films) carries the meta "silent".
static func clicks(b: Button) -> void:
	if not b.has_meta("clicks"):
		b.set_meta("clicks", true)
		b.pressed.connect(func() -> void:
			if press_sound.is_valid() and not b.has_meta("silent"):
				press_sound.call())


## `l` keeps to one line: a text too long for its width gets smaller, from its own size to `least`, before
## it ends in "…". The label keeps the height of its full size, so nothing under it moves.
static func shrinks(l: Label, least: float, pt: float) -> void:
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var fit := func() -> void:
		var font := l.get_theme_font("font")
		var full: int = l.get_meta("full_size")
		var low := mini(px(least, pt), full)
		var size := full
		while size > low and l.size.x > 0.0 and \
				font.get_string_size(l.tr(l.text), HORIZONTAL_ALIGNMENT_LEFT, -1.0, size).x > l.size.x:
			size -= 1
		l.set_meta("fitted_size", size)
		if l.get_theme_font_size("font_size") != size:
			l.set_meta("fitting", true)
			l.add_theme_font_size_override("font_size", size)
			l.remove_meta("fitting")
	var sizes := func() -> void:  # again when Settings changes the text size
		if l.has_meta("fitting"):
			return
		if l.get_theme_font_size("font_size") != l.get_meta("fitted_size", -1):
			l.set_meta("full_size", l.get_theme_font_size("font_size"))
		l.custom_minimum_size.y = ceilf(l.get_theme_font("font").get_height(l.get_meta("full_size")))
		fit.call()
	l.set_meta("fit", fit)  # for a caller that needs the size before the next frame
	sizes.call()
	l.theme_changed.connect(sizes)
	l.draw.connect(fit)  # drawn again after a new text or a new width


## All states share one physical diameter and the same centred art rectangle.
static func icon_button(key: String, pt: float, art := ICON, inset := 0.0) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2.ONE * px(TOUCH, pt)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	face(b, pt, NIGHT_CARD if inset == 0.0 else FACE, LINE2, TOUCH * 0.5 - inset, inset)
	var image := TextureRect.new()
	image.name = "art"
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var painted := key in ["heli", "car"]
	image.texture = load("res://art/ui/%s.png" % key) if painted else mark(key, px(art, pt))
	image.modulate = Color.WHITE if painted else INK
	b.add_child(image)
	image.set_anchors_preset(Control.PRESET_CENTER)
	image.size = Vector2.ONE * px(art, pt)
	image.position = (b.size - image.size) * 0.5
	return b


## Match the line box without shrinking glyphs. Godot includes font leading in the Label minimum.
static func leading(l: Label, points: float, pt: float, height: float, weight: int) -> void:
	var f := font_for(weight)
	var fs := px(points, pt)
	var extra := roundi(height * pt - f.get_height(fs))
	if extra < 0:
		var v := FontVariation.new()
		v.base_font = f
		v.spacing_top = floori(extra * 0.5)
		v.spacing_bottom = extra - v.spacing_top
		f = v
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", fs)


## Fixed line box. Clip overflowing words without allowing a font minimum to move the hit area.
static func line(parent: Control, rect: Rect2, pt: float, points: float, weight := 600, ink := INK,
		align := HORIZONTAL_ALIGNMENT_CENTER, tracking := 0.0) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.clip_text = true
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.horizontal_alignment = align
	leading(l, points, pt, rect.size.y, weight)
	if tracking > 0.0:
		l.add_theme_font_override("font", caps_font(weight, tracking, pt))
	l.add_theme_color_override("font_color", ink)
	parent.add_child(l)
	l.position = (rect.position * pt).round()
	l.size = (rect.end * pt).round() - l.position
	return l


## Screens v3's segmented pill (mocks 8 and 9): a dark rounded bar the options sit in.
static func pill_bar(pt: float, fill := NIGHT_CARD) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(fill, LINE2, pt, TOUCH * 0.5, 1.0, 0.0))
	return p


## One option in a `pill`: its word in capitals (a Label child, upper-cased, so the source keeps the
## word's own case); chosen (button_pressed), a gold pill inset by a 4 pt ring of the bar's colour, so
## the touch target stays TOUCH tall. `pad_pt` is the room on each side of the word.
static func pill_button(word: String, pt: float, size_pt: float, spacing: float, pad_pt: float) -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.set_meta("pill", true)
	clicks(b)
	var off := StyleBoxEmpty.new()
	var on := box(GOLD, Color.TRANSPARENT, pt, TOUCH * 0.5 - INSET, 0.0, 0.0)
	on.set_expand_margin_all(-INSET * pt)
	for st in ["normal", "hover", "focus"]:
		b.add_theme_stylebox_override(st, off)
	for st in ["pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(st, on)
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


## Other words on a `pill_button` (its label carries them; the button's own text stays empty).
static func pill_say(b: Button, word: String) -> void:
	if b.has_meta("pill") and b.get_child_count() > 0:
		(b.get_child(0) as Label).text = word
	else:
		b.text = word


## A `pill_button`'s words: dark on the chosen gold, `ink` on the others.
static func pill_ink(b: Button, ink := SECONDARY_INK) -> void:
	if b.has_meta("pill") and b.get_child_count() > 0:
		(b.get_child(0) as Label).add_theme_color_override("font_color", ON_GOLD if b.button_pressed else ink)


## Rail inside the straight part of the perimeter. The two quads share the purple stop.
static func rail_rect(size: Vector2, pt: float, radius: float) -> Rect2:
	return Rect2(radius * pt, pt, size.x - (radius + R_SHEET) * pt, RAIL * pt)


static func draw_rail(ci: CanvasItem, rect: Rect2) -> void:
	var r := rect.size.y * 0.5
	if rect.size.x <= 2.0 * r:
		return
	var mid := rect.get_center().y
	var split := rect.position.x + rect.size.x * RAIL_STOP
	var xs := [rect.position.x + r, split, rect.end.x - r]
	var colours := [NEON_PINK, PURPLE, NEON_CYAN]
	for i in 2:
		var a := Vector2(xs[i], rect.position.y)
		var b := Vector2(xs[i + 1], rect.end.y)
		ci.draw_polygon(PackedVector2Array([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)]),
				PackedColorArray([colours[i], colours[i + 1], colours[i + 1], colours[i]]))
		ci.draw_circle(Vector2(xs[i * 2], mid), r, colours[i * 2], true, -1, true)


## Inset the stroke centre by half a point, including the normal of the diagonal.
static func _perimeter(size: Vector2, pt: float, ticket: bool, inset: float) -> PackedVector2Array:
	var r := (R_TICKET if ticket else R_SHEET) * pt
	var poly := PackedVector2Array()
	for i in 4:
		if i == 1 and ticket:
			var cut := R_SHEET * pt + (sqrt(2.0) - 1.0) * inset
			poly.append(Vector2(size.x - cut, inset))
			poly.append(Vector2(size.x - inset, cut))
			continue
		var c := Vector2(size.x - r if i in [1, 2] else r, size.y - r if i >= 2 else r)
		for k in 17:
			poly.append(c + Vector2.from_angle(PI + PI * 0.5 * (i + k / 16.0)) * (r - inset))
	return poly


## Shared v3 paint order. The inset rail lies entirely inside either contour.
static func _surface(ci: CanvasItem, size: Vector2, pt: float, ticket: bool, rail: bool, fill: Color) -> void:
	if minf(size.x, size.y) < R_SHEET * 2.0 * pt:
		return
	ci.draw_colored_polygon(_perimeter(size, pt, ticket, 0.0), fill)
	if rail:
		draw_rail(ci, rail_rect(size, pt, R_TICKET if ticket else R_SHEET))
	var outline := _perimeter(size, pt, ticket, pt * 0.5)
	outline.append(outline[0])
	ci.draw_polyline(outline, LINE2, pt, true)


static func draw_ticket_v3(ci: CanvasItem, size: Vector2, pt: float, rail := true, fill := SOLID) -> void:
	_surface(ci, size, pt, true, rail, fill)


static func draw_sheet(ci: CanvasItem, size: Vector2, pt: float, rail := true, fill := SOLID) -> void:
	_surface(ci, size, pt, false, rail, fill)


## The one text-measuring path: the size `text` takes in `font` at `size_pt` points (pt = points
## to pixels), as drawn, so a layout never measures one string or font and draws another (UI-F19).
static func measure_text(text: String, size_pt: float, pt: float, font: Font = null) -> Vector2:
	var f := font if font != null else font_for()
	return f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px(size_pt, pt))


## Lays `top` and every container under it out NOW, parents first, so a wrapped Label has its real
## width before anyone reads a minimum height. Godot sorts containers on a deferred call: measured
## right after building, a wrapped line reports the height of a narrower box (the phone's story SMS
## read 3 lines where 2 fit, and the one-page fit gave way with 100+ px still free; F 18 Dec).
## A Label reshapes its lines only when asked, so its new height is pushed up the tree here too.
## Call it once after building and sizing `top`, before a layout decision that reads minimum sizes.
static func layout_now(top: Control) -> void:
	if top is Container:
		top.notification(Container.NOTIFICATION_SORT_CHILDREN)
	elif top is Label:
		top.update_minimum_size()
	for c in top.get_children():
		if c is Control:
			layout_now(c)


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
	clicks(b)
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
