extends RefCounted
## First hour step 6 (docs/design/onboarding-hints.md; the first-hour spec, section 6, accepted by
## F on 2026-11-15): short hints in play that show only when the player needs them. George Fan's
## rules: eight words at most, the game never pauses, a hint shows only to a player who has not
## done the thing, once (the ring's twice), and never in a race, a chase or a scripted moment (the
## message director's CHASE and FOCUS contexts), nor while a card is up.
##
## | id | the hint | shows when | goes when |
## | stop | "Slow down and stop in the ring" over the car | in a job's ring faster than STOP_FAST, the first STOP_TIMES times | the car stands |
## | reverse | "Hold BRAKE to reverse" round the brake | trying to drive in one spot for STALL_HINT s (car.gd `stalled`), before the tow offer at Car.STALL_TIME | the car moves |
## | minimap | "Tap the map: all of Warsaw" round the minimap | free driving after the first pay or MINIMAP_DRIVE_S s of it, the full map never opened; twice at most | the map opens |
## | heli | "Roof? Take the helicopter" round HELI | a rescue only the helicopter reaches, by car | the take-off |
## | tesla | "TESŁO from the sky: here's HELI" round HELI | story chapter 2 (Bartek's TESŁO, since 2026-12-10) is next and the player has never flown, or his run waits for the helicopter on the ground | the take-off |
## | fly | "Push up to fly, sideways to turn" over the helicopter | the first flight, hanging still | the first flight's first metres |
## | climb | "Hold: up and down" round the up pad | the first flight, until the up or down pad (or key) is used | climbing or sinking |
## | land | "Land by the person" over the helicopter | flying within LAND_NEAR m of a roof rescue's person | the pick-up |
## | phone | "Tap the phone for ideas" round the phone | a call turned down or rung out, or an explicit NO to Kebabulo, the phone on screen, never opened, free driving | the phone opens |
##
## The full map's coach marks (map_quests, map_pin, map_hold; `decide_map`, `map_tick`) are the same
## rules inside the map: one at a time, once, each gone when the player does the thing (opens
## QUESTS, taps a questline's dot, holds a spot); full_map.gd draws them (the game is paused under
## the map, so hud.gd's spotlight is not used). 2026-11-17: the list and its "?" button went with
## F's minimal map, so the first mark points at the QUESTS button now.
##
## The words are game/data/tips.json `hints`; what was shown is the save's [intro] section, under
## "hint_<id>" (wallet.gd). main.gd hands `tick` the facts five times a second (`_hints_frame`);
## the spotlight is hud.gd's (`spotlight`). `decide` is pure: game/tools/check_hints.gd drives it.

const Lang := preload("res://scripts/lang.gd")
const Messages := preload("res://scripts/messages.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Settings := preload("res://scripts/settings.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const FILE := "res://data/tips.json"
const IDS := ["stop", "reverse", "minimap", "heli", "tesla", "fly", "climb", "land", "phone", "street_record"]
## Things done that a hint or a loading tip asks about, kept beside the hints: the full map opened
## once, a flight once (`tick` notes them from `map_open` and `flying`).
const DID := ["map", "flown", "phoned"]
## The full map's coach marks, in the order they show (save keys "hint_map_quests" and so on).
const MAP_IDS := ["map_quests", "map_pin", "map_hold"]
## Driving this long (s) in free driving also brings the minimap hint, pay or not (a player who
## has not been paid yet has still not found the map).
const MINIMAP_DRIVE_S := 60.0
## A map coach mark gives way to the next after this long (s) if the thing was not done.
const COACH_LIFE := 9.0
## Where each hint's ring goes (hud.gd `spotlight`).
const TARGETS := {"stop": "car", "reverse": "brake", "minimap": "minimap", "heli": "heli", "tesla": "heli", "fly": "car", "climb": "climb", "land": "climb", "phone": "phone", "street_record": "car"}
## How many times each shows at most.
const TIMES := {"stop": 2, "minimap": 2}
## Faster than this (m/s, ~16 km/h) in a job's ring: "stop in the ring".
const STOP_FAST := 4.5
## Trying to drive in one spot this long (s): "hold BRAKE to reverse" (the tow offer comes at 8).
const STALL_HINT := 3.0
## A roof rescue's person this near (m, flat) while flying: "hover low over them" with the ▲ ▼ pad lit
## (build 20 plan, Astra B-10: it said "land" and lit CAR, which a roof refuses; missions.gd takes a
## hover within 4 m).
const LAND_NEAR := 120.0
## At least this long (s) between two hints that are not urgent (the minimap's).
const GAP := 20.0
## Build 21 first-minutes stats (play_stats `hint`): a hint went up (`how` "shown") or came down
## ("done", "timeout", "cut": `_end_how`).
signal changed(id: String, how: String)
## How long a hint stays up at most (s).
const LIFE := 7.0
const KEY := "hint_"

## Shown so far: id -> times (the save's [intro] "hint_<id>").
var seen := {}
## DID's things done so far (the save's [intro] "hint_map", "hint_flown").
var did := {}
## True when `seen` or `did` changed since the last `save_to` (main.gd saves the wallet then).
var dirty := false
## The hint up now ("" none) and how long it has been up.
var current := ""
var up_for := 0.0
## False from the request until the coach is really on screen: a request the messages director
## drops (a moving gap) is not a viewing and must not use up the hint's TIMES (hunt 14 Dec C15/D05).
var _counted := true
## Every hint shown this run, in order (the log, check_hints).
var shown_log: Array[String] = []
## Off for this run (the bench, the probe, the demo, --no-hints), and a hint to put up at once
## (--hint=ID, for a shot of the spotlight): `use_flags`.
var off := false
var force := ""
## Seconds a requested coach may stay unshown before it is taken back.
const UNSHOWN_S := 4.0
var _since := GAP
var _phone_free := 0.0
## Seconds of free driving so far this run (`tick` adds the dt of a tick with the fact "driving").
var _drive := 0.0
## The map coach mark up now ("" none), how long it has been up, and the ones a replay (the map's
## "?") has shown so far.
var coach := ""
## SKIP TIPS (onboarding phase 2, 13 Dec; save [intro] "tips_off", first10.gd): no hint or map coach mark.
var skipped := false
var coach_for := 0.0
var _replayed := {}
## Counters a replay cleared, written as 0 at the next `save_to` (id -> 0).
var _cleared := {}
var _was_fast := false
static var _words := _load_words()


## Astra bug hunt 2026-12-07 C26: the spotlight and the map coach share one parse of the hints.
static func _load_words() -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	return (d as Dictionary).get("hints", {}) if d is Dictionary else {}


## --hint=steer_left / steer_right holds the first delivery's STEER cue up, on the probe too: its cost
## is measured standing still, on against off (first10.gd `hold_steer_cue`; the side, as in `lesson_coach`).
const STEER_CUES := {"steer_left": -1, "steer_right": 1}


## The run's flags (dev_flags.gd): off on the bench, the probe and the demo and with --no-hints;
## --hint=ID; --map-coach (the map's coach marks as if never seen).
func use_flags(flags: Object) -> void:
	force = str(flags.hint_flag)
	off = bool(flags.bench) or bool(flags.probe) or bool(flags.demo) or bool(flags.no_hints) or STEER_CUES.has(force)
	if bool(flags.map_coach):
		for id: String in MAP_IDS:
			seen.erase(id)


## The words of hint `id` in the game's language.
func words(id: String) -> String:
	return words_of(id)


## Reads what was shown from the save's [intro] section.
func load_from(intro: Dictionary) -> void:
	seen.clear()
	did.clear()
	skipped = int(intro.get("tips_off", 0)) == 1  # 0 once turned back on in Pause
	for id: String in IDS + MAP_IDS:
		if intro.has(KEY + id):
			seen[id] = int(intro[KEY + id])
	for id: String in DID:
		if int(intro.get(KEY + id, 0)) == 1:  # 0: cleared by a replay
			did[id] = 1


## Writes it back (wallet.gd saves the section).
func save_to(intro: Dictionary) -> void:
	var out := _cleared.duplicate()  # a replay's counters go back to 0 in the save too
	for id: String in seen:
		out[id] = int(seen[id])
	for id: String in did:
		out[id] = 1
	for id: String in out:
		intro[KEY + id] = int(out[id])
	_cleared.clear()
	dirty = false


## Hint `id`'s words in the game's language without an instance (the map's coach marks).
static func words_of(id: String) -> String:
	var w: Dictionary = _words.get(id, {})
	return Lang.pick(str(w.get("pl", "")), str(w.get("en", "")))


func _left(id: String) -> bool:
	return int(seen.get(id, 0)) < int(TIMES.get(id, 1))


## The hint to show now ("" none), from the facts (`tick` lists them). Pure but for the ring's
## edge (a hint for each time the car comes into a ring too fast, not for each tick in it).
func decide(f: Dictionary) -> String:
	var ctx := int(f.get("context", Messages.FREE))
	var fast := bool(f.get("in_ring", false)) and float(f.get("speed", 0.0)) > STOP_FAST and not bool(f.get("flying", false))
	var edge := fast and not _was_fast
	_was_fast = fast
	if ctx == Messages.CHASE or ctx == Messages.FOCUS or bool(f.get("card", false)) or current != "":
		return ""
	if edge and _left("stop"):
		return "stop"
	var flying := bool(f.get("flying", false))
	if not flying and float(f.get("stalled", 0.0)) >= STALL_HINT and _left("reverse"):
		return "reverse"
	if not flying and bool(f.get("roof_call", false)) and bool(f.get("heli_shown", false)) and _left("heli"):
		return "heli"
	if not flying and bool(f.get("heli_shown", false)) and _wants_tesla(f, ctx) and _left("tesla"):
		return "tesla"
	# Hands off, the helicopter hangs still and nothing said how to go anywhere (review 2026-12-22). Who has
	# had the height hint has flown before.
	if flying and not bool(f.get("flew", false)) and _left("fly") and _left("climb"):
		return "fly"
	if flying and not bool(f.get("climbed", false)) and _left("climb"):
		return "climb"
	if flying and bool(f.get("land_near", false)) and _left("land"):
		return "land"
	# A missed call or a refusal can point at the unopened phone after enough free time.
	if ctx == Messages.FREE and _since >= GAP and _phone_free >= GAP and bool(f.get("phone_shown", false)) \
			and not did.has("phoned") and _left("phone"):
		return "phone"
	var asked := bool(f.get("earned", false)) or float(f.get("drive_s", 0.0)) >= MINIMAP_DRIVE_S
	if ctx == Messages.FREE and _since >= GAP and asked and not bool(f.get("invited", false)) and not did.has("map") and _left("minimap"):
		return "minimap"
	if ctx == Messages.FREE and _since >= GAP and f.get("street_record", false) and _left("street_record"):
		return "street_record"
	return ""


## Story chapter 2 (TESŁO) is the first one the helicopter must fly, and the HELI chip was hidden through
## chapter 1 (fix-plan critique items 14 and 41): its chip is pointed at while Bartek's run waits
## for the helicopter on the ground (`tow_call`), or, in free driving, while his chapter is the
## story's next (`tesla_next`) and the player has never flown.
func _wants_tesla(f: Dictionary, ctx: int) -> bool:
	return bool(f.get("tow_call", false)) \
			or (ctx == Messages.FREE and bool(f.get("tesla_next", false)) and not did.has("flown"))


## How the hint up now ended, for the `hint` stat: "timeout" (up LIFE s), "cut" (a chase or a
## focus took over) or "done" (the player did the thing, or its reason went).
func _end_how(f: Dictionary) -> String:
	if up_for >= LIFE:
		return "timeout"
	var ctx := int(f.get("context", Messages.FREE))
	return "cut" if ctx == Messages.CHASE or ctx == Messages.FOCUS else "done"


## The hint up now is done with (the player did the thing, or a chase began).
func done_now(f: Dictionary) -> bool:
	var ctx := int(f.get("context", Messages.FREE))
	if ctx == Messages.CHASE or ctx == Messages.FOCUS or up_for >= LIFE:
		return true
	var flying := bool(f.get("flying", false))
	match current:
		"street_record":
			return not bool(f.get("street_record_running", false))
		"stop":
			return float(f.get("speed", 0.0)) < 1.0 or not bool(f.get("in_ring", false))
		"reverse":
			return float(f.get("stalled", 0.0)) < 0.5 or flying
		"minimap":
			return did.has("map")
		"phone":
			return did.has("phoned")
		"heli":
			return flying or not bool(f.get("roof_call", false))
		"tesla":
			return flying or not _wants_tesla(f, int(f.get("context", Messages.FREE)))
		"fly":
			return bool(f.get("flew", false)) or not flying
		"climb":
			return bool(f.get("climbed", false)) or not flying
		"land":
			return not bool(f.get("land_near", false)) or not flying
	return true


## Five times a second (main.gd): takes a hint down when it is done, puts up the next one.
## `f`: context (messages.gd), card (a card is up), flying, speed (m/s), in_ring (in a job's ring),
## stalled (car.gd), roof_call (a rescue only the helicopter reaches), heli_shown (the HELI chip),
## tow_call and tesla_next (Bartek's TESŁO: ev_tow.gd `needs_heli`, `story_next`),
## flew (moving along now), climbed (this flight), land_near, earned (any pay so far), map_open (the full map is open),
## invited (Kebabulo's job is still being offered: the minimap hint waits), declined (Kebabulo's saved explicit NO), driving (the car is moving in free driving:
## `tick` sums it into drive_s, which a check may give).
## Returns the id it put up ("" none); `hud` may be null (a check).
func tick(dt: float, f: Dictionary, hud: Object, street_records: Node = null) -> String:
	_since += dt
	if street_records != null:
		f["street_record"] = street_records.hint_ready()
		f["street_record_running"] = street_records.hint_active()
	if hud != null and "tips_off" in hud:
		skipped = bool(hud.tips_off)  # SKIP TIPS or Pause → JAK GRAĆ? (both ways)
		if bool(hud.tips_replay):
			hud.tips_replay = false
			for id: String in seen:
				_cleared[id] = 0
			_cleared["map"] = 0
			seen.clear()  # POWTÓRZ WSKAZÓWKI: every hint once more, at its own moment
			did.erase("map")
			dirty = true
	if hud != null and hud.get("guided") == true:  # the borrowed flight flies and lands by itself
		f["flying"] = false
		f["stalled"] = 0.0
	if skipped:
		f["context"] = Messages.FOCUS  # SKIP TIPS (13 Dec): what is up goes, nothing new comes
	if hud != null and hud.has_method("lesson_step") and hud.coach_up() == "drive_lesson":
		return ""  # The first-drive coach owns the spotlight until it yields or finishes.
	if bool(f.get("driving", false)) and int(f.get("context", Messages.FREE)) == Messages.FREE and not bool(f.get("flying", false)):
		_drive += dt
	if not f.has("drive_s"):
		f["drive_s"] = _drive
	if hud != null and hud.has_method("phone_open") and not f.has("phone_shown"):
		# The HUD supplies the phone's visibility, use and incoming-call history.
		f["phone_shown"] = hud.spotlight_target_rect("phone").has_area()
		f["phone_open"] = hud.phone_open() or (hud.has_method("phone_was_opened") and bool(hud.phone_was_opened()))
		f["declined"] = bool(f.get("declined", false)) or int(hud.messages.declines) > 0
	if _phone_free < GAP and bool(f.get("declined", false)) and bool(f.get("phone_shown", false)) \
			and int(f.get("context", Messages.FREE)) == Messages.FREE and not bool(f.get("card", false)) \
			and not bool(f.get("flying", false)) and current == "":
		_phone_free += dt
	for pair: Array in [["map", "map_open"], ["flown", "flying"], ["phoned", "phone_open"]]:
		if bool(f.get(pair[1], false)) and not did.has(pair[0]):
			did[pair[0]] = 1
			dirty = true
	if current != "":
		up_for += dt
		if not _counted and hud != null:
			# Its own words, not any cue: another one up (first10.gd's flight tip) once counted the
			# first flight's hint as read, and it never showed (PR 2134 play-test).
			if hud.spotlight_words() == words(current):
				_counted = true
				seen[current] = int(seen.get(current, 0)) + 1
				dirty = true
			elif up_for > UNSHOWN_S:  # dropped before it was ever shown: take it back, ask again later
				changed.emit(current, "dropped")
				current = ""
				if not (hud.has_method("coach_up") and str(hud.coach_up()) != ""):
					hud.spotlight_off()  # another's cue shares the slot: not ours to take down
				_since = 0.0
		if current != "" and done_now(f):
			changed.emit(current, _end_how(f))
			current = ""
			if hud != null:
				hud.spotlight_off()
	if hud != null and hud.has_method("coach_up") and str(hud.coach_up()) != "":
		return ""  # a first-minute cue on a real control (first10.gd) keeps its spotlight
	var id := decide(f)
	if id == "":
		return ""
	current = id
	changed.emit(id, "shown")
	up_for = 0.0
	_since = 0.0
	shown_log.append(id)
	_counted = hud == null  # a check without a HUD counts at once
	if _counted:
		seen[id] = int(seen.get(id, 0)) + 1
		dirty = true
	if hud != null:
		hud.spotlight(TARGETS[id], words(id), LIFE)
	print("hints: %s (%d)" % [id, int(seen.get(id, 0))])
	return id


## The map coach mark to show now ("" none), from the facts the map gives: has_book (the QUESTS
## screen has something), has_story (a questline's dot is on the map), screen (the QUESTS screen is
## up: no coach mark then), replay (every mark again, once each, whether seen or not).
## Pure but for `_replayed`. One at a time, in MAP_IDS' order.
func decide_map(f: Dictionary) -> String:
	if skipped:
		return ""  # SKIP TIPS (13 Dec) retires the map's coach marks too
	if coach != "" or bool(f.get("screen", false)):
		return ""
	var replay := bool(f.get("replay", false))
	for id: String in MAP_IDS:
		var avail := not _replayed.has(id) if replay else int(seen.get(id, 0)) < 1
		if not avail:
			continue
		if id == "map_quests" and not bool(f.get("has_book", false)):
			continue
		if id == "map_pin" and not bool(f.get("has_story", false)):
			continue
		return id
	return ""


## The map coach mark up now is done: the player did its thing (did_quests, did_pin, did_hold in
## the facts), it has been up COACH_LIFE s, or the QUESTS screen came up.
func map_done(f: Dictionary) -> bool:
	if coach_for >= COACH_LIFE or bool(f.get("screen", false)):
		return true
	match coach:
		"map_quests":
			return bool(f.get("did_quests", false))
		"map_hold":
			return bool(f.get("did_hold", false))
		"map_pin":
			return bool(f.get("did_pin", false))
	return true


## Every frame the map is open (full_map.gd): takes a coach mark down when done, puts the next
## up, counts it shown (a replay does not touch the save). Returns the id up now ("" none).
func map_tick(dt: float, f: Dictionary) -> String:
	if coach != "":
		coach_for += dt
		if map_done(f):
			coach = ""
	var id := decide_map(f)
	if id != "":
		coach = id
		coach_for = 0.0
		if bool(f.get("replay", false)):
			_replayed[id] = 1
		else:
			seen[id] = int(seen.get(id, 0)) + 1
			dirty = true
		shown_log.append(id)
		print("hints: %s (%d)" % [id, int(seen.get(id, 0))])
	return coach


## The map closed or a replay ended: no coach mark up, the replay's memory cleared.
func map_reset() -> void:
	coach = ""
	coach_for = 0.0
	_replayed.clear()


## The tags of the loading tips this save has done (tips.json `tag`; the title puts those tips
## last). From the save: the jobs done, the ladder, the [intro] hints.
static func done_tags(wallet: Object) -> PackedStringArray:
	var out := PackedStringArray()
	if wallet == null:
		return out
	var intro: Dictionary = wallet.get("intro") if wallet.get("intro") is Dictionary else {}
	if wallet.has_method("jobs_done") and int(wallet.jobs_done()) > 0:
		out.append("delivered")
	var ladder: Variant = wallet.get("ladder")
	if ladder is Dictionary and not (ladder as Dictionary).is_empty():
		out.append("raced")
	if int(intro.get(KEY + "map", 0)) == 1:
		out.append("map")
	if int(intro.get(KEY + "flown", 0)) == 1:
		out.append("flown")
	# The loading pictures (title.gd) each tell of one mission or activity: its questline id once
	# played to the end, and the few that keep their record elsewhere. Read only.
	# `load`, not preload: this script is compiled with the start, where every preload costs memory.
	var book: GDScript = load("res://scripts/quest_book.gd")
	for k: String in intro:
		if k.begins_with(book.DONE_KEY):
			out.append(book.line_id(k.trim_prefix(book.DONE_KEY)))
	var keep: Dictionary = wallet.get("keep") if wallet.get("keep") is Dictionary else {}
	for pair: Array in [["boar_rush", "boar_rush"], ["rally", "rally"], ["bus_tours", "bus_tour"], ["bokiem_final", "bokiem"]]:
		if keep.has(pair[0]):
			out.append(pair[1])
	for k: Variant in keep:
		if str(k).begins_with("chair_first_"):
			out.append("chairs")
	var jobs: Dictionary = wallet.get("jobs") if wallet.get("jobs") is Dictionary else {}
	for pair: Array in [["kebab", "kebab"], ["ev_tow", "tesla"], ["meet_drag", "meet"], ["boat_race", "boat"]]:
		if int(jobs.get(pair[0], 0)) > 0 and not out.has(pair[1]):
			out.append(pair[1])
	var best: Variant = wallet.get("best")
	if best is Dictionary and float(best.get("boat_szprotka", -1.0)) > 0.0 and not out.has("boat"):
		out.append("boat")
	var eggs: Variant = wallet.get("eggs")
	if eggs is Dictionary and eggs.has("e39"):
		out.append("old_tram")
	if int(intro.get("tajny", 0)) >= 3:
		out.append("tajny")
	var paints: Variant = wallet.get("paints")
	if paints is Dictionary and not paints.is_empty():
		out.append("garage")
	return out


## Only a tap on the camera or the close button acknowledges the introduction.
## Count drives separately so interruptions can retry without nagging forever.
const VIEW_KEY := "view_button_v1"
const VIEW_DRIVES := "view_button_drives_v1"
const MAX_VIEW_DRIVES := 3
## Seconds on the screen in one drive, however often a card hides it: the other driving hints wait behind it.
const VIEW_LIFE := 15.0
## Give the road and its offers another turn when the player leaves the question unanswered.
const CAMERA_QUESTION_LIFE := 15.0
## A player who keeps driving off is left alone until the next launch.
const CAMERA_QUESTION_SHOWS := 3
var _returning := false
var _offer_view := false
var _counted_drive := false
var _view_left := VIEW_LIFE
var _ask_camera := false
var _camera_question_t := 0.0
var _camera_shows := 0
var _camera_question_game: Node


func start_view_hint(wallet: Node, normal: bool) -> void:
	_returning = wallet.has_progress() or wallet.session.has(wallet.SEEN_AT)
	_counted_drive = false
	_view_left = VIEW_LIFE
	_ask_camera = normal
	_offer_view = force == "view" or (normal and not wallet.keep.has(VIEW_KEY)
			and int(wallet.keep.get(VIEW_DRIVES, 0)) < MAX_VIEW_DRIVES)


func acknowledge_view(wallet: Node) -> void:
	_offer_view = false
	_since = 0.0
	if force == "view":
		force = ""
	if wallet != null and not wallet.keep.has(VIEW_KEY):
		wallet.keep_set(VIEW_KEY, true)


func show_view(wallet: Node, hud: CanvasLayer, safe: bool, dt := 0.0) -> bool:
	if not _offer_view or (not _returning and hud.tips_off and force != "view"):
		return false
	if hud.showing_view_hint():
		# Count once after the HUD had a frame to display it, even if
		# another card later hides it and it returns on this drive.
		if not _counted_drive and force != "view":
			_counted_drive = true
			wallet.keep_set(VIEW_DRIVES, int(wallet.keep.get(VIEW_DRIVES, 0)) + 1)
		_view_left -= dt
		if _view_left <= 0.0:  # unanswered: the next drive asks again
			_offer_view = false
			_since = 0.0
			hud.end_view_hint()
		return true
	if not safe or not hud.view_hint_ready():
		return false
	hud.view_hint(words("view"))
	if force == "view" and hud.showing_view_hint():
		print("hints: view")
	return true


## The migration uses the HUD's regular card slot and yields as soon as the drive stops being calm.
## The button introduction waits until the player has answered or picked a view.
func _camera_question(m: Node, dt: float, view_safe: bool) -> bool:
	if not _ask_camera or not m.settings.camera_offer_pending:
		return false
	var hud: CanvasLayer = m.hud
	var up: bool = hud.card_is(self)
	if not up and _camera_shows >= CAMERA_QUESTION_SHOWS:
		_camera_question_game = null
		return false
	if not up and _camera_question_game != null:
		_camera_question_game = null
		_camera_question_t = Messages.OFFER_SPACING + GAP
		return true
	_camera_question_t = maxf(0.0, _camera_question_t - dt)
	if not up and _camera_question_t > 0.0:
		return true
	var velocity: Vector3 = m.car.vel
	var safe: bool = view_safe and Vector2(velocity.x, velocity.z).length_squared() < STOP_FAST * STOP_FAST \
			and not m.flying and not m._opening_on and hud.visible and hud.view_available() and not m._quest_running() \
			and hud.context_now() == Messages.FREE and not hud.messages.call_open() \
			and not (m.first10 != null and m.first10.guide_on()) and not m.activities.call_on_pill() \
			and m._free_block(false, false, up, self if up else null) == ""
	if up:
		if not safe or m.activities.busy() or _camera_question_t <= 0.0:
			dismiss_camera_question(hud)
			_camera_question_t = Messages.OFFER_SPACING + GAP
	elif safe and hud.view_hint_ready():
		var title := Dialogue.words("camera_offer", "title")
		var body := Dialogue.words("camera_offer", "body")
		var switch := Dialogue.words("camera_offer", "switch")
		var keep := Dialogue.words("camera_offer", "keep")
		hud.show_card(title[0], body[0], PackedStringArray(["|".join(switch), "|".join(keep)]),
				UiKit.GOLD, false, title[1], body[1])
		hud.own_card(self)
		_camera_shows += 1
		_camera_question_game = m
		_camera_question_t = CAMERA_QUESTION_LIFE
	return true


## A camera choice may come from the HUD button or Settings while the question is up.
func dismiss_camera_question(hud: CanvasLayer) -> void:
	if hud.card_is(self):
		hud.hide_card()
	_camera_question_game = null


func card_pressed(index: int) -> void:
	var m := _camera_question_game
	if not is_instance_valid(m) or not m.hud.card_is(self) or index not in [0, 1]:
		return
	dismiss_camera_question(m.hud)
	if index == 0:
		m._set_view(Settings.DEFAULT_CAMERA_VIEW, true, true, "camera_offer")
	else:
		m.settings.camera_offer_pending = false
		m.settings.save()
		if m.settings.persistent and not m.settings.last_save_ok:
			m._save_failed_note(ERR_FILE_CANT_WRITE)


## Main waits for the title and guided play. A view announcement waits for
## the actual button as well, and yields to a card or a busy road.
func drive(m: Node, dt: float, heli_allowed: bool) -> void:
	var hud: CanvasLayer = m.hud
	var wallet: Node = m.wallet
	var car: Node3D = m.car
	var view_safe: bool = m._camera_source == "player" and not m.fcam.switching and absf(car.forward_speed) < STOP_FAST
	var asking := _camera_question(m, dt, view_safe)
	if not asking and show_view(wallet, hud, view_safe, dt):
		return
	if force == "view" or hud.showing_view_hint():
		return
	if force != "":
		hud.spotlight(TARGETS.get(force, "car"), words(force), 600.0)
		force = ""
		return
	var at: Vector3 = car.assist_at
	var person: Vector3 = m.missions.target_position() if m.missions.needs_heli() else Vector3.INF
	var f := {"context": hud.messages.context, "card": hud.card_showing(), "flying": m.flying,
			"speed": absf(car.forward_speed), "driving": absf(car.forward_speed) > 1.0, "stalled": car.stalled, "map_open": hud.full_map_open(),
			"in_ring": at != Vector3.INF and Vector2(at.x - car.global_position.x, at.z - car.global_position.z).length() < car.assist_reach,
			"roof_call": m.missions.call_needs_heli(), "heli_shown": heli_allowed and hud.spotlight_target_rect("heli").has_area(),
			"tow_call": m.activities.needs_heli(), "tesla_next": m.activities.opening_settled() and m.ev_tow != null and m.ev_tow.story_next(wallet.intro, wallet.jobs),
			"declined": m.tajny != null and m.tajny.declines > 0, "invited": m.first10 != null and m.first10.invites(), "flew": m.flying and m.heli.speed() > 3.0, "climbed": m.flying and absf(m.heli.climb) > 0.1, "earned": wallet.jobs_done() > 0 or wallet.zl > 0,
			"land_near": person != Vector3.INF and Vector2(person.x - m.heli.global_position.x, person.z - m.heli.global_position.z).length() < LAND_NEAR}
	tick(dt, f, hud, m.street_records)
	if dirty:
		save_to(wallet.intro)
		wallet.save()
