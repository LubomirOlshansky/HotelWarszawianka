extends "res://scripts/activity.gd"
## Sekretny rave (F's ask 2026-11-06, docs/design/secret-rave.md): Warsaw's secret techno raves.
##
## **The rig.** On rave nights (Thursday to Saturday, 22:00-06:00, the game clock) one of three
## night spots has a rave: under the Poniatowski viaduct by the boulevard, in an old depot past
## the tracks in Praga, in a hall by the railway towards Ochota (SPOTS; one per weekend, the next
## after each rave the player gets into). It is a DJ booth with speaker stacks and a truss, a
## crowd of dancers bobbing on the beat, and the lights: six moving beams into the sky, a laser
## fan over the crowd and a strobe cone (one MultiMesh in the city's additive glow material, so
## only the lit look shows it). By day, Friday to Sunday 12:00-20:00, the day spot on the Praga
## beach has a day rave: the booth and a crowd in colour, no lights. A techno thump (city
## sounds' `thump`) plays by the active spot; the crowd talks (`rave_crowd`, tags night/day).
##
## **The quest.** On a rave night with nothing else on, the pirate host LEKTI breaks into MORDOR
## FM (`rave_lekti`: the invite and the night's password, PASSWORDS); on another station the
## regular host only passes on the rumour (`rave_rumour`). A minute later Mati calls (MATI
## DZWONI, ODBIERZ / ODRZUĆ, then JADĘ! / NIE DZIŚ): pick him up at his block (the dashed
## pickup ring, 250-550 m from Smoła on Smolna, F 2026-12-21); he tunes the radio to MORDOR FM and leads you to a meeting point
## (the arrow says "???": he knows only that much), where a hooded man gives the spot
## (`rave_meet`); drive there and stop at the door: the bouncer asks three questions (QUESTIONS;
## at a secret rave one is the password LEKTI said), three right answers get you both in, the
## first wrong one gets "Nie tym razem. Wróć później." Mati's lines: `rave_ziomek` (tags board,
## board_smola, ride, meet, go, go_smola, door_ok, door_out, abort). ✕ gives up (Mati takes the night bus). The rescue calls (missions.gd)
## wait while it runs (`rescue_calls` HOLD).
##
## **Smoła's door in pixels** (F 2026-12-24: "a pixel bouncer at the entrance, a cool one", "and the game starts by
## itself after a scene, and you can leave it"). Smoła only (`_in_pixels`; the autopilot and the checks without a screen
## keep the cards): the film `smola_door`, then the bouncer's face asks (pixel_talk.gd). All three right: in, gold. One
## mistake he pretends not to hear (silver). The second gets "Nie dzisiaj." and Mati's advice, once round the Palm on Rondo de
## Gaulle'a and back (stages LAP, BACK): the bouncer asks whether it is your first time here (`smola_again`), and then three
## questions again. So the door can be failed, but the night doesn't end there. In: paid, `smola_in`, and the club's game begins with no card between;
## when the player leaves it (`club_left`, main.gd) comes `smola_out` and the result card with the next chapter's line.
##
## **Two questlines** (story_quests.gd, F 2026-11-09): "Sekretny rave" starts in person at Mati's
## block (HOME_LL), "Smoła" on Jerozolimskie by Rondo Dmowskiego (SMOLA_START_LL); each has its own badge and WĄTKI row
## (ring("rave") / ring("smola"), meet_in_person(kind), busy_kind(kind)).
##
## **On the activity kit** (activity.gd, tech-debt TD-1): the kit holds the ringing phone, the offer
## card, the card's buttons and their life, the arrow's target (one `_beacon`, restyled per stage),
## the ✕, "am I busy" and the end. This script keeps the rig, LEKTI's tease and Mati's own call
## clock (`waiting`: LEKTI spoke, Mati rings in `call_in` s; the kit's phase is IDLE meanwhile),
## the run's stages (Stage: PICKUP, MEET, DRIVE, DOOR, RESULT), the door's questions, the pay and
## the club's hand-over. The first activity whose cards can run out unanswered (`_card_expired`:
## the door's question, the result card) and whose arrow says "???" (`target_label`). The hooded
## man at the meeting point is a figure of his own (`_hood`, a Beacon without its circle).
##
## Cost: idle, a 0.25 s timer; while a spot is active and near, four draw calls (the lights'
## MultiMesh, the dancers' MultiMesh, the booth, the DJ's strip is in the booth), the lights
## moved every frame (14 instances), the dancers at 15 Hz within DANCE_R.
##
## Flags (main.gd): --rave-call (LEKTI speaks and Mati rings at once), --rave=on (the night
## spot's rave on at any hour), --rave=day (the day rave on at any hour), --rave-spot=ID (which
## night spot), --rave=0 (none of it), --rave-log.

const Lang := preload("res://scripts/lang.gd")
const Models := preload("res://scripts/models.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Notebook := preload("res://scripts/notebook.gd")
const Messages := preload("res://scripts/messages.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")

const FRIEND := "Mati"
const COLOUR := Color("#b44cff")        ## the quest's colour: rave violet
const SMOLA_COLOUR := Color("#ff4c6a")  ## the Smoła night's badge: the gate's red (its own questline)
const PICK_COLOUR := Color("#ffc23a")   ## Mati waiting (the rides' amber)
const BUBBLE := Color("#c58cff")

## The rave spots: [lat, lon] of the floor's middle; `where` finishes "Dziś gramy ..." / "Tonight
## we play ...". The last one is the day rave's.
const SPOTS := [
	{"id": "wiadukt", "name": "Pod wiaduktem", "ll": [52.2343, 21.0388], "night": true,
			"where": ["pod wiaduktem Poniatowskiego", "under the Poniatowski viaduct"]},
	{"id": "zajezdnia", "name": "Zajezdnia za torami", "ll": [52.2522, 21.0420], "night": true,
			"where": ["w starej zajezdni za torami na Pradze", "in the old depot past the tracks in Praga"]},
	{"id": "hala", "name": "Hala przy torach", "ll": [52.2265, 20.9935], "night": true,
			"where": ["w hali przy torach na Ochocie", "in the hall by the tracks towards Ochota"]},
	{"id": "plaza", "name": "Rave pod mostem", "ll": [52.23642, 21.04301], "night": false,
			"where": ["na plaży pod Mostem Poniatowskiego, po praskiej stronie", "on the Praga beach under the Poniatowski bridge"]},
]
## Mati's block (story_quests.gd's start spot, F 2026-11-07): Osiedle Za Żelazną Bramą, the
## big slab blocks by Hala Mirowska; drive there in the evening and he comes out to talk.
const HOME_LL := [52.2366, 20.9983]
## Where Mati waits for a Smoła night (F 2026-11-09: two questlines, two starts on the map). It
## was meant pod Rotundą, but 52.2317 put it 150 m north of the Rotunda, on the spawn, its red
## column in the game's first view (F 2026-11-11: no quest start in the starting scene). Now on
## the kerb of Aleje Jerozolimskie by Emilii Plater, west of Rondo Dmowskiego, about 380 m from
## the spawn: past story_quests.gd's 320 m start beacon.
const SMOLA_START_LL := [52.2289, 21.0067]
## Smoła, the club on Smolna (places.json `smola`): Mati's other night out, the Berlin-style door.
const SMOLA := {"id": "smola", "name": "Smoła", "ll": [52.23261, 21.0218]}
## Where Mati's pickup ring is drawn round (`pickup_kerb`): Smoła on Smolna, the centre of his nights.
const PICK_LL := [52.23261, 21.0218]
## The door's questions (three a night, shuffled; "pw" is the password LEKTI gave, asked only at a
## secret rave): [question], the right answer, two wrong ones; each [Polish, English].
const QUESTIONS := [
	{"id": "who", "q": ["Kto dziś gra?", "Who's playing tonight?"], "right": ["Nie wiem. Przyszedłem tańczyć.", "No idea. I came to dance."],
			"wrong": [["Ten, co ma milion obserwujących", "The one with a million followers"], ["Chwila, sprawdzę w telefonie", "Hang on, I'll check my phone"]]},
	{"id": "how_many", "q": ["Ilu was jest?", "How many of you?"], "right": ["Dwóch.", "Two."],
			"wrong": [["Sześciu, reszta parkuje", "Six, the rest are parking"], ["Dwóch plus wieczór kawalerski", "Two plus a stag do"]]},
	{"id": "before", "q": ["Byłeś tu kiedyś?", "Been here before?"], "right": ["Raz. Nie pamiętam wyjścia.", "Once. Don't remember leaving."],
			"wrong": [["Nie, ale widziałem rolkę", "No, but I saw a reel"], ["W Berlinie. To prawie to samo", "In Berlin. Same thing, really"]]},
	{"id": "phone", "q": ["Co robisz w środku z telefonem?", "What do you do with your phone inside?"], "right": ["Nic. Aparat pod naklejką.", "Nothing. Camera under a sticker."],
			"wrong": [["Relację na żywo!", "A live story!"], ["Zdjęcia DJ-a, dla mamy", "Photos of the DJ, for my mum"]]},
	{"id": "drink", "q": ["Co pijesz?", "What are you drinking?"], "right": ["Wodę.", "Water."],
			"wrong": [["Sześć szotów na start", "Six shots to start"], ["A co mi postawisz?", "What are you buying?"]]},
	{"id": "till", "q": ["Do której zostajesz?", "How long are you staying?"], "right": ["Do końca. Albo do poniedziałku.", "Till the end. Or till Monday."],
			"wrong": [["Do dwunastej, jutro wcześnie wstaję", "Till midnight, early start tomorrow"], ["Aż mi się znudzi", "Until I get bored"]]},
	{"id": "smile", "q": ["Czemu się uśmiechasz?", "Why are you smiling?"], "right": ["Bo słyszę bas.", "Because I can hear the bass."],
			"wrong": [["Kolega mówił, że tak trzeba", "My mate said I should"], ["Ćwiczyłem przed lustrem", "I practised in the mirror"]]},
	{"id": "kind", "q": ["Jakie techno lubisz?", "What kind of techno do you like?"], "right": ["Takie, którego nie umiem nazwać.", "The kind I can't put a name to."],
			"wrong": [["Wszystko, co leci w radiu", "Whatever's on the radio"], ["Techno to jest ten house, tak?", "Techno's the same as house, right?"]]},
]
## Right answers that let you in: all three. The first wrong one ends it: "Nie tym razem. Wróć
## później." (F, 2026-11-06).
const DOOR_PASS := 3
## The words of Smoła's pixel door beside the questions: dialogue.json group `smola_door`, one line a tag.
const DOOR_WORDS := "smola_door"
## A strict door turns the player away at the first wrong answer. Off for now (F, 2026-11-10: "with
## each answer you can go in"): the three questions stay as the joke, any answer gets you in.
const DOOR_STRICT := false
## Wrong answers the pixel door forgives (F, 2026-12-24: "room for a mistake, at least one", and still a door one can fail):
## one more and it is once round the Palm and three new questions, as often as it takes. The night never ends there.
const SLIPS := 1
## The night's password: one of these, in LEKTI's line and on the door's card.
const PASSWORDS := ["BETON", "SYRENA", "MGŁA", "TRAMWAJ ZERO", "PRAGA 97", "BAS", "NEON", "PERON"]

## Rave nights: the night's day (crowds.gd night_day) Thursday to Saturday, these hours.
const NIGHT_HOURS := Vector2(22.0, 6.0)
const NIGHT_DAYS := [4, 5, 6]
## LEKTI's window: from the evening to the small hours of a rave night.
static var TEASE_HOURS: Vector2 = Pacer.span("rave", "tease_hours")
## The day rave: Friday to Sunday afternoons (the fixed looks are "always Friday").
const DAY_HOURS := Vector2(12.0, 20.0)
const DAY_DAYS := [5, 6, 7]

## LEKTI: free-play seconds before his first line, then after a declined or finished night.
static var FIRST_TEASE: Vector2 = Pacer.span("rave", "first_tease")
static var NEXT_TEASE: Vector2 = Pacer.span("rave", "next_tease")
## Mati rings this long after LEKTI; the ringing card waits RING_LIFE s.
static var CALL_AFTER: Vector2 = Pacer.span("rave", "call_after")
## A tease or a call that could not ring tries again this long after (s).
static var RETRY: float = Pacer.num("rave", "retry")
const RING_LIFE := 25.0
## Where Mati waits after his call: a ground road this far from Smoła on Smolna (PICK_LL), on the
## player's side of it. F's build 21 playtest (2026-12-21): the pickup was a kerb 400-900 m from the
## player in any direction, so from the edge of the city it could land at the very edge of the map;
## "somewhere closer to Smolna". The ride stays in the centre whichever night it is.
const PICK_FROM := 250.0
const PICK_TO := 550.0
## The meeting point: this far from the rave, on the player's side of it.
const MEET_FROM := 350.0
const MEET_TO := 650.0
## Stopping: within these metres of the ring, under STOP_KMH, for HOLD s.
const PICK_R := 7.0
## The Palm on Rondo de Gaulle'a, and how near the car has to pass (no stop: the whole roundabout counts).
const PALM_LL := [52.23186, 21.02086]
const PALM_R := 45.0
## Who stopped at the door and walked away has to leave the ring this far before it asks again (m).
const AWAY_R := 20.0
const MEET_R := 9.0
const DOOR_R := 12.0
const STOP_KMH := 9.0
const HOLD := 0.8
## Mati talks every TALK_GAP s in the car.
const TALK_GAP := Vector2(9.0, 13.0)
## Pay: Mati's share of the fare and respect (half the fare when the door says no).
const PAY := 150
const RESPECT := 40
## The ticket inside (F, 2026-11-06: "to enter you have to pay cash"): cash only, at the door.
const ENTRY := 50
## The door waits this long for an answer, then turns you away (never a quest stuck at the door).
const DOOR_LIFE := 90.0
const RESULT_LIFE := 12.0
## The verdict card that offers the club's entry waits longer (Autopilot 2026-11-08: at 12 s it closed
## while the player was still reading, and the night ended outside).
const PAY_LIFE := 45.0

## The rig: drawn within RIG_FAR m of the view's focus (the beams show over the skyline), the
## dancers move within DANCE_R m, the crowd talks within TALK_R m, the toast within NOTICE_R m.
const RIG_FAR := 1400.0
const DANCE_R := 260.0
const TALK_R := 70.0
const NOTICE_R := 220.0
const CROWD_GAP := Vector2(14.0, 22.0)
const BPM := 132.0
const BEAMS := 6
const LASERS := 8
const DANCERS := 46
## LEKTI's voice clips (lekti_<n>.ogg per rave_lekti line, pw_<word>.ogg per password), their
## level on the SFX bus and the pause between the line and the password.
const VOICE_DIR := "res://audio/rave/"
const VOICE_DB := -2.0
const VOICE_GAP := 0.35
const BEAM_LEN := 70.0
const LASER_LEN := 34.0
## The floor in front of the booth: dancers within this radius of the spot's middle.
const FLOOR_R := 9.0
const TICK := 0.25

## The run's own stages (the kit's phases come first: idle, the call, the offer, the run).
enum Stage { NONE, PICKUP, MEET, DRIVE, DOOR, RESULT, LAP, BACK }

var graph: LaneGraph
var radio: Node
## The station tuned before Mati put on MORDOR FM (`_board`), -2 when he did not change it.
var _station_before := -2
var city_sounds: Node
## The view's focus (the rig is drawn near it).
var focus: Callable
## {hour, weekday} (time_of_day.gd local_clock). Not the kit's `clock` (a float hour).
var calendar: Callable
## Into the club's room (main.gd `_enter_club`: club.gd), with its title [pl, en].
var enter_club: Callable
## The quest's timers run (off in test runs but for the flags).
var auto := true
## --rave=on / --rave=day: that rave on at any hour.
var force := ""
var origin := [52.234, 21.024]

## The run's stage while the kit's phase is RUN (NONE otherwise).
var stage := Stage.NONE
## LEKTI has spoken and Mati rings in `call_in` s (the old WAIT_CALL; the kit's phase is IDLE).
var waiting := false
var tease_in := 0.0
var call_in := 0.0
## The spots found on the map: SPOTS' keys plus at: Vector3 (the floor), door: {at: Vector3 (on
## the road), e, s}, face: the booth's yaw (its back to the door's road, the floor beyond it).
var spots: Array[Dictionary] = []
## The secret rave is not parked (dev flag `secret_rave`, see `secret_parked`); read in `install`.
var secret_on := false
## The night spot this weekend (index into spots), the day spot.
var night_spot := 0
var day_spot := -1
## The spot drawn now (-1 none) and how ("night" / "day").
var active := -1
var active_mode := ""
## The quest: password, heard (LEKTI's line on air), quest spot, pickup, meet.
var password := ""
var heard := false
var quest_spot := -1
var pickup := {}
## The meeting point's kerb (the kit has a method `meet`).
var meeting := {}
## "rave" (after LEKTI, the secret spot) or "smola" (the club); the next call's kind.
var kind := ""
var next_kind := "smola"
## Mati's block on the map: a kerb ({at, side, street...}), or {}.
var home := {}
## Smoła found on the map: {at: Vector3, door: kerb}, or {}.
var smola := {}
## Where the Smoła night starts in person (SMOLA_START_LL): a kerb, or {}.
var smola_home := {}
## The door: the three questions ([q, answers: [[pl, en]] ×3, right index]), the one asked now
## and how many were right.
var quiz: Array = []
var quiz_i := 0
var quiz_right := 0
## At the pixel door: wrong answers so far, and his word on the screen that is no question ("slip", "last"; "" a question).
var quiz_wrong := 0
var _his_word := ""
var rejected := 0
var raves := 0
var last_pay := {}
## The lane by the Palm (`kerb_near`), where the lap after a wrong answer turns back; {} where the map has none.
var palm := {}
## The bouncer's face while he talks (pixel_talk.gd).
var talk: PixelTalk
## The door's film was seen this night; the player turned round at the door; the club's game is on now, or was.
var _door_seen := false
var _turned := false
var _in_club := false
var _been_in := false
var _retry_film_ticket := false

var _rng := RandomNumberGenerator.new()
## The 0.25 s step: the time gathered, and the step's length on the frame it falls due (else 0),
## the car read on that frame (as shisha.gd).
var _step_t := 0.0
var _due := 0.0
var _at := Vector3.ZERO
var _kmh := 0.0
var _clock := 0.0
var _hold_t := 0.0
var _talk_t := 0.0
var _crowd_t := 0.0
var _dance_t := 0.0
var _noticed := false
## Met in person: Mati gets in at once (`meet_in_person`).
var _met := false
var _mordor := -1

var _rig: Node3D
var _lights: MultiMeshInstance3D
var _dancers: MultiMeshInstance3D
var _booth: MeshInstance3D
## The hooded man at the meeting point: a Beacon used only for his figure (no circle).
var _hood: Node3D
var _floor: Array[Vector3] = []
var spent_usec := 0
var _voice: AudioStreamPlayer
var _voice_queue: Array[AudioStream] = []


func _init() -> void:
	tag = "rave"
	colour = COLOUR
	rescue_calls = RescueCalls.HOLD  # the rescue calls wait for the night and go on after it (the director)
	dark = Color("#16161a")
	card_life = RING_LIFE


## F 2026-12-18: the SECRET RAVE (LEKTI on MORDOR FM, Mati's block, the secret spots, its QUESTS row,
## map pin, radio and SMS teasers) is PARKED for build 21 until it is tested: the game never finds
## its spots, so every entry point (`tease`, `ring("")`, `meet_in_person("rave")`, the rigs and crowd
## sounds, main.gd's "rave" `stories.add`) sees "no spots" and stays out. Smoła (`kind == "smola"`,
## the main line's club night) is untouched. The code stays; `--secret-rave` (and the secret rave's
## own test flags, dev_flags.gd) still run it. A save keeps its "rave" keys (nothing reads them).
## check_rave.gd guards `secret_parked`.
static func secret_parked(dev_flag: bool) -> bool:
	return not dev_flag


## Wires the raves from the game (activity.gd `install`; main.gd's `_build_rave` until TD-4 b4). None
## with --no-traffic or --rave=0. `car` and `autopilot` stay unset: a test run does not answer Mati
## or the bouncer (it never did). `enter_club` is main.gd's hook, set after the join (the club's
## room is main.gd's).
func install(ctx: GameCtx) -> bool:
	if ctx.traffic == null or ctx.graph == null or ctx.flags.rave_flag == "0":
		return false
	super(ctx)
	run_hours = NIGHT_HOURS
	name = "Rave"
	dialogue = ctx.dialogue
	graph = ctx.graph as LaneGraph
	radio = ctx.radio
	city_sounds = ctx.city_sounds
	origin = ctx.data.get("origin", [52.234, 21.024])
	log_on = ctx.flags.rave_log
	auto = ctx.flags._rave_auto
	force = ctx.flags.rave_flag if ctx.flags.rave_flag in ["on", "day"] else ""
	secret_on = ctx.flags.secret_rave
	vehicle = ctx.vehicle
	focus = ctx.focus
	calendar = ctx.tod.local_clock
	return true


## After the join (main.gd's `_build_rave` until TD-4 b4): --rave-spot=ID picks this weekend's night
## spot, and the test starts a second into the drive: --rave-call (LEKTI speaks, Mati rings) and
## --rave-smola (Mati's Smoła night rings).
func joined(ctx: GameCtx) -> void:
	var spot: String = ctx.flags.rave_spot
	if spot != "":
		for i in spots.size():
			if String(spots[i]["id"]) == spot:
				night_spot = i
	var how: String = ctx.flags.rave_flag
	if how in ["call", "smola"]:
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			if how == "smola":
				ring("smola")
			else:
				tease()
				ring())


func setup(world: Node3D, seed_value := -1) -> void:
	if seed_value >= 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	tease_in = _rng.randf_range(FIRST_TEASE.x, FIRST_TEASE.y)
	if graph != null and not secret_parked(secret_on):
		spots = find_spots(graph, map, origin)
	for i in spots.size():
		if not bool(spots[i]["night"]):
			day_spot = i
	if graph != null:
		smola = find_club(graph, map, origin)
		home = kerb_near(graph, Notebook.project(origin, float(HOME_LL[0]), float(HOME_LL[1])), 120.0)
		if not smola.is_empty():
			smola_home = kerb_near(graph, Notebook.project(origin, float(SMOLA_START_LL[0]), float(SMOLA_START_LL[1])), 120.0)
			palm = kerb_near(graph, Notebook.project(origin, float(PALM_LL[0]), float(PALM_LL[1])), PALM_R)
		_log("home %s, smola %s, smola start %s, %d spots" % [not home.is_empty(), not smola.is_empty(), not smola_home.is_empty(), spots.size()])
	var nights := night_spots()
	if not nights.is_empty():
		night_spot = nights[_rng.randi() % nights.size()]
	if radio != null and radio.has_method("station_index"):
		_mordor = radio.station_index("mordor_fm")
	_build_rig(world)
	super.setup(world)
	_hood = Beacon.new()
	world.add_child(_hood)
	_hood.setup(COLOUR, Color("#26232c"))
	_hood.waving = false
	_hood.visible = false
	if city_sounds != null:
		for i in spots.size():
			var k := i
			city_sounds.add_crowd("rave_" + String(spots[i]["id"]), "thump", spots[i]["at"],
					func() -> bool: return active == k)
	var names := PackedStringArray()
	for s in spots:
		names.append("%s %d,%d" % [s["id"], roundi(s["at"].x), roundi(s["at"].z)])
	_log("%d spots (%s); this weekend %s; LEKTI in %.0f s" % [spots.size(), ", ".join(names),
			spots[night_spot]["id"] if not spots.is_empty() else "-", tease_in])


# --- the rules (static: check_rave.gd runs them) -------------------------------------------------

## The weekday whose night `hour` belongs to (01:00 Saturday is Friday's night).
static func night_day(hour: float, weekday: int) -> int:
	return (weekday + 5) % 7 + 1 if hour < 12.0 else weekday


## Within hours [from, to) that may wrap past midnight.
static func in_hours(hour: float, h: Vector2) -> bool:
	return (hour >= h.x and hour < h.y) if h.x < h.y else (hour >= h.x or hour < h.y)


## A night rave is on at this time.
static func night_on(hour: float, weekday: int) -> bool:
	return in_hours(hour, NIGHT_HOURS) and night_day(hour, weekday) in NIGHT_DAYS


## LEKTI may invite now.
static func tease_on(hour: float, weekday: int) -> bool:
	return in_hours(hour, TEASE_HOURS) and night_day(hour, weekday) in NIGHT_DAYS


## The day rave is on at this time.
static func day_on(hour: float, weekday: int) -> bool:
	return in_hours(hour, DAY_HOURS) and weekday in DAY_DAYS


## The door's three words: the password and two others, shuffled.
static func door_choices(pw: String, rng: RandomNumberGenerator) -> PackedStringArray:
	var others: Array = PASSWORDS.filter(func(p: String) -> bool: return p != pw)
	var out: Array = [pw]
	while out.size() < 3 and not others.is_empty():
		out.append(others.pop_at(rng.randi() % others.size()))
	for k in range(out.size() - 1, 0, -1):
		var j := rng.randi() % (k + 1)
		var t = out[k]
		out[k] = out[j]
		out[j] = t
	return PackedStringArray(out)


## The door's pay: [złoty, respect], in or turned away.
static func pay_for(inside: bool) -> Array:
	return [PAY, RESPECT] if inside else [PAY / 2, 0]


## The door's three questions for the night: at a secret rave the password and two others, at
## Smoła three of the rest; each [question [pl, en], answers [[pl, en] ×3] shuffled, right index].
static func door_quiz(pw: String, rng: RandomNumberGenerator) -> Array:
	var pool: Array = QUESTIONS.duplicate()
	var picked: Array = []
	if pw != "":
		var words := door_choices(pw, rng)
		var answers: Array = []
		for w in words:
			answers.append([w, w])
		picked.append([["Hasło?", "Password?"], answers, words.find(pw)])
	while picked.size() < 3 and not pool.is_empty():
		var q: Dictionary = pool.pop_at(rng.randi() % pool.size())
		var answers: Array = [q["right"], q["wrong"][0], q["wrong"][1]]
		for k in range(2, 0, -1):
			var j := rng.randi() % (k + 1)
			var t = answers[k]
			answers[k] = answers[j]
			answers[j] = t
		picked.append([q["q"], answers, answers.find(q["right"])])
	for k in range(picked.size() - 1, 0, -1):
		var j := rng.randi() % (k + 1)
		var t = picked[k]
		picked[k] = picked[j]
		picked[j] = t
	return picked


## How the door ends with `right` answers: on a strict door "in" with all three, else "out";
## otherwise always "in" (DOOR_STRICT).
static func door_result(right: int, strict := DOOR_STRICT) -> String:
	return "in" if not strict or right >= DOOR_PASS else "out"


## A wrong answer ends the door at once (only on a strict door).
static func wrong_ends(strict := DOOR_STRICT) -> bool:
	return strict


## Smoła on this map: its door the nearest ground road within 120 m, or {}.
static func find_club(g: LaneGraph, m: Node3D, org: Array) -> Dictionary:
	var ll: Array = SMOLA["ll"]
	var at := Notebook.project(org, float(ll[0]), float(ll[1]))
	var door := kerb_near(g, at, 120.0)
	if door.is_empty():
		return {}
	var y: float = m.terrain_height(at.x, at.y) if m != null and m.has_method("terrain_height") else 0.0
	return {"id": "smola", "name": SMOLA["name"], "at": Vector3(at.x, y, at.y), "door": door}


## The spots on this map: each SPOTS entry projected from [lat, lon], its door the nearest ground
## road (no tunnel, bridge or deck) within 160 m; the booth faces the door. Spots without a road
## are left out. The booth stands with its back to the road, the floor away from it.
static func find_spots(g: LaneGraph, m: Node3D, org: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s: Dictionary in SPOTS:
		var ll: Array = s["ll"]
		var at := Notebook.project(org, float(ll[0]), float(ll[1]))
		var door := kerb_near(g, at, 160.0)
		if door.is_empty():
			continue
		var y: float = m.terrain_height(at.x, at.y) if m != null and m.has_method("terrain_height") else 0.0
		var d: Vector3 = door["at"]
		var spot := s.duplicate(true)
		spot["at"] = Vector3(at.x, y, at.y)
		spot["door"] = door
		spot["face"] = atan2(at.x - d.x, at.y - d.z)  # the booth's back to the road, the floor away from it
		out.append(spot)
	return out


## The kerb lane of the ground road nearest `q` within `reach` m: {at: Vector3, e, s, yaw,
## side: Vector3 (the footway beside it)}, or {}.
static func kerb_near(g: LaneGraph, q: Vector2, reach: float) -> Dictionary:
	var best := {}
	var best_d := INF
	for r: float in [0.0, 40.0, 80.0, 120.0]:
		if r > reach:
			break
		for k in (1 if r == 0.0 else 8):
			var p: Vector2 = q + Vector2(r, 0).rotated(TAU * k / 8.0)
			var h: Array = g.snap(p, 60.0, Vector2.ZERO, false, true, true, true)  # PT-63: not an access lane
			if h.is_empty():
				continue
			var e: int = h[0]
			if g.e_dk[e] >= 0 or g.e_tn[e] >= 0 or g.e_bridge[e] != 0 or g.e_s1[e] - g.e_s0[e] < 14.0:
				continue
			var s := clampf(float(h[2]), g.e_s0[e] + 6.0, g.e_s1[e] - 6.0)
			var d := g.point_at(e, s).distance_to(q)
			if d < best_d and d <= reach:
				best_d = d
				var lane := g.e_lanes[e] - 1
				var lo := g.lane_offset(e, lane)
				var c := g.point_at(e, s, lo + 0.4)
				var side := g.point_at(e, s, lo + g.e_lw[e] * 0.5 + 1.4)
				var dir := g.direction(e, s)
				var y := g.height(e, s)
				best = {"at": Vector3(c.x, y, c.y), "e": e, "s": s, "yaw": atan2(dir.x, dir.y),
						"side": Vector3(side.x, y, side.y), "street": g.e_name[e]}
		if not best.is_empty():
			break
	return best


## Mati's kerb after his call: PICK_FROM..PICK_TO m from `anchor` (PICK_LL, by Smolna), toward the
## player at `from` (the side they come from), else any side, else wider round the anchor. {} if none.
static func pickup_kerb(g: LaneGraph, anchor: Vector2, from: Vector2, rng: RandomNumberGenerator) -> Dictionary:
	var toward := (from - anchor).normalized() if from.distance_to(anchor) > 1.0 else Vector2.ZERO
	var k := kerb_ring(g, anchor, PICK_FROM, PICK_TO, toward, rng)
	if k.is_empty():
		k = kerb_ring(g, anchor, PICK_FROM, PICK_TO, Vector2.ZERO, rng)
	if k.is_empty():
		k = kerb_ring(g, anchor, 120.0, PICK_TO * 1.5, Vector2.ZERO, rng)
	return k


## A kerb `lo`..`hi` m from `from`, preferring the direction `toward` (a unit vector, or zero
## for any): {} if none in `tries`.
static func kerb_ring(g: LaneGraph, from: Vector2, lo: float, hi: float, toward: Vector2, rng: RandomNumberGenerator, tries := 30) -> Dictionary:
	for k in tries:
		var dir := Vector2.UP.rotated(rng.randf_range(-PI, PI))
		if toward != Vector2.ZERO:
			dir = toward.rotated(rng.randf_range(-0.7, 0.7))
		var q := from + dir * rng.randf_range(lo, hi)
		var kerb := kerb_near(g, q, 60.0)
		if not kerb.is_empty():
			var d := Vector2(kerb["at"].x, kerb["at"].z).distance_to(from)
			if d >= lo * 0.75 and d <= hi * 1.25:
				return kerb
	return {}


## The lights at time `t` (s): BEAMS beams, LASERS lasers, then the strobe, as [Transform3D,
## Color] each, in the rig's frame (the booth at the origin facing +Z). The beams swing on the
## beat in two mirrored banks, the lasers fan over the floor, the strobe flashes at most 2.2 times
## a second (none with `calm`: Access.calm, no flashing).
static func light_pose(t: float, calm: bool) -> Array:
	var out: Array = []
	var beat := t * BPM / 60.0
	var cols := [Color("#b44cff"), Color("#3ad8ff"), Color("#ff3ad0"), Color("#ffffff"), Color("#3ad8ff"), Color("#b44cff")]
	for i in BEAMS:
		var side := -1.0 if i < BEAMS / 2 else 1.0
		var k := i % (BEAMS / 2)
		var base := Vector3(side * (2.2 + k * 1.1), 4.6, -0.6)
		var sway := sin(beat * PI * 0.25 + k * 0.9) * 0.55 * side
		var tilt := 0.35 + 0.25 * sin(beat * PI * 0.125 + k * 1.7)
		var dir := Vector3(sin(sway) * cos(tilt) * 0.0 + sin(sway), cos(tilt), sin(tilt) * 0.9).normalized()
		out.append([_aim(base, dir, 2.4, BEAM_LEN), cols[i] * 0.85])
	for i in LASERS:
		var a := (float(i) / (LASERS - 1) - 0.5) * 1.3 + sin(beat * PI * 0.5) * 0.35
		var dir := Vector3(sin(a), -0.08 + 0.1 * sin(beat * PI + i), cos(a)).normalized()
		var on := 0.0 if calm else 1.0
		out.append([_aim(Vector3(0, 3.4, 0.2), dir, 0.08, LASER_LEN), Color(0.2, 1.0, 0.35) * (0.9 * on + 0.35 * (1.0 - on))])
	var flash := 0.0
	if not calm:
		var ph := fmod(beat * 0.5, 1.0)  # one flash every second beat: 1.1 a second at 132 bpm
		flash = 1.0 if ph < 0.12 else 0.0
	out.append([_aim(Vector3(0, 11.0, 6.0), Vector3.DOWN, 5.5, 11.0), Color(1, 1, 1) * flash])
	return out


## A cone from `base` along `dir`: radius `width` × the mesh's, `length` long.
static func _aim(base: Vector3, dir: Vector3, width: float, length: float) -> Transform3D:
	var up := dir.normalized()
	var x := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	var z := x.cross(up).normalized()
	return Transform3D(Basis(x * width, up * length, z * width), base)


# --- meshes ---------------------------------------------------------------------------------

## The light cone: unit length along +Y, radius 0.12 at its base to 1.0 at its far end, open,
## its vertex alpha fading from the base (the glow shader's brightness) to nothing.
static func cone_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 10
	var rings := [[0.0, 0.12, 0.5], [0.35, 0.45, 0.22], [1.0, 1.0, 0.0]]
	for r in rings.size() - 1:
		var a: Array = rings[r]
		var b: Array = rings[r + 1]
		for i in n:
			var t0 := TAU * i / n
			var t1 := TAU * (i + 1) / n
			var p := [Vector3(cos(t0) * a[1], a[0], sin(t0) * a[1]), Vector3(cos(t1) * a[1], a[0], sin(t1) * a[1]),
					Vector3(cos(t1) * b[1], b[0], sin(t1) * b[1]), Vector3(cos(t0) * b[1], b[0], sin(t0) * b[1])]
			var c := [a[2], a[2], b[2], b[2]]
			for q in [0, 1, 2, 0, 2, 3]:
				st.set_color(Color(1, 1, 1, c[q]))
				st.set_uv(Vector2(0.5, p[q].y))
				st.add_vertex(p[q])
	return st.commit()


## The DJ booth: a black table with a lit strip, two speaker stacks, a truss over it. Local frame:
## the crowd's side is +Z, the origin on the ground.
static func booth_mesh() -> ArrayMesh:
	var st := Models._begin()
	var black := Color("#141417")
	var grey := Color("#3a3a40")
	Models.box(st, Vector3(0, 0.5, 0), Vector3(2.6, 1.0, 0.9), black, Models.FIXED)
	Models.box(st, Vector3(0, 0.75, 0.47), Vector3(2.5, 0.08, 0.04), Color("#b44cff"), Models.LIT_SIGN)
	Models.box(st, Vector3(0, 1.04, 0), Vector3(1.6, 0.08, 0.6), grey, Models.FIXED)
	for side in [-1.0, 1.0]:
		Models.box(st, Vector3(side * 2.3, 1.2, 0), Vector3(1.1, 2.4, 1.0), black, Models.FIXED)
		Models.box(st, Vector3(side * 2.3, 0.75, 0.51), Vector3(0.7, 0.7, 0.02), grey, Models.FIXED)
		Models.box(st, Vector3(side * 2.3, 1.75, 0.51), Vector3(0.5, 0.5, 0.02), grey, Models.FIXED)
		Models.box(st, Vector3(side * 3.6, 2.4, -0.6), Vector3(0.18, 4.8, 0.18), grey, Models.FIXED)
	Models.box(st, Vector3(0, 4.7, -0.6), Vector3(7.4, 0.2, 0.2), grey, Models.FIXED)
	return st.commit()


func _build_rig(world: Node3D) -> void:
	_rig = Node3D.new()
	_rig.name = "Rave"
	_rig.visible = false
	world.add_child(_rig)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/glow.gdshader")
	mat.render_priority = 1
	mat.set_shader_parameter("lift", 0.0)
	mat.set_shader_parameter("strength", 1.6)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = cone_mesh()
	mm.instance_count = BEAMS + LASERS + 1
	_lights = MultiMeshInstance3D.new()
	_lights.name = "Lights"
	_lights.multimesh = mm
	_lights.material_override = mat
	_lights.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lights.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_rig.add_child(_lights)
	_booth = MeshInstance3D.new()
	_booth.name = "Booth"
	_booth.mesh = booth_mesh()
	_booth.material_override = Models.material()
	_booth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_booth.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_rig.add_child(_booth)
	var dmat := Models.material().duplicate() as ShaderMaterial
	dmat.set_shader_parameter("walk", 0.0)
	var dm := MultiMesh.new()
	dm.transform_format = MultiMesh.TRANSFORM_3D
	dm.use_custom_data = true
	InstanceBuffers.prepare(dm)
	dm.mesh = Models.person_mesh()
	dm.instance_count = DANCERS + 1
	InstanceBuffers.whiten(dm)
	_dancers = MultiMeshInstance3D.new()
	_dancers.name = "Dancers"
	_dancers.multimesh = dm
	_dancers.material_override = dmat
	_dancers.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_dancers.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_rig.add_child(_dancers)
	# The floor: dancers on a disc in front of the booth, a gap of 2.5 m before it; the DJ last.
	var frng := RandomNumberGenerator.new()
	frng.seed = 7311
	_floor.clear()
	for i in DANCERS:
		var a := frng.randf_range(-PI * 0.62, PI * 0.62)
		var r := sqrt(frng.randf()) * FLOOR_R
		_floor.append(Vector3(sin(a) * r, frng.randf(), 3.0 + cos(a) * r))


## The dancers' clothes: black and grey at night (a few neon), colours by day.
func _dress(day: bool) -> void:
	var dm := _dancers.multimesh
	var frng := RandomNumberGenerator.new()
	frng.seed = 911 if day else 377
	var night := [Color("#1a1a1e"), Color("#232327"), Color("#2e2e34"), Color("#141416"), Color("#1a1a1e"), Color("#3ad8ff"), Color("#ff3ad0")]
	var sun := [Color("#f2d34a"), Color("#4ab8f2"), Color("#f27a4a"), Color("#ffffff"), Color("#7ad66a"), Color("#e86ab4"), Color("#f2f2e6")]
	for i in DANCERS:
		var c: Color = (sun if day else night)[frng.randi() % 7]
		var tr := 0.25 if not day else float(frng.randi() % 4) / 4.0
		dm.set_instance_custom_data(i, Color(c.r, c.g, c.b, tr))
	dm.set_instance_custom_data(DANCERS, Color(0.08, 0.08, 0.09, 0.25))


# --- the frame ------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if dt <= 0.0:
		return
	var t0 := Time.get_ticks_usec()
	_clock += dt
	if _rig.visible and _lights.visible:
		_pose_lights()
	super._process(dt)
	spent_usec += Time.get_ticks_usec() - t0


func _pose_lights() -> void:
	var mm := _lights.multimesh
	var pose := light_pose(_clock, Access.calm)
	for i in pose.size():
		mm.set_instance_transform(i, pose[i][0])
		mm.set_instance_color(i, pose[i][1])


## Every frame, in every phase: the quarter-second step. On it the car is read, the rig is ticked,
## and while idle LEKTI's timer or Mati's own call clock counts (the kit's call clock is not his).
func _tick(dt: float) -> void:
	_due = 0.0
	_step_t += dt
	if _step_t < TICK:
		return
	_due = _step_t
	_step_t = 0.0
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false]
	_at = v[0]
	_kmh = v[1]
	_rig_tick(_due)
	if phase != Phase.IDLE:
		return
	if not waiting:
		if auto and _free() and _tease_window():
			tease_in -= _due
			if tease_in <= 0.0:
				# Mati's nights take turns: Smoła (he rings straight away), then a secret rave
				# (LEKTI first). A night already played to its end is skipped, and with both
				# played he stays quiet (F 2026-11-25); the QUESTS screen still starts either.
				if next_kind == "smola" and (smola.is_empty() or story_closed_now("smola") or not automatic_story("smola")):
					next_kind = "rave"
				elif next_kind == "rave" and (spots.is_empty() or story_closed_now("rave")):  # parked: Smoła only
					next_kind = "smola"
				if story_closed_now(next_kind) or (next_kind == "smola" and (smola.is_empty() or not automatic_story("smola"))):
					tease_in = RETRY
				elif next_kind == "smola" and not smola.is_empty():
					# Not again straight after its own call while another's waits (TD-3's variety): retry.
					if not (_ring_turn("smola") and ring("smola")):
						tease_in = RETRY
				elif spots.is_empty():
					tease_in = RETRY  # the secret rave is parked
				else:
					tease()
	elif _free():
		call_in -= _due
		# Not again straight after its own call while another's waits (TD-3's variety): retry.
		if call_in <= 0.0 and not (_ring_turn("rave") and ring()):
			call_in = RETRY


## The kit's session clock is not Mati's: see `_tick`.
func _idle_tick(_dt: float) -> void:
	pass


## The run's slow part, every TICK s while no card of its own is up.
func _run_tick(_dt: float) -> void:
	if _due <= 0.0:
		return
	match stage:
		Stage.PICKUP:
			var p: Vector3 = pickup["at"]
			if vehicle.is_valid() and bool(vehicle.call()[2]):
				flight_status(QuestBook.words("flight_mati"), "", "%d m" % roundi(Vector2(_at.x - p.x, _at.z - p.z).length()),
						QuestBook.words("flight_land_car"), 0.0, PICK_COLOUR)
			else:
				_status("MATI · pod blokiem", "Zatrzymaj się przy Matim", "Stop by Mati", _at, p, PICK_COLOUR)
			if _arrived(_due, _at, _kmh, p, PICK_R):
				_board()
		Stage.MEET:
			_talk(_due, "ride")
			_status("??? · punkt zborny", "Mati prowadzi. Jedź za strzałką", "Mati leads. Follow the arrow", _at, meeting["at"], COLOUR, "???")
			if _arrived(_due, _at, _kmh, meeting["at"], MEET_R):
				_reveal()
		Stage.DRIVE:
			_talk(_due, "go" if kind == "rave" else "go_smola")
			var dest := _dest()
			var what := "sekretny rave" if kind == "rave" else "selekcja"
			var ask := _words("come_back") if _turned else ["Zatrzymaj się przy bramce", "Stop at the door"]
			_status("%s · %s" % [String(dest["name"]).to_upper(), what], ask[0], ask[1], _at, dest["door"]["at"], target_colour())
			var door: Vector3 = dest["door"]["at"]
			if _turned:
				_turned = Vector2(_at.x, _at.z).distance_to(Vector2(door.x, door.z)) < AWAY_R
			elif _arrived(_due, _at, _kmh, door, DOOR_R):
				_door()
		Stage.LAP:
			_talk(_due, "lap")
			var lap := _words("lap")
			_status(_title(), lap[0], lap[1], _at, _target, target_colour())
			if Vector2(_at.x, _at.z).distance_to(Vector2(_target.x, _target.z)) < PALM_R:
				_round()
		Stage.BACK:
			_talk(_due, "back")
			var bring := _words("back")
			_status(_title(), bring[0], bring[1], _at, _dest()["door"]["at"], target_colour())
			if _arrived(_due, _at, _kmh, _dest()["door"]["at"], DOOR_R):
				_again()


func _free() -> bool:
	return free_now.is_valid() and bool(free_now.call()) and not (spots.is_empty() and smola.is_empty())


func _now() -> Dictionary:
	return calendar.call() if calendar.is_valid() else {"hour": 1.5, "weekday": 6}


## By day and on a weekday too (game_time.gd `by_day`, F 2026-11-19): a yes jumps the clock to the
## night (`run_hours`; main.gd `_rave_night` makes it Friday's).
func _tease_window() -> bool:
	var c := _now()
	return tease_on(float(c["hour"]), int(c["weekday"])) or GameTime.may_call(TEASE_HOURS, float(c["hour"]))


## Busy with this night: "smola" the club, anything else the secret rave (the two questlines of
## story_quests.gd each show only their own night as under way).
func busy_kind(k: String) -> bool:
	return busy() and (kind == "smola") == (k == "smola")


## Mati's night is under way: JADĘ! said or met in person, until its last card closes.
func under_way() -> bool:
	return phase == Phase.RUN


## The arrow leads to the kerb itself (its own height); the ring stands beside it on the pavement.
func target_position() -> Vector3:
	if not has_target():
		return Vector3.INF
	match stage:
		Stage.PICKUP:
			return pickup["at"]
		Stage.MEET:
			return meeting["at"]
		Stage.DRIVE, Stage.BACK:
			return _dest()["door"]["at"]
	return _target


## Mati's call taken in the air: his ring shows from the helicopter too, so the player can land
## near him (taking off again is refused: `grounded`).
func flies_to_target() -> bool:
	return phase == Phase.RUN and stage == Stage.PICKUP


## F's build 21 playtest (2026-12-21): the full map's teleport was refused during Mati's night but
## the helicopter was not, and taking off left Mati's ride behind. Now no take-off from JADĘ! to
## the door's last card, as the teleport (activities.gd `player_block`). Landing stays allowed
## (main.gd `_toggle_vehicle` asks only before a take-off).
func grounded() -> Array:
	if phase != Phase.RUN:
		return []
	if stage == Stage.PICKUP:
		return ["Mati czeka na auto, nie na helikopter (albo ✕)", "Mati's waiting for a car, not a helicopter (or ✕)"]
	return ["Mati jedzie autem. Najpierw go dowieź (albo ✕)", "Mati rides in the car. Get him there first (or ✕)"]


func target_colour() -> Color:
	if phase == Phase.RUN and stage == Stage.PICKUP:
		return PICK_COLOUR
	return SMOLA_COLOUR if kind == "smola" else COLOUR


## The arrow's label: "???" on the way to the meeting point (Mati knows only that).
func target_label(metres: int) -> String:
	if phase == Phase.RUN and stage == Stage.MEET:
		return "???"
	return super.target_label(metres)


## No stop assist at Mati's kerbs or the door (there was none before the kit).
func stop_spot() -> Vector3:
	return Vector3.INF


func _status(title: String, hint: String, hint_en: String, at: Vector3, to: Vector3, tint: Color, dist := "") -> void:
	var m := roundi(Vector2(at.x, at.z).distance_to(Vector2(to.x, to.z)))
	status(title, "", dist if dist != "" else "%d m" % m, [hint, hint_en], _hold_t / HOLD, tint)


func _arrived(dt: float, at: Vector3, kmh: float, to: Vector3, r: float) -> bool:
	var flying := vehicle.is_valid() and bool(vehicle.call()[2])
	if not flying and Vector2(at.x, at.z).distance_to(Vector2(to.x, to.z)) <= r and kmh < STOP_KMH:
		_hold_t += dt
	else:
		_hold_t = 0.0
	if _hold_t >= HOLD:
		_hold_t = 0.0
		return true
	return false


# --- the rig --------------------------------------------------------------------------------

## Which spot is on now, drawn near the view: the quest's from the meeting point on, else the
## weekend's on a rave night, the day spot on a day-rave afternoon, or what --rave= forces.
func _rig_tick(dt: float) -> void:
	var c := _now()
	var hour := float(c["hour"])
	var wd := int(c["weekday"])
	var want := -1
	var mode := ""
	if phase == Phase.RUN and stage in [Stage.DRIVE, Stage.DOOR, Stage.RESULT] and kind == "rave" and quest_spot >= 0:
		want = quest_spot
		mode = "night"
	elif force == "on" or (force == "" and night_on(hour, wd)):
		want = night_spot
		mode = "night"
	elif force == "day" or (force == "" and day_on(hour, wd)):
		want = day_spot
		mode = "day"
	if want >= 0 and want < spots.size():
		var f: Vector3 = focus.call() if focus.is_valid() else Vector3.ZERO
		var s: Dictionary = spots[want]
		var d := Vector2(f.x, f.z).distance_to(Vector2(s["at"].x, s["at"].z))
		if d > RIG_FAR:
			want = -1
	else:
		want = -1
	if want < 0:
		mode = ""
	if want != active or mode != active_mode:
		active = want
		active_mode = mode if want >= 0 else ""
		_rig.visible = active >= 0
		if active >= 0:
			var s: Dictionary = spots[active]
			_rig.global_transform = Transform3D(Basis(Vector3.UP, float(s["face"])), s["at"])
			_lights.visible = active_mode == "night"
			_dress(active_mode == "day")
			_dance(0.0, true)
		_log("rig: %s" % ("%s (%s)" % [spots[active]["id"], active_mode] if active >= 0 else "off"))
	if active < 0:
		return
	var f2: Vector3 = focus.call() if focus.is_valid() else Vector3.ZERO
	var near := Vector2(f2.x, f2.z).distance_to(Vector2(spots[active]["at"].x, spots[active]["at"].z))
	_dancers.visible = near < DANCE_R * 2.0
	if near < DANCE_R:
		_dance(dt, false)
	if near < TALK_R and dialogue != null:
		_crowd_t -= dt
		if _crowd_t <= 0.0:
			_crowd_t = _rng.randf_range(CROWD_GAP.x, CROWD_GAP.y)
			var p := spots[active]["at"] as Vector3
			var spot := p + Basis(Vector3.UP, float(spots[active]["face"])) * _floor[_rng.randi() % _floor.size()] * Vector3(1, 0, 1)
			dialogue.say_ambient(spot, "", "rave_crowd", active_mode, 3.6, BUBBLE, 2.3)
	if not _noticed and active_mode == "night" and phase == Phase.IDLE and not waiting and near < NOTICE_R and hud != null:
		_noticed = true
		hud.toast("Ktoś tu robi imprezę… Słuchaj MORDOR FM", "A party here… Listen to MORDOR FM")


## The dancers bob on the beat (a hop on every beat, a sway), the DJ behind the table nods.
func _dance(dt: float, now: bool) -> void:
	_dance_t -= dt
	if not now and _dance_t > 0.0:
		return
	_dance_t = 1.0 / 15.0
	var dm := _dancers.multimesh
	var beat := _clock * BPM / 60.0
	var amp := 0.06 if active_mode == "day" else 0.13
	for i in _floor.size():
		var f := _floor[i]
		var ph := fmod(beat + f.y * 0.3, 1.0)
		var hop := amp * (1.0 - absf(ph * 2.0 - 1.0))
		var yaw := PI + sin(beat * PI * 0.5 + f.y * 6.0) * 0.35 - atan2(f.x, f.z) * 0.3
		dm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, yaw), Vector3(f.x, hop, f.z)))
	var nod := 0.04 * absf(sin(beat * PI))
	dm.set_instance_transform(DANCERS, Transform3D(Basis(Vector3.UP, 0.0), Vector3(0, nod, -0.9)))


# --- the quest ------------------------------------------------------------------------------

## LEKTI on MORDOR FM: the invite and the password (heard), or the regular host's rumour on
## another station. True if something went on air.
func tease() -> bool:
	if spots.is_empty() or phase != Phase.IDLE or waiting:
		return false
	password = PASSWORDS[_rng.randi() % PASSWORDS.size()]
	quest_spot = night_spot
	kind = "rave"
	next_kind = "smola"
	heard = false
	waiting = true
	call_in = _rng.randf_range(CALL_AFTER.x, CALL_AFTER.y)
	var on := false
	if radio != null and dialogue != null and int(radio.station) >= 0:
		var mordor := int(radio.station) == _mordor
		var l: Array = dialogue.line("rave_lekti" if mordor else "rave_rumour")
		if not l.is_empty():
			on = true
			if mordor:
				_broadcast_password(l)
			else:
				dialogue.broadcast(radio, l)
	_log("tease: %s, password %s, %s; Mati rings in %.0f s" % ["LEKTI on MORDOR FM" if on and radio.station == _mordor else ("the rumour" if on else "radio off"),
			password, spots[quest_spot]["id"], call_in])
	return on


## LEKTI's voice (ElevenLabs Creator, the MORDOR FM announcer voice, docs/design/secret-rave.md):
## the files for line `i` of `rave_lekti` and the password `pw`, in play order; empty for a line
## without a clip. Every line and every password has one (check_rave).
static func voice_files(i: int, pw: String) -> PackedStringArray:
	if i < 0:
		return PackedStringArray()
	var slug := pw.to_lower().replace(" ", "_").replace("ł", "l")
	return PackedStringArray([VOICE_DIR + "lekti_%d.ogg" % (i + 1), VOICE_DIR + "pw_%s.ogg" % slug])


## Plays `files` one after another on the SFX bus, the radio's music dipped under them (the
## ticker shows the same words). Silent headless and without the files.
func _speak(files: PackedStringArray) -> void:
	if files.is_empty() or DisplayServer.get_name() == "headless":
		return
	var streams: Array[AudioStream] = []
	var total := 0.0
	for f in files:
		if not ResourceLoader.exists(f):
			return
		var st: AudioStream = load(f)
		streams.append(st)
		total += st.get_length() + VOICE_GAP
	if _voice == null:
		_voice = AudioStreamPlayer.new()
		_voice.bus = &"Voice"
		_voice.volume_db = VOICE_DB
		add_child(_voice)
	# The music drops under LEKTI's voice on whatever station is tuned (sfx.gd DUCKS).
	Sfx.duck("rave_voice", total + 0.6)
	_voice_queue = streams
	_next_voice()


func _next_voice() -> void:
	if _voice_queue.is_empty():
		return
	_voice.stream = _voice_queue.pop_front()
	_voice.play()
	if not _voice_queue.is_empty():
		# Astra bug hunt 2026-12-07 D18: the clip and its timer pause together under Settings.
		get_tree().create_timer(_voice.stream.get_length() + VOICE_GAP, false).timeout.connect(_next_voice, CONNECT_ONE_SHOT)


## The phone rings (--rave-call too): `k` "smola" for the club night, else the secret rave
## (after LEKTI's line, or straight away with --rave-call). False with no spots or while busy.
func ring(k := "") -> bool:
	if graph == null or phase != Phase.IDLE:
		return false
	if (k == "smola" and smola.is_empty()) or (k != "smola" and spots.is_empty()):
		return false
	if k == "smola":
		kind = "smola"
		next_kind = "rave"
		password = ""
	elif kind != "rave":
		kind = "rave"
		next_kind = "smola"
		password = PASSWORDS[_rng.randi() % PASSWORDS.size()]
		heard = false  # a new password nobody has aired yet (hunt A20)
		quest_spot = night_spot
	waiting = false
	return super.ring()


## A missed call called back from the phone: the questline it rang for (its `kind` was cleared when
## the ring ended; Codex review of the one offer PR 5).
func rings_for(story: String) -> bool:
	return story in ["", "smola", "rave"]


func ring_again(story: String) -> bool:
	return ring("smola" if story == "smola" else "")


## Two questlines, one Mati: the call's `kind` says which one he invites to (F 2026-11-17).
func _invite() -> Array:
	return invites.get(kind, [])


func _call_card() -> Dictionary:
	return {"who": FRIEND, "about": ["Kumpel z osiedla. Wie o imprezie, zanim powstała.",
			"Estate mate. Knows the party before it exists."]}


## Met in person at his block (story_quests.gd: he came out, the player said WCHODZĘ): no call, no
## pickup; he gets in and the night goes on as after a pickup (the meeting point, the door).
func meet_in_person(k := "rave") -> bool:
	if graph == null or phase != Phase.IDLE or not vehicle.is_valid():
		return false
	var p: Vector3 = vehicle.call()[0]
	if k == "smola":
		# At the Smoła start (SMOLA_START_LL): straight to the club, no password, no meeting point.
		if smola.is_empty():
			return false
		kind = "smola"
		next_kind = "rave"
		password = ""
		pickup = {"at": p, "side": p, "street": smola_home.get("street", "")}
		_log("met Mati in person at the Smoła start; to Smoła")
	else:
		if spots.is_empty():
			return false
		if not waiting or kind != "rave":
			password = PASSWORDS[_rng.randi() % PASSWORDS.size()]
			heard = false
		kind = "rave"
		next_kind = "smola"
		quest_spot = night_spot
		pickup = {"at": p, "side": p, "street": home.get("street", "")}
		_log("met Mati in person at his block")
	waiting = false
	_met = true
	start()
	return true


func _reward() -> Array:
	return up_to(int(pay_for(true)[0]))


## He asks: the pickup at his block; JADĘ! / NIE DZIŚ. Nothing to offer without a kerb to meet at.
func _offer_card() -> Dictionary:
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false]
	var from := Vector2((v[0] as Vector3).x, (v[0] as Vector3).z)
	pickup = pickup_kerb(graph, Notebook.project(origin, float(PICK_LL[0]), float(PICK_LL[1])), from, _rng)
	if pickup.is_empty():
		return {}
	var street: String = pickup["street"] if String(pickup["street"]) != "" else "osiedlu"
	var street_en: String = pickup["street"] if String(pickup["street"]) != "" else "the estate"
	var pl := "„Słyszałeś Lektiego na Mordorze? Sekretny rave, dziś w nocy! Ja wiem, jak tam trafić. Zgarniesz mnie spod bloku na %s? Tylko nikomu ani słowa.”" % street
	var en := "\"Did you hear Lekti on Mordor? A secret rave, tonight! I know how to get there. Pick me up from my block on %s? Not a word to anyone.\"" % street_en
	if kind == "smola":
		pl = "„Siema! Jedziemy na Smołę? Selekcja jak w Berlinie, ale ja mam patent: mów mało, patrz w dal. Zgarniesz mnie spod bloku na %s?”" % street
		en = "\"Hey! Shall we hit Smoła? The door's Berlin-strict, but I've got a system: say little, stare into the distance. Pick me up from my block on %s?\"" % street_en
	elif not heard:
		pl = "„Siema! Lekti robi dziś sekretny rave. Ja wiem, jak tam trafić. Zgarniesz mnie spod bloku na %s? Hasło? Trzeba było słuchać MORDOR FM…”" % street
		en = "\"Hey! Lekti's throwing a secret rave tonight. I know how to get there. Pick me up from my block on %s? The password? You should've listened to MORDOR FM…\"" % street_en
	_log("offer: Mati on %s at %d,%d" % [street_en, roundi(pickup["at"].x), roundi(pickup["at"].z)])
	return {"title": ["📞 MATI", FRIEND], "face": FRIEND, "body": [pl, en]}


func _refused(timed_out: bool) -> void:
	if kind == "smola":
		return
	if timed_out:
		if phase == Phase.RING:
			hud.toast("Nieodebrane: %s" % FRIEND, "Missed call: %s" % FRIEND)
	elif phase == Phase.RING:
		hud.toast("Odrzucono. Mati pójdzie sam. Na czarno.", "Declined. Mati will go alone. In black.")
	else:
		hud.toast("„Dobra. Tylko w poniedziałek nie płacz.”", "\"Fine. Just don't cry on Monday.\"")


## JADĘ! (Mati waiting at his block: the dashed ring, waving) or met in person (already in the car).
func _begin() -> void:
	_hold_t = 0.0
	if _met:
		_met = false
		_board()
		return
	stage = Stage.PICKUP
	_pickup_ring()
	hud.toast("Jedź po Matiego", "Go and pick up Mati")
	_log("accepted: to the pickup")


## Mati's block: the kit's beacon as a friend's ring, amber and dashed, Mati waving in it.
func _pickup_ring() -> void:
	clear_target()
	_beacon.recolour(PICK_COLOUR)
	_beacon.pattern = Beacon.Pattern.DASHED
	var at: Vector3 = pickup["at"]
	var side: Vector3 = pickup["side"]
	set_target(Vector2(at.x, at.z), true, Vector3(side.x, at.y, side.z), PICK_R)


## The meeting point: the night's ring with nobody in it, and the hooded man standing beside it.
func _meeting_ring() -> void:
	clear_target()
	_beacon.recolour(COLOUR)
	_beacon.pattern = Beacon.Pattern.SOLID
	var at: Vector3 = meeting["at"]
	var side: Vector3 = meeting["side"]
	set_target(Vector2(at.x, at.z), false, Vector3(side.x, at.y, side.z), MEET_R)
	_hood.place(Vector3(side.x, at.y, side.z), MEET_R, false, true)


## The door's ring on the footway by the club (the bouncer waits in it), in the night's colour.
func _show_door() -> void:
	var door: Dictionary = _dest()["door"]
	var at: Vector3 = door["at"]
	var side: Vector3 = door["side"]
	stage = Stage.DRIVE
	clear_target()
	_beacon.recolour(target_colour())
	_beacon.pattern = Beacon.Pattern.SOLID
	set_target(Vector2(at.x, at.z), true, Vector3(side.x, at.y, side.z), DOOR_R * 0.75)
	# F 2026-11-16: the bouncer stands at the door, in the dark figure the hooded man uses.
	_hood.place(Vector3(side.x, at.y, side.z), DOOR_R * 0.75, false, true)
	_hood.visible = true


## Build 20 hunt A20: a walk-up or a retake makes a fresh password that never went on air, and the
## door then asks it (gold needs all three). On boarding, with the radio now on MORDOR FM, LEKTI's
## invite airs once with that password, so the door only asks what the player could have heard.
func _air_password() -> void:
	if radio == null or dialogue == null or password == "" or _mordor < 0 or int(radio.station) != _mordor:
		return
	var l: Array = dialogue.line("rave_lekti")
	if l.is_empty():
		return
	_broadcast_password(l)


## Both the teaser and boarding teach the word visually, including with the voice bus muted.
func _broadcast_password(l: Array) -> void:
	dialogue.broadcast(radio, l, {"{pw}": [password, password]},
			Messages.QUEST_LINE, _password_shown.bind(password))
	_speak(voice_files(dialogue.lines.get("rave_lekti", []).find(l), password))


## A late caption cannot confirm a different night's password.
func _password_shown(word: String) -> void:
	if password == word:
		heard = true
		_log("LEKTI shown: password %s" % word)


## Mati in: the radio to MORDOR FM, the meeting point between here and the rave.
func _board() -> void:
	if radio != null and _mordor >= 0 and int(radio.station) != _mordor:
		_station_before = int(radio.station)
		radio.tune(_mordor)
	if kind == "rave" and not heard:
		_air_password()
	if kind == "smola":
		_show_door()
		_talk_t = 2.0
		_hold_t = 0.0
		_say("board_smola")
		_log("boarded; to Smoła")
		return
	var s: Dictionary = spots[quest_spot]
	var at: Vector3 = pickup["at"]
	var rave := Vector2(s["at"].x, s["at"].z)
	var toward := (Vector2(at.x, at.z) - rave).normalized()
	meeting = kerb_ring(graph, rave, MEET_FROM, MEET_TO, toward, _rng)
	if meeting.is_empty():
		meeting = kerb_ring(graph, rave, 200.0, MEET_TO * 1.6, Vector2.ZERO, _rng)
	if meeting.is_empty():
		_reveal()
		return
	stage = Stage.MEET
	_meeting_ring()
	_talk_t = 2.0
	_say("board")
	_log("boarded; meeting point at %d,%d, %.0f m from the rave" % [roundi(meeting["at"].x), roundi(meeting["at"].z),
			Vector2(meeting["at"].x, meeting["at"].z).distance_to(rave)])


## The hooded man at the meeting point gives the spot.
func _reveal() -> void:
	var s: Dictionary = spots[quest_spot]
	var w: Array = s["where"]
	if dialogue != null and not meeting.is_empty():
		var l: Array = dialogue.line("rave_meet")
		if not l.is_empty():
			var side: Vector3 = meeting["side"]
			if dialogue.bubbles != null:
				dialogue.bubbles.say(side, "Kaptur", String(l[0]).replace("{where}", w[0]), String(l[1]).replace("{where}", w[1]),
						5.0, COLOUR, 2.4)
	hud.toast("Lokalizacja: %s" % w[0], "Location: %s" % w[1])
	_show_door()
	_talk_t = 4.0
	_hold_t = 0.0
	_log("revealed: %s" % s["id"])


## At the door: the bouncer's three questions, one card each (door_quiz).
func _door() -> void:
	stage = Stage.DOOR
	clear_target()
	hide_status()
	quiz = door_quiz(password if kind == "rave" and heard else "", _rng)
	quiz_i = 0
	quiz_right = 0
	quiz_wrong = 0
	if _in_pixels():
		var film: Array[String] = ["smola_door"]
		play_scenes([] as Array[String] if _door_seen else film, _face)
		_door_seen = true
		return
	_ask()


# --- Smoła's door in pixels -----------------------------------------------------------------------

## A line of the pixel door, [pl, en].
func _words(tag_of: String) -> Array:
	return (dialogue.line(DOOR_WORDS, tag_of, true) as Array).slice(0, 2)


func _title() -> String:
	var w := _words("status")
	return Lang.pick(str(w[0]), str(w[1]))


## This night's door is the pixel one: Smoła, a person playing, a screen to show it on.
func _in_pixels() -> bool:
	return kind == "smola" and not autopilot and _scene_up.is_valid() and PixelTalk.there("smola")


## The bouncer's face, and his first question.
func _face() -> void:
	talk = PixelTalk.new("smola", dialogue)
	talk.answered.connect(_face_answer)
	if not show_talk(talk, _face_gone):
		talk = null
		_ask()
		return
	_his_word = ""
	_face_ask()


func _face_ask() -> void:
	var q: Array = quiz[quiz_i]
	talk.ask("bouncer", q[0], q[1], int(q[2]), "%d/%d" % [quiz_i + 1, quiz.size()])
	_log("door %d: %s" % [quiz_i + 1, q[0][1]])


## He has shown what he thinks of the answer: the next question, the one mistake he forgives, or his last word.
## LEFT: the player turned round (after his last word that changes nothing).
func _face_answer(i: int) -> void:
	if _his_word == "last":
		talk.close()
		return
	if i == PixelTalk.LEFT:
		_turned = true
		talk.close()
		return
	if _his_word == "slip":
		_his_word = ""
		_face_ask()
		return
	if i == int(quiz[quiz_i][2]):
		quiz_right += 1
	else:
		quiz_wrong += 1
	quiz_i += 1
	var said := "refused" if quiz_wrong > SLIPS else "passed" if quiz_right == quiz.size() else "passed_just"
	_his_word = "last"
	if quiz_wrong <= SLIPS and quiz_i < quiz.size():
		if i == int(quiz[quiz_i - 1][2]):
			_his_word = ""
			_face_ask()
			return
		said = "slip"
		_his_word = "slip"
	talk.ask("bouncer", _words(said), [_words(said + "_ok")])


## The face is gone: back to the car, off round the Palm, or in.
func _face_gone() -> void:
	talk = null
	if not _turned and quiz_wrong <= SLIPS:
		_let_in()
	elif _turned or not _errand():
		_turned = true
		_show_door()


## Off round the Palm. False when the map has no lane there.
func _errand() -> bool:
	if palm.is_empty():
		return false
	stage = Stage.LAP
	_hold_t = 0.0
	_talk_t = 1.0
	_beacon.recolour(target_colour())
	var at: Vector3 = palm["at"]
	set_target(Vector2(at.x, at.z), false, at, PICK_R)
	_log("refused: once round the Palm")
	return true


## Round it, without stopping: back to the door.
func _round() -> void:
	_show_door()
	stage = Stage.BACK
	_talk_t = 2.0
	hud.cue("checkpoint")
	_log("round the Palm")


## At the door again. He never remembers a face, or says so: three questions from the start.
func _again() -> void:
	quiz = door_quiz("", _rng)
	quiz_i = 0
	quiz_right = 0
	quiz_wrong = 0
	stage = Stage.DOOR
	clear_target()
	hide_status()
	var film: Array[String] = ["smola_again"]
	play_scenes(film, _face)


## In: the pay is banked before the films, so that an app closed under them loses nothing.
func _let_in() -> void:
	stage = Stage.RESULT
	_hood.visible = false
	result = Result.GOLD if quiz_right >= DOOR_PASS else Result.SILVER
	var p := pay_for(true)
	last_pay = {"zl": p[0], "respect": p[1], "result": "in", "right": quiz_right}
	pay_and_bank(p[0], p[1], "rave")
	raves += 1
	_log("Smoła: in, %d/3 right, +%d zł +%d respect" % [quiz_right, p[0], p[1]])
	var film: Array[String] = ["smola_in"]
	play_scenes(film, _into_club)


## The film ends in the dark, and the club's own game begins there.
func _into_club() -> void:
	var refusal := _ticket() if enter_club.is_valid() else "closed"
	if refusal != "":
		_after_club(refusal == "failed")
		return
	_in_club = true
	_been_in = true
	enter_club.call("SMOŁA", "SMOŁA")


## The player came out of the club (main.gd `_on_club_left`): the photo with the bouncer, then the result.
func club_left() -> void:
	if not _in_club:
		return
	_in_club = false
	var film: Array[String] = ["smola_out"]
	play_scenes(film, _after_club)


func _after_club(retry_ticket := false) -> void:
	var paid := _words("paid")
	var pl := str(paid[0]) % [last_pay["zl"], last_pay["respect"]]
	var en := str(paid[1]) % [last_pay["zl"], last_pay["respect"]]
	if _been_in:
		var ticket := _words("ticket")
		pl += " " + str(ticket[0]) % ENTRY
		en += " " + str(ticket[1]) % ENTRY
	var nid := handoff_id()
	if nid != "":
		var next := handoff_line(nid)
		pl += "\n" + str(next[0])
		en += "\n" + str(next[1])
	_retry_film_ticket = retry_ticket
	_been_in = not retry_ticket  # only a refused write keeps the ticket offer open
	show_card(["SMOŁA", "SMOŁA"], [pl, en], _ticket_buttons(retry_ticket), PAY_LIFE if retry_ticket else RESULT_LIFE)


# --- the door's cards -----------------------------------------------------------------------------

func _ask() -> void:
	var q: Array = quiz[quiz_i]
	card_face = "Bramkarz"  # the bouncer asks: name and face on the card (F 2026-11-16)
	var buttons := PackedStringArray()
	for a: Array in q[1]:
		buttons.append("%s|%s" % [a[0], a[1]])
	# The answers stacked (Autopilot 2026-11-06: three answers in one row made the card too wide
	# to place on a 16:9 screen, and the door waited for ever).
	# Only the question on the card: short enough for a 16:9 screen too.
	show_card(["BRAMKARZ · SELEKCJA %d/%d" % [quiz_i + 1, quiz.size()], "BOUNCER · THE DOOR %d/%d" % [quiz_i + 1, quiz.size()]],
			["„%s”" % q[0][0], "\"%s\"" % q[0][1]], buttons, DOOR_LIFE, true, Color.TRANSPARENT, true)
	_log("door %d: %s" % [quiz_i + 1, q[0][1]])


## An answer on the door's card: the next question, or the verdict after the last.
func _answer(i: int) -> void:
	if quiz.is_empty():
		return
	if i != int(quiz[quiz_i][2]):
		if wrong_ends():
			_enter("out")
			return
	else:
		quiz_right += 1
	quiz_i += 1
	if quiz_i < quiz.size():
		_ask()
		return
	_enter(door_result(quiz_right))


## The `verdict`: "in" (all three right), "out" (a wrong answer: "Nie tym razem. Wróć później.",
## Mati's plan C, half the fare); the pay.
func _enter(verdict: String) -> void:
	# A rejection leaves the invitation available for another attempt. Entry is silver, or gold
	# with all three answers right.
	result = Result.NONE if verdict == "out" else (Result.GOLD if quiz_right >= 3 else Result.SILVER)
	var p := pay_for(verdict == "in")
	last_pay = {"zl": p[0], "respect": p[1], "result": verdict, "right": quiz_right}
	pay_and_bank(p[0], p[1], "rave")  # paid: the chapter's result now, one write (S1-1, A03)
	_say("door_ok" if verdict == "in" else "door_out")
	if verdict == "in":
		raves += 1
	else:
		rejected += 1
	stage = Stage.RESULT
	_door_result()


func _door_result() -> void:
	var verdict: String = last_pay["result"]
	var p := [last_pay["zl"], last_pay["respect"]]
	var place := "Smoła" if kind == "smola" else "rave"
	var pl := ""
	var en := ""
	match verdict:
		"in":
			pl = "%d na 3. Bramkarz kiwa głową, Mati znika w tłumie. Na odchodne: „Dzięki! Za kurs %d zł. Widzimy się o świcie.” +%d szacunku." % [quiz_right, p[0], p[1]]
			en = "%d out of 3. The bouncer nods, Mati vanishes into the crowd. On his way: \"Thanks! %d zł for the ride. See you at sunrise.\" +%d respect." % [quiz_right, p[0], p[1]]
		_:
			pl = "Bramkarz patrzy na ciebie trzy długie sekundy. „Nie tym razem. Wróć później.” Mati wzdycha: „Kebab i do domu. Plan C.” Płaci za kurs %d zł." % p[0]
			en = "The bouncer looks at you for three long seconds. \"Not this time. Come back later.\" Mati sighs: \"A kebab and home. Plan C.\" He pays %d zł for the ride." % p[0]
	var title := ("SMOŁA" if kind == "smola" else "SEKRETNY RAVE") if verdict != "out" else "NIE DZIŚ"
	var title_en := ("SMOŁA" if kind == "smola" else "SECRET RAVE") if verdict != "out" else "NOT TONIGHT"
	if verdict != "out" and enter_club.is_valid():
		pl += " " + entry_note()[0]
		en += " " + entry_note()[1]
	# The story's next step under the result (Smoła is chapter 5 of 7, F 2026-12-21: "I left Smolna
	# and nothing triggered"): the line the other chapters' handoff cards carry. The next friend's
	# owed call (story_quests.gd `owed`) rings once the player is out of the room and free.
	var nid := handoff_id() if verdict != "out" else ""
	if nid != "":
		var next := handoff_line(nid)
		pl += "\n" + str(next[0])
		en += "\n" + str(next[1])
	var pay_card: bool = verdict != "out" and enter_club.is_valid()
	show_card([title, title_en], [pl, en], _ticket_buttons(pay_card), PAY_LIFE if pay_card else RESULT_LIFE)
	_log("%s: %s, %d/3 right, +%d zł +%d respect" % [place, verdict, quiz_right, p[0], p[1]])


## The door's ticket line under the result: the price and the house rule, a sticker over the
## phone camera (F, 2026-11-26: Smoła tapes cameras; the cash-only jokes belong to another club).
static func entry_note() -> Array:
	return ["Bilet: %d zł. Na wejściu naklejka na aparat. Zdjęcia zostają w głowie." % ENTRY,
			"Ticket: %d zł. A sticker on your phone camera at the door. The photos stay in your head." % ENTRY]


## Where the quest drives now: the secret spot or Smoła.
func _dest() -> Dictionary:
	if kind == "smola":
		return smola
	return spots[quest_spot]


## A button on the door's question, or on the result card (PŁACĘ / POTEM / OK).
func _card_pressed(i: int) -> void:
	match stage:
		Stage.DOOR:
			_answer(i)
		Stage.RESULT:
			var go_in := i == 0 and not _been_in and String(last_pay.get("result", "")) != "out" and enter_club.is_valid()
			if go_in and _retry_film_ticket:
				_into_club()
				return
			var title := ["SMOŁA", "SMOŁA"] if kind == "smola" else ["SEKRETNY RAVE", "SECRET RAVE"]
			var refusal := _ticket() if go_in else ""
			if refusal == "failed":
				_door_result()
				return
			finish()
			if not go_in:
				return
			if refusal == "short":
				hud.toast("Brakuje na bilet. Następnym razem.", "Not enough for the ticket. Next time.")
			else:
				_log("door: paid %d zł" % ENTRY)
				enter_club.call(title[0], title[1])


func _ticket_buttons(offered: bool) -> PackedStringArray:
	return PackedStringArray(["PŁACĘ %d ZŁ|PAY %d ZŁ" % [ENTRY, ENTRY], "POTEM|LATER"]) if offered else PackedStringArray(["OK"])


## The club is session-only. Open it only once its ticket has been written.
func _ticket() -> String:
	return wallet.commit_shop(ENTRY) if wallet != null else ""


## A card ran out unanswered (the card is already down): the door gives up on you, the result closes
## with no club and no cash taken.
func _card_expired() -> void:
	match stage:
		Stage.DOOR:
			# No answer for DOOR_LIFE s (or a card that never got a place): the bouncer gives up on you.
			_log("door: no answer in %.0f s" % DOOR_LIFE)
			_enter("out")
		Stage.RESULT:
			finish()


# --- the end ------------------------------------------------------------------------------------

## The ✕ gives up only on the way: at the door and on the result card the night plays out.
func _can_abort() -> bool:
	return stage in [Stage.PICKUP, Stage.MEET, Stage.DRIVE, Stage.LAP, Stage.BACK]


## Dropped on the way (the ✕, the clock): the toast says Mati takes the night bus, and nothing of
## Mati's is left to say. B20-31/32 (F 2026-12-08): his "abort" line went into the portrait panel's
## queue with no run to own it and played later in free roam ("Fine. I'll take the night bus. In
## black. Great." at Plac Defilad with no mission), behind any other line of his still queued. The
## radio goes back from MORDOR FM to what was on before he got in (build 20 plan T2).
func drop(by_player: bool) -> void:
	if dialogue != null and dialogue.bubbles != null and dialogue.bubbles.has_method("forget"):
		dialogue.bubbles.forget(FRIEND)
	if radio != null and _station_before != -2 and int(radio.station) == _mordor:
		radio.tune(_station_before, true)
	super.drop(by_player)


func _quit_words() -> Array:
	return ["Mati łapie nocny autobus", "Mati catches the night bus"]


## Back to free play: the calls back on, next weekend's spot, LEKTI later.
func _ended() -> void:
	_hood.visible = false
	if stage == Stage.RESULT and kind == "rave":
		var nights := night_spots()
		if not nights.is_empty():
			night_spot = nights[(nights.find(night_spot) + 1) % nights.size()]
	stage = Stage.NONE
	_met = false
	_station_before = -2
	waiting = false
	pickup = {}
	meeting = {}
	password = ""
	quest_spot = -1
	kind = ""
	quiz = []
	talk = null
	_door_seen = false
	_turned = false
	_in_club = false
	_been_in = false
	_retry_film_ticket = false
	_hold_t = 0.0
	tease_in = _rng.randf_range(NEXT_TEASE.x, NEXT_TEASE.y)
	_log("LEKTI again in %.0f s" % tease_in)


## The night spots' indices.
func night_spots() -> Array[int]:
	var out: Array[int] = []
	for i in spots.size():
		if bool(spots[i]["night"]):
			out.append(i)
	return out


func _talk(dt: float, kind_tag: String) -> void:
	_talk_t -= dt
	if _talk_t <= 0.0:
		_talk_t = _rng.randf_range(TALK_GAP.x, TALK_GAP.y)
		_say(kind_tag)


## Mati's line (dialogue.json `rave_ziomek`, tag) over the car (he's in it).
func _say(kind_tag: String) -> void:
	if dialogue == null:
		return
	var anchor := func() -> Vector3:
		var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false]
		return v[0]
	dialogue.say(anchor, FRIEND, "rave_ziomek", kind_tag, 4.2, BUBBLE, 2.2)

