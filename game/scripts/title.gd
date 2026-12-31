extends CanvasLayer
## The title screen on a normal launch: the reel logo (LOGO, "Around" in neon script over a chrome
## WARSAW, the one on the Reels; F 2026-12-13) and the tagline under it, over a striped setting sun, the Warsaw skyline (the Palace of Culture against the
## sun), a neon perspective grid, and a palm in silhouette (the artificial palm on
## Rondo de Gaulle'a). The city builds behind it; once it is ready, a tap or any
## key fades the title out ("TAP TO DRIVE / DOTKNIJ, BY JECHAĆ").
##
## Save and resume (2026-10-31): with a save worth resuming (wallet.gd `has_progress`, main.gd sets
## `can_resume`) the prompt reads "KONTYNUUJ / continue" (a tap anywhere, Enter or Space: the car
## is where the last session left it) and a "NOWA GRA / new game" button sits in the bottom-right
## corner (or the N key). It asks first, "ZACZĄĆ OD NOWA?", with TAK / NIE (Y or T, N or Esc), since
## a new game wipes the progress (wallet.gd keeps one copy, save.prev.cfg); TAK emits `new_game`.

## Process ticks, recorded here even when auto-go dismisses the title in the same call.
signal prompt_ready(ms: int, cap_hit: bool)
signal dismissed
var dismissed_ms := -1
## Save and resume: "NOWA GRA" confirmed (main.gd wipes the save and starts the city again).
signal new_game

## The game's name as the title shows it (the rename to Around Warsaw, 2026-10-30; it was
## "NOCNA WARSZAWA"). The one place to change it.
const UiKit := preload("res://scripts/ui_kit.gd")  # the one look (docs/design/ui-kit.md)
const Lang := preload("res://scripts/lang.gd")
const SIDE_MARGIN := 16.0
const LaunchMark := preload("res://scripts/launch_mark.gd")
## The sound engine, loaded when the title goes and not preloaded: this script is one of the few
## the boot scene waits for before the first frame (check_boot's BOOT_SCRIPTS), and sfx.gd there
## put 23 ms more in front of the title (debug engine, 2026-11-12). The title can only go once
## the game is ready, and by then main.gd has loaded the same script, so this costs nothing.
const SFX := "res://scripts/sfx.gd"
const WORDMARK := "AROUND WARSAW"
## The tagline under the wordmark, Polish above English (the rename, 2026-10-30). "Jeźdź" is
## the standard imperative of "jeździć" (the spoken "jeździj" is the common slip).
const TAGLINE_PL := "Jeźdź, lataj i odkrywaj prawdziwą Warszawę"
const TAGLINE_EN := "Drive, fly and discover the real Warsaw"

## First hour step 6 (docs/design/onboarding-hints.md): the loading tips, one line under the prompt,
## a new one every TIP_EVERY s while the city builds; the last stays under TAP TO DRIVE. They say
## what the game holds, not how to steer (the hints in play teach that). From game/data/tips.json,
## read here with FileAccess (no script preloaded: the boot scene waits for this one); main.gd
## hands `set_done` the tags this save has done, and those tips go last.
const TIPS_FILE := "res://data/tips.json"
const TIP_EVERY := 5.0
## The tip's fade in and out (s).
## The night ink of the poster: the neon words' rim, the haze under the tip, the ready ticket's glass.
const NIGHT := Color("#14053a")
const TIP_FADE_IN := 0.45
const TIP_FADE_OUT := 0.3
## The reel logo (tools/reel/render.mjs, the stacked wordmark), a texture: no script for the boot scene.
const LOGO := "res://art/ui/logo_stacked.png"
## The loading pictures (F 2026-12-31, "show the player what awaits them"): a tip with "img" in
## tips.json puts that picture of the game behind the title, its words the caption; a tip without one
## keeps the last picture. Pictures load on a thread, one at a time, and at most two are held (the
## one shown and the one fading out), so the launch neither waits for them nor keeps them.
const PICTURES := "res://art/loading/%s.webp"
const PICTURE_FADE := 0.6
## The share the picture grows over one tip's time: a slow push in, so a still picture is not dead.
const PICTURE_ZOOM := 0.035

## Design system v2 (F 2026-12-13: "make it like the screens in great games, more hints"): the tip
## is a ticket card with the topic's picture (tips.json `icon`, `kind`), a tap on it shows the next;
## the load is one bar at the bottom that turns into the gold KONTYNUUJ / DOTKNIJ, BY JECHAĆ; a tap
## while it loads is kept (`queued`) and the game goes by itself once the city is in (a second tap
## on the bar takes it back). Sizes in points (`_pt`, a point = the screen's height / 390).
var _pt := 1.0
var _card: Control
var _tip_kind: Label
var _go: Control
var _aside: Label
## A tap during the load: go as soon as the city is ready.
var queued := false
## The word over every tip card (tips.json `kicker`, [pl, en]).
var _kicker: Array = ["", ""]
## The bar's words (tips.json "bar": loading, a tap kept while loading, ready), [pl, en] each.
var _bar_words: Dictionary = {}
## The bar is the gold button now (ready, or the question's answer to come).
var _gold := false
var _logo: TextureRect
## The loading pictures: the holder over the drawn sunset, the shade that keeps the words readable,
## the picture's name up now and the one being read.
var _pictures: Control
var _shade: Control
var picture := ""
var _coming := ""
var _picture_t := 0.0

## The player picked a language here (POLSKI / ENGLISH, top right): main.gd keeps it (settings.gd `lang`).
signal language_chosen(code: String)

var ready_to_drive := false
## Desktop: --no-touch (trailer loop, 2026-10-29): no "tap to drive" prompt once the city is
## built (a key still starts the game).
var touch_off := false
var _root: Control
var _backdrop: ColorRect
var _palm: Control
## The tagline's two lines (the rename, 2026-10-30): Polish, and English under it.
var _tag_pl: Label
var _tag_en: Label
var _prompt: Label
var _prompt_pl: Label
## Save and resume: a save to continue (set before set_ready), the "NOWA GRA" button, the
## confirmation's TAK and NIE buttons, the save's line under the prompt ("1 240 zł · respekt 87"),
## and the screen: CHOICE (continue or new game) or CONFIRM (TAK / NIE).
var can_resume := false
var resume_line := ""
var _new_game_failed := false
## Save and resume: after "NOWA GRA" the city starts again with the title up; it goes by itself
## once the start is in (no second tap).
var auto_go := false
## The boot scene (boot.gd): the game could not be loaded; this line stands in the prompt's place.
var problem := ""
enum {CHOICE, CONFIRM}
var screen := CHOICE
var _new_btn: Label
## The language buttons, top right: one language is shown at a time (lang.gd).
var _lang_btns: Array[Label] = []
## Pixels a point for the buttons (set in `_layout`).
var _kpt := 1.0
var _yes_btn: Label
var _no_btn: Label
var _line: Label
var _gone := false
var _t := 0.0
## The loading bar (F, 2026-11-05: the start screen looked frozen, then the city popped in): a
## thin neon bar over the prompt while the city loads, its share in the prompt beside what
## is loading (`stage_text`). main.gd sets `progress` (0..1) as the load goes (threaded loads, the build's
## steps, the start's sectors); the bar eases towards it and never goes back; set_ready fills it
## and fades it out.
##
## Build 20 T5 (F 2026-12-08, B20-2: "it doesn't show real progress, it jumps and stalls"): the bar's
## shares were fixed guesses (scripts 4 %, files 12 %, the build to 60 %, the start's sectors the
## last 40 %), so a phone whose sectors came in at once sat at 60-65 % for the long first frame and
## snapped to 100 %, and one whose scripts took 5 s sat at 0-3 %. Now the load is a row of PHASES
## (`phase`, from boot.gd and main.gd), each one's share of the bar is its share of the time the
## last launch took (`user://load_bar.cfg`, BAR_DEFAULT_MS before the first), and inside a phase
## the bar moves with the clock towards the phase's end at the speed the last launch went
## (`_timed`), slowing near the end instead of stopping. A report (`within`) can only push it
## further. set_ready keeps this launch's times, half and half with the kept ones, in the settings
## (settings.gd `load_bar`: per device, like the quality).
var progress := 0.0
var _shown := 0.0
## The load's phases in order: the scripts (boot.gd), the big map files, the build's eight steps
## (main.gd `_load_mark`), the start's sectors and the first frame of the city.
const PHASES: PackedStringArray = ["scripts", "files", "build1", "build2", "build3", "build4", "build5",
		"build6", "build7", "build8", "sectors"]
## The first launch's guess (ms), from the iPhone 11's fresh install (perf thread 2026-12-07) with the
## build split as its eight steps went there.
const BAR_DEFAULT_MS := {"scripts": 3200, "files": 5000, "build1": 1700, "build2": 2700, "build3": 4500,
		"build4": 2200, "build5": 200, "build6": 3000, "build7": 2300, "build8": 200, "sectors": 3000}
## The settings the times are kept in (settings.gd, untyped: `load_bar`, `save`); null keeps nothing
## (a check). A --nosave run's settings don't write.
var plan_settings: Object = null
## The phase now, its share of the bar (from, to), the time it is expected to take and its start.
var phase_name := ""
var _plan: Dictionary = {}
var _ph_from := 0.0
var _ph_to := 0.0
var _ph_ms := 1.0
var _ph_t0 := 0
## This launch's phase times (ms).
var took: Dictionary = {}
## The bar under everything (the `_go` plate, named "loading_bar").
var _bar_plate: Control
## The loading tips (tips.json `tips`), in the order they show; the one up now, and for how long.
var tips: Array = []
var _tip: Label
var _tip_i := 0
var _tip_t := 0.0
var _tip_w := 0.0
## Safe area in pixels: left, top, right, bottom.
var _safe := Rect2()


## The words come before the tree: boot.gd starts the first phase on a title that isn't in it yet, and
## `phase` puts the first start's own tip in front.
func _init() -> void:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(TIPS_FILE))
	if d is Dictionary:
		tips = (d as Dictionary).get("tips", [])
		_kicker = (d as Dictionary).get("kicker", ["", ""])
		_bar_words = (d as Dictionary).get("bar", {})


func _ready() -> void:
	layer = 20
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_backdrop = ColorRect.new()
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/title.gdshader")
	_backdrop.material = mat
	_root.add_child(_backdrop)

	_palm = Control.new()
	_palm.set_anchors_preset(Control.PRESET_FULL_RECT)
	_palm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_palm.draw.connect(_draw_palm)
	_root.add_child(_palm)

	_pictures = Control.new()
	_pictures.name = "pictures"
	_pictures.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pictures.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pictures.clip_contents = true
	_root.add_child(_pictures)
	_shade = Control.new()
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.visible = false
	_shade.draw.connect(_draw_shade)
	_root.add_child(_shade)

	_logo = TextureRect.new()
	_logo.name = "logo"
	_logo.texture = load(LOGO) as Texture2D
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_logo)

	var ui := UiKit.font_for(500)
	var ui_bold := UiKit.font_for(600)
	_tag_pl = _make_label(ui)
	_tag_en = _make_label(ui)
	_go = Control.new()
	_go.name = "loading_bar"
	_go.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_go.draw.connect(_draw_go)
	_root.add_child(_go)
	_bar_plate = _go
	_prompt = _make_label(ui_bold)
	_prompt_pl = _make_label(ui)
	_line = _make_label(ui)
	_aside = _make_label(ui)
	_aside.name = "aside"
	_card = Control.new()
	_card.name = "tip_card"
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.draw.connect(_draw_card)
	_root.add_child(_card)
	_tip_kind = _make_label(ui_bold)
	_tip = _make_label(ui)
	_tip.name = "tip"
	_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for l: Label in [_tip_kind, _tip]:
		_root.remove_child(l)
		_card.add_child(l)
	_new_btn = _make_button()
	_yes_btn = _make_button()
	_no_btn = _make_button()
	for code in Lang.CODES:
		var lb := _make_button()
		lb.visible = true
		lb.name = "lang_%s" % code
		_lang_btns.append(lb)
	get_viewport().size_changed.connect(_layout)
	_layout()


func _make_label(font: Font) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", font)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(l)
	return l


## Save and resume: a label dressed as a kit button (docs/design/ui-kit.md: the title's buttons
## are the game's buttons); its kind is set in `_dress`. Hidden until used.
func _make_button() -> Label:
	var l := _make_label(UiKit.font_for(600))
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.visible = false
	return l


## A title button wears the kit's `kind` at `k` pixels a point.
func _dress(b: Label, kind: int, k: float) -> void:
	b.add_theme_stylebox_override("normal", UiKit.button_boxes(kind, k)["normal"])
	b.add_theme_color_override("font_color", UiKit.button_ink(kind))
	b.add_theme_constant_override("outline_size", 0)


## Everything is placed from the screen size, inside the safe area (notch, home bar), in points
## (`_pt`): the logo and tagline on top, the language buttons top right, the tip card over the bar,
## the bar (later KONTYNUUJ) bottom centre and NOWA GRA beside it. Every button is 44 pt or more.
func _layout() -> void:
	var size := get_viewport().get_visible_rect().size
	(_backdrop.material as ShaderMaterial).set_shader_parameter("aspect", size.x / maxf(size.y, 1.0))
	var h := size.y
	var pt := maxf(h / 390.0, 0.5)
	_pt = pt
	_kpt = pt
	# The least side margin is screen_points.gd MENU_MARGIN, kept by hand: loading that script here
	# would hold up the first frame (check_boot checks the two stay equal).
	_safe = Rect2(Vector2.ZERO, size)
	if OS.has_feature("mobile"):
		var screen := DisplayServer.screen_get_size()
		var area := DisplayServer.get_display_safe_area()
		var k := size.x / float(maxi(screen.x, 1))
		_safe = Rect2(Vector2(area.position) * k, Vector2(area.size) * k)
	var left := maxf(_safe.position.x, SIDE_MARGIN * pt)
	_safe = Rect2(left, _safe.position.y, minf(_safe.end.x, size.x - SIDE_MARGIN * pt) - left, _safe.size.y)

	# The bar and NOWA GRA beside it: the bar 470 pt, narrower when NOWA GRA would not fit at its side.
	var bh := UiKit.PRIMARY_H * pt
	var nw := 136.0 * pt
	var gap := 12.0 * pt
	var go_w := minf(470.0 * pt, _safe.size.x - 2.0 * (nw + gap))
	_go.size = Vector2(go_w, bh)
	_go.position = Vector2(size.x * 0.5 - go_w * 0.5, _safe.end.y - bh - 10.0 * pt)
	_new_btn.size = Vector2(nw, UiKit.BUTTON_H * pt)
	_new_btn.position = Vector2(_safe.end.x - nw, _go.position.y + (bh - _new_btn.size.y) * 0.5)
	for l: Label in [_prompt, _line, _aside]:
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_glow(l, UiKit.NEON_PINK, pt, 0.0)  # no box behind them now: the dark rim keeps them readable
	_prompt.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_NAME, pt))
	_line.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_META, pt))
	_aside.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_META, pt))
	_prompt_pl.size = Vector2.ZERO
	_set_bar()

	# The tip over the bar (F 13 Dec: no box, no picture): the topic in small neon caps, the tip in
	# two lines at most, white with a dark rim and a pink glow, on a soft dark haze for contrast.
	var ch := 66.0 * pt
	_card.size = Vector2(go_w, ch)
	_card.position = Vector2(_go.position.x, _go.position.y - 10.0 * pt - ch)
	_card.set_meta("y0", _card.position.y)
	_tip_w = go_w - 24.0 * pt
	var ks := UiKit.px(12.0, pt)
	_tip_kind.add_theme_font_size_override("font_size", ks)
	_tip_kind.add_theme_color_override("font_color", UiKit.NEON_CYAN)
	_glow(_tip_kind, UiKit.NEON_CYAN, pt, 0.28)
	_tip_kind.position = Vector2(12.0 * pt, 2.0 * pt)
	_tip_kind.size = Vector2(_tip_w, 16.0 * pt)
	_tip.add_theme_color_override("font_color", UiKit.INK)
	_glow(_tip, UiKit.NEON_PINK, pt, 0.6)
	_tip.position = Vector2(12.0 * pt, 20.0 * pt)
	_tip.size = Vector2(_tip_w, ch - 20.0 * pt)
	_tip.set_meta("ps", UiKit.px(16.0, pt))

	# The question's TAK / NIE over the bar (in the card's place, the card hides while it is asked).
	var bs := UiKit.px(UiKit.T_BODY, pt)
	for b: Label in [_new_btn, _yes_btn, _no_btn]:
		b.add_theme_font_size_override("font_size", bs)
	_dress(_new_btn, UiKit.Kind.SECONDARY, pt)
	_dress(_yes_btn, UiKit.Kind.DANGER, pt)  # it wipes the save
	_dress(_no_btn, UiKit.Kind.SECONDARY, pt)
	var bw := minf(220.0 * pt, go_w * 0.6)
	_yes_btn.size = Vector2(bw, UiKit.BUTTON_H * pt)
	_no_btn.size = Vector2(go_w - bw - gap, UiKit.BUTTON_H * pt)
	_yes_btn.position = Vector2(_go.position.x, _card.position.y + ch - _yes_btn.size.y)
	_no_btn.position = Vector2(_go.position.x + bw + gap, _yes_btn.position.y)
	# The question's words over TAK / NIE.
	_line.set_meta("ask_y", _yes_btn.position.y - 8.0 * pt)
	_set_prompt()
	# Use the fitted language widths, including any minimum from the font and style.
	var header_gap := UiKit.GAP * pt
	var lang_x := _safe.end.x
	var lang_y := _safe.position.y + 10.0 * pt
	var lang_bottom := lang_y
	for k in range(_lang_btns.size() - 1, -1, -1):
		var lb := _lang_btns[k]
		lb.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_META, pt))
		lb.size = Vector2(104.0 * pt, UiKit.HIT_MIN * pt)
		lang_x -= lb.size.x
		lb.position = Vector2(lang_x, lang_y)
		lang_bottom = maxf(lang_bottom, lb.position.y + lb.size.y)
		if k > 0:
			lang_x -= header_gap

	# Keep the centred logo at its iPhone size and drop it below the header when space is tight.
	var lw := minf(262.0 * pt, minf(_safe.size.x * 0.5, h * 0.3 * 2.285))
	_logo.size = Vector2(lw, lw / 2.285)
	_logo.position = Vector2(size.x * 0.5 - lw * 0.5, _safe.position.y + 6.0 * pt)
	if picture != "":
		# Over a picture the logo is small and in the corner: the middle is the picture's.
		lw = minf(150.0 * pt, lang_x - _safe.position.x - header_gap)
		_logo.size = Vector2(lw, lw / 2.285)
		_logo.position = Vector2(_safe.position.x, _safe.position.y + 6.0 * pt)
	elif _logo.position.x + lw + header_gap > lang_x:
		_logo.position.y = lang_bottom + header_gap
	_tag_pl.visible = picture == ""
	var ts := UiKit.px(UiKit.T_META, pt)
	_tag_pl.add_theme_font_size_override("font_size", ts)
	_tag_pl.add_theme_color_override("font_color", Color("#7ff6ff"))
	_tag_pl.add_theme_color_override("font_outline_color", NIGHT)
	_tag_pl.add_theme_constant_override("outline_size", maxi(3, int(ts * 0.28)))
	_tag_pl.position = Vector2(_safe.position.x, _logo.position.y + _logo.size.y + 2.0 * pt)
	_tag_pl.size = Vector2(_safe.size.x, ts * 1.4)
	_tag_en.text = ""  # one language (lang.gd)
	_tag_en.size = Vector2.ZERO
	_shade.queue_redraw()
	_palm.queue_redraw()


## Over a picture: night shade under the logo and buttons and, deeper, under the caption and bar.
func _draw_shade() -> void:
	var s := _shade.size
	for band: Array in [[0.0, s.y * 0.26, 0.6, 0.0], [s.y * 0.55, s.y, 0.0, 0.85]]:
		var top := Color(NIGHT, float(band[2]))
		var bottom := Color(NIGHT, float(band[3]))
		_shade.draw_polygon(PackedVector2Array([Vector2(0, float(band[0])), Vector2(s.x, float(band[0])),
				Vector2(s.x, float(band[1])), Vector2(0, float(band[1]))]), PackedColorArray([top, top, bottom, bottom]))


## Asks for the current tip's picture, if it has one that is not up. One read at a time: a picture
## asked for while another is read is asked again when that one is in (`_picture_frame`).
func _want_picture() -> void:
	if _pictures == null or _coming != "" or tips.is_empty():
		return
	var name := str((tips[_tip_i % tips.size()] as Dictionary).get("img", ""))
	if name == "" or name == picture or not ResourceLoader.exists(PICTURES % name):
		return
	if ResourceLoader.load_threaded_request(PICTURES % name, "Texture2D") == OK:
		_coming = name


## The picture read on its thread comes up over the one before, which goes once it is covered.
func _picture_frame(dt: float) -> void:
	if _coming != "" and ResourceLoader.load_threaded_get_status(PICTURES % _coming) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		var texture := ResourceLoader.load_threaded_get(PICTURES % _coming) as Texture2D
		var name := _coming
		_coming = ""
		if texture != null:
			while _pictures.get_child_count() > 1:
				var old := _pictures.get_child(0)
				_pictures.remove_child(old)
				old.queue_free()
			var shot := TextureRect.new()
			shot.texture = texture
			shot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			shot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			shot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			shot.modulate.a = 0.0
			_pictures.add_child(shot)
			var first := picture == ""
			picture = name
			_picture_t = 0.0
			if first:
				_shade.visible = true
				_layout()
		_want_picture()  # the tip may have moved on while this one was read
	var count := _pictures.get_child_count()
	if count == 0:
		return
	_picture_t += dt
	var size := get_viewport().get_visible_rect().size
	var front := _pictures.get_child(count - 1) as TextureRect
	front.modulate.a = minf(front.modulate.a + dt / PICTURE_FADE, 1.0)
	front.size = size
	front.pivot_offset = size * 0.5
	front.scale = Vector2.ONE * (1.0 + PICTURE_ZOOM * minf(_picture_t / TIP_EVERY, 1.0))
	if front.modulate.a >= 1.0:
		# Covered: the one before goes, and the drawn sunset under them stops being drawn.
		if count > 1:
			var under := _pictures.get_child(0)
			_pictures.remove_child(under)
			under.queue_free()
		_backdrop.visible = false
		_palm.visible = false


## A title freed while a picture is still being read takes it, so no load is left behind.
func _exit_tree() -> void:
	if _coming != "":
		ResourceLoader.load_threaded_get(PICTURES % _coming)
		_coming = ""


## Neon text (F 13 Dec "the tips should glow"): a thin dark rim keeps the words readable on the
## sky, the shadow without offset is the glow around it in `glow`'s colour.
func _glow(l: Label, glow: Color, pt: float, alpha: float) -> void:
	l.add_theme_color_override("font_outline_color", NIGHT)
	l.add_theme_constant_override("outline_size", maxi(2, int(3.0 * pt)))
	l.add_theme_color_override("font_shadow_color", Color(glow, alpha))
	l.add_theme_constant_override("shadow_outline_size", maxi(4, int(11.0 * pt)))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 0)


## Under the tip: a soft dark haze, densest in the middle and gone at the edges (no box).
func _draw_card() -> void:
	var r := Rect2(Vector2.ZERO, _card.size).grow_individual(0.0, 4.0 * _pt, 0.0, 4.0 * _pt)
	var dark := Color(NIGHT, 0.5)
	var clear := Color(dark, 0.0)
	var xs := [r.position.x, r.position.x + r.size.x * 0.22, r.position.x + r.size.x * 0.78, r.end.x]
	var cs := [clear, dark, dark, clear]
	for i in 3:
		_card.draw_polygon(PackedVector2Array([Vector2(xs[i], r.position.y), Vector2(xs[i + 1], r.position.y),
				Vector2(xs[i + 1], r.end.y), Vector2(xs[i], r.end.y)]), PackedColorArray([cs[i], cs[i + 1], cs[i + 1], cs[i]]))


## The bar (F 13 Dec: no yellow block). Loading: a thin neon line under the words, pink to cyan,
## with a glow and a bright head. Ready: an outlined neon ticket (dark glass, pink to cyan rim whose
## glow breathes slowly), the words in white.
func _draw_go() -> void:
	var r := Rect2(Vector2.ZERO, _go.size)
	if _gold:
		var cut := 12.0 * _pt
		var poly := PackedVector2Array([Vector2(cut, 0), Vector2(r.size.x, 0), r.size, Vector2(0, r.size.y), Vector2(0, cut), Vector2(cut, 0)])
		_go.draw_colored_polygon(poly.slice(0, 5), Color(NIGHT, 0.62))
		var cols := PackedColorArray()
		for v in poly:
			cols.append(UiKit.NEON_PINK.lerp(UiKit.NEON_CYAN, v.x / maxf(r.size.x, 1.0)))
		var breath := 0.5 + 0.5 * sin(_t * TAU / 2.6)
		for pass_w: Array in [[9.0, 0.10 + 0.08 * breath], [5.0, 0.22 + 0.12 * breath]]:
			var faint := PackedColorArray()
			for c in cols:
				faint.append(Color(c, float(pass_w[1])))
			_go.draw_polyline_colors(poly, faint, float(pass_w[0]) * _pt, true)
		_go.draw_polyline_colors(poly, cols, maxf(2.0 * _pt, 1.0), true)
		return
	var y := r.size.y - 9.0 * _pt
	var a := Vector2(0, y)
	var e := Vector2(r.size.x, y)
	_go.draw_line(a, e, Color(UiKit.INK, 0.16), maxf(2.0 * _pt, 1.0), true)
	var f := clampf(_shown, 0.0, 1.0)
	if f <= 0.0:
		return
	var head := Vector2(r.size.x * f, y)
	var tip_c := UiKit.NEON_PINK.lerp(UiKit.NEON_CYAN, f)
	for pass_w: Array in [[10.0, 0.12], [6.0, 0.25], [3.0, 1.0]]:
		_go.draw_polyline_colors(PackedVector2Array([a, head]),
				PackedColorArray([Color(UiKit.NEON_PINK, float(pass_w[1])), Color(tip_c, float(pass_w[1]))]), float(pass_w[0]) * _pt, true)
	_go.draw_circle(head, 4.5 * _pt, Color(tip_c, 0.35))
	_go.draw_circle(head, 2.2 * _pt, Color(UiKit.INK, 0.95))


## The words of the screen as it is now: the bar's (loading, the gold button, the question), the
## save's line inside the gold button, the tip card, the language buttons.
func _set_prompt() -> void:
	var choosing := ready_to_drive and can_resume and not auto_go
	var asking := choosing and screen == CONFIRM
	_new_btn.visible = choosing and screen == CHOICE
	_yes_btn.visible = asking
	_no_btn.visible = asking
	_line.visible = choosing and screen == CHOICE and (resume_line != "" or _new_game_failed)
	_new_btn.text = Lang.pick("NOWA GRA", "NEW GAME")
	_yes_btn.text = Lang.pick("TAK, OD NOWA", "YES, START OVER")
	_no_btn.text = Lang.pick("NIE", "NO")
	_line.text = Lang.pick("Nie zapisano nowej gry", "Could not start a new game") if _new_game_failed else resume_line
	_tag_pl.text = Lang.pick(TAGLINE_PL, TAGLINE_EN)
	for k in _lang_btns.size():
		var code: String = Lang.CODES[k]
		_lang_btns[k].text = Lang.NAMES[code]
		var on: bool = code == Lang.code
		_dress(_lang_btns[k], UiKit.Kind.SELECTED if on else UiKit.Kind.SECONDARY, _kpt)
	_prompt_pl.text = ""  # one language at a time (lang.gd): the small second line is gone
	_card.visible = not asking and problem == ""
	_set_tip()
	_aside.text = ""
	var gold := false
	if problem != "":
		_prompt.text = problem
	elif asking:
		_prompt.text = Lang.pick("ZACZĄĆ OD NOWA? Pieniądze, zlecenia i znaleziska znikną", "START OVER? The money, jobs and finds are wiped")
	elif choosing:
		_prompt.text = Lang.pick("KONTYNUUJ", "CONTINUE")
		gold = true
	elif ready_to_drive and auto_go:
		_prompt.text = Lang.pick("NOWA GRA", "NEW GAME")
		gold = true
	elif ready_to_drive and touch_off:
		_prompt.text = ""  # desktop: --no-touch
	elif ready_to_drive:
		_prompt.text = _word("tap")
		gold = true
	elif queued:
		_prompt.text = "✓ " + _word("queued")
		_aside.text = "%s · %d%%" % [stage_text(), roundi(_shown * 100.0)]
	else:
		_prompt.text = "%s… %d%%" % [stage_text(), roundi(_shown * 100.0)]
		_aside.text = _word("wait") if not touch_off else ""
	_go.visible = not (ready_to_drive and touch_off and not choosing and not auto_go)
	_gold = gold
	_place_bar_words(gold)
	_go.queue_redraw()


## The words inside the bar: loading, the bar's line on the left and the aside on the right; the
## gold button, its word (and the save's line after it) in the middle, in dark ink. Each label is
## measured with the font it draws with (UiKit.measure_text) and steps down to T_META, then wraps.
func _place_bar_words(gold: bool) -> void:
	var r := Rect2(_go.position, _go.size)
	var pad := 18.0 * _pt
	var ink := UiKit.INK
	if not gold:
		r.size.y -= 14.0 * _pt  # the words sit over the neon line
	_prompt.add_theme_color_override("font_color", ink)
	_prompt.add_theme_color_override("font_shadow_color", Color(UiKit.NEON_PINK, 0.45 if gold else 0.0))
	_line.add_theme_color_override("font_color", Color(ink, 0.85))
	_aside.add_theme_color_override("font_color", UiKit.SUB)
	var aside_w := 0.0
	if _aside.text != "":
		aside_w = UiKit.measure_text(_aside.text, UiKit.T_META, _pt, _aside.get_theme_font("font")).x + 2.0
	var room := r.size.x - 2.0 * pad - (aside_w + 12.0 * _pt if aside_w > 0.0 else 0.0)
	var line_w := 0.0
	if _line.visible and gold:
		line_w = UiKit.measure_text(_line.text, UiKit.T_META, _pt, _line.get_theme_font("font")).x + 2.0
		room -= line_w + 12.0 * _pt
	var size_pt := UiKit.T_NAME
	var font := _prompt.get_theme_font("font")
	while size_pt > UiKit.T_META and UiKit.measure_text(_prompt.text, size_pt, _pt, font).x > room:
		size_pt -= 1.0
	_prompt.add_theme_font_size_override("font_size", UiKit.px(size_pt, _pt))
	var pw := minf(UiKit.measure_text(_prompt.text, size_pt, _pt, font).x + 2.0, maxf(room, 0.0))
	_prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if pw >= room else TextServer.AUTOWRAP_OFF
	if gold or _aside.text == "":
		# Centred: the word, then the save's line after it.
		var whole := pw + (line_w + 12.0 * _pt if line_w > 0.0 else 0.0)
		var x := r.position.x + (r.size.x - whole) * 0.5
		_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_prompt.position = Vector2(x, r.position.y)
		_prompt.size = Vector2(pw, r.size.y)
		_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_line.position = Vector2(x + pw + 12.0 * _pt, r.position.y)
		_line.size = Vector2(line_w, r.size.y)
	else:
		_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_prompt.position = Vector2(r.position.x + pad, r.position.y)
		_prompt.size = Vector2(room, r.size.y)
		_aside.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_aside.position = Vector2(r.end.x - pad - aside_w, r.position.y)
		_aside.size = Vector2(aside_w, r.size.y)
	if not gold and _line.visible:
		# The new game failed: its line over the bar.
		_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_line.position = Vector2(r.position.x, r.position.y - 26.0 * _pt)
		_line.size = Vector2(r.size.x, 22.0 * _pt)


## One of the bar's words in the game's language ("" when tips.json lacks it).
func _word(key: String) -> String:
	var w: Array = _bar_words.get(key, ["", ""])
	return Lang.pick(str(w[0]), str(w[1]))


## What the load is doing now (F 2026-12-26: say what is being put together, not only how much):
## tips.json `bar.stages`, a line for each of PHASES.
func stage_text() -> String:
	var w: Array = (_bar_words.get("stages", {}) as Dictionary).get(phase_name if phase_name != "" else PHASES[0], ["", ""])
	return Lang.pick(str(w[0]), str(w[1]))


## The tip up now, in the game's language ("" when there are none or the question is asked).
func tip_text() -> String:
	if tips.is_empty() or problem != "" or screen == CONFIRM:
		return ""
	var t: Dictionary = tips[_tip_i % tips.size()]
	return Lang.pick(str(t.get("pl", "")), str(t.get("en", "")))


## The tags of what this save has done (hints.gd `done_tags`): those tips go after the rest, each
## group in the file's order; the tip up now stays and the next comes from the new order.
func set_done(done: PackedStringArray) -> void:
	if tips.is_empty():
		return
	var now: Variant = tips[_tip_i % tips.size()]
	var fresh: Array = []
	var later: Array = []
	for t: Dictionary in tips:
		if t != now:
			(later if done.has(str(t.get("tag", ""))) else fresh).append(t)
	tips = [now] + fresh + later
	_tip_i = 0


## The next tip (every TIP_EVERY s while the city builds).
func next_tip() -> void:
	_tip_i += 1
	_tip_t = 0.0
	_set_tip()


func _set_tip() -> void:
	if _tip == null:
		return
	_tip.text = tip_text()
	var t: Dictionary = tips[_tip_i % tips.size()] if not tips.is_empty() else {}
	var kind: Array = t.get("kind", _kicker)
	_tip_kind.text = (Lang.pick(str(_kicker[0]), str(_kicker[1])) + " · " + Lang.pick(str(kind[0]), str(kind[1]))).to_upper()
	# A long tip on a narrow screen: two lines at 16 pt, else one size down, never under T_META.
	var fs := int(_tip.get_meta("ps", 16))
	var floor_px := UiKit.px(UiKit.T_META, _pt)
	var font := _tip.get_theme_font("font")
	while fs > floor_px and font.get_multiline_string_size(_tip.text, HORIZONTAL_ALIGNMENT_CENTER, _tip_w, fs).y > _tip.size.y:
		fs -= 1
	_tip.add_theme_font_size_override("font_size", fs)
	_card.queue_redraw()
	_want_picture()


## The bar shows the share now (`_draw_go`).
func _set_bar() -> void:
	if _go != null:
		_go.queue_redraw()


## Lays the title out again with its words as they are now (main.gd, when it takes over the
## boot scene's title and a flag has changed the language).
func refresh() -> void:
	_layout()


## The next phase of the load starts (PHASES; boot.gd and main.gd): the one before ends and its time
## is noted, and the bar's span becomes this phase's share of the expected time.
func phase(name: String) -> void:
	var now := Time.get_ticks_msec()
	if phase_name != "":
		took[phase_name] = now - _ph_t0
	if _plan.is_empty():
		var kept: Dictionary = plan_settings.get("load_bar") if plan_settings != null else {}
		_plan = load_plan(kept)
		if plan_settings != null and kept.is_empty() and _bar_words.has("first"):
			# No kept times: the first start on this phone, the slow one. The first tip says so.
			tips = [_bar_words["first"]] + tips
		elif not kept.is_empty():
			_shuffle_pictures()
	var span: Array = bar_shares(_plan).get(name, [])
	if span.is_empty():
		push_warning("title: no load phase %s" % name)
		return
	phase_name = name
	LaunchMark.stage(name)
	_ph_from = span[0]
	_ph_to = span[1]
	_ph_ms = maxf(float(_plan.get(name, 1)), 1.0)
	_ph_t0 = now
	progress = maxf(progress, _ph_from)
	if _go != null:
		_set_prompt()


## A later start is short and shows two or three pictures: it begins at any of them, so a player
## who comes back sees others. The picture tips stand first in tips.json, in the order a first start shows.
func _shuffle_pictures() -> void:
	var n := 0
	while n < tips.size() and (tips[n] as Dictionary).has("img"):
		n += 1
	if n > 1:
		var k := randi() % n
		tips = tips.slice(k, n) + tips.slice(0, k) + tips.slice(n)


## A report inside the phase: `f` (0..1) of it is done (the threaded files, the sectors in).
func within(f: float) -> void:
	if phase_name != "":
		progress = maxf(progress, lerpf(_ph_from, _ph_to, clampf(f, 0.0, 1.0)))


## Where the clock puts the bar: along the phase at the last launch's speed up to 85 % of it, then
## slowing (an ease that nears the phase's end and never reaches it), so a slow phase never stops it.
func _timed() -> float:
	if phase_name == "":
		return 0.0
	return timed_at(_ph_from, _ph_to, _ph_ms, float(Time.get_ticks_msec() - _ph_t0))


## The bar at `elapsed` ms into a phase spanning [from, to] that is expected to take `ms`: the ease,
## and past 85 % of the expected time at least BAR_CRAWL of the bar a second more (a phase that runs
## long keeps the bar visibly alive), never past the phase's end.
static func timed_at(from: float, to: float, ms: float, elapsed: float) -> float:
	var at := lerpf(from, to, bar_ease(elapsed / ms))
	var over := elapsed - 0.85 * ms
	if over > 0.0:
		at = maxf(at, lerpf(from, to, 0.85) + BAR_CRAWL * over / 1000.0)
	return minf(at, to - 0.002) if to - from > 0.004 else minf(at, to)


## The least the bar moves a second while a phase runs long (a share of the whole bar).
const BAR_CRAWL := 0.004


## x = the phase's time over its expected time; the share of the phase the bar shows.
static func bar_ease(x: float) -> float:
	if x <= 0.85:
		return maxf(x, 0.0)
	return 0.85 + 0.14 * (1.0 - exp(-(x - 0.85) / 0.6))


## Each phase's span of the bar [from, to]: its share of the plan's whole time, in PHASES' order.
static func bar_shares(plan: Dictionary) -> Dictionary:
	var total := 0.0
	for k: String in PHASES:
		total += maxf(float(plan.get(k, 1)), 1.0)
	var out := {}
	var at := 0.0
	for k: String in PHASES:
		var ms := maxf(float(plan.get(k, 1)), 1.0)
		out[k] = [at / total, (at + ms) / total]
		at += ms
	return out


## The phase times kept from the last launches (ms; settings.gd `load_bar`), BAR_DEFAULT_MS for any not kept.
static func load_plan(saved: Variant) -> Dictionary:
	var plan := BAR_DEFAULT_MS.duplicate()
	if saved is Dictionary:
		for k: String in PHASES:
			var v := int((saved as Dictionary).get(k, -1))
			if v > 0:
				plan[k] = clampi(v, 50, 120000)
	return plan


## This launch's times, kept half and half with the kept ones (one slow launch doesn't swing the
## next bar), and printed for the phone's log.
func _keep_plan() -> void:
	if took.is_empty():
		return
	print("loading bar: phases %s ms" % [took])
	if plan_settings == null:
		return
	var saved: Dictionary = plan_settings.get("load_bar")
	var kept := {}
	for k: String in PHASES:
		if took.has(k):
			kept[k] = maxi(roundi(0.5 * float(saved[k]) + 0.5 * float(took[k])) if saved.has(k) else int(took[k]), 1)
		elif saved.has(k):
			kept[k] = int(saved[k])
	plan_settings.set("load_bar", kept)
	plan_settings.call("save")


## The city is built: the prompt changes and a tap or a key starts the game.
func set_ready(cap_hit := false) -> void:
	if ready_to_drive:
		return
	ready_to_drive = true
	var now := Time.get_ticks_msec()
	_t = 0.0
	if phase_name != "":
		took[phase_name] = now - _ph_t0
		phase_name = ""
	LaunchMark.stage("ready")
	prompt_ready.emit(now, cap_hit)
	_keep_plan()
	progress = 1.0
	_shown = 1.0
	_set_bar()
	_set_prompt()
	if auto_go or queued:
		dismiss()  # a tap while it loaded: go now (KONTYNUUJ with a save)


func _process(dt: float) -> void:
	_picture_frame(dt)
	_t += dt
	_tip_t += dt
	if not ready_to_drive and not _gone and _tip_t >= TIP_EVERY:
		next_tip()
	if not ready_to_drive:
		# The bar eases towards the load's share (quick to catch up, never back): the reports'
		# and the clock's (`_timed`), whichever is further.
		var target := clampf(maxf(progress, _timed()), _shown, 0.995)
		var next := minf(_shown + (target - _shown) * minf(dt * 8.0, 1.0), 1.0)
		if next != _shown:
			var pct := roundi(_shown * 100.0)
			_shown = next
			_set_bar()
			if roundi(_shown * 100.0) != pct:
				_set_prompt()
	# The tip fades in (rising a little) after each change and out just before the next.
	var a := 1.0
	if _tip_t < TIP_FADE_IN:
		a = _tip_t / TIP_FADE_IN
	elif not ready_to_drive and _tip_t > TIP_EVERY - TIP_FADE_OUT:
		a = (TIP_EVERY - _tip_t) / TIP_FADE_OUT
	elif ready_to_drive and _card != null and _card.modulate.a < 1.0:
		a = minf(_card.modulate.a + dt / TIP_FADE_IN, 1.0)  # ready mid fade-out: back up, no jump (review 27)
	a = clampf(a, 0.0, 1.0)
	if _card != null and _card.has_meta("y0"):
		_card.modulate.a = a
		_card.position.y = float(_card.get_meta("y0")) + (1.0 - minf(_tip_t / TIP_FADE_IN, 1.0)) * 6.0 * _pt
	# Ready: the rim's glow breathes slowly (2.6 s; the words themselves stand still).
	if _gold:
		_go.queue_redraw()


func _input(event: InputEvent) -> void:
	if _gone:
		return
	var go := false
	var key := KEY_NONE
	var at := Vector2.INF
	# One press, one pick (Astra UI review 13 Dec, 02): the engine copies a touch into a mouse click
	# on phones and a click into a touch on computers; the copy (DEVICE_ID_EMULATION) is dropped, or
	# a tap on the bar queued and took the queue back at once and a tap on a tip skipped two.
	if (event is InputEventScreenTouch or event is InputEventMouseButton) and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventKey:
		go = (event as InputEventKey).pressed and not (event as InputEventKey).echo
		key = (event as InputEventKey).keycode
	elif event is InputEventScreenTouch:
		go = (event as InputEventScreenTouch).pressed
		at = (event as InputEventScreenTouch).position
	elif event is InputEventMouseButton:
		# Only the main button (review 01: a wheel step over TAK, OD NOWA wiped the career).
		go = (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
		at = (event as InputEventMouseButton).position
	elif event is InputEventJoypadButton:
		# The gamepad loop: A or Start is Enter, Y is NOWA GRA (N), B is NIE (Esc).
		var b := event as InputEventJoypadButton
		go = b.pressed
		key = pad_key(b.button_index, screen == CONFIRM)
		if key == KEY_NONE and go:
			return  # a stick click or a shoulder: not a pick
	if not go:
		return
	# The language buttons work from the first frame, and never start the game.
	if at != Vector2.INF or key == KEY_L:
		var picked := _lang_at(at, key)
		if picked != "":
			get_viewport().set_input_as_handled()
			choose_language(picked)
			return
	get_viewport().set_input_as_handled()
	# A tap on the tip card shows the next tip; it never starts the game.
	if at != Vector2.INF and _card.visible and _card.get_global_rect().has_point(at):
		next_tip()
		return
	if not ready_to_drive:
		if problem == "":
			# Kept: the game goes once the city is in. A second tap on the bar, or Esc / B, takes it
			# back; N / Y (NOWA GRA) waits for the choice and never queues KONTYNUUJ (review 03).
			if key == KEY_ESCAPE:
				queued = false
			elif key == KEY_N:
				return
			else:
				queued = not queued if (queued and at != Vector2.INF and _go.get_global_rect().has_point(at)) else true
			_set_prompt()
		return
	if not can_resume or auto_go:
		dismiss()
		return
	choose(_pick(key, at))


## Which language button a tap at `at` hits (or L, which switches), "" if none.
func _lang_at(at: Vector2, key: Key) -> String:
	if key == KEY_L:
		return Lang.EN if Lang.code == Lang.PL else Lang.PL
	for k in _lang_btns.size():
		if at != Vector2.INF and _lang_btns[k].get_global_rect().grow(6.0).has_point(at):
			return Lang.CODES[k]
	return ""


## Shows the title in `code` (the player's pick; check_language.gd calls it too) and tells main.gd.
func choose_language(code: String) -> void:
	if code == Lang.code:
		language_chosen.emit(code)  # picked by hand, so it is kept: the phone's own language may change
		return
	Lang.set_code(code)
	language_chosen.emit(code)  # main.gd saves it and renews the save line
	_layout()


## The gamepad loop: the key a pad button stands for on the title (KEY_NONE: no job here). On
## the question A is TAK (Y) and B is NIE; otherwise A / Start continue, Y starts anew, B does nothing.
static func pad_key(button: JoyButton, confirm: bool) -> Key:
	match button:
		JOY_BUTTON_A:
			return KEY_Y if confirm else KEY_ENTER
		JOY_BUTTON_START:
			return KEY_ENTER
		JOY_BUTTON_Y:
			return KEY_NONE if confirm else KEY_N
		JOY_BUTTON_B:
			return KEY_ESCAPE if confirm else KEY_NONE
	return KEY_NONE


## Save and resume: what a key or a tap at `at` picks on the screen shown: "continue", "new",
## "yes", "no" or "" (nothing: a stray key on the question).
func _pick(key: Key, at: Vector2) -> String:
	if screen == CONFIRM:
		if key in [KEY_Y, KEY_T] or (at != Vector2.INF and _yes_btn.get_global_rect().grow(6.0).has_point(at)):
			return "yes"
		if key in [KEY_N, KEY_ESCAPE, KEY_BACKSPACE] or (at != Vector2.INF and _no_btn.get_global_rect().grow(6.0).has_point(at)):
			return "no"
		return ""
	if key == KEY_N or (at != Vector2.INF and _new_btn.get_global_rect().grow(6.0).has_point(at)):
		return "new"
	return "continue"


## Save and resume: acts on a pick ("continue", "new", "yes", "no"; check_save.gd calls it too).
func choose(what: String) -> void:
	match what:
		"continue":
			dismiss()
		"new":
			_new_game_failed = false
			screen = CONFIRM
			_set_prompt()
			_prompt.modulate.a = 1.0
			_prompt_pl.modulate.a = 1.0
		"no":
			screen = CHOICE
			_set_prompt()
		"yes":
			_gone = true
			new_game.emit()


## Return to the available career when the reset could not reach disk.
func new_game_failed() -> void:
	_gone = false
	_new_game_failed = true
	choose("no")


## Whether a launch that ends before the game began was in the background then (launch_mark.gd): the
## title is the one node that lives through the whole loading.
func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST:
			LaunchMark.away(true)
		NOTIFICATION_APPLICATION_RESUMED:
			LaunchMark.away(false)


func dismiss() -> void:
	if _gone:
		return
	_gone = true
	dismissed_ms = Time.get_ticks_msec()
	_prompt.modulate.a = 1.0
	_prompt_pl.modulate.a = 1.0
	var sfx: Variant = load(SFX)
	sfx.world_hold(false)  # the world's sounds come on with the tap (main.gd holds them till here)
	sfx.ui("start")
	dismissed.emit()
	LaunchMark.done()  # after main.gd began the session: its own file is there now
	var tween := create_tween()
	tween.tween_property(_root, "modulate:a", 0.0, 0.6).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(queue_free).set_delay(0.6)


## The palm: a curved, ringed trunk and a crown of drooping fronds, each a rachis
## with leaflets hanging off both sides, in silhouette with a pink rim on the
## sun's side.
func _draw_palm() -> void:
	var size := get_viewport().get_visible_rect().size
	var h := size.y
	var base := Vector2(_safe.position.x + _safe.size.x * 0.1, h * 1.02)
	var height := h * 0.58
	var top := base + Vector2(height * 0.2, -height)
	var bend := base + Vector2(-height * 0.04, -height * 0.55)
	var rim := Color("#ff4fb0")
	var dark := Color("#10041f")
	var px := maxf(h / 720.0, 1.0)
	for pass_i in 2:
		var off := Vector2(2.5, -1.5) * px if pass_i == 0 else Vector2.ZERO
		var col := rim if pass_i == 0 else dark
		# Trunk: quadratic curve, tapering, in short ringed segments.
		var segs := 18
		for i in segs:
			var t0 := float(i) / segs
			var t1 := float(i + 1) / segs
			var p0 := _bezier(base, bend, top, t0)
			var p1 := _bezier(base, bend, top, t1)
			var w0 := lerpf(height * 0.045, height * 0.024, t0)
			var w1 := lerpf(height * 0.045, height * 0.024, t1) * 0.84
			var d := (p1 - p0).normalized()
			var n := Vector2(-d.y, d.x)
			_palm.draw_primitive(PackedVector2Array([p0 + n * w0 + off, p0 - n * w0 + off,
					p1 - n * w1 + off, p1 + n * w1 + off]), PackedColorArray([col, col, col, col]), PackedVector2Array())
		# Fronds: arcs out from the top that droop towards their tips.
		var fronds := [-3.05, -2.6, -2.15, -1.75, -1.35, -0.95, -0.5, -0.08, 0.3]
		for k in fronds.size():
			var a: float = fronds[k]
			var length := height * (0.4 + 0.07 * sin(k * 2.3))
			var dir := Vector2(cos(a), sin(a))
			var tip := top + dir * length + Vector2(0, height * (0.12 + 0.3 * absf(dir.x)))
			var mid := top + dir * length * 0.55 - Vector2(0, height * 0.06)
			var steps := 16
			var prev := top + off
			for i in range(1, steps + 1):
				var t := float(i) / steps
				var p := _bezier(top, mid, tip, t) + off
				var d := (p - prev).normalized()
				var n := Vector2(-d.y, d.x)
				if n.y < 0.0:
					n = -n
				_palm.draw_line(prev, p, col, maxf(height * 0.01 * (1.0 - t * 0.6), 1.5 * px))
				# Leaflets: thin blades hanging off both sides, longest mid-frond.
				var leaf := sin(PI * minf(t * 1.25, 1.0)) * height * 0.085
				for side: float in [-1.0, 1.0]:
					var hang := (n * side * 0.75 + Vector2(0, 0.85) + d * 0.35).normalized() * leaf
					var w := (p - prev) * 0.55
					# draw_primitive: a plain triangle, no triangulation (tips can be degenerate).
					_palm.draw_primitive(PackedVector2Array([prev, p, p - w * 0.2 + hang]), PackedColorArray([col, col, col]), PackedVector2Array())
				prev = p
		_palm.draw_circle(top + off, height * 0.03, col)


func _bezier(a: Vector2, b: Vector2, c: Vector2, t: float) -> Vector2:
	return a.lerp(b, t).lerp(b.lerp(c, t), t)
