extends SceneTree
## A card that waits for the player's answer is never left off the screen (F 2026-11-24: Darek's call
## rang on the 16 Pro Max and nothing showed: the invite and the night line under the caller's made it
## taller than the room above GAS, so the HUD's layout hid it while the ringtone went on). Each call,
## offer and quiz card below, in the game's longest words, in both control schemes, with and without
## the nitro, a quest's status line and a person's line in the dialogue panel, on four screens:
##   - the card is up, whole, inside the safe area;
##   - a call with no status line up is clear of everything on the phones without the nitro (not
##     `forced`), off the car's spot;
##   - a card that had to take the status line's place gives it back when it goes;
##   - the phone's clock is the game's;
##   - the card of a start circle comes unasked to a driver at speed (start_circle.gd, F 2026-12-26), so it
##     always finds a spot clear of the gas, the brake and the car: braking took the rally's (`_start_cards`).
## A quest's invite (invite_card.gd) keeps the same rules in both languages and at the large text size; its words, film and
## pay are all there, no word runs out of its box, and only a deliberate press starts the quest.
##   godot --headless --path game --script res://tools/check_call_cards.gd -- --nosave

const Hud := preload("res://scripts/hud.gd")
const Bubbles := preload("res://scripts/bubbles.gd")
const Meet := preload("res://scripts/street_meet.gd")
const Rave := preload("res://scripts/rave.gd")
const Boat := preload("res://scripts/boat_race.gd")
const Shisha := preload("res://scripts/shisha.gd")
const Tajny := preload("res://scripts/tajny_klient.gd")
const Activities := preload("res://scripts/activities.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const First10 := preload("res://scripts/first10.gd")
const Wallet := preload("res://scripts/wallet.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const Stories := preload("res://scripts/story_quests.gd")
const Main := preload("res://scripts/main.gd")
const Phone := preload("res://scripts/phone.gd")
const PauseReasons := preload("res://scripts/pause_reasons.gd")
const Lang := preload("res://scripts/lang.gd")
const Rally := preload("res://scripts/rally.gd")
const ClosedRace := preload("res://scripts/closed_race.gd")
const BusTour := preload("res://scripts/bus_tour.gd")
const BoarRush := preload("res://scripts/boar_rush.gd")
const Tapczan := preload("res://scripts/tapczan.gd")
const Access := preload("res://scripts/access.gd")
const InviteCard := preload("res://scripts/invite_card.gd")
const Striker := preload("res://scripts/striker_lift.gd")
const Cow := preload("res://scripts/cow_lift.gd")
const Chairs := preload("res://scripts/chair_race.gd")
const RETRY_KEY := "qrering_tajny"
const SCREENS := [Vector2i(2868, 1320), Vector2i(2532, 1170), Vector2i(1920, 1080), Vector2i(1334, 750)]
## The callers, each the game's own script so a line added to a call is measured here at once
## (`Activity._show_ring` by day): [script, questline id, its name, its night hours].
var CALLS := [[Meet, "meet", "Nocny spot", Meet.NIGHT_HOURS], [Rave, "rave", "Sekretny rave", Rave.NIGHT_HOURS],
		[Boat, "boat", "Wyścig", Vector2(-1.0, -1.0)], [Shisha, "", "", Shisha.HOURS]]


## Kebabulo's chapter in a fixture without streets: the drive to Kemal's needs no kerb there.
class TajnyNoCity extends "res://scripts/tajny_klient.gd":
	func _to_shop() -> void:
		stage = Stage.TO_SHOP


## The quests with an invite of their own: [questline id, script].
var INVITES := [["striker", Striker], ["cow", Cow], ["tajny", Tajny], ["smola", Rave], ["chairs", Chairs]]


## Two in the afternoon, so a night run's call carries its night line.
class Day extends Node:
	func local_clock() -> Dictionary:
		return {"hour": 14.0}


## Fill the usual call spots so the HUD must use its required-card fallback.
class FullSpeech extends Bubbles:
	func dialogue_rect() -> Rect2:
		return get_viewport().get_visible_rect()

const OFFER := "„Słuchaj, Wyścig! Pan Zdzisiek wyciągnął Złotą Rybkę, Kamil swój skuter. Płyniemy z Portu Czerniakowskiego pod Śląsko-Dąbrowski, przez kółka. Trzy pudła i odpadasz. Wchodzisz?”"

var _day := Day.new()
var problems: Array[String] = []
var states := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	_check_invite_parts()
	for screen: Vector2i in SCREENS:
		await _check_screen(screen)
		await _start_cards(screen)
	await _check_invite_press()
	await _check_opening_call(false)
	await _check_opening_call(true)
	await _check_manual_buttons()
	_check_live_language()
	for p in problems:
		print("  PROBLEM " + p)
	print("check_call_cards: %s" % ("OK (%d states)" % states if problems.is_empty() else "%d problems" % problems.size()))
	_day.free()
	quit(0 if problems.is_empty() else 1)


## The game's own ring of `c` (a CALLS row) on this HUD.
func _ring(hud: CanvasLayer, c: Array) -> void:
	var a: Node = (c[0] as GDScript).new()
	a.hud = hud
	a.clock_node = _day
	a.run_hours = c[3]
	if c[1] != "":
		a.invites[c[1]] = [c[2], c[2]]
	a._show_ring()
	a.free()


## Every invite is whole: its words in both languages, its film, and what it pays from the mission's own numbers.
func _check_invite_parts() -> void:
	for row: Array in INVITES:
		var p := InviteCard.of(row[0])
		if p.is_empty():
			problems.append("invite %s: no words or no film" % row[0])
			continue
		for w: Array in [p["head"], p["line"], p["go"][0]] + p["say"]:
			if str(w[0]).strip_edges() == "" or str(w[1]).strip_edges() == "":
				problems.append("invite %s: an empty line %s" % [row[0], w])
		if (p["say"] as Array).is_empty() or not (p["say"] as Array).all(func(w: Array) -> bool: return ": " in str(w[0]) and ": " in str(w[1])):
			problems.append("invite %s: each comment needs \"who: what\"" % row[0])
		var a: Node = (row[1] as GDScript).new()
		var w := Wallet.new()
		w.persistent = false
		a.wallet = w
		var pay: Array = a._reward()
		if pay.size() != 2 or str(pay[0]) == "" or str(pay[1]) == "" or "%" in str(pay[0]) + str(pay[1]):
			problems.append("invite %s: no pay on it: %s" % [row[0], pay])
		a.free()
		w.free()


## The invite of `row` as its activity would show it.
func _invite(hud: CanvasLayer, row: Array) -> void:
	var p := InviteCard.of(row[0])
	p["reward"] = ["do 380 zł · 4 min", "up to 380 zł · 4 min"]
	p["tag"] = []
	p["life"] = 22.0
	if row[0] == "tajny":
		p["reward"] = ["śmigłowiec + 120 zł · 5 min", "helicopter + 120 zł · 5 min"]
		p["tag"] = ["★ HISTORIA · 1/6", "★ STORY · 1/6"]
	hud.show_invite(p)


## No text of the card leaves its box or runs into the next one, and every button is a full tap.
func _invite_problems(hud: CanvasLayer) -> String:
	var card: Control = hud._invite
	var last := 0.0
	for part: String in ["head", "gold", "line", "reward"]:
		var l := card._labels[part] as Label
		if not l.is_visible_in_tree() or l.text == "":
			continue
		if l.get_visible_line_count() < l.get_line_count():
			return "%s is cut" % part
		if l.position.y < last - 6.0 * hud.pt:
			return "%s runs into the line above it (%.0f, %.0f)" % [part, l.position.y, last]
		last = l.position.y + l.get_line_count() * float(l.get_line_height() + l.get_theme_constant("line_spacing"))
	# The film's words: the tag and the speaker in one line, a comment in three at most (it must not hide the film).
	card.tick(InviteCard.SAY_AFTER + InviteCard.SAY_EVERY * float(states % 3))
	for box: Rect2 in card._boxes:
		if box.position.x < 0.0 or box.end.x > card._film_w * hud.pt or box.end.y > card.size.y:
			return "a chip leaves the film: %s" % box
	if (card._labels["tag"].visible and card._labels["tag"].get_line_count() > 1) or (card._labels["who"] as Label).get_line_count() > 1 \
			or (card._labels["says"] as Label).get_line_count() > 3:
		return "a chip wraps too much: %s" % [["tag", "who", "says"].map(func(p: String) -> Array: return [card._labels[p].text, card._labels[p].get_line_count(), card._labels[p].size])]
	var row: HBoxContainer = card.buttons
	if last > row.position.y + 6.0 * hud.pt:
		return "the text runs into the buttons (%.0f, %.0f)" % [last, row.position.y]
	if row.position.y + row.size.y > card.size.y or row.position.x + row.size.x > card.size.x:
		return "the buttons leave the card"
	for b: Button in row.get_children():
		if b.size.x < Hud.TOUCH * hud.pt - 1.0 or b.size.y < Hud.TOUCH * hud.pt - 1.0:
			return "button %s is too small: %s" % [b.text, b.size / hud.pt]
		var words := b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x
		if words > b.size.x - 3.0 * hud.pt:
			return "button %s cuts its word" % b.text
	return ""


## A finger already on its way takes nothing; then the first button starts, the × (last) turns it down.
func _check_invite_press() -> void:
	var hud := Hud.new()
	root.add_child(hud)
	await process_frame
	var got: Array[int] = []
	hud.card_pressed.connect(func(i: int) -> void: got.append(i))
	for i in 2:
		_invite(hud, INVITES[2])
		await process_frame
		await process_frame
		var b := hud._invite.buttons.get_node("button%d" % i) as Button
		got.clear()
		hud._call_t = 0.0
		b.pressed.emit()
		if not got.is_empty():
			problems.append("invite: a press in the first instant counted")
		hud._frame(Hud.INVITE_GRACE + 0.05)
		b.pressed.emit()
		if got != [i]:
			problems.append("invite: button %d pressed %s" % [i, got])
		hud.hide_card()
	hud.show_call("Gość|Guest", "Cześć", Color.WHITE)
	if hud._invite_up or hud._invite.visible or not hud._call_box.visible:
		problems.append("invite: a plain call after it still shows the invite")
	hud.free()


func _check_screen(screen: Vector2i) -> void:
	var vp := SubViewport.new()
	vp.size = screen
	vp.disable_3d = true
	root.add_child(vp)
	var hud: CanvasLayer = Hud.new()
	vp.add_child(hud)
	hud.local_clock = func() -> Dictionary: return {"hour": 21.1}
	hud.setup_minimap({"areas": [], "roads": [{"p": [-200.0, 0.0, 200.0, 0.0], "k": "primary", "w": 12.0}],
			"bounds": [-900.0, -600.0, 900.0, 600.0], "landmarks": []})
	var bubbles: Control = Bubbles.new()
	bubbles.pt = hud.pt
	bubbles.project = func(p: Vector3) -> Vector2: return Vector2(p.x, p.y)
	hud.add_speech(bubbles)
	hud.set_radio_skip(true)
	await process_frame
	for n in 64:
		var scheme := n & 1
		var arrows := n & 2 != 0
		var nitro := n & 4 != 0
		var status := n & 8 != 0
		var talk := n & 16 != 0
		var left := n & 32 != 0
		var first := CALLS.size() + 2
		for k in first + INVITES.size():
			hud.clear_all()
			bubbles.clear()
			hud.set_scheme(scheme)
			hud.set_arrows_layout(arrows)
			hud.set_left_handed(left)
			hud.set_nitro(nitro, 1.0, 2, false)
			bubbles.chatter.clock += 100.0
			if talk:
				bubbles.say(Vector3(100, 300, 0), "Mati", "Pierwsza linia, całkiem długa, o imprezie na Smolnej.", "A long first line.")
			var invite := k >= first
			Lang.set_code(Lang.EN if invite and (n + k) % 3 == 0 else Lang.PL)
			var scale := Access.LARGE_TEXT if invite and (n + k) % 4 == 0 else 1.0
			if scale != Access.text_scale:
				Access.text_scale = scale
				hud.apply_text_scale()
			if invite:
				_invite(hud, INVITES[k - first])
			elif k < CALLS.size():
				_ring(hud, CALLS[k])
			elif k == CALLS.size():
				hud.show_side_card("SZYMEK", OFFER, PackedStringArray(["PŁYNĘ!|I'M IN", "NIE DZIŚ|NOT TODAY"]), Color.RED, "Szymek", OFFER, false, "Szymek")
			else:
				hud.show_card("BRAMKARZ · SELEKCJA 1/3", "„Kto dziś gra? Odpowiadaj spokojnie, nie patrz w telefon.”",
						PackedStringArray(["Lekti, oczywiście", "Nie wiem, ktoś znany", "Ja"]), Color.RED, false, "", "", true)
			if status:
				hud.show_status("SMOŁA · Smolna 38", "", "840 m", "Jedź do znaku", 0.0, Color.RED)
			for i in 3:
				await process_frame
			states += 1
			var at := "%dx%d scheme %d arrows %s nitro %s status %s talk %s left %s card %d" % [screen.x, screen.y, scheme, arrows, nitro, status, talk, left, k]
			var card: Control = hud._card
			if not card.is_visible_in_tree() or not hud.unplaced().is_empty():
				problems.append("%s: not on screen (%s)" % [at, hud.unplaced()])
				continue
			if not hud.safe_rect().grow(1.0).encloses(card.get_global_rect()):
				problems.append("%s: %s is outside the safe area" % [at, card.get_global_rect()])
			if invite:
				var wrong := _invite_problems(hud)
				if wrong != "":
					problems.append("%s: %s, %s" % [at, INVITES[k - first][0], wrong])
			if k < CALLS.size() or invite:
				if not status and not nitro and (not hud.forced().is_empty() or card.get_global_rect().intersects(hud.car_zone())):
					problems.append("%s: the call covers something" % at)
				if not invite and hud._call_clock.text != "21:06":
					problems.append("%s: the phone's clock says %s" % [at, hud._call_clock.text])
			if status:
				hud.hide_card()
				for i in 2:
					await process_frame
				if not (hud._status as Control).visible:
					problems.append("%s: the status line did not come back" % at)
	Lang.set_code(Lang.PL)
	Access.text_scale = 1.0
	vp.queue_free()


func _check_opening_call(covered: bool) -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1266, 585)
	vp.disable_3d = true
	root.add_child(vp)
	var hud := Hud.new()
	vp.add_child(hud)
	var wallet := Wallet.new()
	wallet.persistent = false
	First10.prepare_career(wallet)
	var dialogue := Dialogue.new()
	vp.add_child(dialogue)
	var tajny := TajnyNoCity.new()
	tajny.tag = "tajny klient"
	tajny.wallet = wallet
	tajny.hud = hud
	tajny.dialogue_node = dialogue
	tajny.active = true
	tajny.card_life = Tajny.RING_LIFE
	var director := Activities.new()
	director.wallet = wallet
	director.opening_caller = tajny
	director.add(tajny)
	var stories := Stories.new()
	stories.hud = hud
	stories.wallet = wallet
	stories.bind_opening(tajny.call_now)
	stories.bind_director(director, null, null)
	hud.messages.control_tick(20.0)
	tajny.queue_win_call()
	var screen := Control.new()
	hud.add_child(screen)
	screen.hide()
	await process_frame
	hud.show_side_card("TEST", "", PackedStringArray(["OK"]), Color.WHITE, "", "", false, "", true)
	await process_frame
	await process_frame
	if not hud._card.is_visible_in_tree() or not hud._card_optional:
		problems.append("Kebabulo: the optional card must be visible before dismissal")
	hud.hide_card()
	hud.add_speech(FullSpeech.new())
	if not tajny.call_now() or StoryArc.presented(wallet.intro, StoryArc.TAJNY_KEY) or wallet.keep.has(RETRY_KEY):
		problems.append("Kebabulo: requesting a ring must wait for layout before recording it")
	if covered:
		screen.show()
		hud.stand_alone(screen)
	for i in 3:
		await process_frame
	if covered:
		if hud._card.is_visible_in_tree():
			problems.append("Kebabulo: the standalone screen must hide the call in this fixture")
		tajny._process(tajny.card_life + 1.0)
		if tajny.phase != Tajny.Phase.RING or not director.inbox().is_empty() or wallet.keep.has(StoryArc.MISSED_KEY) \
				or StoryArc.presented(wallet.intro, StoryArc.TAJNY_KEY) or not wallet.keep.has(Tajny.WIN_CALL_KEY) or wallet.keep.has(RETRY_KEY):
			problems.append("Kebabulo: hidden ring spent the opening or made a missed call")
		tajny.set_aside()
		screen.hide()
		# Let the call gate settle after displacement, then let the first-win clock retry it.
		hud.messages.tick(hud.messages.gap_now() + 1.0, hud.context_now(), 0.0)
		for i in ceili(Tajny.AFTER_WIN * 2.0) + 2:
			tajny._process(0.5)
		for i in 3:
			await process_frame
	if tajny.phase != Tajny.Phase.RING or not hud._card.is_visible_in_tree() \
			or not hud.safe_rect().grow(1.0).encloses(hud._card.get_global_rect()) or hud._card_optional \
			or not StoryArc.presented(wallet.intro, StoryArc.TAJNY_KEY) or wallet.keep.has(Tajny.WIN_CALL_KEY) \
			or wallet.keep.get(RETRY_KEY, {}) != {"left": 90.0, "n": 0}:
		problems.append("Kebabulo: the call must be visible and recorded after %s" % ("a hidden ring is displaced" if covered else "an optional card is dismissed"))
	if not covered:
		tajny._process(tajny.card_life * 0.5)
		screen.show()
		hud.stand_alone(screen)
		tajny._process(tajny.card_life + 1.0)
		if tajny.phase != Tajny.Phase.RING or not director.inbox().is_empty():
			problems.append("Kebabulo: covering a visible ring must pause its timeout")
		screen.hide()
		await process_frame
		await process_frame
		tajny._process(tajny.card_life * 0.5 + 0.1)
		if not tajny.idle() or director.inbox().size() != 1 or not wallet.keep.has(StoryArc.MISSED_KEY):
			problems.append("Kebabulo: a full ring of visible time must create one miss")
	states += 1
	stories.free()
	tajny.free()
	wallet.free()
	vp.queue_free()


## Click the actual QUESTS and STORY buttons and use the actual call card's answer and decline.
func _check_manual_buttons() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1266, 585)
	vp.disable_3d = true
	root.add_child(vp)
	var hud := Hud.new()
	hud.process_mode = Node.PROCESS_MODE_ALWAYS
	vp.add_child(hud)
	hud.setup_minimap({"areas": [], "roads": [], "bounds": [-900.0, -600.0, 900.0, 600.0], "landmarks": []})
	var game := Main.new()
	game.wallet = Wallet.new()
	game.wallet.persistent = false
	vp.add_child(game.wallet)
	First10.prepare_career(game.wallet)
	game.wallet.intro[First10.FIRST_WIN_KEY] = Wallet.FIRST_WIN_SKIPPED
	game.hud = hud
	game._started = true
	game._pause = PauseReasons.new(self)
	game.stories = Stories.new()
	game.stories.wallet = game.wallet
	game.stories.hud = hud
	game.stories.bind_director(game.activities, null, null)
	game.activities.wallet = game.wallet
	var dialogue := Dialogue.new()
	vp.add_child(dialogue)
	var tajny := TajnyNoCity.new()
	tajny.tag = "tajny klient"
	tajny.wallet = game.wallet
	tajny.hud = hud
	tajny.dialogue_node = dialogue
	tajny.active = true
	tajny.card_life = Tajny.RING_LIFE
	game.stories.bind_opening(tajny.call_now)
	game.activities.add(tajny)
	game.phone = Phone.new(game)
	game.phone.wire(hud)
	var jumps: Array[float] = []
	game.stories.skip_to = func(hour: float) -> bool:
		jumps.append(hour)
		return true
	await process_frame
	hud.messages.declines = 2
	hud.open_full_map(Vector2.ZERO, 0.5, PackedVector2Array())
	game._wire_full_map()
	hud.full_map.set_book({"arc": StoryArc.rows(game.wallet.intro, game.wallet.jobs)})
	hud.full_map.open_screen("story", "arc_tajny")
	var quests_call := hud.full_map.find_child("b_start", true, false) as Button
	if quests_call != null:
		quests_call.pressed.emit()
	else:
		problems.append("QUESTS: missing the chapter's CALL button")
	await process_frame
	await process_frame
	tajny._process(Tajny.RING_LIFE + 1.0)
	if tajny.phase != Tajny.Phase.RING or not hud.call_visible() or not game.activities.inbox().is_empty():
		problems.append("QUESTS CALL: the player ring stays actionable past the automatic timeout without a miss")
	if tajny.phase == Tajny.Phase.RING:
		var decline := hud._invite.buttons.get_node("button1") as Button
		hud._frame(Hud.INVITE_GRACE + 0.05)
		decline.pressed.emit()
	if hud.messages.declines != 2 or tajny.declines != 0:
		problems.append("QUESTS CALL: decline preserves the existing streak and refusal history")
	if not tajny.idle():
		tajny.set_aside()
		tajny.withdraw()
	game.activities._answered(tajny, "rang_out")
	game.phone._suggestion = {"story": game.stories.phone_story([], game.activities.inbox())}
	var model := Phone.Rules.model(game.phone._suggestion)
	hud.phone_hub.open(model)
	var story_call := hud.phone_hub.find_child("story_action", true, false) as Button
	if story_call != null:
		if story_call.text != Lang.pick("ODDZWOŃ", "CALL BACK"):
			problems.append("STORY: the exposed SMS button must say CALL BACK")
		story_call.pressed.emit()
	else:
		problems.append("STORY: missing the SMS button")
	await process_frame
	await process_frame
	tajny._process(0.25)
	hud._frame(0.25)
	if tajny.phase != Tajny.Phase.RING or not hud.call_visible() or not hud._invite_up \
			or not game.activities.inbox().is_empty() or game.wallet.keep.has(StoryArc.MISSED_KEY):
		problems.append("STORY CALL BACK: show his invite and clear the matching miss on visibility")
	hud._frame(6.0)
	tajny._process(Tajny.RING_LIFE + 1.0)
	if tajny.phase != Tajny.Phase.RING or not hud.call_visible() or hud._ringing or not game.activities.inbox().is_empty():
		problems.append("STORY CALL BACK: silence after 6 s with both buttons available and no ring-out")
	if tajny.phase == Tajny.Phase.RING:
		var answer := hud._invite.buttons.get_node("button0") as Button
		var paid := game.wallet.zl
		answer.pressed.emit()
		if tajny.phase == Tajny.Phase.RING or tajny.phase == Tajny.Phase.OFFER or game.wallet.zl != paid + Tajny.ADVANCE or tajny.before_accept.is_valid():
			problems.append("STORY CALL BACK: one press takes the chapter and uses the chapter-time hook once")
	else:
		problems.append("STORY CALL BACK: the start button must be there")
	if hud.messages.declines != 2:
		problems.append("STORY CALL BACK: starting preserves the existing streak")
	states += 2
	tajny.free()
	game.stories.free()
	game.free()
	vp.free()


class Records extends Node:
	var keep := {}


## [name, its offer card's words, with a picture] of everything that starts from a circle, records and all.
func _start_offers() -> Array:
	var out := []
	var wallet := Records.new()
	for script: GDScript in [Rally, ClosedRace]:
		var a: Node = script.new()
		if a is Rally:
			a.word_group = "rally"  # as `install` sets it
		a.wallet = wallet
		for row: Dictionary in a._table():
			if row.has("spot"):
				a._spot = {"id": row["id"], "name": row["name"], "laps": int(row.get("laps", 1)), "view": int(row.get("view", -1))}
				a._course_id = str(row["id"])
				if a is Rally:
					wallet.keep[Rally.KEEP] = {a._course_id: {"v": a._version(), "behind": 118.4}}
				out.append([row["id"], a._offer_card(), true])
		a.free()
	var bus := BusTour.new()
	bus.wallet = wallet
	bus._words = JSON.parse_string(FileAccess.get_file_as_string(BusTour.TOURS))
	for t: Dictionary in bus._words["tours"]:
		wallet.keep[BusTour.KEEP] = {t["id"]: [BusTour.STARS, 1]}
		bus._spot = t.merged({"m": 9999.0})
		out.append([t["id"], bus._offer_card(), true])
	bus.free()
	var boars := BoarRush.new()
	boars.wallet = wallet
	wallet.keep[BoarRush.KEEP] = {"n": 18, "s": 41.0, "runs": 3}
	out.append(["boars", boars._offer_card(), false])
	boars.free()
	var pub := Tapczan.new()
	out.append(["pub", pub._offer_card(), false])
	pub.free()
	var chairs := Chairs.new()
	chairs._at_door = true
	out.append(["office", chairs._offer_card(), false])
	chairs.free()
	wallet.free()
	return out


func _start_cards(screen: Vector2i) -> void:
	var vp := SubViewport.new()
	vp.size = screen
	vp.disable_3d = true
	root.add_child(vp)
	var hud: CanvasLayer = Hud.new()
	vp.add_child(hud)
	hud.setup_minimap({"areas": [], "roads": [], "bounds": [-900.0, -600.0, 900.0, 600.0], "landmarks": []})
	await process_frame
	var old := Lang.code
	for o: Array in _start_offers():
		for language: String in [Lang.PL, Lang.EN]:
			Lang.set_code(language)
			for n in 4:
				var left := n & 1 != 0
				hud.clear_all()
				hud.set_scheme(n >> 1)
				hud.set_left_handed(left)
				var c: Dictionary = o[1]
				hud.show_side_card(c["title"][0], c["body"][0], Rally.OFFER_BUTTONS, Color.WHITE, c["title"][1], c["body"][1])
				if o[2]:
					var art := Control.new()
					art.custom_minimum_size = ClosedRace.LapSketch.SIZE * hud.pt
					hud.set_card_art(art, true)
				hud.brief_card()
				for i in 3:
					await process_frame
				states += 1
				var at := "%dx%d %s %s scheme %d left %s" % [screen.x, screen.y, o[0], language, n >> 1, left]
				# `forced`: no spot was clear, so it lies over the controls or the car.
				hud.set_speed(50)
				hud._layout()
				if not hud.forced().is_empty():
					problems.append("%s: at speed the start's card finds no clear spot %s" % [at, hud._card.get_global_rect()])
				hud.set_speed(0)
				hud._layout()
				if not hud._card_body.visible:
					problems.append("%s: the car stands and the start's card keeps its words back" % at)
				if screen.y < 800:
					continue  # the smallest phone: all the words of a card for a standing car need the pedals' room too
				for r: Rect2 in hud._pedal_rects(false):
					if hud._card.get_global_rect().intersects(r):
						problems.append("%s: the start's card %s lies on a pedal %s" % [at, hud._card.get_global_rect(), r])
						break
	Lang.set_code(old)
	vp.queue_free()


func _check_live_language() -> void:
	var hud := Hud.new()
	root.add_child(hud)
	var old := Lang.code
	Lang.set_code(Lang.PL)
	var book := preload("res://scripts/quest_book.gd")
	var pl: Array = book.fmt("invite", ["Próba"])
	var en: Array = book.fmt("invite", ["Trial"])
	var buttons := PackedStringArray(["ODBIERZ|ANSWER", "NIE TERAZ|NOT NOW"])
	hud.show_call("Gość|Guest", "Cześć\n" + str(pl[0]), Color.WHITE,
			"Hello\n" + str(en[1]), "", buttons, Hud.Messages.CallOrigin.RETRY)
	hud.own_card(_day)
	hud._call_t = 1.0
	hud._ring_wait = 0.5
	hud._ringing = true
	hud.messages.declines = 2
	var cover := Control.new()
	hud.add_child(cover)
	hud.stand_alone(cover)
	var answer := hud._call_buttons.get_node("button0") as Button
	var decline := hud._call_buttons.get_node("button1") as Button
	for language: String in [Lang.EN, Lang.PL]:
		Lang.set_code(language)
		hud.language_changed({})
		if hud._call_name.text != Lang.pick("Gość", "Guest") or hud._call_about_full != Lang.pick("Cześć", "Hello") \
				or hud._call_place.text != Lang.pick("Próba", "Trial") or hud._call_status.text != Lang.pick("dzwoni…", "calling…") \
				or answer.text != Lang.pick("ODBIERZ", "ANSWER") or decline.text != Lang.pick("NIE TERAZ", "NOT NOW"):
			problems.append("PH-07: the running call did not update all its labels in %s" % language)
		if not hud.card_is(_day) or not hud.call_showing() or hud._call_origin != Hud.Messages.CallOrigin.RETRY \
				or hud._call_t != 1.0 or hud._ring_wait != 0.5 or not hud._ringing or hud.messages.declines != 2:
			problems.append("PH-07: relabeling altered the running call's state")
	Lang.set_code(old)
	hud.free()
