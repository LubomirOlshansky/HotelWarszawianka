extends RefCounted
## Stand-ins the checks share (tech-debt TD-11; started with the activity kit, whose checks use it:
## check_activity.gd, check_kino_tour.gd, check_dekalog_tour.gd, and the check of each activity that
## joins the kit): a HUD that remembers the card, the status line and the toasts, and sends a
## card's press to its owner as hud.gd does (tech-debt TD-16), with the context button, the
## banner, the notes, the quest's dots and the quiet screen (the street meet uses them), the card's
## colour, the small toasts and the minimap's dots (the boat race uses them), whether the card
## sits at the bottom of the screen, the words on its buttons, both languages of a card, a toast
## and a hint, how long each bubble stays, the minimap's job pins and the challenge taken down (the round-up uses them), the
## status line's small pictures (`icons`: the deliveries use them), the buttons' words changed on a card that is up
## (`set_card_button`, with the English kept apart: `button_words_en`), the courier's challenge (`show_challenge`), the
## minimap's route with its owner (`clear_minimap_route`), a wallet's `best_time` and a dialogue's `notes` and `line_notes`
## (added with the check of the deliveries, check_job_play.gd), whether
## a card is up (`cards_up`, as `card_showing`) and the message director's word on a call (`calls_ok`,
## `call_ok()`; the trend job's check uses them), how often the news ticker went out (`tickers`); a
## dialogue that remembers what was said, where and how, and the lines asked for (and whether each
## was the preferred one, `line_prefers`; `no_lines` makes the bag empty); the bubbles over the
## car; a wallet; the rescue calls' switch and how often the line was closed; a flat map; a car
## that can be hit and has a speed. A check that needs one of these takes it from here, so a new parameter on `hud.toast`
## is changed in one place.
##
## The rules (check_fakes.gd holds both, step `fakes`): a function here that the game's own script has too takes the
## same arguments as the game's (so a new parameter on `hud.toast` fails one step with the function's name, not the
## checks that reach it); and no check writes its own stand-in for the HUD, the dialogue, the bubbles or the map: it
## takes the one here, and extends it for what only that check needs (a function it adds there that the game's script
## has too takes the game's arguments as well).
##
## With the checks that carried private copies (2026-11-13): every note's title and text (`note_titles`,
## `note_texts`), every card's title (`cards`), the English of the small toasts (`ambient_en`), how often the
## notebook's mark was asked for (`notebook_changes`); the dialogue's `say` as dialogue.gd has it (the line's
## class and key: `kinds`, `keys`; `say_reaction`), what `say` answers (`say_words`), each line's group and tag
## (`groups`, `tags`), `count` and `forget`; the bubbles' `say` as bubbles.gd has it, with `say_ambient`, `say_reaction`,
## `allows` and `muted`.
##
## Group 3 (2026-11-14): the map as the builders see it while they build (`BuilderMap`), the radio, the sound
## effects, the city's sounds, the walkers and the tape, each with what the checks that had their own read.
## The phone's map (2026-11-15, `PhoneMap`, `phone_map`): the map with only the prebuilt city's index in it.

const Chatter := preload("res://scripts/chatter.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const GameSfx := preload("res://scripts/sfx.gd")
const Messages := preload("res://scripts/messages.gd")


class Hud extends CanvasLayer:
	signal vehicle_pressed
	signal card_pressed(index: int)
	signal abort_pressed
	signal challenge_pressed
	## Untyped, so that a check can put its own stand-in here (check_garage.gd RestHud).
	var messages: Variant = Messages.new()
	## The context button's tap, with whose button it was (a check emits it).
	signal context_pressed(who: String)
	## The rescue line's context button (WEZWANIE) tapped (a check emits it), as hud.gd's.
	signal pill_pressed
	## A pad is in use (hud.gd: the toasts name its buttons); a check sets it.
	var pad_mode := false
	## The card that is up: its title ("" when none), its text, how many buttons, and the words on
	## them in order.
	var card := ""
	## hud.gd `quest_on`: something the player took is on (main.gd).
	var quest_on: Callable
	## hud.gd `vehicle_shown`: HELI unlocked (jobs.gd says the unlock on the first receipt when not).
	var vehicle_shown := true
	var race_view := false
	var body := ""
	var buttons := 0
	var button_words := PackedStringArray()
	## Whether the card that is up has its buttons one under the other, its colour, and whether it
	## sits at the bottom of the screen (hud.gd `show_card`'s `bottom`).
	var stacked := false
	var accent := Color.WHITE
	var low := false
	## Whether the card that is up sits beside the road (hud.gd `show_side_card`; a call does too),
	## and the face named for it or for the call ("" when none was).
	var side := false
	var face := ""
	## The English of the card that is up (hud.gd shows one language; a check reads both).
	var card_en := ""
	var body_en := ""
	## The status line's hint ("" when it is down), its count ("2/4"), its title, its colour and the
	## badge beside the title ("" when none); its distance ("140 m"), how far its bar is filled, and
	## how many status lines were drawn so far (a line drawn again counts again).
	var status := ""
	var count := ""
	var distance := ""
	var progress := 0.0
	var lines := 0
	var status_title := ""
	var tint := Color.WHITE
	var badge := ""
	## The status line's hint in English.
	var hint_en := ""
	var toasts: Array[String] = []
	## The English of each toast, in step with `toasts`.
	var toasts_en: Array[String] = []
	## The map marker registry (hud.gd `markers`, map_markers.gd): the real one. The minimap's job
	## pins read from it (its JOB layer): how many, their places, colours and shapes, and how often
	## the job places' and the round-up's owners wrote theirs; how often the pill and the courier's
	## challenge were taken down.
	var markers := MapMarkers.new()
	var pois: int:
		get: return poi_points.size()
	var poi_points: PackedVector2Array:
		get: return markers.marks_of(MapMarkers.Layer.JOB)["at"]
	var poi_colours: PackedColorArray:
		get: return markers.marks_of(MapMarkers.Layer.JOB)["colour"]
	var poi_shapes: PackedInt32Array:
		get: return markers.marks_of(MapMarkers.Layer.JOB)["shape"]
	var pois_set: int:
		get: return markers.writes("jobs") + markers.writes("roundup")
	var pills_hidden := 0
	var challenges_hidden := 0
	## The small toasts that wait their turn (hud.gd `ambient_toast`), and how many dots the minimap
	## has for the others in a race.
	var ambient: Array[String] = []
	var mini_dots := 0
	## The context button: whose it is ("" when down) and its word; `pill_free`: what
	## `pill_free_for` answers (nobody else holds the button).
	var pill := ""
	var pill_word := ""
	## The button's word in English.
	var pill_en := ""
	## How often the ticker had gone out when the last side card was put up (the order of the two).
	var tickers_at_card := 0
	var pill_free := true
	## The banner that is up ("" when none) and every banner shown so far.
	var banner := ""
	var banner_serial := 0
	var banners: Array[String] = []
	## Every note shown ("title: text"), how many quest dots the minimap has, the quiet screen.
	var notes: Array[String] = []
	## Each note's title and its text apart, in step with `notes`.
	var note_titles: Array[String] = []
	var note_texts: Array[String] = []
	var dots := 0
	var hush := false
	## Cards and calls shown so far, and presses that went to every listener (no owner).
	var shown := 0
	## The title of every card and call shown so far, in order (`shown` of them).
	var cards: Array[String] = []
	var broadcast := 0
	var _owner: Object = null
	var card_face := ""
	var card_modal := false
	var card_optional := false

	## What the player holds (hud.gd `release_all`): a check sets it, whoever pauses the game lets go of it.
	var held := false

	## Whether an activity has put the zoom buttons away (hud.gd `hold_zoom`).
	var zoom_held := false
	func hold_zoom(on: bool) -> void:
		zoom_held = on
	func release_all() -> void:
		held = false

	func show_card(title: String, text: String, btn: PackedStringArray, a: Color, bottom := false, te := "", be := "", s := false) -> void:
		_up(title, text, btn)
		stacked = s
		accent = a
		low = bottom
		card_en = te
		body_en = be

	## The picture beside the card's words, freed with the card (hud.gd `set_card_art`), and the pixels in a point.
	var art: Control
	var pt := 1.0

	func set_card_art(a: Control, _left := false, _below := false) -> void:
		if art != null:
			art.queue_free()
		art = a
		add_child(a)

	func show_side_card(title: String, text: String, btn: PackedStringArray, a: Color, te := "", be := "", s := false, f := "", optional := false) -> void:
		_up(title, text, btn)
		tickers_at_card = tickers
		stacked = s
		accent = a
		side = true
		card_optional = optional
		face = f
		card_en = te
		body_en = be

	func show_call(who: String, about: String, a: Color, be := "", f := "", btn := PackedStringArray(["ODBIERZ|ANSWER", "ODRZUĆ|DECLINE"]), _origin := 0) -> void:
		_up("📞 %s DZWONI" % who.to_upper(), about, btn)
		accent = a
		side = true
		face = f
		body_en = be

	## A quest's invite: its start buttons, then the ×.
	func show_invite(what: Dictionary, _origin := 0) -> void:
		var btn := PackedStringArray()
		for g: Array in what["go"]:
			btn.append("%s|%s" % g)
		btn.append("×")
		var says: Array[String] = []
		for k in 2:
			var tag: Array = what["tag"]
			says.append(" ".join([str(tag[k]) if not tag.is_empty() else "", str(what["line"][k]), str(what["reward"][k])]).strip_edges())
		_up(str(what["head"][0]).replace("\n", " "), says[0], btn)
		side = true
		card_en = str(what["head"][1]).replace("\n", " ")
		body_en = says[1]

	func _up(title: String, text: String, btn: PackedStringArray) -> void:
		_owner = null
		card_modal = false
		card_optional = false
		close_as = -1
		card = title
		body = text
		buttons = btn.size()
		button_words = btn
		button_words_en = PackedStringArray()
		for w in btn:
			var parts := String(w).split("|")
			button_words_en.append(parts[parts.size() - 1])
		stacked = false
		low = false
		side = false
		face = ""
		card_en = ""
		body_en = ""
		shown += 1
		cards.append(title)

	## hud.gd `set_card_close`: the button the card's ✕ presses (-1: none); `press_card_close`.
	var close_as := -1

	func set_card_close(index: int) -> void:
		close_as = index

	func card_close() -> int:
		return close_as if card != "" else -1

	func press_card_close() -> bool:
		if card_close() < 0:
			return false
		press(close_as)
		return true

	func hide_card() -> void:
		_owner = null
		close_as = -1
		card = ""
		body = ""
		buttons = 0
		button_words = PackedStringArray()

	## hud.gd's minimap mark of a road scene (crash_scenes.gd; INF: none).
	var scene_mark := Vector2.INF

	func set_scene_mark(at: Vector2) -> void:
		scene_mark = at

	## As hud.gd (screens v3): the next card's ticket parts (order, receipt); kept for a check.
	var card_ticket := {}
	func set_card_ticket(parts: Dictionary) -> void:
		card_ticket = parts
		if int(parts.get("close", -1)) >= 0:
			close_as = int(parts["close"])

	## As hud.gd: whether the HELI chip is locked (it toasts then). A check sets `vehicle_locked`.
	var vehicle_locked := false
	func refuse_locked() -> bool:
		return vehicle_locked

	# 2 is Messages.INFO, hud.gd's default.
	func toast(a: String, b := "", priority := 2, objective_id := "", _resume_reading := false) -> void:
		toast_priority = priority
		toast_objective = objective_id
		toasts.append(a)
		toasts_en.append(b)

	## As hud.gd: the toast asked for last is the one on the screen, unless a check hides it (`toast_waits`).
	var toast_waits := false
	var goal_text: Callable
	func toast_is(a: String) -> bool:
		return not toast_waits and not toasts.is_empty() and toasts.back() == a

	## The last toast's rank (messages.gd): below QUEST_LINE it may expire unread in a job.
	var toast_priority := -1
	## The last toast's objective id. At QUEST_LINE one makes it a standing instruction, up until withdrawn.
	var toast_objective := ""

	## The requests to retire a toast, kept apart from the history of what was sent.
	var dismissed_toasts: Array[String] = []
	var withdrawn: Array[String] = []

	func withdraw(id: String) -> void:
		withdrawn.append(id)

	func dismiss_toast(_text: String, gloss := "") -> void:
		dismissed_toasts.append(gloss)

	## hud.gd's find toast (a collection's NEW ENTRY): shown at once here, as in free roam.
	func find_toast(a: String, b := "") -> void:
		toast(a, b)

	## The English of each small toast, in step with `ambient`.
	var ambient_en: Array[String] = []

	func ambient_toast(a: String, b := "") -> void:
		ambient.append(a)
		ambient_en.append(b)

	var nitro_held := false
	var capture_nitro_taps := false
	var nitro_taps := 0
	var nitro_display: Array = []

	## A finger on the nitro's place, or on the horn that has it: the real one counts it only for an owner that asked.
	func tap_nitro() -> void:
		if capture_nitro_taps:
			nitro_taps += 1

	func consume_nitro_taps() -> int:
		var taps := nitro_taps
		nitro_taps = 0
		return taps

	func set_nitro(owned: bool, charge: float, bottles := 2, burning := false) -> void:
		nitro_display = [owned, charge, bottles, burning]

	var horn: Array = [false, 1.0, false]

	## The pedals are off the screen while the car is held.
	var pedals_hidden := false
	func set_pedals_hidden(on: bool) -> void:
		pedals_hidden = on

	func set_horn(on: bool, ready: float, lit: bool) -> void:
		horn = [on, ready, lit]

	func set_minimap_dots(points: PackedVector2Array, _colours: PackedColorArray) -> void:
		mini_dots = points.size()

	## The status line's small pictures as they were last given (hud.gd `show_status`'s `icons`:
	## the kebab's heat, the jars); {} when the line has none.
	var icons := {}
	## The status line's chase flag as last given (hud.gd `show_status`: a race or a chase, the radio host waits).
	var status_chase := false
	var status_goal := Vector3.INF
	var status_source := ""
	var status_owner := 0

	func show_status(t: String, c: String, d: String, h: String, p: float, a: Color, b := "", i := {}, he := "", chase := false, facts := {}) -> void:
		icons = i
		status_owner = facts.get("owner", 0)
		status_goal = facts.get("nav_goal", Vector3.INF)
		status_source = facts.get("nav_source", "")
		status_chase = chase
		status = h
		hint_en = he
		count = c
		distance = d
		progress = p
		lines += 1
		status_title = t
		tint = a
		badge = b

	func update_boat_status(owner: int, clock: String, fill: float) -> bool:
		if status_owner != owner:
			return false
		count = clock
		progress = fill
		return true

	func hide_status() -> void:
		icons = {}
		status_owner = 0
		status = ""
		count = ""
		distance = ""
		progress = 0.0
		status_title = ""
		badge = ""
		hint_en = ""

	## How often the news ticker was sent off (hud.gd `ticker_out`: a call or a request takes its place).
	var tickers := 0

	func ticker_out() -> void:
		tickers += 1

	## hud.gd's `set_minimap_route`: the line the minimap draws now, its colour, and how often it was set.
	var route := PackedVector2Array()
	var route_ids := PackedInt32Array()
	var route_colour := Color.WHITE
	var routes_set := 0

	## Whose the route is (hud.gd's owner rule) and how often a `clear_minimap_route` came.
	var route_owner := ""
	var routes_cleared := 0
	var route_generation := -1
	var route_goal := Vector3.INF
	var route_source := ""
	var route_replan := false

	func set_minimap_route(points: PackedVector2Array, colour: Color, who := "", ids := PackedInt32Array(),
			generation := -1, goal := Vector3.INF, source := "", replan := false) -> void:
		route = points
		route_ids = ids
		route_colour = colour
		route_owner = who
		route_generation = generation
		route_goal = goal
		route_source = source
		route_replan = replan
		routes_set += 1

	## hud.gd's `clear_minimap_route`: the route goes only when `who` owns it.
	func clear_minimap_route(who: String, _clear_waiting := true) -> void:
		routes_cleared += 1
		if who == route_owner:
			route = PackedVector2Array()
			route_ids = PackedInt32Array()
			route_owner = ""

	## hud.gd's route and car reads (target_route.gd): the route now, its owner, and where the car is
	## and heads on the map (set `car_at`, `heading` and `flying` in the check).
	var car_at := Vector2.ZERO
	var heading := Vector2.UP
	var flying := false

	func _route_current() -> bool:
		return not flying and (route_generation < 0 or markers.matches_leg(route_generation, route_goal, route_source))

	func minimap_route() -> PackedVector2Array:
		return route if _route_current() else PackedVector2Array()

	func minimap_route_ids() -> PackedInt32Array:
		return route_ids if _route_current() else PackedInt32Array()

	func minimap_route_owner() -> String:
		return route_owner if _route_current() else ""

	func minimap_route_replans() -> bool:
		return route_replan

	## hud.gd's `set_minimap_turn`: the next junction's dot on the minimap.
	var mini_turn := Vector2.INF

	func set_minimap_turn(at: Vector2) -> void:
		mini_turn = at

	func minimap_car() -> Vector2:
		return car_at

	func minimap_heading() -> Vector2:
		return heading

	func hide_challenge() -> void:
		challenge = ""
		challenges_hidden += 1

	## The English of the buttons' words (as the card gave them; `set_card_button` changes them), how
	## often `set_card_button` changed one and how often it found no card or no such button.
	var button_words_en := PackedStringArray()
	var buttons_set := 0
	var buttons_lost := 0

	## hud.gd's `set_card_button`: relabels button `i` of the card that is up.
	func set_card_button(i: int, pl: String, en: String) -> void:
		if card == "" or i < 0 or i >= button_words.size():
			buttons_lost += 1
			return
		button_words[i] = pl
		button_words_en[i] = en
		buttons_set += 1

	## hud.gd's `show_challenge`: the courier's challenge (its text, colour and the two sub lines).
	var challenge := ""
	var challenge_accent := Color.WHITE
	var challenge_sub := ""
	var challenge_sub_en := ""

	func show_challenge(text: String, accent_: Color, _gloss := "flash your lights to race (L)", sub := "", sub_en := "") -> void:
		challenge = text
		challenge_accent = accent_
		challenge_sub = sub
		challenge_sub_en = sub_en

	func show_pill(pl: String, en := "", who := "call") -> void:
		pill = who
		pill_word = pl
		pill_en = en

	func hide_pill() -> void:
		pill = ""
		pill_word = ""
		pills_hidden += 1

	func pill_shown(who: String) -> bool:
		return pill == who

	func pill_free_for(_who: String) -> bool:
		return pill_free

	func show_banner(text: String, _a: Color) -> void:
		banner_serial += 1
		banner = text
		banners.append(text)

	## The feedback sounds asked for, in order (hud.gd `cue`; `tick_clock` asks for "tick").
	var cues := PackedStringArray()
	var _tick_at := -1

	func cue(n: String) -> void:
		if not GameSfx.UI.has(n):
			push_error("no interface sound named \"%s\": the game plays nothing (sfx.gd UI)" % n)
		cues.append(n)

	func tick_clock(left: float) -> void:
		var s := ceili(left)
		if s > 10 or left <= 0.0:
			_tick_at = -1
		elif s != _tick_at:
			_tick_at = s
			cue("tick")

	func hide_banner() -> void:
		banner = ""

	func show_note(title: String, text: String, _a: Color, _priority := 2, _group := "", _entry := "", objective_id := "") -> void:
		notes.append(title + ": " + text)
		note_titles.append(title)
		note_texts.append(text)
		if objective_id != "":
			messages.caption_displayed.emit({"objective_id": objective_id})

	## hud.gd's `notebook_changed` (the notebook's button gets its mark): how often it was asked for.
	var notebook_changes := 0

	func notebook_changed() -> void:
		notebook_changes += 1

	func set_quest_dots(points: PackedVector2Array, _colours: PackedColorArray) -> void:
		dots = points.size()

	## As hud.gd: a guided flight keeps the ▲ ▼ pads away.
	var guided := false
	func set_guided(on: bool) -> void:
		guided = on

	func set_hush(on: bool) -> void:
		hush = on

	# The card's owner, as in hud.gd.
	func own_card(o: Object, modal := false) -> void:
		_owner = o
		card_modal = modal

	# The card's speaker, as in hud.gd (activity.gd `card_face`).
	func set_card_face(who: String, _accent: Color) -> void:
		card_face = who

	func card_is(o: Object) -> bool:
		return _owner == o and card != ""

	func card_showing() -> bool:
		return card != ""

	func call_visible() -> bool:
		return card_showing()

	## hud.gd's `cards_up`: true while a card is up (a job asks before it offers).
	func cards_up() -> bool:
		return card != ""

	## What `call_ok` answers (hud.gd: whether a call may ring now); a check sets it to false.
	var calls_ok := true

	func call_ok() -> bool:
		return calls_ok

	## What `call_far` answers (hud.gd: after a no, no call for minutes); a check sets it to true.
	var far := false

	func call_far() -> bool:
		return far

	## messages.gd's context (`context_now`); a check sets a chase.
	var context_is := 0

	func context_now() -> int:
		return context_is

	func offer_ok() -> bool:
		return calls_ok

	## What `ring_ok` answers (hud.gd: a ringing card may come up now, the owed chapter call's and the
	## re-rings' gate); a check sets it to false.
	var rings_ok := true

	func ring_ok(_over_order := false) -> bool:
		return rings_ok

	## hud.gd `press_card`: a key's press of the showing card's button `i` (false with no card up).
	func press_card(i: int) -> bool:
		if card == "":
			return false
		press(i)
		return true

	## A tap on the card's button `i`: to the card's owner, else to every listener.
	func press(i: int) -> void:
		if _owner != null and is_instance_valid(_owner):
			_owner.card_pressed(i)
		else:
			broadcast += 1
			card_pressed.emit(i)


class Dialogue extends Node:
	## "group:tag" of every line asked for.
	var said: Array[String] = []
	## Where each was said, in step with `said`: the anchor as it was given (a node, a place, or
	## a Callable that names the place), and the speaker's name.
	var anchors: Array = []
	var speakers: Array[String] = []
	## How each was said, in step with `said`: [seconds, colour, height, prefer].
	var hows: Array = []
	## Each line's group and its tag apart, its class in the chatter budget (chatter.gd: QUEST, POLICE,
	## REACTION, AMBIENT) and its key ("bump", "near_miss"; "" for most), in step with `said`.
	var groups: Array[String] = []
	var tags: Array[String] = []
	var kinds: Array[int] = []
	var keys: Array[String] = []
	## What `say` answers (dialogue.gd: the line, or [] when the group has none or the budget dropped it).
	var say_words: Array = []
	## dialogue.gd's bubbles (a script that speaks its own lines over the car uses them).
	var bubbles: Control
	## dialogue.gd's `line`: "group:tag" of every line taken as words (for a card), and what it
	## answers ([Polish, English]; [] for a group with no line).
	var line_asks: Array[String] = []
	var line_words: Array = ["…", "…"]
	## Whether each of those lines was asked for as the preferred one (`line`'s third argument), in step with `line_asks`.
	var line_prefers: Array[bool] = []
	## What `line` answers when it is switched off: an empty bag, as dialogue.gd's for a group it has no line for.
	var no_lines := false
	## "group:tag" to a Dictionary `line` appends to the words it answers (dialogue.gd's note on a line).
	var line_notes := {}
	## Whether each `say` asked for the small bubble, in step with `said`.
	var smalls: Array[bool] = []

	func say(anchor: Variant, who: String, group: String, tag := "", s := 4.0, c := Color("#ffd23f"), h := 2.6, p := false, k := Chatter.QUEST, key := "", small := false) -> Array:
		said.append(group + ":" + tag)
		smalls.append(small)
		groups.append(group)
		tags.append(tag)
		kinds.append(k)
		keys.append(key)
		anchors.append(anchor)
		speakers.append(who)
		hows.append([s, c, h, p])
		return say_words

	## Forgets every line said and asked for so far (a check that starts a new part with a clean record); the
	## words `say` and `line` answer stay as they are.
	func forget() -> void:
		said.clear()
		groups.clear()
		tags.clear()
		kinds.clear()
		keys.clear()
		anchors.clear()
		speakers.clear()
		hows.clear()
		line_asks.clear()
		line_prefers.clear()

	## How often the line of `group` with `tag` was said or taken as words (`say` and its kin, and `line`).
	func count(group: String, tag: String) -> int:
		var key := group + ":" + tag
		return said.count(key) + line_asks.count(key)

	func line(group: String, tag := "", prefer := false) -> Array:
		line_asks.append(group + ":" + tag)
		line_prefers.append(prefer)
		if no_lines:
			return []
		var key := group + ":" + tag
		if line_notes.has(key):
			return line_words + [line_notes[key]]
		return line_words

	## dialogue.gd's `notes`: the line's third entry when it is a Dictionary.
	func notes(l: Array) -> Dictionary:
		return l[2] if l.size() > 2 and l[2] is Dictionary else {}

	func broadcast(station: Node, l: Array, fields := {}, priority := 1, on_shown := Callable(), host := false) -> void:
		var source := preload("res://scripts/dialogue.gd").new()
		source.broadcast(station, l, fields, priority, on_shown, host)
		source.free()

	## dialogue.gd's ambient chatter (a bystander's line): remembered the same way, as an AMBIENT line.
	func say_ambient(anchor: Variant, who: String, group: String, tag := "", s := 4.0, c := Color("#ffd23f"), h := 2.6, p := false) -> Array:
		return say(anchor, who, group, tag, s, c, h, p, Chatter.AMBIENT)

	## dialogue.gd's line of someone reacting to the player (a shout, a near miss): a REACTION line with its key.
	func say_reaction(anchor: Variant, who: String, group: String, tag := "", s := 4.0, c := Color("#ffd23f"), h := 2.6, p := false, key := "") -> Array:
		return say(anchor, who, group, tag, s, c, h, p, Chatter.REACTION, key)


## bubbles.gd: the lines said over the car (Polish), and whether the chatter budget lets one out.
class Bubbles extends Control:
	var said: Array[String] = []
	var ok := true
	## bubbles.gd's switch that hushes every bubble, how often they were all cleared, and what
	## `is_talking` answers.
	var quiet_all := false
	var cleared := 0
	var talking := false

	func clear() -> void:
		cleared += 1

	## bubbles.gd's `forget`: the speakers whose lines were dropped.
	var forgotten: Array[String] = []

	func forget(speaker: String) -> void:
		forgotten.append(speaker)

	func is_talking(_anchor: Variant) -> bool:
		return talking

	func say(_anchor: Variant, _who: String, pl: String, _en := "", s := 4.0, c := Color("#ffd23f"), _h := 2.6, k := Chatter.QUEST, key := "", small := false, _objective_id := "", _short := []) -> bool:
		if ok:
			smalls.append(small)
			said.append(pl)
			durations.append(s)
			colours.append(c)
			kinds.append(k)
			keys.append(key)
		return ok

	## Each bubble's class in the chatter budget and its key, in step with `said`; and whether it was set small.
	var smalls: Array[bool] = []
	var kinds: Array[int] = []
	var keys: Array[String] = []

	## bubbles.gd's `say_ambient` and `say_reaction`: the same bubble, as an AMBIENT or a REACTION line.
	func say_ambient(anchor: Variant, who: String, pl: String, en := "", s := 4.0, c := Color("#ffd23f"), h := 2.6) -> bool:
		return say(anchor, who, pl, en, s, c, h, Chatter.AMBIENT)

	func say_reaction(anchor: Variant, who: String, pl: String, en := "", s := 4.0, c := Color("#ffd23f"), h := 2.6, key := "") -> bool:
		return say(anchor, who, pl, en, s, c, h, Chatter.REACTION, key)

	## bubbles.gd's `allows` (would a line of this class show now: `ok`) and `muted` (the player drives too
	## fast for ambient chatter: `mute`).
	var mute := false

	func allows(_kind: int, _key := "") -> bool:
		return ok

	func muted() -> bool:
		return mute

	## How many bubbles are up: none, the stand-in only records.
	func count() -> int:
		return 0

	## The colour of each of those bubbles, in step with `said`.
	var colours: Array[Color] = []

	## How long each of those bubbles stays (seconds), in step with `said`.
	var durations: Array[float] = []

	## bubbles.gd's `hush`: the anchors whose bubble was taken down, in order.
	var hushed: Array = []

	func hush(anchor: Variant) -> void:
		hushed.append(anchor)


## missions.gd as an activity's check sees it (M1): the rescue line on the activity kit. A check joins it to
## its director last (`director.add(calls)`), as main.gd joins the rescue line, so the activity's own tests
## (`free_now`, `calls_held`, `call_waiting`, a `mission_on` the check binds to the director) count it as the
## game's. It runs nothing by itself: a check puts it where it needs it (`put`): its call ringing on the
## context button (Phase.RING), its card up (OFFER), a rescue under way (RUN; `aim`: someone to go to,
## `has_target`), or nothing (IDLE). `_held()` is the countdown's hold as missions.gd's: another activity's
## run whose `rescue_calls` holds or restarts the calls, or one of main.gd's own holds (the phone bench, a
## boat ride: the director's `hold_calls`, which no activity writes). `closed` counts the line closing
## (`close`), which a RESTART activity's run does as it starts and as it ends (the director's
## `calls_put_off`).
class Calls extends "res://scripts/activity.gd":
	var closed := 0
	var _aim := false

	func _init() -> void:
		tag = "rescue"
		pill_call = true
		flown = true
		card_life = INF

	func _process(_dt: float) -> void:
		pass

	## missions.gd's: the call put off (the pill, the card and the status line down), nothing ringing.
	func close() -> void:
		closed += 1
		phase = Phase.IDLE
		_aim = false

	func has_target() -> bool:
		return _aim

	func _held() -> bool:
		return bool(calls_held.call())

	func calls_put_off() -> void:
		close()

	## The check's own: the line where the check needs it (`aim`: a rescue has someone to go to).
	func put(p: Phase, aim := false) -> void:
		phase = p
		_aim = aim


## A real save with its atomic temporary file obstructed, as in check_garage.gd.
class ShopWrite extends RefCounted:
	var wallet := preload("res://scripts/wallet.gd").new()
	var receipt := ConfigFile.new()
	var changes: Array = []
	var _before: PackedByteArray
	var _writes: int

	func _init(name: String, balance: int, respect := 0) -> void:
		wallet.path = "user://check_shop_%s_%d.cfg" % [name, OS.get_process_id()]
		wallet.zl = balance
		wallet.respect = respect
		wallet.changed.connect(_changed)

	func block() -> void:
		wallet.save()
		assert(wallet.save_error == OK)
		_before = FileAccess.get_file_as_bytes(wallet.path)
		_writes = wallet.write_count()
		var err := DirAccess.make_dir_absolute(wallet.path + ".tmp")
		assert(err == OK)

	func failed() -> bool:
		return wallet.save_error != OK and wallet.write_count() == _writes + 1 \
				and changes.is_empty() and FileAccess.get_file_as_bytes(wallet.path) == _before

	func unblock() -> void:
		var err := DirAccess.remove_absolute(wallet.path + ".tmp")
		assert(err == OK)

	func committed(balance: int, delta: int, publishes := true) -> bool:
		var writes_ok: bool = wallet.save_error == OK and wallet.write_count() == _writes + 2 and wallet.zl == balance
		if publishes:
			return writes_ok and changes == [[balance, delta, balance]]
		return writes_ok and changes.is_empty() and receipt.load(wallet.path) == OK

	func close() -> void:
		DirAccess.remove_absolute(wallet.path)
		wallet.free()

	func _changed(balance: int, _respect: int, delta: int) -> void:
		var err := receipt.load(wallet.path)
		changes.append([balance, delta, receipt.get_value("wallet", "zl", -1) if err == OK else -1])


class Wallet extends Node:
	## wallet.gd's: a job paid, inside the pay (first10.gd opens HELI on it).
	signal job_paid(kind: String)
	var money := 0
	var respect := 0
	## wallet.gd's own name for the money (a script's log line reads it).
	var zl: int:
		get:
			return money
	var kinds: Array[String] = []
	## wallet.gd's kept facts (a club card, a count of wins) and the best time under each key.
	var keep := {}
	var best := {}
	## wallet.gd's jobs done by kind and its [intro] marks (the chair race's invite reads `pong`, sets a NEW mark).
	var jobs := {}
	var intro := {}
	## The joke notebook's count today (wallet.gd), the night's mandat reads it.
	var cautions_today := 0

	## Every payment as [amount, gain, kind], in step with `kinds` (a check that tells two payments of one delivery apart).
	var payments: Array = []

	func pay_run(amount: int, gain: int, kind: String, paid: bool, confirm: Callable, checkpoint: String) -> void:
		if paid:
			pay(amount, gain, kind)
		confirm.call(0)

	func pay(amount: int, gain := 0, kind := "") -> void:
		money += amount
		respect += gain
		kinds.append(kind)
		payments.append([amount, gain, kind])
		job_paid.emit(kind)

	## The in-memory purchase, as with a --nosave wallet.
	func commit_shop(price: int, apply := Callable()) -> String:
		if price < 0 or (price > 0 and price > money):
			return "short"
		money -= price
		if apply.is_valid():
			apply.call()
		saves += 1
		return ""

	func commit_fine(price: int, loss: int, least: int) -> int:
		var taken := clampi(respect - least, 0, maxi(loss, 0))
		if price == 0 and taken == 0:
			return 0
		return taken if commit_shop(price, func() -> void: respect -= taken) == "" else -1

	func keep_progress(key: String, value: Variant) -> void:
		keep[key] = value

	## wallet.gd's `best_time`: the best time under the key, -1.0 when there is none.
	func best_time(key: String) -> float:
		return float(best.get(key, -1.0))

	## wallet.gd's `record`: the time snapped to `step` first, true if it beats the best (or is the first).
	func record(key: String, seconds: float, step := 0.1) -> bool:
		var t := snappedf(seconds, step)
		if best.has(key) and float(best[key]) <= t:
			return false
		best[key] = t
		recorded_held = held > 0
		return true

	## wallet.gd's `keep_set`: the value kept under the key (null erases it), and a save.
	func keep_set(key: String, value: Variant) -> void:
		if value == null:
			keep.erase(key)
		else:
			keep[key] = value
		saves += 1

	## wallet.gd's `keep_unset`: the key dropped, no save of its own.
	func keep_unset(key: String) -> void:
		keep.erase(key)

	## wallet.gd's `add_respect` and `lose_respect` (road life: the ambulance's rules).
	func add_respect(gain: int) -> void:
		respect += gain

	func lose_respect(loss: int, least: int) -> int:
		var take := clampi(respect - least, 0, maxi(loss, 0))
		respect -= take
		return take

	func mark_story_invitation(id: String, started: bool) -> void:
		if preload("res://scripts/story_arc.gd").mark_invitation(intro, id, started):
			save()


	## wallet.gd's `save`: how often it was asked for.
	var saves := 0
	var held := 0
	## Whether the last time recorded went into the same held save as its pay.
	var recorded_held := false

	func hold_save() -> void:
		held += 1

	func release_save() -> void:
		held -= 1

	func save() -> void:
		saves += 1


## Records a game's time change without rendering the new sky.
class Clock extends Node:
	var hour := 23.0

	func local_clock() -> Dictionary:
		return {"hour": hour, "weekday": 3}

	func set_hour(value: float, _instant := false) -> void:
		hour = value

	func lit() -> bool:
		return hour < 7.0 or hour >= 18.0


## map_builder.gd's heights for a check with no city: the ground, the terrain, every deck and tunnel floor and
## the top of whatever stands at a point lie flat at 0, no point is under a roof and none is in a tunnel.
## It has no shore and no edge (`shore_distance`, `in_map`, `bounds`), and must not grow them: the game asks a
## map for those only when it has them (landmarks.gd, lane_graph.gd), so every check on the flat map would
## play something else. A check that needs a slope, a shore or its own roofs writes a class that extends
## this one with those functions only; they must take the game's arguments (check_fakes.gd A and B).
class FlatMap extends Node3D:
	## The ground's material, which main.gd hands to what paints on it.
	var flat_material: ShaderMaterial

	## What `roof_height` answers: far under everything, so no point is under a roof (-INF for a check whose
	## map said so).
	var roof_level := -1000.0

	func ground_height(_x: float, _z: float) -> float:
		return 0.0

	func terrain_height(_x: float, _z: float) -> float:
		return 0.0

	func deck_height(_g: int, _x: float, _z: float, _lanes := false) -> float:
		return 0.0

	func tunnel_height(_t: int, _x: float, _z: float) -> float:
		return 0.0

	func roof_height(_x: float, _z: float) -> float:
		return roof_level

	func top_height(_x: float, _z: float, _radius := 0.0) -> float:
		return 0.0

	func in_tunnel(_x: float, _z: float, _y: float) -> bool:
		return false

	## map_builder.gd's crown grid, for the stages that keep off the trees.
	var under_crown := false
	## One tree on the flat city: its middle, and the radius of its crown (0: no tree).
	var tree_at := Vector2.ZERO
	var tree_m := 0.0

	func crown_over(x: float, z: float) -> bool:
		return under_crown or tree_at.distance_to(Vector2(x, z)) < tree_m

	func crown_covers(x: float, _y: float, z: float) -> bool:
		return crown_over(x, z)


class Car extends Node3D:
	signal bumped(collider: Object, speed: float)
	## car.gd's speed (m/s) and what the test flags set when they put the car somewhere.
	var vel := Vector3.ZERO
	var forward_speed := 0.0
	var throttle := 0.0


## map_builder.gd as landmarks.gd's builders, the place scripts and the facade kit see it while they build
## (tech-debt TD-11 group 3; it was `StubMap` in mesh_probe.gd and a copy in check_sites.gd): the ground and
## the terrain flat at 0, no platform and no tunnel under a point, the sunken places of map_builder's
## SUNKEN with their tops at 0 and floors 3.4 m under it, an empty roof grid, and the colliders and roof
## triangles the builders hand it kept (`_wall_faces`, `roof_tris`). It is no FlatMap: the builders reach
## into map_builder's own fields and helpers, and a FlatMap's decks, roofs and tunnels would answer
## `has_method` where this map must not. `data` is the bake's dictionary (empty: a check fills what it needs).
class BuilderMap extends Node3D:
	const ROOF_CELL := 4.0
	var _roof_x0 := 0.0
	var _roof_z0 := 0.0
	var _roof_nx := 0
	var _roof_nz := 0
	var _wall_faces := PackedVector3Array()
	var data: Dictionary = {}
	var _terrain := {"step": 10.0}
	var flat := 0.0  # the height of the flat ground (export_sites.gd --ground=)
	var hills := {}  # or the real ground, terrain.json as read (export_sites.gd --ground=map)
	## How many triangles the builders laid on the roof grid (`_roof_triangle`).
	var roof_tris := 0
	## The sunken places (map_builder SUNKEN) on the flat ground: tops at 0, floors 3.4 m under it.
	var _sunk: Array[Dictionary] = []
	## The Christmas set's nodes (Place.pour_xmas, part_xmas), shown and hidden by the map's own rule.
	var xmas_shown := true
	var _xmas_nodes: Array[Node] = []

	func join_xmas(n: Node) -> void:
		n.add_to_group(&"xmas_set")
		_xmas_nodes.append(n)

	func show_xmas(on: bool) -> void:
		xmas_shown = on
		var mb: GDScript = load("res://scripts/map_builder.gd")
		for n in _xmas_nodes:
			if is_instance_valid(n):
				mb.show_xmas_node(n, on)

	func _init() -> void:
		# Loaded here, not preloaded at the top: every check takes fakes.gd, and only these build.
		var mb: GDScript = load("res://scripts/map_builder.gd")
		for e: Dictionary in mb.SUNKEN:
			var f := e.duplicate()
			if not is_nan(float(f["hb"])):
				f["hb"] = -3.4
			if f.has("rim"):
				f["rim"] = 0.0
			_sunk.append(mb.sunk_entry(f, 0.0, 10.0))

	## map_builder.gd's window axes on a wall.
	func _bay_fit(seat: float, length: float, bay: float) -> Vector2:
		return load("res://scripts/map_builder.gd")._bay_fit(seat, length, bay)

	## No lanes here, so no traffic ever brushes a stop's railing.
	func stop_rail_clear(_a: Vector2, _b: Vector2, _y: float) -> bool:
		return true

	## map_builder.gd's collider by class (step 1, solid classes): here one bag. The site's hint (`_drawn`, city objects
	## step 4) is check_colliders.gd's, not the builders' checks'.
	func _solid(_cls: StringName, faces: PackedVector3Array, _drawn := {}) -> void:
		_wall_faces.append_array(faces)

	func _grid_height(_x: float, _z: float) -> float:
		return 0.0

	func sunk_floor(x: float, z: float, _grown := false) -> float:
		for sk: Dictionary in _sunk:
			if Geometry2D.is_point_in_polygon(Vector2(x, z), sk["ring"]):
				return sunk_level(sk, Vector2(x, z))
		return INF

	static func sunk_level(sk: Dictionary, p: Vector2) -> float:
		return (load("res://scripts/map_builder.gd") as GDScript).call("sunk_level", sk, p)

	## map_builder.gd's: plan point (x, z) in a river floor ring (SUNKEN `water`).
	func in_quay_water(x: float, z: float) -> bool:
		for sk: Dictionary in _sunk:
			if sk.get("water", false) and Geometry2D.is_point_in_polygon(Vector2(x, z), sk["ring"]):
				return true
		return false

	func terrain_height(x: float, z: float) -> float:
		if hills.is_empty():
			return flat
		var i := clampi(roundi((x - float(hills["x0"])) / float(hills["step"])), 0, int(hills["nx"]) - 1)
		var j := maxi(roundi((z - float(hills["z0"])) / float(hills["step"])), 0)
		var h: Array = hills["h"]
		return float(h[mini(j * int(hills["nx"]) + i, h.size() - 1)])

	func ground_height(_x: float, _z: float) -> float:
		return 0.0

	func platform_top(_x: float, _z: float, _raised_only := false, _group := -1) -> float:
		return NAN

	func tunnel_floor_under(_x: float, _z: float) -> float:
		return NAN

	func _roof_triangle(_a: Vector3, _b: Vector3, _c: Vector3, _is_roof: bool, _col := Color(0, 0, 0, 0)) -> void:
		roof_tris += 1


## The phone's map (2026-11-15, after the Warsaw Spire's lights and Tamka's bollards and street plates were found
## missing on the prebuilt city): the BuilderMap as a place script finds it once the streamed city is open on the
## prebuilt path, the iPhone's. It holds only the game's index: the bake's whole dictionary less the keys
## tools/bake_sectors.py leaves to the sectors (SECTOR_ONLY: a sector's file is gone once it is built, and the
## prebuilt city has no files at all) and less the ones tools/bake_city.gd drops from the prebuilt index
## (BUILDER_ONLY), packed as IndexPack packs it. It is `index_data` and `data` both, as SectorStreamer.open hands
## it over. A place that reads lamps, benches, steps, kerbs or islands, from `data` or from ctx's "data", finds
## none here: check_place_scripts.gd builds every place on this map and on the whole map and fails when a
## place comes out short on this one. Made by `phone_map(whole)`; `problem` says why it could not be made.
class PhoneMap extends BuilderMap:
	var index_data: Dictionary = {}
	var problem := ""


## The phone's map for the bake's whole dictionary (map/centrum.json). Its lists are deep copies: packing
## them must not touch `whole`, which the check builds the other map from.
static func phone_map(whole: Dictionary) -> PhoneMap:
	var m := PhoneMap.new()
	var drop := sector_only_keys()
	if drop.is_empty():
		m.problem = "no SECTOR_ONLY set found in tools/bake_sectors.py (the phone's index cannot be made)"
	for k: String in (load("res://tools/bake_city.gd") as GDScript).get_script_constant_map()["BUILDER_ONLY"]:
		drop.append(k)
	var index := {}
	for k: String in whole:
		if not drop.has(k):
			index[k] = whole[k].duplicate(true) if whole[k] is Array or whole[k] is Dictionary else whole[k]
	(load("res://scripts/index_pack.gd") as GDScript).call("pack", index)
	m.index_data = index
	m.data = index
	return m


## For a check that verify.sh runs with `--fixed-fps 60` (an engine flag OS.get_cmdline_args() does not show):
## call it first thing in `_initialize`. It adds FixedFpsProbe, which reads the engine's frame step on its
## second frame and, unless the step is exactly 1/60 s, prints "<name>: FAIL needs the engine flag --fixed-fps 60"
## and quits with 1. Without the flag a headless frame is a millisecond or less, so a check's waits on the game's
## own timers, its frame budgets and its speeds measured over frames come out wrong and read as a game bug
## (check_street_meet's "the banner goes" / "the tree goes", 6 Dec, reported as main being red). Synchronous, so
## a check driven by `_physics_process` starts as before. tools/check_fixed_fps.py (verify step `fixedfps`) holds
## every such check to calling it with its own name. A check that ends before a second frame (check_drift_event does
## its runs inside one) is never stopped: then no frame's length could change its result.
static func require_fixed_fps(tree: SceneTree, check_name: String) -> void:
	var probe := FixedFpsProbe.new()
	probe.name = "FixedFpsProbe"
	probe.check_name = check_name
	probe.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child.call_deferred(probe)


## The probe of require_fixed_fps: one frame step read, then it removes itself.
class FixedFpsProbe extends Node:
	var check_name := ""
	var _seen := 0

	func _process(delta: float) -> void:
		_seen += 1
		if _seen < 2:
			return
		if not is_equal_approx(delta, 1.0 / 60.0):
			print("%s: FAIL needs the engine flag --fixed-fps 60 (a frame here was %.4f s, not 1/60)" % [check_name, delta])
			get_tree().quit(1)
		queue_free()


## The driver's local box is centred on X and Z and rests on the road.
static func body_fits_driver(mesh: Mesh, size: Vector3) -> bool:
	var bounds := AABB(Vector3(-size.x * 0.5, 0, -size.z * 0.5), size)
	return bounds.grow(0.0001).encloses(mesh.get_aabb())


## At each hub, intersect the side panel, rich well, tyre and cap independently.
static func sporting_wheel_order(mesh: ArrayMesh, profile: Dictionary, rich: bool) -> bool:
	const Models := preload("res://scripts/models.gd")
	var arrays := mesh.surface_get_arrays(0)
	var positions: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var r: float = profile["r"]
	var y := maxf(float(profile["sill"]) + 0.025, r * cos(PI / (8 if rich else 6)) + r * 0.28)
	var finishes := [Models.WELL.to_rgba32(), Models.TYRE.to_rgba32(), Models.HUB.to_rgba32()]
	for side: float in [-1, 1]:
		for z: float in [profile["axle_f"], profile["axle_r"]]:
			var layers := PackedFloat32Array([-INF, -INF, -INF, -INF])
			var outside := Vector3(side * (float(profile["W"]) + 0.04), y, z)
			var inside := Vector3(side * (float(profile["W"]) - 0.09), y, z)
			for i in range(0, indices.size(), 3):
				var a := indices[i]
				var hit: Variant = Geometry3D.segment_intersects_triangle(outside, inside,
						positions[a], positions[indices[i + 1]], positions[indices[i + 2]])
				if hit != null:
					var layer := finishes.find(colours[a].to_rgba32()) + 1
					layers[layer] = maxf(layers[layer], side * hit.x)
			if not is_finite(layers[0]) or layers[0] >= layers[2] or layers[2] >= layers[3]:
				return false
			if rich and (layers[0] >= layers[1] or layers[1] >= layers[2]):
				return false
	return true


## tools/bake_sectors.py's SECTOR_ONLY, read from the script itself (one list: the bake's), or [] when the
## script or the set is not found.
static func sector_only_keys() -> Array[String]:
	var out: Array[String] = []
	var path := ProjectSettings.globalize_path("res://").path_join("../tools/bake_sectors.py").simplify_path()
	var src := FileAccess.get_file_as_string(path)
	var re := RegEx.create_from_string("(?m)^SECTOR_ONLY\\s*=\\s*\\{([^}]*)\\}")
	var hit := re.search(src)
	if hit == null:
		return out
	for q in RegEx.create_from_string("\"([a-z0-9_]+)\"").search_all(hit.get_string(1)):
		out.append(q.get_string(1))
	return out


## radio.gd for a check with no radio (TD-11 group 3): the station it is on, what it was tuned to and what was
## said on air, which of PÓŁNOC FM's tracks are open and who asked to open one, and the host's 02:00 moment.
class Radio extends Node:
	## The station on (radio.gd `station`): -1 is Off, as radio.gd starts. A check sets it to the one it plays on.
	var station := -1
	## Every `tune`, in order.
	var tuned: Array[int] = []
	## Every `announce`'s text, and its subtitle in step.
	var said: Array[String] = []
	var subtitles: Array[String] = []
	## `station_index`'s answers by key ({"mordor_fm": 3}); a key not here answers -1, as radio.gd does.
	var stations := {}
	## PÓŁNOC FM's tracks that are open, by number (1 is the first): `next_locked` answers the lowest of the
	## seven that is not, `unlock_track` opens one.
	var open := {}
	## Every `unlock_track`'s [number, why], in order, whether it opened the track or not.
	var unlocks: Array = []
	## The host's moment: how often it was asked, and what it answers (radio.gd: false when the radio is Off).
	var moments := 0
	var moment_ok := true

	func tune(index: int, _quiet := false) -> void:
		station = index
		tuned.append(index)

	func announce(text: String, subtitle := "", _priority := 1, on_shown := Callable(), _host := false, _short := []) -> void:
		said.append(text)
		subtitles.append(subtitle)
		if on_shown.is_valid():
			on_shown.call()

	func station_index(key: String) -> int:
		return int(stations.get(key, -1))

	func next_locked() -> int:
		for n in range(1, 8):
			if not open.has(n):
				return n
		return 0

	## True when it opened the track; false when it was open already, as radio.gd answers.
	func unlock_track(n: int, why := "egg") -> bool:
		unlocks.append([n, why])
		if open.has(n):
			return false
		open[n] = true
		return true

	func host_moment(_seconds := 10.0) -> bool:
		moments += 1
		return moment_ok


## sfx.gd for a check with no sound (TD-11 group 3): the sounds played at a place, and how often the engine
## was softened.
class Sfx extends Node3D:
	## Every `play_at`'s [name, where], in order.
	var played: Array = []
	var softened := 0
	## The rig's load (toilet_run.gd): the knocking cabins and the runners' feet.
	var rattle := 0.0
	var feet := 0.0

	## THE TAPCZAN's room bed (sfx.gd `pub_bed`): on while the player is inside.
	var pub_on := false

	func play_at(n: String, at: Vector3, _gain_db := 0.0) -> void:
		played.append([n, at])

	## A one-shot with no place (sfx.gd `play`): kept as [name, Vector3.INF].
	func play(n: String, _gain_db := 0.0, _pitch := 1.0, _bus := &"SFX", _from := 0.0) -> int:
		played.append([n, Vector3.INF])
		return -1

	func horn_player() -> void:
		play("horn_player")

	func pub_bed(on: bool) -> void:
		pub_on = on

	func soften_engine(_seconds: float) -> void:
		softened += 1

	## sfx.gd's `horn` and road life's `ambulance_siren`: the horns' places, the siren's last place.
	var horns: Array = []
	var horn_reasons: Array[int] = []
	var siren := Vector3.INF
	## True while the last siren asked for was the fire engine's.
	var siren_fire := false
	## True while it was the police's (street_pursuit.gd).
	var siren_patrol := false

	func horn(at: Vector3, reason: int) -> void:
		horns.append(at)
		horn_reasons.append(reason)

	func try_traffic_horn(at: Vector3, two_tone: bool, gain_db: float, reason: int) -> bool:
		horn(at, reason)
		play_at("horn_double" if two_tone else "horn", at, gain_db)
		return true

	func ambulance_siren(at: Vector3, fire := false, patrol := false) -> void:
		siren = at
		siren_fire = fire
		siren_patrol = patrol


## city_sounds.gd for a check with no city sounds (TD-11 group 3): the crowds asked for, by id.
class CitySounds extends Node3D:
	var crowds: Array[String] = []

	func add_crowd(id: String, _kind: String, _at: Vector3, _when: Callable) -> void:
		crowds.append(id)


## pedestrians.gd for a check with no walkers (TD-11 group 3): the figures standing at a bus stop and at a
## crash scene (each by its index, with where it stands), and how often people were startled.
class Walkers extends Node3D:
	var footway := true
	var stops := {}
	var scenes := {}
	var startled := 0

	func set_stop(i: int, at: Vector3, _yaw: float, _shirt: Color, _trousers: float) -> void:
		stops[i] = at

	func clear_stop(i: int) -> void:
		stops.erase(i)

	func set_scene(i: int, at: Vector3, _yaw: float, _shirt: Color, _trousers: float) -> void:
		scenes[i] = at

	func clear_scene(i: int) -> void:
		scenes.erase(i)

	func on_footway(_p: Vector2, _margin := 1.0) -> bool:
		return footway

	## How many walkers it startled: none here.
	func startle(_at: Vector2, _r: float, _run := 0.0, _level := INF) -> int:
		startled += 1
		return 0

	## pedestrians.gd's leap for a Kukuryźnik: how many leapt (`leap_answer`, 0 by default), counted.
	var leaps := 0
	var leap_answer := 0

	func leap(_at: Vector2, _dir: Vector2, _r: float, _related := false, _level := INF) -> int:
		leaps += 1
		return leap_answer

	## pedestrians.gd's dive for the player's car: where the divers were (`dive_answer`, none by default).
	var dive_asks := 0
	var dive_answer: Array[Vector3] = []

	func dive(_car: Vector3, _vel: Vector2, _half_w := 0.9) -> Array[Vector3]:
		dive_asks += 1
		return dive_answer

	## pedestrians.gd's guest slots (city life's walkers and runners): taken, not drawn.
	var guest_takes := 0

	func take_guests(_buf: PackedFloat32Array) -> void:
		guest_takes += 1


## tape.gd for a check with no tape (TD-11 group 3): the then cards stamped, by id.
class Tape extends Node3D:
	var stamped: Array[String] = []

	func stamp(id: String, _date := 0) -> void:
		stamped.append(id)
