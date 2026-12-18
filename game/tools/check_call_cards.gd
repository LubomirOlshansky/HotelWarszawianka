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
##   - the phone's clock is the game's.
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
const SCREENS := [Vector2i(2868, 1320), Vector2i(2532, 1170), Vector2i(1920, 1080), Vector2i(1334, 750)]
## The callers, each the game's own script so a line added to a call is measured here at once
## (`Activity._show_ring` by day): [script, questline id, its name, its night hours].
var CALLS := [[Meet, "meet", "Nocny spot", Meet.NIGHT_HOURS], [Rave, "rave", "Sekretny rave", Rave.NIGHT_HOURS],
		[Boat, "boat", "Wyścig", Vector2(-1.0, -1.0)], [Shisha, "", "", Shisha.HOURS]]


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
	for screen: Vector2i in SCREENS:
		await _check_screen(screen)
	await _check_opening_call(false)
	await _check_opening_call(true)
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
		for k in CALLS.size() + 2:
			hud.clear_all()
			bubbles.clear()
			hud.set_scheme(scheme)
			hud.set_arrows_layout(arrows)
			hud.set_left_handed(left)
			hud.set_nitro(nitro, 1.0, 2, false)
			bubbles.chatter.clock += 100.0
			if talk:
				bubbles.say(Vector3(100, 300, 0), "Mati", "Pierwsza linia, całkiem długa, o imprezie na Smolnej.", "A long first line.")
			if k < CALLS.size():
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
			if k < CALLS.size():
				if not status and not nitro and (not hud.forced().is_empty() or card.get_global_rect().intersects(hud.car_zone())):
					problems.append("%s: the call covers something" % at)
				if hud._call_clock.text != "21:06":
					problems.append("%s: the phone's clock says %s" % [at, hud._call_clock.text])
			if status:
				hud.hide_card()
				for i in 2:
					await process_frame
				if not (hud._status as Control).visible:
					problems.append("%s: the status line did not come back" % at)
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
	var tajny := Tajny.new()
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
	if not tajny.call_now() or StoryArc.presented(wallet.intro, StoryArc.TAJNY_KEY):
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
				or StoryArc.presented(wallet.intro, StoryArc.TAJNY_KEY) or not wallet.keep.has(Tajny.WIN_CALL_KEY):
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
			or not StoryArc.presented(wallet.intro, StoryArc.TAJNY_KEY) or wallet.keep.has(Tajny.WIN_CALL_KEY):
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
	tajny.free()
	wallet.free()
	vp.queue_free()
