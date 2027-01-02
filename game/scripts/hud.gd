extends CanvasLayer
## On-screen controls and panels at full resolution, above the pixel-art view.
##
## Loop 2e: the whole HUD is sized in points (screen_points.gd: 3 px a point on the iPhones the
## game targets; on a computer the window stands in for a phone), every control at least 44 pt,
## every text on one type scale (T_*: body 13 pt and up, labels 11 pt), everything inside the
## safe area (the Dynamic Island or notch, the rounded corners, the home indicator). The first
## screen is thin: the gear (settings) top left with the speed beside it, one context button
## in the middle of the top row (a rescue call that came in), RADIO and HELI / AUTO top right;
## the minimap and the wallet under the gear; the pedals bottom right; no credit line (the credits page in Settings)
## centre. Time of day, rain, VHS, the picture style and the camera moved into Settings
## (settings_panel.gd); zoom is a pinch, and with the fixed camera a two-finger twist turns the
## view. The panels that come and go (the status, the call or job card, FLASH LIGHTS, the race
## banner, toasts, the performance overlay, the note and landmark cards, the radio ticker) are
## placed by `_layout` in that order of priority, each giving way along its column so none
## covers another or a fixed control; the speech bubbles (bubbles.gd) keep clear of all of them
## (`panel_rects`). `game/tools/check_hud.gd` checks the sizes, the safe area and the overlaps.
##
## Before: a floating stick on the left (point-to-steer), BRAKE on the right (climb and sink
## pads in the helicopter), the rescue card and status (shared with races and the side jobs),
## an arrow to the target, the race challenge and countdown banner, rival dots, side-job places
## and the target on the minimap, the wallet (złoty and respect), the note card (an easter
## egg), the landmark card (v0.8), the now-playing ticker, the performance overlay (v0.9, a
## three-finger tap or P). Loop 2a: the gear and the settings panel; the controls follow the
## scheme: Point and Fixed keep the stick and BRAKE, Classic has a left / right steering strip
## and GAS with BRAKE beside it (a thumb can slide between them).

## Loop 2b: time spent in this script's per-frame work since the bench last read it (µs).
var spent_usec := 0

## The hint words (tips.json "hints"), for SKIP TIPS.
const HintWords := preload("res://scripts/hints.gd")
const UiKit := preload("res://scripts/ui_kit.gd")  # the one look (docs/design/ui-kit.md)
const Chatter := preload("res://scripts/chatter.gd")
const QuestBook := preload("res://scripts/quest_book.gd")  # the call ticket's invite words
const Access := preload("res://scripts/access.gd")
const Bubbles := preload("res://scripts/bubbles.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Lang := preload("res://scripts/lang.gd")  # one language at a time: every pl/en pair below shows one
const SettingsPanel := preload("res://scripts/settings_panel.gd")
const Settings := preload("res://scripts/settings.gd")
const PhoneHub := preload("res://scripts/phone_hub.gd")
const PauseMenu := preload("res://scripts/pause_menu.gd")  # screens v3: the pause screen
const Gamepad := preload("res://scripts/gamepad.gd")  # the pad's A on the context button (2026-11-03)
const FullMap := preload("res://scripts/full_map.gd")
const MapArt := preload("res://scripts/map_art.gd")
const MainLine := preload("res://scripts/main_line.gd")
const MapIcons := preload("res://scripts/map_icons.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const MacMode := preload("res://scripts/mac_mode.gd")  # Mac step 1: keys mode
const Messages := preload("res://scripts/messages.gd")  # the message director (docs/design/hud-messages.md)
const DriveControls := preload("res://scripts/drive_controls.gd")
const LessonSteps := preload("res://scripts/lesson_steps.gd")
const CLASSIC := DriveControls.CLASSIC

## Loop 2e: the HUD's type scale, in points. Body text is 13 pt or more, labels 11 pt.
const T_BANNER := UiKit.T_BANNER
const T_CLOCK := UiKit.T_CLOCK
const T_TITLE := UiKit.T_TITLE
const T_BODY := UiKit.T_BODY
const T_SUB := UiKit.T_SUB
const T_LABEL := UiKit.T_LABEL
## Loop 2e: the layout, in points. TOUCH is Apple's smallest comfortable tap; EDGE is kept from
## the safe area's sides; the top row starts ROW_Y down and is ROW_H tall.
const InviteCard := preload("res://scripts/invite_card.gd")
## A finger already on its way when an invite appears doesn't take it: nothing counts for this long, seconds.
const INVITE_GRACE := 0.6
const TOUCH := UiKit.TOUCH
const EDGE := UiKit.HUD_EDGE
const GAP := UiKit.GAP
const ROW_Y := GAP
const ROW_H := TOUCH
## Screens v3: the speed's number (pt, title font).
const SPEED_PT := UiKit.T_SPEED
## The minimap: its diameter on screen and the reach (metres, car to rim) its map mesh is built
## at; the shown reach zooms with speed (nav rethink 2026-12-13, Balanced look): MINI_REACH_SLOW
## below MINI_SLOW_KMH, out to MINI_REACH_FAST at MINI_FAST_KMH, eased over MINI_ZOOM_S.
const MINI_D := 96.0
const MINI_REACH := 240.0
const MINI_REACH_SLOW := 180.0
const MINI_REACH_FAST := 300.0
const MINI_SLOW_KMH := 35.0
const MINI_FAST_KMH := 110.0
const MINI_ZOOM_S := 1.2
## The route on the maps: one solid amber line on a dark outline (width pt; the full map's wider),
## the next junction's dot, and the other marks faded to MINI_DIM while a route is on.
const ROUTE_AMBER := UiKit.NAV_AMBER
const ROUTE_OUTLINE := UiKit.NAV_OUTLINE
const TURN_WHITE := UiKit.NAV_WHITE
const TURN_OFFSET := 32.0
const LENS_CUE_SCALE := 1.35
## From the driver's seat the road ends here (a share of the safe height); the gauges start below.
const CABIN_ROAD_END := 0.55
const TURN_HIDE_M := 10.0
## How solid the plate under the metres is (`_word_plate`): the road still shows a little.
const WORD_PLATE_A := 0.86
const TURN_FADE_IN := 0.15
const TURN_FADE_OUT := 0.20
## The entrance label's maximum text width and its gap above the pointer, in points.
const ENTRANCE_NAME_W := 140.0
const ENTRANCE_GAP := 3.0
const MINI_ROUTE_W := 3.0
const MINI_ROUTE_EDGE := 5.0
const MINI_DIM := 0.4
const MINI_ROUTE_JOIN_M := 30.0
## The rim (F 2026-12-13): at most this many story starts beyond the map, as dots, none closer
## than MINI_RIM_MERGE_DEG to another (two in one direction read as one).
const MINI_RIM_STORIES := 2
const MINI_RIM_MERGE_DEG := 14.0
## The minimap's paper outside the city's outline.
const OFF_MAP := Color("#c8b48e")
## How far past the bounds the off-map ground is drawn (m): the full map at its widest zoom,
## centred on the map's edge, shows about 5.4 km past it on a 19.5:9 screen.
const OFF_MAP_REACH := 6000.0
## The stick's (and Classic's steering strip's) reach: a full push is this far from where the
## thumb came down (loop 2a's 70 HUD units were 43 pt on the user's Pro Max, 38 on a 6.1").
const STICK_R := 42.0
## The slider loop (tester 2026-12-05, "like other games, the button on the line should grow when
## you press it and the slider should move left and right"): the strip's knob shows at rest
## (STRIP_KNOB_REST pt) and grows to STRIP_KNOB_HELD over STRIP_KNOB_GROW ms when the thumb comes
## down, in the accent; a bar STRIP_BAR pt thick runs from the centre to the knob (how much you
## steer), and the end you steer towards lights from STRIP_LIT of a full push. The hint's plate is
## STRIP_HINT_HALF (half size, pt); a thumb within STRIP_HINT_GRACE pt of it steers from its centre.
const STRIP_KNOB_REST := 8.0
const STRIP_KNOB_HELD := 14.0
const STRIP_KNOB_GROW := 80.0
const STRIP_BAR := 5.0
const STRIP_LIT := 0.08
const STRIP_HINT_HALF := Vector2(52.0, 12.0)
const STRIP_HINT_GRACE := 14.0
## The room (pt) after "km/h" to the speed pill's round end.
const SPEED_END := 9.0
## The pedals and the helicopter's pads: drawn radius and touch reach.
const BRAKE_R := 36.0
const BRAKE_REACH := 46.0
const GAS_R := 40.0
const GAS_REACH := 48.0
const CLASSIC_BRAKE_R := 31.0
const CLASSIC_BRAKE_REACH := 38.0
## F 2026-11-13 (the arrows layout, a Settings choice since the slider came back as the default on 2026-11-14; settings.gd `pads`): Classic's steering as two fixed,
## half-transparent arrow buttons bottom left and the pedals bottom right, like the phone racers F
## sent. Each arrow is ARROW_R pt (drawn) and takes a touch within ARROW_REACH; their centres are
## ARROW_STEP apart, so the two reaches meet without overlapping and a thumb can roll across.
const ARROW_R := 38.0
const ARROW_REACH := 48.0
const ARROW_STEP := 96.0
## The arrows layout's BRAKE, bigger than the strip layout's (the old one was easy to miss).
const ARROWS_BRAKE_R := 36.0
const ARROWS_BRAKE_REACH := 44.0
## The see-through plate of the arrows layout (the city shows through, as in the racers).
const GLASS := UiKit.GLASS
const GLASS_EDGE := UiKit.GLASS_EDGE
const PAD_R := 34.0
const PAD_REACH := 40.0
## G13 (the upgrade shop): the nitro's disc (52 pt across), shown once the nitro is bought; its ring
## is the kit, one segment a bottle. N1 (F 2026-11-22: "you have to take your thumb off the gas"):
## in Classic it stands right above GAS, NITRO_CLEAR pt clear of it, so the gas thumb slides up onto
## it (the slide fires a bottle and keeps the gas on) or taps it; in Point and Fixed (no GAS) it
## stays left of BRAKE as before. (F 2026-11-10: the touch horn that stood here is gone; the horn is
## the B key and L3 on a pad.)
const NITRO_R := 26.0
const NITRO_REACH := 31.0
const NITRO_CLEAR := 14.0
## Loop 2e: the player's car sits about the middle of the screen (the view leads it a little);
## the passing panels (toasts, the ticker, notes, the overlay, the banner) keep out of a box
## this big round the middle. The cards and the status come first and may cover it.
const CAR_ZONE := Vector2(110.0, 84.0)
## Panel widths.
const CARD_W := 440.0
## How far (points) the drawn car may stray from the screen's centre before an optional side card has no room.
const CAR_DRIFT := 16.0
## F 2026-11-10: the phone view of an incoming call (show_call): its width, the caller's face,
## the round answer and decline buttons, and the face on a quest card's head.
const CALL_W := 300.0
const CALL_W_SHORT := 240.0  # mock 4's 300 pt on a phone under 400 pt tall leaves the car no room
## A call whose words find no room that wide (the invite and the night line under the caller's,
## F 2026-11-24: it rang unseen) grows wider in these steps, as far as the column beside the car.
const CALL_STEPS := [260.0, 300.0, 320.0, 340.0]
const CALL_FACE := 56.0
const CALL_FACE_SHORT := 40.0  # the caller's face on a phone under 400 pt tall
## The ringtone (tools/make_ui_sounds.py `ring`), again every RING_EVERY s while it rings.
const PLAYER_RING_S := 6.0
const RING_EVERY := 2.6
const CARD_FACE := 40.0
## How long a tapped landmark's words stay up.
const INFO_S := 8.0
## Loop 2e: the passing panels that, when the screen is full, wait for room (their time on
## screen counts only once they are up) instead of covering something; the performance overlay
## (a developer's tool) steps aside the same way when even its two-line form finds no room.
const WAITS := ["ticker", "note", "info", "toast", "perf"]
## Large text: how far a panel's text steps down at a time when it finds no room at the
## player's text size (Access.LARGE_TEXT), never below the normal size.
const FIT_STEP := 0.05
## A two-finger twist this far (radians) turns a fixed camera 90°.
const TWIST := 0.7
const INK := UiKit.INK
const SUB := UiKit.SUB
const ACCENT := UiKit.GOLD
const OUTLINE := UiKit.OUTLINE
## Loop 2e: the one card recipe for every HUD surface (the settings panel's): near-black violet,
## at least 90 % opaque, so no surface takes its colour from the street behind it.
const CARD_BG := UiKit.CARD
const CARD_EDGE := UiKit.EDGE
## Card buttons: the English word the game passes in -> the Polish one shown over it.
const WORDS := {
	"ACCEPT": "PRZYJMIJ", "SKIP": "POMIŃ", "LATER": "PÓŹNIEJ", "NEXT CALL": "NASTĘPNE",
	"FREE ROAM": "SWOBODNIE", "TRY AGAIN": "JESZCZE RAZ", "GO!": "JEDZIEMY!", "NOT NOW": "NIE TERAZ",
	"REMATCH": "REWANŻ", "NIGHT": "NOC",
}
enum { DOWN = 1, UP = -1 }

## Loop 2e: a two-finger twist with the fixed camera (+1 clockwise on screen).
signal rotate_pressed(direction: int)
signal pinched(ratio: float)          # finger distance now / before
## The follow-camera loop: a second finger turns the stick's finger into a pinch while the stick is
## pushed less than this (a share of its radius: inside its dead zone).
const PINCH_STICK := 0.15
## The controls plan PR 2: how far (pt) two fingers must spread or close before the steering thumb
## becomes half of a pinch, and how far past the pedals' reach a finger still counts as a missed pedal.
const PINCH_SPREAD := 12.0
const PEDAL_MISS := 40.0
## Loop 3h slice 4: the ghost finger's gesture, once every this many seconds.
const FINGER_LOOP := 1.8
signal view_pressed
signal view_dismissed
signal vehicle_pressed
signal zoom_pressed(steps: int)       # G3 (2026-11-01): the − (+1, wider) and + (-1, closer) buttons
signal card_pressed(index: int)       # a button on the mission card
signal pill_pressed                   # the context button: a rescue call that came in
signal context_pressed(owner: String) # loop 2d-1: the context button, whoever showed it
signal abort_pressed                  # the ✕ on the mission status, tapped twice (`press_abort`)
signal challenge_pressed              # FLASH LIGHTS: challenge the rival in front
signal phone_pressed                  # TELEFON: main.gd opens the phone (phone_hub.gd)
signal radio_pressed                  # RADIO: next station or off
signal radio_skip_pressed             # RADIO held RADIO_HOLD s: the station's next track
signal tapped(at: Vector2)            # a short tap on the city, not on a control (v0.8: landmarks)
signal perf_gesture                   # three fingers down at once: the performance overlay
signal settings_pressed               # loop 2a: the gear
signal map_pressed                    # F's asks (2026-10-30): a tap on the minimap (the full-screen map)

var stick := Vector2.ZERO   # -1..1 in screen space, x right, y down
var brake := false
## Loop 2a: the GAS pedal (Classic), and the control scheme the pads are drawn for.
var gas := false
var scheme := 0
## Accessibility (2026-11-01): the pedals on the left, the stick on the right (set_left_handed).
var left_handed := false
## F 2026-11-13: Classic's steering as fixed arrows (true) or the sliding strip (false, the default
## since F 2026-11-14); settings.gd `pads`. GAZ / HAMULEC are the see-through pedals in both
## (`_pedals_look`). The arrows held now, and their fingers.
var arrows_layout := false
var steer_left := false
var steer_right := false
var _left_index := -1
var _right_index := -1
## The arrows layout's pedal plate (made on first draw).
var _glass_box: StyleBoxFlat
var settings_panel: Control
## F's asks (2026-10-30): the full-screen map (full_map.gd), made on its first open.
var full_map: Control
## The minimap's map in metres (its bounds), for the full map.
var _map_bounds := Rect2()
## Map north: the map's outline (map_builder.gd `map_outline`) and the parts of the bounds left
## outside (its `outside`), from setup_minimap: the edge line runs round the outline, and no
## street or park is drawn in an outside part (check_edge counts the minimap's triangles there).
var _map_outline := PackedVector2Array()
## centrum.json, kept (a reference) for the full map's own meshes (full_map.gd, map_art.gd).
var _map_data: Dictionary = {}
## map_builder.gd `landmark_info`, for the full map's icons (main.gd sets it).
var map_landmarks: Array = []
## The full map's art (map_art.gd `prepare`), made on a worker thread from setup_minimap; the
## task's id until the first open waits for it (-1: none pending).
var _map_art_task := -1
var _map_art: Dictionary = {}
var _map_outside: Array[Rect2] = []
## A finger down on the minimap: [index, where, when] (a tap there opens the full map).
var _map_tap: Array = []
## Helicopter height pads: +1 held climbs, -1 sinks.
var climb := 0.0
var flying := false
## A guided flight (tajny_klient.gd, first_flight.gd): the ▲ ▼ pads and the ✕ are away, and hints about flying keep quiet.
var guided := false
## Whether the opening has unlocked the phone.
var vehicle_shown := true
## Loop 2e: pixels per point (the HUD was sized in 720-line units before), the screen and its
## safe area in pixels.
var pt := 1.0
var _screen := Vector2.ZERO
var _safe := Rect2()

var _gear: Button
var _speed: Label
## Screens v3: "km/h" beside the number, and the pill under both.
var _speed_unit: Label
var _speed_plate: StyleBoxFlat
var _radar_flash := 0.0
var _speed_text := ""
var _vehicle_button: Button
## Older fixtures share one access flag. Governed saves resolve the two independently.
var flight_access := Callable()
var _vehicle_locked := false
const LOCKED_ALPHA := 0.45
## Asked for when shown: a value here would read the whole lines file while the scripts load.
static var LOCKED_HELI: Array:
	get: return preload("res://scripts/first_steps.gd").words("fm_heli_locked")
static var LOCKED_HELI_MAP: Array:
	get: return preload("res://scripts/first_steps.gd").words("fm_heli_locked_map")
var _phone_button: Button
## CO TERAZ?'s badge on the phone button: the calls missed (activities.gd inbox; 0 none).
var phone_badge := 0
var phone_hub: Control
## Screens v3 (mock 7): the pause screen the pause key opens (main.gd `_open_pause`).
var pause_menu: Control
var _paused_away: Array[Node] = []
## The screen standing alone over the HUD (`stand_alone`), or null.
var _alone: CanvasItem = null
## Screens that stand alone beneath the one on top (the garage under Settings), oldest first.
var _alone_under: Array[CanvasItem] = []
var _view_button: Button
var _view_plate: Panel
var _view_label: Label
var _view_close: Button
var _view_icons: Array[Texture2D] = []
var _view_allowed := false
var _view_time := 0.0
var _view_choice := -1
var _view_touch := -1
var _zoom_out_button: Button
var _zoom_in_button: Button
var _radio_button: Button
var _history_shade: ColorRect
var _history_panel: PanelContainer
var _history_hid_speech := false
## Beta radio (2026-11-02): DALEJ · NEXT under RADIO while the station has more than one song
## (the hold on RADIO and Shift+R stay); set_radio_skip shows it.
var _skip_button: Button
## Seconds RADIO is held before it skips to the station's next track (2026-10-30: the phone's
## skip; a tap still changes the station). Long enough that a slow tap isn't a skip.
const RADIO_HOLD := 0.5
## When RADIO went down (ticks in ms; -1: up), and whether this press has skipped already (its
## release is then not a station change).
var _radio_down_ms := -1
var _radio_skipped := false
## The context button in the middle of the top row (a rescue call that came in).
var _pill: Button
var _pill_t := 0.0
var _pad: Control
var _gas_index := -1
var _gas_more := {}
## True while the drag's shift button holds the gas down for the player.
var _auto_gas := false
var _climb_index := -1
## Mission card (calls and results), the status panel while a mission runs.
var _card: PanelContainer
var _card_title: Label
## Screens v3: the ticket's top (icon, kicker + headline, the sum), stamps, receipt lines and chips.
var _card_top: HBoxContainer
var _card_icon: TextureRect
var _card_headline: Label
var _card_big: Label
var _card_big_row: HBoxContainer
var _card_stars: Label
## Screens v3: the dim behind a receipt (mock 6-paragon), shown with the card.
var _card_scrim: ColorRect
var _card_ticket_w := false
var _card_ticket := {}
var _card_figure: VBoxContainer
var _card_sum: Label
var _card_stamps: HBoxContainer
var _card_lines: VBoxContainer
var _card_chips: HFlowContainer
var _card_body: Label
var _card_title_words := PackedStringArray()
var _card_body_words := PackedStringArray()
## Loop 2e: the English under the Polish title and text (smaller, the sub-text colour).
var _card_title_en: Label
var _card_body_en: Label
var _card_buttons: BoxContainer
## F 2026-11-10: the caller's face on a card's head (a quest offer; Portraits), and the phone view
## of an incoming call (show_call) inside the same panel: the card's own rows hide meanwhile.
var _welcome: Control
var _card_rows: VBoxContainer
## Racer AI step 6a: the row of a card's words and its picture, and the picture (`set_card_art`).
var _card_mid: HBoxContainer
## PT-98 (Autopilot 14 Dec, Bartek's EV tow at 1266x585): the card's words sit in a scroll box that
## is open (sizes to its words) until the card is taller than the room under the top bar; then the
## words scroll and the head and the buttons stay on screen (`_clamp_card_height`).
var _card_scroll: ScrollContainer
var _card_clamped := false
var _card_art: Control
## The card's title row (face, title, ✕), and the VBox of its words: a left picture (`set_card_art`
## with left) takes the title row in beside the words, so the card stays short (the choice card, which
## has to fit a 375 pt screen with its three stacked buttons).
var _card_head: HBoxContainer
var _card_heads: VBoxContainer  # its own place, over the headline and the sum
var _card_text: VBoxContainer
## ... the card's width without it (px), and the room between the words and the picture (points).
var _card_art_w := 0.0
const CARD_ART_GAP := 10.0
## A card whose picture stands left of the words (the choice card) is this wide, in points, at most:
## the room on a 667 pt phone between the minimap's column and the gas pedal.
const CARD_LEFT_W := 380.0
## The lead button of a card (`set_card_lead`): its height in plain buttons, and its words' colour on the gold.
const LEAD_TALL := 1.4
const LEAD_INK := UiKit.ON_GOLD
var _card_face: Control
var _card_face_tex: Texture2D
var _card_face_letter := ""
var _card_face_accent := ACCENT
var _card_style: StyleBoxFlat
var _call_style: StyleBoxFlat
var _call_mode := false
## A quest's invite on the card in place of the ringing one (invite_card.gd, `show_invite`): the same slot, clock and owner.
var _invite: InviteCard
var _invite_up := false
var _call_box: HBoxContainer
var _call_screen_box: PanelContainer
var _call_screen: StyleBoxFlat
var _call_clock: Label
## Screens v3: the call ticket's gold chip with the place the call invites to.
var _call_place_row: HBoxContainer
var _call_place: Label
## The game's clock ({"hour": float}, main.gd: time_of_day.gd `local_clock`) for the phone's own.
var local_clock: Callable:
	set(value):
		local_clock = value
		messages.local_clock = value
## How wide the phone stands now (points, `_set_call_width`).
var _call_w := CALL_W
## Its words in full (a phone with no room leaves the caller's own line out, `_fit_call`).
var _call_about_full := ""
var _call_who := ""
var _call_words := PackedStringArray()
var _call_face_id := ""
## The ringtone is sounding (sfx.gd UI "ring"), so it is stopped once when the call view goes.
var _ringing := false
var _call_origin := Messages.CallOrigin.AUTO
var _ring_wait := 0.0
var _call_face: Control
var _call_name: Label
var _call_status: Label
var _call_about: Label
var _call_buttons: HBoxContainer
var _call_t := 0.0
## The side jobs' cards sit at the bottom centre, clear of the speech bubbles over the stand
## or the door; the others at the top centre under the top row.
var _card_bottom := false
var _status: Panel
var _status_title: Label
var _status_clock: Label
var _status_distance: Label
var _status_tip: Label
var _status_track: Control
var _status_bar: Panel
var _status_facts := {}
var _status_direct_label := ""
var _status_direct_m := -1
var _status_hint := ""
var _house := RegEx.create_from_string(" [0-9][^ ]*$")
var _last_objective := ""
var _status_chase := false
## The status line's ✕ (`press_abort`): the first tap arms it for ABORT_CONFIRM_S, the second drops.
var _status_abort: Button
## "Tap ✕ again to quit", over the job's row while the ✕ is armed (it was a toast at the other end of the screen).
var _status_ask: Panel
var _status_ask_words: Label
## s left of an armed ✕; 0 when not armed.
var _abort_armed := 0.0
## How long an armed ✕ waits for its second tap (s). GDD §7: "✕ asks once".
const ABORT_CONFIRM_S := 3.0
## An armed ✕'s tint: the kit's quit red, so the second tap is plainly the drop.
const ABORT_ARMED_TINT := UiKit.ALERT
## Street races: the challenge button and a big banner (countdown, GO!).
var _challenge: Button
var _banner: Label
## Every show gets a serial, including repeated text. A delayed hide can check its ownership.
var banner_serial := 0
var _overlay: Control
## The speech bubbles, once `add_speech` has them (the edge arrow keeps off their rects).
var speech: Control
## The placed toast and its visible reading time.
var _toast_box: PanelContainer
var _toast: Label
var _toast_gloss: Label
var _toast_left := 0.0
var _kmh := 0
## Phase 0.2: the chatter budget (chatter.gd, bubbles.gd's); main.gd sets it. Null: no budget.
var chatter: RefCounted
## The performance overlay.
var _perf: PanelContainer
var _perf_label: Label
var _perf_text := ""
## Loop 2e: only the first two lines, when the layout found no room for all of them.
var _perf_compact := false
## Loop 2b: the bench's result card (built when first shown) and the text COPY puts on the
## clipboard.
var _bench_card: PanelContainer
var _bench_label: Label
var _bench_copy: Button
var _bench_text := ""
## Fingers on the screen now (the three-finger tap).
var _fingers := {}
## The now-playing ticker: a panel that slides in, holds, and slides out.
var _ticker: PanelContainer
## The next step's quiet line (`set_next_line`) and its widest (pt).
const NEXT_LINE_W := 250.0
var _next_plate: Panel
var _next_line: Label
var _ticker_label: Label
var _ticker_left := 0.0
var _ticker_hold := 4.5
var _ticker_priority := Messages.RADIO
var _ticker_item := {}
var _ticker_on_shown: Callable
var _ticker_sub: Label
## The wallet under the minimap; a payment shows as "+54 zł" in its place for a moment.
var _wallet: Control
var _wallet_zl := 0
var _wallet_respect := 0
var _wallet_gain := 0
var _wallet_flash := 0.0
const WALLET_FLASH := 2.2
## The quiet driving screen (UX critique step 5, F's go 2026-12-22): the wallet shows for this long after
## the money or the stars change (Pause always has them), and RADIO is one round button that opens into
## the station and NEXT for this long after a tap or a new station.
const WALLET_SHOW := 4.0
const RADIO_SHOW := 4.0
const QUIET_FADE := 0.3
var _wallet_left := WALLET_SHOW
var _radio_left := RADIO_SHOW
var _radio_art: TextureRect
## The − and + go from the driving screen once the player zooms with two fingers (main.gd `_on_pinch`);
## in the air they stay (F 2026-12-20).
var _zoom_known := false
var zoom_held := false
var _street_zoom := false
var _boar_visible := false
var _inside_view := false
var _street_speech := false
var _street_camera: Camera3D
var _street_vehicle: Callable
var _street_project: Callable
var _street_eyes: RefCounted
var _street_ray: PhysicsRayQueryParameters3D
const PINCH_KNOWN := 3
var _pinch_steps := 0
## Mirek's shop, "saving for": after the payment the money's place shows the goal for GOAL_TIME s, then
## the total again. `goal_text` is garage.gd's (unset or "": no goal).
const GOAL_TIME := 4.0
var goal_text: Callable
var _goal_words := ""
var _goal_left := 0.0
var _wallet_plate: StyleBoxFlat
var _cash: Label
var _respect: Label
var _brake_label: Label
var _gas_label: Label
var _note: PanelContainer
var _note_title: Label
var _note_body: Label
var _note_style: StyleBoxFlat
var _note_left := 0.0
var _note_item := {}
var _note_hold := Messages.NOTE_HOLD
## v0.8: the landmark info card (same look as the note card), and the touches that may turn
## out to be taps: index -> [start position, start time in ms].
var _info_card: PanelContainer
var _info_title: Label
var _info_pl: Label
var _info_en: Label
var _info_left := 0.0
var _info_item: Dictionary = Messages.NOTHING_READY
var _taps := {}
## The map marker registry (map_markers.gd, TD-13): the street jobs' places and the round-up's
## pins (JOB), the notebook's "?" marks (PLACE), the garage (SERVICE) and the final's start (MAIN,
## not drawn: the main line's star stands there). Their owners write it; the minimap and the full
## map read it.
var markers := MapMarkers.new()
## The questlines' starts are the registry's STORY layer (main.gd `_story_tick`), the main line's
## star its MapMarkers.MAIN_STAR (main.gd `_main_line_tick`).
const STORY_REACH := 1500.0
## Quest focus (main.gd `_story_tick`): something runs; the minimap and the full map hide the side
## places, the garage, the "?" marks and the starts, and the main star dims.
var quest_focus := false
## G11 (2026-11-01): a place's mark by kind, so the minimap and the full map are not rows of
## identical squares: a kebab stand a round badge with a white cone, the station a triangle, a
## depot a little house, a scooter a dot, anything else the square.
## The main line (main_line.gd, set by main.gd's `_main_line_tick`): its marker (a gold star in a
## pulsing ring, pinned to the minimap's rim at any distance; INF: this step has no place) and its
## goal line [Polish, English] for the full map. Side quests keep their colours (a ringed dot for
## the active one, squares for the places to start one).
var main_goal := PackedStringArray(["", ""])
## Mission target: its point on screen (the edge arrow, `set_target`). On the maps it is the
## marker registry's TARGET mark (MapMarkers.ACTIVE_TARGET, main.gd `_put_target`).
var _target_visible := false
var _target_at := Vector2.ZERO
var _target_label := ""
var _plate_box := StyleBoxFlat.new()
var _target_colour := Color.WHITE
## The road arrow (F 2026-12-03, target_route.gd `set_guide`): with Access.arrow on Route, the edge
## arrow points along the road route (the guide point's way on the screen, turned at most
## GUIDE_SLEW rad/s) instead of straight at the target; `_guide_quiet` (0..1) eases it smaller and
## dimmer while the car is on the route. Near a lane, the floating cue takes over from the edge.
var _guide_ok := false
var _guide_angle := 0.0
var _guide_quiet := 0.0
var _guide_road_m := -1.0
var _target_generation := 0
var _target_goal := Vector2.INF
var _guide_generation := 0
var _guide_goal := Vector2.INF
var _target_direct_label := ""
var _target_direct_m := -1
var _nav_metres := -1
var _nav_mode := -1
var _guide_on_road := false
var _car_screen := Vector2.INF
var _nav_roof := Vector2.INF
var _nav_inside := false
## Last visible cue, kept while its ink fades. The radio hold follows the manoeuvre independently.
var _turn_alpha := 0.0
var _cue_junction := Vector2.INF
var _hint_side := 0
var _hint_street := ""
var _hint_exit := 0
var _hint_turn_m := 0
var _turn_fallback := false
## The entrance's projected point and ink, supplied only while the route can show it.
var _entrance_screen := Vector2.INF
var _entrance_street := ""
var _entrance_alpha := 0.0
var _entrance_font_size := 0
var _entrance_name_room := 0.0
var _entrance_name := ""
var _entrance_name_width := 0.0
var _mini_dots := PackedVector2Array()
## A quest's own racers on the minimap (street_meet.gd's club), kept apart from the rivals' dots,
## which rivals.gd writes every frame.
var _quest_dots := PackedVector2Array()
## A focused moment (street_meet.gd's drag, F 2026-11-08: "too many dialogs one over another"):
## while true the radio's ticker, the info notes (a district discovered) and every toast wait.
var hush := false
var _quest_dot_colours := PackedColorArray()
var _mini_dot_colours := PackedColorArray()
## Loop 2d-1: whose the context button is ("call", "ride_start", "tape", "unstuck", ...).
var pill_owner := "call"
## Loop 2d-1: the card stands in the right-hand column beside the car (show_side_card).
var _card_side := false
## HUD messages PR 2: the card's own widths (card, body, English body, the narrow one, then the bodies' visibility when they were folded) while it stands narrowed
## beside a moving car (`_force_card`); empty otherwise.
var _card_wide: Array[float] = []
## This card may shrink to its title and buttons while the car moves (`brief_card`).
var _card_brief := false
## Whose card is up (tech-debt TD-16, `own_card`); null: nobody's, the press goes to every listener.
var _card_owner: Object = null
var _card_pad_index := -1
var _card_pad_modal := false
var _card_optional := false
## First hour step 6: the ✕ in the card's top right corner (`set_card_close`), and the button it
## presses (-1: the card has no ✕).
var _card_x: Button
var _card_x_room: Control
var _card_x_as := -1
var _side_call := false
## Loop 2d-1: the Łuber app's route on the minimap (map coordinates), drawn dotted.
var _mini_route := PackedVector2Array()
var _mini_route_ids := PackedInt32Array()
var _mini_route_colour := Color.WHITE
var _mini_route_owner := ""
var _mini_route_generation := -1
var _mini_route_goal := Vector3.INF
var _mini_route_source := ""
var _mini_route_replan := false
var _waiting_route := {}
var _mini_car := Vector2.ZERO
var _mini_yaw := 0.0
var _stick_index := -1
var _stick_origin := Vector2.ZERO
var _stick_point := Vector2.ZERO
## The slider loop: when the stick's thumb came down (ms), for the knob's growth.
var _stick_down_ms := 0
## The shortest travel (pt) from the strip's centre to the screen's edge (`_strip_to`).
const STRIP_EDGE := 12.0
## The steering thumb landed on the hinted strip: it is never taken into a pinch.
var _strip_anchor := false
## The controls plan PR 2: a second finger that may become a pinch with the steering thumb (-1 none),
## and the span between them when it came down.
var _pinch_wait := -1
var _pinch_wait_span := 0.0
## The controls plan PR 2: the car is backing up (main.gd via `set_speed`): the brake pedal says so.
var reversing := false
var _brake_index := -1
var _brake_more := {}
## G13: the nitro bought (the disc shows), the tank 0..1 (the ring), and the finger on it (-1: none).
var nitro_owned := false
var nitro_charge := 1.0
var nitro_held := false
var _nitro_press := false
var capture_nitro_taps := false
var _nitro_taps := 0
## N1: the kit's bottles (the ring's segments) and whether one burns now (the disc lights).
var nitro_bottles := 2
var nitro_burning := false
## N1: `--pedal=nitro` (shots of the flame): main.gd fires a full bottle whenever none burns.
var nitro_pulse := false
var _nitro_index := -1
## Touches that are neither the stick nor the pedals; two of them make a pinch (or a twist).
var _free_touches := {}
var _pinch_distance := 0.0
var _twist_angle := 0.0
var _twist := 0.0
var _marker := Vector2.ZERO
var _marker_visible := false
## Loop 2e: the plate under Classic's steering strip (and its hint).
var _strip_plate: StyleBoxFlat

## Loop 3g-1 (police, part one; docs/design/police.md sections 5.1 and 9): the police pill (a
## passing panel at the top centre: the chase and its end-of-shift countdown, the lizak's "pull
## over"), the koguty (roosters: the light-bar domes, three, beside the wallet; lit, searching
## or a warning's outline), the overlay under the panels (the blue-red edge breath, an edge
## rooster for an off-screen chaser, the lizak paddle over a speed trap's officer), the chasers
## and known traps on the minimap, and panels other scripts lay out here (the pull-over card).
const POLICE_BLUE := Color("#1f4fd8")
const SCENE_AMBER := UiKit.HEAT
const LENS_BLUE := Color("#3d7bff")
const LENS_RED := UiKit.ALERT
var _police_pill: PanelContainer
var _police_pl: Label
var _police_en: Label
## First-hour step 2 (2026-11-15): the pill's bar under its words, one draw call while it shows:
## mode 1 the chase (the share of the escape made, gold), 2 the search (the share left, grey-blue
## emptying), 3 being caught (the share of the stop made, red), 0 none.
var _police_gap: Control
var _gap_share := 0.0
var _gap_mode := 0
const GAP_GOLD := UiKit.GOLD
const GAP_SEARCH := Color("#9fb4d8")
## Where the police look for the car (police.gd `search_circle`): map x, z and the radius (m), INF: no
## search. On both maps a blue wash with a light edge, under every mark.
var _search_area := Vector3.INF
const SEARCH_STEPS := 48
const SEARCH_WASH := 0.26
## Hiding spots blinking on the minimap during a chase (police.gd `_hides_near`).
const HIDE_GREEN := UiKit.GO
var _hide_marks := PackedVector2Array()
var _koguty: Control
var _koguty_lit := 0
## 0 hidden, 1 a chase (lit), 2 searching (grey, blinking), 3 a warning (the first outline blinks).
var _koguty_mode := 0
var _koguty_t := 0.0
var _police_fx: Control
var _breath := 0.0
var _edge_roosters := PackedVector2Array()
var _lizak := Vector2.INF
var _police_marks := PackedVector2Array()
var _trap_marks := PackedVector2Array()
## Police on the minimap (F 2026-12-22, police.gd `_map_marks`): patrols as (x, z, yaw), the zones armed
## radars cover as (officer x, z, the traffic's direction x, z), the roadblocks as (x, z, the road's
## yaw, 1 for the V of two cars, 0 for one car), and the road's limit (km/h, 0: no sign) with whether
## the car is fast enough to be stopped.
var _patrol_marks := PackedVector3Array()
var _radar_marks := PackedVector4Array()
var _block_marks := PackedVector4Array()
var _road_limit := 0
var _road_over := false
## How far (m) a patrol shows, fading in over the last PATROL_FADE; the strip a radar
## measures (police.gd RADAR and its 14 m to each side: length, half width); the limit sign's radius and
## its number's size (pt).
const PATROL_SHOWN := 180.0
const PATROL_FADE := 30.0
const RADAR_STRIP := Vector2(40.0, 14.0)
const LIMIT_R := 13.0
const LIMIT_PT := 13.0
## A crash scene (crash_scenes.gd): Vector2.INF when there is none.
var _scene_mark := Vector2.INF
## Panels added by other scripts (`add_panel`): their spot, "top" or "bottom".
var _panel_spots := {}
## The pedals are away while a pull-over holds the car (its card takes the bottom of the screen).
var _pedals_hidden := false
# --- desktop: --no-touch ---------------------------------------------------------------------
## Desktop: --no-touch (trailer loop, 2026-10-29): the touch-only controls stay off the screen
## for good (the pedals and brake, the stick's knob and Classic's strip hint, the helicopter's
## climb and sink pads), and their room goes to the panels; the keys still drive. The top row,
## the minimap, the wallet, the cards and the bubbles stay. Set once by main.gd.
var touch_off := false
# --- end desktop: --no-touch -----------------------------------------------------------------
## A venue off the map has the screen (venues.gd; the drift stadium sets it, the PR review): the
## hidden HUD takes no touch (no minimap, map, nitro, steering, pinch or landmark tap under it).
## It lets go of what was held on the way in: `_input` is deaf while `away`, so a finger lifted in there left the gas
## down and the car drove off by itself outside.
var away := false:
	set(on):
		if on and not away:
			release_all()
		away = on
## Loop 3h slice 4 (docs/DEMO.md 6.2, 0:05): the ghost finger. first10.gd turns it on after 4 s
## without a touch or a key; it is drawn on the pad (no node of its own: +0 draw calls when off)
## and goes at the first steer or gas (`_drive_input`). `input_ms`: when the last driving input came
## (Time.get_ticks_msec; 0: none yet). A tap on a toast, a menu or Skip does not count (13 Dec).
var input_ms := 0
## Armed at the handoff to the driver (play_stats.gd's first drive input).
signal first_drive_input
## Build 21 first-minutes stats: what the first drive input was ("touch", "key", "pad"), set just
## before `first_drive_input`.
var input_kind := ""
## A locked HELI refused a press (chip, H key or pad): play_stats counts it as a `ui_tap`.
signal heli_refused
var await_drive_input := false
var _finger := false
var _finger_t := 0.0
## First hour step 6: the spotlight (`spotlight`): what it points at ("minimap", "heli", "climb",
## "brake", or "car" for words over the car with no ring), its words, how long it has been up and
## how long it stays. The pad draws the target outline and Labels render the ticket text.
var _spot := ""
var _spot_words := ""
## Onboarding phase 2 (13 Dec): the spotlight up now is a teaching cue (`coach`), id here ("" a plain
## hint or none); such a plate carries SKIP TIPS. `tips_off`: the player skipped them (save [intro]
## "tips_off", first10.gd keeps it); no cue, hint or ghost finger shows then.
var _coach_id := ""
var tips_off := false
## The first delivery's lesson can't be skipped (F 2026-12-26: "let everybody go through it"; first10.gd sets it): its cues
## carry no SKIP TIPS and a tap beside the control doesn't count as the step done.
var lesson_must := false
## Promo Mode is open (promo_mode.gd `set_on`): its buttons need the taps, so the first-drive lesson
## stands down (`lesson_allowed`; its `_lesson_input` swallowed every non-pedal tap).
var promo_up := false
## Pause → POWTÓRZ WSKAZÓWKI: hints.gd shows its hints again (it clears this once it has).
var tips_replay := false
signal tips_skipped
signal lesson_tapped(step: int)
## The STEER step's picture choice (UI critique 2026-12-21): the same key and value as the Settings row.
signal steer_picked(key: String, value: Variant)
const DRIVE_LESSON := "drive_lesson"
## The steering step's cue over the left steering zone, in points (F 2026-12-20: was 94 × 44).
const STEER_CUE := Vector2(200.0, 84.0)
## The lesson's arrow over the control to press: its length (pt) and one blink (ms), slow enough for sensitive eyes.
const LESSON_POINTER := 44.0
const LESSON_BLINK_MS := 800.0
const LESSON_SWIPE_MS := 1200.0  # one sweep of the ghost finger
## One picture of the STEER step's choice (pt): arrows or slider, each a full touch target.
const STEER_TILE := Vector2(104.0, 58.0)
const STEER_TILE_GAP := 8.0
var _lesson_index := -1
var _lesson_done := false
## The steering step's sides done so far (first10.gd `set_lesson_sides`): 1 left, 2 right.
var _lesson_sides := 0
## STEER at a turn on the first delivery: the side to steer (-1 left, 1 right). The ticket is then the
## control's cue alone: no pictures to pick, no "tap for next", and taps go to the game under it.
var _lesson_side := 0
var _lesson_fx: Control
## The STEER step's two pictures, on the ticket; `_lesson_choice_fits` is false where they have no room.
var _lesson_choice: Control
var _steer_tile_box := StyleBoxFlat.new()
var _steer_words_box := StyleBoxFlat.new()
var _lesson_plate := StyleBoxFlat.new()  # the pedal to press, lit
var _lesson_choice_fits := true
var _lesson_title: Label
var _lesson_next: Label
var _lesson_touches := {}
var _lesson_pass_click := false
var _lesson_failed_geometry: Array = []
var _lesson_size_failed := false
var _lesson_failed_blocks: Array[Rect2] = []
var _lesson_taken: Array[Rect2] = []
var _spot_t := 0.0
var _spot_life := 0.0
var _coach_ticket: Control
var _coach_kicker: Label
var _coach_words: Label
var _coach_skip: PanelContainer
var _coach_skip_button: Button
var _coach_box := Rect2()
var _coach_gap := GAP
var _coach_compact_font: FontVariation
const COACH_FADE_IN := 0.15
const COACH_FADE_OUT := 0.25
const COACH_COMPACT_GAP := 2.0
## Minimap: north-up data drawn once, then turned and moved so the camera's view is up.
## Loop 2b: every street, park and pond is built once into one 2D mesh, drawn with one call and
## cut to the circle by a small shader (it was 6,500 draw calls, the iPhone's 16 fps).
## The circle covers far fewer pixels than the city has vertices. Remap after clipping.
const MINI_CLIP := MapArt.NIGHT_PALETTE + """
uniform vec2 centre;
uniform float radius;
void fragment() {
	if (distance(FRAGCOORD.xy, centre) > radius) {
		discard;
	}
	COLOR = map_colour(COLOR);
}
"""
var _minimap: Control
var _mini_content: Node2D
var _mini_mesh: ArrayMesh
## The minimap draws only the ground round the car (2026-12-22): the whole city was 230,000
## triangles a frame, all but about 12,000 of them outside the little circle. The same finished
## triangles are indexed by cell, so long rivers, tunnel dashes and the edge keep their coverage
## and paint order. One cut lasts at least MINI_MARGIN m; the next is made on a worker from
## MINI_AHEAD m on (about 4 ms on a desktop core: a hitch on a phone's main thread), and only a
## jump makes it at once. Until the index is ready the whole city's mesh draws, as before.
## --exp=wholeminimap keeps that mesh, for a before/after.
const MINI_CELL := 160.0
const MINI_MARGIN := 120.0
const MINI_AHEAD := 60.0
var _mini_cells: Dictionary[Vector2i, PackedInt32Array] = {}
var _mini_vertices := PackedVector2Array()
## A triangle's colour is one byte, its place in the palette: a few colours paint all of the map.
var _mini_colours := PackedByteArray()
var _mini_palette := PackedColorArray()
## The middle of the cut drawn now (INF: the whole city's mesh).
var _mini_origin := Vector2.INF
## The worker's task (-1: none): first the index, then a cut round `_mini_next`.
var _mini_task := -1
var _mini_next := Vector2.INF
var _mini_cut: Array = []
var _mini_clip: ShaderMaterial
var _mini_overlay: Control
var _mini_radius := 48.0
## Minimap pixels per metre now (it zooms with speed) and at the mesh's MINI_REACH.
var _mini_scale := 0.2
var _mini_base_scale := 0.2
var _mini_reach := MINI_REACH_SLOW
## The next junction on the route (map xz; INF none), from target_route.gd.
var _mini_turn := Vector2.INF
var _car_dir := Vector2.UP
var _north := Vector2.UP
## The same settings instance as main.gd. _night is the minimap's material weight.
var map_settings: Settings
var _night := 0.0
## The lamps' night (main.gd), used while no map look is chosen.
var _clock_night := 0.0

## Loop 2e, the layout: the panels that come and go, in order of priority; which of them the
## game wants on screen; where each went; every rect on screen after the last layout (the fixed
## controls and the placed panels; the bubbles keep clear of them); how many found no room.
var _floating: Array[Control] = []
var _wants := {}
var _placed := {}
var _taken: Array[Rect2] = []
var _unplaced: Array[String] = []
## The card found no clear spot and stands over something (`_force_card`): a layout fault for the
## check, but never a card the player cannot see.
var _forced: Array[String] = []
## Large text (2026-11-02): the panels that had to step their text down to find room at the
## player's larger text size, and the scale each took (reset at every layout, so a panel grows
## back once there is room). See `_fit_text`.
var _fit_scale := {}
var _dirty := true
var _queued := false
## The ticker's spot is the bottom left (it slides in); elsewhere it fades in.
## Where floating panels may go, and the rows the layout hangs them from (pixels).
var _bounds := Rect2()
var _top_y := 0.0
var _col_y := 0.0
var _col_right := 0.0
var _bottom_y := 0.0


func _ready() -> void:
	_prepare_headless_viewport()
	messages.started.connect(_render_message)
	messages.ended.connect(_end_message)
	_screen = get_viewport().get_visible_rect().size
	var m := ScreenPoints.measure(_screen)
	pt = m["pt"]
	_safe = m["safe"]
	# The UI kit as the whole window's theme: a plain Button, Panel or slider wears the kit
	# (docs/design/ui-kit.md); scripts' own overrides still win.
	get_tree().root.theme = UiKit.theme(pt)

	_pad = Control.new()
	_pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pad.draw.connect(_draw_pad)
	add_child(_pad)
	_build_coach_ticket()
	# Loop 3g-1: the police overlay, under every panel.
	_police_fx = Control.new()
	_police_fx.name = "police_fx"
	_police_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_police_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_police_fx.draw.connect(_draw_police_fx)
	add_child(_police_fx)
	_strip_plate = StyleBoxFlat.new()
	_strip_plate.bg_color = UiKit.NIGHT_CARD
	_strip_plate.border_color = UiKit.LINE2
	_strip_plate.set_border_width_all(_px(1.0))
	_brake_label = UiKit.line(_pad, Rect2(0, 0, ARROWS_BRAKE_R * 2.0, UiKit.PEDAL_LABEL), pt, T_SUB, 500)
	_gas_label = UiKit.line(_pad, Rect2(0, 0, GAS_R * 1.44, UiKit.PEDAL_LABEL), pt, T_SUB, 500)

	# The top row: the gear (loop 2a), the speed, the context button, RADIO and HELI / AUTO.
	_gear = UiKit.icon_button("pause", pt)
	_gear.name = "gear"
	_gear.pressed.connect(func(): settings_pressed.emit())
	add_child(_gear)
	# Loop 2e: the speed on a plate in the card recipe (it was outlined text over the street).
	# Screens v3 (F 14 Dec): the number big in the title font, "km/h" small beside it, on a pill.
	_speed = _label(SPEED_PT, INK)
	_speed.name = "speed"
	_speed.add_theme_font_override("font", UiKit.title_font())
	_speed_plate = UiKit.box(UiKit.NIGHT_CARD, UiKit.LINE2, pt, UiKit.R_PILL, 1.0, 0.0)
	_speed_plate.content_margin_left = EDGE * pt
	_speed.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_speed.add_theme_stylebox_override("normal", _speed_plate)
	_speed.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_speed.custom_minimum_size.y = TOUCH * pt
	_scaled_labels.erase(_speed)  # the big number stays inside the 44 pt row at any text size
	add_child(_speed)
	_speed_unit = _label(T_LABEL + 1.0, UiKit.SECONDARY_INK)
	_speed_unit.name = "speed_unit"
	_speed_unit.add_theme_font_override("font", UiKit.font_for(600))
	_speed.add_child(_speed_unit)
	_pill = _chip(self, "WEZWANIE", "rescue call", ACCENT)
	# Loop 2d-1: the context button is shared; only a rescue call's press is pill_pressed.
	_pill.pressed.connect(_on_pill)
	_pill.visible = false
	_radio_button = Button.new()
	_radio_button.name = "radio"
	_radio_button.focus_mode = Control.FOCUS_NONE
	add_child(_radio_button)
	var radio_w := UiKit.RADIO_LARGE_W if Access.text_scale > 1.0 else UiKit.RADIO_W
	_radio_button.custom_minimum_size = Vector2(_px(radio_w) - _px(TOUCH), _px(TOUCH))
	UiKit.face(_radio_button, pt)
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var plate := _radio_button.get_theme_stylebox(state) as StyleBoxFlat
		plate.expand_margin_right = _px(TOUCH)
	_radio_art = TextureRect.new()
	_radio_art.name = "art"
	_radio_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_radio_art.texture = UiKit.mark("radio", _px(UiKit.ICON))
	_radio_art.position = Vector2.ONE * (TOUCH - UiKit.ICON) * 0.5 * pt
	_radio_art.visible = false
	_radio_button.add_child(_radio_art)
	_station = UiKit.line(_radio_button, Rect2(0, 0, radio_w - TOUCH, TOUCH), pt,
			UiKit.T_SUB * Access.text_scale, 600, INK, HORIZONTAL_ALIGNMENT_CENTER, UiKit.TRACKING)
	_station.uppercase = true
	_station.text = _station_label()
	messages.unseen_changed.connect(func() -> void: _phone_button.queue_redraw())
	_radio_button.button_down.connect(func():
		_radio_down_ms = Time.get_ticks_msec()
		_radio_skipped = false)
	_radio_button.button_up.connect(func(): _radio_down_ms = -1)
	_radio_button.pressed.connect(func():
		if not _radio_skipped:
			if radio_open():
				radio_pressed.emit()
			else:
				open_radio()  # the first tap shows the station and NEXT, the next one changes it
		_radio_skipped = false)
	# Beta radio (F, 2026-11-02): a retro player's "next" key joined to the RADIO chip, one
	# segmented plate: [KEBAB FM | ▶▶|]. Drawn (two triangles and a bar), no font glyph.
	_skip_button = UiKit.icon_button("skip", pt, UiKit.SMALL_ICON)
	_skip_button.name = "radio_next"
	UiKit.face(_skip_button, pt, UiKit.FACE_HI, Color.TRANSPARENT, TOUCH * 0.5 - UiKit.INSET, UiKit.INSET)
	_skip_button.pressed.connect(func(): radio_skip_pressed.emit())
	add_child(_skip_button)
	set_radio_skip(false)
	_vehicle_button = UiKit.icon_button("heli", pt)
	_vehicle_button.name = "heli"
	_vehicle_button.pressed.connect(_on_vehicle_pressed)
	_vehicle_button.draw.connect(_draw_vehicle)
	add_child(_vehicle_button)
	_phone_button = UiKit.icon_button("phone", pt)
	_phone_button.name = "phone"
	_phone_button.draw.connect(_draw_phone)
	_phone_button.pressed.connect(func(): phone_pressed.emit())
	add_child(_phone_button)
	phone_hub = PhoneHub.new()
	phone_hub.name = "PhoneHub"
	phone_hub.closed.connect(func() -> void:
		_map_tap.clear()
		_close_history())
	phone_hub.unread = func() -> int: return messages.unseen
	phone_hub.messages_pressed.connect(_open_history)
	phone_hub.over = func() -> bool:
		var was := _history_panel != null
		_close_history()
		return was
	phone_hub.pt = pt
	phone_hub.safe = _safe
	phone_hub.local_clock = func() -> Dictionary: return local_clock.call() if local_clock.is_valid() else {"hour": 12.0}
	add_child(phone_hub)
	pause_menu = PauseMenu.new()
	pause_menu.name = "PauseMenu"
	pause_menu.pt = pt
	pause_menu.safe = menu_rect()
	add_child(pause_menu)
	# The top-row camera cycles views. The separate zoom controls sit by the minimap.
	_view_button = UiKit.icon_button("camera", pt, 28.0)
	_view_button.name = "change_view"
	_view_button.hide()
	add_child(_view_button)
	_view_button.pressed.connect(view_pressed.emit)
	for icon: String in ["above", "behind", "seat"]:
		_view_icons.append(UiKit.mark(icon, _px(16)))
	_view_plate = Panel.new()
	_view_plate.name = "view_hint"
	_view_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view_plate.add_theme_stylebox_override("panel", UiKit.box(UiKit.NIGHT_CARD, UiKit.GOLD, pt, 9.0, 1.0, 0.0))
	_view_plate.hide()
	_view_plate.draw.connect(_draw_view_hint)
	add_child(_view_plate)
	_view_label = _label(UiKit.T_SUB, UiKit.GOLD)
	_view_label.name = "view_text"
	_view_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_view_plate.add_child(_view_label)
	_view_close = UiKit.icon_button("close", pt, UiKit.SMALL_ICON, 5.0)
	_view_close.name = "dismiss_view_hint"
	_view_close.accessibility_name = Lang.pick("Zamknij wskazówkę", "Dismiss hint")
	_view_plate.add_child(_view_close)
	_view_close.pressed.connect(func() -> void:
		if showing_view_hint():
			end_view_hint()
			view_dismissed.emit())
	_zoom_out_button = UiKit.icon_button("minus", pt)
	add_child(_zoom_out_button)
	_zoom_out_button.name = "zoom_out"
	_zoom_out_button.pressed.connect(func(): zoom_pressed.emit(1))
	_zoom_in_button = UiKit.icon_button("plus", pt)
	add_child(_zoom_in_button)
	_zoom_in_button.name = "zoom_in"
	_zoom_in_button.pressed.connect(func(): zoom_pressed.emit(-1))
	_pill_chip(_pill)

	radio_pressed.connect(radio_touched)
	radio_skip_pressed.connect(radio_touched)
	_build_ticker()
	_next_plate = Panel.new()
	_next_plate.name = "NextLine"
	_next_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_next_plate.add_theme_stylebox_override("panel", UiKit.box(UiKit.NIGHT_CARD, Color.TRANSPARENT, pt, UiKit.R_SMALL, 0.0, 0.0))  # a caption, no button
	add_child(_next_plate)
	_next_line = _label(UiKit.T_LABEL, UiKit.SECONDARY_INK)
	_next_line.clip_text = true
	_next_line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_next_plate.add_child(_next_line)
	_next_plate.hide()
	_build_mission_panels()
	_build_toast()
	_build_wallet()
	_build_perf()
	_build_police()
	_floating = [_status, _police_pill, _card, _challenge, _banner, _toast_box, _note, _info_card, _ticker, _perf]
	for c in _floating:
		_wants[c] = false
		c.visible = false
	settings_panel = SettingsPanel.new()
	settings_panel.pt = pt
	settings_panel.safe = _safe
	settings_panel.keys_in_use = func() -> bool: return keys_mode
	add_child(settings_panel)
	get_viewport().size_changed.connect(_on_resize)
	set_speed(0)
	_layout()


## Size the default headless window before laying out controls so the HUD, map and input share a viewport.
func _prepare_headless_viewport() -> void:
	var window := get_tree().root
	if DisplayServer.get_name() == "headless" and get_viewport() == window and window.size == Vector2i(64, 64):
		window.size = Vector2i(int(ProjectSettings.get_setting("display/window/size/viewport_width")),
				int(ProjectSettings.get_setting("display/window/size/viewport_height")))


func _on_resize() -> void:
	_screen = get_viewport().get_visible_rect().size
	_safe = ScreenPoints.measure(_screen)["safe"]
	settings_panel.safe = _safe
	pause_menu.safe = menu_rect()  # an open Pause rebuilds from this, not from the size it was opened at
	phone_hub.resize_safe(_safe)
	if _history_panel != null:
		_size_history()
	if full_map != null:
		full_map.safe = menu_rect()
	_mark()


# --- pieces ----------------------------------------------------------------------------------

## Every label made by `_label`, so `apply_text_scale` can resize them live (Settings → text size).
var _scaled_labels: Array[Label] = []


## Re-apply `Access.text_scale` to every HUD label at once (no restart). Dead labels are dropped.
func apply_text_scale() -> void:
	var alive: Array[Label] = []
	for l in _scaled_labels:  # a freed label cannot be passed typed, so test it before use
		if is_instance_valid(l):
			alive.append(l)
	_scaled_labels = alive
	for l in _scaled_labels:
		l.add_theme_font_size_override("font_size", _px(float(l.get_meta("base_pt")) * Access.text_scale))
	_fit_radio()
	_station.add_theme_font_size_override("font_size", _px(UiKit.T_SUB * Access.text_scale))
	_size_status()
	_refresh_nav_distance(true)
	if _welcome != null:
		compact_welcome()
	_mark()


## RADIO shows its station and NEXT (or is one round button).
func radio_open() -> bool:
	return _radio_left > 0.0


func open_radio() -> void:
	var was := radio_open()
	_radio_left = RADIO_SHOW
	if not was:
		_fit_radio()


func _fit_radio() -> void:
	var on := radio_open()
	var w := UiKit.RADIO_LARGE_W if Access.text_scale > 1.0 else UiKit.RADIO_W
	_radio_button.custom_minimum_size.x = _px(w) - _px(TOUCH) if on else _px(TOUCH)
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		(_radio_button.get_theme_stylebox(state) as StyleBoxFlat).expand_margin_right = _px(TOUCH) if on else 0
	_station.size.x = _px(w) - _px(TOUCH)
	_station.visible = on
	_radio_art.visible = not on
	_radio_art.modulate.a = UiKit.DISABLED_ART if _radio_name == "OFF" else 1.0
	_skip_button.visible = on
	_mark()


## Counts the wallet's and RADIO's time on screen down; a call only when one of them goes.
func _quiet_tick(dt: float) -> void:
	if _wallet_left > 0.0:
		_wallet_left -= dt
		_wallet.modulate.a = clampf(_wallet_left / QUIET_FADE, 0.0, 1.0)
		if _wallet_left <= 0.0:
			_mark()
	if _radio_left > 0.0 and _radio_down_ms < 0:
		_radio_left -= dt
		if _radio_left <= 0.0:
			_fit_radio()


## The save's own state on the driving screen: its money, and whether the player already pinches.
func open_wallet(wallet: Node) -> void:
	set_wallet(wallet.zl, wallet.respect)
	set_zoom_known(wallet.intro.has("pinched"))


## One zoom step made with two fingers (main.gd `_on_pinch`; two fingers that only brush the glass make
## none). At PINCH_KNOWN of them the player knows it, and the save keeps that.
func count_pinch(wallet: Node) -> void:
	_pinch_steps += 1
	if _pinch_steps == PINCH_KNOWN:
		if wallet != null:
			wallet.mark_intro("pinched")
		set_zoom_known(true)


## The player zooms with two fingers: the driving screen drops − and +.
func set_zoom_known(on: bool) -> void:
	if _zoom_known != on:
		_zoom_known = on
		_mark()


## A view that isn't the player's to zoom (the sightseeing bus): − and + go meanwhile, and main.gd takes no pinch.
func hold_zoom(on: bool) -> void:
	if zoom_held != on:
		zoom_held = on
		_mark()


## Only a driver who owns the picture can press this. Relayout on changes,
## including when a temporary owner returns the camera.
func allow_view(on: bool) -> void:
	if _view_allowed != on:
		_view_allowed = on
		_view_touch = -1
		if not on:
			end_view_hint()
			_view_button.hide()
		_mark()


func view_available() -> bool:
	return _view_allowed and _view_button.is_visible_in_tree() and not away and not flying and not modal_open()


func press_view() -> void:
	if view_available():
		_view_button.pressed.emit()


func showing_view_hint() -> bool:
	return _view_choice < 0 and _view_plate.is_visible_in_tree() and view_hint_ready()


func view_hint_ready() -> bool:
	return view_available() and not cards_up() and not _finger and _spot == "" and not _status.visible \
			and messages.context == Messages.FREE and not get_tree().paused


## A dismissible introduction and a short, noninteractive destination highlight.
func view_hint(words: String, choice := -1) -> void:
	_view_time = INF if choice < 0 else 0.95
	_view_close.visible = choice < 0
	_view_choice = choice
	_view_label.text = words
	_view_plate.modulate.a = 1.0
	_view_plate.show()
	_view_plate.queue_redraw()
	(_view_button.get_child(0) as TextureRect).modulate = UiKit.GOLD
	_layout()


## Keep the full dismiss target beside the measured text. The brief highlight has icons on the left instead.
func _size_view_hint() -> void:
	var intro := _view_choice < 0
	var left := _px(8.0 if intro else 56.0)
	_view_label.reset_size()
	var height := _view_label.size.y + 2 * _px(7.0)
	var right := left + _view_label.size.x
	if intro:
		_view_close.size = _view_close.custom_minimum_size
		height = maxf(height, _view_close.size.y)
		_view_close.position = Vector2(right + ceili(GAP * pt), floorf((height - _view_close.size.y) * 0.5))
		right = _view_close.get_rect().end.x
	_view_label.position = Vector2(left, floorf((height - _view_label.size.y) * 0.5))
	_view_plate.size = Vector2(right + _px(4.0 if intro else 8.0), height)


func _draw_view_hint() -> void:
	var x := _view_button.get_rect().get_center().x - _view_plate.position.x
	var tip := Vector2(x, _view_button.get_rect().end.y - _view_plate.position.y + 3.0 * pt)
	var joint := Vector2(x, -GAP * pt * 0.5)
	_view_plate.draw_line(joint, tip, UiKit.GOLD, 1.5 * pt, true)
	var elbow := Vector2(maxf(8.0 * pt, x), joint.y)
	if elbow != joint:
		_view_plate.draw_line(joint, elbow, UiKit.GOLD, 1.5 * pt, true)
	_view_plate.draw_line(elbow, Vector2(elbow.x, 0.0), UiKit.GOLD, 1.5 * pt, true)
	_view_plate.draw_circle(tip, 2.5 * pt, UiKit.GOLD)
	if _view_choice >= 0:
		for i in 3:
			var icon := _view_icons[i]
			var p := Vector2((4 + i * 16) * pt, (_view_plate.size.y - icon.get_height()) * 0.5)
			_view_plate.draw_texture(icon, p, UiKit.GOLD if i == _view_choice else UiKit.INK)


func end_view_hint() -> void:
	_view_time = 0.0
	_view_plate.hide()
	(_view_button.get_child(0) as TextureRect).modulate = UiKit.INK
	_mark()


func highlight_view(choice: int) -> void:
	var names := [["Z góry", "From above"], ["Za autem", "Behind"], ["Z kabiny", "Inside"]]
	view_hint(Lang.pick(names[choice][0], names[choice][1]), choice)


## Perspective lenses have a fixed zoom. Keep the sightseeing bus's hold independent.
func set_street_zoom(on: bool, boar := false, inside := false, street_speech := false) -> void:
	if _street_zoom != on or _boar_visible != boar or _inside_view != inside or _street_speech != street_speech:
		if _inside_view != inside:
			_inside_view = inside
			_ticker_label.set_meta("base_pt", UiKit.T_SUB if inside else LINE_TEXT)
			_scale_text(_ticker, Access.text_scale)
			_dress_line(_ticker)
		if _stick_index != -1:
			_pad.queue_redraw()
		_boar_visible = boar
		_street_zoom = on
		_street_speech = street_speech
		_mark()


## A font size in pixels for a size in points.
func _px(points: float) -> int:
	return maxi(1, roundi(points * pt))


## A label on the type scale; `outline` for text that sits on the city rather than a panel.
func _label(points: float, colour: Color, outline := false) -> Label:
	var l := Label.new()
	l.set_meta("base_pt", points)
	_scaled_labels.append(l)
	l.add_theme_font_size_override("font_size", _px(points * Access.text_scale))
	l.add_theme_color_override("font_color", colour)
	if outline:
		l.add_theme_color_override("font_outline_color", OUTLINE)
		l.add_theme_constant_override("outline_size", _px(2.5 if points >= T_SUB else 2.0))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## A dark card: near-black, a thin light border, rounded (the art bible's HUD card).
func _panel_box(radius := 10.0, margin := 12.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = CARD_BG
	s.set_corner_radius_all(roundi(radius * pt))
	s.set_content_margin_all(margin * pt)
	s.border_color = CARD_EDGE
	s.set_border_width_all(maxi(1, roundi(pt * 0.5)))
	return s


func _box(bg: Color, border: Color, width: float) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(roundi(UiKit.R_CARD * pt))
	s.border_color = border
	s.set_border_width_all(maxi(1, roundi(width * pt)))
	s.set_content_margin_all(4.0 * pt)
	return s


## Loop 2e: a button at least 44 pt tall with the Polish word over the English one (11 pt).
## `accent` draws its border in a colour (the context button).
func _chip(parent: Node, pl: String, en: String, accent := Color(0, 0, 0, 0)) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	var lit := accent.a > 0.0
	var normal := _box(CARD_BG, accent if lit else UiKit.EDGE_STRONG, 2.0 if lit else 1.0)
	var pressed := _box(UiKit.GOLD_TINT, ACCENT, 2.0)
	for s in ["normal", "hover", "disabled"]:
		b.add_theme_stylebox_override(s, normal)
	for s in ["pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(s, pressed)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var words := VBoxContainer.new()
	words.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 0)
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for t in [[T_BODY, accent if lit else INK], [T_LABEL, SUB]]:
		var l := _label(t[0], t[1])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.uppercase = true  # the kit's button words are capitals
		words.add_child(l)
	b.add_child(words)
	parent.add_child(b)
	_set_chip(b, pl, en)
	return b


## A chip made the card's PRIMARY button (docs/design/ui-kit.md): gold fill, dark words.
func _make_primary(b: Button) -> void:
	var boxes := UiKit.button_boxes(UiKit.Kind.PRIMARY, pt)
	for st in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(st, boxes[st])
	for l in b.get_child(0).get_children():
		(l as Label).add_theme_color_override("font_color", UiKit.ON_GOLD)
		(l as Label).add_theme_constant_override("outline_size", 0)


## New words on a chip; its width follows them (at least 64 pt).
func _set_chip(b: Button, pl: String, en: String, min_width := 64.0) -> void:
	pl = Lang.pick(pl, en)
	en = ""
	var words := b.get_child(0)
	var top := words.get_child(0) as Label
	var low := words.get_child(1) as Label
	top.text = pl
	low.text = en
	low.visible = en != ""
	var font := ThemeDB.fallback_font
	var w := maxf(font.get_string_size(pl.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, _px(T_BODY)).x,
			font.get_string_size(en.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, _px(T_LABEL)).x)
	b.custom_minimum_size = Vector2(maxf(w + 24.0 * pt, min_width * pt), (UiKit.BUTTON_H * LEAD_TALL if b.has_meta("lead") else TOUCH) * pt)
	b.size = b.custom_minimum_size
	# F 18 Dec ("AKE"): a card's button sits in a row that stretches it; shrinking it to its minimum
	# with the same minimum as before queues no re-sort, so the row must lay it out again itself.
	var row := b.get_parent() as Container
	if row != null:
		row.queue_sort()
	_mark()


## Screens v3: a top-row chip as a pill (round ends; a square chip like the zoom keys a disc).
func _pill_chip(b: Button) -> void:
	for st in ["normal", "hover", "disabled", "pressed", "hover_pressed"]:
		var box := b.get_theme_stylebox(st) as StyleBoxFlat
		if box == null:
			continue
		box = box.duplicate() as StyleBoxFlat
		box.set_corner_radius_all(roundi(UiKit.R_PILL * pt))
		box.anti_aliasing = true
		if st in ["normal", "hover", "disabled"]:
			box.border_color = UiKit.EDGE_STRONG
		b.add_theme_stylebox_override(st, box)


## A wrapped label `w` points wide (its height follows the text at that width at once).
func _wrap(l: Label, w: float) -> void:
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = w * pt
	l.size.x = w * pt


# --- the layout ------------------------------------------------------------------------------

## Something changed size or came or went: lay the HUD out again before the frame is drawn.
func _mark() -> void:
	_dirty = true
	if not _queued and is_inside_tree():
		_queued = true
		_relayout.call_deferred()


func _relayout() -> void:
	_queued = false
	if _dirty:
		_layout()


## Shows or hides a floating panel (the layout decides where, or that there's no room).
func _show(c: Control, on: bool) -> void:
	if bool(_wants.get(c, false)) != on:
		_wants[c] = on
		if not on:
			c.visible = false
		_mark()


## The fixed controls: the top row, the minimap and the wallet under the gear.
func _layout_fixed() -> void:
	var x0 := _safe.position.x + EDGE * pt
	var y := _safe.position.y + ROW_Y * pt
	_gear.position = Vector2(x0, y)
	_gear.size = _gear.custom_minimum_size
	_fit_speed()
	var sx := x0 + _px(TOUCH) + ceili(GAP * pt)
	_phone_button.size = _phone_button.custom_minimum_size
	_phone_button.position = Vector2(sx, y)
	if _phone_button.visible:
		sx += _px(TOUCH) + ceili(GAP * pt)
	_speed.position = Vector2(sx, y + (ROW_H * pt - _speed.size.y) * 0.5)
	_view_button.visible = _view_allowed and not flying and not race_view and _minimap != null
	_view_button.accessibility_name = Lang.pick("Zmień widok", "Change view")
	_view_button.size = _view_button.custom_minimum_size
	var gap := ceili(GAP * pt)
	_view_button.position = Vector2(_speed_rect().end.x + gap, y)
	var start := _view_button.get_rect().end.x + gap
	_pill.size = _pill.custom_minimum_size
	var sharing := _view_button.visible and _pill.visible and not _gas_on_pill()
	var right := _safe.end.x - EDGE * pt
	for b: Button in [_vehicle_button, _skip_button, _radio_button]:
		if not b.visible:
			continue
		# A long mission action on a narrow screen can use the station name's
		# space. Keep both the radio and skip targets, restoring the name when clear.
		if b == _radio_button and radio_open():
			var width := _px(UiKit.RADIO_LARGE_W if Access.text_scale > 1.0 else UiKit.RADIO_W) - _px(TOUCH)
			var compact := sharing and start + _pill.size.x + gap > right - width
			_station.visible = not compact
			_radio_art.visible = compact
			b.custom_minimum_size.x = _px(TOUCH) if compact else width
		b.size = b.custom_minimum_size
		b.position = Vector2(right - b.size.x, y)
		# NEXT sits flush against RADIO on one plate.
		right = b.position.x - (0 if b == _skip_button else gap)
	_pill.position = Vector2(_safe.get_center().x - _pill.size.x * 0.5, y)
	if sharing:
		_pill.position.x = clampf(_pill.position.x, start, maxf(start, right - _pill.size.x))
	if _gas_on_pill():
		# F 2026-11-10: in the drag the shift button stands where GAZ is (the gas is held for the
		# run, _frame), a big target for the thumb instead of a chip on the top row.
		_pill.size = Vector2(maxf(_pill.size.x, 88.0 * pt), maxf(_pill.size.y, 64.0 * pt))
		_pill.position = _gas_centre() - _pill.size * 0.5
	var below := y + _px(TOUCH) + ceili(GAP * pt)
	if _minimap != null:
		_minimap.position = Vector2(x0, below)
		_minimap.size = Vector2.ONE * MINI_D * pt
		if _mini_overlay != null:  # the loading bar: a relayout can land while setup_minimap waits for a frame
			_mini_overlay.size = _minimap.size
		# Zoom stays in a column beside the minimap.
		var zy := _minimap.position.y
		var zx := _minimap.position.x + _minimap.size.x + ceili(GAP * pt)
		# F 2026-12-20 playtest: they stay up in flight too (were hidden: a pinch was the only zoom).
		# Once the player pinches they leave the driving screen (`set_zoom_known`).
		for zb: Button in [_zoom_in_button, _zoom_out_button]:
			zb.visible = (flying or not _zoom_known) and not race_view and not zoom_held and not _street_zoom
			zb.size = zb.custom_minimum_size
			zb.position = Vector2(zx, zy)
			zy += zb.size.y + ceili(GAP * pt)
		below = _minimap.position.y + _minimap.size.y + ceili(GAP * pt)
	_wallet.visible = _wallet_left > 0.0 and not race_view
	_wallet.position = Vector2(x0, below)
	_wallet.size = Vector2(_wallet_width(), 30.0 * pt)
	_top_y = y + _px(TOUCH) + ceili(GAP * pt)
	_col_y = _wallet.position.y + _wallet.size.y + GAP * pt
	_col_right = _wallet.get_rect().end.x
	for fixed: Control in [_minimap, _zoom_in_button]:
		if fixed != null and fixed.visible:
			_col_right = maxf(_col_right, fixed.get_rect().end.x)
	_col_right += GAP * pt
	_koguty.position = Vector2(_wallet.position.x + (_wallet.size.x + 6.0 * pt if _wallet.visible else 0.0), _wallet.position.y)
	_koguty.size = Vector2(KOGUTY_W * pt, _wallet.size.y)
	if _view_time <= 0.0:
		_view_plate.hide()
	else:
		_size_view_hint()
		var x := _view_button.get_rect().get_center().x - _view_plate.size.x * 0.5
		_view_plate.position = Vector2(maxf(x, _col_right), _top_y)
		_view_plate.visible = _view_button.visible and _safe.encloses(_view_plate.get_rect())
		_view_plate.queue_redraw()
	# The credit line left the screen (the credits page in Settings has it): the bottom is the safe edge.
	_bottom_y = _safe.end.y - 9.0 * pt - 14.0 * pt
	_bounds = Rect2(_safe.position.x + 4.0 * pt, _top_y, _safe.size.x - 8.0 * pt, _safe.end.y - 4.0 * pt - _top_y)


## Lays the HUD out: the fixed controls, then each floating panel the game wants on screen, in
## order of priority, at its spot or given way along its column (down from the top row, up
## from the bottom) until it is clear of everything placed before it; a panel that finds no
## room anywhere waits off screen until there is (counted in `_unplaced`).
func _layout() -> void:
	_dirty = false
	if _perf_compact:
		_perf_compact = false
		_perf_label.text = _perf_lines()
	_layout_fixed()
	if not _card_wide.is_empty():
		_card_back_wide()  # a moving car's narrowed card (`_force_card`) tries its own width first
	if _card_clamped and (not _card_ticket_w or _call_mode):
		_card_unclamp()  # the whole words first: they scroll only if the card must be shorter
	for c: Control in _fit_scale:
		_scale_text(c, Access.text_scale)  # full size again: it shrinks below only if it must
	_fit_scale.clear()
	_taken.clear()
	_placed.clear()
	_unplaced.clear()
	_forced.clear()
	if _invite_up:
		_lay_invite(Access.text_scale, false)  # its full form first; it gives way only if it must
	elif _call_mode and (not is_equal_approx(_call_w, _call_base()) or _call_about.text != _call_about_full):
		_call_about.text = _call_about_full
		_set_call_width()  # the phone's own width first; it grows again only if it must
	for c: Control in [_gear, _pill, _radio_button, _skip_button, _vehicle_button, _phone_button, _zoom_out_button, _zoom_in_button, _view_button, _view_plate, _minimap, _wallet, _koguty]:
		if c != null and c.visible:
			_taken.append(Rect2(c.position, c.size))
	_taken.append(_speed_rect())
	_taken.append_array(_pedal_rects())
	_status.visible = bool(_wants.get(_status, false))
	if not is_equal_approx(_line_w, line_slot().size.x):
		for box: PanelContainer in _line_boxes():
			_dress_line(box)
	if _status.visible:
		_status.position = Vector2(_safe.end.x - EDGE * pt - _status.size.x, _top_y).round()
		_placed[_status] = _status.get_rect()
		_taken.append(_status.get_rect())
	if _finger:
		# PT-26 (2026-11-07): the ghost finger's two-line hint is room taken too, so a bubble
		# (the Marszałkowska roadworks sign by the start) keeps off the words that teach steering.
		_taken.append(finger_hint_rect())
	if not _lesson_failed_blocks.is_empty():
		_lesson_taken = _taken.duplicate()
	if _spot != "":
		_layout_coach()
		if _coach_box.has_area():
			_taken.append(_coach_box)
			_placed[_coach_ticket] = _coach_box
	var car_zone_added := false
	for c in _floating:
		if c == _status:
			continue  # The fixed strip's space is already reserved for the coach and floating cards.
		if not car_zone_added and not c in [_police_pill, _card, _challenge] and not _panel_spots.has(c):
			_taken.append(car_zone())
			if _inside_view:
				_taken.append(instrument_zone())
			if _boar_visible:
				_taken.append(boar_zone())
			car_zone_added = true
		if not bool(_wants.get(c, false)):
			c.visible = false
			continue
		if c == _card and _welcome != null:
			c.position = Vector2(_safe.get_center().x - c.size.x * 0.5, _top_y).round()
			c.visible = true
			_placed[c] = c.get_rect()
			_taken.append(c.get_rect())
			continue
		var s := _ticket_size() if c == _card and _card_ticket_w and not _call_mode else c.get_combined_minimum_size()
		var at := _place_line(c, s) if c in _line_boxes() else _place(c, s, _spots(c, s))
		if at < 0 and c == _perf and not _perf_compact:
			# No room for the whole overlay: its first two lines (fps and draw calls).
			_perf_compact = true
			_perf_label.text = _perf_lines()
			s = c.get_combined_minimum_size()
			at = _place(c, s, _spots(c, s))
		if at < 0 and c == _card and _call_mode:
			at = _fit_call()
		if at < 0 and not String(c.name) in WAITS:
			at = _fit_text(c)
		if at < 0 and c == _card and not _card_optional:
			at = _force_card()
			# A narrowed choice may fit elsewhere even after yielding the mission's corner.
			if _wants.get(_status, false) and not _status.visible:
				if not _card.get_rect().grow(GAP * pt).intersects(_status.get_rect()):
					_status.visible = true
					_placed[_status] = _status.get_rect()
					_taken.append(_status.get_rect())
				elif _status_facts.get("flight", false):
					var beside := Vector2(_col_right, _top_y)
					var right := Vector2(_safe.end.x - EDGE * pt - _status.size.x, _top_y)
					_status.visible = _place(_status, _status.size, [[right, DOWN], [beside, DOWN]]) >= 0
		c.visible = at >= 0
		if at < 0 and c == _toast_box and _toast_item.get("id") == "status_hint" and _card.visible:
			# A blocking choice takes priority. The hint may return only within its original lifetime.
			continue
		if at < 0 and not (c == _card and _card_optional):
			# The ticker and the note and landmark cards wait for room (their clocks stop: see
			# WAITS); anything else is a layout fault.
			_unplaced.append(c.name)
	_layout_next_line()
	if call_visible() and is_instance_valid(_card_owner) and _card_owner.has_method("ring_shown"):
		_card_owner.ring_shown()


## One place for every line of text (F 2026-12-22: "messages appear at random, wherever there is
## room"; plan docs/research/2026-12-22-driving-screen-messages.md): the bottom centre, behind the car,
## between the steering and the pedals. The radio, a find, a landmark, the job's feedback and a person
## (bubbles.gd `_panel_geometry`) all speak from here; messages.gd LINE lets only one of them in.
const LINE_W := 360.0
const LINE_MIN_W := 236.0
const LINE_ICON := 28.0
## How far (pt) the car may drift against a line behind it before the line is placed again.
const LINE_DRIFT := 3.0
## From the box's left edge to its words (the mark and its margins), and the margin on the right.
const LINE_LEFT := LINE_ICON + 18.0
const LINE_RIGHT := 12.0
const LINE_TEXT := UiKit.T_TITLE
## A control only narrows the line if it reaches this high above the bottom edge or lower.
const LINE_REACH := 90.0
## The slot's width the boxes were last dressed for.
var _line_w := -1.0


func _line_boxes() -> Array:
	return [_toast_box, _ticker, _note, _info_card]


## The slot: its x, its width and its bottom edge (y). As wide as the thumbs' controls leave round the
## middle, in every layout; the height is the words'.
func line_slot() -> Rect2:
	var cx := _safe.get_center().x
	var half := LINE_W * 0.5 * pt
	for r in _pedal_rects(false):
		if r.end.y < _bottom_y - LINE_REACH * pt:
			continue
		half = minf(half, (r.position.x - cx if r.get_center().x > cx else cx - r.end.x) - GAP * pt)
	half = maxf(half, LINE_MIN_W * 0.5 * pt)
	return Rect2(roundf(cx - half), _bottom_y, roundf(half * 2.0), 0.0)


## Both the painted portrait and the line boxes use their measured heights.
## A line that would touch the bumper goes lower, down to the safe edge. One too tall even for that covers a
## strip of the car's back: never the road, where the next car is.
func line_slot_rect(size_: Vector2) -> Rect2:
	var slot := line_slot()
	var box := Rect2(Vector2(slot.position.x, slot.position.y - size_.y), size_)
	var car := street_car_clear()
	if car.has_area() and box.intersects(car):
		box.position.y = _under_car(car, size_.y)
	return box


func _under_car(car: Rect2, height: float) -> float:
	return ceilf(minf(car.end.y, _safe.end.y - 4.0 * pt - height))


## Camera motion can move a visible line between the bumper and roof without
## rebuilding the other HUD rectangles on each idle frame. A warning that went to the top centre is not in the
## slot, so the car can't push it; and a drift under LINE_DRIFT is left alone, inside the room round the car.
func _rear_line_moved(box: Control, car: Rect2) -> bool:
	if not box.visible or not bool(box.get_meta("in_slot", false)):
		return false
	var usual := Rect2(Vector2(box.position.x, _bottom_y - box.size.y), box.size)
	var y := _under_car(car, box.size.y) if usual.intersects(car) else usual.position.y
	return absf(box.position.y - y) > LINE_DRIFT * pt


## The same box for every speaker: a round mark on the left says who talks, the words beside it.
func _dress_line(box: PanelContainer) -> void:
	_line_w = line_slot().size.x
	if not box.has_meta("line"):
		var st := UiKit.box(UiKit.CARD, UiKit.EDGE, pt, UiKit.R_CARD, 1.0, 8.0)
		st.content_margin_left = LINE_LEFT * pt
		st.content_margin_right = LINE_RIGHT * pt
		box.add_theme_stylebox_override("panel", st)
		box.set_meta("line", true)
		box.draw.connect(_draw_line_mark.bind(box))
	for l: Label in box.find_children("*", "Label", true, false):
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_wrap(l, _line_w / pt - LINE_LEFT - LINE_RIGHT)
	box.reset_size()


## A note for the radio, a map pin for the job (a stopwatch in a race), a star for a find or a landmark.
func _draw_line_mark(box: PanelContainer) -> void:
	var r := LINE_ICON * 0.5 * pt
	var c := Vector2(9.0 * pt + r, box.size.y * 0.5)
	var tint: Color = {_toast_box: UiKit.GOLD, _ticker: UiKit.NEON_PINK, _note: UiKit.NEON_CYAN, _info_card: UiKit.NEON_CYAN}[box]
	box.draw_circle(c, r, Color(tint, 0.2), true, -1.0, true)
	box.draw_arc(c, r - 0.75 * pt, 0.0, TAU, 40, tint, 1.5 * pt, true)
	if box == _ticker:  # a note
		for x: float in [-3.5, 4.5]:
			box.draw_circle(c + Vector2(x, 5.0) * pt, 2.7 * pt, tint, true, -1.0, true)
			box.draw_line(c + Vector2(x + 2.0, 5.0) * pt, c + Vector2(x + 2.0, -6.0) * pt, tint, 1.6 * pt, true)
		box.draw_line(c + Vector2(-1.5, -6.0) * pt, c + Vector2(6.5, -6.0) * pt, tint, 3.0 * pt, true)
	elif box == _toast_box and race_view:  # a race's words are about its time: a stopwatch
		var dial := c + Vector2(0.0, 1.5) * pt
		box.draw_arc(dial, 6.0 * pt, 0.0, TAU, 32, tint, 1.8 * pt, true)
		box.draw_line(dial, dial + Vector2(2.6, -2.6) * pt, tint, 1.6 * pt, true)
		box.draw_line(c + Vector2(0.0, -5.0) * pt, c + Vector2(0.0, -8.0) * pt, tint, 2.4 * pt, true)
	elif box == _toast_box:  # the job: a map pin
		var at := c + Vector2(0.0, -2.0) * pt
		box.draw_circle(at, 5.2 * pt, tint, true, -1.0, true)
		box.draw_colored_polygon(PackedVector2Array([at + Vector2(-4.6, 2.4) * pt, at + Vector2(4.6, 2.4) * pt, at + Vector2(0.0, 9.6) * pt]), tint)
		box.draw_circle(at, 1.9 * pt, UiKit.CARD, true, -1.0, true)
	else:  # a find: a star
		var star := PackedVector2Array()
		for i in 10:
			star.append(c + Vector2.UP.rotated(TAU * i / 10.0) * (8.0 if i % 2 == 0 else 3.6) * pt)
		box.draw_colored_polygon(star, tint)


## Large text (2026-11-02): a panel that must show (cards and banners) and found
## no room at the player's text size steps its own text down FIT_STEP at a time, as little as
## it takes, to the normal size at most; the rest of the HUD keeps the larger text. Returns the
## spot it took, or -1 (no room even at the normal size: a layout fault, as before).
func _fit_text(c: Control) -> int:
	var k := Access.text_scale
	while k > 1.0 + 0.001:
		k = maxf(1.0, k - FIT_STEP)
		_scale_text(c, k)
		_fit_scale[c] = k
		var s := _ticket_size() if c == _card and _card_ticket_w and not _call_mode else c.get_combined_minimum_size()
		var at := _place(c, s, _spots(c, s))
		if at >= 0:
			return at
	return -1


## The phone view wider, a step at a time, until its words fit the column; else its own width again,
## left of the car beside the minimap; else the same without the caller's own line (what the call is
## for stays: the night, the quest it invites to). Returns the spot it took, or -1.
func _fit_call() -> int:
	if _invite_up:
		for form: Array in [[1.0, false], [1.0, true]]:
			_lay_invite(form[0], form[1])
			var ns := _card.get_combined_minimum_size()
			var spot := _place(_card, ns, _spots(_card, ns))
			if spot >= 0:
				return spot
		return -1
	var at := _widen_call()
	if at < 0 and "\n" in _call_about_full:
		_call_about.text = _call_about_full.substr(_call_about_full.find("\n") + 1)
		at = _widen_call()
	return at


func _widen_call() -> int:
	_set_call_width()
	for w: float in CALL_STEPS:
		w = minf(w, side_card_width())
		if w <= _call_w:
			continue
		_set_call_width(w)
		var s := _card.get_combined_minimum_size()
		var at := _place(_card, s, _spots(_card, s))
		if at >= 0:
			return at
	_set_call_width()
	return _place(_card, _card.get_combined_minimum_size(), [[Vector2(_col_right, _top_y), DOWN]])


## F 2026-11-24 ("I hear the phone and see nothing"): a card waits for the player's answer, so it is
## never left off the screen. With no clear spot it takes the quest's status line's place (the line is
## back when the card goes), then any spot clear of the controls, the car's included, and at the very
## last its own spot over whatever is there. Always placed: returns 0.
func _force_card() -> int:
	if _kmh >= KEEP_CLEAR_KMH and (_card_brief or not _card_side) and not _call_mode and not _card_ticket_w:
		# HUD messages PR 2 (critique S2 "cards cover the car"): moving, a centred card with no clear
		# spot narrows to the side card's width and stands beside the car, as a ride's card does;
		# it is the full width again at the next layout (`_card_narrow`).
		_card_wide = [_card.custom_minimum_size.x, _card_body.custom_minimum_size.x, _card_body_en.custom_minimum_size.x]
		if not _card_side:
			_set_card_width(side_card_width())
		_card_wide.append(_card.custom_minimum_size.x)
		var ns := _card.get_combined_minimum_size()
		var side_spots := [[Vector2(_safe.end.x - EDGE * pt - ns.x, _top_y), DOWN], [Vector2(_col_right, _top_y), DOWN]]
		if _place(_card, ns, side_spots) >= 0:
			return 0
		if _placed.has(_status):
			# The quest's status line gives the card its place beside the car (it is back when the card goes).
			_taken.erase(_placed[_status])
			_placed.erase(_status)
			_status.visible = false
			if _place(_card, ns, side_spots) >= 0:
				return 0
		# Still no room (a small phone, large text): the compact invitation, its title and buttons;
		# the words come back when the car stops (critique: "compact while moving, full when stopped").
		_card_wide.append_array([float(_card_body.visible), float(_card_body_en.visible)])
		if _card_brief and is_instance_valid(_card_art):
			_card_art.visible = false
		_card_body.visible = false
		_card_body_en.visible = false
		_card.reset_size()
		ns = _card.get_combined_minimum_size()
		side_spots = [[Vector2(_safe.end.x - EDGE * pt - ns.x, _top_y), DOWN], [Vector2(_col_right, _top_y), DOWN]]
		if _place(_card, ns, side_spots) >= 0:
			return 0
		_card_back_wide()
	_forced.append(String(_card.name))
	var s := _ticket_size() if _card_ticket_w and not _call_mode else _clamp_card_height(_card.get_combined_minimum_size())
	if _placed.has(_status):
		_taken.erase(_placed[_status])
		_placed.erase(_status)
		_status.visible = false
		var at := _place(_card, s, _spots(_card, s))
		if at < 0 and _call_mode:
			at = _fit_call()
			s = _card.get_combined_minimum_size()
		if at >= 0:
			return at
	if _call_mode and not _invite_up:
		_set_call_width(minf(float(CALL_STEPS[-1]), side_card_width()))
		s = _card.get_combined_minimum_size()
	var cx := _safe.get_center().x - s.x * 0.5
	var cands := _spots(_card, s)
	cands.append_array([[Vector2(cx, _top_y), DOWN], [Vector2(_col_right, _top_y), DOWN],
			[Vector2(_safe.end.x - EDGE * pt - s.x, _bounds.end.y - s.y), UP]])
	var side := _card_side
	_card_side = false  # the car's spot may be covered now (standing still only: `_place`)
	var k := _place(_card, s, cands)
	_card_side = side
	if k >= 0:
		return 0
	var r := Rect2(cands[0][0], s)
	r.position.x = clampf(r.position.x, _bounds.position.x, maxf(_bounds.end.x - s.x, _bounds.position.x))
	r.position.y = clampf(r.position.y, _bounds.position.y, maxf(_bounds.end.y - s.y, _bounds.position.y))
	_card.position = r.position
	_card.size = s
	# Over nothing after all (the clear spots keep a gap; this one is closer, but clear): not forced.
	if not _taken.any(func(t: Rect2) -> bool: return t.intersects(r)):
		_forced.erase(String(_card.name))
	_taken.append(r)
	_placed[_card] = r
	return 0


## The receipt's final width can wrap more of its body after the payout row is added.
## Measure at that width and give the body the room left by the header and action rows.
func _ticket_size() -> Vector2:
	var width := _card.get_combined_minimum_size().x
	var margins := _card_style.get_minimum_size()
	_card_body.size.x = width - margins.x
	var body_height := _card_body.get_minimum_size().y if _card_body.visible else 0.0
	var fixed_height := margins.y
	var gap := _card_rows.get_theme_constant("separation")
	for row: Control in _card_rows.get_children():
		if row.visible and row != _card_scroll:
			fixed_height += row.get_combined_minimum_size().y + gap
	var room := maxf(_bounds.size.y - fixed_height, 1.0)
	if body_height > room:
		_card_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		_card_scroll.custom_minimum_size.y = room
		_card_clamped = true
	elif _card_clamped:
		_card_unclamp()
	return Vector2(width, fixed_height + minf(body_height, room))


## PT-98 / PT-89 (Autopilot 14 Dec): one rule for a card taller than the room under the top bar
## (a long call on a small phone, large text): its words scroll in their own box, so the card is no
## taller than the room and its head and buttons stay on screen. Returns the card's new size.
func _clamp_card_height(s: Vector2) -> Vector2:
	var room := _bounds.size.y
	if s.y <= room + 0.5:
		return s
	var mid := _card_mid.get_combined_minimum_size().y
	_card_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER  # a swipe scrolls, no thumb
	_card_scroll.custom_minimum_size.y = maxf(mid - (s.y - room), TOUCH * pt)
	_card_scroll.scroll_vertical = 0
	_card_clamped = true
	_card.reset_size()
	return _card.get_combined_minimum_size()


func _card_unclamp() -> void:
	_card_clamped = false
	_card_scroll.scroll_vertical = 0
	_card_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_card_scroll.custom_minimum_size.y = 0.0
	_card.reset_size()


## For tools/check_hud.gd: true while the card's words scroll because the card is taller than the screen.
func card_clamped() -> bool:
	return _card_clamped


## Every HUD label in `c` (or `c` itself) at `k` times its size on the type scale.
func _scale_text(c: Control, k: float) -> void:
	for l in _scaled_labels:
		if is_instance_valid(l) and (l == c or c.is_ancestor_of(l)):
			l.add_theme_font_size_override("font_size", _px(float(l.get_meta("base_pt")) * k))
			l.update_minimum_size()
	c.update_minimum_size()
	c.reset_size()


## For tools/check_hud.gd: the panels showing smaller text than the player's setting, and how much.
func fitted() -> Dictionary:
	if _dirty:
		_layout()
	var out := {}
	for c: Control in _fit_scale:
		out[String(c.name)] = _fit_scale[c]
	return out


## The spots a floating panel of size `s` may take, in order: [position, DOWN or UP].
func _spots(c: Control, s: Vector2) -> Array:
	var cx := _safe.get_center().x
	var col := _safe.position.x + EDGE * pt
	var top := Vector2(cx - s.x * 0.5, _top_y)
	var bottom := Vector2(cx - s.x * 0.5, _bottom_y - s.y)
	# Beside the minimap and the wallet, when the middle is taken.
	var beside := Vector2(_col_right, _top_y)
	var beside_low := Vector2(_col_right, _bottom_y - s.y)
	if c == _police_pill or _panel_spots.get(c, "") == "top":
		return [[top, DOWN], [beside, DOWN]]
	if _panel_spots.get(c, "") == "bottom":
		return [[bottom, UP], [beside_low, UP]]
	if c == _card and (_card_side or _call_mode):
		# A question stands under the job's row, whether a job is on or not: the clock and its ✕ stay.
		var right := _safe.end.x - EDGE * pt - s.x
		var under := [Vector2(right, _top_y + _status.size.y + GAP * pt), DOWN]
		if _wants.get(_status, false):
			return [under]
		# Too tall for that (a small phone, large text) and no job on: the row's own place.
		return [under, [Vector2(right, _top_y), DOWN]]
	if c == _card:
		# A wide card that would touch the left column (wallet, minimap and its zoom buttons) moves right
		# just past it and stays high, rather than sliding down under that column and off the screen.
		var high := Vector2(maxf(top.x, _col_right), top.y)
		if high.x + s.x > _safe.end.x - EDGE * pt:
			high = top
		return [[bottom, UP], [beside_low, UP]] if _card_bottom else [[high, DOWN], [beside, DOWN]]
	if c == _challenge:
		# Behind the car and inside it the bottom centre is the player's own car and the road before it: the
		# invitation stands where every other question does, on the right under the job's row.
		var low := [[bottom, UP], [beside_low, UP]]
		return [[Vector2(_safe.end.x - EDGE * pt - s.x, _top_y + _status.size.y + GAP * pt), DOWN]] + low if _street_speech else low
	if c == _banner:
		var mid := Vector2(cx - s.x * 0.5, _screen.y * 0.5 - s.y - 50.0 * pt)
		return [[mid, UP], [mid, DOWN]]
	if c == _perf:
		return [[top, DOWN], [beside, DOWN], [Vector2(col, _col_y), DOWN]]
	return []


## Inside, use the gap between speed and radio first. On narrow screens
## or with a context button, wrap below that row beside the minimap.
## The ticker keeps its normal lifetime and waits if a card owns this space.
func _place_cabin_radio() -> int:
	var gap := GAP * pt
	for below in [false, true]:
		var left := _speed_rect().end.x + gap
		var right := _radio_button.position.x - gap
		var y := _safe.position.y + ROW_Y * pt
		if _view_button.visible:
			left = _view_button.get_rect().end.x + gap
		if below:
			left = _minimap.get_rect().end.x + gap if _minimap != null else _safe.position.x + gap
			right = (_status.position.x if _status.visible else _safe.end.x) - gap
			y = _top_y
		var width := floorf(minf(right - left, 480.0 * pt))
		if width < LINE_MIN_W * pt:
			continue
		_wrap(_ticker_label, width / pt - LINE_LEFT - LINE_RIGHT)
		# Resolve wrapping at the new width now. The deferred container
		# layout still has the height of the previous, narrower caption.
		_ticker_label.get_line_count()
		_ticker_label.update_minimum_size()
		(_ticker_label.get_parent() as Control).update_minimum_size()
		_ticker.update_minimum_size()
		_ticker.reset_size()
		var size := _ticker.get_combined_minimum_size()
		var r := Rect2(Vector2(clampf(_safe.get_center().x - size.x * 0.5, left, maxf(left, right - size.x)), y), size)
		if r.end.y > _screen.y * 0.35 or not _safe.encloses(r):
			continue
		var clear := true
		for other in _taken:
			if r.grow(2.0 * pt).intersects(other):
				clear = false
				break
		if clear:
			_ticker.position = r.position
			_ticker.size = size
			_placed[_ticker] = r
			_taken.append(r)
			return 0
	return -1


## The message line stands in its slot or waits off screen; it never looks for another place. A panel that
## already stands there (a rival's button, a low card, a tall question on a small phone) makes it wait,
## and only a warning may then go where danger goes, the top centre. Returns 0 or -1.
func _place_line(c: Control, s: Vector2) -> int:
	if _inside_view and c == _ticker:
		return _place_cabin_radio()
	c.set_meta("in_slot", false)
	var slot := line_slot()
	var r := line_slot_rect(s)
	var k := Access.text_scale
	while k > 1.001 and r.intersects(car_zone()):
		# Large text: a long line steps its words down, as far as the normal size, before it covers the car.
		k = maxf(1.0, k - FIT_STEP)
		_scale_text(c, k)
		_fit_scale[c] = k
		s = Vector2(s.x, c.get_combined_minimum_size().y)
		r = line_slot_rect(s)
	for other: Control in _placed:
		if (_placed[other] as Rect2).intersects(r.grow(GAP * pt)):
			var warning: bool = c == _toast_box and int(_toast_item.get("priority", Messages.INFO)) == Messages.ALERT
			return _place(c, s, [[Vector2(slot.position.x, _top_y), DOWN]]) if warning else -1
	c.set_meta("in_slot", true)
	c.position = r.position
	c.size = s
	_placed[c] = r
	_taken.append(r)
	return 0


## Puts `c` (size `s`) at the first candidate spot [position, DOWN or UP] where, after giving
## way along that direction, it is inside the bounds and clear of every rect taken so far.
## Returns the candidate's index, or -1.
func _place(c: Control, s: Vector2, cands: Array) -> int:
	var g := GAP * pt
	# Loop 2d-1: the ride's side card stands beside the car, never over it (too wide for the room
	# there at large text, it fits its text: `_fit_text`).
	var taken := _taken.duplicate()
	var bounds := _bounds
	if speech != null and speech.has_method("dialogue_rect"):
		var talk: Rect2 = speech.dialogue_rect()
		if talk.has_area():
			taken.append(talk)  # a person's line stands in the dialogue panel: nothing is placed over it
	if c == _card and (_card_side or _kmh >= KEEP_CLEAR_KMH):
		# HUD messages PR 2 (critique S2 "cards cover the car"): a moving car's box stays clear of
		# any card, even a forced one; the card takes a spot over a panel instead (`_force_card`).
		taken.append(car_zone())
		if _card_optional:
			taken.append(_cue_car_zone())
	for k in cands.size():
		var r := Rect2(cands[k][0], s)
		var flow: int = cands[k][1]
		r.position.x = clampf(r.position.x, bounds.position.x, maxf(bounds.end.x - s.x, bounds.position.x))
		for i in 12:
			if not bounds.encloses(r):
				break
			var hit := Rect2()
			for t: Rect2 in taken:
				if r.grow(g).intersects(t):
					hit = t
					break
			if not hit.has_area():
				c.position = r.position
				c.size = s
				_taken.append(r)
				_placed[c] = r
				return k
			r.position.y = hit.end.y + g if flow == DOWN else hit.position.y - g - s.y
	return -1


## The room the speed's plate may take: as wide as it gets ("188 km/h · 188 m"), so nothing has
## to move as the number changes.
func _speed_rect() -> Rect2:
	if _view_button.visible or _inside_view:
		# Reserve three digits even at rest so the camera never moves as speed changes.
		var digits := _speed.get_theme_font("font").get_string_size("888", HORIZONTAL_ALIGNMENT_LEFT, -1, _px(SPEED_PT))
		var width := maxf(digits.x, UiKit.SPEED_NUMBER[1] * pt) + EDGE * pt + _speed_plate.content_margin_right
		return Rect2(_speed.position, Vector2(maxf(width, _speed.size.x), _speed.size.y))
	var font := ThemeDB.fallback_font
	var w := font.get_string_size("888 km/h · 888 m", HORIZONTAL_ALIGNMENT_LEFT, -1, _px(T_BODY)).x + 24.0 * pt
	return Rect2(_speed.position, Vector2(maxf(w, _speed.size.x), _speed.size.y))


## The pedals' (or the helicopter pads') plates with 4 pt round them, and where Classic's
## steering strip waits. (Their touch reach is a little wider; a card over its edge takes the
## touches it covers.)
## `thumb` false leaves out the held steering strip.
func _pedal_rects(thumb := true) -> Array[Rect2]:
	var out: Array[Rect2] = []
	if _pad_nitro_shown():
		var nc := _nitro_centre()
		var nr := (NITRO_R + 4.0) * pt
		out.append(Rect2(nc - Vector2(nr, nr), Vector2(nr * 2.0, nr * 2.0 + _px(T_LABEL) + 4.0 * pt)))
		return out  # the pad: only the nitro's tank stays on screen
	if touch_off or (_pedals_hidden and not flying):
		return out  # desktop: --no-touch keeps none
	var disc := func(c: Vector2, r: float) -> Rect2: return Rect2(c - Vector2.ONE * r, Vector2.ONE * r * 2.0)
	if flying and guided:
		return out
	if flying:
		out.append(disc.call(_climb_centre(1), (PAD_R + 4.0) * pt))
		out.append(disc.call(_climb_centre(-1), (PAD_R + 4.0) * pt))
		return out
	out.append(disc.call(_brake_centre(), (_brake_r() + 4.0) * pt))
	if nitro_owned:
		out.append(disc.call(_nitro_centre(), (NITRO_R + 4.0) * pt))  # G13: the nitro
	if _arrows_on():
		for side in [-1, 1]:
			out.append(disc.call(_arrow_centre(side), (ARROW_R + 4.0) * pt))
		if not _gas_on_pill():
			out.append(disc.call(_gas_centre(), (GAS_R + 4.0) * pt))
	elif scheme == CLASSIC and not _gas_on_pill():
		out.append(disc.call(_gas_centre(), (GAS_R + 4.0) * pt))
		var o := _strip_hint_centre()
		out.append(Rect2(o - Vector2(52, 12) * pt, Vector2(104, 24) * pt))
		if thumb and _stick_index != -1:
			# PT-35: keep the job pointer clear of the visible strip and arrows.
			out.append(_held_steering_rect().grow(4.0 * pt))
	return out


## Every rect the HUD has on screen (the fixed controls and the panels up now); the speech
## bubbles keep clear of them.
func panel_rects() -> Array[Rect2]:
	if _dirty:
		_layout()
	return _taken


## Loop 2e: the box round the middle of the screen, where the player's car usually is.
func car_zone() -> Rect2:
	return Rect2(_screen * 0.5 - CAR_ZONE * pt * 0.5, CAR_ZONE * pt)


## The cabin lens keeps vertical FOV. Reserve the full nod and speed range
## for the optional ornament when placing passing panels and speech.
func boar_zone() -> Rect2:
	return Rect2(_screen * 0.5 + Vector2(0.15, -0.045) * _screen.y, Vector2(0.24, 0.23) * _screen.y)


func instrument_zone() -> Rect2:
	return Rect2(_screen * 0.5 + Vector2(-0.254, 0.015) * _screen.y, Vector2(0.50, 0.235) * _screen.y)


## Loop 2e: where the bubbles may go: inside the safe area, under the top row.
func bubble_area() -> Rect2:
	var top := (ROW_Y + ROW_H + 4.0) * pt
	if _street_speech:
		top = maxf(_top_y, _safe.position.y + top)
	return Rect2(_safe.position.x + 4.0 * pt, top, _safe.size.x - 8.0 * pt, _safe.end.y - 4.0 * pt - top)


## Loop 2e, for tools/check_hud.gd: the safe area, and the panels the layout found no room for.
func safe_rect() -> Rect2:
	return _safe


## Where a full-screen menu lays itself out: the safe area with the least side margins (screen_points.gd).
func menu_rect() -> Rect2:
	return ScreenPoints.menu_area(_safe, _screen, pt)


func unplaced() -> Array[String]:
	if _dirty:
		_layout()
	var out: Array[String] = []
	for n in _unplaced:
		if not n in WAITS:
			out.append(n)
	return out


## For the checks: the card stands over something, with no clear spot for it (`_force_card`).
func forced() -> Array[String]:
	if _dirty:
		_layout()
	return _forced


## For tools/check_hud.gd: the passing panels waiting for room now.
func waiting() -> Array[String]:
	var out: Array[String] = []
	for n in _unplaced:
		if n in WAITS:
			out.append(n)
	return out


## For tools/check_hud.gd: takes everything that comes and goes off the screen at once.
func clear_all() -> void:
	hide_status()
	for c in _floating:
		_show(c, false)
	_toast_left = 0.0
	messages.clear()
	_ticker_left = 0.0
	_ticker_on_shown = Callable()
	_note_left = 0.0
	_info_left = 0.0
	_wallet_flash = 0.0
	_goal_left = 0.0
	hide_pill()
	hide_bench_card()
	set_koguty(0, 0)
	police_fx(0.0, PackedVector2Array(), Vector2.INF)
	set_pedals_hidden(false)
	spotlight_off()
	_mark()


## For tools/check_hud.gd: every control the player can press now, with a name.
func touch_targets() -> Dictionary:
	if _dirty:
		_layout()
	var out := {}
	for c: Control in [_gear, _pill, _radio_button, _skip_button, _vehicle_button, _phone_button, _zoom_out_button, _zoom_in_button, _view_button, _challenge]:
		if c.is_visible_in_tree():
			out[c.name] = c.get_global_rect()
	for c: Control in [_card, _status, _bench_card, _history_panel] + _panel_spots.keys():
		if c != null and c.is_visible_in_tree():
			for b in c.find_children("*", "Button", true, false):
				if (b as Button).is_visible_in_tree():
					out["%s/%s" % [c.name, b.name]] = (b as Control).get_global_rect()
	var skip := skip_tips_rect()
	if skip.has_area():
		out["skip_tips"] = skip
	for arrows_: bool in [true, false]:
		if steer_tile_rect(arrows_).has_area():
			out["steer_arrows" if arrows_ else "steer_slider"] = steer_tile_rect(arrows_)
	var disc := func(c: Vector2, r: float) -> Rect2: return Rect2(c - Vector2.ONE * r, Vector2.ONE * r * 2.0)
	if touch_off:
		pass  # desktop: --no-touch, no pedals or pads to press
	elif flying and guided:
		pass
	elif flying:
		out["climb"] = disc.call(_climb_centre(1), PAD_R * pt)
		out["sink"] = disc.call(_climb_centre(-1), PAD_R * pt)
	else:
		out["brake"] = disc.call(_brake_centre(), _brake_r() * pt)
		if not _pedals_hidden:
			if nitro_owned:
				out["nitro"] = disc.call(_nitro_centre(), NITRO_R * pt)
			if _arrows_on():
				out["steer_left"] = disc.call(_arrow_centre(-1), ARROW_R * pt)
				out["steer_right"] = disc.call(_arrow_centre(1), ARROW_R * pt)
		if scheme == CLASSIC and not _gas_on_pill():
			out["gas"] = disc.call(_gas_centre(), GAS_R * pt)
	return out


## For tools/check_hud.gd: each panel and fixed control on screen now, by name.
func named_rects() -> Dictionary:
	if _dirty:
		_layout()
	var out := {}
	for c: Control in [_gear, _pill, _radio_button, _skip_button, _vehicle_button, _phone_button, _zoom_out_button, _zoom_in_button, _view_button, _view_plate, _minimap, _wallet, _koguty]:
		if c != null and c.visible:
			out[c.name] = Rect2(c.position, c.size)
	out["speed"] = _speed_rect()
	for c in _placed:
		out[(c as Control).name] = _placed[c]
	var pedals := _pedal_rects()
	for i in pedals.size():
		out["pedal%d" % i] = pedals[i]
	return out


# --- the top row -----------------------------------------------------------------------------

## The speed (and the helicopter's height) beside the gear.
## `back`: the car is backing up, so the brake shows its reverse label.
func set_speed(kmh: int, metres := -1, back := false) -> void:
	if (_card.visible or (_card_optional and card_showing()) or _spot != "") \
			and (kmh >= KEEP_CLEAR_KMH) != (_kmh >= KEEP_CLEAR_KMH):
		_mark()  # Crossing the moving threshold changes the road clearance.
	_kmh = kmh
	if back != reversing:
		reversing = back
		_pad.queue_redraw()
	var text := "%d km/h" % kmh if metres < 0 else "%d km/h · %d m" % [kmh, metres]
	if text != _speed_text:
		_speed_text = text
		_speed.text = str(kmh)
		_speed_unit.text = "km/h" if metres < 0 else "km/h · %d m" % metres
		_fit_speed()


## The ordinary digit and unit slots expand for altitude and higher speed readings.
func _fit_speed() -> void:
	var unit := maxf(UiKit.SPEED_UNIT_W * pt, _speed_unit.get_combined_minimum_size().x)
	var number: float = UiKit.SPEED_NUMBER[int(_speed.text.length() > 1)] * pt
	_speed_plate.content_margin_right = (UiKit.SPEED_UNIT_GAP + SPEED_END) * pt + unit
	_speed.size = Vector2(number + EDGE * pt + _speed_plate.content_margin_right, _px(TOUCH))
	_speed_unit.size = Vector2(unit, (TOUCH - UiKit.INSET) * pt)
	_speed_unit.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_speed_unit.position = Vector2(_speed.size.x - SPEED_END * pt - unit, UiKit.INSET * pt)


## Skip always occupies its own slot. Disabled stations still accept a tune tap.
func set_radio_skip(on: bool) -> void:
	_can_skip = on
	_skip_button.disabled = not on or _radio_name == "OFF"
	(_skip_button.get_child(0) as TextureRect).modulate.a = UiKit.DISABLED_ART if _skip_button.disabled else 1.0


## Keep the tuned colour for radio clients. The label and skip art always use ink.
var _radio_colour := INK


func set_radio_colour(c: Color) -> void:
	_radio_colour = c  # screens v3: the name stays ink (mock 1-hud); the colour is kept for callers
	_skip_button.queue_redraw()


## The bitmap supplies HELI. Keep the existing CAR silhouette available throughout flight.
## The vehicle button's art is a painted icon (art/ui/heli.png, car.png): the helicopter while
## driving, the car while flying (set_flying swaps it). Nothing is drawn on top of it.
func _draw_vehicle() -> void:
	pass


## Keep the radio data API independent of the fixed station label.
func set_radio_name(station_name: String, _freq := "") -> void:
	if station_name != _radio_name:
		open_radio()
	_radio_name = station_name
	_station.text = _station_label()
	set_radio_skip(_can_skip)


func _station_label() -> String:
	# One line: the station (its own name is the same in both languages), or RADIO off.
	return Lang.pick("RADIO wył.", "RADIO off") if _radio_name == "OFF" else _radio_name


## The station the radio button shows (renewed when the language changes).
var _radio_name := "OFF"
var _station: Label
var _can_skip := false


## Settings → JĘZYK (or the title's buttons): every surface the HUD built once is made again in
## the chosen language (lang.gd). The settings panel is rebuilt at once, on its open tab; the full
## map when it next opens.
func language_changed(state: Dictionary) -> void:
	set_radio_name(_radio_name)
	if card_showing():
		if _invite_up:
			_invite.relabel()
		elif _call_mode:
			_label_call()
		else:
			_label_card()
			if not _card_ticket.is_empty():
				_label_ticket()
			if _welcome != null:
				compact_welcome()
			for b: Button in _card_buttons.get_children():
				var words: PackedStringArray = b.get_meta("card_words")
				_set_chip(b, words[0], words[1])
		_card.reset_size()
		_mark()
	if settings_panel != null:
		settings_panel.rebuild.call_deferred(state)


## The context button: a call came in (Polish, English under it); pressing it emits pill_pressed.
## Loop 2d-1: `owner` says whose it is ("call", "ride_start" for START KURS · rides.gd, ...); every press
## also emits context_pressed(owner).
func show_pill(pl: String, en := "", owner := "call") -> void:
	pill_owner = owner
	_pill_words = [pl, en]
	_label_pill()
	if not _pill.visible:
		_pill.visible = true
		_pill_t = 0.0
		_mark()


## The context button's words as shown, kept so the pad's button can be put in front of them
## when the pad takes over (and taken off when a finger does).
var _pill_words := ["", ""]


## The context button's label: with the pad in use its button comes first ("A · KASETA"), so a
## pad player sees which button presses it (2026-11-03: the pad had no way to press it).
func _label_pill() -> void:
	var pl: String = _pill_words[0]
	var en: String = _pill_words[1]
	if pad_mode:
		pl = "%s · %s" % [Gamepad.key("a"), pl]
		en = "%s · %s" % [Gamepad.key("a"), en] if en != "" else ""
	elif keys_mode:
		# Mac step 1: M presses it (main.gd `_primary`), as the pad's A does.
		pl = "M · " + pl
		en = "M · " + en if en != "" else ""
	_set_chip(_pill, pl, en, 96.0)


## A press of the context button, by a finger or the pad's A (`press_pill`). Only a rescue
## call's press is pill_pressed; every press is context_pressed(owner) (loop 2d-1).
func _on_pill() -> void:
	if pill_owner == "call":
		pill_pressed.emit()
	context_pressed.emit(pill_owner)


## The pad's A (main.gd `_primary`): presses the context button when it is up, as a tap would.
## False when it is not up, so A falls through to what it did before.
func press_pill() -> bool:
	if not _pill.visible:
		return false
	_on_pill()
	return true


## Loop 2d-1: the context button is up and `owner`'s.
func pill_shown(owner: String) -> bool:
	return _pill.visible and pill_owner == owner


## Loop MW-6: nobody's context button is up (KASETA waits for a free one).
func pill_free() -> bool:
	return not _pill.visible


## Who may take the context button from whom (PT-23, 2026-11-06). A higher rank takes the button;
## the one it took comes back on its own once the button is free again. A rescue call ranks top.
## F 2026-12-03: no idle ŁUBER button any more (a ride is asked for in the phone's ŁUBER app), so
## "ride" has no rank and must not come back (check_phone_hub.gd). F 2026-12-03 review: every owner
## has a rank (check_stuck_offer.gd fails on an unranked show_pill): the offers by a place (KASETA,
## START KURS, PRZYSTAŃ, the Tapczan door, the chair race's staff door) lowest, the tow, a rescue call, and the drag race's own
## controls (START DRAG, ⬆ BIEG) on top, since a race must never lose its start or its gear button.
const PILL_RANK := {"tape": 1, "ride_start": 1, "boat": 1, "tapczan": 1, "chairs": 1, "race_spot": 1, "rally_spot": 1, "bus_tour": 1, "boar_rush": 1, "unstuck": 2, "call": 3,
		"drag": 4, "drag_shift": 4, "closed_race": 4, "rally": 4}


## True when `owner` outranks `held` (an owner not in PILL_RANK ranks with a call).
static func pill_outranks(owner: String, held: String) -> bool:
	return int(PILL_RANK.get(owner, 3)) > int(PILL_RANK.get(held, 3))


## The context button is free for `owner`: nobody's up, or a lower-ranked owner's (PILL_RANK).
func pill_free_for(owner: String) -> bool:
	return not _pill.visible or pill_outranks(owner, pill_owner)


func hide_pill() -> void:
	if _pill.visible:
		_pill.visible = false
		_mark()


# --- the performance overlay and the bench card ----------------------------------------------

## The performance overlay: small monospace lines on a dark panel (Settings has Quality and the
## TEST button, so the overlay holds only numbers since loop 2e).
func _build_perf() -> void:
	var style := _panel_box(8.0, 8.0)
	_perf = PanelContainer.new()
	_perf.name = "perf"
	_perf.add_theme_stylebox_override("panel", style)
	_perf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_perf_label = _label(UiKit.T_FINE, Color("#d8f5d0"))
	var mono := SystemFont.new()
	mono.font_names = PackedStringArray(["Menlo", "Courier New", "monospace"])
	_perf_label.add_theme_font_override("font", mono)
	# As wide as its longest line can get, so changing numbers never move the other panels.
	_perf_label.custom_minimum_size.x = mono.get_string_size("x".repeat(44), HORIZONTAL_ALIGNMENT_LEFT, -1, _px(UiKit.T_FINE)).x
	_perf.add_child(_perf_label)
	add_child(_perf)


func show_perf(on: bool) -> void:
	_show(_perf, on)


func set_perf(text: String) -> void:
	_perf_text = text
	_perf_label.text = _perf_lines()


## The overlay's text: all of it, or its first two lines when there is no room for more.
func _perf_lines() -> String:
	if not _perf_compact:
		return _perf_text
	var lines := _perf_text.split("\n")
	return "\n".join(lines.slice(0, 2))


## Loop 2b: the bench's result: a card in the middle with the numbers (monospace, the same
## text as the clipboard's), KOPIUJ · COPY and ZAMKNIJ · CLOSE (44 pt). Loop 2e: the buttons
## sit in its title row and the numbers wrap to the card, so it fits a phone without shrinking.
func show_bench_card(text: String) -> void:
	_bench_text = text
	if _bench_card == null:
		_build_bench_card()
	_bench_label.text = text
	_set_chip(_bench_copy, "KOPIUJ", "copy", 96.0)
	_bench_card.visible = true
	_fit_bench_card()


func hide_bench_card() -> void:
	if _bench_card != null:
		_bench_card.visible = false


func _build_bench_card() -> void:
	var style := _panel_box(10.0, 12.0)
	style.border_width_left = roundi(3.0 * pt)
	style.border_color = Color("#5fd4ff")
	_bench_card = PanelContainer.new()
	_bench_card.name = "bench"
	_bench_card.add_theme_stylebox_override("panel", style)
	_bench_card.mouse_filter = Control.MOUSE_FILTER_STOP
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", roundi(8.0 * pt))
	_bench_card.add_child(rows)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", roundi(10.0 * pt))
	rows.add_child(head)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 0)
	head.add_child(words)
	var title := _label(T_TITLE, ACCENT)
	title.text = Lang.pick("TEST WYDAJNOŚCI", "PERFORMANCE TEST")
	words.add_child(title)
	var sub := _label(T_SUB, SUB)
	sub.text = Lang.pick("Benchmark · wklej to w czacie", "Benchmark · paste it into the chat")
	words.add_child(sub)
	_bench_copy = _chip(head, "KOPIUJ", "copy")
	_bench_copy.name = "copy"
	_bench_copy.pressed.connect(func():
		DisplayServer.clipboard_set(_bench_text)
		_set_chip(_bench_copy, "SKOPIOWANE", "copied", 96.0)
		_fit_bench_card()
		print("bench: result copied to the clipboard"))
	var close := _chip(head, "ZAMKNIJ", "close")
	_set_chip(close, "ZAMKNIJ", "close", 96.0)
	close.name = "close"
	close.pressed.connect(hide_bench_card)
	_bench_label = _label(UiKit.T_FINE, Color("#d8f5d0"))
	var mono := SystemFont.new()
	mono.font_names = PackedStringArray(["Menlo", "Courier New", "monospace"])
	_bench_label.add_theme_font_override("font", mono)
	rows.add_child(_bench_label)
	_bench_card.visible = false
	add_child(_bench_card)
	get_viewport().size_changed.connect(_fit_bench_card)


func _fit_bench_card() -> void:
	if _bench_card == null or not _bench_card.visible:
		return
	var room := _safe.grow(-8.0 * pt)
	# The numbers wrap to the card's width (the safe area's, less the card's margins).
	var font := _bench_label.get_theme_font("font")
	var natural := 0.0
	for line in _bench_text.split("\n"):
		natural = maxf(natural, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, _px(UiKit.T_FINE)).x)
	var w := minf(natural + 2.0, room.size.x - 26.0 * pt)
	_bench_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bench_label.custom_minimum_size.x = w
	_bench_label.size.x = w
	_bench_label.update_minimum_size()
	_bench_card.scale = Vector2.ONE
	_bench_card.reset_size()
	var need := _bench_card.get_combined_minimum_size()
	# Shrunk only if it still can't fit (never on the phones the HUD is checked at).
	var k := minf(1.0, room.size.y / maxf(need.y, 1.0))
	_bench_card.scale = Vector2(k, k)
	_bench_card.size = need
	_bench_card.position = room.get_center() - need * k * 0.5


# --- What did I miss? -------------------------------------------------------------------------

## Like Settings' credits, the words wrap inside one vertical scroll. The header stays in reach.
## The phone's row opens it over the paused game (F 2026-12-22: the floating MISSED chip was one more box
## on the driving screen, so the count moved to the phone button's badge).
func _open_history() -> void:
	_sync_messages()
	if _history_panel != null or messages.unseen == 0:
		return
	release_all()
	_history_hid_speech = speech != null and speech.visible
	if _history_hid_speech:
		speech.hide()
	_history_shade = ColorRect.new()
	_history_shade.color = UiKit.SCRIM
	_history_shade.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_history_shade)
	_history_panel = PanelContainer.new()
	_history_panel.name = "history"
	_history_panel.add_theme_stylebox_override("panel", UiKit.card(pt))
	_history_shade.add_child(_history_panel)
	_size_history()
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", _px(UiKit.GAP))
	_history_panel.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = Lang.pick("HISTORIA", "MESSAGE HISTORY")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if left_handed else HORIZONTAL_ALIGNMENT_LEFT
	UiKit.style_label(title, "title", pt, UiKit.T_TITLE * Access.text_scale)
	header.add_child(title)
	var close := Button.new()
	close.name = "close"
	close.text = Lang.pick("ZAMKNIJ", "CLOSE")
	close.focus_mode = Control.FOCUS_NONE
	close.custom_minimum_size = Vector2(UiKit.BUTTON_H * 2.0, UiKit.BUTTON_H) * pt
	UiKit.style_button(close, UiKit.Kind.PRIMARY, pt, UiKit.T_BODY * Access.text_scale)
	close.pressed.connect(_close_history)
	header.add_child(close)
	if left_handed:
		header.move_child(close, 0)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	# The whole viewport takes the swipe, without a narrow thumb as a separate target.
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", _px(UiKit.GAP))
	scroll.add_child(rows)
	var headers: Array[Label] = []
	for i in messages.history_size():
		headers.append(_history_row(rows, messages.history_at(i)))
	_history_times(headers)
	# A game minute can pass in two seconds. Only the open panel samples the clock.
	var timer := Timer.new()
	timer.timeout.connect(_history_times.bind(headers))
	_history_panel.add_child(timer)
	timer.start(1.0)
	phone_hub.lock_focus(true)
	if Gamepad.in_use():
		Gamepad.focus_all(_history_panel, pt)
		close.grab_focus()


func _size_history() -> void:
	_history_shade.size = _screen
	var area := _safe.grow(-UiKit.PAD * pt)
	_history_panel.size = area.size.min(Vector2(560.0, 480.0) * pt)
	_history_panel.position = area.get_center() - _history_panel.size * 0.5


func _history_row(rows: VBoxContainer, entry: Dictionary) -> Label:
	var row := PanelContainer.new()
	row.add_theme_stylebox_override("panel", UiKit.row(pt))
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	rows.add_child(row)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", _px(UiKit.GAP * 0.5))
	row.add_child(words)
	var source: String = entry.speaker
	if source.is_empty():
		source = "RADIO" if entry.channel == "ticker" else "Info"
	var meta := Label.new()
	meta.set_meta("source", ("" if entry.seen else "• ") + source + "  ·  ")
	meta.set_meta("minute", entry.minute)
	meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiKit.style_label(meta, "sub", pt, UiKit.T_META * Access.text_scale)
	words.add_child(meta)
	var body := Label.new()
	body.text = Lang.pick(entry.full_pl, entry.full_en)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiKit.style_label(body, "body", pt, UiKit.T_HINT * Access.text_scale)
	words.add_child(body)
	return meta


func _history_times(headers: Array[Label]) -> void:
	var now := messages.game_minute()
	var ago := Lang.pick("%d min temu", "%d min ago")
	for header in headers:
		var age := posmod(now - int(header.get_meta("minute")), 7 * 1440)
		header.text = header.get_meta("source") + ago % age


func _close_history() -> void:
	if _history_panel == null:
		return
	_history_shade.hide()
	_history_shade.queue_free()
	_history_shade = null
	_history_panel = null
	if _history_hid_speech:
		speech.show()
	messages.mark_all_seen()
	phone_hub.lock_focus(false)
	phone_hub.refresh_home()


# --- the radio ticker ------------------------------------------------------------------------

## The now-playing panel: bottom left, above the bottom edge, out of the way of the pedals.
func _build_ticker() -> void:
	_ticker = PanelContainer.new()
	_ticker.name = "ticker"
	_ticker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", roundi(2.0 * pt))
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ticker.add_child(rows)
	_ticker_label = _label(LINE_TEXT, INK)
	rows.add_child(_ticker_label)
	_ticker_sub = _label(T_SUB, SUB)
	rows.add_child(_ticker_sub)
	add_child(_ticker)


## A generic ticker never inherits a radio touch. Only the radio's station/skip signal does.
func ticker(text: String, colour: Color, subtitle := "") -> void:
	_ticker_line(text, colour, subtitle, Messages.RADIO, Callable())


func track_caption(text: String, colour: Color, subtitle := "", picked := true, title := "", tuned := false) -> void:
	var own := picked and Time.get_ticks_msec() - _radio_touch_ms < Messages.RADIO_OWN_MS
	if own:
		_radio_touch_ms = -Messages.RADIO_OWN_MS
	# A skip keeps the priority of the touch. Only a station choice needs the full label.
	var short := [title, ""] if title != "" and not (own and tuned) else []
	_ticker_line(text, colour, subtitle, Messages.ALERT if own else Messages.RADIO, Callable(), "track", false, short)


## Another text block that must stay readable is up: the race prompt, or a person's panel (police,
## a friend). F's screenshot at 89 km/h (10 Dec): the radio ticker, the race prompt and the police
## panel all covered the road at once. While this is true (or the car is fast) the host waits
## (dialogue.host_context, main.gd) and a radio caption that still comes is dropped.
func text_busy() -> bool:
	var panel: bool = speech != null and speech.has_method("panel_busy") and bool(speech.call("panel_busy"))
	return bool(_wants.get(_challenge, false)) or panel


## The host's due line waits: a text block is up, or the car is fast (Chatter.MUTE_KMH), as with the
## city's own chatter.
func host_wait() -> bool:
	return text_busy() or _kmh > Chatter.MUTE_KMH


## Broadcasts arrive with their own priority, even just after a station change.
func announcement(text: String, colour: Color, priority: int, on_shown := Callable(), host := false,
		english := "", short := []) -> void:
	_ticker_line(text, colour, english, priority, on_shown, "", host, short)


func _ticker_line(text: String, colour: Color, subtitle: String, priority: int, on_shown: Callable, key := "", host := false, short := []) -> void:
	_sync_messages()
	messages.request({"channel": "ticker", "priority": priority, "text_pl": text, "text_en": subtitle,
			"station": _radio_name if _radio_name != "OFF" else "",
			"full_pl": text, "full_en": subtitle, "short": short,
			"coalesce_key": key, "host": host, "colour": colour, "on_shown": on_shown, "report": on_shown.is_valid()})


## Newly placed words need their own first visible frame, including a report held at a turn.
func _show_ticker_line(item: Dictionary) -> void:
	_ticker_item = item
	_ticker_priority = item.priority
	_ticker_on_shown = item.get("on_shown", Callable())
	var text := Lang.pick(item.text_pl, item.text_en)
	var subtitle := ""
	_ticker_label.text = text
	_ticker_sub.text = subtitle
	_ticker_sub.visible = subtitle != ""
	_dress_line(_ticker)
	_ticker_hold = Messages.hold(item, maxf(4.5, Chatter.read_time(text)), Messages.TICKER_FADE)
	_ticker_left = _ticker_hold
	# A previous line's placement says nothing about whether the new words will fit.
	_ticker.visible = false
	_show(_ticker, true)
	_mark()
	_slide_ticker(1.0)


## Fades the radio's line in and out in its place.
func _slide_ticker(slide: float) -> void:
	_ticker.modulate.a = 1.0 - slide


# --- the toast -------------------------------------------------------------------------------

func _build_toast() -> void:
	var style := _panel_box(8.0, 6.0)
	style.content_margin_left = 14.0 * pt
	style.content_margin_right = 14.0 * pt
	_toast_box = PanelContainer.new()
	_toast_box.name = "toast"
	_toast_box.add_theme_stylebox_override("panel", style)
	_toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 0)
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_box.add_child(rows)
	_toast = _label(LINE_TEXT, INK)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	rows.add_child(_toast)
	_toast_gloss = _label(T_SUB, SUB)
	_toast_gloss.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rows.add_child(_toast_gloss)
	add_child(_toast_box)


## Chatter knows whether the car is struggling. The director owns the gap and the reading budget.
func ambient_toast(text: String, gloss := "") -> void:
	if chatter != null and not chatter.toast_ok():
		return
	_sync_messages()
	messages.request({"channel": "toast", "priority": Messages.AMBIENT, "flavour": true,
			"text_pl": text, "text_en": gloss})


## A find of the player's collections (notebook.gd's NEW ENTRY) as a toast: now in free roam and
## in a quest, after the finish in a race or a chase (messages.gd channel "find": it waits in the
## queue, not dropped).
func find_toast(text: String, gloss := "") -> void:
	_sync_messages()
	messages.request({"channel": "find", "priority": Messages.INFO, "text_pl": text, "text_en": gloss,
			"coalesce_key": "notebook"})


## The original pair stays with the request so a language switch cannot strand an old direction.
## A resumable objective toast spends its display time only while visible.
func toast(text: String, gloss := "", priority := Messages.INFO, objective_id := "", resume_reading := false) -> void:
	_sync_messages()
	messages.request({"id": "toast:" + text + "\n" + gloss, "channel": "toast", "priority": priority,
			"text_pl": text, "text_en": gloss, "objective_id": objective_id, "resume_reading": resume_reading})


func street_control() -> bool:
	return visible and not settings_open() and not full_map_open() and not phone_open() \
			and not pause_open() and _history_panel == null


func street_readable() -> bool:
	return messages.request({"channel": "toast", "priority": Messages.INFO, "optional": true,
			"words": 4, "probe": true}) == Messages.SHOW


func street_receipt(id: String, pair: Array, life: float, availability: Callable) -> int:
	_sync_messages()
	return messages.request({"id": id, "channel": "toast", "priority": Messages.INFO, "optional": true,
			"text_pl": pair[0], "text_en": pair[1], "expires": life, "availability": availability})


func street_flash() -> bool:
	if not _speed.visible or not street_control():
		return false
	_radar_flash = 0.65
	_speed_plate.border_color = ACCENT
	_speed_plate.set_border_width_all(maxi(2, roundi(2.0 * pt)))
	return true


## Activities retire the instruction and the dialogue of a completed stage together.
func withdraw(id: String) -> void:
	messages.withdraw(id)


## Is the toast with this Polish text on the screen now (not only asked for)?
func toast_is(text: String) -> bool:
	return _toast_left > 0.0 and str(_toast_item.get("text_pl", "")) == text


func dismiss_toast(text: String, gloss := "") -> void:
	messages.dismiss_toast(text, gloss)


func _toast_now(item: Dictionary) -> void:
	_toast_item = item
	var text := Lang.pick(item.text_pl, item.text_en)
	var gloss := ""
	_toast_age = 0.0
	_toast.text = text
	_toast_gloss.text = gloss
	_toast_gloss.visible = gloss != ""
	_toast_left = _hint_left if item.id == "status_hint" else Messages.hold(item, Chatter.read_time(text), Messages.TOAST_FADE)
	_toast_box.modulate.a = clampf(_toast_left / Messages.TOAST_FADE, 0.0, 1.0) if item.has("reading_left") else 1.0
	_dress_line(_toast_box)
	_show(_toast_box, true)
	_mark()


# --- the mission panels ----------------------------------------------------------------------

## The call card sits at the top centre under the top row (a side job's at the bottom centre);
## the running mission's status at the top right, so it never hides a target straight ahead.
func _build_mission_panels() -> void:
	_card_scrim = ColorRect.new()
	_card_scrim.name = "card_scrim"
	_card_scrim.color = UiKit.SCRIM
	_card_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_card_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_scrim.visible = false
	add_child(_card_scrim)
	_card = PanelContainer.new()
	_card.name = "card"
	_card.visibility_changed.connect(func() -> void:
		_card_scrim.visible = _card.visible and bool(_card_scrim.get_meta("on", false)))
	# Screens v3 (F 14 Dec, mock 5-zamowienie, 6-paragon): every card is the v3 ticket, drawn under
	# its rows; the panel itself only keeps the 16 / 14 pt margins.
	var plate := StyleBoxFlat.new()
	plate.draw_center = false
	plate.content_margin_left = 16.0 * pt
	plate.content_margin_right = 16.0 * pt
	plate.content_margin_top = 12.0 * pt
	plate.content_margin_bottom = 11.0 * pt
	_card.add_theme_stylebox_override("panel", plate)
	_card.draw.connect(func() -> void:
		if not _call_mode:
			UiKit.draw_ticket_v3(_card, _card.size, pt))
	_card.custom_minimum_size.x = CARD_W * pt
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", roundi(6.0 * pt))
	_card.add_child(box)
	# The top: an icon left of the kicker and the headline, the sum on the right (an order).
	_card_top = HBoxContainer.new()
	_card_top.add_theme_constant_override("separation", roundi(12.0 * pt))
	_card_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_card_top)
	_card_icon = TextureRect.new()
	_card_icon.name = "card_icon"
	_card_icon.custom_minimum_size = Vector2.ONE * 44.0 * pt
	_card_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_card_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_card_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_card_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_card_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_icon.visible = false
	_card_top.add_child(_card_icon)
	var heads := VBoxContainer.new()
	heads.add_theme_constant_override("separation", roundi(2.0 * pt))
	heads.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heads.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	heads.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_top.add_child(heads)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", roundi(10.0 * pt))
	heads.add_child(head)
	_card_head = head
	_card_heads = heads
	_card_title = _label(T_LABEL, ACCENT)
	_card_title.add_theme_font_override("font", UiKit.caps_font(600, 1.3, pt))
	head.add_child(_card_title)
	_card_title_en = _label(T_LABEL, SUB)
	_card_title_en.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card_title_en.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_card_title_en.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_card_title_en.clip_text = true
	_card_title_en.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	head.add_child(_card_title_en)
	# (The words, and beside them a card's picture when it has one: `set_card_art`.)
	_card_headline = _label(19.0, INK)
	_card_headline.name = "card_headline"
	_card_headline.add_theme_font_override("font", UiKit.font_for(600))
	_card_headline.visible = false
	heads.add_child(_card_headline)
	# The receipt's big sum under the kicker, or an order's sum on the right.
	_card_big_row = HBoxContainer.new()
	_card_big_row.add_theme_constant_override("separation", roundi(8.0 * pt))
	_card_big_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_big_row.visible = false
	heads.add_child(_card_big_row)
	_card_big = _label(40.0, UiKit.GOLD)
	_card_big.name = "card_big"
	_card_big.add_theme_font_override("font", UiKit.font_for(600))
	_card_big_row.add_child(_card_big)
	_card_stars = _label(18.0, UiKit.GOLD)
	_card_stars.add_theme_font_override("font", UiKit.font_for(600))
	_card_stars.size_flags_vertical = Control.SIZE_SHRINK_END
	_card_big_row.add_child(_card_stars)
	_card_figure = VBoxContainer.new()
	_card_figure.add_theme_constant_override("separation", 0)
	_card_figure.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_card_figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_figure.visible = false
	_card_top.add_child(_card_figure)
	_card_sum = _label(24.0, UiKit.GOLD)
	_card_sum.add_theme_font_override("font", UiKit.font_for(600))
	_card_sum.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_card_figure.add_child(_card_sum)
	var zl := _label(T_LABEL, UiKit.FAINT)
	zl.text = "zł"
	zl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_card_figure.add_child(zl)
	_card_stamps = HBoxContainer.new()
	_card_stamps.add_theme_constant_override("separation", roundi(12.0 * pt))
	_card_stamps.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_stamps.visible = false
	box.add_child(_card_stamps)
	_card_lines = VBoxContainer.new()
	_card_lines.add_theme_constant_override("separation", 0)
	_card_lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_lines.visible = false
	box.add_child(_card_lines)
	_card_mid = HBoxContainer.new()
	_card_mid.add_theme_constant_override("separation", roundi(CARD_ART_GAP * pt))
	_card_mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card_scroll = ScrollContainer.new()
	_card_scroll.name = "card_scroll"
	_card_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_card_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED  # sizes to the words
	_card_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(_card_scroll)
	_card_scroll.add_child(_card_mid)
	var text := VBoxContainer.new()
	text.add_theme_constant_override("separation", roundi(2.0 * pt))
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card_mid.add_child(text)
	_card_text = text
	_card_body = _label(14.0, INK)
	_wrap(_card_body, CARD_W - 32.0)
	text.add_child(_card_body)
	_card_body_en = _label(T_SUB, SUB)
	_wrap(_card_body_en, CARD_W - 32.0)
	text.add_child(_card_body_en)
	_card_chips = HFlowContainer.new()
	_card_chips.add_theme_constant_override("h_separation", roundi(6.0 * pt))
	_card_chips.add_theme_constant_override("v_separation", roundi(6.0 * pt))
	_card_chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_chips.visible = false
	box.add_child(_card_chips)
	_card_buttons = BoxContainer.new()
	_card_buttons.add_theme_constant_override("separation", roundi(8.0 * pt))
	box.add_child(_card_buttons)
	_card_rows = box
	_card_style = plate
	_card_face = Control.new()
	_card_face.name = "face"
	_card_face.custom_minimum_size = Vector2.ONE * CARD_FACE * pt
	_card_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_face.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS  # 256 px drawn at ~120-160 px
	_card_face.visible = false
	_card_face.draw.connect(func() -> void:
		_paint_face(_card_face, _card_face_tex, _card_face_letter, _card_face_accent, CARD_FACE * 0.5 * pt, -1.0))
	head.add_child(_card_face)
	head.move_child(_card_face, 0)
	_card_title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	# First hour step 6 (Fable critique point 1): "no, thanks" as a ✕ in the corner, not a
	# button of its own (`set_card_close`); hidden until a card asks for it.
	_card_x_room = Control.new()  # pushes the ✕ into the corner when the English title is hidden
	_card_x_room.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card_x_room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_x_room.visible = false
	head.add_child(_card_x_room)
	_card_x = _chip(head, "✕", "", Color(0, 0, 0, 0))
	_card_x.name = "card_close"
	_card_x.custom_minimum_size = Vector2.ONE * TOUCH * pt
	_card_x.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_card_x.visible = false
	_card_x.pressed.connect(func(): press_card_close())
	_build_call_view()
	add_child(_card)

	_build_status()

	_challenge = _chip(self, "MRUGNIJ ŚWIATŁAMI", "flash your lights to race (L)")
	_challenge.name = "challenge"
	_challenge.pressed.connect(func(): challenge_pressed.emit())
	_build_cta()

	_banner = _label(T_BANNER, Color.WHITE, true)
	_banner.name = "banner"
	_banner.add_theme_constant_override("outline_size", _px(5.0))
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_banner)

	# The target pointer: drawn under the speech bubbles and the panels (PT-10: their text wins;
	# `add_speech` puts the bubbles above it), its edge arrow giving way along the edge.
	_overlay = Control.new()
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.draw.connect(_draw_target)
	add_child(_overlay)


## A fixed two-row instrument. No child participates in deciding the panel size.
func _build_status() -> void:
	var large := int(Access.text_scale > 1.0)
	var dims := UiKit.STATUS_LARGE if large else UiKit.STATUS
	_status = Panel.new()
	_status.name = "status"
	_status.add_theme_stylebox_override("panel", UiKit.box(UiKit.NIGHT_CARD, UiKit.LINE2, pt, UiKit.R_CARD, 1.0, 0.0))
	_status.custom_minimum_size = (dims * pt).round()
	_status.size = _status.custom_minimum_size
	add_child(_status)
	var font_pt := UiKit.T_HINT * Access.text_scale
	_status_title = UiKit.line(_status, UiKit.STATUS_TITLE[large], pt, font_pt, 600, INK, HORIZONTAL_ALIGNMENT_LEFT)
	_status_distance = UiKit.line(_status, UiKit.STATUS_DISTANCE[large], pt, font_pt, 600, INK, HORIZONTAL_ALIGNMENT_LEFT)
	_status_clock = UiKit.line(_status, UiKit.STATUS_STATE[large], pt, UiKit.T_META * Access.text_scale,
			600, UiKit.SECONDARY_INK, HORIZONTAL_ALIGNMENT_RIGHT)
	_status_tip = UiKit.line(_status, Rect2(), pt, UiKit.T_BODY * Access.text_scale, 600, INK, HORIZONTAL_ALIGNMENT_LEFT)
	_status_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_tip.hide()
	var track: Rect2 = UiKit.STATUS_TRACK[large]
	_status_track = Panel.new()
	_status_track.position = (track.position * pt).round()
	_status_track.size = (track.size * pt).round()
	_status_track.add_theme_stylebox_override("panel", UiKit.box(UiKit.TRACK, Color.TRANSPARENT, pt, UiKit.R_PILL, 0.0, 0.0))
	_status_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status.add_child(_status_track)
	_status_bar = Panel.new()
	_status_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_bar.add_theme_stylebox_override("panel", UiKit.box(UiKit.HEAT, Color.TRANSPARENT, pt, UiKit.R_PILL, 0.0, 0.0))
	_status_track.add_child(_status_bar)
	_status_abort = UiKit.icon_button("close", pt, UiKit.SMALL_ICON, UiKit.INSET)
	_status_abort.name = "abort"
	_status_abort.position = Vector2(_status.size.x - _px(GAP) - _px(TOUCH), (_status.size.y - _px(TOUCH)) * 0.5)
	_status_abort.pressed.connect(press_abort)
	_status.add_child(_status_abort)
	_status_ask = Panel.new()
	_status_ask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_ask.add_theme_stylebox_override("panel", UiKit.box(UiKit.CARD, Color.TRANSPARENT, pt, UiKit.R_SMALL, 0.0, 0.0))
	_status_ask.visible = false
	_status.add_child(_status_ask)
	_status_ask_words = _label(T_BODY, INK)
	_status_ask_words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status_ask_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_ask.add_child(_status_ask_words)
	_size_status_ask()


## The question covers the row's words and leaves the ✕ it is about.
func _size_status_ask() -> void:
	_status_ask.position = Vector2.ONE * _px(2.0)
	_status_ask.size = Vector2(_status_abort.position.x - _px(2.0), _status.size.y - _px(4.0))
	_status_ask_words.position = Vector2(_px(6.0), 0.0)
	_status_ask_words.size = _status_ask.size - Vector2(_px(8.0), 0.0)


## Live accessibility changes resize the instrument without changing its owner or timers.
func _size_status() -> void:
	var k := int(Access.text_scale > 1.0)
	var dims := UiKit.STATUS_LARGE if k else UiKit.STATUS
	_status.custom_minimum_size = (dims * pt).round()
	_status.size = _status.custom_minimum_size
	var labels := [_status_title, _status_distance, _status_clock]
	var slots := [UiKit.STATUS_TITLE[k], UiKit.STATUS_DISTANCE[k], UiKit.STATUS_STATE[k]]
	for i in labels.size():
		var l: Label = labels[i]
		var r: Rect2 = slots[i]
		UiKit.leading(l, (UiKit.T_META if i == 2 else UiKit.T_HINT) * Access.text_scale, pt, r.size.y, 600)
		l.position = (r.position * pt).round()
		l.size = (r.end * pt).round() - l.position
	var track: Rect2 = UiKit.STATUS_TRACK[k]
	_status_track.position = (track.position * pt).round()
	_status_track.size = (track.size * pt).round()
	_status_abort.position = Vector2(_status.size.x - _px(GAP) - _px(TOUCH), (_status.size.y - _px(TOUCH)) * 0.5)
	_size_status_ask()
	_last_objective = ""
	if not _status_facts.is_empty():
		_status_title.text = _objective(_status_facts.objective, _status_facts.badge)
		_status_bar.size.x = _status_track.size.x * float(_status_facts.get("heat", _status_facts.progress))
	_size_status_tip()


func _size_status_tip() -> void:
	var dims := UiKit.STATUS_LARGE if Access.text_scale > 1.0 else UiKit.STATUS
	var height := 52.0 * Access.text_scale
	UiKit.leading(_status_tip, UiKit.T_BODY * Access.text_scale, pt, height, 600)
	_status_tip.position = (Vector2(8.0, dims.y - 5.0) * pt).round()
	_status_tip.size = (Vector2(dims.x - 16.0, height) * pt).round()
	var size_now := (Vector2(dims.x, dims.y + height * float(_status_tip.visible)) * pt).round()
	_status.custom_minimum_size = size_now
	_status.size = size_now
	_mark()


## A call or a result: title, text, and up to three buttons (emit card_pressed(index)), each
## with the Polish word over the English one. `bottom` puts it at the bottom centre. Loop 2e:
## the title and text in Polish, `title_en` and `body_en` under them in English.
func show_card(title: String, body: String, buttons: PackedStringArray, accent: Color, bottom := false,
		title_en := "", body_en := "", stacked := false) -> void:
	_leave_welcome()
	spotlight_off()
	_card_optional = false
	_card_brief = false
	_card_title.autowrap_mode = TextServer.AUTOWRAP_OFF
	_card_title.size_flags_horizontal = Control.SIZE_FILL
	_close_history()
	accent = Access.tint(accent)  # colour-safe (access.gd)
	messages.card_seen()  # the next offer that comes by itself waits OFFER_SPACING (messages.gd)
	if messages.call_open() and (buttons.is_empty() or not buttons[0].begins_with("ODBIERZ")):
		messages.call_closed(true)  # the caller's offer follows an answer (an autopilot's too)
	_card_owner = null  # a new card is nobody's until its maker calls own_card
	_card_pad_index = -1
	_drop_card_art()  # ... and has no picture until its maker gives it one
	_set_card_x(-1)  # ... and no ✕ until its maker asks for one (`set_card_close`)
	_card_title_words = PackedStringArray([title, title_en])
	_card_body_words = PackedStringArray([body, body_en])
	# F 2026-11-10: back from the phone view, and no face unless show_side_card names one.
	if _call_mode:
		_set_call_mode(false)
		if not _side_call:
			_card_side = true  # (the width below goes back to CARD_W)
	_card_face.visible = false
	# Loop 2d-1: any other card is the centred one again.
	if _card_side and not _side_call:
		_card_side = false
		_set_card_width(CARD_W)
	_card_bottom = bottom
	if not buttons.is_empty() and buttons[0].begins_with("ODBIERZ"):
		messages.call_rang()  # an incoming call (ODBIERZ / ODRZUĆ): the next caller waits CALL_GAP
	_label_card()
	# The kit (docs/design/ui-kit.md): every card title is gold capitals; the caller's accent
	# stays on what the card is about (its pin, its ring), not on the words.
	_card_title.add_theme_color_override("font_color", ACCENT)
	_card_title.uppercase = true
	_card_title_en.hide()
	_card_body_en.hide()
	# The rave door's answers (rave.gd): one under another, so three long answers fit a narrow card.
	_card_buttons.vertical = stacked
	_card_buttons.add_theme_constant_override("separation", ceili(GAP * pt))
	for b in _card_buttons.get_children():
		_card_buttons.remove_child(b)
		b.queue_free()
	for i in buttons.size():
		var en := buttons[i]
		var pl: String = WORDS.get(en, en)
		if "|" in en:
			# Loop 3h slice 4: "POLISH|ENGLISH", a button's own two words (the end card's).
			pl = en.get_slice("|", 0)
			en = en.get_slice("|", 1)
		# An all-caps English word reads as a sentence-case gloss; a written answer keeps its case.
		var gloss := en if en != en.to_upper() else en.substr(0, 1) + en.substr(1).to_lower()
		var alternate := "" if pl == en else gloss
		var b := _chip(_card_buttons, pl, alternate)
		b.set_meta("card_words", PackedStringArray([pl, alternate]))
		b.name = "button%d" % i
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func(): _press_card(i))
		if buttons.size() >= 3:
			var ring := Gamepad.ring(pt)
			b.draw.connect(func() -> void:
				if _card_pad_index == i:
					b.draw_style_box(ring, Rect2(Vector2.ZERO, b.size)))
		if i == 0 and not stacked:
			_make_primary(b)  # the card's main action is the one gold button (the kit)
		_v3_button(b, i == 0 and not stacked and buttons.size() == 2)
	# Screens v3 (mock 5-6): two answers read "no" left, the gold "yes" right and wider.
	if buttons.size() == 2 and not stacked:
		var yes := _card_buttons.get_node_or_null("button0")
		if yes != null:
			_card_buttons.move_child(yes, -1)
	_clear_card_ticket()
	_card.reset_size()
	_show(_card, true)
	hide_pill()
	_mark()


## The ring on a card button: `n` seconds left (-1 takes it away), drawn after the word with the
## ring's arc for the part of COUNT_FULL left; the word's own label makes room for it.
const COUNT_FULL := 10.0


func _set_countdown(b: Button, n: int) -> void:
	var words := b.get_child(0) as Control
	var ring := b.get_node_or_null("countdown") as Control
	if n < 0:
		if ring != null:
			ring.queue_free()
		words.offset_left = 0.0
		words.offset_right = 0.0
		return
	if ring == null:
		ring = Control.new()
		ring.name = "countdown"
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var num := _label(T_LABEL, UiKit.ON_GOLD)
		num.add_theme_font_override("font", UiKit.font_for(600))
		num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		num.set_anchors_preset(Control.PRESET_FULL_RECT)
		ring.add_child(num)
		ring.draw.connect(func() -> void:
			var c := ring.size * 0.5
			var r := 13.0 * pt
			var left := clampf(float(ring.get_meta("n", 0)) / COUNT_FULL, 0.0, 1.0)
			var ink: Color = ring.get_meta("ink", UiKit.ON_GOLD)
			ring.draw_arc(c, r - 1.5 * pt, 0.0, TAU, 40, Color(ink, 0.25), 3.0 * pt, true)
			ring.draw_arc(c, r - 1.5 * pt, -PI * 0.5, -PI * 0.5 + TAU * left, 40, ink, 3.0 * pt, true))
		b.add_child(ring)
		b.resized.connect(_place_countdown.bind(b))
	ring.set_meta("n", n)
	var ink := UiKit.ON_GOLD if b.size_flags_stretch_ratio > 1.0 else INK  # the gold button's ink, or a plain one's
	ring.set_meta("ink", ink)
	(ring.get_child(0) as Label).add_theme_color_override("font_color", ink)
	(ring.get_child(0) as Label).text = str(n)
	var ww := (words.get_child(0) as Label).get_combined_minimum_size().x
	b.custom_minimum_size.x = maxf(b.custom_minimum_size.x, ww + 26.0 * pt + 40.0 * pt)
	_place_countdown(b)
	ring.queue_redraw()


## The word and its ring centred together on the button.
func _place_countdown(b: Button) -> void:
	var ring := b.get_node_or_null("countdown") as Control
	if ring == null or ring.is_queued_for_deletion():
		return
	var words := b.get_child(0) as Control
	var ww := (words.get_child(0) as Label).get_combined_minimum_size().x
	var d := 26.0 * pt
	var gap := 8.0 * pt
	var x0 := (b.size.x - ww - gap - d) * 0.5
	words.offset_left = x0 - (b.size.x - ww) * 0.5
	words.offset_right = words.offset_left
	ring.size = Vector2(d, d)
	ring.position = Vector2(x0 + ww + gap, (b.size.y - d) * 0.5)


## Screens v3: a card button 48 pt tall, its word in spaced 14 pt capitals; the gold one 1.4x as wide.
func _v3_button(b: Button, primary: bool) -> void:
	b.custom_minimum_size.y = maxf(b.custom_minimum_size.y, UiKit.BUTTON_H * pt)
	b.size_flags_stretch_ratio = 1.4 if primary else 1.0
	var top := b.get_child(0).get_child(0) as Label
	top.add_theme_font_override("font", UiKit.caps_font(600, 0.8, pt))
	top.set_meta("base_pt", UiKit.T_META)
	top.add_theme_font_size_override("font_size", _px(UiKit.T_META * Access.text_scale))
	b.custom_minimum_size.x = maxf(b.custom_minimum_size.x, top.get_combined_minimum_size().x + 24.0 * pt)


## Screens v3 (mock 5-zamowienie, 6-paragon): what an order or a receipt adds to the card shown now
## (call it right after show_card; the next show_card clears it). Keys, each optional:
## "icon" Texture2D (left of the kicker), "headline" [pl, en] (19 pt under the kicker), "sum" the
## order's pay on the right ("+45"), "big" the receipt's sum under the kicker (String or [pl, en]),
## "stamps" [[pl, en, gold], ...] (HELI ✓), "lines" [[[pl, en], value], ...] (the receipt's rows),
## "chips" [[pl, en, gold], ...] (1,2 km · ~3 min), "body" false hides the body text, "gold" makes a
## stacked card's first button the gold one, "close" the button its ✕ presses (`set_card_close`).
func set_card_ticket(t: Dictionary) -> void:
	_clear_card_ticket()
	_card_ticket = t
	var icon: Texture2D = t.get("icon", null)
	_card_icon.texture = icon
	_card_icon.visible = icon != null
	if str(t.get("sum", "")) != "":
		_card_sum.text = str(t["sum"])
		_card_figure.visible = true
	if float(t.get("width", 0.0)) > 0.0:
		_set_card_width(float(t["width"]))
		_card_ticket_w = true
	_card_scrim.visible = bool(t.get("dim", false)) and _card.visible
	_card_scrim.set_meta("on", bool(t.get("dim", false)))
	_label_ticket()
	if not bool(t.get("body", true)):
		_card_body.visible = false
	var first := _card_buttons.get_node_or_null("button0") as Button
	if bool(t.get("gold", false)) and first != null:
		_make_primary(first)
	if int(t.get("close", -1)) >= 0:
		_set_card_x(int(t["close"]))
	_card.reset_size()
	_mark()


## Rebuild only the translated parts of an open ticket.
func _label_ticket() -> void:
	_clear_ticket_rows()
	var t := _card_ticket
	if t.has("headline"):
		var h: Array = t["headline"]
		_card_headline.text = Lang.pick(str(h[0]), str(h[1]))
		_card_headline.visible = true
	var big: Variant = t.get("big", "")
	_card_big.text = Lang.pick(str(big[0]), str(big[1])) if big is Array else str(big)
	_card_stars.text = str(t.get("stars", ""))
	_card_big_row.visible = not _card_big.text.is_empty()
	for st: Array in t.get("stamps", []):
		_card_stamps.add_child(_stamp(Lang.pick(str(st[0]), str(st[1])), bool(st[2]) if st.size() > 2 else false,
				_card_stamps.get_child_count()))
	_card_stamps.visible = _card_stamps.get_child_count() > 0
	for row: Array in t.get("lines", []):
		_card_lines.add_child(_receipt_line(Lang.pick(str(row[0][0]), str(row[0][1])), str(row[1])))
	_card_lines.visible = _card_lines.get_child_count() > 0
	for c: Array in t.get("chips", []):
		_card_chips.add_child(_fact_chip(Lang.pick(str(c[0]), str(c[1])), bool(c[2]) if c.size() > 2 else false))
	_card_chips.visible = _card_chips.get_child_count() > 0


func _clear_card_ticket() -> void:
	_card_ticket = {}
	_card_icon.visible = false
	_card_headline.visible = false
	_card_big_row.visible = false
	_card_scrim.set_meta("on", false)
	_card_scrim.visible = false
	if _card_clamped:
		_card_unclamp()
	if _card_ticket_w:
		_card_ticket_w = false
		if not _card_side:
			_set_card_width(CARD_W)
	_card_figure.visible = false
	_clear_ticket_rows()
	_card_body.visible = true


func _clear_ticket_rows() -> void:
	for box: Control in [_card_stamps, _card_lines, _card_chips]:
		for c in box.get_children():
			box.remove_child(c)
			c.queue_free()
		box.visible = false


## A chip under an order: 30 pt, RAISED, or gold-tinted with gold words.
func _fact_chip(text: String, gold: bool) -> Label:
	var l := _label(T_LABEL + 1.5, UiKit.GOLD if gold else INK)
	l.add_theme_font_override("font", UiKit.font_for(600))
	var box := UiKit.box(UiKit.GOLD_TINT if gold else UiKit.RAISED, Color(UiKit.GOLD, 0.45) if gold else UiKit.EDGE, pt, UiKit.R_PILL, 1.0, 0.0)
	box.content_margin_left = 11.0 * pt
	box.content_margin_right = 11.0 * pt
	box.content_margin_top = 5.0 * pt
	box.content_margin_bottom = 5.0 * pt
	l.add_theme_stylebox_override("normal", box)
	l.text = text
	return l


## A receipt row: the label left in SUB, the value right in ink, a dashed line under it.
func _receipt_line(label: String, value: String) -> Control:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.custom_minimum_size.y = 26.0 * pt
	var a := _label(UiKit.T_META, SUB)
	a.text = label
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(a)
	var b := _label(UiKit.T_META, INK)
	b.add_theme_font_override("font", UiKit.font_for(600))
	b.text = value
	row.add_child(b)
	row.draw.connect(func() -> void:
		var y := row.size.y - 1.0
		var x := 0.0
		while x < row.size.x:
			row.draw_line(Vector2(x, y), Vector2(minf(x + 4.0 * pt, row.size.x), y), UiKit.EDGE, maxf(1.0, 0.75 * pt))
			x += 7.0 * pt)
	return row


## A stamp on a receipt (HELI ✓): spaced capitals in a 2.5 pt frame, tilted a little, red or gold.
func _stamp(text: String, gold: bool, n: int) -> Control:  # a Control holding the tilted Label
	var l := _label(UiKit.T_META - 1.0, UiKit.GOLD if gold else UiKit.ALERT)
	l.add_theme_font_override("font", UiKit.caps_font(600, 1.4, pt))
	var box := UiKit.box(Color.TRANSPARENT, UiKit.GOLD if gold else UiKit.ALERT, pt, 8.0, 2.5, 0.0)
	box.content_margin_left = 10.0 * pt
	box.content_margin_right = 10.0 * pt
	box.content_margin_top = 4.0 * pt
	box.content_margin_bottom = 4.0 * pt
	l.add_theme_stylebox_override("normal", box)
	l.text = text.to_upper()
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(l)
	var fit := func() -> void:
		l.size = l.get_combined_minimum_size()
		holder.custom_minimum_size = l.size + Vector2(0.0, 8.0 * pt)
		l.position = Vector2(0.0, 4.0 * pt)
		l.pivot_offset = l.size * 0.5
	l.resized.connect(fit)
	fit.call()
	l.rotation = deg_to_rad(-9.0 if n % 2 == 0 else 5.0)
	return holder


## Astra bug hunt 2026-12-07 C12, E20: relabel the live card without replacing it or its actions.
func _label_card() -> void:
	_card_title.text = Lang.pick(_card_title_words[0], _card_title_words[1])
	_card_body.text = Lang.pick(_card_body_words[0], _card_body_words[1])


## PT-13 (2026-11-02): new words on a showing card's button `index` (a job card's GO counts down
## the seconds to the order's own start, so it no longer goes "without a tap" unexplained).
func set_card_button(index: int, pl: String, en: String) -> void:
	var b := _card_buttons.get_node_or_null("button%d" % index) as Button
	if b != null and not b.is_queued_for_deletion():
		b.set_meta("card_words", PackedStringArray([pl, en]))
		# Screens v3 (mock 5-zamowienie): "BIORĘ · 6" is the word and a ring with the seconds in it.
		var word := Lang.pick(pl, en)
		var count := -1
		var cut := word.rfind(" · ")
		if cut > 0 and word.substr(cut + 3).is_valid_int():
			count = word.substr(cut + 3).to_int()
			word = word.substr(0, cut)
		_set_chip(b, word, "")
		_v3_button(b, float(b.size_flags_stretch_ratio) > 1.0)
		_set_countdown(b, count)


## The words on a showing card's button `index` ("" when there is none).
func card_button_text(index: int) -> String:
	var b := _card_buttons.get_node_or_null("button%d" % index) as Button
	if b == null:
		return ""
	var word := (b.get_child(0).get_child(0) as Label).text
	var ring := b.get_node_or_null("countdown") as Control
	if ring != null and not ring.is_queued_for_deletion():
		word += " · %d" % int(ring.get_meta("n", 0))  # the ring's seconds belong to the button's words
	return word


## Dedicated welcome surface. The standard card retains ownership, pad and dismissal semantics.
func compact_welcome() -> void:
	_leave_welcome()
	var k := int(Access.text_scale > 1.0)
	var dims: Vector2 = UiKit.WELCOME[k]
	var tiles_y := dims.y - UiKit.PAD - TOUCH
	var choice := _pedals_look() and not pad_mode
	if choice:
		dims.y += STEER_TILE.y + GAP
	_card_rows.hide()
	_card.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_card.custom_minimum_size = (dims * pt).round()
	_welcome = Control.new()
	_welcome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_child(_welcome)
	_card.reset_size()
	var heading := UiKit.line(_welcome, UiKit.WELCOME_TITLE[k], pt, UiKit.T_NAME * Access.text_scale)
	heading.text = _card_title.text
	var instruction := UiKit.line(_welcome, UiKit.WELCOME_LINE[k], pt, UiKit.T_META * Access.text_scale, 500, UiKit.SECONDARY_INK)
	instruction.text = _card_body.text
	if k:
		instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		instruction.max_lines_visible = 2
	# How you steer is picked here, with the car held: in play the first stand is five seconds ahead, and
	# most new players never reached a choice in the lesson (stats of build 21, 2026-12-22).
	if choice:
		var tile_w := (dims.x - 2.0 * UiKit.PAD - STEER_TILE_GAP) * 0.5
		for i in 2:
			var tile := Button.new()
			tile.name = "steer_arrows" if i == 0 else "steer_slider"
			tile.flat = true
			tile.focus_mode = Control.FOCUS_NONE
			tile.accessibility_name = HintWords.words_of("lesson_arrows_name" if i == 0 else "lesson_slider_name")
			for state: String in ["normal", "hover", "pressed", "focus"]:
				tile.add_theme_stylebox_override(state, StyleBoxEmpty.new())
			tile.position = (Vector2(UiKit.PAD + i * (tile_w + STEER_TILE_GAP), tiles_y) * pt).round()
			tile.size = (Vector2(tile_w, STEER_TILE.y) * pt).round()
			tile.draw.connect(func() -> void: _draw_steer_tile(tile, i == 0, Rect2(Vector2.ZERO, tile.size)))
			tile.pressed.connect(func() -> void:
				if arrows_layout != (i == 0):
					steer_picked.emit("pads", i))
			_welcome.add_child(tile)
	var go := Button.new()
	go.name = "button0"
	go.focus_mode = Control.FOCUS_NONE
	var w := dims.x - 2.0 * UiKit.PAD
	go.position = (Vector2(UiKit.PAD, dims.y - UiKit.PAD - TOUCH) * pt).round()
	go.size = (Vector2(w, TOUCH) * pt).round()
	UiKit.face(go, pt, UiKit.GOLD, Color.TRANSPARENT, UiKit.R_CARD)
	_welcome.add_child(go)
	var words: PackedStringArray = _card_buttons.get_node(NodePath(go.name)).get_meta("card_words")
	var l := UiKit.line(go, Rect2(0, 0, w, TOUCH), pt, UiKit.T_META * Access.text_scale, 600, UiKit.ON_GOLD,
			HORIZONTAL_ALIGNMENT_CENTER, UiKit.BUTTON_TRACKING)
	l.text = Lang.pick(words[0], words[1]).to_upper()
	go.pressed.connect(_press_card.bind(0))
	_mark()


func _leave_welcome() -> void:
	if _welcome == null:
		return
	_card.remove_child(_welcome)
	_welcome.queue_free()
	_welcome = null
	_card_rows.show()
	_card.add_theme_stylebox_override("panel", _card_style)
	_card.custom_minimum_size = Vector2(CARD_W * pt, 0)


func hide_card() -> void:
	_leave_welcome()
	if card_showing():
		# A call's card taken away unanswered (rung out, or its caller gave up) is a no (messages.gd
		# `call_closed`: the next call waits longer); any card going starts the offer spacing again.
		messages.call_closed(false)
		messages.card_seen()
	_card_owner = null
	_card_pad_index = -1
	_show(_card, false)
	_drop_card_art()
	_set_card_x(-1)


## A key's press of the showing card's button `index` (M / K, the pad's A / X): the same path as a
## tap, so a call answered by key counts as answered (messages.gd `call_closed`), not as a hidden
## card's no (Codex review 2026-12-10). False with no card up.
func press_card(index: int) -> bool:
	if not card_showing():
		return false
	_press_card(index)
	return true


## Answer the highlighted button on a multi-button card.
func press_card_selection() -> bool:
	return _card_pad_index >= 0 and _card_actionable() and press_card(_card_pad_index)


## An unclaimed X answers button 1 if the visible card has an owner and a second button.
func press_card_secondary() -> bool:
	var buttons: BoxContainer = _invite.buttons if _invite_up else (_call_buttons if _call_mode else _card_buttons)
	return _card_actionable() and is_instance_valid(_card_owner) and buttons.get_child_count() > 1 and press_card(1)


func _card_actionable() -> bool:
	return visible and not away and card_showing() and _card.is_visible_in_tree() and not get_tree().paused


## A modal with three or more choices takes the D-pad. The left stick stays with the vehicle.
func _card_pad_input(event: InputEvent) -> bool:
	var step := 0
	if event is InputEventJoypadButton:
		if not _card_pad_modal or not is_instance_valid(_card_owner):
			return false
		match Gamepad.command(event):
			"zoom_in", "flash":
				step = -1
			"zoom_out", "radio":
				step = 1
	elif event.is_pressed() and (event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch):
		_highlight_card_button(-1)
	if step == 0 or _call_mode or not _card_actionable() or _card_buttons.get_child_count() < 3:
		return false
	_highlight_card_button(wrapi(maxi(0, _card_pad_index) + step, 0, _card_buttons.get_child_count()))
	return true


func _highlight_card_button(index: int) -> void:
	if _card_pad_index == index:
		return
	for i in [_card_pad_index, index]:
		if i >= 0:
			(_card_buttons.get_child(i) as Button).queue_redraw()
	_card_pad_index = index


## First hour step 6: a ✕ in the top right corner of the card showing now, which presses button
## `index` (to the card's owner, as a tap on that button would). Call it right after `show_card`
## or `show_side_card` (and `own_card`); the next card shown, or `hide_card`, takes it away. The
## index may be past the card's own buttons: the choice card's RACE, RIDES and FLY are 0 to 2 and
## its ✕ is 3, "just drive" (Fable critique point 1). The pad's B and Esc do not press it: Esc
## opens the settings, as it always has.
func set_card_close(index: int) -> void:
	_set_card_x(index)
	_card.reset_size()
	_mark()


## The button the card's ✕ presses, or -1 when the card showing has none.
func card_close() -> int:
	return _card_x_as if card_showing() else -1


## A tap on the card's ✕ (a check presses it here). False when the card showing has none.
func press_card_close() -> bool:
	if card_close() < 0:
		return false
	_press_card(_card_x_as)
	return true


func _set_card_x(index: int) -> void:
	_card_x_as = index
	if _card_x != null:
		_card_x.visible = index >= 0
		_card_x_room.visible = index >= 0 and not _card_optional and not _card_title_en.visible


## Racer AI step 6a: a picture beside the words of the card showing now (the race result's two
## routes: race_report.gd `Sketch`). Call it right after `show_card`; `art`'s
## `custom_minimum_size` is its size on screen. The card grows wider by the picture, so its
## words keep their lines; on a screen with no room for that between the top row's buttons it
## keeps its width and the words wrap narrower. The card owns the picture from here: the next
## card shown, or this one's end, frees it and gives the card its shape back.
func set_card_art(art: Control, left := false, below := false) -> void:
	_drop_card_art()
	_card_art = art
	_card_art_w = _card.custom_minimum_size.x
	if below:
		# The beta card's activity tiles (first10.gd, 2026-11-17): a strip under the words, the
		# card's width kept.
		_card_text.add_child(art)
		_card.reset_size()
		_layout()
		_mark()
		return
	_card_mid.add_child(art)
	var more := art.custom_minimum_size.x + CARD_ART_GAP * pt
	if left:
		# The choice card's face: before the words, and the card keeps its width (the words wrap narrower).
		_card_mid.move_child(art, 0)
		art.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		_card_head.get_parent().remove_child(_card_head)
		_card_text.add_child(_card_head)
		_card_text.move_child(_card_head, 0)
		# Narrower too: at 667 pt the room between the minimap's column and the gas pedal is about 385 pt.
		var cw := minf(_card_art_w / pt, CARD_LEFT_W)
		_card.custom_minimum_size.x = cw * pt
		var lw := cw - more / pt - 32.0  # the v3 ticket's 16 pt sides
		_wrap(_card_body, lw)
		_wrap(_card_body_en, lw)
		_card.reset_size()
		_layout()
		_mark()
		return
	_card.custom_minimum_size.x = _card_art_w + more
	_card.reset_size()
	_layout()
	if _forced.has(String(_card.name)):
		_card.custom_minimum_size.x = _card_art_w
		var w := (_card_art_w - more) / pt - 32.0  # the v3 ticket's 16 pt sides
		_wrap(_card_body, w)
		_wrap(_card_body_en, w)
		_card.reset_size()
	_mark()


## The first button of the card showing (index `index`) is its lead: filled gold, dark words, and
## LEAD_TALL times taller than a plain button (the choice card's START RACE: the one to tap, the
## others stay plain). Call it right after `show_card`; the next card shown starts plain again. A
## later `set_card_button` keeps the lead's height and look.
func set_card_lead(index: int) -> void:
	var b := _card_buttons.get_node_or_null("button%d" % index) as Button
	if b == null:
		return
	var gold := Access.tint(ACCENT)  # colour-safe (access.gd)
	var fill := _box(gold, gold.lightened(0.35), 2.0)
	var down := _box(gold.lightened(0.3), Color.WHITE, 2.0)
	for st in ["normal", "hover", "disabled"]:
		b.add_theme_stylebox_override(st, fill)
	for st in ["pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(st, down)
	var words := b.get_child(0)
	for l in words.get_children():
		(l as Label).add_theme_color_override("font_color", LEAD_INK)
		(l as Label).add_theme_constant_override("outline_size", 0)
	b.set_meta("lead", true)
	b.custom_minimum_size.y = UiKit.BUTTON_H * pt * LEAD_TALL  # screens v3: 1.4x the 48 pt card buttons
	b.size = b.custom_minimum_size
	_card.reset_size()
	_mark()


## True while the card showing has a picture (`set_card_art`).
func card_has_art() -> bool:
	return _card_art != null


func _drop_card_art() -> void:
	if _card_art == null:
		return
	_card_art.get_parent().remove_child(_card_art)  # beside the words, or under them (`below`)
	if _card_head.get_parent() != _card_heads:
		# Home again. (Set down in the card's rows instead, it left an empty row over every later card, which
		# pushed a side card out of its place and over the car.)
		_card_head.get_parent().remove_child(_card_head)
		_card_heads.add_child(_card_head)
		_card_heads.move_child(_card_head, 0)
	_card_art.queue_free()
	_card_art = null
	_set_card_width(_card_art_w / pt)


# --- tech-debt TD-16: the card's owner ---------------------------------------------------------

## The card (or the call) showing now is `owner`'s: its buttons go to `owner.card_pressed(index)`
## and to nobody else. An activity of the kit (activity.gd) calls this right after it shows a
## card. A card nobody owns still emits `card_pressed` to every listener, as all cards did before
## the kit; the next card shown and `hide_card` clear the owner.
func own_card(owner: Object, modal := false) -> void:
	_card_owner = owner
	_card_pad_modal = modal


## True while the card showing is `owner`'s (nothing took it down or showed another in its place).
func card_is(owner: Object) -> bool:
	return _card_owner == owner and bool(_wants.get(_card, false))


## True while a card or a call is up, whoever's.
func card_showing() -> bool:
	return bool(_wants.get(_card, false))


## A button of the card was pressed: to the card's owner, or to every listener when it has none.
func _press_card(index: int) -> void:
	if _invite_up and _call_t < INVITE_GRACE:
		return
	# A call's card: the first button answers (ODBIERZ), any other turns it down (messages.gd). An invite may
	# have two that start it (fly or drive).
	messages.call_closed(index < (_invite.starts() if _invite_up else 1))
	if _card_owner != null and is_instance_valid(_card_owner):
		_card_owner.card_pressed(index)
	else:
		card_pressed.emit(index)


# --- F 2026-11-10: the phone view of an incoming call ------------------------------------------

## The incoming call as a little phone held up on the right (F 2026-11-10, a photo of a mini
## phone): a black body with rounded corners round a screen in the caller's colour, a clock and
## the camera notch at the top, the caller's face with rings going out while it rings, the name
## and "dzwoni…" beside it, what the caller is to you under them (F: the text inside the phone;
## so keep a caller's line short, about 55 letters), and the round red and green buttons with
## their words (decline on the left, answer on the right, as on a phone). Upright and narrow
## (F 2026-11-11, a sketched rectangle): in the right-hand column beside the car, above the pedals.
func _build_call_view() -> void:
	# Screens v3 (F 14 Dec, mock 4-telefon-dzwoni): an incoming call is a ticket on the right, not a
	# phone: the face, DZWONI… over the name, one line, the place it invites to as a gold chip, and
	# NIE TERAZ / ODBIERZ. The car keeps driving; the big phone opens only from its own button.
	_call_style = StyleBoxFlat.new()
	_call_style.bg_color = Color(0, 0, 0, 0)
	_call_box = HBoxContainer.new()
	_call_box.name = "call"
	_call_box.visible = false
	_card.add_child(_call_box)
	var body := PanelContainer.new()
	body.name = "phone"
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pad := StyleBoxEmpty.new()
	pad.content_margin_left = 16.0 * pt
	pad.content_margin_right = 16.0 * pt
	pad.content_margin_top = 14.0 * pt
	pad.content_margin_bottom = 14.0 * pt
	body.add_theme_stylebox_override("panel", pad)
	body.draw.connect(func() -> void: UiKit.draw_ticket_v3(body, body.size, pt))
	_call_box.add_child(body)
	_call_screen_box = body
	_call_screen = StyleBoxFlat.new()  # kept for callers that tint it; the ticket has no screen
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", roundi(9.0 * pt))
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(rows)
	_call_clock = _label(T_LABEL, INK)
	_call_clock.visible = false
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", roundi(12.0 * pt))
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows.add_child(head)
	head.add_child(_call_clock)
	_call_face = Control.new()
	_call_face.name = "face"
	_call_face.custom_minimum_size = Vector2.ONE * CALL_FACE * pt
	_call_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_call_face.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS  # 256 px drawn at ~120-170 px
	_call_face.draw.connect(func() -> void:
		_paint_face(_call_face, _card_face_tex, _card_face_letter, _card_face_accent, _call_face.size.x * 0.5, _call_t))
	head.add_child(_call_face)
	var who := VBoxContainer.new()
	who.add_theme_constant_override("separation", 0)
	who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	who.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	who.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(who)
	_call_status = _label(T_LABEL, SUB)
	_call_status.add_theme_font_override("font", UiKit.caps_font(600, 1.3, pt))
	_call_status.uppercase = true
	who.add_child(_call_status)
	_call_name = _label(21.0, INK)
	_call_name.add_theme_font_override("font", UiKit.font_for(600))
	who.add_child(_call_name)
	_call_about = _label(14.5, INK)
	rows.add_child(_call_about)
	_call_place_row = HBoxContainer.new()
	_call_place_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows.add_child(_call_place_row)
	_call_place = _label(T_LABEL + 1.5, UiKit.GOLD)
	_call_place.add_theme_font_override("font", UiKit.font_for(600))
	var chip := UiKit.box(UiKit.GOLD_TINT, Color(UiKit.GOLD, 0.45), pt, UiKit.R_PILL, 1.0, 0.0)
	chip.content_margin_left = 11.0 * pt
	chip.content_margin_right = 11.0 * pt
	chip.content_margin_top = 5.0 * pt
	chip.content_margin_bottom = 5.0 * pt
	_call_place.add_theme_stylebox_override("normal", chip)
	_call_place_row.add_child(_call_place)
	_call_buttons = HBoxContainer.new()
	_call_buttons.add_theme_constant_override("separation", roundi(8.0 * pt))
	rows.add_child(_call_buttons)


## The phone's own width (points): as wide as the column beside the car allows, at most CALL_W.
func _call_base() -> float:
	return minf(side_card_width(), CALL_W_SHORT if _safe.size.y / pt < 400.0 else CALL_W)


## The phone `w` points wide (0: its own width), its screen's words to match.
func _set_call_width(w := 0.0) -> void:
	if w <= 0.0:
		w = _call_base()
	_call_w = w
	_call_screen_box.custom_minimum_size.x = w * pt
	# Mock 4 is drawn for the 440 pt tall phone; on a 390 pt one (and shorter) the ticket keeps its
	# parts but tightens (check_call_cards: the call never covers the car or a control).
	var short := _safe.size.y / pt < 400.0
	var face := CALL_FACE_SHORT if short else CALL_FACE
	var pad := _call_screen_box.get_theme_stylebox("panel") as StyleBoxEmpty
	if pad != null:
		pad.content_margin_left = (12.0 if short else 16.0) * pt
		pad.content_margin_right = pad.content_margin_left
		pad.content_margin_top = (9.0 if short else 14.0) * pt
		pad.content_margin_bottom = pad.content_margin_top
	var rows := _call_screen_box.get_child(0) as VBoxContainer if _call_screen_box.get_child_count() > 0 else null
	if rows != null:
		rows.add_theme_constant_override("separation", roundi((5.0 if short else 9.0) * pt))
	_call_face.custom_minimum_size = Vector2.ONE * face * pt
	_call_name.add_theme_font_size_override("font_size", _px(18.0 if short else 21.0))
	var inner := w - (24.0 if short else 32.0)  # the ticket's sides
	_wrap(_call_about, inner)
	_wrap(_call_name, inner - face - 12.0)
	_card.custom_minimum_size.x = 0.0
	for l: Label in [_call_about, _call_name]:
		l.update_minimum_size()
	_card.reset_size()


## The card's slot cleared for a new call or invite.
func _open_call(origin: Messages.CallOrigin) -> void:
	_leave_welcome()
	coach_off(DRIVE_LESSON)
	_close_history()
	_card.hide()  # the previous card's placement cannot expose a new call
	_card_scrim.set_meta("on", false)  # a dimmed receipt's flag must not dim the call (code review 18 Dec)
	_card_scrim.visible = false
	_card_owner = null  # as show_card: a new call is nobody's until own_card
	_card_optional = false
	_card_pad_index = -1
	_set_card_x(-1)
	_call_origin = origin
	messages.call_rang(true, origin)


## A quest's invite in the call's slot (invite_card.gd): `what` is the activity's `_poster`. It counts as a ringing call for
## everything else (`call_visible`, the pacing, the owner); its start buttons press 0 (and 1), the × the one after them.
func show_invite(what: Dictionary, origin := Messages.CallOrigin.AUTO) -> void:
	_open_call(origin)
	if _invite == null:
		_invite = InviteCard.new()
		_invite.pressed.connect(_press_card)
		_card.add_child(_invite)
	_set_call_mode(true, true)
	_card_side = true
	_card_bottom = false
	_call_t = 0.0
	_invite.fill(what, pt)
	_lay_invite(Access.text_scale, false)
	_show(_card, true)
	hide_pill()
	_mark()


func _lay_invite(k: float, compact: bool) -> void:
	_invite.lay(minf(side_card_width(), InviteCard.WIDTH), k, _safe.size.y / pt < 400.0, compact)
	_card.custom_minimum_size.x = 0.0
	_card.reset_size()


## An incoming call in the phone view, in the right-hand column beside the car like the side
## card: `who` the caller's name ("Stas", "+33 · Claire"; "POLISH|ENGLISH" when it differs),
## `about` what they are to you. The
## buttons are [answer, decline] ("ODBIERZ|ANSWER", "ODRZUĆ|DECLINE" by default) and press as
## the card's 0 and 1 (card_pressed), so a caller only swaps show_side_card for this. `face`
## names the portrait (Portraits.face; default: `who`); without art, the initial on a disc.
func show_call(who: String, about: String, accent: Color, about_en := "", face := "",
		buttons := PackedStringArray(["ODBIERZ|ANSWER", "NIE TERAZ|NOT NOW"]),
		origin := Messages.CallOrigin.AUTO) -> void:
	accent = Access.tint(accent)  # colour-safe (access.gd)
	_open_call(origin)
	_call_who = who
	_call_words = PackedStringArray([about, about_en])
	_call_face_id = face
	_card_face_accent = accent
	_set_call_mode(true)
	_card_side = true
	_card_bottom = false
	_set_call_width()
	_call_t = 0.0
	_ring_wait = 0.0
	_call_clock.text = _clock_text()
	for b in _call_buttons.get_children():
		_call_buttons.remove_child(b)
		b.queue_free()
	# Decline on the left, answer on the right; the node names keep the card's indices.
	for i: int in [1, 0]:
		if i < buttons.size():
			_call_button(i, buttons[i].split("|"))
	_label_call()
	_card.reset_size()
	_show(_card, true)
	hide_pill()
	_mark()


func _label_call() -> void:
	var who := _call_who
	if "|" in who:
		who = Lang.pick(who.get_slice("|", 0), who.get_slice("|", 1))
	_set_face(_call_face_id if _call_face_id != "" else who, _card_face_accent)
	_call_status.text = Lang.pick("dzwoni…", "calling…")
	_call_name.text = who
	var about := Lang.pick(_call_words[0], _call_words[1])
	# The questline it invites to (activity.gd's last line, QuestBook "invite") goes on the chip.
	var place := ""
	var lines := about.split("\n")
	var pattern: Array = QuestBook.fmt("invite", ["\u0001"])
	var invite := Lang.pick(str(pattern[0]), str(pattern[1])).get_slice("\u0001", 0)
	if lines.size() > 0 and invite != "" and lines[-1].begins_with(invite):
		place = lines[-1].substr(invite.length()).strip_edges()
		lines.remove_at(lines.size() - 1)
		about = "\n".join(lines)
	_call_place.text = place
	_call_place_row.visible = place != ""
	_call_about.text = about
	_call_about_full = about
	_call_about.visible = about != ""
	for b: Button in _call_buttons.get_children():
		var words: PackedStringArray = b.get_meta("call_words")
		var word := Lang.pick(words[0], words[1] if words.size() > 1 else "")
		b.text = word
		b.tooltip_text = word
		b.accessibility_name = word


## The phone's clock: the game's time, as the map's (the device's without a game, a check's HUD).
func _clock_text() -> String:
	if not local_clock.is_valid():
		return Time.get_time_string_from_system().substr(0, 5)
	var m := posmod(floori(float(local_clock.call()["hour"]) * 60.0), 24 * 60)
	return "%02d:%02d" % [m / 60, m % 60]


## True while the phone view is the card showing (the checks and the shots read it).
func call_showing() -> bool:
	return _call_mode and bool(_wants.get(_card, false))


## The requested phone view has been placed and is available to the player.
func call_visible() -> bool:
	return call_showing() and _card_actionable() and not alone_now()


## Screens v3: one kit button on the call ticket, 48 pt tall: the answer gold and wider (1.4:1).
func _call_button(index: int, words: PackedStringArray) -> void:
	var answer := index == 0
	var b := Button.new()
	b.name = "button%d" % index
	b.focus_mode = Control.FOCUS_NONE
	b.set_meta("call_words", words)
	b.custom_minimum_size.y = UiKit.BUTTON_H * pt
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_stretch_ratio = 1.4 if answer else 1.0
	UiKit.style_button(b, UiKit.Kind.PRIMARY if answer else UiKit.Kind.SECONDARY, pt, UiKit.T_META)
	b.add_theme_font_override("font", UiKit.font_for(600))
	b.pressed.connect(func(): _press_card(index))
	_call_buttons.add_child(b)


## The caller's face for the next card: the portrait if there is one, else the initial.
## A card's speaker (activity.gd `card_face`): their face or initial before the title.
func set_card_face(who: String, accent: Color) -> void:
	_set_face(who, accent)
	_card.reset_size()
	_mark()


func _set_face(who: String, accent: Color) -> void:
	_card_face_tex = Portraits.face(who) if who != "" else null
	_card_face_letter = Portraits.initial(who)
	_card_face_accent = accent
	_card_face.visible = who != ""
	_card_face.queue_redraw()
	_call_face.queue_redraw()


## The phone view or the card's own rows, and the panel's look to match.
func _set_call_mode(on: bool, invite := false) -> void:
	_call_mode = on
	_invite_up = on and invite
	_call_box.visible = on and not invite
	if _invite != null:
		_invite.visible = _invite_up
	_card_rows.visible = not on
	_card.add_theme_stylebox_override("panel", _call_style if on else _card_style)


## A round face of radius `r` in `c`'s middle: the portrait cut to a circle, or the initial on a
## disc in the accent; a ring in the accent round it. `t` >= 0: ringing for t s, two rings go out.
func _paint_face(c: Control, tex: Texture2D, letter: String, accent: Color, r: float, t: float) -> void:
	var mid := c.size * 0.5
	if t >= 0.0:
		for k in 2:
			var f := fmod(t * 0.9 + k * 0.5, 1.0)
			c.draw_arc(mid, r * (1.0 + 0.4 * f), 0.0, TAU, 48, Color(accent, 0.6 * (1.0 - f)), 2.0 * pt, true)
	Portraits.paint(c, mid, r, tex, letter, accent, maxf(1.5, 2.0 * pt))


## Preserve a final house token (including 47/49 or 136A) when the street needs shortening.
func _objective(text: String, badge: String) -> String:
	var font := _status_title.get_theme_font("font")
	var fs := _px(UiKit.T_HINT * Access.text_scale)
	var prefix := badge + "  " if badge != "" else ""
	var full := prefix + text
	var w := _status_title.size.x
	# Keyed on the width and size too: a text-size or layout change must re-fit the same words.
	var key := "%s|%d|%d" % [full, roundi(w), fs]
	if key == _last_objective:
		return _status_title.text
	_last_objective = key
	# A long place name gets smaller, down to the body size, before it loses letters: "Pawilon
	# Świętokr…" hid the half of the name that tells where to go (UI critique 2026-12-21).
	var least := _px(UiKit.T_BODY * Access.text_scale)
	while fs > least and font.get_string_size(full, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w:
		fs -= 1
	_status_title.add_theme_font_size_override("font_size", fs)
	if font.get_string_size(full, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= w:
		return full
	var number := _house.search(text)
	var tail := "…" + (number.get_string() if number != null else "")
	var lo := 0
	var hi := number.get_start() if number != null else text.length()
	while lo < hi:
		var mid := ceili((lo + hi) * 0.5)
		if font.get_string_size(prefix + text.left(mid) + tail, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= w:
			lo = mid
		else:
			hi = mid - 1
	return prefix + text.left(lo).strip_edges() + tail


## All three distance displays use the same rounded metres and the mission field's font.
func distance_text(metres: int) -> String:
	var word := "%d m" % metres
	var font := _status_distance.get_theme_font("font")
	var fs := _status_distance.get_theme_font_size("font_size")
	if font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > _status_distance.size.x:
		return "%.1f km" % (metres / 1000.0) if metres < 10000 else "%d km" % roundi(metres / 1000.0)
	return word


## Update an already-published legacy distance for the matching mission.
func status_metres(owner: int, metres: int, goal: Vector2) -> String:
	var word := distance_text(metres)
	if _status_direct_m >= 0 and is_same(owner, _status_facts.get("owner")) and goal == _status_facts.get("goal", goal):
		_status_distance.text = word
		_status_facts["distance"] = word
		_status_facts["metres"] = metres
	return word


## Adapt legacy publishers and keep the original facts accessible during a blocking choice.
func show_status(title: String, clock: String, distance: String, hint: String, progress: float, accent: Color,
		badge := "", icons := {}, hint_en := "", chase := false, facts := {}) -> void:
	var owner: Variant = facts.get("owner", title)
	if not is_same(_status_facts.get("owner"), owner) or not is_same(_status_facts.get("job"), facts.get("job")):
		_arm_abort(0.0)
		_status_hint = ""
		_hint_key = ""
		_hint_left = 0.0
		_hints_read.clear()
		messages.withdraw("status_hint")
	_status_chase = chase
	var action := Lang.pick(hint, hint_en)
	var tip_text := action if facts.get("tip_row", false) else ""
	if _status_tip.text != tip_text:
		_status_tip.text = tip_text
		_status_tip.visible = tip_text != ""
		_size_status_tip()
	title = Lang.title(title)
	var objective := str(facts.get("address", title.get_slice(" → ", 1) if " → " in title else title))
	if action != "" and (facts.get("urgent", false) or (chase and clock == "" and not facts.has("address"))):
		objective = str(facts.get("cue", action))
	_status_title.text = _objective(objective, badge)
	_status_direct_label = distance
	_status_direct_m = distance.to_int() if distance.ends_with(" m") and distance.trim_suffix(" m").is_valid_int() else -1
	var state := str(facts.get("state", clock))
	if icons.has("jars"):
		state = "%d/%d" % icons.jars
	_status_clock.text = state
	var heat := icons.has("heat")
	var colour := Access.tint(UiKit.HEAT if heat else accent)
	_status_clock.add_theme_color_override("font_color", colour if heat else UiKit.SECONDARY_INK)
	var fill := clampf(float(icons.get("heat", progress)), 0.0, 1.0)
	_status_track.visible = heat or icons.has("jars") or progress > 0.0
	_status_bar.visible = fill > 0.0
	(_status_bar.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = colour
	_status_bar.size = Vector2(_status_track.size.x * fill, _status_track.size.y)
	_status_facts = facts.duplicate()
	_status_facts.merge(icons, true)
	_status_facts.merge({"owner": owner, "title": title, "objective": objective, "clock": clock,
			"hint": action, "badge": badge, "progress": progress, "state": state}, true)
	_status_abort.visible = not guided and bool(facts.get("abortable", true))
	_refresh_status_distance()
	_show(_status, true)
	if _status_hint != action:
		if _toast_item.get("id") == "status_hint" and _hint_left <= HINT_HOLD:
			_hints_read[_hint_key] = true
		_status_hint = action
		var shape := _hint_shape(action)
		if shape == _hint_key:
			_retext_status_hint(hint, hint_en)
		else:
			messages.withdraw("status_hint")
			_hint_key = shape
			_hint_left = Chatter.read_time(action) + HINT_HOLD if action != "" else 0.0
			if action != "" and action != objective and tip_text == "" and facts.get("explain", true) and not _hints_read.has(shape):
				_sync_messages()
				messages.request({"channel": "toast", "priority": Messages.QUEST_LINE, "id": "status_hint",
						"text_pl": hint, "text_en": hint_en, "expires": _hint_left})


## Szprotka v2 updates the live clock and progress between changes to the status text.
## A displaced owner must republish its full status.
func update_boat_status(owner: int, clock: String, progress: float) -> bool:
	if not is_same(_status_facts.get("owner"), owner):
		return false
	if _status_clock.text != clock:
		_status_clock.text = clock
		_status_facts["clock"] = clock
		_status_facts["state"] = clock
	var fill := clampf(progress, 0.0, 1.0)
	_status_track.visible = progress > 0.0
	_status_bar.visible = fill > 0.0
	_status_bar.size.x = _status_track.size.x * fill
	_status_facts["progress"] = progress
	return true


## Night meet A4 (21 Dec): a hint that changed only in its numbers (the gap line's metres, a
## countdown) keeps its toast and timing, as `_hint_shape` decides, but the shown words follow the
## numbers in place, so the metres on screen are never stale.
func _retext_status_hint(pl: String, en: String) -> void:
	if _toast_item.get("id", "") != "status_hint" or not _toast_box.visible:
		return
	_toast_item["text_pl"] = pl
	_toast_item["text_en"] = en
	_toast.text = Lang.pick(pl, en)
	_toast_box.reset_size()


## A copy keeps Pause read-only even while status is covered.
func status_now() -> Dictionary:
	if _status_facts.is_empty():
		return {}
	var out := _status_facts.duplicate(true)
	var sub := PackedStringArray()
	for key: String in ["hint", "clock", "distance"]:
		if out[key] != "":
			sub.append(str(out[key]).replace("\n", " "))
	out["sub"] = " · ".join(sub)
	return out


func hide_status() -> void:
	_status_facts.clear()
	_status_hint = ""
	_hint_left = 0.0
	messages.withdraw("status_hint")
	_show(_status, false)
	_hint_key = ""  # the next quest's first hint shows
	_hints_read.clear()
	_arm_abort(0.0)  # a ✕ armed for one run never drops the next


## The status line's ✕ (Astra critique #20, 2026-12-04; GDD §7 "✕ asks once"): one tap dropped
## the run at once, so a thumb that slid onto it lost a chapter. Now the first tap arms it (red, and
## the row beside it says to tap again) and only a second tap within ABORT_CONFIRM_S emits `abort_pressed`;
## an armed ✕ that waits longer goes back to plain. True when this tap dropped the run. The full
## map's quit has its own two taps (full_map.gd) and emits the signal itself (main.gd `_quit_quest`).
func press_abort() -> bool:
	if _abort_armed > 0.0:
		_arm_abort(0.0)
		abort_pressed.emit()
		return true
	_arm_abort(ABORT_CONFIRM_S)
	return false


## True while the ✕ waits for its second tap.
func abort_armed() -> bool:
	return _abort_armed > 0.0


func _arm_abort(secs: float) -> void:
	_abort_armed = secs
	if _status_ask != null:
		_status_ask.visible = secs > 0.0
		_status_ask_words.text = Lang.pick("Dotknij ✕ jeszcze raz, żeby przerwać", "Tap ✕ again to quit")
	if _status_abort != null:
		_status_abort.modulate = ABORT_ARMED_TINT if secs > 0.0 else Color.WHITE


## The button that challenges the rival in front (key L does the same). The message director
## (F 2026-11-11: "make the start chase button understandable, a call to action, not just text"):
## a big button in the racer's colour with a chequered flag, the challenge (`text`, `gloss` its
## English) over what to do (`sub`, `sub_en`), popping in and breathing while it is up.
func show_challenge(text: String, accent: Color, gloss := "flash your lights to race (L)", sub := "", sub_en := "") -> void:
	accent = Access.tint(accent)  # colour-safe (access.gd)
	_set_cta(Lang.pick(text, gloss), Lang.pick(sub, sub_en), accent)
	if not bool(_wants.get(_challenge, false)):
		_cta_t = 0.0  # the pop
	_show(_challenge, true)


func hide_challenge() -> void:
	_show(_challenge, false)


## The game telling you something (sound engine plan step 1): one interface sound of Sfx.UI's
## feedback set, by meaning: "count" and "go" (a start), "checkpoint" (a ring or bridge passed),
## "win" and "fail" (a result), "tick" (a clock's last seconds, `tick_clock`), "step" (a note: a
## step, a chapter, a find), "offer" (a job on a card), "ping" (the next place of a run). The one
## place an activity sounds its feedback, so a check's HUD (fakes.gd) hears it too.
## `hush` (the drag's focus) quiets words, not these: the drag's lights and result still sound.
func cue(n: String) -> void:
	Sfx.ui(n)


## The whole second a run's clock showed last in its final TICK_FROM s (-1 above them).
var _tick_at := -1
const TICK_FROM := 10


## A run's clock that counts down, `left` seconds to go (each frame): a "tick" as each of its
## last TICK_FROM whole seconds starts.
func tick_clock(left: float) -> void:
	var s := ceili(left)
	if s > TICK_FROM or left <= 0.0:
		_tick_at = -1
		return
	if s != _tick_at:
		_tick_at = s
		cue("tick")


## A big line across the middle of the screen: the race countdown.
func show_banner(text: String, colour: Color) -> void:
	banner_serial += 1
	coach_off(DRIVE_LESSON)
	colour = Access.tint(colour)  # colour-safe (access.gd)
	if _banner.text != text:
		_banner.text = text
		_mark()
	_banner.add_theme_color_override("font_color", colour)
	_show(_banner, true)


func hide_banner() -> void:
	_show(_banner, false)


## Coloured dots on the minimap (the rivals), in map coordinates.
func set_minimap_dots(points: PackedVector2Array, colours: PackedColorArray) -> void:
	_mini_dots = points
	_mini_dot_colours = colours


## A quest's racers on the minimap (street_meet.gd, F 2026-11-08: "the other racers don't show on
## the map"): a little bigger than the rivals' dots, pinned to the rim when out of reach so the
## pack's direction always shows. Empty arrays clear them.
func set_quest_dots(points: PackedVector2Array, colours: PackedColorArray) -> void:
	_quest_dots = points
	_quest_dot_colours = colours


## Smallest dot radius of a quest racer on the minimap, in points (playtest 20 Dec: 2.7 pt was lost
## among the other dots). check_hud asserts the mark never gets smaller.
const QUEST_DOT := 4.2

## Where a quest racer's mark goes on a minimap of `radius` (r = offset from the centre, already
## rotated, in pixels): inside the reach as is, else pinned inside the rim with `pinned` true and
## `dir` the way on to the racer (the arrow). `radius` is the dot's own size in pixels.
static func quest_mark(r: Vector2, radius: float, pt: float) -> Dictionary:
	var reach := radius - 11.0 * pt
	var pinned := r.length() > reach
	var dir := r.normalized() if r.length() > 0.001 else Vector2.UP
	return {"at": r.limit_length(reach), "pinned": pinned, "dir": dir, "radius": QUEST_DOT * pt}


## A quest's racers on the full map too (F 21 Dec, Nocny spot: "the rivals don't show on the map"):
## a racer at screen point `p` inside `inner` is drawn there at QUEST_DOT_FULL pt; off the screen it
## waits on the edge of `inner`, smaller, on the way to it (like the main line's star).
static func full_quest_mark(p: Vector2, inner: Rect2, pt: float) -> Dictionary:
	var on := inner.has_point(p)
	return {"at": p if on else p.clamp(inner.position, inner.end), "edge": not on,
			"radius": (QUEST_DOT_FULL if on else QUEST_DOT) * pt}


## Radius of a quest racer on the full map, in points (bigger than the minimap's QUEST_DOT).
const QUEST_DOT_FULL := 7.0


## The quest racers last given to set_quest_dots, for the full map (map coordinates).
func quest_dots() -> Dictionary:
	return {"at": _quest_dots, "colour": _quest_dot_colours}


# --- every frame -----------------------------------------------------------------------------

## RADIO held RADIO_HOLD s skips once per press (called every frame with the time; a check can
## call it with its own clock).
func radio_hold_tick(now_ms: int) -> void:
	if not _skip_button.disabled and _radio_down_ms >= 0 and not _radio_skipped and now_ms - _radio_down_ms >= int(RADIO_HOLD * 1000.0):
		_radio_skipped = true
		radio_skip_pressed.emit()


func _process(dt: float) -> void:
	var t0 := Time.get_ticks_usec()
	_frame(dt)
	if _alone != null and alone_now():
		_alone_enforce()
	spent_usec += Time.get_ticks_usec() - t0


func _frame(dt: float) -> void:
	if _radar_flash > 0.0:
		_radar_flash = maxf(0.0, _radar_flash - dt)
		var tint := 1.0 if Access.calm and _radar_flash > 0.0 else minf(1.0, _radar_flash / 0.45)
		_speed_plate.border_color = UiKit.LINE2.lerp(ACCENT, tint)
		if _radar_flash == 0.0:
			_speed_plate.set_border_width_all(maxi(1, roundi(pt)))
	# The pause owner covers the HUD. All three reading clocks and their queues see the same time.
	var covered := get_tree().paused or not visible
	var reading_dt := 0.0 if covered or _history_panel != null else dt
	if _view_time > 0.0:
		_view_time -= reading_dt
		if _view_time <= 0.0 or not view_available() or (_view_choice < 0 and not view_hint_ready()):
			end_view_hint()
		elif _view_choice >= 0 and not Access.calm:
			_view_plate.modulate.a = minf(1.0, _view_time * 5.0)
	_messages_tick(reading_dt, covered)
	if _lesson_index >= 0:
		var show_lesson := lesson_allowed() and _coach_ticket.visible
		_coach_ticket.visible = show_lesson
		_lesson_fx.visible = show_lesson
		if show_lesson:
			_lesson_fx.queue_redraw()
		elif lesson_allowed():
			_mark()
	if not covered and not _dirty and (_coach_box.has_area() or (_card_optional and _card.visible)):
		var ticket := _coach_box if _coach_box.has_area() else _card.get_rect()
		var clearance := ticket.grow((_coach_gap if _coach_box.has_area() else GAP) * pt)
		if keep_clear_rects().any(func(r: Rect2) -> bool: return clearance.intersects(r)):
			_mark()
	if _stick_index != -1 and Time.get_ticks_msec() - _stick_down_ms <= int(STRIP_KNOB_GROW) + 20:
		_pad.queue_redraw()  # the slider loop: the knob grows over its first frames
	# The drag's shift button took GAZ's place: the gas stays down while it is up.
	if _gas_on_pill():
		gas = true
		_auto_gas = true
	elif _auto_gas:
		_auto_gas = false
		gas = _gas_index >= 0
	radio_hold_tick(Time.get_ticks_msec())
	var ring_visible := call_visible()
	if ring_visible:
		if _invite_up:
			if _call_t == 0.0:
				cue("offer")
			_invite.tick(dt)
		_call_t += dt
		_call_face.queue_redraw()
	# The ringtone while the phone view rings (and not a moment after it is answered or gone).
	# Not under a paused screen (the map, settings, the garage card): the call waits there unseen,
	# its ring-out timer stopped, so it would ring every 2.6 s for as long as the screen stays open.
	if ring_visible and not _invite_up and (_call_origin != Messages.CallOrigin.PLAYER or _call_t < PLAYER_RING_S):
		_ringing = true
		_ring_wait -= dt
		if _ring_wait <= 0.0:
			Sfx.ui("ring")
			_ring_wait = RING_EVERY
	elif _ringing:
		_ringing = false
		Sfx.ui_stop("ring")
	if _abort_armed > 0.0:
		_abort_armed -= dt
		if _abort_armed <= 0.0:
			_arm_abort(0.0)
	if reading_dt > 0.0 and _toast_left > 0.0 and _toast_box.visible:
		messages.displayed(_toast_item)
		_toast_age += reading_dt
		_toast_left -= reading_dt
		_toast_box.modulate.a = clampf(_toast_left / Messages.TOAST_FADE, 0.0, 1.0)
		if _toast_left <= 0.0:
			messages.complete(_toast_item)
	if reading_dt > 0.0 and _ticker_left > 0.0 and _ticker.visible:
		# (A ticker waiting for room keeps its time.)
		_ticker_left -= reading_dt
		# Slide in over the first 0.3 s, out over the last 0.4 s.
		var slide := maxf(clampf((_ticker_left - (_ticker_hold - 0.3)) / 0.3, 0.0, 1.0), clampf(1.0 - _ticker_left / 0.4, 0.0, 1.0))
		_slide_ticker(0.0 if _ticker_item.get("persistent", false) else slide * slide)
		# Admission alone may leave a caption waiting for room, transparent or under a menu.
		if _ticker.modulate.a > 0.0:
			messages.displayed(_ticker_item)
		if _ticker_on_shown.is_valid() and _ticker.modulate.a > 0.0:
			var shown := _ticker_on_shown
			_ticker_on_shown = Callable()
			shown.call()
		if _ticker_left <= 0.0:
			messages.complete(_ticker_item)
	_quiet_tick(dt)
	if _wallet_flash > 0.0:
		_wallet_flash -= dt
		if _wallet_flash <= 0.0:
			_mark()  # back to the total: the wallet's width may change
		_wallet.queue_redraw()
	if _goal_left > 0.0:
		_goal_left -= dt
		if _goal_left <= 0.0:
			_mark()
			_wallet.queue_redraw()
	if reading_dt > 0.0 and _note_left > 0.0 and _note.visible:
		if _note_item.get("persistent", false):
			_note.modulate.a = 1.0
		else:
			_note_left -= reading_dt
			_note.modulate.a = clampf(_note_left / 0.6, 0.0, 1.0) * clampf((_note_hold - _note_left) / 0.25, 0.0, 1.0)
		if _note.modulate.a > 0.0:
			messages.displayed(_note_item)
		if _note_left <= 0.0:
			messages.complete(_note_item)
	if reading_dt > 0.0 and _info_left > 0.0 and _info_card.visible:
		_info_left -= reading_dt
		_info_card.modulate.a = clampf(_info_left / 0.6, 0.0, 1.0) * clampf((INFO_S - _info_left) / 0.25, 0.0, 1.0)
		if _info_card.modulate.a > 0.0:
			messages.displayed(_info_item)
		if _info_left <= 0.0:
			messages.complete(_info_item)
	if _finger:
		_finger_t += dt
		_pad.queue_redraw()
	if _spot != "":
		_spot_t += reading_dt
		var alpha := _coach_alpha()
		if alpha != _coach_ticket.modulate.a:
			_coach_ticket.modulate.a = alpha
			_pad.queue_redraw()
		if reading_dt > 0.0 and _coach_ticket.is_visible_in_tree() and alpha > 0.0:
			messages.displayed(_spot_item)
		if _spot_t >= _spot_life:
			messages.complete(_spot_item)
	if _pill.visible:
		# The context button breathes so a call that came in is noticed.
		_pill_t += dt
		_pill.modulate.a = 0.78 + 0.22 * cos(_pill_t * 4.0)
	if _koguty_mode >= 2:
		# Loop 3g-1: the searching roosters and a warning's outline blink.
		_koguty_t += dt
		_police_fx.queue_redraw()
		if _koguty_mode == 3 and _koguty_t > 2.0:
			set_koguty(0, 0)
	# A panel whose text grew or shrank since it was placed: lay out again.
	if not _dirty:
		for c in _floating:
			if c.visible and c.get_combined_minimum_size() != (_placed.get(c, Rect2()) as Rect2).size:
				_mark()
				break


## In the helicopter the brake gives way to climb and sink pads, and the vehicle button offers
## the car back.
func set_flying(on: bool) -> void:
	flying = on
	messages.set_airborne(on)
	_refresh_nav_distance()
	_drop_arrows()
	set_vehicle_shown(vehicle_shown)
	((_vehicle_button.get_child(0)) as TextureRect).texture = load("res://art/ui/car.png" if on else "res://art/ui/heli.png")
	_vehicle_button.queue_redraw()
	brake = false
	_brake_index = -1
	_brake_more.clear()
	gas = false
	_gas_index = -1
	_gas_more.clear()
	climb = 0.0
	_climb_index = -1
	_pad.queue_redraw()
	_mark()


func set_guided(on: bool) -> void:
	guided = on
	if _status_abort != null:
		_status_abort.visible = not on and bool(_status_facts.get("abortable", true))
	climb = 0.0
	_climb_index = -1
	_pad.queue_redraw()


## The ▲ ▼ pads are on the screen (drawn, touched and kept clear of).
func _climb_pads() -> bool:
	return flying and not guided and not touch_off


## The speech bubbles (bubbles.gd): above the target pointer, below the panels. PT-10: the
## pointer used to draw over every bubble and the banner.
func add_speech(b: Bubbles) -> void:
	speech = b
	b.street_hud = self
	b.messages = messages
	b.sync_messages = _sync_messages
	add_child(b)
	move_child(b, 1)
	move_child(_overlay, 1)


## Publish the target's direct distance with the marker already set for this leg.
func set_target(at: Vector2, label: String, colour: Color, show: bool, metres := -1) -> void:
	_admit_waiting_route()
	var goal := markers.destination
	var generation := markers.target_generation if goal.is_finite() else 0
	var changed := label != _target_direct_label or generation != _target_generation or goal != _target_goal
	if generation != _target_generation:
		_turn_alpha = 0.0
		_turn_fallback = false
		_cue_junction = Vector2.INF
		_entrance_alpha = 0.0
		messages.set_nav_turn_busy(false)
	if show or _target_visible:
		_overlay.queue_redraw()
	_target_visible = show
	_target_at = at
	_target_colour = Access.tint(colour)
	_target_generation = generation
	_target_goal = goal
	_target_direct_label = label
	_target_direct_m = metres
	_refresh_nav_distance(changed)


## A single rounded distance feeds the arrow and any status bound to the same leg.
func _refresh_nav_distance(force := false) -> void:
	var metres := _target_direct_m
	if metres >= 0 and Access.arrow == Access.ARROW_ROUTE and not flying and _guide_road_m >= 0.0 \
			and _guide_generation == _target_generation and _guide_goal == _target_goal:
		metres = roundi(_guide_road_m)
	if not force and metres == _nav_metres and Access.arrow == _nav_mode:
		return
	_nav_metres = metres
	_nav_mode = Access.arrow
	_target_label = _distance_text(_target_direct_label, metres)
	_refresh_status_distance()


func _refresh_status_distance() -> void:
	if _status_facts.is_empty():
		return
	var metres := _status_direct_m
	var goal: Vector3 = _status_facts.get("nav_goal", Vector3.INF)
	if metres >= 0 and _nav_metres >= 0 and goal.is_finite() \
			and markers.matches_leg(_target_generation, goal, _status_facts.get("nav_source", "")):
		metres = _nav_metres
	var distance := distance_text(metres) if metres >= 0 else _status_direct_label
	if _status_distance.text != distance:
		_status_distance.text = distance
	_status_facts["distance"] = distance
	if metres >= 0:
		_status_facts["metres"] = metres


## Replace the supplied distance suffix while keeping labels such as "KEBAB 36 m" intact.
func _distance_text(label: String, metres: int) -> String:
	if metres < 0:
		return label
	var direct := "%d m" % _target_direct_m
	return label.trim_suffix(direct) + distance_text(metres) if label == direct or label.ends_with(" " + direct) else label


## The slowest turn of the road arrow (rad/s): it swings, it never jumps (but for a new goal or a tow).
const GUIDE_SLEW := PI
## Opacity of the full-size edge arrow between turns while on the route.
const GUIDE_QUIET_ALPHA := 0.8


## The road arrow (target_route.gd, every frame): `dir` the guide's way on the screen (ok false: no
## road route, the arrow points straight at the target), whether the car is on the route, the road
## metres left (-1: none), the turn hint (side -1/+1, 0 none; the second turn's side; the street, ""
## unnamed; the roundabout's exit, 0 none); `jump` turns the arrow at once (a new goal, a tow).
## `turn_m` is the road distance to the hinted junction (-1: no hint). `junction` stays set until
## the route has cleared the turn, including when the hint itself has faded or the car is steering.
func set_guide(ok: bool, dir: Vector2, on_route: bool, road_m: float, side: int, _then: int, street: String, exit: int,
		dt: float, jump := false, turn_m: float = -1.0, car_screen := Vector2.INF,
		near_lane := false, junction := Vector2.INF, generation := -1, roof := Vector2.INF, inside := false) -> void:
	_guide_generation = _target_generation if generation < 0 else generation
	_guide_goal = markers.destination
	var want := dir.angle()
	if ok and (jump or not _guide_ok):
		_guide_angle = want
	elif ok:
		_guide_angle = rotate_toward(_guide_angle, want, GUIDE_SLEW * dt)
	_guide_ok = ok
	_guide_quiet = move_toward(_guide_quiet, 1.0 if ok and on_route else 0.0, dt * 2.5)
	_guide_road_m = road_m if is_finite(road_m) else -1.0
	_refresh_nav_distance()
	_guide_on_road = on_route and near_lane
	var entered_cabin := inside and not _nav_inside
	var left_lens := (_nav_inside or _nav_roof.is_finite()) and not inside and not roof.is_finite()
	_nav_roof = roof
	_nav_inside = inside
	if car_screen.is_finite():
		set_nav_car_screen(car_screen)
		if _street_speech and not _inside_view:
			var rear := street_car_clear()
			if _rear_line_moved(_toast_box, rear) or _rear_line_moved(_note, rear) \
					or _rear_line_moved(_info_card, rear) or _rear_line_moved(_ticker, rear):
				_mark()
	var route_look := _road_arrow()
	var hide_m := 0.0 if Access.nav_hints == Access.Hints.CLEAR else TURN_HIDE_M
	var anchor := roof if roof.is_finite() else car_screen
	var has_turn := route_look and _target_visible and _guide_on_road and (inside or _safe.has_point(anchor)) \
			and turn_m >= 0.0 and (side != 0 or exit > 0)
	var show_turn := has_turn and turn_m >= hide_m
	# The cue by the car stands in for a hidden street name close to the turn, and all the way round a
	# roundabout, whose distance stays 0 from entry to exit (F 2026-12-14: under the viaduct over
	# Rondo Czterdziestolatka the deck hid the exit's name and nothing showed the way).
	_turn_fallback = has_turn and (turn_m > 0.0 or exit > 0) and not show_turn
	var same_turn := not jump and not left_lens and _cue_junction == junction
	_cue_junction = junction if route_look and _target_visible and (show_turn or same_turn) else Vector2.INF
	messages.set_nav_turn_busy(_cue_junction.is_finite())
	var was_showing := _turn_alpha > 0.0
	# Clear's cue sits in the top row where the radio caption shows: a caption up when the cue
	# starts fades out (new ones already wait for the turn, messages.gd `hold_for_turn`).
	var top_cue := inside or (Access.nav_hints == Access.Hints.CLEAR and not roof.is_finite())
	if show_turn and top_cue and (entered_cabin or not was_showing):
		ticker_out()
	if jump or flying or Access.arrow != Access.ARROW_ROUTE or (left_lens and not has_turn):
		_turn_alpha = 0.0
	if has_turn:
		_hint_side = side
		_hint_street = street
		_hint_exit = exit
		_hint_turn_m = roundi(turn_m / 5.0) * 5
	_turn_alpha = move_toward(_turn_alpha, 1.0 if show_turn else 0.0,
			dt / (TURN_FADE_IN if show_turn else TURN_FADE_OUT))
	if _target_visible or was_showing:
		_overlay.queue_redraw()


## The tickets and target overlay can need a vehicle projection before a route exists.
func needs_nav_car_screen() -> bool:
	return (_street_speech and not _inside_view) or _target_visible or _spot != "" \
			or not _lesson_failed_blocks.is_empty() or (_card_optional and card_showing())


## Track real vehicle clearance even between routes and in flight.
func set_nav_car_screen(at: Vector2) -> void:
	var previous := _car_screen
	_car_screen = at
	if _lesson_index >= 0:
		if _coach_box.has_area() and _coach_box.grow(_coach_gap * pt).intersects(_cue_car_zone()):
			_mark()
	elif _spot != "" and (not previous.is_finite() or at.distance_to(previous) > 4.0 * pt \
			or _coach_box.intersects(_cue_car_zone())):
		_mark()
	elif _card_optional and _card.visible and _card.get_rect().grow(GAP * pt).intersects(_cue_car_zone()):
		_mark()


## A lens sees a larger car. Use its projected roof-to-origin span, or the dashboard inside.
func _nav_car_box(overhead: Vector2) -> Rect2:
	if _nav_inside:
		return Rect2(_safe.position.x, _safe.end.y - 52.0 * pt, _safe.size.x, 52.0 * pt)
	if not _car_screen.is_finite():
		return Rect2()
	if _nav_roof.is_finite():
		var span := clampf(_nav_roof.distance_to(_car_screen), 18.0 * pt, _safe.size.y * 0.45)
		return Rect2(_nav_roof - Vector2(span, 3.0 * pt), Vector2(span * 2.0, span * 1.65))
	var size := overhead * pt
	return Rect2(_car_screen - size * 0.5, size)


## The route owner already has the rendered lens and vehicle, even with no destination.
func bind_street_camera(camera: Camera3D, vehicle: Callable, projection: Callable, eyes: RefCounted = null) -> void:
	_street_camera = camera
	_street_vehicle = vehicle
	_street_project = projection
	_street_eyes = eyes
	_street_ray = PhysicsRayQueryParameters3D.new()
	_street_ray.collision_mask = 1


## Speak only in the rendered street lens. A borrowed or overhead camera can take over mid-line.
func street_speech_view() -> int:
	if not _street_speech or not _street_vehicle.is_valid() or not _street_project.is_valid() \
			or not is_instance_valid(_street_camera) or _street_camera.projection != Camera3D.PROJECTION_PERSPECTIVE:
		return 0
	return 6 if _inside_view else 7


func street_vehicle() -> Vector3:
	return _street_vehicle.call()


## Behind's bumper is below the generic HUD car zone. Inside has no exterior car.
func street_car_clear() -> Rect2:
	if not _street_speech or _inside_view or not _nav_roof.is_finite() or not _car_screen.is_finite():
		return Rect2()
	return _nav_car_box(CAR_ZONE).grow(8.0 * pt)


func _street_dash_y() -> float:
	if _street_eyes != null:
		var point: Vector3 = _street_eyes.street_dash()
		if point.is_finite():
			return (_street_project.call(point) as Vector2).y
	return _screen.y * CABIN_ROAD_END


## Follow the lens pitch through a dip or a deck. Each pair of edges is
## interpolated between height-scaled widths, from the horizon to the car or dash.
func street_road() -> PackedVector3Array:
	var heading := minimap_heading()
	var origin := _street_camera.get_camera_transform().origin
	var horizon: Vector2 = _street_project.call(origin + Vector3(heading.x, 0.0, heading.y) * 1000.0)
	var scale_ := _screen.y / 390.0
	var car := street_car_clear()
	var bottom := _street_dash_y() if _inside_view else car.end.y - 8.0 * pt
	if not horizon.is_finite() or bottom <= horizon.y or (not _inside_view and not car.has_area()):
		return PackedVector3Array()
	var end_x := horizon.x if _inside_view else _car_screen.x
	if _inside_view:
		var near_road: Vector2 = _street_project.call(street_vehicle() + Vector3(heading.x, 0.0, heading.y) * 8.0)
		if near_road.is_finite() and near_road.y > horizon.y:
			end_x = lerpf(horizon.x, near_road.x, inverse_lerp(horizon.y, near_road.y, bottom))
		return PackedVector3Array([Vector3(horizon.x, horizon.y, 32.0 * scale_), Vector3(end_x, bottom, 150.0 * scale_)])
	return PackedVector3Array([
		Vector3(horizon.x, horizon.y, 32.0 * scale_),
		Vector3(lerpf(horizon.x, end_x, 1.0 / 3.0), lerpf(horizon.y, bottom, 1.0 / 3.0), 55.0 * scale_),
		Vector3(lerpf(horizon.x, end_x, 2.0 / 3.0), lerpf(horizon.y, bottom, 2.0 / 3.0), 95.0 * scale_),
		Vector3(end_x, bottom, 130.0 * scale_)])


## Reject the reflected rear points used by HUD arrows before they can be clamped.
func street_speaker_screen(world: Vector3) -> Vector2:
	if not world.is_finite() or _street_camera.is_position_behind(world):
		return Vector2.INF
	var at: Vector2 = _street_project.call(world)
	if not _safe.has_point(at) or (_inside_view and (at.y > _street_dash_y() \
			or (_street_eyes != null and not _street_eyes.street_through_glass(world)))):
		return Vector2.INF
	return at


## Static city geometry can hide a projected mouth. Query it once at admission;
## a live line follows its speaker without touching the physics space again.
func street_sightline(world: Vector3) -> bool:
	_street_ray.from = _street_camera.get_camera_transform().origin
	_street_ray.to = world
	return _street_camera.get_world_3d().direct_space_state.intersect_ray(_street_ray).is_empty()


## Leave out the generic centre reservation, which is replaced by the actual car.
func street_clear_rects() -> Array[Rect2]:
	var obstacles := nav_rects()
	var old_car := car_zone()
	for rect in panel_rects():
		if rect != old_car:
			obstacles.append(rect)
	var next := street_next_rect()
	if next.has_area():
		obstacles.append(next.grow(2.0 * pt))  ## Street speech adds the other 6 pt.
	if _inside_view:
		obstacles.append(instrument_zone())
		if _boar_visible:
			obstacles.append(boar_zone())
	return obstacles


func street_next_rect() -> Rect2:
	return _next_plate.get_rect() if _next_plate.visible else Rect2()


## Whether street guidance belongs in the current HUD view.
func turn_entrance_enabled() -> bool:
	return _road_arrow() and _target_visible and not full_map_open()


## The camera supplies INF for an entrance it cannot see. Alpha follows the route's exit fade.
func set_turn_entrance(screen: Vector2, street: String, alpha: float) -> void:
	if street != _entrance_street:
		_entrance_font_size = 0
	_entrance_screen = screen
	_entrance_street = street
	_entrance_alpha = alpha
	_overlay.queue_redraw()


## The arrow follows the road (Settings → Kierunek: Trasa, the default) and has a route to follow,
## on the ground.
func _road_arrow() -> bool:
	return Access.arrow == Access.ARROW_ROUTE and _guide_ok and _guide_generation == _target_generation and _guide_goal == _target_goal and not flying and not race_view


## Where the edge arrow points from the screen's middle: the guide's way (the road arrow), else the
## target itself.
func _aim(centre: Vector2) -> Vector2:
	if _road_arrow():
		return centre + Vector2.from_angle(_guide_angle) * 100000.0
	return _target_at


## Touches on the buttons and cards belong to them, not to the stick.
func _over_panel(p: Vector2) -> bool:
	if _view_close.is_visible_in_tree() and _view_close.get_global_rect().has_point(p):
		return true
	for c: Control in [_gear, _pill, _radio_button, _skip_button, _vehicle_button, _phone_button, _zoom_out_button, _zoom_in_button, _view_button, _card, _status, _challenge, _bench_card]:
		if c != null and c.visible and c.get_global_rect().has_point(p):
			return true
	return false


## Pointer presses reach _input before Godot routes them to GUI controls.
func _driving_press(at: Vector2) -> bool:
	return at.y >= _row_bottom() and not _over_touch_ui(at)


func _over_touch_ui(at: Vector2) -> bool:
	if _over_panel(at):
		return true
	if _minimap != null and _minimap.is_visible_in_tree() and _minimap.get_global_rect().has_point(at):
		return true
	return _gui_at(self, at)


## Drag shifts can use free screen space. Pedal plates and their touch reach keep their own input.
func allows_drag_shift_touch(at: Vector2) -> bool:
	if not visible or away or touch_off or _pedals_hidden or modal_open() or phone_open() or full_map_open():
		return false
	if get_tree() != null and get_tree().paused:
		return false  # OP21-A7: the HUD runs through a pause; a shift never does
	if _over_touch_ui(at) or skip_tips_rect().has_point(at) or _on_nitro(at) or _on_arrow(at) != 0:
		return false
	# OP21-A2 (Opus 5.6 review): the default sliding strip is the steering thumb's, as the arrows are.
	if scheme == CLASSIC and not _arrows_on() and _on_strip_hint(at):
		return false
	if at.distance_to(_brake_centre()) < _brake_reach():
		return false
	if _pedals_look():
		return not _brake_plate_rect().has_point(at) and not _gas_plate_rect().has_point(at) \
				and at.distance_to(_gas_centre()) >= GAS_REACH * pt
	return true


func _gui_at(parent: Node, at: Vector2) -> bool:
	for child: Node in parent.get_children():
		var control := child as Control
		if control == null or not control.is_visible_in_tree():
			continue
		var local := control.get_global_transform_with_canvas().affine_inverse() * at
		var inside := Rect2(Vector2.ZERO, control.size).has_point(local)
		if inside and control.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			return true
		if (inside or not control.clip_contents) and _gui_at(control, at):
			return true
	return false


# --- the minimap -----------------------------------------------------------------------------

## `outline` and `outside`: the map's shape (map north; empty: the bounds' rectangle). `local`
## false keeps the whole city's mesh (see MINI_CELL).
func setup_minimap(data: Dictionary, outline := PackedVector2Array(), outside: Array[Rect2] = [], local := true) -> void:
	_map_data = data
	_map_outline = outline
	_map_outside = outside
	_mini_radius = MINI_D * 0.5 * pt
	_mini_base_scale = _mini_radius / MINI_REACH
	_mini_scale = _mini_radius / _mini_reach
	_minimap = Control.new()
	_minimap.name = "minimap"
	_minimap.size = Vector2.ONE * _mini_radius * 2.0
	_minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_minimap.draw.connect(func(): _minimap.draw_circle(Vector2.ONE * _mini_radius, _mini_radius,
			Color(0.93, 0.9, 0.83, 0.94).lerp(MapArt.LAND_NIGHT, _night)))
	add_child(_minimap)
	var bb: Array = data.get("bounds", [0.0, 0.0, 0.0, 0.0])
	_map_bounds = Rect2(Vector2(bb[0], bb[1]), Vector2(float(bb[2]) - float(bb[0]), float(bb[3]) - float(bb[1])))
	if _map_outline.size() < 3:
		_map_outline = PackedVector2Array([_map_bounds.position, Vector2(_map_bounds.end.x, _map_bounds.position.y),
				_map_bounds.end, Vector2(_map_bounds.position.x, _map_bounds.end.y)])
	await LoadYield.tick("minimap start")
	_mini_mesh = _minimap_mesh(data, local)
	await LoadYield.tick("minimap mesh")
	var outline_now := _map_outline
	var outside_now := _map_outside.duplicate()
	var city := data.duplicate()  # the worker's own table: the game drops lists from `data` meanwhile (LaneGraph.let_go)
	_map_art_task = WorkerThreadPool.add_task(func() -> void:
		_map_art = MapArt.prepare(city, outline_now, outside_now), false, "full map art")
	_mini_clip = ShaderMaterial.new()
	_mini_clip.shader = Shader.new()
	_mini_clip.shader.code = MINI_CLIP
	_mini_clip.set_shader_parameter("night", _night)
	_mini_content = Node2D.new()
	_mini_content.material = _mini_clip
	_mini_content.draw.connect(func() -> void:
		if _mini_mesh != null:
			_mini_content.draw_mesh(_mini_mesh, null))
	_minimap.add_child(_mini_content)
	_mini_overlay = Control.new()
	_mini_overlay.size = _minimap.size
	_mini_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mini_overlay.draw.connect(_draw_minimap_overlay)
	_minimap.add_child(_mini_overlay)
	_layout()


## `speed` (m/s, -1 keep the zoom) eases the reach between MINI_REACH_SLOW and MINI_REACH_FAST.
func update_minimap(car_xz: Vector2, car_yaw: float, view_yaw: float, speed := -1.0) -> void:
	if _minimap == null:
		return
	if speed >= 0.0:
		var want := mini_reach_for(speed)
		_mini_reach = lerpf(_mini_reach, want, 1.0 - exp(-get_process_delta_time() / MINI_ZOOM_S))
		_mini_scale = _mini_radius / _mini_reach
	var s := _mini_scale
	_follow_minimap(car_xz)
	_mini_car = car_xz
	_mini_yaw = view_yaw
	_mini_content.rotation = view_yaw
	_mini_content.scale = Vector2.ONE * (s / _mini_base_scale)
	_mini_content.position = Vector2.ONE * _mini_radius - (car_xz * s).rotated(view_yaw)
	# The clip is in screen pixels (the HUD layer is not moved or scaled).
	_mini_clip.set_shader_parameter("centre", _minimap.global_position + Vector2.ONE * _mini_radius)
	_mini_clip.set_shader_parameter("radius", _mini_radius)
	_car_dir = Vector2(-sin(car_yaw), -cos(car_yaw)).rotated(view_yaw)
	_north = Vector2(0, -1).rotated(view_yaw)
	_mini_overlay.queue_redraw()


## The minimap's map as one mesh (loop 2b), in the order it was drawn before: parks and
## water, then the streets (draw_polyline's strip: each point pushed out half the width
## along the mean of its two segments' normals), the map's edge and the Palace's dot. Map north:
## first the off-map ground (OFF_MAP: a frame round the bounds and each part left outside), and
## no park, street or tunnel triangle whose middle lies in a part left outside; the edge runs
## round the map's outline (an L since map north), not the bounds.
func _minimap_mesh(data: Dictionary, local: bool) -> ArrayMesh:
	var s := _mini_base_scale
	var verts := PackedVector2Array()
	var cols := PackedColorArray()
	var put := func(a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
		verts.append_array([a, b, c])
		cols.append_array([col, col, col])
	var outside := _map_outside
	var tri := func(a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
		var m := (a + b + c) / (3.0 * s)
		for o in outside:
			if o.has_point(m):
				return
		put.call(a, b, c, col)
	var quad := func(r: Rect2) -> void:
		var lo := r.position * s
		var hi := r.end * s
		put.call(lo, Vector2(hi.x, lo.y), hi, OFF_MAP)
		put.call(lo, hi, Vector2(lo.x, hi.y), OFF_MAP)
	var mb := _map_bounds
	var far := mb.grow(OFF_MAP_REACH)
	quad.call(Rect2(far.position, Vector2(far.size.x, mb.position.y - far.position.y)))
	quad.call(Rect2(Vector2(far.position.x, mb.end.y), Vector2(far.size.x, far.end.y - mb.end.y)))
	quad.call(Rect2(Vector2(far.position.x, mb.position.y), Vector2(mb.position.x - far.position.x, mb.size.y)))
	quad.call(Rect2(Vector2(mb.end.x, mb.position.y), Vector2(far.end.x - mb.end.x, mb.size.y)))
	for o in outside:
		quad.call(o.intersection(mb))
	for a in data["areas"]:
		var colour: Color
		match String(a["k"]):
			"park", "grass", "pitch":
				colour = Color("#a9cf7c")
			"water":
				# A step lighter than ground.gdshader's DAY_WATER on the pale card.
				colour = Color("#70a0ac")
			_:
				continue
		var pts := PackedVector2Array()
		var flat: Array = a["p"]
		for i in range(0, flat.size() - 1, 2):
			pts.append(Vector2(flat[i], flat[i + 1]) * s)
		if pts.size() < 3:
			continue
		var ids := Geometry2D.triangulate_polygon(pts)
		for k in range(0, ids.size() - 2, 3):
			tri.call(pts[ids[k]], pts[ids[k + 1]], pts[ids[k + 2]], colour)
	var strip := func(pts: PackedVector2Array, col: Color, width: float, emit: Callable) -> void:
		var prev := Vector2.ZERO
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		for i in pts.size():
			var t := prev
			if i < pts.size() - 1:
				t = (pts[i + 1] - pts[i]).normalized().orthogonal()
				if i == 0:
					prev = t
			var off := (t + prev).normalized() * width * 0.5
			left.append(pts[i] + off)
			right.append(pts[i] - off)
			prev = t
		for i in pts.size() - 1:
			emit.call(left[i], right[i], left[i + 1], col)
			emit.call(right[i], right[i + 1], left[i + 1], col)
	for r in data["roads"]:
		var pts := PackedVector2Array()
		var flat: Array = r["p"]
		for i in range(0, flat.size() - 1, 2):
			pts.append(Vector2(flat[i], flat[i + 1]) * s)
		if pts.size() < 2:
			continue
		var minor: bool = r["k"] in ["service", "living_street"]
		strip.call(pts, Color("#aaa9a3") if minor else Color("#5b5e64"), maxf(1.0, float(r["w"]) * s), tri)
	# Loop 3b: tunnels, dashed (8 m drawn, 8 m left out) so they read as under the ground.
	for r in data.get("tunnels", {}).get("roads", []):
		var flat: Array = r["p"]
		var tp := PackedVector2Array()
		for i in range(0, flat.size() - 1, 2):
			tp.append(Vector2(flat[i], flat[i + 1]))
		var run := 0.0
		for i in tp.size() - 1:
			var a := tp[i]
			var c := tp[i + 1]
			var ln := a.distance_to(c)
			var t := 0.0
			while t < ln:
				var phase := fmod(run + t, 16.0)
				if phase < 8.0:
					var t1 := minf(t + 8.0 - phase, ln)
					strip.call(PackedVector2Array([a.lerp(c, t / ln) * s, a.lerp(c, t1 / ln) * s]),
							Color("#5b5e64"), maxf(1.0, float(r["w"]) * s), tri)
					t = t1
				else:
					t += 16.0 - phase
			run += ln
	var edge := PackedVector2Array()
	for q in _map_outline:
		edge.append(q * s)
	edge.append(_map_outline[0] * s)
	strip.call(edge, Color("#6a503b"), 1.2 * pt, put)
	for l in data.get("landmarks", []):
		if l["name"] == "Pałac Kultury i Nauki":
			var flat: Array = l["p"]
			var centre := Vector2.ZERO
			for i in range(0, flat.size() - 1, 2):
				centre += Vector2(flat[i], flat[i + 1])
			centre = centre / (flat.size() / 2.0) * s
			for k in 24:
				tri.call(centre, centre + Vector2.from_angle(TAU * k / 24.0) * 2.8 * pt,
						centre + Vector2.from_angle(TAU * (k + 1) / 24.0) * 2.8 * pt, Color("#c9a24a"))
	if local:
		_mini_task = WorkerThreadPool.add_task(_index_minimap.bind(verts, cols), false, "minimap index")
	return _mini_surface(verts, cols)


## Keeps the cut of the map round the car. Everything the worker writes is read here only after
## its task is done.
func _follow_minimap(car_xz: Vector2) -> void:
	if _mini_task >= 0:
		if not WorkerThreadPool.is_task_completed(_mini_task):
			if not _mini_origin.is_finite() or car_xz.distance_to(_mini_origin) < MINI_MARGIN:
				return  # the mesh drawn now still covers the circle
		_wait_minimap()
		if _mini_next.is_finite():
			_show_minimap_cut(_mini_next, _mini_cut)
	if _mini_cells.is_empty():
		return
	var gone := car_xz.distance_to(_mini_origin) if _mini_origin.is_finite() else INF
	if gone >= MINI_MARGIN and _mini_origin.is_finite():
		_show_minimap_cut(car_xz, _cut_minimap(car_xz))  # a jump: at once
	elif gone >= MINI_AHEAD:
		_mini_next = car_xz
		_mini_task = WorkerThreadPool.add_task(func() -> void:
			_mini_cut = _cut_minimap(car_xz), false, "minimap cut")


func _wait_minimap() -> void:
	if _mini_task >= 0:
		WorkerThreadPool.wait_for_task_completion(_mini_task)
		_mini_task = -1


func _show_minimap_cut(at: Vector2, cut: Array) -> void:
	_mini_origin = at
	_mini_next = Vector2.INF
	_mini_cut = []
	_mini_mesh = _mini_surface(cut[0], cut[1]) if not cut.is_empty() else null
	_mini_content.queue_redraw()


## Index in mesh coordinates. Each tile keeps offsets into the one vertex pool, including
## triangles that cross the tile without having a vertex inside it.
func _index_minimap(verts: PackedVector2Array, cols: PackedColorArray) -> void:
	_mini_vertices = verts
	var unit := MINI_CELL * _mini_base_scale
	for i in range(0, verts.size(), 3):
		var ink := _mini_palette.find(cols[i])
		if ink < 0:
			ink = _mini_palette.size()
			_mini_palette.append(cols[i])
		_mini_colours.append(ink)
		var lo := Vector2i((verts[i].min(verts[i + 1]).min(verts[i + 2]) / unit).floor())
		var hi := Vector2i((verts[i].max(verts[i + 1]).max(verts[i + 2]) / unit).floor())
		for x in range(lo.x, hi.x + 1):
			for y in range(lo.y, hi.y + 1):
				var cell := Vector2i(x, y)
				if not _mini_cells.has(cell):
					_mini_cells[cell] = PackedInt32Array()
				_mini_cells[cell].append(i)


## The triangles (vertices, colours; empty: none) in a square enclosing the fastest zoom at any
## rotation, plus travel before the next cut. Sort and deduplicate the offsets to draw each
## triangle exactly once in its original order. Reads only what the index task left: safe on a worker.
func _cut_minimap(at: Vector2) -> Array:
	var reach := Vector2.ONE * (MINI_REACH_FAST + MINI_MARGIN)
	var lo := Vector2i(((at - reach) / MINI_CELL).floor())
	var hi := Vector2i(((at + reach) / MINI_CELL).floor())
	var ids := PackedInt32Array()
	for x in range(lo.x, hi.x + 1):
		for y in range(lo.y, hi.y + 1):
			var cell := Vector2i(x, y)
			if _mini_cells.has(cell):
				ids.append_array(_mini_cells[cell])
	if ids.is_empty():
		return []
	ids.sort()
	var verts := PackedVector2Array()
	var cols := PackedColorArray()
	verts.resize(ids.size() * 3)
	cols.resize(verts.size())
	var prev := -1
	var n := 0
	for i in ids:
		if i == prev:
			continue
		prev = i
		var colour := _mini_palette[_mini_colours[i / 3]]
		for j in 3:
			verts[n] = _mini_vertices[i + j]
			cols[n] = colour
			n += 1
	verts.resize(n)
	cols.resize(n)
	return [verts, cols]


## Both minimaps submit a single canvas draw under the same circular night shader.
func _mini_surface(verts: PackedVector2Array, cols: PackedColorArray) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_COLOR] = cols
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_FLAG_USE_2D_VERTICES)
	return mesh


func _draw_minimap_overlay() -> void:
	var t0 := Time.get_ticks_usec()
	_paint_minimap_overlay()
	spent_usec += Time.get_ticks_usec() - t0


## The edge rule's rim dots (F 2026-12-13): from map offsets of starts beyond the rim, nearest
## first, the indexes drawn: at most MINI_RIM_STORIES, and none within MINI_RIM_MERGE_DEG of a
## dot already kept (two starts in one direction read as one dot).
static func mini_rim_pick(offsets: Array[Vector2]) -> PackedInt32Array:
	var kept := PackedInt32Array()
	var dirs: Array[Vector2] = []
	var near := cos(deg_to_rad(MINI_RIM_MERGE_DEG))
	for i in offsets.size():
		if kept.size() >= MINI_RIM_STORIES:
			break
		var dir := offsets[i].normalized()
		if dirs.any(func(d: Vector2) -> bool: return d.dot(dir) > near):
			continue
		dirs.append(dir)
		kept.append(i)
	return kept


func _paint_minimap_overlay() -> void:
	var centre := Vector2.ONE * _mini_radius
	var o := _mini_overlay
	var s := _mini_scale
	# Loop 3g-1: every shape below is gathered as triangles and drawn with one call (each draw_*
	# was a draw call of its own: ~10-15 for the minimap's marks; the police's added more).
	_tri_begin()
	_search_area_on(centre, s)
	# Side-job places: small blinking squares, pinned to the rim up to 700 m away.
	var blink := 0.55 + 0.45 * sin(Time.get_ticks_msec() * 0.006)
	# Quest focus (story_quests.gd, F 2026-11-07): while something runs, the side places, the garage
	# and the "?" marks stay off the minimap; only what the player is doing shows.
	# (The rule table, map_markers.gd RULES, says which layers quest focus hides.)
	var ctx := MapMarkers.context_of(quest_focus, flying)
	var jobs := markers.shown(MapMarkers.Layer.JOB, MapMarkers.View.MINIMAP, ctx)
	var job_at: PackedVector2Array = jobs["at"]
	var job_col: PackedColorArray = jobs["colour"]
	var job_shape: PackedInt32Array = jobs["shape"]
	# Nav rethink 2026-12-13: while a route is on, the places and services fade to MINI_DIM so the
	# line, the target and the car read first (police, chasers and racers stay full).
	var drawn_route := minimap_route()
	var fade := MINI_DIM if drawn_route.size() >= 2 else 1.0
	var faded := _tri_cols.size()
	# Edge rule (F 2026-12-13): side-job places and services show only inside the map; the rim
	# is for what the player heads to (the target, the main star, the nearest story starts).
	var inner := _mini_radius - 5.0 * pt
	for i in job_at.size():
		var r := ((job_at[i] - _mini_car) * s).rotated(_mini_yaw)
		if r.length() <= inner:
			poi_mark(centre + r, 3.2 * pt, Color(job_col[i], blink), job_shape[i])
	# The garage loop: the garage's diamond, inside the map only (the full map finds it further).
	var service := markers.shown(MapMarkers.Layer.SERVICE, MapMarkers.View.MINIMAP, ctx)
	var service_at: PackedVector2Array = service["at"]
	for i in service_at.size():
		var g := ((service_at[i] - _mini_car) * s).rotated(_mini_yaw)
		if g.length() <= _mini_radius - 6.0 * pt:
			var sshape := (service["shape"] as PackedInt32Array)[i]
			if sshape in MapIcons.SERVICE_ICONS:
				poi_mark(centre + g, MapIcons.service_half(sshape) * pt, (service["colour"] as PackedColorArray)[i], sshape)
			else:
				_tri_diamond(centre + g, 4.6 * pt, (service["colour"] as PackedColorArray)[i])
	_tri_fade(faded, fade)
	# Loop 3h slice 3's diamond at the final's start is the main line's star now (main_line.gd).
	# While a quest shows its own racers the other rivals' dots stay off, so the one you race is the
	# only car mark on the map (playtest 20 Dec, point 5: "unclear where the rival is").
	if _quest_dots.is_empty():
		for i in _mini_dots.size():
			# Rivals within the minimap's reach; the rest would crowd the rim.
			var r := ((_mini_dots[i] - _mini_car) * s).rotated(_mini_yaw)
			if r.length() < _mini_radius - 4.0 * pt:
				_tri_fan(centre + r, 2.8 * pt, 0.0, TAU, OUTLINE)
				_tri_fan(centre + r, 2.0 * pt, 0.0, TAU, _mini_dot_colours[i])
	var qpulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006)
	for i in _quest_dots.size():
		var mark := quest_mark(((_quest_dots[i] - _mini_car) * s).rotated(_mini_yaw), _mini_radius, pt)
		var at: Vector2 = centre + (mark["at"] as Vector2)
		var qcol: Color = _quest_dot_colours[i] if i < _quest_dot_colours.size() else Color.WHITE
		var rad: float = mark["radius"]
		_tri_ring(at, rad + (1.5 + 2.5 * qpulse) * pt, rad + (2.6 + 2.5 * qpulse) * pt, 0.0, TAU,
				Color(qcol, 0.75 * (1.0 - qpulse)))
		_tri_fan(at, rad + 1.4 * pt, 0.0, TAU, Color.WHITE)
		_tri_fan(at, rad, 0.0, TAU, qcol)
		if mark["pinned"]:
			# Out of reach: an arrow on the rim pointing on towards the racer.
			var d: Vector2 = mark["dir"]
			var tip := at + d * (rad + 5.5 * pt)
			var side := d.orthogonal() * 3.6 * pt
			var base := at + d * (rad + 1.2 * pt)
			_tri(tip + d * 1.2 * pt, base + side * 1.35, base - side * 1.35, OUTLINE, OUTLINE, OUTLINE)
			_tri(tip, base + side, base - side, Color.WHITE, Color.WHITE, Color.WHITE)
	for z in _radar_marks:
		_radar_strip(centre, s, z)
	# Loop 3g-1: known speed traps (a small hair dryer in police blue) and the chasers (blue and
	# red in turns, a white outline), within the minimap's reach.
	for q in _trap_marks:
		var r := ((q - _mini_car) * s).rotated(_mini_yaw)
		if r.length() < _mini_radius - 5.0 * pt:
			var at := centre + r
			_tri_rect(Rect2(at - Vector2(3.6, 2.6) * pt, Vector2(7.2, 5.2) * pt), Color.WHITE)
			_tri_rect(Rect2(at - Vector2(2.8, 1.8) * pt, Vector2(4.0, 3.6) * pt), POLICE_BLUE)
			_tri_rect(Rect2(at + Vector2(0.6, -0.4) * pt, Vector2(2.2, 4.0) * pt), POLICE_BLUE)
	faded = _tri_cols.size()
	# Loop MW-1: the notebook's undiscovered places, a gold "?" on a dark plate (never a name).
	for q: Vector2 in markers.shown(MapMarkers.Layer.PLACE, MapMarkers.View.MINIMAP, ctx)["at"]:
		var r := ((q - _mini_car) * s).rotated(_mini_yaw)
		if r.length() < _mini_radius - 6.0 * pt:
			_tri_question(centre + r)
	# The questlines' starts (story_quests.gd): a "!" badge in each one's colour
	# (the list is empty in quest focus).
	var stories := markers.shown(MapMarkers.Layer.STORY, MapMarkers.View.MINIMAP, ctx)
	var story_at: PackedVector2Array = stories["at"]
	# Edge rule: a story start inside the map is its badge; beyond it, only while no route is on,
	# the MINI_RIM_STORIES nearest within STORY_REACH as small dots on the rim, one per direction.
	var outside: Array = []
	for i in story_at.size():
		var r := ((story_at[i] - _mini_car) * s).rotated(_mini_yaw)
		if r.length() <= _mini_radius - 7.0 * pt:
			var small := bool((stories["extra"][i] as Dictionary).get("small", false))
			story_badge(centre + r, STORY_BADGE_SMALL if small else STORY_BADGE_K, (stories["colour"] as PackedColorArray)[i])
		elif drawn_route.size() < 2 and story_at[i].distance_to(_mini_car) <= STORY_REACH:
			outside.append([story_at[i].distance_squared_to(_mini_car), r, i])
	outside.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var offs: Array[Vector2] = []
	for far_start: Array in outside:
		offs.append(far_start[1])
	for k in mini_rim_pick(offs):
		var at := centre + (offs[k] as Vector2).normalized() * (_mini_radius - 4.0 * pt)
		mini_rim_dot(at, (stories["colour"] as PackedColorArray)[int(outside[k][2])])
	_tri_fade(faded, fade)
	if _scene_mark != Vector2.INF:
		# A crash scene: an amber dot with a white ring, pulsing slowly (not the chasers' flicker).
		var r := ((_scene_mark - _mini_car) * s).rotated(_mini_yaw)
		if r.length() < _mini_radius - 5.0 * pt:
			var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006)
			_tri_fan(centre + r, (3.6 + pulse) * pt, 0.0, TAU, Color.WHITE)
			_tri_fan(centre + r, 2.6 * pt, 0.0, TAU, SCENE_AMBER)
	if not _hide_marks.is_empty():
		var glow := 0.45 + 0.55 * absf(sin(Time.get_ticks_msec() * 0.005))
		for q in _hide_marks:
			var r := ((q - _mini_car) * s).rotated(_mini_yaw).limit_length(_mini_radius - 6.0 * pt)
			_tri_fan(centre + r, 4.2 * pt, 0.0, TAU, Color(CARD_BG, 0.85))
			_tri_ring(centre + r, 2.6 * pt, 4.2 * pt, 0.0, TAU, Color(HIDE_GREEN, glow))
	_police_marks_on(centre, s)
	var flip := lights_flip(200)
	for i in _police_marks.size():
		var r := ((_police_marks[i] - _mini_car) * s).rotated(_mini_yaw)
		if r.length() < _mini_radius - 4.0 * pt:
			_tri_fan(centre + r, 3.4 * pt, 0.0, TAU, Color.WHITE)
			_tri_fan(centre + r, 2.4 * pt, 0.0, TAU, LENS_BLUE if Access.calm or flip == (i % 2 == 0) else LENS_RED)
	if drawn_route.size() >= 2:
		_paint_minimap_route(centre, s)
	var targets := markers.shown(MapMarkers.Layer.TARGET, MapMarkers.View.MINIMAP, ctx)
	var spot_at := markers.where(MapMarkers.MAIN_STAR)
	for i in (targets["at"] as PackedVector2Array).size():
		if MapMarkers.under_main((targets["at"] as PackedVector2Array)[i], spot_at):
			continue  # the main chapter's own target: the gold spot below stands for it
		# A side quest's target, pinned to the rim when it's beyond the map's reach: a dot in the
		# job's colour inside a white ring (the main line's is the star below).
		var t := (((targets["at"] as PackedVector2Array)[i] - _mini_car) * s).rotated(_mini_yaw)
		# F 2026-11-08: the quest taken reads much stronger: a breathing glow and ring in its colour.
		t = t.limit_length(_mini_radius - 7.0 * pt)
		active_pin(centre + t, 1.15, Access.tint((targets["colour"] as PackedColorArray)[i]))  # colour-safe
	var main_at := markers.where(MapMarkers.MAIN_STAR)
	if main_at != Vector2.INF and MapMarkers.shows(MapMarkers.Layer.MAIN, MapMarkers.View.MINIMAP, ctx):
		# The main line: a gold star in a pulsing ring, pinned to the rim at any distance; with a
		# route on (edge rule, F 2026-12-13) only when the route leads to it, else inside only.
		var mr := ((main_at - _mini_car) * s).rotated(_mini_yaw)
		var leads := drawn_route.size() < 2 or drawn_route[-1].distance_to(main_at) <= MINI_ROUTE_JOIN_M
		if leads or mr.length() <= _mini_radius - 8.0 * pt:
			main_star(centre + mr.limit_length(_mini_radius - 10.0 * pt), 1.0, quest_focus)
	mini_player_mark(centre, _car_dir)
	# Screens v3 (mock 1-hud): a bright 2 pt rim and a dark 3 pt ring outside it, day and night.
	_tri_rim(centre, _mini_radius - 2.0 * pt, _mini_radius, Color(1, 1, 1, 0.85), _mini_radius + 3.0 * pt, UiKit.CARD_SOLID)
	var sign_at := limit_sign_at(_mini_radius)
	if race_view and _road_limit > 0:
		_road_limit = 0  # a closed street has no limit
	if _road_limit > 0:
		_limit_sign(sign_at)
	_tri_flush(o)
	var font := ThemeDB.fallback_font
	var fs := _px(T_LABEL)
	var n := centre + _north * (_mini_radius - 8.0 * pt)
	if _road_limit == 0 or n.distance_to(sign_at) > (LIMIT_R + 6.0) * pt:  # the sign lies over it
		o.draw_string(font, n + Vector2(-fs * 0.3, fs * 0.35), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#2a2622").lerp(INK, _night))
	if _road_limit > 0:
		# The engine's own font, as the N (check_ui_kit: the v2 font drawn at once came out as white blocks
		# on the A56), twice a hair apart so the number is as bold as on a road sign.
		var size := roundi(LIMIT_PT * pt)
		var text := str(_road_limit)
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		for dx: float in [-0.3, 0.3]:
			o.draw_string(font, sign_at + Vector2(dx * pt - w * 0.5, (font.get_ascent(size) - font.get_descent(size)) * 0.5), text,
					HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color.WHITE if _road_over else UiKit.NAV_OUTLINE)


## The limit sign's middle on a minimap of `radius`: on its rim at the bottom right (behind the car,
## where the map says least), the whole sign inside the minimap's own square.
static func limit_sign_at(radius: float) -> Vector2:
	return Vector2.ONE * radius * (1.0 + sqrt(0.5))


## Patrols and roadblocks into the batch, over the places' marks ("?", "!") and under the chasers.
func _police_marks_on(centre: Vector2, s: float) -> void:
	for u in _patrol_marks:
		var off := Vector2(u.x, u.y) - _mini_car
		var r := (off * s).rotated(_mini_yaw)
		# Fading in from the 180 m or from the map's own edge (161 m at the slow zoom), whichever is near.
		var a := clampf(minf((PATROL_SHOWN - off.length()) / PATROL_FADE, (_mini_radius - 8.0 * pt - r.length()) / (6.0 * pt)), 0.0, 1.0)
		if a > 0.0:
			patrol_mark(centre + r, Vector2(-sin(u.z), -cos(u.z)).rotated(_mini_yaw), a)
	for b in _block_marks:
		# On the rim beyond the map's reach while it is ahead (worth a detour); one left behind goes.
		var r := ((Vector2(b.x, b.y) - _mini_car) * s).rotated(_mini_yaw)
		var room := _mini_radius - 10.0 * pt
		if r.length() <= room or r.dot(_car_dir) > 0.0:
			roadblock_mark(centre + r.limit_length(room), Vector2(cos(b.z), -sin(b.z)).rotated(_mini_yaw), b.w > 0.5)


## A patrol car on the minimap: a blue shield with a white edge, its point the way the car drives. It
## holds still in colour and is no disc, so it never reads as a chaser (round, blue and red in turns).
func patrol_mark(at: Vector2, dir: Vector2, a := 1.0) -> void:
	var from := _tri_cols.size()
	_tri_stamp(&"patrol", Transform2D(dir.angle(), at))
	_tri_fade(from, a)


## A roadblock: bars in red and white stripes with a dark edge along `across` (across the road): two with
## the way through between them (`pair`, the V of two cars), or a single car's short one.
func roadblock_mark(at: Vector2, across: Vector2, pair: bool) -> void:
	_tri_stamp(&"block_pair" if pair else &"block_one", Transform2D(across.angle(), at))


## The police marks' shapes, each built once round (0, 0) at the point size `_stamps_pt` (as `_question_pts`):
## key -> [corners, colours]. Built anew each frame they cost about twice as much (cloud CPU, #1901).
var _stamps := {}
var _stamps_pt := 0.0


## The shape `key` moved to `at` into the batch; `flat`: all of it in that one colour instead of its own.
func _tri_stamp(key: StringName, at: Transform2D, flat := Color.TRANSPARENT) -> void:
	if _stamps_pt != pt:
		_stamps_pt = pt
		_stamps.clear()
	if not _stamps.has(key):
		var keep_pts := _tri_pts
		var keep_cols := _tri_cols
		_tri_pts = PackedVector2Array()
		_tri_cols = PackedColorArray()
		_build_stamp(key)
		_stamps[key] = [_tri_pts, _tri_cols]
		_tri_pts = keep_pts
		_tri_cols = keep_cols
	var stamp: Array = _stamps[key]
	_tri_pts.append_array(at * (stamp[0] as PackedVector2Array))
	var cols: PackedColorArray = stamp[1]
	if flat.a > 0.0:
		cols = cols.duplicate()
		cols.fill(flat)
	_tri_cols.append_array(cols)


## One shape of `_stamps` round (0, 0), pointing right (+x: a patrol's way, a roadblock's line across the road).
func _build_stamp(key: StringName) -> void:
	match key:
		&"patrol":
			for g: Array in [[1.35, Color.WHITE], [1.0, POLICE_BLUE]]:
				var k := float(g[0]) * pt
				var col: Color = g[1]
				var tip := Vector2(5.8, 0.0) * k
				_tri(tip, Vector2(0.8, -3.9) * k, Vector2(0.8, 3.9) * k, col, col, col)
				_tri_rect(Rect2(Vector2(-4.2, -3.9) * k, Vector2(5.0, 7.8) * k), col)
		&"block_pair", &"block_one":
			var pair := key == &"block_pair"
			var w := 2.0 if pair else 8.0 / 3.0
			for from: float in ([-8.0, 2.0] if pair else [-4.0]):
				_tri_rect(Rect2(Vector2(from - 1.0, -3.6) * pt, Vector2(3.0 * w + 2.0, 7.2) * pt), OUTLINE)
				for i in 3:
					_tri_rect(Rect2(Vector2(from + w * i, -2.6) * pt, Vector2(w, 5.2) * pt), UiKit.ALERT if i % 2 == 0 else Color.WHITE)
		&"limit":
			_tri_fan(Vector2.ZERO, LIMIT_R * pt, 0.0, TAU, OUTLINE)
			_tri_fan(Vector2.ZERO, (LIMIT_R - 1.0) * pt, 0.0, TAU, UiKit.ALERT)
			_tri_fan(Vector2.ZERO, (LIMIT_R - 3.4) * pt, 0.0, TAU, Color.WHITE)
		&"limit_edge":
			_tri_fan(Vector2.ZERO, LIMIT_R * pt, 0.0, TAU, OUTLINE)
		&"limit_disc":
			_tri_fan(Vector2.ZERO, (LIMIT_R - 1.0) * pt, 0.0, TAU, UiKit.ALERT)


## The strip of road an armed radar measures (RADAR_STRIP), from the officer (z.x, z.y) against the
## traffic's direction (z.z, z.w), brightest at the officer; none unless the whole of it is on the disc.
func _radar_strip(centre: Vector2, s: float, z: Vector4) -> void:
	var at := ((Vector2(z.x, z.y) - _mini_car) * s).rotated(_mini_yaw)
	var dir := Vector2(z.z, z.w).rotated(_mini_yaw)
	var back := -dir * RADAR_STRIP.x * s
	var side := dir.orthogonal() * RADAR_STRIP.y * s
	for q: Vector2 in [at + side, at - side, at + back + side, at + back - side]:
		if q.length() > _mini_radius - 3.0 * pt:
			return
	var near := Color(UiKit.ALERT, 0.7)
	var far := Color(UiKit.ALERT, 0.2)
	_tri(centre + at + side, centre + at - side, centre + at + back + side, near, near, far)
	_tri(centre + at - side, centre + at + back - side, centre + at + back + side, near, far, far)


## The road's limit as its road sign: a white disc in a red ring; too fast (the police would stop the
## car), the whole disc is red and breathes (steady in the Calm setting).
func _limit_sign(at: Vector2) -> void:
	var to := Transform2D(0.0, at)
	if not _road_over:
		_tri_stamp(&"limit", to)
		return
	_tri_stamp(&"limit_edge", to)
	var breath := 0.0 if Access.calm else 0.15 + 0.15 * sin(Time.get_ticks_msec() * 0.008)
	_tri_stamp(&"limit_disc", to, UiKit.ALERT.darkened(breath))


## F 2026-11-28 ("a big mark where the player is"): the player's mark on a map, one shape for the
## minimap and the full map: a soft cyan halo that breathes, a white disc with the dark rim and the
## red arrow along `dir`. `k` scales it (1 = the old small arrow). Into the overlay's triangle batch,
## +0 draw calls.
func player_mark(at: Vector2, dir: Vector2, k: float) -> void:
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.004)
	for g: Array in [[17.0, 0.10], [13.5, 0.16], [10.5, 0.24]]:
		_tri_fan(at, (float(g[0]) + 2.5 * pulse) * pt * k, 0.0, TAU, Color(UiKit.NEON_CYAN, float(g[1]) * (0.7 + 0.3 * pulse)))
	var d := dir.normalized()
	var side := Vector2(-d.y, d.x)
	var arrow := UiKit.ALERT
	_tri_fan(at, 9.2 * pt * k, 0.0, TAU, OUTLINE)
	_tri_fan(at, 8.0 * pt * k, 0.0, TAU, Color.WHITE)
	var tip := at + d * 7.2 * pt * k
	var notch := at - d * 2.4 * pt * k
	var back := at - d * 4.6 * pt * k
	_tri(tip, back + side * 4.8 * pt * k, notch, arrow, arrow, arrow)
	_tri(tip, notch, back - side * 4.8 * pt * k, arrow, arrow, arrow)


## The minimap's own player mark (nav rethink 2026-12-13, Balanced; bigger since the UI critique
## 2026-12-21, where the car was one of the smallest marks on it): a white disc of 8 pt
## with a dark rim and a 13 pt red arrow, inside the same 11 pt reach, so the route's first
## metres stay in view (the big breathing mark stays on the full map).
func mini_player_mark(at: Vector2, dir: Vector2) -> void:
	_tri_fan(at, 11.0 * pt, 0.0, TAU, Color(UiKit.NEON_CYAN, 0.10))
	_tri_fan(at, 9.0 * pt, 0.0, TAU, OUTLINE)
	_tri_fan(at, 7.8 * pt, 0.0, TAU, Color.WHITE)
	var d := dir.normalized()
	var side := Vector2(-d.y, d.x)
	var arrow := UiKit.ALERT
	var tip := at + d * 7.6 * pt
	var notch := at - d * 2.6 * pt
	var back := at - d * 5.0 * pt
	_tri(tip, back + side * 5.4 * pt, notch, arrow, arrow, arrow)
	_tri(tip, notch, back - side * 5.4 * pt, arrow, arrow, arrow)


## The main line's marker at `at` (k: its size, 1 on the minimap): the main mission's bold gold
## spot (F 2026-12-21: "the main mission on the map always bold, a gold spot; the others different,
## smaller"): a solid gold disc MAIN_SPOT_R pt across the radius with a dark rim and a dark star in
## it, about twice a questline badge (STORY_BADGE_K), in a soft gold glow and a ring that breathe.
## F (2026-11-07): "like in the Witcher, a big glowing blob" for the main quest. `dim` (quest focus:
## a side job is on) drops the glow and pulse and fades the disc a little: still there, quieter.
## Into the overlay's one triangle batch (+0 draw calls).
func main_star(at: Vector2, k: float, dim := false) -> void:
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.005)
	var r := MAIN_SPOT_R * pt * k
	if not dim:
		for g: Array in [[2.1, 0.10], [1.7, 0.16], [1.35, 0.24]]:
			_tri_fan(at, (float(g[0]) * MAIN_SPOT_R + 2.5 * pulse) * pt * k, 0.0, TAU, Color(MainLine.COLOUR, float(g[1]) * (0.7 + 0.3 * pulse)))
		var r0 := r + (1.5 + 1.5 * pulse) * pt * k
		_tri_ring(at, r0, r0 + 1.6 * pt * k, 0.0, TAU, Color(MainLine.COLOUR, 0.30 + 0.45 * pulse))
	var a := 0.8 if dim else 1.0
	_tri_fan(at, r + 1.6 * pt * k, 0.0, TAU, Color(MainLine.RIM, a))
	_tri_fan(at, r, 0.0, TAU, Color(MainLine.COLOUR, a))
	_tri_star(at, r * 0.68, Color(MainLine.RIM, a))


## The main mission's gold spot's radius on the minimap (pt, k 1): with its rim about 20 pt across,
## twice a questline badge (STORY_BADGE_K), so the main line reads first at a glance (F 2026-12-21).
const MAIN_SPOT_R := 8.4
## The questlines' badges on the minimap (k of `story_badge`): smaller than the main spot (F
## 2026-12-21: "the others different, smaller"; was 0.85, and 0.6 for a small one).
const STORY_BADGE_K := 0.72
const STORY_BADGE_SMALL := 0.5


## A questline's start (story_quests.gd) at `at` (k: its size, 1 about 7 pt across): a slow halo
## in its colour, a dark rim, the colour disc with a white ring and a bold white "!", so it reads
## apart from the main star (gold, five points) and the street jobs' small icons.
func story_badge(at: Vector2, k: float, colour: Color) -> void:
	var c := Access.tint(colour)
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.003)
	_tri_fan(at, (8.2 + 1.6 * pulse) * pt * k, 0.0, TAU, Color(c, 0.18 + 0.12 * pulse))
	_tri_fan(at, 6.6 * pt * k, 0.0, TAU, OUTLINE)
	_tri_fan(at, 5.6 * pt * k, 0.0, TAU, Color.WHITE)
	_tri_fan(at, 4.5 * pt * k, 0.0, TAU, c)
	var w := 1.5 * pt * k
	_tri_rect(Rect2(at + Vector2(-w * 0.5, -3.1 * pt * k), Vector2(w, 3.6 * pt * k)), Color.WHITE)
	_tri_rect(Rect2(at + Vector2(-w * 0.5, 1.4 * pt * k), Vector2(w, w)), Color.WHITE)


## The edge rule's story rim dot (design system section 6): 7 pt across, a 1.5 pt NAV_OUTLINE ring,
## the start's colour (Access.tint) paired with a small white "!" so it survives colour-safe mode;
## no glow, no pulse.
func mini_rim_dot(at: Vector2, colour: Color) -> void:
	_tri_fan(at, 3.5 * pt, 0.0, TAU, UiKit.NAV_OUTLINE)
	_tri_fan(at, 2.0 * pt, 0.0, TAU, Access.tint(colour))
	var w := 0.7 * pt
	_tri_rect(Rect2(at + Vector2(-w * 0.5, -1.5 * pt), Vector2(w, 1.8 * pt)), Color.WHITE)
	_tri_rect(Rect2(at + Vector2(-w * 0.5, 0.75 * pt), Vector2(w, w)), Color.WHITE)


## G11: a place's mark at `at` (`half`: about half its width) in `colour`, by shape (MapIcons.POI_*), each
## with the dark outline and, where it has one, a white glyph; triangles into the batch.
func poi_mark(at: Vector2, half: float, colour: Color, shape: int) -> void:
	var o := 1.0 * pt
	var white := Color(1, 1, 1, colour.a)
	match shape:
		MapIcons.POI_KEBAB:
			# F 2026-12-10: a döner on its spit, so the stand reads as a kebab: the white meat cone
			# (wide on top), two slice lines across it in the disc's colour, the spit above and below.
			var h := half * 1.2
			_tri_fan(at, h + o, 0.0, TAU, Color(OUTLINE, colour.a))
			_tri_fan(at, h, 0.0, TAU, colour)
			_tri_rect(Rect2(at + Vector2(-h * 0.07, -h * 0.82), Vector2(h * 0.14, h * 1.62)), white)
			var c0 := at + Vector2(-h * 0.5, -h * 0.5)
			var c1 := at + Vector2(h * 0.5, -h * 0.5)
			var c2 := at + Vector2(h * 0.2, h * 0.5)
			var c3 := at + Vector2(-h * 0.2, h * 0.5)
			_tri(c0, c1, c2, white, white, white)
			_tri(c0, c2, c3, white, white, white)
			if half >= 2.5 * pt:
				_tri_rect(Rect2(at + Vector2(-h * 0.42, -h * 0.2), Vector2(h * 0.84, h * 0.09)), colour)
				_tri_rect(Rect2(at + Vector2(-h * 0.32, h * 0.12), Vector2(h * 0.64, h * 0.09)), colour)
		MapIcons.POI_STATION:
			var out := Color(OUTLINE, colour.a)
			var e := half * 1.3 + o * 1.4
			_tri(at + Vector2(0, -e), at + Vector2(e, e * 0.8), at + Vector2(-e, e * 0.8), out, out, out)
			var t := half * 1.3
			_tri(at + Vector2(0, -t), at + Vector2(t, t * 0.8), at + Vector2(-t, t * 0.8), colour, colour, colour)
			_tri_rect(Rect2(at + Vector2(-t * 0.12, -t * 0.1), Vector2(t * 0.24, t * 0.5)), white)
		MapIcons.POI_DEPOT:
			var out := Color(OUTLINE, colour.a)
			var e := half + o
			_tri_rect(Rect2(at + Vector2(-e, -e * 0.15), Vector2(e * 2.0, e * 1.15)), out)
			_tri(at + Vector2(-e * 1.25, -e * 0.1), at + Vector2(e * 1.25, -e * 0.1), at + Vector2(0, -e * 1.2), out, out, out)
			_tri_rect(Rect2(at + Vector2(-half, 0.0), Vector2(half * 2.0, half * 0.95)), colour)
			_tri(at + Vector2(-half * 1.15, 0.0), at + Vector2(half * 1.15, 0.0), at + Vector2(0, -half * 1.05), colour, colour, colour)
			_tri_rect(Rect2(at + Vector2(-half * 0.2, half * 0.2), Vector2(half * 0.4, half * 0.75)), white)
		MapIcons.POI_SCOOTER:
			_tri_fan(at, half * 0.8 + o, 0.0, TAU, Color(OUTLINE, colour.a))
			_tri_fan(at, half * 0.8, 0.0, TAU, colour)
		MapIcons.POI_BOAT:
			# A disc with a white motorboat in profile: the hull (bow right), the windscreen.
			_tri_fan(at, half * 1.15 + o, 0.0, TAU, Color(OUTLINE, colour.a))
			_tri_fan(at, half * 1.15, 0.0, TAU, colour)
			var h := half * 1.15
			var a0 := at + Vector2(-h * 0.7, h * 0.05)
			var a1 := at + Vector2(h * 0.78, h * 0.05)
			var a2 := at + Vector2(h * 0.42, h * 0.42)
			var a3 := at + Vector2(-h * 0.6, h * 0.42)
			_tri(a0, a1, a2, white, white, white)
			_tri(a0, a2, a3, white, white, white)
			_tri(at + Vector2(-h * 0.2, h * 0.05), at + Vector2(h * 0.3, h * 0.05), at + Vector2(-h * 0.2, -h * 0.26), white, white, white)
		MapIcons.POI_MUG:
			# A beer mug: dark outline, the glass in `colour`, a white foam head over it, the handle
			# on the right (outline, colour, a pale hole). h = about half its height.
			var out := Color(OUTLINE, colour.a)
			var h := half * 1.3
			_tri_rect(Rect2(at + Vector2(-0.68 * h - o, -0.52 * h - o), Vector2(1.16 * h + o * 2.0, 1.28 * h + o * 2.0)), out)
			_tri_rect(Rect2(at + Vector2(0.4 * h - o, -0.2 * h - o), Vector2(0.62 * h + o * 2.0, 0.84 * h + o * 2.0)), out)
			_tri_rect(Rect2(at + Vector2(0.4 * h, -0.2 * h), Vector2(0.62 * h, 0.84 * h)), colour)
			_tri_rect(Rect2(at + Vector2(0.4 * h, 0.04 * h), Vector2(0.3 * h, 0.36 * h)), out)
			_tri_rect(Rect2(at + Vector2(-0.68 * h, -0.52 * h), Vector2(1.16 * h, 1.28 * h)), colour)
			_tri_rect(Rect2(at + Vector2(-0.68 * h, -0.52 * h), Vector2(1.16 * h, 0.4 * h)), white)
			_tri_fan(at + Vector2(-0.46 * h, -0.62 * h), 0.28 * h, 0.0, TAU, white)
			_tri_fan(at + Vector2(-0.1 * h, -0.72 * h), 0.3 * h, 0.0, TAU, white)
			_tri_fan(at + Vector2(0.28 * h, -0.62 * h), 0.26 * h, 0.0, TAU, white)
		MapIcons.POI_CHAIR:
			# A swivel office chair on a disc in `colour`: the back, the seat, the stem, the base's
			# spread (white), all inside a dark rim. h = about half its height.
			var h := half * 1.2
			_tri_fan(at, h + o, 0.0, TAU, Color(OUTLINE, colour.a))
			_tri_fan(at, h, 0.0, TAU, colour)
			_tri_rect(Rect2(at + Vector2(-0.3 * h, -0.72 * h), Vector2(0.6 * h, 0.62 * h)), white)
			_tri_rect(Rect2(at + Vector2(-0.48 * h, -0.06 * h), Vector2(0.96 * h, 0.2 * h)), white)
			_tri_rect(Rect2(at + Vector2(-0.07 * h, 0.14 * h), Vector2(0.14 * h, 0.36 * h)), white)
			_tri_rect(Rect2(at + Vector2(-0.5 * h, 0.5 * h), Vector2(1.0 * h, 0.12 * h)), white)
		MapIcons.POI_WRENCH:
			# A spanner on a disc in `colour` (Mirek's garage): a white handle from the lower left to
			# the upper right, a round head there with its jaw cut out in the disc's colour.
			var h := half * 1.25
			_tri_fan(at, h + o, 0.0, TAU, Color(OUTLINE, colour.a))
			_tri_fan(at, h, 0.0, TAU, colour)
			var d := Vector2(0.7071, -0.7071)  # along the handle, up to the right
			var n := Vector2(0.7071, 0.7071) * h * 0.12  # its half width
			var p0 := at - d * h * 0.66
			var p1 := at + d * h * 0.3
			_tri_quad(p0 - n, p1 - n, p1 + n, p0 + n, [white, white, white, white])
			_tri_fan(p0, h * 0.14, 0.0, TAU, white)
			var head := at + d * h * 0.38
			_tri_fan(head, h * 0.34, 0.0, TAU, white)
			var jaw := head + d * h * 0.22
			var m := Vector2(0.7071, 0.7071) * h * 0.1
			_tri_quad(jaw - m - d * h * 0.06, jaw - m + d * h * 0.3, jaw + m + d * h * 0.3, jaw + m - d * h * 0.06, [colour, colour, colour, colour])
		MapIcons.POI_FLAG:
			# A chequered flag on a disc in `colour`: the pole, three by two dark and white tiles.
			var h := half * 1.25
			var ink := Color(OUTLINE, colour.a)
			_tri_fan(at, h + o, 0.0, TAU, ink)
			_tri_fan(at, h, 0.0, TAU, colour)
			_tri_rect(Rect2(at + Vector2(-0.56, -0.62) * h, Vector2(0.14, 1.3) * h), ink)
			for k in 6:
				_tri_rect(Rect2(at + Vector2(-0.42 + 0.36 * (k % 3), -0.62 + 0.36 * (k / 3)) * h, Vector2.ONE * 0.36 * h), ink if k % 2 == 0 else white)
		MapIcons.POI_BUS:
			# The old bus from the side on a disc in `colour`: a green body, a row of windows, two wheels.
			var h := half * 1.25
			var ink := Color(OUTLINE, colour.a)
			var green := Color(UiKit.STAMPS[2], colour.a)
			_tri_fan(at, h + o, 0.0, TAU, ink)
			_tri_fan(at, h, 0.0, TAU, colour)
			_tri_rect(Rect2(at + Vector2(-0.66, -0.4) * h, Vector2(1.32, 0.72) * h), green)
			for k in 3:
				_tri_rect(Rect2(at + Vector2(-0.56 + 0.4 * k, -0.28) * h, Vector2(0.3, 0.24) * h), white)
			for k: float in [-0.36, 0.36]:
				_tri_fan(at + Vector2(k, 0.34) * h, h * 0.17, 0.0, TAU, ink)
		MapIcons.POI_SNOUT:
			# A boar's face in `colour`: two ears, the pink snout with its nostrils, two tusks.
			var h := half * 1.25
			var ink := Color(OUTLINE, colour.a)
			for k: float in [-0.7, 0.7]:
				_tri_fan(at + Vector2(k, -0.7) * h, h * 0.36, 0.0, TAU, ink)
			_tri_fan(at, h + o, 0.0, TAU, ink)
			_tri_fan(at, h, 0.0, TAU, colour)
			_tri_fan(at + Vector2(0, 0.24) * h, h * 0.5, 0.0, TAU, Color(1.0, 0.62, 0.66, colour.a))
			for k: float in [-0.2, 0.2]:
				_tri_fan(at + Vector2(k, 0.24) * h, h * 0.12, 0.0, TAU, ink)
				_tri_fan(at + Vector2(k * 2.0, -0.4) * h, h * 0.12, 0.0, TAU, ink)
				_tri_rect(Rect2(at + Vector2(k * 3.0 - 0.07, 0.1) * h, Vector2(0.14, 0.4) * h), white)
		_:
			_tri_rect(Rect2(at - Vector2.ONE * (half + o), Vector2.ONE * (half + o) * 2.0), Color(OUTLINE, colour.a))
			_tri_rect(Rect2(at - Vector2.ONE * half, Vector2.ONE * half * 2.0), colour)


## The active quest's target at `at` (k: its size, 1 on the minimap): F (2026-11-08) "mark the
## quest I took much stronger on the map and the minimap". A soft glow in the quest's colour
## breathes under it, a ring pulses out, and the pin itself is a size up, so the one thing the
## player is doing outshines every start badge and street-job icon (into the overlay's batch).
func active_pin(at: Vector2, k: float, colour: Color) -> void:
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006)
	for g: Array in [[12.0, 0.12], [9.0, 0.2], [6.8, 0.3]]:
		_tri_fan(at, (float(g[0]) + 2.0 * pulse) * pt * k, 0.0, TAU, Color(colour, float(g[1]) * (0.7 + 0.3 * pulse)))
	var r0 := (5.4 + 3.0 * pulse) * pt * k
	_tri_ring(at, r0, r0 + 1.3 * pt * k, 0.0, TAU, Color(1, 1, 1, 0.85 * (1.0 - pulse)))
	side_pin(at, 1.35 * k, colour)


## A side quest's target at `at` (k: its size): a dot in its colour inside a white ring, with the
## dark outline.
func side_pin(at: Vector2, k: float, colour: Color) -> void:
	_tri_fan(at, 4.0 * pt * k, 0.0, TAU, OUTLINE)
	_tri_fan(at, 3.1 * pt * k, 0.0, TAU, Color(1, 1, 1, 0.95))
	_tri_fan(at, 2.2 * pt * k, 0.0, TAU, colour)


## A five-point star (point up), `r` to a point, the inner corners at 0.45 r.
func _tri_star(at: Vector2, r: float, colour: Color) -> void:
	for i in 10:
		var a0 := -PI * 0.5 + PI * i / 5.0
		var a1 := -PI * 0.5 + PI * (i + 1) / 5.0
		var p0 := at + Vector2.from_angle(a0) * (r if i % 2 == 0 else r * 0.45)
		var p1 := at + Vector2.from_angle(a1) * (r if i % 2 == 1 else r * 0.45)
		_tri(at, p0, p1, colour, colour, colour)


## The main line's goal line (main.gd, a few times a second; its star is the registry's
## MapMarkers.MAIN_STAR).
func set_main_goal(pl: String, en: String) -> void:
	pl = Lang.pick(pl, en)
	en = ""
	main_goal = PackedStringArray([pl, en])


## The driving screen's one quiet line under the radio, what to do next ([] none; phone.gd `next_line`).
## It takes the strip's corner only while that corner is free, and never moves another panel.
func set_next_line(words: Array) -> void:
	var line := "" if words.is_empty() else Lang.pick(str(words[0]), str(words[1]))
	if line == _next_line.text:
		return
	_next_line.text = line
	_mark()


func _layout_next_line() -> void:
	_next_plate.hide()
	if _next_line.text == "" or _call_mode and call_visible():
		return
	var fs := _px(UiKit.T_LABEL * Access.text_scale)
	_next_line.add_theme_font_size_override("font_size", fs)
	var font := _next_line.get_theme_font("font")
	var pad := Vector2(10.0, 5.0) * pt
	var want := font.get_string_size(_next_line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 2.0
	var width := minf(want, NEXT_LINE_W * pt)
	var size_ := (Vector2(width, font.get_height(fs)) + pad * 2.0).ceil()
	var box := Rect2(Vector2(_safe.end.x - EDGE * pt - size_.x, _top_y).round(), size_)
	for r: Rect2 in _taken:
		if r.intersects(box):
			return
	_next_plate.position = box.position
	_next_plate.size = box.size
	_next_line.position = pad
	_next_line.size = box.size - pad * 2.0
	_next_plate.show()
	_taken.append(box)


## The garage loop: a diamond `r` from its centre to a corner, with the dark outline (two
## triangles each: no draw call of its own, it joins the overlay's batch).
func _tri_diamond(at: Vector2, r: float, colour: Color) -> void:
	for k: Array in [[r + 1.2 * pt, OUTLINE], [r, colour]]:
		var q: float = k[0]
		var c: Color = k[1]
		_tri(at + Vector2(0, -q), at + Vector2(q, 0), at + Vector2(0, q), c, c, c)
		_tri(at + Vector2(0, -q), at + Vector2(0, q), at + Vector2(-q, 0), c, c, c)


## Bind once at startup. The full map is built lazily on its first open.
func bind_map_settings(settings: Settings) -> void:
	map_settings = settings
	settings.map_night_changed.connect(set_map_night)
	set_map_night(settings.map_night)


## Change the base art only. The route, pins and icons keep their overlay colours. A player who
## never touched the map's sun / moon switch (settings.gd `map_look_chosen` false) keeps the
## minimap's old rule, night with the lamps (`set_clock_night`), and the light full map.
func set_map_night(_on := false) -> void:
	var chosen := map_settings != null and map_settings.map_look_chosen
	var on := chosen and map_settings.map_night
	_set_mini_night(on if chosen else _clock_night)
	if full_map != null:
		full_map.apply_look(on)


## Loop 2e: the lamps (time_of_day.gd `lights_on`, 0 day, 1 night; main.gd every frame) darken the
## minimap while the player has not chosen a map look.
func set_clock_night(amount: float) -> void:
	_clock_night = clampf(amount, 0.0, 1.0)
	if map_settings == null or not map_settings.map_look_chosen:
		_set_mini_night(_clock_night)


func _set_mini_night(amount: float) -> void:
	if is_equal_approx(amount, _night):
		return
	_night = amount
	if _mini_clip != null:
		_mini_clip.set_shader_parameter("night", _night)
		_minimap.queue_redraw()
		_mini_overlay.queue_redraw()


func set_car_marker(at: Vector2, show: bool) -> void:
	if show != _marker_visible or (show and at.distance_to(_marker) > 0.5):
		_marker = at
		_marker_visible = show
		_pad.queue_redraw()


## Loop MW-1: the notebook's record changed (a new entry): the open notebook page shows it.
func notebook_changed() -> void:
	if settings_panel != null and settings_panel.has_method("refresh_notebook"):
		settings_panel.refresh_notebook()


## Loop MW-1: the "?" in pixels of 1.3 pt (3 x 5) on a dark plate, collectibles' gold. Built
## once as triangles round (0, 0) (`_question_pts`, rebuilt when the point size changes); each
## mark is that array moved (one Transform2D on the packed array, no per-pixel script work).
const QUESTION := ["###", "..#", ".##", "...", ".#."]
const QUESTION_GOLD := UiKit.GOLD  # the one gold (was #f0b429)
var _question_pts := PackedVector2Array()
var _question_cols := PackedColorArray()
var _question_pt := 0.0


func _tri_question(at: Vector2, k := 1.0) -> void:
	if _question_pt != pt:
		_question_pt = pt
		var keep_pts := _tri_pts
		var keep_cols := _tri_cols
		_tri_pts = PackedVector2Array()
		_tri_cols = PackedColorArray()
		var px := 1.3 * pt
		var origin := -Vector2(1.5, 2.5) * px
		_tri_rect(Rect2(origin - Vector2.ONE * px, Vector2(5.0, 7.0) * px), OUTLINE)
		for row in QUESTION.size():
			var line: String = QUESTION[row]
			for col in line.length():
				if line[col] == "#":
					_tri_rect(Rect2(origin + Vector2(col, row) * px, Vector2(px, px)), QUESTION_GOLD)
		_question_pts = _tri_pts
		_question_cols = _tri_cols
		_tri_pts = keep_pts
		_tri_cols = keep_cols
	_tri_pts.append_array(Transform2D(0.0, Vector2(k, k), 0.0, at) * _question_pts)
	_tri_cols.append_array(_question_cols)


## Quest focus on or off (main.gd `_story_tick`, a few times a second; only when it changes): the
## rule table's QUEST context for both maps (map_markers.gd).
func set_quest_focus(focus: bool) -> void:
	quest_focus = focus
	if full_map != null and full_map.is_open():
		full_map.focus = focus


# --- loop 2d-1: the Łuber app's route (rides.gd) -------------------------------------------

## A card in the right-hand column under the top row, as wide as the room right of the car's
## spot allows (at most CARD_W points): the car stays in view (Łuber's request and result).
## The same card, recipe and point sizes; the next show_card() puts it back in the middle.
## F 2026-11-10: `face` names who is talking (a quest offer: "Stas"), and their portrait, or
## their initial on a disc, stands before the title (Portraits).
func show_side_card(title: String, body: String, buttons: PackedStringArray, accent: Color, title_en := "",
		body_en := "", stacked := false, face := "", optional := false) -> void:
	accent = Access.tint(accent)  # colour-safe (access.gd)
	_card_side = true
	if _call_mode:
		_set_call_mode(false)
	var width := side_card_width()
	# A side ticket must fit the actual column on a 4:3 display. Let its words wrap when needed.
	if optional:
		# The car stands a few points off the centre after a turn, and this card never covers it: at the full
		# width it then waited for room until its time was up (hunt 24: LATER on the first receipt, no card).
		width = minf(width, (_safe.end.x - maxf(car_zone().end.x, _cue_car_zone().end.x)) / pt - 2.0 * EDGE - CAR_DRIFT)
	_set_card_width(width)
	_side_call = true
	show_card(title, body, buttons, accent, false, title_en, body_en, stacked)
	_card_optional = optional
	_side_call = false
	if optional:
		_card_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_card_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for b: Button in _card_buttons.get_children():
			if b.custom_minimum_size.x > (width - 32.0) * pt:
				var label := b.get_child(0).get_child(0) as Label
				label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				b.custom_minimum_size.x = TOUCH * pt
		_card.reset_size()
	if face != "":
		_set_face(face, accent)
		_card.reset_size()
		_mark()


## The side card's width in points: from the car's spot (and a margin) to the safe area's edge.
func side_card_width() -> float:
	return clampf((_safe.end.x - car_zone().end.x) / pt - 2.0 * EDGE, 200.0, CARD_W)


## The card up came unasked to a driver at speed (start_circle.gd): with no clear spot for all its words it shows its
## title and buttons until the car stops, and never lies on the gas or the brake.
func brief_card() -> void:
	_card_brief = true
	_layout()


## The card at its own widths again after `_force_card` narrowed it.
func _card_back_wide() -> void:
	if _card_wide.size() > 4:
		_card_body.visible = _card_wide[4] > 0.5
		_card_body_en.visible = _card_wide[5] > 0.5
		if is_instance_valid(_card_art):
			_card_art.visible = true
	if not is_equal_approx(_card.custom_minimum_size.x, _card_wide[3]):
		_card_wide.clear()  # a new card set its own widths since
		return
	_card.custom_minimum_size.x = _card_wide[0]
	_card_body.custom_minimum_size.x = _card_wide[1]
	_card_body_en.custom_minimum_size.x = _card_wide[2]
	_card_wide.clear()
	for l: Label in [_card_body, _card_body_en]:
		l.update_minimum_size()
	_card.reset_size()


func _set_card_width(w: float) -> void:
	_card.custom_minimum_size.x = w * pt
	_wrap(_card_body, w - 32.0)
	_wrap(_card_body_en, w - 32.0)
	_card.reset_size()


## A radio caption already up slides out now (a ride card has come; dialogue.gd's host_hold
## keeps the next one back).
func ticker_out() -> void:
	if _ticker_on_shown.is_valid():
		# A report dismissed before its first visible frame cannot be confirmed by the fade.
		messages.complete(_ticker_item)
	elif _ticker_left > 0.4:
		_ticker_left = 0.4


## The focused moment on or off (see `hush`): on, what is up now fades out at once.
func set_hush(on: bool) -> void:
	hush = on
	if on:
		ticker_out()
		_note_left = minf(_note_left, 0.4)
		_toast_left = minf(_toast_left, 0.3)


## The app's route as a polyline in map coordinates (empty: none), drawn as dots on the minimap.
## Beta values (2026-11-04): `owner` names who drew it (route_line.gd's users: "jobs", "race"), so
## clear_minimap_route(owner) never wipes a route another activity has drawn since. `ids` gives
## the lane edge for each point when the caller knows it.
func set_minimap_route(points: PackedVector2Array, colour: Color, owner := "", ids := PackedInt32Array(),
		generation := -1, goal := Vector3.INF, source := "", replan := false) -> void:
	if goal != Vector3.INF and not markers.matches_leg(generation, goal, source):
		if generation > markers.target_generation:
			_waiting_route = {"points": points, "colour": colour, "owner": owner, "ids": ids,
					"generation": generation, "goal": goal, "source": source, "replan": replan}
		return
	_mini_route = points
	_mini_route_ids = ids
	_mini_route_colour = colour
	_mini_route_owner = owner
	_mini_route_generation = generation
	_mini_route_goal = goal
	_mini_route_source = source
	_mini_route_replan = replan


## A guide update for the old leg cannot consume an activity publication waiting for the new leg.
func _admit_waiting_route() -> void:
	if _waiting_route.is_empty() or int(_waiting_route.generation) > markers.target_generation:
		return
	var route := _waiting_route
	_waiting_route = {}
	if markers.matches_leg(route.generation, route.goal, route.source):
		set_minimap_route(route.points, route.colour, route.owner, route.ids, route.generation, route.goal,
				route.source, route.replan)


## A route can be placed before its destination. Expose it only while that leg is current.
func _route_current() -> bool:
	return not flying and (_mini_route_generation < 0 or markers.matches_leg(_mini_route_generation, _mini_route_goal, _mini_route_source))


## Ordinary ride legs can fall back to the route guide after a missed turn.
func minimap_route_replans() -> bool:
	return _mini_route_replan


## Takes the route off the minimap if `owner` drew the one on it now.
func clear_minimap_route(owner: String, clear_waiting := true) -> void:
	if clear_waiting and _waiting_route.get("owner", "") == owner:
		_waiting_route = {}
	if _mini_route_owner == owner:
		_mini_route = PackedVector2Array()
		_mini_route_ids = PackedInt32Array()
		_mini_route_owner = ""


## The minimap's route now (empty: none): the checks read it.
func minimap_route() -> PackedVector2Array:
	_admit_waiting_route()
	return _mini_route if _route_current() else PackedVector2Array()


## The lane edges corresponding to the route points, or empty when unknown.
func minimap_route_ids() -> PackedInt32Array:
	return _mini_route_ids if _route_current() else PackedInt32Array()


## Who drew the route now ("" for Łuber's; target_route.gd steps aside for any other).
func minimap_route_owner() -> String:
	return _mini_route_owner if _route_current() else ""


## The car (or helicopter) on the map and its heading there, as `update_minimap` got them last.
func minimap_car() -> Vector2:
	return _mini_car


func minimap_heading() -> Vector2:
	return _car_dir.rotated(-_mini_yaw)


## The route as one solid amber line on a dark outline (nav rethink 2026-12-13: the old squares
## every 37.5 m read as a barcode), cut at the minimap's rim, and the next junction's dot unless it
## sits under the car's mark; into the overlay's one triangle batch (loop 3g-1's _tri_*).
func _paint_minimap_route(centre: Vector2, s: float) -> void:
	var limit := _mini_radius - 2.5 * pt
	var reach := limit / s
	var runs: Array[PackedVector2Array] = []
	var run := PackedVector2Array()
	# The line starts at the car when the route starts near it (its lane point ahead), never across
	# a block (MINI_ROUTE_JOIN_M), so it doesn't float apart from the car's mark.
	var route := minimap_route()
	if _mini_car.distance_to(route[0]) <= MINI_ROUTE_JOIN_M:
		route = PackedVector2Array([_mini_car]) + route
	for i in route.size() - 1:
		var a := route[i]
		var b := route[i + 1]
		var cut := PackedVector2Array()
		if Geometry2D.get_closest_point_to_segment(_mini_car, a, b).distance_to(_mini_car) <= reach:
			cut = clip_to_circle(centre + ((a - _mini_car) * s).rotated(_mini_yaw),
					centre + ((b - _mini_car) * s).rotated(_mini_yaw), centre, limit)
		if cut.is_empty() or (not run.is_empty() and run[-1].distance_to(cut[0]) > 0.5):
			if run.size() >= 2:
				runs.append(run)
			run = PackedVector2Array()
		if not cut.is_empty():
			if run.is_empty():
				run.append(cut[0])
			run.append(cut[1])
	if run.size() >= 2:
		runs.append(run)
	for r in runs:
		tri_stroke(r, MINI_ROUTE_EDGE * pt, ROUTE_OUTLINE)
	for r in runs:
		tri_stroke(r, MINI_ROUTE_W * pt, ROUTE_AMBER)
	if _mini_turn.is_finite():
		var t := ((_mini_turn - _mini_car) * s).rotated(_mini_yaw)
		if t.length() > 11.0 * pt and t.length() < limit - 4.0 * pt:
			_tri_fan(centre + t, 4.3 * pt, 0.0, TAU, ROUTE_OUTLINE)
			_tri_fan(centre + t, 3.5 * pt, 0.0, TAU, Color.WHITE)
			_tri_fan(centre + t, 2.0 * pt, 0.0, TAU, ROUTE_AMBER)


## The minimap's reach (m, car to rim) the zoom eases toward at `speed` m/s.
static func mini_reach_for(speed: float) -> float:
	return lerpf(MINI_REACH_SLOW, MINI_REACH_FAST,
			clampf((speed * 3.6 - MINI_SLOW_KMH) / (MINI_FAST_KMH - MINI_SLOW_KMH), 0.0, 1.0))


## The next junction on the route for the minimap's dot (INF: none); target_route.gd sets it.
func set_minimap_turn(at: Vector2) -> void:
	_mini_turn = at


## The part of segment a-b inside the circle (c, r): its two ends, or empty when it misses.
static func clip_to_circle(a: Vector2, b: Vector2, c: Vector2, r: float) -> PackedVector2Array:
	var d := b - a
	var f := a - c
	var qa := d.dot(d)
	var qc := f.dot(f) - r * r
	if qa < 1e-6:
		return PackedVector2Array([a, b]) if qc <= 0.0 else PackedVector2Array()
	var qb := 2.0 * f.dot(d)
	var disc := qb * qb - 4.0 * qa * qc
	if disc <= 0.0:
		return PackedVector2Array()
	var root := sqrt(disc)
	var lo := maxf(0.0, (-qb - root) / (2.0 * qa))
	var hi := minf(1.0, (-qb + root) / (2.0 * qa))
	if lo >= hi:
		return PackedVector2Array()
	return PackedVector2Array([a + d * lo, a + d * hi])


## A solid polyline `w` px wide with round joins and ends (8-step discs), into the triangle batch.
func tri_stroke(pts: PackedVector2Array, w: float, col: Color) -> void:
	var h := w * 0.5
	var n_pts := pts.size()
	for k in n_pts:
		var p := pts[k]
		# A round cap at the ends and a round join only where the line bends (about 8 degrees or
		# more): a straight run's points add no triangles.
		var bend := k == 0 or k == n_pts - 1
		if not bend:
			var u := pts[k] - pts[k - 1]
			var v := pts[k + 1] - pts[k]
			bend = u.length_squared() < 1e-6 or v.length_squared() < 1e-6 or u.normalized().dot(v.normalized()) < 0.99
		if bend:
			for j in 8:
				_tri(p, p + _unit[j * 3] * h, p + _unit[j * 3 + 3] * h, col, col, col)
		if k + 1 < n_pts:
			var q := pts[k + 1]
			var seg := q - p
			if seg.length_squared() < 1e-6:
				continue
			var n := seg.normalized().orthogonal() * h
			_tri(p + n, q + n, q - n, col, col, col)
			_tri(p + n, q - n, p - n, col, col, col)


## Multiply the alpha of the batch's colours from index `from` on by `a` (1: nothing).
func _tri_fade(from: int, a: float) -> void:
	if a >= 1.0:
		return
	for k in range(from, _tri_cols.size()):
		var c := _tri_cols[k]
		c.a *= a
		_tri_cols[k] = c


# --- the wallet and the note card ------------------------------------------------------------

## The wallet sits under the minimap: a gold coin and the złoty, a pink star and the respect;
## a payment shows as "+54 zł" in green in the money's place for a moment (loop 2e: it used to
## float up over the minimap). The note card (an easter egg found) and the landmark card go
## under it.
func _build_wallet() -> void:
	_wallet = Control.new()
	_wallet.name = "wallet"
	_wallet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wallet.draw.connect(_draw_wallet)
	add_child(_wallet)
	_wallet_plate = UiKit.box(UiKit.NIGHT_CARD, UiKit.LINE2, pt, UiKit.R_PILL, 1.0, 0.0)
	_wallet_plate.anti_aliasing = true
	_cash = UiKit.line(_wallet, UiKit.WALLET_CASH, pt, T_SUB, 600, INK, HORIZONTAL_ALIGNMENT_LEFT)
	_respect = UiKit.line(_wallet, UiKit.WALLET_STARS, pt, T_SUB, 600, INK, HORIZONTAL_ALIGNMENT_LEFT)
	_note_style = _panel_box(8.0, 8.0)
	_note_style.set_border_width_all(0)
	_note_style.border_width_left = roundi(4.0 * pt)
	_note_style.border_color = ACCENT
	_note = PanelContainer.new()
	_note.name = "note"
	_note.add_theme_stylebox_override("panel", _note_style)
	_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", roundi(2.0 * pt))
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_note.add_child(rows)
	_note_title = _label(T_SUB, UiKit.NEON_PINK)
	rows.add_child(_note_title)
	_note_body = _label(T_BODY, INK)
	rows.add_child(_note_body)
	add_child(_note)

	var info_style := _note_style.duplicate() as StyleBoxFlat
	info_style.border_color = ACCENT
	_info_card = PanelContainer.new()
	_info_card.name = "info"
	_info_card.add_theme_stylebox_override("panel", info_style)
	_info_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", roundi(2.0 * pt))
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_info_card.add_child(lines)
	_info_title = _label(T_BODY, ACCENT)
	lines.add_child(_info_title)
	_info_pl = _label(T_BODY, INK)
	_info_en = _label(T_SUB, SUB)
	for l in [_info_pl, _info_en]:
		lines.add_child(l)
	add_child(_info_card)


func set_wallet(zl: int, respect: int, gained := 0) -> void:
	if zl != _wallet_zl or respect != _wallet_respect or gained != 0:
		_wallet_left = WALLET_SHOW
		_wallet.modulate.a = 1.0
	_wallet_zl = zl
	_wallet_respect = respect
	if gained != 0:
		_wallet_gain = gained
		_wallet_flash = WALLET_FLASH
		_goal_words = str(goal_text.call()) if gained > 0 and goal_text.is_valid() else ""
		_goal_left = PAID_TIME + GOAL_TIME if _goal_words != "" else 0.0
		if _goal_left > 0.0:  # the wallet stays up until the goal has been read and the total is back
			_wallet_left = maxf(_wallet_left, _goal_left + PAID_TIME)
	_wallet.queue_redraw()
	_mark()


## Seconds the payment itself stands in the money's place.
const PAID_TIME := 1.6


## The text in the money's place: the payment for its first PAID_TIME s, the goal saved for, the total.
func _money_text() -> String:
	if _wallet_flash > WALLET_FLASH - PAID_TIME:
		return ("+" if _wallet_gain > 0 else "") + _money(_wallet_gain)
	if _goal_left > 0.0:
		return _goal_words
	return _money(_wallet_zl)


## Keep the reference fields for ordinary balances, growing only for longer live values.
func _wallet_width() -> float:
	var money := maxf(UiKit.measure_text(_money(_wallet_zl), T_SUB, pt, UiKit.font_for(600)).x,
			UiKit.measure_text(_money_text(), T_SUB, pt, UiKit.font_for(600)).x)
	if _goal_left > 0.0:  # from the payment on, so the plate changes size once
		money = maxf(money, UiKit.measure_text(_goal_words, T_SUB, pt, UiKit.font_for(600)).x)
	_cash.size.x = maxf(UiKit.WALLET_CASH.size.x * pt, money)
	_respect.position.x = (UiKit.WALLET_STARS.position.x - UiKit.WALLET_CASH.size.x) * pt + _cash.size.x
	_respect.size.x = maxf(UiKit.WALLET_STARS.size.x * pt, UiKit.measure_text(str(_wallet_respect), T_SUB, pt, UiKit.font_for(600)).x)
	return _respect.position.x + _respect.size.x + pt


func _draw_wallet() -> void:
	_wallet.draw_style_box(_wallet_plate, Rect2(Vector2.ZERO, _wallet.size))
	var coin := UiKit.COIN * pt
	_wallet.draw_circle(coin, UiKit.COIN_R * pt, UiKit.COIN_EDGE, true, -1, true)
	_wallet.draw_circle(coin - Vector2.DOWN * pt, (UiKit.COIN_R - 1.0) * pt, ACCENT, true, -1, true)
	var colour := INK
	if _wallet_flash > WALLET_FLASH - PAID_TIME:
		colour = UiKit.GO.lerp(ACCENT, 0.5 + 0.5 * sin(_wallet_flash * 12.0))
	_cash.add_theme_color_override("font_color", colour)
	_cash.text = _money_text()
	_respect.text = str(_wallet_respect)
	var star := UiKit.WALLET_STAR
	star.position.x += _cash.size.x / pt - UiKit.WALLET_CASH.size.x
	_wallet.draw_texture_rect(UiKit.mark("star", _px(star.size.x)), Rect2(star.position * pt, star.size * pt), false, ACCENT)


static func _money(amount: int) -> String:
	var digits := str(absi(amount))
	var out := ""
	while digits.length() > 3:
		out = " " + digits.substr(digits.length() - 3) + out
		digits = digits.substr(0, digits.length() - 3)
	return ("-" if amount < 0 else "") + digits + out + " zł"


## A small card under the wallet for a few seconds (an easter egg found). The message director:
## during a quest, a chase or a scripted moment a note waits in the queue and shows after it
## (`priority` messages.gd: INFO by default; a quest's own message, the COTAM pin, is QUEST_LINE).
## Discoveries with changing titles supply a common heading and a short name for the combined card.
func show_note(title: String, body: String, colour: Color, priority := Messages.INFO, group := "", entry := "", objective_id := "") -> void:
	_sync_messages()
	var note := Messages.Note.new(title, body, colour, priority, messages.clock, group, entry)
	messages.request({"channel": "note", "priority": priority, "coalesce_key": note.group,
			"text_pl": title + "\n" + body, "note": note, "objective_id": objective_id})


func _show_note_now(item: Dictionary) -> void:
	_note_item = item
	var note: Messages.Note = item.get("note")
	if note == null:
		note = Messages.Note.new("", Lang.pick(item.text_pl, item.text_en), ACCENT, item.priority, item.at, "", "")
	if not item.has("credit"):
		cue("step")
	_note.modulate.a = 0.0
	var colour := Access.tint(note.colour)  # colour-safe (access.gd)
	_note_title.text = note.title
	_note_title.add_theme_color_override("font_color", colour.lerp(Color.WHITE, 0.2))
	_note_body.text = note.body
	_dress_line(_note)
	_show(_note, true)
	_note_hold = Messages.hold(item, Messages.NOTE_HOLD, Messages.NOTE_FADE)
	_note_left = _note_hold
	_mark()


## v0.8: a landmark's info card (it was tapped): the name and a line or two, on the message line.
## The player's own tap, so it asks with ALERT; a warning on the line still goes first (messages.gd).
func show_info(title: String, polish: String, english: String) -> void:
	_sync_messages()
	messages.request({"channel": "info", "priority": Messages.ALERT, "title": title, "text_pl": polish, "text_en": english,
			"full_pl": title + "\n" + polish, "full_en": title + "\n" + (english if english != "" else polish)})


func _show_info_now(item: Dictionary) -> void:
	_info_item = item
	_info_title.text = item.title
	_info_pl.text = Lang.pick(item.text_pl, item.text_en)
	_info_en.visible = false
	_dress_line(_info_card)
	_show(_info_card, true)
	_info_card.modulate.a = 0.0
	_info_left = INFO_S
	_mark()


# --- the pedals and the stick ----------------------------------------------------------------

func _brake_centre() -> Vector2:
	return _side(_brake_right())


## Where BRAKE is in the right-handed layout (the left-handed one mirrors it: `_side`).
func _brake_right() -> Vector2:
	if scheme == CLASSIC:
		# Left of GAS and a little lower, so the thumb rolls from one to the other.
		return Vector2(_safe.end.x - 156.0 * pt, _safe.end.y - 42.0 * pt)
	return Vector2(_safe.end.x - 56.0 * pt, _safe.end.y - 50.0 * pt)


## Accessibility (2026-11-01): the left-handed layout mirrors a point of the right-handed one
## across the safe area's middle (the pedals, the nitro, the helicopter's pads, Classic's strip
## and the ghost finger); right-handed, the point as it is.
func _side(p: Vector2) -> Vector2:
	return Vector2(_safe.position.x + _safe.end.x - p.x, p.y) if left_handed else p


## Accessibility (2026-11-01): the left-handed layout on or off (Settings → DOSTĘP; access.gd).
func set_left_handed(on: bool) -> void:
	if on == left_handed:
		return
	left_handed = on
	_mark()
	if _pad != null:
		_pad.queue_redraw()


## Whether a finger coming down at x (pixels) is on the stick's side of the screen: the left
## 60 %, or the right 60 % in the left-handed layout.
func _stick_side(x: float, width: float) -> bool:
	return x > width * 0.4 if left_handed else x < width * 0.6


## Loop 2a: the GAS pedal (Classic), where BRAKE is in the other schemes.
## The drag's shift button stands on GAZ's spot (the gas plate is not drawn under it).
func _gas_on_pill() -> bool:
	return scheme == CLASSIC and not flying and _pill.visible and pill_owner == "drag_shift"


func _gas_centre() -> Vector2:
	return _side(_gas_right())


## Where GAS is in the right-handed layout (the left-handed one mirrors it: `_side`).
func _gas_right() -> Vector2:
	return Vector2(_safe.end.x - 58.0 * pt, _safe.end.y - 52.0 * pt)


## The brake's touch radius (a little larger than drawn).
func _brake_reach() -> float:
	if _pedals_look():
		return ARROWS_BRAKE_REACH * pt
	return (CLASSIC_BRAKE_REACH if scheme == CLASSIC else BRAKE_REACH) * pt


## The brake's drawn radius (pt) for the scheme and layout now.
func _brake_r() -> float:
	if _pedals_look():
		return ARROWS_BRAKE_R
	return CLASSIC_BRAKE_R if scheme == CLASSIC else BRAKE_R


## F 2026-11-13: the arrows layout is up (Classic, on the ground, touch, arrows chosen in Settings).
func _arrows_on() -> bool:
	return arrows_layout and scheme == CLASSIC and not flying and not touch_off


## F 2026-11-14: Classic on the ground with touch: GAZ and HAMULEC are the see-through pedal plates
## (the arrows layout's look) whichever steering is chosen, the arrows or the slider.
func _pedals_look() -> bool:
	return scheme == CLASSIC and not flying and not touch_off


## The arrows' centres: -1 the left arrow, +1 the right one. Bottom left in the right-handed layout;
## the left-handed one puts them bottom right, still the left arrow on the left.
func _arrow_centre(side: int) -> Vector2:
	var y := _safe.end.y - 50.0 * pt
	if left_handed:
		var x1 := _safe.end.x - (52.0 + ARROW_STEP) * pt
		return Vector2(x1 if side < 0 else x1 + ARROW_STEP * pt, y)
	var x0 := _safe.position.x + 52.0 * pt
	return Vector2(x0 if side < 0 else x0 + ARROW_STEP * pt, y)


## Which arrow a point is on (-1 left, +1 right, 0 neither), nearest first.
func _on_arrow(p: Vector2) -> int:
	if not _arrows_on() or _pedals_hidden:
		return 0
	var dl := p.distance_to(_arrow_centre(-1))
	var dr := p.distance_to(_arrow_centre(1))
	if minf(dl, dr) >= ARROW_REACH * pt:
		return 0
	return -1 if dl < dr else 1


## The steering the arrows ask for: +1 left held, -1 right held, 0 none or both (drive_controls.gd
## ramps it).
func arrows() -> int:
	return int(steer_left) - int(steer_right)


## Settings → Jazda → Sterowanie: the arrows layout (true) or the sliding strip (false).
func set_arrows_layout(on: bool) -> void:
	if on == arrows_layout:
		return
	arrows_layout = on
	release_all()
	_mark()


## Where Classic's steering strip is hinted until a thumb comes down.
func _strip_hint_centre() -> Vector2:
	var x := maxf(_safe.position.x + 110.0 * pt, _screen.x * 0.16)
	return Vector2(_screen.x - x if left_handed else x, _safe.end.y - 60.0 * pt)


func _on_pedals(p: Vector2) -> bool:
	if flying or _pedals_hidden or touch_off:
		return false
	return p.distance_to(_brake_centre()) < _brake_reach() or (scheme == CLASSIC and p.distance_to(_gas_centre()) < GAS_REACH * pt) \
			or _on_nitro(p) or _on_arrow(p) != 0


## G13: the nitro's centre. N1: in Classic right above GAS (the gas thumb slides up onto it); in
## Point and Fixed left of BRAKE as before (mirrored in the left-handed layout; none in the
## helicopter).
func _nitro_centre() -> Vector2:
	if scheme == CLASSIC:
		return _side(_gas_right() + Vector2(0.0, -(GAS_R + NITRO_CLEAR + NITRO_R)) * pt)
	var r := _brake_r()
	return _side(_brake_right() + Vector2(-(r + NITRO_CLEAR + NITRO_R), r - NITRO_R) * pt)


## G13c leftover (2026-11-03): the pad is in use and the nitro bought: its disc stays as the
## tank's gauge (the touch pedals are gone; LB / RB burn it).
func _pad_nitro_shown() -> bool:
	return (pad_mode or keys_mode) and touch_off and nitro_owned and not flying and not _pedals_hidden


## G13: a touch at `p` is on the nitro's disc.
func _on_nitro(p: Vector2) -> bool:
	return nitro_owned and not touch_off and not flying and not _pedals_hidden and p.distance_to(_nitro_centre()) < NITRO_REACH * pt


## Consume touch edges even if the finger was released between game frames.
func consume_nitro_taps() -> int:
	var taps := _nitro_taps
	_nitro_taps = 0
	return taps


## A horn in the nitro's place, with the same finger, key and pad button: only with the zoo's trailer on (boar_rush.gd).
## `ready`: how rested it is (0..1). `lit`: somebody would hear it, the disc pulses.
var horn_on := false
var _horn_ready := 1.0
var _horn_lit := false


func set_horn(on: bool, ready: float, lit: bool) -> void:
	if on != horn_on and _pad != null:
		_pad.queue_redraw()
	horn_on = on
	_horn_ready = ready
	_horn_lit = lit


## G13: the nitro's state from the car (main.gd, every frame): owned (the disc shows), the kit's
## fill, N1's bottles and whether one burns. The disc redraws only when it would visibly change.
func set_nitro(owned: bool, charge: float, bottles := 2, burning := false) -> void:
	if horn_on:  # the lent truck's horn has the disc (`set_horn`)
		owned = true
		charge = _horn_ready
		bottles = 1
		burning = _horn_lit and Time.get_ticks_msec() % 500 < 300
	var q := roundf(charge * 48.0) / 48.0
	if owned == nitro_owned and is_equal_approx(q, nitro_charge) and bottles == nitro_bottles and burning == nitro_burning:
		return
	nitro_bottles = maxi(1, bottles)
	nitro_burning = burning
	if not owned:
		_nitro_taps = 0
		_nitro_press = false
		nitro_held = false
		_nitro_index = -1
	nitro_owned = owned
	nitro_charge = q
	if _pad != null:
		_pad.queue_redraw()


## Lets go of both arrows.
func _drop_arrows() -> void:
	steer_left = false
	steer_right = false
	_left_index = -1
	_right_index = -1


## Loop 2a: the on-screen controls for a control scheme (drive_controls.gd).
func set_scheme(s: int) -> void:
	scheme = s
	_drop_arrows()
	gas = false
	_gas_index = -1
	_gas_more.clear()
	brake = false
	_brake_index = -1
	_brake_more.clear()
	_pad.queue_redraw()
	_mark()


## True while the stick's (or steering strip's) finger is down.
func stick_active() -> bool:
	return _stick_index != -1


## The controls plan PR 2: a second finger waits as a maybe-pinch (`_pinch_wait`); once the span
## between it and the steering thumb changes by PINCH_SPREAD, the steering thumb joins the pinch.
func _drag_pinch_wait(drag: InputEventScreenDrag) -> void:
	if _stick_index == -1 or not _free_touches.has(_pinch_wait):
		_pinch_wait = -1
		return
	var other: Vector2 = drag.position if drag.index == _pinch_wait else _free_touches[_pinch_wait]
	var thumb: Vector2 = drag.position if drag.index == _stick_index else _stick_point
	if absf(other.distance_to(thumb) - _pinch_wait_span) < PINCH_SPREAD * pt:
		return
	_free_touches[_stick_index] = thumb
	_free_touches[_pinch_wait] = other
	_stick_index = -1
	stick = Vector2.ZERO
	_pinch_wait = -1
	_pinch_distance = _pinch_span()
	_twist_angle = _pinch_angle()
	_twist = 0.0


## The controls plan PR 2: whether `p` is close to GAZ, HAMULEC or the nitro (a thumb that missed them).
func _near_pedals(p: Vector2) -> bool:
	if flying or touch_off:
		return false
	var near := PEDAL_MISS * pt
	return p.distance_to(_brake_centre()) < _brake_reach() + near or (scheme == CLASSIC and p.distance_to(_gas_centre()) < GAS_REACH * pt + near) \
			or (nitro_owned and p.distance_to(_nitro_centre()) < NITRO_R * pt + near)


## The steering strip: left / right only. Its centre stays put until the thumb lifts, and travel stops
## at the strip's end, so the thumb back where it started always steers straight (F 2026-12-22). A
## centre that followed the thumb left 7 / 27 / 85 % of lock the wrong way after a 50 / 60 / 80 pt swipe.
## Near the screen's edge the travel towards it is only what the glass has left, still to full lock.
func _strip_to(p: Vector2) -> void:
	var dx := p.x - _stick_origin.x
	var glass := _stick_origin.x if dx < 0.0 else _screen.x - _stick_origin.x
	var reach := clampf(glass, STRIP_EDGE * pt, STICK_R * pt)
	dx = clampf(dx, -reach, reach)
	_stick_point = Vector2(_stick_origin.x + dx, _stick_origin.y)
	stick = Vector2(dx / reach, 0.0)


## The slider loop: whether `p` is on the hinted strip (its plate and STRIP_HINT_GRACE round it),
## where a thumb steers from the strip's centre instead of from where it landed.
func _on_strip_hint(p: Vector2) -> bool:
	var o := _strip_hint_centre()
	var g := STRIP_HINT_GRACE * pt
	return absf(p.x - o.x) <= (STRIP_HINT_HALF.x * pt + g) and absf(p.y - o.y) <= (STRIP_HINT_HALF.y * pt + g)


## The slider loop: the knob's radius (pt) `ms` after the thumb came down: STRIP_KNOB_REST growing
## to STRIP_KNOB_HELD over STRIP_KNOB_GROW ms (eased), so the press shows.
static func strip_knob_r(ms: float) -> float:
	return lerpf(STRIP_KNOB_REST, STRIP_KNOB_HELD, smoothstep(0.0, STRIP_KNOB_GROW, ms))


## Loop 2a, for screenshots and replays (--stick=x,y --pedal=gas|brake): hold the stick at a
## deflection with its centre at `origin` (screen pixels), and a pedal.
func hold_stick(origin: Vector2, v: Vector2) -> void:
	_stick_index = 99
	_stick_origin = origin
	var radius := STICK_R * pt
	_stick_point = origin + (Vector2(v.x, 0.0) if scheme == CLASSIC else v) * radius
	stick = Vector2(v.x, 0.0) if scheme == CLASSIC else v
	_pad.queue_redraw()


func hold_pedal(which: String) -> void:
	if which == "gas":
		_gas_index = 98
		gas = true
	elif which == "brake":
		_brake_index = 97
		brake = true
	elif which == "left" or which == "right":  # F 2026-11-13: an arrow held, for shots of the arrows layout
		_left_index = 96 if which == "left" else -1
		_right_index = 96 if which == "right" else -1
		steer_left = which == "left"
		steer_right = which == "right"
		_gas_index = 98
		gas = true
	elif which == "nitro":  # G13b: gas and the nitro disc, for shots of the flame
		_gas_index = 98
		gas = true
		nitro_held = true
		nitro_pulse = true  # N1: a tap fires one bottle; main.gd keeps one burning for the shots
	_pad.queue_redraw()


## Consume a touch that may already have been released before the next input frame.
func take_nitro_press() -> bool:
	var pressed := _nitro_press
	_nitro_press = false
	return pressed


## Lets go of everything held (the settings panel opened over the game).
func release_all() -> void:
	_nitro_taps = 0
	_nitro_press = false
	_drop_arrows()
	_stick_index = -1
	_strip_anchor = false
	stick = Vector2.ZERO
	_brake_index = -1
	_brake_more.clear()
	brake = false
	_nitro_index = -1
	nitro_held = false
	_gas_index = -1
	_gas_more.clear()
	gas = false
	_climb_index = -1
	climb = 0.0
	_view_touch = -1
	_free_touches.clear()
	_fingers.clear()
	_pinch_wait = -1
	_taps.clear()
	_map_tap.clear()
	_pad.queue_redraw()


func open_settings(state: Dictionary) -> void:
	_close_history()
	release_all()
	# Above everything added to the HUD since (the minimap, the bubbles).
	move_child(settings_panel, -1)
	settings_panel.open(state)
	stand_alone(settings_panel)


func settings_open() -> bool:
	return settings_panel != null and settings_panel.is_open()


## F's asks (2026-10-30): the full-screen map on the car (map metres, its heading), with the
## notebook's places found (`found`); the "?" marks and the target are the minimap's. Main pauses.
func open_full_map(car_xz: Vector2, car_yaw: float, found: PackedVector2Array) -> void:
	_close_history()
	if _minimap == null:
		return
	release_all()
	if full_map == null:
		full_map = FullMap.new()
		full_map.name = "full_map"
		full_map.hud = self
		full_map.data = _map_data
		full_map.outline = _map_outline
		full_map.outside = _map_outside
		full_map.landmarks = map_landmarks
		full_map.bounds = _map_bounds
		_wait_map_art()
		full_map.prepared = _map_art
		_map_art = {}
		full_map.pt = pt
		full_map.safe = menu_rect()
		add_child(full_map)
	move_child(full_map, -1)
	full_map.scene_mark = _scene_mark
	full_map.search_area = _search_area
	full_map.found = found
	full_map.markers = markers
	full_map.focus = quest_focus
	full_map.flying = flying
	full_map.open(car_xz, car_yaw)


## Waits for the full map's art (setup_minimap's worker task), if it's still being made.
func _wait_map_art() -> void:
	if _map_art_task >= 0:
		WorkerThreadPool.wait_for_task_completion(_map_art_task)
		_map_art_task = -1


func _exit_tree() -> void:
	_wait_map_art()
	_wait_minimap()


func full_map_open() -> bool:
	return full_map != null and full_map.is_open()


## Phase 0.2: a card (a job's or a call's, a ride's, the full map) is up: ambient chatter waits
## (bubbles.gd cards_up, chatter.gd).
func cards_up() -> bool:
	return bool(_wants.get(_card, false)) or full_map_open()


const _UP_DOWN := [1, -1]


## The helicopter's climb (+1) and sink (-1) pads, stacked where the brake is.
func _climb_centre(direction: int) -> Vector2:
	return _side(Vector2(_safe.end.x - 56.0 * pt, _safe.end.y - (130.0 if direction > 0 else 44.0) * pt))


## Touches above this line belong to the top row (not the stick, not a tap on the city).
func _row_bottom() -> float:
	return (ROW_Y + ROW_H + 4.0) * pt


func _input(event: InputEvent) -> void:
	# Main doesn't receive input while paused. Observe the right stick
	# here too so a release inside a menu rearms the driving shortcut.
	if event is InputEventJoypadMotion and get_tree().paused:
		Gamepad.change_view(event)
	if alone_now() and _alone.get_script() == preload("res://scripts/delivery_choice.gd"):
		return
	if _lesson_input(event):
		get_viewport().set_input_as_handled()
		return
	if _coach_id != "" and _spot != "" and visible and not away and not get_tree().paused and event.is_pressed() \
			and (event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT)) \
			and _coach_ticket.is_visible_in_tree() and _coach_ticket.modulate.a > 0.0 \
			and skip_tips_rect().has_point(event.position):
		skip_tips()  # SKIP TIPS on a teaching cue (13 Dec); the touch drives nothing
		get_viewport().set_input_as_handled()
		return
	if pad_mode and event is InputEventScreenTouch and event.is_pressed():
		# The gamepad loop: a finger takes over from the pad, pedals and all, on this very touch.
		pad_mode = false
		set_touch_off(keys_mode or _touch_base)
		if _pill.visible:
			_label_pill()
	if away:
		return
	if not visible:
		# A screen that hides the HUD (club, lounge, padel, Kemal's counter, the opening) owns the
		# screen: no new touch starts a minimap tap, a landmark tap or a steer under it. A finger
		# lifted now still lets go of a pedal or the stick it held before the HUD hid (Astra 6.3
		# bug hunt 2026-12-12, D01/C-01: a tap on the hidden minimap paused the game invisibly).
		_map_tap = []
		_taps.clear()
		var lift := (event is InputEventScreenTouch or event is InputEventMouseButton) and not event.is_pressed()
		if not lift:
			return
	# Astra bug hunt 2026-12-07 C05: the phone scrim closes on press and owns the entire tap.
	if settings_open() or full_map_open() or phone_open():
		return  # the panel's buttons take every touch; nothing steers under it
	if _history_panel != null:
		if Gamepad.closes(event) or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
			_close_history()
			get_viewport().set_input_as_handled()
		return
	if get_tree().paused:
		# A modal pause (the garage card): only the minimap tap reaches through, so the map opens over
		# the card; no steer, pedal or landmark tap under it (Astra 6.3 hunt S3-58).
		if event is InputEventScreenTouch:
			_track_map_tap(event as InputEventScreenTouch)
		return
	if _card_pad_input(event):
		get_viewport().set_input_as_handled()
		return
	if keys_mode and MacMode.is_touch(event) and not modal_open() and _driving_press(event.position):
		set_keys_mode(false, _touch_base)
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		# A second finger does not emulate the mouse. Give it a complete
		# press/release of its own without stealing the steering finger.
		if touch.index > 0 and view_available():
			var over := _view_button.get_global_rect().has_point(touch.position)
			if touch.pressed and over:
				_map_tap.clear()
				_taps.clear()
				_view_touch = touch.index
			if touch.index == _view_touch:
				if not touch.pressed:
					_view_touch = -1
					if over and not touch.canceled:
						_view_button.pressed.emit()
				get_viewport().set_input_as_handled()
				return
		# Three fingers down together toggle the performance overlay.
		if touch.pressed:
			_fingers[touch.index] = Time.get_ticks_msec()
			if _fingers.size() == 3 and Time.get_ticks_msec() - int(_fingers.values().min()) < 400:
				perf_gesture.emit()
		else:
			_fingers.erase(touch.index)
		if not _lesson_touches.has(touch.index):
			_track_tap(touch)
		if touch.pressed:
			if _over_panel(touch.position):
				pass  # a button takes it
			elif _climb_pads() and (touch.position.distance_to(_climb_centre(1)) < PAD_REACH * pt
					or touch.position.distance_to(_climb_centre(-1)) < PAD_REACH * pt):
				_climb_index = touch.index
				climb = 1.0 if touch.position.distance_to(_climb_centre(1)) < touch.position.distance_to(_climb_centre(-1)) else -1.0
			elif _on_nitro(touch.position):
				if not nitro_held:
					if capture_nitro_taps:
						_nitro_taps += 1
					else:
						_nitro_press = true
				_nitro_index = touch.index
				nitro_held = true
				_pad.queue_redraw()
			elif _on_arrow(touch.position) != 0:
				# F 2026-11-13: an arrow (a second finger on the other arrow holds both: straight on).
				if _on_arrow(touch.position) < 0:
					_left_index = touch.index
					steer_left = true
				else:
					_right_index = touch.index
					steer_right = true
			elif not touch_off and not flying and scheme == CLASSIC and touch.position.distance_to(_gas_centre()) < GAS_REACH * pt:
				_pedal_down(true, touch.index)
			elif not touch_off and not flying and touch.position.distance_to(_brake_centre()) < _brake_reach():
				_pedal_down(false, touch.index)
			elif not _arrows_on() and _stick_start(touch.position) and _stick_index == -1:
				_stick_index = touch.index
				_stick_origin = touch.position
				_stick_point = touch.position
				stick = Vector2.ZERO
				_stick_down_ms = Time.get_ticks_msec()
				_strip_anchor = false
				if scheme == CLASSIC and not flying and _on_strip_hint(touch.position):
					_strip_anchor = true
					# The slider loop (tester 2026-12-05: "the slider should move left and right"):
					# a thumb that lands on the hinted strip steers from the strip's own centre,
					# so a touch on its arrow steers that way at once (before, the strip centred
					# under the thumb wherever it landed, so a tap on an arrow steered zero).
					_stick_origin = Vector2(_strip_hint_centre().x, touch.position.y)
					_strip_to(touch.position)
				elif scheme == CLASSIC and not flying:
					# The thumb's own place steers straight. Only on the last STRIP_EDGE pt of the
					# glass does the centre sit inside it, so that way still reaches full lock.
					_stick_origin.x = clampf(touch.position.x, STRIP_EDGE * pt, _screen.x - STRIP_EDGE * pt)
					_strip_to(touch.position)
			elif touch.position.y > _row_bottom():
				# The follow-camera loop: a second finger while the stick's finger has hardly moved
				# is a pinch (the first finger always took the stick, so a pinch on the left half
				# drove the car instead of zooming).
				# The controls plan PR 2 (Astra 2026-12-05): a right thumb that just misses GAZ used to
				# take the steering thumb into a pinch at once (the player had to lift and touch again).
				# Now the steering thumb turns into a pinch only once the two fingers really spread or
				# close by PINCH_SPREAD (`_drag_pinch_wait`), and never for a finger near the pedals.
				if _stick_index != -1 and not _strip_anchor and stick.length() < PINCH_STICK and not _near_pedals(touch.position):
					_pinch_wait = touch.index
					_pinch_wait_span = touch.position.distance_to(_stick_point)
				_free_touches[touch.index] = touch.position
				_pinch_distance = _pinch_span()
				_twist_angle = _pinch_angle()
				_twist = 0.0
		else:
			if touch.index == _pinch_wait or touch.index == _stick_index:
				_pinch_wait = -1
			if touch.index == _stick_index:
				_stick_index = -1
				_strip_anchor = false
				stick = Vector2.ZERO
			_pedal_up(false, touch.index)
			if touch.index == _left_index:
				_left_index = -1
				steer_left = false
			if touch.index == _right_index:
				_right_index = -1
				steer_right = false
			if touch.index == _nitro_index:
				_nitro_index = -1
				nitro_held = false
				_pad.queue_redraw()
			_pedal_up(true, touch.index)
			if touch.index == _climb_index:
				_climb_index = -1
				climb = 0.0
			_free_touches.erase(touch.index)
			_pinch_distance = _pinch_span()
			_twist_angle = _pinch_angle()
			_twist = 0.0
		_pad.queue_redraw()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if _taps.has(drag.index) and drag.position.distance_to(_taps[drag.index][0]) > 10.0 * pt:
			_taps.erase(drag.index)  # a drag (steering, a pinch), not a tap
		if _pinch_wait != -1 and (drag.index == _pinch_wait or drag.index == _stick_index):
			_drag_pinch_wait(drag)
		if _free_touches.has(drag.index):
			_free_touches[drag.index] = drag.position
			var span := _pinch_span()
			if span > 0.0 and _pinch_distance > 0.0:
				pinched.emit(span / _pinch_distance)
			_pinch_distance = span
			# Loop 2e: two fingers turning together: every TWIST radians, a 90° turn of the view
			# (main.gd only takes it with the fixed camera).
			if _free_touches.size() == 2:
				var angle := _pinch_angle()
				_twist += wrapf(angle - _twist_angle, -PI, PI)
				_twist_angle = angle
				if absf(_twist) >= TWIST:
					rotate_pressed.emit(1 if _twist > 0.0 else -1)
					_twist = 0.0
		if drag.index == _stick_index:
			var radius := STICK_R * pt
			var d := drag.position - _stick_origin
			if scheme == CLASSIC and not flying:
				_strip_to(drag.position)
			else:
				if d.length() > radius:
					_stick_origin += d.normalized() * (d.length() - radius)
				_stick_point = drag.position
				stick = (_stick_point - _stick_origin) / radius
			_pad.queue_redraw()
		elif (drag.index == _left_index or drag.index == _right_index) and _arrows_on():
			# A thumb rolling from one arrow to the other switches arrows without lifting; off both,
			# the arrow it came down on stays held (a thumb drifts, the turn shouldn't drop).
			var on := _on_arrow(drag.position)
			if on < 0 and drag.index == _right_index and _left_index == -1:
				_right_index = -1
				steer_right = false
				_left_index = drag.index
				steer_left = true
				_pad.queue_redraw()
			elif on > 0 and drag.index == _left_index and _right_index == -1:
				_left_index = -1
				steer_left = false
				_right_index = drag.index
				steer_right = true
				_pad.queue_redraw()
		elif scheme == CLASSIC and not flying:
			var on_gas := drag.index == _gas_index or _gas_more.has(drag.index)
			var on_brake := drag.index == _brake_index or _brake_more.has(drag.index)
			# N1: the gas thumb slid up onto the nitro (it stands right above GAS): a bottle fires
			# (the press is the tap; car.gd) and the gas stays on; sliding back down lets it go.
			if drag.index == _gas_index:
				var on_n := _on_nitro(drag.position)
				if on_n and _nitro_index == -1:
					_nitro_index = drag.index
					if not nitro_held:
						if capture_nitro_taps:
							_nitro_taps += 1
						else:
							_nitro_press = true
					nitro_held = true
					_pad.queue_redraw()
				elif not on_n and _nitro_index == drag.index:
					_nitro_index = -1
					nitro_held = false
					_pad.queue_redraw()
			# A thumb sliding from one pedal to the other switches pedals without lifting.
			if on_gas or on_brake:
				var to_gas := drag.position.distance_to(_gas_centre())
				var to_brake := drag.position.distance_to(_brake_centre())
				if on_brake and to_gas < GAS_REACH * pt and to_gas < to_brake:
					_pedal_up(false, drag.index)
					_pedal_down(true, drag.index)
					_pad.queue_redraw()
				elif on_gas and to_brake < _brake_reach() and to_brake < to_gas:
					_pedal_up(true, drag.index)
					_pedal_down(false, drag.index)
					_pad.queue_redraw()
	if not flying and _drive_input(event):
		if event is InputEventScreenDrag and _lesson_touches.has(event.index):
			_lesson_touches[event.index][2] = -1
		# 13 Dec (onboarding quick fixes): only a steer or gas takes the ghost finger away and counts
		# as the guide's "finger met"; a tap on a toast, a menu or Skip no longer does.
		input_ms = maxi(1, Time.get_ticks_msec())
		if _finger:
			ghost_finger(false)
		if await_drive_input:
			await_drive_input = false
			input_kind = "key" if event is InputEventKey else "pad" if (event is InputEventJoypadMotion or event is InputEventJoypadButton) else "touch"
			first_drive_input.emit()


func _stick_start(p: Vector2) -> bool:
	return p.y > _row_bottom() and (_stick_side(p.x, _screen.x) or _lesson_car_control(p))


func _lesson_car_control(p: Vector2) -> bool:
	return _lesson_index >= 0 and scheme != CLASSIC and not touch_off and _cue_car_zone().has_point(p)


## Only a steering or gas action accepted by the current scheme. A resting thumb can
## still become a tap or a pinch, and automatic gas has no touch index.
func _drive_input(event: InputEvent) -> bool:
	if event is InputEventKey:
		if not event.pressed or event.echo:
			return false
		var key: Key = event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
		return key in [KEY_A, KEY_LEFT, KEY_D, KEY_RIGHT, KEY_W, KEY_UP] or (scheme != CLASSIC and key in [KEY_S, KEY_DOWN])
	if event is InputEventJoypadMotion:
		if event.axis == JOY_AXIS_TRIGGER_RIGHT:
			return scheme == CLASSIC and event.axis_value > Gamepad.TRIGGER
		return (event.axis == JOY_AXIS_LEFT_X or (scheme != CLASSIC and event.axis == JOY_AXIS_LEFT_Y)) \
				and absf(event.axis_value) > Gamepad.DEAD
	if event is InputEventScreenTouch and not event.pressed:
		return false
	if not (event is InputEventScreenTouch or event is InputEventScreenDrag):
		return false
	var finger: int = event.index
	if finger == _stick_index:
		return absf(stick.x) > DriveControls.STEER_DEAD if scheme == CLASSIC else stick.length() > DriveControls.DEAD
	return finger == _gas_index or _gas_more.has(finger) or finger == _left_index or finger == _right_index


## Add a finger while a live owner keeps the pedal held.
func _pedal_down(is_gas: bool, index: int) -> void:
	var owner := _gas_index if is_gas else _brake_index
	var more := _gas_more if is_gas else _brake_more
	if owner != index and _fingers.has(owner):
		more[index] = true
	elif is_gas:
		_gas_index = index
		gas = true
	else:
		_brake_index = index
		brake = true


## Promote a remaining finger when the owner lifts or moves to the other pedal.
func _pedal_up(is_gas: bool, index: int) -> void:
	var more := _gas_more if is_gas else _brake_more
	more.erase(index)
	if index != (_gas_index if is_gas else _brake_index):
		return
	var next := -1 if more.is_empty() else int(more.keys()[0])
	more.erase(next)
	if is_gas:
		_gas_index = next
		gas = next >= 0
	else:
		_brake_index = next
		brake = next >= 0


## Any held driving control can cancel a cinematic, regardless of the control scheme.
func driver_input() -> bool:
	if stick_active() or gas or brake or steer_left or steer_right or nitro_held or climb != 0.0:
		return true
	if Gamepad.stick() != Vector2.ZERO or Gamepad.gas() or Gamepad.brake() or Gamepad.nitro():
		return true
	for key: Key in [KEY_A, KEY_D, KEY_W, KEY_S, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_SPACE, KEY_SHIFT, KEY_F]:
		if Input.is_physical_key_pressed(key):
			return true
	return false


## F's asks (2026-10-30): a tap on the minimap (down and up on it within 0.35 s and 10 pt) opens the
## full map. Its own function so a modal pause can let this one gesture through (`_input`).
func _track_map_tap(touch: InputEventScreenTouch) -> void:
	# Only a minimap on screen takes the tap (screens v3: hidden under a screen standing alone).
	if touch.pressed and _minimap != null and _minimap.is_visible_in_tree() and _minimap.get_global_rect().has_point(touch.position) and _map_tap.is_empty():
		_map_tap = [touch.index, touch.position, Time.get_ticks_msec()]
	elif not touch.pressed and not _map_tap.is_empty() and touch.index == int(_map_tap[0]):
		var quick := not touch.canceled and touch.position.distance_to(_map_tap[1]) <= 10.0 * pt and Time.get_ticks_msec() - int(_map_tap[2]) <= 350
		_map_tap = []
		if quick:
			map_pressed.emit()
	elif touch.pressed:
		_map_tap = []  # a second finger


## A tap: one finger down and up again within 0.35 s and 10 pt, not on a control, the pedals
## or the climb pads, and not part of a pinch. It goes out as `tapped`; the stick it may have
## started never moved, so the car is not steered by it.
func _track_tap(touch: InputEventScreenTouch) -> void:
	_track_map_tap(touch)
	if touch.pressed:
		var p := touch.position
		var on_control := _over_panel(p) or p.y < _row_bottom() or (_minimap != null and _minimap.get_global_rect().has_point(p)) \
				or (_climb_pads() and (p.distance_to(_climb_centre(1)) < PAD_REACH * pt or p.distance_to(_climb_centre(-1)) < PAD_REACH * pt)) \
				or _on_pedals(p)
		if not on_control and _taps.is_empty():
			_taps[touch.index] = [p, Time.get_ticks_msec()]
		else:
			_taps.clear()  # a second finger: a pinch
		return
	if not _taps.has(touch.index):
		return
	var start: Array = _taps[touch.index]
	_taps.erase(touch.index)
	if not touch.canceled and touch.position.distance_to(start[0]) <= 10.0 * pt and Time.get_ticks_msec() - int(start[1]) <= 350:
		tapped.emit(touch.position)


func _pinch_span() -> float:
	if _free_touches.size() != 2:
		return 0.0
	var points: Array = _free_touches.values()
	return (points[0] as Vector2).distance_to(points[1])


## The angle of the line between the two free fingers (0 with fewer or more).
func _pinch_angle() -> float:
	if _free_touches.size() != 2:
		return 0.0
	var points: Array = _free_touches.values()
	return ((points[1] as Vector2) - (points[0] as Vector2)).angle()


## Polish over English, centred on a pedal (the Polish word smaller if it would not fit).
func _pad_words(c: Vector2, r: float, pl: String, en: String) -> void:
	pl = Lang.pick(pl, en.to_upper())
	en = ""
	var font := ThemeDB.fallback_font
	var fs := _px(T_SUB)
	if font.get_string_size(pl, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r * 2.0 - 10.0 * pt:
		fs = _px(T_LABEL)
	var es := _px(T_LABEL)
	var w := font.get_string_size(pl, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var ew := font.get_string_size(en, HORIZONTAL_ALIGNMENT_LEFT, -1, es).x
	_pad.draw_string(font, c + Vector2(-w * 0.5, -1.0 * pt), pl, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)
	_pad.draw_string(font, c + Vector2(-ew * 0.5, es * 0.95), en, HORIZONTAL_ALIGNMENT_LEFT, -1, es, SUB)


## Loop 2e: a round control on a solid plate in the card recipe (it used to be a 1-px ring that
## vanished over trees); held, it lights up in the accent.
func _plate(c: Vector2, r: float, held: bool) -> void:
	_pad.draw_circle(c, r, CARD_BG)
	if held:
		_pad.draw_circle(c, r, Color(1, 0.82, 0.25, 0.32))
	_pad.draw_arc(c, r - 0.6 * pt, 0, TAU, 40, ACCENT if held else Color(1, 1, 1, 0.3), 1.3 * pt)


## Loop 3h slice 4: the ghost finger on or off (first10.gd; any touch or key turns it off).
func ghost_finger(on: bool) -> void:
	if on == _finger or (on and _lesson_index >= 0):
		return
	_finger = on
	_finger_t = 0.0
	_dirty = true  # PT-26: the hint's room (panel_rects) comes and goes with it
	_pad.queue_redraw()


func finger_shown() -> bool:
	return _finger


## The controls in one line [pl, en] for the scheme and input now: the ghost finger's words, and
## the first minute's controls card (first10.gd `_show_controls`, F 2026-12-14).
func finger_words() -> Array:
	var lines: Array
	if scheme == CLASSIC:
		lines = ["Przesuń w lewo / prawo i trzymaj GAZ", "Slide left / right to steer, hold GAS to go"]
		if _arrows_on():
			lines = ["Strzałki: skręt · trzymaj GAZ", "Arrows steer, hold GAS to go"]
		if pad_mode:
			lines = [Gamepad.fmt("Lewa gałka: skręt · {rt}: gaz · {lt}: hamulec"), Gamepad.fmt("Left stick steers, {rt} gas, {lt} brake")]
		elif touch_off:
			lines = ["A / D: skręt · W: gaz · S: hamulec", "A / D steer, W gas, S brake"]
	else:
		lines = ["Połóż palec i wskaż, dokąd jechać", "Put a finger down and point the way"]
		if pad_mode:
			lines = ["Lewa gałka: wskaż, dokąd jechać", "Left stick: point the way"]
		elif touch_off:
			lines = ["W A S D albo strzałki: jazda", "W A S D or the arrow keys to drive"]
	return lines


## The ghost finger's hint for the scheme and input now, in the chosen language (the second line
## stays empty, lang.gd `pair`): {"lines", "at" (the first
## line's baseline), "w"}; both _draw_finger and _draw_finger_classic draw it from here.
func _finger_hint() -> Dictionary:
	var font := ThemeDB.fallback_font
	var fs := _px(T_BODY)
	var fs2 := _px(T_SUB)
	var lines := finger_words()
	# 2026-12-07: one language (lang.gd); the first screen of a first start had shown both.
	lines = [Lang.pick(lines[0], lines[1]), ""]
	var w := maxf(font.get_string_size(lines[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x, font.get_string_size(lines[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x)
	var at: Vector2
	if _arrows_on():
		# Above the arrows, starting over the outer one.
		var a := _arrow_centre(1 if left_handed else -1)
		at = Vector2(a.x - ARROW_R * pt if not left_handed else a.x + ARROW_R * pt - w, a.y - ARROW_R * pt - fs2 - 14.0 * pt)
	elif scheme == CLASSIC:
		# Above the strip's plate (and its thumb), starting at the plate's outer end.
		var strip := _strip_hint_centre()
		at = Vector2(strip.x - 52.0 * pt if not left_handed else strip.x + 52.0 * pt - w, strip.y - 30.0 * pt - fs2 - 6.0 * pt)
	else:
		# Right of the stick's circle, level with it: above it the wallet and the minimap sit, below
		# it the credit line (the first shots had the hint under the wallet).
		at = _finger_origin() + Vector2(STICK_R * pt * 1.25 + 18.0 * pt, -(fs2 + 6.0 * pt) * 0.5)
	at.x = clampf(at.x, _safe.position.x + EDGE * pt, _safe.end.x - EDGE * pt - w)
	return {"lines": lines, "at": at, "w": w}


## PT-26: the box the ghost finger's hint takes on screen (both lines, a little margin).
func finger_hint_rect() -> Rect2:
	var font := ThemeDB.fallback_font
	var h := _finger_hint()
	var at: Vector2 = h["at"]
	var fs := _px(T_BODY)
	var fs2 := _px(T_SUB)
	var top := at.y - font.get_ascent(fs)
	var bottom := at.y + fs2 + 6.0 * pt + font.get_descent(fs2)
	return Rect2(at.x, top, float(h["w"]), bottom - top).grow(4.0 * pt)


## Where the ghost finger presses: the stick's side of the screen (main.gd's --stick spot).
func _finger_origin() -> Vector2:
	var x := maxf(_screen.x * 0.2, _safe.position.x + 70.0 * pt)
	return Vector2(_screen.x - x if left_handed else x, _screen.y * 0.68)


## The ghost finger: a fingertip that comes down, drags up and to the right (the way Point steers:
## point where to go) and lifts, every FINGER_LOOP s, with its trail and a two-line hint. With
## --no-touch (a desktop) only the hint, naming the keys. Classic (the default since 2026-11-04)
## has its own: _draw_finger_classic.
func _draw_finger() -> void:
	if scheme == CLASSIC:
		_draw_finger_classic()
		return
	var o := _finger_origin()
	var font := ThemeDB.fallback_font
	var k := fmod(_finger_t, FINGER_LOOP) / FINGER_LOOP
	var hint := _finger_hint()
	var lines: Array = hint["lines"]
	if not (pad_mode or touch_off):
		var press := clampf(k / 0.15, 0.0, 1.0) * clampf((1.0 - k) / 0.15, 0.0, 1.0)
		var drag := clampf((k - 0.2) / 0.55, 0.0, 1.0)
		drag = drag * drag * (3.0 - 2.0 * drag)
		var tip := o + Vector2(0.55, -0.85).normalized() * STICK_R * pt * 1.1 * drag
		_pad.draw_circle(o, STICK_R * pt, Color(CARD_BG, 0.35 * press))
		_pad.draw_arc(o, STICK_R * pt - 0.6 * pt, 0, TAU, 40, Color(1, 1, 1, 0.35 * press), 1.3 * pt)
		if drag > 0.02:
			_pad.draw_line(o, tip, Color(INK, 0.45 * press), 5.0 * pt)
		_pad.draw_circle(tip, 19.0 * pt, Color(OUTLINE, 0.35 * press))
		_pad.draw_circle(tip, 16.0 * pt, Color(INK, 0.8 * press))
	var fs := _px(T_BODY)
	var fs2 := _px(T_SUB)
	var at: Vector2 = hint["at"]
	var outline := _px(3.0)
	_pad.draw_string_outline(font, at, lines[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, outline, OUTLINE)
	_pad.draw_string(font, at, lines[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)
	var at2 := at + Vector2(0, fs2 + 6.0 * pt)
	_pad.draw_string_outline(font, at2, lines[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, outline, OUTLINE)
	_pad.draw_string(font, at2, lines[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, SUB)


## Classic's ghost finger (2026-11-04, Classic the default): one fingertip holds GAZ down, the
## other slides the steering strip left and right, every FINGER_LOOP s, with the two-line hint
## above the strip. On a pad or a keyboard only the hint, naming the buttons or keys.
func _draw_finger_classic() -> void:
	var font := ThemeDB.fallback_font
	var k := fmod(_finger_t, FINGER_LOOP) / FINGER_LOOP
	var strip := _strip_hint_centre()
	var hint := _finger_hint()
	var lines: Array = hint["lines"]
	if not (pad_mode or touch_off):
		var press := clampf(k / 0.12, 0.0, 1.0) * clampf((1.0 - k) / 0.12, 0.0, 1.0)
		# GAZ: held down for the whole loop (a soft ring pulses round it).
		var gc := _gas_centre()
		_pad.draw_arc(gc, (GAS_R + 6.0 + 4.0 * sin(k * TAU)) * pt, 0, TAU, 40, Color(ACCENT, 0.6 * press), 2.0 * pt)
		_pad.draw_circle(gc, 19.0 * pt, Color(OUTLINE, 0.35 * press))
		_pad.draw_circle(gc, 16.0 * pt, Color(INK, 0.8 * press))
		# The strip: the thumb slides right, back through the middle, left and home. The arrows
		# layout: the thumb taps the right arrow, then the left one.
		var tip := strip + Vector2(sin(k * TAU) * 32.0 * pt, 0)
		if _arrows_on():
			tip = _arrow_centre(1 if k < 0.5 else -1)
		else:
			_pad.draw_line(strip, tip, Color(INK, 0.45 * press), 5.0 * pt)
		_pad.draw_circle(tip, 19.0 * pt, Color(OUTLINE, 0.35 * press))
		_pad.draw_circle(tip, 16.0 * pt, Color(INK, 0.8 * press))
	var fs := _px(T_BODY)
	var fs2 := _px(T_SUB)
	var at: Vector2 = hint["at"]
	var outline := _px(3.0)
	_pad.draw_string_outline(font, at, lines[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, outline, OUTLINE)
	_pad.draw_string(font, at, lines[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)
	var at2 := at + Vector2(0, fs2 + 6.0 * pt)
	_pad.draw_string_outline(font, at2, lines[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, outline, OUTLINE)
	_pad.draw_string(font, at2, lines[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, SUB)


# --- first hour step 6: the spotlight -----------------------------------------------------------

## A hint (hints.gd): a ring that pulses round `target` and its words beside it, for `life` s or
## until `spotlight_off`. `target` is "minimap", "heli" (the HELI chip), "climb" (the helicopter's
## up pad), "brake", or "car" (the words over the car, no ring). One at a time: a new one takes the
## place of the last. Eight words at most (George Fan's rule, the spec's section 6).
func spotlight(target: String, words: String, life := 7.0) -> void:
	if _lesson_index >= 0:
		return
	_request_coach("", target, words, life)


## Messages admits the cue and returns its identity in the same request.
func _request_coach(id: String, target: String, words: String, life: float) -> bool:
	_sync_messages()
	return messages.request({"id": "spotlight", "channel": "coach", "priority": Messages.QUEST_LINE,
			"coach_id": id, "target": target, "text_pl": words, "text_en": words,
			"occupied": cards_up() or _finger, "life": life, "expires": life}) == Messages.SHOW


func _show_coach(item: Dictionary) -> void:
	_spot = item.get("target", "car")
	_spot_words = Lang.pick(item.text_pl, item.text_en)
	_coach_id = item.get("coach_id", "")
	_spot_t = 0.0
	_spot_item = item
	_spot_life = item.get("life", Messages.EXPIRY.coach)
	_coach_kicker.text = Lang.pick("WSKAZÓWKA", "TIP")
	_coach_words.text = _spot_words
	(_coach_skip_button.get_child(0) as Label).text = _skip_tips_word()  # both turn every tip off
	_coach_ticket.modulate.a = 0.0
	if item.has("lesson"):
		_set_lesson_ticket(item.lesson, _spot, item.title, _spot_words, item.done, item.side)
	_layout()  # Publish the ticket and its action on admission, before any frame or tap.


func spotlight_off() -> void:
	messages.withdraw("spotlight")


func _end_coach() -> void:
	_spot_item = Messages.NOTHING_READY
	_spot = ""
	_spot_words = ""
	_coach_id = ""
	_lesson_index = -1
	_lesson_done = false
	_lesson_sides = 0
	_lesson_side = 0
	_coach_words.add_theme_color_override("font_color", UiKit.INK)
	_lesson_fx.hide()
	_lesson_title.hide()
	_lesson_next.hide()
	_lesson_choice.hide()
	_coach_ticket.z_index = 0
	_coach_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_coach_box = Rect2()
	_coach_ticket.hide()
	_mark()
	_pad.queue_redraw()


## Teaching cues point at real controls. An ordinary hint can finish its reading time first.
func coach(id: String, words: String, target: String, life := 6.0) -> bool:
	if tips_off or _lesson_index >= 0 or (_spot != "" and _coach_id == "") or messages.nav_turn_waiting():
		return false
	if _coach_id == id and _spot_words == words and _spot == target:
		return true
	return _request_coach(id, target, words, life)


func lesson_allowed() -> bool:
	return visible and not away and not flying and not _pedals_hidden and not tips_off and not promo_up \
			and not get_tree().paused and not cards_up() and not call_showing() and not phone_open() \
			and not settings_open() and not pause_open() and _history_panel == null \
			and not alone_now() and not bool(_wants.get(_info_card, false)) and context_now() < Messages.CHASE


func lesson_step() -> int:
	return _lesson_index if _lesson_index >= 0 and _coach_ticket.is_visible_in_tree() and lesson_allowed() else -1


## An earned confirmation contributes to the lesson's hold only while its ticket is visible.
func lesson_success_visible(step: int) -> bool:
	return _lesson_done and lesson_step() == step


## `side` (-1 left, 1 right): STEER at a turn. It is the driving cue the road needs now, so it comes up
## beside the turn's own arrow and over an instruction, which a lesson at rest waits for.
func lesson_coach(step: int, target: String, title: String, words: String, done := false, side := 0) -> bool:
	if not lesson_allowed():
		return false
	if done:
		words = HintWords.words_of("lesson_done_word")
	if not _lesson_failed_geometry.is_empty():
		if _lesson_failed_geometry == _lesson_geometry(step, target, title, words):
			if _lesson_size_failed:
				return false
			_relayout()
			var car := _cue_car_zone()
			var focus := _lesson_focus(target, car)
			var blocks := _lesson_blocks(_lesson_taken, focus, car, step)
			if blocks == _lesson_failed_blocks or (_lesson_clearance_matches(blocks, _lesson_failed_blocks) \
					and _lesson_clearance_matches(_lesson_failed_blocks, blocks)):
				return false
		clear_lesson_fit()
	if _lesson_index >= 0:
		if step != _lesson_index or target != _spot or words != _spot_words or title != _lesson_title.text or done != _lesson_done \
				or side != _lesson_side:
			_set_lesson_ticket(step, target, title, words, done, side)
			_layout()
		else:
			_relayout()
	else:
		if _spot != "" or _finger or (side == 0 and messages.nav_turn_waiting()):
			return false
		_sync_messages()
		if messages.decide("hint", Messages.INFO if side == 0 else Messages.QUEST_LINE) != Messages.SHOW:
			return false
		messages.request({"id": "spotlight", "channel": "coach", "priority": Messages.QUEST_LINE,
				"coach_id": DRIVE_LESSON, "target": target, "text_pl": words, "text_en": words,
				"lesson": step, "title": title, "done": done, "side": side, "life": INF, "expires": INF})
	return lesson_step() == step


func clear_lesson_fit() -> void:
	_lesson_failed_geometry.clear()
	_lesson_size_failed = false
	_lesson_failed_blocks.clear()
	_lesson_taken.clear()


func _lesson_geometry(step: int, target: String, title: String, words: String) -> Array:
	return [_screen, _safe, pt, scheme, Access.text_scale, left_handed, touch_off, arrows_layout,
			Lang.code, step, target, title, words]


func _lesson_clearance_matches(blocks: Array[Rect2], previous: Array[Rect2]) -> bool:
	var tolerance := 4.0 * pt
	return blocks.all(func(block: Rect2) -> bool:
		return previous.any(func(old: Rect2) -> bool:
			return block.position.distance_to(old.position) <= tolerance and block.end.distance_to(old.end) <= tolerance))


func _set_lesson_ticket(step: int, target: String, title: String, words: String, done: bool, side: int) -> void:
	_lesson_index = step
	_lesson_side = side
	_lesson_done = done
	_spot = target
	_spot_words = words
	_coach_kicker.text = HintWords.words_of("lesson_kicker")
	_lesson_title.text = title
	_lesson_next.text = HintWords.words_of("lesson_next")
	# The choice's words sit on the ticket, and the control's own words right beside the control.
	_coach_words.text = HintWords.words_of("lesson_steer_choice") if _lesson_choice_on() and not done else words
	_coach_words.add_theme_color_override("font_color", UiKit.GO if done else UiKit.INK)
	_lesson_title.show()
	_lesson_next.visible = side == 0 and not lesson_must
	_coach_ticket.z_index = 2
	_coach_ticket.modulate.a = 1.0
	_coach_ticket.queue_redraw()


## The steering step's sides steered so far: each side's chevron (or arrow ring) turns green.
func set_lesson_sides(left: bool, right: bool) -> void:
	var sides := (1 if left else 0) | (2 if right else 0)
	if sides != _lesson_sides:
		_lesson_sides = sides
		if _lesson_fx != null:
			_lesson_fx.queue_redraw()


## The STEER step offers ARROWS or SLIDER: Classic on touch only, as the Settings row.
func _lesson_choice_on() -> bool:
	return _lesson_index == LessonSteps.LessonStep.STEER and _lesson_side == 0 and _spot in ["steer", "steer_arrows"] and _pedals_look() and not pad_mode


## A picture's screen rect (`arrows` true the arrows'), empty while the choice is not up.
func steer_tile_rect(arrows_: bool) -> Rect2:
	if lesson_step() < 0 or not _lesson_choice.is_visible_in_tree():
		return Rect2()
	var at := _lesson_choice.get_global_rect().position
	return Rect2(at + (Vector2.ZERO if arrows_ else Vector2((STEER_TILE.x + STEER_TILE_GAP) * pt, 0.0)), STEER_TILE * pt)


func _draw_steer_choice() -> void:
	for i in 2:
		_draw_steer_tile(_lesson_choice, i == 0, Rect2(Vector2(i * (STEER_TILE.x + STEER_TILE_GAP) * pt, 0.0), STEER_TILE * pt))


## One picture of the choice, on the lesson's ticket and on the controls card: it shows its own control,
## and gold is the one in use now.
func _draw_steer_tile(canvas: CanvasItem, arrows_: bool, tile: Rect2) -> void:
	var on := arrows_layout == arrows_
	_steer_tile_box.bg_color = UiKit.GOLD_TINT if on else UiKit.LINE
	_steer_tile_box.border_color = UiKit.GOLD if on else UiKit.LINE2
	_steer_tile_box.set_border_width_all(roundi((2.0 if on else 1.0) * pt))
	_steer_tile_box.set_corner_radius_all(roundi(UiKit.R_SMALL * pt))
	canvas.draw_style_box(_steer_tile_box, tile)
	var c := tile.position + Vector2(tile.size.x * 0.5, 22.0 * pt)
	for side: float in [-1.0, 1.0]:
		if arrows_:
			var at := c + Vector2(side * 19.0, 0.0) * pt
			canvas.draw_arc(at, 14.0 * pt, 0.0, TAU, 32, UiKit.INK, 1.6 * pt, true)
			canvas.draw_polyline(PackedVector2Array([at + Vector2(-side * 3.0, -6.0) * pt, at + Vector2(side * 4.0, 0.0) * pt,
					at + Vector2(-side * 3.0, 6.0) * pt]), UiKit.INK, 2.6 * pt, true)
		else:
			var tip := c + Vector2(side * 38.0, 0.0) * pt
			canvas.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-side * 7.0, -5.5) * pt, tip + Vector2(-side * 7.0, 5.5) * pt]), UiKit.INK)
	if not arrows_:
		canvas.draw_line(c - Vector2(27.0, 0.0) * pt, c + Vector2(27.0, 0.0) * pt, UiKit.INK, 1.6 * pt)
		canvas.draw_circle(c, 9.0 * pt, UiKit.INK, true, -1, true)
	canvas.draw_string(ThemeDB.fallback_font, Vector2(tile.position.x, tile.end.y - 6.0 * pt),
			HintWords.words_of("lesson_arrows_name" if arrows_ else "lesson_slider_name"), HORIZONTAL_ALIGNMENT_CENTER, tile.size.x, _px(UiKit.T_LABEL), UiKit.INK)


## Track outside taps until release. A floating stick can start on the same press.
func _lesson_input(event: InputEvent) -> bool:
	# Pause keeps its whole click, including a release outside the button.
	if event is InputEventMouseButton:
		if event.button_index != MOUSE_BUTTON_LEFT:
			return false
		if event.pressed:
			_lesson_pass_click = lesson_step() >= 0 and _gear.is_visible_in_tree() and _gear.get_global_rect().has_point(event.position)
		if _lesson_pass_click:
			if not event.pressed:
				_lesson_pass_click = false
			return false
		return lesson_step() >= 0 or _lesson_touches.has(0)
	if event is InputEventScreenDrag:
		if _lesson_touches.has(event.index):
			var gesture: Array = _lesson_touches[event.index]
			if event.position.distance_to(gesture[0]) > 10.0 * pt:
				gesture[2] = -1
			return not gesture[3]
		return false
	if not event is InputEventScreenTouch:
		return false
	if not event.pressed:
		var gesture: Array = _lesson_touches.get(event.index, [])
		if gesture.is_empty():
			return false
		_lesson_touches.erase(event.index)
		if not event.canceled and event.position.distance_to(gesture[0]) <= 10.0 * pt \
				and Time.get_ticks_msec() - int(gesture[1]) <= 350 and lesson_step() == int(gesture[2]) \
				and int(gesture[2]) >= 0 and not lesson_must:
			lesson_tapped.emit(_lesson_index)
		return not gesture[3]
	_lesson_touches.erase(event.index)
	if lesson_step() < 0:
		return false
	var p: Vector2 = event.position
	if _gear.is_visible_in_tree() and _gear.get_global_rect().has_point(p):
		return false
	if _on_pedals(p) or _lesson_car_control(p) \
			or (scheme == CLASSIC and not touch_off and not _arrows_on() and _on_strip_hint(p)):
		return false
	if skip_tips_rect().has_point(p):
		_lesson_touches[event.index] = [p, 0, -1, false]
		skip_tips()
		return true
	if _lesson_side != 0:
		return false
	for arrows_: bool in [true, false]:
		if steer_tile_rect(arrows_).has_point(p):
			_lesson_touches[event.index] = [p, 0, -1, false]
			if arrows_ != arrows_layout:
				steer_picked.emit("pads", 0 if arrows_ else 1)
			return true
	var floating_stick := not touch_off and not _arrows_on() and _stick_index == -1 and not _over_panel(p) and _stick_start(p)
	_lesson_touches[event.index] = [p, Time.get_ticks_msec(), _lesson_index, floating_stick]
	return not floating_stick


## Takes teaching cue `id` down ("" any): the player did the thing, or it no longer applies.
func coach_off(id := "") -> void:
	if _coach_id != "" and (id == "" or id == _coach_id):
		spotlight_off()


## The teaching cue up now ("" none).
func coach_up() -> String:
	return _coach_id


## Where a cue about the throttle points: the GAS pedal when Classic draws one, else over the car
## (Point drives with the finger itself; keys and the pad have no pedal on screen).
func gas_target() -> String:
	return "gas" if spotlight_target_rect("gas").has_area() else "car"


## The whole skip pill, shared by touch dispatch and the HUD's target inventory.
func skip_tips_rect() -> Rect2:
	_relayout()
	return _coach_skip.get_global_rect() if _coach_id != "" and _coach_skip.is_visible_in_tree() else Rect2()


func _skip_tips_word() -> String:
	return HintWords.words_of("skip_tips")


## The player tapped SKIP TIPS: no more cues, hints or finger (first10.gd saves it).
func skip_tips() -> void:
	tips_off = true
	spotlight_off()
	ghost_finger(false)
	tips_skipped.emit()


## What the spotlight points at now ("" when none is up).
func spotlight_target() -> String:
	return _spot


## The spotlight's words now ("" when none is up).
func spotlight_words() -> String:
	return _spot_words


## The screen rect of what the spotlight points at, or an empty rect when it is not on screen
## (the HELI chip hidden, the climb pad while driving).
func spotlight_target_rect(target := "") -> Rect2:
	if target == "":
		target = _spot
	var disc := func(c: Vector2, r: float) -> Rect2: return Rect2(c - Vector2.ONE * r, Vector2.ONE * r * 2.0)
	match target:
		"minimap":
			return Rect2(_minimap.position, _minimap.size) if _minimap != null and _minimap.visible else Rect2()
		"heli":
			return Rect2(_vehicle_button.position, _vehicle_button.size) if _vehicle_button.visible else Rect2()
		"phone":
			return Rect2(_phone_button.position, _phone_button.size) if _phone_button.visible else Rect2()
		"climb":
			return disc.call(_climb_centre(1), PAD_R * pt) if _climb_pads() else Rect2()
		"brake":
			if flying or touch_off or _pedals_hidden:
				return Rect2()
			return _brake_plate_rect() if _pedals_look() else disc.call(_brake_centre(), _brake_r() * pt)
		"gas":
			var on := scheme == CLASSIC and not flying and not touch_off and not _pedals_hidden and not _gas_on_pill()
			return _gas_plate_rect() if on else Rect2()
		"steer":
			if touch_off or pad_mode:
				return Rect2()
			# F 2026-12-20 playtest ("left-right is very small, I searched for where to tap"): the
			# steering zone's cue is STEER_CUE (was 94 × 44 pt), drawn as a lit strip.
			var at := _side(_safe.position + _safe.size * Vector2(0.24, 0.6))
			var half := STEER_CUE * 0.5 * pt
			return Rect2(at - half, half * 2.0)
		"steer_arrows":
			if not _arrows_on() or pad_mode or _pedals_hidden:
				return Rect2()
			return disc.call(_arrow_centre(-1), ARROW_R * pt).merge(disc.call(_arrow_centre(1), ARROW_R * pt))
		"car":
			return _cue_car_zone()
	return Rect2()


## The words' rectangle, measured separately from the skip action.
func spotlight_label_rect() -> Rect2:
	_relayout()
	return _coach_words.get_global_rect() if _coach_words.is_visible_in_tree() else Rect2()


func _build_coach_ticket() -> void:
	_coach_ticket = Control.new()
	_coach_ticket.name = "CoachTicket"
	_coach_ticket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coach_ticket.draw.connect(_draw_coach_ticket)
	_coach_ticket.resized.connect(_coach_ticket.queue_redraw)
	_pad.add_child(_coach_ticket)
	_coach_ticket.hide()
	_coach_kicker = _label(UiKit.T_META, UiKit.NEON_CYAN)
	_coach_kicker.uppercase = true
	_coach_kicker.add_theme_font_override("font", UiKit.caps_font(600, 0.8, pt))
	_coach_ticket.add_child(_coach_kicker)
	_coach_words = _label(UiKit.T_HINT, UiKit.INK)
	_coach_words.add_theme_font_override("font", UiKit.font_for(600))
	# Tighten tracking and leading for the compact ticket while keeping the selected glyph size.
	_coach_compact_font = FontVariation.new()
	_coach_compact_font.base_font = UiKit.font_for(600)
	_coach_compact_font.spacing_glyph = -roundi(0.75 * pt)
	_coach_compact_font.spacing_top = -roundi(2.0 * pt)
	_coach_compact_font.spacing_bottom = _coach_compact_font.spacing_top
	_coach_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_coach_ticket.add_child(_coach_words)
	_coach_skip = UiKit.pill_bar(pt)
	_coach_skip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coach_skip_button = UiKit.pill_button("", pt, UiKit.T_META, 0.8, 10.0)
	_coach_skip_button.mouse_filter = Control.MOUSE_FILTER_IGNORE  # touch and mouse share _input's rect
	_coach_skip.add_child(_coach_skip_button)
	_coach_ticket.add_child(_coach_skip)
	_lesson_title = _label(UiKit.T_SCREEN, UiKit.INK)
	_lesson_title.add_theme_font_override("font", UiKit.title_font())
	_coach_ticket.add_child(_lesson_title)
	_lesson_title.hide()
	_lesson_next = _label(UiKit.T_LABEL, UiKit.FAINT)
	_lesson_next.add_theme_font_override("font", UiKit.font_for(500))
	_coach_ticket.add_child(_lesson_next)
	_lesson_next.hide()
	_steer_tile_box.anti_aliasing = true
	_lesson_choice = Control.new()
	_lesson_choice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lesson_choice.draw.connect(_draw_steer_choice)
	_coach_ticket.add_child(_lesson_choice)
	_lesson_choice.hide()
	_lesson_fx = Control.new()
	_lesson_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lesson_fx.z_index = 1
	_lesson_fx.draw.connect(_draw_lesson)
	_pad.add_child(_lesson_fx)
	_lesson_fx.hide()


func _lesson_focus(target: String, car: Rect2) -> Rect2:
	var rect := spotlight_target_rect(target)
	return rect.grow(7.0 * pt) if rect.has_area() else car


func _lesson_blocks(taken: Array[Rect2], target: Rect2, car: Rect2, step: int) -> Array[Rect2]:
	var blocks := taken.duplicate()
	blocks.append_array(keep_clear_rects())
	blocks.append(car)
	blocks.append(target)
	if step >= 0 and not touch_off:
		var brake_reach := Vector2.ONE * _brake_reach()
		blocks.append(Rect2(_brake_centre() - brake_reach, brake_reach * 2.0))
		if scheme == CLASSIC:
			var gas_reach := Vector2.ONE * GAS_REACH * pt
			blocks.append(Rect2(_gas_centre() - gas_reach, gas_reach * 2.0))
	return blocks


## Try the regular and compact ticket at the chosen text size before stepping the type down.
func _layout_coach() -> void:
	_pad.queue_redraw()
	_coach_box = Rect2()
	if cards_up() or (_lesson_index >= 0 and not lesson_allowed()):
		_coach_ticket.hide()
		_lesson_fx.hide()
		return
	var target := spotlight_target_rect()
	var car := _cue_car_zone()
	if _lesson_index >= 0:
		target = _lesson_focus(_spot, car)
	elif not target.has_area():
		target = car
	elif _spot != "car":
		var radius := Vector2.ONE * _spot_ring(target)
		target = Rect2(target.get_center() - radius, radius * 2.0)
	var blocks := _lesson_blocks(_taken, target, car, _lesson_index)
	var regular_blocks: Array[Rect2] = []
	var compact_blocks: Array[Rect2] = []
	for block in blocks:
		if block.has_area():
			regular_blocks.append(block.grow(GAP * pt))
			compact_blocks.append(block.grow(COACH_COMPACT_GAP * pt))
	var bounds := _bounds.intersection(_safe.grow(-GAP * pt))
	var compact_bounds := _bounds.intersection(_safe.grow(-COACH_COMPACT_GAP * pt))
	var scale := Access.text_scale
	_lesson_choice_fits = _lesson_choice_on()
	while true:
		if (_fit_lesson(bounds, regular_blocks, target, scale) if _lesson_index >= 0 \
				else _fit_coach(bounds, regular_blocks, target, scale)):
			_coach_gap = GAP
			return
		if (_fit_lesson(compact_bounds, compact_blocks, target, scale, true) if _lesson_index >= 0 \
				else _fit_coach(compact_bounds, compact_blocks, target, scale, true)):
			_coach_gap = COACH_COMPACT_GAP
			return
		if scale <= 1.0:
			if _lesson_choice_fits:  # no room for the pictures: the step teaches the control in use
				_lesson_choice_fits = false
				_coach_words.text = _spot_words
				scale = Access.text_scale
				continue
			if _lesson_index >= 0:
				_lesson_failed_geometry = _lesson_geometry(_lesson_index, _spot, _lesson_title.text, _spot_words)
				_lesson_size_failed = not (_fit_lesson(bounds, [], target, scale, false, true) \
						or _fit_lesson(compact_bounds, [], target, scale, true, true))
				if not _lesson_size_failed:
					_lesson_failed_blocks = blocks
					_lesson_taken = _taken.duplicate()
				coach_off(DRIVE_LESSON)
			_coach_ticket.hide()
			_lesson_fx.hide()
			return
		scale = maxf(1.0, scale - FIT_STEP)


## The regular ticket can put Skip Tips in a footer. The compact header leaves more height for words.
func _fit_coach(bounds: Rect2, blocks: Array[Rect2], target: Rect2, scale: float, compact := false) -> bool:
	var pad := ceilf((4.0 if compact else 10.0) * pt)
	var gap := ceilf((2.0 if compact else 6.0) * pt)
	var rail := ceilf((4.0 if compact else 8.0) * pt)
	var fs := _px(UiKit.T_HINT * scale)
	var meta := _px(UiKit.T_META * scale)
	_coach_words.add_theme_font_override("font", _coach_compact_font if compact else UiKit.font_for(600))
	if compact:
		_coach_words.add_theme_constant_override("line_spacing", 0)
	else:
		_coach_words.remove_theme_constant_override("line_spacing")
	_coach_words.add_theme_font_size_override("font_size", fs)
	_coach_kicker.add_theme_font_override("font", UiKit.caps_font(600, -0.5 if compact else 0.8, pt))
	_coach_kicker.add_theme_font_size_override("font_size", meta)
	var kick := _coach_kicker.get_combined_minimum_size().ceil()
	var skip := Vector2.ZERO
	if _coach_id != "" and not lesson_must:
		var label := _coach_skip_button.get_child(0) as Label
		label.add_theme_font_override("font", UiKit.caps_font(700, 0.0 if compact else 0.8, pt))
		label.add_theme_font_size_override("font_size", meta)
		var w := label.get_theme_font("font").get_string_size(label.text.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, meta).x
		var button_pad := (4.0 if compact else 20.0) * pt
		_coach_skip_button.custom_minimum_size = Vector2(maxf(TOUCH * pt, w + button_pad), TOUCH * pt).ceil()
		skip = (_coach_skip_button.custom_minimum_size + _coach_skip.get_theme_stylebox("panel").get_minimum_size()).ceil()
	var font := _coach_words.get_theme_font("font")
	var min_w := maxf(kick.x, skip.x + rail)
	for word: String in _spot_words.split(" ", false):
		min_w = maxf(min_w, ceilf(font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x) + 2.0)
	var header_w := kick.x if skip == Vector2.ZERO else kick.x + gap + skip.x + rail
	var ideal_w := maxf(header_w, ceilf(font.get_string_size(_spot_words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x) + 2.0)
	var caps: Array[float] = [340.0 * pt, 288.0 * pt, 276.0 * pt, 248.0 * pt, 224.0 * pt]
	if compact:
		min_w = maxf(min_w, header_w)
		caps.clear()
		var by_x := blocks.duplicate()
		by_x.sort_custom(func(a: Rect2, b: Rect2) -> bool: return a.position.x < b.position.x)
		var limit := minf(340.0 * pt, ideal_w + 2.0 * pad)
		for lines in range(1, 4):
			var height := pad * 2.0 + maxf(kick.y, skip.y) + gap + ceilf(lines * font.get_height(fs) + 2.0)
			caps.append(_coach_band_width(bounds, by_x, height, limit))
	var previous_w := -1.0
	for cap in caps:
		var width := minf(ideal_w, floorf(minf(cap, bounds.size.x)) - 2.0 * pad)
		if width < min_w or width == previous_w:
			continue
		previous_w = width
		_coach_words.size.x = width
		var lines := _coach_words.get_line_count()
		var spacing := maxi(0, _coach_words.get_theme_constant("line_spacing")) * maxi(0, lines - 1)
		var text_h := font.get_multiline_string_size(_spot_words, HORIZONTAL_ALIGNMENT_LEFT, width, fs).y
		var words_h := ceilf(maxf(text_h, lines * font.get_height(fs)) + spacing + 2.0)
		var footer := skip != Vector2.ZERO and width < header_w
		var header := kick.y if footer else maxf(kick.y, skip.y)
		var words_y := pad + header + gap
		var size_ := Vector2(width + pad * 2.0, words_y + words_h + pad + (gap + skip.y if footer else 0.0))
		var box := _coach_slot(size_, bounds, blocks, target)
		if not box.has_area():
			continue
		_coach_ticket.position = box.position
		_coach_ticket.size = box.size
		_coach_kicker.position = Vector2(pad, pad + floorf((header - kick.y) * 0.5))
		_coach_kicker.size = kick
		_coach_words.position = Vector2(pad, words_y)
		_coach_words.size = Vector2(width, words_h)
		_coach_skip.position = Vector2(size_.x - pad - rail - skip.x, words_y + words_h + gap if footer else pad)
		_coach_skip.size = skip
		_coach_skip.visible = skip != Vector2.ZERO
		_coach_ticket.show()
		_coach_box = _coach_ticket.get_global_rect()
		return true
	return false


func _fit_lesson(bounds: Rect2, blocks: Array[Rect2], target: Rect2, scale: float, compact := false, measure_only := false) -> bool:
	var pad := ceilf((6.0 if compact else 12.0) * pt)
	var gap := ceilf((2.0 if compact else 3.0) * pt)
	var y := pad
	var width := 0.0
	_coach_kicker.add_theme_font_override("font", UiKit.caps_font(600, 0.8, pt))
	_coach_words.add_theme_font_override("font", UiKit.font_for(600))
	_coach_words.add_theme_constant_override("line_spacing", 0)
	_coach_words.autowrap_mode = TextServer.AUTOWRAP_OFF
	for label: Label in [_coach_kicker, _lesson_title, _coach_words, _lesson_next]:
		if not label.visible:
			continue
		var points := float(label.get_meta("base_pt"))
		if compact and label in [_lesson_title, _coach_words]:
			points -= 4.0
		label.add_theme_font_size_override("font_size", _px(points * scale))
		label.reset_size()
		var size_ := label.get_combined_minimum_size().ceil()
		label.position = Vector2(pad, y)
		label.size = size_
		y += size_.y + gap
		width = maxf(width, size_.x)
		if label == _coach_words and _lesson_choice_fits and not compact:
			_lesson_choice.position = Vector2(pad, y)
			y += STEER_TILE.y * pt + 2.0 * gap
			width = maxf(width, _steer_choice_size().x)
	_lesson_choice.size = _steer_choice_size()
	_lesson_choice.visible = _lesson_choice_fits
	_lesson_choice.queue_redraw()
	var skip_label := _coach_skip_button.get_child(0) as Label
	var skip_fs := _px((UiKit.T_LABEL if compact else UiKit.T_META) * scale)
	var skip_font := UiKit.caps_font(700, 0.0 if compact else 0.8, pt)
	skip_label.add_theme_font_override("font", skip_font)
	skip_label.add_theme_font_size_override("font_size", skip_fs)
	var skip_w := skip_font.get_string_size(skip_label.text.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, skip_fs).x
	_coach_skip_button.custom_minimum_size = Vector2(maxf(TOUCH * pt, skip_w + (8.0 if compact else 20.0) * pt), TOUCH * pt).ceil()
	var skip := (_coach_skip_button.custom_minimum_size + _coach_skip.get_theme_stylebox("panel").get_minimum_size()).ceil()
	if lesson_must:
		skip = Vector2.ZERO
	var box: Rect2
	if compact:
		box = _compact_lesson_slot(bounds, blocks, target, skip, pad, gap)
	else:
		width = maxf(width, skip.x)
		box = _coach_slot(Vector2(width + 2.0 * pad, y + skip.y + pad).ceil(), bounds, blocks, target)
		_coach_skip.position = Vector2(pad, y)
	if not box.has_area():
		return false
	if measure_only:
		return true
	_coach_ticket.position = box.position
	_coach_ticket.size = box.size
	_coach_skip.size = skip
	_coach_skip.visible = not lesson_must
	_coach_ticket.show()
	_coach_box = box
	_lesson_fx.show()
	_lesson_fx.queue_redraw()
	return true


func _steer_choice_size() -> Vector2:
	return Vector2(STEER_TILE.x * 2.0 + STEER_TILE_GAP, STEER_TILE.y) * pt


## Fit one to three lines beside the skip pill, between the step header and the next-tap label.
func _compact_lesson_slot(bounds: Rect2, blocks: Array[Rect2], target: Rect2, skip: Vector2, pad: float, gap: float) -> Rect2:
	var by_x := blocks.duplicate()
	by_x.sort_custom(func(a: Rect2, b: Rect2) -> bool: return a.position.x < b.position.x)
	var next_size := _lesson_next.size if _lesson_next.visible else Vector2.ZERO
	var header_w := maxf(_coach_kicker.size.x, next_size.x) + 2.0 * pad
	var row_extra := skip.x + gap + 2.0 * pad
	var choice := _steer_choice_size() if _lesson_choice_fits else Vector2.ZERO
	header_w = maxf(header_w, choice.x + 2.0 * pad)
	var min_w := maxf(header_w, maxf(_lesson_title.size.x, 85.0 * pt) + row_extra)
	var ideal_w := maxf(min_w, _coach_words.size.x + row_extra)
	var title_y := pad + _coach_kicker.size.y + gap
	var words_y := title_y + _lesson_title.size.y + gap
	var line_h := _coach_words.get_theme_font("font").get_height(_coach_words.get_theme_font_size("font_size"))
	_coach_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# The regular fit measured this label unwrapped. Refresh its minimum before shrinking it.
	_coach_words.update_minimum_size()
	for lines in range(1, 4):
		var words_h := ceilf(lines * line_h + 2.0)
		var choice_y := maxf(title_y + skip.y, words_y + words_h) + gap
		var next_y := choice_y + choice.y + (gap if _lesson_choice_fits else 0.0)
		var height := next_y + next_size.y + pad
		var width := floorf(_coach_band_width(bounds, by_x, height, ceilf(ideal_w)))
		if width < ceilf(min_w):
			continue
		_coach_words.size = Vector2(width - row_extra, words_h)
		if _coach_words.get_line_count() > lines:
			continue
		var box := _coach_slot(Vector2(width, height), bounds, blocks, target)
		if box.has_area():
			_lesson_title.position = Vector2(pad, title_y)
			_coach_words.position = Vector2(pad, words_y)
			_lesson_next.position = Vector2(pad, next_y)
			_lesson_choice.position = Vector2(pad, choice_y)
			_coach_skip.position = Vector2(width - pad - skip.x, title_y)
			return box
	return Rect2()


func _draw_coach_ticket() -> void:
	UiKit.draw_ticket_v3(_coach_ticket, _coach_ticket.size, pt)


func _draw_lesson() -> void:
	if lesson_step() < 0:
		return
	var target := spotlight_target_rect()
	if not target.has_area():
		return
	# Nothing is greyed on any step (F 2026-12-19 for STEER, all four since the UI critique of
	# 2026-12-21): a dimmed city looks paused, and the lit cue is enough to find the control.
	var at := target.get_center()
	if _spot == "steer_arrows":
		_draw_lesson_arrows()
		_draw_lesson_words(Vector2(at.x, target.position.y - (LESSON_POINTER + 24.0) * pt), true)
		return
	if _spot == "steer":
		if _lesson_done:
			_draw_lesson_check(_lesson_fx, at, pt)
		else:
			_draw_lesson_swipe(at)
			_draw_lesson_words(Vector2(at.x, target.end.y + 6.0 * pt), false)
		return
	if _lesson_done:
		_lesson_fx.draw_arc(at, minf(target.size.x, target.size.y) * 0.32, 0.0, TAU, 48, UiKit.GO, 3.0 * pt, true)
		_draw_lesson_check(_lesson_fx, at, pt)
		return
	var glow := _lesson_blink()
	_lesson_plate.bg_color = Color(UiKit.GOLD, 0.15 + 0.45 * glow)
	_lesson_plate.border_color = UiKit.GOLD
	_lesson_plate.set_border_width_all(roundi(3.0 * pt))
	_lesson_plate.set_corner_radius_all(roundi(UiKit.R_CARD * pt))
	_lesson_fx.draw_style_box(_lesson_plate, target)
	_draw_lesson_pointer(Vector2(at.x, target.position.y - 6.0 * pt), Vector2.DOWN)


## 0 to 1 and back, LESSON_BLINK_MS a round: how lit the control to press is now. Steady with calm motion on.
func _lesson_blink() -> float:
	return 1.0 if Access.calm else 0.5 + 0.5 * sin(Time.get_ticks_msec() * TAU / LESSON_BLINK_MS)


## A big gold arrow with its tip at `tip`, pointing along `to`: it blinks and nudges at the control to press
## (F 2026-12-26, after One State's lesson: show very strongly what to do; the thin cyan ring was easy to miss).
func _draw_lesson_pointer(tip: Vector2, to: Vector2) -> void:
	var glow := _lesson_blink()
	var side := to.orthogonal()
	var end := tip - to * 10.0 * (1.0 - glow) * pt
	var long := LESSON_POINTER * pt
	var neck := end - to * long * 0.55
	var shape := PackedVector2Array([end, neck + side * long * 0.5, neck + side * long * 0.2, end - to * long + side * long * 0.2,
			end - to * long - side * long * 0.2, neck - side * long * 0.2, neck - side * long * 0.5])
	_lesson_fx.draw_colored_polygon(shape, UiKit.GOLD.lerp(UiKit.INK, 0.6 * glow))
	shape.append(end)
	_lesson_fx.draw_polyline(shape, UiKit.ON_GOLD, 2.5 * pt, true)


## The STEER step's words right beside the control itself, on a small plate, while the ticket holds the choice.
func _draw_lesson_words(at: Vector2, above: bool) -> void:
	if _lesson_done or not _lesson_choice_fits:
		return
	var font := ThemeDB.fallback_font  # immediate text: the v2 font drew white blocks on the A56 (check_ui_kit)
	var fs := _px(UiKit.T_BODY * Access.text_scale)
	var pad := Vector2(8.0, 3.0) * pt
	var size_ := font.get_string_size(_spot_words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs) + pad * 2.0
	var box := Rect2(at - Vector2(size_.x * 0.5, size_.y if above else 0.0), size_)
	box.position.x = clampf(box.position.x, _safe.position.x, maxf(_safe.position.x, _safe.end.x - size_.x))
	_steer_words_box.bg_color = UiKit.NIGHT_CARD
	_steer_words_box.set_corner_radius_all(roundi(UiKit.R_SMALL * pt))
	_lesson_fx.draw_style_box(_steer_words_box, box)
	_lesson_fx.draw_string(font, box.position + pad + Vector2(0.0, font.get_ascent(fs)), _spot_words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiKit.INK)


## Highlight each real arrow around its own chevron: lit and blinking with a big arrow over it, green and ticked
## once that side was steered (F 2026-12-20: the thin rings were easy to miss).
func _draw_lesson_arrows() -> void:
	var glow := _lesson_blink()
	for side: int in [-1, 1]:
		if side == -_lesson_side:
			continue
		var at := _arrow_centre(side)
		var done := _lesson_done or (_lesson_sides & (1 if side < 0 else 2)) != 0
		var c := UiKit.GO if done else UiKit.GOLD
		_lesson_fx.draw_arc(at, (ARROW_R - 3.0) * pt, 0.0, TAU, 48, c, 3.5 * pt, true)
		if not done:
			_lesson_fx.draw_circle(at, (ARROW_R - 3.0) * pt, Color(c, 0.15 + 0.45 * glow), true, -1, true)
			_draw_lesson_pointer(at + Vector2.UP * (ARROW_R + 6.0) * pt, Vector2.DOWN)
		else:
			_draw_lesson_check(_lesson_fx, at + Vector2(0.0, -(ARROW_R + 10.0)) * pt, pt * 1.4)
	if _lesson_done:
		_draw_lesson_check(_lesson_fx, spotlight_target_rect().get_center(), pt)


## The steering zone's cue (STEER_CUE): a lit strip, ticked at each end once that side
## was steered, and a big ghost finger pushing the big arrow across it (F 2026-12-20: was 82 pt wide with an 8 pt finger).
func _draw_lesson_swipe(at: Vector2) -> void:
	var half := STEER_CUE * 0.5 * pt
	var strip := Rect2(at - half, half * 2.0)
	_lesson_fx.draw_rect(strip, Color(UiKit.GOLD, 0.14))
	_lesson_fx.draw_rect(strip, Color(UiKit.GOLD, 0.55), false, 2.0 * pt)
	for i in range(-6, 7):
		var start := at + Vector2(i * 12.0 - 3.0, 0.0) * pt
		_lesson_fx.draw_line(start, start + Vector2.RIGHT * 6.0 * pt, Color(UiKit.GOLD, 0.7), 2.0 * pt, true)
	for side: float in [-1.0, 1.0]:
		if _lesson_sides & (1 if side < 0.0 else 2):
			_draw_lesson_check(_lesson_fx, at + Vector2(side * (half.x - 24.0 * pt), -26.0 * pt), pt * 1.4)
	# The finger pushes the big arrow ahead of it: over and over to the turn's side, or to and fro for both.
	var turn := Time.get_ticks_msec() / LESSON_SWIPE_MS
	var to := float(_lesson_side)
	var sweep := smoothstep(0.0, 0.75, fposmod(turn, 1.0)) * 2.0 - 1.0
	if _lesson_side == 0:
		sweep = sin(turn * PI)
		to = 1.0 if cos(turn * PI) >= 0.0 else -1.0
	else:
		sweep *= to
	var finger := at + Vector2.RIGHT * sweep * (half.x - (LESSON_POINTER + 16.0) * pt)
	_draw_lesson_pointer(finger + Vector2.RIGHT * to * (LESSON_POINTER + 22.0) * pt, Vector2.RIGHT * to)
	_lesson_fx.draw_circle(finger, 15.0 * pt, UiKit.INK, true, -1, true)
	_lesson_fx.draw_arc(finger, 20.0 * pt, 0.0, TAU, 40, UiKit.GOLD, 3.0 * pt, true)


func _draw_lesson_check(canvas: CanvasItem, at: Vector2, scale: float) -> void:
	canvas.draw_polyline(PackedVector2Array([at + Vector2(-8.0, 0.0) * scale,
			at + Vector2(-2.0, 6.0) * scale, at + Vector2(9.0, -6.0) * scale]),
			UiKit.GO, maxf(1.0, 3.0 * scale), true)


## A free band can slide up to the bounds or the bottom of a block. At each such edge,
## sweep across the blocks meeting the band to find the widest clear interval.
func _coach_band_width(bounds: Rect2, by_x: Array[Rect2], height: float, limit: float) -> float:
	var ys := PackedFloat32Array([ceilf(bounds.position.y)])
	for block in by_x:
		ys.append(ceilf(block.end.y))
	var widest := 0.0
	var right := floorf(bounds.end.x)
	for y in ys:
		if y < bounds.position.y or y + height > bounds.end.y:
			continue
		var left := ceilf(bounds.position.x)
		for block in by_x:
			if block.end.y <= y or block.position.y >= y + height:
				continue
			widest = maxf(widest, minf(right, floorf(block.position.x)) - left)
			left = maxf(left, ceilf(block.end.x))
		widest = maxf(widest, right - left)
		if widest >= limit:
			return limit
	return widest


## Try beside the focus first. Every obstacle edge can also start a clear slot.
func _coach_slot(size_: Vector2, bounds: Rect2, blocks: Array[Rect2], target: Rect2) -> Rect2:
	var lo := bounds.position.ceil()
	var hi := (bounds.end - size_).floor()
	if lo.x > hi.x or lo.y > hi.y:
		return Rect2()
	var centre := (target.get_center() - size_ * 0.5).round().clamp(lo, hi)
	var above := floorf(target.position.y - 8.0 * pt - size_.y)
	var below := ceilf(target.end.y + 8.0 * pt)
	var xs := PackedFloat32Array([centre.x])
	var ys := PackedFloat32Array([below, above] if target.get_center().y < bounds.get_center().y else [above, below])
	ys.append(centre.y)
	xs.append_array(PackedFloat32Array([lo.x, hi.x]))
	ys.append_array(PackedFloat32Array([lo.y, hi.y]))
	for block in blocks:
		xs.append(floorf(block.position.x - size_.x))
		xs.append(ceilf(block.end.x))
		ys.append(floorf(block.position.y - size_.y))
		ys.append(ceilf(block.end.y))
	for x: float in xs:
		if x < lo.x or x > hi.x:
			continue
		for y: float in ys:
			if y < lo.y or y > hi.y:
				continue
			var box := Rect2(Vector2(x, y), size_)
			var blocked := false
			for block in blocks:
				if box.intersects(block):
					blocked = true
					break
			if not blocked:
				return box
	return Rect2()


func _cue_car_zone() -> Rect2:
	return Rect2(_car_screen - car_zone().size * 0.5, car_zone().size) if _car_screen.is_finite() else car_zone()


func _coach_alpha() -> float:
	if _lesson_index >= 0:
		return 1.0
	return minf(clampf(_spot_t / COACH_FADE_IN, 0.0, 1.0), clampf((_spot_life - _spot_t) / COACH_FADE_OUT, 0.0, 1.0))


func _spot_ring(r: Rect2) -> float:
	return 0.0 if _spot == "car" or not r.has_area() else maxf(r.size.x, r.size.y) * 0.5 + 6.0 * pt


func _draw_spotlight() -> void:
	var r := spotlight_target_rect()
	if _lesson_index < 0 and _coach_ticket.visible and r.has_area() and _spot != "car":
		_pad.draw_arc(r.get_center(), _spot_ring(r), 0, TAU, 48, Color(UiKit.NEON_CYAN, _coach_alpha()), 2.0 * pt, true)


## Heli-only quests open when the player can switch to the helicopter.
func vehicle_available(heli: bool) -> bool:
	return not heli or _can_fly()


## CAR remains available even if flight access changes while airborne.
func _can_fly() -> bool:
	return bool(flight_access.call()) if flight_access.is_valid() else vehicle_shown


## A race in a camera of its own (closed_race.gd `_lend`): the zoom buttons, HELI and the phone do nothing there, so
## they leave the screen to the road. So do the target's mark and the turn cue: the rails and the boards show the way.
var race_view := false:
	set(on):
		if on == race_view:
			return
		race_view = on
		if on:
			_vehicle_button.visible = false
			_phone_button.visible = false
		else:
			set_vehicle_shown(vehicle_shown)
		_layout()


## Phone visibility and the ability to start flying have separate unlocks.
func set_vehicle_shown(on: bool) -> void:
	vehicle_shown = on
	if race_view:
		return
	var locked := not _can_fly() and not flying
	if _vehicle_button.visible and _vehicle_locked == locked and _phone_button.visible == on:
		return
	_vehicle_button.visible = true
	_vehicle_locked = locked
	_vehicle_button.modulate.a = LOCKED_ALPHA if locked else 1.0
	_phone_button.visible = on
	_mark()


## HELI pressed: a locked chip only explains itself; an open one asks main.gd to take off or land.
func _on_vehicle_pressed() -> void:
	if refuse_locked():
		return
	vehicle_pressed.emit()


## True (and the one "locked" toast) while HELI is locked. The chip, the H key and the pad all ask
## this (main.gd `_toggle_vehicle`) before take-off.
func refuse_locked() -> bool:
	if _vehicle_locked:
		explain_locked()
	return _vehicle_locked


## Says whose helicopter it is and what earns it; from the phone's unlock on, Kebabulo's job is on the map too. Nothing over
## an open card: a toast queued behind his offer held back the first instruction of the chapter.
func explain_locked() -> void:
	heli_refused.emit()
	if card_showing() or toast_is(LOCKED_HELI[0]) or toast_is(LOCKED_HELI_MAP[0]):
		return
	var words := LOCKED_HELI_MAP if vehicle_shown else LOCKED_HELI
	toast(words[0], words[1], Messages.ALERT)


## F 2026-11-26 (the phone with jobs): opens the phone for phone_rules.gd's `model`.
func open_phone(model: Dictionary) -> void:
	_close_history()
	release_all()
	move_child(phone_hub, -1)
	phone_hub.pt = pt
	phone_hub.safe = _safe
	phone_hub.open(model)


## Screens v3: the pause screen over the paused game (main.gd holds PauseReasons.MENU).
func open_pause(model: Dictionary) -> void:
	_close_history()
	release_all()
	move_child(pause_menu, -1)
	pause_menu.pt = pt
	pause_menu.safe = menu_rect()
	pause_menu.open(model)
	stand_alone(pause_menu)


## Screens v3 (mocks 7 and 8): the pause screen and the settings stand alone over the dimmed city;
## the driving HUD goes until `screen` hides again, then what was showing comes back.
func stand_alone(screen: CanvasItem) -> void:
	# A screen that opens over another alone one (Settings from the full map over the garage) takes the
	# HUD's suppression; the one beneath is remembered and gets it back when this one closes (daily
	# review 2026-12-17 gameplay #2). Its own hide, caused by `_alone_enforce`, is not a close.
	if _alone != null and is_instance_valid(_alone) and _alone != screen and not _alone_under.has(_alone):
		_alone_under.append(_alone)
	_alone_under.erase(screen)
	_alone_restore()
	_alone = screen
	_alone_enforce()
	screen.visibility_changed.connect(_alone_hidden.bind(screen), CONNECT_ONE_SHOT)


## `screen` hid: if it is the one standing alone, the HUD comes back, or the screen beneath it takes over again.
func _alone_hidden(screen: CanvasItem) -> void:
	if screen.visible or screen != _alone:
		return
	_alone_restore()
	while not _alone_under.is_empty():
		var under: CanvasItem = _alone_under.pop_back()
		if is_instance_valid(under) and under.visible:
			stand_alone(under)
			return


## While a screen stands alone the HUD keeps processing (toasts end, cards come and go, the layout
## places what is wanted), so every frame hides again whatever showed up meanwhile under it (audit
## #1620). What opens over it (the full map over the garage card) is moved above it and stays.
func _alone_enforce() -> void:
	var top := _alone.get_index()
	for c: Node in get_children():
		if c.get_index() < top and c is CanvasItem and (c as CanvasItem).visible:
			(c as CanvasItem).visible = false
			if not c in _paused_away:
				_paused_away.append(c)


## The screen went: what was hidden comes back as the HUD wants it now (a card or toast that ended
## meanwhile stays gone: `_wants`; the passing panels wait for the layout to place them).
func _alone_restore() -> void:
	_alone = null
	for c: Node in _paused_away:
		if not is_instance_valid(c):
			continue
		if c in _floating:
			(c as CanvasItem).visible = false
		elif _wants.has(c):
			(c as CanvasItem).visible = bool(_wants[c])
		else:
			(c as CanvasItem).visible = true
	_paused_away.clear()
	_mark()


## A screen stands alone over the HUD (pause, settings, the garage): `stand_alone`.
func alone_now() -> bool:
	return _alone != null and is_instance_valid(_alone) and _alone.visible


func modal_open() -> bool:
	return alone_now() or _history_panel != null


func pause_open() -> bool:
	return pause_menu != null and pause_menu.is_open()


func phone_open() -> bool:
	return phone_hub != null and phone_hub.is_open()


## The phone was opened at any time this run (hints.gd's phone hint: opening pauses the game, so a
## sample of `phone_open` can miss a short look).
func phone_was_opened() -> bool:
	return phone_hub != null and phone_hub.opened


func _draw_pad() -> void:
	_brake_label.visible = not touch_off and not flying and not _pedals_hidden and _pedals_look()
	_gas_label.visible = _brake_label.visible and not _gas_on_pill()
	if _finger and _stick_index == -1 and not flying:
		_draw_finger()
	if _spot != "":
		_draw_spotlight()
	if _marker_visible:
		# A yellow pointer over the player's car.
		var m := _marker - Vector2(0, 6.0 * pt)
		var tri := PackedVector2Array([m + Vector2(-5.5, -8.5) * pt, m + Vector2(5.5, -8.5) * pt, m])
		var outline := PackedVector2Array([m + Vector2(-7.6, -10.0) * pt, m + Vector2(7.6, -10.0) * pt, m + Vector2(0, 2.2) * pt])
		_pad.draw_colored_polygon(outline, Color("#2a2622"))
		_pad.draw_colored_polygon(tri, ACCENT)
	if _pad_nitro_shown():
		# G13c leftover (2026-11-03): with the pad in use the touch pedals go, but the nitro's
		# tank stays in its place, read-only, with the shoulders that burn it under the disc.
		var nc := _nitro_centre()
		_draw_nitro(nc, false)
		var font := ThemeDB.fallback_font
		var words := Gamepad.fmt("{lb} / {rb}") if pad_mode else "Shift"
		var fs := _px(T_LABEL)
		var w := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		_pad.draw_string(font, nc + Vector2(-w * 0.5, NITRO_R * pt + fs + 2.0 * pt), words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, SUB)
	if touch_off:
		return  # desktop: --no-touch, nothing below is drawn
	if _stick_index != -1 and scheme == CLASSIC and not flying:
		_draw_strip_held()
	elif _stick_index != -1:
		var origin := _held_steering_rect().get_center() if _inside_view else _stick_origin
		_pad.draw_circle(origin, STICK_R * pt, Color(CARD_BG, 0.72))
		_pad.draw_arc(origin, STICK_R * pt - 0.6 * pt, 0, TAU, 40, Color(1, 1, 1, 0.3), 1.3 * pt)
		_pad.draw_circle(origin + (_stick_point - _stick_origin), 16.0 * pt, Color(INK, 0.9))
	if flying and guided:
		return
	if flying:
		for direction in _UP_DOWN:
			var c := _climb_centre(direction)
			_plate(c, PAD_R * pt, climb == float(direction))
			var s: float = 9.0 * pt * direction
			_pad.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -s), c + Vector2(s, s * 0.6), c + Vector2(-s, s * 0.6)]), INK)
		return
	if _pedals_hidden:
		return  # loop 3g-1: the pull-over holds the car
	if _arrows_on():
		_draw_arrows()
	if _pedals_look():
		_draw_pedals()
		if not _arrows_on() and _stick_index == -1:
			_draw_strip_hint()
		return
	# Point and Fixed (the --controls= test flag only): the round HAMULEC.
	var bc := _brake_centre()
	var br := _brake_r() * pt
	_plate(bc, br, brake)
	var word := HintWords.words_of("lesson_backing" if reversing else "lesson_brake_title")
	_pad_words(bc, br, word, word)
	if nitro_owned:
		_draw_nitro(_nitro_centre(), nitro_held)


## Where the steering strip lives, on a small plate, until a thumb comes down: the line, the
## arrows at its ends and the knob resting in the middle (the slider loop).
func _draw_strip_hint() -> void:
	var o := _strip_hint_centre()
	_strip_plate.set_corner_radius_all(roundi(UiKit.R_PILL * pt))  # screens v3: a pill
	_strip_plate.anti_aliasing = true
	_pad.draw_style_box(_strip_plate, Rect2(o - STRIP_HINT_HALF * pt, STRIP_HINT_HALF * 2.0 * pt))
	_pad.draw_line(o - Vector2(30, 0) * pt, o + Vector2(30, 0) * pt, UiKit.SECONDARY_INK, 1.6 * pt)
	for side in [-1.0, 1.0]:
		var tip := o + Vector2(side * 44, 0) * pt
		_pad.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-side * 7.5, -6) * pt, tip + Vector2(-side * 7.5, 6) * pt]), INK)
	_pad.draw_circle(o, STRIP_KNOB_REST * pt, INK, true, -1, true)


## Move only the drawing so the steering origin and pinch spans stay intact.
## Classic fits below the toy. Point's full circle, including the knob at
## full travel, needs more height on phones, so keep it on the steering side.
func _held_steering_rect() -> Rect2:
	var strip := scheme == CLASSIC
	var extent := Vector2(STICK_R + 16.0, 16.0 if strip else STICK_R + 16.0) * pt
	var plate := Rect2(_stick_origin - extent, extent * 2.0)
	if _inside_view:
		var zone := instrument_zone()
		if _boar_visible:
			zone = zone.merge(boar_zone())
		var gap := 4.0 * pt
		if plate.grow(gap).intersects(zone):
			if strip:
				plate.position.y = zone.end.y + gap
			elif left_handed:
				plate.position.x = zone.end.x + gap
			else:
				plate.position.x = minf(zone.position.x, car_zone().position.x) - gap - plate.size.x
	return plate


## The slider loop: the strip under a thumb: its plate, the centre mark, the bar from the centre to
## the knob in the accent (how much the car is told to steer), the arrow it steers towards lit,
## and the knob, grown and lit.
func _draw_strip_held() -> void:
	var half := STICK_R * pt
	var plate := _held_steering_rect()
	var o := plate.get_center()
	var knob := Vector2(_stick_point.x, o.y)
	_strip_plate.set_corner_radius_all(roundi(16.0 * pt))
	_pad.draw_style_box(_strip_plate, plate)
	_pad.draw_line(o - Vector2(half, 0), o + Vector2(half, 0), Color(SUB, 0.6), 1.6 * pt)
	_pad.draw_line(o - Vector2(0, 7.0 * pt), o + Vector2(0, 7.0 * pt), SUB, 1.6 * pt)
	var amount := stick.x
	if absf(amount) > 0.0:
		_pad.draw_line(o, knob, ACCENT, STRIP_BAR * pt)
	for side: float in [-1.0, 1.0]:
		var tip := o + Vector2(side * (half + 8.0 * pt), 0)
		var lit: bool = amount * side >= STRIP_LIT
		_pad.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-side * 7, -5.5) * pt, tip + Vector2(-side * 7, 5.5) * pt]),
				ACCENT if lit else SUB)
	_draw_knob(knob, strip_knob_r(float(Time.get_ticks_msec() - _stick_down_ms)) * pt, true)


## The strip's knob: a dark rim, then the accent (held) or the ink (resting).
func _draw_knob(c: Vector2, r: float, held: bool) -> void:
	_pad.draw_circle(c, r + 1.5 * pt, Color(OUTLINE, 0.55))
	_pad.draw_circle(c, r, ACCENT if held else INK)


## F 2026-11-13: the arrows layout's steering: two see-through round arrows bottom left, in fixed
## places; held, an arrow lights in the accent.
func _draw_arrows() -> void:
	for side in [-1, 1]:
		var c := _arrow_centre(side)
		var held := steer_left if side < 0 else steer_right
		var r := ARROW_R * pt
		_pad.draw_circle(c, r, GLASS)
		if held:
			_pad.draw_circle(c, r, Color(ACCENT, 0.35))
		_pad.draw_arc(c, r - 0.8 * pt, 0, TAU, 48, ACCENT if held else GLASS_EDGE, 1.6 * pt)
		# A chevron pointing out (a concave hexagon), a dark rim under it so it reads over snow too.
		var k := float(side)
		var chev: Array[Vector2] = [Vector2(9, 0), Vector2(-5, -16), Vector2(-13, -16), Vector2(1, 0), Vector2(-13, 16), Vector2(-5, 16)]
		var under := PackedVector2Array()
		var ink := PackedVector2Array()
		for q in chev:
			under.append(c + Vector2(q.x * k + 2.0 * k, q.y) * pt * 1.0 + Vector2(0, 1.5) * pt)
			ink.append(c + Vector2(q.x * k + 2.0 * k, q.y) * pt)
		_pad.draw_colored_polygon(under, Color(OUTLINE, 0.45))
		_pad.draw_colored_polygon(ink, ACCENT if held else Color(INK, 0.92))


## GAZ (a tall pedal) and HAMULEC (a wide one) bottom right, see-through, lit when held: the arrows
## layout's pedals, in both steering layouts since F 2026-11-14.
func _brake_plate_rect() -> Rect2:
	var br := ARROWS_BRAKE_R * pt
	var half := Vector2(br, br * 0.8)
	return Rect2(_brake_centre() - half, half * 2.0)


func _gas_plate_rect() -> Rect2:
	var gr := GAS_R * pt
	var half := Vector2(gr * 0.72, gr)
	return Rect2(_gas_centre() - half, half * 2.0)


func _draw_pedals() -> void:
	var brect := _brake_plate_rect()
	_pedal_plate(brect, brake, 3)
	_brake_label.position = Vector2(brect.position.x, brect.end.y - UiKit.PEDAL_BASE * pt)
	_brake_label.text = HintWords.words_of("lesson_backing" if reversing else "lesson_brake_title")
	if nitro_owned:
		_draw_nitro(_nitro_centre(), nitro_held)
	if not _gas_on_pill():
		var grect := _gas_plate_rect()
		_pedal_plate(grect, gas, 5)
		_gas_label.position = Vector2(grect.position.x, grect.end.y - UiKit.PEDAL_BASE * pt)
		_gas_label.text = Lang.pick("GAZ", "GAS")


## A see-through pedal: a rounded plate with `grooves` short ridges across it, lit when held.
func _pedal_plate(rect: Rect2, held: bool, grooves: int) -> void:
	if _glass_box == null:
		_glass_box = StyleBoxFlat.new()
		_glass_box.anti_aliasing = true
	# Screens v3: a dark ring outside a bright 2 pt rim, so the pedal reads on white roofs too.
	_glass_box.set_corner_radius_all(roundi(20.0 * pt))
	_glass_box.bg_color = Color.TRANSPARENT
	_glass_box.border_color = UiKit.PEDAL_RING
	_glass_box.set_border_width_all(maxi(1, roundi(2.0 * pt)))
	_pad.draw_style_box(_glass_box, rect.grow(2.0 * pt))
	_glass_box.set_corner_radius_all(roundi(18.0 * pt))
	_glass_box.bg_color = Color(ACCENT, 0.4) if held else UiKit.PEDAL
	_glass_box.border_color = ACCENT if held else UiKit.PEDAL_EDGE
	_glass_box.set_border_width_all(maxi(1, roundi(2.0 * pt)))
	_pad.draw_style_box(_glass_box, rect)
	# A darker foot under the word: over windows and pale pavement GAS and BRAKE faded into the city
	# (UI critique 2026-12-21). The pedal above it stays see-through.
	_glass_box.bg_color = Color(UiKit.NIGHT_CARD, 0.78)
	_glass_box.border_color = Color.TRANSPARENT
	_glass_box.set_border_width_all(0)
	_glass_box.set_corner_radius_all(roundi(16.0 * pt))
	_glass_box.corner_radius_top_left = 0
	_glass_box.corner_radius_top_right = 0
	_pad.draw_style_box(_glass_box, Rect2(rect.position.x + 2.0 * pt, rect.end.y - 26.0 * pt, rect.size.x - 4.0 * pt, 24.0 * pt))
	# Screens v3: the ridges fill the pedal above its word, which sits at the bottom (mock 1-hud).
	var ridge := Color(1, 1, 1, 0.22 if grooves > 0 else 0.0)
	var top := rect.position.y + 12.0 * pt
	var low := rect.end.y - 30.0 * pt
	var y := low - 3.0 * pt
	while y >= top:
		_pad.draw_rect(Rect2(rect.position.x + 14.0 * pt, y, rect.size.x - 28.0 * pt, 3.0 * pt), ridge)
		y -= 11.0 * pt


## G13: the nitro on its plate: a lightning bolt in a ring that is the kit. N1: the ring is cut into
## one segment a bottle (a full bottle orange, the one refilling grey as it fills), the plate lights
## while a bottle burns; one triangle array (one 2D draw call). `held`: the finger is on it.
func _draw_nitro(c: Vector2, held: bool) -> void:
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var r := NITRO_R * pt
	var n := maxi(1, nitro_bottles)
	var full := nitro_charge * n
	var ready := full >= 0.999
	var hot := Color(1.0, 0.55, 0.12)
	var lit := nitro_burning or (held and ready)
	_arr_disc(pts, cols, idx, c, r, CARD_BG)
	if lit:
		_arr_disc(pts, cols, idx, c, r, Color(1.0, 0.55, 0.12, 0.32))
	var gap := 0.22 if n > 1 else 0.0
	var span := TAU / n
	for k in n:
		var a0 := -PI * 0.5 + span * k + gap * 0.5
		var a1 := a0 + span - gap
		_arr_ring(pts, cols, idx, c, r - 3.0 * pt, r, a0, a1, 14, Color(1, 1, 1, 0.14))
		var f := clampf(full - k, 0.0, 1.0)
		if f > 0.01:
			_arr_ring(pts, cols, idx, c, r - 3.5 * pt, r, a0, lerpf(a0, a1, f), maxi(2, roundi(14.0 * f)),
					hot if f >= 0.999 else Color(0.6, 0.6, 0.62))
	var ink := ACCENT if lit else (INK if ready else SUB)
	if horn_on:
		# An old bulb horn, so nobody takes it for the sound switch: the rubber bulb, the tube, the bell.
		c.x -= 2.5 * pt
		_arr_ring(pts, cols, idx, c + Vector2(-7.5, 0) * pt, 0.0, 4.6 * pt, 0.0, TAU, 14, ink)
		_arr_fan(pts, cols, idx, [c + Vector2(-4, -1.4) * pt, c + Vector2(4, -1.8) * pt, c + Vector2(4, 1.8) * pt, c + Vector2(-4, 1.4) * pt], ink)
		_arr_fan(pts, cols, idx, [c + Vector2(3, -1.8) * pt, c + Vector2(7.5, -4) * pt, c + Vector2(10.5, -8.5) * pt, c + Vector2(10.5, 8.5) * pt, c + Vector2(7.5, 4) * pt, c + Vector2(3, 1.8) * pt], ink)
		for k in 2:
			_arr_ring(pts, cols, idx, c + Vector2(8, 0) * pt, (4.8 + 3.2 * k) * pt, (6.3 + 3.2 * k) * pt, -0.6, 0.6, 5, ink)
	else:
		_arr_fan(pts, cols, idx, [c + Vector2(3, -10) * pt, c + Vector2(-5, 2) * pt, c + Vector2(1, 2) * pt], ink)
		_arr_fan(pts, cols, idx, [c + Vector2(-3, 10) * pt, c + Vector2(5, -2) * pt, c + Vector2(-1, -2) * pt], ink)
	RenderingServer.canvas_item_add_triangle_array(_pad.get_canvas_item(), idx, pts, cols)


## The night-buses loop: a convex polygon `poly` as a fan into a triangle array.
static func _arr_fan(pts: PackedVector2Array, cols: PackedColorArray, idx: PackedInt32Array, poly: Array, col: Color) -> void:
	var b := pts.size()
	for p: Vector2 in poly:
		pts.append(p)
		cols.append(col)
	for k in range(1, poly.size() - 1):
		idx.append_array([b, b + k, b + k + 1])


## The night-buses loop: a disc into a triangle array.
static func _arr_disc(pts: PackedVector2Array, cols: PackedColorArray, idx: PackedInt32Array, c: Vector2, r: float, col: Color) -> void:
	var poly := []
	for k in 32:
		poly.append(c + Vector2.from_angle(TAU * k / 32.0) * r)
	_arr_fan(pts, cols, idx, poly, col)


## The night-buses loop: a ring's arc (radii r0-r1, angles a0-a1, `n` pieces) into a triangle array.
static func _arr_ring(pts: PackedVector2Array, cols: PackedColorArray, idx: PackedInt32Array, c: Vector2, r0: float, r1: float,
		a0: float, a1: float, n: int, col: Color) -> void:
	var b := pts.size()
	for k in n + 1:
		var d := Vector2.from_angle(lerpf(a0, a1, float(k) / n))
		pts.append_array([c + d * r0, c + d * r1])
		cols.append_array([col, col])
	for k in n:
		var i := b + k * 2
		idx.append_array([i, i + 1, i + 3, i, i + 3, i + 2])


## The badge sits above the phone art.
func _draw_phone() -> void:
	var c := _phone_button.size * 0.5
	var n := phone_badge + messages.unseen
	if n > 0:  # the missed calls (red) and the messages nobody could read (quiet), the count top right
		var bc := c + Vector2(12.0, -12.0) * pt
		_phone_button.draw_circle(bc, 10.0 * pt, UiKit.ALERT if phone_badge > 0 else UiKit.INK)
		var font := ThemeDB.fallback_font
		var fs := _px(UiKit.T_META)
		var txt := str(mini(n, 9))
		var w := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		_phone_button.draw_string(font, bc + Vector2(-w * 0.5, fs * 0.35), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
				UiKit.ON_ALERT if phone_badge > 0 else UiKit.CARD)


## CO TERAZ?'s badge: `n` missed calls on the phone button (0 takes it away).
func set_phone_badge(n: int) -> void:
	if n == phone_badge:
		return
	phone_badge = n
	_phone_button.queue_redraw()


## On screen: a bobbing pointer over the target with the distance. Off screen: an arrow on the
## safe area's edge (below the top row, clear of the status panel), pointing the way.
func _draw_target() -> void:
	if not _target_visible or race_view:
		return
	if _entrance_alpha > 0.0:
		var entrance := turn_entrance_layout()
		_draw_turn_cue(float(entrance.get("alpha", 0.0)))
		if not entrance.is_empty():
			_draw_turn_entrance(entrance)
	else:
		_draw_turn_cue(0.0)
	var inside := _target_inside()
	if inside.size.x <= 0.0 or inside.size.y <= 0.0:
		return  # no room to point (a headless run's tiny window)
	var pin := _pin_shown(inside)
	var e := {} if pin else edge_pointer()
	if not pin and e.is_empty():
		return
	var o := _overlay
	var font := ThemeDB.fallback_font
	var fs := _px(T_BODY)
	var outline := _px(2.5)
	if pin:
		var bob := sin(Time.get_ticks_msec() * 0.006) * 2.0 * pt
		var m := _target_at - Vector2(0, 16.0 * pt + bob)
		var at := pin_label_at(m)
		# PT-10: under a bubble or the banner the pointer goes faint, so their words read clean.
		var box := _pin_bounds(m, at)
		var fade := 0.3 if _blocks(true).any(func(r: Rect2) -> bool: return r.intersects(box)) else 1.0
		var ink := Color(OUTLINE, OUTLINE.a * fade)
		var tint := Color(_target_colour, _target_colour.a * fade)
		_word_plate(Rect2(at - Vector2(0, font.get_ascent(fs)), Vector2(font.get_string_size(_target_label,
				HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x, font.get_height(fs))), fade)
		o.draw_colored_polygon(PackedVector2Array([m + Vector2(-8, -11) * pt, m + Vector2(8, -11) * pt, m + Vector2(0, 2.5) * pt]), ink)
		o.draw_colored_polygon(PackedVector2Array([m + Vector2(-5.5, -9.5) * pt, m + Vector2(5.5, -9.5) * pt, m]), tint)
		o.draw_string_outline(font, at, _target_label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, outline, ink)
		o.draw_string(font, at, _target_label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, tint)
		return
	var tip: Vector2 = e["tip"]
	var dir: Vector2 = e["dir"]
	var quiet := _guide_quiet if _road_arrow() else 0.0
	var fade := lerpf(1.0, GUIDE_QUIET_ALPHA, quiet)
	var ink := Color(OUTLINE, OUTLINE.a * fade)
	var tint := Color(_target_colour, _target_colour.a * fade)
	var shape: Vector2 = e["shape"]
	var back := tip - dir * shape.x
	var side := Vector2(-dir.y, dir.x) * shape.y
	o.draw_colored_polygon(_edge_outline(tip, dir, shape), ink)
	o.draw_colored_polygon(PackedVector2Array([tip, back + side, back - side]), tint)
	var label: Rect2 = e["label"]
	if label.has_area():
		# The quiet guide fades the arrow, never the words: they must read over a bus as over asphalt.
		_word_plate(label, 1.0)
		o.draw_string(font, label.position + Vector2(0, font.get_ascent(fs)), _target_label,
				HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _target_colour)


## The dark plate under the few words drawn straight over the city (the target's metres, the turn's
## metres): the job's orange on asphalt was 2.4:1, and white metres stood on the white lane arrows
## (UI critique 2026-12-21). It hugs the words, so it stays inside the outline the layout reserves.
func _word_plate(words: Rect2, alpha: float) -> void:
	_plate_box.bg_color = Color(UiKit.NIGHT_CARD, WORD_PLATE_A * alpha)
	_plate_box.set_corner_radius_all(roundi(UiKit.R_SMALL * pt))
	_overlay.draw_style_box(_plate_box, words.grow_individual(3.0 * pt, -1.0 * pt, 3.0 * pt, -1.0 * pt))


## The cue's measured box and text runs, including the halo, in HUD pixels.
func turn_cue_layout(entrance_alpha := -1.0) -> Dictionary:
	if not _target_visible or flying or Access.arrow != Access.ARROW_ROUTE:
		return {}
	var clear := Access.nav_hints == Access.Hints.CLEAR
	var quiet := Access.nav_hints == Access.Hints.QUIET
	if entrance_alpha < 0.0:
		entrance_alpha = float(turn_entrance_layout().get("alpha", 0.0))
	var hidden_entrance := _entrance_alpha > 0.0 and entrance_alpha == 0.0
	var cue_alpha := 1.0 if hidden_entrance and _turn_fallback else _turn_alpha
	if cue_alpha <= 0.0:
		return {}
	var lens := _nav_inside or _nav_roof.is_finite()
	var scale_ := LENS_CUE_SCALE if lens else 1.0
	var max_box := (Vector2(156.0, 24.0) if clear else Vector2(68.0, 20.0)) * scale_
	var outline := _px((2.0 if clear else 1.5) * scale_)
	var halo := _px(3.0 * scale_) if not clear else outline
	var glyph := (20.0 if clear else (16.0 if quiet else 17.0)) * pt * scale_
	var gap := (5.0 if clear else 3.0) * pt * scale_
	var words := ""
	if _hint_exit > 0:
		words = Lang.pick("zjazd %d", "exit %d") % _hint_exit
	elif not quiet or hidden_entrance:
		words = "%d m" % _hint_turn_m
	var font := ThemeDB.fallback_font
	var room := minf(max_box.x * pt, _safe.size.x) - glyph - halo * 2.0
	var text_height := maxf(1.0, max_box.y * pt - halo * 2.0)
	var fs := mini(_px((15.0 if clear else 14.0) * Access.text_scale * scale_), floori(text_height))
	var ns := mini(_px(16.0 * Access.text_scale * scale_), floori(text_height))
	var w := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x if not words.is_empty() else 0.0
	while w + gap > room and fs > 1:
		fs -= 1
		w = font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var name_ := " · " + _hint_street if clear and not _hint_street.is_empty() else ""
	var name_room := room - (gap + w if w > 0.0 else 0.0)
	var nw := font.get_string_size(name_, HORIZONTAL_ALIGNMENT_LEFT, -1, ns).x if not name_.is_empty() else 0.0
	if nw > name_room:
		var short := name_
		while not short.is_empty() and nw > name_room:
			short = short.left(-1).strip_edges(false, true)
			name_ = short + "…"
			nw = font.get_string_size(name_, HORIZONTAL_ALIGNMENT_LEFT, -1, ns).x
		if short.length() < 4:
			name_ = ""
			nw = 0.0
	var size := Vector2(glyph + halo * 2.0 + (gap + w if w > 0.0 else 0.0) + nw, max_box.y * pt)
	if size.x > max_box.x * pt or size.x > _safe.size.x:
		return {}
	var centre := _car_screen - Vector2(0.0, TURN_OFFSET * pt)
	if _nav_inside or (clear and not lens):
		centre = Vector2(_safe.get_center().x, _top_y + size.y * 0.5)
	elif lens:
		centre = _nav_roof - Vector2(0.0, size.y * 0.5 + 10.0 * pt)
	centre.x = clampf(centre.x, _safe.position.x + size.x * 0.5, _safe.end.x - size.x * 0.5)
	var box := Rect2(centre - size * 0.5, size)
	if not _safe.encloses(box):
		return {}
	if lens:
		for panel: Control in _placed:
			if panel.visible and (_placed[panel] as Rect2).intersects(box):
				return {}
	var alpha := cue_alpha if clear else cue_alpha * (1.0 - 0.5 * entrance_alpha)
	return {"box": box, "glyph": glyph, "gap": gap, "outline": outline, "halo": halo, "words": words,
			"width": w, "font_size": fs, "street": name_, "street_size": ns, "alpha": alpha}


## An elbow or roundabout ring on its small dark plate in one triangle batch, with the text on the same baseline.
func _draw_turn_cue(entrance_alpha: float) -> void:
	var cue := turn_cue_layout(entrance_alpha)
	if cue.is_empty():
		return
	var box: Rect2 = cue["box"]
	var g: float = cue["glyph"]
	var halo: int = cue["halo"]
	var outline: int = cue["outline"]
	var c := Vector2(box.position.x + halo + g * 0.5, box.get_center().y)
	var alpha: float = cue["alpha"]
	var dark := Color(ROUTE_OUTLINE, alpha)
	var amber := Color(ROUTE_AMBER, alpha)
	var glow := Color(ROUTE_OUTLINE, 0.35 * alpha)
	var stroke := 2.4 * pt * (LENS_CUE_SCALE if _nav_inside or _nav_roof.is_finite() else 1.0)
	_word_plate(box.grow_individual(-2.0 * pt, 1.0 * pt, -2.0 * pt, 1.0 * pt), alpha)
	_tri_begin()
	if _hint_exit > 0:
		var r := g * 0.32
		if halo > outline:
			_tri_ring(c, maxf(0.0, r - stroke - halo), r + halo, 0.0, TAU, glow)
		_tri_ring(c, maxf(0.0, r - stroke - outline), r + outline, 0.0, TAU, dark)
		_tri_ring(c, r - stroke, r, 0.0, TAU, amber)
	else:
		var d := Vector2(float(_hint_side), 0.0)
		var n := Vector2.DOWN
		var tip := c + (d * 0.32 - n * 0.16) * g
		var elbow := c + (-d * 0.32 - n * 0.16) * g
		var stem := PackedVector2Array([elbow + n * g * 0.44, elbow, tip])
		var head := PackedVector2Array([tip + (-d - n) * g * 0.18, tip, tip + (-d + n) * g * 0.18])
		if halo > outline:
			tri_stroke(stem, stroke + halo * 2.0, glow)
			tri_stroke(head, stroke + halo * 2.0, glow)
		tri_stroke(stem, stroke + outline * 2.0, dark)
		tri_stroke(head, stroke + outline * 2.0, dark)
		tri_stroke(stem, stroke, amber)
		tri_stroke(head, stroke, amber)
	_tri_flush(_overlay)
	var words: String = cue["words"]
	var fs: int = cue["font_size"]
	var x := c.x + g * 0.5 + float(cue["gap"])
	var baseline := c.y + fs * 0.35
	_draw_turn_words(words, Vector2(x, baseline), fs, outline, halo, dark, glow)
	_draw_turn_words(cue["street"], Vector2(x + float(cue["width"]), baseline),
			cue["street_size"], outline, halo, dark, glow)


## Thin dark keyline and softer outer edge for the words over bright roofs.
func _draw_turn_words(words: String, at: Vector2, fs: int, outline: int, halo: int, dark: Color, glow: Color) -> void:
	if words.is_empty():
		return
	var font := ThemeDB.fallback_font
	if halo > outline:
		_overlay.draw_string_outline(font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, halo, glow)
	_overlay.draw_string_outline(font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, outline, dark)
	_overlay.draw_string(font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(TURN_WHITE, dark.a))


## Fit the horizontal label once per name and text scale. The layout uses its ink bounds
## to keep the anchored tip and the entire name clear of panels and the player's car.
func turn_entrance_layout(reserve := false) -> Dictionary:
	if _entrance_alpha <= 0.0 or not _safe.has_point(_entrance_screen) or not turn_entrance_enabled():
		return {}
	var quiet := Access.nav_hints == Access.Hints.QUIET
	var clear := Access.nav_hints == Access.Hints.CLEAR
	var tip_size := (Vector2(20.0, 12.0) if quiet else (Vector2(24.0, 14.0) if clear else Vector2(10.0, 6.0))) * pt
	var tip := _entrance_screen - Vector2(0.0, 5.0 * pt if quiet else 0.0)
	var tip_top := tip - Vector2(0.0, tip_size.y)
	var box := Rect2(tip_top - Vector2(tip_size.x * 0.5, 0.0), tip_size).expand(_entrance_screen)
	var words := ""
	var at := Vector2.ZERO
	var outline := _px(1.5)
	var halo := _px(3.0)
	var fs := _px(15.0 * Access.text_scale)
	if not quiet and not _entrance_street.is_empty():
		var font := ThemeDB.fallback_font
		var room := ENTRANCE_NAME_W * pt
		if _entrance_font_size != fs or _entrance_name_room != room:
			_entrance_font_size = fs
			_entrance_name_room = room
			_entrance_name = _entrance_street
			_entrance_name_width = font.get_string_size(_entrance_name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var prefix := _entrance_name
			while _entrance_name_width > room and not prefix.is_empty():
				prefix = prefix.left(-1).strip_edges(false, true)
				_entrance_name = prefix + "…"
				_entrance_name_width = font.get_string_size(_entrance_name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		words = _entrance_name
		at = tip_top - Vector2(_entrance_name_width * 0.5, ENTRANCE_GAP * pt + outline + font.get_descent(fs))
		var text_box := Rect2(at - Vector2(0.0, font.get_ascent(fs)), Vector2(_entrance_name_width, font.get_height(fs)))
		box = box.merge(text_box.grow(halo))
	if not _safe.encloses(box) or box.position.y < _row_bottom():
		return {}
	for panel: Control in [_status, _pill]:
		if panel.visible and panel.get_global_rect().intersects(box):
			return {}
	if _nav_car_box(Vector2(25.0, 14.0)).intersects(box):
		return {}
	if _nav_inside and tip.y > _safe.position.y + _safe.size.y * CABIN_ROAD_END:
		return {}
	if _turn_alpha > 0.0 and (turn_cue_layout(1.0).get("box", Rect2()) as Rect2).intersects(box):
		return {}
	for r: Rect2 in _blocks(false, not reserve, reserve):
		if r.intersects(box):
			return {}
	return {"box": box, "tip": tip, "tip_size": tip_size, "words": words, "at": at,
			"outline": outline, "halo": halo, "font_size": fs, "outlined_tip": quiet or clear,
			"alpha": _entrance_alpha * (0.95 if quiet else 1.0)}


## A single downward tip in the HUD's triangle batch, with the cue's soft keyline on the name.
func _draw_turn_entrance(marker: Dictionary) -> void:
	var tip: Vector2 = marker["tip"]
	var size: Vector2 = marker["tip_size"]
	var alpha: float = marker["alpha"]
	var dark := Color(ROUTE_OUTLINE, alpha)
	var amber := Color(ROUTE_AMBER, alpha)
	var left := tip - Vector2(size.x * 0.5, size.y)
	var right := left + Vector2(size.x, 0.0)
	_tri_begin()
	if marker["outlined_tip"]:
		_tri(left, right, tip, dark, dark, dark)
		left += Vector2(3.0, 1.5) * pt
		right += Vector2(-3.0, 1.5) * pt
		tip.y -= 2.5 * pt
	_tri(left, right, tip, amber, amber, amber)
	_tri_flush(_overlay)
	_draw_turn_words(marker["words"], marker["at"], marker["font_size"], marker["outline"],
			marker["halo"], dark, Color(ROUTE_OUTLINE, 0.35 * alpha))


## A turn cue by the car or a street name at the turn is on screen. Between turns (F 2026-12-14: a
## GŁODNO order taken far away showed nothing but the minimap's line) the edge arrow points the way.
func _route_cue_up() -> bool:
	var entrance := turn_entrance_layout()
	return _turn_alpha > 0.0 or not entrance.is_empty() or (_turn_fallback and _entrance_alpha > 0.0)


## The on-screen target pin's distance: its baseline start over the pin's point `m`, centred on it
## but kept inside the safe area (PT-95, Autopilot hunt 14 Dec: a target near the screen's side,
## inside the 28 pt inset, drew "KEBAB 35 m" half off the right edge).
func pin_label_at(m: Vector2) -> Vector2:
	var w := ThemeDB.fallback_font.get_string_size(_target_label, HORIZONTAL_ALIGNMENT_LEFT, -1, _px(T_BODY)).x
	var margin := _px(2.5) + 2.0 * pt
	var x := clampf(m.x - w * 0.5, _safe.position.x + margin, maxf(_safe.position.x + margin, _safe.end.x - margin - w))
	return Vector2(x, m.y - 15.0 * pt)


## The on-screen pin needs room for the triangle and the full outlined label.
func _pin_bounds(marker: Vector2, baseline: Vector2) -> Rect2:
	var font := ThemeDB.fallback_font
	var fs := _px(T_BODY)
	var label_size := Vector2(font.get_string_size(_target_label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x, font.get_height(fs))
	var label := Rect2(baseline - Vector2(0, font.get_ascent(fs)), label_size).grow(_px(2.5))
	return label.merge(Rect2(marker - Vector2(8, 11) * pt, Vector2(16, 14) * pt))


## PT-97: a card can cover part of the pin even when its anchor is clear.
func _pin_shown(inside: Rect2) -> bool:
	if not inside.has_point(_target_at):
		return false
	var marker := _target_at - Vector2(0, 16.0 * pt)
	var box := _pin_bounds(marker, pin_label_at(marker)).grow(2.0 * pt)  # bob range
	var status := status_rect()
	return _safe.encloses(box) and not status.intersects(box) and not status.has_point(_target_at) and not _coach_box.intersects(box)


## Where the status panel stands (its placed spot once laid out), empty while it is hidden.
func status_rect() -> Rect2:
	if not _status.visible:
		return Rect2()
	return _placed.get(_status, _status.get_global_rect())


## The edge arrow's length (points).
const EDGE_ARROW := 13.5


## Where the target pointer may stand: the safe area inset 28 pt, below the top row.
func _target_inside() -> Rect2:
	var margin := 28.0 * pt
	var top := _row_bottom() + 24.0 * pt
	# PT-97 (Autopilot hunt 14 Dec): the status panel's bottom used to lower this top across the whole
	# width, so with a job card up a target ahead put the edge arrow on the car. The panel is one of
	# the arrow's blocks instead (`_blocks`), and so is the car.
	return Rect2(_safe.position.x + margin, top, _safe.size.x - margin * 2.0, _safe.end.y - margin - top)


## The outline, text rectangle and bounds offered to drawing and placement.
func edge_pointer() -> Dictionary:
	var inside := _target_inside()
	if not _target_visible or not inside.has_area() or _pin_shown(inside):
		return {}
	var road := _road_arrow()
	if Access.arrow == Access.ARROW_OFF or (road and _guide_on_road and _route_cue_up()):
		return {}
	var centre := inside.get_center()
	var d := _aim(centre) - centre
	if d.length() < 1.0:
		return {}
	var font := ThemeDB.fallback_font
	var fs := _px(T_BODY)
	var label_size := Vector2(font.get_string_size(_target_label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x, font.get_height(fs))
	var shape := EDGE_ARROW * pt * (Vector2(1.3, 0.42) if road else Vector2(1.0, 0.6))
	var t := minf((inside.size.x * 0.5) / maxf(absf(d.x), 0.001), (inside.size.y * 0.5) / maxf(absf(d.y), 0.001))
	return _edge_spot(centre + d * t, inside, label_size, shape)


func _edge_outline(tip: Vector2, dir: Vector2, shape: Vector2) -> PackedVector2Array:
	var outer_tip := tip + dir * 2.5 * pt
	var back := tip - dir * (shape.x + 2.5 * pt)
	var side := Vector2(-dir.y, dir.x) * (shape.y + (EDGE_ARROW * 0.1 + 2.0) * pt)
	return PackedVector2Array([outer_tip, back + side, back - side])


## PT-10: the rects the target pointer keeps clear of: the speech bubbles and the floating
## panels on screen (only the banner, with `banner_only`, for the pointer over the target).
func _blocks(banner_only: bool, with_speech := true, reserve_turn := false) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for c: Control in _placed:
		# The entrance gets first claim on its space when placing optional tickets.
		if reserve_turn and (c == _coach_ticket or (c == _card and _card_optional)):
			continue
		if c.visible and c != _status and (not banner_only or c == _banner):
			out.append(_placed[c])
	if not banner_only:
		if _status.visible:
			out.append(status_rect().grow(8.0 * pt))
	if with_speech and speech != null and "rects" in speech:
		# A bubble's tail reaches past its card (bubbles.gd TAIL).
		for r: Rect2 in speech.rects:
			out.append(r.grow(10.0 * pt))
	if not banner_only:
		# The edge arrow keeps off the fixed controls too: pointing up-left it hid under the
		# minimap and the wallet (the main line's arrow to a rival in the west, 2026-11-03).
		for c: Control in [_zoom_out_button, _zoom_in_button, _view_button, _view_plate, _minimap, _wallet, _koguty]:
			if c != null and c.visible:
				out.append(Rect2(c.position, c.size))
		out.append_array(_pedal_rects())
	return out


## Search the existing bounded run along the edge. Keep the nearest clear arrow if only its text
## would overlap something, and prefer a position that can show both.
func _edge_spot(tip: Vector2, inside: Rect2, label_size: Vector2, shape: Vector2) -> Dictionary:
	var blocks := _blocks(false)  # Includes the pedal rects for both the arrow and its label.
	var car_box := _nav_car_box(Vector2(40.0, 32.0))  # PT-97
	if car_box.has_area():
		blocks.append(car_box)
	var vertical := absf(tip.x - inside.position.x) < 0.5 or absf(tip.x - inside.end.x) < 0.5
	var step := (Vector2.DOWN if vertical else Vector2.RIGHT) * 12.0 * pt
	var label_outline := float(_px(2.5))
	var arrow_only := {}
	for k in 25:
		for offset: float in ([0.0] if k == 0 else [float(k), -float(k)]):
			var p := tip + step * offset
			if not inside.grow(0.5).has_point(p):
				continue
			var dir := (_aim(p) - p).normalized()
			var poly := _edge_outline(p, dir, shape)
			var arrow := Rect2(poly[0], Vector2.ZERO).expand(poly[1]).expand(poly[2])
			if not _safe.encloses(arrow) or blocks.any(func(r: Rect2) -> bool: return r.intersects(arrow)):
				continue
			if arrow_only.is_empty():
				arrow_only = {"tip": p, "dir": dir, "shape": shape, "label": Rect2(), "bounds": arrow}
			var extent := absf(dir.x) * label_size.x * 0.5 + absf(dir.y) * label_size.y * 0.5
			var centre := p - dir * (shape.x + 2.5 * pt + 6.0 * pt + label_outline + extent)
			var label := Rect2(centre - label_size * 0.5, label_size)
			var box := arrow.merge(label.grow(label_outline))
			if _safe.encloses(box) and not blocks.any(func(r: Rect2) -> bool: return r.intersects(box)):
				return {"tip": p, "dir": dir, "shape": shape, "label": label, "bounds": box}
	return arrow_only


# --- loop 3g-1: the police -----------------------------------------------------------------------

## The koguty plate's width (points): three domes.
const KOGUTY_W := 74.0


func _build_police() -> void:
	var style := _panel_box(8.0, 6.0)
	style.content_margin_left = 14.0 * pt
	style.content_margin_right = 14.0 * pt
	style.border_color = POLICE_BLUE
	style.set_border_width_all(0)
	style.border_width_left = roundi(4.0 * pt)
	_police_pill = PanelContainer.new()
	_police_pill.name = "police"
	_police_pill.add_theme_stylebox_override("panel", style)
	_police_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 0)
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_police_pill.add_child(rows)
	_police_pl = _label(T_BODY, INK)
	_police_pl.name = "police_pl"
	_police_pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rows.add_child(_police_pl)
	_police_en = _label(T_SUB, SUB)
	_police_en.name = "police_en"
	_police_en.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rows.add_child(_police_en)
	_police_gap = Control.new()
	_police_gap.name = "police_gap"
	_police_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_police_gap.custom_minimum_size = Vector2(120.0 * pt, 9.0 * pt)
	_police_gap.visible = false
	_police_gap.draw.connect(_draw_police_gap)
	rows.add_child(_police_gap)
	add_child(_police_pill)
	# The koguty's place beside the wallet (the layout keeps it); the overlay draws them.
	_koguty = Control.new()
	_koguty.name = "koguty"
	_koguty.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_koguty.visible = false
	add_child(_koguty)


## The roosters: `lit` of three (the chase's level) in `mode` 1 (a chase), 2 (searching: grey,
## blinking), 3 (a warning: the first one's outline blinks for 2 s), or 0 (hidden).
func set_koguty(lit: int, mode: int) -> void:
	if lit == _koguty_lit and mode == _koguty_mode:
		return
	if mode != _koguty_mode:
		_koguty_t = 0.0
	_koguty_lit = lit
	_koguty_mode = mode
	var show := mode != 0
	if show != _koguty.visible:
		_koguty.visible = show
		_mark()
	_police_fx.queue_redraw()


## The koguty, drawn by the overlay (one draw call with it): the plate in the card recipe, three
## domes (lit blue and red in turns, grey and blinking while searching, an outline otherwise;
## a warning blinks the first one's outline blue and red).
func _koguty_tris() -> void:
	var at := _koguty.position
	var size := _koguty.size
	var edge := maxf(1.0, roundf(pt * 0.5))
	_tri_round_rect(Rect2(at, size), 9.0 * pt, CARD_EDGE)
	_tri_round_rect(Rect2(at, size).grow(-edge), 9.0 * pt - edge, CARD_BG)
	var blink_on := Access.calm or fmod(_koguty_t, 0.5) < 0.3
	var flip := lights_flip(250)
	for k in 3:
		var c := at + Vector2((14.0 + k * 23.0) * pt, size.y * 0.5 + 5.0 * pt)
		var r := 8.0 * pt
		var lit := k < _koguty_lit and _koguty_mode == 1
		var grey := k < _koguty_lit and _koguty_mode == 2
		if lit:
			# Blue and red halves taking turns, like the light bar.
			_tri_fan(c, r, PI, PI * 1.5, LENS_BLUE if flip else LENS_BLUE.darkened(0.5))
			_tri_fan(c, r, PI * 1.5, TAU, LENS_RED.darkened(0.5) if flip and not Access.calm else LENS_RED)
		elif grey:
			_tri_fan(c, r, PI, TAU, Color(0.62, 0.62, 0.66, 0.9 if blink_on else 0.35))
		else:
			var outline := Color(1, 1, 1, 0.3)
			if _koguty_mode == 3 and k == 0:
				outline = LENS_BLUE if blink_on else LENS_RED
			_tri_ring(c, r - maxf(1.0, 1.5 * pt), r, PI, TAU, outline)
		var base := Color(0.75, 0.75, 0.78) if lit or grey else Color(1, 1, 1, 0.25)
		_tri_rect(Rect2(c + Vector2(-r - 1.5 * pt, 0.0), Vector2(r * 2.0 + 3.0 * pt, 3.0 * pt)), base)


## The police pill at the top centre (Polish over English); empty words hide it. First-hour step 2:
## `gap` (0..1) fills the bar under the words in `mode` 1 (a chase: the escape made), 2 (the
## search: what is left of it) or 3 (being caught: how far the stop is); mode 0 has no bar.
func police_pill(pl: String, en: String, gap := 0.0, mode := 0) -> void:
	pl = Lang.pick(pl, en)
	en = ""
	if pl == "":
		_show(_police_pill, false)
		return
	var bar := mode != 0
	if _police_pl.text != pl or _police_en.text != en or _police_gap.visible != bar:
		_police_pl.text = pl
		_police_en.text = en
		_police_en.visible = en != ""
		_police_gap.visible = bar
		_police_pill.reset_size()
		_mark()  # other words, another width: back to the middle
	gap = clampf(gap, 0.0, 1.0)
	if bar and (mode != _gap_mode or absf(gap - _gap_share) > 0.004):
		# Only a drawn share is kept: a slow bar (the search, 0.002 a frame) adds up to its next step.
		_gap_share = gap
		_gap_mode = mode
		_police_gap.queue_redraw()
	_show(_police_pill, true)


## The pill's bar: a dark track and the fill, gathered as triangles, one draw call.
func _draw_police_gap() -> void:
	var size := _police_gap.size
	var h := 5.0 * pt
	var track := Rect2(Vector2(0.0, (size.y - h) * 0.5 + 1.0 * pt), Vector2(size.x, h))
	_tri_begin()
	_tri_round_rect(track, h * 0.5, Color(1, 1, 1, 0.16))
	var w := track.size.x * _gap_share
	if w >= 1.0:
		_tri_round_rect(Rect2(track.position, Vector2(maxf(w, h), h)), h * 0.5, [GAP_GOLD, GAP_SEARCH, UiKit.ALERT][_gap_mode - 1])
	_tri_flush(_police_gap)


## The overlay: the blue-red edge breath at `breath` (0..1; at most 10 % opacity at the very
## edge), the chasers' screen points (HUD pixels; one off screen gets a rooster pinned to the
## edge, towards it), and the lizak paddle over a trap's officer (a screen point, or INF).
func police_fx(breath: float, chasers: PackedVector2Array, lizak: Vector2) -> void:
	var was := _breath > 0.0 or not _edge_roosters.is_empty() or _lizak != Vector2.INF
	_breath = breath
	_edge_roosters = chasers
	_lizak = lizak
	if was or _breath > 0.0 or not chasers.is_empty() or lizak != Vector2.INF:
		_police_fx.queue_redraw()


## The police lights' turn on the HUD, blue then red every `ms`. The Calm setting promises no flashing, so
## it stays on blue there (as the patrol cars' own bars burn steady).
static func lights_flip(ms: int) -> bool:
	return Access.calm or int(Time.get_ticks_msec() / float(ms)) % 2 == 0


func _draw_police_fx() -> void:
	var o := _police_fx
	var s := _screen
	_tri_begin()
	if _breath > 0.0:
		# A band at each edge, blue on the left and top, red on the right and bottom, breathing in
		# turns once a second; 10 % at the edge, gone 9 % of the height into the screen.
		var pulse := 0.5 if Access.calm else 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.001 * TAU)
		var a := 0.1 * _breath
		var band := s.y * 0.09
		var blue := Color(LENS_BLUE, a * pulse)
		var red := Color(LENS_RED, a * (1.0 - pulse))
		var clear_b := Color(LENS_BLUE, 0.0)
		var clear_r := Color(LENS_RED, 0.0)
		var tl := Vector2.ZERO
		var tr := Vector2(s.x, 0.0)
		var br := s
		var bl := Vector2(0.0, s.y)
		var itl := Vector2(band, band)
		var itr := Vector2(s.x - band, band)
		var ibr := s - Vector2(band, band)
		var ibl := Vector2(band, s.y - band)
		_tri_quad(tl, itl, ibl, bl, [blue, clear_b, clear_b, blue])
		_tri_quad(tl, tr, itr, itl, [blue, blue, clear_b, clear_b])
		_tri_quad(tr, br, ibr, itr, [red, red, clear_r, clear_r])
		_tri_quad(bl, ibl, ibr, br, [red, clear_r, clear_r, red])
	# The koguty over the breath (the layout keeps their place clear of every panel).
	if _koguty.visible:
		_koguty_tris()
	var inside := Rect2(_safe.position.x + 34.0 * pt, _top_y + 20.0 * pt, _safe.size.x - 68.0 * pt, _safe.end.y - 54.0 * pt - _top_y)
	var flip := lights_flip(250)
	for p in _edge_roosters:
		if inside.size.x <= 0.0 or inside.size.y <= 0.0 or inside.has_point(p):
			continue
		# A chaser off screen: a rooster on a dark disc at the edge, towards it.
		var centre := inside.get_center()
		var d := p - centre
		var k := minf((inside.size.x * 0.5) / maxf(absf(d.x), 0.001), (inside.size.y * 0.5) / maxf(absf(d.y), 0.001))
		var at := centre + d * k
		_tri_fan(at, 15.0 * pt, 0.0, TAU, CARD_BG)
		_tri_ring(at, 13.0 * pt, 15.0 * pt, 0.0, TAU, LENS_BLUE if flip else LENS_RED)
		_tri_fan(at + Vector2(0, 4.0 * pt), 8.0 * pt, PI, TAU, LENS_BLUE if flip else LENS_RED)
	if _lizak != Vector2.INF:
		# The lizak (the round stop paddle) over the officer, bobbing 2 pt at 2 Hz.
		var bob := sin(Time.get_ticks_msec() * 0.001 * TAU * 2.0) * 2.0 * pt
		var c := _lizak + Vector2(0, -26.0 * pt + bob)
		_tri_rect(Rect2(c + Vector2(-1.5, 6.0) * pt, Vector2(3.0, 12.0) * pt), Color("#2a2622"))
		_tri_fan(c, 9.0 * pt, 0.0, TAU, OUTLINE)
		_tri_fan(c, 8.0 * pt, 0.0, TAU, LENS_RED)
		_tri_fan(c, 5.0 * pt, 0.0, TAU, INK)
	_tri_flush(o)
	if _breath > 0.0 or not _edge_roosters.is_empty() or _lizak != Vector2.INF or _koguty_mode == 1:
		o.queue_redraw()


## Loop 3g-1: shapes gathered as triangles and drawn with one call a surface (the minimap's marks,
## the koguty and the police overlay): each draw_* call was a draw call of its own (+33 in the 2D
## pass in a chase; police.md section 12 allows +4). Kept cheap for GDScript: plain appends, the
## circle's points from a table, the minimap's rim built once, the index list reused.
var _tri_pts := PackedVector2Array()
var _tri_cols := PackedColorArray()
var _tri_idx := PackedInt32Array()
## A unit circle in TRI_SEGMENTS steps (screen y down: index 0 points right, a quarter is down).
const TRI_SEGMENTS := 24
var _unit := PackedVector2Array()
var _rim_key := []
var _rim_pts := PackedVector2Array()
var _rim_cols := PackedColorArray()


func _tri_begin() -> void:
	_tri_pts.clear()
	_tri_cols.clear()
	if _unit.is_empty():
		for k in TRI_SEGMENTS + 1:
			_unit.append(Vector2(cos(TAU * k / TRI_SEGMENTS), sin(TAU * k / TRI_SEGMENTS)))


func _tri(a: Vector2, b: Vector2, c: Vector2, ca: Color, cb: Color, cc: Color) -> void:
	_tri_pts.append(a)
	_tri_pts.append(b)
	_tri_pts.append(c)
	_tri_cols.append(ca)
	_tri_cols.append(cb)
	_tri_cols.append(cc)


## A quad a, b, c, d (in order round it), a colour at each corner.
func _tri_quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2, cols: Array) -> void:
	_tri(a, b, c, cols[0], cols[1], cols[2])
	_tri(a, c, d, cols[0], cols[2], cols[3])


func _tri_rect(r: Rect2, col: Color) -> void:
	var b := Vector2(r.end.x, r.position.y)
	var d := Vector2(r.position.x, r.end.y)
	_tri(r.position, b, r.end, col, col, col)
	_tri(r.position, r.end, d, col, col, col)


## A rectangle with round corners of `radius`.
func _tri_round_rect(r: Rect2, radius: float, col: Color) -> void:
	var k := minf(radius, minf(r.size.x, r.size.y) * 0.5)
	_tri_rect(r.grow_individual(0.0, -k, 0.0, -k), col)
	_tri_rect(Rect2(r.position + Vector2(k, 0.0), Vector2(r.size.x - 2.0 * k, k)), col)
	_tri_rect(Rect2(Vector2(r.position.x + k, r.end.y - k), Vector2(r.size.x - 2.0 * k, k)), col)
	_tri_fan(r.position + Vector2(k, k), k, PI, PI * 1.5, col)
	_tri_fan(Vector2(r.end.x - k, r.position.y + k), k, PI * 1.5, TAU, col)
	_tri_fan(r.end - Vector2(k, k), k, 0.0, PI * 0.5, col)
	_tri_fan(Vector2(r.position.x + k, r.end.y - k), k, PI * 0.5, PI, col)


## A disc's slice from angle a0 to a1 (radians, multiples of a quarter; screen y down, so PI..TAU
## is the top half), in the table's steps.
func _tri_fan(c: Vector2, r: float, a0: float, a1: float, col: Color) -> void:
	var k0 := roundi(a0 / TAU * TRI_SEGMENTS)
	var k1 := roundi(a1 / TAU * TRI_SEGMENTS)
	for k in range(k0, k1):
		_tri(c, c + _unit[k] * r, c + _unit[k + 1] * r, col, col, col)


## A ring between radii r0 and r1 from angle a0 to a1 (as _tri_fan).
func _tri_ring(c: Vector2, r0: float, r1: float, a0: float, a1: float, col: Color) -> void:
	var k0 := roundi(a0 / TAU * TRI_SEGMENTS)
	var k1 := roundi(a1 / TAU * TRI_SEGMENTS)
	for k in range(k0, k1):
		var u := _unit[k]
		var v := _unit[k + 1]
		_tri(c + u * r0, c + u * r1, c + v * r1, col, col, col)
		_tri(c + u * r0, c + v * r1, c + v * r0, col, col, col)


## The minimap's rim: a smooth ring of 64 steps (r0-r1 in `col`, then r1-r2 in `col2` when r2 > r1),
## built when its size or colour changes (cached: the overlay redraws every frame).
func _tri_rim(c: Vector2, r0: float, r1: float, col: Color, r2 := 0.0, col2 := Color.TRANSPARENT) -> void:
	var key := [c, r0, r1, col, r2, col2]
	if key != _rim_key:
		_rim_key = key
		_rim_pts.clear()
		_rim_cols.clear()
		for band: Array in [[r0, r1, col], [r1, r2, col2]]:
			var a: float = band[0]
			var b: float = band[1]
			if b <= a:
				continue
			for k in 64:
				var u := Vector2(cos(TAU * k / 64.0), sin(TAU * k / 64.0))
				var v := Vector2(cos(TAU * (k + 1) / 64.0), sin(TAU * (k + 1) / 64.0))
				_rim_pts.append_array(PackedVector2Array([c + u * a, c + u * b, c + v * b, c + u * a, c + v * b, c + v * a]))
				for i in 6:
					_rim_cols.append(band[2])
	_tri_pts.append_array(_rim_pts)
	_tri_cols.append_array(_rim_cols)


## Draws what was gathered on `item` with one call.
func _tri_flush(item: CanvasItem) -> void:
	var n := _tri_pts.size()
	if n == 0:
		return
	if _tri_idx.size() < n:
		for i in range(_tri_idx.size(), n + 256):
			_tri_idx.append(i)
	RenderingServer.canvas_item_add_triangle_array(item.get_canvas_item(), _tri_idx.slice(0, n), _tri_pts, _tri_cols)


## Chasers (map x, z) and the speed traps the player knows of, on the minimap; in a chase, the
## hiding spots near (first-hour step 2: a blinking green ring, pinned to the rim).
## `patrols`, `radars` and `blocks`: see `_patrol_marks`.
func set_police_marks(chasers: PackedVector2Array, traps: PackedVector2Array, hides := PackedVector2Array(),
		patrols := PackedVector3Array(), radars := PackedVector4Array(), blocks := PackedVector4Array()) -> void:
	_police_marks = chasers
	_trap_marks = traps
	_hide_marks = hides
	_patrol_marks = patrols
	_radar_marks = radars
	_block_marks = blocks


## Where the police look for the car on both maps: (x, z, radius in m), or INF for no search.
func set_search_area(area: Vector3) -> void:
	_search_area = area


## The part of a circle of radius `r` round `c` that lies on a disc of radius `disc` round (0, 0):
## [its corners in order, how many of them, from the first, are on the circle's own edge]; the rest is
## the disc's rim. Empty when they don't meet; no edge when the whole disc is inside the circle.
static func search_shape(c: Vector2, r: float, disc: float) -> Array:
	var pts := PackedVector2Array()
	var d := c.length()
	if d >= r + disc:
		return [pts, 0]
	if d + r <= disc:
		for k in SEARCH_STEPS + 1:
			pts.append(c + Vector2.from_angle(TAU * k / SEARCH_STEPS) * r)
		return [pts, pts.size()]
	if d + disc <= r:
		for k in SEARCH_STEPS:
			pts.append(Vector2.from_angle(TAU * k / SEARCH_STEPS) * disc)
		return [pts, 0]
	# Two arcs between the two points where the edges cross: the circle's, then the rim's.
	var out := c.angle()
	var own := acos(clampf((d * d + r * r - disc * disc) / (2.0 * d * r), -1.0, 1.0))
	var rim := acos(clampf((d * d + disc * disc - r * r) / (2.0 * d * disc), -1.0, 1.0))
	var n := SEARCH_STEPS / 2
	for k in n + 1:
		pts.append(c + Vector2.from_angle(out + PI - own + 2.0 * own * k / n) * r)
	for k in range(1, n):
		pts.append(Vector2.from_angle(out - rim + 2.0 * rim * k / n) * disc)
	return [pts, n + 1]


## The search on the minimap, under every mark.
func _search_area_on(centre: Vector2, s: float) -> void:
	if _search_area != Vector3.INF:
		search_mark(centre + ((Vector2(_search_area.x, _search_area.y) - _mini_car) * s).rotated(_mini_yaw),
				_search_area.z * s, centre, _mini_radius - 2.0 * pt)


## The search into the batch: a circle of radius `r` round `at`, the part on the disc of radius `disc`
## round `centre` (INF: all of it, the full map). Its edge breathes slowly (steady in the Calm setting).
func search_mark(at: Vector2, r: float, centre := Vector2.ZERO, disc := INF) -> void:
	var c := at - centre
	var shape := search_shape(c, r, disc if disc < INF else c.length() + r + 1.0)
	var pts: PackedVector2Array = shape[0]
	var first := _tri_pts.size()
	for k in range(1, pts.size() - 1):
		_tri_pts.append(centre + pts[0])
		_tri_pts.append(centre + pts[k])
		_tri_pts.append(centre + pts[k + 1])
	var wash := _tri_pts.size()
	var w := 2.0 * pt
	for k in int(shape[1]) - 1:
		var a := pts[k]
		var b := pts[k + 1]
		var a2 := a - (a - c) * (w / r)
		var b2 := b - (b - c) * (w / r)
		_tri_pts.append_array(PackedVector2Array([centre + a, centre + b, centre + b2, centre + a, centre + b2, centre + a2]))
	var cols := PackedColorArray()
	cols.resize(wash - first)
	cols.fill(Color(POLICE_BLUE, SEARCH_WASH))
	_tri_cols.append_array(cols)
	cols.resize(_tri_pts.size() - wash)
	cols.fill(Color(LENS_BLUE, 0.9 if Access.calm else 0.85 + 0.15 * sin(Time.get_ticks_msec() * 0.005)))
	_tri_cols.append_array(cols)


## The road's speed limit as a sign on the minimap's rim (km/h; 0: none); `over`: fast enough for the
## police to act. police.gd shows it only while a patrol or an armed radar is near.
func set_road_limit(kmh: int, over := false) -> void:
	_road_limit = kmh
	_road_over = over


## The crash scene's spot (map x, z) on the minimap and the full map, or Vector2.INF for none.
func set_scene_mark(at: Vector2) -> void:
	_scene_mark = at


## Lays out a panel another script made (the pull-over card) like the HUD's own passing panels,
## at the top or the bottom centre (`spot`); the bubbles keep clear of it.
func add_panel(c: Control, spot: String) -> void:
	_panel_spots[c] = spot
	c.visible = false
	add_child(c)
	_floating.insert(1, c)  # the fixed instrument always reserves its rectangle first
	_wants[c] = false


## Loop 3g-1: the car's pedals off the screen (and their room free) while the car is held.
func set_pedals_hidden(on: bool) -> void:
	if on != _pedals_hidden:
		_pedals_hidden = on
		_drop_arrows()
		brake = false
		_brake_index = -1
		_brake_more.clear()
		gas = false
		_gas_index = -1
		_gas_more.clear()
		_pad.queue_redraw()
		_mark()


# --- desktop: --no-touch ---------------------------------------------------------------------
## Desktop: --no-touch (trailer loop): the touch-only controls off the screen and their room
## free (see `touch_off`); main.gd calls it once after building the HUD.
func set_touch_off(on: bool) -> void:
	touch_off = on
	if on:
		_drop_arrows()
	_pad.queue_redraw()
	_mark()


# --- the gamepad loop ------------------------------------------------------------------------
## True while the pad was used last (main.gd `_note_pad`): the touch pedals and pads are off the
## screen as with --no-touch, and the hints speak of the pad. A finger brings them back at once.
var pad_mode := false
## --no-touch's own setting, so leaving pad mode puts back what the run asked for.
var _touch_base := false


func set_pad_mode(on: bool, touch_base: bool) -> void:
	_touch_base = touch_base
	if on == pad_mode:
		return
	pad_mode = on
	if on:
		keys_mode = false
	set_touch_off(on or keys_mode or touch_base)
	if _pill.visible:
		_label_pill()


## Mac step 1 (F 2026-11-20, mac_mode.gd): true while the keyboard played last (main.gd
## `_note_pad`, on a phone, tablet or Mac build): the touch pedals and pads are off the screen as
## with the pad, and the hints name the keys (the --no-touch lines). A finger or a click brings
## them back (`_input`).
var keys_mode := false


func set_keys_mode(on: bool, touch_base: bool) -> void:
	_touch_base = touch_base
	if on == keys_mode:
		return
	keys_mode = on
	set_touch_off(on or pad_mode or touch_base)
	if _pill.visible:
		_label_pill()
# --- end desktop: --no-touch -----------------------------------------------------------------


func show_panel(c: Control, on: bool) -> void:
	_show(c, on)
	if on:
		c.reset_size()
		_mark()


# --- the message director (docs/design/hud-messages.md, F 2026-11-11) ---------------------------

## Every line the HUD puts up goes through one decision (messages.gd): show it now, keep it in the
## queue for later, or drop it, by its channel, its priority and the context (free roam, a quest,
## a chase, a scripted moment). The bubbles follow the same context (chatter.gd `context`).
var messages := Messages.new()
## True while a quest runs that may show no status card of its own (main.gd: a race, a job, a ride,
## a rescue, a questline, a tour, the night meet). Asked QUEST_POLL times a second.
var quest_on: Callable
const QUEST_POLL := 4.0
var _quest_now := false
var _quest_poll := 0.0
## When the player last pressed RADIO or its next key (ms): only a station or skip can claim the press.
var _radio_touch_ms := -Messages.RADIO_OWN_MS
var _toast_item := {}
var _spot_item := {}
var _toast_age := 0.0
## The compact quest card: how long the hint stays (s) after its reading time, the shape of the
## hint now (its words without the numbers) and how long it has left.
const HINT_HOLD := 3.0
var _hint_key := ""
var _hint_left := 0.0
## The instructions this quest already showed long enough to read. An instruction that stepped aside
## for a line of talk used to come back after every line: "Head for the teal beacon" four times in one ride.
var _hints_read := {}
var _digits := RegEx.create_from_string("[0-9]+([.,:][0-9]+)*")
## The road ahead stays clear of bubbles from this speed (km/h); the boxes along it (points).
const KEEP_CLEAR_KMH := 12.0
const KEEP_CLEAR_HALF := 46.0
## HUD messages PR 2: the gap (pt) round the turn cue and the entrance name that text keeps.
const NAV_GAP := 6.0
## The isometric view squashes the map's up and down this much on screen.
const VIEW_SQUASH := 0.62
## The challenge button (the call to action): its age (the pop and the breath) and colour.
var _cta_t := 0.0
var _cta_accent := Color.WHITE
var _cta_plate: StyleBoxFlat
const CTA_H := 58.0
const CTA_MIN_W := 248.0
const CTA_FLAG := 34.0


## A friend's call may ring now (messages.gd `call_ok`): no quest, no chase, settled, spaced, past the
## quiet time after a finish.
func call_ok() -> bool:
	messages.tick(0.0, context_now(), _kmh)
	return messages.call_ok()


## A friend's call can't ring for a while yet, after a no (messages.gd `call_far`).
func call_far() -> bool:
	return messages.call_far()


## Callers with their own timing use the current driving context for ring admission.
func ring_ok(over_order := false) -> bool:
	messages.tick(0.0, context_now(), _kmh)
	return messages.ring_ok(over_order)


## The quiet time after a finish is on (messages.gd `quiet`), or the last card is under OFFER_SPACING s
## back (`spaced`, F 2026-11-19), or a chase or a scripted moment is on: the ride app's requests and
## Bartek's calls, which do not ask `call_ok`, wait for it too (TD-3). A passenger's request card came
## up in the middle of a chase (check_offer_pairs.gd).
func offers_quiet() -> bool:
	messages.tick(0.0, context_now(), _kmh)
	return messages.context >= Messages.CHASE or messages.quiet() or not messages.spaced()


## An offer that comes by itself may show now (messages.gd `offer_ok`): free roam, settled, OFFER_SPACING
## s after the last card, past the quiet time; no call gap (main.gd `_free_block`, the guide's cards).
func offer_ok() -> bool:
	messages.tick(0.0, context_now(), _kmh)
	return messages.offer_ok()


## A radio press belongs to its station or skip caption, including during a chase.
func radio_touched() -> void:
	_radio_touch_ms = Time.get_ticks_msec()


## The context now (messages.gd): a scripted moment (`hush`), a chase (the police after the car or
## searching, an active race, the countdown banner), a quest (the status card, `quest_on`).
func context_now() -> int:
	var status := bool(_wants.get(_status, false))
	# Astra bug hunt 2026-12-07 C17: progress badges do not silence notebook finds.
	var chase := _koguty_mode == 1 or _koguty_mode == 2 or bool(_wants.get(_banner, false)) \
			or (status and _status_chase)
	return Messages.context_of(status or _quest_now, chase, hush)


## A status or card can change between frames. Synchronise without advancing reading time.
func _sync_messages() -> void:
	messages.tick(0.0, context_now(), _kmh)
	messages.set_busy(false, text_busy())


## Both immediate and released lines arrive here once, with the director's original identity.
func _render_message(item: Dictionary) -> void:
	match item.slot:
		"toast": _toast_now(item)
		"note": _show_note_now(item)
		"ticker": _show_ticker_line(item)
		"info": _show_info_now(item)
		"coach": _show_coach(item)


func _end_message(item: Dictionary) -> void:
	match item.slot:
		"toast":
			if item.get("resume_reading", false):
				item.reading_left = _toast_left
			_toast_left = 0.0
			_toast_item = Messages.NOTHING_READY
			_show(_toast_box, false)
		"note":
			_note_left = 0.0
			_note_item = Messages.NOTHING_READY
			_show(_note, false)
		"ticker":
			_ticker_left = 0.0
			_ticker_item = Messages.NOTHING_READY
			_ticker_on_shown = Callable()
			_show(_ticker, false)
		"info":
			_info_left = 0.0
			_info_item = Messages.NOTHING_READY
			_show(_info_card, false)
		"coach": _end_coach()


## The message director's context as `_messages_tick` saw it last frame.
var _ctx_seen := Messages.FREE


func _messages_tick(dt: float, covered := false) -> void:
	if covered:
		return
	_quest_poll -= dt
	if _quest_poll <= 0.0:
		_quest_poll = 1.0 / QUEST_POLL
		_quest_now = quest_on.is_valid() and bool(quest_on.call())
	messages.tick(dt, context_now(), _kmh)
	if _kmh > Messages.STOP_KMH:
		messages.driven += dt
	if chatter != null:
		chatter.context = messages.context
		chatter.new_player = messages.new_player_quiet()
	# The context last frame, kept here: `_sync_messages` moves messages.context too (a toast or a card in
	# the same frame), so a change read from it alone was often missed and the host talked on.
	var was := _ctx_seen
	_ctx_seen = messages.context
	if messages.context > was and not messages.admits("ticker", _ticker_priority):
		ticker_out()  # the host was mid-line when the quest began, or the quest's race or chase
	if messages.queued() > 0:
		messages.set_busy(false, text_busy())
		messages.next_ready()
	if _hint_left > 0.0 and bool(_wants.get(_status, false)):
		_hint_left -= dt
		if _hint_left <= 0.0 and _toast_item.get("id") == "status_hint":
			_hints_read[_hint_key] = true
			messages.complete(_toast_item)
	if _challenge.visible:
		_cta_t += dt
		# Beside the right edge it grows inwards, or the pop would leave the screen.
		_challenge.pivot_offset = _challenge.size * Vector2(1.0 if _challenge.position.x > _safe.get_center().x else 0.5, 0.5)
		var pop := clampf(1.0 - _cta_t / 0.35, 0.0, 1.0)
		_challenge.scale = Vector2.ONE * (1.0 + 0.18 * pop * pop + 0.03 * (0.5 + 0.5 * sin(_cta_t * 5.0)))


## The hint's words without its numbers ("Seba: 40 m za tobą" and "Seba: 35 m za tobą" are one hint).
func _hint_shape(hint: String) -> String:
	return _digits.sub(hint, "#", true)


## HUD messages PR 2 (F 2026-12-13, Astra critique S2 "navigation loses to speech"): the
## navigation's own boxes, the turn cue by the car and the street name at the turn's entrance,
## grown by a small gap. Nothing written may stand on them, stopped or moving. The entrance box is
## taken without the bubbles' rects (`reserve`), so a bubble from last frame can't hide the name
## and keep its spot. Empty with no cue showing.
func nav_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	var cue: Rect2 = turn_cue_layout().get("box", Rect2())
	if cue.has_area():
		out.append(cue.grow(NAV_GAP * pt))
	var entrance: Rect2 = turn_entrance_layout(true).get("box", Rect2())
	if entrance.has_area():
		out.append(entrance.grow(NAV_GAP * pt))
	return out


## HUD messages PR 2: what even a quest line never covers while the car moves: the navigation
## and the car's own box. (The road ahead is kept clear of every line but a quest line with
## nowhere else to stand: bubbles.gd.)
func hard_clear_rects() -> Array[Rect2]:
	var out := nav_rects()
	if _kmh >= KEEP_CLEAR_KMH:
		out.append(car_zone())
	return out


## The road ahead of the car on screen, as overlapping boxes from the car's spot along its heading (the
## minimap's car arrow, squashed as the view is), reaching further the faster it goes; the speech
## bubbles keep off them when they can (bubbles.gd). Empty below KEEP_CLEAR_KMH.
func keep_clear_rects() -> Array[Rect2]:
	var out := nav_rects()
	if _kmh < KEEP_CLEAR_KMH:
		return out
	out.append(car_zone())  # HUD messages PR 2: the car itself, not only the road ahead of it
	var dir := Vector2(_car_dir.x, _car_dir.y * VIEW_SQUASH)
	if dir.length() < 0.01:
		return out
	dir = dir.normalized()
	var reach := minf(_screen.x, _screen.y) * clampf(0.25 + _kmh / 240.0, 0.25, 0.45)
	var half := Vector2.ONE * KEEP_CLEAR_HALF * pt
	# HUD messages PR 2: enough boxes that they overlap, so no line slips into a gap on the road
	# (on a tablet three boxes left 60 pt gaps between them).
	var n := maxi(3, ceili(reach / (half.x * 1.6)))
	for k in n:
		var p := car_zone().get_center() + dir * reach * float(k + 1) / float(n)
		out.append(Rect2(p - half, half * 2.0))
	return out


## The challenge chip made a call to action: a filled plate, the chequered flag on its left, the
## words moved right of it.
func _build_cta() -> void:
	_cta_plate = _box(CARD_BG, ACCENT, 2.0)  # the kit: a card with the gold edge of an action
	for st in ["normal", "hover", "disabled"]:
		_challenge.add_theme_stylebox_override(st, _cta_plate)
	var words := _challenge.get_child(0) as Control
	words.offset_left = CTA_FLAG * pt
	var top := words.get_child(0) as Label
	var low := words.get_child(1) as Label
	top.set_meta("base_pt", T_TITLE)
	top.add_theme_font_size_override("font_size", _px(T_TITLE * Access.text_scale))
	top.add_theme_color_override("font_outline_color", OUTLINE)
	top.add_theme_constant_override("outline_size", _px(2.0))
	low.set_meta("base_pt", T_SUB)
	low.add_theme_font_size_override("font_size", _px(T_SUB * Access.text_scale))
	low.add_theme_color_override("font_color", INK)
	_challenge.draw.connect(_draw_cta_flag)


## New words and colour on the call to action; its size follows the words.
func _set_cta(title: String, sub: String, accent: Color) -> void:
	var words := _challenge.get_child(0)
	var top := words.get_child(0) as Label
	var low := words.get_child(1) as Label
	if top.text == title and low.text == sub and _cta_accent == accent:
		return
	_cta_accent = accent
	top.text = title
	top.add_theme_color_override("font_color", INK)
	low.text = sub
	low.visible = sub != ""
	# The kit (docs/design/ui-kit.md): the plate stays the card with the gold edge of an action;
	# the rival's own colour shows only round the flag.
	var font := ThemeDB.fallback_font
	var w := maxf(font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, _px(T_TITLE * Access.text_scale)).x,
			font.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, _px(T_SUB * Access.text_scale)).x)
	_challenge.custom_minimum_size = Vector2(maxf(w + (CTA_FLAG + 18.0) * pt, CTA_MIN_W * pt), CTA_H * pt * maxf(1.0, Access.text_scale * 0.9))
	_challenge.size = _challenge.custom_minimum_size
	_challenge.queue_redraw()
	_mark()


## The chequered flag on the call to action's left, on a short pole (drawn, no font glyph).
func _draw_cta_flag() -> void:
	var cell := 4.0 * pt
	var h := _challenge.size.y
	var x0 := 12.0 * pt
	var y0 := h * 0.5 - cell * 2.5
	_challenge.draw_rect(Rect2(x0 - 2.0 * pt, y0, 2.0 * pt, cell * 6.0), INK)
	for row in 3:
		for col in 4:
			var c := INK if (row + col) % 2 == 0 else UiKit.CARD_SOLID
			_challenge.draw_rect(Rect2(x0 + col * cell, y0 + row * cell, cell, cell), c)
	_challenge.draw_rect(Rect2(x0, y0, cell * 4.0, cell * 3.0), _cta_accent, false, maxf(1.0, pt * 0.6))
