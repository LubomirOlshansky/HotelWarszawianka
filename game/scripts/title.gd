extends CanvasLayer
## The title screen on a normal launch: a chrome "AROUND WARSAW" wordmark (WORDMARK) and the
## tagline under it, over a striped setting sun, the Warsaw skyline (the Palace of Culture against the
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
const TIP_EVERY := 4.0

## The player picked a language here (POLSKI / ENGLISH, top right): main.gd keeps it (settings.gd `lang`).
signal language_chosen(code: String)

var ready_to_drive := false
## Desktop: --no-touch (trailer loop, 2026-10-29): no "tap to drive" prompt once the city is
## built (a key still starts the game).
var touch_off := false
var _root: Control
var _backdrop: ColorRect
var _palm: Control
var _mark: Label
var _shadow: Label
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
## thin neon bar over the prompt while the city loads, its share in the prompt ("budujemy
## miasto… 42 %"). main.gd sets `progress` (0..1) as the load goes (threaded loads, the build's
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
## F 2026-11-23: a plain loader, no Syrenka and nothing moving but the fill: a thin pale track
## with a cyan fill.
var _bar_plate: Panel
var _bar_fill: ColorRect
## The loading tips (tips.json `tips`), in the order they show; the one up now, and for how long.
var tips: Array = []
var _tip: Label
var _tip_i := 0
var _tip_t := 0.0
var _tip_w := 0.0
## Safe area in pixels: left, top, right, bottom.
var _safe := Rect2()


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

	var font := FontVariation.new()
	font.base_font = ThemeDB.fallback_font
	font.variation_embolden = 1.1
	font.variation_transform = Transform2D(Vector2(1.0, 0.0), Vector2(-0.2, 1.0), Vector2.ZERO)
	font.spacing_glyph = 2
	_shadow = _make_label(font)
	_mark = _make_label(font)
	var chrome := ShaderMaterial.new()
	chrome.shader = load("res://shaders/chrome.gdshader")
	_mark.material = chrome

	_tag_pl = _make_label(ThemeDB.fallback_font)
	_tag_en = _make_label(ThemeDB.fallback_font)
	_prompt = _make_label(ThemeDB.fallback_font)
	_prompt_pl = _make_label(ThemeDB.fallback_font)
	_line = _make_label(ThemeDB.fallback_font)
	_tip = _make_label(ThemeDB.fallback_font)
	_tip.name = "tip"
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(TIPS_FILE))
	if d is Dictionary:
		tips = (d as Dictionary).get("tips", [])
	_bar_plate = Panel.new()
	_bar_plate.name = "loading_bar"
	_bar_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plate := StyleBoxFlat.new()
	plate.bg_color = UiKit.EDGE  # a thin pale track
	plate.set_corner_radius_all(4)
	_bar_plate.add_theme_stylebox_override("panel", plate)
	_root.add_child(_bar_plate)
	_bar_fill = ColorRect.new()
	_bar_fill.color = UiKit.NEON_CYAN
	_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar_plate.add_child(_bar_fill)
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
	var l := _make_label(ThemeDB.fallback_font)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.visible = false
	return l


## A title button wears the kit's `kind` at `k` pixels a point.
func _dress(b: Label, kind: int, k: float) -> void:
	b.add_theme_stylebox_override("normal", UiKit.button_boxes(kind, k)["normal"])
	b.add_theme_color_override("font_color", UiKit.button_ink(kind))
	b.add_theme_constant_override("outline_size", 0)


## Everything is placed from the screen size, inside the safe area (notch, home bar).
func _layout() -> void:
	var size := get_viewport().get_visible_rect().size
	_safe = Rect2(Vector2.ZERO, size)
	if OS.has_feature("mobile"):
		var screen := DisplayServer.screen_get_size()
		var area := DisplayServer.get_display_safe_area()
		var k := size.x / float(maxi(screen.x, 1))
		_safe = Rect2(Vector2(area.position) * k, Vector2(area.size) * k)
	(_backdrop.material as ShaderMaterial).set_shader_parameter("aspect", size.x / maxf(size.y, 1.0))
	var h := size.y
	var fs := int(minf(h * 0.12, _safe.size.x * 0.072))
	for l in [_mark, _shadow]:
		l.text = WORDMARK
		l.add_theme_font_size_override("font_size", fs)
		l.add_theme_constant_override("outline_size", maxi(4, int(fs * 0.1)))
		l.position = Vector2(_safe.position.x, h * 0.05)  # 0.07 before the tagline (2026-10-30)
		l.size = Vector2(_safe.size.x, fs * 1.6)
	_mark.add_theme_color_override("font_color", Color.WHITE)
	_mark.add_theme_color_override("font_outline_color", Color("#2a0838"))
	_shadow.add_theme_color_override("font_color", Color("#ff2fa0"))
	_shadow.add_theme_color_override("font_outline_color", Color("#ff2fa0"))
	_shadow.position += Vector2(fs * 0.06, fs * 0.08)
	# The chrome gradient spans the capitals: from the cap top to the baseline.
	var font: Font = _mark.get_theme_font("font")
	var ascent := font.get_ascent(fs)
	var chrome := _mark.material as ShaderMaterial
	chrome.set_shader_parameter("top", ascent - fs * 0.74)
	chrome.set_shader_parameter("bottom", ascent)

	# The tagline under the wordmark, in the prompt's colours: Polish ~14 pt, English ~12 pt
	# (h / 420 is about a point on the phones), each with a dark outline over the sun.
	var ts := int(maxf(h * 0.034, 13.0))
	var tag_top := h * 0.05 + fs * 1.22  # under the caps' pink shadow; both lines clear the Palace's spire
	_tag_pl.text = Lang.pick(TAGLINE_PL, TAGLINE_EN)
	_tag_pl.add_theme_font_size_override("font_size", ts)
	_tag_pl.add_theme_color_override("font_color", Color("#7ff6ff"))
	_tag_pl.add_theme_color_override("font_outline_color", Color("#14053a"))
	_tag_pl.add_theme_constant_override("outline_size", maxi(3, int(ts * 0.24)))
	_tag_pl.position = Vector2(_safe.position.x, tag_top)
	_tag_pl.size = Vector2(_safe.size.x, ts * 1.4)
	_tag_en.text = ""  # one language (lang.gd)
	_tag_en.add_theme_font_size_override("font_size", int(ts * 0.84))
	_tag_en.add_theme_color_override("font_color", Color("#ffb3e6"))
	_tag_en.add_theme_color_override("font_outline_color", Color("#14053a"))
	_tag_en.add_theme_constant_override("outline_size", maxi(3, int(ts * 0.2)))
	_tag_en.position = Vector2(_safe.position.x, tag_top + ts * 1.18)
	_tag_en.size = Vector2(_safe.size.x, ts * 1.3)

	var ps := int(maxf(h * 0.04, 14.0))
	_prompt.add_theme_font_size_override("font_size", ps)
	_prompt.add_theme_color_override("font_color", Color("#7ff6ff"))
	_prompt.add_theme_color_override("font_outline_color", Color("#14053a"))
	_prompt.add_theme_constant_override("outline_size", maxi(3, int(ps * 0.22)))
	_prompt_pl.add_theme_font_size_override("font_size", int(ps * 0.72))
	_prompt_pl.add_theme_color_override("font_color", Color("#ffb3e6"))
	_prompt_pl.add_theme_color_override("font_outline_color", Color("#14053a"))
	_prompt_pl.add_theme_constant_override("outline_size", maxi(3, int(ps * 0.18)))
	var bottom := _safe.end.y - h * 0.06
	_prompt_pl.size = Vector2(_safe.size.x, ps * 1.3)
	_prompt_pl.position = Vector2(_safe.position.x, bottom - ps * 1.0)
	_prompt.size = Vector2(_safe.size.x, ps * 1.5)
	_prompt.position = Vector2(_safe.position.x, bottom - ps * 2.4)
	# The loading bar just over the prompt: a third of the safe width, ~1.5 % of the height.
	var bar_h := maxf(h * 0.015, 6.0)
	_bar_plate.size = Vector2(_safe.size.x * 0.34, bar_h)
	_bar_plate.position = Vector2(size.x * 0.5 - _bar_plate.size.x * 0.5, bottom - ps * 2.4 - bar_h - ps * 0.35)
	_set_bar()
	# Save and resume: the save's line just under the prompt's English, the NOWA GRA button in
	# the bottom-right corner, TAK and NIE side by side above the prompt (each at least ~11 mm high).
	_line.add_theme_font_size_override("font_size", int(ps * 0.62))
	_line.add_theme_color_override("font_color", Color("#fff3b0"))
	_line.add_theme_color_override("font_outline_color", Color("#14053a"))
	_line.add_theme_constant_override("outline_size", maxi(3, int(ps * 0.16)))
	_line.size = Vector2(_safe.size.x, ps * 1.1)
	_line.position = Vector2(_safe.position.x, bottom + ps * 0.3)
	# The loading tip under the prompt (where the old English line stood), clear of NOWA GRA in the
	# corner on both sides so the centred words never run under it.
	var clear := maxf(int(maxf(h * 0.03, 12.0)) * 9.0, 140.0) + h * 0.05  # NOWA GRA's width (below)
	_tip_w = maxf(_safe.size.x - 2.0 * clear, _safe.size.x * 0.5)
	_tip.add_theme_color_override("font_color", Color("#ffb3e6"))
	_tip.add_theme_color_override("font_outline_color", Color("#14053a"))
	_tip.add_theme_constant_override("outline_size", maxi(3, int(ps * 0.16)))
	_tip.size = Vector2(_tip_w, ps * 1.1)
	_tip.position = Vector2(size.x * 0.5 - _tip_w * 0.5, bottom - ps * 0.95)
	_tip.set_meta("ps", ps)
	var bh := maxf(h * 0.1, 44.0)
	var bs := int(maxf(h * 0.03, 12.0))
	_kpt = bh / 44.0  # a title button is 44 pt tall: pixels a point for the kit's corners
	for b: Label in [_new_btn, _yes_btn, _no_btn]:
		b.add_theme_font_size_override("font_size", bs)
	_dress(_new_btn, UiKit.Kind.SECONDARY, _kpt)
	_dress(_yes_btn, UiKit.Kind.DANGER, _kpt)  # it wipes the save
	_dress(_no_btn, UiKit.Kind.SECONDARY, _kpt)
	_new_btn.size = Vector2(maxf(bs * 9.0, 140.0), bh)
	_new_btn.position = Vector2(_safe.end.x - _new_btn.size.x - h * 0.03, _safe.end.y - bh - h * 0.04)
	var bw := maxf(bs * 13.0, 200.0)
	var gap := h * 0.04
	var by := bottom - ps * 2.4 - bh - gap
	_yes_btn.size = Vector2(bw, bh)
	_no_btn.size = Vector2(bw * 0.6, bh)
	var row := _yes_btn.size.x + gap + _no_btn.size.x
	_yes_btn.position = Vector2(size.x * 0.5 - row * 0.5, by)
	_no_btn.position = Vector2(_yes_btn.position.x + bw + gap, by)
	# The language buttons, top right, inside the safe area: each at least 44 px tall.
	var lw := maxf(bs * 7.0, 96.0)
	for k in _lang_btns.size():
		var lb := _lang_btns[k]
		lb.add_theme_font_size_override("font_size", bs)
		lb.size = Vector2(lw, bh)
		lb.position = Vector2(_safe.end.x - (lw + h * 0.02) * float(_lang_btns.size() - k) - h * 0.02, _safe.position.y + h * 0.03)
	_set_prompt()
	_palm.queue_redraw()


## Loop 2e: Polish above English (the big upper line is Polish, the small one under it English).
func _set_prompt() -> void:
	var choosing := ready_to_drive and can_resume and not auto_go
	_new_btn.visible = choosing and screen == CHOICE
	_yes_btn.visible = choosing and screen == CONFIRM
	_no_btn.visible = choosing and screen == CONFIRM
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
	_set_tip()
	if problem != "":
		_prompt.text = problem
	elif choosing and screen == CONFIRM:
		_prompt.text = Lang.pick("ZACZĄĆ OD NOWA? Pieniądze, zlecenia i znaleziska znikną", "START OVER? The money, jobs and finds are wiped")
	elif choosing:
		_prompt.text = Lang.pick("KONTYNUUJ", "CONTINUE")
	elif ready_to_drive and auto_go:
		_prompt.text = Lang.pick("NOWA GRA", "NEW GAME")
	elif ready_to_drive and touch_off:
		_prompt.text = ""  # desktop: --no-touch
	elif ready_to_drive:
		_prompt.text = Lang.pick("DOTKNIJ, BY JECHAĆ", "TAP TO DRIVE")
	else:
		_prompt.text = Lang.pick("budujemy miasto… %d %%", "building the city… %d %%") % roundi(_shown * 100.0)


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
	# A long tip on a narrow screen: a smaller font rather than words under NOWA GRA.
	var ps := int(_tip.get_meta("ps", 14))
	var fs := int(ps * 0.8)
	var font := ThemeDB.fallback_font
	while fs > 10 and font.get_string_size(_tip.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > _tip_w:
		fs -= 1
	_tip.add_theme_font_size_override("font_size", fs)


## The loading bar's fill at the share shown now (1 px inside the track's edge).
func _set_bar() -> void:
	var inner := _bar_plate.size - Vector2(2.0, 2.0)
	_bar_fill.position = Vector2(1.0, 1.0)
	_bar_fill.size = Vector2(maxf(inner.x * clampf(_shown, 0.0, 1.0), 0.0), maxf(inner.y, 0.0))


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
		_plan = load_plan(plan_settings.get("load_bar") if plan_settings != null else {})
	var span: Array = bar_shares(_plan).get(name, [])
	if span.is_empty():
		push_warning("title: no load phase %s" % name)
		return
	phase_name = name
	_ph_from = span[0]
	_ph_to = span[1]
	_ph_ms = maxf(float(_plan.get(name, 1)), 1.0)
	_ph_t0 = now
	progress = maxf(progress, _ph_from)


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
	prompt_ready.emit(now, cap_hit)
	_keep_plan()
	progress = 1.0
	_shown = 1.0
	_set_bar()
	_set_prompt()
	var fade := create_tween()
	fade.tween_property(_bar_plate, "modulate:a", 0.0, 0.35).set_delay(0.15)
	if auto_go:
		dismiss()


func _process(dt: float) -> void:
	_t += dt
	if not ready_to_drive and not _gone:
		_tip_t += dt
		if _tip_t >= TIP_EVERY:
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
	if ready_to_drive and not _gone and screen == CHOICE:
		# The prompt pulses like a VCR's menu (still while the question is asked).
		var a := 0.45 + 0.55 * (0.5 + 0.5 * cos(_t * 4.2))
		_prompt.modulate.a = a
		_prompt_pl.modulate.a = a


func _input(event: InputEvent) -> void:
	if _gone:
		return
	var go := false
	var key := KEY_NONE
	var at := Vector2.INF
	if event is InputEventKey:
		go = (event as InputEventKey).pressed and not (event as InputEventKey).echo
		key = (event as InputEventKey).keycode
	elif event is InputEventScreenTouch:
		go = (event as InputEventScreenTouch).pressed
		at = (event as InputEventScreenTouch).position
	elif event is InputEventMouseButton:
		go = (event as InputEventMouseButton).pressed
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
	if not ready_to_drive:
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
