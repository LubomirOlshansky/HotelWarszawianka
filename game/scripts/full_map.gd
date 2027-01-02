extends Control
## F's asks (2026-10-30; BACKLOG "From loop MW-1"): the full-screen map, opened by a tap on the
## minimap (hud.gd `map_pressed`; main.gd pauses the game under it, like the settings card). The
## map (paper or night, map_art.gd), north up and
## scaled to the screen: one finger pans, two pinch to zoom (the mouse wheel on a computer). On it
## the car's arrow, the mission target, the places found (gold dots) and the districts (districts.gd
## `view`, given by `set_districts` after open: the ones not discovered yet under a light fog, each
## discovered one's name and per cent at its label). The ✕, Esc or the Android back gesture close
## it. Built the first time it opens; hidden it draws nothing (0 cost). Press and hold a spot
## (HOLD_S, the finger still) to teleport there: `teleport` is emitted and the map closes; main.gd
## puts the car on the nearest lane (the helicopter keeps its height). `can_teleport` says why not.
##
## F's ask (2026-11-17, "it's overcomplicated, make it minimalistic, and a separate quests screen
## with a big QUESTS button"; the plan https://claude.ai/artifact/EdLnFk5DtfTakCMq2JeRzn): the map
## shows only places now. The city, the car, the route, the questlines' dots with their names
## (always, dimmed while something runs: map_markers.gd's rule table), Mirek's garage, the street
## jobs close in, the "?" of a First step. On top only three things: a NEXT line top left (the
## tracked place, else the nearest First step, else the next goal; a tap shows it or pins it), the
## ✕ top right and a big gold QUESTS button bottom right (its red badge counts the questlines that
## invited the player and wait). The title, the legend and its filters, the standing hint, the ?
## and ≡ buttons, the districts' card, the list on the right and the metro icons are gone. The
## lists are the QUESTS screen (quests_screen.gd, drawing quest_book.gd `tabs` from main.gd's facts:
## `set_book`), opened by the button or by a dot's DETAILS. A tap on a questline's dot tells its
## line and offers ROUTE (its start becomes the pin) and DETAILS (the screen on that questline).

signal closed
## Astra bug hunt 2026-12-07 C16: the paused map's clock changed, so Main refreshes the quest hours.
signal time_changed
## G2 (F 2026-11-23): MOJE AUTO tapped: the map closes and the car screen opens (main.gd).
signal my_car
## A place became the quest pin, or a request was taken (its entry, quest_lines.gd `entry`; {}: the
## pin was taken off). main.gd `_on_quest_picked`.
signal quest_picked(entry: Dictionary)
## F (2026-11-08): the quest under way is to be dropped (the QUESTS screen's QUIT, tapped twice).
## main.gd gives up whatever runs (hud's abort, as the status card's ✕ does).
signal quit_quest
## The hold's spot (map metres), when the hold was held to the end.
signal teleport(at: Vector2)
## First hour step 5 (The Six): a rival was called out from the QUESTS screen (its ladder.gd rung):
## main.gd calls that rival out (rivals.gd `call_out`) and the map closes.
signal rival_called(rung: int)
## An item marked NEW was looked at on the QUESTS screen (its id, quest_book.gd): main.gd forgets it.
signal seen(id: String)
## Settings redesign step 2: QUESTS → Collection → OPEN NOTEBOOK; `target` is a chapter or "" (main.gd opens
## the notebook page of the settings card).
signal notebook(target: String)
## PLAY NOW's START on an offer (play_now.gd); the map has closed, play_start.gd begins it.
signal play_started(offer: Dictionary)
## What was done with PLAY NOW (`how` shown, start), for the play stats.
signal play_noted(how: String, offer: Dictionary)

const UiKit := preload("res://scripts/ui_kit.gd")  # the one look (docs/design/ui-kit.md)
const Lang := preload("res://scripts/lang.gd")
const MapArt := preload("res://scripts/map_art.gd")
const MapIcons := preload("res://scripts/map_icons.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const TargetRoute := preload("res://scripts/target_route.gd")
## The route by road (nav rethink 2026-12-13): line and outline widths (pt), and how near (m) its
## first point must be to the car for the line to start at the car.
const FULL_ROUTE_W := 4.0
const FULL_ROUTE_EDGE := 7.0
const ROUTE_JOIN_M := 30.0
const MainLine := preload("res://scripts/main_line.gd")
const Lines := preload("res://scripts/quest_lines.gd")
const Access := preload("res://scripts/access.gd")
const Gamepad := preload("res://scripts/gamepad.gd")  # the gamepad loop
const Hints := preload("res://scripts/hints.gd")  # 2026-11-16: the map's coach marks
const MapTrack := preload("res://scripts/map_track.gd")  # 2026-11-16: track and "?" marks
const QuestBook := preload("res://scripts/quest_book.gd")  # 2026-11-17: the QUESTS screen's contents
## A filter chip's room (pt) at its round ends, and on the left where its mark stands.
const CHIP_END := 13.0
const CHIP_MARK := 27.0
const ScreenPoints := preload("res://scripts/screen_points.gd")
const QuestsScreen := preload("res://scripts/quests_screen.gd")
const PlayNow := preload("res://scripts/play_now.gd")
const PlayNowPanel := preload("res://scripts/play_now_panel.gd")
const ClockDial := preload("res://scripts/clock_dial.gd")  # F 2026-11-19: the watch
## The hold to teleport: this long, the finger within HOLD_SLOP points of where it went down.
const HOLD_S := 0.6
const HOLD_SLOP := 12.0
## The gamepad follow-ups: the left stick pans (points a second, the stick full over), RT / LT
## zoom in / out (e-folds a second), and holding A teleports to the cross at the screen's centre
## (the hold's "finger": PAD_HOLD). Y opens QUESTS, X does the NEXT line's tap.
const PAD_PAN := 520.0
const PAD_ZOOM := 1.4
const PAD_HOLD := 99
## The icons' badge radius in points, and the zoom (metres across the screen's height) under
## which their names show.
const ICON_R := 11.0
const NAMES_M := 2200.0
## The side streets (residential, service: map_art.gd's minor mesh) show under this zoom only.
const MINOR_M := 2600.0

## The closest zoom: this many metres across the screen's height; the start: START_M.
const NEAR_M := 250.0
const START_M := 1400.0
const GOLD := UiKit.GOLD  # the one gold (was #f0b429; docs/design/ui-kit.md)
const GameTime := preload("res://scripts/game_time.gd")
## The clock picker's choices, in the day's order: [time_of_day.gd mode, Polish, English].
## No Live here (F 2026-11-19: the game has its own clock).
const TIME_PICKS := [[4, "Świt", "Dawn"], [0, "Dzień", "Day"], [1, "Zmierzch", "Dusk"], [2, "Noc", "Night"]]
## Type sizes in points (hud.gd's).
const T_TITLE := 17.0
const T_SUB := 13.0
## The NEXT line's height and widest (points).
const NEXT_H := 44.0
const NEXT_W := 330.0
## A questline's dot and name while something runs (quest focus): drawn this small and this faint.
const FOCUS_DIM := 0.45
## Design system v2 (13 Dec): the tab bar's and the filter chips' heights (points).
const TAB_H := 44.0
## Map hub v3 (F 14 Dec): the place sheet's width (pt), right of the map, under the header.
const SHEET_W := 300.0
## A map pin's radius (pt): the mock's 34 pt discs.
const PIN_R := 17.0
## The main mission's gold spot on the full map (hud.gd `main_star`'s k): about 1.6 times a
## questline's pin (F 2026-12-21); the questlines' "!" pins are STORY_PIN_K of PIN_R (was 1.0).
const MAIN_PIN_K := 2.4
const STORY_PIN_K := 0.82
const STORY_PIN_SMALL := 0.55
## The sheet's top block: the coloured disc (pt) left of its kicker and title.
const SHEET_DISC := 44.0
const CHIP_H := 44.0

## Set by hud.gd before the first open.
var hud: CanvasLayer
## centrum.json (hud.gd keeps it from setup_minimap), the map's outline and the parts of the
## bounds left off the map.
var data: Dictionary = {}
var outline := PackedVector2Array()
var outside: Array[Rect2] = []
## map_builder.gd `landmark_info` (key, centre) for the icons.
var landmarks: Array = []
## map_art.gd `prepare`'s result when hud.gd made it on a worker thread (else made on the first open).
var prepared: Dictionary = {}
## The map's bounds in metres.
var bounds := Rect2()
## Returns [] when a teleport is allowed now, else [pl, en] (why not). Set by main.gd.
var can_teleport := Callable()
## Why MY CAR is not available now ([pl, en]), or []: the map stays open and says it (code review 13 Dec: the
## toast was hushed behind the closed map during a drag).
var my_car_block := Callable()
## What waits for the player behind MOJE AUTO, on its button: [pl, en], [] when nothing (Mirek's gift).
var my_car_gift: Callable:
	set(value):
		my_car_gift = value
		_fit()  # main.gd wires it once the map is up
var pt := 1.0
var safe := Rect2()

## What it shows (map metres), from open().
var car := Vector2.ZERO
var car_yaw := 0.0
## A crash scene (hud.set_scene_mark), Vector2.INF for none.
var scene_mark := Vector2.INF
## Where the police look for the car (hud.set_search_area), Vector3.INF for no search.
var search_area := Vector3.INF
var found := PackedVector2Array()
## The map marker registry (map_markers.gd, TD-13; hud.gd hands its own over on open): the street
## jobs' places (JOB), the garage (SERVICE), the questlines' starts (STORY: each with its name in
## the language shown, its one-line description and its id for a tap, `_tap_story`, and "small"
## for a smaller "!"), the "?" marks (UNKNOWN), the main line's star (MAIN) and the target, by its
## rule table.
var markers := MapMarkers.new()
## F (2026-11-08): what is under way, [pl, en] (main.gd sets it on open; empty: nothing to quit).
## The QUESTS screen's NOW line names it; QUIT there, tapped twice, quits.
var quit_what: Array = []
var _tap_at := Vector2.INF
var _tap_ms := 0
## Quest focus (a quest under way: the side places, the garage and the "?" marks stay off, the
## questlines' dots dim) and flying: hud.gd sets both.
var focus := false
var flying := false
## F (2026-11-07): the hospitals only matter to a rescue; their marks show only while one is on
## (main.gd sets it on open).
var hospitals := false
## The time of day (time_of_day.gd; main.gd sets it): its `local_clock` is the clock top right, the
## watch and the looks move it (`set_hour`, `set_mode`). Null in the checks: "--:--".
var tod: Node
## Current blend, so a second tap can reverse a fade from the colour on screen.
var _look_mix := 0.0
var _look_tween: Tween
## Loop 3h slice 1: districts.gd `view()` (names, label point, polygons, found, pct) and the total %.
var districts: Array[Dictionary] = []
var districts_total := 0

## The map point at the screen's centre (m) and the zoom (pixels per metre).
var centre := Vector2.ZERO
var ppm := 1.0

var _built := false
## The language the cards were built in (lang.gd).
var _built_lang := ""
var _paper: ColorRect
var _land: Node2D
var _content: Node2D
var _mat: ShaderMaterial
var _base_mesh: ArrayMesh
var _tint_mesh: ArrayMesh
var _streets_mesh: ArrayMesh
var _minor_mesh: ArrayMesh
var _edge_mesh: ArrayMesh
var _tint_key := -1
## The icons placed (map_icons.gd `place`).
var icons: Array[Dictionary] = []
## The hold: its touch index (-1: none), where it went down (px), its time (s) held.
var _hold_index := -1
var _hold_at := Vector2.ZERO
var _hold_t := 0.0
## A line shown for a moment (the time left, s): a refusal, a dot's or a "?"'s words.
var _note: PanelContainer
var _note_t := 0.0
## The dot or "?" tapped now: a First step's id for a "?" (`_unknown_sel`), a questline's id for a
## dot (`_story_sel`), and its map point; the gold button offered with its words (TRACK for a "?",
## ROUTE for a dot: `_offer`) and DETAILS for a dot.
var _unknown_sel := ""
var _story_sel := ""
var _sel_at := Vector2.INF
var _offer: Button
var _details: Button
## For checks: the last spot teleported to (INF: none).
var last_teleport := Vector2.INF
var _overlay: Control
var _close: Button
var _zoom_in: Button
var _zoom_out: Button
var _note_close: Button
var _close_face: Control
## Map hub v3: the sheet's parts over its top (siblings: inside the container they would fill it).
var _sheet_disc: Control
var _sheet_kicker: Label
var _sheet_title: Label
var _sheet_sub: Label
var _sheet_colour := Color.WHITE
## The tab on show in the header ("map", "quests", "collection"), restyled only on a change.
var _hub_tab := ""
var _touches := {}
var _pinch := 0.0
## Loop 3h slice 1: the fog's triangles (map points, three a triangle: the districts not
## discovered yet, clipped to the map's bounds).
var _fog := PackedVector2Array()
## The soft edge: the fog's merged shapes shrunk by FOG_RAMP metres each, one triangle list a step
## (each adds a little tone, so the fog thickens from its border inward).
var _fog_soft: Array[PackedVector2Array] = []
const FOG_RAMP := [45.0, 100.0, 170.0]
const FOG_A0 := 0.14  ## the fog's tone at its very edge
const FOG_A_STEP := 0.07  ## what each inset adds (the whole: 0.14 + 3 × 0.07 = 0.35)
## The quest pin (main.gd `quest_pin`: an entry with a place; {} none): drawn gold, the NEXT line's.
var quest_pick: Dictionary = {}
## 2026-11-17: the QUESTS screen's facts (main.gd `_fill_map_list`, `set_book`), the tabs built from
## them (quest_book.gd `tabs`), the screen, the QUESTS button and its badge, the NEXT line.
var book: Dictionary = {}
var tabs: Array = []
var _screen: QuestsScreen
## PLAY NOW down the map's right side (F 2026-12-25); `_play_folded` outlives a rebuild for a new language.
var _play: PlayNowPanel
var posters := PlayNow.Rotation.new()
var _play_folded := false
var _play_left := 0.0  # the posters' left end (px), folded too; the safe area's right end without them
var _play_shown := false  # noted once an opening
var _quests_btn: Button
## Design system v2 (13 Dec, the mock-up "map-before-after"): MAPA / ZADANIA / KOLEKCJA on top in
## one pill (ZADANIA is `_quests_btn`, its badge on it), filter chips bottom left instead of the
## legend card, the sun / moon look switch left of the clock.
var _tabs: ScrollContainer
var _tab_bar: PanelContainer
var _map_tab: Button
var _coll_btn: Button
var _chips: Array[Button] = []
var _chip_bar: PanelContainer
var _hold_hint: Label
var _look_btn: PanelContainer
var _looks: Array[Button] = []
var _clock_label: Label
## The chip on: "" everything, "story" the questlines (and the main line), "job" the side jobs.
var filter := ""
## The night look is on (the saved setting; `apply_look` paints it, `look_toggled` asks for it).
var night_look := false
signal look_toggled(on: bool)
## F 2026-12-17: Lato / Zima one tap from the map (weather.gd set_season; the Settings row is the same switch).
## The snowflake pill left of the sun / moon look switch; gold = winter on.
var winter_on := false
signal season_toggled(winter: bool)
var _season_btn: PanelContainer
var _season_icon: Button
## G2: the MOJE AUTO chip, over the QUESTS button.
var _car_btn: Button
var _badge: Label
var _next: Button
## F 2026-11-19 ("add the clock to the map", "when the user clicks the time show a clock where they
## can change it"): the clock left of the ✕, and its picker under it (what is open now, the looks).
var _clock_btn: Button
var _picker: PanelContainer
var _picker_open: Label
var _dial: Control
var _clock_icon: Control
var _time_buttons: Array[Button] = []
## The NEXT line's thing ({} none): {"words": [pl, en], "colour", "at", "entry" (a place to pin, {}
## none), "id" (an item to open the screen on, "" none)}.
var next_info: Dictionary = {}
## 2026-11-16: after First steps, the main line's next step as [pl, en] and its place (`set_next`).
var next_words: Array = []
var next_at := Vector2.INF
var next_chapter := ""
## The coach marks (hints.gd `map_tick`; `hints` is main.gd's, null in a check that wants none) and
## what the player did since the mark came up.
var hints: Hints
var _coach: PanelContainer
var _did_quests := false
var _did_hold := false
var _coach_words_id := ""
var _did_pin := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS  # the game is paused under it; the hold still runs
	visible = false
	get_viewport().size_changed.connect(_fit)


func _px(points: float) -> int:
	return maxi(1, roundi(points * pt))


func _build() -> void:
	_built = true
	_built_lang = Lang.code
	var t0 := Time.get_ticks_usec()
	if outline.size() < 3 and bounds.has_area():
		outline = PackedVector2Array([bounds.position, Vector2(bounds.end.x, bounds.position.y), bounds.end,
				Vector2(bounds.position.x, bounds.end.y)])
	if prepared.is_empty():
		prepared = MapArt.prepare(data, outline, outside)
	var m := MapArt.meshes(prepared)
	_base_mesh = m["base"]
	_streets_mesh = m["streets"]
	_minor_mesh = m["minor"]
	_edge_mesh = m["edge"]
	icons = MapIcons.place(landmarks, data.get("palm", []), prepared["bridges"])
	icons.append_array(MapIcons.place_extras(data.get("pois", [])))
	prepared = {}  # its arrays are in the meshes now
	print("full map: built in %.0f ms, %d icons" % [(Time.get_ticks_usec() - t0) / 1000.0, icons.size()])
	_paper = ColorRect.new()
	_paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_paper)
	_land = Node2D.new()
	_land.draw.connect(func() -> void:
		_land.draw_mesh(_base_mesh, null)
		if _tint_mesh != null:
			_land.draw_mesh(_tint_mesh, null))
	add_child(_land)
	_mat = ShaderMaterial.new()
	_mat.shader = Shader.new()
	_mat.shader.code = MapArt.WIDEN
	_content = Node2D.new()
	_content.material = _mat
	_content.draw.connect(func() -> void:
		if _view().y / ppm <= MINOR_M:
			_content.draw_mesh(_minor_mesh, null)
		_content.draw_mesh(_streets_mesh, null)
		_content.draw_mesh(_edge_mesh, null))
	add_child(_content)
	_overlay = Control.new()
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.draw.connect(_paint)
	add_child(_overlay)
	_close = UiKit.icon_button("close", pt)
	_zoom_in = UiKit.icon_button("plus", pt)
	_zoom_out = UiKit.icon_button("minus", pt)
	_zoom_in.name = "zoom_in"
	_zoom_out.name = "zoom_out"
	_zoom_in.pressed.connect(_zoom_centre.bind(1.15))
	_zoom_out.pressed.connect(_zoom_centre.bind(1.0 / 1.15))
	add_child(_zoom_in)
	add_child(_zoom_out)
	_close.name = "close"
	_close.pressed.connect(close)
	add_child(_close)
	_clock_btn = Button.new()
	_clock_btn.focus_mode = Control.FOCUS_NONE
	_clock_label = UiKit.line(_clock_btn, UiKit.CLOCK_WORDS, pt, UiKit.T_META, 600, UiKit.INK, HORIZONTAL_ALIGNMENT_CENTER, UiKit.TRACKING * 0.5)
	_clock_btn.pressed.connect(_clock_tapped)
	# F 2026-11-20: a sun or a moon left of the time (clock_dial.gd draws both)
	_clock_icon = Control.new()
	_clock_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clock_icon.draw.connect(func() -> void:
		var c: Dictionary = tod.local_clock() if tod != null else {}
		var night := tod != null and tod.has_method("sun_times") \
				and ClockDial.phase(float(c.get("hour", 12.0)), tod.sun_times()) == "clock_night"
		_clock_icon.draw_texture_rect(UiKit.mark("moon" if night else "sun", roundi(_clock_icon.size.x)),
				Rect2(Vector2.ZERO, _clock_icon.size), false, UiKit.GOLD))
	_clock_btn.add_child(_clock_icon)
	add_child(_clock_btn)
	_build_picker()
	_next = Button.new()
	_next.name = "next"
	_next.focus_mode = Control.FOCUS_NONE
	_next.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_next.clip_text = true
	_next.add_theme_font_size_override("font_size", _px(T_SUB + 1.0))
	_next.visible = false
	_next.pressed.connect(_next_tapped)
	add_child(_next)
	_tabs = ScrollContainer.new()
	_tabs.name = "tabs"
	_tabs.follow_focus = true
	_tabs.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tabs.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_tab_bar = UiKit.pill_bar(pt)
	_tabs.add_child(_tab_bar)
	var row := HBoxContainer.new()
	_tab_bar.add_child(row)
	var mw: Array = QuestBook.words("tab_map")
	_map_tab = _hub_button(Lang.pick(str(mw[0]), str(mw[1])), 0)
	_map_tab.name = "tab_map"
	_map_tab.pressed.connect(func() -> void:
		if _screen.visible:
			close_screen())
	row.add_child(_map_tab)
	var qw: Array = QuestBook.words("quests")
	_quests_btn = _hub_button(Lang.pick(str(qw[0]), str(qw[1])), 1)
	_quests_btn.name = "quests"
	_quests_btn.pressed.connect(func() -> void:
		open_screen())
	row.add_child(_quests_btn)
	var cw: Array = QuestBook.words("tab_collection")
	_coll_btn = _hub_button(Lang.pick(str(cw[0]), str(cw[1])), 2)
	_coll_btn.name = "tab_collection"
	_coll_btn.pressed.connect(func() -> void: open_screen("collection"))
	row.add_child(_coll_btn)
	row.add_theme_constant_override("separation", 0)
	add_child(_tabs)
	# The filter chips (the legend's marks on them): everything, the questlines, the side jobs, in
	# one dark pill like the tabs (they read on the light map too).
	_chip_bar = _pill("chips")
	# v3: separate round pills on the map, no dark bar behind them.
	_chip_bar.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	(_chip_bar.get_child(0) as HBoxContainer).add_theme_constant_override("separation", ceili(UiKit.GAP * pt))
	add_child(_chip_bar)
	for pick: Array in [["", "chip_all"], ["story", "chip_story"], ["job", "tab_jobs"]]:
		var w: Array = QuestBook.words(str(pick[1]))
		var chip := _tab_button(Lang.pick(str(w[0]), str(w[1])), str(pick[0]) == filter)
		chip.name = "chip_" + (str(pick[0]) if str(pick[0]) != "" else "all")
		chip.set_meta("filter", str(pick[0]))
		_chip_fill(chip, str(pick[0]) == filter)
		chip.custom_minimum_size.y = CHIP_H * pt
		_chip_room(chip, str(pick[0]) != "")
		chip.custom_minimum_size.x = 0.0
		if str(pick[0]) != "":
			var mark := Control.new()
			mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mark.set_meta("kind", str(pick[0]))
			mark.draw.connect(_chip_mark.bind(mark))
			chip.add_child(mark)
		chip.pressed.connect(set_filter.bind(str(pick[0])))
		_chip_bar.get_child(0).add_child(chip)
		_chips.append(chip)
	var hw: Array = QuestBook.words("legend_hold_pad" if Gamepad.in_use() else "legend_hold")
	if Gamepad.in_use():
		hw = [Gamepad.fmt(str(hw[0])), Gamepad.fmt(str(hw[1]))]
	_hold_hint = Label.new()
	_hold_hint.name = "hold_hint"
	_hold_hint.text = Lang.pick(str(hw[0]), str(hw[1]))
	_hold_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiKit.style_label(_hold_hint, "sub", pt)
	# On its own dark plate: as outlined text it was lost over streets and names (F 2026-12-22, "and map").
	_hold_hint.add_theme_color_override("font_color", UiKit.INK)
	var plate := UiKit.box(UiKit.CARD, UiKit.CARD, pt, UiKit.R_PILL, 0.0, 0.0)
	plate.content_margin_left = CHIP_END * pt
	plate.content_margin_right = CHIP_END * pt
	plate.content_margin_top = 3.0 * pt
	plate.content_margin_bottom = 3.0 * pt
	_hold_hint.add_theme_stylebox_override("normal", plate)
	add_child(_hold_hint)
	_look_btn = UiKit.pill_bar(pt)
	_look_btn.name = "map_look"
	var looks := HBoxContainer.new()
	looks.add_theme_constant_override("separation", 0)
	_look_btn.add_child(looks)
	_looks.clear()
	for key: String in ["sun", "moon"]:
		var b := UiKit.icon_button(key, pt, UiKit.SMALL_ICON)
		b.name = key
		b.pressed.connect(_choose_look.bind(key == "moon"))
		looks.add_child(b)
		_looks.append(b)
	add_child(_look_btn)
	_season_btn = UiKit.pill_bar(pt)
	_season_btn.name = "map_season"
	_season_icon = UiKit.icon_button("snow", pt, UiKit.SMALL_ICON)
	_season_icon.name = "snow"
	_season_icon.tooltip_text = Lang.pick("Zima / Lato", "Winter / Summer")
	_season_icon.pressed.connect(_choose_season)
	_season_btn.add_child(_season_icon)
	add_child(_season_btn)
	apply_season(winter_on)
	_car_btn = Button.new()
	_car_btn.name = "my_car"
	_car_btn.focus_mode = Control.FOCUS_NONE
	_car_btn.text = Lang.pick("MOJE AUTO", "MY CAR")
	_car_btn.custom_minimum_size = Vector2(0.0, 44.0) * pt
	UiKit.style_button(_car_btn, UiKit.Kind.SECONDARY, pt, T_SUB + 1.0, UiKit.R_PILL)
	for st in ["normal", "hover", "pressed", "hover_pressed"]:
		var cb := (_car_btn.get_theme_stylebox(st) as StyleBoxFlat).duplicate() as StyleBoxFlat
		cb.bg_color = UiKit.CARD_SOLID if st in ["normal", "hover"] else cb.bg_color
		cb.content_margin_left = 18.0 * pt
		cb.content_margin_right = 18.0 * pt
		_car_btn.add_theme_stylebox_override(st, cb)
	_car_btn.add_theme_color_override("font_color", UiKit.NEON_CYAN)
	_car_btn.pressed.connect(func() -> void:
		var why: Array = my_car_block.call() if my_car_block.is_valid() else []
		if not why.is_empty():
			_say(why)
			return
		close()
		my_car.emit())
	add_child(_car_btn)
	_badge = Label.new()
	_badge.name = "badge"
	_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.add_theme_font_size_override("font_size", _px(UiKit.T_LABEL))
	_badge.add_theme_font_override("font", UiKit.font_for(600))
	_badge.add_theme_color_override("font_color", UiKit.ON_GOLD)
	_badge.add_theme_stylebox_override("normal", UiKit.box(UiKit.BADGE_FILL, Color.TRANSPARENT, pt, UiKit.BADGE_D * 0.5, 0.0, 0.0))
	_badge.custom_minimum_size = Vector2.ONE * _px(UiKit.BADGE_D)
	_badge.visible = false
	_quests_btn.add_child(_badge)
	_note = _card(["", ""], [T_SUB, T_SUB])
	_note.name = "note"
	# v2: the place card is a ticket (clipped corner, neon rail), drawn under its words.
	var ticket := StyleBoxEmpty.new()
	ticket.content_margin_left = 14.0 * pt
	ticket.content_margin_right = 14.0 * pt + UiKit.HIT_MIN * pt * 0.75  # words clear of the ✕
	ticket.content_margin_top = 12.0 * pt
	ticket.content_margin_bottom = 10.0 * pt
	_note.add_theme_stylebox_override("panel", ticket)
	_note.draw.connect(func() -> void: UiKit.draw_sheet(_note, _note.size, pt, sheet_on()))
	_note.grow_vertical = Control.GROW_DIRECTION_BEGIN  # a late, taller minimum grows it up, off MY CAR
	_note.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_note.visible = false
	add_child(_note)
	# Its ✕ (iPhone 14 Dec: a card had no way out but waiting).
	_note_close = Button.new()
	_note_close.name = "note_close"
	_note_close.text = "✕"
	_note_close.focus_mode = Control.FOCUS_NONE
	_note_close.flat = true
	_note_close.add_theme_font_size_override("font_size", _px(16))
	_note_close.add_theme_color_override("font_color", UiKit.SUB)
	_note_close.custom_minimum_size = Vector2.ONE * UiKit.HIT_MIN * pt
	_note_close.pressed.connect(close_card)
	_note_close.visible = false
	_note.visibility_changed.connect(func() -> void: _note_close.visible = _note.visible)
	# Its round 36 pt face on the sheet (mock), under the 44 pt touch target.
	_close_face = Control.new()
	_close_face.name = "note_close_face"
	_close_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_close_face.visible = false
	_close_face.draw.connect(func() -> void:
		var c := _close_face.size * 0.5
		_close_face.draw_circle(c, c.x, UiKit.EDGE_STRONG)
		_close_face.draw_circle(c, c.x - maxf(1.0, pt), UiKit.RAISED))
	add_child(_close_face)
	add_child(_note_close)  # a sibling over the card's corner: inside the container it would fill the card
	# Map hub v3: the sheet's top block (disc, kicker, title, place · distance) over its words.
	_sheet_disc = Control.new()
	_sheet_disc.name = "sheet_disc"
	_sheet_disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet_disc.draw.connect(func() -> void:
		var c := _sheet_disc.size * 0.5
		var r := minf(c.x, c.y)
		_sheet_disc.draw_circle(c, r, UiKit.INK)
		_sheet_disc.draw_circle(c, r - 3.0 * pt, Access.tint(_sheet_colour))
		_sheet_disc.draw_rect(Rect2(c + Vector2(-1.6, -9.0) * pt, Vector2(3.2, 11.0) * pt), UiKit.INK)
		_sheet_disc.draw_rect(Rect2(c + Vector2(-1.6, 4.5) * pt, Vector2(3.2, 3.2) * pt), UiKit.INK))
	_sheet_kicker = _sheet_label(UiKit.T_META - 2.0, UiKit.GOLD, 600)
	_sheet_kicker.name = "sheet_kicker"
	_sheet_title = _sheet_label(22.0, UiKit.INK, 600)
	_sheet_title.name = "sheet_title"
	UiKit.shrinks(_sheet_title, UiKit.T_BODY, pt)
	_sheet_sub = _sheet_label(UiKit.T_META, UiKit.SUB, 500)
	_sheet_sub.name = "sheet_sub"
	for c: Control in [_sheet_disc, _sheet_kicker, _sheet_title, _sheet_sub]:
		c.visible = false
		add_child(c)
	_coach = _card([""], [T_SUB])
	_coach_words_id = ""
	_coach.name = "coach"
	_coach.visible = false
	add_child(_coach)
	_offer = _gold_button(Hints.words_of("track_offer"))
	_offer.name = "track_offer"
	_offer.pressed.connect(_offer_tapped)
	add_child(_offer)
	var dw: Array = QuestBook.words("b_details")
	_details = _gold_button(Lang.pick(str(dw[0]), str(dw[1])))
	_details.name = "details"
	UiKit.style_button(_details, UiKit.Kind.SECONDARY, pt, T_SUB + 1.0)  # v2: one gold per card
	_details.pressed.connect(_details_tapped)
	add_child(_details)
	_play = PlayNowPanel.new()
	_play.name = "play_now"
	_play.pt = pt
	_play.folded = _play_folded
	_play.started.connect(_play_start)
	_play.displayed.connect(posters.shown)
	_play.chosen.connect(func(_o: Dictionary) -> void:
		_fit()
		var to := _play.place_of(_play.pick)
		if to != Vector2.INF and not _play.free.has_point(to_screen(to)):  # in sight already: the map stays
			_look_at(to))
	_play.folded_changed.connect(func() -> void:
		_play_folded = _play.folded
		_note_shown.call_deferred()  # after the tapped poster became the big one
		_fit())  # only the panel: the map stays where the player left it (F, 2026-12-27)
	add_child(_play)
	_screen = QuestsScreen.new()
	_screen.name = "quests_screen"
	_screen.pt = pt
	_screen.safe = safe
	_screen.acted.connect(_on_acted)
	_screen.back.connect(close_screen)
	_screen.quit_quest.connect(_quit_tapped)
	_screen.seen.connect(_on_seen)
	add_child(_screen)
	# Map hub v3: the header (tabs, clock, ✕) stays over ZADANIA and KOLEKCJA, so they are tabs.
	# The clock's picker too: under the full-screen quests control it would take no input (daily
	# review 2026-12-17, tools #1). It is built before the screen, so it is raised with the header.
	for c: Control in [_picker, _tabs, _clock_btn, _close]:
		move_child(c, -1)
	night_look = hud != null and hud.map_settings != null and hud.map_settings.map_look_chosen and hud.map_settings.map_night
	apply_look(night_look, false)


## Recolour both mesh layers together, including while the map has paused the city.
func apply_look(night: bool, animate := true) -> void:
	if not _built:
		return
	if _look_tween != null:
		_look_tween.kill()
	var land := _land.material as ShaderMaterial
	if land == null:
		land = ShaderMaterial.new()
		land.shader = Shader.new()
		land.shader.code = MapArt.NIGHT_REMAP
		_land.material = land
	var paint := func(weight: float) -> void:
		if (_look_mix >= 0.5) != (weight >= 0.5):
			_overlay.queue_redraw()
		_look_mix = weight
		land.set_shader_parameter("night", weight)
		_mat.set_shader_parameter("night", weight)
		# Past the city's edge: a quiet paper next to the land, not a dark strip (iPhone 14 Dec).
		_paper.color = MapArt.OFF_MAP.lerp(MapArt.OFF_MAP_NIGHT, weight)
	# The switch's own state and icon follow every caller, not only its press (review 26).
	night_look = night
	for i in _looks.size():
		var selected := i == int(night)
		var b := _looks[i]
		UiKit.face(b, pt, UiKit.GOLD if selected else Color.TRANSPARENT, Color.TRANSPARENT,
				UiKit.TOUCH * 0.5 - UiKit.INSET, UiKit.INSET)
		(b.get_child(0) as TextureRect).modulate = UiKit.ON_GOLD if selected else UiKit.SECONDARY_INK
	var target := 1.0 if night else 0.0
	if animate and is_visible_in_tree():
		_look_tween = create_tween()
		_look_tween.tween_method(paint, _look_mix, target, 0.25)
	else:
		paint.call(target)


## Flip ink and outline together so the names stay readable through the fade.
func _place_ink(day := Color(0.16, 0.14, 0.2, 0.95)) -> Color:
	return UiKit.INK if _look_mix >= 0.5 else day


## The dark rim also separates the light ink from bright roads.
func _place_outline(day := Color(1.0, 0.97, 0.9, 0.85)) -> Color:
	return UiKit.CARD_SOLID if _look_mix >= 0.5 else day


func _box(alpha: float) -> StyleBoxFlat:
	var b := UiKit.card(pt, 10.0)  # the kit's card (no gold rail)
	b.bg_color = Color(UiKit.CARD, alpha)
	return b


## A small card: lines of text, Polish over English. Taps go through it to the map (its box too: a
## container stops them by default, and the coach mark took the ✕'s tap under it, 2026-11-17).
func _card(lines: Array, sizes: Array) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", _box(0.9))
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 0)
	p.add_child(v)
	for i in lines.size():
		var l := Label.new()
		l.text = lines[i]
		l.add_theme_font_size_override("font_size", _px(sizes[i]))
		l.add_theme_color_override("font_color", UiKit.GOLD if i == 0 and sizes[i] == T_TITLE else
				(UiKit.INK if i == 0 else UiKit.SUB))
		v.add_child(l)
	return p


## A square 48 pt button on the map's dark card look (the ✕).
## The clock's picker: a dark card with "what is open now" and one button per look.
func _build_picker() -> void:
	# A rebuild (the language changed) frees the old buttons: drop them, or `_show_time` meets a freed one
	# and `open` stops before `visible` with the game already paused (Astra bug hunt 2026-12-07, S1-3).
	_time_buttons.clear()
	_picker = PanelContainer.new()
	_picker.name = "time_picker"
	_picker.add_theme_stylebox_override("panel", _box(0.95))
	_picker.visible = false
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", _px(6))
	_picker.add_child(v)
	var title := Label.new()
	var tw: Array = QuestBook.words("clock_title")
	title.text = Lang.pick(str(tw[0]), str(tw[1]))
	title.add_theme_font_size_override("font_size", _px(T_TITLE))
	title.add_theme_color_override("font_color", UiKit.GOLD)
	v.add_child(title)
	_picker_open = Label.new()
	_picker_open.add_theme_font_size_override("font_size", _px(T_SUB))
	_picker_open.add_theme_color_override("font_color", UiKit.SUB)
	_picker_open.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_picker_open.custom_minimum_size.x = 300.0 * pt
	v.add_child(_picker_open)
	_dial = ClockDial.new()
	_dial.name = "clock_dial"
	_dial.pt = pt
	_dial.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_dial.picked.connect(_hour_picked)
	v.add_child(_dial)
	var hint := Label.new()
	var hw: Array = QuestBook.words("clock_drag")
	hint.text = Lang.pick(str(hw[0]), str(hw[1]))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiKit.style_label(hint, "sub", pt)
	v.add_child(hint)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", _px(6))
	v.add_child(row)
	# F 2026-11-20 (the kit's rules): the looks are SECONDARY buttons, the one the sun makes now
	# SELECTED (`_show_time`); no gold PRIMARY on this card.
	for pick: Array in TIME_PICKS:
		var b := Button.new()
		b.text = Lang.pick(str(pick[1]), str(pick[2])).to_upper()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(64.0, 44.0) * pt
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.name = "time_%d" % int(pick[0])
		b.set_meta("mode", int(pick[0]))
		b.pressed.connect(_time_tapped.bind(int(pick[0])))
		row.add_child(b)
		_time_buttons.append(b)
	add_child(_picker)


## The clock's words now ("PT 14:05"; "--:--" without a clock).
func _clock_words() -> String:
	if tod == null:
		return "--:--"
	var w: Array = GameTime.label(tod.local_clock())
	return Lang.pick(str(w[0]), str(w[1]))


## "Open now: ..." for the picker, from the time owner's table.
func _open_words() -> String:
	if tod == null:
		return ""
	var c: Dictionary = tod.local_clock()
	var names := PackedStringArray()
	for id: String in GameTime.open_ids(float(c.get("hour", 12.0))):
		var n: Array = GameTime.NAMES[id]
		names.append(Lang.pick(str(n[0]), str(n[1])))
	var none: Array = QuestBook.words("clock_none")
	var w: Array = QuestBook.fmt("clock_open", [", ".join(names) if not names.is_empty() else Lang.pick(str(none[0]), str(none[1]))])
	return Lang.pick(str(w[0]), str(w[1]))


func _clock_tapped() -> void:
	_picker.visible = not _picker.visible
	if _picker.visible:
		_unselect()  # the place card would sit over the dial (review 09)
		_note.visible = false
	_picker_open.text = _open_words()
	_show_time()
	print("full map: clock %s (%s)" % ["open" if _picker.visible else "closed", _clock_words()])
	_fit()


## The clock now on the watch, the clock button (SELECTED while its picker is open, its sun or
## moon) and the look buttons (the look the sun makes now SELECTED).
func _show_time() -> void:
	_clock_label.text = _clock_words()
	UiKit.face(_clock_btn, pt, UiKit.NIGHT_CARD, UiKit.GOLD if _picker.visible else UiKit.LINE2)
	_clock_icon.queue_redraw()
	if tod == null or not tod.has_method("sun_times"):
		return
	var c: Dictionary = tod.local_clock()
	_dial.set_time(float(c["hour"]), tod.sun_times(), GameTime.DAYS[clampi(int(c.get("weekday", 5)) - 1, 0, 6)])
	var now: int = tod.look_mode()
	for b: Button in _time_buttons:
		UiKit.style_button(b, UiKit.Kind.SELECTED if int(b.get_meta("mode")) == now else UiKit.Kind.SECONDARY, pt, T_SUB)


func _time_tapped(mode: int) -> void:
	if tod != null:
		tod.set_mode(mode)
		time_changed.emit()
	_picker.visible = false
	_show_time()
	print("full map: time picked %d, now %s" % [mode, _clock_words()])
	_fit()


## The watch's hand let go at `hour`: the clock moves forward there (time_of_day.gd `set_hour`).
func _hour_picked(hour: float) -> void:
	if tod != null:
		tod.set_hour(hour)
		time_changed.emit()
	_picker_open.text = _open_words()
	_show_time()
	print("full map: watch set %.2f, now %s" % [hour, _clock_words()])


## The snowflake: winter on or off (main.gd asks weather.gd, which keeps it in the settings).
func _choose_season() -> void:
	apply_season(not winter_on)
	season_toggled.emit(winter_on)


## Paint the switch (also main.gd, when the map opens or the Settings row changed the season).
func apply_season(winter: bool) -> void:
	winter_on = winter
	if _season_icon == null:
		return
	UiKit.face(_season_icon, pt, UiKit.GOLD if winter else Color.TRANSPARENT, Color.TRANSPARENT,
			UiKit.TOUCH * 0.5 - UiKit.INSET, UiKit.INSET)
	(_season_icon.get_child(0) as TextureRect).modulate = UiKit.ON_GOLD if winter else UiKit.SECONDARY_INK


func _choose_look(night: bool) -> void:
	if night == night_look:
		return
	night_look = night
	look_toggled.emit(night)
	if hud != null and hud.map_settings != null:
		hud.map_settings.map_look_chosen = true
		hud.map_settings.map_night = night
		hud.map_settings.save()  # map_night_changed already repainted both maps
	else:
		apply_look(night)


## Hub tabs reserve the count even when there is no new quest.
func _hub_button(word: String, i: int) -> Button:
	var b := UiKit.pill_button(word, pt, UiKit.T_SUB * Access.text_scale, UiKit.TRACKING, UiKit.INSET)
	b.toggle_mode = false
	b.custom_minimum_size.x = maxf(b.custom_minimum_size.x + (UiKit.SMALL_ICON * pt if i == 1 else 0.0),
			_px(UiKit.HUB_WIDTHS[i]))
	return b


## A gold button 48 pt tall (TRACK, ROUTE, DETAILS under a tapped mark).
func _gold_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.visible = false
	b.custom_minimum_size = Vector2(110.0, 48.0) * pt
	b.add_theme_font_size_override("font_size", _px(T_SUB + 1.0))
	UiKit.style_button(b, UiKit.Kind.PRIMARY, pt, T_SUB + 1.0)
	return b


## A dark pill holding a row of tabs or chips (the kit's card, round ends).
func _pill(name_: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = name_
	var pill := _box(0.94)
	pill.set_corner_radius_all(_px(TAB_H * 0.5 + 4.0))
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		pill.set_content_margin(side, 4.0 * pt)
	p.add_theme_stylebox_override("panel", pill)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", _px(2))
	p.add_child(row)
	return p


## A tab or a chip: SELECTED when on, SECONDARY otherwise (the kit's), 44 pt tall, round ends.
func _tab_button(text: String, on: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0.0, TAB_H) * pt
	UiKit.style_button(b, UiKit.Kind.SELECTED if on else UiKit.Kind.SECONDARY, pt, UiKit.T_META, UiKit.R_PILL)
	b.add_theme_font_override("font", UiKit.font_for(600))
	b.custom_minimum_size.x = b.get_combined_minimum_size().x + 16.0 * pt
	return b


## A chip's own fill: the chosen one's gold tint over the dark card, never over the map (the light
## map washed the tint out to a pale blot: the 14 Dec side-by-side), the rest the card.
func _chip_fill(c: Button, chosen: bool) -> void:
	for st in ["normal", "hover", "pressed", "hover_pressed"]:
		var sb := c.get_theme_stylebox(st) as StyleBoxFlat
		if sb != null:
			sb.bg_color = UiKit.CARD_SOLID.blend(UiKit.GOLD_TINT) if chosen else UiKit.CARD
			if not chosen and st in ["normal", "hover"]:
				sb.border_color = UiKit.EDGE_STRONG


## Map hub v3: the header's switch is one segmented pill: the tab on show a gold segment, the
## others its words alone on the pill (Witcher / Mafia hubs: the bar stays put on every tab).
func _seg_style(b: Button, on: bool) -> void:
	UiKit.face(b, pt, UiKit.GOLD if on else Color.TRANSPARENT, Color.TRANSPARENT, UiKit.TOUCH * 0.5 - UiKit.INSET, UiKit.INSET)
	var l := b.get_child(0) as Label
	l.add_theme_color_override("font_color", UiKit.ON_GOLD if on else UiKit.SECONDARY_INK)
	l.offset_right = -_px(UiKit.SMALL_ICON) if b == _quests_btn and _badge.visible else 0


## The header's tab from what is on show: MAPA, or the screen's ZADANIA / KOLEKCJA.
func _show_hub_tab() -> void:
	var now := "map"
	if _screen != null and _screen.visible:
		now = "collection" if _screen.tab == "collection" else "quests"
	if now == _hub_tab:
		return
	_hub_tab = now
	_seg_style(_map_tab, now == "map")
	_seg_style(_quests_btn, now == "quests")
	_seg_style(_coll_btn, now == "collection")


## A chip's mark, the legend's: the questline "!" disc, the side job's square.
func _chip_mark(mark: Control) -> void:
	var at := Vector2(16.0 * pt, mark.get_parent().size.y * 0.5) if mark.get_parent() is Control else Vector2.ZERO
	if str(mark.get_meta("kind", "")) == "story":
		mark.draw_circle(at, 6.0 * pt, Color("#e0527a"))
		mark.draw_rect(Rect2(at + Vector2(-0.7, -3.4) * pt, Vector2(1.4, 4.0) * pt), UiKit.INK)
		mark.draw_rect(Rect2(at + Vector2(-0.7, 1.4) * pt, Vector2(1.4, 1.4) * pt), UiKit.INK)
	else:
		mark.draw_rect(Rect2(at - Vector2(5.0, 5.0) * pt, Vector2(10.0, 10.0) * pt), Color("#ff8a3d"))


## A chip pressed: show only that kind of mark ("" everything); the main line's star always shows.
func set_filter(kind: String) -> void:
	filter = kind
	if kind == "job" and _story_sel != "":
		_unselect()  # its dot is hidden: its card goes too (review 07)
		_note.visible = false
	for c: Button in _chips:
		var chosen := str(c.get_meta("filter")) == kind
		UiKit.style_button(c, UiKit.Kind.SELECTED if chosen else UiKit.Kind.SECONDARY, pt, UiKit.T_META, UiKit.R_PILL)
		_chip_fill(c, chosen)
		c.add_theme_font_override("font", UiKit.font_for(600))
		_chip_room(c, str(c.get_meta("filter")) != "")
		c.reset_size()
	# The row and its pill take the chips' new sizes now, not at the next pan (A56 phone check
	# 14 Dec: the tapped chip kept its pressed width, overlapped its neighbour and spilled out).
	if _chip_bar != null and _built:
		_chip_bar.get_child(0).queue_sort()
		_place()
	if _overlay != null:
		_overlay.queue_redraw()


## Room at a chip's round ends (CHIP_END) and on the left for its mark if it has one, added once to each of its boxes. The kit shares one box
## between "pressed" and "hover_pressed", so a loop over the states gave the pressed look the room
## twice and the tapped chip grew by it (A56 phone check 14 Dec, "WĄTK").
func _chip_room(c: Button, marked: bool) -> void:
	var done: Array[StyleBox] = []
	for st in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		var sb := c.get_theme_stylebox(st)
		if sb != null and not done.has(sb):
			done.append(sb)
			sb.content_margin_left = (CHIP_MARK if marked else CHIP_END) * pt
			sb.content_margin_right = CHIP_END * pt


## Opens on the car, START_M across the screen's height.
func open(at: Vector2, yaw: float) -> void:
	if _built and _built_lang != Lang.code:
		# The language changed since the cards were made (Settings): make them again.
		# Detached first, so no draw callback of the old tree reaches the new one; the chips' list
		# is the new tree's alone (review 11: a language change left it holding freed buttons).
		for c in get_children():
			remove_child(c)
			c.queue_free()
		_chips.clear()
		_built = false
		_tint_key = -1
	if not _built:
		_build()
	car = at
	car_yaw = yaw
	centre = at
	_unselect()
	_touches.clear()
	_hold_index = -1
	_note_t = 0.0
	_note.visible = false
	_picker.visible = false
	_show_time()
	_did_quests = false
	_did_hold = false
	_did_pin = false
	_play_shown = false
	posters.open(Time.get_ticks_msec())
	_play.set_offers([] as Array[Dictionary], at)
	_play.pick = 0
	_screen.close()
	_screen.tab = ""  # each visit's QUESTS opens on its first tab (First steps while they last)
	if hints != null:
		hints.map_reset()
	visible = true
	if Gamepad.in_use():
		# With a pad: what its buttons do here, for a few seconds (no hint stays on the map).
		var pw: Array = QuestBook.words("pad_map")
		_say([Gamepad.fmt(str(pw[0])), Gamepad.fmt(str(pw[1]))])
		_note_t = 6.0
	_fit()
	ppm = clampf(_view().y / START_M, _ppm_min(), _ppm_max())
	_place()


## Zooms to `metres` across the screen's height, about the centre (--fullmap=M).
func show_span(metres: float) -> void:
	ppm = _view().y / maxf(metres, 1.0)
	_place()


## Opened by the first receipt: the posters alone teach here, under one line that stays (no coach mark).
func first_choice() -> void:
	hints = null
	if _play.folded:
		_play.fold(false)
		_look_at(car)  # as an opening with the posters up
	_say(QuestBook.words("play_first"))
	_note_t = INF


func close() -> void:
	if not visible:
		return
	posters.close(Time.get_ticks_msec())
	visible = false
	_touches.clear()
	_hold_index = -1
	_coach.visible = false
	if _screen != null:
		_screen.close()
	if hints != null:
		hints.map_reset()
	closed.emit()


func is_open() -> bool:
	return visible


func _view() -> Vector2:
	return get_viewport().get_visible_rect().size


func _ppm_min() -> float:
	return minf(_view().x / maxf(bounds.size.x, 1.0), _view().y / maxf(bounds.size.y, 1.0)) * 0.9


func _ppm_max() -> float:
	return _view().y / NEAR_M


## The NEXT line top left, the ✕ top right, QUESTS bottom right, the note (and its buttons) bottom
## centre, inside the safe area.
func _fit() -> void:
	if not _built or not visible:
		return
	var s := safe if safe.has_area() else Rect2(Vector2.ZERO, _view())
	var m := 8.0 * pt
	var on_map := not _screen.visible
	_show_hub_tab()
	_close.size = _close.custom_minimum_size
	_close.position = Vector2(s.end.x - _close.size.x, s.position.y + 10.0 * pt)  # v3: flush with the safe edge
	# The left edge between the header and chips leaves the right side free for the place sheet.
	_zoom_in.size = _zoom_in.custom_minimum_size
	_zoom_out.size = _zoom_out.custom_minimum_size
	var sheet := sheet_on()
	var gift: Array = my_car_gift.call() if my_car_gift.is_valid() else []
	_car_btn.text = Lang.pick("MOJE AUTO", "MY CAR") + ("" if gift.is_empty() else " · " + Lang.pick(str(gift[0]), str(gift[1])))
	_car_btn.add_theme_color_override("font_color", UiKit.NEON_CYAN if gift.is_empty() else UiKit.GOLD)
	_car_btn.size = Vector2(_car_btn.get_combined_minimum_size().x, 44.0 * pt)
	_car_btn.position = s.end - Vector2(0.0, 6.0 * pt) - _car_btn.size
	_play.visible = on_map and not sheet and not _picker.visible
	_play_left = _play.fit(s, _close.position.y + _close.size.y + m, _car_btn.position.y - m)
	_play.main_at = _main_at()
	var zoom_y := s.get_center().y
	_zoom_in.position = Vector2(s.position.x + m, zoom_y - _zoom_in.size.y - m * 0.5)
	_zoom_out.position = Vector2(_zoom_in.position.x, zoom_y + m * 0.5)
	_play.free = Rect2(_zoom_in.position.x + _zoom_in.size.x + m, _close.position.y + _close.size.y + m, 0.0, 0.0)
	# Nor under the posters or the folded bar, the bottom row or the hint over it.
	_play.free.end = Vector2(_play_left if _play.open_up() else s.end.x, _car_btn.position.y - 6.0 * pt - _hold_hint.get_combined_minimum_size().y) - Vector2(m, m)
	if _play.shown() and _play.folded:
		_play.free = _play.free.grow_side(SIDE_TOP, _play.free.position.y - _play.ground().end.y - m)
	_zoom_in.visible = on_map
	_zoom_out.visible = on_map
	_clock_label.text = _clock_words()
	_clock_btn.size = Vector2(_px(UiKit.CLOCK_WIDTH), _close.size.y)
	_clock_icon.position = (UiKit.CLOCK_ART.position * pt).round()
	_clock_icon.size = (UiKit.CLOCK_ART.size * pt).round()
	_clock_icon.queue_redraw()
	_clock_btn.position = Vector2(_close.position.x - m - _clock_btn.size.x, _close.position.y)
	_look_btn.size = _look_btn.get_combined_minimum_size()
	_look_btn.position = Vector2(_clock_btn.position.x - m - _look_btn.size.x, _close.position.y)
	_look_btn.visible = not _picker.visible and on_map
	_season_btn.size = _season_btn.get_combined_minimum_size()
	_season_btn.position = Vector2(_look_btn.position.x - m - _season_btn.size.x, _close.position.y)
	_season_btn.visible = _look_btn.visible
	# The tab bar: centred in the safe area, or as far right as fits left of the look switch.
	_tabs.reset_size()
	var tab_size := _tab_bar.get_combined_minimum_size()
	_tabs.size = Vector2(minf(tab_size.x, _season_btn.position.x - m - s.position.x), tab_size.y)
	var tx := s.position.x + (s.size.x - _tabs.size.x) * 0.5
	# PT-84: the look switch's slot is kept on every tab, so the switch never jumps between tabs.
	tx = minf(tx, _season_btn.position.x - m - _tabs.size.x)
	_tabs.position = Vector2(tx, _close.position.y + (_close.size.y - _tabs.size.y) * 0.5)
	if _picker.visible:
		_picker.reset_size()
		_picker.size = _picker.get_combined_minimum_size()
		_picker.position = Vector2(s.end.x - m - _picker.size.x, _close.position.y + _close.size.y + m)
	# The time card owns the corner while it is open; the place sheet hides MY CAR and the pill.
	_car_btn.visible = not _picker.visible and not sheet and on_map
	_chip_bar.visible = on_map
	_badge.size = _badge.custom_minimum_size
	# Inside ZADANIA's own box (review 12), v3: inline after its word, centred (mock 1-mapa).
	_badge.position = Vector2(_quests_btn.size.x - _badge.size.x - UiKit.BADGE_PAD * pt, (_quests_btn.size.y - _badge.size.y) * 0.5)
	# The chips bottom left, the hold hint over them.
	_chip_bar.reset_size()
	_chip_bar.size = _chip_bar.get_combined_minimum_size()
	_chip_bar.position = Vector2(s.position.x, s.end.y - 6.0 * pt - _chip_bar.size.y)
	_hold_hint.size = _hold_hint.get_combined_minimum_size()
	_hold_hint.position = Vector2(s.position.x, _chip_bar.position.y - 6.0 * pt - _hold_hint.size.y)
	_next.visible = not next_info.is_empty() and not sheet and not _picker.visible and on_map
	if _next.visible:
		# v3: no banner on top; the tracked (or next) goal is a pill bottom right, left of MY CAR.
		var right := _car_btn.position.x - m if _car_btn.visible else s.end.x
		var room := right - (_chips_right() + m)
		# Its words' width (the button clips them, so its own minimum is none), at least a touch target.
		var want := 0.0
		for key: String in ["words", "short"]:  # no room for the street: the metres matter more
			if key == "short" and (not next_info.has("short") or want <= minf(NEXT_W * pt, room)):
				break
			_next.text = Lang.pick(str(next_info[key][0]), str(next_info[key][1]))
			want = _next.get_theme_font("font").get_string_size(_next.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
					_next.get_theme_font_size("font_size")).x + _next.get_theme_stylebox("normal").get_minimum_size().x + 4.0
		_next.size = Vector2(clampf(want, NEXT_H * pt, maxf(NEXT_H * pt, minf(NEXT_W * pt, room))), 44.0 * pt)
		_next.position = Vector2(right - _next.size.x, _car_btn.position.y)
	for c: Control in [_sheet_disc, _sheet_kicker, _sheet_title, _sheet_sub, _close_face]:
		c.visible = sheet
	if sheet:
		_fit_sheet(s, m)
	elif _note.visible:
		# A message: a small card bottom right over MY CAR.
		_note_mode(false)
		var left := s.position.x if _play.shown() else _chips_right()
		var room_w := minf(360.0 * pt, _play_left - s.position.x - 2.0 * m - (left - s.position.x) - m)
		var nl := (_note.get_child(0) as VBoxContainer).get_child(0) as Label
		nl.autowrap_mode = TextServer.AUTOWRAP_OFF
		nl.custom_minimum_size = Vector2.ZERO
		var nbox := _note.get_theme_stylebox("panel")
		var sides := (nbox.content_margin_left + nbox.content_margin_right) if nbox != null else 28.0 * pt
		if nl.get_minimum_size().x > room_w - sides:
			nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			nl.custom_minimum_size.x = room_w - sides
			# Its lines' height from the font: the label knows it only next frame, so the box, its ✕ and the faces moved on the next tap.
			var nf := nl.get_theme_font("font")
			var npx := nl.get_theme_font_size("font_size")
			var lines_h := nf.get_multiline_string_size(nl.text, HORIZONTAL_ALIGNMENT_LEFT, nl.custom_minimum_size.x, npx).y
			nl.custom_minimum_size.y = ceilf(lines_h) + (roundf(lines_h / nf.get_height(npx)) - 1.0) * nl.get_theme_constant("line_spacing")
		var foot := 0.0
		var bw := 0.0
		for b: Button in [_offer, _details]:
			if b.visible:
				b.size = b.get_combined_minimum_size()
				bw += b.size.x + m
				foot = maxf(foot, b.size.y + m)
		var box := _note.get_theme_stylebox("panel")
		if box != null:
			box.content_margin_bottom = 10.0 * pt + foot
		# Its size from its words' own (the panel's minimum is only refreshed next frame).
		var words := (_note.get_child(0) as VBoxContainer)
		var inner := words.get_combined_minimum_size()
		var mb := box.content_margin_bottom if box != null else 0.0
		_note.reset_size()
		var side := (box.content_margin_left + box.content_margin_right) if box != null else 28.0 * pt
		_note.size = Vector2(maxf(inner.x + side, bw + m), inner.y + 12.0 * pt + mb)
		var ny := (_car_btn.position.y if _car_btn.visible else s.end.y) - m - _note.size.y
		_note.position = Vector2(_play_left - m - _note.size.x, ny)
		if _play.shown():  # the missions' faces stand over the line, not under it
			_play.free.end.y = minf(_play.free.end.y, ny - m)
	if _note_close != null and not sheet:
		_note_close.visible = _note.visible
		_note_close.size = _note_close.custom_minimum_size
		_note_close.position = _note.position + Vector2(_note.size.x - _note_close.size.x - 2.0 * pt, 2.0 * pt)
	if not sheet:
		var bx := _note.position.x + m + 4.0 * pt
		for b: Button in [_offer, _details]:
			if b.visible:
				b.size = b.get_combined_minimum_size()
				b.position = Vector2(bx, _note.position.y + _note.size.y - m - b.size.y)
				bx += b.size.x + m
	_screen.pt = pt
	_screen.safe = ScreenPoints.above_foot(s, _view(), pt)
	_screen.hub_top = _close.position.y + _close.size.y + 10.0 * pt
	_screen._fit()
	_place_coach()
	_place()


## Map hub v3 (mock 2-mapa-wybrane): the place sheet down the right side, under the header to
## the safe area's foot. A disc with the kind's colour, the kicker and title beside it, place ·
## distance, the words, and PROWADŹ + SZCZEGÓŁY filling the foot; its round ✕ top right.
func _fit_sheet(s: Rect2, _m: float) -> void:
	_note_mode(true)
	var w := minf(SHEET_W * pt, s.size.x * 0.42)
	var top := _close.position.y + _close.size.y + 10.0 * pt
	var pad := 16.0 * pt
	# The words' wrap and the panel's margins first: a size under the old (unwrapped) minimum would
	# be clamped up to it (the first render had the sheet 40 pt past the safe edge).
	var l0 := (_note.get_child(0) as VBoxContainer).get_child(0) as Label
	l0.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l0.custom_minimum_size = Vector2(floorf(w - 2.0 * pad) - 4.0, 0.0)  # a few px under: rounding never widens the sheet
	var box := _note.get_theme_stylebox("panel")
	var foot := 14.0 * pt + UiKit.BUTTON_H * pt + 10.0 * pt
	if box != null:
		box.content_margin_left = pad
		box.content_margin_right = pad
		box.content_margin_bottom = foot
	w = floorf(w)
	_note.reset_size()
	_note.position = Vector2(s.end.x - w, top)
	_note.size = Vector2(w, s.end.y - top)
	var at := _note.position
	_sheet_disc.size = Vector2.ONE * SHEET_DISC * pt
	_sheet_disc.position = at + Vector2(pad, pad)
	_sheet_disc.queue_redraw()
	var cx := pad + SHEET_DISC * pt + 12.0 * pt
	var text_w := w - cx - 40.0 * pt - pad * 0.25
	for l: Label in [_sheet_kicker, _sheet_title]:
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.clip_text = true
		l.size = Vector2(text_w, l.get_minimum_size().y)
	var block := _sheet_kicker.size.y + _sheet_title.size.y
	var ky := pad + (SHEET_DISC * pt - block) * 0.5
	_sheet_kicker.position = at + Vector2(cx, ky)
	_sheet_title.position = at + Vector2(cx, ky + _sheet_kicker.size.y)
	_sheet_sub.autowrap_mode = TextServer.AUTOWRAP_OFF
	_sheet_sub.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_sheet_sub.clip_text = true
	_sheet_sub.size = Vector2(w - 2.0 * pad, _sheet_sub.get_minimum_size().y)
	_sheet_sub.position = at + Vector2(pad, pad + SHEET_DISC * pt + 10.0 * pt)
	# The words under it: the panel's top margin keeps them clear of the top block.
	if box != null:
		box.content_margin_top = _sheet_sub.position.y - at.y + _sheet_sub.size.y + 8.0 * pt
	_note.size = Vector2(w, s.end.y - top)
	_note_close.visible = true
	_note_close.size = _note_close.custom_minimum_size
	_note_close.position = at + Vector2(w - 6.0 * pt - _note_close.size.x, 8.0 * pt)  # its face 10/12 pt in
	_close_face.size = Vector2.ONE * 36.0 * pt
	_close_face.position = _note_close.position + (_note_close.size - _close_face.size) * 0.5
	_close_face.queue_redraw()
	# The foot: the gold one wider (flex 1.2 : 1), both a full button tall.
	var shown: Array[Button] = []
	for b: Button in [_offer, _details]:
		if b.visible:
			shown.append(b)
	var gap := 8.0 * pt
	var room := w - 2.0 * pad - gap * maxf(shown.size() - 1, 0)
	var flex := {_offer: 1.2, _details: 1.0}
	var total := 0.0
	for b in shown:
		total += float(flex[b])
	var bx := at.x + pad
	for b in shown:
		var bw := room * float(flex[b]) / maxf(total, 0.001)
		b.size = Vector2(bw, UiKit.BUTTON_H * pt)
		b.position = Vector2(bx, at.y + _note.size.y - 14.0 * pt - b.size.y)
		bx += bw + gap


## The card's two faces: the v3 sheet (body 14.5 pt, round raised ✕) or the short message card.
func _note_mode(sheet: bool) -> void:
	var l0 := (_note.get_child(0) as VBoxContainer).get_child(0) as Label
	l0.add_theme_font_size_override("font_size", _px(14.5 if sheet else T_SUB))
	l0.add_theme_color_override("font_color", UiKit.INK)
	var box := _note.get_theme_stylebox("panel")
	if box != null and not sheet:
		box.content_margin_left = 14.0 * pt
		box.content_margin_right = 14.0 * pt + UiKit.HIT_MIN * pt * 0.75
		box.content_margin_top = 12.0 * pt
	_note_close.add_theme_color_override("font_color", UiKit.INK if sheet else UiKit.SUB)
	for b: Button in [_offer, _details]:
		b.add_theme_font_size_override("font_size", _px(14.0 if sheet else T_SUB + 1.0))
		b.add_theme_font_override("font", UiKit.font_for(600))


## The chips' right edge (px), where the place card may start.
func _chips_right() -> float:
	return _chip_bar.position.x + _chip_bar.size.x if _chip_bar != null else 0.0


## The map under the screen's centre and the zoom: the content's transform, the marks redrawn.
func _place() -> void:
	if not _built:
		return
	ppm = clampf(ppm, _ppm_min(), _ppm_max())
	if bounds.has_area():
		# The view stops at the city's edge (iPhone 14 Dec: a pan showed a dark band past it); on
		# an axis where the whole city fits, the centre stays inside the city as before.
		var half := _view() * 0.5 / ppm
		var lo := bounds.position + half
		var hi := bounds.end - half
		if lo.x > hi.x:
			lo.x = bounds.position.x
			hi.x = bounds.end.x
		if lo.y > hi.y:
			lo.y = bounds.position.y
			hi.y = bounds.end.y
		centre = centre.clamp(lo, hi)
	for n: Node2D in [_land, _content]:
		n.scale = Vector2(ppm, ppm)
		n.position = _view() * 0.5 - centre * ppm
	# The roads' width in points grows a little as it zooms in (a third of the zoom's power), so
	# they read as bold lines far out and don't swamp the blocks close in: metres per point here.
	var ref := _view().y / START_M
	_mat.set_shader_parameter("widen", pt * pow(ppm / maxf(ref, 0.0001), 0.33) / ppm)
	_content.queue_redraw()  # the side streets come and go with the zoom
	_overlay.queue_redraw()


## A map point (m) on the screen (px).
func to_screen(p: Vector2) -> Vector2:
	return _view() * 0.5 + (p - centre) * ppm



## For checks: the map's parts in pixels (the QUESTS screen's own: quests_screen.gd `rects`).
func rects() -> Dictionary:
	if not _built:
		return {}
	var out := {"close": _close.get_global_rect(), "quests": _quests_btn.get_global_rect(), "clock": _clock_btn.get_global_rect(),
			"tabs": _tabs.get_global_rect(), "map_tab": _map_tab.get_global_rect()}
	if _zoom_in.visible:
		out["zoom_in"] = _zoom_in.get_global_rect()
		out["zoom_out"] = _zoom_out.get_global_rect()
	# Hub v3: MY CAR, the chips and the look switch only where they show (MAPA; MY CAR not under a sheet).
	if _car_btn.visible:
		out["my_car"] = _car_btn.get_global_rect()
	if _chip_bar.visible:
		out["chips"] = _chip_bar.get_global_rect()
	if _look_btn.visible:
		out["look"] = _look_btn.get_global_rect()
		out["season"] = _season_btn.get_global_rect()
	if _picker.visible:
		out["picker"] = _picker.get_global_rect()
	if _next.visible:
		out["next"] = _next.get_global_rect()
	if _note.visible:
		out["note"] = _note.get_global_rect()
		out["note_close"] = _note_close.get_global_rect()
	if _coach.visible:
		out["coach"] = _coach.get_global_rect()
	if _offer.visible:
		out["offer"] = _offer.get_global_rect()
	if _details.visible:
		out["details"] = _details.get_global_rect()
	if _badge.visible:
		out["badge"] = _badge.get_global_rect()
	out.merge(_play.rects())
	if _screen.visible:
		out["screen"] = _screen.get_global_rect()
	return out


## Loop 3h slice 1: the districts to show (districts.gd `view()`) and the total per cent; call
## after open(). The fog is triangulated here once (the map is paused), so painting it is a few
## dozen triangles in the overlay's one batch (+0 draw calls).
## Loop 3h slice 2: `syrenki_total` > 0 adds one line, "Syrenki found/total", above the total.
func set_districts(view: Array[Dictionary], total: int, syrenki_found := 0, syrenki_total := 0) -> void:
	districts = view
	districts_total = total
	# The districts' pastels: built once (their shapes don't change; only the fog does).
	if _tint_key != view.size():
		_tint_key = view.size()
		_tint_mesh = MapArt.districts(view, outline)
		if _land != null:
			_land.queue_redraw()
	_fog = PackedVector2Array()
	var frame := PackedVector2Array([bounds.position, Vector2(bounds.end.x, bounds.position.y), bounds.end,
			Vector2(bounds.position.x, bounds.end.y)])
	if outline.size() >= 3:
		frame = outline  # map north's L
	# F 2026-11-20 ("looks bad"): the fog was each unfound district alone, so two touching ones
	# darkened their overlap twice (the dark squares) and every edge was a hard line. Now the
	# districts are merged into one shape (one tone), and a few insets of it add a soft ramp.
	var found_polys: Array[PackedVector2Array] = []
	for d in districts:
		if d["found"]:
			for poly: PackedVector2Array in d["polys"]:
				found_polys.append(poly)
	var shapes: Array[PackedVector2Array] = []  # the merged unfound districts (the insets' source)
	var pieces: Array[PackedVector2Array] = []  # the fill: unfound minus the others minus the found, no overlap, no holes
	for d in districts:
		if d["found"]:
			continue
		for poly: PackedVector2Array in d["polys"]:
			var parts: Array[PackedVector2Array] = [poly]
			if bounds.has_area():
				parts = Geometry2D.intersect_polygons(poly, frame)
			for part in parts:
				var fresh: Array[PackedVector2Array] = [part]
				for e in pieces:
					fresh = _minus_all(fresh, e)
				pieces.append_array(fresh)
				shapes.append(part)
	shapes = _union_all(shapes)
	for f in found_polys:  # a found district is never under fog, even one the unfound ones surround
		pieces = _minus_all(pieces, f)
	for piece in pieces:
		for i in Geometry2D.triangulate_polygon(piece):
			_fog.append(piece[i])
	_fog_soft.clear()
	for shape in shapes:
		if Geometry2D.is_polygon_clockwise(shape):
			continue  # a hole's outline, not a shape
		for step in FOG_RAMP:
			var rings: Array[PackedVector2Array] = []
			for ring in Geometry2D.offset_polygon(shape, -step, Geometry2D.JOIN_ROUND):
				if not Geometry2D.is_polygon_clockwise(ring):
					rings.append(ring)
			for f in found_polys:
				rings = _minus_all(rings, f)
			var inner := PackedVector2Array()
			for ring in rings:
				for i in Geometry2D.triangulate_polygon(ring):
					inner.append(ring[i])
			_fog_soft.append(inner)
	if not _built:
		return

## The shapes with every touching pair merged into one (repeat until none is left). A ring the
## merge closes round a hole comes back with the hole too: only the outline is kept (the hole is
## cut out again where the found districts are taken off).
static func _union_all(shapes: Array[PackedVector2Array]) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = shapes.duplicate()
	var again := true
	while again:
		again = false
		for i in out.size():
			for j in range(i + 1, out.size()):
				var outers: Array[PackedVector2Array] = []
				for r in Geometry2D.merge_polygons(out[i], out[j]):
					if not Geometry2D.is_polygon_clockwise(r):
						outers.append(r)
				if outers.size() == 1:
					out[i] = outers[0]
					out.remove_at(j)
					again = true
					break
			if again:
				break
	return out


## Every shape of `shapes` minus `cut`, as solid outlines (no holes: triangulation has none).
static func _minus_all(shapes: Array[PackedVector2Array], cut: PackedVector2Array) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for s in shapes:
		out.append_array(_minus(s, cut, 0))
	return out


## `s` minus `c`. When `c` lies inside `s` the result has a hole, which a triangle fill can't show:
## then `s` is cut in two along the line through `c`'s middle first, so `c` becomes a notch of each half.
static func _minus(s: PackedVector2Array, c: PackedVector2Array, depth: int) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var holey := false
	for r in Geometry2D.clip_polygons(s, c):
		if Geometry2D.is_polygon_clockwise(r):
			holey = true
		else:
			out.append(r)
	if not holey or depth >= 2:
		return out
	var lo := INF
	var hi := -INF
	for v in c:
		lo = minf(lo, v.y)
		hi = maxf(hi, v.y)
	var cy := (lo + hi) * 0.5
	var halves: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(-1e7, -1e7), Vector2(1e7, -1e7), Vector2(1e7, cy), Vector2(-1e7, cy)]),
		PackedVector2Array([Vector2(-1e7, cy), Vector2(1e7, cy), Vector2(1e7, 1e7), Vector2(-1e7, 1e7)])]
	var res: Array[PackedVector2Array] = []
	for h in halves:
		for p in Geometry2D.intersect_polygons(s, h):
			if not Geometry2D.is_polygon_clockwise(p):
				res.append_array(_minus(p, c, depth + 1))
	return res


## The main line's star (INF: none), from the registry.
func _main_at() -> Vector2:
	return markers.where(MapMarkers.MAIN_STAR)


## The questlines' starts the map shows now (the registry's STORY layer by the rule table).
func _stories() -> Dictionary:
	# The side jobs' chip hides the questlines everywhere: dots, names, taps, the coach (review 07).
	if filter == "job":
		return {"at": PackedVector2Array(), "colour": PackedColorArray(), "shape": PackedInt32Array(),
				"group": PackedStringArray(), "extra": []}
	return markers.shown(MapMarkers.Layer.STORY, MapMarkers.View.FULL_MAP, MapMarkers.context_of(focus, flying))


## A questline's dot within a finger of `at` (px).
func _story_near(at: Vector2) -> bool:
	for p in (_stories()["at"] as PackedVector2Array):
		if to_screen(p).distance_to(at) < 18.0 * pt:
			return true
	return false



## 2026-11-17: the QUESTS screen's facts (quest_book.gd `tabs` reads them; main.gd gathers them on
## open) and the quest pin as main.gd keeps it ({} none; a place's pin is drawn and is the NEXT
## line's). The NOW entry can supply a live objective for NEXT. Call after open().
func set_book(facts: Dictionary, pin := {}) -> void:
	book = facts
	quest_pick = pin if not pin.is_empty() and pin.get("at", Vector2.INF) != Vector2.INF and str(pin.get("action", "")) == "" else {}
	_rebuild()


## The tabs again from `book`, the NEXT line and the badge; the screen too while it is up.
func _rebuild() -> void:
	book["tracked"] = str(quest_pick.get("id", ""))
	tabs = QuestBook.tabs(book)
	next_info = _next_of()
	if not _built:
		return
	var busy := not (book.get("now", {}) as Dictionary).is_empty() or not bool(book.get("play_now", false))
	_play.set_offers(PlayNow.offers(tabs, car, busy, posters, flying), car)
	var n := QuestBook.new_count(book)
	_badge.text = str(n)
	if _badge.visible != (n > 0):
		_hub_tab = ""  # ZADANIA's room for the badge comes and goes with it
	_badge.visible = n > 0
	_next.visible = not next_info.is_empty()
	if _next.visible:
		var w: Array = next_info["words"]
		_next.text = Lang.pick(str(w[0]), str(w[1]))
		_style_next(Access.tint(next_info["colour"]), bool(next_info.get("tracked", false)))
	_screen.quit_what = quit_what
	_screen.now_entry = book.get("now", {})
	_screen.next_step = next_step
	_screen.car = book.get("car", Vector2.INF)
	if _screen.visible:
		_screen.show_book(tabs)
	_fit()
	if _play.open_up() and not _play_shown:
		_look_at(centre)  # the car over the panel, not under it
		_note_shown()
		if Gamepad.in_use():
			var pw: Array = QuestBook.words("play_pad")
			_say([Gamepad.fmt(str(pw[0])), Gamepad.fmt(str(pw[1]))])
			_note_t = 6.0


## The one next step (phone.gd `next_step`), the same as Pause and the driving screen show. Set before `set_book`.
var next_step: Dictionary = {}


## The statistics hear once an opening that PLAY NOW was seen: with the map, or when its folded bar is opened.
func _note_shown() -> void:
	if _play.open_up() and not _play_shown:
		_play_shown = true
		play_noted.emit("shown", _play.chosen_offer())


## A phone-only chapter still has a destination in STORY.
func set_next(words: Array, at := Vector2.INF, chapter := "") -> void:
	next_words = words
	next_at = at
	next_chapter = chapter


## Current work, a chosen route, then the story before any optional steps.
func _next_of() -> Dictionary:
	var tr := _tracked()
	var nx: Array = QuestBook.words("next")
	var now: Dictionary = book.get("now", {})
	if not now.is_empty():
		if now.get("order", false):
			return {"words": [now.pl, now.en], "colour": now.colour, "at": now.at, "entry": {}, "id": "pickup"}
		var objective: Array = now.get("objective", [])
		if objective.is_empty():
			objective = [now.pl, now.en]
		return {"words": objective, "colour": now["colour"], "at": now["at"], "entry": {}, "id": ""}
	if not tr.is_empty():
		# Hub v3: the ◆ says tracked; the pill names the place and how far (mock 1-mapa).
		var d := car.distance_to(tr["at"])
		var dist := "%d m" % (int(round(d / 10.0)) * 10) if d < 995.0 else "%.1f km" % (d / 1000.0)
		return {"words": ["◆ %s · %s" % [tr["pl"], dist.replace(".", ",")], "◆ %s · %s" % [tr["en"], dist]],
				"colour": GOLD, "at": tr["at"], "entry": {}, "id": "", "tracked": true}
	if not next_step.is_empty():
		var story: bool = next_step.kind == "story"
		var short: Array = next_step.get("short", next_step.line)
		return {"words": ["%s · %s" % [nx[0], next_step.line[0]], "%s · %s" % [nx[1], next_step.line[1]]],
				"short": ["%s · %s" % [nx[0], short[0]], "%s · %s" % [nx[1], short[1]]],
				"colour": MainLine.COLOUR if story else next_step.colour, "entry": next_step.entry,
				"at": next_step.entry.get("at", next_at if next_chapter == next_step.id else Vector2.INF),
				"id": ("arc_" if story else "") + str(next_step.id)}
	if next_chapter != "":
		return {"words": ["%s · %s" % [nx[0], next_words[0]], "%s · %s" % [nx[1], next_words[1]]],
				"colour": MainLine.COLOUR, "at": next_at, "entry": {}, "id": "arc_" + next_chapter}
	for t: Dictionary in tabs:
		if str(t["key"]) != "steps":
			continue
		for it: Dictionary in t["items"]:
			if bool(it["done"]) or bool(it.get("locked", false)):
				continue
			var e: Dictionary = {}
			for b: Dictionary in it["buttons"]:
				if str(b["key"]) == "map":
					e = b["entry"]
			var sub: Array = it["sub"]
			return {"words": ["%s · %s · %s" % [nx[0], it["title"][0], sub[0]], "%s · %s · %s" % [nx[1], it["title"][1], sub[1]]],
					"colour": it["colour"], "at": it["at"], "entry": e, "id": str(it["id"])}
	if next_words.size() == 2 and str(next_words[1]) != "":
		return {"words": ["%s · %s" % [nx[0], next_words[0]], "%s · %s" % [nx[1], next_words[1]]], "colour": MainLine.COLOUR,
				"at": next_at, "entry": {}, "id": ""}
	for t: Dictionary in tabs:
		for it: Dictionary in t["items"]:
			if bool(it.get("new", false)):
				return {"words": ["%s · %s" % [nx[0], it["title"][0]], "%s · %s" % [nx[1], it["title"][1]]], "colour": it["colour"],
						"at": it["at"], "entry": {}, "id": str(it["id"])}
	return {}


func _style_next(_col: Color, _tracked: bool) -> void:
	# Hub v3: one dark pill whatever it says (gold is only for a press or the chosen tab); the ◆
	# and the place's pin on the map carry the tracked state.
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		_next.add_theme_color_override(k, UiKit.INK)
	_next.add_theme_font_override("font", UiKit.font_for(600))
	_next.add_theme_font_size_override("font_size", _px(13.0))
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb := UiKit.box(UiKit.CARD if st != "pressed" else UiKit.RAISED, UiKit.EDGE_STRONG, pt, UiKit.R_PILL, 1.0, 0.0)
		sb.content_margin_left = 16.0 * pt
		sb.content_margin_right = 16.0 * pt
		_next.add_theme_stylebox_override(st, sb)


## A tap on the NEXT line (the pad's X): the tracked place or the next goal is looked at; a First
## step's place becomes the pin; a step or questline with no place opens QUESTS on it.
func _next_tapped() -> void:
	if next_info.is_empty():
		return
	var e: Dictionary = next_info["entry"]
	if not e.is_empty():
		_pin(e)
	elif next_info["id"] == "pickup":
		open_screen("jobs")
	elif str(next_info["id"]).begins_with("arc_"):
		open_screen("story", str(next_info["id"]))
	elif next_info["at"] != Vector2.INF:
		centre = next_info["at"]
		_place()
	elif str(next_info["id"]) != "":
		open_screen("", str(next_info["id"]))
	print("full map: next %s" % str(next_info["words"][1]))


## The QUESTS screen over the map, on tab `on` ("" the first) and item `item_id` ("" the first).
func open_screen(on := "", item_id := "") -> void:
	if not _built:
		return
	# Astra bug hunt 2026-12-07 C06: QUESTS takes releases, so discard the map gesture now.
	_cancel_hold()
	_touches.clear()
	_tap_at = Vector2.INF
	_pinch = 0.0
	_unselect()
	_note.visible = false  # hub v3: the place sheet stays on the MAPA tab
	_did_quests = true
	_coach.visible = false
	_screen.quit_what = quit_what
	_screen.now_entry = book.get("now", {})
	_screen.hub_top = _close.position.y + _close.size.y + 10.0 * pt
	_screen.open(tabs, on, item_id)
	_fit()  # the header's tab, and the map's own controls hidden under the hub
	print("full map: QUESTS on %s" % _screen.tab)


## Back from the QUESTS screen to the map.
func close_screen() -> void:
	_screen.close()
	_fit()
	print("full map: QUESTS closed")


## A button of the QUESTS screen: SHOW ON MAP pins the place and the map looks at it, STOP TRACKING
## lets the pin go, a request (START, CALL, a ride, the night) and a rival's RACE close the map and
## go to main.gd, the NOW line's SHOW looks at the target.
func _on_acted(key: String, e: Dictionary) -> void:
	match key:
		"map":
			close_screen()
			_pin(e)
		"untrack":
			_untrack()
		"race":
			print("full map: rival %d called out" % int(e.get("rung", -1)))
			rival_called.emit(int(e.get("rung", -1)))
			close()
		"notebook":
			print("full map: notebook %s" % str(e.get("target", "")))
			notebook.emit(str(e.get("target", "")))
			close()
		"now":
			close_screen()
			if e.get("at", Vector2.INF) != Vector2.INF:
				centre = e["at"]
				_place()
		_:
			print("full map: quest request %s" % str(e.get("id", "")))
			close()  # R17-G1: first, or the open map is "a card up" and the start refuses itself
			quest_picked.emit(e)


## The map looks at `p` (m): in the middle of what PLAY NOW leaves free while its posters are up.
func _look_at(p: Vector2) -> void:
	centre = p
	if _play.open_up():
		centre.x += _play_push()
	_place()


## How far (m) PLAY NOW's posters push the middle of the map to the left.
func _play_push() -> float:
	var left := safe.position.x if safe.has_area() else 0.0
	return (_view().x - left - _play.left_end()) * 0.5 / ppm


## Where a target's and the main mission's marks stand: the view less a rim, over the bottom row and its hint, left of PLAY NOW's
## posters or under its folded bar; one outside it waits at its edge.
func edge_rect() -> Rect2:
	var r := Rect2(Vector2.ZERO, _view())
	if _chip_bar.visible:
		r.end.y = _hold_hint.position.y
	if _play.open_up():
		r.end.x = _play.left_end() - global_position.x
	elif _play.shown():
		r = r.grow_side(SIDE_TOP, global_position.y - _play.ground().end.y)
	return r.grow(-24.0 * pt)


## PLAY NOW's START: why not yet, on the map; else the map closes and
## play_start.gd takes it: the way to its place, or its call.
func _play_start(o: Dictionary) -> void:
	var why: Array = can_teleport.call() if can_teleport.is_valid() else []
	if why.is_empty() and flying and (o["place"] as Dictionary).is_empty() and str(o["kind"]) != "heli":
		why = QuestBook.words("play_land")
	if not why.is_empty():
		_say(why)
		return
	print("full map: play now, start %s" % o["id"])
	posters.started(o["id"])
	play_noted.emit("start", o)
	close()  # first, or the open map is "a card up" and the start refuses itself
	play_started.emit(o)


## `e`'s place becomes the quest pin (the route follows, main.gd) and the map looks at it.
func _pin(e: Dictionary) -> void:
	if book.get("now", {}).get("order", false):
		book["now"] = {}
		quit_what = []
	quest_pick = e
	_did_pin = true
	print("full map: quest pin %s at %.0f, %.0f" % [e["id"], e["at"].x, e["at"].y])
	quest_picked.emit(e)
	_rebuild()
	_look_at(e["at"])


## The QUESTS screen looked at a NEW item: no longer new here (main.gd forgets it in the save).
func _on_seen(id: String) -> void:
	var marked := false  # an invite's mark (counted), not only the story's next chapter
	for s: Dictionary in book.get("stories", []):
		if str(s["id"]) == QuestBook.line_id(id) and bool(s.get("new", false)):
			s["new"] = false
			marked = true
	var chairs: Dictionary = book.get("chairs", {})
	if id == "job_chairs" and bool(chairs.get("new", false)):
		chairs["new"] = false
		marked = true
	for t: Dictionary in tabs:  # in place: the screen's order and pick stay
		for it: Dictionary in t["items"]:
			if str(it["id"]) == id and bool(it["new"]):
				it["new"] = false
				t["new"] = maxi(0, int(t["new"]) - (1 if marked else 0))
	var n := QuestBook.new_count(book)
	_badge.text = str(n)
	if _badge.visible != (n > 0):
		_hub_tab = ""  # ZADANIA's room for the badge comes and goes with it
	_badge.visible = n > 0
	seen.emit(id)


## QUIT on the screen's NOW line, tapped twice: the map closes and main.gd gives the run up.
func _quit_tapped() -> void:
	print("full map: quit quest %s" % str(quit_what[1] if quit_what.size() > 1 else ""))
	close()
	quit_quest.emit()


## --quest-tab=N (shots): the QUESTS screen on its N-th tab.
func show_tab(n: int) -> void:
	if n >= 0 and n < tabs.size():
		open_screen(str(tabs[n]["key"]))


## --quest-pick=N (tests, shots): the first button of item N of the first tab, as a tap would.
func pick_item(n: int) -> void:
	open_screen(QuestBook.first_tab(tabs))
	var list := _screen.items()
	if n < 0 or n >= list.size() or (list[n]["buttons"] as Array).is_empty():
		print("full map: no item %d to pick" % n)
		return
	_screen.select(n)
	var b: Dictionary = list[n]["buttons"][0]
	_on_acted(str(b["key"]), b["entry"])



## The tracked place ({} none): the pin, when it is a place (a request or a rival's call is no track).
func _tracked() -> Dictionary:
	if quest_pick.is_empty() or str(quest_pick.get("action", "")) != "" or quest_pick.get("at", Vector2.INF) == Vector2.INF:
		return {}
	return quest_pick


## The pin goes (STOP TRACKING; main.gd lets the track go).
func _untrack() -> void:
	if quest_pick.is_empty():
		return
	quest_pick = {}
	print("full map: track off")
	quest_picked.emit({})
	_rebuild()
	_place()


## The tapped mark's note and buttons go.
## The sheet's place line [pl, en] (mock 2-mapa-wybrane: "Smolna · 0,9 km · ~3 min"): the nearest
## named street, the distance from the car and a rough drive (streets ~1.3x the line, ~30 km/h).
func _where(at: Vector2) -> Array:
	var m := car.distance_to(at)
	var dist := "%d m" % (int(round(m / 10.0)) * 10) if m < 995.0 else "%.1f km" % (m / 1000.0)
	var mins := "~%d min" % maxi(1, ceili(m * 1.3 / 8.3 / 60.0))
	var street := street_near(at)
	var head := (street + " · ") if street != "" else ""
	return [head + dist.replace(".", ",") + " · " + mins, head + dist + " · " + mins]


## The name of the named road nearest `at` (map metres) within 80 m, "" none (the map data's roads).
func street_near(at: Vector2) -> String:
	var best := 80.0 * 80.0
	var out := ""
	for r: Dictionary in data.get("roads", []):
		var name := str(r.get("name", ""))
		if name == "":
			continue
		var p: Array = r.get("p", [])
		for i in range(0, p.size() - 3, 2):
			var a := Vector2(float(p[i]), float(p[i + 1]))
			var b := Vector2(float(p[i + 2]), float(p[i + 3]))
			var d := Geometry2D.get_closest_point_to_segment(at, a, b).distance_squared_to(at)
			if d < best:
				best = d
				out = name
	return out


## A label of the sheet's top block.
func _sheet_label(size_pt: float, colour: Color, weight: int) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", UiKit.font_for(weight))
	l.add_theme_font_size_override("font_size", _px(size_pt))
	l.add_theme_color_override("font_color", colour)
	return l


## Whether the card is the place sheet now (a tapped mark), not a short message.
func sheet_on() -> bool:
	return _note != null and _note.visible and (_story_sel != "" or _unknown_sel != "")


## Map hub v3: a tapped mark's sheet: `kicker`, `title`, `sub` (place · distance) and `body`, each
## [pl, en]; `colour` its disc. It stays until ✕, a tap on the map, Back or another mark.
func _show_sheet(kicker: Array, title: Array, sub: Array, body: Array, colour: Color) -> void:
	_sheet_kicker.text = Lang.pick(str(kicker[0]), str(kicker[1])).to_upper()
	_sheet_title.text = Lang.pick(str(title[0]), str(title[1]))
	_sheet_sub.text = Lang.pick(str(sub[0]), str(sub[1]))
	_sheet_colour = colour
	var box: VBoxContainer = _note.get_child(0)
	var l0 := box.get_child(0) as Label
	l0.text = Lang.pick(str(body[0]), str(body[1]) if body.size() > 1 else "")
	(box.get_child(1) as Label).visible = false
	_note.visible = true
	_note_t = 0.0  # a sheet waits for the player
	_fit()
	# The chosen mark stays in view, left of the sheet.
	if _sel_at != Vector2.INF:
		var edge := _note.position.x - 28.0 * pt
		var x := to_screen(_sel_at).x
		if x > edge:
			centre.x += (x - edge) / ppm
			_place()


## Closes the place card: its ✕, a tap on the map beside it, or the time running out.
func close_card() -> void:
	_note.visible = false
	_note_t = 0.0
	_unselect()
	_fit()


func _unselect() -> void:
	_unknown_sel = ""
	_story_sel = ""
	_sel_at = Vector2.INF
	if _offer != null:
		_offer.visible = false
		_details.visible = false


## A short tap on a PLAY NOW face: its card becomes the big one, and folded posters open on it.
func _tap_face(at: Vector2) -> bool:
	var i := _play.face_at(at, to_screen)
	if i < 0:
		return false
	_cancel_hold()
	_play.tap(i)
	return true


## A short tap on a "?" mark: the First step's teaser line, and TRACK (the pin is its place).
func _tap_unknown(at: Vector2) -> bool:
	var v := markers.shown(MapMarkers.Layer.UNKNOWN, MapMarkers.View.FULL_MAP, MapMarkers.context_of(focus, flying))
	var best := -1
	var best_d := 20.0 * pt
	var v_at: PackedVector2Array = v["at"]
	for i in v_at.size():
		var d := to_screen(v_at[i]).distance_to(at)
		if d < best_d:
			best = i
			best_d = d
	if best < 0:
		return false
	_cancel_hold()
	_unselect()
	_unknown_sel = str((v["extra"][best] as Dictionary).get("step", ""))
	_sel_at = v_at[best]
	_offer.text = Hints.words_of("track_offer")
	_offer.visible = _tracked().get("id", "") != "unknown_" + _unknown_sel
	_show_sheet(QuestBook.words("sheet_step"), ["?", "?"], _where(_sel_at), MapTrack.teaser(_unknown_sel), UiKit.GOLD)
	print("full map: ? %s" % _unknown_sel)
	return true


## A short tap on a questline's dot (F 2026-11-08, 2026-11-17): its name and line, ROUTE (its start
## becomes the pin) and DETAILS (the QUESTS screen on it).
func _tap_story(at: Vector2) -> bool:
	var best := -1
	var best_d := 18.0 * pt
	var stories := _stories()
	var story_at: PackedVector2Array = stories["at"]
	for i in story_at.size():
		var d := to_screen(story_at[i]).distance_to(at)
		if d < best_d and (stories["extra"][i] as Dictionary).has("blurb"):
			best = i
			best_d = d
	if best < 0:
		return false
	_cancel_hold()
	_unselect()
	var e: Dictionary = stories["extra"][best]
	_story_sel = str(e.get("id", ""))
	_sel_at = story_at[best]
	var name := str(e.get("name", ""))
	var blurb := story_line(name, str(e.get("blurb", "")))
	blurb = blurb.substr(name.length() + 3) if blurb.begins_with(name + " · ") else blurb
	var rw: Array = QuestBook.words("b_guide")
	_offer.text = Lang.pick(str(rw[0]), str(rw[1]))
	var row := _story_row()
	_offer.visible = not _story_route(row).is_empty()
	_details.visible = not row.is_empty()
	_did_pin = true
	var colour: Color = stories["colour"][best] if best < (stories["colour"] as PackedColorArray).size() else UiKit.ALERT
	_show_sheet(QuestBook.words("sheet_story"), [name, name], _where(_sel_at), [blurb, blurb], colour)
	print("full map: dot %s" % _story_sel)
	return true


func _story_row() -> Dictionary:
	if _story_sel == "":
		return {}
	var id := _story_sel if _story_sel.begins_with("job_") else QuestBook.twin(tabs, "story_" + _story_sel)
	for t: Dictionary in tabs:
		for it: Dictionary in t["items"]:
			if it["id"] == id:
				return it
	return {}


func _story_route(row: Dictionary) -> Dictionary:
	for b: Dictionary in row.get("buttons", []):
		if b["key"] == "map":
			return b["entry"]
	return {}


## The gold button under a tapped mark: TRACK on a "?" (the First step's place becomes the pin),
## ROUTE on a questline's dot (its start does).
func _offer_tapped() -> void:
	var e: Dictionary = {}
	if _unknown_sel != "":
		e = MapTrack.entry_of(_unknown_sel, _sel_at)
	elif _story_sel != "":
		e = _story_route(_story_row())
	if e.is_empty():
		return
	_unselect()
	_note.visible = false
	_pin(e)
	_fit()


## DETAILS under a tapped dot: the QUESTS screen on that questline.
func _details_tapped() -> void:
	var row := _story_row()
	_note.visible = false
	if not row.is_empty():
		open_screen(row["tab"], row["id"])


func _paint() -> void:
	var o := _overlay
	var view := Rect2(Vector2.ZERO, _view()).grow(20.0 * pt)
	hud._tri_begin()
	# Loop 3h slice 1: the districts not discovered yet, under a light fog.
	var fog := Color(0.12, 0.13, 0.2, FOG_A0)
	for i in range(0, _fog.size() - 2, 3):
		hud._tri(to_screen(_fog[i]), to_screen(_fog[i + 1]), to_screen(_fog[i + 2]), fog, fog, fog)
	var fog_step := Color(0.12, 0.13, 0.2, FOG_A_STEP)
	for tris in _fog_soft:
		for i in range(0, tris.size() - 2, 3):
			hud._tri(to_screen(tris[i]), to_screen(tris[i + 1]), to_screen(tris[i + 2]), fog_step, fog_step, fog_step)
	if search_area != Vector3.INF:
		hud.search_mark(to_screen(Vector2(search_area.x, search_area.y)), search_area.z * ppm)
	# The landmarks, printed small on the map (no pins since 2026-11-07): the most important first;
	# one that would touch one already drawn is left out (they come back as it zooms in).
	var r := ICON_R * pt
	var shown: Array[Vector2] = []
	var named: Array[Dictionary] = []
	var close_in := _view().y / ppm <= NAMES_M
	for ic in icons:
		if str(ic["shape"]) == "hospital" and not hospitals:
			continue
		if str(ic["shape"]) == "metro":
			continue  # F 2026-11-17: "what for the metro?": off the full map
		var tip := to_screen(ic["at"])
		if not view.grow(r * 2.0).has_point(tip):
			continue
		var c := tip
		var crowded := false
		for q in shown:
			if q.distance_to(c) < r * 1.7:
				crowded = true
				break
		if crowded:
			continue
		shown.append(c)
		# F (2026-11-07): printed on the map, quiet (no pins); fainter still while a quest runs.
		MapIcons.paint_quiet(hud, ic["shape"], ic["colour"], c, r, 0.5 if focus else 0.9)
		if close_in:
			named.append(ic)
	# The side quests' places to start one: squares in their job's colour.
	# F 2026-11-08: fewer pins, the street jobs show only zoomed in.
	var ctx := MapMarkers.context_of(focus, flying)
	var jobs := markers.shown(MapMarkers.Layer.JOB, MapMarkers.View.FULL_MAP, ctx)
	var job_at: PackedVector2Array = jobs["at"]
	var job_group: PackedStringArray = jobs["group"]
	# F 2026-12-10: the kebab stands (only the open ones, jobs.gd) show at every zoom, smaller when
	# zoomed out; the other street jobs only zoomed in.
	for i in job_at.size():
		if filter == "story":
			break  # the questlines' chip
		if not close_in and job_group[i] != "kebab":
			continue
		var at := to_screen(job_at[i])
		if view.has_point(at):
			hud.poi_mark(at, (10.0 if close_in else 5.0) * pt, (jobs["colour"] as PackedColorArray)[i], (jobs["shape"] as PackedInt32Array)[i])
	for q in found:
		var at := to_screen(q)
		if view.has_point(at):
			hud._tri_fan(at, 4.2 * pt, 0.0, TAU, hud.OUTLINE)
			hud._tri_fan(at, 3.0 * pt, 0.0, TAU, GOLD)
	# F 2026-11-08: the "?" marks of the places not found yet are gone from the map.
	if scene_mark != Vector2.INF:
		var at := to_screen(scene_mark)
		if view.has_point(at):
			hud._tri_fan(at, 4.4 * pt, 0.0, TAU, hud.OUTLINE)
			hud._tri_fan(at, 3.2 * pt, 0.0, TAU, hud.SCENE_AMBER)
	# The questlines' starts: the "!" badges, bigger than any street job's icon; F 2026-11-17: always
	# on the full map, faint while something runs (quest focus).
	var stories := _stories()
	var story_at: PackedVector2Array = stories["at"]
	var story_k := FOCUS_DIM if focus else 1.0
	for i in story_at.size():
		var at := to_screen(story_at[i])
		if view.has_point(at):
			var small := bool((stories["extra"][i] as Dictionary).get("small", false))
			var sc := Color(Access.tint((stories["colour"] as PackedColorArray)[i]), story_k)
			var pin_r := PIN_R * (STORY_PIN_SMALL if small else STORY_PIN_K) * pt
			_pin_disc(at, pin_r, sc, Color(Color.WHITE, story_k), "!")
			var id := str((stories["extra"][i] as Dictionary).get("id", ""))
			MapIcons.paint_mode(hud, QuestBook.mode(id), at + Vector2.ONE * pin_r * 0.78, pin_r * 0.62, story_k)
			if _story_sel != "" and str((stories["extra"][i] as Dictionary).get("id", "")) == _story_sel:
				hud._tri_ring(at, (PIN_R + 3.0) * pt, (PIN_R + 7.0) * pt, 0.0, TAU, GOLD)  # the chosen one
	var service := markers.shown(MapMarkers.Layer.SERVICE, MapMarkers.View.FULL_MAP, ctx)
	for i in (service["at"] as PackedVector2Array).size():
		var g := to_screen((service["at"] as PackedVector2Array)[i])
		if view.has_point(g):
			var sshape := (service["shape"] as PackedInt32Array)[i]
			if sshape in MapIcons.SERVICE_ICONS:
				hud.poi_mark(g, MapIcons.service_half(sshape, true) * pt, (service["colour"] as PackedColorArray)[i], sshape)
			else:
				hud._tri_diamond(g, 6.5 * pt, (service["colour"] as PackedColorArray)[i])
	# Loop 3h slice 3's diamond at the final's start is the main line's star now.
	var targets := markers.shown(MapMarkers.Layer.TARGET, MapMarkers.View.FULL_MAP, ctx)
	for i in (targets["at"] as PackedVector2Array).size():
		var main_run := MapMarkers.under_main((targets["at"] as PackedVector2Array)[i], _main_at())
		# F 2026-11-08: the quest taken, strongly: a dotted line from the car, the glowing pin; off
		# the screen it waits at the edge on the way to it (the registry's TARGET mark, TD-13).
		var tp := to_screen((targets["at"] as PackedVector2Array)[i])
		var tc := Access.tint((targets["colour"] as PackedColorArray)[i])  # colour-safe (access.gd)
		var inner_t := edge_rect()
		var road := _route_to(tp)
		if road.size() >= 2:
			# By road (target_route.gd, TD-13 step 4): the minimap's solid amber line, wider.
			hud.tri_stroke(road, FULL_ROUTE_EDGE * pt, hud.ROUTE_OUTLINE)
			hud.tri_stroke(road, FULL_ROUTE_W * pt, hud.ROUTE_AMBER)
		else:
			_dotted(to_screen(car), tp.clamp(inner_t.position, inner_t.end), tc)
		if not main_run:  # the main chapter's own target: the gold spot below stands for it
			hud.active_pin(tp.clamp(inner_t.position, inner_t.end), 2.0 if inner_t.has_point(tp) else 1.4, tc)
	# 2026-11-16: the "?" of a First step not done (map_track.gd): a gold disc, its "?" written below.
	var unknown := markers.shown(MapMarkers.Layer.UNKNOWN, MapMarkers.View.FULL_MAP, ctx)
	var unknown_at: PackedVector2Array = unknown["at"]
	for i in unknown_at.size():
		var at := to_screen(unknown_at[i])
		if view.has_point(at):
			hud._tri_fan(at, 9.0 * pt, 0.0, TAU, hud.OUTLINE)
			hud._tri_fan(at, 7.4 * pt, 0.0, TAU, (unknown["colour"] as PackedColorArray)[i])
	var tracked := _tracked()
	if not tracked.is_empty():
		# The tracked place: a gold ring round the pin (the one gold mark; the active pin and the road
		# line are the registry's TARGET mark, drawn above).
		var tp := to_screen(tracked["at"])
		if view.has_point(tp):
			# Hub v3 (mock 1-mapa): a dark disc, gold rim, gold ◆; its name under it.
			_pin_disc(tp, PIN_R * pt, UiKit.ON_GOLD, GOLD, "◆", GOLD)
	if quest_pick.get("at", Vector2.INF) != Vector2.INF and (tracked.is_empty() or tracked["at"] != quest_pick["at"]):
		hud.side_pin(to_screen(quest_pick["at"]), 1.9, Access.tint(quest_pick["colour"]))  # G12: the quest pin
	var main_at := _main_at()
	if main_at != Vector2.INF:
		# The main line's star; off the screen it waits at the edge, smaller, on the way to it.
		var mp := to_screen(main_at)
		var inner := edge_rect()
		# F 2026-12-21 ("the main mission always bold, a gold spot; the others smaller"): the minimap's
		# gold spot, MAIN_PIN_K times a pin (it was Hub v3's neon disc, the size of a questline's).
		if inner.has_point(mp):
			hud.main_star(mp, MAIN_PIN_K, focus)
		else:
			hud.main_star(mp.clamp(inner.position, inner.end), MAIN_PIN_K * 0.7, focus)
	# F 21 Dec (Nocny spot): the quest's own racers here as on the minimap (hud.gd set_quest_dots),
	# above the route, under the car; off the screen they wait at the edge (hud.full_quest_mark).
	var pack: Dictionary = hud.quest_dots()
	var pack_at: PackedVector2Array = pack["at"]
	var pack_col: PackedColorArray = pack["colour"]
	var pack_in := Rect2(Vector2.ZERO, _view()).grow(-18.0 * pt)
	for i in pack_at.size():
		var pm: Dictionary = hud.full_quest_mark(to_screen(pack_at[i]), pack_in, pt)
		var pr: float = pm["radius"]
		hud._tri_fan(pm["at"], pr + 1.8 * pt, 0.0, TAU, Color.WHITE)
		hud._tri_fan(pm["at"], pr, 0.0, TAU, Access.tint(pack_col[i] if i < pack_col.size() else Color.WHITE))
	var c := to_screen(car)
	hud.player_mark(c, Vector2(-sin(car_yaw), -cos(car_yaw)), 2.3)  # F 2026-11-28: big, with a halo
	if Gamepad.in_use():
		# The gamepad follow-ups: the cross A teleports to (in the batch: +0 draw calls).
		var m := _view() * 0.5
		for arm: Vector2 in [Vector2(1, 0), Vector2(0, 1)]:
			var a := arm * 10.0 * pt
			var w := Vector2(arm.y, arm.x)
			for pair: Array in [[2.4, hud.OUTLINE], [1.0, Color(1, 1, 1, 0.95)]]:
				var t: Vector2 = w * float(pair[0]) * pt
				var col: Color = pair[1]
				hud._tri_quad(m - a - t, m + a - t, m + a + t, m - a + t, [col, col, col, col])
	# The hold: a ring filling round the finger, a pin in it.
	if _hold_index >= 0 and _hold_t > 0.08:
		var k := clampf(_hold_t / HOLD_S, 0.0, 1.0)
		var h := _hold_at
		var r0 := 26.0 * pt
		var r1 := 31.0 * pt
		var n := 40
		for i in n:
			var u := Vector2.from_angle(-PI * 0.5 + TAU * i / n)
			var v := Vector2.from_angle(-PI * 0.5 + TAU * (i + 1) / n)
			var col := GOLD if float(i) / n < k else Color(0.1, 0.09, 0.14, 0.55)
			hud._tri_quad(h + u * r0, h + u * r1, h + v * r1, h + v * r0, [col, col, col, col])
		hud._tri_fan(h, 4.0 * pt, 0.0, TAU, hud.OUTLINE)
		hud._tri_fan(h, 2.6 * pt, 0.0, TAU, GOLD)
	hud._tri_flush(o)
	var font := ThemeDB.fallback_font
	var qs := _px(T_SUB + 3.0)
	for i in unknown_at.size():
		var at := to_screen(unknown_at[i])
		if view.has_point(at):
			var qw := font.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, qs).x
			o.draw_string(font, at + Vector2(-qw * 0.5, qs * 0.36), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, qs, UiKit.ON_GOLD)
	# Each discovered district's name and per cent at its label, in spaced capitals.
	var fs := _px(T_TITLE)
	var rim := _place_outline(Color(1.0, 0.98, 0.93, 0.95))
	# Far out the names step down a size; one that would run into a name already written is left
	# out (it comes back as it zooms in).
	if _view().y / ppm > NAMES_M:
		fs = _px(T_SUB + 1.0)
	var taken: Array[Rect2] = [Rect2(_hold_hint.position, Vector2(_chips_right() - _hold_hint.position.x, s_end_y() - _hold_hint.position.y)).grow(4.0 * pt)]  # no name under the chips
	if sheet_on():
		taken.append(Rect2(_note.position, _note.size).grow(4.0 * pt))  # nor half a name under the sheet
	if _play.shown():
		taken.append(_play.ground())
		taken.append_array(_play.face_rects(to_screen))
	for i in districts.size():
		var dd := districts[i]
		if not dd["found"]:
			continue
		var at := to_screen(dd["at"])
		if not view.has_point(at):
			continue
		var name := " ".join(str(dd["name_pl"]).to_upper().split(""))
		var nw := font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var box := Rect2(at + Vector2(-nw * 0.5, -fs * 1.1), Vector2(nw, fs * 2.3))
		var clash := false
		for q in taken:
			if q.intersects(box):
				clash = true
				break
		if clash:
			continue
		taken.append(box)
		var ink := _place_ink(MapArt.tint(i).darkened(0.62))
		for row: Array in [[name, -0.15, fs], ["%d%%" % dd["pct"], 1.0, _px(T_SUB)]]:
			var text: String = row[0]
			var size: int = row[2]
			var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
			var p := at + Vector2(-w * 0.5, fs * float(row[1]))
			o.draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, _px(5), rim)
			o.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, ink)
	# The pins' names, close in.
	var ns := _px(T_SUB)
	# The questlines' names under their badges (any zoom: there are few; a clash leaves one out).
	for i in story_at.size():
		var text := str((stories["extra"][i] as Dictionary).get("name", ""))
		if text == "":
			continue
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, ns).x
		var p := to_screen(story_at[i]) + Vector2(-w * 0.5, (PIN_R + 1.0) * pt + ns)
		var box := Rect2(p - Vector2(0.0, ns), Vector2(w, ns * 1.3)).grow(2.0 * pt)
		if not view.has_point(p):
			continue
		var clash := false
		for q in taken:
			if q.intersects(box):
				clash = true
				break
		if clash:
			continue
		taken.append(box)
		var a := FOCUS_DIM if focus else 1.0
		# Hub v3: a pin's name is map ink with the map's halo (mock: dark on the day map, light at
		# night), its kind told by the pin, not by coloured words.
		o.draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, ns, _px(5), Color(_place_outline(), a))
		o.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, ns, Color(_place_ink(), a))
	# The tracked place's and the main line's names (mock 1-mapa: "Warsztat u Mirka", "Główny wątek").
	var named_pins: Array = []
	if not tracked.is_empty():
		named_pins.append([tracked["at"], Lang.pick(str(tracked.get("pl", "")), str(tracked.get("en", "")))])
	if main_at != Vector2.INF:
		var mw: Array = QuestBook.words("legend_main")
		named_pins.append([main_at, Lang.pick(str(mw[0]), str(mw[1]))])
	for np: Array in named_pins:
		var text := str(np[1])
		if text == "":
			continue
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, ns).x
		var p := to_screen(np[0]) + Vector2(-w * 0.5, (PIN_R + 1.0) * pt + ns)
		var box := Rect2(p - Vector2(0.0, ns), Vector2(w, ns * 1.3)).grow(2.0 * pt)
		if not view.has_point(p):
			continue
		var clash := false
		for q in taken:
			if q.intersects(box):
				clash = true
				break
		if clash:
			continue
		taken.append(box)
		o.draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, ns, _px(5), _place_outline())
		o.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, ns, _place_ink())
	# The service marks' names (THE TAPCZAN's mug, any zoom): coloured text like the badges' names.
	var svc := markers.shown(MapMarkers.Layer.SERVICE, MapMarkers.View.FULL_MAP, ctx)
	for i in (svc["at"] as PackedVector2Array).size():
		var text := str((svc["extra"][i] as Dictionary).get("name", ""))
		if text == "":
			continue
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, ns).x
		var p := to_screen((svc["at"] as PackedVector2Array)[i]) + Vector2(-w * 0.5, (4.0 + MapIcons.service_half((svc["shape"] as PackedInt32Array)[i], true)) * pt + ns)
		var box := Rect2(p - Vector2(0.0, ns), Vector2(w, ns * 1.3)).grow(2.0 * pt)
		if not view.has_point(p):
			continue
		taken.append(box)
		var col := Access.tint((svc["colour"] as PackedColorArray)[i])
		o.draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, ns, _px(5), UiKit.OUTLINE)
		o.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, ns, col.lightened(0.35))
	for ic in named:
		var text: String = ic["pl"]
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, ns).x
		var p := to_screen(ic["at"]) + Vector2(-w * 0.5, ICON_R * pt * 0.85 + ns)
		var box := Rect2(p - Vector2(0.0, ns), Vector2(w, ns * 1.3)).grow(2.0 * pt)
		var clash := false
		for q in taken:
			if q.intersects(box):
				clash = true
				break
		if clash:
			continue
		taken.append(box)
		o.draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, ns, _px(4), _place_outline())
		o.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, ns, _place_ink())
	_play.paint_faces(o, to_screen)  # the last, over every name


## F (2026-11-19): a small legend bottom left, so the marks read at a glance and the hold to jump is
## said once, quietly: the main quest's star, a questline's "!", a side job's square, and the hold.
## Rows: {"words": [pl, en], "kind": "main"|"story"|"job"|"hold"}. Drawn in the batch (no node).
## Hub v3's map pin (mock 1-mapa): a soft shadow, a `rim` ring, the `fill` disc, `r` px across
## its rim, and a glyph in `ink`: "!" a questline, "★" the main line, "◆" the tracked place.
func _pin_disc(at: Vector2, r: float, fill: Color, rim: Color, glyph: String, ink := Color.WHITE) -> void:
	hud._tri_fan(at + Vector2(0.0, 1.5 * pt), r + 1.5 * pt, 0.0, TAU, Color(UiKit.OUTLINE, 0.22 * fill.a))
	hud._tri_fan(at, r, 0.0, TAU, rim)
	hud._tri_fan(at, r - 3.0 * pt, 0.0, TAU, fill)
	var k := r / (PIN_R * pt)
	var c := Color(ink, ink.a * fill.a) if glyph != "◆" else ink  # the ◆ keeps its gold
	match glyph:
		"!":
			var w := 3.2 * pt * k
			hud._tri_rect(Rect2(at + Vector2(-w * 0.5, -8.0 * pt * k), Vector2(w, 9.5 * pt * k)), c)
			hud._tri_rect(Rect2(at + Vector2(-w * 0.5, 3.6 * pt * k), Vector2(w, w)), c)
		"★":
			hud._tri_star(at, 9.0 * pt * k, c)
		"◆":
			hud._tri_diamond(at, 7.5 * pt * k, c)


## The safe area's foot (px).
func s_end_y() -> float:
	return (safe if safe.has_area() else Rect2(Vector2.ZERO, _view())).end.y


## The map point (m) under a screen point (px).
func to_map(p: Vector2) -> Vector2:
	return centre + (p - _view() * 0.5) / ppm


## A spot the car may go to: inside the outline (map north's L).
func on_map(p: Vector2) -> bool:
	if outline.size() >= 3:
		return Geometry2D.is_point_in_polygon(p, outline)
	return bounds.has_point(p)



func _process(dt: float) -> void:
	if not visible:
		return
	_coach_frame(dt)
	if _note_t > 0.0:
		_note_t -= dt
		if _note_t <= 0.0:
			_note.visible = false
			_unselect()
			_fit()
	if _screen.visible:
		return  # the screen is over the map: no pan, no hold, no pulse under it
	_pad_frame(dt)
	if (_main_at() != Vector2.INF or markers.has(MapMarkers.ACTIVE_TARGET) or not quest_pick.is_empty()) and _hold_index < 0:
		_overlay.queue_redraw()  # the star's and the active pin's rings pulse (one batch, the game paused under it)
	if _hold_index < 0:
		return
	_hold_t += dt
	if _hold_t >= HOLD_S:
		_finish_hold()
	_overlay.queue_redraw()


## The coach marks (hints.gd `map_tick`) while the map is open: tap QUESTS, tap a questline's dot,
## hold a spot; each goes when the player does it. The game is paused under the map, so the words
## are a card of the map's own (`_coach`), not hud.gd's spotlight. Off for a run without hints (the
## bench, the demo, --no-hints) and under the QUESTS screen.
func _coach_frame(dt: float) -> void:
	if hints == null or not _built or hints.off:
		_coach.visible = false
		return
	var dots := (_stories()["at"] as PackedVector2Array).size() > 0
	var f := {"has_book": not tabs.is_empty(), "has_story": dots, "screen": _screen.visible,
			"did_quests": _did_quests, "did_hold": _did_hold, "did_pin": _did_pin}
	var before := hints.coach
	var id := hints.map_tick(dt, f)
	if id != before:
		_did_quests = false  # a mark waits for the thing done after it came up
		_did_hold = false
		_did_pin = false
	_place_coach()
	if _coach.visible:
		_coach.modulate.a = 0.82 + 0.18 * sin(float(Time.get_ticks_msec()) * 0.006)


## Whether the standing hold hint has its place: on the MAPA tab, no place sheet open (mock 2).
func _hint_room() -> bool:
	return not _screen.visible and not sheet_on() and not (_note.visible and _play.shown())  # a line beside the posters takes its place


## The coach mark's card: over QUESTS for QUESTS, under the NEXT line for the dots, bottom centre for
## the hold.
func _place_coach() -> void:
	var id := hints.coach if hints != null else ""
	_coach.visible = id != "" and _built and not _screen.visible and not _picker.visible
	if not _coach.visible:
		if _hold_hint != null:
			_hold_hint.visible = _hint_room()
		return
	# Astra bug hunt 2026-12-07 C26: the label only needs new words when the coach changes.
	if id != _coach_words_id:
		_coach_words_id = id
		var lbl := (_coach.get_child(0) as VBoxContainer).get_child(0) as Label
		# The arrow on its own centred line over the words, so it points at the card's middle, which
		# sits under the tab's centre (review 15: trailing it after the words aimed it at KOLEKCJA).
		lbl.text = ("↑\n" if id == "map_quests" else "") + Hints.words_of(id)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_coach.size = _coach.get_combined_minimum_size()
	var s := safe if safe.has_area() else Rect2(Vector2.ZERO, _view())
	var m := 8.0 * pt
	var at := Vector2(s.position.x + (s.size.x - _coach.size.x) * 0.5, s.end.y - m - _coach.size.y)
	match id:
		"map_quests":
			# Under the ZADANIA tab, pointing up at it (v2: the tab bar is on top).
			var qr := _quests_btn.get_global_rect()
			at = Vector2(qr.get_center().x - _coach.size.x * 0.5, _tabs.position.y + _tabs.size.y + m)
		"map_pin":
			at.y = s.position.y + m + NEXT_H * pt + m
	# The hold coach stands over the chips and stands in for the standing hint (review 15: it sat
	# on the chip bar), so the two never stack.
	_hold_hint.visible = id != "map_hold" and _hint_room()
	if id == "map_hold":
		at.y = _chip_bar.position.y - m - _coach.size.y
	if _play.shown() and id != "map_quests":  # centred on what the posters leave of the map, folded too: it stays put
		at.x = s.position.x + maxf(0.0, (_play_left - s.position.x - _coach.size.x) * 0.5)
	if sheet_on() and id == "map_hold":
		# v3: the sheet owns the right side; the mark stands over the chips, centred left of it.
		at.x = s.position.x + maxf(0.0, (_note.position.x - m - s.position.x - _coach.size.x) * 0.5)
	elif _note.visible and id == "map_hold":
		at.y = _note.position.y - m - _coach.size.y - (56.0 * pt if _offer.visible else 0.0)
	at.x = clampf(at.x, s.position.x + m, maxf(s.position.x + m, s.end.x - m - _coach.size.x))
	at.y = clampf(at.y, s.position.y + m, maxf(s.position.y + m, s.end.y - m - _coach.size.y))
	_coach.position = at


## The gamepad follow-ups: the stick pans, RT / LT zoom about the centre (the cross); a move
## cancels A's hold, as a drag cancels a finger's.
func _pad_frame(dt: float) -> void:
	var s := Gamepad.stick()
	var z := Gamepad.climb()
	if s == Vector2.ZERO and absf(z) < 0.05:
		return
	if s != Vector2.ZERO:
		centre += s * PAD_PAN * pt * dt / ppm
	if absf(z) >= 0.05:
		ppm = clampf(ppm * exp(z * PAD_ZOOM * dt), _ppm_min(), _ppm_max())
	if _hold_index == PAD_HOLD:
		_cancel_hold()
	_place()


## The hold began at `at` (px): a refusal shows at once (no ring) when a teleport isn't allowed.
func _start_hold(index: int, at: Vector2) -> void:
	_hold_index = -1
	if not on_map(to_map(at)):
		return
	var why: Array = can_teleport.call() if can_teleport.is_valid() else []
	if not why.is_empty():
		_say(why)
		return
	_hold_index = index
	_hold_at = at
	_hold_t = 0.0


func _cancel_hold() -> void:
	if _hold_index >= 0:
		_hold_index = -1
		_overlay.queue_redraw()


func _finish_hold() -> void:
	# Astra bug hunt 2026-12-07 C24: a tap, drag, or refused hold does not complete the coach.
	_did_hold = true
	var p := to_map(_hold_at)
	_hold_index = -1
	last_teleport = p
	print("full map: teleport to %.0f, %.0f" % [p.x, p.y])
	teleport.emit(p)
	get_tree().call_group("map_focus_cuts", "focus_cut")
	close()


## A questline dot's card words: "name · blurb", the blurb's own lead-in dropped when it repeats
## the name (A56 phone check 14 Dec: "Sekretny rave · Sekretny rave: Mati zna drogę.").
static func story_line(name_: String, blurb: String) -> String:
	var b := blurb.strip_edges()
	for lead in ["", "a ", "an ", "the "]:
		var head: String = str(lead) + name_.to_lower()
		if name_ != "" and b.to_lower().begins_with(head):
			b = b.substr(head.length()).lstrip(" :·-–—,.")
			b = b.left(1).to_upper() + b.substr(1)
			break
	if name_ == "":
		return b
	return name_ if b == "" else name_ + " · " + b


## The note card above the hint: [pl, en], for 2.5 s.
func _say(lines: Array) -> void:
	_unselect()  # a message is never a place's sheet (its buttons and top block go)
	var box: VBoxContainer = _note.get_child(0)
	(box.get_child(0) as Label).text = Lang.pick(str(lines[0]), str(lines[1]) if lines.size() > 1 else "")
	(box.get_child(1) as Label).text = ""
	(box.get_child(1) as Label).visible = false
	_note.visible = true
	_note_t = 2.5
	_fit()


## The HUD's road route on screen. A fixed pin may have a current route ending at its nearest lane.
func _route_to(tp: Vector2) -> PackedVector2Array:
	var pts: PackedVector2Array = hud.minimap_route() if hud != null and hud.has_method("minimap_route") else PackedVector2Array()
	if pts.size() < 2:
		return PackedVector2Array()
	var fixed_pin: bool = markers.target_lane_fallback and hud.minimap_route_owner() == TargetRoute.OWNER \
			and tp == to_screen(markers.destination)
	if not fixed_pin and to_screen(pts[-1]).distance_to(tp) > 40.0 * pt:
		return PackedVector2Array()
	# Nav rethink 2026-12-13 (Codex finding): join the car only when the route starts at it; a
	# straight link across a block to a route on another road is not a way to drive.
	var out := PackedVector2Array([to_screen(car)]) if car.distance_to(pts[0]) <= ROUTE_JOIN_M else PackedVector2Array()
	for p in pts:
		out.append(to_screen(p))
	return out


## A dotted line from `a` to `b` (px) in `colour`, a dark-rimmed square every 9 pt (the
## active quest's way on the full map; into the overlay's batch).
func _dotted(a: Vector2, b: Vector2, colour: Color) -> void:
	var len := a.distance_to(b)
	var gap := 9.0 * pt
	if len < gap * 2.0:
		return
	var half := 1.8 * pt
	var u := gap
	while u < len - gap:
		var p := a.lerp(b, u / len)
		hud._tri_rect(Rect2(p - Vector2.ONE * (half + 0.9 * pt), Vector2.ONE * (half + 0.9 * pt) * 2.0), hud.OUTLINE)
		hud._tri_rect(Rect2(p - Vector2.ONE * half, Vector2.ONE * half * 2.0), colour)
		u += gap



# --- gestures ------------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if _screen.visible:
		# The QUESTS screen is up: Esc, back and the pad's B go back to the map; its pad buttons and
		# its drags go to it; its buttons take their taps themselves.
		if (event is InputEventKey and (event as InputEventKey).pressed and (event as InputEventKey).keycode == KEY_ESCAPE) \
				or Gamepad.closes(event):
			if not _screen.close_tile():
				close_screen()
			get_viewport().set_input_as_handled()
		elif event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed \
				and _screen.pad((event as InputEventJoypadButton).button_index):
			_fit()  # K17-3: the shoulder may have changed the tab; the header follows it
			get_viewport().set_input_as_handled()
		elif event is InputEventScreenTouch or event is InputEventScreenDrag:
			_screen.touch(event)
		return
	if (event is InputEventKey and (event as InputEventKey).pressed and (event as InputEventKey).keycode == KEY_ESCAPE) \
			or Gamepad.closes(event):  # the gamepad loop: B, Start or Back
		close()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.is_pressed():
		match (event as InputEventKey).keycode:
			KEY_EQUAL, KEY_PLUS, KEY_KP_ADD:
				_zoom_centre(1.15)
				get_viewport().set_input_as_handled()
			KEY_MINUS, KEY_KP_SUBTRACT:
				_zoom_centre(1.0 / 1.15)
				get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed \
			and _play.open_up() and _play_pad((event as InputEventJoypadButton).button_index):
		get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed \
			and _play.visible and _play.folded and not _play.offers.is_empty() \
			and (event as InputEventJoypadButton).button_index == JOY_BUTTON_DPAD_DOWN:
		_play.fold(false)
		get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed \
			and (event as InputEventJoypadButton).button_index in [JOY_BUTTON_Y, JOY_BUTTON_X]:
		if (event as InputEventJoypadButton).button_index == JOY_BUTTON_Y:
			open_screen()  # 2026-11-17: Y opens QUESTS
		else:
			_next_tapped()
		get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and (event as InputEventJoypadButton).button_index == JOY_BUTTON_A:
		# The gamepad follow-ups: A held is a finger held on the cross.
		if event.is_pressed() and _hold_index < 0:
			_start_hold(PAD_HOLD, _view() * 0.5)
		elif not event.is_pressed() and _hold_index == PAD_HOLD:
			_cancel_hold()
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			# Astra bug hunt 2026-12-07 C07: MY CAR owns its touch, including a long press.
			# The place card (a ticket) owns its whole box too (Astra UI review 13 Dec, 05: a hold on its
			# words jumped the car); a second finger anywhere, even on a button, ends a hold (06).
			if _over_ui(t.position):
				if not _touches.is_empty():
					_cancel_hold()
				return  # the button takes it
			_touches[t.index] = t.position
			if _touches.size() == 1:
				_tap_at = t.position
				_tap_ms = Time.get_ticks_msec()
				# A press on a questline's dot is a tap on it, never the start of a jump (05).
				if not _story_near(t.position) and _play.face_at(t.position, to_screen) < 0:  # a face stands beside its place
					_start_hold(t.index, t.position)
			else:
				_cancel_hold()  # a second finger: a pinch
		else:
			if not _touches.has(t.index):
				return  # a release of a press a button took (06: it cleared another finger's tap)
			if not t.canceled and _touches.size() == 1 and _tap_at != Vector2.INF and t.position.distance_to(_tap_at) <= HOLD_SLOP * pt \
					and Time.get_ticks_msec() - _tap_ms < 350:
				if not _tap_face(t.position) and not _tap_story(t.position) and not _tap_unknown(t.position) and _note.visible:
					close_card()  # a tap on the map away from the card closes it (iPhone 14 Dec)
			_tap_at = Vector2.INF
			_touches.erase(t.index)
			if t.index == _hold_index:
				_cancel_hold()  # let go too soon
		_pinch = _span()
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if not _touches.has(d.index):
			return
		if d.index == _hold_index:
			if d.position.distance_to(_hold_at) > HOLD_SLOP * pt:
				_cancel_hold()
				_touches[d.index] = d.position  # pan from the point where the hold ended
			return
		if _touches.size() == 1:
			centre -= (d.position - _touches[d.index]) / ppm
			_touches[d.index] = d.position
		else:
			var before := _mid()
			_touches[d.index] = d.position
			var span := _span()
			if _pinch > 0.0 and span > 0.0:
				zoom_at(span / _pinch, _mid())
			centre -= (_mid() - before) / ppm
			_pinch = span
		_place()
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		var b := event as InputEventMouseButton
		if _over_ui(b.position):
			return  # a wheel over a card, chip or the time picker is that control's (review 29)
		if b.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_at(1.15, b.position)
		elif b.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_at(1.0 / 1.15, b.position)


## A pad's button while PLAY NOW is up (X is START then, not NEXT); true when it was the panel's.
func _play_pad(button: int) -> bool:
	match button:
		JOY_BUTTON_X:
			_play_start(_play.chosen_offer())
		JOY_BUTTON_DPAD_LEFT:
			_play.choose(_play.pick - 1)
		JOY_BUTTON_DPAD_RIGHT:
			_play.choose(_play.pick + 1)
		JOY_BUTTON_DPAD_UP:  # as its arrow points
			_play.fold(true)
		_:
			return false
	return true


## Whether `at` (px) is on one of the map's own controls, which take that touch, click or wheel.
func _over_ui(at: Vector2) -> bool:
	if _play.owns(at):
		return true
	for b: Control in [_close, _zoom_in, _zoom_out, _clock_btn, _picker, _tabs, _look_btn, _season_btn, _hold_hint, _chip_bar, _car_btn, _next, _offer, _details, _note, _note_close]:
		if b.visible and b.get_global_rect().has_point(at):
			return true
	return false


func _zoom_centre(ratio: float) -> void:
	zoom_at(ratio, _view() * 0.5)


## Zooms by `ratio` keeping the map point under `at` (px) where it is.
func zoom_at(ratio: float, at: Vector2) -> void:
	var p := centre + (at - _view() * 0.5) / ppm
	ppm = clampf(ppm * ratio, _ppm_min(), _ppm_max())
	centre = p - (at - _view() * 0.5) / ppm
	_place()


func _span() -> float:
	if _touches.size() != 2:
		return 0.0
	var v: Array = _touches.values()
	return (v[0] as Vector2).distance_to(v[1])


func _mid() -> Vector2:
	var m := Vector2.ZERO
	for p: Vector2 in _touches.values():
		m += p
	return m / maxf(_touches.size(), 1.0)


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		_cancel_hold()
		_touches.clear()
		_pinch = 0.0
		_tap_at = Vector2.INF
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and visible:
		# Astra bug hunt 2026-12-07 C21: match Escape and pad Back on the QUESTS screen.
		if _screen.visible:
			if not _screen.close_tile():
				close_screen()
		else:
			close()
