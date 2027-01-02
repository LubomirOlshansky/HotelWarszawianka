extends Control
## Loop 2a: the settings panel, opened by the gear in the HUD's top left (or Esc). The game
## pauses under it (main.gd). Polish first with the English under it, every control at least
## 44 pt (the iPhone guideline). Emits `changed(key, value)` for each change (main.gd applies
## and saves it) and `closed`.
## Settings redesign step 3 (F 2026-11-23): the tabs are GRA, OBRAZ, DŹWIĘK, DOSTĘP, OGÓLNE and DEV
## (TABS below); the loop notes under this line are the history of where each row came from.
##
## Loop 2e: sized in points throughout (text too: 11 pt and up), in the HUD's card recipe, and
## in four tabs so it fits a phone 390 pt tall without shrinking, now that the driving screen's
## toggles live here:
##   Jazda · Driving: Controls (Point / Classic, with a line saying what the scheme does) and
##     "Kamera za autem · Camera follows the car" On / Off (the old CAM button, now with its
##     state in view; Point with the camera off is the Fixed camera scheme);
##   Świat · World: Time of day (the old TIME button), Weather (RAIN), Traffic;
##   Obraz · Picture: camera, Quality (loop G1: Auto, the default, then Low, Medium,
##     High, Ultra, Experimental; Auto's English line names the level it picked here), Frame
##     rate, the performance overlay and the TEST bench;
##   Dźwięk · Sound: volume, radio, effects (− and + in tenths, or drag along the bar).
## Loop MW-1: a fifth tab, ZESZYT · notebook: MOJA WARSZAWA, the city notebook
## (notebook_page.gd); the card's title says MOJA WARSZAWA there, with the count found. Since the
## settings redesign step 2 it is a page without a tab, opened from QUESTS → Collection (show_notebook).
## Loop MW-6: Obraz gets the FOTKA button beside TEST (closes the card and opens the photo mode: fotka.gd).
## F's asks (2026-10-30): Jazda gets "Strefy piesze 20 km/h · Pedestrian zones 20 km/h" Off / On
## under the mode (settings.gd `zone_cap`, off by default: key "zones").
## Settings rows (F 2026-11-14): Świat in three rows gets "Łamliwe płoty · Smashable fences"
## Off / On beside the weather (settings.gd `soft_fences`, off by default: key "soft_fences") and
## "Zderzenia · Collisions" beside the traffic (settings.gd `collide`, collide_rules.gd PRESETS:
## key "collide").
## 2026-11-01: Jazda's first column ends with "Utknąłeś? · Stuck?" and POMOC DROGOWA (closes the
## card and tows the car onto the nearest road: main.gd `_unstuck`, key "unstuck").

signal river_race_requested
signal changed(key: String, value: Variant)
signal closed

const Dialogue := preload("res://scripts/dialogue.gd")
const UiKit := preload("res://scripts/ui_kit.gd")  # the one look (docs/design/ui-kit.md)
const Lang := preload("res://scripts/lang.gd")  # one language at a time
const KebabStand := preload("res://scripts/kebab_stand.gd")  # the auto-pour heading's words
const FollowCamera := preload("res://scripts/follow_camera.gd")  # DEV's test sliders' steps
const FeelTune := preload("res://scripts/feel_tune.gd")  # DEV's „Strojenie jazdy" steps
const Tiers := preload("res://scripts/tiers.gd")
const ACCENT := UiKit.GOLD
const INK := UiKit.INK
const SUB := UiKit.SECONDARY_INK
const DIM := UiKit.DIM
## Type sizes in points (hud.gd's scale).
const T_BODY := UiKit.T_BODY
const T_SUB := UiKit.T_SUB
const T_LABEL := UiKit.T_LABEL
## Loop MW-1: the notebook tab's title size (hud.gd T_TITLE).
const T_NOTES := UiKit.T_TITLE
## Screens v3 (mock 8): the title in Pixelify, the tabs' words, a setting's name and its line.
const TITLE_PT := 22.0
const TAB_PT := UiKit.T_SUB
const ROW_PT := 15.0
const ROW_SUB_PT := 13.0
const ROW_H := 50.0
## A pill option's side room, and the width a setting's name wraps at beside its pill.
const PILL_PAD := 8.0
const NAME_W := 64.0

## Settings redesign step 2 (F 2026-11-23): ZESZYT left the tabs; the notebook page opens from QUESTS → Collection.
## Step 3: six tabs, GRA (the rescue, the controls, the lane assist, weather and traffic), OBRAZ,
## DŹWIĘK, DOSTĘP, OGÓLNE (language, stats, credits, tips) and DEV (our A/B switches plus the time
## of day, the frame rate and Piksel/Pełny).
## UX critique step 6 (F's go 2026-12-22): the controls have the first tab, the volumes share OBRAZ's,
## NOWA GRA went to the foot of OGÓLNE and the tow truck to the pause menu.
const TABS := [["JAZDA", "controls", "CONTROLS"], ["GRA", "game", "GAME"], ["OBRAZ · DŹWIĘK", "picture", "PICTURE · SOUND"],
		["DOSTĘP", "access", "ACCESS"], ["OGÓLNE", "general", "GENERAL"], ["DEV", "dev", "DEV"]]
## Settings redesign step 1 (F 2026-11-23): the pages by name, in the order `_build` makes them.
## Everything outside this script (`set_page`, --settings-tab=NAME, the checks) names a page; the
## numbers below follow from this list, so the redesign can reorder tabs in one place. The tabs are
## the TABS keys, first; the notebook (QUESTS → Kolekcja), credits (OGÓLNE → LICENCJE) and tips
## (OGÓLNE → PORADY, game/data/tips.json) have no tab of their own. DEV (the Fable critique, F
## 2026-11-15) has its tab since step 3; DEV_TAPS taps on the version still open it.
const PAGES := ["controls", "game", "picture", "access", "general", "dev", "notebook", "credits", "tips", "advanced", "howto"]
## The tab that stays lit on a page without a tab of its own (credits and tips under OGÓLNE,
## OBRAZ → ZAAWANSOWANE under OBRAZ).
const PAGE_TAB := {"credits": "general", "tips": "general", "advanced": "picture", "howto": "general"}
## Between ACCESS rows (pt): its five fit a 375 pt tall phone whole.
const ACCESS_GAP := 3.0
## Names from before (old --settings-tab values, saved shot lists).
const PAGE_ALIAS := {"driving": "controls", "world": "game", "sound": "picture"}
static var NOTEBOOK_TAB: int = PAGES.find("notebook")
static var CREDITS_PAGE: int = PAGES.find("credits")
static var TIPS_PAGE: int = PAGES.find("tips")
static var HOWTO_PAGE: int = PAGES.find("howto")
static var DEV_PAGE: int = PAGES.find("dev")
static var ADVANCED_PAGE: int = PAGES.find("advanced")
const TIPS_FILE := "res://data/tips.json"
const DEV_TAPS := 7
const DEV_TAP_GAP := 1.5
const Credits := preload("res://scripts/credits.gd")
const Feedback := preload("res://scripts/feedback.gd")  # the feedback card (F 2026-11-21)
const PlayStats := preload("res://scripts/play_stats.gd")  # the build name under the title (fix 3a)
const NotebookPage := preload("res://scripts/notebook_page.gd")
const Gamepad := preload("res://scripts/gamepad.gd")  # the gamepad loop

var keys_in_use: Callable
## Loop 2e: the camera choice, explicit (it was the CAM button, easy to switch off unnoticed):
## on, it follows the car (Point; Classic's default), off it stays put (Fixed camera; Classic
## with the camera fixed).
const CAMERA := [ON_OFF[1], ON_OFF[0]]
## Classic's touch steering (settings.gd `pads`): fixed arrows or the strip (the default since
## F 2026-11-14); the pedals are the same in both.
const PADS := [["Strzałki", "Arrows"], ["Suwak", "Slider"]]
## Loop MW-3: Świt (Dawn) last, the mode's index (time_of_day.gd DAWN after LIVE).
const TIME := [["Dzień", "Day"], ["Zmierzch", "Dusk"], ["Noc", "Night"], ["Na żywo", "Live"], ["Świt", "Dawn"]]
## F 2026-12-05: Zmienna · Showers (random short showers, the default), Sucho · Dry, Deszcz · Rain
## (weather.gd modes); short words so three fit the GRA column on a 375 pt phone (check_hud).
const WEATHER := [["Zmienna", "Showers"], ["Sucho", "Dry"], ["Deszcz", "Rain"]]
## The season (weather.gd SEASON_*, F 2026-12-14): Lato · Summer (the default), Zima · Winter.
const SEASON := [["Lato", "Summer"], ["Zima", "Winter"]]
const TRAFFIC := [["Pustawo", "Almost empty"], ["Mało", "Low"], ["Normalnie", "Normal"], ["Tłoczno", "Busy"]]
## Loop G1: index 0 is Auto (settings.gd AUTO), then the levels (tiers.gd LOW..ULTRA) one up.
## F 2026-11-10: Experimental after Ultra (tiers.gd: Ultra plus the trailer's extras, to test on the
## phone; this session only, never saved). F 2026-12-25: Klocki, the city as blocks for the weakest phones, last
## because it is another look, not a step above Max (tiers.gd BLOCKS).
const QUALITY := [["Auto", "auto"], ["Niska", "Low"], ["Średnia", "Medium"], ["Wysoka", "High"], ["Ultra", "Ultra"],
		["Maks", "Max"], ["Klocki", "Blocks"]]
## Perf thread (F 2026-11-20): the 3D image, the pixel look's own (x2 on a phone) or the screen's own
## pixels (settings.gd image_full, tiers.gd full_image).
const IMAGE := [["Piksel", "Pixel"], ["Pełny", "Full"]]
## Settings redesign step 4 (F 2026-11-23: one simple choice, the deeper options behind
## ZAAWANSOWANE): a preset is a view over the saved keys, not a key of its own, so nothing is
## migrated. Each preset is [quality choice (QUALITY index), fps (FPS index), image (IMAGE index)];
## any other mix lights WŁASNE (custom), whose tap opens the advanced page.
const PRESET := [["Auto", "Auto"], ["Bateria", "Battery"], ["Najlepsza", "Best"], ["Własne", "Custom"]]
const PRESET_VALUES := [[0, 0, 0], [1, 1, 0], [4, 0, 0]]
const ON_OFF := [["Wył.", "Off"], ["Wł.", "On"]]
## Padel 3D: Auto (on from padel_door.gd AUTO_3D_FROM up, offers_3d), Off, On; main.gd keeps it one up.
const AUTO_OFF_ON := [["Auto", "Auto"], ON_OFF[0], ON_OFF[1]]
## The rivals in a race (settings.gd `rivals`, ladder.gd EASIER .. HARDER; docs/design/race-difficulty.md).
const RIVALS := [["Luzik", "Easier"], ["Normalnie", "Normal"], ["Ostro", "Harder"]]
## F 2026-11-17: DEV's camera view (settings.gd `camera_view`).
const CAMERA_VIEW := [["Normalny", "Normal"], ["Z góry", "Top"], ["Z lotu", "Aerial"], ["Rising", "Rising"], ["Top+", "Top+"]]
## F 2026-12-22: DEV's street-level views (eye_view.gd `pick`): off, behind the car, from inside
## it, high behind it (F 2026-12-23).
const STREET_CAM := [ON_OFF[0], ["Za autem", "Behind"], ["Z kabiny", "Inside"], ["Wysoko", "High"]]
## grades.gd SETTING, in its order.
const GRADE := [["Natura", "Natural"], ["Neon", "Neon"], ["Klasyk", "Classic"], ["Taco", "Taco"]]
## Camera choices in FollowCamera.CAMERA_CHOICES order. The `angle` key keeps its saved stats meaning.
const ANGLE := [["Klasyczna", "Classic"], ["Wznosząca", "Rising"], ["Za autem", "Behind"], ["Z kabiny", "Inside"]]
## Loop 2b: frames per second (settings.gd FPS: 60, 30) and the benchmark button.
const FPS := [["60 płynnie", "60 smooth"], ["30 bateria", "30 battery"]]
## H1: the Realnie switch on the DEV page (settings.gd `handling`: 0 off, 1 the car with weight);
## Cruise to Sport is the „Charakter jazdy" slider on Jazda now.
const HANDLING := [["Zwykle", "Arcade"], ["Realnie", "Grounded"]]
## Phase 0.2: the city's chattiness (settings.gd `chatter`, chatter.gd GAPS).
const CHATTER := [["Mało", "Quiet"], ["Średnio", "Some"], ["Dużo", "Lots"]]
## Settings rows (F 2026-11-14): the car's collision answer (settings.gd `collide`, collide_rules.gd
## PRESETS: v1, soft, mid, firm), short words like the handling's.
const COLLIDE := [["Klasyka", "Classic"], ["Miękko", "Soft"], ["Średnio", "Medium"], ["Twardo", "Firm"], ["Stare średnio", "Old medium"]]
## The mission arrow (F 2026-12-03, settings.gd `arrow`, access.gd ARROW_*): the road route, straight
## at the target, none (the third option is ON_OFF's "Wył." / "Off", added where the row is built, so
## the Polish words stay inside the architecture check's band).
const ARROW := [["Trasa", "Route"], ["Prosto", "Straight"]]
const LEVELS := [["master", "Głośność", "Volume"], ["music", "Radio", "Radio"], ["effects", "Efekty", "Effects"]]

## Loop 2e: pixels per point and the safe area in pixels (from the HUD, screen_points.gd).
var pt := 1.0
var safe := Rect2():
	set(value):
		safe = value
		if is_instance_valid(_feedback):
			_feedback.safe = value
		_fit()
## The RAPORT button on the sound page (the error trap, TD-14): our own debug builds have it,
## testers' builds do not (F, 2026-11-12).
var report_on := OS.is_debug_build()
## The DEV page was opened in this run (`_dev_tap`).
var dev_on := false
var _dev_taps := 0
var _dev_tap_ms := -100000
## The smallest touch target in pixels (44 pt).
var touch := 132.0
var _card: PanelContainer
var _groups := {}
## Fix 3b: each segment row's lit option (key -> index), as `_select` last set it; a tap on it is no change.
var _lit := {}
var _bars := {}
var _values := {}
## G16: stepped sliders (traffic): key -> bar; the chosen step is in `_values`.
var _stepbars := {}
## F 2026-12-14 ("Keep, but say why"): the DEV driving rows (feel_tune.gd) are locked while a mission or
## race runs (and reset when one starts); this note at the top of DEV → Driving says so then (state
## key `feel_locked`, main.gd `_settings_state`), so a slider that springs back isn't a mystery.
var feel_lock_note: Label = null
var _say_pl: Label
var _say_en: Label
var _tabs: Array[Button] = []
var _pages: Array[Control] = []
var _tab := 0
var _built := false
## Loop G1: the level Auto picked on this device (the state's "auto", in English), shown under
## the Auto button.
var _auto_name := "High"
## Where the player is, for the feedback card (main.gd `_settings_state` "where").
var _where := ""
var _feedback: Feedback
## Loop MW-1: the notebook (notebook.gd; set before the panel first opens), its page, the
## card's title and line under it (they say MOJA WARSZAWA on the notebook's tab), the
## settings pages' size and a --notebook= target to show.
var notebook: Node
var notebook_page: Control
## Loop MW-6: the notebook page's extra sections (egg_book.gd, tape.gd, fotka.gd), set before the
## panel first opens.
var notebook_eggs: Node
var notebook_tape: Node
var notebook_kadr: Node
## The napkin (napkin.gd), the notebook page's LISTA section once chapter 1 has handed it over.
var notebook_napkin: Node
var _title: Label
var _subtitle: Label
## Screens v3: the page's ticket and its foot row (the version, PRZYWRÓĆ DOMYŚLNE).
var _sheet: PanelContainer
var _foot: Control
var _subtitle_en: Label
var _settings_size := Vector2.ZERO
var _body: Control
var _target := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	get_viewport().size_changed.connect(_fit)


func _px(points: float) -> int:
	return maxi(1, roundi(points * pt))


func _build() -> void:
	_built = true
	touch = _px(UiKit.TOUCH)
	if not safe.has_area():
		safe = Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size)
	var shade := ColorRect.new()
	shade.color = UiKit.GAME_SCRIM  # screens v3 (mock 8): the city dimmed to about a third
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	# A tap beside the card closes it.
	shade.gui_input.connect(func(e: InputEvent):
		if _main_press(e):
			close())
	add_child(shade)

	# Screens v3 (mock 8): the head row (title, the tabs' pill, a round ✕) stands on the dim; the
	# page below it is one v3 ticket (`_sheet`), the version line at its foot.
	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_card.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_card)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", ceili(UiKit.GAP * pt))
	_card.add_child(rows)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", _px(UiKit.PAD))
	rows.add_child(head)
	var titles := VBoxContainer.new()
	titles.add_theme_constant_override("separation", 0)
	titles.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	titles.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(titles)
	# Loop MW-1: the line under the title in two (Polish over English), and the column as wide as
	# MOJA WARSZAWA (the notebook tab's title, at T_NOTES): the fifth tab fits a 375 pt phone.
	_title = _text(Lang.pick("USTAWIENIA", "SETTINGS"), TITLE_PT, INK)
	var title_font := FontVariation.new()
	title_font.base_font = UiKit.title_font()
	title_font.spacing_glyph = _px(UiKit.TITLE_TRACKING)
	_title.custom_minimum_size.y = touch
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.add_theme_font_override("font", title_font)
	_subtitle = _text(Lang.pick("Gra wstrzymana", "Game paused"), T_SUB, SUB)
	# The version under the title; seven taps on it open the DEV page.
	_subtitle.name = "version"
	# The build number made the line longer (fix 3a): it is cut, never widens the head row.
	_subtitle.clip_text = true
	_subtitle.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_subtitle_en = _text("", T_LABEL, SUB)
	_subtitle_en.visible = false
	titles.add_child(_title)
	titles.add_child(_subtitle_en)
	titles.custom_minimum_size.x = UiKit.GAME_TITLE * pt if _wide() else 0.0
	var tabbar := _pill()
	tabbar.name = "tabbar"
	tabbar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var tab_scroll := ScrollContainer.new()
	tab_scroll.follow_focus = true
	tab_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_scroll.custom_minimum_size.y = touch
	tab_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	tab_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	head.add_child(tab_scroll)
	tab_scroll.add_child(tabbar)
	var tabrow := HBoxContainer.new()
	tabrow.add_theme_constant_override("separation", 0)
	tabbar.add_child(tabrow)
	for i in TABS.size():
		var b := _pill_button(Lang.pick(TABS[i][0], TABS[i][2]), TAB_PT, UiKit.TAB_TRACKING)
		if _wide():
			b.custom_minimum_size.x = UiKit.GAME_WIDTHS.tabs[i] * pt
		b.name = "tab_%s" % TABS[i][1]
		b.pressed.connect(set_page.bind(String(TABS[i][1])))
		tabrow.add_child(b)
		_tabs.append(b)
	var x := UiKit.icon_button("close", pt)
	x.name = "close"
	x.pressed.connect(close)
	head.add_child(x)

	_sheet = PanelContainer.new()
	_sheet.name = "sheet"
	var pad := StyleBoxEmpty.new()
	pad.content_margin_left = 14.0 * pt
	pad.content_margin_right = 14.0 * pt
	pad.content_margin_top = UiKit.PAD * pt
	pad.content_margin_bottom = 0.0
	_sheet.add_theme_stylebox_override("panel", pad)
	_sheet.draw.connect(func() -> void: UiKit.draw_sheet(_sheet, _sheet.size, pt, true))
	rows.add_child(_sheet)
	var sheet_rows := VBoxContainer.new()
	sheet_rows.add_theme_constant_override("separation", 0)
	_sheet.add_child(sheet_rows)
	var body := Control.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet_rows.add_child(body)
	_body = body
	# The foot: the version (seven taps open DEV) on the left, PRZYWRÓĆ DOMYŚLNE on OGÓLNE's right.
	_foot = Control.new()
	_foot.name = "foot"
	_foot.custom_minimum_size.y = _px(UiKit.GAME_FOOT)
	_foot.draw.connect(func() -> void:
		_foot.draw_rect(Rect2(0, UiKit.GAME_RULE_Y * pt, _foot.size.x, pt), UiKit.LINE))
	sheet_rows.add_child(_foot)
	_subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_subtitle.add_theme_font_override("font", UiKit.font_for(500))
	_subtitle.position = UiKit.GAME_BUILD.position * pt
	_subtitle.size = UiKit.GAME_BUILD.size * pt
	_foot.add_child(_subtitle)
	var build_tap := Control.new()
	build_tap.name = "build_tap"
	build_tap.position = UiKit.GAME_BUILD_HIT.position * pt
	build_tap.size = UiKit.GAME_BUILD_HIT.size * pt
	build_tap.gui_input.connect(func(e: InputEvent) -> void:
		if _main_press(e):
			dev_tap())
	_foot.add_child(build_tap)

	# STEROWANIE · Controls, the first tab (UX critique step 6, F's go 2026-12-22: changing the steering
	# is what players open Settings for): the steering, the handling, the lane assist and the hands.
	var drive := _page(body, 2)
	# F 2026-11-22: the feedback button stands at the very top of the first tab, gold and full width
	# with its own words, so a tester finds it without looking (feedback.gd).
	var feedback := _say_words("feedback_action")
	var feedback_button := _word_button(feedback[0], feedback[1])
	feedback_button.name = "feedback"
	_game_action(feedback_button, true)
	feedback_button.pressed.connect(_open_feedback)
	drive[0].add_child(feedback_button)
	_heading(drive[0], "Sterowanie", "Controls")
	_segments(drive[0], "pads", PADS)
	_say_pl = _text("", T_SUB, SUB)
	_say_en = _text("", T_SUB, SUB)
	for l in [_say_pl, _say_en]:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.y = UiKit.GAME_HINT_H * pt
		l.add_theme_font_override("font", UiKit.font_for(500))
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		drive[0].add_child(l)
	# H1 (F 2026-11-22): one slider for the handling, calm on the left, sharp on the right; the
	# slides only open on its last third (car.gd set_character).
	# The ends' words sit under the name inside the row (the column is full since the feedback button).
	_level(drive[0], "character", "Charakter jazdy", "Handling", 70.0, ["spokojnie → ostro", "calm → sharp"])
	# F 2026-11-22: the lane assist is a player setting, not a DEV one (key "lane_assist", settings.gd).
	_heading(drive[1], "Asysta pasa", "Lane assist")
	_segments(drive[1], "lane_assist", ON_OFF)
	_heading(drive[1], "Dla leworęcznych", "Left-handed: pedals on the left")
	_segments(drive[1], "left_handed", ON_OFF)
	_heading(drive[1], "Wibracje", "Vibration")
	_segments(drive[1], "vibration", ON_OFF)
	# GRA · Game: the city itself. F 2026-12-14: „Pora roku", Zima puts snow on the city and on the road
	# (weather.gd set_season, key "season"); the time of day is on DEV (the game runs its own clock).
	var world := _page(body, 2)
	_heading(world[0], "Pora roku", "Season")
	_segments(world[0], "season", SEASON)
	_heading(world[0], "Pogoda", "Weather")
	_segments(world[0], "weather", WEATHER)
	for row: Array in [["Ruch uliczny", "Traffic", "traffic", TRAFFIC], ["Rywale", "Race rivals", "rivals", RIVALS]]:
		var name_label := _text(Lang.pick(row[0], row[1]), ROW_PT, INK)
		UiKit.leading(name_label, ROW_PT, pt, UiKit.GAME_HINT_H, 600)
		name_label.custom_minimum_size.y = UiKit.GAME_HINT_H * pt
		world[1].add_child(name_label)
		_steps(world[1], row[2], row[3], 100.0)
	# Obraz · Picture: the camera angle and colours; Quality; the photo mode. (Frame rate and
	# Piksel/Pełny went to DEV in step 3.) 2026-11-01 (F): the Style picker is gone; 2026-11-22 (F):
	# the Retro filter too. The Camera row uses FollowCamera.CAMERA_CHOICES, key "angle".
	# Screens v3: one setting a row (a name, its pill on the right); two in a row overflowed a 667 pt phone.
	# Each button stands by the row it belongs to and the three volumes share the last: a fifth row ran off
	# the foot of a small phone.
	var picture := _rows(body, [1, 2, 2, 3])
	_heading(picture[0], "Kamera", "Camera")
	_segments(picture[0], "angle", ANGLE)
	# F (2026-11-15): the colour look (grades.gd SETTING, key "grade"), under it.
	_heading(picture[1], "Kolory", "Colours")
	_segments(picture[1], "grade", GRADE)
	# Two pickers in one row: narrower buttons (still over 44 pt) keep the card's width.
	# Step 4: the preset (Auto, Battery, Best, or Custom) and WIĘCEJ for the level, the frame
	# rate and Piksel/Pełny (the advanced page, built below).
	_heading(picture[3], "Obraz", "Quality")
	var preset := PRESET.duplicate(true)
	preset[0] = _auto_words()
	_segments(picture[3], "preset", preset)
	for i in _groups["preset"].size():
		var pb: Button = _groups["preset"][i]
		for c in pb.pressed.get_connections():
			pb.pressed.disconnect(c["callable"])
		pb.pressed.connect(_pick_preset.bind(i))
	var advanced := _word_button("WIĘCEJ", "MORE")
	advanced.name = "advanced"
	advanced.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	advanced.pressed.connect(show_advanced)
	picture[4].add_child(advanced)
	# Loop MW-6: the photo mode (fotka.gd), from the pause card. (The overlay and TEST are on DEV.)
	var photo := _word_button("FOTKA", "PHOTO")
	photo.name = "fotka"
	photo.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	photo.pressed.connect(func():
		close()
		changed.emit("fotka", 1))
	picture[2].add_child(photo)
	# The volumes: a bar each, tapped or dragged (the pad steps it), no − and + (three share the row).
	for i in LEVELS.size():
		var cell := picture[5 + i]
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_level(cell, LEVELS[i][0], LEVELS[i][1], LEVELS[i][2], 90.0, [], false)
	# DOSTĘP · Access (access.gd).
	# A third column for the stand's auto-pour (kebab_stand.gd): a fourth row would make the page too tall.
	# Screens v3: two columns of rows (a name, its switch on the right), as OGÓLNE.
	var access := _page(body, 2)
	for col in access:
		col.add_theme_constant_override("separation", ceili(ACCESS_GAP * pt))
	_heading(access[0], "Duży tekst", "Larger text (after restart)")
	_segments(access[0], "text_large", ON_OFF)
	_heading(access[0], "Spokojny obraz", "Calm: no flashing or shaking")
	_segments(access[0], "calm", ON_OFF)
	_heading(access[0], "Kolory dla daltonistów", "Colour-safe markers")
	_segments(access[0], "color_safe", ON_OFF)
	_heading(access[0], "Pomoc przy zatrzymaniu", "Stop assist at pick-ups")
	_segments(access[0], "stop_assist", ON_OFF)
	var auto_pour: Array = KebabStand.say("setting_auto_pour")
	_heading(access[1], str(auto_pour[0]), str(auto_pour[1]))
	_segments(access[1], "auto_pour", ON_OFF)
	_heading(access[1], "Kierunek", "Mission arrow")
	_segments(access[1], "arrow", ARROW + [ON_OFF[0]])
	var hints: Array = Dialogue.words("settings", "nav_hints")
	_heading(access[1], str(hints[0]), str(hints[1]))
	_segments(access[1], "nav_hints", [Dialogue.words("settings", "nav_quiet"), Dialogue.words("settings", "nav_balanced"), Dialogue.words("settings", "nav_clear")])

	# OGÓLNE · General (step 3; screens v3 mock 8: rows with a line under each, switches on the
	# right, the pages as links „OTWÓRZ ›").
	var general := _page(body, 2)
	_heading(general[0], "Język", "Language", _say_words("d_lang"))
	_segments(general[0], "lang", [["Polski", "Polski"], ["English", "English"]])
	# Onboarding phase 2's tips switch, here as a row (the How to play page keeps its own).
	_heading(general[0], _say_words("t_tips")[0], _say_words("t_tips")[1], _say_words("d_tips"))
	_segments(general[0], "tips_row", ON_OFF)
	# The beta's play stats (play_stats.gd, docs/STATS.md, F 2026-11-15): anonymous counts, on by
	# default, off here at once (settings.gd `stats`, key "stats").
	_heading(general[0], "Anonimowa statystyka", "Anonymous stats", _say_words("d_stats"))
	_segments(general[0], "stats", ON_OFF)
	# Step 5 (F 2026-11-23): one way back to the defaults, two taps like NOWA GRA (main.gd "defaults";
	# the language, the stats and DEV stay as they are). Screens v3: red words at the foot's right.
	_defaults_button = _word_button("PRZYWRÓĆ DOMYŚLNE", "RESTORE DEFAULTS")
	_defaults_button.name = "defaults"
	_link_look(_defaults_button, UiKit.ALERT)
	_defaults_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	_defaults_button.pressed.connect(_on_defaults_pressed)
	# DEMO 3j: the credits and licences (credits.gd), and the tips, pages of their own opened from
	# here; onboarding phase 2 (13 Dec): JAK GRAĆ (`show_howto`) first.
	_link(general[1], "howto", _say_words("t_howto"), _say_words("d_howto"), _say_words("b_open"), show_howto)
	# The error trap (tech-debt TD-14): this run's errors and last lines onto the clipboard
	# (main.gd). Only in our own debug builds (`report_on`).
	if report_on:
		_link(general[1], "report", _say_words("t_report"), _say_words("d_report"), ["RAPORT", "REPORT"], func():
			close()
			changed.emit("report", 1))
	_link(general[1], "credits", ["Licencje", "Credits"], _say_words("d_credits"), _say_words("b_show"), show_credits)
	_link(general[1], "tips", ["Porady", "Tips"], _say_words("d_tips_page"), _say_words("b_show"), show_tips)
	# The two that wipe something stand together at the foot, in red words, each tapped twice.
	var wipe := HBoxContainer.new()
	wipe.add_theme_constant_override("separation", ceili(UiKit.GAP * pt))
	general[0].add_child(wipe)
	_new_game_button = _word_button("NOWA GRA", "NEW GAME")
	_new_game_button.name = "new_game"
	_link_look(_new_game_button, UiKit.ALERT_TEXT)
	_new_game_button.pressed.connect(_on_new_game_pressed)
	wipe.add_child(_new_game_button)
	wipe.add_child(_defaults_button)
	# Android safety (2026-12-22): a NEW GAME taken by mistake can be undone (wallet.gd `restore_previous`);
	# the row shows only while a previous game is kept.
	var previous := _say_words("previous_game")
	_previous_button = _word_button(previous[0], previous[1])
	_previous_button.name = "previous_game"
	_game_action(_previous_button)
	_previous_button.pressed.connect(_on_previous_pressed)
	_previous_button.visible = false
	general[0].add_child(_previous_button)

	var dev := _dev_page(body)

	# Bound the shared viewport before sizing pages. Tall or wide bodies scroll independently.
	var margins := 2.0 * (UiKit.HUD_EDGE + UiKit.R_TICKET)
	var reserved := UiKit.TOUCH + UiKit.GAP + UiKit.PAD + UiKit.GAME_FOOT + 2.0 * UiKit.GAP
	# Never shorter than two rows: a screen too small for the reserved header and footer still scrolls
	# its pages (and the pad's focus brings each row into view) instead of a page a few pixels tall.
	_settings_size = Vector2(safe.size.x - margins * pt, maxf(2.0 * UiKit.TOUCH * pt, minf(UiKit.GAME_BODY_H * pt, safe.size.y - reserved * pt))).floor()
	body.custom_minimum_size = _settings_size
	for i in _pages.size():
		if _pages[i] == dev:
			dev.size = _settings_size
			dev.custom_minimum_size = _settings_size
		else:
			_scroll_page(body, i)
	# Loop MW-1: the notebook's page, sized on its own (the settings tabs keep their size).
	notebook_page = NotebookPage.new()
	notebook_page.name = "notebook"
	notebook_page.pt = pt
	notebook_page.book = notebook
	notebook_page.eggs = notebook_eggs
	notebook_page.tape = notebook_tape
	notebook_page.kadr = notebook_kadr
	notebook_page.napkin = notebook_napkin
	body.add_child(notebook_page)
	_pages.append(notebook_page)
	notebook_page.size = notebook_page.custom_minimum_size
	_credits_page(body)
	_tips_page(body)
	_advanced_page(body)
	_scroll_page(body, ADVANCED_PAGE)
	_howto_page(body)
	if _pages.size() != PAGES.size() or _pages[DEV_PAGE] != dev:
		push_error("settings_panel: %d pages built for the %d PAGES names" % [_pages.size(), PAGES.size()])
	if _target != "":
		notebook_page.show_target(_target)
	set_tab(_tab)


## Settings → Język: the panel is made again in the chosen language (hud.gd `language_changed`),
## on the tab that was open, with the values in `state`.
func rebuild(state: Dictionary) -> void:
	if not _built:
		return
	var was_visible := visible
	if _feedback != null and _feedback.visible:
		_feedback.close()
	_feedback = null
	for c in get_children():
		remove_child(c)
		c.queue_free()
	_groups.clear()
	_bars.clear()
	_values.clear()
	_stepbars.clear()
	_tabs.clear()
	_pages.clear()
	_disarm_confirms()
	_built = false
	_build()
	_built = true
	sync(state)
	if _tab == HOWTO_PAGE:
		_fill_howto()
		(_pages[HOWTO_PAGE] as ScrollContainer).scroll_vertical = 0
	visible = was_visible
	set_tab(_tab)
	_fit()
	if Gamepad.in_use():
		pad_focus()


## Scrolling the body keeps the header, footer and control sizes fixed on short devices.
func _scroll_page(body: Control, i: int) -> void:
	var content := _pages[i]
	body.remove_child(content)
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.size = _settings_size
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	body.add_child(scroll)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	scroll.add_child(content)
	_pages[i] = scroll


## The reference widths apply where both columns fit.
func _wide() -> bool:
	return safe.size.x >= UiKit.GAME_WIDE * pt


## The two secondary actions split their row evenly, including while reset is armed.
func _game_action(b: Button, primary := false) -> void:
	b.custom_minimum_size = Vector2(touch, touch)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiKit.face(b, pt, UiKit.GOLD if primary else UiKit.FACE, Color.TRANSPARENT if primary else UiKit.LINE2, UiKit.R_CARD)
	var l := b.get_child(0).get_child(0) as Label
	l.custom_minimum_size.y = touch
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", UiKit.caps_font(600, UiKit.BUTTON_TRACKING, pt))
	l.add_theme_font_size_override("font_size", _px(UiKit.T_SUB if primary else UiKit.T_META))
	l.add_theme_color_override("font_color", UiKit.ON_GOLD if primary else INK)


## A page of the panel: `columns` columns side by side; returns the columns.
func _page(parent: Control, columns: int) -> Array[VBoxContainer]:
	var page := HBoxContainer.new()
	page.add_theme_constant_override("separation", _px(UiKit.GAME_COL_GAP))
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(page)
	_pages.append(page)
	var out: Array[VBoxContainer] = []
	for i in columns:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", ceili(UiKit.GAP * pt))  # screens v3: the rows' own lines part them
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL  # screens v3: the rows' lines run the column's width
		page.add_child(col)
		out.append(col)
	return out


## Loop G1: a page of rows, row i with `cells[i]` cells side by side (the columns' spacing);
## returns the cells in order.
func _rows(parent: Control, cells: Array[int]) -> Array[VBoxContainer]:
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", ceili(UiKit.GAP * pt))
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(page)
	_pages.append(page)
	return _cells(page, cells)


## The rows of `_rows` in `page` (a page already made, or a DEV group's section), not a page of its own.
func _cells(page: Control, cells: Array[int]) -> Array[VBoxContainer]:
	var out: Array[VBoxContainer] = []
	for n in cells:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", _px(24))
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		page.add_child(row)
		for i in n:
			var cell := VBoxContainer.new()
			cell.add_theme_constant_override("separation", ceili(UiKit.GAP * pt))
			row.add_child(cell)
			out.append(cell)
	return out


## The page called `key` (PAGES), or a page number as text ("4"); an unknown name opens the first tab.
static func page_of(key: String) -> int:
	if key.is_valid_int():
		return clampi(int(key), 0, PAGES.size() - 1)
	return maxi(0, PAGES.find(String(PAGE_ALIAS.get(key, key))))


## Shows the page called `key` (PAGES: game, picture, sound, access, general, dev, notebook, credits, tips).
func set_page(key: String) -> void:
	set_tab(page_of(key))


## The name of the page on show (PAGES).
func page() -> String:
	return PAGES[_tab]


## The index in `_tabs` (TABS) of the tab lit for page `i`, or -1 (the notebook has no tab).
func _tab_button(i: int) -> int:
	var key: String = PAGE_TAB.get(PAGES[i], PAGES[i])
	for k in TABS.size():
		if TABS[k][1] == key:
			return k
	return -1


## Shows page `i` of PAGES (set_page by name is the way in from outside).
func set_tab(i: int) -> void:
	# The pages past the tabs (credits, tips, DEV) can be asked for before the panel is built
	# (--settings-tab=credits/tips/dev); `_build` shows the page asked for. Opening DEV by any road turns it on.
	var to := clampi(i, 0, PAGES.size() - 1)
	if to != _tab:
		_disarm_confirms()  # an armed reset never waits on a page the player has left (Astra round 2)
	_tab = to
	if _tab == DEV_PAGE:
		dev_on = true
	if not _built:
		return
	var lit := _tab_button(_tab)
	for k in _pages.size():
		_pages[k].visible = k == _tab
	for k in _tabs.size():
		_tabs[k].set_pressed_no_signal(k == lit)
		_pill_ink(_tabs[k])
	# Loop MW-1: the notebook's tab has its own size and title.
	var on_notes := _tab == NOTEBOOK_TAB
	var on_credits := _tab == CREDITS_PAGE
	var on_tips := _tab == TIPS_PAGE or _tab == HOWTO_PAGE
	var on_dev := _tab == DEV_PAGE
	_body.custom_minimum_size = notebook_page.custom_minimum_size if on_notes else _settings_size
	_title.text = Lang.pick("MOJA WARSZAWA", "MY WARSAW") if on_notes else (Lang.pick("O GRZE", "ABOUT") if on_credits else ((Lang.pick(howto_word("title")[0], howto_word("title")[1]) if _tab == HOWTO_PAGE else Lang.pick("PORADY", "TIPS")) if on_tips else ("DEV" if on_dev else Lang.pick("USTAWIENIA", "SETTINGS"))))
	_title.add_theme_font_size_override("font_size", _px(T_NOTES if on_notes else TITLE_PT))
	_subtitle.text = _notes_count() if on_notes else (Lang.pick("licencje i autorzy", "credits and licences") if on_credits else "%s · %s" % [Lang.pick("Gra wstrzymana", "Game paused"), version()])
	_subtitle_en.text = ""
	if on_notes:
		notebook_page.queue_redraw()
	_fit()


## DEMO 3j: shows the credits and licences (DŹWIĘK → LICENCJE; any tab goes back).
func show_credits() -> void:
	set_tab(CREDITS_PAGE)
	if Gamepad.in_use():
		pad_focus()


## DEMO 3j: the credits page: credits.gd's sections in a column that scrolls (a finger drag or
## the pad), as big as the settings pages so the card keeps its size.
func _credits_page(body: Control) -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "credits_page"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size = _settings_size
	scroll.custom_minimum_size = _settings_size
	body.add_child(scroll)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", _px(4))
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.custom_minimum_size.x = _settings_size.x - 16.0 * pt
	scroll.add_child(col)
	for s in Credits.sections():
		_heading(col, s[0], s[1])
		for line in s[2]:
			var l := _text(Lang.split(String(line), " ‖ "), T_SUB, INK)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size.x = col.custom_minimum_size.x
			col.add_child(l)
	_pages.append(scroll)


## The game's version as the card shows it ("v0.1 (20)"): project.godot's version and the export's
## build number (play_stats.gd build_name without the commit; "(dev)" in a run with no stamp; fix 3a).
static func version() -> String:
	return "v%s" % PlayStats.build_name(PlayStats.BUILD_STAMP, false).trim_suffix(" (dev)")


## A tap on the version: the seventh in a row (each within DEV_TAP_GAP s) opens the DEV page, and
## once it was open in this run every tap does. True when it opened.
func dev_tap() -> bool:
	var now := Time.get_ticks_msec()
	_dev_taps = _dev_taps + 1 if now - _dev_tap_ms <= int(DEV_TAP_GAP * 1000.0) else 1
	_dev_tap_ms = now
	if not dev_on and _dev_taps < DEV_TAPS:
		return false
	_dev_taps = 0
	show_dev()
	return true


## Opens the DEV page. (Max quality, once Experimental behind DEV, is on Obraz for everyone since
## the perf thread, F 2026-11-20.)
func show_dev() -> void:
	dev_on = true
	if not _built:
		return
	set_tab(DEV_PAGE)
	if Gamepad.in_use():
		pad_focus()


## First hour step 6: the DEV page, our own A/B switches (the Fable critique's list). F 2026-12-12
## ("make the DEV menu really convenient, group it, maybe sub-menus"): the switches sit in four
## groups picked by a row of group buttons at the top, one group shown at a time: JAZDA (handling,
## collisions, zones, fences, snow, the driving feel tuning), KAMERA (view, angle, see-through
## window), WYGLĄD (time of day, the night look, Promo mode) and TESTY (the bench and grey boxes,
## the performance overlay, chattiness, the test device, the new start). The same keys as before,
## so main.gd and settings.gd keep them as ever; only where they sit changed.
const DEV_GROUPS := [["Jazda", "Driving"], ["Kamera", "Camera"], ["Wygląd", "Look"], ["Testy", "Tests"]]
## The DEV page's night look slider (grades.gd DEV_NIGHT order): the Settings look, the game
## candidates, the night reel's film looks.
const NIGHT_LOOK := [["Jak w Kolorach", "As in Colours"], ["N1 jaśniej", "N1 brighter"], ["Księżyc", "Moon"],
	["Księżyc + rzeka", "Moon + river"], ["Film: 2:00", "Film: 2 a.m."], ["Film: deszcz", "Film: cold rain"],
	["Film: sód", "Film: sodium"]]
## The group on show (session only); the group sections and their buttons, in DEV_GROUPS order.
var dev_group := 0
var _dev_sections: Array[Control] = []
var _dev_group_buttons: Array[Button] = []


func _dev_page(body: Control) -> Control:
	# Settings redesign step 3: DEV is a tab, so it scrolls inside the settings pages' size (it had
	# grown wider and taller than a 375 pt phone); two settings a row.
	var scroll := ScrollContainer.new()
	scroll.name = "dev_page"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true  # the pad's focus brings the rows below into view
	body.add_child(scroll)
	_pages.append(scroll)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", _px(10))
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll.add_child(page)
	var bar := HFlowContainer.new()  # screens v3: the groups wrap on a narrow phone
	bar.name = "dev_groups"
	bar.add_theme_constant_override("h_separation", ceili(UiKit.GAP * pt))
	bar.add_theme_constant_override("v_separation", ceili(UiKit.GAP * pt))
	page.add_child(bar)
	_dev_sections.clear()
	_dev_group_buttons.clear()
	for g in DEV_GROUPS.size():
		var b := _word_button(DEV_GROUPS[g][0], DEV_GROUPS[g][1])
		b.name = "dev_group_%d" % g
		b.toggle_mode = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(show_dev_group.bind(g))
		bar.add_child(b)
		_dev_group_buttons.append(b)
		var section := VBoxContainer.new()
		section.name = "dev_section_%d" % g
		section.add_theme_constant_override("separation", ceili(UiKit.GAP * pt))
		section.mouse_filter = Control.MOUSE_FILTER_IGNORE
		page.add_child(section)
		_dev_sections.append(section)
	# JAZDA
	feel_lock_note = _text(Lang.pick("Strojenie, Czucie jazdy i Zima: zablokowane w trakcie misji, wracaja do Gry na jej starcie",
			"Tuning, Driving feel and Winter: locked during a mission or race, back to Game when one starts"), T_SUB, ACCENT)
	feel_lock_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feel_lock_note.visible = false
	_dev_sections[0].add_child(feel_lock_note)
	var drive := _cells(_dev_sections[0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1])  # screens v3: a row each (DEV scrolls)
	_heading(drive[0], "Prowadzenie", "Handling")
	_segments(drive[0], "handling", HANDLING)
	_heading(drive[1], "Zderzenia", "Collisions")
	_segments(drive[1], "collide", COLLIDE)
	_heading(drive[2], "Strefy 20 km/h", "20 km/h zones")
	_segments(drive[2], "zones", ON_OFF)
	_heading(drive[3], "Łamliwe płoty", "Smashable fences")
	_segments(drive[3], "soft_fences", ON_OFF)
	# F 2026-12-11 (the driving rethink, "As planned"): drive a snowy road before the snow look exists
	# (weather.gd `snow`: grip, the tail swing, the trail, the town's traffic; session only).
	_heading(drive[4], "Śnieg na drodze", "Snowy roads")
	_segments(drive[4], "snow_road", ON_OFF)
	# The driving feel rethink PR 1 (F 2026-12-10): „Strojenie jazdy", the new speed curve, steering and
	# nitro to feel on the phone (feel_tune.gd; session only, step 0 is today's car).
	_heading(drive[5], "Strojenie: 0-100 km/h", "Tuning: 0-100 km/h")
	_steps(drive[5], "feel_speed", FeelTune.options("feel_speed"), 200.0)
	_heading(drive[6], "Strojenie: kierownica", "Tuning: steering")
	_steps(drive[6], "feel_turn", FeelTune.options("feel_turn"), 200.0)
	_heading(drive[7], "Strojenie: nitro", "Tuning: nitro")
	_steps(drive[7], "feel_nitro", FeelTune.options("feel_nitro"), 200.0)
	# F 2026-12-13 (the controls + camera plan, "I like the idea"): „Czucie jazdy", the first phone
	# trial of the Classic-driving changes, one by one and together (feel_tune.gd TRIAL; session only).
	_heading(drive[8], "Czucie jazdy", "Driving feel")
	_steps(drive[8], "feel_trial", FeelTune.options("feel_trial"), 420.0)
	# The winter plan v2, part B (F 2026-12-22): how far Realnie's tail steps out on snow (feel_tune.gd SNOW).
	_heading(drive[9], "Zima: poślizg (Realnie)", "Winter: slide (Realnie)")
	_steps(drive[9], "feel_snow", FeelTune.options("feel_snow"), 420.0)
	# KAMERA
	var cam := _cells(_dev_sections[1], [1, 2, 2])
	# F 2026-12-22: the low chase behind the car and the driver's own view, to try (eye_view.gd).
	_heading(cam[0], "Widok z ulicy (test)", "Street view (test)")
	_segments(cam[0], "street_cam", STREET_CAM)
	_heading(cam[1], "Kamera za autem", "Camera follows the car")
	_segments(cam[1], "camera", CAMERA)
	# F 2026-11-17: the camera view (follow_camera.gd VIEW_*): the game's, top-down, aerial.
	_heading(cam[2], "Widok kamery", "Camera view")
	_segments(cam[2], "camera_view", CAMERA_VIEW)
	# F 2026-12-03 ("a slider from almost 0 degrees to the top view, to try the options"): the camera's
	# angle in 5° steps (follow_camera.gd TEST_PITCHES, then top-down) and the see-through window's
	# size round the car (GHOST_SCALES), to find the view where a car behind a wall stays readable.
	var angles: Array = []
	for a: float in FollowCamera.TEST_PITCHES:
		angles.append(["%d°" % roundi(a), "%d°" % roundi(a)])
	angles.append(["Z góry", "Top"])
	_heading(cam[3], "Kąt kamery (test)", "Camera angle (test)")
	_steps(cam[3], "dev_pitch", angles, 200.0)  # 200 pt fits a cell on a 375 pt phone (as traffic)
	var windows: Array = []
	for s: float in FollowCamera.GHOST_SCALES:
		windows.append(["×%s" % str(s), "×%s" % str(s)])
	_heading(cam[4], "Okno przez budynki (test)", "See-through window (test)")
	_steps(cam[4], "ghost", windows, 200.0)
	# WYGLĄD
	var look := _cells(_dev_sections[2], [1, 1, 1])
	# Settings redesign step 3 (F 2026-11-23): the time of day (the game runs its own clock, F
	# 2026-11-19, so this is a tester's jump). (Piksel/Pełny and the frame rate: OBRAZ → ZAAWANSOWANE.)
	_heading(look[0], "Pora dnia", "Time of day")
	_segments(look[0], "time", TIME)
	_groups["time"][3].visible = false  # F 2026-11-19: no Live, the game runs its own clock (time_of_day.gd)
	# F 2026-12-12: the night research's looks to see in the game (grades.gd NIGHT_LOOKS; session only,
	# step 0 is the Colours setting's look). They change only the night: pick Noc above to see them.
	_heading(look[1], "Wygląd nocy (test)", "Night look (test)")
	_segments(look[1], "night_look", NIGHT_LOOK)
	# Two rows: the game's candidates, then the reel's film looks (grades.gd DEV_NIGHT: 4 and 3).
	var film_row := HBoxContainer.new()
	film_row.add_theme_constant_override("separation", ceili(UiKit.GAP * pt))
	look[1].add_child(film_row)
	for i in range(4, NIGHT_LOOK.size()):
		var b: Button = _groups["night_look"][i]
		b.reparent(film_row)
	# F 2026-11-20: Promo Mode (promo_mode.gd): framing tools for the trailer and the Reels.
	_heading(look[2], "Tryb promo", "Promo mode")
	_segments(look[2], "promo", ON_OFF)
	# TESTY
	var tests := _cells(_dev_sections[3], [1, 2, 2])
	_heading(tests[0], "Licznik wydajności", "Performance overlay")
	var perf_row := HFlowContainer.new()  # the tests wrap: in one row the last ones stood off a phone's screen
	for gap: String in ["h_separation", "v_separation"]:
		perf_row.add_theme_constant_override(gap, ceili(UiKit.GAP * pt))
	tests[0].size_flags_horizontal = Control.SIZE_EXPAND_FILL
	perf_row.name = "dev_tests"
	tests[0].add_child(perf_row)
	_segments(perf_row, "perf", ON_OFF)
	# Loop 2b: a minute on the bench route, then a result card to copy (main.gd).
	var bench := _word_button("TEST", "BENCH")
	bench.name = "bench"
	bench.pressed.connect(func():
		close()
		changed.emit("bench", 1))
	perf_row.add_child(bench)
	# Bokiem na Narodowym's practice (drift_stadium.gd) without the quest, to try the car on a phone.
	var drift := _word_button("BOKIEM", "DRIFT")
	drift.name = "drift"
	drift.pressed.connect(func():
		close()
		changed.emit("drift", 1))
	perf_row.add_child(drift)
	# Open Space Grand Prix's grey box (chair_race.gd, docs/design/chair-race.md): the office-chair race,
	# so F can hold it on the phone before the Spire's door exists.
	var chairs := _word_button("KRZESŁA", "CHAIRS")
	chairs.name = "chairs"
	chairs.pressed.connect(func():
		close()
		changed.emit("chairs", 1))
	perf_row.add_child(chairs)
	# Closed-city racing's test version (closed_race.gd): two laps round the Palace, the streets shut.
	var track := _word_button("TOR", "TRACK")
	track.name = "closed_race"
	track.pressed.connect(func():
		close()
		changed.emit("closed_race", 1))
	perf_row.add_child(track)
	var river_words := Dialogue.words("settings", "river_race")
	var river := _word_button(river_words[0], river_words[1])
	river.name = "river_race"
	river.pressed.connect(func() -> void:
		close()
		river_race_requested.emit())
	perf_row.add_child(river)

	# ... and its pilot from behind the car: a lap past Hala Koszyki between barriers, and the same lap
	# from above, to compare (F 2026-12-23).
	var koszyki := _word_button("KOSZYKI", "KOSZYKI")
	koszyki.name = "closed_race_koszyki"
	koszyki.pressed.connect(func():
		close()
		changed.emit("closed_race", 2))
	perf_row.add_child(koszyki)
	var koszyki_above := _word_button("KOSZYKI Z GÓRY", "KOSZYKI FROM ABOVE")
	koszyki_above.name = "closed_race_koszyki_above"
	koszyki_above.pressed.connect(func():
		close()
		changed.emit("closed_race", 3))
	perf_row.add_child(koszyki_above)
	# The rally stage on Karowa (rally.gd), from behind the car and from above, to compare (F 2026-12-25).
	for v: Array in [[1, "RAJD", "RALLY"], [2, "RAJD KAMERA MIASTA", "RALLY CITY CAMERA"]]:
		var stage := _word_button(v[1], v[2])
		stage.name = "rally_%d" % v[0]
		stage.pressed.connect(func():
			close()
			changed.emit("rally", v[0]))
		perf_row.add_child(stage)
	# The timed boar round-up by the Palace (boar_rush.gd), for F to try (2026-12-26).
	var boars := _word_button("DZIKI", "BOARS")
	boars.name = "boar_rush"
	boars.pressed.connect(func():
		close()
		changed.emit("boar_rush", 1))
	perf_row.add_child(boars)
	# The portable toilets on Wisłostrada (toilet_run.gd), the test: F drives it before the whole mission is built (2026-12-26).
	var toilets := _word_button("KIBELKI", "TOILETS")
	toilets.name = "toilets"
	toilets.pressed.connect(func():
		close()
		changed.emit("toilets", 1))
	perf_row.add_child(toilets)
	# Latarnik's rainy night drive (tour.gd, data/night_tour.json), part 1: F drives it before the ending is built (2026-12-26).
	var night := _word_button("NOCNA TRASA", "NIGHT TOUR")
	night.name = "night_tour"
	night.pressed.connect(func():
		close()
		changed.emit("night_tour", 1))
	perf_row.add_child(night)
	_heading(tests[1], "Gadatliwość miasta", "City chattiness")
	_segments(tests[1], "chatter", CHATTER)
	# Circle Back (chair_race.gd, scripts/chair3d/): the Spire's lift offers floor 38, the 3D race, beside 45.
	_heading(tests[1], "Krzesła 3D", "Chairs 3D")
	_segments(tests[1], "chairs_3d", ON_OFF)
	for b: Button in _groups["chairs_3d"]:
		b.custom_minimum_size.x = touch * 1.05
	# The street races' starts (closed_race.gd): off for everybody until F says otherwise (2026-12-24).
	_heading(tests[1], "Dodatkowe wyścigi na mapie", "Extra races on the map")
	_segments(tests[1], "race_spots", ON_OFF)
	# Stats thread 2026-11-21: the tester's own phone, so the anonymous stats can leave it out.
	_heading(tests[2], "Urządzenie testowe", "Test device (stats)")
	_segments(tests[2], "test_device", ON_OFF)
	# F 2026-11-26: the new opening (tajny_klient.gd) instead of the guide, on a fresh save from the next launch.
	_heading(tests[3], "Tajny klient (nowy start)", "Secret customer (new start)")
	_segments(tests[3], "tajny", ON_OFF)
	_heading(tests[4], "Padel 3D", "3D padel")
	_segments(tests[4], "padel_3d", AUTO_OFF_ON)
	# Turning it off previews the old tasting in the mission. GRAJ previews 2.0 at once.
	_heading(tests[4], "Degustacja 2.0", "Tasting 2.0")
	var tasting_row := HBoxContainer.new()
	tasting_row.add_theme_constant_override("separation", ceili(UiKit.GAP * pt))
	tests[4].add_child(tasting_row)
	_segments(tasting_row, "tasting2", ON_OFF)
	var taste := _word_button("GRAJ", "PLAY")
	taste.name = "tasting2_play"
	taste.pressed.connect(func():
		close()
		changed.emit("tasting2_play", 1))
	tasting_row.add_child(taste)
	for key: String in ["camera", "zones", "soft_fences", "perf", "promo", "test_device", "tajny", "tasting2", "padel_3d"]:
		for b: Button in _groups[key]:
			b.custom_minimum_size.x = touch * 1.05
	show_dev_group(dev_group)
	return scroll


## Shows DEV group `g` (DEV_GROUPS) and lights its button; the others' switches hide.
func show_dev_group(g: int) -> void:
	dev_group = clampi(g, 0, DEV_GROUPS.size() - 1)
	for k in _dev_sections.size():
		_dev_sections[k].visible = k == dev_group
		_dev_group_buttons[k].set_pressed_no_signal(k == dev_group)


## Settings redesign step 4: OBRAZ → ZAAWANSOWANE, the level (QUALITY, Max included), the frame
## rate and Piksel/Pełny, under the OBRAZ tab; any tab goes back.
func show_advanced() -> void:
	set_tab(ADVANCED_PAGE)
	if Gamepad.in_use():
		pad_focus()


func _advanced_page(body: Control) -> void:
	var adv := _rows(body, [1, 2])
	var page := _pages[_pages.size() - 1]
	page.name = "advanced_page"
	_heading(adv[0], "Poziom grafiki", "Graphics level")
	var quality := QUALITY.duplicate(true)
	if not Tiers.blocks_available():
		quality.pop_back()
	quality[0] = _auto_words()
	_segments(adv[0], "quality", quality)
	_heading(adv[1], "Klatki na sekundę", "Frame rate")
	_segments(adv[1], "fps", FPS)
	_heading(adv[2], "Obraz", "Image")
	_segments(adv[2], "image", IMAGE)
	page.size = _settings_size


## Step 4: a tap on a preset sets the level, the frame rate and the image together (main.gd applies
## each key as before); WŁASNE opens the advanced page.
func _pick_preset(i: int) -> void:
	if i >= PRESET_VALUES.size():
		_sync_preset()
		show_advanced()
		return
	var v: Array = PRESET_VALUES[i]
	for k in 3:
		var key: String = ["quality", "fps", "image"][k]
		if _chosen(key) != int(v[k]):
			_select(key, int(v[k]))
			changed.emit(key, int(v[k]))
	_sync_preset()


## The index of the lit button of `key`'s row, or -1.
func _chosen(key: String) -> int:
	var buttons: Array = _groups.get(key, [])
	for k in buttons.size():
		if (buttons[k] as Button).button_pressed:
			return k
	return -1


## Lights the preset the saved level, frame rate and image match, else WŁASNE.
func _sync_preset() -> void:
	if not _groups.has("preset"):
		return
	var now := [_chosen("quality"), _chosen("fps"), _chosen("image")]
	var at := PRESET_VALUES.find(now)
	_select("preset", at if at >= 0 else PRESET.size() - 1)


## First hour step 6: shows the tips (DŹWIĘK → PORADY; any tab goes back).
func show_tips() -> void:
	set_tab(TIPS_PAGE)
	if Gamepad.in_use():
		pad_focus()


## First hour step 6: the tips page, every loading tip (tips.json) in a column that scrolls, as big
## as the settings pages so the card keeps its size.
func _tips_page(body: Control) -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "tips_page"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size = _settings_size
	scroll.custom_minimum_size = _settings_size
	body.add_child(scroll)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", ceili(UiKit.GAP * pt))
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.custom_minimum_size.x = _settings_size.x - 16.0 * pt
	scroll.add_child(col)
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(TIPS_FILE))
	var tips: Array = (d as Dictionary).get("tips", []) if d is Dictionary else []
	for t: Dictionary in tips:
		var l := _text("•  " + Lang.pick(str(t.get("pl", "")), str(t.get("en", ""))), T_BODY, INK)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = col.custom_minimum_size.x
		col.add_child(l)
	_pages.append(scroll)


## Onboarding phase 2 (13 Dec, plan P3): JAK GRAĆ? / HOW TO PLAY, the controls and goals in four short
## sections for the scheme and pads in use now (filled each time it opens), with WSKAZÓWKI on/off and
## POWTÓRZ WSKAZÓWKI (the hints again at the next fitting moment; first10.gd and hints.gd act on them
## through `changed` "tips" / "tips_replay"). `tips_on` (first10.gd sets it): are the tips on now.
var tips_on := Callable()
var _howto: VBoxContainer
var _state := {}


## Explicit entry from Pause or General starts at the driving section.
func show_howto() -> void:
	_fill_howto()
	set_tab(HOWTO_PAGE)
	(_pages[HOWTO_PAGE] as ScrollContainer).scroll_vertical = 0
	if Gamepad.in_use():
		pad_focus()


func _howto_page(body: Control) -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "howto_page"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size = _settings_size
	scroll.custom_minimum_size = _settings_size
	body.add_child(scroll)
	_howto = VBoxContainer.new()
	_howto.add_theme_constant_override("separation", ceili(UiKit.GAP * pt))
	_howto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_howto.custom_minimum_size.x = _settings_size.x - 16.0 * pt
	scroll.add_child(_howto)
	_pages.append(scroll)


## The page's sections for the controls in use (static, for the check): [[heading pl, en], [line pl, en]...]...
## `scheme` settings.gd controls (1 Classic), `arrows` the pads (0 arrows, 1 slider), `follow` the
## camera turns with the car, `pad` a gamepad, `keys` a keyboard (no touch).
## tips.json "howto" line `id` as [pl, en] (a pad's {rt}/{lt} named).
static func howto_word(id: String) -> PackedStringArray:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(TIPS_FILE))
	var p: Dictionary = ((d as Dictionary).get("howto", {}) as Dictionary).get(id, {}) if d is Dictionary else {}
	return PackedStringArray([Gamepad.fmt(str(p.get("pl", ""))), Gamepad.fmt(str(p.get("en", "")))])


static func howto_sections(scheme: int, arrows: bool, follow: bool, pad: bool, keys: bool) -> Array:
	var l := func(id: String) -> Array: return Array(howto_word(id))
	var drive: Array = [l.call("h_drive")]
	if pad:
		drive.append(l.call("pad" if scheme == 1 else "pad_point"))  # Point/Fixed: the stick aims and drives
	elif keys:
		drive.append(l.call("keys" if scheme == 1 else "keys_point"))
	elif scheme != 1:
		drive.append(l.call("point"))
	else:
		drive.append(l.call("gas"))
		drive.append(l.call("arrows" if arrows else "slider"))
		drive.append(l.call("brake"))
	drive.append(l.call("slow_ring"))
	return [drive, [l.call("h_camera"), l.call("follow" if follow else "fixed")],
			[l.call("h_goal"), l.call("minimap"), l.call("quests"), l.call("phone")],
			[l.call("h_fly"), l.call("heli"), l.call("land")]]


func _fill_howto() -> void:
	if _howto == null:
		return
	for c in _howto.get_children():
		_howto.remove_child(c)
		c.queue_free()
	var scheme := int(_state.get("controls", 1))
	var pad := Gamepad.in_use()
	var keys := not pad and keys_in_use.is_valid() and bool(keys_in_use.call())
	for sec: Array in howto_sections(scheme, int(_state.get("pads", 0)) == 0, bool(_state.get("follow", scheme != 2)), pad, keys):
		_heading(_howto, str(sec[0][0]), str(sec[0][1]))
		for k in range(1, sec.size()):
			var l := _text(Lang.pick(str(sec[k][0]), str(sec[k][1])), T_BODY, INK)
			l.add_theme_font_override("font", UiKit.font_for(500))
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size.x = _howto.custom_minimum_size.x
			_howto.add_child(l)
	var hw := howto_word("h_tips")
	_heading(_howto, hw[0], hw[1])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", ceili(UiKit.GAP * pt))
	_howto.add_child(row)
	var on: bool = bool(tips_on.call()) if tips_on.is_valid() else true
	var tw := howto_word("tips_off" if on else "tips_on")
	var toggle := _word_button(tw[0], tw[1])
	toggle.name = "tips_toggle"
	toggle.pressed.connect(func():
		changed.emit("tips", 0 if on else 1)
		if _groups.has("tips_row"):
			_select("tips_row", 0 if on else 1)  # OGÓLNE's switch follows, or its re-tap guard eats the next tap
		_fill_howto())
	row.add_child(toggle)
	var rw := howto_word("replay")
	var replay := _word_button(rw[0], rw[1])
	replay.name = "tips_replay"
	replay.pressed.connect(func():
		changed.emit("tips_replay", 1)
		close())
	row.add_child(replay)


## Loop MW-1: "zeszyt miasta · 12/72" (the line under MOJA WARSZAWA).
func _notes_count() -> String:
	if notebook == null or notebook.places.is_empty():
		return Lang.pick("zeszyt miasta", "the city notebook")
	return Lang.pick("zeszyt miasta · %d/%d", "the city notebook · %d/%d") % [notebook.found_total(), notebook.places.size()]


## Loop MW-1: opens on the notebook (--notebook=TARGET: a chapter or a place's card).
func show_notebook(target: String) -> void:
	_target = target
	_tab = NOTEBOOK_TAB
	if _built:
		notebook_page.show_target(target)
		set_tab(NOTEBOOK_TAB)


## Loop MW-1: the record changed (a new entry) while the panel is built: the page and count follow.
func refresh_notebook() -> void:
	if _built:
		notebook_page.queue_redraw()
		if _tab == NOTEBOOK_TAB:
			_subtitle.text = _notes_count()


## Shows the panel with the current values: {controls (the scheme), follow, traffic, quality
## (0 Auto, 1-4 Low..Ultra), auto (the level Auto picked, by name), master, music, effects,
## perf, fps, style, weather, time}.
func open(state: Dictionary) -> void:
	if not _built:
		_auto_name = str(state.get("auto", _auto_name))
		_build()
	sync(state)
	if _tab == HOWTO_PAGE:
		_fill_howto()
		(_pages[HOWTO_PAGE] as ScrollContainer).scroll_vertical = 0
	if _groups.has("tips_row"):
		_select("tips_row", 1 if (bool(tips_on.call()) if tips_on.is_valid() else true) else 0)
	visible = true
	set_tab(_tab)  # loop MW-1: the notebook's count and page as they are now
	_fit()
	if Gamepad.in_use():
		pad_focus()
	elif _built:
		Gamepad.focus_none(_card)
		for bar: Control in _bars.values() + _stepbars.values():
			bar.focus_mode = Control.FOCUS_NONE
		if notebook_page != null:
			notebook_page.focus_mode = Control.FOCUS_NONE


## The gamepad loop: the card's buttons take focus (the D-pad or the left stick moves it, A
## presses, LB / RB change the tab, B or Start closes), with an accent ring on the focused one.
## Only once the pad opened the card: touch never sees a focus ring.
func pad_focus() -> void:
	if not _built:
		return
	Gamepad.focus_all(_card, pt)
	# The follow-ups: the volume bars (D-pad left / right step them) and the notebook's page (its
	# own cursor over the drawn targets, notebook_page.gd) take focus too.
	for bar: Control in _bars.values() + _stepbars.values():
		bar.focus_mode = Control.FOCUS_ALL
	if notebook_page != null:
		notebook_page.focus_mode = Control.FOCUS_ALL
	focus_target().grab_focus()


## The button the pad's focus starts on: the open tab's.
func focus_target() -> Button:
	return _tabs[maxi(0, _tab_button(_tab))]


## The current values again (after a change that moves another row: Classic's camera).
func sync(state: Dictionary) -> void:
	if not _built:
		return
	_where = str(state.get("where", _where))
	_state = state.duplicate()
	_previous_button.visible = bool(state.get("previous", false))
	var scheme := int(state.get("controls", 1))  # Classic, the default (settings.gd DEFAULT_CONTROLS)
	var follow := bool(state.get("follow", scheme != 2))
	var values := state.duplicate()
	values["drive"] = 1 if scheme == 1 else 0
	values["camera"] = 0 if follow else 1
	# What Auto picked on this device ("High", "Ultra"), kept up to date while the panel is open.
	_set_auto_name(str(state.get("auto", _auto_name)))
	for key in _groups:
		if key != "preset":  # step 4: a view over quality, fps and image (_sync_preset)
			_select(key, int(values.get(key, 0)))
	_sync_preset()
	for key in _stepbars:
		_values[key] = int(values.get(key, 0))
		(_stepbars[key] as Control).queue_redraw()
	for key in _bars:
		_values[key] = float(state.get(key, 1.0))
		(_bars[key] as Control).queue_redraw()
	_say(int(state.get("pads", 1)))
	if feel_lock_note != null:
		feel_lock_note.visible = bool(state.get("feel_locked", false))


## The pause screen's NAPISZ DO AUTORA row (F 21 Dec) opens the same card.
func open_feedback() -> void:
	_open_feedback()


## F 2026-11-21: the feedback card over the panel (feedback.gd posts it to the author's form).
func _open_feedback() -> void:
	if _feedback == null:
		_feedback = Feedback.new()
		_feedback.name = "FeedbackCard"
		add_child(_feedback)
		_feedback.visible = false
	_feedback.pt = pt
	_feedback.safe = safe
	_feedback.where = _where
	_feedback.open()


## Astra bug hunt 2026-12-07 A17: report a failed stats write where the player changed it.
func stats_save_notice(saved: bool) -> void:
	if _built:
		_subtitle.text = "%s · %s" % [Lang.pick("Gra wstrzymana", "Game paused"), version()] if saved else Lang.pick(
				"Nie zapisano ustawienia statystyk", "Stats setting could not be saved")
		_fit()


## Keep the settings open with the reason the requested restart did not happen.
func new_game_failed(back := false) -> void:
	if _built:
		var failed := _say_words("previous_game_failed")
		_subtitle.text = Lang.pick(failed[0], failed[1]) if back else Lang.pick("Nie zapisano nowej gry", "Could not start a new game")
		_fit()


## Dismiss the top card before leaving Settings.
func back() -> void:
	if _feedback != null and _feedback.visible:
		_feedback.close()
		if Gamepad.in_use():
			pad_focus()
		return
	close()


func close() -> void:
	if not visible:
		return
	if _feedback != null and _feedback.visible:
		_feedback.close()
	_disarm_confirms()
	Gamepad.drop_focus(_card)
	visible = false
	closed.emit()


func is_open() -> bool:
	return visible


## Loop 2e, for tools/check_hud.gd: the card's scale (1 unless the window is too small for it)
## and every button on the open tab, by name, in pixels.
func card_scale() -> float:
	return _card.scale.x if _card != null else 1.0


func card_rect() -> Rect2:
	return Rect2(_card.position, _card.size * _card.scale) if _card != null else Rect2()


func button_rects() -> Dictionary:
	var out := {}
	if _card == null:
		return out
	for b in _card.find_children("*", "Button", true, false):
		var c := b as Control
		if c.is_visible_in_tree() and _in_view(c):
			out[str(_card.get_path_to(c))] = c.get_global_rect()
	# Loop MW-1: the notebook page's targets (drawn, not Buttons).
	if notebook_page != null and notebook_page.is_visible_in_tree():
		out.merge(notebook_page.hit_rects())
	return out


## False for a button scrolled out of a scrolling page's view (DEV since step 3): it is no target
## until a drag or the pad brings it in.
func _in_view(c: Control) -> bool:
	var n := c.get_parent()
	while n != null and n != _card:
		if n is ScrollContainer:
			return (n as Control).get_global_rect().grow(1.0).encloses(c.get_global_rect())
		n = n.get_parent()
	return true


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if visible and key and key.pressed and not key.echo and key.physical_keycode == KEY_ESCAPE:
		back()
		get_viewport().set_input_as_handled()


## The gamepad loop: B, Start or Back close the card; LB / RB change the tab.
func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	# Astra bug hunt 2026-12-07 C20: Back dismisses the top card before Settings.
	if _feedback != null and _feedback.visible:
		if Gamepad.closes(event):
			back()
			get_viewport().set_input_as_handled()
		return
	if Gamepad.closes(event):
		close()
		get_viewport().set_input_as_handled()
		return
	var b := event as InputEventJoypadButton
	if b != null and b.pressed and b.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
		var step := -1 if b.button_index == JOY_BUTTON_LEFT_SHOULDER else 1
		set_page(String(TABS[wrapi(maxi(0, _tab_button(_tab)) + step, 0, TABS.size())][1]))
		pad_focus()
		get_viewport().set_input_as_handled()


## Centred in the safe area; scaled down only if the window is too small for it (never on the
## phones tools/check_hud.gd measures).
func _fit() -> void:
	if _card == null or not visible:
		return
	_card.scale = Vector2.ONE
	_card.reset_size()
	var need := _card.get_combined_minimum_size()
	var room := safe.size
	var k := minf(1.0, minf(room.x / maxf(need.x, 1.0), room.y / maxf(need.y, 1.0)))
	_card.scale = Vector2(k, k)
	_card.size = need
	# Loop MW-1: the notebook's page as wide as the card's inside (the tabs set the card's width).
	if notebook_page != null:
		var inner := need.x - 28.0 * pt
		notebook_page.size = Vector2(maxf(notebook_page.custom_minimum_size.x, inner), notebook_page.custom_minimum_size.y)
		notebook_page.queue_redraw()
	_card.position = safe.position + ((safe.size - need * k) / (2.0 * pt)).round() * pt


# --- pieces --------------------------------------------------------------------------------------

func _text(s: String, points: float, colour: Color) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size", _px(points))
	l.add_theme_color_override("font_color", colour)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Screens v3 (mock 8): a setting's name (15 pt ink) and, given `desc` ([pl, en]), its short line under
## it. A `_segments` row right after it joins the name on one row, the switch on the right.
func _heading(parent: Node, pl: String, en: String, desc: Array = []) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", _px(12))
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_meta("heading", true)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 0)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(words)
	var t := _text(Lang.pick(pl, en), ROW_PT, INK)
	t.add_theme_font_override("font", UiKit.font_for(600))
	words.add_child(t)
	if desc.size() >= 2:
		var d := _text(Lang.pick(str(desc[0]), str(desc[1])), ROW_SUB_PT, SUB)
		d.add_theme_font_override("font", UiKit.font_for(500))
		words.add_child(d)
	parent.add_child(row)


## Settings words from dialogue.json's "settings" group (screens v3 rows' lines and links).
func _say_words(key: String) -> Array:
	return Dialogue.words("settings", key)


## A link row (screens v3): the name and its line on the left, „OTWÓRZ ›" on the right; the whole
## row is the button (named `name_`).
func _link(parent: Node, name_: String, title: Array, desc: Array, word: Array, on_press: Callable) -> void:
	var b := Button.new()
	b.name = name_
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0.0, ROW_H * pt)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for st in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.pressed.connect(on_press)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	_heading(row, str(title[0]), str(title[1]), desc)
	var w := _text(Lang.pick(str(word[0]), str(word[1])) + " ›", T_SUB, INK)
	w.add_theme_font_override("font", UiKit.caps_font(700, 1.2, pt))
	w.uppercase = true
	w.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	(row.get_child(0) as Control).add_child(w)
	(row.get_child(0) as HBoxContainer).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	(row.get_child(0) as HBoxContainer).remove_meta("heading")
	parent.add_child(b)
	_under_rule(b)


## A thin line under a setting's row (mock 8).
func _under_rule(c: Control) -> void:
	c.draw.connect(func() -> void:
		c.draw_rect(Rect2(0, c.size.y + UiKit.INSET * pt, c.size.x, pt), UiKit.LINE))


## A button drawn as plain words in `colour` (PRZYWRÓĆ DOMYŚLNE at the foot).
func _link_look(b: Button, colour: Color) -> void:
	for st in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var top := b.get_child(0).get_child(0) as Label
	top.add_theme_color_override("font_color", colour)
	top.add_theme_font_override("font", UiKit.caps_font(700, 1.2, pt))
	top.add_theme_font_size_override("font_size", _px(T_SUB))
	top.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


## The dark rounded pill the tabs and a setting's options sit in (mock 8 `seg`; UiKit.pill).
func _pill() -> PanelContainer:
	return UiKit.pill_bar(pt)


## One option inside a pill (UiKit.pill_button), its room `_pill_pad`.
func _pill_button(word: String, size_pt: float, spacing: float) -> Button:
	return UiKit.pill_button(word, pt, size_pt, spacing, _pill_pad())


## A pill option's side room: the mock's 16 pt on a wide phone (800 pt and up), 8 pt where the
## pages must fit 667 pt.
func _pill_pad() -> float:
	return 16.0 if safe.size.x >= 800.0 * pt else PILL_PAD


## A pill option's words (UiKit.pill_ink); DEV's tab word stays faint.
func _pill_ink(b: Button) -> void:
	UiKit.pill_ink(b, SUB)


## A kit button (docs/design/ui-kit.md): SECONDARY, its pressed and toggled state SELECTED.
func _flat_button(label: String, points: float) -> Button:
	var b := Button.new()
	b.text = label
	b.focus_mode = Control.FOCUS_NONE
	UiKit.style_button(b, UiKit.Kind.SECONDARY, pt, points)
	return b


## A 44 pt button with the Polish word (15 pt) over the English one (11 pt); its width follows
## the words.
var _new_game_button: Button
var _new_game_armed := false
var _defaults_button: Button
var _defaults_armed := false
## Counts arms; a confirm timer only disarms the arm it was started for.
var _confirm_gen := 0


## NOWA GRA in the settings: the first tap asks, the second (within 4 s) wipes the save.
func _on_new_game_pressed() -> void:
	if not _new_game_armed:
		_disarm_confirms()  # one confirm at a time: another's timer is stale once this one arms
		_new_game_armed = true
		_set_word_button(_new_game_button, "NA PEWNO?", "SURE? TAP AGAIN")
		get_tree().create_timer(4.0).timeout.connect(_disarm_new_game.bind(_confirm_gen))
		return
	# UI-F03: the panel stays up until the scene reloads; if the save cannot be wiped,
	# new_game_failed() writes why on a panel the player can still see.
	_disarm_confirms()
	changed.emit("new_game", 1)


var _previous_button: Button
var _previous_armed := false


## The first tap asks, the second (within 4 s) swaps this game for the one NEW GAME replaced.
func _on_previous_pressed() -> void:
	if not _previous_armed:
		_disarm_confirms()  # one confirm at a time: another's timer is stale once this one arms
		_previous_armed = true
		var sure := _say_words("previous_game_sure")
		_set_word_button(_previous_button, sure[0], sure[1])
		get_tree().create_timer(4.0).timeout.connect(_disarm_previous.bind(_confirm_gen))
		return
	_disarm_confirms()
	changed.emit("previous_game", 1)


func _disarm_previous(gen: int = -1) -> void:
	if gen >= 0 and gen != _confirm_gen:
		return
	_previous_armed = false
	if is_instance_valid(_previous_button):
		var words := _say_words("previous_game")
		_set_word_button(_previous_button, words[0], words[1])


## Step 5: the first tap asks, the second (within 4 s) restores the defaults.
func _on_defaults_pressed() -> void:
	if not _defaults_armed:
		_disarm_confirms()  # one confirm at a time: another's timer is stale once this one arms
		_defaults_armed = true
		_set_word_button(_defaults_button, "NA PEWNO?", "SURE? TAP AGAIN")
		get_tree().create_timer(4.0).timeout.connect(_disarm_defaults.bind(_confirm_gen))
		return
	_disarm_defaults()
	changed.emit("defaults", 1)


## gen = the arm this timer belongs to; -1 disarms now. A timer from an older arm does nothing,
## so close, re-open and re-arm never inherits a stale 4 s window (UI-F01/F02).
func _disarm_defaults(gen: int = -1) -> void:
	if gen >= 0 and gen != _confirm_gen:
		return
	_defaults_armed = false
	if is_instance_valid(_defaults_button):
		_set_word_button(_defaults_button, "PRZYWRÓĆ DOMYŚLNE", "RESTORE DEFAULTS")


func _disarm_new_game(gen: int = -1) -> void:
	if gen >= 0 and gen != _confirm_gen:
		return
	if _new_game_armed:
		_new_game_armed = false
		if is_instance_valid(_new_game_button):
			_set_word_button(_new_game_button, "NOWA GRA", "NEW GAME")


## Every two-tap confirm goes back to its first state: on close and on rebuild a destructive
## button must never wait armed for a tap the player does not expect.
func _disarm_confirms() -> void:
	_confirm_gen += 1
	_disarm_new_game()
	_disarm_previous()
	_disarm_defaults()



func _word_button(pl: String, en: String) -> Button:
	var b := _flat_button("", T_BODY)
	b.custom_minimum_size = Vector2(touch * 1.45, touch)
	var words := VBoxContainer.new()
	words.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 0)
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top := _text(Lang.pick(pl, en), T_BODY, INK)
	top.uppercase = true  # the kit's button words are capitals
	var low := _text("", T_LABEL, SUB)  # the second line is gone: one language (lang.gd)
	low.visible = false
	for l in [top, low]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.add_child(l)
	b.add_child(words)
	_fit_words(b, pl, en)
	return b


## A word button's two lines changed (the words are its first child's labels).
func _set_word_button(b: Button, pl: String, en: String) -> void:
	var words := b.get_child(0)
	(words.get_child(0) as Label).text = Lang.pick(pl, en)
	(words.get_child(1) as Label).text = ""


## The words set the button's width (a Button doesn't size to its children); measured with the
## font itself (a label outside the tree can under-measure).
func _fit_words(b: Button, pl: String, en: String) -> void:
	pl = Lang.pick(pl, en)
	en = ""
	var font := ThemeDB.fallback_font
	var w := maxf(font.get_string_size(pl, HORIZONTAL_ALIGNMENT_LEFT, -1, _px(T_BODY)).x,
			font.get_string_size(en, HORIZONTAL_ALIGNMENT_LEFT, -1, _px(T_LABEL)).x) + 24.0 * pt
	b.custom_minimum_size.x = maxf(touch * 1.45, w)


## The live Auto tier uses the same names as the manual quality options.
func _auto_words() -> Array:
	for tier: Array in QUALITY:
		if str(tier[1]).nocasecmp_to(_auto_name) == 0:
			return ["Auto · %s" % tier[0], "Auto · %s" % tier[1]]
	return ["Auto · %s" % _auto_name, "Auto · %s" % _auto_name]


## Keep both picture pages up to date when Auto changes tier while settings are open.
func _set_auto_name(name: String) -> void:
	if name == _auto_name and _built:
		return
	_auto_name = name
	var words := _auto_words()
	var word := Lang.pick(str(words[0]), str(words[1]))
	for key: String in ["quality", "preset"]:
		if not _groups.has(key):
			continue
		var b: Button = _groups[key][0]
		if b.has_meta("pill"):  # a pill option (screens v3)
			var label := b.get_child(0) as Label
			label.text = word
			var width := label.get_theme_font("font").get_string_size(word.to_upper(), HORIZONTAL_ALIGNMENT_LEFT,
					-1, label.get_theme_font_size("font_size")).x
			b.custom_minimum_size.x = maxf(touch, ceilf(width + _pill_pad() * 2.0 * pt))
			continue
		_set_word_button(b, str(words[0]), str(words[1]))
		_fit_words(b, str(words[0]), str(words[1]))
	_fit()


## A row of options (one chosen), each a button with the Polish word over the English.
func _segments(parent: Node, key: String, options: Array) -> void:
	# Screens v3 (mock 8): right after a `_heading`, the options go in a pill at the right of its row.
	var head: Control = parent.get_child(parent.get_child_count() - 1) if parent.get_child_count() > 0 else null
	var pill: PanelContainer = null
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	if head != null and head.has_meta("heading"):
		head.remove_meta("heading")
		var name_label := head.get_child(0).get_child(0) as Label
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# A long name takes two lines, not the pill's room, but never breaks inside a word ("Wskazó/wki").
		var longest := 0.0
		for word: String in name_label.text.split(" ", false):
			longest = maxf(longest, name_label.get_theme_font("font").get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1,
					name_label.get_theme_font_size("font_size")).x)
		name_label.custom_minimum_size.x = maxf(NAME_W * pt, ceilf(longest) + 1.0)
		if _wide() and UiKit.GAME_ROW_LABEL.has(key):
			head.add_theme_constant_override("separation", _px(UiKit.GAP))
			name_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			name_label.custom_minimum_size = Vector2(_px(UiKit.GAME_ROW_LABEL[key]), touch)
			name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		head.custom_minimum_size.y = touch
		_under_rule(head)
		pill = UiKit.pill_bar(pt, UiKit.WELL)
		pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pill.add_child(row)
		head.add_child(pill)
	else:
		row.add_theme_constant_override("separation", ceili(UiKit.GAP * pt))
		parent.add_child(row)
	var buttons: Array[Button] = []
	for i in options.size():
		var b: Button
		if pill != null:
			b = _pill_button(Lang.pick(str(options[i][0]), str(options[i][1])), T_SUB, UiKit.TRACKING)
			if _wide() and UiKit.GAME_WIDTHS.has(key):
				b.custom_minimum_size.x = UiKit.GAME_WIDTHS[key][i] * pt
		else:
			b = _word_button(options[i][0], options[i][1])
			b.toggle_mode = true
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.name = "%s_%d" % [key, i]
		b.pressed.connect(func():
			# Fix 3b (2026-12-10): a tap on the option already lit keeps it lit and says nothing (a
			# re-tap of the quality re-applied the shadow atlas, crowds and the governor, and saved).
			var again: bool = _lit.get(key, -1) == i
			var confirms_camera := key in ["angle", "camera_view", "street_cam"] and bool(_state.get("camera_offer_pending", false))
			_select(key, i)
			if not again or confirms_camera:
				changed.emit("tips" if key == "tips_row" else key, i)  # OGÓLNE's tips row is first10's "tips"
				if key == "grade" and _groups.has("night_look"):
					_select("night_look", 0))  # a Colours change clears the DEV night override
		row.add_child(b)
		buttons.append(b)
	_groups[key] = buttons


## A click or emulated touch can activate a control. Wheel buttons scroll the page.
static func _main_press(e: InputEvent) -> bool:
	return e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT


## A slider with one notch per option (tap or drag along the bar), the chosen words beneath.
func _steps(parent: Node, key: String, options: Array, width := 260.0) -> void:
	var bar := Control.new()
	bar.name = "%s_slider" % key
	bar.custom_minimum_size = Vector2(width * pt, touch)
	var value := _text("", T_SUB, SUB)
	value.name = "value"
	value.add_theme_font_override("font", UiKit.font_for(500))
	value.custom_minimum_size.y = UiKit.GAME_STEP_LABEL * pt
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_STOP
	bar.draw.connect(_draw_steps.bind(bar, key, options))
	bar.focus_entered.connect(bar.queue_redraw)
	bar.focus_exited.connect(bar.queue_redraw)
	bar.gui_input.connect(func(e: InputEvent):
		var current := int(_values[key])
		var next := current
		# Astra bug hunt 2026-12-07 C22: the focused slider steps through the same mouse values.
		if bar.has_focus() and (e.is_action_pressed("ui_left", true) or e.is_action_pressed("ui_right", true)):
			next = clampi(current + (-1 if e.is_action_pressed("ui_left", true) else 1), 0, options.size() - 1)
			bar.accept_event()
		var at := -1.0
		if _main_press(e):
			at = (e as InputEventMouseButton).position.x
		elif e is InputEventMouseMotion and ((e as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			at = (e as InputEventMouseMotion).position.x
		if at >= 0.0:
			var pad := UiKit.GAP * pt
			var f := clampf((at - pad) / maxf(bar.size.x - pad * 2.0, 1.0), 0.0, 1.0)
			next = roundi(f * (options.size() - 1))
		if next != current:
			_values[key] = next
			bar.queue_redraw()
			changed.emit(key, next))
	parent.add_child(bar)
	parent.add_child(value)
	bar.set_meta("value", value)
	_stepbars[key] = bar
	_values[key] = 0


func _draw_steps(bar: Control, key: String, options: Array) -> void:
	var v := int(_values.get(key, 0))
	var n := options.size()
	var pad := UiKit.GAP * pt
	var y := touch * 0.5
	var x0 := pad
	var span := maxf(bar.size.x - pad * 2.0, 1.0)
	var h := UiKit.SLIDER_H * pt
	if bar.has_focus():
		bar.draw_rect(Rect2(Vector2.ZERO, bar.size).grow(pt), Gamepad.RING, false, maxf(2.0, 2.0 * pt))
	_draw_slider(bar, Rect2(x0, y - h * 0.5, span, h), float(v) / maxf(n - 1.0, 1.0))
	for k in n:
		var cx := x0 + span * float(k) / maxf(n - 1.0, 1.0)
		bar.draw_circle(Vector2(cx, y), (UiKit.SLIDER_THUMB if k == v else UiKit.INSET) * pt,
				UiKit.INK if k == v else (UiKit.LAVENDER if k < v else UiKit.MUTED), true, -1, true)
	var words: Array = options[clampi(v, 0, n - 1)]
	(bar.get_meta("value") as Label).text = Lang.pick(words[0], words[1])


## The handling and step rails use the same continuous fill.
func _draw_slider(bar: Control, track: Rect2, fraction: float) -> void:
	var r := UiKit.SLIDER_H * 0.5
	bar.draw_style_box(UiKit.box(UiKit.TRACK, Color.TRANSPARENT, pt, r, 0.0, 0.0), track)
	if fraction > 0.0:
		track.size.x *= fraction
		bar.draw_style_box(UiKit.box(UiKit.LAVENDER, Color.TRANSPARENT, pt, r, 0.0, 0.0), track)


func _select(key: String, index: int) -> void:
	_lit[key] = index
	var buttons: Array = _groups[key]
	for k in buttons.size():
		(buttons[k] as Button).set_pressed_no_signal(k == index)
		_pill_ink(buttons[k])
	if key in ["quality", "fps", "image"]:
		_sync_preset()
	if key == "season" and _groups.has("weather"):
		var word: Array = _say_words("weather_snow") if index == 1 else WEATHER[2]  # in Zima the third mode snows
		UiKit.pill_say(_groups["weather"][2], Lang.pick(word[0], word[1]))


func _say(pads: int) -> void:
	var id := "drive_arrows" if pads == 0 else "drive_slider"
	var s := _say_words(id if int(_state.get("controls", 1)) == 1 else "drive_point")
	_say_pl.text = Lang.pick(s[0], s[1])
	_say_en.text = ""
	_say_en.visible = false


## A volume: the words, −, a bar (tap or drag along it) and +.
## `sub` ([pl, en], optional): a small second line under the name, inside the row's height.
func _level(parent: Node, key: String, pl: String, en: String, bar_width := 200.0, sub: Array = [], keys := true) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", ceili(UiKit.GAP * pt))
	parent.add_child(row)
	var words := VBoxContainer.new()
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 0)
	words.custom_minimum_size.x = (76.0 if keys else 62.0) * pt
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var heading := _text(Lang.pick(pl, en), T_BODY, INK)
	heading.add_theme_font_override("font", UiKit.font_for(600))
	heading.custom_minimum_size.y = _px(UiKit.T_CLOCK)
	words.add_child(heading)
	if key == "character":
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar_width = UiKit.GAME_STEP_W if _wide() else bar_width
		if _wide():
			heading.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			heading.custom_minimum_size.x = _px(UiKit.GAME_TITLE)
	if sub.size() == 2:
		var caption := _text(Lang.pick(sub[0], sub[1]), T_SUB, SUB)
		caption.add_theme_font_override("font", UiKit.font_for(500))
		if key == "character" and _wide():
			caption.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			caption.custom_minimum_size.x = _px(UiKit.GAME_TITLE)
		words.add_child(caption)
	row.add_child(words)
	var minus := UiKit.icon_button("minus", pt, UiKit.SMALL_ICON)
	UiKit.face(minus, pt, UiKit.FACE, UiKit.LINE2, UiKit.R_CARD)
	minus.name = "%s_minus" % key
	minus.custom_minimum_size = Vector2(touch, touch)
	minus.pressed.connect(func(): _set_level(key, float(_values.get(key, 1.0)) - 0.1))
	if keys:
		row.add_child(minus)
	else:
		minus.free()
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(bar_width * pt, touch)
	if not keys:
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.mouse_filter = Control.MOUSE_FILTER_STOP
	if key == "character":
		var value := UiKit.line(bar, UiKit.SLIDER_VALUE, pt, T_SUB, 500, SUB)
		value.name = "value"
		value.anchor_right = 1.0
		value.offset_right = -UiKit.SLIDER_VALUE.position.x * pt
	bar.draw.connect(_draw_bar.bind(bar, key))
	bar.name = "%s_bar" % key
	bar.focus_entered.connect(bar.queue_redraw)
	bar.focus_exited.connect(bar.queue_redraw)
	bar.gui_input.connect(func(e: InputEvent):
		# The gamepad follow-ups: focused (pad_focus), D-pad / stick left and right step it by 0.1
		# (as − and + do); up and down move on.
		if bar.has_focus() and (e.is_action_pressed("ui_left", true) or e.is_action_pressed("ui_right", true)):
			_set_level(key, float(_values.get(key, 1.0)) + (-0.1 if e.is_action_pressed("ui_left", true) else 0.1))
			bar.accept_event()
			return
		var at := -1.0
		if _main_press(e):
			at = (e as InputEventMouseButton).position.x
		elif e is InputEventMouseMotion and ((e as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			at = (e as InputEventMouseMotion).position.x
		if at >= 0.0:
			var pad := 6.0 * pt
			_set_level(key, snappedf(clampf((at - pad) / maxf(bar.size.x - pad * 2.0, 1.0), 0.0, 1.0), 0.05)))
	row.add_child(bar)
	_bars[key] = bar
	var plus := UiKit.icon_button("plus", pt, UiKit.SMALL_ICON)
	UiKit.face(plus, pt, UiKit.FACE, UiKit.LINE2, UiKit.R_CARD)
	plus.name = "%s_plus" % key
	plus.custom_minimum_size = Vector2(touch, touch)
	plus.pressed.connect(func(): _set_level(key, float(_values.get(key, 1.0)) + 0.1))
	if keys:
		row.add_child(plus)
	else:
		plus.free()


func _set_level(key: String, v: float) -> void:
	v = clampf(snappedf(v, 0.05), 0.0, 1.0)
	if is_equal_approx(v, float(_values.get(key, -1.0))):
		return
	_values[key] = v
	(_bars[key] as Control).queue_redraw()
	changed.emit(key, v)


func _draw_bar(bar: Control, key: String) -> void:
	var v: float = _values.get(key, 1.0)
	var pad := 6.0 * pt
	var h := 9.0 * pt
	var track := Rect2(Vector2(pad, bar.size.y - h - 8.0 * pt), Vector2(bar.size.x - pad * 2.0, h))
	if bar.has_focus():
		bar.draw_rect(Rect2(Vector2.ZERO, bar.size).grow(1.0 * pt), Gamepad.RING, false, maxf(2.0, 2.0 * pt))
	if key == "character":
		track.position.y = UiKit.SLIDER_Y * pt
		track.size.y = UiKit.SLIDER_H * pt
		_draw_slider(bar, track, v)
		(bar.get_node("value") as Label).text = "%d%%" % roundi(v * 100.0)
		return
	bar.draw_rect(track.grow(1.2 * pt), UiKit.OUTLINE)
	bar.draw_rect(track, UiKit.DIM)
	# Ten steps, lit up to the level: cyan to pink, the vaporwave way.
	var steps := 10
	var w := track.size.x / steps
	for k in steps:
		var f := (k + 1.0) / steps
		if f <= v + 0.001 or (k == floori(v * steps) and v * steps - k > 0.01):
			var share := clampf(v * steps - k, 0.0, 1.0)
			var c := UiKit.NEON_CYAN.lerp(UiKit.NEON_PINK, float(k) / (steps - 1))
			bar.draw_rect(Rect2(track.position + Vector2(k * w + 0.6 * pt, 0), Vector2((w - 1.2 * pt) * share, h)), c)
	var font := ThemeDB.fallback_font
	var fs := _px(T_SUB)
	var label := "%d %%" % roundi(v * 100.0) if v > 0.001 else Lang.pick("0 % · cisza", "0 % · muted")
	bar.draw_string(font, Vector2(track.position.x, track.position.y - 5.0 * pt), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, SUB)
