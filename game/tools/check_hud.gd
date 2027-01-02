extends SceneTree
## Loop 2e: the HUD at phone size. Builds the HUD (hud.gd with the speech bubbles and the
## settings panel) in a viewport the size of each screen below, as the game would on that
## phone (screen_points.gd: its points and safe area), and walks it through the states that
## matter: the first screen in each control scheme and in the helicopter, a call coming in, the
## call card, a payment, a rescue with the radio host and an easter egg, a kebab offer and a
## delivery with the customer talking where the radio ticker sits, a race, a rival to
## challenge, a landmark card, the tow toast, the same with the performance overlay on, every
## tab of the settings panel and the bench card; loop 3g-1: a police chase (the pill, the koguty,
## a megaphone bubble), the lizak, and the pull-over card (the pedals away); loop MW-6: the
## notebook's egg, tape and Kadr pages (a found card, one not found, the next page) and Fotka's
## photo-mode controls (fotka.gd, its own layer with the HUD hidden); F's asks (2026-10-30): the
## full-screen map (the ✕, its cards, a tap on the minimap, a pan and a pinch). In each state:
##   - every control the player can press is at least 44 pt each way and inside the safe area;
##   - every text is at least 11 pt, and the body texts (cards, ticker, toasts, hints) 13 pt;
##   - every HUD rect (the fixed controls, the panels, the pedals, the speech bubbles) is inside
##     the safe area and no two of them overlap; no panel was left without room (the passing
##     ones, the ticker, notes, bubbles and the overlay, may wait for room: listed); the passing
##     panels keep off the car's spot in the middle of the screen;
##   - the settings panel and the bench card fit without being shrunk;
##   - at larger text (x1.25) the same holds, a panel that must show stepping its own text down
##     to find room (hud.gd `_fit_text`), never below the normal size (each step listed).
## Prints a line per screen and state, then `check_hud: OK` (exit 0) or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_hud.gd [-- --verbose]

const Lines := preload("res://scripts/quest_lines.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const Access := preload("res://scripts/access.gd")
const DriveControls := preload("res://scripts/drive_controls.gd")
const First10 := preload("res://scripts/first10.gd")
const Hud := preload("res://scripts/hud.gd")
const NARROW_LINE := 259.0  # pt: the message line between the slider's pedals on a 667 pt phone
const Messages := preload("res://scripts/messages.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Lang := preload("res://scripts/lang.gd")
const TrendJob := preload("res://scripts/trend_job.gd")
const Bubbles := preload("res://scripts/bubbles.gd")
const Chatter := preload("res://scripts/chatter.gd")
## Loop 3g-1: the pull-over card (police.gd lays it out with the HUD's panels).
const PoliceBalloon := preload("res://scripts/police/police_balloon.gd")
## Loop MW-1: the notebook (the settings card's fifth tab), with some places found.
const Notebook := preload("res://scripts/notebook.gd")
const Wallet := preload("res://scripts/wallet.gd")
## Loop MW-6: the notebook's extra sections (eggs, then cards, Kadr spots) and Fotka's controls.
const EggBook := preload("res://scripts/egg_book.gd")
const Tape := preload("res://scripts/tape.gd")
const Fotka := preload("res://scripts/fotka.gd")
const Napkin := preload("res://scripts/napkin.gd")
const MainLine := preload("res://scripts/main_line.gd")
const Hints := preload("res://scripts/hints.gd")
const MapTrack := preload("res://scripts/map_track.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const RouteTrack := preload("res://scripts/route_track.gd")
const TargetRoute := preload("res://scripts/target_route.gd")
## The garage loop: Warsztat u Mirka's paint card (garage.gd, garage_card.gd).
const Garage := preload("res://scripts/garage.gd")
const PauseReasons := preload("res://scripts/pause_reasons.gd")
const Ladder := preload("res://scripts/ladder.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
## Loop 2d-1: Łuber's card words.
const PhoneRules := preload("res://scripts/phone_rules.gd")
## PT-102: the shisha lounge's own screen (its mix card and its bottom row).
const Lounge := preload("res://scripts/lounge.gd")
## PT-104: the drift event's own screen.
const DriftPad := preload("res://scripts/drift_pad.gd")
const DriftPicker := preload("res://scripts/drift_picker.gd")
const DriftUi := preload("res://scripts/drift_ui.gd")
const DriftStars := preload("res://scripts/drift_stars.gd")
const Shisha := preload("res://scripts/shisha.gd")
const RideRules := preload("res://scripts/ride_rules.gd")
const Jobs := preload("res://scripts/jobs.gd")
## Width x height in pixels (landscape): the user's 6.9" Pro Max, the 6.1" class, a computer
## window (taken as a phone 390 pt tall), the SE (375 pt tall, no insets), the 13" iPad (the
## store's iPad screenshots) and a 4:3 window (taken as 667 pt wide).
const SMALL_COACH_SCREEN := Vector2i(1386, 780)  # 693 x 390 pt without insets
const SCREENS := [Vector2i(2868, 1320), Vector2i(2532, 1170), Vector2i(1280, 720), Vector2i(1334, 750),
		Vector2i(2752, 2064), Vector2i(1600, 1200), Vector2i(1170, 540),
		Vector2i(1266, 585), SMALL_COACH_SCREEN]
const MIN_TOUCH := 44.0
const MIN_LABEL := 11.0
const MIN_BODY := 13.0

var problems: Array[String] = []
## The choice card's owner in the "choice card" state: remembers the index its card's ✕ pressed.
var _closer := Closer.new()


class Closer extends RefCounted:
	var got := -1

	func card_pressed(index: int) -> void:
		got = index
var verbose := false
var _speakers := {}
## Passing panels (the radio ticker, the note and landmark cards) and the performance overlay
## that waited for room: allowed, they show once there is some.
var _waits: Array[String] = []
## Large text: the panels that stepped their text down to find room (hud.gd `fitted`).
var _fitted: Array[String] = []


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


## The big speed's 5 must not read as an S (57 km/h read as S7): its top left corner is square, the S's is cut.
func _check_speed_five() -> void:
	var ts := TextServerManager.get_primary_interface()
	var font := FontFile.new()  # on its own: the kit's font lists its fallback as well
	font.data = (load(UiKit.TITLE_FONT) as FontFile).data
	font.get_string_size("5S", HORIZONTAL_ALIGNMENT_LEFT, -1, 64)
	var rid: RID = font.get_rids()[0]
	var square := []
	for letter: String in ["5", "S"]:
		var glyph := ts.font_get_glyph_index(rid, 64, letter.unicode_at(0), 0)
		var points: PackedVector3Array = ts.font_get_glyph_contours(rid, 64, glyph)["points"]
		var box := Rect2(points[0].x, points[0].y, 0.0, 0.0)
		for p in points:
			box = box.expand(Vector2(p.x, p.y))
		var tops := [box.position, Vector2(box.position.x, box.end.y)]
		square.append(Array(points).any(func(p: Vector3) -> bool:
			return tops.any(func(c: Vector2) -> bool: return c.distance_to(Vector2(p.x, p.y)) < 0.5)))
	if square != [true, false]:
		problems.append("the title font's 5 has the S's corners: the speed reads as a letter")


## Design system v2 phase 1: the UI font loads from the game's own folder (a phone build leaves
## addons/autopilot out), each weight is its own face, Polish and Ukrainian letters have their own
## glyphs, and measure_text agrees with the font a Label draws with.
func _check_kit_font() -> void:
	var seen := {}
	for w: int in [400, 500, 600]:
		var f := UiKit.font_for(w)
		if not (f is FontFile) or not (f as FontFile).resource_path.begins_with(UiKit.FONT_DIR):
			problems.append("UiKit.font_for(%d) is not the game's UI font (%s)" % [w, f.resource_path if f != null else "null"])
			continue
		seen[f.resource_path] = true
		for ch in "ąĘłŻśїЄґ":
			if not (f as FontFile).has_char(ch.unicode_at(0)):
				problems.append("UiKit.font_for(%d) has no %s" % [w, ch])
	if seen.size() != 3:
		problems.append("UiKit.font_for gave %d faces for 3 weights" % seen.size())
	var words := "ZAŁÓŻ · Їжак"
	var a := UiKit.measure_text(words, UiKit.T_META, 3.0)
	var b := UiKit.font_for().get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.px(UiKit.T_META, 3.0))
	if not a.is_equal_approx(b) or a.x <= 0.0:
		problems.append("UiKit.measure_text %s differs from the drawn size %s" % [a, b])


## Playtest 20 Dec point 5 ("unclear where the rival is"): a quest racer's minimap mark is at least
## QUEST_DOT pt, stays inside the rim with room for its arrow, and once out of reach it is pinned
## with the arrow pointing on towards the racer.
## F 21 Dec: the full map shows a quest's racers too: on screen at their point, at least as big as the
## minimap's mark; off screen pinned inside the view's edge, never lost.
func _check_full_quest_mark() -> void:
	var pt := 2.0
	var inner := Rect2(Vector2(36, 36), Vector2(1200, 600))
	if Hud.QUEST_DOT_FULL < Hud.QUEST_DOT:
		problems.append("full-map racer mark %.1f pt is smaller than the minimap's %.1f" % [Hud.QUEST_DOT_FULL, Hud.QUEST_DOT])
	var on: Dictionary = Hud.full_quest_mark(Vector2(400, 300), inner, pt)
	if on["edge"] or (on["at"] as Vector2) != Vector2(400, 300):
		problems.append("an on-screen racer moved on the full map")
	for far: Vector2 in [Vector2(-500, 300), Vector2(4000, -900), Vector2(600, 5000)]:
		var off: Dictionary = Hud.full_quest_mark(far, inner, pt)
		if not off["edge"] or not inner.grow(0.01).has_point(off["at"]):
			problems.append("an off-screen racer at %s is not pinned inside the full map's edge" % far)


func _check_quest_mark() -> void:
	var pt := 3.0
	var radius := 60.0 * pt
	if Hud.QUEST_DOT < 4.0:
		problems.append("quest racer dot %.1f pt is back to a small dot (< 4 pt)" % Hud.QUEST_DOT)
	var near: Dictionary = Hud.quest_mark(Vector2(20.0, -10.0) * pt, radius, pt)
	if near["pinned"] or not (near["at"] as Vector2).is_equal_approx(Vector2(20.0, -10.0) * pt):
		problems.append("a racer within reach is not drawn where it is: %s" % near)
	var far_at := Vector2(-400.0, 300.0) * pt
	var far: Dictionary = Hud.quest_mark(far_at, radius, pt)
	var at: Vector2 = far["at"]
	if not far["pinned"]:
		problems.append("a racer out of reach is not pinned to the rim")
	if (far["dir"] as Vector2).dot(far_at.normalized()) < 0.999:
		problems.append("the rim arrow does not point at the racer: %s" % far["dir"])
	var outer := at.length() + float(far["radius"]) + 6.7 * pt
	if outer > radius + 0.01:
		problems.append("the pinned mark and its arrow stick out of the minimap (%.1f > %.1f)" % [outer, radius])


## Perf thread (2026-11-20): an Android phone's points come from its density (dpi / 160), not
## Godot's capped screen scale (the Samsung A56's 1.8 made the HUD 40 % smaller than an iPhone's).
func _check_android_points() -> void:
	var sp: GDScript = load("res://scripts/screen_points.gd")
	for c: Array in [[450, 1.8, 2.8125], [420, 1.8, 2.625], [0, 1.8, 1.8], [800, 1.8, 4.0]]:
		var got: float = sp.android_pt(int(c[0]), float(c[1]))
		if not is_equal_approx(got, float(c[2])):
			problems.append("android_pt(%d dpi, scale %.1f) = %.3f, wanted %.3f" % [c[0], c[1], got, c[2]])


## Screens v3 (audit #1620): a screen standing alone (pause, settings) keeps the HUD hidden while
## the HUD goes on processing (a card ends, a toast comes), and its close brings back what the
## HUD wants then: Resume, the settings route (pause, then settings) and Back leave nothing hidden
## and nothing stale.
func _check_stand_alone() -> void:
	var hud: CanvasLayer = Hud.new()
	root.add_child(hud)
	await process_frame
	var model := {"chapter": ["R", "C"], "now": {"title": "t", "sub": "s"}, "zl": 1, "stars": 0, "lines": [0, 9], "quests_new": 0,
			"next": {"title": ["a", "a"], "sub": ["b", "b"], "face": ""}}
	var gear := hud.get("_gear") as Control
	var card := hud.get("_card") as Control
	var toasts := hud.get("_toast_box") as Control
	var shown_before := func() -> Array:
		var out: Array = []
		for c in hud.get_children():
			if c is CanvasItem and (c as CanvasItem).visible:
				out.append(c)
		return out
	for route in ["resume", "settings", "back"]:
		hud.show_card("Kurs", "x", PackedStringArray(["OK"]), Color.WHITE)
		for i in 3:
			await process_frame
		var before: Array = shown_before.call()
		hud.open_pause(model)
		await process_frame
		# The HUD goes on: the card ends and a toast comes while the pause stands alone.
		hud.hide_card()
		hud.toast("w pauzie", "in the pause")
		for i in 4:
			await process_frame
		for c in hud.get_children():
			if c != hud.pause_menu and c is CanvasItem and (c as CanvasItem).visible:
				problems.append("stand_alone %s: %s shows over the pause" % [route, c.name])
		match route:
			"resume":
				hud.pause_menu.close()
			"settings":
				hud.pause_menu.close()
				hud.open_settings({})
				for i in 3:
					await process_frame
				for c in hud.get_children():
					if c != hud.settings_panel and c is CanvasItem and (c as CanvasItem).visible:
						problems.append("stand_alone settings: %s shows over the settings" % c.name)
				hud.settings_panel.close()
			"back":
				hud.pause_menu.close()  # Android back / Escape: main resumes through the same close
		for i in 4:
			await process_frame
		if hud.alone_now():
			problems.append("stand_alone %s: still alone after the close" % route)
		if card.visible:
			problems.append("stand_alone %s: the card that ended in the pause came back" % route)
		if not gear.visible:
			problems.append("stand_alone %s: the gear stayed hidden" % route)
		for c in before:
			if c != card and c != toasts and not (c as CanvasItem).visible:
				problems.append("stand_alone %s: %s stayed hidden" % [route, c.name])
	# Daily review 2026-12-17 gameplay #2: a screen opened over another alone one (Settings over the
	# pause, still open beneath) must give the HUD suppression back to the one beneath when it closes.
	hud.open_pause(model)
	await process_frame
	hud.open_settings({})
	for i in 4:
		await process_frame
	hud.settings_panel.close()
	for i in 4:
		await process_frame
	if not (hud.alone_now() and hud.get("_alone") == hud.pause_menu):
		problems.append("stand_alone nested: the pause beneath lost its place when Settings closed")
	for c in hud.get_children():
		if c != hud.pause_menu and c is CanvasItem and (c as CanvasItem).visible:
			problems.append("stand_alone nested: %s shows over the pause after Settings closed" % c.name)
	hud.pause_menu.close()
	for i in 4:
		await process_frame
	if hud.alone_now():
		problems.append("stand_alone nested: still alone after the last screen closed")
	hud.free()


## F 18 Dec ("AKE"): the order's TAKE kept its countdown ring but shrank to its minimum as the
## seconds ticked (a same-size relabel queued no re-sort of the button row) and as the car moved
## and stopped, cutting the word. Through a countdown and a stop-start, the primary button stays at
## least as wide as NOT NOW and holds its word and its ring.
func _check_order_take(hud: CanvasLayer, pt: float, tag: String) -> void:
	hud.clear_all()
	hud.set_speed(0)
	hud.show_card("ZAMÓWIENIE · KEBAB · 873 m", "", PackedStringArray(["BIORĘ|TAKE", "NIE TERAZ|NOT NOW"]), Color("#ff8a3d"), true)
	hud.set_card_ticket({"headline": ["Ania · Tytusa Chałubińskiego 3A", "Ania · Tytusa Chałubińskiego 3A"], "sum": "+53",
			"chips": [["870 m", "870 m"], ["~2 min", "~2 min"]], "body": false})
	var bs := hud.get("_card_buttons") as Control
	for step in [[9, 0], [8, 30], [7, 30], [6, 0], [5, 0]]:
		hud.set_speed(step[1])
		hud.set_card_button(0, "BIORĘ · %d" % step[0], "TAKE · %d" % step[0])
		await process_frame
		await process_frame
		var take := bs.get_node_or_null("button0") as Button
		var other := bs.get_node_or_null("button1") as Button
		if take == null or other == null or not take.visible:
			continue
		var where := "%s order TAKE · %d at %d km/h" % [tag, step[0], step[1]]
		var word := take.get_child(0).get_child(0) as Label
		var ring := take.get_node_or_null("countdown") as Control
		var need := word.get_combined_minimum_size().x + (ring.size.x if ring != null else 0.0) + 16.0 * pt
		if take.size.x + 0.5 < other.size.x:
			problems.append("%s: TAKE %.0f pt is narrower than NOT NOW %.0f pt" % [where, take.size.x / pt, other.size.x / pt])
		if take.size.x + 0.5 < need:
			problems.append("%s: TAKE %.0f pt cannot hold its word and ring (%.0f pt)" % [where, take.size.x / pt, need / pt])
	hud.set_speed(0)
	hud.clear_all()
	# A picture on the left takes the title row with it (`set_card_art`); the next card is as tall as before.
	var tall := []
	for k in 2:
		hud.show_side_card("TYTUŁ", "Zdanie.", PackedStringArray(["TAK|YES", "NIE|NO"]), Color("#ff8a3d"), "TITLE", "A line.", true, "Kemal")
		await process_frame
		await process_frame
		tall.append((hud.get("_card") as Control).get_combined_minimum_size().y)
		var art := Control.new()
		art.custom_minimum_size = Vector2(80, 80) * pt
		hud.set_card_art(art, true)
		await process_frame
	if absf(tall[1] - tall[0]) > 0.5:
		problems.append("%s: after a card with a picture the next card is %.1f pt taller" % [tag, (tall[1] - tall[0]) / pt])
	hud.clear_all()


## PT-90: every shown paint tile's name fits whole (no "…") and its price or lock words show every line.
## PT-98 (Autopilot 14 Dec, 1266x585): Bartek's EV tow call (the longest offer words, both languages)
## standing still, at the normal and the large text: the card stays in the safe area with every button
## whole on screen; a card that must be shorter than its words scrolls them (`hud._clamp_card_height`).
func _check_long_card(hud: CanvasLayer, safe: Rect2, pt: float, tag: String) -> void:
	var pl := "„Siema! Słuchaj, mam sprawę… Moje TESŁO stanęło na Marszałkowskiej. Zero procent. Aplikacja mówiła, że dojadę, ale chyba liczyła latem. Podepniesz go helikopterem na linę i zaniesiesz pod ładowarkę przy Pałacu Kultury? Stawiam kawę. Dwie. Ładowanie i tak potrwa.”"
	var en := "\"Hey! Listen, I need a favour… My TESŁO died on Marszałkowska. Zero percent. The app said I'd make it, but I think it was counting in summer. Can you hook it on a rope under the helicopter and fly it to the charger by the Palace of Culture? Coffee's on me. Two. Charging takes ages anyway.\""
	for k in [1.0, Access.LARGE_TEXT]:
		Access.text_scale = k
		hud.apply_text_scale()
		hud.clear_all()
		hud.set_speed(0)
		# Twice his words: taller than any phone's room at the large text, as the hunt's card was with its
		# chapter's extras, so the scroll rule must engage (asserted below on the 390 pt phones).
		hud.show_card("📞 BARTEK", pl + "\n" + pl, PackedStringArray(["LECĘ!|ON MY WAY", "NIE TERAZ|NOT NOW"]), Color("#7fd4a0"), false, "Bartek", en + "\n" + en)
		hud.set_card_face("Bartek", Color("#7fd4a0"))
		await process_frame
		await process_frame
		var where := "%s long call offer (x%.2f)" % [tag, k]
		var card := hud.get("_card") as Control
		var r := card.get_global_rect()
		if not card.visible or not safe.grow(0.5).encloses(r):
			problems.append("%s: the card %s is not inside the safe area %s" % [where, _pts(r, pt), _pts(safe, pt)])
		var bs := hud.get("_card_buttons") as Control
		for b: Button in bs.get_children():
			if b.visible and not safe.grow(0.5).encloses(b.get_global_rect()):
				problems.append("%s: button '%s' %s is off the screen" % [where, b.text, _pts(b.get_global_rect(), pt)])
		if k > 1.0 and safe.size.y <= 400.0 * pt and not hud.card_clamped():
			problems.append("%s: a card taller than the screen did not scroll its words" % where)
		if hud.card_clamped():
			var sc := hud.get("_card_scroll") as ScrollContainer
			var vb := sc.get_v_scroll_bar()
			if vb.max_value - vb.page <= 0.5:
				problems.append("%s: the card's words were cut, yet nothing scrolls" % where)
	Access.text_scale = 1.0
	hud.apply_text_scale()
	hud.clear_all()


func _check_radar_plate(hud: CanvasLayer, tag: String) -> void:
	hud.set_speed(51)
	var box: Rect2 = hud._speed.get_rect()
	var normal: Color = hud._speed_plate.border_color
	if not hud.street_flash() or hud._speed_plate.border_color == normal:
		problems.append(tag + ": photo does not change the speed plate border")
	if hud._speed.get_rect() != box:
		problems.append(tag + ": photo changes the speed plate layout")
	hud._frame(0.7)
	if hud._speed_plate.border_color != normal:
		problems.append(tag + ": photo border did not restore")


## The brake's word, also while the car backs up, stays inside the pedal's rim in both languages.
func _check_brake_words(hud: CanvasLayer, pt: float, tag: String) -> void:
	var label: Label = hud._brake_label
	var old_lang := Lang.code
	for code: String in ["pl", "en"]:
		Lang.code = code
		for key: String in ["lesson_backing", "lesson_brake_title"]:
			var word: String = (hud as Hud).HintWords.words_of(key)
			var w := label.get_theme_font("font").get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1,
					label.get_theme_font_size("font_size")).x
			if w > hud._brake_plate_rect().size.x - 6.0 * pt:
				problems.append("%s: the brake's word %s is wider than its pedal" % [tag, word])
	Lang.code = old_lang


## The first delivery's payout, phone unlock and last line use the real 330 pt receipt.
func _check_first_receipt(hud: CanvasLayer, safe: Rect2, tag: String) -> void:
	var old_lang := Lang.code
	var vehicle_was_shown: bool = hud.vehicle_shown
	var short := hud.get_viewport().get_visible_rect().size == Vector2(1266, 585)
	for layout in (3 if short else 2):
		var scale := 1.0 if layout == 0 else Access.LARGE_TEXT
		var usable := safe
		if layout == 2:
			usable.size.y = 270.0 * hud.pt
		hud._safe = usable
		Access.text_scale = scale
		hud.apply_text_scale()
		for language: String in [Lang.PL, Lang.EN]:
			Lang.set_code(language)
			hud.clear_all()
			hud.set_speed(0)
			hud.set_vehicle_shown(false)
			var wallet := Wallet.new()
			wallet.persistent = false
			wallet.intro[Jobs.StoryArc.OPENING_RULES] = 1
			var jobs := Jobs.new()
			jobs.wallet = wallet
			jobs.hud = hud
			jobs.courier = Jobs.CourierRace.new()
			jobs.cards_low = true
			jobs.first_guided = true
			jobs._heat = 0.9
			jobs._order = {"first": true, "stand": 0, "name": "Saska Kępa", "customer": "Ania", "road": 1800.0}
			jobs._kebab_result()
			for i in 3:
				await process_frame
			var where := "%s first receipt %s (x%.2f, %d pt safe height)" % [tag, language, scale, roundi(usable.size.y / hud.pt)]
			var card: Control = hud._card
			var button := hud._card_buttons.get_node("button0") as Button
			var words: Array = Jobs.FirstSteps.words("first_delivered_ok")
			if not card.is_visible_in_tree() or not usable.grow(1.0).encloses(card.get_global_rect()) \
					or absf(card.size.x - 330.0 * hud.pt) > 1.0 or not hud._card_big_row.is_visible_in_tree() \
					or not button.is_visible_in_tree() or hud.card_button_text(0).to_upper() != Lang.pick(words[0], words[1]) \
					or not card.get_global_rect().grow(1.0).encloses(button.get_global_rect()):
				problems.append("%s: the receipt and its action must be fully on screen" % where)
			var scroll: ScrollContainer = hud._card_scroll
			var bar := scroll.get_v_scroll_bar()
			if layout == 2 and (not hud.card_clamped() or bar.max_value - bar.page <= 0.5):
				problems.append("%s: the body must scroll in the reduced safe area" % where)
			scroll.scroll_vertical = ceili(bar.max_value - bar.page)
			await process_frame
			if layout == 2:
				hud._mark()
				await process_frame
				await process_frame
			var body: Label = hud._card_body
			var lines := body.text.split("\n")
			var unlock: Array = Jobs.FirstSteps.words("first_unlock")
			var city: Array = Jobs.FirstSteps.words("fm_city")
			var clip := scroll.get_global_rect()
			var line_spacing := body.get_theme_constant("line_spacing")
			var drawn_bottom := body.global_position.y + body.get_line_count() * body.get_line_height() \
					+ (body.get_line_count() - 1) * line_spacing
			var tail_height := body.get_line_height() * 2.0 + line_spacing
			if lines.size() < 2 or lines[-2] != Lang.pick(unlock[0], unlock[1]) or lines[-1] != Lang.pick(city[0], city[1]) \
					or not body.is_visible_in_tree() or body.get_visible_line_count() != body.get_line_count() \
					or clip.end.y > button.get_global_rect().position.y + 1.0 \
					or drawn_bottom > clip.end.y + 1.0 or drawn_bottom - tail_height < clip.position.y - 1.0:
				problems.append("%s: final lines need %s px above the action (body %s, scroll box %s, offset %s/%s, lines %d/%d)" % [
						where, tail_height, body.get_global_rect(), clip, scroll.scroll_vertical, bar.max_value - bar.page,
						body.get_visible_line_count(), body.get_line_count()])
			# Code review 18 Dec: Kebabulo's call after the dimmed receipt must not bring the dimming back.
			hud.hide_card()
			hud.show_call("Kebabulo", "Kebab", Color.WHITE)
			for i in 2:
				await process_frame
			if hud._card_scrim.visible:
				problems.append("%s: a call after the dimmed receipt must not dim the city" % where)
			jobs.courier.free()
			jobs.free()
			wallet.free()
	Lang.set_code(old_lang)
	hud._safe = safe
	Access.text_scale = 1.0
	hud.apply_text_scale()
	hud.clear_all()
	hud.set_vehicle_shown(vehicle_was_shown)


## F 2026-12-26: the first receipt leads to the map with three missions. Its line is read without a scroll and its
## button is whole, also with large text on the shortest phone.
func _check_receipt_offer(hud: CanvasLayer, safe: Rect2, tag: String) -> void:
	var old_lang := Lang.code
	var vehicle_was_shown: bool = hud.vehicle_shown
	var words := Dialogue.new()
	words._ready()
	for scale: float in [1.0, Access.LARGE_TEXT]:
		Access.text_scale = scale
		hud.apply_text_scale()
		for language: String in [Lang.PL, Lang.EN]:
			Lang.set_code(language)
			hud.clear_all()
			hud.set_speed(0)
			hud.set_vehicle_shown(false)
			var said := func(id: String) -> Array: return words.line("tajny_klient", id, true)
			var wallet := Wallet.new()
			wallet.persistent = false
			wallet.intro[Jobs.StoryArc.OPENING_RULES] = 1
			var jobs := Jobs.new()
			jobs.wallet = wallet
			jobs.hud = hud
			jobs.courier = Jobs.CourierRace.new()
			jobs.cards_low = true
			jobs.first_guided = true
			jobs.opening_offer = func(_closing: Object) -> Dictionary:
				return {"quote": said.call("receipt_saved"), "line": said.call("receipt_map"), "life": 20.0,
						"buttons": PackedStringArray(["%s|%s" % [said.call("btn_choose")[0], said.call("btn_choose")[1]]])}
			jobs._heat = 0.9
			jobs._order = {"first": true, "stand": 0, "name": "Saska Kępa", "customer": "Ania", "road": 1800.0}
			jobs._kebab_result()
			for i in 3:
				await process_frame
			var where := "%s receipt with Kebabulo's job %s (x%.2f)" % [tag, language, scale]
			var card := (hud._card as Control).get_global_rect().grow(1.0)
			var last := Rect2()
			for i in 1:
				var b := hud._card_buttons.get_node("button%d" % i) as Button
				var word: Array = said.call("btn_choose")
				if not b.is_visible_in_tree() or not card.encloses(b.get_global_rect()) or hud.card_button_text(i).to_upper() != Lang.pick(word[0], word[1]) \
						or b.get_global_rect().intersects(last):
					problems.append("%s: button %d must be whole and read %s" % [where, i, word])
				last = b.get_global_rect()
			var body: Label = hud._card_body
			var ask: Array = said.call("receipt_map")
			var line := Lang.pick(ask[0], ask[1])
			var from := body.text.find(line)
			var clip: Rect2 = hud._card_scroll.get_global_rect().grow(1.0)
			var end := body.get_character_bounds(from + line.length() - 1) if from >= 0 else Rect2()
			end.position += body.global_position
			if not safe.grow(1.0).encloses(card.grow(-1.0)) or from < 0 or not clip.encloses(end):
				problems.append("%s: the job must be read without a scroll (card %s, words end %s, box %s)" % [where, card, end, clip])
			jobs.courier.free()
			jobs.free()
			wallet.free()
	words.free()
	Lang.set_code(old_lang)
	Access.text_scale = 1.0
	hud.apply_text_scale()
	hud.clear_all()
	hud.set_vehicle_shown(vehicle_was_shown)


## PT-102 (Autopilot 14 Dec, 1266x585): in the shisha lounge every step's taps (the jars, the
## answers, the action, SMOKE / TERRACE / LEAVE) are whole on screen and none lies over another, in
## both languages, and the talk line covers none of them.
func _check_lounge(hud: CanvasLayer, safe: Rect2, pt: float, tag: String) -> void:
	var lounge: Node = Lounge.new()
	lounge.hud = hud
	hud.get_viewport().add_child(lounge)  # the screen's own viewport, as the HUD
	lounge.set("_data", Shisha.load_data())
	lounge.set("_jars", (lounge.get("_data") as Dictionary).get("jars", []))
	lounge.call("_build_ui")
	var lang_was := Lang.code
	for code in [Lang.PL, Lang.EN]:
		Lang.set_code(code)
		for st in [Lounge.Step.CHOOSE, Lounge.Step.JARS, Lounge.Step.COAL, Lounge.Step.DRAW, Lounge.Step.RESULT]:
			lounge.call("_set_step", st)
			lounge.call("_layout")
			await process_frame
			await process_frame
			var where := "%s lounge step %s (%s)" % [tag, Lounge.Step.keys()[st], code]
			var rs: Dictionary = lounge.call("ui_rects")
			var talk := (lounge.get("_talk") as Control)
			var names := rs.keys()
			for a in names.size():
				var ra: Rect2 = rs[names[a]]
				if not Rect2(Vector2.ZERO, hud.get_viewport().get_visible_rect().size).grow(0.5).encloses(ra):
					problems.append("%s: %s %s is off the screen" % [where, names[a], _pts(ra, pt)])
				if talk.is_visible_in_tree() and talk.get_global_rect().intersection(ra).get_area() > pt * pt:
					problems.append("%s: the talk line covers %s" % [where, names[a]])
				for b in range(a + 1, names.size()):
					if ra.intersection(rs[names[b]]).get_area() > pt * pt:
						problems.append("%s: %s %s overlaps %s %s" % [where, names[a], _pts(ra, pt), names[b], _pts(rs[names[b]], pt)])
	Lang.set_code(lang_was)
	lounge.queue_free()
	await process_frame


## PT-93/PT-94 (Autopilot 14 Dec, 1266x585): every one-line word on a button or label in `n` that
## shows fits its box (a pill's "Straight", an app's name), so nothing is cut or spills.
func _check_text_fit(n: Node, where: String) -> void:
	for c in n.find_children("*", "Control", true, false):
		var ctl := c as Control
		if not ctl.is_visible_in_tree() or ctl.size.x <= 1.0:
			continue
		var text := ""
		var room := ctl.size.x
		if ctl is Button and (ctl as Button).text != "":
			text = (ctl as Button).text
			var sb := ctl.get_theme_stylebox("normal")
			if sb != null:
				room -= sb.get_margin(SIDE_LEFT) + sb.get_margin(SIDE_RIGHT)
		elif ctl is Label and (ctl as Label).autowrap_mode == TextServer.AUTOWRAP_OFF and not (ctl as Label).text.contains("\n"):
			text = (ctl as Label).text
			if (ctl as Label).uppercase:
				text = text.to_upper()
		if text == "":
			continue
		var f := ctl.get_theme_font("font")
		var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, ctl.get_theme_font_size("font_size")).x
		if w > room + 1.0:
			problems.append("%s: '%s' is %.0f px in a %.0f px box (%s)" % [where, text, w, room, ctl.name])


## PT-104 (Autopilot 14 Dec, 1266x585): the stadium's points and what waits with them stay off the top strip
## (the stage, TIME, PONÓW, ✕) in qualifying and off the YOU · HRABIA bar in the final; so do the bar and the strip.
func _check_drift_numbers(hud: CanvasLayer, pt: float, tag: String) -> void:
	var layer := CanvasLayer.new()
	hud.get_viewport().add_child(layer)
	var ui: Control = DriftPad.new()
	layer.add_child(ui)
	ui.build(pt)
	for final in [false, true]:
		ui.stage = "FINAŁ 2/2" if final else "KWALIFIKACJE 2/2"
		ui.scored = true
		ui.points = 23456
		ui.best = 23456
		ui.clock = 31.4
		ui.waiting = 9876
		ui.mult = 5.0
		ui.near_him = final
		ui.retry_on = not final
		ui.bar_on = final
		ui.goal = "" if final else DriftUi.w("live_yanks") + " 5 / 5"
		ui.fuse = 0.5
		ui.bar_you = 12000
		ui.bar_him = 11000
		ui.say("Lena", "\"It's holding! Now steer the other way and the tail swings across, right through the middle.\"")
		await process_frame
		var tip: Rect2 = ui._tip.get_global_rect()
		if tip.size.y > ui.size.y * 0.45 or tip.end.x > ui.size.x * 0.42:
			problems.append("%s drift: Lena's box %s is over the road in its first frame" % [tag, _pts(tip, pt)])
		await process_frame
		var keep: Dictionary = ui.layout_rects()
		keep["tip"] = ui._tip.get_global_rect()
		var where := "%s drift %s" % [tag, "final" if final else "qualifying"]
		var numbers: Array[Rect2] = ui.number_rects()
		if numbers.is_empty():
			problems.append("%s: no points on the screen" % where)
		for k: String in keep:
			for pr: Rect2 in numbers:
				if pr.intersection(keep[k]).get_area() > pt * pt:
					problems.append("%s: the points %s cover %s %s" % [where, _pts(pr, pt), k, _pts(keep[k], pt)])
			if not k.begins_with("bar") and k != "tip":
				for b: String in ["bar", "bar_line"]:
					if keep.has(b) and (keep[b] as Rect2).intersection(keep[k]).get_area() > pt * pt:
						problems.append("%s: the %s covers %s" % [where, b, k])
	await _check_drift_picker(ui, pt, tag)
	# In with a foot on the gas: the lift is not heard in there, so the way in lets go.
	hud.gas = true
	hud.away = true
	if hud.gas:
		problems.append("%s: the gas is still down in a venue (the car drives off alone afterwards)" % tag)
	hud.away = false
	layer.queue_free()
	await process_frame


## TORY: the whole chooser on the screen, every word inside its card, room left for each track's shape.
func _check_drift_picker(ui: Control, pt: float, tag: String) -> void:
	var picker: Control = DriftPicker.new()
	ui.add_child(picker)
	picker.build(pt)
	var save := {DriftStars.ALL_KEY: 1}
	for id: String in picker._tiles:
		save[DriftStars.run_key(id)] = 23456
		save[DriftStars.stars_key(id)] = 7
	for id: String in picker._tiles:
		picker.open(save, id, "rematch")
		await process_frame
		await process_frame
		var where := "%s drift chooser on %s" % [tag, id]
		var panel: Rect2 = picker._panel.get_global_rect()
		if not Rect2(Vector2.ZERO, ui.get_viewport_rect().size).encloses(panel):
			problems.append("%s: the card %s runs off the screen" % [where, _pts(panel, pt)])
		for l: Label in picker.find_children("*", "Label", true, false):
			var w := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
			if w > l.size.x + 1.0 or not panel.grow(1.0).encloses(l.get_global_rect()):
				problems.append("%s: '%s' (%.0f px) doesn't fit its %s" % [where, l.text, w, _pts(l.get_global_rect(), pt)])
		var tile: Control = picker._tiles[id]
		if tile._name.position.y < pt * 40.0:
			problems.append("%s: %.0f pt left for the track's shape" % [where, tile._name.position.y / pt])
	picker.free()


## G16: while driving fast ambient bubbles are dropped and ambient toasts come one per 20 s.
func _check_quiet_driving() -> void:
	var hud: CanvasLayer = Hud.new()
	root.add_child(hud)
	var b: Control = Bubbles.new()
	b.pt = hud.pt
	var kmh: Array[float] = [60.0]
	b.kmh = func() -> float: return kmh[0]
	b.project = func(p: Vector3) -> Vector2: return Vector2(p.x, p.y)
	root.add_child(b)
	b.say_ambient(Vector3.ZERO, "", "x", "y")
	if b.count() != 0:
		problems.append("G16: an ambient bubble showed at 60 km/h")
	b.say(Vector3.ZERO, "", "x", "y")
	if b.count() != 1:
		problems.append("G16: a quest bubble was dropped at 60 km/h")
	b.clear()
	kmh[0] = 10.0
	b.chatter.clock += b.chatter.gap()  # Phase 0.2: past the budget's gap after the quest line
	b.say_ambient(Vector3.ZERO, "", "x", "y")
	if b.count() != 1:
		problems.append("G16: an ambient bubble was dropped at 10 km/h")
	hud.set_speed(40)
	hud.ambient_toast("a", "a")
	if hud._toast.text == "a":
		problems.append("build 20 v3: a flavour toast showed in the new player's first driving seconds")
	hud.messages.driven = hud.messages.NEW_PLAYER_S  # past the new-player quiet (messages.gd)
	hud.ambient_toast("a", "a")
	hud._toast_left = 0.0
	hud.ambient_toast("b", "b")
	if hud._toast.text != "a":
		problems.append("G16: a second ambient toast within 20 s showed while driving")
	# F's screenshot (10 Dec): the radio caption, the race prompt and the police panel at once. While
	# the prompt or a person's panel is up the host waits and a radio caption is dropped; a station the
	# player picked still shows; fast, the host waits.
	hud.messages.driven = hud.messages.NEW_PLAYER_S
	hud.speech = b
	hud.set_speed(0)
	if hud.host_wait():
		problems.append("text: the host waits with nothing up at a standstill")
	hud.set_speed(90)
	if not hud.host_wait():
		problems.append("text: the host does not wait at 90 km/h")
	hud.set_speed(0)
	hud.show_challenge("RACE · JANUSZ", Color.GOLD)
	if not hud.host_wait() or not hud.text_busy():
		problems.append("text: the host does not wait while the race prompt is up")
	hud.ticker("87,3 KEBAB FM:  Test.", Color.WHITE, "")
	if hud._wants.get(hud._ticker, false):
		problems.append("text: a radio caption showed over the race prompt")
	hud.radio_touched()
	hud.track_caption("87,3 KEBAB FM", Color.WHITE, "")
	if not hud._wants.get(hud._ticker, false):
		problems.append("text: the station the player picked did not show over the prompt")
	hud.hide_challenge()
	b.say(Vector3.ZERO, "Policja", "Stój!", "Stop!", 3.5, Color.WHITE, 2.6, Chatter.POLICE)
	if b.panel_busy() and not hud.text_busy():
		problems.append("text: a person's panel is up but text_busy is false")
	hud.queue_free()
	b.queue_free()


## 2026-12-03 (lost-work sweep): 34 portraits made on 2026-11-27 waited a week outside the game, and
## every Łuber passenger, side-job customer and Tapczan regular showed only an initial. Each of these
## named people must reach a portrait file: a new passenger without art, or a key change that loses
## one (the title words Dr and Lord, the barman), fails here.
func _check_people_have_faces() -> void:
	var names: Array = []
	var taxi: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/taxi_stories.json"))
	for s: Dictionary in (taxi as Dictionary)["stories"]:
		names.append(String(s.get("name", "")))
	names.append_array((load("res://scripts/jobs.gd") as GDScript).get_script_constant_map()["CUSTOMERS"])
	names.append_array(["Pan Hubert, sommelier piwny", "Pani Gienia, „pierwszy raz”", "Barman Kuba"])
	for who: String in names:
		if Portraits.face(who) == null:
			problems.append("faces: '%s' has no portrait (key %s)" % [who, Portraits.key(who)])
	var barman := Portraits.face("Kuba the barman")
	if barman == null or not barman.resource_path.ends_with("barman_kuba.png"):
		problems.append("faces: 'Kuba the barman' must show the barman, not the padel coach")
	if Portraits.face("Dr Bernard") == null or Portraits.face("Lord Hector") == null:
		problems.append("faces: the title words Dr and Lord must take the next word")


## Astra critique #20 (2026-12-04; GDD §7 "✕ asks once"): one tap on the status line's ✕ dropped the
## run at once. Now the first tap only arms it (and says so); the second within ABORT_CONFIRM_S
## drops; an armed ✕ left alone, or a status line that closed, goes back to plain.
func _check_abort_asks_once() -> void:
	var hud: CanvasLayer = Hud.new()
	root.add_child(hud)
	var drops: Array[int] = [0]
	hud.abort_pressed.connect(func() -> void: drops[0] += 1)
	var chip := hud._status.find_child("abort", true, false) as Button
	if chip == null:
		problems.append("#20: the status line has no ✕ named abort")
	else:
		chip.pressed.emit()
		if drops[0] != 0:
			problems.append("#20: one tap on the status ✕ dropped the run")
		if not hud.abort_armed() or not hud._status_ask.visible or hud._status_ask_words.text == "":
			problems.append("#20: the first tap on the ✕ did not arm it and say so beside it (armed %s)" % hud.abort_armed())
		chip.pressed.emit()
		if drops[0] != 1:
			problems.append("#20: the second tap on the ✕ did not drop the run (%d drops)" % drops[0])
		chip.pressed.emit()
		hud._frame(hud.ABORT_CONFIRM_S + 0.1)
		chip.pressed.emit()
		if drops[0] != 1 or not hud.abort_armed():
			problems.append("#20: a tap after the ✕ waited out its %.0f s dropped the run (%d drops)" % [hud.ABORT_CONFIRM_S, drops[0]])
		hud.hide_status()
		chip.pressed.emit()
		if drops[0] != 1:
			problems.append("#20: a ✕ armed for one run dropped the next (%d drops)" % drops[0])
	hud.queue_free()


## F 2026-11-11: a quest or police line from a person carries their face (the portrait, else the
## initial), a column on the bubble's left; ambient chatter and a non-person ("Nawigacja") don't.
func _check_faces() -> void:
	var b: Control = Bubbles.new()
	b.pt = 2.0
	b.project = func(p: Vector3) -> Vector2: return Vector2(p.x, p.y)
	root.add_child(b)
	var cases := [["Darek", Chatter.QUEST, true, true], ["Claire", Chatter.QUEST, true, true], ["Stas", Chatter.QUEST, true, true],
			["Strażnik Henio", Chatter.POLICE, true, true], ["Nawigacja", Chatter.QUEST, false, false],
			["Kolka", Chatter.AMBIENT, false, false], ["", Chatter.QUEST, false, false]]
	for c in cases:
		b.clear()
		b.chatter.clock += b.chatter.gap() * 2.0
		if not b.say(Vector3(100, 300, 0), c[0], "Siema.", "Hi.", 4.0, Color.WHITE, 2.6, c[1]):
			problems.append("faces: %s's line did not show" % c[0])
			continue
		if c[2]:
			# F 2026-11-16: a person's line is the fixed panel's, not a floating bubble.
			if not b._bubbles.is_empty() or b._cur.is_empty():
				problems.append("faces: %s's line is not in the panel" % c[0])
				continue
			if (b._cur.get("tex") != null) != c[3]:
				problems.append("faces: %s's portrait %s" % [c[0], "missing" if c[3] else "unexpected"])
			continue
		if not b._cur.is_empty() or b._bubbles.is_empty() or bool(b._bubbles[0].get("face", false)):
			problems.append("faces: %s (%d) should be a name-only caption" % [c[0], c[1]])
	# One voice at a time: a second person queues behind the first; a thing or ambient line is dropped.
	b.clear()
	b.chatter.clock += b.chatter.gap() * 2.0
	b.say(Vector3(100, 300, 0), "Mati", "Pierwsza.", "Pierwsza.")
	b.say(Vector3(110, 300, 0), "Mati", "Druga.", "Druga.")
	b.say(Vector3(120, 300, 0), "Ivan", "Trzecia.", "Trzecia.")
	if b.panel_line() != "Pierwsza." or b.messages.queued("panel") != 2:
		problems.append("panel: lines must show one at a time and queue (now '%s', %d waiting)" % [b.panel_line(), b.messages.queued("panel")])
	if b.say(Vector3(1, 1, 0), "Palma", "Hej.", "Hej."):
		problems.append("panel: a thing's caption showed while a person talked")
	if Portraits.has_face("Palma") or Portraits.has_face("Barierka · Marszałkowska"):
		problems.append("faces: an object gets a face")
	b.clear()
	for who in ["Ty", "Winda", "Ktoś z tłumu", ""]:
		if Portraits.has_face(who):
			problems.append("faces: '%s' gets a face" % who)
	b.queue_free()


## 2026-11-08 (Autopilot, padel at DESKA): a new offer opened over a result card and the OK tap
## accepted it. While a card is up (a result or win card included), and for TrendJob.CARD_REST s
## after one closes, no offer opens; it is queued and shows afterwards.
func _check_offers_wait() -> void:
	var hud: CanvasLayer = Hud.new()
	root.add_child(hud)
	if hud.cards_up():
		problems.append("offers: cards_up() is true with no card showing")
	if TrendJob.hold_offers(100.0, 0.0, hud.cards_up()):
		problems.append("offers: held with no card up")
	hud.show_card("PADEL · 2:0 · +60 zł", "Wygrane!", PackedStringArray(["OK"]), Color("#40c0c0"))
	if not hud.cards_up():
		problems.append("offers: cards_up() is false with a result card showing")
	if not TrendJob.hold_offers(100.0, 0.0, hud.cards_up()):
		problems.append("offers: an offer may open over a result card")
	hud.hide_card()
	if hud.cards_up():
		problems.append("offers: cards_up() stays true after the card closed")
	if not TrendJob.hold_offers(101.0, 100.0 + TrendJob.CARD_REST, hud.cards_up()):
		problems.append("offers: an offer may open the moment a card closed")
	if TrendJob.hold_offers(103.0, 100.0 + TrendJob.CARD_REST, hud.cards_up()):
		problems.append("offers: still held after the rest")
	# F 2026-11-08: a friend's call (Kebabulo) never rings mid-mission, nor right after one, nor
	# over a rescue call already ringing; it rings once the rest is over.
	if not TrendJob.hold_calls(true, 500.0, 0.0, false):
		problems.append("calls: a friend's call may ring during a mission")
	if not TrendJob.hold_calls(false, 505.0, 500.0 + TrendJob.CALL_REST, false):
		problems.append("calls: a friend's call may ring the moment a mission ended")
	if not TrendJob.hold_calls(false, 900.0, 0.0, true):
		problems.append("calls: a friend's call may ring over a rescue call")
	if TrendJob.hold_calls(false, 500.0 + TrendJob.CALL_REST + 1.0, 500.0 + TrendJob.CALL_REST, false):
		problems.append("calls: still held after the rest")
	var tj: Node = TrendJob.new()
	tj.mission_on = true
	tj.mission_on = false
	if not TrendJob.hold_calls(tj.mission_on, 1.0, tj._call_rest, false):
		problems.append("calls: a mission's end does not start the call rest")
	tj.free()
	hud.queue_free()


## PT-73: a stale toast can leave the screen or the waiting queue after the player changes language.
func _check_toast_language() -> void:
	var hud := Hud.new()
	root.add_child(hud)
	var old := Lang.code
	for lang: String in [Lang.PL, Lang.EN]:
		Lang.set_code(lang)
		hud.toast("Jedź na spot", "Drive to the meet")
		hud.toast("Stary cel", "Old objective")
		hud.toast("Nowy cel", "New objective")
		Lang.set_code(Lang.EN if lang == Lang.PL else Lang.PL)
		hud.dismiss_toast(Lang.pick("Jedź na spot", "Drive to the meet"))
		hud.dismiss_toast(Lang.pick("Stary cel", "Old objective"))
		if hud._toast_left != 0.0 or hud.messages.queued("toast") != 1:
			problems.append("PT-73: a stale active or queued toast survived a switch from %s" % lang)
		hud._messages_tick(0.0)
		if hud._toast.text != Lang.pick("Nowy cel", "New objective"):
			problems.append("PT-73: the surviving toast did not show in the new language")
		hud.clear_all()
	Lang.set_code(old)
	hud.queue_free()


## A locked HELI stays greyed and explains itself. The phone and flight can open separately.
func _check_locked_heli() -> void:
	var hud := Hud.new()
	root.add_child(hud)
	var pressed := [0]
	var refused := [0]
	hud.vehicle_pressed.connect(func(): pressed[0] += 1)
	hud.heli_refused.connect(func() -> void: refused[0] += 1)
	hud.set_vehicle_shown(false)
	if not hud._vehicle_button.visible or hud.vehicle_shown or hud._vehicle_button.modulate.a >= 1.0:
		problems.append("a locked HELI must stay visible and greyed (F 2026-12-12)")
	if hud._phone_button.visible:
		problems.append("the phone stays hidden while HELI is locked")
	hud._vehicle_button.pressed.emit()
	if pressed[0] != 0:
		problems.append("a tap on a locked HELI took off")
	if not hud.toast_is(str(Hud.LOCKED_HELI[0])) or "Śmigłowiec Kebabula" not in str(hud._toast_item.get("text_pl", "")) \
			or "Kebabulo’s helicopter" not in str(hud._toast_item.get("text_en", "")):
		problems.append("a tap on a locked HELI must name Kebabulo's helicopter in both languages")
	var left := hud._toast_left
	hud._vehicle_button.pressed.emit()
	if hud._toast_left != left or hud.messages.queued("toast") != 0 or refused[0] != 2:
		problems.append("a second locked HELI tap must only count for statistics")
	hud.clear_all()
	if not hud.refuse_locked() or [hud._toast_item.get("text_pl"), hud._toast_item.get("text_en")] != Hud.LOCKED_HELI:
		problems.append("refuse_locked() must refuse a locked HELI with the one locked toast")
	# 13 Dec: the H key and the pad go through main.gd `_toggle_vehicle`; it must ask the chip's lock
	var main_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	var at := main_src.find("func _toggle_vehicle(")
	var body := main_src.substr(at, main_src.find("\nfunc ", at + 1) - at) if at >= 0 else ""
	if body.find("hud.refuse_locked()") < 0:
		problems.append("main.gd _toggle_vehicle must ask hud.refuse_locked() (the H key/pad bypassed a locked HELI)")
	hud.clear_all()
	hud.show_card("Oferta", "Treść", PackedStringArray(["OK"]), Color.WHITE)
	hud._vehicle_button.pressed.emit()
	if hud.toast_is(str(Hud.LOCKED_HELI[0])) or not hud.card_showing() or hud.messages.queued("toast") != 0:
		problems.append("a locked HELI tapped over an open card must not queue a toast behind it")
	hud.hide_card()
	hud.set_vehicle_shown(true)
	if hud.refuse_locked():
		problems.append("refuse_locked() refused an unlocked HELI")
	hud._vehicle_button.pressed.emit()
	if pressed[0] != 1 or not hud.vehicle_shown or hud._vehicle_button.modulate.a < 1.0 or not hud._phone_button.visible:
		problems.append("an unlocked HELI must be a normal chip that takes off, with the phone shown")
	hud.clear_all()
	hud.queue_free()


## Even a complete tap in one frame queues a road bottle, and the boat keeps its own tap.
func _check_quick_nitro() -> void:
	var hud := Hud.new()
	root.add_child(hud)
	hud.set_scheme(Hud.CLASSIC)
	hud.set_nitro(true, 1.0)
	var at := hud._nitro_centre()
	var take := Callable(hud, "take_nitro_press")
	for capture: bool in [false, true]:
		hud.capture_nitro_taps = capture
		hud._input(_touch(0, at, true))
		hud._input(_touch(0, at, false))
		var latched := bool(take.call()) if take.is_valid() else false
		var twice := bool(take.call()) if take.is_valid() else false
		if latched == capture or twice or hud.consume_nitro_taps() != int(capture):
			problems.append("PC04 a tap between frames must register once with its vehicle (boat %s)" % capture)
	hud.capture_nitro_taps = false
	var game: Node = load("res://scripts/main.gd").new()
	game.hud = hud
	for held: bool in [false, true]:
		var car: Node = game.Car.new()
		game.car = car
		car.nitro_owned = true
		var burns := [0]
		car.nitro_started.connect(func() -> void: burns[0] += 1)
		hud._input(_touch(0, at, true))
		if not held:
			hud._input(_touch(0, at, false))
		for i in 2:
			game._read_input(1.0 / 60.0)
			car._nitro_tick(1.0 / 60.0)
		if burns[0] != 1 or car.nitro_queued > 0.0:
			problems.append("PC04 two input frames must fire exactly one bottle (held %s)" % held)
		hud.release_all()
		car.free()
	game.free()
	hud.free()


## 13 Dec (onboarding quick fixes): only a steer or gas takes the ghost finger away and counts as the
## guide's "finger met"; a key that does not drive (a menu, a toast, Skip) leaves it on screen.
func _check_finger_drive_only() -> void:
	var hud := Hud.new()
	root.add_child(hud)
	hud.ghost_finger(true)
	var ev := InputEventKey.new()
	ev.pressed = true
	ev.physical_keycode = KEY_ESCAPE
	hud._input(ev)
	if not hud.finger_shown() or hud.input_ms != 0:
		problems.append("a key that does not drive took the ghost finger away (only a steer or gas may)")
	ev.physical_keycode = KEY_A
	hud._input(ev)
	if hud.finger_shown() or hud.input_ms <= 0:
		problems.append("a steer (A) did not take the ghost finger away or count as the first input")
	hud.clear_all()
	hud.queue_free()


## Onboarding phase 2 (13 Dec): a teaching cue sits on the real control, carries SKIP TIPS, keeps a
## plain hint's turn, and SKIP TIPS retires every cue and the finger; the tap on it drives nothing.
func _check_coach() -> void:
	# 14 Dec review: a cue must show above the mute speed (the stand's lift cue fires at 41 km/h).
	var fast := Hud.new()
	root.add_child(fast)
	fast.set_scheme(DriveControls.CLASSIC)
	fast.set_speed(60)
	if not fast.coach("lift", "Let go of GAS by the stand", fast.gas_target()) or fast.coach_up() != "lift":
		problems.append("coach: a cue must show at 60 km/h (the stand's lift cue fires above the mute speed)")
	fast.queue_free()
	var hud := Hud.new()
	root.add_child(hud)
	hud.set_scheme(DriveControls.CLASSIC)
	if not hud.coach("lift", "Let go of GAS by the stand", hud.gas_target()) or hud.coach_up() != "lift":
		problems.append("coach: a cue did not show")
	if hud.gas_target() != "gas" or not hud.spotlight_target_rect("gas").has_area():
		problems.append("coach: Classic's cue about the throttle must point at the real GAS pedal")
	var sk: Rect2 = hud.skip_tips_rect()
	if not sk.has_area() or sk.intersects(hud.spotlight_label_rect()) or sk.size.y < 44.0 * hud.pt - 0.5:
		problems.append("coach: SKIP TIPS must sit beside the cue's words, at least 44 pt tall: %s" % sk)
	if not hud.panel_rects().any(func(r: Rect2) -> bool: return r.encloses(sk)):
		problems.append("coach: SKIP TIPS takes no room from the bubbles")
	hud.coach_off("brake_stand")
	if hud.coach_up() != "lift":
		problems.append("coach: taking another cue down took this one")
	hud.coach_off("lift")
	if hud.coach_up() != "" or hud.spotlight_target() != "":
		problems.append("coach: coach_off left it up")
	# A plain hint taking an up cue's place (one "spotlight" in messages.gd's director) clears the cue,
	# and SKIP TIPS answers only while a cue is up.
	hud.coach("lift", "Let go of GAS by the stand", hud.gas_target())
	var old_skip: Rect2 = hud.skip_tips_rect()
	hud.spotlight("minimap", "Tap the map", 7.0)
	var stale := InputEventScreenTouch.new()
	stale.pressed = true
	stale.position = old_skip.get_center()
	hud._input(stale)
	if hud.coach_up() != "" or hud.skip_tips_rect().has_area() or hud.tips_off:
		problems.append("coach: a hint over a cue must end the cue, and SKIP TIPS must not answer without one")
	if hud.coach("lift", "Let go", "car") or hud.spotlight_target() != "minimap" or hud.skip_tips_rect().has_area():
		problems.append("coach: a cue took a plain hint's place, or a plain hint carries SKIP TIPS")
	hud.spotlight_off()
	hud.set_scheme(0)
	if hud.gas_target() != "car":
		problems.append("coach: Point has no GAS pedal: the cue goes over the car")
	hud.coach("lift", "Lift your finger by the stand", hud.gas_target())
	hud.ghost_finger(true)
	hud._relayout()
	hud._frame(0.15)
	var skipped := [0]
	hud.tips_skipped.connect(func(): skipped[0] += 1)
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	tap.position = hud.skip_tips_rect().get_center()
	hud._input(tap)
	if skipped[0] != 1 or not hud.tips_off or hud.coach_up() != "" or hud.finger_shown() or hud.input_ms != 0:
		problems.append("coach: SKIP TIPS must retire the cue and the finger, once, and drive nothing")
	if hud.coach("lift", "Let go", "car"):
		problems.append("coach: a cue showed after SKIP TIPS")
	hud.clear_all()
	hud.queue_free()


## The next step's quiet line stands under the radio, inside the safe area, and gives way to the job's strip.
func _check_next_line() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1334, 750)
	vp.disable_3d = true
	root.add_child(vp)
	var hud := Hud.new()
	vp.add_child(hud)
	await process_frame
	hud.set_next_line(["DALEJ · Kebab · Aleje Jerozolimskie róg Marszałkowskiej · 417 m", "NEXT · Kebab · Aleje Jerozolimskie corner Marszałkowska · 417 m"])
	hud._relayout()
	var box: Rect2 = hud._next_plate.get_global_rect()
	if not hud._next_plate.visible or not hud.safe_rect().encloses(box) or box.intersects(hud.car_zone()):
		problems.append("next line: %s must show under the radio, clear of the car" % _pts(box, hud.pt))
	hud.show_status("TEST", "", "", "", 0.0, Color.WHITE)
	hud._relayout()
	if hud._status.visible and hud._next_plate.visible:
		problems.append("next line: it must give way to the job's strip")
	hud.set_next_line([])
	hud._relayout()
	if hud._next_plate.visible:
		problems.append("next line: no step, no line")
	vp.free()


func _check_drive_lesson_input() -> void:
	var hud := Hud.new()
	root.add_child(hud)
	hud.set_scheme(DriveControls.CLASSIC)
	var taps: Array[int] = []
	hud.lesson_tapped.connect(func(step: int) -> void: taps.append(step))
	if not hud.lesson_coach(0, "gas", "GAS", "Hold to drive."):
		problems.append("drive lesson: GAS was not placed")
		hud.free()
		return
	hud._frame(600.0)
	if hud.lesson_step() != 0 or not hud._lesson_fx.is_visible_in_tree():
		problems.append("drive lesson: the ticket or spotlight timed out")
	var ticket: Rect2 = hud._coach_ticket.get_global_rect()
	if not hud.safe_rect().encloses(ticket) or not hud.panel_rects().has(ticket) \
			or hud.keep_clear_rects().any(func(r: Rect2) -> bool: return r.intersects(ticket)):
		problems.append("drive lesson: the ticket must reserve clear space inside the safe area")
	if hud.coach("lift", "Let go", "car"):
		problems.append("drive lesson: another coach replaced it")
	hud.spotlight("minimap", "Tap the map")
	if hud.lesson_step() != 0:
		problems.append("drive lesson: an ordinary hint replaced it")
	var touch := InputEventScreenTouch.new()
	# The control's circular reach extends beyond the plate and spotlight hole.
	touch.position = hud._gas_centre() + Vector2.RIGHT * (hud.GAS_REACH - 2.0) * hud.pt
	touch.pressed = true
	hud._input(touch)
	if not hud.gas or not taps.is_empty():
		problems.append("drive lesson: GAS hit outside the plate did not drive through")
	hud.lesson_coach(First10.LessonSteps.LessonStep.BRAKE, "brake", "BRAKE", "Press to slow down.")
	var steer := InputEventScreenTouch.new()
	steer.index = 1
	steer.position = hud._strip_hint_centre()
	steer.pressed = true
	hud._input(steer)
	var drag := InputEventScreenDrag.new()
	drag.index = steer.index
	drag.position = steer.position + Vector2.RIGHT * 28.0 * hud.pt
	hud._input(drag)
	if not hud.gas or hud.stick.x <= DriveControls.STEER_DEAD or hud.lesson_step() != First10.LessonSteps.LessonStep.BRAKE or not taps.is_empty():
		problems.append("drive lesson: dragging the Classic strip while holding GAS must steer under BRAKE")
	steer.position = drag.position
	steer.pressed = false
	hud._input(steer)
	if not hud.gas or hud.stick_active() or not taps.is_empty():
		problems.append("drive lesson: lifting the steering thumb must leave GAS held and the step unchanged")
	var off_hint := hud._strip_hint_centre() - Vector2.DOWN * 80.0 * hud.pt
	for step in First10.LESSON_STEPS.size():
		hud.lesson_coach(step, First10.LESSON_TARGETS[step], ["GAS", "BRAKE", "STEER"][step], "Try the control.")
		_press(hud, 1, off_hint, true)
		_slide(hud, 1, off_hint + Vector2.RIGHT * 30.0 * hud.pt)
		if hud._on_strip_hint(off_hint) or not hud.gas or hud.stick.x <= DriveControls.STEER_DEAD:
			problems.append("drive lesson: steering must start off the resting strip during step %d" % step)
		_press(hud, 1, off_hint + Vector2.RIGHT * 30.0 * hud.pt, false)
		if not hud.gas or hud.stick_active() or hud.lesson_step() != step or not taps.is_empty():
			problems.append("drive lesson: an off-strip drag must leave GAS held and step %d unchanged" % step)
	for done: bool in [false, true]:
		hud.lesson_coach(First10.LessonSteps.LessonStep.STEER, "steer", "STEER", "Swipe left/right anywhere.", done)
		# F 2026-12-20 playtest: the steering cue was 94 × 44 pt and hard to find; it is STEER_CUE now.
		var cue: Rect2 = hud.spotlight_target_rect()
		if cue.size.x < Hud.STEER_CUE.x * hud.pt * 0.95 or cue.size.y < Hud.STEER_CUE.y * hud.pt * 0.95 or Hud.STEER_CUE.x < 180.0:
			problems.append("drive lesson: the steering cue is %s, smaller than STEER_CUE %s" % [_pts(cue, hud.pt), Hud.STEER_CUE])
		hud.set_lesson_sides(true, false)
		if int(hud.get("_lesson_sides")) != 1:
			problems.append("drive lesson: steering left did not light the left side of the cue")
		hud.set_lesson_sides(false, false)
		var swipe := cue.get_center()
		_press(hud, 1, swipe, true)
		_slide(hud, 1, swipe + Vector2.RIGHT * 30.0 * hud.pt)
		var went_right: bool = hud.stick.x > DriveControls.STEER_DEAD
		_slide(hud, 1, swipe + Vector2.LEFT * 30.0 * hud.pt)
		if not went_right or hud.stick.x >= -DriveControls.STEER_DEAD or hud._on_strip_hint(swipe) or not hud.gas:
			problems.append("drive lesson: dragging over the swipe glyph must steer both ways with GAS held")
		_press(hud, 1, swipe + Vector2.LEFT * 30.0 * hud.pt, false)
		if hud.stick_active() or not hud.gas or not taps.is_empty():
			problems.append("drive lesson: a swipe through STEER must release the stick without skipping")
	touch.pressed = false
	hud._input(touch)
	if hud.gas or not taps.is_empty():
		problems.append("drive lesson: releasing GAS advanced or left it held")
	if not hud.lesson_coach(First10.LessonSteps.LessonStep.BRAKE, "brake", "BRAKE", "Press to slow down.", true):
		problems.append("drive lesson: BRAKE was not placed")
	touch.position = hud.spotlight_target_rect("brake").get_center()
	touch.pressed = true
	hud._input(touch)
	if not hud.brake or not taps.is_empty():
		problems.append("drive lesson: real BRAKE did not pass through")
	touch.pressed = false
	hud._input(touch)
	touch.position = hud.safe_rect().get_center()
	touch.pressed = true
	hud._input(touch)
	if not taps.is_empty():
		problems.append("drive lesson: an outside press advanced before release")
	touch.pressed = false
	hud._input(touch)
	if hud.brake or taps != [First10.LessonSteps.LessonStep.BRAKE]:
		problems.append("drive lesson: an outside tap must advance exactly once")
	touch.position = hud.skip_tips_rect().get_center()
	touch.pressed = true
	hud._input(touch)
	touch.pressed = false
	hud._input(touch)
	if not hud.tips_off or hud.lesson_step() != -1 or hud._lesson_fx.visible or taps != [First10.LessonSteps.LessonStep.BRAKE]:
		problems.append("drive lesson: SKIP TIPS must close the overlay without advancing")
	hud.tips_off = false
	hud.set_arrows_layout(true)
	for left_handed: bool in [false, true]:
		hud.left_handed = left_handed
		var words := Hints.words_of("lesson_steer_arrows")
		if not hud.lesson_coach(First10.LessonSteps.LessonStep.STEER, "steer_arrows", "STEER", words):
			problems.append("drive lesson: the Arrow layout must fit the STEER ticket")
		var arrows := hud.spotlight_target_rect()
		for side: int in [-1, 1]:
			var at := hud._arrow_centre(side)
			_press(hud, 0, at, true)
			if not arrows.has_point(at) or hud.arrows() != -side or taps != [First10.LessonSteps.LessonStep.BRAKE]:
				problems.append("drive lesson: both lit arrows must steer through the overlay")
			_press(hud, 0, at, false)
	hud.left_handed = false
	hud.set_nav_car_screen(hud.safe_rect().get_center() + Vector2.RIGHT * hud.safe_rect().size.x * 0.2)
	for scheme: int in [DriveControls.POINT, DriveControls.FIXED]:
		hud.set_scheme(scheme)
		if not hud.lesson_coach(First10.LessonSteps.LessonStep.BRAKE, "car", "BRAKE", "Press to slow down."):
			problems.append("drive lesson: scheme %d did not get the car spotlight" % scheme)
			continue
		touch.position = hud.spotlight_target_rect().get_center()
		touch.pressed = true
		hud._input(touch)
		drag.index = touch.index
		drag.position = touch.position - Vector2.DOWN * 30.0 * hud.pt
		hud._input(drag)
		if not hud.stick_active() or hud.stick.length() <= DriveControls.DEAD or taps != [First10.LessonSteps.LessonStep.BRAKE]:
			problems.append("drive lesson: scheme %d cannot drive through the car spotlight" % scheme)
		touch.pressed = false
		hud._input(touch)
		var outside := Vector2(hud.safe_rect().size.x * 0.2, hud.safe_rect().get_center().y)
		_press(hud, 0, outside, true)
		_slide(hud, 0, outside - Vector2.DOWN * 30.0 * hud.pt)
		if hud._cue_car_zone().has_point(outside) or not hud.stick_active() or hud.stick.length() <= DriveControls.DEAD:
			problems.append("drive lesson: scheme %d must steer outside the car spotlight" % scheme)
		_press(hud, 0, outside - Vector2.DOWN * 30.0 * hud.pt, false)
		if hud.lesson_step() != First10.LessonSteps.LessonStep.BRAKE or taps != [First10.LessonSteps.LessonStep.BRAKE]:
			problems.append("drive lesson: scheme %d advanced on an outside drag" % scheme)
	hud.free()


class LessonLayoutHud extends Hud:
	var layouts := 0
	var swipes_drawn := 0
	var arrows_drawn := 0
	var obstacles: Array[Rect2] = []

	func _layout() -> void:
		layouts += 1
		super._layout()

	func keep_clear_rects() -> Array[Rect2]:
		var rects := super.keep_clear_rects()
		rects.append_array(obstacles)
		return rects

	func _draw_lesson_swipe(at: Vector2) -> void:
		swipes_drawn += 1
		super._draw_lesson_swipe(at)

	func _draw_lesson_arrows() -> void:
		arrows_drawn += 1
		super._draw_lesson_arrows()


func _check_compact_drive_lesson() -> void:
	var old_lang := Lang.code
	var old_scale := Access.text_scale
	Lang.set_code(Lang.PL)
	for screen: Vector2i in [Vector2i(1920, 1080), Vector2i(1334, 750)]:
		var vp := SubViewport.new()
		# Start at a known density, then resize to the Android or SE viewport.
		vp.size = Vector2i(2340, 1080) if screen.x == 1920 else screen
		vp.disable_3d = true
		root.add_child(vp)
		var hud := LessonLayoutHud.new()
		vp.add_child(hud)
		vp.size = screen
		hud.set_scheme(DriveControls.CLASSIC)
		hud.setup_minimap({"areas": [], "roads": [], "bounds": [-200, -200, 200, 200]})
		await process_frame
		hud.set_speed(24)
		hud._car_dir = Vector2.UP
		var centre := hud.safe_rect().get_center()
		hud.set_nav_car_screen(centre)
		var taps: Array[int] = []
		hud.lesson_tapped.connect(func(step: int) -> void: taps.append(step))
		for scale: float in [1.0, Access.LARGE_TEXT]:
			Access.text_scale = scale
			hud.apply_text_scale()
			for step in First10.LESSON_STEPS.size():
				var id: String = First10.LESSON_STEPS[step]
				var target: String = First10.LESSON_TARGETS[step]
				var title := Hints.words_of(id + "_title")
				var words := Hints.words_of(id + "_gas")
				var tag := "drive lesson %s pt at %.2f scale, %s" % [Vector2(screen) / hud.pt, scale, id]
				hud.lesson_coach(step, target, title, words)
				hud._relayout()
				var box: Rect2 = hud._coach_ticket.get_global_rect()
				if hud.lesson_step() != step or not hud.safe_rect().encloses(box) or not hud.panel_rects().has(box) \
						or not box.encloses(hud.skip_tips_rect()) or not box.encloses(hud._coach_words.get_global_rect()) \
						or hud.keep_clear_rects().any(func(r: Rect2) -> bool: return r.intersects(box)):
					problems.append(tag + ": ticket and contents must fit inside the safe area, clear of the road")
					continue
				if target == "steer":
					var swipe := hud.spotlight_target_rect()
					if not swipe.has_area() or not hud.safe_rect().encloses(swipe) or box.intersects(swipe) \
							or swipe.end.x > centre.x or hud._on_strip_hint(swipe.get_center()) \
							or not hud._lesson_fx.is_visible_in_tree():
						problems.append(tag + ": the swipe FX must have a clear spot in the left steering zone")
					var drawn := hud.swipes_drawn
					await process_frame
					# Both pictures fit, in reach and clear of the control, and a tap on one asks for it.
					var picks: Array = []
					var note := func(key: String, value: Variant) -> void: picks.append([key, value])
					hud.steer_picked.connect(note)
					for arrows: bool in [true, false]:
						var tile := hud.steer_tile_rect(arrows)
						if not tile.has_area() or not box.encloses(tile) or tile.size.y < Hud.TOUCH * hud.pt \
								or tile.intersects(hud.skip_tips_rect()) or tile.intersects(hud._coach_words.get_global_rect()):
							problems.append(tag + ": the %s picture must fit the ticket" % ("ARROWS" if arrows else "SLIDER"))
							continue
						var press := InputEventScreenTouch.new()
						press.position = tile.get_center()
						press.pressed = true
						hud._input(press)
						press.pressed = false
						hud._input(press)
					hud.steer_picked.disconnect(note)
					if picks != [["pads", 0]] or not taps.is_empty():
						problems.append(tag + ": the ARROWS picture must ask for arrows and never skip the step, got %s" % [picks])
					if hud.swipes_drawn == drawn:
						problems.append(tag + ": the lesson spotlight must draw the swipe glyph")
				var layouts := hud.layouts
				for frame in 60:
					hud.set_nav_car_screen(centre + Vector2.DOWN * (6.0 * hud.pt if frame % 2 == 0 else 0.0))
					hud._frame(1.0 / 60.0)
					hud.lesson_coach(step, target, title, words)
					hud._relayout()
				if hud.layouts - layouts > 1:
					problems.append(tag + ": %d relayouts in 60 frames with a small change in car position" % (hud.layouts - layouts))
				hud.lesson_coach(step, target, title, words, true)
				hud._relayout()
				var done_box: Rect2 = hud._coach_ticket.get_global_rect()
				if not hud._lesson_done or hud._coach_words.text != Hints.words_of("lesson_done_word") \
						or hud._coach_words.get_theme_color("font_color") != UiKit.GO \
						or not hud.safe_rect().encloses(done_box) or not done_box.encloses(hud._coach_words.get_global_rect()):
					problems.append(tag + ": the green success word must fit on the ticket")
				hud._quiet_tick(Hud.RADIO_SHOW + 1.0)  # the radio's and the wallet's own closing is one relayout, not the hold's
				hud._relayout()
				layouts = hud.layouts
				for frame in 60:
					hud._frame(1.0 / 60.0)
					hud.lesson_coach(step, target, title, words, true)
				if hud.layouts != layouts:
					problems.append(tag + ": a success hold must not relayout each frame")
				var tap := InputEventScreenTouch.new()
				tap.position = centre
				tap.pressed = true
				hud._input(tap)
				tap.pressed = false
				hud._input(tap)
				if taps != [step]:
					problems.append(tag + ": outside tap must advance the step")
				taps.clear()
			hud.set_arrows_layout(true)
			var arrows_drawn := hud.arrows_drawn
			var swipes_drawn := hud.swipes_drawn
			hud.lesson_coach(First10.LessonSteps.LessonStep.STEER, "steer_arrows", Hints.words_of("lesson_steer_title"), Hints.words_of("lesson_steer_arrows"))
			await process_frame
			if hud.arrows_drawn == arrows_drawn or hud.swipes_drawn != swipes_drawn or hud.lesson_success_visible(First10.LessonSteps.LessonStep.STEER):
				problems.append("drive lesson: Arrows must draw the steering cue on the buttons at %.2f text scale" % scale)
			# STEER before a turn: both ways, with the turn's own arrow up, on the slider and the arrows.
			hud.coach_off("drive_lesson")
			hud.messages.set_nav_turn_busy(true)
			for side: int in [-1, 1]:
				for arrows: bool in [true, false]:
					hud.set_arrows_layout(arrows)
					var turn_words := Hints.words_of("lesson_%s_%s" % ["left" if side < 0 else "right", "arrows" if arrows else "gas"])
					var up := hud.lesson_coach(First10.LessonSteps.LessonStep.STEER, "steer_arrows" if arrows else "steer",
							Hints.words_of("lesson_steer_title"), turn_words, false, side)
					hud._relayout()
					var turn_box: Rect2 = hud._coach_ticket.get_global_rect()
					if not up or not hud.safe_rect().encloses(turn_box) or not turn_box.encloses(hud._coach_words.get_global_rect()) \
							or turn_box.intersects(hud.spotlight_target_rect()) or turn_box.intersects(hud.car_zone()):
						problems.append("drive lesson: \"%s\" must fit before a turn at %.2f text scale, clear of the car and the control" % [turn_words, scale])
			hud.messages.set_nav_turn_busy(false)
			hud.coach_off("drive_lesson")
			hud.set_arrows_layout(false)
		# A viewport that has no room must give up its reading slot until the viewport changes.
		hud.messages.opening_active = true
		vp.size = Vector2i(360, 270)
		await process_frame
		var title := Hints.words_of("lesson_brake_title")
		var words := Hints.words_of("lesson_brake_gas")
		hud.lesson_coach(First10.LessonSteps.LessonStep.BRAKE, "brake", title, words)
		hud._relayout()
		var layouts := hud.layouts
		for frame in 60:
			hud._frame(1.0 / 60.0)
			hud.lesson_coach(First10.LessonSteps.LessonStep.BRAKE, "brake", title, words)
			hud._relayout()
		if hud.coach_up() != "" or hud.lesson_step() != -1 or not hud.ring_ok() or not hud.messages.attention_ok() or hud.layouts != layouts:
			problems.append("drive lesson: a failed fit must release its slot and stop laying out")
		vp.size = screen
		if not hud.lesson_coach(First10.LessonSteps.LessonStep.BRAKE, "brake", title, words):
			problems.append("drive lesson: resize must retry a failed fit")
		hud.obstacles = [hud.safe_rect(), hud.safe_rect().grow(-10.0 * hud.pt)]
		hud._layout()
		hud._relayout()
		var blocked_layouts := hud.layouts
		if hud.lesson_step() != -1 or not hud.ring_ok() or not hud.messages.attention_ok():
			problems.append("drive lesson: temporary obstacles must release the reading slot")
		for frame in 60:
			hud.obstacles.reverse()
			hud.lesson_coach(First10.LessonSteps.LessonStep.BRAKE, "brake", title, words)
		if hud.layouts != blocked_layouts:
			problems.append("drive lesson: reordering the same obstacles must not trigger layout")
		hud.obstacles.clear()
		if not hud.lesson_coach(First10.LessonSteps.LessonStep.BRAKE, "brake", title, words):
			problems.append("drive lesson: removing obstacles must restore the ticket without resizing")
		hud.lesson_coach(First10.LessonSteps.LessonStep.BRAKE, "brake", title.repeat(100), words)
		if hud.lesson_step() != -1 or not hud.lesson_coach(First10.LessonSteps.LessonStep.BRAKE, "brake", title, words):
			problems.append("drive lesson: changed content must retry a failed fit without resizing")
		vp.free()
	Access.text_scale = old_scale
	Lang.set_code(old_lang)


## Retry, player and dispatcher (112 line) rings leave the ordinary decline streak across answers and refusals.
func _check_call_origin() -> void:
	var hud := Hud.new()
	root.add_child(hud)
	hud.messages.declines = 2
	var buttons := PackedStringArray(["ODBIERZ|ANSWER", "ODRZUĆ|DECLINE"])
	for origin in [Messages.CallOrigin.RETRY, Messages.CallOrigin.PLAYER, Messages.CallOrigin.LINE]:
		for answer in [0, 1]:
			if "_call_origin" in hud:
				hud.callv("show_call", ["Kebabulo", "", Color.WHITE, "", "", buttons, origin])
			else:
				hud.show_call("Kebabulo", "", Color.WHITE, "", "", buttons)
			hud._press_card(answer)
			hud.hide_card()
			if hud.messages.declines != 2:
				problems.append("call origin %d: button %d changed the ordinary decline streak" % [origin, answer])
			hud.messages.declines = 2
	hud.free()


func _check_phone_resize() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 720)
	root.add_child(vp)
	var hud := Hud.new()
	vp.add_child(hud)
	var rules := preload("res://scripts/phone_rules.gd")
	hud.open_phone(rules.model({"can_ride": true}))
	vp.size = Vector2i(760, 400)
	await process_frame
	await process_frame
	var hub: Control = hud.phone_hub
	var phone := hub.find_child("Handset", true, false) as Control
	if hub.safe != hud.safe_rect() or not hud.safe_rect().encloses(phone.get_global_rect()):
		problems.append("PH-06: the open phone kept the old HUD safe area after viewport resize")
	vp.queue_free()


func _run() -> void:
	await process_frame  # the tree is ready for nodes only once the first frame runs
	var states := 0
	await _check_mac_map_zoom()
	for screen in SCREENS:
		states += await _check_screen(screen)
	await _check_street_speech()
	await _check_auto_tier()
	_check_kit_font()
	_check_speed_five()
	_check_android_points()
	_check_feedback_lines()
	_check_photo_save_words()
	_check_flight_status()
	_check_quest_mark()
	_check_full_quest_mark()
	_check_quiet_driving()
	await _check_stand_alone()
	_check_offers_wait()
	_check_toast_language()
	_check_locked_heli()
	_check_finger_drive_only()
	_check_quick_nitro()
	_check_coach()
	_check_drive_lesson_input()
	await _check_next_line()
	await _check_compact_drive_lesson()
	_check_call_origin()
	await _check_optional_card_width()
	await _check_phone_resize()
	_check_faces()
	_check_people_have_faces()
	_check_abort_asks_once()
	await _check_minimap_route()
	await _check_local_minimap()
	for w in _waits:
		print("  waits for room: %s" % w)
	# The x1.25 pass is a gate (2026-11-02): a panel that must show and has no room at the larger
	# text steps its own text down (hud.gd `_fit_text`); listed here, never below the normal size.
	for f in _fitted:
		print("  text stepped down: %s" % f)
	if problems.is_empty():
		print("check_hud: OK (%d screens, %d states; a passing panel waited for room %d times; large text stepped down %d times)" % [SCREENS.size(), states, _waits.size(), _fitted.size()])
		quit(0)
	else:
		for p: String in problems.slice(0, 83):
			print("FAIL: " + p)
		print("check_hud: %d problems" % problems.size())
		quit(1)


func _check_optional_card_width() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 960)
	vp.disable_3d = true
	root.add_child(vp)
	var hud := Hud.new()
	vp.add_child(hud)
	await process_frame
	var offscreen := hud.safe_rect().end + Vector2(300.0, 300.0)
	var words := First10.later_words(1400.0, 900.0)
	for inside: bool in [true, false]:
		hud.set_street_zoom(true, false, inside)
		hud.set_guide(false, Vector2.ZERO, false, -1.0, 0, 0, "", 0, 0.0, true, -1.0,
				offscreen, false, Vector2.INF, -1, Vector2.INF, inside)
		hud.show_side_card(words["title"][0], words["body"][0], words["buttons"], First10.CHOICE_COLOUR,
				words["title"][1], words["body"][1], false, First10.CHOICE_WHO, true)
		var wanted := hud.side_card_width() if inside else 200.0
		var width := hud._card.custom_minimum_size.x / hud.pt
		if not is_equal_approx(width, wanted):
			problems.append("first-hour side card (Inside %s): %.0f pt, expected %.0f pt" % [inside, width, wanted])
	vp.free()


## Both Auto options use the selected language on open and when the tier changes.
func _check_auto_tier() -> void:
	var vp := SubViewport.new()
	vp.size = SCREENS[2]
	vp.disable_3d = true
	root.add_child(vp)
	var old_lang := Lang.code
	for lang: String in [Lang.PL, Lang.EN]:
		Lang.set_code(lang)
		var panel := Hud.SettingsPanel.new()
		vp.add_child(panel)
		var high: Array = Hud.SettingsPanel.QUALITY[3]
		var medium: Array = Hud.SettingsPanel.QUALITY[2]
		panel.open({"quality": 0, "auto": high[1]})
		for tier: Array in [high, medium]:
			panel.sync({"quality": 0, "auto": tier[1]})
			await process_frame
			var expected := "Auto · %s" % Lang.pick(str(tier[0]), str(tier[1]))
			for group: String in ["preset", "quality"]:
				var button: Button = panel._groups[group][0]
				var label := button.get_child(0) as Label
				if label.text != expected:
					problems.append("PT-101: Auto on %s in %s reads '%s', expected '%s'" % [group, lang, label.text, expected])
		panel.free()
	Lang.set_code(old_lang)
	vp.free()


## Nav rethink 2026-12-13 (Balanced look): the minimap's route is one solid line cut at the rim,
## the reach zooms 180 m slow to 300 m fast, the car's mark stays small enough that a junction
## 60 m ahead shows its dot even at the slow zoom.
func _check_minimap_route() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(2532, 1170)
	vp.disable_3d = true
	root.add_child(vp)
	var hud: CanvasLayer = Hud.new()
	vp.add_child(hud)
	hud.setup_minimap({"areas": [], "roads": [{"p": [-200.0, 0.0, 200.0, 0.0], "k": "primary", "w": 12.0}],
			"bounds": [-900.0, -600.0, 900.0, 600.0], "landmarks": []})
	await process_frame
	if hud._mini_mesh == null:
		problems.append("minimap: nothing to draw before the first cut round the car")
	var pt: float = hud.pt
	var last := 0.0
	for kmh in [0, 20, 35, 60, 90, 110, 160]:
		var reach: float = Hud.mini_reach_for(kmh / 3.6)
		if reach < last - 0.01 or reach < Hud.MINI_REACH_SLOW - 0.01 or reach > Hud.MINI_REACH_FAST + 0.01:
			problems.append("minimap: reach %.0f m at %d km/h (want %.0f..%.0f, growing with speed)" % [reach, kmh, Hud.MINI_REACH_SLOW, Hud.MINI_REACH_FAST])
		last = reach
	if not is_equal_approx(Hud.mini_reach_for(0.0), Hud.MINI_REACH_SLOW) or not is_equal_approx(Hud.mini_reach_for(200.0 / 3.6), Hud.MINI_REACH_FAST):
		problems.append("minimap: the zoom's ends are not 180 m slow and 300 m fast")
	var c := Vector2(100, 100)
	var cut: PackedVector2Array = Hud.clip_to_circle(Vector2(0, 100), Vector2(200, 100), c, 50.0)
	if cut.size() != 2 or not cut[0].is_equal_approx(Vector2(50, 100)) or not cut[1].is_equal_approx(Vector2(150, 100)):
		problems.append("minimap: clip_to_circle cut a crossing segment to %s" % [cut])
	if not Hud.clip_to_circle(Vector2(0, 0), Vector2(200, 0), c, 50.0).is_empty():
		problems.append("minimap: clip_to_circle kept a segment that misses the circle")
	if Hud.clip_to_circle(Vector2(90, 100), Vector2(110, 100), c, 50.0) != PackedVector2Array([Vector2(90, 100), Vector2(110, 100)]):
		problems.append("minimap: clip_to_circle changed a segment inside the circle")
	# A long straight route through the car at the slow zoom: drawn, and never past the rim.
	hud.update_minimap(Vector2.ZERO, 0.0, 0.0, 0.0)
	hud.set_minimap_route(PackedVector2Array([Vector2(0, 2000), Vector2(0, 0), Vector2(0, -60), Vector2(800, -60)]), Color.RED, "target")
	var radius: float = hud.get("_mini_radius")
	var centre := Vector2.ONE * radius
	var s: float = hud.get("_mini_scale")
	hud.call("_tri_begin")
	hud.call("_paint_minimap_route", centre, s)
	var line_pts: PackedVector2Array = hud.get("_tri_pts")
	var line_n := line_pts.size()
	var far := 0.0
	for q in line_pts:
		far = maxf(far, q.distance_to(centre))
	if line_n == 0:
		problems.append("minimap: the route drew nothing")
	elif far > radius:
		problems.append("minimap: the route reaches %.1f pt past the rim" % ((far - radius) / pt))
	var cols: PackedColorArray = hud.get("_tri_cols")
	if not Hud.ROUTE_AMBER in cols:
		problems.append("minimap: the route is not the amber line")
	# The junction 60 m ahead shows its dot outside the car's mark.
	hud.set_minimap_turn(Vector2(0, -60))
	hud.call("_tri_begin")
	hud.call("_paint_minimap_route", centre, s)
	if (hud.get("_tri_pts") as PackedVector2Array).size() <= line_n:
		problems.append("minimap: a junction 60 m ahead has no dot at the slow zoom")
	hud.set_minimap_turn(Vector2(0, -8))
	hud.call("_tri_begin")
	hud.call("_paint_minimap_route", centre, s)
	if (hud.get("_tri_pts") as PackedVector2Array).size() != line_n:
		problems.append("minimap: a junction under the car's mark still drew its dot")
	hud.call("_tri_begin")
	hud.mini_player_mark(centre, Vector2.UP)
	var mark := 0.0
	for q in (hud.get("_tri_pts") as PackedVector2Array):
		mark = maxf(mark, q.distance_to(centre))
	if mark > 11.0 * pt + 0.5:
		problems.append("minimap: the car's mark reaches %.1f pt (11 at most)" % (mark / pt))
	# Edge rule (F 2026-12-13): beyond the rim at most MINI_RIM_STORIES dots, one per direction.
	var offs: Array[Vector2] = [Vector2(0, -300), Vector2(10, -300), Vector2(300, 0), Vector2(-300, 0)]
	var kept: PackedInt32Array = Hud.mini_rim_pick(offs)
	if kept != PackedInt32Array([0, 2]):
		problems.append("minimap: rim dots %s (want the nearest two directions, a start 2° from a kept one merged)" % [kept])
	hud.call("_tri_begin")
	hud.mini_rim_dot(centre, Color.RED)
	var dot := 0.0
	for q in (hud.get("_tri_pts") as PackedVector2Array):
		dot = maxf(dot, q.distance_to(centre))
	if dot * 2.0 < 6.0 * pt - 0.5 or dot * 2.0 > 7.0 * pt + 0.5 or not Hud.ROUTE_OUTLINE in (hud.get("_tri_cols") as PackedColorArray):
		problems.append("minimap: a rim dot is %.1f pt across or has no NAV_OUTLINE ring (want 6-7 pt, design system 6)" % (dot * 2.0 / pt))
	if Hud.mini_rim_pick([] as Array[Vector2]).size() != 0:
		problems.append("minimap: rim dots drawn with no start beyond the rim")
	_check_police_marks(hud)
	_check_search_area(hud)
	await _check_pill_middle(hud)
	vp.queue_free()


## The police pill changes its words while it shows (the chase, the search, being caught): it stays in the
## middle of the screen at every width (a frame with it off the middle flickers).
func _check_pill_middle(hud: CanvasLayer) -> void:
	hud.clear_all()
	hud.set_process(false)  # its own look for a changed panel comes a frame too late
	for words: String in ["GET AWAY", "ALMOST CAUGHT · DRIVE!", "SEARCHING"]:
		hud.police_pill(words, words, 0.5, 1)
		await process_frame
		var pill: Control = hud.get("_police_pill")
		var off: float = pill.get_rect().get_center().x - (hud.safe_rect() as Rect2).get_center().x
		if not pill.visible or absf(off) > 2.0:
			problems.append("the police pill \"%s\" stands %.0f px off the middle (visible %s)" % [words, off, pill.visible])
	hud.set_process(true)
	hud.police_pill("", "")


## The police search's circle (police.gd `search_circle`) wherever the car is to it: every corner is on
## the minimap's disc and in the circle, the area drawn is the part they share (counted on a grid), and
## its edge follows the circle, never the rim. Into the batch: no node, no draw call of its own.
func _check_search_area(hud: CanvasLayer) -> void:
	for r: float in [40.0, 90.0, 250.0]:
		for d: float in [0.0, 30.0, 62.0, 95.0, 160.0, 240.0, 345.0, 351.0]:
			var c := Vector2.from_angle(d * 0.7) * d
			var shape: Array = Hud.search_shape(c, r, 100.0)
			var pts: PackedVector2Array = shape[0]
			var area := 0.0
			for k in range(1, pts.size() - 1):
				area += (pts[k] - pts[0]).cross(pts[k + 1] - pts[0]) * 0.5
			var want := 0.0
			for x in range(-98, 100, 4):
				for y in range(-98, 100, 4):
					if Vector2(x, y).length() < 100.0 and Vector2(x, y).distance_to(c) < r:
						want += 16.0
			if absf(area - want) > 500.0:
				problems.append("minimap: the search circle (%.0f m, %.0f m away) washes %.0f, the shared part is %.0f" % [r, d, area, want])
			for k in pts.size():
				if pts[k].length() > 100.01 or pts[k].distance_to(c) > r + 0.01 or (k < int(shape[1]) and absf(pts[k].distance_to(c) - r) > 0.01):
					problems.append("minimap: the search circle (%.0f m, %.0f m away) has a corner at %s" % [r, d, pts[k]])
					break
	hud.set_search_area(Vector3(hud._mini_car.x + 60.0, hud._mini_car.y, 80.0))
	var centre: Vector2 = Vector2.ONE * float(hud.get("_mini_radius"))
	hud.call("_tri_begin")
	hud._search_area_on(centre, hud.get("_mini_scale"))
	var washed := (hud.get("_tri_pts") as PackedVector2Array).size()
	hud.set_search_area(Vector3.INF)
	hud.call("_tri_begin")
	hud._search_area_on(centre, hud.get("_mini_scale"))
	var after := (hud.get("_tri_pts") as PackedVector2Array).size()
	if washed == 0 or after != 0:
		problems.append("minimap: the search circle draws %d corners in a search, %d after it (want some, none)" % [washed, after])


## Police on the minimap (F 2026-12-22): every mark stays on the disc at both zooms and any distance, a
## patrol beyond PATROL_SHOWN and a roadblock left behind draw nothing, one ahead waits on the rim, and
## the limit sign is inside the minimap's square with room for its number.
func _check_police_marks(hud: CanvasLayer) -> void:
	var pt: float = hud.pt
	var radius: float = hud.get("_mini_radius")
	var centre := Vector2.ONE * radius
	var none2 := PackedVector2Array()
	# What the marks draw: [how many corners, the farthest from the middle].
	var drawn := func(patrols: PackedVector3Array, radars: PackedVector4Array, blocks: PackedVector4Array) -> Array:
		hud.set_police_marks(none2, none2, none2, patrols, radars, blocks)
		hud.call("_tri_begin")
		for z in radars:
			hud.call("_radar_strip", centre, hud.get("_mini_scale"), z)
		hud.call("_police_marks_on", centre, hud.get("_mini_scale"))
		var far := 0.0
		var pts: PackedVector2Array = hud.get("_tri_pts")
		for q in pts:
			far = maxf(far, q.distance_to(centre))
		return [pts.size(), far]
	for kmh: float in [0.0, 160.0]:
		hud._mini_reach = Hud.mini_reach_for(kmh / 3.6)
		hud._mini_scale = radius / hud._mini_reach
		for d: float in [60.0, 150.0, 170.0, 240.0, 290.0, 600.0]:
			for turn: int in 8:
				var at := Vector2.from_angle(TAU * turn / 8.0) * d
				var got: Array = drawn.call(PackedVector3Array([Vector3(at.x, at.y, turn)]), PackedVector4Array([Vector4(at.x, at.y, 0.6, 0.8)]),
						PackedVector4Array([Vector4(at.x, at.y, turn, turn % 2)]))
				if float(got[1]) > radius + 0.5:
					problems.append("minimap: a police mark %.0f m away reaches %.1f pt past the rim" % [d, (float(got[1]) - radius) / pt])
	if int((drawn.call(PackedVector3Array([Vector3(0, -60, 0)]), PackedVector4Array(), PackedVector4Array()) as Array)[0]) <= 0:
		problems.append("minimap: a patrol 60 m away has no shield")
	if int((drawn.call(PackedVector3Array([Vector3(0, -Hud.PATROL_SHOWN - 1.0, 0)]), PackedVector4Array(), PackedVector4Array()) as Array)[0]) != 0:
		problems.append("minimap: a patrol past %.0f m still shows" % Hud.PATROL_SHOWN)
	var ahead := int((drawn.call(PackedVector3Array(), PackedVector4Array(), PackedVector4Array([Vector4(0, -390, 0, 1)])) as Array)[0])
	var behind := int((drawn.call(PackedVector3Array(), PackedVector4Array(), PackedVector4Array([Vector4(0, 390, 0, 1)])) as Array)[0])
	if ahead <= 0 or behind != 0:
		problems.append("minimap: a roadblock 390 m ahead draws %d corners, one behind %d (want some, none)" % [ahead, behind])
	var sign_at := Hud.limit_sign_at(radius)
	if sign_at.x + Hud.LIMIT_R * pt > radius * 2.0 + 0.5 or sign_at.y + Hud.LIMIT_R * pt > radius * 2.0 + 0.5:
		problems.append("minimap: the limit sign leaves the minimap's square")
	var w: float = ThemeDB.fallback_font.get_string_size("80", HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(Hud.LIMIT_PT * pt)).x
	if w > (Hud.LIMIT_R - 3.4) * 2.0 * pt:
		problems.append("minimap: the limit's number is %.1f pt wide, the sign's disc %.1f" % [w / pt, (Hud.LIMIT_R - 3.4) * 2.0])


## By default the minimap draws the ground round the car, never the whole city (2026-12-22: 230,000
## triangles a frame outside the circle). A long crossing road must appear exactly once even across
## several cells. Zoom and rotation reuse the mesh, a short way on it still covers the circle while
## the worker cuts the next one, and a jump replaces it at once without losing the live overlay.
func _check_local_minimap() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(2532, 1170)
	vp.disable_3d = true
	root.add_child(vp)
	var hud := Hud.new()
	vp.add_child(hud)
	var data := {"areas": [], "roads": [
			{"p": [-850.0, 0.0, 850.0, 0.0], "k": "primary", "w": 12.0},
			{"p": [1190.0, 0.0, 1350.0, 0.0], "k": "primary", "w": 10.0}],
			"bounds": [-2500.0, -2500.0, 2500.0, 2500.0], "landmarks": []}
	await hud.setup_minimap(data)
	var whole := hud._mini_mesh
	if whole == null:
		problems.append("local minimap: nothing drawn while the index is made")
	await _minimap_cut(hud, Vector2.ZERO)
	var first := hud._mini_mesh
	if first == whole:
		problems.append("local minimap: the whole city's mesh stayed")
	if first == null or first.surface_get_array_len(0) != 6:
		problems.append("local minimap missed or duplicated the crossing road, or kept the distant one")
	hud.update_minimap(Vector2(Hud.MINI_AHEAD - 1.0, 0), PI, PI / 2.0, 100.0)
	if hud._mini_mesh != first or not is_equal_approx(hud._mini_content.rotation, PI / 2.0):
		problems.append("local minimap rebuilt inside its margin or lost the view rotation")
	await _minimap_cut(hud, Vector2(Hud.MINI_AHEAD + 1.0, 0))
	if hud._mini_mesh == first or hud._mini_origin != Vector2(Hud.MINI_AHEAD + 1.0, 0):
		problems.append("local minimap: no new cut on the way to the margin")
	first = hud._mini_mesh
	hud.update_minimap(Vector2(1280, 0), 0.0, 0.0)
	if hud._mini_mesh == null or hud._mini_mesh == first or hud._mini_car != Vector2(1280, 0):
		problems.append("local minimap did not follow a jump")
	hud.update_minimap(Vector2(-2500, -2500), 0.0, PI)
	if hud._mini_mesh == null:
		problems.append("local minimap lost the off-map frame at the corner")
	vp.queue_free()


## Holds the car at `at` until the worker's cut for it is the one drawn (at most 5 s).
func _minimap_cut(hud: Hud, at: Vector2) -> void:
	var end := Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < end:
		hud.update_minimap(at, 0.0, 0.0, 0.0)
		if hud._mini_task < 0 and hud._mini_origin == at:
			return
		await process_frame
	problems.append("local minimap: no cut round %s after 5 s" % at)


## Compare the final transforms, including a frame of deferred container sorting.
func _round_hit(b: Button, pt: float) -> void:
	var rect := b.get_global_rect()
	var art := b.get_node("art") as Control
	if not rect.size.is_equal_approx(Vector2.ONE * roundi(UiKit.TOUCH * pt)) or rect.get_center().distance_to(art.get_global_rect().get_center()) > 1.0:
		problems.append("%s: round hit %s and art %s" % [b.name, rect, art.get_global_rect()])


func _gap(a: Control, b: Control, pt: float) -> void:
	var first := a.get_global_rect()
	var second := b.get_global_rect()
	if maxf(second.position.x - first.end.x, second.position.y - first.end.y) + 0.01 < UiKit.GAP * pt:
		problems.append("%s and %s gap: %s / %s at %.2f" % [a.name, b.name, first, second, pt])


func _check_view_hint(hud: Hud) -> void:
	var old_lang := Lang.code
	var old_scale := Access.text_scale
	for scale: float in [1.0, Access.LARGE_TEXT]:
		Access.text_scale = scale
		hud.apply_text_scale()
		for code in [Lang.PL, Lang.EN]:
			Lang.set_code(code)
			hud.view_hint(Hints.words_of("view"))
			var plate := hud._view_plate.get_global_rect()
			var label := hud._view_label.get_global_rect()
			var close := hud._view_close.get_global_rect()
			var context := "%s %s x%.2f" % [hud.safe_rect().size, code, scale]
			if plate.position.y < hud._view_button.get_rect().end.y or plate.intersects(hud._minimap.get_rect()) \
					or (hud._zoom_in_button.visible and plate.intersects(hud._zoom_in_button.get_rect())):
				problems.append("view hint %s: misplaced below camera %s" % [context, plate])
			if label.intersects(close):
				problems.append("view hint %s: close %s covers text %s" % [context, close, label])
			if not hud._view_label.is_visible_in_tree() or not hud._view_close.is_visible_in_tree() \
					or not label.has_area() or not plate.encloses(label) or not plate.encloses(close) \
					or not hud.safe_rect().encloses(plate) or plate.intersects(hud._wallet.get_global_rect()) \
					or plate.intersects(hud._koguty.get_global_rect()):
				problems.append("view hint %s: clipped or obstructed %s" % [context, plate])
			_gap(hud._view_label, hud._view_close, hud.pt)
			_round_hit(hud._view_close, hud.pt)
	hud.end_view_hint()
	Lang.set_code(old_lang)
	Access.text_scale = old_scale
	hud.apply_text_scale()


## One geometry per preset. Exercise both a new owner and updates to a running order.
## UI critique step 5 (22 Dec): the driving screen shows the wallet and the radio's words only for some
## seconds after they change, the radio's first tap names the station and the next one changes it, and
## the zoom buttons leave the road (never the air) once the player pinches.
func _check_quiet_hud(hud: Hud) -> void:
	hud.clear_all()
	hud.set_flying(false)
	hud.set_radio_name("KEBAB FM")
	hud.set_radio_skip(true)
	hud.set_wallet(100, 2)
	hud.set_wallet(154, 2, 54)
	hud._relayout()
	if not hud.named_rects().has("wallet") or not hud.radio_open():
		problems.append("quiet HUD: money or a new station does not show")
	hud._quiet_tick(maxf(Hud.WALLET_SHOW, Hud.RADIO_SHOW) + 0.1)
	hud._relayout()
	var shut := hud._radio_button.get_global_rect()
	if hud.named_rects().has("wallet") or hud.radio_open() or absf(shut.size.x - shut.size.y) > 1.0:
		problems.append("quiet HUD: the wallet or the radio's words stay (%s)" % shut)
	if shut.size.x < MIN_TOUCH * hud.pt - 0.5:
		problems.append("quiet HUD: the radio's button is under %d pt" % MIN_TOUCH)
	hud.set_wallet(154, 2)
	hud._relayout()
	if hud.named_rects().has("wallet"):
		problems.append("quiet HUD: the same money shows the wallet again")
	# Mirek's "saving for" words follow the payment in the money's place: the wallet may not leave first.
	hud.goal_text = func() -> String: return "Bolonez 200/300"
	hud.set_wallet(174, 2, 20)
	hud.goal_text = Callable()
	hud._quiet_tick(Hud.PAID_TIME + Hud.GOAL_TIME)
	hud._relayout()
	if not hud.named_rects().has("wallet"):
		problems.append("quiet HUD: the wallet leaves before the goal saved for has been read")
	hud._quiet_tick(Hud.PAID_TIME + 0.1)
	hud._relayout()
	if hud.named_rects().has("wallet"):
		problems.append("quiet HUD: the wallet stays after the goal saved for")
	hud.set_scheme(Hud.CLASSIC)
	hud.allow_view(true)
	hud._relayout()
	var camera := hud._view_button.get_global_rect()
	_round_hit(hud._view_button, hud.pt)
	_gap(hud._speed, hud._view_button, hud.pt)
	_gap(hud._view_button, hud._zoom_in_button, hud.pt)
	var taps := [0]
	var count := func() -> void: taps[0] += 1
	hud.view_pressed.connect(count)
	_press(hud, 0, hud._gas_centre(), true)
	_press(hud, 1, camera.get_center(), true)
	_press(hud, 1, camera.get_center(), false)
	if taps[0] != 1 or not hud.gas or hud._free_touches.has(1):
		problems.append("switching view loses a held pedal, doubles a tap or starts a pinch")
	_press(hud, 0, hud._gas_centre(), false)
	_check_shared_pedals(hud)
	var maps := [0]
	var opened := func() -> void: maps[0] += 1
	hud.map_pressed.connect(opened)
	var mini := hud._minimap.get_global_rect().get_center()
	_press(hud, 0, mini, true)
	_press(hud, 1, camera.get_center(), true)
	_press(hud, 1, camera.get_center(), false)
	_press(hud, 0, mini, false)
	if taps[0] != 2 or maps[0] != 0:
		problems.append("a second-finger camera tap must cancel a pending minimap tap")
	hud.map_pressed.disconnect(opened)
	hud.view_pressed.disconnect(count)
	hud.set_wallet(230, 2, 56)
	hud.set_koguty(3, 1)
	for zoom_known in [false, true]:
		hud.set_zoom_known(zoom_known)
		_check_view_hint(hud)
		hud.highlight_view(1)
		var plate := hud._view_plate.get_global_rect()
		if not hud._wallet.visible or not hud._koguty.visible or not hud._view_plate.visible or plate.intersects(hud._koguty.get_global_rect()) or plate.intersects(hud._wallet.get_global_rect()):
			problems.append("the view highlight must clear money and police with and without zoom")
	hud.end_view_hint()
	hud.set_koguty(0, 0)
	hud._quiet_tick(Hud.PAID_TIME + Hud.WALLET_SHOW + 0.1)
	hud.set_zoom_known(true)
	hud._relayout()
	if not hud.view_available() or camera != hud._view_button.get_global_rect():
		problems.append("camera moved after pinching")
	if hud.named_rects().has("zoom_in"):
		problems.append("quiet HUD: the zoom buttons stay for a player who pinches")
	hud.set_flying(true)
	hud._relayout()
	if not hud.named_rects().has("zoom_in"):
		problems.append("quiet HUD: no zoom buttons in the air")
	if hud._view_button.visible:
		problems.append("the car view is still offered in flight")
	hud.set_flying(false)
	hud.set_zoom_known(false)
	hud.open_radio()
	hud._relayout()
	_check_view_row(hud)


## Either finger can leave a shared pedal while the other keeps it held.
func _check_shared_pedals(hud: Hud) -> void:
	for pedal: String in ["gas", "brake"]:
		var at := hud._gas_centre() if pedal == "gas" else hud._brake_centre()
		for first_up: int in [0, 1]:
			_press(hud, 0, at, true)
			_press(hud, 1, at, true)
			_press(hud, first_up, at, false)
			if not bool(hud.get(pedal)):
				problems.append("MENU-08: %s dropped while finger %d still held it" % [pedal, 1 - first_up])
			_press(hud, 1 - first_up, at, false)
			if bool(hud.get(pedal)):
				problems.append("MENU-08: %s stayed down after both releases" % pedal)
		_press(hud, 0, at, true)
		_press(hud, 1, at, true)
		hud.release_all()
		if bool(hud.get(pedal)):
			problems.append("MENU-08: %s survived release_all" % pedal)
		_press(hud, 0, at, true)
		_press(hud, 0, at, false)
		if bool(hud.get(pedal)):
			problems.append("MENU-08: %s kept a stale finger after release_all" % pedal)
	var gas_at := hud._gas_centre()
	_press(hud, 0, gas_at, true)
	_press(hud, 1, hud._brake_centre(), true)
	var drag := InputEventScreenDrag.new()
	drag.index = 1
	drag.position = gas_at
	hud._input(drag)
	_press(hud, 1, gas_at, false)
	if not hud.gas or hud.brake:
		problems.append("MENU-08: sliding from brake to held gas dropped the original gas finger")
	_press(hud, 0, gas_at, false)


func _check_view_row(hud: Hud) -> void:
	var old_scale := Access.text_scale
	var old_lang := Lang.code
	for scale: float in [1.0, Access.LARGE_TEXT]:
		Access.text_scale = scale
		hud.apply_text_scale()
		for code in [Lang.PL, Lang.EN]:
			Lang.set_code(code)
			hud.show_pill("POMOC DROGOWA", "tow truck", "unstuck")
			hud.set_speed(0)
			hud._layout()
			var camera := hud._view_button.get_global_rect()
			for speed in [9, 99, 188, 288]:
				hud.set_speed(speed)
				hud._layout()
				if camera != hud._view_button.get_global_rect() or not hud._skip_button.visible:
					problems.append("speed moved the view button or hid skip at %d km/h" % speed)
				_gap(hud._speed, hud._view_button, hud.pt)
				_gap(hud._view_button, hud._pill, hud.pt)
				_gap(hud._pill, hud._radio_button, hud.pt)
			hud.hide_pill()
			hud._layout()
			if not hud._station.visible:
				problems.append("the station name did not return after the mission action")
	hud.set_speed(0)
	Lang.set_code(old_lang)
	Access.text_scale = old_scale
	hud.apply_text_scale()
	hud._relayout()


func _fixed_geometry(hud: Hud, screen: Vector2i) -> void:
	var pt := hud.pt
	var lang := Lang.code
	hud._layout()
	_check_quiet_hud(hud)
	for b: Button in [hud._gear, hud._phone_button, hud._zoom_in_button, hud._zoom_out_button, hud._vehicle_button, hud._status_abort]:
		_round_hit(b, pt)
	_gap(hud._gear, hud._phone_button, pt)
	_gap(hud._minimap, hud._zoom_in_button, pt)
	_gap(hud._zoom_in_button, hud._zoom_out_button, pt)
	_gap(hud._skip_button, hud._vehicle_button, pt)
	if screen != SCREENS[0]:
		return
	var arrow_was := Access.arrow
	Access.arrow = Access.ARROW_ROUTE
	var goal := Vector3(10, 0, 20)
	var source := "fixed mission"
	hud.markers.set_target(Vector2(goal.x, goal.z), Color.WHITE, source, false, false, goal.y)
	hud.set_target(Vector2.ZERO, "265 m", Color.WHITE, false, 265)
	hud.set_guide(true, Vector2.RIGHT, true, 343.0, 0, 0, "", 0, 0.1)
	for k in 2:
		Access.text_scale = Access.LARGE_TEXT if k else 1.0
		hud.apply_text_scale()
		var radio := Rect2(652 if k else 676, 8, 180 if k else 156, 44)
		var status := Rect2(596 if k else 644, 60, 288 if k else 240, 72 if k else 60)
		var expected := Rect2(status.position * pt, status.size * pt)
		for code: String in [Lang.PL, Lang.EN]:
			Lang.set_code(code)
			for station: String in ["KEBAB FM", "RONDO FM", "MORDOR FM", "PÓŁNOC FM", "OFF"]:
				for skip: bool in [true, false]:
					hud.set_radio_name(station)
					hud.set_radio_skip(skip)
					await process_frame
					var plate := hud._radio_button.get_global_rect().merge(hud._skip_button.get_global_rect())
					if plate != Rect2(radio.position * pt, radio.size * pt) or hud._skip_button.disabled != (station == "OFF" or not skip):
						problems.append("radio %s %s %s moved or wrong skip: %s" % [code, station, skip, plate])
			var long_name := "Aleja Niepodległości i Marszałkowska 47/49"
			for percent: int in [100, 70, 69, 53, 40, 39, 0]:
				hud.set_speed(0 if percent <= 40 else 47)
				hud.show_status("KEBAB → " + long_name, "%d%%" % percent, "265 m", "", 0.0, Color.WHITE,
						"", {"heat": percent * 0.01}, "", false,
						{"owner": 1, "address": long_name, "nav_goal": goal, "nav_source": source})
				hud._layout()
				if hud.status_rect() != expected or hud._status.get_global_rect() != expected:
					problems.append("mission anchor at %d%%: %s" % [percent, hud.status_rect()])
				await process_frame
				if hud.status_rect() != expected or not hud._status_title.text.ends_with("47/49") or hud.status_now().address != long_name:
					problems.append("mission moved or dropped the house at %d%%" % percent)
				if not is_equal_approx(hud._status_bar.size.x, hud._status_track.size.x * percent * 0.01) or hud.status_now().distance != "343 m":
					problems.append("heat or distance mismatch at %d%%" % percent)
				var slots := [UiKit.STATUS_TITLE[k], UiKit.STATUS_DISTANCE[k], UiKit.STATUS_STATE[k], UiKit.STATUS_TRACK[k]]
				var labels := [hud._status_title, hud._status_distance, hud._status_clock, hud._status_track]
				for i in slots.size():
					var slot: Rect2 = slots[i]
					var rect: Rect2 = labels[i].get_global_rect()
					if rect != Rect2(expected.position + slot.position * pt, slot.size * pt):
						problems.append("mission slot %d changed: %s" % [i, rect])
			hud.show_status("Door", "", "265 m", "", 0.0, Color.WHITE, "", {}, "", false,
					{"owner": 1, "nav_goal": goal, "nav_source": source})
			if hud.status_now().metres != 343 or hud._status_distance.text != "343 m":
				problems.append("late status replaced the measured road distance")
			hud.show_status("Door", "", "265 m", "", 0.0, Color.WHITE, "", {}, "", false,
					{"owner": 1, "nav_goal": goal + Vector3(2, 0, 0), "nav_source": source})
			if hud.status_now().metres != 265:
				problems.append("new door inherited the previous road distance")
			hud.show_status("Wait", "1:00", "0:10", "", 0.0, Color.WHITE, "", {}, "", false, {"owner": 1, "goal": Vector2(12, 20)})
			hud.status_metres(1, 343, Vector2(12, 20))
			if hud.status_now().distance != "0:10":
				problems.append("route distance replaced the wait timer")
			hud.press_abort()
			hud.show_status("Jars", "", "40 m", "", 0.6, Color.WHITE, "", {"jars": [3, 5]})
			if hud.abort_armed() or hud._status_clock.text != "3/5":
				problems.append("new cargo kept the armed cancel or lost the intact count")
			hud.show_status("Race", "0:12", "40 m", "", 0.0, Color.WHITE, "1/2", {}, "", true)
			if not hud._status_title.text.begins_with("1/2") or not hud._status_chase:
				problems.append("race dropped position or chase")
			# Onboarding pass 19 Dec: the race back to Kemal's showed "2/2  The church on…" on a phone.
			# Every line the race puts in the mission card fits whole next to its place badge.
			for line: Array in _race_lines():
				hud.show_status("WYŚCIG DO KEMALA", "", "316 m", str(line[0]), 0.0, Color.WHITE, "2/2", {}, str(line[1]), true)
				hud._layout()
				await process_frame
				hud.show_status("WYŚCIG DO KEMALA", "", "316 m", str(line[0]), 0.0, Color.WHITE, "2/2", {}, str(line[1]), true)
				if hud._status_title.text.contains("…") or not hud._status_title.text.ends_with(Lang.pick(str(line[0]), str(line[1]))):
					problems.append("race line cut in the mission card (%s, text x%.2f): %s" % [code, Access.text_scale, hud._status_title.text])
			# Night meet A4 (21 Dec): a hint that changes only in its numbers keeps its toast, and the
			# toast's words follow them (the gap line's metres were frozen at the first value). Out of a
			# chase, where the toast shows (in one the mission card carries the line, live).
			hud.clear_all()
			hud.show_status("NOCNY SPOT · WYŚCIG", "", "900 m", "Z PRZODU Kombi 12 m", 0.0, Color.WHITE, "2/8", {}, "AHEAD Kombi 12 m", false)
			hud._layout()
			await process_frame
			var shown_toast := hud._toast_box.visible and hud._toast.text.contains("12 m")
			hud.show_status("NOCNY SPOT · WYŚCIG", "", "880 m", "Z PRZODU Kombi 9 m", 0.0, Color.WHITE, "2/8", {}, "AHEAD Kombi 9 m", false)
			await process_frame
			if shown_toast and not (hud._toast_box.visible and hud._toast.text.contains("9 m") and not hud._toast.text.contains("12 m")):
				problems.append("gap hint toast kept stale metres (%s): %s" % [code, hud._toast.text])
			hud.show_status("Rescue", "0:25", "8 m", "Stop", 0.4, Color.WHITE, "", {}, "Stop", false, {"urgent": true})
			hud._layout()
			if hud._status_title.text != "Stop" or hud.status_rect() != expected:
				problems.append("rescue lost stop cue or moved")
			hud._status.hide()
			if hud.status_now().is_empty():
				problems.append("covered mission lost its Pause data")
			hud.clear_all()
	Access.arrow = arrow_was
	hud.markers.set_target(Vector2.INF, Color.WHITE)
	hud.set_target(Vector2.ZERO, "", Color.WHITE, false)
	hud.set_guide(false, Vector2.ZERO, false, -1.0, 0, 0, "", 0, 0.1)
	Access.text_scale = 1.0
	Lang.set_code(lang)
	hud.apply_text_scale()
	hud.set_radio_name("KEBAB FM")
	hud.set_radio_skip(true)


## Project the actual fitted parts in seat coordinates. The base is merged
## into the shell, so use the additional faces after fitting the toy.
func _project_cabins(vp: SubViewport) -> Dictionary:
	const EyeView := preload("res://scripts/eye_view.gd")
	var camera := Camera3D.new()
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	vp.add_child(camera)
	camera.rotation_degrees.x = -EyeView.CABIN_DOWN
	await process_frame
	var c := EyeView.Cabin.new()
	var result := {}
	var screen := Rect2(Vector2.ZERO, Vector2(vp.size))
	var h := screen.size.y
	for id: String in EyeView.Models.PLAYER_BODIES:
		var toy := Rect2()
		var gauge := Rect2()
		for rich in [false, true]:
			c.fit(id, Color.RED, Color.WHITE, false, rich)
			var bare := c._shell.mesh.get_faces().size()
			c.fit(id, Color.RED, Color.WHITE, true, rich)
			var points := c._shell.mesh.get_faces().slice(bare)
			for turn in 8:
				var tilt := Vector2.from_angle(turn * TAU / 8) * deg_to_rad(c.TRAVEL)
				var pose := Basis.from_euler(Vector3(tilt.x, 0, tilt.y)) * c._face
				for v in c._head.mesh.get_faces():
					points.append(c._head.position + pose * v)
			for angle: float in [EyeView.CABIN_FOV.x, EyeView.CABIN_FOV.y]:
				camera.fov = angle
				var stand := camera.unproject_position(c._head.position - c.eye - c.NECK)
				var hub := camera.unproject_position(c._wheel.position - c.eye)
				if stand.y < 0.62 * h or stand.y > 0.68 * h or hub.y > 0.91 * h:
					problems.append("%s: dash or wheel too low or high at %.0f FOV (%.3f, %.3f)" % [id, angle, stand.y / h, hub.y / h])
				if not toy.has_area():
					toy = Rect2(stand, Vector2.ZERO)
					gauge = Rect2(camera.unproject_position(c._dial - c.eye), Vector2.ZERO)
				for point in points:
					toy = toy.expand(camera.unproject_position(point - c.eye))
				for corner in 8:
					gauge = gauge.expand(camera.unproject_position(c.gauge_face.get_endpoint(corner) - c.eye))
				for k in 13:
					c.drive(0.0, 50.0 * k / 12, false, 0.0)
					for v in c._needle.mesh.get_faces():
						gauge = gauge.expand(camera.unproject_position(c._needle.transform * v - c.eye))
		if not screen.encloses(toy) or not screen.encloses(gauge) or toy.intersects(gauge) or toy.size.y < h * 0.15 or gauge.size.y < h * 0.10:
			problems.append("%s on %s: overlapping, clipped or undersized boar %s or instrument %s" % [id, vp.size, toy, gauge])
		result[id] = [toy, gauge]
		if vp.size == Vector2i(2532, 1170):
			print("Inside %s boar %s gauge %s" % [id, toy, gauge])
	c.free()
	camera.free()
	return result


func _check_cabin_panels(hud: Hud, cabins: Dictionary, tag: String) -> void:
	var panels := hud.named_rects()
	for id: String in cabins:
		var toy: Rect2 = cabins[id][0]
		var gauge: Rect2 = cabins[id][1]
		if not hud.boar_zone().encloses(toy) or not hud.instrument_zone().encloses(gauge):
			problems.append("%s %s: HUD reservations miss boar %s or gauge %s" % [tag, id, toy, gauge])
		for key: String in panels:
			if toy.intersects(panels[key]) or gauge.intersects(panels[key]):
				problems.append("%s %s: %s %s covers boar %s or gauge %s" % [tag, id, key, panels[key], toy, gauge])


func _check_cabin_radio(hud: Hud, cabins: Dictionary, tag: String) -> void:
	hud.clear_all()
	hud.set_scheme(Hud.CLASSIC)
	hud.set_arrows_layout(false)
	hud.open_radio()
	hud._messages_tick(Messages.STOP_TIME)
	hud.ticker("87,3 KEBAB FM:  Noise reading on Grzybowska. Cars doing worse work than music. The neighbours are counting the revs again.", Color.WHITE)
	for on in [false, true]:
		hud.set_street_zoom(true, on, true)
		_check_cabin_panels(hud, cabins, tag + " radio")
		if not hud._ticker.visible or hud._ticker.get_rect().end.y > hud._screen.y * 0.35:
			problems.append(tag + ": Inside must show the radio above the road and dash")
	hud.set_street_zoom(false)
	hud.panel_rects()
	if not hud._ticker.visible or not is_equal_approx(hud._ticker.get_rect().end.y, hud.line_slot().position.y):
		problems.append(tag + ": leaving Inside must restore the caption to the message line")
	hud.clear_all()


## Touch the snout with the left-handed layout, or close enough for the
## control to reach it from the other side. Include the SE slider repro.
func _check_boar_steering(hud: Hud, toy: Rect2, tag: String) -> void:
	var at := Vector2(873, 453) if hud._screen == Vector2(1334, 750) else toy.get_center()
	if not hud.left_handed:
		at.x = minf(toy.position.x, hud._screen.x * 0.59)
	_press(hud, 0, at, true)
	if not hud.stick_active() or hud._stick_origin != at:
		problems.append(tag + ": touch near the boar must still start floating steering")
	for lock: float in [-1.0, 1.0, 0.0]:
		_slide(hud, 0, at + Vector2.RIGHT * lock * Hud.STICK_R * hud.pt)
		var plate := hud._held_steering_rect()
		if plate.intersects(toy) or not hud.safe_rect().encloses(plate):
			problems.append("%s: held steering %s crosses boar %s or safe edge" % [tag, plate, toy])
		if hud.scheme == Hud.CLASSIC:
			var reserved := false
			for r in hud._pedal_rects():
				reserved = reserved or r.encloses(plate)
			if not reserved:
				problems.append(tag + ": held strip missing from edge pointer exclusions")
		if absf(hud.stick.x - lock) > 0.001 or not hud._stick_origin.is_equal_approx(at):
			problems.append(tag + ": moving the plate changed steering travel")
	hud.set_street_zoom(true, false)
	if not hud._held_steering_rect().get_center().is_equal_approx(at):
		problems.append(tag + ": steering displaced with the boar off")
	hud.set_street_zoom(true, true, true)
	_press(hud, 0, at, false)


func _check_screen(screen: Vector2i) -> int:
	var vp := SubViewport.new()
	vp.size = screen
	vp.disable_3d = true
	root.add_child(vp)
	var hud: CanvasLayer = Hud.new()
	vp.add_child(hud)
	hud.setup_minimap({"areas": [], "roads": [{"p": [-200.0, 0.0, 200.0, 0.0], "k": "primary", "w": 12.0}],
			"bounds": [-900.0, -600.0, 900.0, 600.0], "landmarks": []})
	var bubbles: Control = Bubbles.new()
	bubbles.pt = hud.pt
	bubbles.project = func(p: Vector3) -> Vector2: return Vector2(p.x, p.y)
	hud.add_speech(bubbles)  # above the target pointer, below the panels (PT-10)
	var talk: Control = PoliceBalloon.new()
	talk.pt = hud.pt
	hud.add_panel(talk, "bottom")
	hud.set_radio_skip(true)  # beta radio: DALEJ under RADIO (a station with several songs)
	await process_frame
	var pt: float = hud.pt
	var safe: Rect2 = hud.safe_rect()
	var tag := "%dx%d (%.0fx%.0f pt)" % [screen.x, screen.y, screen.x / pt, screen.y / pt]
	print("%s: %.2f px a point, safe area %.0f..%.0f x %.0f..%.0f pt" % [tag, pt, safe.position.x / pt, safe.end.x / pt,
			safe.position.y / pt, safe.end.y / pt])
	var count := 0
	var at := func(fx: float, fy: float) -> Vector2: return Vector2(screen.x * fx, screen.y * fy)
	var cabins := await _project_cabins(vp)
	var toy: Rect2 = cabins.bolonez[0]
	await _fixed_geometry(hud, screen)
	_check_cabin_radio(hud, cabins, tag)
	_check_bubble_sweep(hud, bubbles, screen, tag)
	_check_road_clear(hud, bubbles, screen, tag)
	_check_ticker_slide(hud, tag)
	_check_message_line(hud, tag)
	_check_target_pointer(hud, bubbles, screen, tag)
	_check_nav_distance(hud, tag)
	_check_turn_cue(hud, tag)
	_check_strip_names(hud, tag)
	_check_turn_entrance(hud, tag)
	_check_finger_hint(hud, bubbles, tag)
	await _check_coach_ticket(hud, tag)
	_check_arrows(hud, tag)
	_check_strip(hud, tag)
	# The longest call the map gives (the longest hospital name), Polish over English as in missions.gd.
	var call_pl := "Ranny rowerzysta: Aleksandra Krywulta. Wystarczy auto albo helikopter.\nSzpital: Samodzielny Szpital Kliniczny im. prof. Witolda Orłowskiego · czas 3:40"
	var call_en := "A cyclist is hurt: the car or the helicopter will do. Get them to the hospital in 3:40."
	# Loop G1: the last line is the quality, its pixel scale and the governor (the longest one;
	# loop G1b: with "fallback", and the longest level name).
	var perf_text := "60 fps · 16.7 ms · worst 18.2 · cap 60 fps\nCPU 11.2 + 0.3 + 14.1 ms · GPU n/a · 670 MB\ndraws 153 = 53 + 35 + 65 · 0.45 M tris\nMedium ×3 fallback · gov GPU 2/2 · CPU 2/2 · wide"
	# Desktop: --no-touch (trailer loop, 2026-10-29): a third pass with the touch-only controls
	# away; none may be left to press or take room.
	# Accessibility (2026-11-01): a fourth pass in the left-handed layout (the pedals bottom left).
	# Larger HUD text (2026-11-02): a fifth pass at Access.LARGE_TEXT (x1.25), the setting the phone's own text size will drive.
	for mode in ["", "perf", "no-touch", "left-handed", "large-text"]:
		var perf: bool = mode == "perf"
		for state in ["car, Point", "car, Classic", "car, Classic slider", "helicopter", "call came in", "call card", "rescued, paid",
				"rescue, host, egg", "kebab offer", "kebab delivery", "race", "rival ahead", "landmark card", "note card", "tow toast",
				"police chase", "almost caught", "lizak", "pull-over",
				"ride offer", "ride", "ride result", "ride result, police", "phone call", "quest offer", "drag shift", "choice card", "later card"]:
			if perf and not state in ["car, Point", "call card", "rescue, host, egg", "kebab offer", "kebab delivery", "landmark card"]:
				continue
			if mode == "no-touch" and not state in ["car, Point", "car, Classic", "helicopter", "kebab offer", "pull-over", "ride offer"]:
				continue
			if mode == "left-handed" and not state in ["car, Point", "car, Classic", "car, Classic slider", "helicopter", "rescue, host, egg", "kebab offer",
					"landmark card", "police chase", "pull-over", "ride offer", "ride", "phone call"]:
				continue
			if mode == "large-text" and not state in ["choice card", "later card", "car, Point", "call came in", "call card", "rescue, host, egg", "kebab offer",
					"kebab delivery", "race", "landmark card", "note card", "police chase", "pull-over", "ride offer", "ride", "ride result",
					"phone call", "quest offer"]:
				continue
			Access.text_scale = Access.LARGE_TEXT if mode == "large-text" else 1.0
			hud.apply_text_scale()
			hud.set_left_handed(mode == "left-handed")
			hud.clear_all()
			bubbles.clear()
			hud.set_touch_off(mode == "no-touch")
			hud.set_scheme(1 if state.begins_with("car, Classic") else 0)
			hud.set_arrows_layout(state != "car, Classic slider")  # F 2026-11-13 arrows; the slider is the default since 2026-11-14
			hud.set_flying(state == "helicopter")
			# N1: the nitro is owned in the car states, so its disc (above GAS in Classic) is
			# checked against every panel, the pedals and the safe area like the rest.
			hud.set_nitro(state.begins_with("car, "), 1.0, 2, false)
			if state == "helicopter":
				hud.set_speed(88, 45)
			else:
				hud.set_speed(142)
			hud.set_wallet(12345, 1234)
			hud.show_perf(perf)
			hud.set_perf(perf_text)
			match state:
				"call came in":
					hud.show_pill("WEZWANIE", "rescue call")
					hud.toast("Wezwanie ratunkowe!", "A rescue call came in: tap the button at the top.")
				"call card":
					hud.show_card("WEZWANIE 1 · RATUNEK NA ULICY", call_pl, PackedStringArray(["ACCEPT", "SKIP", "LATER"]),
							Color("#ffc23a"), false, "Call 1 · street rescue", call_en)
				"rescued, paid":
					hud.show_card("URATOWANI", "Cali i zdrowi: Szpital Praski.\nCzas 2:10 z 3:40 · punkty +1210 (razem 1210) · +97 zł",
							PackedStringArray(["NEXT CALL", "FREE ROAM"]), Color("#56d68a"), false, "Rescued",
							"Safe and sound at the hospital: time, score and pay above.")
					# The widest thing saved for (garage.gd `goal_text`) in the money's place.
					hud.goal_text = func() -> String: return "Mruczek 3999/4000"
					hud.set_wallet(12442, 1274, 97)
					hud.goal_text = Callable()
				"rescue, host, egg":
					hud.show_status("DO SZPITALA · Samodzielny Szpital Kliniczny im. prof. Witolda Orłowskiego", "2:31", "640 m",
							"Pacjent na pokładzie: do zielonego światła", 0.3, Color("#ffc23a"), "", {}, "Patient on board: head for the green beacon")
					# The message director keeps the radio and an egg's note back during a quest; the worst
					# case left is a station the player picked and a quest's own note (COTAM).
					hud.radio_touched()
					hud.track_caption("87,3 KEBAB FM:  Jest trzecia w nocy, a Rondo Dmowskiego wciąż stoi. Szacunek.", Color("#ff5fc8"),
							"It's 3 a.m. and Rondo Dmowskiego is still jammed. Respect.")
					hud.show_note("SEKRET 2/5 · EASTER EGG", "Gołębie na placu Defilad\nPigeons on Plac Defilad", Color("#ff4fd8"),
							hud.Messages.QUEST_LINE)
					_say(bubbles, "Ania", at.call(0.2, 0.86), "Szybciej, proszę!", "Faster, please!")
				"kebab offer":
					# Discover jobs 4 (audit #1504): the longest the card gets: across the river, the notebook's
					# "?" near the door and night, all on, Polish and English.
					hud.show_card("ZAMÓWIENIE · KEBAB · 1840 m", "Dla: Kasia, Wspólna 47/49. Za rzeką: „w sumie to centrum”. Obok adresu jest coś do odkrycia: szukaj „?”. Im cieplejszy dojedzie, tym większy napiwek. Nocą ×1,5.",
							PackedStringArray(["GO!", "NOT NOW"]), Color("#ff9a3c"), true, "Kebab order · 1840 m",
							"For Kasia, Wspólna 47/49. Across the river (\"basically the centre\"). Something to find near the door: look for the \"?\". It cools on the way: the hotter, the bigger the tip. Night pays ×1.5.")
					hud.track_caption("87,3 KEBAB FM  ·  Palma de Gaulle'a", Color("#ff5fc8"))
					hud.toast("Jedziemy! Kasia czeka", "Go! Kasia is waiting")
					# PT-13: the GO counts down to the order's own start (jobs.gd _count_down).
					hud.set_card_button(0, "JEDZIEMY! · 9", "GO! · 9")
					if not hud.card_button_text(0).ends_with("· 9"):
						problems.append("%s %s PT-13: the order card's GO doesn't show its countdown (%s)" % [screen, state, hud.card_button_text(0)])
					_say(bubbles, "Marek", at.call(0.12, 0.82), "Z ostrym czy łagodnym?", "Hot sauce or mild?")
					# The vendor over the stand, mid-right, where shots/loop2e_kebab_offer_* see it.
					_say(bubbles, "Kebab 24h", at.call(0.62, 0.52), "Mięso z rożna, sos z serca. Dowieź, zanim wystygnie.",
							"Meat off the spit, sauce from the heart. Get it there before it cools.")
				"kebab delivery":
					hud.show_status("KEBAB → Wspólna 47/49", "GORĄCY 92%", "410 m", "Jedź do pomarańczowego światła", 0.0, Color("#ff9a3c"),
							"", {"heat": 0.9}, "Head for the orange beacon")
					hud.radio_touched()  # the player's own station: it shows in a quest or a chase
					hud.track_caption("87,3 KEBAB FM  ·  Palma de Gaulle'a", Color("#ff5fc8"))
					# The case the user saw: the stand's bubble right where the ticker sits.
					_say(bubbles, "Kebab 24h", at.call(0.1, 0.9), "KEBAB 24H: najlepszy w mieście!", "The best in town!")
					_say(bubbles, "Kasia", at.call(0.55, 0.45), "Już jedziesz? Głodna jestem.", "On your way? I'm starving.")
				"race":
					hud.show_status("WYŚCIG · Seba z Pragi → Palma", "0:42", "620 m", "Seba z Pragi: 40 m za tobą", 0.0, Color("#b45cff"),
							"1/2", {}, "Seba z Pragi is 40 m behind")
					hud.show_banner("WYŚCIG DO PALMY", Color("#b45cff"))
					_say(bubbles, "Seba z Pragi", at.call(0.5, 0.42), "Ej, kierowniku! Do Palmy!", "Hey, boss! To the Palm!")
				"rival ahead":
					hud.show_challenge("MRUGNIJ ŚWIATŁAMI · SEBA Z PRAGI", Color("#b45cff"))
					hud.toast("Najpierw dokończ kurs autem", "Finish the job by car first")
				"landmark card":
					hud.show_info("Pałac Kultury i Nauki", "Najwyższy budynek w Polsce do 2022 roku: 237 m z iglicą.",
							"Poland's tallest building until 2022: 237 m with the spire.")
					hud.ticker("87,3 KEBAB FM:  Pałac widać z każdego miejsca. Dlatego go lubimy.", Color("#ff5fc8"),
							"You can see the Palace from everywhere. That's why we like it.")
				# Landmark card fix: a note card with the radio ticker up and the car parked.
				"note card":
					# A long discovery waits at speed. Exercise placement once its reading window opens.
					hud.set_speed(0)
					hud._messages_tick(hud.Messages.STOP_TIME)
					hud.show_note("SEKRET 2/5 · EASTER EGG", "Gołębie na placu Defilad\nPigeons on Plac Defilad", Color("#ff4fd8"))
					hud.ticker("87,3 KEBAB FM:  Pałac widać z każdego miejsca. Dlatego go lubimy.", Color("#ff5fc8"),
							"You can see the Palace from everywhere. That's why we like it.")
				"tow toast":
					hud.toast("Pomoc drogowa: wyciągnięci!", "Towed free")
					hud.track_caption("87,3 KEBAB FM  ·  Palma de Gaulle'a", Color("#ff5fc8"))
				# Loop 3g-1: a koguty 2 chase (the pill and its gap bar, the koguty, a megaphone
				# bubble, the edge rooster), the lizak's pill, and the pull-over card with two replies.
				"police chase":
					hud.set_koguty(2, 1)
					hud.police_pill("UCIEKAJ", "GET AWAY", 0.6, 1)
					hud.police_fx(1.0, PackedVector2Array([at.call(0.5, 1.3)]), Vector2.INF)
					_say(bubbles, "Policja", at.call(0.5, 0.72), "Proszę się zatrzymać! Albo chociaż zwolnić, będzie miło.",
							"Please stop! Or at least slow down, that would be nice.")
					hud.radio_touched()  # the player's own station: it shows in a quest or a chase
					hud.track_caption("87,3 KEBAB FM  ·  Palma de Gaulle'a", Color("#ff5fc8"))
				"almost caught":
					hud.set_koguty(1, 1)
					hud.police_pill("ŁAPIĄ CIĘ · JEDŹ!", "ALMOST CAUGHT · DRIVE!", 0.7, 3)
					hud.toast("UCIECZKA!  +15", "ESCAPED!  +15 RESPECT")
				"lizak":
					hud.set_koguty(0, 3)
					hud.police_pill("ZATRZYMAJ SIĘ PRZY POLICJANCIE", "PULL OVER BY THE OFFICER")
					hud.police_fx(0.0, PackedVector2Array(), at.call(0.56, 0.36))
					hud.toast("UCIECZKA!  +15", "ESCAPED!  +15 RESPECT")
				"pull-over":
					hud.set_koguty(1, 1)
					hud.set_pedals_hidden(true)
					# The longest opener with the longest English (the caution's) and the two widest replies.
					talk.show_line("Posterunkowy Kacper", "Kontrola drogowa. Wiesz, czemu cię zatrzymałem? Ja tak średnio.",
							"Consider yourself cautioned. Kacper, put it in the notebook. Neatly, not like last time.",
							[["Przepraszam, już nie będę.", "Sorry, won't happen again."], ["Suszarka? Mam krótkie włosy.", "Hair dryer? But I've got short hair."]])
					hud.show_panel(talk, true)
					hud.track_caption("87,3 KEBAB FM  ·  Palma de Gaulle'a", Color("#ff5fc8"))
				# Loop 2d-1: Łuber at its longest: the longest note, the MNOŻNIK for night and rain,
				# the longest destination; the result with every star note and a streak.
				"drag shift":
					hud.show_pill("⬆ BIEG", "⬆ SHIFT", "drag_shift")
				"ride offer":
					var offer := RideRules.offer_text({"name": "Krzysiek", "away": 588.0, "road": 2496.0, "their": 4.9,
							"note": ["Uwagi: „jestem tam, gdzie pinezka, tylko po drugiej stronie”.",
							"Note: \"I'm where the pin is, just on the other side.\""], "night": true, "rain": true, "rating": 4.87})
					hud.show_side_card(offer[0], offer[1], PackedStringArray(["ACCEPT", "SKIP"]), Color("#4fd8c4"), offer[2], offer[3])
					# No context button beside a request: the idle ŁUBER button went on 2026-12-03 (a ride is asked
					# for in the phone's ŁUBER app).
					hud.track_caption("87,3 KEBAB FM  ·  Palma de Gaulle'a", Color("#ff5fc8"))
				"ride":
					hud.show_status("ŁUBER → Plac Trzech Krzyży", RideRules.stars_text(4.5), "1840 m",
							"Cel to turkusowe światło. Kropki to pomysł aplikacji.", 0.4, Color("#4fd8c4"), "", {},
							"The goal is the teal beacon. The dots are the app's idea.")
					hud.toast("−½ ★ · hamowanie", "−½ star · harsh braking")
					_say(bubbles, "Nawigacja", at.call(0.55, 0.42), "Za dwieście metrów skręć w prawo. W Wisłę.",
							"In two hundred metres, turn right. Into the Vistula.")
					_say(bubbles, "Krzysiek", at.call(0.2, 0.8), "GPS mówi przez Wisłę. Może jest prom? Nie ma promu?",
							"The GPS says across the Vistula. Maybe there's a ferry? No ferry?")
				"ride result":
					# The longest a 5-star card gets: night and rain, in a hurry, a full streak, three notes.
					var pay := RideRules.pay(2496.0, 5.0, true, true, true, 5)
					var receipt := {"stars": 5.0, "name": "Krzysiek", "comment": ["Pięć gwiazdek i serduszko. Serduszko jest rzadkie.",
							"Five stars and a heart. The heart is rare."], "pay": pay, "rating": 4.88,
							"why": ["jazda −1, przed czasem +½, za aplikacją +½", "driving −1, early +½, followed the app +½"]}
					var done := RideRules.result_text(receipt)
					var trip := PhoneRules.ride_line({"story": {}, "dest": "Warsaw Central Station", "road": 2496.0})
					var buttons := PackedStringArray(["OK", PhoneRules.button("b_ride")])
					var body := PhoneRules.ride_body(done, trip, receipt, hud.side_card_width())
					hud.show_side_card(done[0], body[0], buttons, Color("#4fd8c4"), done[2], body[1])
					hud.set_wallet(12442, 1259, 97)
				"ride result, police":
					# The longest comment (pulled over), with the most a 4-star ride can lose and win back.
					var pay4 := RideRules.pay(2496.0, 4.0, true, true, false, 0)
					var done4 := RideRules.result_text({"stars": 4.0, "name": "Krzysiek", "comment": ["Policja w trakcie kursu? Gwiazdkę zabieram, anegdotę zostawiam.",
							"Police mid-ride? I'm taking a star, but keeping the anecdote."], "pay": pay4, "rating": 4.83,
							"why": ["jazda −½, policja −1, za aplikacją +½", "driving −½, police −1, followed the app +½"]})
					hud.show_side_card(done4[0], done4[1], PackedStringArray(), Color("#4fd8c4"), done4[2], done4[3])
				# F 2026-11-10: an incoming call in the phone view (the longest caller line, a name
				# without a portrait: the initial's fallback), then the quest offer with the face.
				"phone call":
					hud.show_call("Darek „Bawarka”|Darek \"Bawarka\"", "Z pracy. Bluza klubowa przed pierwszym meczem.",
							Color("#4fd8c4"), "From work. Club hoodie before her first match.")
					hud.track_caption("87,3 KEBAB FM  ·  Palma de Gaulle'a", Color("#ff5fc8"))
				"choice card":
					hud.show_side_card("JANUSZ MRUGA", "Do Palmy. 1,2 km · 60 zł + 100 respektu.",
							PackedStringArray(["ŚCIGAJ SIĘ · +60 zł|START RACE · +60 zł"]), Color("#ffd23f"),
							"Janusz is flashing you", "To the Palm. 1.2 km · 60 zł + 100 respect.", true, "Janusz z Paszatem", true)
					hud.own_card(_closer)
					hud.set_card_lead(0)
					hud.set_card_close(1)
				"later card":  # LATER to Kebabulo's call: the longest numbers, both buttons
					var lw := First10.later_words(1400.0, 900.0)
					hud.show_side_card(lw["title"][0], lw["body"][0], lw["buttons"], First10.CHOICE_COLOUR, lw["title"][1],
							lw["body"][1], false, First10.CHOICE_WHO, true)
					hud.own_card(_closer)
					hud.set_card_lead(0)
					hud.set_card_close(2)
					hud.set_next_line(["DALEJ · Kebabulo: teraz nie zadzwonisz", "NEXT · Kebabulo: Unavailable to call right now"])
					# The car is never drawn exactly in the middle: the card waited unseen for two pixels of room.
					hud.set_nav_car_screen(hud.car_zone().get_center() + Vector2.RIGHT * 12.0 * pt)
				"quest offer":
					hud.show_side_card("📞 IVAN", "„Siema! Szisza dziś? Podjedź po mnie pod 19. Dzielnicę, weźmiemy jeszcze Bogdana z kortu. Ma być spokojnie.”",
							PackedStringArray(["JADĘ!|ON MY WAY", "NIE DZIŚ|NOT TONIGHT"]), Color("#7fd4a0"), "Stas",
							"\"Bro, there's a tiemka. Bitcoin at 200 by summer. Hookah at Senatorek, my treat.\"", false, "Stas")
			await process_frame
			await process_frame
			bubbles.layout()
			if state == "phone call":
				var w := "%s phone call%s" % [tag, " + " + mode if mode != "" else ""]
				var rs2: Dictionary = hud.named_rects()
				if not hud.call_showing():
					problems.append("%s: the phone view is not up" % w)
				elif not rs2.has("card") or "card" in hud.waiting():
					problems.append("%s: the phone view is not placed (it waits for room)" % w)
				elif (rs2["card"] as Rect2).intersects(hud.car_zone()):
					problems.append("%s: the phone view %s is over the car's spot" % [w, _pts(rs2["card"], pt)])
				for i in 2:
					var b := (hud.get("_call_buttons") as Node).find_child("button%d" % i, true, false) as Control
					if b == null or not b.is_visible_in_tree():
						problems.append("%s: no round button %d" % [w, i])
					elif b.size.x < 44.0 * pt - 0.5 or b.size.y < 44.0 * pt - 0.5:
						problems.append("%s: round button %d is under 44 pt" % [w, i])
			if state in ["choice card", "later card"]:
				_check_choice_card(hud, safe, pt, "%s %s%s" % [tag, state, " + " + mode if mode != "" else ""])
				_check_card_close(hud, safe, pt, "%s %s%s" % [tag, state, " + " + mode if mode != "" else ""], 2 if state == "later card" else 1)
			if state == "quest offer":
				var f := hud.get("_card_face") as Control
				if f == null or not f.is_visible_in_tree():
					problems.append("%s quest offer: no face on the card's head" % tag)
				if hud.call_showing():
					problems.append("%s quest offer: the phone view stayed up" % tag)
			if state.begins_with("car, "):
				hud.set_street_zoom(true, true, true)
				_check_cabin_panels(hud, cabins, "%s %s %s" % [tag, state, mode])
				if state in ["car, Classic slider", "car, Point"] and mode in ["", "left-handed"]:
					_check_boar_steering(hud, toy, "%s %s %s" % [tag, state, mode])
				hud.set_street_zoom(false)
			_check_state(hud, bubbles, "%s %s%s" % [tag, state, " + " + mode if mode != "" else ""])
			if state == "helicopter":  # a guided flight: no height pads, no ✕, and both come back
				hud.set_guided(true)
				var guided: Dictionary = hud.touch_targets()
				if guided.has("climb") or guided.has("sink") or (hud.get("_status_abort") as Control).visible:
					problems.append("%s guided helicopter: a height pad or the ✕ is up" % tag)
				hud.set_guided(false)
				if hud.touch_targets().has("climb") == hud.touch_off or not (hud.get("_status_abort") as Control).visible:
					problems.append("%s helicopter after a guided flight: the height pads or the ✕ stayed away" % tag)
			if mode == "left-handed" and state in ["car, Point", "car, Classic", "helicopter"]:
				# The pressable discs all on the left half; the credit line is gone (credits page in Settings).
				var tt: Dictionary = hud.touch_targets()
				for k in ["brake", "gas", "nitro", "climb", "sink"]:
					if tt.has(k) and (tt[k] as Rect2).get_center().x > screen.x * 0.5:
						problems.append("%s %s + left-handed: %s is on the right" % [tag, state, k])
				if not hud.call("_stick_side", screen.x * 0.8, float(screen.x)) or hud.call("_stick_side", screen.x * 0.2, float(screen.x)):
					problems.append("%s %s + left-handed: the stick's side is not the right" % [tag, state])
				if hud.named_rects().has("credit"):
					problems.append("%s %s: the credit line is back on the main screen" % [tag, state])
			# Landmark card fix: with the ticker up and the car parked, a tapped landmark's card
			# (and a note card) must be on screen at once, not waiting for room, and not over the car.
			if state in ["landmark card", "note card"]:
				var card_name := "info" if state == "landmark card" else "note"
				var rs: Dictionary = hud.named_rects()
				var who := "%s %s%s" % [tag, state, " + " + mode if mode != "" else ""]
				if not rs.has(card_name) or card_name in hud.waiting():
					problems.append("%s: the %s card is not placed (it waits for room)" % [who, card_name])
				elif (rs[card_name] as Rect2).intersects(hud.car_zone()):
					problems.append("%s: the %s card %s is over the car's spot" % [who, card_name, _pts(rs[card_name], pt)])
			count += 1
	hud.set_touch_off(false)
	await _check_long_card(hud, safe, pt, tag)
	await _check_order_take(hud, pt, tag)
	if screen in [Vector2i(1266, 585), Vector2i(1280, 720)]:
		await _check_first_receipt(hud, safe, tag)
		await _check_receipt_offer(hud, safe, tag)
		_check_radar_plate(hud, tag)
		_check_brake_words(hud, pt, tag)
	await _check_lounge(hud, safe, pt, tag)
	await _check_drift_numbers(hud, pt, tag)
	# The settings panel, every tab, and the bench card.
	hud.clear_all()
	bubbles.clear()
	# Loop MW-1: the notebook's page needs its places (no map) and a record: chapter 1 half found.
	var notes_wallet: Wallet = Wallet.new()
	notes_wallet.persistent = false
	vp.add_child(notes_wallet)
	var book: Notebook = Notebook.new()
	book.wallet = notes_wallet
	book.load_places()
	book.preset("1:4")
	hud.settings_panel.notebook = book
	# Loop MW-6: the extra sections, with a few found (and stamped on a date).
	var egg_book: EggBook = EggBook.new()
	egg_book.load_eggs()
	var tape: Tape = Tape.new()
	tape.load_cards()
	var kadr: Fotka = Fotka.new()
	kadr.load_spots()
	for id: String in ["palma", "e07", "e13", "e20"]:
		notes_wallet.find_egg(id, 20261030)
	notes_wallet.tapes["t_defilad_2012"] = 20261030
	notes_wallet.kadr["k01"] = 20261030
	hud.settings_panel.notebook_eggs = egg_book
	hud.settings_panel.notebook_tape = tape
	hud.settings_panel.notebook_kadr = kadr
	# Story leftovers: the napkin's LISTA page, handed over (chapter 1 done), one line crossed off.
	var nap: Napkin = Napkin.new()
	nap.wallet = notes_wallet
	nap.load_lines()
	notes_wallet.intro["qdone_tajny"] = 1
	notes_wallet.napkin["kino"] = 20261030
	hud.settings_panel.notebook_napkin = nap
	hud.open_settings({"controls": 1, "follow": false, "traffic": 2, "quality": 0, "auto": "Medium", "master": 1.0, "music": 0.5,
			"effects": 1.0, "perf": 0, "fps": 0, "style": 0, "weather": 0, "time": 0, "feel_locked": true})
	var panel: Control = hud.settings_panel
	# F 2026-12-14: during a mission DEV → Driving says its tuning rows are locked (the pages below are
	# laid out with that note showing); off a mission it is gone.
	var lock_note: Label = panel.get("feel_lock_note")
	if lock_note == null or not lock_note.visible:
		problems.append("%s: DEV → Driving does not say its tuning rows are locked during a mission" % tag)
	# Loop MW-1: the tabs and the credits page (settings_panel.gd PAGES, by name), then the notebook with a
	# found card open and one not found yet.
	var views := ["page:controls", "page:game", "page:picture", "page:access", "page:general", "page:dev", "page:advanced", "page:credits", "page:notebook", "lusterko", "milosc_hipoteczna", "eggs", "e07", "e03", "e40", "tape", "t_defilad_2012",
			"t_stadion_2010", "kadr", "k01", "k10", "napkin", "kino", "winyl"]
	for t in views:
		if str(t).begins_with("page:"):
			panel.set_page(str(t).trim_prefix("page:"))
		else:
			panel.show_notebook(t)
		await process_frame
		await process_frame
		var where := "%s settings tab %s" % [tag, t]
		if t == "page:controls":
			_round_hit(panel.find_child("close", true, false), pt)
			var feedback := panel.find_child("feedback", true, false) as Button
			_gap(feedback, panel._groups.pads[0], pt)
			if screen == SCREENS[0] and feedback.get_global_rect() != Rect2(258, 300, 1152, 132):
				problems.append("CONTROLS feedback: %s" % feedback.get_global_rect())
		if t == "page:game":
			_gap(panel._stepbars.traffic, panel._stepbars.rivals, pt)
		if t == "page:general":
			# The two that wipe something stand apart from each other and from every setting above.
			var wipes: Array[Button] = [panel._new_game_button, panel._defaults_button]
			_gap(wipes[0], wipes[1], pt)
			for wipe in wipes:
				for sb: Button in panel._groups.stats:
					_gap(sb, wipe, pt)
		if t == "page:notebook":
			# Story leftovers: the napkin is the notebook's first page (its chip leftmost, the page open on it).
			var np: Control = panel.get("notebook_page")
			var first: int = np.order()[0]
			var rects: Dictionary = np.hit_rects()
			var nap_r: Rect2 = rects.get("notebook_chapter_%d" % first, Rect2())
			var ch1: Rect2 = rects.get("notebook_chapter_0", Rect2())
			if np.chapter != first or first < 9 or not (nap_r.has_area() and ch1.has_area() and nap_r.position.x < ch1.position.x):
				problems.append("%s: the napkin is not the first page (chip %d at %.0f, chapter 1 at %.0f, open %d)" % [where, first, nap_r.position.x, ch1.position.x, np.chapter])
		if not is_equal_approx(panel.card_scale(), 1.0):
			problems.append("%s: the panel is shrunk to %.2f to fit" % [where, panel.card_scale()])
		var card: Rect2 = panel.card_rect()
		if not safe.grow(0.5).encloses(card):
			problems.append("%s: the panel %s sticks out of the safe area %s" % [where, _pts(card, pt), _pts(safe, pt)])
		var buttons: Dictionary = panel.button_rects()
		for b in buttons:
			_check_touch(where + " " + b, buttons[b], pt, safe)
		_check_fonts(panel, where, pt)
		_check_text_fit(panel, where)
		if verbose:
			print("  %s: %d buttons, panel %s" % [where, buttons.size(), _pts(card, pt)])
		count += 1
	# PT-93 (Autopilot 14 Dec, 1266x585): the other language's words fit too ("Straight" in its pill).
	var lang_was := Lang.code
	Lang.set_code(Lang.EN if lang_was == Lang.PL else Lang.PL)
	var st := {"controls": 1, "follow": false, "traffic": 2, "quality": 0, "auto": "Medium", "master": 1.0, "music": 0.5,
			"effects": 1.0, "perf": 0, "fps": 0, "style": 0, "weather": 0, "time": 0, "feel_locked": true}
	panel.rebuild(st)
	await process_frame
	for t in ["controls", "game", "picture", "access", "general", "dev", "advanced"]:
		panel.set_page(t)
		await process_frame
		await process_frame
		_check_text_fit(panel, "%s settings tab %s (%s)" % [tag, t, Lang.code])
	Lang.set_code(lang_was)
	panel.rebuild(st)
	await process_frame
	panel.sync({"feel_locked": false})
	lock_note = panel.get("feel_lock_note")
	if lock_note != null and lock_note.visible:
		problems.append("%s: the DEV tuning lock note stays up with no mission on" % tag)
	panel.close()
	hud.set_left_handed(false)
	Access.text_scale = 1.0
	hud.apply_text_scale()
	book.free()
	egg_book.free()
	tape.free()
	kadr.free()
	nap.free()
	notes_wallet.free()
	count += await _check_fotka(vp, hud, tag)
	count += await _check_garage(vp, hud, tag)
	var bench := "AROUND WARSAW bench (loop 2b) · BENCH · 2026-10-28 16:42:59\ndevice iPhone17,2 · iOS 26.0 · Apple A18 Pro GPU (metal, mobile) · Apple A18 Pro\nscreen 2868x1320 @ 120 Hz · image 1434x660 (×2) · view 80 m · quality Auto→High fallback (iPhone17,2) · traffic Normal · Day · Clear · cap 60 fps · Point\nthermal state: not readable from Godot; a phone that warms up shows it as falling fps per 10 s\nfps 59.9 avg · 1% low 55.3 · worst frame 25.0 ms · late 0.4% (over 17.7 ms) · missed refreshes 12 (0.4%) · 3300 frames in 55 s\nfps per 10 s: 60 60 60 60 60 60 · governor held: GPU 2/2 · CPU 2/2, wide, 12 changes\nframe 16.69 ms · main thread: process 2.10, physics 0.40, draw 13.90 · 3D view: render CPU 0.60, GPU n/a (Metal)\ndraw calls 141 · objects 410 · triangles 0.42 M (all passes, as the overlay counts them)\nmain pass: 50 draws, 50 objects, 0.24 M tris · shadow pass: 33 draws, 33 objects, 0.13 M tris · 2D: 58 draws\nscripts 1.90 ms: traffic 0.70 · traffic bodies 0.05 · trams 0.25 · people 0.30 · rivals 0.05 · jobs+eggs 0.10\n  jobs physics 0.01 · sound 0.04 · hud+minimap 0.20 · bubbles 0.05 · dialogue 0.01\ncars on screen 15 · driving 31 · people 48\nmemory: static 640 MB · video 310 MB (textures 120, buffers 150) · 3 pipeline compilations"
	hud.show_bench_card(bench)
	await process_frame
	await process_frame
	var bw := "%s bench card" % tag
	var bcard: PanelContainer = hud.get("_bench_card")
	if not is_equal_approx(bcard.scale.x, 1.0):
		problems.append("%s: shrunk to %.2f to fit" % [bw, bcard.scale.x])
	if not safe.grow(0.5).encloses(bcard.get_global_rect()):
		problems.append("%s: %s sticks out of the safe area" % [bw, _pts(bcard.get_global_rect(), pt)])
	var targets: Dictionary = hud.touch_targets()
	for k in targets:
		if String(k).begins_with("bench"):
			_check_touch(bw + " " + k, targets[k], pt, safe)
	_check_fonts(bcard, bw, pt)
	count += 1
	hud.clear_all()
	count += await _check_full_map(hud, tag)
	if screen == SCREENS[0]:
		_check_radio_hold(hud)
	count += await _check_history(hud, tag)
	vp.queue_free()
	await process_frame
	return count


## Both languages, a full ring and the game clock crossing Sunday midnight. Check the real
## allocation after the containers settle, including the scroll viewport and the fixed close.
func _check_history(hud: Hud, tag: String) -> int:
	var lang := Lang.code
	var safe := hud.safe_rect()
	var pt := hud.pt
	hud.clear_all()
	hud.set_flying(false)
	hud.set_radio_name("KEBAB FM")
	hud.messages.mark_all_seen()
	hud.set_speed(0)
	hud._frame(Messages.STOP_TIME)
	hud.open_phone(PhoneRules.model({}))
	hud.phone_hub.show_people()
	if hud.phone_hub.find_child("unread", true, false) != null:
		problems.append(tag + " an unread row with nothing missed")
	hud.phone_hub.close()
	var pl := "Ostatni tramwaj odjeżdża spod Pałacu Kultury. ".repeat(5)
	var en := "The last tram leaves from the Palace of Culture. ".repeat(5)
	for large: bool in [false, true]:
		var where := tag + (" history large left" if large else " history")
		Access.text_scale = Access.LARGE_TEXT if large else 1.0
		hud.apply_text_scale()
		hud.set_left_handed(large)
		Lang.set_code(Lang.PL)
		hud.local_clock = func() -> Dictionary: return {"weekday": 7, "hour": 23.95}
		hud.set_speed(60)
		for i in Messages.HISTORY_LIMIT:
			hud.announcement(pl + str(i), UiKit.INK, Messages.RADIO, Callable(), false, en + str(i), ["Skrót", "Short"])
			hud._frame(Messages.EXPIRY.ticker)
		if hud.messages.unseen != Messages.HISTORY_LIMIT:
			problems.append(where + " did not keep the missed lines while driving")
		hud.set_radio_name("OFF")
		hud.local_clock = func() -> Dictionary: return {"weekday": 1, "hour": 0.05}
		Lang.set_code(Lang.PL if large else Lang.EN)
		hud.set_speed(0)
		hud._frame(Messages.STOP_TIME)
		# No box of its own on the driving screen (F 2026-12-22): the phone counts them and opens them.
		hud.open_phone(PhoneRules.model({}))
		(hud.phone_hub.find_child("app_people", true, false) as Button).pressed.emit()
		await process_frame
		await process_frame
		var unread := hud.phone_hub.find_child("unread", true, false) as Button
		if unread == null or unread.text != Lang.pick("NIEPRZECZYTANE · 30", "UNREAD MESSAGES · 30"):
			problems.append(where + " no unread row in the phone, or a wrong count")
			hud.phone_hub.close()
			continue
		var rect := unread.get_global_rect()
		_check_touch(where + " row", rect, pt, safe)
		_history_tap(hud.get_viewport(), rect)
		await process_frame
		await process_frame
		var panel := hud._history_panel
		if panel == null or not panel.is_visible_in_tree():
			problems.append(where + " the phone's row did not open the panel")
			continue
		var card := panel.get_global_rect()
		var close := panel.find_child("close", true, false) as Button
		var scroll := panel.find_children("*", "ScrollContainer", true, false)[0] as ScrollContainer
		if not safe.grow(0.5).encloses(card) or not card.encloses(scroll.get_global_rect()) or not card.encloses(close.get_global_rect()):
			problems.append(where + " panel or controls outside safe bounds")
		_check_touch(where + " close", close.get_global_rect(), pt, safe)
		_check_touch(where + " list", scroll.get_global_rect(), pt, safe)
		_history_tap(hud.get_viewport(), scroll.get_global_rect(), MOUSE_BUTTON_WHEEL_DOWN)
		if scroll.get_global_rect().intersects(close.get_global_rect()) or scroll.scroll_vertical <= 0:
			problems.append(where + " list cannot scroll independently of close")
		var labels := scroll.find_children("*", "Label", true, false)
		if labels.size() != Messages.HISTORY_LIMIT * 2 or labels[1].text != Lang.pick(pl, en) + "29" \
				or "KEBAB FM" not in labels[0].text or Lang.pick("6 min temu", "6 min ago") not in labels[0].text:
			problems.append(where + " wrong station, age, order or full translation")
		for label: Label in labels:
			var base := UiKit.T_HINT if label.text.begins_with(Lang.pick(pl, en)) else UiKit.T_META
			if label.get_theme_font_size("font_size") < UiKit.px(base * Access.text_scale, pt) or label.size.x > scroll.size.x:
				problems.append(where + " text too small or wider than the list")
				break
		if large:
			hud.phone_hub.back()  # Back closes the list first, then the phone
		else:
			_history_tap(hud.get_viewport(), close.get_global_rect())
		if not hud.phone_open() or hud.phone_hub.find_child("unread", true, false) != null:
			problems.append(where + " closing the list closed the phone or left the row")
		hud.phone_hub.close()
		if hud._history_panel != null or hud.messages.unseen != 0:
			problems.append(where + " failed to close and clear missed count")
		for i in hud.messages.history_size():
			if not hud.messages.history_at(i).seen:
				problems.append(where + " unseen entry after closing")
				break
		hud.set_radio_name("KEBAB FM")
	Lang.set_code(lang)
	Access.text_scale = 1.0
	return 2


func _history_tap(view: Viewport, rect: Rect2, button := MOUSE_BUTTON_LEFT) -> void:
	for down: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = rect.get_center()
		event.button_index = button
		event.pressed = down
		view.push_input(event, true)


## F's asks (2026-10-30; the minimal map 2026-11-17): the full-screen map open (a tap on the
## minimap) shows only the ✕, the NEXT line and the big QUESTS button over the map (no title, no
## legend, no list, no ≡ or ? cards), each a MIN_TOUCH target inside the safe area, none
## overlapping (the NEW badge sits on QUESTS' corner), the texts big enough; a tap's touch on the
## minimap emits `map_pressed`; a pan and a pinch move and zoom it; the ✕ closes it and then
## nothing of it shows.
func _check_full_map(hud: CanvasLayer, tag: String) -> int:
	var pt: float = hud.pt
	var safe: Rect2 = hud.safe_rect()
	var where := "%s full map" % tag
	var tapped := [0]
	var on_tap := func() -> void: tapped[0] += 1
	hud.map_pressed.connect(on_tap)
	var mini: Rect2 = (hud.get("_minimap") as Control).get_global_rect()
	for canceled: bool in [true, false]:
		for down: bool in [true, false]:
			var t := InputEventScreenTouch.new()
			t.index = 0
			t.position = mini.get_center()
			t.pressed = down
			t.canceled = canceled and not down
			hud._input(t)
		if tapped[0] != (0 if canceled else 1):
			problems.append("%s: minimap touch with canceled = %s gave %d taps" % [where, canceled, tapped[0]])
	hud.map_pressed.disconnect(on_tap)
	hud.markers.put_all("main", MainLine.map_marks(Vector2(300.0, -200.0)))
	hud.open_full_map(Vector2(10.0, 20.0), 0.5, PackedVector2Array([Vector2(100.0, 50.0)]))
	await process_frame
	await process_frame
	var fm: Control = hud.full_map
	fm.set_next(["Znajdź i mrugnij: Taksiarz Zbyszek z Pragi", "Find and flash: Taksiarz Zbyszek from Praga"], Vector2(300.0, -200.0))
	fm.set_book({"car": Vector2(10.0, 20.0), "stories": [_story_fact("rave", Vector2(200.0, 100.0), true)]})
	await process_frame
	var rs: Dictionary = fm.rects()
	for k in ["head", "hint", "districts", "cards", "goal", "legend", "help", "list"]:
		if rs.has(k):
			problems.append("%s: the minimal map still shows its %s" % [where, k])
	for k in ["close", "quests", "next"]:
		if not rs.has(k):
			problems.append("%s: no %s button" % [where, k])
			continue
		_check_touch(where + " " + k, rs[k], pt, safe)
	# Design system v2 (13 Dec): ZADANIA is a tab in the MAPA / ZADANIA / KOLEKCJA bar on top (a
	# 44 pt target inside it), the chips and the look switch are touch targets too.
	for k in ["tabs", "look", "season", "chips"]:
		if not rs.has(k):
			problems.append("%s: no %s" % [where, k])
		else:
			_check_touch(where + " " + k, rs[k], pt, safe)
	if rs.has("quests") and rs.has("tabs") and not (rs["tabs"] as Rect2).grow(0.5).encloses(rs["quests"]):
		problems.append("%s: ZADANIA is not in the tab bar" % where)
	_round_hit(fm._close, pt)
	_gap(fm._look_btn, fm._clock_btn, pt)
	_gap(fm._season_btn, fm._look_btn, pt)
	_gap(fm._clock_btn, fm._close, pt)
	if tag.begins_with("2868") and (rs.tabs != Rect2(864, 30, 858, 132) or rs.look != Rect2(1902, 30, 264, 132) or rs.season != Rect2(1746, 30, 132, 132)):
		problems.append("map header: %s / %s" % [rs.tabs, rs.look])
	# Explicit palette choices never flip on a repeated tap.
	for night: bool in [false, false, true, true, false]:
		var look: Button = fm._looks[int(night)]
		_round_hit(look, pt)
		_history_tap(fm.get_viewport(), look.get_global_rect())
		await process_frame
		if fm.night_look != night:
			problems.append("%s: wrong map palette after %s" % [where, look.name])
	# A11 phone check 14 Dec (A56 1170x540): a chosen chip may not overlap its neighbour, lose its
	# words ("WĄTK") or reach out of the chip bar.
	for kind in ["story", "job", ""]:
		fm.call("set_filter", kind)
		await process_frame
		await process_frame
		var bar := (fm.get("_chip_bar") as Control).get_global_rect()
		var prev := Rect2()
		for c: Button in fm.get("_chips"):
			var r := c.get_global_rect()
			var font := c.get_theme_font("font")
			var words := font.get_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x
			var inner := c.get_theme_stylebox("normal").get_minimum_size().x
			if r.size.x + 0.5 < words + inner:
				problems.append("%s: chip %s cuts its words with %s chosen (%.0f < %.0f px)" % [where, c.text, kind, r.size.x, words + inner])
			var end: float = c.get_theme_stylebox("normal").content_margin_right
			if end < 10.0 * pt:
				problems.append("%s: chip %s's words touch its round end (%.0f pt of room)" % [where, c.text, end / pt])
			# The pressed look is as wide as the resting one (the chip grew while held, then kept it).
			for st in ["pressed", "hover_pressed", "hover"]:
				if absf(c.get_theme_stylebox(st).content_margin_left - c.get_theme_stylebox("normal").content_margin_left) > 0.5:
					problems.append("%s: chip %s's %s look is wider than its resting one" % [where, c.text, st])
			if r.size.x > c.get_combined_minimum_size().x + 1.0:
				problems.append("%s: chip %s kept a wider size than it needs with %s chosen" % [where, c.text, kind])
			if not bar.grow(0.5).encloses(r):
				problems.append("%s: chip %s reaches out of the chip bar with %s chosen" % [where, c.text, kind])
			if prev.has_area() and prev.intersection(r).get_area() > 1.0:
				problems.append("%s: chip %s overlaps its neighbour with %s chosen" % [where, c.text, kind])
			prev = r
	# A56 phone check 14 Dec: a dot's card never says its name twice.
	for pair: Array in [["Sekretny rave", "Sekretny rave: Mati zna drogę."], ["Secret rave", "A secret rave: Mati knows the way."], ["Kino", "Kopia filmu."]]:
		var line: String = fm.call("story_line", pair[0], pair[1])
		if line.to_lower().count(str(pair[0]).to_lower()) > 1 or not line.begins_with(str(pair[0])):
			problems.append("%s: a dot's card repeats or loses its name: %s" % [where, line])
	# A chip filters: the side jobs' chip hides the questlines and back.
	fm.call("set_filter", "job")
	if str(fm.get("filter")) != "job":
		problems.append("%s: the side jobs' chip did not filter" % where)
	# UI review 13 Dec (07): with only side jobs shown, no questline dot is left to tap.
	if not (fm.call("_stories") as Dictionary).get("at", PackedVector2Array()).is_empty():
		problems.append("%s: the side jobs' chip leaves questline dots tappable" % where)
	fm.call("set_filter", "")
	# (26) apply_look keeps the switch's own state in step.
	fm.call("apply_look", true, false)
	if not bool(fm.get("night_look")):
		problems.append("%s: apply_look(night) left the switch on the light look" % where)
	fm.call("apply_look", false, false)
	# (05) a hold on the place card or a control never starts the jump.
	for k in ["chips", "tabs"]:
		if rs.has(k) and not bool(fm.call("_over_ui", (rs[k] as Rect2).get_center())):
			problems.append("%s: a press on %s is not kept from the map (hold / wheel)" % [where, k])
	if not rs.has("badge") or (fm.get("_badge") as Label).text != "1":
		problems.append("%s: no NEW badge on QUESTS for the questline that invited (%s)" % [where, rs.has("badge")])
	elif rs.has("quests") and ((rs["badge"] as Rect2).position.x < (rs["quests"] as Rect2).position.x - 0.5 \
			or (rs["badge"] as Rect2).end.x > (rs["quests"] as Rect2).end.x + 0.5 or not (rs["badge"] as Rect2).intersects(rs["quests"])):
		problems.append("%s: the NEW badge reaches out of the ZADANIA tab (review 12)" % where)
	var keys := rs.keys()
	for i in keys.size():
		for j in range(i + 1, keys.size()):
			if "badge" in [keys[i], keys[j]] or ("tabs" in [keys[i], keys[j]] and ("quests" in [keys[i], keys[j]] or "map_tab" in [keys[i], keys[j]])):
				continue
			if (rs[keys[i]] as Rect2).intersects(rs[keys[j]]):
				problems.append("%s: %s and %s overlap" % [where, keys[i], keys[j]])
	_check_fonts(fm, where, pt)
	# A tap on NEXT (the main line's next step) looks at its place.
	(fm.get("_next") as Button).pressed.emit()
	if fm.centre.distance_to(Vector2(300.0, -200.0)) > 1.0:
		problems.append("%s: a tap on NEXT did not look at its place (%s)" % [where, fm.centre])
	await _check_play_now(hud, fm, where, pt, safe)
	await _check_map_track(hud, fm, where, pt, safe)
	await _check_quests_screen(fm, where, pt, safe)
	await _check_map_coach(fm, where, pt, safe)
	_check_map_zoom(fm, where, pt, safe)
	# A one-finger pan of 100 px moves the map 100 px; a pinch to twice the span doubles the zoom.
	var c0: Vector2 = fm.centre
	var ppm0: float = fm.ppm
	var mid: Vector2 = fm.get_viewport().get_visible_rect().size * 0.5
	var ev := func(e: InputEvent) -> void: fm._input(e)
	var touch := func(i: int, at: Vector2, down: bool) -> InputEventScreenTouch:
		var e := InputEventScreenTouch.new()
		e.index = i
		e.position = at
		e.pressed = down
		return e
	var drag := func(i: int, at: Vector2) -> InputEventScreenDrag:
		var e := InputEventScreenDrag.new()
		e.index = i
		e.position = at
		return e
	ev.call(touch.call(0, mid, true))
	var pan_start := mid + Vector2(20.0 * pt, 0.0)
	ev.call(drag.call(0, pan_start))
	var pan_centre: Vector2 = fm.centre
	ev.call(drag.call(0, pan_start + Vector2(100.0, 0.0)))
	ev.call(touch.call(0, pan_start + Vector2(100.0, 0.0), false))
	var moved: float = (pan_centre - fm.centre).x * ppm0
	if absf(moved - 100.0) > 1.0:
		problems.append("%s: a 100 px pan moved the map %.1f px" % [where, moved])
	# iPhone 14 Dec: zoomed in, a pan stops at the city's edge (no band of off-map colour).
	fm.ppm = float(fm.call("_ppm_max"))
	var bnd: Rect2 = fm.get("bounds")
	for far in [bnd.end + Vector2(5000.0, 5000.0), bnd.position - Vector2(5000.0, 5000.0)]:
		fm.centre = far
		fm.call("_place")
		var vw: Vector2 = fm.call("_view")
		var view_m := Rect2(fm.to_map(Vector2.ZERO), vw / fm.ppm)
		if not bnd.grow(1.0).encloses(view_m):
			problems.append("%s: a pan past the city shows off-map ground (view %s, city %s)" % [where, view_m, bnd])
	# The clock pill's words keep air from its right edge.
	var ck := fm.get("_clock_btn") as Button
	if ck.get_global_rect().end.x - fm._clock_label.get_global_rect().end.x < 12.0 * pt - 1.0:
		problems.append("%s: the clock's words touch its pill's edge" % where)
	fm.ppm = ppm0
	fm.centre = c0
	ev.call(touch.call(0, mid - Vector2(50.0, 0.0), true))
	ev.call(touch.call(1, mid + Vector2(50.0, 0.0), true))
	ev.call(drag.call(1, mid + Vector2(150.0, 0.0)))
	ev.call(touch.call(0, mid, false))
	ev.call(touch.call(1, mid, false))
	if fm.ppm <= ppm0 * 1.5:
		problems.append("%s: a pinch to twice the span zoomed %.2f×" % [where, fm.ppm / ppm0])
	(fm.get("_close") as Button).pressed.emit()
	await process_frame
	if fm.visible or hud.full_map_open():
		problems.append("%s: the ✕ did not close it" % where)
	await _check_map_hold(hud, where)
	if verbose:
		print("  %s: ✕ %s, QUESTS %s, NEXT %s; pan %.0f px, pinch %.2f×" % [where, _pts(rs.get("close", Rect2()), pt),
				_pts(rs.get("quests", Rect2()), pt), _pts(rs.get("next", Rect2()), pt), moved, fm.ppm / ppm0])
	return 1


func _check_mac_map_zoom() -> void:
	var forced := Hud.MacMode.forced
	Hud.MacMode.forced = 1
	var vp := SubViewport.new()
	vp.size = Vector2i(1512, 982)
	vp.disable_3d = true
	root.add_child(vp)
	var hud := Hud.new()
	vp.add_child(hud)
	await hud.setup_minimap({"areas": [], "roads": [], "bounds": [-900.0, -600.0, 900.0, 600.0]})
	hud.open_full_map(Vector2.ZERO, 0.0, PackedVector2Array())
	await process_frame
	_check_map_zoom(hud.full_map, "1512x982 Mac full map", hud.pt, hud.safe_rect())
	vp.free()
	Hud.MacMode.forced = forced


func _check_map_zoom(fm: Control, where: String, pt: float, safe: Rect2) -> void:
	var vp := fm.get_viewport()
	var ppm0: float = fm.ppm
	var c0: Vector2 = fm.centre
	var lo: float = fm._ppm_min()
	var hi: float = fm._ppm_max()
	var mid_ppm := sqrt(lo * hi)
	for key: Key in [KEY_EQUAL, KEY_PLUS, KEY_MINUS, KEY_KP_ADD, KEY_KP_SUBTRACT]:
		fm.ppm = mid_ppm
		var ev := InputEventKey.new()
		ev.keycode = key
		ev.pressed = true
		vp.push_input(ev, true)
		var ratio := 1.0 / 1.15 if key in [KEY_MINUS, KEY_KP_SUBTRACT] else 1.15
		if not is_equal_approx(fm.ppm, mid_ppm * ratio) or not fm.centre.is_equal_approx(c0):
			problems.append("%s: %s does not zoom by %.3fx about the centre" % [where, OS.get_keycode_string(key), ratio])
	fm._say(["Za daleko. Przybliż mapę.", "Too far away. Zoom in on the map."])
	var rs: Dictionary = fm.rects()
	for k in ["zoom_in", "zoom_out"]:
		if not rs.has(k):
			problems.append("%s: no %s button" % [where, k])
			continue
		var r: Rect2 = rs[k]
		_check_touch(where + " " + k, r, pt, safe)
		if not fm._over_ui(r.get_center()):
			problems.append("%s: %s does not reserve its touch from the map" % [where, k])
		for other in rs:
			if other != k and r.intersects(rs[other]):
				problems.append("%s: %s overlaps %s" % [where, k, other])
		var ratio := 1.15 if k == "zoom_in" else 1.0 / 1.15
		fm.ppm = mid_ppm
		_history_tap(vp, r)
		if not is_equal_approx(fm.ppm, mid_ppm * ratio) or not fm.centre.is_equal_approx(c0):
			problems.append("%s: clicking %s does not zoom about the centre" % [where, k])
		var limit := hi if k == "zoom_in" else lo
		fm.ppm = limit / sqrt(ratio)
		_history_tap(vp, r)
		if not is_equal_approx(fm.ppm, limit):
			problems.append("%s: clicking %s bypassed the zoom limit" % [where, k])
	fm.close_card()
	fm.open_screen()
	fm.ppm = mid_ppm
	var ev := InputEventKey.new()
	ev.keycode = KEY_EQUAL
	ev.pressed = true
	vp.push_input(ev, true)
	if fm.rects().has("zoom_in") or fm.rects().has("zoom_out") or not is_equal_approx(fm.ppm, mid_ppm):
		problems.append("%s: the QUESTS screen still exposes map zoom" % where)
	fm.close_screen()
	fm.ppm = ppm0
	fm.centre = c0
	fm._place()


## What a poster promises is read whole: every kind of mission, the helicopter and a job left half done, on the big
## one in two lines at most and on a small one in one.
func _check_poster_lines(fm: Control, where: String, pt: float) -> void:
	var play: Control = fm._play
	var was: Dictionary = play.offers[1].duplicate()
	var forms: Array = []
	for k: String in play.PlayNow.KINDS:
		forms.append({"kind": k, "stage": 0})
	forms += [{"stage": 1}, {"stage": 2}]
	for form: Dictionary in forms:
		play.offers[1].merge(form.merged({"min": 5}), true)
		for i in [0, 1]:
			play.pick = i
			fm._fit()
			var l := play._cards[1].get_child(1) as Label
			var px := l.get_theme_font_size("font_size")
			var wide := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
			if (l.get_line_count() > maxi(l.max_lines_visible, 1)) if i == 1 else (wide > l.size.x):
				problems.append("%s: the %s poster's line is cut: %s (%.0f of %.0f px)" % [where, "big" if i == 1 else "small", l.text, wide, l.size.x])
			var title := play._cards[1].get_child(0) as Label
			if title.position.y < 0.0:
				problems.append("%s: the poster's words for %s leave its top" % [where, l.text])
		var b: Button = play._start
		var words := b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x
		if words + 8.0 * pt > b.size.x:
			problems.append("%s: %s is cut" % [where, b.text])
	play.offers[1] = was
	play.pick = 0
	fm._fit()


## Nothing of the roof screen leaves the safe area, lies on another part or is too small for a finger; no word is cut.
func _check_roof_screen(g: Node, where: String, pt: float, safe: Rect2) -> void:
	var rs: Dictionary = g.card.ui_rects()
	for k: String in rs:
		if not safe.grow(0.5).encloses(rs[k]):
			problems.append("%s: %s is outside the safe area (%s of %s)" % [where, k, _pts(rs[k], pt), _pts(safe, pt)])
		if not k in ["card", "mirek", "purse"]:
			_check_touch("%s %s" % [where, k], rs[k], pt, safe)
		for other: String in rs:
			if other > k and not "card" in [k, other] and (rs[k] as Rect2).intersection(rs[other]).get_area() > pt * pt:
				problems.append("%s: %s overlaps %s" % [where, k, other])
	if (rs["mirek"] as Rect2).intersects(rs["card"]):
		problems.append("%s: Mirek's words lie on the tray" % where)
	_check_fonts(g.card._roof, where, pt)
	for l: Label in g.card._roof.find_children("*", "Label", true, false):
		if l.is_visible_in_tree() and l.autowrap_mode == TextServer.AUTOWRAP_OFF:
			var wide := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
			if wide > l.size.x + 1.0:
				problems.append("%s: \"%s\" is cut (%.0f of %.0f px)" % [where, l.text, wide, l.size.x])


## One questline's facts as main.gd `_fill_map_list` gives them (quest_book.gd `tabs`).
## PLAY NOW (play_now_panel.gd, F 2026-12-25): up with the longest names, its sheet, cards and buttons are in the
## safe area, a finger wide and clear of the map's own controls, which stand aside; nothing of it shows
## before the first job (`play_now`), under QUESTS or while something runs; a small card tapped becomes the
## big one and a tap on a face on the map does the same; the arrow folds it to a low bar without moving the map
## or its controls (`_check_fold_still`). START closes the map with the offer, a refusal keeps it open and says why.
func _check_play_now(hud: CanvasLayer, fm: Control, where: String, pt: float, safe: Rect2) -> void:
	where += " PLAY NOW"
	var old: Dictionary = fm.book
	var near := Vector2(40.0, 60.0)
	var chairs := Lines.entry("chairs_door", "chairs", Lines.Line.CAR, "Wyścig krzeseł", "Chair race", Vector2(-150.0, 90.0), Color.GOLD)
	var call := Lines.entry("call", "call", Lines.Line.HELI, "Wezwanie", "Rescue call", Vector2.INF, Color.RED, "call")
	var facts := {"car": Vector2(10.0, 20.0), "stories": [_story_fact("rave", near), _story_fact("kino", Vector2(200.0, 100.0))], "entries": [chairs, call]}
	_expect_play(fm, where + " before the first job", false)
	facts["play_now"] = true
	fm.centre = fm.car  # as the map opens
	fm.set_book(facts.duplicate(true))
	# The first receipt opens the map like this: posters that are up already move the map no second time.
	var middle: Vector2 = fm.centre
	var tips: Variant = fm.hints
	fm.first_choice()
	if (fm._note.get_child(0).get_child(0) as Label).text not in ["Wybierz misję albo po prostu jedź. Kebabulo zadzwoni.",
			"Pick a mission, or just drive. Kebabulo will call."]:
		problems.append("%s: the first map does not promise Kebabulo's call" % where)
	if not fm.centre.is_equal_approx(middle):
		problems.append("%s: the first receipt pushes the map twice (%s to %s)" % [where, middle, fm.centre])
	# Its line, the line's ✕ and the faces over it are in place at once, not only after the next tap (seen 2026-12-27).
	var line_was := [fm._note.position, fm._note_close.position, fm._play.free.end]
	await process_frame
	await process_frame
	fm._fit()
	var line_now := [fm._note.position, fm._note_close.position, fm._play.free.end]
	for i in 3:
		if (line_was[i] as Vector2).distance_to(line_now[i]) > 0.5:
			problems.append("%s: the first receipt's line settles only later (%s, then %s)" % [where, line_was, line_now])
			break
	fm.hints = tips
	fm._note_t = 0.0
	_expect_play(fm, where, true)
	var rs: Dictionary = fm.rects()
	for k in ["chips", "my_car", "next"]:
		if not rs.has(k):
			problems.append("%s: the map's own %s is away beside it" % [where, k])
	var mine := ["play_card_0", "play_card_1", "play_card_2", "play_start", "play_fold"]
	for k: String in mine:
		if not rs.has(k):
			problems.append("%s: no %s" % [where, k])
			continue
		_check_touch(where + " " + k, rs[k], pt, safe)
		if not (rs["play_sheet"] as Rect2).grow(0.5).encloses(rs[k]):
			problems.append("%s: %s is out of its sheet" % [where, k])
	if not safe.grow(0.5).encloses(rs["play_sheet"]):
		problems.append("%s: the sheet %s is outside the safe area" % [where, _pts(rs["play_sheet"], pt)])
	for k: String in rs:
		if not k.begins_with("play_") and (rs[k] as Rect2).intersects(rs["play_sheet"]):
			problems.append("%s: the sheet and %s overlap" % [where, k])
	for pair: Array in [["play_card_0", "play_card_1"], ["play_card_1", "play_card_2"], ["play_start", "play_fold"]]:
		if (rs[pair[0]] as Rect2).intersects(rs[pair[1]]):
			problems.append("%s: %s and %s overlap" % [where, pair[0], pair[1]])
	for k: String in ["play_card_1", "play_sheet"]:
		if not bool(fm.call("_over_ui", (rs[k] as Rect2).get_center())):
			problems.append("%s: a press on %s reaches the map" % [where, k])
	for l: Label in fm._play._cards[fm._play.pick].get_children():
		if l.visible and l.get_global_rect().intersects(rs["play_fold"]):
			problems.append("%s: the arrow stands on the poster's words \"%s\"" % [where, l.text])
	if not fm.edge_rect().has_area() or fm.edge_rect().end.x > (rs["play_sheet"] as Rect2).position.x:
		problems.append("%s: the main mission's mark waits under the sheet" % where)
	_check_fonts(fm, where, pt)
	# START's word fits its button.
	for b: Button in [fm._play._start]:
		var words := b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x
		if words + 8.0 * pt > b.size.x:
			problems.append("%s: %s is cut (%.0f of %.0f px)" % [where, b.text, words, b.size.x])
	_check_poster_lines(fm, where, pt)
	var car_x: float = fm.to_screen(fm.car).x
	if car_x > (rs["play_sheet"] as Rect2).position.x - 12.0 * pt:
		problems.append("%s: the car is under the sheet" % where)
	# While Mirek's gift waits (garage.gd), MY CAR says so from the map's first look on, under the posters.
	var lang_was := Lang.code
	for code: String in [Lang.PL, Lang.EN]:
		Lang.set_code(code)
		fm.my_car_gift = func() -> Array: return ["coś na dach, gratis", "something for your roof, free"]
		var gs: Dictionary = fm.rects()
		if not gs.has("my_car") or not str(fm._car_btn.text).contains(" · "):
			problems.append("%s: MY CAR does not say that the gift waits (%s)" % [where, code])
			continue
		_check_touch("%s MY CAR with the gift (%s)" % [where, code], gs["my_car"], pt, safe)
		for k: String in gs:
			if k != "my_car" and (gs[k] as Rect2).intersects(gs["my_car"]):
				problems.append("%s: MY CAR with the gift and %s overlap (%s)" % [where, k, code])
	Lang.set_code(lang_was)
	fm.my_car_gift = Callable()
	fm._fit()
	# Another card.
	var at := -1
	for i in fm._play.offers.size():
		if i > 0 and fm._play.offers[i]["at"] != Vector2.INF:
			at = i
	if at < 0:
		problems.append("%s: no second offer with a place" % where)
		return
	fm._play._cards[at].pressed.emit()
	var route := ["TRASA DO SPIRE", "ROUTE TO THE SPIRE"] if fm._play.chosen_offer()["id"] == "job_chairs" else ["POKAŻ TRASĘ", "SHOW ROUTE"]
	for code: String in [Lang.PL, Lang.EN]:
		Lang.set_code(code)
		fm._fit()
		var button: Button = fm._play._start
		var wide := button.get_theme_font("font").get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size("font_size")).x
		if button.text != Lang.pick(route[0], route[1]) or wide + 8.0 * pt > button.size.x:
			problems.append("%s: the route action is unclear or cut (%s)" % [where, button.text])
	Lang.set_code(lang_was)
	fm._fit()
	var spot: Vector2 = fm.to_screen(fm._play.offers[at]["at"])
	if fm._play.pick != at or spot.x > (fm.rects()["play_sheet"] as Rect2).position.x or spot.x < 0.0:
		problems.append("%s: a tapped card did not show its place (%s)" % [where, spot])
	# Its face on the map: a tap on it chooses, on the map's bare ground it does not.
	var face: Vector2 = (fm._play._face_box(at, fm.to_screen) as Rect2).get_center()
	if fm._play.face_at(face, fm.to_screen) != at or fm._play.face_at(face + Vector2(0.0, -90.0 * pt), fm.to_screen) == at:
		problems.append("%s: the face on the map does not take its tap" % where)
	# Fold and back.
	_check_fold_still(fm, where)
	fm._play._fold.pressed.emit()
	rs = fm.rects()
	if rs.has("play_sheet") or not rs.has("play_bar"):
		problems.append("%s: the arrow did not fold it (%s)" % [where, rs.keys()])
	else:
		# F, 2026-12-26: folded, the missions stay in sight at the edge, and each opens on itself.
		for own: String in ["play_fold", "play_card_0", "play_card_1", "play_card_2"]:
			if not rs.has(own):
				problems.append("%s: folded, no %s" % [where, own])
				continue
			_check_touch(where + " folded " + own, rs[own], pt, safe)
			if not (rs["play_bar"] as Rect2).grow(1.0).encloses(rs[own]):
				problems.append("%s: folded, %s is out of its bar" % [where, own])
			for k: String in rs:
				if k != own and k != "play_bar" and (rs[k] as Rect2).intersects(rs[own]):
					problems.append("%s: folded, %s and %s overlap" % [where, own, k])
		if (rs["play_bar"] as Rect2).size.y > 60.0 * pt:
			problems.append("%s: folded, it still covers %s of the map" % [where, _pts(rs["play_bar"], pt)])
		if fm.edge_rect().intersects(rs["play_bar"]) or fm.edge_rect().intersects(rs["chips"]):
			problems.append("%s: folded, the main mission's mark waits under the bar or the chips" % where)
		_check_fonts(fm, where + " folded", pt)
		var on_map: Vector2 = (fm._play._face_box(at, fm.to_screen) as Rect2).get_center()
		if fm._play.face_at(on_map, fm.to_screen) != at:
			problems.append("%s: folded, the mission's face left the map" % where)
		fm._play._cards[0].pressed.emit()
		if not fm._play.open_up() or fm._play.pick != 0:
			problems.append("%s: a face in the folded bar did not open its mission" % where)
		_check_poster_lines(fm, where + " unfolded by a face", pt)
		fm._play._cards[at].pressed.emit()
		fm._play._fold.pressed.emit()
	fm._play._fold.pressed.emit()
	_expect_play(fm, where + " unfolded", true)
	# The first receipt opens the posters on the car also when the last visit left them folded.
	fm._play._fold.pressed.emit()
	tips = fm.hints
	fm.first_choice()
	if fm.to_screen(fm.car).x > (fm.rects()["play_sheet"] as Rect2).position.x - 12.0 * pt:
		problems.append("%s: the first receipt, folded before: the car is under the posters" % where)
	fm.hints = tips
	fm._note_t = 0.0
	fm._note.visible = false
	fm._fit()
	# No face stands on the car or under the posters, wherever its mission is.
	for near_m: float in [0.0, 30.0, 80.0, 9000.0]:
		var o: Dictionary = fm._play.offers[at]
		var was: Vector2 = o["at"]
		o["at"] = fm.car + Vector2(near_m, 0.0)
		var fb: Rect2 = fm._play._face_box(at, fm.to_screen)
		if fb.get_center().distance_to(fm.to_screen(fm.car)) < fb.size.x * 0.5 + 10.0 * pt or fb.end.x > (fm.rects()["play_sheet"] as Rect2).position.x:
			problems.append("%s: the face of a mission %.0f m away stands on the car or the posters (%s)" % [where, near_m, _pts(fb, pt)])
		o["at"] = was
	fm.open_screen()
	_expect_play(fm, where + " under QUESTS", false)
	fm.close_screen()
	# START: refused, the map stays and says why; else it closes with the offer.
	var got: Array = []
	var jumps: Array[Vector2] = []
	var on_start := func(o: Dictionary) -> void: got.append(o["id"])
	var on_jump := func(point: Vector2) -> void: jumps.append(point)
	fm.play_started.connect(on_start)
	fm.teleport.connect(on_jump)
	fm.can_teleport = func() -> Array: return ["Nie teraz", "Not now"]
	fm._play._start.pressed.emit()
	rs = fm.rects()
	if not got.is_empty() or not fm.visible or not rs.has("note"):
		problems.append("%s: a refused START must keep the map and say why" % where)
	elif (rs["note"] as Rect2).intersects(rs["play_sheet"]) or not safe.grow(0.5).encloses(rs["note"]):
		problems.append("%s: the refusal is under the sheet or out of the safe area" % where)
	fm.can_teleport = Callable()
	fm._play._start.pressed.emit()
	if got != [fm._play.offers[at]["id"]] or fm.visible:
		problems.append("%s: START gave %s, the map open: %s" % [where, got, fm.visible])
	if not jumps.is_empty():
		problems.append("%s: the route button emitted a map jump" % where)
	fm.teleport.disconnect(on_jump)
	fm.play_started.disconnect(on_start)
	# Something runs: nothing on offer.
	hud.open_full_map(Vector2(10.0, 20.0), 0.5, PackedVector2Array())
	facts["now"] = Lines.entry("now", "now", Lines.Line.CAR, "Teraz", "Now", near, Color.WHITE, Lines.NOW)
	fm.set_book(facts)
	_expect_play(fm, where + " while something runs", false)
	fm.set_book(old)
	await process_frame


## F, 2026-12-27 ("why does folding change the whole layout"): the arrow changes the missions' panel alone. After any
## pan or zoom, at the city's edges too, with a coach mark or a line up or none, quick taps on it leave the map, the
## arrow itself and each of the map's own controls exactly where they were.
func _check_fold_still(fm: Control, where: String) -> void:
	var others := func() -> Dictionary:
		var out: Dictionary = (fm.rects() as Dictionary).duplicate()
		for k: String in out.keys():
			if k.begins_with("play_") and k != "play_fold":
				out.erase(k)
		if fm._hold_hint.visible:
			out["hold_hint"] = fm._hold_hint.get_global_rect()
		return out
	var was := [fm.centre, fm.ppm, fm.hints]
	var spots: Array[Vector2] = [fm.car, fm.car + Vector2(130.0, -70.0), fm.bounds.position, fm.bounds.end]
	for up: String in ["", "coach", "note"]:
		fm.hints = Hints.new() if up == "coach" else null
		if up == "coach":
			fm.hints.coach = "map_hold"
		if up == "note":
			fm._say(QuestBook.words("play_first"))
		for spot in spots:
			for zoom: float in [fm._ppm_min(), was[1], fm._ppm_max()]:
				fm.ppm = zoom
				fm.centre = spot
				fm._fit()
				var c: Vector2 = fm.centre
				var before: Dictionary = others.call()
				for tap in 5:  # an odd number: it ends folded
					_history_tap(fm.get_viewport(), fm.rects()["play_fold"])
					var now: Dictionary = others.call()
					if not fm.centre.is_equal_approx(c) or not is_equal_approx(fm.ppm, zoom):
						problems.append("%s: tap %d on the arrow moved the map from %s to %s" % [where, tap + 1, c, fm.centre])
					var moved := PackedStringArray()
					for k: String in before.merged(now):
						var a: Rect2 = before.get(k, Rect2())
						var b: Rect2 = now.get(k, Rect2())
						if a.position.distance_to(b.position) > 0.5 or a.size.distance_to(b.size) > 0.5:
							moved.append("%s %s, now %s" % [k, a, b])
					if not moved.is_empty():
						problems.append("%s: tap %d on the arrow, with \"%s\" up, changed the map's own controls: %s" % [where, tap + 1, up, ", ".join(moved)])
						return
				if fm._play.open_up():
					problems.append("%s: five quick taps on the arrow did not fold the missions" % where)
				fm._play.fold(false)
	fm._note.visible = false
	fm._note_t = 0.0
	fm.centre = was[0]
	fm.ppm = was[1]
	fm.hints = was[2]
	fm._fit()


func _expect_play(fm: Control, where: String, up: bool) -> void:
	if (fm.rects() as Dictionary).has("play_sheet") != up:
		problems.append("%s: the sheet is %s" % [where, "missing" if up else "up"])


static func _story_fact(id: String, at: Vector2, is_new := false) -> Dictionary:
	return {"id": id, "pl": "Sekretny rave pod mostem Poniatowskiego", "en": "The secret rave under Poniatowski Bridge",
			"who": ["Mati", "Mati"], "blurb": ["Bas pod mostem", "Bass under the bridge"], "hello": ["„Wsiadam?”", "\"Can I get in?\""],
			"colour": Color("#b06cff"), "at": at, "open": true, "when": ["", ""], "new": is_new, "can_call": true}


## The QUESTS screen (2026-11-17, quests_screen.gd over the map): with the longest names, its parts
## (‹ MAP, the tabs, the NOW line, the list, the detail and its buttons) inside the safe area and
## clear of each other, every row, tab and button MIN_TOUCH tall, the texts big enough; the tabs in
## order (First steps while they last; questlines, side jobs and rivals always); SHOW ON MAP pins the
## place, closes the screen and the map looks at it, then the item offers STOP TRACKING, which lets
## it go; a NEW questline loses its badge once its detail is seen (`seen`); a request closes the map
## and emits it; a rival's RACE calls them out; a drag on the list picks nothing; ‹ MAP goes back to
## the map; the pad: RB the next tab, D-pad the rows, A the first button; the NOW line's QUIT asks,
## then quits; --quest-pick's `pick_item`.
func _check_quests_screen(fm: Control, where: String, pt: float, safe: Rect2) -> void:
	const L := preload("res://scripts/quest_lines.gd")
	const FS := preload("res://scripts/first_steps.gd")
	where += " QUESTS"
	var e: Array = [
		L.entry("ride", "ride", L.Line.CAR, "Łuber · poproś o kurs", "Łuber · ask for a ride", Vector2.INF,
				Color("#4fd8c4"), "ride"),
		L.entry("garage", "garage", L.Line.CAR, "Warsztat u Mirka", "Mirek's garage", Vector2(400, 300), Color("#5aa0ff")),
		L.entry("k", "kebab", L.Line.CAR, "Kebab · Zakwas I Rożen", "Kebab · Zakwas I Rożen", Vector2(-1800, -2400),
				Color("#ff8a3d")),
		L.entry("s", "sloik", L.Line.CAR, "Słoiki · Dworzec Gdański", "Jars · Dworzec Gdański", Vector2(-2000, -2700),
				Color("#4fd8c4")),
		L.entry("c1", "cassette", L.Line.HELI, "Kaseta · Dach Pałacu Kultury", "Cassette · The Palace roof",
				Vector2(900, -100), Color("#ff5fa2")),
	]
	var steps: Array = []
	for id: String in FS.IDS:
		var nm: Array = FS.name_of(id)
		var en: Dictionary = {"kebab": e[2], "ride": e[0], "garage": e[1]}.get(id, {})
		steps.append({"id": id, "pl": nm[0], "en": nm[1], "done": id == "kebab", "entry": en})
	var chips: Array = []
	for i in 6:
		chips.append({"rung": i, "state": ["won", "open", "open", "open", "open", "locked"][i]})
	var f := {"car": Vector2(10.0, 20.0), "entries": e, "jobs": {"kebab": 3}, "now": {}, "friends": true, "steps": steps,
			"stories": [_story_fact("rave", Vector2(200.0, 100.0), true), _story_fact("boat", Vector2.INF)],
			"rivals": chips, "final": ["Po sześciu wygranych", "locked"], "night": false,
			"districts": [{"name_pl": "Śródmieście Północne", "name_en": "North City Centre", "found": true, "pct": 40},
					{"name_pl": "Śródmieście Południowe", "name_en": "South City Centre", "found": false, "pct": 0}],
			"total": 21, "syrenki": [2, 10], "tapes": [1, 5], "places": [3, 40]}
	var picked: Array = []
	var on_pick := func(x: Dictionary) -> void: picked.append(x)
	fm.quest_picked.connect(on_pick)
	var called: Array = []
	var on_rival := func(r: int) -> void: called.append(r)
	fm.rival_called.connect(on_rival)
	var seen_ids: Array = []
	var on_seen := func(id: String) -> void: seen_ids.append(id)
	fm.seen.connect(on_seen)
	var hud0: CanvasLayer = fm.hud
	var reopen := func() -> void:
		if fm.visible:
			fm.close()
		hud0.open_full_map(Vector2(10.0, 20.0), 0.5, PackedVector2Array())
		fm.set_book(f.duplicate(true), fm.quest_pick)
	reopen.call()
	(fm.get("_quests_btn") as Button).pressed.emit()
	await process_frame
	await process_frame
	var scr: Control = fm.get("_screen")
	if not scr.visible:
		problems.append("%s: the QUESTS button did not open the screen" % where)
		_quests_screen_done(fm, on_pick, on_rival, on_seen)
		return
	var tab_keys: Array = (fm.tabs as Array).map(func(t: Dictionary) -> String: return str(t["key"]))
	if tab_keys != ["stories", "jobs", "rivals", "collection", "steps"]:
		problems.append("%s: the groups are %s (want stories, jobs, rivals, collection, steps)" % [where, tab_keys])
	# Layout B (F, 22 Dec): the groups down the side, the open one with its rows, the sheet.
	await _check_groups(fm, scr, f, where, pt, safe)
	fm.open_screen("steps")
	await process_frame
	await _check_screen_layout(scr, where + " steps", pt, safe)
	# The picked row is in view once the list has settled (shots 2026-11-17: a tab with a wrapped head
	# line opened scrolled past it).
	var row_shown := func(tab: String) -> void:
		for i in 3:
			await process_frame
		var row := scr.find_child("row_%d" % int(scr.pick), true, false) as Control
		var box := (scr.get("_list_scroll") as Control).get_global_rect().grow(1.0)
		if row == null or not box.encloses(row.get_global_rect()):
			problems.append("%s %s: the picked row %d is out of the list's view (%s in %s)" % [where, tab, int(scr.pick),
					_pts(row.get_global_rect(), pt) if row != null else "none", _pts(box, pt)])
	await row_shown.call("steps")
	fm.open_screen("stories")
	await row_shown.call("stories")
	fm.open_screen("steps")
	await row_shown.call("steps again")
	# SHOW ON MAP on the nearest step (the garage): the screen closes, the map looks, the pin is set.
	var list: Array = scr.items()
	if list.is_empty() or str(list[0]["id"]) != "step_garage":
		problems.append("%s: the first step is %s (want the nearest place, the garage)" % [where, list[0]["id"] if not list.is_empty() else "none"])
	else:
		scr.select(0)
		await process_frame
		var map_b := scr.find_child("b_map", true, false) as Button
		if map_b == null:
			problems.append("%s: the garage step has no SHOW ON MAP" % where)
		else:
			map_b.pressed.emit()
			await process_frame
			if scr.visible or not fm.visible or str(fm.quest_pick.get("id", "")) != "garage" or picked.is_empty() \
					or fm.centre.distance_to(Vector2(400, 300)) > 1.0:
				problems.append("%s: SHOW ON MAP did not close the screen, pin the garage and look at it (%s)" % [where, fm.quest_pick.get("id", "")])
			fm.open_screen("", "step_garage")
			await process_frame
			var un := scr.find_child("b_untrack", true, false) as Button
			if un == null:
				problems.append("%s: the tracked step offers no STOP TRACKING" % where)
			else:
				un.pressed.emit()
				await process_frame
				if not (fm.quest_pick as Dictionary).is_empty() or not (picked.back() as Dictionary).is_empty():
					problems.append("%s: STOP TRACKING did not let the pin go" % where)
	# The questlines: the NEW one first; its detail seen, the badge goes.
	fm.open_screen("stories")
	await process_frame
	await _check_screen_layout(scr, where + " stories", pt, safe)
	if str(scr.picked().get("id", "")) != "story_rave" or not "story_rave" in seen_ids:
		problems.append("%s: the NEW questline is not first or not seen (%s, %s)" % [where, scr.picked().get("id", ""), seen_ids])
	if (fm.get("_badge") as Label).visible:
		problems.append("%s: the NEW badge stays once the questline was seen" % where)
	# B23-Q1: a race's invite stands on its RACES row, and looking at that row clears the badge too.
	var quiet: bool = f["stories"][0]["new"]
	f["stories"][0]["new"] = false
	f["stories"][1]["new"] = true
	reopen.call()
	var lit: bool = (fm.get("_badge") as Label).visible
	fm.open_screen("", "race_boat")
	await process_frame
	if not lit or not "race_boat" in seen_ids or (fm.get("_badge") as Label).visible:
		problems.append("%s: the race's NEW badge: lit %s, seen %s, still on %s" % [where, lit, seen_ids, (fm.get("_badge") as Label).visible])
	f["stories"][0]["new"] = quiet
	f["stories"][1]["new"] = false
	reopen.call()
	fm.open_screen("", "story_rave")
	await process_frame
	if scr.find_child("b_map", true, false) == null or scr.find_child("b_start", true, false) == null:
		problems.append("%s: a questline offers no SHOW ON MAP and CALL" % where)
	# Without a home bar the list and the card still end above the glass (2026-12-22).
	var glass := fm.get_viewport().get_visible_rect().end.y
	for k in ["detail", "list"]:
		var part := scr.rects().get(k, Rect2()) as Rect2
		if part.has_area() and part.end.y > glass - 8.0 * pt:
			problems.append("%s: the %s runs to the bottom edge (%s)" % [where, k, part])
	# Side jobs, the collection: laid out the same.
	for k in ["jobs", "collection"]:
		fm.open_screen(k)
		await process_frame
		await _check_screen_layout(scr, where + " " + k, pt, safe)
	# Each Collection tile opens a detail sheet and a real tap on Back returns to the grid.
	var tiles: Array = (scr.find_child("collection_grid", true, false) as Control).get_children()
	var opened := 0
	for ti in tiles.size():
		var item: Dictionary = scr.items()[ti]
		_history_tap(scr.get_viewport(), (tiles[ti] as Button).get_global_rect())
		await process_frame
		await process_frame
		opened += 1
		var sheet := scr.rects().get("detail", Rect2()) as Rect2
		if not sheet.has_area() or not safe.grow(1.0).encloses(sheet) or scr.picked().get("id", "") != item["id"]:
			problems.append("%s: KOLEKCJA tile %s did not open its sheet inside the safe area (%s)" % [where, item["id"], sheet])
		var about := scr.find_child("about", true, false) as Label
		if about != null and about.get_visible_line_count() < about.get_line_count():
			problems.append("%s: KOLEKCJA %s's sheet cuts its words" % [where, item["id"]])
		if item["id"] == "col_districts":
			var facts := scr.find_child("facts", true, false) as GridContainer
			var words: Array[String] = []
			if facts != null:
				for l: Label in facts.get_children():
					words.append(l.text)
			if words != [Lang.pick("Śródmieście Północne", "North City Centre"), "40%",
					Lang.pick("Śródmieście Południowe", "South City Centre"), "?"]:
				problems.append("%s: district detail lost a name, percentage or unknown value (%s)" % [where, words])
		if item["id"] == "col_places" and scr.find_child("b_notebook", true, false) == null:
			problems.append("%s: Places detail lost its Notebook action" % where)
		var back_b := scr.find_child("tile_back", true, false) as Button
		if back_b == null or not back_b.is_visible_in_tree():
			problems.append("%s: KOLEKCJA %s's sheet has no way back to the tiles" % [where, item["id"]])
			fm.open_screen("collection")
		else:
			_history_tap(scr.get_viewport(), back_b.get_global_rect())
			await process_frame
			if not scr.rects().has("grid"):
				problems.append("%s: ‹ KOLEKCJA did not bring the tiles back" % where)
		tiles = (scr.find_child("collection_grid", true, false) as Control).get_children()
	if opened != 4:
		problems.append("%s: exercised %d of four Collection tiles" % [where, opened])
	# PT-84 (Autopilot 14 Dec): the MAPA / ZADANIA / KOLEKCJA switch stands still between the tabs.
	var tab_x: Array = []
	for k in ["", "jobs", "collection"]:
		if k == "":
			fm.close_screen()
		else:
			fm.open_screen(k)
		await process_frame
		tab_x.append((fm.get("_tabs") as Control).position.x)
	if absf(float(tab_x[0]) - float(tab_x[1])) > 1.0 or absf(float(tab_x[0]) - float(tab_x[2])) > 1.0:
		problems.append("%s: the hub's tab switch moves between MAPA, ZADANIA and KOLEKCJA (x %s)" % [where, tab_x])
	# A request (the ride, a side job with no place): emits and closes the map.
	fm.open_screen("jobs")
	await process_frame
	var ride_i := -1
	for i in (scr.items() as Array).size():
		if str(scr.items()[i]["id"]) == "job_ride":
			ride_i = i
	if ride_i < 0:
		problems.append("%s: no ride in the side jobs" % where)
	else:
		scr.select(ride_i)
		await process_frame
		var n0 := picked.size()
		(scr.find_child("b_start", true, false) as Button).pressed.emit()
		await process_frame
		if picked.size() != n0 + 1 or str(picked.back().get("action", "")) != "ride" or fm.visible:
			problems.append("%s: a request did not emit and close the map" % where)
	# A rival's RACE: called out, the map closes.
	reopen.call()
	fm.open_screen("rivals")
	await process_frame
	await _check_screen_layout(scr, where + " rivals", pt, safe)
	# RACES: the boat race's row first (the fixture's boat questline), then the Six: row 3 is rung 2.
	if (scr.items() as Array).is_empty() or str(scr.items()[0]["id"]) != "race_boat":
		problems.append("%s: RACES does not open with the boat race (%s)" % [where, (scr.items() as Array).map(func(x: Dictionary) -> String: return str(x["id"]))])
	scr.select(3)
	await process_frame
	var race := scr.find_child("b_race", true, false) as Button
	if race == null:
		problems.append("%s: an open rival has no RACE" % where)
	else:
		race.pressed.emit()
		await process_frame
		if called != [2] or fm.visible:
			problems.append("%s: RACE did not call the rival out and close the map (%s)" % [where, called])
	# A finger dragged on the list picks nothing; ‹ MAP goes back to the map.
	reopen.call()
	fm.open_screen("rivals")
	await process_frame
	var p0: int = scr.pick
	var row := scr.find_child("row_4", true, false) as Button
	if row != null:
		for i in 3:
			await process_frame  # the list settles on its pick (quests_screen.gd `_show_later`)
		(scr.get("_list_scroll") as ScrollContainer).ensure_control_visible(row)  # the finger lands on a row in view
		await process_frame
		var lr := row.get_global_rect()
		scr.touch(_touch_ev(0, lr.get_center(), true))
		var d := InputEventScreenDrag.new()
		d.index = 0
		d.position = lr.get_center() + Vector2(0.0, 40.0 * pt)
		d.relative = Vector2(0.0, 40.0 * pt)
		scr.touch(d)
		row.pressed.emit()
		scr.touch(_touch_ev(0, d.position, false))
		if scr.pick != p0:
			problems.append("%s: the end of a drag on the list picked a row" % where)
		scr.touch(_touch_ev(0, Vector2.ZERO, true))  # a fresh touch: no drag any more
		scr.touch(_touch_ev(0, Vector2.ZERO, false))
	if scr.hub():
		(fm.find_child("tab_map", true, false) as Button).pressed.emit()  # v3: the header's MAPA tab
	else:
		(scr.find_child("back", true, false) as Button).pressed.emit()
	await process_frame
	if scr.visible or not fm.visible:
		problems.append("%s: ‹ MAP / the MAPA tab did not go back to the map" % where)
	# The pad: Y opens QUESTS, RB the next tab, D-pad down the next row, A its first button.
	hud_pad(true)
	_pad_press(fm, JOY_BUTTON_Y)
	await process_frame
	if not scr.visible:
		problems.append("%s: pad Y did not open QUESTS" % where)
	else:
		var t0: String = scr.tab
		_pad_press(fm, JOY_BUTTON_RIGHT_SHOULDER)
		if scr.tab == t0:
			problems.append("%s: pad RB did not go to the next tab" % where)
		fm.open_screen("rivals")
		await process_frame
		scr.select(1)
		_pad_press(fm, JOY_BUTTON_DPAD_DOWN)
		if scr.pick != 2:
			problems.append("%s: pad down did not pick the next row (%d)" % [where, scr.pick])
		_pad_press(fm, JOY_BUTTON_A)
		await process_frame
		if called.size() != 2 or int(called.back()) != 1:
			problems.append("%s: pad A did not press the picked rival's RACE (%s)" % [where, called])
		# R17-G1: a CALL from QUESTS asks main with the map already closed (the open map blocks the start)
		reopen.call()
		fm.open_screen()
		await process_frame
		var open_at_ask := [true]
		var on_ask := func(_e: Dictionary) -> void: open_at_ask[0] = fm.visible
		fm.quest_picked.connect(on_ask)
		fm._on_acted("call", {"id": "story_x", "action": "story", "story": "x"})
		fm.quest_picked.disconnect(on_ask)
		if open_at_ask[0]:
			problems.append("%s: a QUESTS request reached main while the map was still open" % where)
		# K17-2/3: RB into KOLEKCJA moves the hub header with it, and A opens the picked tile.
		reopen.call()  # the rival's RACE closed the map
		fm.open_screen("rivals")
		await process_frame
		for _k in 8:  # the hub's tab order is its own: step RB until KOLEKCJA
			if scr.tab == "collection":
				break
			_pad_press(fm, JOY_BUTTON_RIGHT_SHOULDER)
		await process_frame
		if scr.tab != "collection" or fm._hub_tab != "collection":
			problems.append("%s: pad RB into KOLEKCJA left the header on %s (tab %s)" % [where, fm._hub_tab, scr.tab])
		scr.select(0)
		_pad_press(fm, JOY_BUTTON_A)
		await process_frame
		if scr.coll_open != 0:
			problems.append("%s: pad A did not open the picked KOLEKCJA tile (%d)" % [where, scr.coll_open])
		_pad_press(fm, JOY_BUTTON_DPAD_DOWN)
		if scr.coll_open != 1:
			problems.append("IN-05 down on an open detail must show the next Collection tile")
		_pad_press(fm, JOY_BUTTON_B)
		if scr.coll_open != -1 or not scr.visible or not fm.visible:
			problems.append("IN-05 B on a Collection detail must go back to the grid")
		_pad_press(fm, JOY_BUTTON_B)
		if scr.visible or not fm.visible:
			problems.append("IN-05 a second B must return to the map")
		fm.open_screen("collection")
		scr.select(0)
		_pad_press(fm, JOY_BUTTON_A)
		_pad_press(fm, JOY_BUTTON_RIGHT_SHOULDER)
		_pad_press(fm, JOY_BUTTON_LEFT_SHOULDER)
		if scr.tab != "collection" or scr.coll_open != -1:
			problems.append("IN-05 changing tabs must return to Collection on its grid")
		scr.select(0)
		_pad_press(fm, JOY_BUTTON_A)
		fm.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		if scr.coll_open != -1 or not scr.visible or not fm.visible:
			problems.append("IN-05 Android Back on a Collection detail must keep the grid open")
	hud_pad(false)
	# The quest under way: the NOW line, QUIT tapped twice closes the map and emits quit_quest.
	var now := L.entry("now", "now", L.Line.CAR, "Teraz · zlecenie na czasie", "Now · on-trend job", Vector2(-600, 200),
			Color("#ff7ac8"), L.NOW)
	f["now"] = now
	f["entries"] = [now]
	fm.quit_what = ["Sekretny rave", "Secret rave"]
	reopen.call()
	fm.open_screen()
	await process_frame
	await _check_screen_layout(scr, where + " now", pt, safe)
	var quits: Array = []
	var on_quit := func() -> void: quits.append(1)
	fm.quit_quest.connect(on_quit)
	var qb := scr.find_child("quit_quest", true, false) as Button
	if qb == null or not scr.rects().has("now"):
		problems.append("%s: no NOW line with QUIT while a quest runs" % where)
	else:
		var nm := scr.find_child("now_map", true, false) as Button
		if nm != null:
			nm.pressed.emit()
			await process_frame
			if scr.visible or fm.centre.distance_to(Vector2(-600, 200)) > 1.0:
				problems.append("%s: the NOW line's SHOW did not look at the target" % where)
			fm.open_screen()
			await process_frame
			qb = scr.find_child("quit_quest", true, false) as Button
		qb.pressed.emit()
		await process_frame
		if not quits.is_empty() or not fm.visible:
			problems.append("%s: one tap on QUIT already quit" % where)
		qb = scr.find_child("quit_quest", true, false) as Button
		# UI-F16: the armed QUIT stays the danger look; gold means "press this" (design system v2).
		if qb != null and (qb.get_theme_stylebox("normal") as StyleBoxFlat).bg_color.is_equal_approx(UiKit.GOLD):
			problems.append("%s: the armed QUIT turned into the gold primary" % where)
		if qb != null:
			qb.pressed.emit()
		await process_frame
		if quits.size() != 1 or fm.visible:
			problems.append("%s: the second tap on QUIT did not quit and close the map" % where)
	hud_pad(true)
	reopen.call()
	fm.open_screen()
	await process_frame
	await _check_screen_layout(scr, where + " now with pad", pt, safe)
	var pad_quit := scr.find_child("quit_quest", true, false) as Button
	if pad_quit == null or not pad_quit.text.begins_with(scr.Gamepad.key("y")):
		problems.append("%s MENU-04: the QUIT button needs its Y hint" % where)
	if not scr.pad(JOY_BUTTON_Y) or quits.size() != 1 or not fm.visible:
		problems.append("%s MENU-04: the first Y should arm QUIT" % where)
	if not scr.pad(JOY_BUTTON_Y) or quits.size() != 2 or fm.visible:
		problems.append("%s MENU-04: the second Y should quit and close the map" % where)
	fm.quit_what = []
	scr.quit_what = []
	if scr.pad(JOY_BUTTON_Y):
		problems.append("%s MENU-04: Y should be free without a quest to quit" % where)
	hud_pad(false)
	fm.quit_quest.disconnect(on_quit)
	fm.quit_what = []
	f["now"] = {}
	f["entries"] = e
	# --quest-pick=N: item N's first button, as a tap would (the friends' item 0, the NEW rave: pinned).
	reopen.call()
	fm.pick_item(0)
	await process_frame
	if str(fm.quest_pick.get("id", "")) != "start_rave":
		problems.append("%s: pick_item(0) did not pin the rave's start (%s)" % [where, fm.quest_pick.get("id", "")])
	fm.quest_pick = {}
	_quests_screen_done(fm, on_pick, on_rival, on_seen)
	if not fm.visible:
		hud0.open_full_map(Vector2(10.0, 20.0), 0.5, PackedVector2Array())
	await process_frame


func _quests_screen_done(fm: Control, on_pick: Callable, on_rival: Callable, on_seen: Callable) -> void:
	fm.quest_picked.disconnect(on_pick)
	fm.rival_called.disconnect(on_rival)
	fm.seen.disconnect(on_seen)
	fm.set_book({})
	fm.close_screen()


## The QUESTS menu's groups (F 2026-12-22, layout B): every group is in view on every phone, a quest's NOW
## line included, a tap opens it with its picked row in view, and the screen opens on the game's next step.
func _check_groups(fm: Control, scr: Control, f: Dictionary, where: String, pt: float, safe: Rect2) -> void:
	var rail := scr.get("_rail") as Control
	var box := (scr.get("_rail_scroll") as Control).get_global_rect().grow(1.0)
	var keys: Array[String] = []
	for b: Button in rail.get_children():
		_check_touch("%s %s" % [where, b.name], b.get_global_rect(), pt, safe)
		if not box.encloses(b.get_global_rect()):
			problems.append("%s: the group %s is out of view" % [where, b.name])
		keys.append(String(b.name).trim_prefix("tab_"))
	if "collection" in keys or keys.size() != (fm.tabs as Array).size() - 1:
		problems.append("%s: the groups down the side are %s" % [where, keys])
	for key in keys:
		_history_tap(scr.get_viewport(), (rail.get_node("tab_" + key) as Control).get_global_rect())
		for i in 4:
			await process_frame
		var row := scr.find_child("row_%d" % int(scr.pick), true, false) as Control
		var list := (scr.get("_list_scroll") as Control).get_global_rect().grow(1.0)
		if scr.tab != key or row == null or not list.encloses(row.get_global_rect()):
			problems.append("%s: the %s button did not open its group with a row in view" % [where, key])
		await _check_screen_layout(scr, where + " group " + key, pt, safe)
	# What Pause and the map name as next is the row the menu opens on, and the only one marked.
	fm.next_step = {"kind": "garage", "id": "garage", "title": ["Warsztat", "Garage"], "line": ["Warsztat", "Garage"], "entry": {}, "colour": UiKit.GOLD}
	fm.set_book(f.duplicate(true), fm.quest_pick)
	scr.tab = ""
	fm.open_screen()
	await process_frame
	var marks := scr.find_children("next", "Label", true, false).filter(func(l: Node) -> bool: return not l.is_queued_for_deletion())
	if str(scr.picked().get("id", "")) != "job_garage" or marks.size() != 1:
		problems.append("%s: with the garage next QUESTS opens on %s with %d NEXT marks" % [where, scr.picked().get("id", ""), marks.size()])
	fm.next_step = {}
	fm.set_book(f.duplicate(true), fm.quest_pick)
	scr.tab = ""


## The QUESTS screen's layout on the tab shown: its parts inside the safe area and clear of each
## other (the detail's buttons inside the detail), MIN_TOUCH targets, the fonts.
func _check_screen_layout(scr: Control, where: String, pt: float, safe: Rect2) -> void:
	await process_frame
	var rs: Dictionary = scr.rects()
	# Map hub v3 (F 14 Dec): the screen is a tab of the map's hub, under its header: the way back
	# is the header's MAPA tab, ZADANIA a list and its sheet, KOLEKCJA a grid of tiles.
	var hubbed: bool = scr.hub()
	var need := ["back", "tabs", "list", "detail"]
	if hubbed:
		need = ["grid"] if scr.tab == "collection" else ["rail", "list", "detail"]
	for k in need:
		if not rs.has(k):
			problems.append("%s: no %s" % [where, k])
			return
	if hubbed:
		var fm := scr.get_parent() as Control
		var fr: Dictionary = fm.rects()
		_check_touch(where + " MAPA tab", fr["map_tab"], pt, safe)
		for k in rs:
			for h in ["tabs", "close", "clock"]:
				if (rs[k] as Rect2).intersects(fr[h]):
					problems.append("%s: the %s runs under the hub's %s" % [where, k, h])
		for h in ["tabs", "close"]:
			var hn := fm.get_node(NodePath(str(fm.get("_" + h).name))) as Control
			if hn.get_index() < scr.get_index():
				problems.append("%s: the hub's %s is drawn under the screen" % [where, h])
	else:
		_check_touch(where + " back", rs["back"], pt, safe)
	for k in rs:
		if not safe.grow(0.5).encloses(rs[k]):
			problems.append("%s: the %s %s is outside the safe area %s" % [where, k, _pts(rs[k], pt), _pts(safe, pt)])
		if str(k).begins_with("b_"):
			_check_touch(where + " " + str(k), rs[k], pt, safe)
			if not (rs["detail"] as Rect2).grow(0.5).encloses(rs[k]):
				problems.append("%s: the button %s is outside the detail" % [where, k])
	var parts := ["back", "tabs", "rail", "list", "detail", "now", "grid"]
	for i in parts.size():
		for j in range(i + 1, parts.size()):
			if rs.has(parts[i]) and rs.has(parts[j]) and (rs[parts[i]] as Rect2).intersects(rs[parts[j]]):
				problems.append("%s: %s and %s overlap" % [where, parts[i], parts[j]])
	for b: Button in scr.find_children("row_*", "Button", true, false) + scr.find_children("tab_*", "Button", true, false):
		if b.get_global_rect().size.y < MIN_TOUCH * pt - 0.5:
			problems.append("%s: %s is %.0f pt tall (< %d)" % [where, b.name, b.get_global_rect().size.y / pt, MIN_TOUCH])
	_check_fonts(scr, where, pt)


static func _touch_ev(i: int, at: Vector2, down: bool) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = at
	e.pressed = down
	return e


## G12b: a gamepad button press through the full map's input (as the pad sends it).
func _pad_press(fm: Control, button: JoyButton) -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	ev.pressed = true
	fm._input(ev)


## G12b: makes the pad (or a finger) the last input used (gamepad.gd `in_use`).
func hud_pad(on: bool) -> void:
	const Pad := preload("res://scripts/gamepad.gd")
	if on:
		var ev := InputEventJoypadButton.new()
		ev.button_index = JOY_BUTTON_LEFT_SHOULDER
		ev.pressed = true
		Pad.note(ev)
	else:
		Pad.note(InputEventScreenTouch.new())


## F's ask (2026-10-31): the full map's hold to teleport. Held HOLD_S still, it emits `teleport`
## once with the map point under the finger and closes; let go early, dragged past the slop or
## joined by a second finger, nothing; refused (can_teleport gives a reason), no ring and the note
## card shows, inside the safe area and clear of the other cards.
func _check_map_hold(hud: CanvasLayer, where: String) -> int:
	var fm: Control = hud.full_map
	var pt: float = hud.pt
	var safe: Rect2 = hud.safe_rect()
	var got: Array[Vector2] = []
	var on_jump := func(p: Vector2) -> void: got.append(p)
	fm.teleport.connect(on_jump)
	var mid: Vector2 = fm.get_viewport().get_visible_rect().size * 0.5 + Vector2(0.0, 30.0 * pt)
	var touch := func(i: int, at: Vector2, down: bool, canceled := false) -> void:
		var e := InputEventScreenTouch.new()
		e.index = i
		e.position = at
		e.pressed = down
		e.canceled = canceled
		fm._input(e)
	var hold := func(seconds: float) -> void:
		var t := 0.0
		while t < seconds and fm.visible:
			fm._process(0.05)
			t += 0.05
	var cases := [["let go early", 0.3, "early"], ["dragged", 1.0, "drag"], ["two fingers", 1.0, "two"],
			["refused", 1.0, "refused"], ["held", 1.0, "held"], ["finger drifts", 1.0, "drift"], ["C07 MY CAR held", 1.0, "car"],
			["MAC-5 interrupted hold", 1.0, "focus"], ["MAC-5 interrupted pinch", 1.0, "pause"]]
	for c: Array in cases:
		hud.open_full_map(Vector2(10.0, 20.0), 0.5, PackedVector2Array())
		await process_frame
		got.clear()
		var why: Array = ["Nie teraz", "Not now"] if c[2] == "refused" else []
		fm.can_teleport = func() -> Array: return why
		var at := mid
		if c[2] == "car":
			fm.show_span(200.0)
			var button: Button = fm._car_btn
			at = button.get_global_rect().get_center()
			if not button.visible or not fm.on_map(fm.to_map(at)):
				problems.append("%s hold C07: MY CAR is not over a teleportable spot" % where)
		var want: Vector2 = fm.to_map(at)
		touch.call(0, at, true)
		if c[2] in ["drag", "drift"]:
			var d := InputEventScreenDrag.new()
			d.index = 0
			d.position = mid + Vector2((30.0 if c[2] == "drag" else 10.0) * pt, 0.0)
			var before: Vector2 = fm.centre
			fm._input(d)
			if c[2] == "drag":
				d.position += Vector2(20.0 * pt, 0.0)
				fm._input(d)
				if not fm.centre.is_equal_approx(before - Vector2(20.0 * pt / fm.ppm, 0.0)):
					problems.append("%s MENU-07: a pan jumped when leaving hold slop" % where)
		elif c[2] == "two":
			touch.call(1, mid + Vector2(80.0 * pt, 0.0), true)
		elif c[2] == "focus":
			fm.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		elif c[2] == "pause":
			touch.call(1, mid + Vector2(80.0 * pt, 0.0), true)
			fm.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
			if not fm._touches.is_empty() or fm._pinch != 0.0 or fm._tap_at != Vector2.INF:
				problems.append("%s MAC-5: map pinch survived interruption" % where)
		hold.call(float(c[1]))
		if c[2] == "refused":
			var rs: Dictionary = fm.rects()
			if not rs.has("note"):
				problems.append("%s hold %s: no note card" % [where, c[0]])
			else:
				if not safe.grow(0.5).encloses(rs["note"]):
					problems.append("%s hold: the note %s is outside the safe area" % [where, _pts(rs["note"], pt)])
				for k in rs:
					if k != "note" and k != "note_close" and (rs[k] as Rect2).intersects(rs["note"]):
						problems.append("%s hold: the note and %s overlap" % [where, k])
		touch.call(0, at, false)
		touch.call(1, mid, false)
		var want_n := 1 if c[2] in ["held", "drift"] else 0
		if got.size() != want_n:
			problems.append("%s hold %s: teleport emitted %d times (want %d)" % [where, c[0], got.size(), want_n])
		elif want_n == 1:
			if got[0].distance_to(want) > 0.5:
				problems.append("%s MENU-07 hold: teleported to %s, the finger began over %s" % [where, got[0], want])
			if fm.visible:
				problems.append("%s hold: the map stayed open after the teleport" % where)
		if fm.visible:
			fm.close()
		await process_frame
	# Code review 13 Dec: MY CAR with a reason keeps the map open and says it; without one it closes and opens the car.
	var opened := [0]
	fm.my_car.connect(func() -> void: opened[0] += 1)
	hud.open_full_map(Vector2(10.0, 20.0), 0.5, PackedVector2Array())
	await process_frame
	fm.my_car_block = func() -> Array: return ["Najpierw dokończ wyścig", "Finish the drag first"]
	fm._car_btn.pressed.emit()
	if not fm.visible or opened[0] != 0 or not fm._note.visible:
		problems.append("%s MY CAR refused: the map must stay open with the note and no car card (open %s, opened %d)" % [where, fm.visible, opened[0]])
	var blank := Vector2(safe.position.x + 40.0 * pt, safe.get_center().y)
	for canceled: bool in [true, false]:
		touch.call(0, blank, true)
		touch.call(0, blank, false, canceled)
		if fm._note.visible != canceled or not fm._touches.is_empty() or fm._hold_index >= 0:
			problems.append("%s: map release with canceled = %s did not handle the note or clear the hold" % [where, canceled])
	fm.my_car_block = Callable()
	fm._car_btn.pressed.emit()
	if fm.visible or opened[0] != 1:
		problems.append("%s MY CAR allowed: the map closes and the car card is asked for" % where)
	fm.teleport.disconnect(on_jump)
	fm.can_teleport = Callable()
	return 1


## An ordinary photo without a file must report a failure in either language.
func _check_photo_save_words() -> void:
	var failed := Fotka.saved_words("")
	var saved := Fotka.saved_words("user://photo.png")
	for i in 2:
		if str(failed[i]).is_empty() or failed[i] == saved[i]:
			problems.append("MOB-03: Photo Mode claims success without a saved path")


## Loop MW-6: Fotka open (the HUD hidden): its buttons 44 pt and inside the safe area, nothing
## overlapping, the texts big enough; closed, nothing of it shows and the HUD is back.
func _check_fotka(vp: SubViewport, hud: CanvasLayer, tag: String) -> int:
	var pt: float = hud.pt
	var safe: Rect2 = hud.safe_rect()
	var f: Fotka = Fotka.new()
	f.hud = hud
	f.pt = pt
	f.safe = safe
	vp.add_child(f)
	f.open(Vector3.ZERO, 45.0, 40.0, 110.0)
	await process_frame
	await process_frame
	var where := "%s fotka" % tag
	if hud.visible:
		problems.append("%s: the HUD still shows" % where)
	var rects: Dictionary = f.ui_rects()
	for k: String in ["fotka_close", "fotka_shutter", "fotka_zoom_in", "fotka_zoom_out", "fotka_hint"]:
		if not rects.has(k):
			problems.append("%s: no %s" % [where, k])
	var names := rects.keys()
	for a in names.size():
		var ra: Rect2 = rects[names[a]]
		if str(names[a]) != "fotka_hint":
			_check_touch("%s %s" % [where, names[a]], ra, pt, safe)
		elif not safe.grow(0.5).encloses(ra):
			problems.append("%s: the hint %s is outside the safe area" % [where, _pts(ra, pt)])
		for b in range(a + 1, names.size()):
			var rb: Rect2 = rects[names[b]]
			if ra.intersection(rb).get_area() > pt * pt:
				problems.append("%s: %s %s overlaps %s %s" % [where, names[a], _pts(ra, pt), names[b], _pts(rb, pt)])
	_check_fonts(f.layer, where, pt)
	if verbose:
		var parts := PackedStringArray()
		for k in rects:
			parts.append("%s %s" % [k, _pts(rects[k], pt)])
		print("  %s: %s" % [where, " · ".join(parts)])
	f.close()
	if f.layer.visible or not hud.visible:
		problems.append("%s: closing left its layer up or the HUD hidden" % where)
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	var back := InputEventJoypadButton.new()
	back.button_index = JOY_BUTTON_BACK
	back.pressed = true
	for event: InputEvent in [escape, back]:
		f.open(Vector3.ZERO, 45.0, 40.0, 110.0)
		vp.push_input(event, true)
		if f.is_open() or f.layer.visible or not hud.visible:
			problems.append("%s MAC-2: %s failed to close PHOTO and restore the HUD" % [where, event.as_text()])
			f.close()
	f.queue_free()
	return 1


## The garage loop: the paint card open (the swatches, the action, WYJAZD), in three states (the
## paint on the car, one to buy, one short of money, the gold one locked): every button 44 pt and
## inside the safe area, the card inside it unshrunk, no two buttons overlapping, the texts big
## enough; WYJAZD closes it.
func _check_garage(vp: SubViewport, hud: CanvasLayer, tag: String) -> int:
	var pt: float = hud.pt
	var safe: Rect2 = hud.safe_rect()
	var w: Node = Wallet.new()
	w.persistent = false
	w.zl = 12345
	vp.add_child(w)
	var d: Node = Dialogue.new()
	vp.add_child(d)
	var g: Node = Garage.new()
	g.wallet = w
	g.hud = hud
	g.dialogue = d
	g.eggs_found = func() -> int: return 2
	vp.add_child(g)
	var pause := PauseReasons.new(self)
	g.opened.connect(pause.hold.bind(PauseReasons.GARAGE))
	g.closed.connect(pause.release.bind(PauseReasons.GARAGE))
	g.open_card()
	var map_taps := [false]
	var map_pressed := func() -> void: map_taps[0] = true
	hud.map_pressed.connect(map_pressed)
	var screen := Vector2(vp.size)
	var steer := Vector2(screen.x * (0.75 if hud.left_handed else 0.25), screen.y * 0.75)
	var minimap: Vector2 = hud._minimap.get_global_rect().get_center()
	_press(hud, 1, steer, true)
	_slide(hud, 1, steer + Vector2(45, 0))
	if hud.stick_active() or hud.stick != Vector2.ZERO or hud.arrows() != 0:
		problems.append("%s garage card: a touch steered the car under the pause" % tag)
	_press(hud, 1, steer, false)
	_press(hud, 2, minimap, true)
	_press(hud, 2, minimap, false)
	# Screens v3: the card stands alone, the minimap hides under it and takes no tap; the map comes
	# over the card by M or the pad's map button (check_pause B2).
	if map_taps[0]:
		problems.append("%s garage card: a tap where the hidden minimap sits opened the map" % tag)
	hud.map_pressed.disconnect(map_pressed)
	var states := 0
	var lang_was := Lang.code
	g.close_card()
	for code: String in [Lang.PL, Lang.EN]:
		Lang.set_code(code)
		for how: String in ["garage", "mine"]:
			w.zl = 12345
			w.car = "hatch"
			w.cars = {"bolonez": 1, "tt": 1}
			w.paints = {"black": 1}
			w.tune = {}
			w.keep.clear()
			g.open_card(g.GarageCard.HUB, how)
			await process_frame
			await process_frame
			var where := "%s %s (%s)" % [tag, how, code]
			_check_room_layout(g, where + " hub", pt, safe)
			states += 1
			if how == "mine" and (g.card._signs["tune"].visible or g.card._purse.visible or g.card._entries("style") != [Garage.Upgrades.BOAR]):
				problems.append("%s: MOJE AUTO offers stock beyond the dashboard boar, TUNING or a balance" % where)
			if how == "mine":
				w.tune = {"roof_sofa": 1}
				g.card.refresh()
			for section: String in ["cars", "paint", "tune", "style"]:
				if not g.card._signs[section].visible:
					continue
				g.card._signs[section].pressed.emit()
				await process_frame
				await process_frame
				_check_room_layout(g, where + " " + section, pt, safe)
				states += 1
				if how == "garage" and section == "cars":
					w.zl = 100
					g.card.pick_item("mjata")
					for i in 3:
						await process_frame
					if not g.card.ui_rects().has("item_mjata"):
						problems.append("%s: the picked car's card stays out of the tray's view" % where)
					_check_room_layout(g, where + " AUTA short", pt, safe)
					g.card._scroll.scroll_horizontal = int(g.card._scroll.get_h_scroll_bar().max_value)
					await process_frame
					var scrolled: Dictionary = g.card.ui_rects()
					if scrolled.has("item_hatch") or not scrolled.has("item_mruczelago"):
						problems.append("%s: the last car cannot be browsed by scrolling" % where)
					w.zl = 12345
					states += 1
				if section == "style":
					for item: String in (["roof_tree", "dashboard_boar"] if how == "garage" else ["roof_sofa"]):
						g.card.pick_item(item)
						await process_frame
						_check_room_layout(g, where + " " + item, pt, safe)
						states += 1
				g.card.back_button().pressed.emit()
				if g.card.tab != g.GarageCard.HUB:
					problems.append("%s: section Back did not return to the room" % where)
			g.card._drive.pressed.emit()
			if g.card.visible or g.is_open():
				problems.append("%s: WYJAZD did not close the room" % where)

	# Mirek's roof screen (garage_roof.gd) in both languages: from the street with his gift, with no money
	# and after, and at the workshop with its way on to the shop.
	for code: String in [Lang.PL, Lang.EN]:
		Lang.set_code(code)
		g.card.queue_free()
		g.card = null
		w.tune = {}
		w.keep.erase(g.GIFT)
		w.keep.erase(g.INVITE)
		w.zl = 130
		g.earn_gift()
		for how: String in ["remote", "garage"]:
			g.open_card(g.GarageCard.ROOF, how)
			for id: String in ["roof_taxi", "roof_tree", "roof_kebab", "roof_sofa"]:
				g.card._roof.picked.emit(id)
				await process_frame
				await process_frame
				var where := "%s roof screen %s %s (%s)" % [tag, how, id, code]
				_check_roof_screen(g, where, pt, safe)
				_check_room_car(g, where, pt)
				states += 1
			g.close_card()
	Lang.set_code(lang_was)
	g.close_card()
	g.card.queue_free()
	g.queue_free()
	d.queue_free()
	w.queue_free()
	return states


func _check_room_layout(g: Node, where: String, pt: float, safe: Rect2) -> void:
	var rects: Dictionary = g.card.ui_rects()
	var tile_count := 0
	for id: String in rects:
		if id not in ["info", "purse", "card"]:
			_check_touch(where + " " + id, rects[id], pt, safe)
		elif not safe.grow(0.5).encloses(rects[id]):
			problems.append("%s: %s is outside the safe area (%s)" % [where, id, _pts(rects[id], pt)])
		for other: String in rects:
			if other > id and "card" not in [id, other] and (rects[id] as Rect2).intersection(rects[other]).get_area() > pt * pt:
				problems.append("%s: %s overlaps %s" % [where, id, other])
		if id.begins_with("item_") or id.begins_with("paint_"):
			tile_count += 1
	if g.card.tab in g.GarageCard.SECTIONS:
		var tiles: Array = g.card._tiles.get_children().filter(func(b: Button) -> bool: return b.visible)
		if tile_count != mini(tiles.size(), g.GarageCard.VISIBLE_CARDS):
			problems.append("%s: %d of %d cards at first scroll position" % [where, tile_count, tiles.size()])
		for b: Button in tiles:
			var labels := b.find_children("*", "Label", true, false)
			for label: Label in labels:
				if label.get_visible_line_count() < label.get_line_count():
					problems.append("%s: card label %s is cut" % [where, label.text])
	_check_room_car(g, where, pt)
	_check_fonts(g.card, where, pt)


func _check_room_car(g: Node, where: String, pt: float) -> void:
	var car: Rect2 = g.card.stage.preview_rect()
	var screen := Rect2(Vector2.ZERO, g.card.stage.size)
	if not screen.grow(pt).encloses(car):
		problems.append("%s: the preview goes out of the picture (%s of %s)" % [where, _pts(car, pt), _pts(screen, pt)])
	var rects: Dictionary = g.card.ui_rects()
	for id: String in rects:
		if id in ["card", "info", "mirek", "leave"] or id.begins_with("tab_") or id.begins_with("sign_"):
			if car.intersection(rects[id]).get_area() <= 4.0 * pt * pt:
				continue
			problems.append("%s: %s covers the preview (%s at %s)" % [where, id, _pts(car, pt), _pts(rects[id], pt)])


## 2026-10-30: RADIO tapped changes the station; held RADIO_HOLD s it skips the track once and
## its release changes nothing (radio_hold_tick is given its own clock).
func _check_radio_hold(hud: CanvasLayer) -> void:
	var got: Array[String] = []
	hud.radio_pressed.connect(func(): got.append("station"))
	hud.radio_skip_pressed.connect(func(): got.append("skip"))
	var b: Button = hud.get("_radio_button")
	hud.set_radio_name("KEBAB FM")
	hud.set_radio_skip(true)
	# Folded to its round button, the radio's first tap only names the station; the next one changes it.
	hud._quiet_tick(Hud.RADIO_SHOW + 1.0)
	for want: Array in [[], ["station"]]:
		b.button_down.emit()
		b.pressed.emit()
		b.button_up.emit()
		if got != want or not hud.radio_open():
			problems.append("a tap on the %s radio asked for %s (want %s)" % ["folded" if want.is_empty() else "open", got, want])
	got.clear()
	var hold_ms := int(hud.RADIO_HOLD * 1000.0)
	hud.set_radio_skip(false)
	b.button_down.emit()
	hud.radio_hold_tick(int(hud.get("_radio_down_ms")) + hold_ms + 1)
	b.pressed.emit()
	b.button_up.emit()
	if got != ["station"]:
		problems.append("disabled skip must still allow tuning")
	hud.set_radio_skip(true)
	for held: int in [100, hold_ms + 50]:
		got.clear()
		b.button_down.emit()
		var t0: int = hud.get("_radio_down_ms")
		hud.radio_hold_tick(t0 + held / 2)
		hud.radio_hold_tick(t0 + held)
		hud.radio_hold_tick(t0 + held + 300)  # still down a while: one skip only
		b.pressed.emit()  # the release
		b.button_up.emit()
		var want := "station" if held < hold_ms else "skip"
		if got != [want]:
			problems.append("radio held %d ms: %s, want [%s]" % [held, got, want])


## PT-6 (2026-11-02): a speech bubble never covers the minimap or its +/- buttons, wherever its
## speaker stands on screen (the jogger's "On your left!" sat on them for ~4 s in the first drive).
## Sweeps a speaker over the screen and well past its edges (a speaker off screen pushes its bubble
## into the corner), in the car and the helicopter, with a short and a long
## line, and checks every bubble that gets a place against the minimap, the zoom buttons, the
## wallet and the top row.
## Sweep the two requested phone layouts with an actual perspective camera.
## The body and the tail are both part of the reservation and must render.
func _check_street_speech() -> void:
	var saved_scale := Access.text_scale
	var saved_lang := Lang.code
	for phone: Vector2i in [Vector2i(667, 375), Vector2i(844, 390)]:
		var vp := SubViewport.new()
		vp.size = phone
		vp.own_world_3d = true
		root.add_child(vp)
		var hud := Hud.new()
		vp.add_child(hud)
		var cam := Camera3D.new()
		vp.add_child(cam)
		cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		cam.make_current()
		var bubbles := Bubbles.new()
		bubbles.pt = hud.pt
		bubbles.project = cam.unproject_position
		hud.add_speech(bubbles)
		bubbles.set_process(false)
		var route := TargetRoute.new(hud, null, func() -> Vector3: return Vector3.ZERO, bubbles.project, cam)
		vp.add_child(route)
		await process_frame
		hud.messages.driven = Messages.NEW_PLAYER_S
		hud.set_next_line(["Kebab · 228 m", "Kebab · 228 m"])
		var moving_speaker := CharacterBody3D.new()
		vp.add_child(moving_speaker)
		moving_speaker.velocity = Vector3(0.0, 0.0, -3.0)
		for inside: bool in [false, true]:
			cam.fov = 56.0 if inside else 50.0
			cam.near = 0.05 if inside else 2.5
			cam.position = Vector3(0, 1.35, 0.55) if inside else Vector3(0, 6.5, 11.5)
			cam.rotation_degrees.x = -4.0 if inside else -17.0
			cam.force_update_transform()
			hud.set_street_zoom(true, inside, inside, true)
			route._to_hud(Vector2.ZERO, Vector2.INF, 0.0)
			var road := hud.street_road()
			var expected_horizon := cam.unproject_position(cam.position + Vector3.FORWARD * 1000.0)
			if road.is_empty() or not Vector2(road[0].x, road[0].y).is_equal_approx(expected_horizon):
				problems.append("street phone %s: corridor lost the real horizon" % [phone])
			for left: bool in [false, true]:
				hud.set_left_handed(left)
				for language: String in ["pl", "en"]:
					Lang.set_code(language)
					for scale_: float in [1.0, Access.LARGE_TEXT]:
						Access.text_scale = scale_
						hud._mark()
						for kph: float in [0.0, 10.0, 40.0]:
							bubbles.clear()
							bubbles.chatter.clock += 70.0
							bubbles.chatter.sense(false, kph, false)
							bubbles.kmh = func() -> float: return kph
							hud.set_speed(int(kph))
							hud.messages.tick(70.0, Messages.FREE, kph)
							var label := "%s Inside %s left %s %s x%.2f at %.0f" % [phone, inside, left, language, scale_, kph]
							var at := Vector3(-11.0 if left else 11.0, 2.0, -39.0 if kph > 15.0 else -18.0)
							var speaker: Variant = at
							if kph == 40.0 and scale_ > 1.0:
								## A stationary speaker at this speed has too little time at large text.
								moving_speaker.position = at - Vector3.UP * 2.6
								speaker = moving_speaker
							if not bubbles.say_ambient(speaker, "", "Kebab na skróty!", "Shortcut to kebab!"):
								problems.append(label + ": eligible speaker refused")
								continue
							var rows := bubbles.layout()
							if rows.size() != 1:
								problems.append(label + ": accepted line has no layout")
								continue
							var row: Array = rows[0]
							var body: Rect2 = row[2]
							var tri := bubbles.street_tail(row[1], body)
							var ink: TextParagraph = row[3].para
							if ink.get_line_count() > (1 if kph > 15.0 else 2) or not hud.bubble_area().encloses(body) or tri.size() != 3:
								problems.append(label + ": bubble does not fit")
								continue
							var tail := Rect2(tri[0], Vector2.ZERO).expand(tri[1]).expand(tri[2])
							var car := hud.street_car_clear()
							for part: Rect2 in [body, tail]:
								if part.intersects(car) or Bubbles.street_road_hit(part, road):
									problems.append(label + ": bubble or tail covers the projected car or road")
								for taken in hud.street_clear_rects():
									if part.grow(6.0 * hud.pt).intersects(taken):
										problems.append(label + ": bubble or tail covers HUD")
							if (tri[0] - tri[2]).length() > 28.0 * hud.pt or (tri[1] - tri[2]).length() > 28.0 * hud.pt:
								problems.append(label + ": street tail exceeds 28 pt")
			# A driver bumped in the player's own lane answers from beside the road; only the tail crosses it.
			for metres: float in [9.0, 14.0]:
				for lane: float in [-3.0, 0.0, 3.0]:
					bubbles.clear()
					bubbles.chatter.clock += 70.0
					bubbles.kmh = func() -> float: return 36.0
					hud.messages.tick(70.0, Messages.FREE, 36.0)
					bubbles.chatter.hit(30.0)
					var driver := "%s Inside %s: driver %.0f m ahead, %.0f m aside" % [phone, inside, metres, lane]
					if not bubbles.say_reaction(Vector3(lane, 1.9, -metres), "", "Stoję tu od samej Pragi!", "Hey, I'm stuck here!", 3.0, Color.WHITE, 2.6, "bump"):
						problems.append(driver + ": the answer to a bump was refused")
						continue
					var answer: Array = bubbles.layout()[0]
					if Bubbles.street_road_hit(answer[2], hud.street_road()) or (answer[2] as Rect2).intersects(hud.street_car_clear()):
						problems.append(driver + ": the answer covers the road or the car")
			bubbles.clear()
			# A rival's invitation lay over the player's own car and the next one in the lane (2027-01-01).
			hud.show_challenge("WYŚCIG · SŁOIK Z RADOMIA •• · KL. D", Color.GOLD, "RACE · SŁOIK Z RADOMIA •• · CL. D", "Dotknij albo L: mrugnij światłami", "Tap or L: flash your lights")
			hud._layout()
			var plate := hud._challenge.get_rect()
			if not hud._challenge.visible or plate.intersects(hud.street_car_clear()) or plate.end.y > hud._safe.get_center().y:
				problems.append("%s Inside %s: a race's invitation covers the car or the road before it, %s" % [phone, inside, plate])
			hud.hide_challenge()
			hud._layout()
			if not inside:
				var car_box := hud.street_car_clear()
				var slot := hud.line_slot()
				for tall: float in [44.0, 64.0, 100.0]:
					var line := hud.line_slot_rect(Vector2(slot.size.x, tall * hud.pt))
					if not car_box.has_area() or line.position.y < car_box.get_center().y or line.end.y > hud._safe.end.y:
						problems.append("Behind %s: a %.0f pt line covers the road or leaves the screen" % [phone, tall])
					if tall < 70.0 and line.intersects(car_box.grow(-8.0 * hud.pt)):
						problems.append("Behind %s: a two-row line (%.0f pt) touches the car" % [phone, tall])
				# A warning sent to the top centre, its slot taken, is no line behind the car: following it there
				# laid the whole HUD out again on every frame.
				var warning := hud._toast_box
				var was := [hud._toast_item, hud._placed.duplicate(), warning.visible]
				var high := Vector2(slot.size.x, 44.0 * hud.pt)
				var other := Control.new()
				hud._toast_item = {"priority": Messages.ALERT}
				hud._placed = {other: hud.line_slot_rect(high)}
				warning.visible = true
				hud._place_line(warning, high)
				if warning.position.y > car_box.position.y or hud._rear_line_moved(warning, car_box):
					problems.append("Behind %s: a warning at the top keeps the layout dirty" % [phone])
				hud._placed = {}
				hud._place_line(warning, high)
				var settled := not hud._rear_line_moved(warning, car_box)
				warning.position.y -= 20.0 * hud.pt
				if not settled or not hud._rear_line_moved(warning, car_box):
					problems.append("Behind %s: a line behind the car does not follow its slot" % [phone])
				other.free()
				hud._toast_item = was[0]
				hud._placed = was[1]
				warning.visible = was[2]
				hud._mark()
				bubbles.say(Vector3.ZERO, "Kebabulo", "Zawróć, jak tylko będziesz mógł.", "Turn back when you can.")
				if not bubbles.panel_busy() or bubbles.dialogue_rect().position.y < car_box.get_center().y - 4.0 * hud.pt:
					problems.append("Behind: portrait unavailable or over the road with no route")
				bubbles.clear()
		_check_street_variants(vp, hud, bubbles)
		vp.free()
	Lang.set_code(saved_lang)
	Access.text_scale = saved_scale


## Prove selection in each language, the whole-line hold, and retirement
## when crossing the speed boundary with a line in its entrance.
func _check_street_variants(vp: SubViewport, hud: Hud, bubbles: Bubbles) -> void:
	var dialogue := Dialogue.new()
	dialogue.bubbles = bubbles
	vp.add_child(dialogue)
	var group := "street_fit"
	dialogue.lines[group] = [["Pełne zdanie ma za dużo słów na szybki przejazd.", "It ends in kebab!",
			{"short": ["Skrót po kebab!", "More kebab!"]}]]
	Access.text_scale = 1.0
	for language: String in ["pl", "en"]:
		Lang.set_code(language)
		hud.set_speed(40)
		bubbles.kmh = func() -> float: return 40.0
		bubbles.chatter.clock += 65.0
		hud.messages.tick(65.0, Messages.FREE, 40.0)
		var last: Dictionary = dialogue._last.duplicate()
		var ahead := Vector3(11.0, 2.0, -39.0)
		if not dialogue.say_ambient(-ahead, "", group).is_empty() or dialogue._last != last:
			problems.append("street %s: an invisible speaker spent its catalogue line" % language)
		if dialogue.say_ambient(ahead, "Dostawca", group).is_empty():
			problems.append("street %s: eligible catalogue cut refused" % language)
			continue
		var paper: Dictionary = bubbles._bubbles[0]
		var want := "Skrót po kebab!" if language == "pl" else "It ends in kebab!"
		if paper.line != want or paper.speaker != "" or paper.typing != 0.0 or not is_equal_approx(paper.life, 2.97):
			problems.append("street %s: wrong cut, heading or reading time" % language)
		bubbles.kmh = func() -> float: return 40.01
		bubbles._frame(0.0)
		if bubbles.count() != 0:
			problems.append("street %s: speech survived above 40 km/h" % language)
	hud.set_speed(0)
	bubbles.kmh = func() -> float: return 0.0
	bubbles.chatter.clock += 65.0
	hud.messages.tick(65.0, Messages.FREE)
	var long_line := "The shopping stays in the boot, the car stays in the jam. Wish them both luck."
	if not bubbles.say_ambient(Vector3(-11, 2, -25), "", long_line, long_line):
		problems.append("street %s: a parked legacy three-row line was lost" % vp.size)
	elif bubbles._bubbles[0].paper.para.get_line_count() != 3 or bubbles._bubbles[0].line != long_line:
		problems.append("street: a parked legacy line was shortened or wrapped beyond three rows")
	bubbles.kmh = func() -> float: return 15.01
	bubbles._frame(0.0)
	if bubbles.count() != 0:
		problems.append("street: a parked line survived into passing mode")
	dialogue.free()


func _check_bubble_sweep(hud: CanvasLayer, bubbles: Control, screen: Vector2i, tag: String) -> void:
	var lines := [["Lewa wolna! Lewa! No dobra, chodnik jest jeden.", "On your left! Left! Fine, there's only one pavement."],
			["Tak.", ""]]
	var n := 0
	var bad := 0
	var tails := 0
	for flying in [false, true]:
		hud.set_flying(flying)
		hud.clear_all()
		var keep: Array[Rect2] = []
		var named: Dictionary = hud.named_rects()
		for k in ["minimap", "zoom_in", "zoom_out", "wallet", "gear"]:
			if named.has(k):
				keep.append(named[k])
		# F 2026-12-20: the zoom buttons fly too, so the card column starts right of them in flight
		# as on the road (hud.gd `_col_right` skipped their width while flying).
		for k in ["zoom_in", "zoom_out"]:
			if not named.has(k):
				problems.append("%s %s: no %s button" % [tag, "flying" if flying else "driving", k])
			elif float(hud.get("_col_right")) < (named[k] as Rect2).end.x:
				problems.append("%s %s: the card column starts at %.0f, over the %s button (ends %.0f)" % [
						tag, "flying" if flying else "driving", float(hud.get("_col_right")), k, (named[k] as Rect2).end.x])
		for line in lines:
			for ix in 41:
				for iy in 41:
					bubbles.clear()
					_say(bubbles, "Biegacz", Vector2(screen.x * (ix - 10) / 20.0, screen.y * (iy - 10) / 20.0), line[0], line[1])
					for item in bubbles.layout():
						var r: Rect2 = item[2]
						n += 1
						# PT-9: the tail runs to the speaker (when it is within reach).
						var spot: Vector2 = item[1]
						var gap: float = bubbles.tail_gap(spot, r)
						if gap > 1.0 and hud.bubble_area().has_point(spot) and not r.grow(bubbles.TAIL * hud.pt * 2.0).has_point(spot) and r.get_center().distance_to(spot) < 90.0 * hud.pt:
							tails += 1
							if tails <= 3:
								problems.append("%s PT-9: a bubble's tail ends %.0f px short of its speaker at %d,%d" % [
										tag, gap, spot.x, spot.y])
						for k in keep:
							if (r as Rect2).intersection(k).get_area() > 1.0:
								bad += 1
								if bad <= 3:
									problems.append("%s PT-6: a bubble %s covers %s with the speaker at %d,%d" % [
											tag, _pts(r, hud.pt), _pts(k, hud.pt), screen.x * (ix - 10) / 20, screen.y * (iy - 10) / 20])
	bubbles.clear()
	hud.set_flying(false)
	if n == 0:
		problems.append("%s PT-6: the bubble sweep placed nothing" % tag)


## HUD messages PR 2 (F 2026-12-13, Astra critique S2 "navigation loses to speech", "cards cover
## the car"): moving, the city's chatter never stands on the road ahead, the car or the turn cue,
## and a quest line, which may cover the road when nowhere else is free, never the car or the cue.
## The radio caption and the note card never take the top centre (the navigation's and the message
## line's). A card forced onto the screen keeps clear of a moving car.
func _check_road_clear(hud: CanvasLayer, bubbles: Control, screen: Vector2i, tag: String) -> void:
	hud.clear_all()
	hud.set_speed(60)
	hud.set("_car_dir", Vector2.UP)
	var ahead: Array[Rect2] = []
	ahead.assign(hud.keep_clear_rects())
	var hard: Array[Rect2] = []
	hard.assign(hud.hard_clear_rects())
	if not hud.car_zone() in ahead or not hud.car_zone() in hard:
		problems.append("%s HUD PR 2: moving, the car's box is not kept clear" % tag)
	var placed := {Chatter.AMBIENT: 0, Chatter.QUEST: 0}
	var bad := 0
	for kind: int in placed:
		for ix in 21:
			for iy in 21:
				bubbles.clear()
				_say(bubbles, "Biegacz", Vector2(screen.x * (ix - 5) / 10.0, screen.y * (iy - 5) / 10.0),
						"Lewa wolna! Lewa! No dobra, chodnik jest jeden.", "On your left! Fine, one pavement.")
				for b: Dictionary in bubbles.get("_bubbles"):
					b["kind"] = kind
				for item in bubbles.layout():
					placed[kind] += 1
					var r: Rect2 = item[2]
					for k: Rect2 in (ahead if kind == Chatter.AMBIENT else hard):
						if r.intersects(k):
							bad += 1
							if bad <= 3:
								problems.append("%s HUD PR 2: a %s bubble %s covers %s moving" % [tag,
										"chatter" if kind == Chatter.AMBIENT else "quest", _pts(r, hud.pt), _pts(k, hud.pt)])
	if placed[Chatter.AMBIENT] == 0 or placed[Chatter.QUEST] == 0:
		problems.append("%s HUD PR 2: the moving sweep placed no bubble (%s)" % [tag, placed])
	# A crowded HUD: everything taken but a strip over the road ahead. The chatter waits there; a
	# quest line may stand on the road (nowhere else is free), not on the car.
	var pt: float = hud.pt
	var area: Rect2 = hud.bubble_area()
	var car: Rect2 = hud.car_zone()
	var strip := Rect2(car.get_center().x - 90.0 * pt, area.position.y, 180.0 * pt, car.position.y - area.position.y)
	var taken: Array[Rect2] = []
	taken.assign(hud.panel_rects())
	var crowd: Array[Rect2] = [Rect2(area.position, Vector2(strip.position.x - area.position.x, area.size.y)),
			Rect2(Vector2(strip.end.x, area.position.y), Vector2(area.end.x - strip.end.x, area.size.y)),
			Rect2(Vector2(strip.position.x, strip.end.y), Vector2(strip.size.x, area.end.y - strip.end.y))]
	hud.get("_taken").append_array(crowd)
	for kind: int in [Chatter.AMBIENT, Chatter.QUEST]:
		bubbles.clear()
		_say(bubbles, "Biegacz", strip.get_center(), "Lewa wolna!", "On your left!")
		for b: Dictionary in bubbles.get("_bubbles"):
			b["kind"] = kind
		var items: Array = bubbles.layout()
		if kind == Chatter.AMBIENT and not items.is_empty():
			problems.append("%s HUD PR 2: crowded, a chatter bubble %s stood on the road ahead" % [tag, _pts(items[0][2], pt)])
		if kind == Chatter.QUEST:
			if items.is_empty():
				problems.append("%s HUD PR 2: crowded, a quest line found no room over the road" % tag)
			elif (items[0][2] as Rect2).intersects(car):
				problems.append("%s HUD PR 2: crowded, a quest line %s covers the moving car" % [tag, _pts(items[0][2], pt)])
	hud.get("_taken").assign(taken)
	bubbles.clear()
	bubbles.layout()  # its rects (which the edge arrow keeps off) are empty again
	var centre_x: float = hud.safe_rect().get_center().x
	for c: Control in [hud.get("_ticker"), hud.get("_note")]:
		var s: Vector2 = Vector2(200.0, 40.0) * hud.pt
		for spot: Array in hud.call("_spots", c, s):
			var at: Vector2 = spot[0]
			if absf(at.x + s.x * 0.5 - centre_x) < 1.0 and is_equal_approx(at.y, float(hud.get("_top_y"))):
				problems.append("%s HUD PR 2: the %s may take the top centre" % [tag, c.name])
	# A big offer that finds no clear spot is forced on screen: never over a moving car.
	hud.show_side_card("📞 IVAN", "„Siema! Szisza dziś? Podjedź po mnie pod 19. Dzielnicę, weźmiemy jeszcze Bogdana z kortu. Ma być spokojnie. Siema! Szisza dziś? Podjedź po mnie pod 19. Dzielnicę.”",
			PackedStringArray(["JADĘ!|ON MY WAY", "NIE DZIŚ|NOT TONIGHT"]), Color("#7fd4a0"), "Stas",
			"\"Bro, there's a tiemka. Bitcoin at 200 by summer. Hookah at Senatorek, my treat. Bro, there's a tiemka.\"", false, "Stas")
	var rs: Dictionary = hud.named_rects()
	if rs.has("card") and (rs["card"] as Rect2).intersects(hud.car_zone()):
		problems.append("%s HUD PR 2: a forced card %s covers the moving car" % [tag, _pts(rs["card"], hud.pt)])
	hud.clear_all()
	hud.set_speed(0)


## PT-9 (2026-11-02, run 10 at 1266x585): the radio ticker slid in from off screen, so mid-slide
## the screen edge cut its first words. Every step of its slide must stay inside the safe area.
func _check_ticker_slide(hud: CanvasLayer, tag: String) -> void:
	hud.clear_all()
	hud._messages_tick(hud.Messages.STOP_TIME)
	hud.ticker("KEBAB FM · Dzień dobry, Warszawo! Dobre popołudnie, Warszawo!", Color("#ff5fc8"), "")
	hud.panel_rects()
	var safe: Rect2 = hud.safe_rect()
	var box: Control = hud.get("_ticker")
	if not box.visible:
		problems.append("%s PT-9: the long parked ticker was never placed" % tag)
	for k in 11:
		hud.call("_slide_ticker", k / 10.0)
		if box.visible and box.position.x < safe.position.x - 0.5:
			problems.append("%s PT-9: the ticker's slide puts it %.0f px past the safe area's left edge" % [
					tag, safe.position.x - box.position.x])
			break
	hud.clear_all()


## F 2026-12-22 ("messages appear at random, wherever there is room"): every kind of line stands in the one
## slot or waits. In every layout of the controls, hand, text size and with everything else that can be
## up, a line that shows has the slot's left edge, width and bottom edge, clear of the controls; and
## alone, or beside a job, every kind does show.
## A feedback line is read at speed: every toast written in the scripts takes two rows at most, in both
## languages, on the narrowest message line (the slider's pedals on a 667 pt phone). A name put in by the
## code counts as ten letters.
func _check_feedback_lines() -> void:
	var width := NARROW_LINE - Hud.LINE_LEFT - Hud.LINE_RIGHT
	var call_re := RegEx.create_from_string("\\.(?:toast|ambient_toast|find_toast)\\((.*)")
	var word_re := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"")
	var read := 0
	for file: String in DirAccess.get_files_at("res://scripts"):
		if not file.ends_with(".gd"):
			continue
		var rows := FileAccess.get_file_as_string("res://scripts/" + file).split("\n")
		for i: int in rows.size():
			var found := call_re.search(rows[i])
			if found == null:
				continue
			var args := found.get_string(1) + (rows[i + 1] if rows[i].ends_with(",") else "")
			for word: RegExMatch in word_re.search_all(args):
				var text := word.get_string(1).c_unescape().replace("%s", "Warszawski").replace("%d", "12").replace("%%", "%")
				var para := TextParagraph.new()
				para.width = width
				para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
				para.add_string(text, ThemeDB.fallback_font, Hud.LINE_TEXT)
				read += 1
				if para.get_line_count() > 2:
					problems.append("%s:%d takes %d rows on a small phone: %s" % [file, i + 1, para.get_line_count(), text])
	if read < 100:
		problems.append("the feedback lines were not found (%d read)" % read)


## A driving caption can take the shared message slot while the pilot still has a move to make.
func _check_flight_status() -> void:
	var hud := Hud.new()
	root.add_child(hud)
	var flight := preload("res://scripts/activity.gd").new()
	flight.hud = hud
	flight.phase = flight.Phase.RUN
	hud.set_flying(true)
	hud.messages.set_opening_phase("guided")
	hud.messages.decision_up = func() -> bool: return true
	hud.messages.tick(0.0, Messages.QUEST, 0.0)
	if hud.messages.status_instruction_ok():
		problems.append("flight: the setup did not suppress ordinary status hints")
	var old := Lang.code
	for code: String in ["pl", "en"]:
		Lang.set_code(code)
		flight.flight_status(["Oskar", "Oskar"], "", "30 m", ["Wznieś się ▲", "Climb ▲"])
		hud.panel_rects()
		if not hud.status_rect().has_area() or hud._status_title.text != "Oskar" \
				or hud._status_tip.text != Lang.pick("Wznieś się ▲", "Climb ▲") or not hud._status_tip.visible:
			problems.append("flight: next action and title must both survive competing captions (%s)" % code)
	Lang.set_code(old)
	flight.free()
	hud.free()


func _check_message_line(hud: CanvasLayer, tag: String) -> void:
	hud.set_scheme(DriveControls.CLASSIC)
	if hud.line_slot().size.x / hud.pt < NARROW_LINE - 0.5:
		problems.append("%s: the message line is %.0f pt wide, narrower than the feedback lines are checked for" % [tag, hud.line_slot().size.x / hud.pt])
	var gold := UiKit.GOLD
	var backs := {
		"free": func() -> void: pass,
		"job": func() -> void: hud.show_status("Pawilon Świętokrzyska", "92%", "410 m", "", 0.5, gold),
		"police": func() -> void: hud.police_pill("UCIEKAJ", "GET AWAY", 0.3, 1),
		"offer": func() -> void: hud.show_side_card("ŁUBER · 640 m", "Pani Halina, na Hożą.", PackedStringArray(["BIORĘ|TAKE", "NIE TERAZ|NOT NOW"]), gold),
		"call": func() -> void: hud.show_call("Kebabulo", "Mam sprawę.", gold, "Got a job."),
		"rival": func() -> void: hud.show_challenge("MRUGNIJ · SEBA", gold),
		"low card": func() -> void: hud.show_card("ZAMÓWIENIE", "Dla: Kasia, Wspólna 47/49.", PackedStringArray(["JEDZIEMY|LET'S GO"]), gold, true),
	}
	var word := "Jest trzecia w nocy, a Rondo Dmowskiego wciąż stoi."
	var lines := {
		"toast": func() -> void: hud.toast(word, "", Messages.QUEST_LINE),
		"ticker": func() -> void: hud.announcement(word, gold, Messages.ALERT, Callable(), false, word),
		"note": func() -> void: hud.show_note("NOWY WPIS", word, gold, Messages.QUEST_LINE),
		"info": func() -> void: hud.show_info("Pałac Kultury i Nauki", word, word),
		"person": func() -> void: hud.speech.say(Vector3.ZERO, "Kasia", word),
	}
	var speech: Bubbles = hud.speech
	if speech == null:
		speech = Bubbles.new()
		speech.pt = hud.pt
		speech.project = func(_p: Vector3) -> Vector2: return hud.safe_rect().get_center()
		hud.add_speech(speech)
	for look: Array in [[0, false, false, 1.0], [0, true, false, Access.LARGE_TEXT], [DriveControls.CLASSIC, false, false, 1.0],
			[DriveControls.CLASSIC, true, false, Access.LARGE_TEXT], [DriveControls.CLASSIC, false, true, 1.0]]:
		hud.set_scheme(look[0])
		hud.set_left_handed(look[1])
		hud.set_flying(look[2])
		Access.text_scale = look[3]
		hud.apply_text_scale()
		for back: String in backs:
			for kind: String in lines:
				hud.clear_all()
				hud.set_speed(0)
				hud._messages_tick(Messages.WINDOW)
				backs[back].call()
				lines[kind].call()
				hud._layout()
				var where := "%s message line %s, %s with %s" % [tag, look, kind, back]
				var slot: Rect2 = hud.line_slot()
				var rect := Rect2()
				if kind == "person":
					rect = speech._panel_geometry()[0] if speech.panel_busy() else Rect2()
				else:
					var box: Control = {"toast": hud._toast_box, "ticker": hud._ticker, "note": hud._note, "info": hud._info_card}[kind]
					rect = box.get_rect() if box.visible else Rect2()
				if not rect.has_area():
					if back in ["free", "job", "police"]:
						problems.append(where + ": it did not show")
					continue
				if absf(rect.position.x - slot.position.x) > 1.5 or absf(rect.size.x - slot.size.x) > 1.5 \
						or absf(rect.end.y - slot.position.y) > 1.5:
					problems.append("%s: %s, not in the slot %s" % [where, _pts(rect, hud.pt), _pts(slot, hud.pt)])
				if not hud.safe_rect().encloses(rect) or hud._pedal_rects().any(func(r: Rect2) -> bool: return r.intersects(rect)):
					problems.append(where + ": over a control or off the safe area")
	hud.clear_all()
	Access.text_scale = 1.0
	hud.apply_text_scale()
	hud.set_flying(false)
	hud.set_left_handed(false)
	hud.set_scheme(DriveControls.CLASSIC)


## A coach keeps both its instruction and its skip action clear of driving controls.
func _check_coach_ticket(hud: CanvasLayer, tag: String) -> void:
	hud.clear_all()
	hud.set_scheme(DriveControls.CLASSIC)
	hud.set_speed(0)
	hud._messages_tick(Messages.STOP_TIME)
	var safe: Rect2 = hud.safe_rect()
	var car_size: Vector2 = hud.car_zone().size
	var car := Rect2(safe.get_center() - car_size * 0.5 + Vector2(28.0, 13.0) * float(hud.pt), car_size)
	hud.set_nav_car_screen(car.get_center())
	var plate: Control = hud.find_child("CoachTicket", true, false) as Control
	if plate == null:
		problems.append("%s: missing v3 coach ticket" % tag)
		return
	var lang_was := Lang.code
	var scale_was := Access.text_scale
	var small := hud.get_viewport().get_visible_rect().size == Vector2(SMALL_COACH_SCREEN)
	for scale: float in [1.0, Access.LARGE_TEXT]:
		Access.text_scale = scale
		hud.apply_text_scale()
		hud.set_left_handed(scale > 1.0)
		if small:
			hud.show_status("Wspólna 47/49", "0:42", "410 m", "", 0.0, Color.WHITE)
			hud.set_speed(32)
			hud.update_minimap(Vector2.ZERO, -PI / 2.0, 0.0)
		for code in [Lang.PL, Lang.EN]:
			Lang.set_code(code)
			for target in ["car", "brake", "gas", "minimap"]:
				var words := Lang.pick("Puść gaz i naciśnij hamulec.", "Lift off the gas and press the brake.")
				var expect_wrap: bool = target == "car" and scale > 1.0
				if expect_wrap:
					words = Lang.pick("Zwolnij przy stoisku. Puść gaz i przytrzymaj hamulec, aż auto się zatrzyma.",
							"Slow down as you approach the stand. Lift off the gas and hold the brake until you stop.")
				var where := "%s coach %s (%s, %.2f×)" % [tag, target, code, scale]
				if not hud.coach("ticket_check", words, target):
					problems.append("%s: the coach was not admitted" % where)
					continue
				if not plate.visible or not hud.skip_tips_rect().has_area():
					problems.append("%s: the coach's tap area was missing on admission" % where)
				hud._frame(0.2)
				await process_frame
				await process_frame
				if not plate.is_visible_in_tree():
					problems.append("%s: no room for the coach ticket" % where)
					hud.coach_off("ticket_check")
					continue
				var ticket := plate.get_global_rect()
				var box: Rect2 = hud.spotlight_label_rect()
				var skip: Rect2 = hud.skip_tips_rect()
				var taken: Array[Rect2] = hud.panel_rects()
				var named: Dictionary = hud.named_rects()
				var targets: Dictionary = hud.touch_targets()
				var panel_registered := taken.has(ticket)
				var name_registered: bool = named.get(plate.name) == ticket
				var skip_registered: bool = targets.get("skip_tips") == skip
				if not panel_registered or not name_registered or not skip_registered:
					problems.append("%s: the ticket or its skip action is missing from HUD geometry (panel %s, name %s, skip %s)" % [
							where, panel_registered, name_registered, skip_registered])
				if not safe.encloses(ticket) or not box.has_area() or not ticket.encloses(box.merge(skip)) or box.intersects(skip):
					problems.append("%s: the cue or skip action escapes its ticket or safe area" % where)
				_check_touch(where + " skip", skip, hud.pt, safe)
				var blocks: Array[Rect2] = hud._pedal_rects()
				blocks.append_array(hud.keep_clear_rects())
				blocks.append(hud.status_rect())
				blocks.append(car)
				blocks.append(hud.spotlight_target_rect("minimap"))
				for block in blocks:
					if block.has_area() and block.intersects(ticket):
						problems.append("%s: the coach ticket covers the reserved HUD or road space" % where)
				_check_text_fit(plate, where)
				var label: Label = hud.get("_coach_words")
				var font := label.get_theme_font("font")
				var fs := label.get_theme_font_size("font_size")
				var min_scale := scale if small and not expect_wrap else 1.0
				if label.text != words or fs < roundi(UiKit.T_HINT * float(hud.pt) * min_scale):
					problems.append("%s: the coach lost words or dropped below %.2f×" % [where, min_scale])
				if expect_wrap and label.get_line_count() < 2:
					problems.append("%s: the long cue did not wrap" % where)
				for word: String in label.text.split(" ", false):
					if font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > box.size.x + 0.5:
						problems.append("%s: '%s' does not fit its cue box" % [where, word])
				var text_height := font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, box.size.x, fs).y
				if label.get_visible_line_count() != label.get_line_count() or text_height > box.size.y:
					problems.append("%s: wrapped words exceed the cue box" % where)
				hud.coach_off("ticket_check")
				if hud.named_rects().has(plate.name) or hud.touch_targets().has("skip_tips"):
					problems.append("%s: dismissing the coach left its geometry behind" % where)
	hud.hide_status()
	hud.set_speed(0)
	if small:
		hud.update_minimap(Vector2.ZERO, 0.0, 0.0)
	Access.text_scale = scale_was
	hud.apply_text_scale()
	hud.set_left_handed(false)
	hud.set_nav_car_screen(hud.car_zone().get_center())
	hud.set_scheme(DriveControls.POINT)
	Lang.set_code(lang_was)


## The arrow and an opted-in card share the current leg's distance on every handoff.
func _check_nav_distance(hud: CanvasLayer, tag: String) -> void:
	var mode := Access.arrow
	var far := Vector2(10000, 10000)
	var card: Label = hud.get("_status_distance")
	var markers: MapMarkers = hud.markers
	var source := "distance test"
	var goal := Vector3(500, 0, 300)
	for arrow: int in [Access.ARROW_ROUTE, Access.ARROW_DIRECTION, Access.ARROW_OFF]:
		Access.arrow = arrow
		markers.set_target(Vector2(goal.x, goal.z), Color.WHITE, source, false, true, goal.y)
		hud.show_status("ŁUBER", "2:00", "626 m", "", 0.0, Color.WHITE, "", {}, "", false,
				{"nav_goal": goal, "nav_source": source})
		hud.set_target(far, "626 m", Color.WHITE, true, 626)
		var generation := markers.target_generation
		hud.set_guide(true, Vector2.UP, true, 1241.0, 0, 0, "", 0, 0.1, true, -1.0, Vector2.INF,
				false, Vector2.INF, generation)
		var text: String = hud.distance_text(1241 if arrow == Access.ARROW_ROUTE else 626)
		if hud.get("_target_label") != text or card.text != text:
			problems.append("%s PT-88: arrow and status disagree in direction mode %d" % [tag, arrow])
		goal.x += 2.0
		markers.set_target(Vector2(goal.x, goal.z), Color.WHITE, source, false, true, goal.y)
		hud.show_status("ŁUBER", "2:00", "628 m", "", 0.0, Color.WHITE, "", {}, "", false,
				{"nav_goal": goal, "nav_source": source})
		hud.set_target(far, "628 m", Color.WHITE, true, 628)
		if hud.get("_target_label") != "628 m" or not card.text.ends_with("628 m"):
			problems.append("%s PT-88: new destination inherited the old sample" % tag)
		hud.set_guide(true, Vector2.UP, false, 1049.0, 0, 0, "", 0, 0.1, false, -1.0, Vector2.INF,
				false, Vector2.INF, generation)
		if hud.get("_target_label") != "628 m" or not card.text.ends_with("628 m"):
			problems.append("%s PT-88: a late previous-generation sample changed the new distance" % tag)
		hud.set_guide(true, Vector2.UP, false, 1252.0, 0, 0, "", 0, 0.1)
		hud.set_guide(false, Vector2.ZERO, false, -1.0, 0, 0, "", 0, 0.1)
		if hud.get("_target_label") != "628 m" or not card.text.ends_with("628 m"):
			problems.append("%s PT-88: route loss did not restore direct metres to both displays" % tag)
	# Activity publishing a route before main announces the new leg must survive the old guide's last frame.
	var next := goal + Vector3(2, 0, 0)
	var points := PackedVector2Array([Vector2.ZERO, Vector2(next.x, next.z)])
	hud.set_minimap_route(points, Color.WHITE, "ride", PackedInt32Array(), markers.generation_for(next, "ride"), next, "ride")
	hud.set_minimap_route(PackedVector2Array([Vector2.ZERO, Vector2(goal.x, goal.z)]), Color.WHITE,
			TargetRoute.OWNER, PackedInt32Array(), markers.target_generation)
	markers.set_target(Vector2(next.x, next.z), Color.WHITE, "ride", false, true, next.y)
	hud.set_target(far, "630 m", Color.WHITE, true, 630)
	if hud.minimap_route() != points or hud.minimap_route_owner() != "ride":
		problems.append("%s: old guide update discarded an activity route for the upcoming leg" % tag)
	hud.clear_minimap_route("ride")
	Access.arrow = mode
	markers.set_target(Vector2.INF, Color.WHITE)
	hud.set_target(Vector2.ZERO, "", Color.WHITE, false)
	hud.hide_status()


## PT-10 (2026-11-02, run 10): the target pointer drew over speech bubbles and the banner, and at
## the screen edge its distance ran into its arrow. Checks the draw order, that the edge label
## stays clear of its arrow all round, and that the edge arrow gives way to a bubble in its spot
## and keeps off the fixed controls (the minimap, the wallet, the zoom buttons, the pedals).
func _check_target_pointer(hud: CanvasLayer, bubbles: Control, screen: Vector2i, tag: String) -> void:
	var overlay: Control = hud.get("_overlay")
	var banner: Control = hud.get("_banner")
	if not (overlay.get_index() < bubbles.get_index() and bubbles.get_index() < banner.get_index()):
		problems.append("%s PT-10: draw order is pointer %d, bubbles %d, banner %d (want pointer under both)" % [
				tag, overlay.get_index(), bubbles.get_index(), banner.get_index()])
	hud.clear_all()
	bubbles.clear()
	hud.panel_rects()
	var pt: float = hud.pt
	var centre := Vector2(screen) * 0.5
	var into := 0
	var under := 0
	# PT-27 (2026-11-07): both schemes (Classic's BRAKE sits left of GAS) and a job's long label.
	for k in 144:
		hud.set_scheme(0 if k < 72 else 1)
		var dir := Vector2.from_angle(TAU * (k % 72) / 72.0)
		hud.set_target(centre + dir * float(screen.x) * 2.0, "1888 m" if k % 2 == 0 else "KEBAB 1948 m", Color("#ff9a3c"), true)
		var e: Dictionary = hud.edge_pointer()
		if e.is_empty():
			continue
		var tip: Vector2 = e["tip"]
		var d: Vector2 = e["dir"]
		var label: Rect2 = e["label"]
		var near := INF
		for c in [label.position, Vector2(label.end.x, label.position.y), label.end, Vector2(label.position.x, label.end.y)]:
			near = minf(near, (tip - c).dot(d))
		if label.has_area() and near < (hud.EDGE_ARROW + 2.5) * pt:
			into += 1
			if into <= 2:
				problems.append("%s PT-10: the edge distance runs into its arrow pointing %d°" % [tag, k * 5])
		if label.has_area() and not Rect2(Vector2.ZERO, Vector2(screen)).encloses(label):
			problems.append("%s PT-10: the edge distance %s leaves the screen pointing %d°" % [tag, _pts(label, pt), k * 5])
		# 2026-11-03: the arrow and its distance keep off the minimap, the wallet, the zoom buttons
		# and the pedals (pointing up-left the arrow hid under the minimap and the wallet).
		var edge_box: Rect2 = e["bounds"]
		var fixed: Dictionary = hud.named_rects()
		for n: String in fixed:
			if (n in ["minimap", "wallet", "zoom_in", "zoom_out"] or n.begins_with("pedal")) and (fixed[n] as Rect2).intersects(edge_box):
				under += 1
				if under <= 2:
					problems.append("%s: the edge arrow %s pointing %d° (scheme %d) sits under %s %s" % [tag, _pts(edge_box, pt), (k % 72) * 5, k / 72, n, _pts(fixed[n], pt)])
	# PT-95 (Autopilot hunt 14 Dec, after #1614 brought the road arrow back between turns): the road
	# arrow points the route's way, not at the target, and its "KEBAB n m" ran off the right edge.
	# Every target side x every route way: the distance stays inside the safe area.
	var off_safe := 0
	var safe_rect: Rect2 = hud.safe_rect()
	Access.arrow = Access.ARROW_ROUTE
	for k in 24:
		hud.set_target(centre + Vector2.from_angle(TAU * k / 24.0) * float(screen.x) * 2.0,
				"KEBAB 1948 m" if k % 2 == 0 else "35 m", Color("#ff9a3c"), true)
		for j in 24:
			hud.set_guide(true, Vector2.from_angle(TAU * j / 24.0), false, 600.0, 0, 0, "", 0, 0.1, true)
			var re: Dictionary = hud.edge_pointer()
			if re.is_empty():
				continue
			var rl: Rect2 = re["bounds"]
			if not safe_rect.grow(0.5).encloses(rl):
				off_safe += 1
				if off_safe <= 2:
					problems.append("%s PT-95: the road arrow's distance %s leaves the safe area %s (target %d°, way %d°)" % [tag, _pts(rl, pt), _pts(safe_rect, pt), k * 15, j * 15])
	hud.set_guide(false, Vector2.ZERO, false, -1.0, 0, 0, "", 0, 0.1, true)
	# PT-95: the on-screen pin's "KEBAB 35 m" with the target just inside either side's inset.
	var font := ThemeDB.fallback_font
	for side: float in [-1.0, 1.0]:
		var x := safe_rect.get_center().x + side * (safe_rect.size.x * 0.5 - 29.0 * pt)
		hud.set_target(Vector2(x, safe_rect.get_center().y), "KEBAB 35 m", Color("#ff9a3c"), true)
		var at: Vector2 = hud.pin_label_at(Vector2(x, safe_rect.get_center().y))
		var lw := font.get_string_size("KEBAB 35 m", HORIZONTAL_ALIGNMENT_LEFT, -1, hud._px(hud.T_BODY)).x
		if at.x < safe_rect.position.x or at.x + lw > safe_rect.end.x:
			problems.append("%s PT-95: the target pin's distance runs off the %s side (x %.0f..%.0f, safe %.0f..%.0f)" % [tag, "left" if side < 0.0 else "right", at.x, at.x + lw, safe_rect.position.x, safe_rect.end.x])
	# PT-97 (night ŁUBER ride, Autopilot hunt 14 Dec): with the job card up, a target straight ahead
	# put the edge arrow and its distance on the car (the card's bottom lowered the arrow's top edge
	# across the whole width). The arrow keeps off the card and the car, ahead or behind the card.
	hud.show_status("ŁUBER → Plac Trzech Krzyży", RideRules.stars_text(4.5), "1840 m",
			"Cel to turkusowe światło.", 0.4, Color("#4fd8c4"), "", {}, "The goal is the teal beacon.")
	hud._relayout()
	var card: Rect2 = hud.status_rect()
	if card.size.x <= 0.0:
		problems.append("%s PT-97: the job card did not lay out" % tag)
	# A tall card (a long hint, big text) reaches down near the car: the car just under its bottom.
	var car_at := Vector2(safe_rect.get_center().x, minf(card.end.y + 30.0 * pt, safe_rect.end.y - 60.0 * pt))
	hud.set_guide(true, Vector2.UP, false, 600.0, 0, 0, "", 0, 0.1, true, -1.0, car_at)
	hud.set_guide(false, Vector2.ZERO, false, -1.0, 0, 0, "", 0, 0.1, true)
	var car_rect := Rect2(car_at - Vector2(20.0, 16.0) * pt, Vector2(40.0, 32.0) * pt)
	for goal: Vector2 in [car_at + Vector2(0.0, -float(screen.y) * 2.0), card.get_center(), car_at + Vector2(float(screen.x), -float(screen.y)) * 2.0]:
		hud.set_target(goal, "KEBAB 1241 m", Color("#4fd8c4"), true)
		var pe: Dictionary = hud.edge_pointer()
		if pe.is_empty():
			problems.append("%s PT-97: no edge arrow for a target off screen (or under the job card) at %s" % [tag, _pts(Rect2(goal, Vector2.ZERO), pt)])
			continue
		var pbox: Rect2 = pe["bounds"]
		if pbox.intersects(car_rect) or pbox.intersects(card):
			problems.append("%s PT-97: with the job card up the edge arrow %s sits on the car %s or the card %s (target %s)" % [tag, _pts(pbox, pt), _pts(car_rect, pt), _pts(card, pt), _pts(Rect2(goal, Vector2.ZERO), pt)])
	hud.hide_status()
	# PT-35 (2026-11-08): with a Classic thumb down the steering strip is on screen, so the edge
	# arrow's "KEBAB n m" must treat it as a no-go rect (as it does the pedals), wherever the thumb
	# came down; with the thumb up only the resting hint is.
	hud.set_scheme(1)  # Classic, the slider layout (the arrows layout has no strip)
	hud.set_arrows_layout(false)
	# F 2026-11-14: the slider layout has the arrows layout's see-through pedals (the bigger HAMULEC).
	if not is_equal_approx(float(hud.call("_brake_r")), float(hud.ARROWS_BRAKE_R)) or not hud.call("_pedals_look"):
		problems.append("%s the slider layout's HAMULEC is not the pedal (%.0f pt)" % [tag, float(hud.call("_brake_r"))])
	var strip_at := Vector2(float(screen.x) * 0.3, float(screen.y) - 70.0 * pt)
	var strip_half: float = (float(hud.STICK_R) + 16.0) * pt
	var strip := Rect2(strip_at - Vector2(strip_half, 16.0 * pt), Vector2(strip_half * 2.0, 32.0 * pt))
	var covered_up := false
	for r: Rect2 in hud.call("_pedal_rects"):
		covered_up = covered_up or r.encloses(strip)
	hud.hold_stick(strip_at, Vector2.ZERO)
	var covered_down := false
	for r: Rect2 in hud.call("_pedal_rects"):
		covered_down = covered_down or r.encloses(strip)
	hud.release_all()
	hud.set_arrows_layout(true)
	if covered_up or not covered_down:
		problems.append("%s PT-35: the steering strip %s is %s the edge arrow's no-go rects with the thumb %s" % [tag, _pts(strip, pt), "missing from" if not covered_down else "wrongly in", "down" if not covered_down else "up"])
	# A bubble right where the left edge arrow points: the arrow moves along the edge, clear of it.
	hud.set_scheme(0)
	hud.set_target(Vector2(-float(screen.x), centre.y), "297 m", Color("#ff9a3c"), true)
	var before: Dictionary = hud.edge_pointer()
	if not before.is_empty():
		_say(bubbles, "Kierowca", (before["label"] as Rect2).get_center(), "Kierunkowskaz to nie opcja!", "The indicator isn't an optional extra!")
		bubbles.layout()
		var after: Dictionary = hud.edge_pointer()
		if not after.is_empty():
			var box: Rect2 = after["bounds"]
			for r: Rect2 in bubbles.rects:
				if r.intersects(box):
					problems.append("%s PT-10: the edge arrow %s stays under a bubble %s" % [tag, _pts(box, pt), _pts(r, pt)])
	hud.set_target(Vector2.ZERO, "", Color.WHITE, false)
	bubbles.clear()
	hud.clear_all()


## The actual cue layout stays above an off-centre car, in either language and at large text.
func _check_strip_names(hud: CanvasLayer, tag: String) -> void:
	for place: String in ["Pawilon Świętokrzyska", "Marszałkowska 136", "Rondo Dmowskiego"]:
		var shown: String = hud._objective(place, "")
		if shown != place:
			problems.append("%s: the delivery strip cuts '%s' to '%s'" % [tag, place, shown])
	if hud._objective("Dom", "") != "Dom" or hud._status_title.get_theme_font_size("font_size") != hud._px(hud.UiKit.T_HINT * hud.Access.text_scale):
		problems.append("%s: a short name must return to the strip's full size" % tag)


func _check_turn_cue(hud: CanvasLayer, tag: String) -> void:
	var pt: float = hud.pt
	var safe: Rect2 = hud.safe_rect()
	var car := safe.get_center() + Vector2(28.0, 13.0) * pt
	var car_box := Rect2(car - Vector2(12.5, 7.0) * pt, Vector2(25.0, 14.0) * pt)
	var offscreen := Vector2(safe.end.x * 2.0, car.y)
	var prev_lang := Lang.code
	var prev_scale := Access.text_scale
	var guide := func(metres: float, seconds: float, near_lane := true, exit := 0) -> void:
		hud.set_guide(true, Vector2.RIGHT, true, 600.0, -1, 0, "Żelazna", exit,
				seconds, false, metres, car, near_lane, Vector2.ZERO if metres >= 0.0 else Vector2.INF)
	hud.set_target(offscreen, "600 m", Color.WHITE, true)
	guide.call(-1.0, 0.15)
	# F 2026-12-14: between turns the edge arrow points the way (a far order showed nothing on screen).
	if not hud.turn_cue_layout().is_empty() or hud.edge_pointer().is_empty():
		problems.append("%s: Route showed a turn cue, or no edge arrow, while cruising between turns" % tag)
	guide.call(46.0, 0.075)
	var balanced: Dictionary = hud.turn_cue_layout()
	var box: Rect2 = balanced.get("box", Rect2())
	if balanced.get("words") != "45 m" or not is_equal_approx(float(hud._turn_alpha), 0.5) \
			or not box.get_center().is_equal_approx(car - Vector2(0.0, 32.0) * pt) \
			or box.size.x > 68.01 * pt or box.size.y > 20.01 * pt or box.intersects(car_box):
		problems.append("%s: the Balanced turn cue's distance, fade or near-car box is wrong" % tag)
	guide.call(44.0, 0.075)
	if not is_equal_approx(float(hud._turn_alpha), 1.0):
		problems.append("%s: turn cue did not finish fading in by 150 ms" % tag)
	if not hud.edge_pointer().is_empty():
		problems.append("%s: the edge arrow stayed up beside the turn cue" % tag)
	Access.nav_hints = Access.Hints.QUIET
	if hud.turn_cue_layout().get("words") != "":
		problems.append("%s: Quiet showed a junction distance" % tag)
	guide.call(44.0, 0.01, true, 2)
	for language: String in ["pl", "en"]:
		Lang.code = language
		var ring: Dictionary = hud.turn_cue_layout()
		if ring.get("words") != Lang.pick("zjazd 2", "exit 2"):
			problems.append("%s: Quiet lost the roundabout's exit number in %s" % [tag, language])
	Access.nav_hints = Access.Hints.CLEAR
	guide.call(-1.0, 0.5)  # the cue fades out, a radio caption is up
	hud._ticker_left = 5.0
	guide.call(45.0, 0.01)
	if float(hud._ticker_left) > 0.41:
		problems.append("%s: Clear's top cue started over a radio caption that stayed up" % tag)
	guide.call(45.0, 0.2)  # fully in again for the checks below
	var clear: Dictionary = hud.turn_cue_layout()
	box = clear.get("box", Rect2())
	if clear.get("street") != " · Żelazna" or clear.get("words") != "45 m" \
			or not is_equal_approx(box.get_center().x, safe.get_center().x) \
			or not is_equal_approx(box.position.y, float(hud._top_y)):
		problems.append("%s: Clear missed the top-centre slot or the street name" % tag)
	Access.text_scale = Access.LARGE_TEXT
	hud.set_guide(true, Vector2.RIGHT, true, 600.0, -1, 0, "Aleja Żołnierzy Polski Walczącej",
			0, 0.01, false, 150.0, car, true, Vector2.ZERO)
	clear = hud.turn_cue_layout()
	box = clear.get("box", Rect2())
	if not String(clear.get("street", "")).ends_with("…") or box.size.x > 156.01 * pt or box.size.y > 24.01 * pt:
		problems.append("%s: Clear with large text overflowed its box or lost the ellipsis" % tag)
	Access.text_scale = prev_scale
	Lang.code = prev_lang
	Access.nav_hints = Access.Hints.BALANCED
	guide.call(9.0, 0.10)
	if not is_equal_approx(float(hud._turn_alpha), 0.5) or not hud.messages.nav_turn_busy:
		problems.append("%s: last 10 m did not fade the cue while keeping the turn quiet" % tag)
	guide.call(-1.0, 0.101)
	if not hud.turn_cue_layout().is_empty() or hud.messages.nav_turn_busy:
		problems.append("%s: the turn cue or hold survived the turn" % tag)
	var roof := car - Vector2.DOWN * 32.0 * pt
	hud.set_guide(true, Vector2.RIGHT, true, 600.0, -1, 0, "Żelazna", 0, 0.15, false,
			45.0, car, true, Vector2.ZERO, -1, roof)
	var lens: Dictionary = hud.turn_cue_layout()
	box = lens.get("box", Rect2())
	if not box.has_area() or not is_equal_approx(box.get_center().x, roof.x) \
			or not is_equal_approx(box.end.y, roof.y - 10.0 * pt) \
			or not is_equal_approx(box.size.y, 27.0 * pt) or float(lens.get("glyph", 0.0)) <= 17.0 * pt:
		problems.append("%s: the behind-the-car cue did not clear the roof with its larger chip" % tag)
	hud.set_guide(true, Vector2.RIGHT, true, 600.0, -1, 0, "Żelazna", 0, 0.15, false,
			45.0, offscreen, true, Vector2.ZERO, -1, Vector2.INF, true)
	box = hud.turn_cue_layout().get("box", Rect2())
	if not box.has_area() or not is_equal_approx(box.get_center().x, safe.get_center().x) \
			or not is_equal_approx(box.position.y, float(hud._top_y)):
		problems.append("%s: the cabin cue missed the top-centre slot with the car behind the lens" % tag)
	hud.set_turn_entrance(safe.position + safe.size * Vector2(0.45, 0.62), "Żelazna", 1.0)
	if not hud.turn_entrance_layout().is_empty():
		problems.append("%s: from the driver's seat the street name sits on the gauges" % tag)
	hud.set_turn_entrance(Vector2.INF, "", 0.0)
	guide.call(-1.0, 0.25)
	guide.call(-1.0, 0.01, false)
	if hud.edge_pointer().is_empty():
		problems.append("%s: the edge arrow disappeared off road" % tag)
	guide.call(-1.0, 0.01)
	Access.arrow = Access.ARROW_DIRECTION
	if hud.edge_pointer().is_empty():
		problems.append("%s: the edge arrow disappeared in Prosto" % tag)
	Access.arrow = Access.ARROW_ROUTE
	hud.flying = true
	if hud.edge_pointer().is_empty():
		problems.append("%s: the edge arrow disappeared in the helicopter" % tag)
	hud.flying = false
	hud.set_target(hud._target_inside().get_center(), "40 m", Color.WHITE, true)
	if not hud.edge_pointer().is_empty():
		problems.append("%s: the on-screen pin was treated as an edge target" % tag)
	hud.set_target(Vector2.ZERO, "", Color.WHITE, false)
	hud.set_guide(false, Vector2.ZERO, false, -1.0, 0, 0, "", 0, 0.20, true)


## Drive the route's entrance gate into the actual HUD layout. The lane-backed world point
## is already cached here, as covered for real Warsaw turns in check_road_arrow.
func _check_turn_entrance(hud: CanvasLayer, tag: String) -> void:
	var pt: float = hud.pt
	var safe: Rect2 = hud.safe_rect()
	var car := safe.get_center() + Vector2(28.0, 13.0) * pt
	var at := car + Vector2(90.0, 45.0) * pt
	var screen := [at]
	var projections: Array[Vector3] = []
	var tr := TargetRoute.new(hud)
	var track := RouteTrack.new(null)
	track.set_route(PackedVector2Array([Vector2.ZERO, Vector2(80, 0), Vector2(80, 80)]), PackedInt32Array())
	var turn: Dictionary = track.turns[0]
	var end := float(turn["end"])
	turn["entrance"] = Vector3(80.0, 0.0, 5.0)
	turn["entrance_street"] = "Żelazna"
	tr._shown = track
	tr._next = 0
	track.off_d = 0.0
	tr.project_entrance = func(p: Vector3) -> Vector2:
		projections.append(p)
		return screen[0]
	tr.entrance_projection = func(_p: Vector3) -> Vector2:
		return at
	hud.set_target(Vector2(safe.end.x * 2.0, car.y), "600 m", Color.WHITE, true)
	hud.set_guide(true, Vector2.RIGHT, true, 600.0, -1, 0, "Żelazna", 0, 0.15, false, 41.0, car, true, Vector2.ZERO)
	track.along = end - 40.01
	tr._entrance_tick(0.016)
	if not hud.turn_entrance_layout().is_empty() or not projections.is_empty():
		problems.append("%s: the entrance projected or drew beyond 40 road metres" % tag)
	track.along = end - 40.0
	tr._entrance_tick(0.016)
	var marker: Dictionary = hud.turn_entrance_layout()
	if marker.get("words") != "Żelazna" or marker.get("tip") != at \
			or marker.get("tip_size") != Vector2(10.0, 6.0) * pt or marker.get("alpha") != 1.0:
		problems.append("%s: Balanced did not show the name and 10 × 6 pt tip at the entrance" % tag)
	var cue: Dictionary = hud.turn_cue_layout()
	if float(cue.get("alpha", 1.0)) >= 1.0:
		problems.append("%s: both the car cue and street name were at full alpha" % tag)
	# F 2026-12-14 (Rondo Czterdziestolatka under the viaduct): a sightline grazing a deck's edge
	# must not blink the name; it goes only once the block has lasted ENTRANCE_STEADY_S.
	screen[0] = Vector2.INF
	tr._entrance_tick(0.016)
	if hud.turn_entrance_layout().get("tip") != at:
		problems.append("%s: a one-frame block of the sightline blinked the street name off" % tag)
	screen[0] = at
	tr._entrance_tick(0.016)
	screen[0] = Vector2.INF
	for k in ceili(TargetRoute.ENTRANCE_STEADY_S / 0.05) + 1:
		tr._entrance_tick(0.05)
	if not hud.turn_entrance_layout().is_empty() or cue.is_empty() or hud.turn_cue_layout().get("alpha") != 1.0:
		problems.append("%s: a hidden entrance drew a marker or weakened the distance cue" % tag)
	screen[0] = at
	tr._entrance_tick(0.016)
	if not hud.turn_entrance_layout().is_empty():
		problems.append("%s: a hidden name came back on one frame's clear sightline" % tag)
	for k in ceili(TargetRoute.ENTRANCE_STEADY_S / 0.05) + 1:
		tr._entrance_tick(0.05)
	if hud.turn_entrance_layout().get("tip") != at:
		problems.append("%s: the name did not come back once the entrance stayed in sight" % tag)
	screen[0] = Vector2.INF
	for k in ceili(TargetRoute.ENTRANCE_STEADY_S / 0.05) + 1:
		tr._entrance_tick(0.05)
	# Round a roundabout the distance stays 0 from entry to exit: with the exit's name hidden (the
	# viaduct's deck over Rondo Czterdziestolatka) the cue by the car still gives the exit number.
	hud.set_guide(true, Vector2.RIGHT, true, 600.0, 0, 0, "Aleje Jerozolimskie", 2, 0.20, false, 0.0, car, true, Vector2.ZERO)
	if hud.turn_cue_layout().get("words") != Lang.pick("zjazd 2", "exit 2") or hud.turn_cue_layout().get("alpha") != 1.0:
		problems.append("%s: inside a roundabout a hidden exit name left no cue by the car" % tag)
	if not hud.edge_pointer().is_empty():
		problems.append("%s: the hidden exit's fallback cue must take the edge arrow's place" % tag)
	track.along = end - 9.0
	hud.set_guide(true, Vector2.RIGHT, true, 600.0, -1, 0, "Żelazna", 0, 0.20, false, 9.0, car, true, Vector2.ZERO)
	tr._entrance_tick(0.016)
	if hud.turn_cue_layout().get("words") != "10 m" or hud.turn_cue_layout().get("alpha") != 1.0:
		problems.append("%s: a hidden entrance lost the distance cue in the last 10 m" % tag)
	track.along = end - 30.0
	hud.set_guide(true, Vector2.RIGHT, true, 600.0, -1, 0, "Żelazna", 0, 0.15, false, 30.0, car, true, Vector2.ZERO)
	screen[0] = at
	for k in ceili(TargetRoute.ENTRANCE_STEADY_S / 0.05) + 1:
		tr._entrance_tick(0.05)
	for blocked: Vector2 in [Vector2(safe.end.x + pt, at.y), car, Vector2(safe.get_center().x, 8.0 * pt),
			hud._minimap.get_global_rect().get_center()]:
		screen[0] = blocked
		tr._entrance_tick(0.016)
		if not hud.turn_entrance_layout().is_empty():
			problems.append("%s: the entrance drew outside the safe area, on the car or over a HUD panel" % tag)
	screen[0] = at
	tr._entrance_tick(0.016)
	Access.nav_hints = Access.Hints.QUIET
	marker = hud.turn_entrance_layout()
	if marker.get("words") != "" or marker.get("tip_size") != Vector2(20.0, 12.0) * pt \
			or marker.get("tip") != at - Vector2(0.0, 5.0) * pt:
		problems.append("%s: Quiet did not draw just the outlined tip above the entrance" % tag)
	Access.nav_hints = Access.Hints.CLEAR
	marker = hud.turn_entrance_layout()
	if marker.get("words") != "Żelazna" or marker.get("tip_size") != Vector2(24.0, 14.0) * pt \
			or hud.turn_cue_layout().get("alpha") != 1.0:
		problems.append("%s: Clear lost its name, larger tip or top cue" % tag)
	Access.nav_hints = Access.Hints.BALANCED
	turn["entrance_street"] = ""
	tr._entrance_tick(0.016)
	if hud.turn_entrance_layout().get("words") != "":
		problems.append("%s: an unnamed road did not show just the tip" % tag)
	turn["entrance_street"] = "Aleja Żołnierzy Polski Walczącej"
	tr._entrance_tick(0.016)
	marker = hud.turn_entrance_layout()
	if not String(marker.get("words", "")).ends_with("…") or hud._entrance_name_width > 140.0 * pt:
		problems.append("%s: a long entrance name did not fit with an ellipsis" % tag)
	turn["entrance_start"] = end
	turn["end"] = end + 6.0  # A compound bend may extend past the outgoing street's junction.
	track.along = end + 7.99
	tr._entrance_tick(0.016)
	if hud.turn_entrance_layout().get("alpha") != 1.0:
		problems.append("%s: the entrance faded before the car cleared 8 m" % tag)
	track.along = end + 8.0
	tr._next = track.next_turn()
	hud.set_guide(true, Vector2.RIGHT, true, 600.0, 0, 0, "", 0, 0.10, false, -1.0, car, true)
	tr._entrance_tick(0.10)
	if not is_equal_approx(float(hud.turn_entrance_layout().get("alpha", 0.0)), 0.5):
		problems.append("%s: the entrance was not halfway through its 200 ms exit fade" % tag)
	tr._entrance_tick(0.10)
	if not hud.turn_entrance_layout().is_empty():
		problems.append("%s: the entrance stayed after its 200 ms exit fade" % tag)
	tr.free()
	hud.set_target(Vector2.ZERO, "", Color.WHITE, false)
	hud.set_guide(false, Vector2.ZERO, false, -1.0, 0, 0, "", 0, 0.20, true)


## Janusz's ticket leaves the car visible and uses the regular owned-card controls.
func _check_choice_card(hud: CanvasLayer, safe: Rect2, pt: float, where: String) -> void:
	var card: Control = hud.get("_card")
	var face: Control = hud.get("_card_face")
	var box := card.get_global_rect()
	if not card.visible or not safe.grow(1.0).encloses(box) or box.intersects(hud.car_zone()):
		problems.append("%s: the offer is missing, outside the safe area or over the car" % where)
	if not face.is_visible_in_tree() or not box.encloses(face.get_global_rect()):
		problems.append("%s: the portrait is missing or outside the ticket" % where)
	var scrim: Control = hud.get("_card_scrim")
	if scrim.visible or bool(hud.get("_card_pad_modal")) or not bool(hud.get("_card_optional")):
		problems.append("%s: the side ticket can take over the HUD" % where)
	var button := (hud.get("_card_buttons") as Node).get_node_or_null("button0") as Button
	if button == null or not box.encloses(button.get_global_rect()) or button.size.y < MIN_TOUCH * pt - 0.5:
		problems.append("%s: START RACE has no accessible hit target inside the ticket" % where)
		return
	_check_text_fit(card, where)
	_closer.got = -1
	button.pressed.emit()
	if _closer.got != 0:
		problems.append("%s: START RACE did not reach the ticket's owner" % where)


## The close chip sends its own index to the card owner, and goes with that card.
func _check_card_close(hud: CanvasLayer, safe: Rect2, pt: float, where: String, as_index := 1) -> void:
	var x := hud.get("_card_x") as Control
	var card := hud.get("_card") as Control
	if x == null or not x.is_visible_in_tree():
		problems.append("%s: the card's ✕ is not shown" % where)
		return
	var r := x.get_global_rect()
	if r.size.x < MIN_TOUCH * pt - 0.5 or r.size.y < MIN_TOUCH * pt - 0.5:
		problems.append("%s: the card's ✕ is %.0fx%.0f pt, under 44" % [where, r.size.x / pt, r.size.y / pt])
	if not card.get_global_rect().grow(1.0).encloses(r) or not safe.grow(1.0).encloses(r):
		problems.append("%s: the card's ✕ is outside the card or the safe area (%s)" % [where, r])
	if int(hud.card_close()) != as_index:
		problems.append("%s: card_close() is %d, expected %d" % [where, hud.card_close(), as_index])
	_closer.got = -1
	hud.press_card_close()
	if _closer.got != as_index:
		problems.append("%s: the ✕ pressed %d for the card's owner, expected %d" % [where, _closer.got, as_index])
	# Another card shown takes the ✕ away.
	hud.show_card("X", "y", PackedStringArray(["OK"]), Color.WHITE)
	if x.visible or int(hud.card_close()) != -1:
		problems.append("%s: the next card kept the ✕" % where)
	hud.hide_card()


func _check_finger_hint(hud: CanvasLayer, bubbles: Control, tag: String) -> void:
	for s in [0, 1, 2]:  # Point, Classic with the arrows, Classic with the slider
		hud.clear_all()
		bubbles.clear()
		hud.set_scheme(mini(s, 1))
		hud.set_arrows_layout(s != 2)
		hud.ghost_finger(true)
		var hint: Rect2 = hud.finger_hint_rect()
		if not hud.panel_rects().has(hint):
			problems.append("%s PT-26: scheme %d: the ghost finger's hint %s takes no room" % [tag, s, _pts(hint, hud.pt)])
		_say(bubbles, "", hint.get_center() + Vector2(0.0, hint.size.y), "MARSZAŁKOWSKA: REMONT · ETAP 47 Z 312", "MARSZAŁKOWSKA ROADWORKS · PHASE 47 OF 312")
		bubbles.layout()
		for r: Rect2 in bubbles.rects:
			if r.intersects(hint):
				problems.append("%s PT-26: scheme %d: a bubble %s covers the steering hint %s" % [tag, s, _pts(r, hud.pt), _pts(hint, hud.pt)])
		hud.ghost_finger(false)
		if hud.panel_rects().has(hint):
			problems.append("%s PT-26: the hint's room stays after the finger goes" % tag)
	hud.set_scheme(0)
	hud.set_arrows_layout(true)
	bubbles.clear()
	hud.clear_all()


## The slider loop (tester 2026-12-05): a thumb that lands on an end of the hinted steering strip
## steers that way at once (before, the strip centred under the thumb and steered zero); one that
## lands off the hint still starts at zero; the knob shows at rest and grows when pressed.
func _check_strip(hud: CanvasLayer, tag: String) -> void:
	var pt: float = hud.pt
	for lefty in [false, true]:
		hud.clear_all()
		hud.set_left_handed(lefty)
		hud.set_scheme(1)
		hud.set_arrows_layout(false)
		var side := "left-handed" if lefty else "right-handed"
		var o: Vector2 = hud.call("_strip_hint_centre")
		for dir in [-1.0, 1.0]:
			hud.release_all()
			var at := o + Vector2(dir * 44.0 * pt, 0.0)
			var ev := InputEventScreenTouch.new()
			ev.index = 0
			ev.pressed = true
			ev.position = at
			hud.call("_input", ev)
			var sx: float = (hud.get("stick") as Vector2).x
			if signf(sx) != dir or absf(sx) < 0.9:
				problems.append("%s strip (%s): a thumb on the hint's %s arrow steers %.2f, not full that way" % [tag, side, "left" if dir < 0 else "right", sx])
			ev.pressed = false
			hud.call("_input", ev)
		# Off the hint (higher up the screen), the strip still centres under the thumb.
		var off := o + Vector2(0.0, -80.0 * pt)
		var ev2 := InputEventScreenTouch.new()
		ev2.index = 0
		ev2.pressed = true
		ev2.position = off
		hud.call("_input", ev2)
		if hud.call("_on_strip_hint", off) or absf((hud.get("stick") as Vector2).x) > 0.001:
			problems.append("%s strip (%s): a thumb off the hint does not start at zero" % [tag, side])
		ev2.pressed = false
		hud.call("_input", ev2)
	# The controls plan PR 2: a right thumb that just misses GAZ (on open road beside it) keeps the
	# steering thumb steering; two fingers that really spread still make a pinch.
	hud.set_left_handed(false)
	hud.release_all()
	var o: Vector2 = hud.call("_strip_hint_centre")
	var start := o + Vector2(0.0, -80.0 * pt)
	_press(hud, 0, start, true)
	var miss: Vector2 = hud.call("_gas_centre") + Vector2(0.0, -(float(hud.GAS_REACH) + 12.0) * pt)
	_press(hud, 1, miss, true)
	_slide(hud, 0, start + Vector2(30.0 * pt, 0.0))
	if int(hud.get("_stick_index")) != 0 or (hud.get("stick") as Vector2).x < 0.5:
		problems.append("%s strip: a thumb that just missed GAZ took the steering away (stick %s)" % [tag, hud.get("stick")])
	_press(hud, 1, miss, false)
	_press(hud, 0, start, false)
	var a := Vector2((hud.get("_screen") as Vector2).x * 0.3, o.y - 120.0 * pt)
	_press(hud, 0, a, true)
	_press(hud, 1, a + Vector2(40.0 * pt, -30.0 * pt), true)
	_slide(hud, 1, a + Vector2(90.0 * pt, -60.0 * pt))
	if int(hud.get("_stick_index")) != -1:
		problems.append("%s strip: two fingers spreading on open screen did not make a pinch" % tag)
	hud.release_all()
	var r0: float = hud.strip_knob_r(0.0)
	var r1: float = hud.strip_knob_r(float(hud.STRIP_KNOB_GROW))
	if not is_equal_approx(r0, float(hud.STRIP_KNOB_REST)) or not is_equal_approx(r1, float(hud.STRIP_KNOB_HELD)) or r1 <= r0:
		problems.append("%s strip: the knob does not grow from %.0f to %.0f pt (%.1f -> %.1f)" % [tag, float(hud.STRIP_KNOB_REST), float(hud.STRIP_KNOB_HELD), r0, r1])
	_check_strip_centre(hud, tag)


## The slider's centre never moves (F 2026-12-22): after a swipe of any length the thumb back where it
## began steers straight, both ways and both hands, for a thumb on the hinted strip and a floating one.
## Travel is full at the strip's end, a strip begun at the screen's edge still reaches full lock both
## ways, and a second finger never takes a thumb on the hint into a pinch.
func _check_strip_centre(hud: CanvasLayer, tag: String) -> void:
	var pt: float = hud.pt
	var r := float(hud.STICK_R) * pt
	for lefty in [false, true]:
		hud.release_all()
		hud.set_left_handed(lefty)
		hud.set_scheme(1)
		hud.set_arrows_layout(false)
		var side := "left-handed" if lefty else "right-handed"
		var o: Vector2 = hud.call("_strip_hint_centre")
		for from: Vector2 in [o, o + Vector2(0.0, -80.0 * pt)]:
			var what := "on the hint" if from == o else "floating"
			_press(hud, 0, from, true)
			for swipe: float in [40.0, 60.0, -60.0, 80.0, -80.0, 120.0]:
				_slide(hud, 0, from + Vector2(swipe * pt, 0.0))
				var full: float = (hud.get("stick") as Vector2).x
				var knob: float = (hud.get("_stick_point") as Vector2).x - from.x
				if absf(swipe) >= float(hud.STICK_R) and (absf(full - signf(swipe)) > 0.001 or absf(knob - signf(swipe) * r) > 0.01):
					problems.append("%s strip (%s, %s): a %.0f pt swipe gives %.2f with the knob at %.1f pt, not full at the strip's end" % [tag, side, what, swipe, full, knob / pt])
				_slide(hud, 0, from)
				var back: float = (hud.get("stick") as Vector2).x
				if absf(back) > 0.001:
					problems.append("%s strip (%s, %s): %.0f pt and back steers %.2f, not straight" % [tag, side, what, swipe, back])
			if from == o:
				_press(hud, 1, o + Vector2(0.0, -60.0 * pt), true)
				_slide(hud, 1, o + Vector2(0.0, -160.0 * pt))
				if int(hud.get("_stick_index")) != 0:
					problems.append("%s strip (%s): a second finger took the strip thumb into a pinch" % [tag, side])
				_press(hud, 1, o + Vector2(0.0, -160.0 * pt), false)
			_press(hud, 0, from, false)
		var wide: float = (hud.get("_screen") as Vector2).x
		var edge := wide - 4.0 * pt if lefty else 4.0 * pt
		_press(hud, 0, Vector2(edge, o.y - 80.0 * pt), true)
		for at: float in [0.0 if not lefty else wide, edge + (90.0 if not lefty else -90.0) * pt]:
			_slide(hud, 0, Vector2(at, o.y - 80.0 * pt))
			if absf((hud.get("stick") as Vector2).x) < 0.999:
				problems.append("%s strip (%s): begun at the screen's edge, one way stops at %.2f of full" % [tag, side, (hud.get("stick") as Vector2).x])
		_press(hud, 0, Vector2(edge, o.y - 80.0 * pt), false)
		for off: float in [14.0, 25.0, 40.0]:  # a thumb landing near the edge does not steer by itself
			var land := Vector2(wide - off * pt if lefty else off * pt, o.y - 80.0 * pt)
			_press(hud, 0, land, true)
			var start: float = (hud.get("stick") as Vector2).x
			_slide(hud, 0, Vector2(wide if lefty else 0.0, land.y))
			var out: float = absf((hud.get("stick") as Vector2).x)
			_slide(hud, 0, land + Vector2((-90.0 if lefty else 90.0) * pt, 0.0))
			var inward: float = absf((hud.get("stick") as Vector2).x)
			_slide(hud, 0, land)
			var back: float = (hud.get("stick") as Vector2).x
			if absf(start) > 0.001 or absf(back) > 0.001 or out < 0.999 or inward < 0.999:
				problems.append("%s strip (%s): %.0f pt from the edge it lands at %.2f, reaches %.2f / %.2f and comes back to %.2f" % [tag, side, off, start, out, inward, back])
			_press(hud, 0, land, false)
	hud.set_left_handed(false)
	hud.release_all()


func _press(hud: CanvasLayer, i: int, at: Vector2, down: bool) -> void:
	hud.call("_input", _touch(i, at, down))


func _slide(hud: CanvasLayer, i: int, at: Vector2) -> void:
	var ev := InputEventScreenDrag.new()
	ev.index = i
	ev.position = at
	hud.call("_input", ev)


## F 2026-11-13: the arrows layout (a Settings choice; the slider is the default since 2026-11-14). In both hands' layouts: the two arrows, GAZ
## and HAMULEC are touch targets of 44 pt or more, inside the safe area, apart from each other and
## in the HUD's no-go rects, the left arrow left of the right one; a finger down on an arrow steers
## that way, rolling onto the other switches, lifting lets go; and drive_controls.gd ramps a held
## arrow from ARROW_START to full lock in ARROW_RAMP s.
func _check_arrows(hud: CanvasLayer, tag: String) -> void:
	var pt: float = hud.pt
	var safe: Rect2 = hud.get("_safe")
	for lefty in [false, true]:
		hud.clear_all()
		hud.set_left_handed(lefty)
		hud.set_scheme(1)
		hud.set_arrows_layout(true)
		var side := "left-handed" if lefty else "right-handed"
		var tt: Dictionary = hud.touch_targets()
		var names := ["steer_left", "steer_right", "gas", "brake"]
		for n in names:
			if not tt.has(n):
				problems.append("%s arrows (%s): no %s" % [tag, side, n])
				continue
			var r: Rect2 = tt[n]
			if minf(r.size.x, r.size.y) < 44.0 * pt - 0.5:
				problems.append("%s arrows (%s): %s %s is under 44 pt" % [tag, side, n, _pts(r, pt)])
			if not safe.encloses(r):
				problems.append("%s arrows (%s): %s %s leaves the safe area" % [tag, side, n, _pts(r, pt)])
		if names.all(func(n): return tt.has(n)):
			for i in names.size():
				for j in range(i + 1, names.size()):
					if (tt[names[i]] as Rect2).intersects(tt[names[j]]):
						problems.append("%s arrows (%s): %s overlaps %s" % [tag, side, names[i], names[j]])
			if (tt["steer_left"] as Rect2).get_center().x >= (tt["steer_right"] as Rect2).get_center().x:
				problems.append("%s arrows (%s): the left arrow is not left of the right one" % [tag, side])
			var rects: Array = hud.call("_pedal_rects")
			for n in ["steer_left", "steer_right"]:
				if not rects.any(func(r: Rect2): return r.encloses(tt[n])):
					problems.append("%s arrows (%s): %s is not in the no-go rects" % [tag, side, n])
			var lc: Vector2 = (tt["steer_left"] as Rect2).get_center()
			var rc: Vector2 = (tt["steer_right"] as Rect2).get_center()
			hud.call("_input", _touch(5, lc, true))
			var a: int = hud.arrows()
			var drag := InputEventScreenDrag.new()
			drag.index = 5
			drag.position = rc
			hud.call("_input", drag)
			var b: int = hud.arrows()
			hud.call("_input", _touch(5, rc, false))
			var c: int = hud.arrows()
			if a != 1 or b != -1 or c != 0:
				problems.append("%s arrows (%s): left down, roll right, lift gave %d, %d, %d (want 1, -1, 0)" % [tag, side, a, b, c])
	hud.set_left_handed(false)
	hud.set_scheme(0)
	hud.clear_all()
	# The ramp.
	var controls = load("res://scripts/drive_controls.gd").new()
	var car = load("res://scripts/car.gd").new()
	controls.scheme = 1
	controls.arrows = 1
	controls.drive(car, Vector2.ZERO, false, {}, true, false, 0.0, 1.0 / 60.0)
	var first: float = car.steer
	for i in 30:
		controls.drive(car, Vector2.ZERO, false, {}, true, false, 0.0, 1.0 / 60.0)
	var full: float = car.steer
	controls.arrows = -1
	controls.drive(car, Vector2.ZERO, false, {}, true, false, 0.0, 1.0 / 60.0)
	var flip: float = car.steer
	controls.arrows = 0
	controls.drive(car, Vector2.ZERO, false, {}, true, false, 0.0, 1.0 / 60.0)
	var none: float = car.steer
	# The keyboard (the iPhone app on a Mac, 2026-12-03): a held D or → ramps exactly like the
	# right arrow; before, a key gave full lock in its first frame and every tap jerked the car.
	var kfirst := 0.0
	var kfull := 0.0
	var kflip := 0.0
	controls.release()
	for i in 31:
		controls.drive(car, Vector2.ZERO, false, {"right": true, "up": true}, false, false, 0.0, 1.0 / 60.0)
		if i == 0:
			kfirst = car.steer
	kfull = car.steer
	controls.drive(car, Vector2.ZERO, false, {"left": true, "up": true}, false, false, 0.0, 1.0 / 60.0)
	kflip = car.steer
	controls.drive(car, Vector2.ZERO, false, {"up": true}, false, false, 0.0, 1.0 / 60.0)
	var knone: float = car.steer
	car.free()
	if absf(kfirst + controls.ARROW_START) > 0.02 or not is_equal_approx(kfull, -1.0) or absf(kflip - controls.ARROW_START) > 0.02 or knone != 0.0:
		problems.append("%s keys: D held gave %.2f at once, %.2f after 0.5 s, A then %.2f, let go %.2f (want -%.2f, -1, %.2f, 0)"
				% [tag, kfirst, kfull, kflip, knone, controls.ARROW_START, controls.ARROW_START])
	if absf(first - controls.ARROW_START) > 0.02 or not is_equal_approx(full, 1.0) or absf(flip + controls.ARROW_START) > 0.02 or none != 0.0:
		problems.append("%s arrows: the ramp gave %.2f at once, %.2f after 0.5 s, %.2f on the other arrow, %.2f let go (want %.2f, 1, -%.2f, 0)"
				% [tag, first, full, flip, none, controls.ARROW_START, controls.ARROW_START])


static func _touch(index: int, at: Vector2, down: bool) -> InputEventScreenTouch:
	var t := InputEventScreenTouch.new()
	t.index = index
	t.position = at
	t.pressed = down
	return t


## A speech bubble from a speaker standing at screen point `p`.
func _say(bubbles: Control, who: String, p: Vector2, pl: String, en: String) -> void:
	var anchor := func() -> Vector3: return Vector3(p.x, p.y, 0.0)
	_speakers[who] = anchor
	# A person's quest line is the fixed panel's now (F 2026-11-16); these scenes test where a floating
	# caption goes, so the speaker is a non-person ("Nawigacja") for the bubble's layout.
	var speaker := "Nawigacja" if Portraits.has_face(who) else who
	bubbles.say(anchor, speaker, pl, en, 4.0, Color("#ff9a3c"), 0.0)


func _check_state(hud: CanvasLayer, bubbles: Control, where: String) -> void:
	var pt: float = hud.pt
	var safe: Rect2 = hud.safe_rect()
	var targets: Dictionary = hud.touch_targets()
	for k in targets:
		_check_touch("%s %s" % [where, k], targets[k], pt, safe)
	var rects: Dictionary = hud.named_rects()
	if hud._view_allowed and not hud.flying and not hud.race_view:
		var camera: Rect2 = hud._view_button.get_global_rect()
		if not hud._view_button.is_visible_in_tree() or not is_equal_approx(camera.position.y, hud._gear.position.y):
			problems.append("%s: missing top-row camera" % where)
		for other: Control in [hud._phone_button, hud._speed, hud._pill, hud._radio_button, hud._skip_button, hud._status]:
			if other.visible and camera.intersects(other.get_global_rect()):
				problems.append("%s: camera overlaps %s" % [where, other.name])
	if hud.touch_off:
		# Desktop: --no-touch: no pedal, brake or climb pad to press, none taking room.
		for k in targets.keys() + rects.keys():
			if String(k) in ["brake", "gas", "climb", "sink"] or String(k).begins_with("pedal"):
				problems.append("%s: %s is on screen with --no-touch" % [where, k])
	var i := 0
	for r in bubbles.rects:
		rects["bubble%d" % i] = r
		i += 1
	var names := rects.keys()
	for a in names.size():
		var ra: Rect2 = rects[names[a]]
		if not safe.grow(0.5).encloses(ra):
			problems.append("%s: %s %s is outside the safe area %s" % [where, names[a], _pts(ra, pt), _pts(safe, pt)])
		for b in range(a + 1, names.size()):
			var rb: Rect2 = rects[names[b]]
			if ra.intersection(rb).get_area() > pt * pt:
				problems.append("%s: %s %s overlaps %s %s" % [where, names[a], _pts(ra, pt), names[b], _pts(rb, pt)])
	# The passing panels keep clear of the player's car (the middle of the screen); loop 2d-1: so
	# does a Łuber card (the side card).
	var keep_clear := ["ticker", "toast", "note", "info", "perf", "banner"]
	# HUD messages PR 2 (critique S2 "cards cover the car"): any card, while the car moves.
	if where.contains(" ride") or int(hud.get("_kmh")) >= hud.KEEP_CLEAR_KMH:
		keep_clear.append("card")
	for n in keep_clear:
		if rects.has(n) and (rects[n] as Rect2).intersects(hud.car_zone()):
			problems.append("%s: %s %s covers the car's spot %s" % [where, n, _pts(rects[n], pt), _pts(hud.car_zone(), pt)])
	var unplaced: Array = hud.unplaced()
	if not unplaced.is_empty():
		problems.append("%s: no room for %s" % [where, ", ".join(unplaced)])
		if "card" in unplaced:
			# Loop 2d-1: how big the card wanted to be, in points.
			problems.append("%s:   (the card %s pt)" % [where, hud._card.get_combined_minimum_size() / pt])
	if not hud.forced().is_empty():
		problems.append("%s: the card stands over something (no clear spot)" % where)
	for n in hud.waiting():
		_waits.append("%s in %s" % [n, where])
	var fit: Dictionary = hud.fitted()
	for n in fit:
		if Access.text_scale <= 1.0:
			problems.append("%s: %s shrank its text at the normal size" % [where, n])
		elif float(fit[n]) < 1.0 - 0.001:
			problems.append("%s: %s's text is below the normal size (x%.2f)" % [where, n, fit[n]])
		else:
			_fitted.append("%s x%.2f in %s" % [n, fit[n], where])
	if bubbles.overlaps > 0:
		_waits.append("%d speech bubble(s) in %s" % [bubbles.overlaps, where])
	_check_fonts(hud, where, pt)
	for body in ["_card_body", "_card_body_en", "_ticker_label", "_ticker_sub", "_toast", "_toast_gloss", "_status_title", "_status_distance", "_status_clock",
			 "_info_pl", "_info_en", "_note_body", "_police_pl", "_police_en"]:
		var l: Label = hud.get(body)
		if l.is_visible_in_tree() and l.get_theme_font_size("font_size") < MIN_BODY * pt - 0.5:
			problems.append("%s: %s is %.1f pt (body text needs %.0f)" % [where, body, l.get_theme_font_size("font_size") / pt, MIN_BODY])
	for s in [bubbles.LINE_SIZE, bubbles.SUB_SIZE]:
		if s < MIN_BODY:
			problems.append("%s: a speech bubble's text is %.0f pt" % [where, s])
	for s in [bubbles.NAME_SIZE, hud.T_LABEL]:
		if s < MIN_LABEL:
			problems.append("%s: a label is %.0f pt" % [where, s])
	if verbose:
		var parts := PackedStringArray()
		for k in rects:
			parts.append("%s %s" % [k, _pts(rects[k], pt)])
		print("  %s: %d targets · %s" % [where, targets.size(), " · ".join(parts)])


func _check_touch(where: String, r: Rect2, pt: float, safe: Rect2) -> void:
	if r.size.x < MIN_TOUCH * pt - 0.5 or r.size.y < MIN_TOUCH * pt - 0.5:
		problems.append("%s: %.0f x %.0f pt, under %.0f pt" % [where, r.size.x / pt, r.size.y / pt, MIN_TOUCH])
	if not safe.grow(0.5).encloses(r):
		problems.append("%s: %s is outside the safe area %s" % [where, _pts(r, pt), _pts(safe, pt)])


## Every visible label and button text under `node` is at least 11 pt.
func _check_fonts(node: Node, where: String, pt: float) -> void:
	for c in node.find_children("*", "Control", true, false):
		var ctl := c as Control
		if not ctl.is_visible_in_tree():
			continue
		if (ctl is Label and (ctl as Label).text != "") or (ctl is Button and (ctl as Button).text != ""):
			var fs := ctl.get_theme_font_size("font_size")
			if fs < MIN_LABEL * pt - 0.5:
				problems.append("%s: '%s' is %.1f pt" % [where, ctl.get("text"), fs / pt])
			# The words on a button fit inside it (a label that isn't cut short on purpose).
			var button := _button_of(ctl)
			# A wrapped label (a KOLEKCJA tile's line) fits by wrapping, so only one-line words are measured.
			if ctl is Label and button != null and not (ctl as Label).clip_text and (ctl as Label).autowrap_mode == TextServer.AUTOWRAP_OFF:
				var w := ctl.get_theme_font("font").get_string_size((ctl as Label).text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
				if w > button.size.x - 2.0:
					problems.append("%s: '%s' (%.0f pt) is wider than its button (%.0f pt)" % [where, (ctl as Label).text, w / pt, button.size.x / pt])


## The button a label sits on (two levels up: Button > words > Label), if any.
static func _button_of(c: Control) -> Button:
	var p := c.get_parent()
	if p != null and p.get_parent() is Button:
		return p.get_parent() as Button
	return null


static func _pts(r: Rect2, pt: float) -> String:
	return "(%.0f,%.0f %.0fx%.0f pt)" % [r.position.x / pt, r.position.y / pt, r.size.x / pt, r.size.y / pt]


## F's map ask (2026-11-16, map_track.gd; the minimal map 2026-11-17): a "?" for a First step not
## done is painted (not on the minimap), a tap on it tells the teaser and offers TRACK, which pins
## the step's place and the NEXT line shows it tracked (gold, ◆), a tap on NEXT looks at it; ticking
## the step takes the "?" away. A friend's dot (on the full map in any context) tapped: its name and
## line, ROUTE (its start becomes the pin) and DETAILS (the QUESTS screen on that questline), each a
## MIN_TOUCH target inside the safe area, clear of the note and of QUESTS.
func _check_map_track(hud: CanvasLayer, fm: Control, where: String, pt: float, safe: Rect2) -> void:
	where += " track"
	var mk: MapMarkers = hud.markers
	# Street moments keep off the places the player is sent to (crash_scenes.gd `entrance_near`).
	mk.set_target(Vector2(900.0, 900.0), Color.WHITE)
	if not mk.entrance_near(Vector2(920.0, 900.0), 35.0) or mk.entrance_near(Vector2(940.0, 900.0), 35.0):
		problems.append(where + " entrance_near must cover the target within its reach only")
	mk.set_target(Vector2.INF, Color.WHITE)
	var arc := preload("res://scripts/story_arc.gd").rows({"tajny_owed": 1}, {"kebab": 1})
	fm.set_next(arc[0].title, Vector2.INF, "tajny")
	fm.set_book({"arc": arc, "steps": [{"id": "garage", "pl": "M", "en": "M", "done": false,
			"entry": {"at": Vector2.ONE, "id": "garage", "action": "", "colour": Color.RED}}]})
	fm._next_tapped()
	if fm.next_info.id != "arc_tajny" or not fm._screen.visible or fm._screen.tab != "story" or fm._screen.pick != 0:
		problems.append(where + " word-only chapter must open STORY before a nearby garage")
	fm.close_screen()
	# Who is in the chapter shows without a scroll (the first one's face, so their name too), also over two buttons and with the friend's words in it
	# (31 Dec: both had pushed the people under the fold).
	var chairs := _story_fact("chairs", Vector2(200.0, 100.0))
	chairs["who"] = ["Aga z IT", "Aga from IT"]
	fm.set_book({"stories": [chairs], "arc": preload("res://scripts/story_arc.gd").rows({"qdone_tajny": 1, "qdone_tesla": 1, "qdone_padel": 1}, {})})
	fm.open_screen("", "arc_chairs")
	await process_frame
	await process_frame
	var cast: Array = fm._screen.picked().get("cast", [])
	if cast.is_empty() or fm._screen.find_child("b_start", true, false) == null:
		problems.append(where + " the chair race's chapter has no people or no CALL (the check needs both)")
	elif safe.size.x > safe.size.y:
		var first := fm._screen.find_child("cast_" + str(cast[0]["face"]), true, false) as Control
		var view := (fm._screen.find_child("detail_scroll", true, false) as Control).get_global_rect()
		if first == null or (first.get_child(0) as Control).get_global_rect().end.y > view.end.y + 1.0:
			problems.append("%s who is in the story is under the fold (%s in %s)" % [where, first.get_global_rect() if first != null else Rect2(), view])
	fm.close_screen()
	var rules := preload("res://scripts/phone_rules.gd")
	var pin := {"pl": "TEST", "en": "TEST", "at": Vector2.ONE, "colour": Color.RED, "order": true, "id": "food"}
	fm.quit_what = rules.words("pickup_title")
	fm.set_book({"now": rules.pickup_entry(pin, false), "arc": arc}, pin)
	fm._next_tapped()
	# Hub v3 (#1615): the pickup's NOW line and its QUIT sit on the ZADANIA tab ("story"), not "jobs".
	var quit_b := fm._screen.find_child("quit_quest", true, false) as Control
	if fm.next_info.id != "pickup" or quit_b == null or not quit_b.is_visible_in_tree():
		problems.append(where + " NEXT must open pickup NOW with QUIT")
	fm.close_screen()
	fm.quit_what = []
	fm.set_next([], Vector2.INF)
	fm.set_book({"steps": [{"id": "garage", "pl": "M", "en": "M", "locked": true}]})
	if not fm.next_info.is_empty():
		problems.append(where + " a locked workshop won NEXT")
	fm.set_book({"car": Vector2(10.0, 20.0)})
	await process_frame
	var picked: Array = []
	var on_pick := func(e: Dictionary) -> void: picked.append(e)
	fm.quest_picked.connect(on_pick)
	var tap := func(p: Vector2) -> void:
		fm.centre = p + Vector2(40.0, 40.0)
		fm.call("_place")
		var sp: Vector2 = fm.to_screen(p)
		for down in [true, false]:
			fm._input(_touch_ev(0, sp, down))
	# "?" marks.
	var at := Vector2(-250.0, -80.0)
	mk.put_all(MapTrack.OWNER, MapTrack.unknown_marks({}, {"garage": at}, {}))
	await process_frame
	var with_q := await _full_tris(hud, fm)
	mk.clear(MapTrack.OWNER)
	var without_q := await _full_tris(hud, fm)
	if with_q <= without_q:
		problems.append("%s: a \"?\" adds nothing to the full map's paint (%d, %d)" % [where, with_q, without_q])
	mk.put_all(MapTrack.OWNER, MapTrack.unknown_marks({}, {"garage": at}, {}))
	var mini_before := mk.shown(MapMarkers.Layer.UNKNOWN, MapMarkers.View.MINIMAP, MapMarkers.Context.FREE)["at"] as PackedVector2Array
	if not mini_before.is_empty():
		problems.append("%s: the \"?\" shows on the minimap" % where)
	tap.call(at)
	await process_frame
	var rs2: Dictionary = fm.rects()
	var note := fm.get("_note") as Control
	var teaser: Array = MapTrack.teaser("garage")
	var text := ((note.get_child(0) as VBoxContainer).get_child(0) as Label).text
	if not note.visible or not rs2.has("offer") or not (text == str(teaser[0]) or text == str(teaser[1])):
		problems.append("%s: a tap on the \"?\" did not tell the teaser and offer TRACK (note %s, offer %s, \"%s\")" % [where, note.visible, rs2.has("offer"), text])
	else:
		_check_touch(where + " offer", rs2["offer"], pt, safe)
		# v2: the place card is a ticket with its buttons inside at its foot, clear of the tabs and MY CAR.
		if not (rs2["note"] as Rect2).grow(0.5).encloses(rs2["offer"]):
			problems.append("%s: the TRACK offer is not inside the place card" % where)
		# Hub v3 (14 Dec side-by-side): the place sheet stays inside the safe area (its words' old
		# minimum once pushed it 40 pt past the edge), and the chips' fills are solid (a see-through
		# gold tint washed out to a pale blot on the light map).
		if not safe.grow(0.5).encloses(rs2["note"]):
			problems.append("%s: the place sheet %s leaves the safe area" % [where, _pts(rs2["note"], pt)])
		for c: Button in fm.get("_chips"):
			var cb := c.get_theme_stylebox("normal") as StyleBoxFlat
			if cb != null and cb.bg_color.a < 0.9:
				problems.append("%s: the %s chip's fill is see-through (%.2f)" % [where, c.name, cb.bg_color.a])
		for k in ["tabs", "my_car", "chips"]:
			if rs2.has(k) and (rs2["note"] as Rect2).intersects(rs2[k]):
				problems.append("%s: the place card overlaps the %s" % [where, k])
		(fm.get("_offer") as Button).pressed.emit()
		await process_frame
		var nx := fm.get("_next") as Button
		if str(fm.quest_pick.get("id", "")) != "unknown_garage" or picked.is_empty() or picked.back()["id"] != "unknown_garage" or fm.quest_pick["at"] != at:
			problems.append("%s: TRACK on the \"?\" did not pin its place (%s)" % [where, fm.quest_pick])
		elif not nx.visible or not nx.text.begins_with("◆"):
			problems.append("%s: the NEXT line does not show the tracked \"?\" (%s)" % [where, nx.text])
		else:
			fm.centre = Vector2.ZERO
			nx.pressed.emit()
			if fm.centre.distance_to(at) > 1.0:
				problems.append("%s: a tap on the tracked NEXT line did not look at it" % where)
	# The step ticked: the "?" goes.
	mk.put_all(MapTrack.OWNER, MapTrack.unknown_marks({"fs_garage": 7}, {"garage": at}, {}))
	fm.quest_pick = {}
	var ticked := await _full_tris(hud, fm)
	if ticked != without_q:
		problems.append("%s: the \"?\" is still painted once its step is ticked (%d, want %d)" % [where, ticked, without_q])
	mk.clear(MapTrack.OWNER)
	# A friend's dot: the note, ROUTE and DETAILS.
	var dot := Vector2(220.0, 140.0)
	mk.put_all("stories", [{"layer": MapMarkers.Layer.STORY, "at": dot, "colour": Color.PURPLE, "group": "story",
			"extra": {"id": "rave", "name": "Sekretny rave pod mostem Poniatowskiego", "blurb": "Bas pod mostem, Lekti gra do rana", "small": false}}])
	fm.set_book({"car": Vector2(10.0, 20.0), "stories": [_story_fact("rave", dot)]})
	await process_frame
	tap.call(dot)
	await process_frame
	var rs3: Dictionary = fm.rects()
	if not rs3.has("note") or not rs3.has("offer") or not rs3.has("details"):
		problems.append("%s: a tap on a friend's dot did not show its line, ROUTE and DETAILS (%s)" % [where, rs3.keys()])
	else:
		for k in ["offer", "details"]:
			_check_touch(where + " dot " + k, rs3[k], pt, safe)
		# v2: ROUTE and DETAILS sit inside the place card (a ticket), apart; the card clear of the rest.
		for k in ["offer", "details"]:
			if not (rs3["note"] as Rect2).grow(0.5).encloses(rs3[k]):
				problems.append("%s: the dot's %s is not inside its card" % [where, k])
		var ks := ["note", "tabs", "close", "my_car", "chips"]
		for i in ks.size():
			for j in range(i + 1, ks.size()):
				if rs3.has(ks[i]) and rs3.has(ks[j]) and (rs3[ks[i]] as Rect2).intersects(rs3[ks[j]]):
					problems.append("%s: the dot's %s and %s overlap" % [where, ks[i], ks[j]])
		if (rs3["offer"] as Rect2).intersects(rs3["details"]):
			problems.append("%s: the dot's ROUTE and DETAILS overlap" % where)
		_check_fonts(note, where + " dot", pt)
		(fm.get("_details") as Button).pressed.emit()
		await process_frame
		var scr: Control = fm.get("_screen")
		if not scr.visible or str(scr.picked().get("id", "")) != "story_rave":
			problems.append("%s: DETAILS did not open QUESTS on the questline (%s)" % [where, scr.picked().get("id", "")])
		fm.close_screen()
		tap.call(dot)
		await process_frame
		(fm.get("_offer") as Button).pressed.emit()
		await process_frame
		if str(fm.quest_pick.get("id", "")) != "start_rave" or fm.quest_pick.get("at", Vector2.INF) != dot:
			problems.append("%s: ROUTE on the dot did not pin the questline's start (%s)" % [where, fm.quest_pick])
	# iPhone 14 Dec: the card has a ✕ inside its corner, and a tap on the map beside it closes it.
	tap.call(dot)
	await process_frame
	var rs4: Dictionary = fm.rects()
	if not rs4.has("note_close"):
		problems.append("%s: the place card has no ✕" % where)
	else:
		_check_touch(where + " card ✕", rs4["note_close"], pt, safe)
		if not (rs4["note"] as Rect2).grow(0.5).encloses(rs4["note_close"]):
			problems.append("%s: the card's ✕ is not inside the card" % where)
		for k in ["offer", "details"]:
			if rs4.has(k) and (rs4[k] as Rect2).intersects(rs4["note_close"]):
				problems.append("%s: the card's ✕ overlaps its %s" % [where, k])
		(fm.get("_note_close") as Button).pressed.emit()
		await process_frame
		if (fm.get("_note") as Control).visible or (fm.get("_note_close") as Control).visible:
			problems.append("%s: the card's ✕ did not close it" % where)
	tap.call(dot)
	await process_frame
	var away: Vector2 = fm.to_screen(dot) + Vector2(-160.0, -90.0) * pt
	if (fm.get("_note") as Control).visible and not bool(fm.call("_over_ui", away)):
		tap.call(fm.call("to_map", away))
		await process_frame
		if (fm.get("_note") as Control).visible:
			problems.append("%s: a tap on the map beside the place card did not close it" % where)
	fm.quest_picked.disconnect(on_pick)
	mk.clear("stories")
	fm.quest_pick = {}
	fm.set_book({})
	await process_frame


## The full map's triangle count for one paint (its overlay draws in the HUD's batch).
func _full_tris(hud: CanvasLayer, fm: Control) -> int:
	var o: Control = fm.get("_overlay")
	var got := [-1]
	var read := func() -> void: got[0] = (hud.get("_tri_pts") as PackedVector2Array).size()
	o.draw.connect(read)
	o.queue_redraw()
	await process_frame
	await process_frame
	o.draw.disconnect(read)
	return got[0]


## The map's coach marks (hints.gd, 2026-11-17): QUESTS first (over its button), then a friend's dot
## (under the NEXT line), then the hold (bottom centre); each inside the safe area and clear of the
## buttons, gone when its thing is done or the QUESTS screen comes up, once each; none without hints.
func _check_map_coach(fm: Control, where: String, pt: float, safe: Rect2) -> void:
	where += " coach"
	var mk: MapMarkers = fm.markers
	var dot := Vector2(220.0, 140.0)
	mk.put_all("stories", [{"layer": MapMarkers.Layer.STORY, "at": dot, "colour": Color.PURPLE, "group": "story",
			"extra": {"id": "rave", "name": "Secret rave", "blurb": "Bass", "small": false}}])
	fm.set_next(["Znajdź i mrugnij: Bartek", "Find and flash: Bartek"], Vector2(100.0, 100.0))
	fm.set_book({"car": Vector2(10.0, 20.0), "stories": [_story_fact("rave", dot)]})
	fm.hints = Hints.new()
	await process_frame
	var clear_of := func(id: String, keys: Array) -> void:
		var rs: Dictionary = fm.rects()
		if not rs.has("coach"):
			problems.append("%s: no coach mark for %s" % [where, id])
			return
		if not safe.grow(0.5).encloses(rs["coach"]):
			problems.append("%s: the %s mark %s is outside the safe area" % [where, id, _pts(rs["coach"], pt)])
		for k in keys:
			if rs.has(k) and (rs["coach"] as Rect2).intersects(rs[k]):
				problems.append("%s: the %s mark covers the %s" % [where, id, k])
	fm.call("_process", 0.016)
	if fm.hints.coach != "map_quests":
		problems.append("%s: the first mark is %s (want map_quests)" % [where, fm.hints.coach])
	clear_of.call("QUESTS", ["quests", "my_car", "clock", "next", "close"])
	for card: String in ["coach", "note"]:  # a tap goes through the map's cards (CI 2026-11-17: the ✕ under the mark)
		var stack: Array[Node] = [fm.get_node_or_null(card)]
		while not stack.is_empty():
			var n: Node = stack.pop_back()
			if n is Control and (n as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE:
				problems.append("%s: the %s card's %s takes taps meant for the map under it" % [where, card, n.get_class()])
			stack.append_array(n.get_children() if n != null else [])
	fm.open_screen()
	fm.call("_process", 0.016)
	if fm.rects().has("coach") or fm.hints.coach != "":
		problems.append("%s: a coach mark over the QUESTS screen (%s)" % [where, fm.hints.coach])
	fm.close_screen()
	fm.call("_process", 0.016)
	if fm.hints.coach != "map_pin":
		problems.append("%s: after QUESTS the mark is %s (want map_pin)" % [where, fm.hints.coach])
	clear_of.call("dot", ["quests", "my_car", "clock", "next", "close"])
	fm.centre = dot + Vector2(40.0, 40.0)
	fm.call("_place")
	for down in [true, false]:
		fm._input(_touch_ev(0, fm.to_screen(dot), down))
	fm.call("_process", 0.016)
	if fm.hints.coach != "map_hold":
		problems.append("%s: a tapped dot did not bring the hold mark (%s)" % [where, fm.hints.coach])
	var place: Array = [fm._story_sel, fm.centre, fm.ppm, fm.filter, fm.quest_pick.duplicate(true)]
	for night: bool in [true, false]:
		_history_tap(fm.get_viewport(), fm._looks[int(night)].get_global_rect())
		if not fm.sheet_on() or fm.night_look != night or place != [fm._story_sel, fm.centre, fm.ppm, fm.filter, fm.quest_pick]:
			problems.append("%s: changing look lost the selected place or moved the map" % where)
	# A long place name gets smaller before it ends in "…", and the lines under it stay put.
	var title: Label = fm._sheet_title
	var short_size := title.size
	var full: int = title.get_meta("full_size")
	var kept := title.text
	title.text = "Dworzec Śródmieście"
	fm.call("_fit")
	(title.get_meta("fit") as Callable).call()
	var words_w: float = title.get_theme_font("font").get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, title.get_theme_font_size("font_size")).x
	if title.get_theme_font_size("font_size") >= full or words_w > title.size.x or title.size.y != short_size.y:
		problems.append("%s: a long name on the place sheet is %d px of %d, %.0f of %.0f px wide, %.0f px high (was %.0f)"
				% [where, title.get_theme_font_size("font_size"), full, words_w, title.size.x, title.size.y, short_size.y])
	title.text = kept
	fm.call("_fit")
	clear_of.call("hold", ["quests", "my_car", "clock", "next", "close", "note", "offer", "details", "zoom_in", "zoom_out"])
	var sheet: Dictionary = fm.rects()
	if sheet.has("note"):
		for zoom in ["zoom_in", "zoom_out"]:
			if sheet.has(zoom) and (sheet["note"] as Rect2).intersects(sheet[zoom]):
				problems.append("%s: the place sheet covers %s" % [where, zoom])
	fm.call("_start_hold", 7, fm.get_viewport().get_visible_rect().size * 0.5)
	fm.call("_cancel_hold")
	fm.call("_process", 0.016)
	if fm.hints.coach != "map_hold":
		problems.append("%s: C24: a short tap completes the hold-to-teleport coach" % where)
	fm.call("_start_hold", 7, fm.get_viewport().get_visible_rect().size * 0.5)
	fm.call("_process", fm.HOLD_S)
	if fm.visible or fm.hints.coach != "" or fm.hints.seen.size() != 3 or not fm.hints.dirty:
		problems.append("%s: a hold did not end the coach marks (%s, seen %s)" % [where, fm.hints.coach, fm.hints.seen])
	fm.open(fm.car, fm.car_yaw)
	fm.call("_process", 0.016)
	if fm.rects().has("coach"):
		problems.append("%s: a coach mark shows again once all three were seen" % where)
	var off := Hints.new()
	off.off = true
	fm.hints = off
	fm.call("_process", 0.016)
	if fm.rects().has("coach"):
		problems.append("%s: a coach mark shows in a run without hints" % where)
	fm.hints = null
	fm.call("_unselect")
	(fm.get("_note") as Control).visible = false
	mk.clear("stories")
	fm.set_next([], Vector2.INF)
	fm.set_book({})
	await process_frame


## The mission lines of the race back to Kemal's (tajny_klient.gd `race_hint`), [pl, en] each.
func _race_lines() -> Array:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var out: Array = []
	for l: Array in data.get("tajny_klient", []):
		if l.size() >= 3 and str((l[2] as Dictionary).get("only", "")) in ["st_via", "st_missed", "st_race"]:
			out.append(l)
	if out.size() != 3:
		problems.append("the race's three mission lines are missing from dialogue.json: %d" % out.size())
	return out
