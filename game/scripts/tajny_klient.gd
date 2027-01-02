extends "res://scripts/activity.gd"
## **"Tajny klient"** (F 2026-11-26; plan doc "First 10 minutes: Tajny klient"): the opening
## mission that replaces the first-ten-minutes guide on a fresh save; on for everyone since story PR 2
## (settings.gd `tajny`; DEV → "Tajny klient" turns it off, --tajny forces it in a `--nosave` run).
##
## Phase 1, the playable slice in 3D and cards:
##   1. BUY. 25-35 s into the first drive Kebabulo (once Mrozulo; F renamed him, the ids
##      stay `mrozulo`) phones: be his secret customer at KEBAB U KEMALA, the new kebab on Aleje
##      Jerozolimskie. Turned down, his invitation stays in STORY. Taken: the sting (the banner
##      TAJNY KLIENT, the start sound, a buzz), 50 zł on BLIP for the kebab, the arrow to the shop.
##      Stopping at the door opens the 2D stand at once (P08 2026-12-12: no WEJDŹ card, Kemal's own
##      hello is the greeting) (phase 2: kebab_stand.gd's rules, kebab_stand_ui.gd's
##      view, the city's 3D off): the dish, the sauce, "Dla kogo?" (for me / for a mate with a
##      camera: the cover blown, the KEBAB DLA KAMERY badge and Kemal's VIP kebab), Kemal builds
##      it, the player pours the sauce (dry, just right or on the jacket: it shows in the grade).
##   2. TASTE. To the Palm at Rondo de Gaulle'a while it's warm; on the way DŻEMINI KEBAB's AI
##      agent offers 100 zł on COTAM to say it was bad (take it: the money and the SPRZEDAWCZYK
##      badge; show it to the camera: Kebabulo roasts DŻEMINI). Kebabulo is never bribed. At the
##      Palm the tasting is Zbyszek's livestream (phase 3: palm_tasting.gd's beats,
##      palm_tasting_ui.gd's pixel view, the city's 3D off): he bites, chews in close-up, MLASK,
##      then his verdict (F's phrases: "ale dobry", "buła taka nie za sucha", "jak z Berlina"),
##      the drumroll and the grade from the player's own run (the dish, how warm it came, the
##      bumps, the pour), an 11/10 for a perfect one, and the RECENZJA card.
##   3. PAYOFF. Back to the shop in his helicopter, he and the player together (F 2026-12-26: both ways there
##      by car, home by air; first_flight.gd, `_go_home`). A replay keeps the way home it had before, "Kto
##      pierwszy pod Kemalem, ten przykleja!": the race against his
##      Porsza on the race session (race_session.gd: one racer, his own racer profile, ladder.gd
##      KEBABULO_RACER; the finish across both carriageways, `race_finish`). At the
##      door SZYBA, the 2D payoff (Fable's critique 2026-11-26: kemal_window.gd's beats,
##      kemal_window_ui.gd's view, the city's 3D off): Kemal's window from the pavement, the
##      winner's hand slaps the round MLASK sticker on the glass (one tap; the high five when
##      Kebabulo won), the street queues at the door, Kemal cries, and PARAGON, the receipt (the
##      order, the grade, +120 zł, +30 respect, the badges, the leak line). After it, for good, the
##      queue at Kemal's door in the city (crowds.gd `kemal_mlask`, the save's `keep` KEEP), the
##      sticker on the 3D window, KEBAB FM's line and CO DALEJ?: the three featured quests (F 11:52:
##      the night meet, Rave na Smolnej, TESŁO) and a button to the QUESTS screen.
## Everyone gets the way home, the sticker and the queue; the choices give badges (Fable's director
## pass: no bad endings).
##
## Chapter saves in the save's [intro] (STAGE_KEY: 1 taken, 2 bought, 3 done; the order's picks
## beside it): a session that ends mid-chapter (the app closed) resumes at its chapter by itself at
## the next launch's first free moment, no call and nobody else's call first (`resume_due`,
## F 2026-12-03); a run dropped with the ✕ keeps manual access. The
## HELI chip stays hidden until the payoff (F: the phone and the helicopter come after the first
## quest). Every beat reaches the stats as a `guide_beat` ("tk_*", `beat`).
##
## Words: dialogue.json group "tajny_klient" (one line per tag). Times: pacing.json "tajny".
## Add-ons: Dialogue Manager not used (a straight line of cards with two-way picks, the kit's
## cards hold it; the stand's order is the stand's own phases; the tasting has no replies, a tap
## each, so palm_tasting.gd's beats hold it), Beehave not used.

signal beat(id: String, how: String, at: float)
signal opening_skipped
## The player put his call off with a button (first10.gd then offers two things to do close by).
signal put_off

const CollideRules := preload("res://scripts/collide_rules.gd")
const Crowds := preload("res://scripts/crowds.gd")
const TrendJob := preload("res://scripts/trend_job.gd")
const StreetMeet := preload("res://scripts/street_meet.gd")
const RaceSession := preload("res://scripts/race_session.gd")
const FirstFlight := preload("res://scripts/first_flight.gd")
const RaceCuts := preload("res://scripts/race_cuts.gd")
const RacePlanner := preload("res://scripts/race_planner.gd")
const Ladder := preload("res://scripts/ladder.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const Messages := preload("res://scripts/messages.gd")
const Lang := preload("res://scripts/lang.gd")
const Models := preload("res://scripts/models.gd")
const Traffic := preload("res://scripts/traffic.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const KebabStand := preload("res://scripts/kebab_stand.gd")
const KebabStandUi := preload("res://scripts/kebab_stand_ui.gd")
## The two pixel scenes, each loaded as it first opens, not with the game: check_load_memory.gd.
const PALM_UI := "res://scripts/palm_tasting_ui.gd"
## The test version (DEV → "Degustacja 2.0", settings.gd `tasting2`), loaded only when it is on.
const PALM_UI2 := "res://scripts/palm_tasting2_ui.gd"
const WINDOW_UI := "res://scripts/kemal_window_ui.gd"
const Wallet := preload("res://scripts/wallet.gd")

const SITE := Crowds.KEMAL_ID
const KEEP := "kemal_mlask"
## The save's [intro] keys (ints): the chapter reached and the order's picks.
const STAGE_KEY := StoryArc.TAJNY_KEY
const DISH_KEY := "tajny_dish"
const SAUCE_KEY := "tajny_sauce"
const CAM_KEY := "tajny_cam"
const BRIBE_KEY := "tajny_bribe"
const ADVANCE_USED := "tajny_advance_used"
const BRIBE_USED := "tajny_bribe_used"
const POUR_KEY := "tajny_pour"
## The pour's verdicts as the save keeps them (POUR_KEY).
const POURS := ["good", "dry", "jacket"]
enum Saved {NONE, TAKEN, BOUGHT, DONE = StoryArc.TAJNY_DONE}
## Astra critique #2/#3/#4/#13 (2026-12-04), the chapter's own save, each written at the moment it
## changes and with the money in the same write:
## - OWED_KEY: this save owes the opening (written at the first launch that finds it due). Before, "due"
##   was guessed from an empty wallet, so 50 zł from First Steps or a mermaid before the player answered
##   Kebabulo lost the opening for good while STORY still showed chapter 1 open.
## - CP_KEY: how far a bought run got (CP_TASTED: the tasting done, GRADE_KEY its grade x10;
##   CP_RACED: the race back done, WON_KEY who won). A closed app resumes there, not at the Palm.
##   The payoff (the sticker, the pay, DONE) is one write before CO DALEJ shows (`_window_done`).
const OWED_KEY := "tajny_owed"
const WIN_CALL_KEY := "tajny_win_call"
const DRIVE_TREAT_KEY := "tajny_drive_treat"
const DRIVE_TREAT_OWNER := &"just_drive"
const INVITATION_KEY := "tajny_invitation"
const CP_KEY := "tajny_cp"
const GRADE_KEY := "tajny_grade"
const WON_KEY := StoryArc.TAJNY_WON
enum Cp {BOUGHT, TASTED, RACED}
## The legacy refusal count and the first explicit refusal in a new career.
const NO_KEY := StoryArc.TAJNY_NO
const NO_FREE := 1
## The longest the other callers wait for Kebabulo in one session (s of play).
const HOLD_MAX := 600.0

const WORDS := "tajny_klient"
const COLOUR := Color("#ff7a2a")
const DARK := Color("#7a2a08")
const COTAM_COLOUR := Color("#2fd36b")
const PALM := Vector2(-213.9, 238.5)
## Where the meeting's kerb is looked for round the Palm (the roundabout's own lanes are not a
## place to park): up each street from the roundabout, PALM_REACH m away, near first (Fable's
## critique: at 70 m the stop could be out of sight of the Palm), and a kerb of two lanes or more
## before any one-lane kerb, so the race back's grid is side by side.
const PALM_DIRS := [Vector2(0, -1), Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0.7071, -0.7071), Vector2(-0.7071, 0.7071)]
const PALM_REACH := [40.0, 55.0, 70.0]
## The roundabout itself: a kerb nearer the Palm than this is on its ring road.
const PALM_CLEAR := 25.0
## The Palm's own area: stopping within this of it (on its island) arrives as well as the kerb ring.
const PALM_AREA_R := ARRIVE_R
## The race back's own road (fun-drives sprint lane A, F 2026-12-10: the drive to the Palm and the
## race back were the same 1.5 km of Aleje Jerozolimskie twice). The race may go through one
## checkpoint, HOME_VIA, a junction on Plac Trzech Krzyży: south down Nowy Świat round the church,
## Bracka, Nowogrodzka and Marszałkowska, and only the last stretch on the Aleje. `way_home` takes it
## when its road is at most HOME_LONGER times the direct one and repeats fewer metres of the drive
## there (a road point within REPEAT_R m of the outbound road counts as repeated); otherwise the race
## is the direct one, as before. Both cars drive the same course (RaceSession legs: the checkpoint,
## then the finish), shortcuts inside each leg stay open, and the player's checkpoint counts within
## VIA_R m of it (both sides of the church's island).
const HOME_VIA := Vector2(-203.8, 498.1)
const HOME_LONGER := 1.4
const REPEAT_R := 30.0
const VIA_R := 22.0
## The spacing of the road points `way_home` compares (m).
const ROAD_STEP := 10.0
const PORSZA_SIZE := Vector3(1.85, 1.3, 4.4)
## The race back's start (F 2026-11-26): both cars side by side on the Palm's kerb, 3, 2, 1, START!
## (COUNT_S s; the Porsza held still, the player's car held on the brake until the start).
const COUNT_S := 3.6
## A one-lane kerb: the player's car this far behind the Porsza, in its lane.
const GRID_BEHIND := 7.5
## The countdown's close shot (activity.gd `close_shot`): the view at CLOSE_VIEW of the player's
## height, centred between the two cars (Fable's critique: two specks under a "1"), then out to the
## usual view over CLOSE_EASE s after START (the follow camera's own zoom ease on top).
const CLOSE_VIEW := 0.45
const CLOSE_EASE := 1.0
## Kebabulo's race lines over the Porsza (the bubbles' face panel, his name tag over the car): one
## chat toast from RACE_CHAT_AT s (`race_note`), "the lead is mine" from AHEAD_AT s if he leads,
## the last stretch under NEAR_M m left, a bump when the cars touch closer than BUMP_NEAR m.
const RACE_CHAT_AT := 10.0
const AHEAD_AT := 8.0
const NEAR_M := 250.0
const BUMP_NEAR := 6.0
## The race back's finish reaches the other carriageway of a dual road this near the kerb ring (m,
## centreline to ring; `race_finish`): 2 x FINISH_RADIUS less a carriageway's half, so the whole
## far carriageway is inside the circle.
const FINISH_ACROSS := 26.0
## Arriving: within this many metres of the kerb ring (`_arrived`) and slow; the beacon's ring is drawn
## this big (PT: the ring was StopAssist.RING - 0.5, bigger than the zone that counts). The kerb ring
## itself (`_kerb_near`) already stands on the pavement side of the lane, not in the building.
const ARRIVE_R := 9.0
## Kemal's stop is the race finish's circle, which reaches both carriageways (`shop_stops`).
const SHOP_R := RaceSession.FINISH_RADIUS
## The car's own lane is looked for within this (m) when the two sides are compared.
const SHOP_SNAP := 40.0
## After the counter: the free places tried along Kemal's kerb (m on from the door), and how far
## CarSpot may move one before it is no longer the kerb lane.
const KERB_TRIES := [0.0, 8.0, 16.0, -8.0]
const KERB_SLIP := 1.0
## A car by the ring already going the street's way (the cosine) is left as the player parked it; the
## one the helicopter brought back stands across the lanes.
const KERB_ALONG := 0.7
const STOP_KMH := 12.0
const HOLD := 0.8
## Faster than this the player is driving, and the call's clock counts (km/h).
const MOVING_KMH := 5.0
## Kemal's stand (data/kebab_stand.json "kemal"): its dishes' grade bonuses come from there.
const STAND := "kemal"
## A bump at this speed or more shakes the bag (m/s).
const BUMP_SPEED := 5.0
const ADVANCE := 50
const BRIBE := 100
const PAY := 120
const RESPECT := 30

static var CALL_AT: Vector2 = Pacer.span("tajny", "call_at")
## Seconds after the first win ends (first10.gd `first_win_waits`: paid, or the kebab let go) before he
## rings, moving or parked (F's call 1, 10 Dec: "~10 s after the first payout, even if you stop").
static var AFTER_WIN: float = Pacer.num("tajny", "after_win")
static var RING_LIFE: float = Pacer.num("tajny", "ring_life")
## The opened job (five lines, FLY or DRIVE) waits as long as a friend's card on the street (story_quests.gd CARD_LIFE):
## the player has said yes to the call or pressed START, and at 20 s the card went while they read it.
static var OPENED_LIFE: float = Pacer.num("tajny", "opened_life")
static var WARM: float = Pacer.num("tajny", "warm")
static var BRIBE_AT: float = Pacer.num("tajny", "bribe_at")
static var BRIBE_LIFE: float = Pacer.num("tajny", "bribe_life")
static var BANNER: float = Pacer.num("tajny", "banner")

enum Stage {NONE, TO_SHOP, COUNTER, TO_PALM, TASTE, RACE, PAYOFF, TO_RACE, FLIGHT}

var dialogue_node: Node
var graph: LaneGraph
var traffic: Node3D
## The speech bubbles (bubbles.gd): Kebabulo's race lines and the name tag over the Porsza.
var bubbles: Control
var crowds: Node
var storefronts: Node
var jobs: Node
## The QUESTS screen (main.gd, the same as the guide's beta card).
var open_quests: Callable
## The helicopter takes off from the car (story_quests.gd `bind_opening`): LECĘ on the CO DALEJ that opens flight.
var fly_now: Callable
## The CO DALEJ up now has LECĘ as its first button.
var _next_flies := false
var _next_id := ""
## First10 holds the clock until the first win ends and queues the follow-up with its save.
var wait_first: Callable
## When the first win's call rings (s of `_played`; INF: not armed).
var _win_ring_at := INF
## When the opening call was queued (`_played`); a restored call counts from the launch.
var _win_queued_at := 0.0
## The longest the queued opening call holds ordinary orders (`win_call_pending`), seconds of play.
const WIN_HOLD_MAX := 90.0
var _win_free := 0.0
var _receipt_open := false
## Opens the map on its three missions, false when it can't (play_start.gd `first_choice`, set by main.gd).
var choose_on_map := Callable()
## Another mission or none was picked on that map: his next call is the first the player hears of him, no "me again" (this session only).
var _unheard := false
## Kebabulo's minimap dot is up (`_porsza_dot`).
var _dot_on := false
## On for this run (the DEV setting or --tajny); `active`: and the save has the mission ahead.
var on := false
var active := false
var chapter_advanced: Callable
## --tajny: the call 2 s in; --tajny=palm / =race: straight to the tasting / the race.
var test_jump := ""

var stage := Stage.NONE
var step := ""
var saved := Saved.NONE
var dish := 0
var sauce := 0
var cam := false
## 0 no message (yet), 1 taken, 2 shown to the camera, 3 ignored.
var bribe := 0
## The sauce's pour at the stand: "good", "dry" or "jacket".
var pour := "good"
var grade := 0.0
var bumps := 0
var won := false
var declines: int:
	get: return int(wallet.intro.get(NO_KEY, 0)) if wallet != null else 0
## How far a bought run got (CP_KEY): a resume skips what is done.
var cp := Cp.BOUGHT
## A chapter taken in an earlier session and not finished (`resumes`): it starts again by itself
## at the first free moment of this one, no call (F 2026-12-03: the app closed mid-mission, the next
## launch showed no mission and no phone, and Wiktor's cinema call rang first). Until then every
## other caller waits (`holds_opening`). `resume_due` is activity.gd's (the chapters' own resume).
var _free_t := 0.0

var _world: Node3D
var _rng := RandomNumberGenerator.new()
var _played := 0.0
## Seconds driven while free (the call's clock, `_idle_tick`).
var _drove := 0.0
var _due := INF
var _hold_t := 0.0
var _stage_t := 0.0
var _bag_t := 0.0
var _shop_kerb := {}
var _shop_other := Vector2.INF
var _palm_kerb := {}
var _porsza: Node3D
var _porsza_d = null
var _race: RaceSession
var _racer: RaceSession.Racer
var _race_dist := PackedFloat32Array()
## The race's finish: the middle of its circle (`race_finish`), and the shortcuts (loaded once).
var _race_goal := Vector3.ZERO
## The race back's checkpoint (`way_home`): its graph node (-1: the direct race), its ground point,
## and whether the player has driven through it.
var _via := -1
var _via_at := Vector3.INF
var _via_passed := false
var _planner: RacePlanner
var _cuts: RaceCuts
var _race_t := 0.0
## The countdown before the race back (COUNT_S down to 0, then the start); 0 while racing.
var _count := 0.0
var _count_said := 0
## Kebabulo's race lines said in this race (each once), the player's place last frame, the chat line.
var _race_said := {}
var _place_was := 0
var _race_chat: Array = []
## The race's one-time toasts already shown (`_race_notes`).
var _race_noted := {}
## Puts the car at (position, yaw) at once, the camera cut too (main.gd `_place_car`, set after
## the join, as street_meet.gd's).
var place_car: Callable
## free_spot(at, yaw): the nearest free place for the car, or INF.
var free_spot: Callable
## The flight home to Kemal's (F 2026-12-26, first_flight.gd): the helicopter, how it takes off
## (GameCtx.take_off: nothing is unlocked), the guide, and how many of its lines are said.
var heli: Node3D
var take_off: Callable
var step_down: Callable
var _flight := FirstFlight.new()
var _fly_said := 0
var _rank_t := 0.0
var _sticker: MeshInstance3D
var _stand_ui: KebabStandUi
var _palm_ui: Node  ## palm_tasting2_ui.gd, or the original tasting in DEV
## () -> bool: settings.gd `tasting2`.
var tasting2 := Callable()
## First10 holds the normal call during its choice and the hunt it starts.
var first_choice_pending: Callable
## The alternate next job for players who picked the story first.
var boars_offer: Callable
var boars_reply: Callable
var _boars_button := -1
## DEV's GRAJ is playing the test version on its own: nothing of the story moves.
var _trying := false
var _window_ui: Node  ## kemal_window_ui.gd
var _city_drawn: Callable
var _hud_was := true
var _banner_t := 0.0


# --- the wiring -----------------------------------------------------------------------------------

func install(ctx: GameCtx) -> bool:
	var flag: String = ctx.flags.tajny_flag
	var setting_on: bool = ctx.settings != null and bool(ctx.settings.get("tajny"))
	if flag == "0" or ctx.graph == null or ctx.traffic == null or ctx.crowds == null:
		return false
	super(ctx)
	name = "TajnyKlient"
	# Production careers keep their opening even if a development setting survived New Game.
	on = flag != "" or (wallet != null and wallet.intro.has(StoryArc.OPENING_RULES)) \
			or (setting_on and bool(ctx.settings.get("persistent")))
	test_jump = flag if flag in ["palm", "race"] else ""
	dialogue_node = ctx.dialogue
	graph = ctx.graph as LaneGraph
	traffic = ctx.traffic
	crowds = ctx.crowds
	bubbles = ctx.bubbles
	storefronts = ctx.storefronts
	jobs = ctx.jobs
	car = ctx.car
	heli = ctx.heli
	take_off = ctx.take_off
	step_down = ctx.step_down
	vehicle = ctx.vehicle
	_city_drawn = ctx.city_drawn
	log_on = flag != ""
	autopilot = ctx.flags.autopilot
	return true


func setup(world: Node3D) -> void:
	tag = "tajny klient"
	colour = COLOUR
	dark = DARK
	rescue_calls = RescueCalls.HOLD  # the opening holds the rescue line and lets it go on after
	card_life = RING_LIFE
	opened_life = OPENED_LIFE
	first_call = INF  # its own call clock (`_idle_tick`)
	super.setup(world)
	_world = world
	_rng.randomize()
	saved = _saved()
	if on:
		mark_owed(wallet)
	active = on and is_due(wallet)
	resume_due = active and resumes(saved)
	if wallet != null and bool(wallet.keep.get(KEEP, false)) and crowds != null:
		crowds.kemal_mlask()
	if active:
		_load_run()
		_due = _rng.randf_range(CALL_AT.x, CALL_AT.y) if saved == Saved.NONE else CALL_AT.x * 0.5
		if saved == Saved.NONE and wallet.keep.has(WIN_CALL_KEY):
			_win_ring_at = AFTER_WIN
			var elapsed: Variant = wallet.keep[WIN_CALL_KEY]
			if (elapsed is float or elapsed is int) and is_finite(float(elapsed)):
				_win_free = clampf(float(elapsed), 0.0, AFTER_WIN)
		_restore_invitation()
		# Explicit legacy fixtures still use the first-success unlock.
		if hud != null and hud.has_method("set_vehicle_shown") and wallet != null \
				and not wallet.intro.has(StoryArc.OPENING_RULES) and not Wallet.first_success(wallet):
			hud.set_vehicle_shown(false)
	if car != null and car.has_signal("impact"):
		car.impact.connect(_on_impact)
	if car != null and car.has_signal("bump_pressure"):
		car.bump_pressure.connect(_on_bump_pressure)
	_porsza = Node3D.new()
	_porsza.name = "KebabuloPorsza"
	var mi := MeshInstance3D.new()
	if traffic is Traffic:
		traffic.bind_body_detail(mi, func(rich: bool) -> ArrayMesh: return StreetMeet.car_mesh("porsze", rich))
	else:
		mi.mesh = StreetMeet.car_mesh("porsze")
	mi.material_override = Models.material()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_porsza.add_child(mi)
	_porsza.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_porsza.visible = false
	world.add_child(_porsza)
	_log("%s, saved chapter %d, call in %.0f s" % ["on" if active else ("on, done" if on else "off"), saved, _due])


## The run so far from the save: the order's picks and the checkpoint (`_begin` resumes there).
func _load_run() -> void:
	dish = int(wallet.intro.get(DISH_KEY, 0))
	sauce = int(wallet.intro.get(SAUCE_KEY, 0))
	cam = int(wallet.intro.get(CAM_KEY, 0)) == 1
	bribe = int(wallet.intro.get(BRIBE_KEY, 0))
	pour = POURS[clampi(int(wallet.intro.get(POUR_KEY, 0)), 0, POURS.size() - 1)]
	cp = clampi(int(wallet.intro.get(CP_KEY, 0)), Cp.BOUGHT, Cp.RACED) as Cp
	grade = float(wallet.intro.get(GRADE_KEY, 0)) / 10.0
	won = int(wallet.intro.get(WON_KEY, 0)) == 1


func joined(ctx: GameCtx) -> void:
	if ctx.soft_things != null:
		ctx.soft_things.connect(&"player_smash", _on_soft_smash)
	if ctx.traffic != null and ctx.traffic.has_signal("bike_hit"):
		ctx.traffic.connect(&"bike_hit", _on_bike_hit)
	if not active:
		return
	if test_jump == "palm" or test_jump == "race":
		get_tree().create_timer(2.0).timeout.connect(func() -> void: _jump(test_jump))
	elif log_on:
		_due = 2.0


## Kebabulo has had his answer on this save (story PR 2): the call was taken (a saved stage), turned
## down NO_FREE times, or the opening is not due at all (done, or an older save). Until then the
## other callers wait (`holds_opening`).
static func answered_once(w: Node) -> bool:
	if w == null:
		return true
	return int(w.intro.get(STAGE_KEY, 0)) > Saved.NONE or int(w.intro.get(NO_KEY, 0)) >= NO_FREE or not is_due(w)


## Once shown, the opening releases priority even when the player leaves it for later.
func holds_opening() -> bool:
	return active and (resume_due or (not StoryArc.presented(wallet.intro, StoryArc.TAJNY_KEY) and (
			wallet.intro.has(StoryArc.OPENING_RULES) or holding(answered_once(wallet), _played))))


func invitation_id() -> String:
	return StoryArc.TAJNY_KEY


## Old unresolved cards and old retry entitlements become manual access.
func _restore_invitation() -> void:
	var state: Variant = wallet.keep.get(INVITATION_KEY, {})
	if wallet.keep.has(INVITATION_KEY) and not _valid_invitation(state):
		wallet.keep_unset(INVITATION_KEY)
		state = {}
	if declines > 0 or not state.is_empty():
		wallet.hold_save()
		StoryArc.present(wallet, StoryArc.TAJNY_KEY)
		var missed := float(state.get("missed_at", 0.0))
		if missed > 0.0 and not bool(state.get("unresolved", false)) and not wallet.keep.has(StoryArc.MISSED_KEY):
			wallet.keep_set(StoryArc.MISSED_KEY, {"id": StoryArc.TAJNY_KEY, "at": missed})
		wallet.keep_unset(INVITATION_KEY)
		_clear_win_call()
		wallet.release_save()


## Reject invalid stored records before a driving tick can update their remaining time.
static func _valid_invitation(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	for field: String in ["remaining", "missed_at"]:
		var seconds: Variant = value.get(field)
		if not (seconds is int or seconds is float) or not is_finite(float(seconds)):
			return false
	for field: String in ["spent", "released", "unresolved"]:
		if not (value.get(field) is bool):
			return false
	var remaining := float(value["remaining"])
	return (remaining == -1.0 or remaining >= 0.0) and float(value["missed_at"]) >= 0.0


## Refusal history remains readable for old saves.
static func calls_stopped(intro: Dictionary) -> bool:
	return StoryArc.presented(intro, StoryArc.TAJNY_KEY) or int(intro.get(NO_KEY, 0)) > 0


## The hold's rule (pure, for the check): not answered and under HOLD_MAX s of play.
static func holding(answered: bool, played_s: float) -> bool:
	return not answered and played_s < HOLD_MAX


## The mission is ahead on this save: not done, and owed (OWED_KEY, or Kebabulo already rang:
## NO_KEY), taken (STAGE_KEY), or a fresh save (the guide's own rule: nothing earned yet). Money
## earned after the save owes it never takes it away (Astra critique #2).
static func is_due(w: Node) -> bool:
	if w == null:
		return false
	var st := int(w.intro.get(STAGE_KEY, 0))
	if st >= Saved.DONE or StoryArc.is_skipped(StoryArc.TAJNY_KEY, w.intro):
		return false
	if st > Saved.NONE or w.intro.has(OWED_KEY) or w.intro.has(NO_KEY):
		return true
	return fresh(w)


## A save the opening is still ahead on: STORY counts chapter 1 open (story_arc.gd `is_done`: no done
## mark, no guide end, no job; one rule for both owners). Until 2026-12-07 this also asked for 0 zł and no
## rival, so a save with First Steps or mermaid money and no job (from before the owed mark, #1335)
## showed chapter 1 open while Kebabulo never rang and its STORY button did nothing (Astra bug hunt
## 2026-12-07, S1-4). Money is not play: a job or the guide's end is.
static func fresh(w: Node) -> bool:
	return not StoryArc.is_cleared(StoryArc.TAJNY_KEY, w.intro, w.jobs)


## The first launch that finds the opening due on a fresh save writes that it is owed (saved at
## once), so nothing earned later can make it vanish. True when it wrote.
static func mark_owed(w: Node) -> bool:
	if w == null or w.intro.has(OWED_KEY) or int(w.intro.get(STAGE_KEY, 0)) > Saved.NONE or not fresh(w):
		return false
	w.intro[OWED_KEY] = 1
	w.save()
	return true


## The save stands mid-mission (taken or bought, not done): the next launch picks it up by itself.
static func resumes(st: int) -> bool:
	return st > Saved.NONE and st < Saved.DONE


## The 50 zł advance is paid once per save, at the first yes (a resume or a yes after the ✕ is not
## paid again).
static func pays_advance(st_before: int) -> bool:
	return st_before == Saved.NONE


func _saved() -> Saved:
	return int(wallet.intro.get(STAGE_KEY, 0)) as Saved if wallet != null else Saved.NONE


func _save(st: Saved) -> void:
	saved = st
	if wallet == null:
		return
	_put_run()
	wallet.save()


## The run's keys into the save's `intro` in one write (not saved here: the caller's write carries
## them, so a choice and its money land in the same save).
func _put_run(overrides := {}) -> void:
	if replay_run:
		return
	var facts := {STAGE_KEY: int(saved), DISH_KEY: dish, SAUCE_KEY: sauce, CAM_KEY: 1 if cam else 0, BRIBE_KEY: bribe,
			POUR_KEY: maxi(0, POURS.find(pour)), CP_KEY: int(cp), GRADE_KEY: roundi(grade * 10.0), WON_KEY: 1 if won else 0}
	facts.merge(overrides, true)
	wallet.stage_intro(facts)


## A checkpoint inside the bought chapter, saved now.
func _save_cp(at: Cp) -> void:
	cp = at
	_save(saved)


## A line of the group by its tag: [Polish, English] (["", ""] and a warning when it is missing).
func w(t: String) -> Array:
	var l: Array = dialogue_node.line(WORDS, t, true) if dialogue_node != null else []
	if l.size() < 2:
		push_warning("tajny_klient.gd: no line '%s'" % t)
		return ["", ""]
	return [str(l[0]), str(l[1])]


## A card button from a line: "PL|EN".
func _b(t: String) -> String:
	var l := w(t)
	return "%s|%s" % [l[0], l[1]]


func _beat(id: String, how := "") -> void:
	beat.emit("tk_" + id, how, _played)
	_log("beat %s %s at %.1f s" % [id, how, _played])


# --- the call -------------------------------------------------------------------------------------

func _tick(dt: float) -> void:
	_played += dt
	if _banner_t > 0.0:
		_banner_t -= dt
		if _banner_t <= 0.0:
			hud.hide_banner()
	if wallet != null and bool(wallet.keep.get(KEEP, false)) and _sticker == null and int(_played * 2.0) != int((_played - dt) * 2.0):
		_place_sticker()


## Its own call clock: Kebabulo rings once the player has driven `_due` s (free and moving, so not
## on the title, the loading or a parked car). One invitation through the
## director's gate and turn (`_ring_turn`). Twice a second.
func _idle_tick(dt: float) -> void:
	if not active or int(_played * 2.0) == int((_played - dt) * 2.0):
		return
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false]
	if bool(v[2]):
		return  # not in the air: the secret customer drives
	if not resume_due and (calls_stopped(wallet.intro) or win_call_tick()):
		return
	if not free_now.call():
		_free_t = 0.0
		return
	if resume_due:
		_opening_resume()
		return
	if float(v[1]) > MOVING_KMH or log_on:
		_drove += 0.5
	if _drove < _due:
		return
	if _ring_turn(""):
		ring()


## Include the pending invitation in the first win’s write.
func queue_win_call(receipt_open := false) -> void:
	if wallet == null or not active or not idle() or saved != Saved.NONE or calls_stopped(wallet.intro):
		return
	wallet.keep_set(WIN_CALL_KEY, 0.0)
	_win_queued_at = _played
	_win_ring_at = _played + AFTER_WIN
	_win_free = 0.0
	_receipt_open = receipt_open


## The first receipt hands off its reading slot before the opening call starts counting.
func first_receipt_closed() -> void:
	if _receipt_open:
		_receipt_open = false
		_win_queued_at = _played
		_win_ring_at = _played + AFTER_WIN


## What the first receipt leads to (jobs.gd `opening_offer`; F 2026-12-26: on build 23 nobody who missed his call
## reached minute ten): the map with three missions, his the big poster. {"quote", "line": [pl, en], "buttons",
## "life"}, or {} when his call isn't owed or the chapter can't start now, and then the receipt stays plain and he rings.
## `closing`: the job whose receipt it is. The pay and the owed call are saved before this is asked.
func receipt_offer(closing: Object) -> Dictionary:
	if not active or not idle() or saved != Saved.NONE or _win_ring_at == INF or calls_stopped(wallet.intro) \
			or not choose_on_map.is_valid() or not handoff_ready.is_valid() or not bool(handoff_ready.call(StoryArc.TAJNY_KEY, closing)):
		return {}
	_beat("receipt", "shown")
	return {"quote": w("receipt_saved"), "line": w("receipt_map"), "life": RING_LIFE, "buttons": PackedStringArray([_b("btn_choose")])}


## The receipt's end, once its job is over: its button, or a player who just stood there, opens the map
## (`choose_on_map`). One who drove off has chosen the road: he rings ten seconds later, as he always did.
func receipt_answer(index: int) -> void:
	if index < 0 and car != null and car.vel.length() * 3.6 > MOVING_KMH:
		_beat("receipt", "expired")
	else:
		_beat("receipt", "map" if bool(choose_on_map.call()) else "blocked")


## That map is closed. His START has his offer up by now and used the owed call; another mission, or the map closed for
## a free drive, is the "later" of his call: he rings once more after a while.
func map_closed() -> void:
	if not idle() or _win_ring_at == INF:
		return
	_beat("receipt", "later")
	wallet.hold_save()
	_unheard = true
	_present_like_ring()
	_due = INF
	_clear_win_call()
	wallet.release_save()


## "Just drive" on the first choice (first10.gd): his offer was on that screen, so the drive is the player's. He rings
## once, a while later, the orders and the rides stop waiting for him, and the street shows its best scene first.
func drive_picked() -> void:
	if not idle() or _win_ring_at == INF:
		return
	wallet.hold_save()
	map_closed()
	var key := StoryArc.RERING_KEY + StoryArc.TAJNY_KEY
	var state: Variant = wallet.keep.get(key)
	if state is Dictionary:
		wallet.keep_set(key, {"left": state.left, "n": int(Pacer.num("story", "rering_max")) - 1})
	wallet.keep_set(DRIVE_TREAT_KEY, true)
	wallet.release_save()
	if is_inside_tree():
		get_tree().call_group("street_scenes", "promise", TREAT, Callable(), DRIVE_TREAT_OWNER)


## What the ring's showing writes (story_quests.gd `_ring_shown`): presented, and his call back is armed.
func _present_like_ring() -> void:
	if story_ring_shown.is_valid():
		story_ring_shown.call(self)
	else:
		StoryArc.present(wallet, StoryArc.TAJNY_KEY)


## While the first win or its follow-up holds the clock, no other clock counts.
func win_call_tick() -> bool:
	if wait_first.is_valid() and bool(wait_first.call()):
		return true
	if _win_ring_at == INF or calls_stopped(wallet.intro):
		return false
	if _receipt_open or (first_choice_pending.is_valid() and bool(first_choice_pending.call())):
		return true
	# Use the start gate; the usual offer pacing includes a longer quiet period. A GŁODNO order taken
	# from the phone does not hold this call: the stands wait for it (`win_call_pending`), so an order
	# that held it back left the player at a silent stand (review 2026-12-21, OP21-B2). To the HUD that
	# order is a quest (main.gd `quest_on`), so the gate hears that it is the only one: `start_blocker`
	# has refused every real run by then. The way to a mission the player took does hold it (`road_held`).
	if str(start_blocker.call()) != "" or bool(road_held.call()) \
			or not bool(auto_admitted.call()) or not _ring_gate(bool(order_holds_offers.call())):
		return true
	if wallet.intro.has(StoryArc.OPENING_RULES):
		_win_free += 0.5
		if _win_free < AFTER_WIN:
			wallet.keep_progress(WIN_CALL_KEY, _win_free)
			return true
	elif _played < _win_ring_at:
		return true
	ring()
	return true


## Save the presentation and consume the first win's pending call in the same write.
func offer_step(at: String, decision: String, source: String) -> void:
	var presenting := wallet != null and decision == "shown" and at in ["ring", "offer"]
	if presenting:
		wallet.hold_save()
	super.offer_step(at, decision, source)
	if presenting and _offered_phase == at:
		if at == "ring":
			var how := "after_win" if _win_ring_at != INF else ""
			match call_origin:
				CallOrigin.RETRY:
					how = "retry"
				CallOrigin.PLAYER:
					how = "list"
			_beat("call", how)
		_due = INF
		_clear_win_call()
	if presenting:
		wallet.release_save()


func rings_for(story: String) -> bool:
	return active and saved < Saved.DONE and story in ["", StoryArc.TAJNY_KEY]


## A callback shares the saved invitation lifecycle and is available from the ground.
func ring_again(story: String) -> bool:
	return rings_for(story) and ring()


## The opening call is owed and has not rung yet, for at most WIN_HOLD_MAX s of play since it was
## queued: jobs.gd `call_first` holds ordinary orders meanwhile (F 21 Dec: a long delivery taken
## before the call pushed Kebabulo back by minutes). The cap keeps a call that cannot be admitted
## (chase, race, flight) from holding the stands for good.
func win_call_pending() -> bool:
	return active and _win_ring_at != INF and wallet != null and not calls_stopped(wallet.intro) \
			and _played - _win_queued_at < WIN_HOLD_MAX


func _clear_win_call() -> void:
	_win_ring_at = INF
	if wallet != null and wallet.keep.has(WIN_CALL_KEY):
		wallet.keep_set(WIN_CALL_KEY, null)


## The phone inbox uses the same ground-only ring as an automatic call.
func ring() -> bool:
	return not (vehicle.is_valid() and bool(vehicle.call()[2])) and super.ring()


## QUESTS' chapter 1 row (Astra critique #2/#12): Kebabulo rings now while the opening is ahead
## (a chapter left mid-way resumes at once instead). False when it is done or something is on.
func call_now() -> bool:
	if not active or phase != Phase.IDLE or (vehicle.is_valid() and bool(vehicle.call()[2])):
		return false
	if resume_due:
		_free_t = RESUME_SETTLE
		_opening_resume()
		return phase == Phase.RUN or phase == Phase.OFFER
	return ring()


## The opening is available and has no checkpoint to resume.
func choice_ready() -> bool:
	return active and phase == Phase.IDLE and saved == Saved.NONE


## The delivery choice already has the player's answer. Consume the owed ring with the checkpoint.
func start_from_choice() -> bool:
	if not choice_ready() or str(start_blocker.call()) != "":
		return false
	wallet.hold_save()
	_due = INF
	_clear_win_call()
	intent = "handoff"
	start()
	wallet.release_save()
	_hello_due = phase == Phase.RUN  # the card had no call: he says who he is as the drive starts
	return phase == Phase.RUN


## The hunt's finish hands the next free offer slot to his invite.
func invite_after_boars() -> bool:
	return choice_ready() and str(start_blocker.call()) == "" and _ring_gate(false) and ring()


## CONTINUE on his poster (story_quests.gd `play_now`): the job left in the middle, by QUIT or a closed app, goes on from
## its saved stage as it does by itself after a launch.
func go_on() -> bool:
	if not active or saved == Saved.NONE or phase != Phase.IDLE:
		return false
	resume_due = true
	return call_now()


## Replay setup stays in memory. A restart returns to STORY with spent and earned money intact.
func replay_call() -> bool:
	return ring()


static func retire_checkpoint(intro: Dictionary, keep: Dictionary) -> void:
	if int(intro.get(STAGE_KEY, 0)) >= Saved.TAKEN:
		intro[ADVANCE_USED] = 1
	if int(intro.get(BRIBE_KEY, 0)) == 1:
		intro[BRIBE_USED] = 1
	for key: String in [STAGE_KEY, DISH_KEY, SAUCE_KEY, CAM_KEY, BRIBE_KEY, POUR_KEY, CP_KEY, GRADE_KEY, WON_KEY, OWED_KEY]:
		intro.erase(key)
	keep.erase(WIN_CALL_KEY)
	keep.erase(INVITATION_KEY)


func chapter_skipped() -> void:
	active = false
	resume_due = false
	_win_ring_at = INF
	saved = Saved.NONE
	if phase == Phase.RUN:
		finish("skipped")
	opening_skipped.emit()


## The first-win clock uses ring admission because its delay and offer priority are owned here.
func _call_gate() -> bool:
	return _ring_gate(false)


func _ring_gate(over_order: bool) -> bool:
	return hud == null or not hud.has_method("ring_ok") or bool(hud.ring_ok(over_order))


## The chapter left mid-way resumes once the player has been free RESUME_SETTLE s (twice a second
## from `_idle_tick`): its toast, then the run from its saved chapter (`_begin`), no call, no money.
func _opening_resume() -> void:
	_free_t += 0.5
	if _free_t < RESUME_SETTLE or phase != Phase.IDLE:
		return
	resume_due = false
	_due = INF
	_beat("resumed", str(int(saved)))
	intent = "restore"
	start()
	if hud != null and phase == Phase.RUN:  # "Back to it" only when the run really started
		var l := w("resumed")
		hud.toast(l[0], l[1], Messages.INFO)


## The story chapter this run counts as in the play stats (play_stats.gd). The opening keeps its own
## save and payout (`settle`, wallet `job_paid`), so `run_story` stays "" and the kit's story marks,
## generic resume ring and invite toasts never touch it (Opus review of E4, 2026-12-12).
func stats_chapter() -> String:
	return StoryArc.TAJNY_KEY


func _chapter_words(tag: String) -> Array:
	var words := w(tag)
	var counts := {"chapter": StoryArc.number(StoryArc.TAJNY_KEY), "total": StoryArc.ids().size()}
	return [str(words[0]).format(counts), str(words[1]).format(counts)]


func _call_card() -> Dictionary:
	# LATER, not a refusal (UI critique 2026-12-21: 22 of 35 new players declined the first call).
	return {"who": "Kebabulo", "about": _chapter_words("call_about"),
			"buttons": PackedStringArray(["|".join(w("btn_answer")), "|".join(w("btn_later"))])}


## He rings again after LATER: other words each time (story_quests.gd counts the calls); [] on the first call.
func _asks_again() -> Array:
	if call_origin != CallOrigin.RETRY:
		return []
	var state: Variant = wallet.keep.get(StoryArc.RERING_KEY + StoryArc.TAJNY_KEY)
	if state is Dictionary and int(state.get("n", 0)) > 0:
		return w("ring_last")
	return [] if _unheard else w("ring_again")


## What the chapter earns stands on the call itself (first ten minutes review 2026-12-24: neither card said it).
func _ring_hook(chapter: String) -> Array:
	var hook := super._ring_hook(chapter)
	var again := _asks_again() if chapter == StoryArc.TAJNY_KEY else []
	if not again.is_empty():
		hook = again
	return StoryArc.prepend(hook, w("ring_heli")) if _earns_flight() else hook


## The chapter asked for now would open the helicopter: no promise on a replay or to a save that flies.
func _earns_flight() -> bool:
	return wallet != null and flight_opens(intent == "replay" or replay_run, wallet.intro, wallet.jobs)


## The way home from the Palm is by air: every run of the story but a replay, which keeps the race against
## the Porsza (and --tajny=race, the race's own test). The unlock is untouched: it comes with the chapter.
func flies_home() -> bool:
	return not replay_run and test_jump != "race" and heli is FirstFlight.Heli and take_off.is_valid()


## What START on his poster does (play_now.gd): goes on from a saved stage (0: not begun).
func poster_facts() -> Dictionary:
	return {"stage": int(saved) if active and saved < Saved.DONE else 0}


func _reward() -> Array:
	var pay := InviteCard.words("tajny_heli" if _earns_flight() else "pays")
	return [str(pay[0]) % PAY, str(pay[1]) % PAY]


## His invite: how far a job left in the middle got, and his own words when he asks again after a no.
func _poster() -> Dictionary:
	var p := super._poster()
	if p.is_empty():
		return p
	if intent != "replay" and saved > Saved.NONE and saved < Saved.DONE:
		p["line"] = InviteCard.words("tajny_taken" if saved == Saved.TAKEN else "tajny_bought")
		p["go"] = [InviteCard.words("go_on")]
	else:
		var again := _asks_again()
		if not again.is_empty():
			p["line"] = again
	return p


func _offer_card() -> Dictionary:
	var body := w("offer_body_heli" if _earns_flight() else "offer_body")
	if intent == "replay":
		body = w("offer_body_replay")
	else:
		if saved == Saved.TAKEN:
			body = w("offer_taken")
		elif saved >= Saved.BOUGHT:
			body = w("offer_resume")
		else:
			body = StoryArc.prepend(StoryArc.hook(StoryArc.TAJNY_KEY, "opening", wallet.intro if wallet != null else {}), body)
	return {"title": _chapter_words("offer_title"), "body": body,
			"face": "Kebabulo", "buttons": PackedStringArray([_b("btn_in"), _b("btn_not_now")])}


## Genuine timeout and explicit refusal have separate telemetry.
func _refused(timed_out: bool) -> void:
	if not timed_out and call_origin == CallOrigin.AUTO and wallet != null and declines == 0:
		wallet.intro[NO_KEY] = 1
		wallet.save()
	_record_refusal(timed_out)
	if not timed_out and not replay_run:
		put_off.emit()


func _player_refused(timed_out: bool) -> void:
	_record_refusal(timed_out)


func _record_refusal(timed_out: bool) -> void:
	if not timed_out and hud != null and not replay_run:
		var l := w("in_phone")
		hud.toast(l[0], l[1], Messages.QUEST_LINE)
	_beat("declined", ("missed" if phase == Phase.RING else "expired") if timed_out else "button")


func _ended() -> void:
	if is_inside_tree():
		get_tree().call_group("street_scenes", "cancel_promise", SHOP_TREAT_OWNER)
		get_tree().call_group("street_scenes", "cancel_promise", PALM_TREAT_OWNER)
	_clear_travel_lines()
	_flight_over()
	_close_stand()
	_close_palm()
	_close_window()
	_race_end()
	if _porsza != null and stage != Stage.NONE and end_how != "done":
		_porsza.hide()
	stage = Stage.NONE
	if replay_run:
		saved = _saved()


func _quit_words() -> Array:
	return w("quit")


## Keep the player in the car from the first ring through the run.
func grounded() -> Array:
	return [] if phase == Phase.IDLE else w("grounded")


# --- the run --------------------------------------------------------------------------------------

## Why he needs somebody nobody knows: with a new order only, never when a job goes on.
func _intro_film() -> String:
	return "tajny_intro" if pays_advance(saved) else ""


func _begin() -> void:
	_beat("accepted", str(declines))
	var new_order := replay_run or pays_advance(saved)
	var first: bool = new_order and wallet != null and not wallet.intro.has(ADVANCE_USED) \
			and not StoryArc.is_done(StoryArc.TAJNY_KEY, wallet.intro, wallet.jobs)
	if replay_run:
		saved = Saved.NONE
		step = ""
		dish = 0
		sauce = 0
		cam = false
		bribe = 0
		pour = POURS[0]
		cp = Cp.BOUGHT
		grade = 0.0
		won = false
	if new_order:
		if wallet != null:
			wallet.hold_save()
			wallet.keep_unset(INVITATION_KEY)
		_save(Saved.TAKEN)
		if wallet != null:
			if first:
				wallet.mark_intro(ADVANCE_USED)
				wallet.pay(ADVANCE, 0)
			wallet.release_save()
	_came = ""
	hud.show_banner(_pick("banner"), COLOUR)
	_banner_t = BANNER
	hud.cue("sting")
	Access.buzz(120, 0.9)
	if saved >= Saved.BOUGHT:
		if cp == Cp.RACED:
			_shop_kerb = _kerb_at(SITE)
			_payoff(won)  # the way home is behind: straight to SZYBA and the pay
			return
		if cp == Cp.TASTED and flies_home():
			stage = Stage.TASTE
			_race_call()  # tasted already: his helicopter takes the player from here, no drive back to the Palm
			return
		_to_palm(true)
		return
	if first and wallet != null:
		var a := w("advance")
		hud.toast(a[0], a[1], Messages.INFO)
	_to_shop()


func _to_shop() -> void:
	_shop_kerb = _kerb_at(SITE)
	if _shop_kerb.is_empty():
		push_warning("tajny_klient.gd: no kerb by KEBAB U KEMALA")
		drop(false)
		return
	stage = Stage.TO_SHOP
	_hold_t = 0.0
	var r: Vector3 = _shop_kerb["ring"]
	var here := Vector2(car.global_position.x, car.global_position.z)
	var nose: Vector3 = -car.global_transform.basis.z
	var stops := shop_stops(graph, Vector2(r.x, r.z), int(_shop_kerb["edge"]), float(_shop_kerb["s"]), here, Vector2(nose.x, nose.z))
	var stop := stops[0]
	_shop_other = stops[-1]
	_shop_from = here.distance_to(stop)
	_shop_said = 0
	_dare_reset()
	set_target(stop, false, Vector3.INF, SHOP_R)  # the ring is the zone `_arrived` tests
	_log("to KEBAB U KEMALA: %.0f m, %s" % [_shop_from, "his own kerb" if stop.distance_to(Vector2(r.x, r.z)) < ARRIVE_R else "across the street"])


## Where the drive to Kemal's ends for a car at `from` heading `way`: his own carriageway or, on a dual
## road, the other one level with the shop, whichever is nearer by road. His door is on the far side of
## Aleje Jerozolimskie for a car from the Pawilon, and the way round to it was 600 m past the shop and
## back. [the stop, the same place on the other carriageway]: the arrow, the metres and the route all
## follow one point (target_route.gd), and stopping at either counts. A street with one carriageway has one.
static func shop_stops(g: LaneGraph, ring: Vector2, edge: int, s: float, from: Vector2, way: Vector2) -> PackedVector2Array:
	var across := far_side(g, ring, edge, s)
	if across.is_empty():
		return PackedVector2Array([ring])
	var far := lane_toward(g, across[0], across[1], ring)
	var hit := g.snap(from, SHOP_SNAP, way, true)
	if hit.is_empty():
		hit = g.snap(from, SHOP_SNAP, Vector2.ZERO, true)
	if hit.is_empty() or road_to(g, hit, across[0], across[1]) >= road_to(g, hit, edge, s):
		return PackedVector2Array([ring, far])
	return PackedVector2Array([far, ring])


## Road metres from lane hit `hit` (LaneGraph.snap) to `s` on edge `edge`, INF without a way.
static func road_to(g: LaneGraph, hit: Array, edge: int, s: float) -> float:
	var e: int = hit[0]
	var at: float = hit[2]
	if e == edge and at <= s:
		return s - at
	return g.e_len[e] - at + g.distances_to(g.e_a[edge], INF, false)[g.e_b[e]] + s


# --- the flight home --------------------------------------------------------------------------------

## How the player came home in this session: "air", "race", or "" when the game was closed after it (the save
## holds who won, not how), so his line at the window never thanks a driver for a landing.
var _came := ""

## Where along Kemal's kerb it may come down (m on from the door), the best first.
const FLY_SPOTS := [0.0, 12.0, 24.0, -12.0, -24.0, 40.0]
## Kebabulo's words on the way, at these shares of it: over the Aleje, then the towers by Centralna.
const FLY_LINES := [[0.21, "fly_park"], [0.43, "fly_pigeons"], [0.65, "fly_towers"]]


## Home from the Palm: in his helicopter, or the race when it can't fly or this is a replay.
func _go_home() -> void:
	_clear_travel_lines()
	if not flies_home() or not _to_fly():
		_start_race()


## Off to Kemal's in his helicopter. False when it can't (no kerb): then they race there.
func _to_fly() -> bool:
	_shop_kerb = _kerb_at(SITE)
	if _shop_kerb.is_empty() or not _shop_kerb.has("edge"):
		return false
	var places: Array[Vector3] = []
	for on: float in FLY_SPOTS:
		var at := kerb_pose(graph, int(_shop_kerb["edge"]), float(_shop_kerb["s"]) + on).origin
		if float(heli.top_height.call(at.x, at.z, FirstFlight.Heli.RADIUS)) <= float(heli.ground_height.call(at.x, at.z)) + 1.0:
			places.append(at)
	if places.is_empty():
		return false
	stage = Stage.FLIGHT
	_came = "air"
	step = ""
	_hold_t = 0.0
	_fly_said = 0
	if _porsza != null:
		_porsza.hide()  # he is in the helicopter
	take_off.call()
	_flight.start(heli, places)
	hud.set_guided(true)
	var r: Vector3 = _shop_kerb["ring"]
	set_target(Vector2(r.x, r.z), false, Vector3.INF, SHOP_R)
	_flight_status(heli.global_position)
	var l := w("fly_steer")
	hud.toast(l[0], l[1], Messages.QUEST_LINE)
	_log("flying to KEBAB U KEMALA, %d places to land" % places.size())
	return true


func _fly_tick(dt: float, v: Array) -> void:
	_flight_status(v[0])
	if bool(v[2]):
		if _flight.leg == FirstFlight.Leg.LAND and not heli.landing and _flight.tries >= _flight.spots.size() and step_down.is_valid():
			_flight_over()
			hide_status()
			step_down.call()
			_start_race()
			if stage == Stage.RACE:
				var retry := w("flight_road")
				hud.toast(retry[0], retry[1], Messages.QUEST_LINE)
			return
		if _flight.leg == FirstFlight.Leg.LAND:
			if _fly_said <= FLY_LINES.size() and _travel_say("fly_down", heli):
				_fly_said = FLY_LINES.size() + 1
		elif _fly_said < FLY_LINES.size() and _flight.progress >= float(FLY_LINES[_fly_said][0]):
			if _travel_say(FLY_LINES[_fly_said][1], heli):
				_fly_said += 1
		return
	# Down: main.gd has put the car there. SZYBA opens by itself; nothing asks where the car stands.
	if _flight.flying():
		_beat("fly", "%.0f|%.0f|%.2f|%d" % [_flight.first_touch, _flight.flown_s, _flight.steered_s / maxf(_flight.flown_s, 0.1), _flight.tries])
		_flight_over()
	_hold_t += dt
	if _hold_t >= HOLD:
		_hold_t = 0.0
		_payoff(true)


func _flight_status(at: Vector3) -> void:
	var metres := roundi(Vector2(at.x - _target.x, at.z - _target.z).length())
	var key := "fly_busy" if _flight.leg == FirstFlight.Leg.LAND or not _flight.flying() else "fly_steer"
	flight_status(w("flight_title"), "", "%d m" % metres, w(key), _flight.progress)


## The shared caption director gives the turn and objective instructions their reading time.
## `must`: not an aside but part of the run, so words read a moment ago don't hold it back.
func _travel_say(key: String, anchor: Node3D, must := false) -> bool:
	if bubbles == null or bubbles.panel_busy():
		return false
	var messages: Messages = hud.messages
	if messages.nav_turn_waiting() or messages.pending_dialogue() > 0 or not messages.attention_ok(must):
		return false
	var l := w(key)
	return bubbles.say(anchor, w("kebabulo")[0], l[0], l[1], 3.0, COLOUR)


## The way is over: its lines go, and the street scene it asked for and did not get is not owed to the next drive.
func _clear_travel_lines() -> void:
	if is_inside_tree():
		get_tree().call_group("street_scenes", "promise", [])
	if bubbles != null:
		bubbles.forget(w("kebabulo")[0])
	if hud != null and hud.has_method("dismiss_toast"):
		var key := ""
		match stage:
			Stage.TO_PALM: key = "to_palm"
			Stage.TO_RACE: key = "return_palm"
			Stage.FLIGHT: key = "fly_steer"
		if key != "":
			var line := w(key)
			hud.dismiss_toast(line[0], line[1])


## The guide lets the helicopter go and the pads come back, however the flight ended.
func _flight_over() -> void:
	if _flight.flying():
		_clear_travel_lines()
		_flight.stop()
		if hud != null:
			hud.set_guided(false)


## In the air the arrow and the ring lead to Kemal's.
func flies_to_target() -> bool:
	return stage == Stage.FLIGHT or super()


## The guided flight lands by itself (activities.gd `load_held`).
func load_words() -> Array:
	return w("fly_busy") if phase == Phase.RUN and _flight.flying() else []


## No ✕ in the air: the helicopter is his, and the flight is under a minute.
func _can_abort() -> bool:
	return not _flight.flying() and super()


## Kemal's kerb on the map while the opening is next (story_quests.gd `_gold_at`), found once.
var _gold := Vector2.INF

func gold_spot() -> Vector2:
	if _gold == Vector2.INF and crowds != null and "by_id" in crowds:
		var k := _kerb_at(SITE)
		if not k.is_empty():
			_gold = Vector2((k["ring"] as Vector3).x, (k["ring"] as Vector3).z)
	return _gold


## The kerb in front of a crowd site's door: {"ring": Vector3 on the road, "edge", "s", "heading"}.
func _kerb_at(id: String) -> Dictionary:
	if crowds == null or not crowds.by_id.has(id) or jobs == null:
		return {}
	var site: Dictionary = crowds.sites[crowds.by_id[id]]
	if not site.has("door") or not site.has("out"):
		return {}
	var door: Vector2 = site["door"]
	return _kerb_near(door, door - (site["out"] as Vector2) * 4.0)


func _kerb_near(door: Vector2, toward: Vector2) -> Dictionary:
	var k: Dictionary = jobs._kerb(door, toward, 3.5, [1.4, 2.2, 3.0])
	if k.is_empty():
		return {}
	var p: Vector2 = (k["centre"] as Vector2) + (k["side"] as Vector2) * 2.0
	return {"ring": Vector3(p.x, graph.surface(k["edge"], p), p.y), "edge": k["edge"], "s": k["s"], "heading": k["heading"],
			"side": k["side"]}


func _run_tick(dt: float) -> void:
	_stage_t += dt
	var v: Array = vehicle.call()
	var at: Vector3 = v[0]
	var kmh: float = v[1]
	match stage:
		Stage.FLIGHT:
			_fly_tick(dt, v)
		Stage.TO_SHOP:
			_dare_tick(dt, kmh, v[2])
			_status("st_shop", _target, at, 0.0)
			_dare_lines(Vector2(at.x, at.z).distance_to(Vector2(_target.x, _target.z)))
			if _arrived(dt, at, kmh, v[2], _target, _shop_other, SHOP_R):
				_counter()
		Stage.TO_PALM:
			if jobs == null or not jobs.heat_frozen:
				var before_treat := _bag_t < PALM_TREAT_AT
				_bag_t += dt
				if before_treat and _bag_t >= PALM_TREAT_AT:
					get_tree().call_group("street_scenes", "promise", PALM_TREAT, Callable(), PALM_TREAT_OWNER)
			var r: Vector3 = _palm_kerb["ring"]
			_status("st_palm", r, at, clampf(1.0 - _bag_t / WARM, 0.0, 1.0))
			_palm_said = _drive_lines(PALM_LINES, _palm_said, _palm_from, Vector2(at.x - r.x, at.z - r.z).length())
			if bribe == 0 and _bag_t >= BRIBE_AT and _bribe_available():
				_bribe()
			elif _arrived(dt, at, kmh, v[2], r, PALM):
				_taste()
		Stage.TO_RACE:
			var r: Vector3 = _palm_kerb["ring"]
			_status("return_palm", r, at, 0.0)
			if _arrived(dt, at, kmh, v[2], r, PALM):
				_race_call()
		Stage.RACE:
			_race_tick(dt, at)


## Say the asides at intervals along the leg, with room for the instructions at each end.
const SHOP_LINES := ["way_quiet", "way_queue", "way_sauce", "way_camera"]
const PALM_LINES := ["palm_bag", "palm_guest"]
const TRAVEL_LINE_FROM := 110.0
const TRAVEL_LINE_END := 45.0
var _shop_from := 0.0
var _shop_said := 0
## Taken from the first receipt's choice (`start_from_choice`), with no call before it: his own words come first.
var _hello_due := false
var _palm_from := 0.0
var _palm_said := 0

func _shop_lines(left: float) -> void:
	if _hello_due:
		_hello_due = not _travel_say("way_hello", car, true)
		return
	_shop_said = _drive_lines(SHOP_LINES, _shop_said, _shop_from, left)


func _drive_lines(lines: Array, said: int, from: float, left: float) -> int:
	if said >= lines.size() or from < TRAVEL_LINE_FROM or left < TRAVEL_LINE_END:
		return said
	var at := lerpf(from, TRAVEL_LINE_END, float(said + 1) / (lines.size() + 1))
	return said + 1 if left <= at and _travel_say(lines[said], car) else said


## His dare on the way to Kemal's, the longest quiet drive of the opening: DARE_GOAL m without a hit. He says it once
## the player has driven DARE_AFTER m, only while the way left has room for it (DARE_ROOM, straight line), and his
## saying it starts the count. A knock of BUMP_SPEED
## of the player's own starts the metres again. For fun only: no money, no save, no part in the
## grade, and nothing waits for it.
const DARE_GOAL := 300.0
const DARE_AFTER := 80.0
const DARE_ROOM := 400.0
## How long he may take to remark on a hit before it is old news, and how long the full count stays up (s).
const DARE_KNOCK_LIFE := 4.0
## CO DALEJ stands over half the street: untouched for this long (s) it goes, as if JEŻDŻĘ were pressed.
const NEXT_LIFE := 25.0
const DARE_SHOWN := 5.0
## The sure laugh of this drive, once: a car with a whole pizza (kebab, pieróg) on its roof, asked of the street
## (crash_scenes.gd `promise`) when the dare is won, or this many metres after he said it if it isn't.
const TREAT := ["pizza_car", "kebab_car", "pierog_car"]
const SHOP_TREAT_OWNER := &"tajny_to_shop"
const SHOP_TREAT_FALLBACK := ["three_couriers", "minute_van", "sofa", "delivery"]
const TREAT_AFTER := 400.0
## And one on the way to the Palm, this many seconds in: after the AI's offer that drive had its longest empty minute.
const PALM_TREAT := ["three_couriers", "sofa", "melons", "film_set"]
const PALM_TREAT_OWNER := &"tajny_to_palm"
const PALM_TREAT_AT := 55.0
var _treat_due := false
var _treat_m := 0.0
## Not said yet: `_dare_m` is then the way driven so far.
var _dare_due := false
var _dare := false
var _dare_m := 0.0
var _dare_knocks := 0
var _dare_last_knock := -INF
var _dare_say := ""
var _dare_say_t := 0.0
var _dare_shown := 0.0


func _dare_reset() -> void:
	_dare_due = true
	_dare = false
	_dare_m = 0.0
	_dare_knocks = 0
	_dare_last_knock = -INF
	_dare_say = ""
	_dare_shown = 0.0
	_treat_due = true
	_treat_m = 0.0


func _dare_tick(dt: float, kmh: float, flying: bool) -> void:
	_dare_shown = maxf(0.0, _dare_shown - dt)
	_dare_say_t -= dt
	if _dare_say != "" and (_dare_say_t <= 0.0 or _travel_say(_dare_say, car, true)):
		_dare_say = ""
	var drove := 0.0 if flying else absf(kmh) / 3.6 * dt  # by speed, so a tow or a respawn adds nothing
	if _treat_due and not _dare_due:
		_treat_m += drove
		if not _dare or _treat_m >= TREAT_AFTER:
			_treat_due = false
			get_tree().call_group("street_scenes", "promise", TREAT, _treat_seen, SHOP_TREAT_OWNER, SHOP_TREAT_FALLBACK)
	if flying or not (_dare or _dare_due):
		return
	_dare_m += drove
	if _dare_due or _dare_m < DARE_GOAL:
		return
	_dare = false
	_dare_m = DARE_GOAL
	_dare_shown = DARE_SHOWN
	_dare_say = "dare_won"
	_dare_say_t = INF
	hud.cue("checkpoint")
	_beat("dare", "won|%d" % _dare_knocks)


## He saw it too.
func _treat_seen() -> void:
	if phase == Phase.RUN and stage == Stage.TO_SHOP:
		_dare_say = "way_roof"
		_dare_say_t = DARE_SHOWN


## A knock restarts the metres immediately, with the cues spaced during sustained contact. He remarks on the first one only.
func _dare_knock() -> void:
	if not _dare:
		return
	_dare_m = 0.0
	if _session - _dare_last_knock < 0.35:
		return
	_dare_last_knock = _session
	_dare_knocks += 1
	hud.cue("fail")
	if _dare_knocks == 1:
		_dare_say = "dare_knock"
		_dare_say_t = DARE_KNOCK_LIFE


## The lines on the way with the dare among them: his word on a knock or the win goes before the next aside.
func _dare_lines(left: float) -> void:
	if _dare_say != "":
		return
	_shop_lines(left)
	if _dare_due and not _hello_due and _dare_m >= DARE_AFTER and left >= DARE_ROOM and _travel_say("way_dare", car, true):
		_dare_due = false
		_dare = true
		_dare_m = 0.0


func _status(t: String, goal: Vector3, at: Vector3, heat: float) -> void:
	var m := roundi(Vector2(at.x, at.z).distance_to(Vector2(goal.x, goal.z)))
	var l := w(t)
	var icons := {"heat": heat} if stage == Stage.TO_PALM else {}
	var count := ""
	var fill := heat if stage == Stage.TO_PALM else 0.0
	if stage == Stage.TO_PALM:
		count = _pick("bag_heat").format({"n": roundi(heat * 20.0) * 5})  # what the bar under it measures
	if stage == Stage.TO_SHOP and (_dare or _dare_shown > 0.0):
		count = _pick("dare_count").format({"m": floori(_dare_m)})
		fill = _dare_m / DARE_GOAL
	status(_pick("banner"), count, "%d m" % m, l, fill, Color(0, 0, 0, 0), "", icons)


## PT-73: the map's QUESTS and NEXT use the current driving objective because Tajny replaces the guide.
func quest_objective() -> Array:
	if phase != Phase.RUN or not has_target():
		return []
	match stage:
		Stage.FLIGHT: return w("st_fly")
		Stage.TO_SHOP: return w("st_shop")
		Stage.TO_PALM: return w("st_palm")
		Stage.TO_RACE: return w("return_palm")
		Stage.RACE: return w("race_banner")
	return []


## `landmark`: the goal's own place when it stands on an island across the carriageways (the Palm on
## Rondo de Gaulle'a), or Kemal's other carriageway; stopping within `reach` of it counts as well, so a player
## who drives straight onto the island is not punished. The ring still shows the kerb point.
func _arrived(dt: float, at: Vector3, kmh: float, flying: bool, to: Vector3, landmark := Vector2.INF, reach := ARRIVE_R) -> bool:
	var here := Vector2(at.x, at.z)
	if not flying and kmh < STOP_KMH and (here.distance_squared_to(Vector2(to.x, to.z)) <= reach * reach \
			or (landmark.is_finite() and here.distance_squared_to(landmark) <= reach * reach)):
		_hold_t += dt
	else:
		_hold_t = 0.0
	if _hold_t >= HOLD:
		_hold_t = 0.0
		return true
	return false


# --- chapter 1: the counter -------------------------------------------------------------------------

## The stop at Kemal's door is the way in (P08, 2026-12-12: the WEJDŹ card was a second confirm on a
## stop the player already committed to); Kemal's hello inside the stand is the greeting. Once a stop.
func _counter() -> void:
	if stage == Stage.COUNTER:
		return
	get_tree().call_group("street_scenes", "cancel_promise", SHOP_TREAT_OWNER)
	stage = Stage.COUNTER
	_clear_travel_lines()
	hide_status()
	_beat("shop")
	_open_stand()


## The stop at the door: the 2D stand over everything (the root's viewport, as the pub's pong), the city's 3D off,
## the car held and the HUD away until WYJDŹ.
func _open_stand() -> void:
	step = "stand"
	if _stand_ui == null:
		_stand_ui = KebabStandUi.new()
		_stand_ui.name = "KebabStand"
		var host: Node = hud.get_parent() if hud != null and hud.get_parent() != null else self
		host.add_child(_stand_ui)
		_stand_ui.finished.connect(_stand_done)
	_stand_ui.wire(hud, wallet, autopilot, log_on)
	_stand_ui.pay_order = _commit_stand_order
	_hold_world(true)
	_stand_ui.open(STAND, true)
	_beat("stand")


## The world held while the stand is up, and let go after.
func _hold_world(held: bool) -> void:
	_hud_was = KebabStandUi.hold_world(held, car, hud, _city_drawn, _hud_was)


func _close_stand() -> void:
	if _stand_ui != null and _stand_ui.inside:
		_stand_ui.hide_now()
		_hold_world(false)


## The terminal must write the debit and BOUGHT before the stand can show its paid screen.
func _commit_stand_order(r: Dictionary) -> int:
	if phase != Phase.RUN or stage != Stage.COUNTER:
		return -1
	if wallet == null:
		return 0
	var price := clampi(int(wallet.zl), 0, int(r.get("price", 0)))
	var refusal: String = wallet.commit_shop(price, func() -> void:
		_put_run({STAGE_KEY: int(Saved.BOUGHT), CP_KEY: int(Cp.BOUGHT), DISH_KEY: int(r.get("dish", 0)),
			SAUCE_KEY: int(r.get("sauce", 0)), CAM_KEY: 1 if bool(r.get("cam", false)) else 0,
			POUR_KEY: maxi(0, POURS.find(str(r.get("pour", "good"))))}))
	if refusal != "":
		return -1
	# Paid: a run dropped before WYJDŹ must not write the counter back over it (a second charge).
	saved = Saved.BOUGHT
	cp = Cp.BOUGHT
	dish = int(r.get("dish", 0))
	sauce = int(r.get("sauce", 0))
	cam = bool(r.get("cam", false))
	pour = str(r.get("pour", "good"))
	return price


## WYJDŹ: carry the paid order to the Palm, or leave the run after a refused payment.
func _stand_done(r: Dictionary) -> void:
	_hold_world(false)
	if phase != Phase.RUN or stage != Stage.COUNTER:
		return
	if r.is_empty():
		drop(false)
		return
	dish = int(r.get("dish", 0))
	sauce = int(r.get("sauce", 0))
	cam = bool(r.get("cam", false))
	pour = str(r.get("pour", "good"))
	_beat("order", "cam" if cam else "self")
	_beat("pour", pour)
	cp = Cp.BOUGHT
	saved = Saved.BOUGHT
	_to_kerb()
	_to_palm(false)


## The car waits at Kemal's own kerb, facing the Palm, when the counter closes on a stop made across the
## street: from the far side the way to the Palm is 600 m longer, with the kebab cooling. It is moved
## before the first frame of the city is drawn again, and stays where it is when the kerb is taken.
func _to_kerb() -> void:
	if car == null or not place_car.is_valid() or not free_spot.is_valid() or not _shop_kerb.has("edge"):
		return
	var r: Vector3 = _shop_kerb["ring"]
	var nose := -car.global_transform.basis.z
	var way: Vector2 = graph.direction(int(_shop_kerb["edge"]), float(_shop_kerb["s"]))
	if Vector2(car.global_position.x, car.global_position.z).distance_to(Vector2(r.x, r.z)) <= ARRIVE_R \
			and Vector2(nose.x, nose.z).dot(way) > KERB_ALONG:
		return
	for on: float in KERB_TRIES:
		var pose := kerb_pose(graph, int(_shop_kerb["edge"]), float(_shop_kerb["s"]) + on)
		var spot: Vector3 = free_spot.call(pose.origin, pose.basis.get_euler().y)
		if spot != Vector3.INF and Vector2(spot.x, spot.z).distance_to(Vector2(pose.origin.x, pose.origin.z)) <= KERB_SLIP:
			place_car.call(spot, pose.basis.get_euler().y)
			return
	_log("no free place at Kemal's kerb: the car stays")


## The pose of a car in the kerb lane of `edge` at `s`, going the lane's way.
static func kerb_pose(g: LaneGraph, edge: int, s: float) -> Transform3D:
	var at := clampf(s, g.e_s0[edge], g.e_s1[edge])
	var d := g.direction(edge, at)
	var right := Vector2(-d.y, d.x)
	var p := lane_toward(g, edge, at, g.point_at(edge, at, 0.0) + right * 50.0)
	return Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.y)), Vector3(p.x, g.surface(edge, p), p.y))


func _card_pressed(index: int) -> void:
	match step:
		"bribe":
			_bribe_answer(index)
		"race_call":
			_go_home()
		"next":
			if _boars_button >= 0:
				var boars := index == _boars_button
				_boars_button = -1
				_done(false, _next_flies and index == 0)
				boars_reply.call(boars)
			elif _next_flies:
				# LECĘ, GRAJ n/7, ZADANIA, then the ✕ (JEŻDŻĘ).
				_done(index == 1, index == 0)
			else:
				_done(index == 0)
		_:
			pass


func _card_expired() -> void:
	if step == "bribe":
		_bribe_answer(-1)
	elif step == "next":
		_card_pressed(-1)  # nobody chose: on with the drive, never up in the air or into a chapter by itself
	else:
		_card_pressed(0)


# --- chapter 2: the Palm --------------------------------------------------------------------------

## Both Palm legs share the kerb, but only an untasted order travels with a warm bag.
func _to_palm(resumed: bool) -> void:
	_palm_kerb = _find_palm_kerb()
	if _palm_kerb.is_empty():
		push_warning("tajny_klient.gd: no kerb by the Palm")
		drop(false)
		return
	var returning := cp == Cp.TASTED
	stage = Stage.TO_RACE if returning else Stage.TO_PALM
	step = ""
	_bag_t = WARM * 0.25 if resumed and not returning else 0.0  # Kemal remakes the untasted kebab
	bumps = 0
	_hold_t = 0.0
	var r: Vector3 = _palm_kerb["ring"]
	var p := car.global_position if car != null else r
	_palm_from = Vector2(p.x - r.x, p.z - r.z).length()
	_palm_said = 0
	_park_porsza(_palm_kerb)
	set_target(Vector2(r.x, r.z), true, Vector3.INF, ARRIVE_R)
	var l := w("return_palm") if returning else w("to_palm")
	hud.toast(l[0], l[1], Messages.QUEST_LINE)
	_beat("bought", "resume" if resumed else "")


## The meeting's kerb near the Palm: among the streets round the roundabout with free pavement,
## one of two lanes or more (the grid side by side; a one-lane kerb only when no street has two),
## and of those the one nearest the Palm and shortest by road to the race's first leg (Kemal's, or
## the checkpoint of `way_home`: the race back starts there; the kerb east of the roundabout faces
## away from Kemal's, 5.2 km round).
func _find_palm_kerb() -> Dictionary:
	var shop := _kerb_at(SITE)
	var dist := PackedFloat32Array()
	if not shop.is_empty():
		_pick_way_home(shop)
		# The race's first leg: to the checkpoint when it goes through one, so the grid faces it.
		dist = graph.distances_to(_via if _via >= 0 else graph.e_b[int(shop["edge"])])
	var best := {}
	var best_key := INF
	for reach: float in PALM_REACH:
		for d: Vector2 in PALM_DIRS:
			var off := d * reach
			var k := _kerb_near(PALM + off, PALM + off * 1.4)
			if k.is_empty():
				continue
			var r: Vector3 = k["ring"]
			if Vector2(r.x, r.z).distance_to(PALM) <= PALM_CLEAR:
				continue
			var g := _grid_edge(k)
			var road: float = graph.remaining(dist, g[0], g[1]) if not dist.is_empty() else 0.0
			# Two lanes first, then the way back by road plus the reach (a metre nearer the Palm is
			# worth a metre less of race).
			var key := (0.0 if graph.e_lanes[g[0]] >= 2 else 1.0e7) + minf(road, 1.0e6) + reach
			if key < best_key:
				best_key = key
				best = k
				best["road"] = road
				best["lanes"] = graph.e_lanes[g[0]]
	if not best.is_empty():
		var r: Vector3 = best["ring"]
		_log("the Palm's kerb %.0f m from the Palm, %d lanes, %.0f m by road to the race's first leg" % [
				Vector2(r.x, r.z).distance_to(PALM), best["lanes"], best["road"]])
	return best


## The edge whose cars pass the kerb (its kerb is on their right) and the kerb's place along it:
## [edge, s]. jobs.gd `_kerb` snaps to either direction of a two-way street; its `heading` is the
## way the near lane's cars go.
func _grid_edge(k: Dictionary) -> Array:
	var e := int(k["edge"])
	var s := float(k["s"])
	var h: Vector2 = k["heading"]
	var rev: int = graph.e_reverse[e]
	if rev >= 0 and graph.direction(e, s).dot(h) < 0.0:
		return [rev, graph.e_len[e] - s]
	return [e, s]


## The race back's road for this run (`way_home`), from the shop's kerb `shop`: `_via` and `_via_at`.
func _pick_way_home(shop: Dictionary) -> void:
	_via = -1
	_via_at = Vector3.ZERO  # picked: the direct race unless the checkpoint wins below
	var e := int(shop["edge"])
	var r: Vector3 = shop["ring"]
	var at := race_finish(graph, Vector2(r.x, r.z), e, float(shop["s"]))
	var way := way_home(graph, _route_planner(), e, float(shop["s"]), at)
	if bool(way["via"]):
		_via = int(way["node"])
		var p: Vector2 = graph.node_pos[_via]
		_via_at = Vector3(p.x, graph.height(graph.node_out[_via][0], 0.0) if not graph.node_out[_via].is_empty() else r.y, p.y)
	_log("the way home: %s (direct %.0f m, %.0f repeated; through the checkpoint %.0f m, %.0f repeated)" % [
			"the checkpoint" if _via >= 0 else "direct", way["direct"], way["direct_rep"], way["through"], way["through_rep"]])


func _route_planner() -> RacePlanner:
	if _planner == null:
		_planner = RacePlanner.new(graph)
	return _planner


## Lane A's choice of the race back's road (see HOME_VIA), from the map alone: the drive to the
## Palm (from Kemal's kerb, edge `shop_e` at `shop_s`, to the Palm's junction), the direct race back
## from that junction to the finish circle at `finish` (RacePlanner `ends`: either carriageway level
## with the shop), and the race through HOME_VIA's junction. {via, node, direct, through,
## direct_rep, through_rep}: the metres of each road back and of each that runs within REPEAT_R m
## of the drive there; `via` when the checkpoint's road is at most HOME_LONGER times the direct one
## and repeats less.
static func way_home(g: LaneGraph, planner: RacePlanner, shop_e: int, shop_s: float, finish: Vector2) -> Dictionary:
	var out := {"via": false, "node": -1, "direct": 0.0, "through": 0.0, "direct_rep": 0.0, "through_rep": 0.0}
	var home: int = g.e_b[shop_e]
	var palm := g.nearest_node(PALM)
	var via := g.nearest_node(HOME_VIA)
	if palm < 0 or via < 0 or via == palm or g.node_pos[via].distance_to(HOME_VIA) > VIA_R:
		return out
	var ends := planner.ends(home, finish, RaceSession.FINISH_RADIUS)
	var to_home := g.distances_to(home, INF, false, planner.links(home, ends))
	var to_palm := g.distances_to(palm, INF, false)
	var to_via := g.distances_to(via, INF, false)
	if to_home[palm] == INF or to_via[palm] == INF or to_home[via] == INF or to_palm[g.e_b[shop_e]] == INF:
		return out
	var there := road_points(g, to_palm, g.e_b[shop_e])
	var direct := road_points(g, to_home, palm)
	var through := road_points(g, to_via, palm)
	through.append_array(road_points(g, to_home, via))
	out["direct"] = to_home[palm]
	out["through"] = to_via[palm] + to_home[via]
	out["direct_rep"] = repeated(direct, there)
	out["through_rep"] = repeated(through, there)
	out["node"] = via
	out["via"] = float(out["through"]) <= float(out["direct"]) * HOME_LONGER and float(out["through_rep"]) < float(out["direct_rep"])
	return out


## The shortest road from node `n` to the target of `dist` (distances_to), a point every ROAD_STEP m.
static func road_points(g: LaneGraph, dist: PackedFloat32Array, n: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var guard := 0
	while dist[n] > 0.5 and guard < 4000:
		guard += 1
		var next := -1
		var best := INF
		for f in g.node_out[n]:
			var v: float = g.e_len[f] + dist[g.e_b[f]]
			if v < best:
				best = v
				next = f
		if next < 0 or best > dist[n] + 0.5:
			break  # the rest is a link into the finish (RacePlanner `links`), metres along one road
		var s := 0.0
		while s < g.e_len[next]:
			pts.append(g.point_at(next, s))
			s += ROAD_STEP
		n = g.e_b[next]
	return pts


## The metres of road `path` (points ROAD_STEP m apart) within REPEAT_R m of road `ref`.
static func repeated(path: PackedVector2Array, ref: PackedVector2Array) -> float:
	var m := 0.0
	for p in path:
		for q in ref:
			if p.distance_squared_to(q) < REPEAT_R * REPEAT_R:
				m += ROAD_STEP
				break
	return m


## Kebabulo's Porsza parked a car's length ahead of the ring, nose along the kerb.
func _park_porsza(k: Dictionary) -> void:
	var h: Vector2 = k["heading"]
	var r: Vector3 = k["ring"]
	var p := Vector3(r.x, r.y, r.z) + Vector3(h.x, 0.0, h.y) * 6.5
	_porsza.global_transform = Transform3D(Basis(Vector3.UP, atan2(-h.x, -h.y)), p)
	_porsza.visible = true


func _on_impact(_collider: Object, speed: float) -> void:
	if stage == Stage.TO_PALM and speed >= BUMP_SPEED:
		bumps += 1
	elif stage == Stage.RACE and _count <= 0.0 and _porsza != null and car != null \
			and car.last_hit_own > CollideRules.IMPACT_SPEED \
			and _porsza.global_position.distance_to(car.global_position) < BUMP_NEAR:
		_race_say("race_bump")


## Closing speed can include the other driver's motion. The dare counts the player's own share.
func _on_bump_pressure(_collider: Object, _speed: float) -> void:
	if stage == Stage.TO_SHOP and car.last_hit_own >= BUMP_SPEED:
		_dare_knock()


## A breakable barrier has no solid collision to report through the car.
func _on_soft_smash(speed: float) -> void:
	if stage == Stage.TO_SHOP and speed >= BUMP_SPEED:
		_dare_knock()


## A bike hit comes from Traffic. Its player sample still has the speed before the car slowed.
func _on_bike_hit(at: Vector3, _closing: float, _keep: float, _nudge: Vector3) -> void:
	if stage != Stage.TO_SHOP:
		return
	var towards: Vector3 = at - traffic.player_pos
	var vel: Vector3 = traffic.player_vel
	var own := Vector2(vel.x, vel.z).dot(Vector2(towards.x, towards.z).normalized())
	if own >= BUMP_SPEED:
		_dare_knock()


func _bribe_available() -> bool:
	return wallet == null or (not wallet.intro.has(BRIBE_USED) and int(wallet.intro.get(BRIBE_KEY, 0)) != 1)


## DŻEMINI KEBAB's agent on COTAM, beside the road: 100 zł to say it was bad.
func _bribe() -> void:
	_clear_travel_lines()
	step = "bribe"
	bribe = 3
	show_side_card(w("bribe_title"), w("bribe_body"), PackedStringArray([_b("btn_take"), _b("btn_show")]), BRIBE_LIFE,
			COTAM_COLOUR, true)
	hud.cue("offer")
	_beat("bribe_offered")


func _bribe_answer(index: int) -> void:
	step = ""
	if index == 0:
		bribe = 1
		if wallet != null and _bribe_available():
			wallet.hold_save()
			wallet.mark_intro(BRIBE_USED)
			_put_run()  # the choice in the same save as the money (Astra critique #13)
			wallet.pay(BRIBE, 0)
			wallet.release_save()
		var l := w("bribe_taken")
		hud.toast(l[0], l[1], Messages.QUEST_LINE)
	elif index == 1:
		bribe = 2
		var l := w("bribe_shown")
		hud.toast(l[0], l[1], Messages.QUEST_LINE)
	else:
		bribe = 3
	if wallet != null and index != 0:
		_save(saved)
	_beat("bribe", ["", "take", "show", "ignore"][bribe])


## At the Palm: Kebabulo bites, on Zbyszek's livestream (palm_tasting_ui.gd over everything, the
## city's 3D off, the car held, as the stand).
func _taste() -> void:
	get_tree().call_group("street_scenes", "cancel_promise", PALM_TREAT_OWNER)
	_clear_travel_lines()
	stage = Stage.TASTE
	hide_status()
	clear_target()
	grade = grade_of(dish, _bag_t / WARM, bumps, cam, pour)
	_beat("palm", "%.1f" % grade)
	step = "taste"
	_open_palm(tasting_spec())
	_beat("tasting")


## The Palm's pixel tasting, with the original available in DEV. The preview always uses 2.0.
func _open_palm(spec: Dictionary, test := false) -> void:
	var path := PALM_UI2 if test or not tasting2.is_valid() or bool(tasting2.call()) else PALM_UI
	if _palm_ui != null and (_palm_ui.get_script() as GDScript).resource_path != path:
		_palm_ui.queue_free()
		_palm_ui = null
	if _palm_ui == null:
		_palm_ui = (load(path) as GDScript).new()
		_palm_ui.name = "PalmTasting"
		var host: Node = hud.get_parent() if hud != null and hud.get_parent() != null else self
		host.add_child(_palm_ui)
		_palm_ui.finished.connect(_palm_done)
	_palm_ui.auto_play = autopilot
	_palm_ui.log_on = log_on
	_palm_ui.cue = func(n: String) -> void:
		if hud != null:
			hud.cue(n)
	_trying = test
	_hold_world(true)
	_palm_ui.open(spec)


## DEV → "Degustacja 2.0 · GRAJ": the test version at once, with a made-up good run; the story, the
## save and the statistics are not touched. Not during a mission's run.
func try_tasting() -> void:
	if phase == Phase.RUN or (_palm_ui != null and _palm_ui.inside):
		return
	var spec := tasting_spec()
	spec.merge({"grade": 9.4, "grade_label": grade_text(9.4), "roast": w("roast_fine"), "keys": true,
			"bumps": 1, "cool": 0.2, "pour": "good", "cam": true}, true)
	_open_palm(spec, true)


## What the livestream shows, from this run: his lines, the grade and its roast, the order, the
## badge so far.
func tasting_spec() -> Dictionary:
	var order := KebabStand.say("dish_%d" % dish)
	var sc := KebabStand.say("sauce_%d" % sauce)
	var b := badges()
	return {
		"hello": w("palm_hello"),
		"verdict": _verdict(),
		"roast": w("roast_" + roast_of(_bag_t / WARM, bumps, cam, grade, pour)),
		"grade": grade,
		"grade_label": grade_text(grade),
		"cam": cam,
		"order": ["%s · %s" % [order[0], sc[0]], "%s · %s" % [order[1], sc[1]]],
		"badge": b[0] if not b.is_empty() else [],
		"dish": KebabStand.dish_id(STAND, dish),
		"caption": w("mlask_caption"),
		"light": load(PALM_UI).light_of(clock_node),
		"go": w("fly_card" if flies_home() else "race_card"),
		"go_btn": w("btn_home" if flies_home() else "btn_race"),
		# the test version's facts (palm_tasting2_ui.gd)
		"bumps": bumps,
		"cool": _bag_t / WARM,
		"pour": pour,
		"bribe_line": w("dzemini_roast") if bribe == 2 else (w("quiet") if bribe == 1 else []),
		"keys": not flies_home() and flight_opens(false, wallet.intro if wallet != null and "intro" in wallet else {},
				wallet.jobs if wallet != null and "jobs" in wallet else {}),
	}


func _close_palm() -> void:
	if _palm_ui != null and _palm_ui.inside:
		_palm_ui.hide_now()
		_hold_world(false)


## The livestream over: MLASK reached the stats and TASTED is saved before anything else, so a close
## from here on resumes at the race. The RECENZJA card's own button was the race call (`tasting_spec`
## "go", P08 2026-12-12: one place for the instruction), so the grid comes next; a skipped livestream
## never showed that card long enough to read, so Kebabulo's short briefing card comes first.
func _palm_done(r: Dictionary) -> void:
	_hold_world(false)
	if _trying:
		_trying = false
		return
	if phase != Phase.RUN or stage != Stage.TASTE:
		return
	var roast := roast_of(_bag_t / WARM, bumps, cam, grade, pour)
	_beat("mlask", roast)
	var skipped := bool(r.get("skipped", false))
	if skipped:
		_beat("tasting_skip")
	_save_cp(Cp.TASTED)
	if skipped:
		_race_call()
	else:
		_go_home()


## Kebabulo's short briefing for the way home: after a skipped tasting, or at the Palm again when it was done in an
## earlier session (the explicit card the restored or skipping player has not seen).
func _race_call() -> void:
	if stage == Stage.TO_RACE:
		stage = Stage.TASTE
		hide_status()
		clear_target()
	step = "race_call"
	card_face = "Kebabulo"
	show_card(w("kebabulo"), w("fly_call" if flies_home() else "race_call"), PackedStringArray([_b("btn_home" if flies_home() else "btn_race")]), 0.0)


## His grade from the run (pure: the check tests it): 8.0, the dish's bonus (the stand's menu), up
## to +1.4 for a warm kebab (`cool` 0 hot .. 1 cold), -0.3 a bump (four at most), -0.2 for the VIP
## kebab's extra meat, -0.4 for a dry pour and -0.2 for sauce on the jacket; 6.0-9.8, and 11 for a
## perfect run (the biggest dish, hot, not one bump, for himself, the sauce just right).
static func grade_of(dish_i: int, cool: float, bump_n: int, for_cam: bool, poured := "good") -> float:
	var dishes: Array = KebabStand.stand_of(STAND).get("dishes", [])
	var bonus := 0.0
	if not dishes.is_empty():
		bonus = float((dishes[clampi(dish_i, 0, dishes.size() - 1)] as Dictionary).get("bonus", 0.0))
	var g := 8.0 + bonus
	g += 1.4 * (1.0 - clampf(cool, 0.0, 1.0))
	g -= 0.3 * mini(bump_n, 4)
	if for_cam:
		g -= 0.2
	if poured == "dry":
		g -= 0.4
	elif poured == "jacket":
		g -= 0.2
	if dish_i == dishes.size() - 1 and cool <= 0.35 and bump_n == 0 and not for_cam and poured == "good":
		return 11.0
	return clampf(snappedf(g, 0.1), 6.0, 9.8)


## What cost the most tenths, for the roast: "perfect", "bumps", "cold", "dry", "jacket", "cam" or
## "fine".
static func roast_of(cool: float, bump_n: int, for_cam: bool, g: float, poured := "good") -> String:
	if g >= 11.0:
		return "perfect"
	if bump_n >= 2:
		return "bumps"
	if cool > 0.6:
		return "cold"
	if poured == "dry" or poured == "jacket":
		return poured
	if for_cam:
		return "cam"
	return "fine"


## His verdict, line by line: the sparklers if the camera saw Kemal, the bun, Berlin, and DŻEMINI if
## the camera saw the bribe (or the quiet one if the player took it). The bite's "…ale dobry" is the
## MLASK panel's caption now (`mlask_caption`; Fable's critique: one tap fewer).
func _verdict() -> Array:
	var out: Array = [w("bite_cam")] if cam else []
	out.append_array([w("bun"), w("berlin")])
	if bribe == 2:
		out.append(w("dzemini_roast"))
	elif bribe == 1:
		out.append(w("quiet"))
	return out


static func grade_text(g: float) -> String:
	if g >= 11.0:
		return "11 / 10"
	return ("%.1f / 10" % g).replace(".", ",")


# --- chapter 3: the race back and the sticker --------------------------------------------------------

## The car class is committed from the grid's countdown through the finish.
func racing() -> bool:
	return phase == Phase.RUN and stage == Stage.RACE


func _start_race() -> void:
	_came = "race"
	# PT-73: the Palm directions can still be visible when the race jump reaches the grid.
	_shop_kerb = _kerb_at(SITE)
	# A resumed flight leaves straight from the tasting checkpoint, bypassing the Palm approach.
	if not _shop_kerb.is_empty() and _palm_kerb.is_empty():
		_palm_kerb = _find_palm_kerb()
	if _shop_kerb.is_empty() or _palm_kerb.is_empty():
		drop(false)
		var retry := w("in_phone")
		hud.toast(retry[0], retry[1], Messages.INFO)
		return
	stage = Stage.RACE
	step = ""
	var kerb: Vector3 = _shop_kerb["ring"]
	var node: int = graph.e_b[int(_shop_kerb["edge"])]
	var at := race_finish(graph, Vector2(kerb.x, kerb.z), int(_shop_kerb["edge"]), float(_shop_kerb["s"]))
	_race_goal = Vector3(at.x, kerb.y, at.y)
	if _via < 0 and _via_at == Vector3.INF:
		_pick_way_home(_shop_kerb)
	_via_passed = _via < 0
	var g := _grid_edge(_palm_kerb)
	var e: int = g[0]
	var lane: int = maxi(graph.e_lanes[e] - 1, 0)
	var s: float = g[1]
	_porsza_d = traffic.add_node_driver(_porsza, PORSZA_SIZE, e, lane, s)
	if _porsza_d == null:
		_payoff(true)
		return
	_porsza_d.persistent = true
	_porsza_d.stun = COUNT_S + 0.5
	_grid(e, lane, s)
	if _cuts == null:
		_cuts = RaceCuts.new()
		_cuts.load_cuts(graph)
	_race = RaceSession.new()
	_race.setup(graph, traffic, _route_planner(), _cuts)
	_race.course(PackedInt32Array([_via, node]) if _via >= 0 else PackedInt32Array([node]), at, RaceSession.FINISH_RADIUS)
	var pc := 0
	if "top_mult" in car and "accel_mult" in car:
		pc = Ladder.car_class(float(car.top_mult), float(car.accel_mult))
	_racer = add_kebabulo(_race, _porsza_d, pc, _rng.randi())
	_race.prepare()
	_race_dist = _race.distances(_racer, _race.legs.size() - 1)
	_race_t = 0.0
	_rank_t = 0.0
	race_committed.emit()
	_count = COUNT_S
	_count_said = 0
	_race_said = {}
	_race_noted = {}
	_place_was = 0
	_race_chat = w("race_chat")
	if bubbles != null:
		bubbles.clear()  # the grid: no passer-by or talking palm over the countdown
		bubbles.tag(_porsza, w("kebabulo")[0], COLOUR, PORSZA_SIZE.y + 0.9)
	if _via_passed:
		set_target(at, false, Vector3.INF, RaceSession.FINISH_RADIUS)  # the finish's own circle, across both carriageways
	else:
		set_target(Vector2(_via_at.x, _via_at.z), false, Vector3.INF, VIA_R - 6.0)  # the checkpoint first
	_beat("grid")
	_log("the grid at the Palm, race to Kemal: %.0f m by road" % _player_left())


## The middle of the race back's finish circle (RaceSession.FINISH_RADIUS) for the kerb ring at
## `ring` on edge `edge` at `s` (F's playtest 2026-12-03: Kemal's door is on the south carriageway
## of Aleje Jerozolimskie, so Kebabulo, coming west on the north one, drove 280 m past the shop to
## turn round at Żelazna and back: "goes to turn properly" while the arrow points straight at the
## shop). Where a separate carriageway the other way runs within FINISH_ACROSS m of the ring (a
## dual road, not the street's own other half), the circle's middle is the shop carriageway's lane
## nearest the other one and the circle reaches over both, so arriving level
## with the shop on either side is home, for him and for the player (`RaceSession.home_at` with the
## race's `ends`); elsewhere it is the ring itself.
static func race_finish(g: LaneGraph, ring: Vector2, edge: int, s: float) -> Vector2:
	var across := far_side(g, ring, edge, s)
	if across.is_empty():
		return ring
	# On the shop's carriageway, in its lane nearest the other one (the ring is drawn on the road,
	# check_story_goals.gd; the median between can be tram tracks): the kerb ring and the far
	# carriageway's lanes are both inside the circle.
	var p := g.point_at(across[0], across[1], 0.0)
	var best := lane_toward(g, edge, s, p)
	return best if best.distance_to(p) < ring.distance_to(p) else ring


## The separate carriageway the other way level with the kerb ring: [edge, s], or [] on a street
## without one within FINISH_ACROSS m.
static func far_side(g: LaneGraph, ring: Vector2, edge: int, s: float) -> Array:
	var hit: Array = g.snap(ring, FINISH_ACROSS, -g.direction(edge, s))
	if hit.is_empty():
		return []
	var f: int = hit[0]
	if f == edge or f == g.e_reverse[edge] or absf(g.height(f, float(hit[2])) - g.height(edge, s)) > 1.5 \
			or g.point_at(f, float(hit[2]), 0.0).distance_to(ring) > FINISH_ACROSS:
		return []
	return [f, float(hit[2])]


## The point at `s` of edge `edge` in its lane nearest `to`.
static func lane_toward(g: LaneGraph, edge: int, s: float, to: Vector2) -> Vector2:
	var best := Vector2.INF
	for lane in g.e_lanes[edge]:
		var q := g.point_at(edge, s, g.lane_offset(edge, lane))
		if best == Vector2.INF or q.distance_to(to) < best.distance_to(to):
			best = q
	return best


## Kebabulo on race session `race` (its course set) in traffic driver `d`: his racer profile
## (ladder.gd KEBABULO_RACER: a racer with every shortcut and his nerve in a queue), his pace, the
## race's class top for the player's car class `pc` (rung 0's class), his dice. The race bench and
## check_kebabulo_race.gd add him the same way.
static func add_kebabulo(race: RaceSession, d, pc: int, dice: int) -> RaceSession.Racer:
	return race.add(d, "Kebabulo", Ladder.KEBABULO_RACER, Ladder.KEBABULO_PACE,
			{"top": Ladder.class_top(Ladder.race_class(0), pc), "cuts": true, "dice": dice})


## The player's car beside the Porsza on the next lane in (behind it on a one-lane kerb).
func _grid(e: int, lane: int, s: float) -> void:
	if not place_car.is_valid():
		return
	var d: Vector2 = graph.direction(e, s)
	var at: Vector2
	if lane >= 1:
		at = graph.point_at(e, s, graph.lane_offset(e, lane - 1))
	else:
		at = graph.point_at(e, maxf(0.0, s - GRID_BEHIND), graph.lane_offset(e, lane))
	place_car.call(Vector3(at.x, graph.surface(e, at), at.y), atan2(-d.x, -d.y))


## The race's start, after the countdown: GO for him and for the player.
func _go() -> void:
	_count = 0.0
	if _porsza_d != null:
		_porsza_d.stun = 0.0
	_race.start(_racer)
	_race_t = 0.0
	hud.show_banner(_pick("race_go"), COLOUR)
	_banner_t = BANNER
	hud.cue("go")
	Access.buzz(80, 0.8)
	_beat("race")


## The countdown's frame: a number a second, the cue once a number.
func _count_tick(dt: float) -> void:
	_count -= dt
	_race.plan_tick(false)
	var n := ceili(_count - 0.6)
	if n >= 1:
		if n != _count_said:
			_count_said = n
			hud.cue("count")
			Access.buzz(30, 0.4)
		hud.show_banner(str(n), COLOUR)
	else:
		_go()


## The player's car held on the grid, parked (main.gd calls it each frame, as rivals.gd's).
func hold_car(c: Node) -> void:
	if c == null or stage != Stage.RACE or _count <= 0.0 or phase != Phase.RUN:
		return
	c.target_dir = Vector3.ZERO
	c.steer = 0.0
	c.throttle = 0.0
	c.nitro_on = false
	c.braking = true
	c.parked = true  # a held brake at a standstill reverses (car.gd): parked, as rivals.gd's start


## The player's metres to the finish, as the race session counts Kebabulo's (the roads through the
## finish's circle end where they enter it).
func _player_left() -> float:
	return left_by_road(graph, _race, _racer, Vector2(car.global_position.x, car.global_position.z), _race_goal, _via_at, _via_passed)


## The metres by road from ground point `p` to the finish at `goal` of race `race`, as Kebabulo's
## (`racer`) are counted: through the checkpoint at `via_at` first while it is not `passed` (the
## first leg's road, then the rest of the course after it), else straight to the finish. The race's
## places, the HUD's metres and check_kebabulo_race.gd all count this way.
static func left_by_road(g: LaneGraph, race: RaceSession, racer: RaceSession.Racer, p: Vector2, goal: Vector3, via_at: Vector3, passed: bool) -> float:
	var last := race.legs.size() - 1
	if passed or last == 0:
		return RaceSession.remaining_from(g, race.distances(racer, last), p, goal, race.ends)
	if racer.after.size() != race.legs.size():
		race.prepare()
	return RaceSession.remaining_from(g, race.distances(racer, 0), p, via_at) + racer.after[0]


func _race_tick(dt: float, at: Vector3) -> void:
	if _race == null:
		return
	_porsza_dot()
	if _count > 0.0:
		_count_tick(dt)
		return
	_race_t += dt
	_race.plan_tick(false)
	_race.advance(_race_t)
	_rank_t -= dt
	if _rank_t <= 0.0:
		_rank_t = 0.2
		_race.rank(_player_left())
	if not _via_passed and Vector2(at.x - _via_at.x, at.z - _via_at.z).length() < VIA_R and absf(at.y - _via_at.y) < 6.0:
		_via_passed = true
		hud.cue("checkpoint")
		Access.buzz(40, 0.5)
		var vl := w("via_done")
		hud.toast(vl[0], vl[1], Messages.QUEST_LINE)
		set_target(Vector2(_race_goal.x, _race_goal.z), false, Vector3.INF, RaceSession.FINISH_RADIUS)
		_beat("via")
	var goal := _race_goal if _via_passed else _via_at
	var left := _player_left()
	var place := _race.place_of(left)
	_race_lines(place, left)
	var m := roundi(Vector2(at.x, at.z).distance_to(Vector2(goal.x, goal.z)))
	var home := RaceSession.home_at(graph, at, _race_goal, _race.ends)
	var tag := race_hint(_via_passed, home, place, _race_t)
	_race_notes(race_note(_via_passed, home, place, _race_t))
	status(_pick("race_banner"), "", "%d m" % m, w(tag), 0.0, Color(0, 0, 0, 0), Lang.place_badge(place, 2), {}, true)
	if result_due(_via_passed, home):
		_payoff(not _racer.home)
	elif _racer.home and _race_t > 0.0 and not won and step == "":
		# He is there first: he waits by the door (the race ends when the player arrives).
		step = "waiting"


## The race card's hint tag (pure, check_tajny tests it; P08 2026-12-12): the waypoints by name, the
## church on Plac Trzech Krzyży then Kemal (`st_via`); at Kemal's without the church, the way back to it
## (`st_missed`: the arrow stays on the checkpoint); after the church, Kemal's (`st_race`). The mission
## line fits a phone's status card next to the place badge (onboarding pass 19 Dec: "2/2  The church
## on…" hid where to go), so these are short; the full sentences go once each as a toast (`race_note`).
## `place` and `race_t` stay in the signature for the callers; the line no longer depends on them.
static func race_hint(via_passed: bool, at_home: bool, _place: int, _race_t: float) -> String:
	if not via_passed:
		return "st_missed" if at_home else "st_via"
	return "st_race"


## The race's one-time full sentence for this moment, or "" (pure, for the check): the whole route at
## START (`via_brief`), back to the church when the player reached Kemal's without it (`race_missed`),
## silver still sticks when behind the Porsza after AHEAD_AT s (`race_silver`), else a chat line from
## RACE_CHAT_AT s (`race_chat`). Each is shown once a race (`_race_notes`), never in the mission line.
static func race_note(via_passed: bool, at_home: bool, place: int, race_t: float) -> String:
	if not via_passed:
		return "race_missed" if at_home else "via_brief"
	if place == 2 and race_t >= AHEAD_AT:
		return "race_silver"
	return "race_chat" if race_t >= RACE_CHAT_AT else ""


## One toast a race per note tag: the instruction ones as quest lines, the chat as flavour.
func _race_notes(tag: String) -> void:
	if tag == "" or _race_noted.has(tag):
		return
	_race_noted[tag] = true
	var l: Array = _race_chat if tag == "race_chat" and _race_chat.size() >= 2 else w(tag)
	if str(l[0]) != "":
		hud.toast(l[0], l[1], Messages.INFO if tag == "race_chat" else Messages.QUEST_LINE)


## The race's result comes only from the player's own arrival in the finish circle after the checkpoint
## (pure, for the check): Kebabulo home first only makes him wait by the door, a skipped church never
## finishes.
static func result_due(via_passed: bool, at_home: bool) -> bool:
	return via_passed and at_home


## Kebabulo talks through the race (Fable's critique: one silent Porsza on 1.4 km): START, his lead,
## the player passing him, the last stretch, each once; the bump from `_on_impact`.
func _race_lines(place: int, left: float) -> void:
	if _race_t > 0.4:
		_race_say("race_say_go" if _via < 0 else "race_say_via")
	if _place_was == 2 and place == 1 and _race_t > 3.0:
		_race_say("race_passed")
	elif place == 2 and _race_t >= AHEAD_AT:
		_race_say("race_ahead")
	if left < NEAR_M:
		_race_say("race_near")
	if _racer != null and _racer.home:
		_race_say("race_home")
	_place_was = place


## One of Kebabulo's race lines, once a race, over the Porsza (a face line: the bubbles' panel).
func _race_say(key: String, seconds := 3.0) -> void:
	if _race_said.has(key) or bubbles == null or _porsza == null:
		return
	_race_said[key] = true
	var l := w(key)
	if l[0] != "":
		bubbles.say(_porsza, w("kebabulo")[0], l[0], l[1], seconds, COLOUR, PORSZA_SIZE.y + 1.0, Messages.Chatter.QUEST, "", false, "tajny-race")
		_log("race line %s" % key)


## The countdown's close shot and its ease back out after START (activity.gd `close_shot`).
func close_shot(focus: Vector3) -> Vector4:
	if stage != Stage.RACE or _race == null or _porsza == null or (_count <= 0.0 and _race_t >= CLOSE_EASE):
		return super(focus)
	var k := 0.0 if _count > 0.0 else smoothstep(0.0, CLOSE_EASE, _race_t)
	var p := _porsza.global_position
	var mid := Vector3((focus.x + p.x) * 0.5, focus.y, (focus.z + p.z) * 0.5)
	var at := mid.lerp(focus, k)
	return Vector4(at.x, at.y, at.z, lerpf(CLOSE_VIEW, 1.0, k))


## No stop assist in the race: its target is the finish and the checkpoint, and the assist would
## brake the car towards them (every other race owner returns INF too; hunt 14 Dec B02).
func stop_spot() -> Vector3:
	return Vector3.INF if stage == Stage.RACE else super()


## The race back's target is a race's finish: no camera look at it (main.gd `_new_target`; the
## look flew the camera out over the countdown's close shot). Nor at Kemal's in the lift-off, which is the moment itself.
func target_source() -> String:
	return "race" if stage in [Stage.RACE, Stage.FLIGHT] else super()


## --autopilot: the car waits on the grid through the countdown (main.gd would slide it to the
## target at once, and the countdown's shot would show it gone).
func drive_player() -> bool:
	return stage == Stage.RACE and _count > 0.0


## A line in the player's language (lang.gd), for a title or a banner that has one label.
func _pick(t: String) -> String:
	var l := w(t)
	return Lang.pick(l[0], l[1])


## Kebabulo on the minimap through the race back (bug hunt 10 Dec C06, B20-28): the quest racers' dot
## (hud.gd `set_quest_dots`), pinned to the rim when he is out of its reach, so the side he took shows
## when he leaves the screen. Cleared at the race's end (`_race_end`: finish, ✕, replay).
func _porsza_dot() -> void:
	if hud == null or not hud.has_method("set_quest_dots") or _porsza == null:
		return
	var p := _porsza.global_position
	hud.set_quest_dots(PackedVector2Array([Vector2(p.x, p.z)]), PackedColorArray([COLOUR]))
	_dot_on = true


func _race_end() -> void:
	if hud != null:
		hud.withdraw("tajny-race")
	if _dot_on and hud != null and hud.has_method("set_quest_dots"):
		hud.set_quest_dots(PackedVector2Array(), PackedColorArray())
	_dot_on = false
	if bubbles != null and _porsza != null:
		bubbles.untag(_porsza)
	if _race != null:
		_race.end()
		_race = null
	if _porsza_d != null:
		traffic.remove(_porsza_d)
		_porsza_d = null


## At Kemal's door: SZYBA, the 2D payoff (the winner's slap, the queue, Kemal's tears, PARAGON).
func _payoff(player_first: bool) -> void:
	won = player_first
	result = Result.GOLD if won else Result.SILVER  # chapter 1: the race back to Kemal's won is gold
	_save_cp(Cp.RACED)
	_race_end()
	stage = Stage.PAYOFF
	hide_status()
	clear_target()
	if not _shop_kerb.is_empty() and _came == "race":
		_park_porsza({"ring": _shop_kerb["ring"], "heading": _shop_kerb["heading"]})
	_beat("race_end", "won" if won else "lost")
	_open_window()


## SZYBA over everything (the root's viewport, as the stand and the tasting), the city's 3D off.
func _open_window() -> void:
	step = "slap"
	if _window_ui == null:
		_window_ui = (load(WINDOW_UI) as GDScript).new()
		_window_ui.name = "KemalWindow"
		var host: Node = hud.get_parent() if hud != null and hud.get_parent() != null else self
		host.add_child(_window_ui)
		_window_ui.finished.connect(_window_done)
	_window_ui.auto_play = autopilot
	_window_ui.log_on = log_on
	_window_ui.cue = func(n: String) -> void:
		if hud != null:
			hud.cue(n)
	_hold_world(true)
	_window_ui.open(window_spec())
	_beat("szyba")


## What SZYBA shows, from this run: who won, the winner's line, Kemal's, and the receipt's rows.
func window_spec() -> Dictionary:
	var first_finish := _first_finish_due()
	var order := KebabStand.say("dish_%d" % dish)
	var sc := KebabStand.say("sauce_%d" % sauce)
	return {
		"won": won,
		"line": w({"air": "fly_home", "race": "race_won"}.get(_came, "home_won") if won else "race_lost"),
		"cry": w("kemal_cry"),
		"title": w("result_title"),
		"order": ["%s · %s" % [order[0], sc[0]], "%s · %s" % [order[1], sc[1]]],
		"grade": grade_text(grade),
		"pay": PAY if first_finish else 0,
		"respect": RESPECT if first_finish else 0,
		"badges": badges(),
		"leak": w("leak") if bribe == 1 else [],
	}


func _close_window() -> void:
	if _window_ui != null and _window_ui.inside:
		_window_ui.hide_now()
		_hold_world(false)


func _first_finish_due() -> bool:
	return wallet == null or not StoryArc.is_done(StoryArc.TAJNY_KEY, wallet.intro, wallet.jobs)


## SZYBA over: the sticker for good (the queue in the city, the 3D sticker), the pay, KEBAB FM, and
## CO DALEJ?.
func _window_done(r: Dictionary) -> void:
	_hold_world(false)
	if phase != Phase.RUN or stage != Stage.PAYOFF or step == "next":
		return
	step = "next"
	# The settlement is one write (Astra critique #3): the sticker kept, the chapter DONE and the pay
	# saved together BEFORE CO DALEJ waits for a tap, so a closed app there can neither replay the
	# chapter nor pay it twice. `pay` saves the keys written just before it.
	var opens_flight := false
	var boars: Dictionary = boars_offer.call() if not replay_run and boars_offer.is_valid() else {}
	if wallet != null:
		var first := _first_finish_due()
		var advances := not replay_run and StoryArc.next_id(wallet.intro, wallet.jobs) == StoryArc.TAJNY_KEY
		opens_flight = flight_opens(replay_run, wallet.intro, wallet.jobs)
		wallet.hold_save()
		if first:
			wallet.keep[KEEP] = true
		settle(wallet.intro, won)
		saved = Saved.DONE
		_next_id = ""
		if advances:
			_next_id = StoryArc.next_id(wallet.intro, wallet.jobs) if boars.is_empty() else ""
			# A handoff that can't start from here presents nothing: Bartek's owed call stays armed
			# (activity.gd `handoff_offer`, F 2026-12-21).
			if not handoff_ready.is_valid() or bool(handoff_ready.call(_next_id, self)):
				StoryArc.present(wallet, _next_id)
			if chapter_advanced.is_valid():
				chapter_advanced.call()
		pay_result(PAY if first else 0, RESPECT if first else 0, "tajny", "won" if won else "lost", first)
		wallet.save()
		wallet.release_save()
	if replay_run:
		if wallet != null and bool(wallet.keep.get(KEEP, false)):
			if crowds != null:
				crowds.kemal_mlask()
			_place_sticker()
		_done(false)
		return
	if crowds != null:
		crowds.kemal_mlask()
	_place_sticker()
	var radio := w("radio")
	hud.toast(radio[0], radio[1], Messages.RADIO)
	_beat("sticker", "player" if won else "kebabulo")
	if bool(r.get("skipped", false)):
		_beat("szyba_skip")
	_beat("paragon")
	var intro: Dictionary = wallet.intro if wallet != null and "intro" in wallet else {}
	var jobs: Dictionary = wallet.jobs if wallet != null and "jobs" in wallet else {}
	# The clear that opens the helicopter says it is free flight from here: the flight to Kemal's flew itself.
	var body := next_body(w("heli_next_body" if opens_flight else "next_body"),
			w("heli_next_free" if opens_flight else "next_free"), intro, jobs)
	if _next_id != "" and (not handoff_ready.is_valid() or not handoff_ready.call(_next_id, self)):
		handoff_step(_next_id, "blocked")
		body = handoff_unavailable(_next_id)
		_next_id = ""
	if not boars.is_empty():
		body = StoryArc.prepend(w("heli_next_free"), boars["body"]) if opens_flight else boars["body"]
	elif StoryArc.next_id(intro, jobs) == "tesla":
		body = StoryArc.prepend(StoryArc.hook(StoryArc.TAJNY_KEY, "closing", intro), body)
	# The first clear hands the helicopter over (first ten minutes review 2026-12-24: it was the card's
	# last small line, and no button flew): the unlock is the title, LECĘ is the gold button, and
	# JEŻDŻĘ is the ✕, so the card stays three buttons high.
	_next_flies = opens_flight and fly_now.is_valid() and not autopilot
	_handoff_pending = _next_id
	var play := next_button(_next_id, w("btn_play"), _b("btn_quests"))
	var buttons := PackedStringArray([_b("btn_fly"), play] if _next_flies else [play, _b("btn_drive")])
	_boars_button = -1
	if not boars.is_empty():
		_boars_button = 1 if _next_flies else 0
		buttons[_boars_button] = "%s|%s" % (boars["button"] as Array)
	elif _next_id != "":
		# F 2026-12-20: and WSZYSTKIE ZADANIA, the quests list (activity.gd HANDOFF_ALL; the chapter waits).
		_handoff_card = _next_id
		var all := QuestBook.words("handoff_all")
		buttons.append("%s|%s" % all)
	if _next_flies:
		card_ticket = {"gold": true, "close": buttons.size()}
	show_card(w("heli_open" if opens_flight else "next_title"), body, buttons, NEXT_LIFE, true)


## This first clear is what opens the helicopter (pure, for the check; first10.gd `heli_available`:
## chapter 1 cleared or an older save's earned flight). Onboarding pass 19 Dec: the HELI chip lit up
## without a word and PLAY 2/7 put the player in the air, so CO DALEJ says it, as the first receipt
## says PHONE UNLOCKED. Read before `settle` marks the chapter.
static func flight_opens(replay: bool, intro: Dictionary, jobs: Dictionary) -> bool:
	return not replay and not intro.has(Wallet.LEGACY_FLIGHT) and not StoryArc.is_cleared(StoryArc.TAJNY_KEY, intro, jobs)


## CO DALEJ's first button starts the next chapter with one tap,
## QUESTS when no chapter is next (pure, for the check). `play` is [pl, en] with %d/%d; the
## result is a card button "PL|EN".
static func next_button(id: String, play: Array, quests: String) -> String:
	var n := StoryArc.number(id)
	if id == "" or n <= 0:
		return quests
	var of := StoryArc.ids().size()
	return "%s|%s" % [str(play[0]) % [n, of], str(play[1]) % [n, of]]


## CO DALEJ's words name the story's next chapter and its friend, who calls next (F 2026-12-03: the
## card listed three side quests while chapter 2 is Kuba's padel, and Wiktor rang first). `body`
## [pl, en] takes the chapter's number, the count, its title and its friend (%d/%d %s %s); `free` is
## the words when no chapter is left (an old save).
static func next_body(body: Array, free: Array, intro: Dictionary, jobs: Dictionary) -> Array:
	var id := StoryArc.next_id(intro, jobs)
	if id == "" or id == STAGE_KEY:
		return free
	var c := StoryArc.chapter(id)
	var t: Array = c.get("title", ["", ""])
	var f: Array = c.get("friend", ["", ""])
	var n := StoryArc.number(id)
	var of := StoryArc.ids().size()
	return [str(body[0]) % [n, of, t[0], f[0]], str(body[1]) % [n, of, t[1], f[1]]]


## The badges of this run, [Polish, English] names.
func badges() -> Array:
	var out: Array = []
	if won and not cam and bribe != 1:
		out.append(w("badge_gold"))
	if cam:
		out.append(w("badge_cam"))
	if bribe == 1:
		out.append(w("badge_sold"))
	return out


## The chapter's end in the save's `intro`: DONE, gold on a win, the old guide's end too.
static func settle(intro: Dictionary, race_won: bool) -> void:
	intro[STAGE_KEY] = int(Saved.DONE)
	intro[ADVANCE_USED] = 1
	QuestBook.mark_done(intro, StoryArc.TAJNY_KEY)
	if race_won:
		StoryArc.mark_gold(StoryArc.TAJNY_KEY, intro)
	intro["done"] = 1
	intro.erase(CP_KEY)
	intro.erase(OWED_KEY)


func _done(quests: bool, fly := false) -> void:
	if wallet != null and saved != Saved.DONE:  # settled at SZYBA's end already; a test run's end
		settle(wallet.intro, won)
		wallet.save()
	saved = Saved.DONE
	active = false
	if hud.has_method("set_vehicle_shown"):
		hud.set_vehicle_shown(true)
	handoff_step(_next_id, "play" if quests else "later")
	var nid := _next_id
	_next_id = ""
	_beat("done", ("play_" + nid) if quests and nid != "" else ("quests" if quests else ("fly" if fly else "drive")))
	finish()
	if nid != "" and handoff_to.is_valid():
		_send_handoff.call_deferred(nid, quests)
	elif quests and open_quests.is_valid():
		open_quests.call()
	if fly and fly_now.is_valid():
		fly_now.call_deferred()  # after the run has let the car go and the HUD is done with this press


## The MLASK sticker on Kemal's window beside his sign, once the shop's sector has placed it.
func _place_sticker() -> void:
	if _sticker != null or _world == null or storefronts == null or not storefronts.has_method("venue_wall"):
		return
	var wall: Dictionary = storefronts.venue_wall(SITE)
	if wall.is_empty():
		return
	var n: Vector3 = wall["n"]
	var t: Vector3 = wall["t"]
	_sticker = MeshInstance3D.new()
	_sticker.name = "KemalSticker"
	_sticker.mesh = TrendJob.sticker_mesh()
	_sticker.material_override = Models.material()
	_sticker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sticker.visibility_range_end = 260.0
	_world.add_child(_sticker)
	var at: Vector3 = (wall["p"] as Vector3) + Vector3.UP * maxf(float(wall["up"]) - 0.9, 1.5) - t * 1.8 + n * 0.16
	_sticker.global_transform = Transform3D(Basis(t, Vector3.UP, n), at)


# --- test jumps -----------------------------------------------------------------------------------

## --tajny=palm: the order made (an XXL, garlic, for himself), the car by the Palm's kerb, the run
## on; --tajny=race: and the tasting done, the race starts.
func _jump(to: String) -> void:
	if phase != Phase.IDLE:
		return
	dish = 3
	sauce = 0
	cam = false
	pour = "good"
	cp = Cp.BOUGHT
	_save(Saved.BOUGHT)
	start()
	if stage != Stage.TO_PALM:
		return
	var r: Vector3 = _palm_kerb["ring"]
	car.global_position = Vector3(r.x, r.y + 0.5, r.z) - Vector3((_palm_kerb["heading"] as Vector2).x, 0.0, (_palm_kerb["heading"] as Vector2).y) * 4.0
	if "vel" in car:
		car.vel = Vector3.ZERO
	if to == "race":
		_bag_t = 0.0
		bribe = 2
		grade = grade_of(dish, 0.0, 0, false, pour)
		stage = Stage.TASTE
		hide_status()
		clear_target()
		_start_race()
