extends Node
## Anonymous play stats (F, 2026-11-15: "no confirmations for the player, an anonymous user id so I
## see who comes back, who is online, how long they play"; plan: docs/STATS.md). The one script
## that knows about PostHog (game/addons/posthog, the official GDScript SDK, EU Cloud): the rest of
## the game hands it its systems once (`watch`) and it listens to their signals, so no feature
## calls the SDK and the add-on can be swapped or dropped in one change.
##
## **What leaves the phone.** Only the events and properties in EVENTS (a white list: any other
## name, key, or a string that is not a short slug is dropped in `clean`), plus a few coarse super
## properties (`platform`, `lang`, `quality_tier`, `controls`) and the SDK's own `$os`,
## `$os_version`, `$app_version`, `$device_model` (the phone's model code, e.g. `iPhone17,2`; F, 2026-11-16:
## "how many different devices and which models"), screen size and session id, and one super property
## `device_name` (`device_name()`: the code as a readable slug, e.g. `iphone_16_pro_max`). `$locale` is
## taken out (`_before_send`). The id is the SDK's random UUID in `user://posthog/` (no device id,
## no advertising id, no account); `person_profiles` NEVER, no `identify`. The project discards the
## IP after the country is read (PostHog's "Discard client IP data", set 2026-11-15).
##
## **When it sends** (`mode_for`): only a release build (TestFlight, App Store, Play) with the
## setting on (Settings → OGÓLNE, "Anonimowa statystyka", key "stats", on by default) and a saving
## session, and only when the project's token is in the build (`res://data/stats_key.json`, a
## gitignored file on the Mac that exports the builds: a cloud or CI build has none). A debug run, a
## test run (every flag), the editor and `--nosave` send nothing. `--stats=log` prints each event as
## a `play_stats:` line instead (the checks), `--stats=send` sends from a debug build (a device test).
##
## **Offline.** The SDK queues events on disk (up to 1000) and sends them when the network is back,
## also after a restart; going to the background ends the session (`session_end`) and flushes.
##
## Cost: nothing per frame but a float add; its own work runs once a second (`TICK`).

const PostHogScript := preload("res://addons/posthog/posthog.gd")
const PostHogConfigScript := preload("res://addons/posthog/posthog_config.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const Messages := preload("res://scripts/messages.gd")
const Tiers := preload("res://scripts/tiers.gd")
const MacMode := preload("res://scripts/mac_mode.gd")  # Mac review 2026-12-20: the Mac by its GPU
const FollowCamera := preload("res://scripts/follow_camera.gd")
const Thermal := preload("res://scripts/thermal.gd")
const DriveControls := preload("res://scripts/drive_controls.gd")
const LaunchMark := preload("res://scripts/launch_mark.gd")
const PixelScene := preload("res://scripts/pixel_scene.gd")
const Launch := preload("res://scripts/launch_record.gd")
const ExitReason := preload("res://scripts/exit_reason.gd")

## The project's token and host, written on the Mac (gitignored; data/*.json goes into the export).
const KEY_PATH := "res://data/stats_key.json"
## Perf thread (2026-11-23): written by tools/export_ios.sh and export_android.sh at each export
## ({"build": the iOS build number or Android version code, "commit"}), gitignored; missing in a
## run from the editor or a check ("dev").
const BUILD_STAMP := "res://data/build_stamp.json"
const HOST := "https://eu.i.posthog.com"
const TICK := 1.0
## fps_sample: taken twice a session, at these seconds into play (perf thread 2026-11-19: the second
## one shows a phone that slows as it warms), from the last FPS_WINDOW seconds.
const FPS_AT := [30.0, 120.0, 300.0, 600.0, 1200.0]
const FPS_WINDOW := 10
## A jump of the car longer than this in one tick is a teleport or a respawn, not driving (metres).
const JUMP := 80.0
## A frame this long is a hitch (ms): three refreshes missed at 60 fps, a stall a player feels.
const HITCH_MS := 100.0

enum Mode { OFF, LOG, SEND }

const STAGES := ["boot_ready", "title_ready", "title_dismissed", "opening_ended"]
const SCHEMA := 2
const CLOCK := {"schema": TYPE_INT, "launch": TYPE_INT, "stretch": TYPE_INT, "foreground_ms": TYPE_INT}
const DRIVE := {"first_move_ms": TYPE_INT, "moving_s": TYPE_INT, "pin": TYPE_BOOL, "offer": TYPE_BOOL}
## How the stretch was driven (F 2026-12-22, the steering plan's step 3), on `session_end` alone, and kept
## in the checkpoint so a killed session says it too. `crashes` hits that took CRASH_MS or more, `tows`
## roadside assistance, `steer` the control in use at the end (slider, arrows, point, fixed, keys, pad),
## `handling` the car feel (settings.gd), `first_turn_s` the play second of the launch's first real
## turn (-1: none yet). The zoom (F 2026-12-23: "do they bring it closer still, or not?"): `zoom_N_s` the
## seconds the car moved with the view N m tall (follow_camera.gd VIEWS, check_stats keeps them the same;
## player-owned overhead only), `zoom_moves` the times the player changed it, `zoom_wants` the
## times they asked for closer with no closer step left. `camera_*_s` counts moving car seconds.
const DRIVING := {"crashes": TYPE_INT, "tows": TYPE_INT, "steer": TYPE_STRING, "handling": TYPE_INT, "first_turn_s": TYPE_INT, "first_m": TYPE_INT,
		"zoom_15_s": TYPE_INT, "zoom_20_s": TYPE_INT, "zoom_28_s": TYPE_INT, "zoom_35_s": TYPE_INT, "zoom_40_s": TYPE_INT, "zoom_50_s": TYPE_INT, "zoom_65_s": TYPE_INT, "zoom_80_s": TYPE_INT, 
		"zoom_moves": TYPE_INT, "zoom_wants": TYPE_INT,
		"camera_high_s": TYPE_INT, "camera_cabin_s": TYPE_INT, "camera_borrowed_s": TYPE_INT}
## A knock that takes this much speed (m/s, 18 km/h) is a crash; one crash per CRASH_GAP s of scraping.
const CRASH_MS := 5.0
const CRASH_GAP := 2.0
## Asking for closer this soon (s) after the last zoom is the end of the same pinch, not a new wish.
const WANT_GAP := 1.0
## A real turn: the car's heading TURN_DEG off what it was TURN_WINDOW samples (s) ago, driven, not spun.
const TURN_DEG := 60.0
const TURN_WINDOW := 5
const TURN_MIN_M := 8.0
const ATTEMPT_ROWS := ["offer_decision", "run_commit", "run_bank", "handoff", "first_drop"]
const DRIVE_ROWS := ["session_start", "session_end", "leg_end", "still_playing"]
## `ui_tap`: the buttons counted (hud.gd signal -> name), the play window and the cap a button.
const UI_TAPS := {"map_pressed": "map", "phone_pressed": "phone", "settings_pressed": "settings", "vehicle_pressed": "heli"}
const UI_TAP_S := 600.0
const UI_TAP_MAX := 3
## One metre between the existing 1 Hz car samples rules out stationary physics jitter.
const MOVING_M := 1.0

## The white list: event -> {property: type}. Anything else is dropped (`clean`).
const EVENTS := {
	"offer_decision": {"guided": TYPE_BOOL, "activity": TYPE_STRING, "run": TYPE_INT, "phase": TYPE_STRING, "decision": TYPE_STRING,
			"source": TYPE_STRING, "deliberate": TYPE_BOOL, "chapter": TYPE_STRING, "origin": TYPE_STRING},
	"run_commit": {"guided": TYPE_BOOL, "activity": TYPE_STRING, "run": TYPE_INT, "chapter": TYPE_STRING, "source": TYPE_STRING,
			"deliberate": TYPE_BOOL, "origin_launch": TYPE_INT, "origin_run": TYPE_INT},
	"run_bank": {"guided": TYPE_BOOL, "activity": TYPE_STRING, "run": TYPE_INT, "outcome": TYPE_STRING, "zl": TYPE_INT,
			"bonus": TYPE_INT, "medal": TYPE_STRING, "origin_launch": TYPE_INT, "origin_run": TYPE_INT},
	"handoff": {"guided": TYPE_BOOL, "activity": TYPE_STRING, "run": TYPE_INT, "chapter": TYPE_STRING, "action": TYPE_STRING,
			"next_run": TYPE_INT, "origin": TYPE_STRING},
	"stand_approach": {"distance_band": TYPE_STRING, "speed_band": TYPE_STRING, "assist": TYPE_BOOL,
			"seen": TYPE_BOOL, "outcome": TYPE_STRING},
	"first_drop": {"guided": TYPE_BOOL, "activity": TYPE_STRING, "run": TYPE_INT, "reason": TYPE_STRING,
			"door_m": TYPE_INT, "helps": TYPE_INT},
	"launch_stage": {"stage": TYPE_STRING, "ms": TYPE_INT, "cap_hit": TYPE_BOOL},
	## Android safety (2026-12-22): an earlier launch that never got to the game (launch_mark.gd): the loading
	## `stage` it had reached, its `seconds` from the start, `how` left (in the background when it ended)
	## or lost (on screen), and Android's own reason (exit_reason.gd; left out where the system has none).
	"launch_lost": {"stage": TYPE_STRING, "seconds": TYPE_INT, "how": TYPE_STRING, "exit": TYPE_STRING},
	"control_ready": {"fresh_save": TYPE_BOOL},
	"first_input": {"ms": TYPE_INT, "kind": TYPE_STRING},
	## Build 21 first minutes (F 13 Dec): a HUD button pressed (`what` UI_TAPS' names; `locked` a
	## HELI press refused before the first paid job), only in the first UI_TAP_S s of play of a run and
	## at most UI_TAP_MAX times a button; and each hint (hints.gd) going up and down (`how` shown,
	## done, timeout, cut).
	"ui_tap": {"what": TYPE_STRING, "locked": TYPE_BOOL, "t_play_s": TYPE_INT},
	## PLAY NOW on the full map (F 2026-12-25; does opening the map lead to a mission?): `how` shown (once an
	## opening), start or drive, the big card's mission `id` (its QUESTS row) and `slot`, why it was offered
	## (near, other, untried). The number to watch: map openings followed by an activity_start within two minutes.
	"play_now": {"how": TYPE_STRING, "id": TYPE_STRING, "slot": TYPE_STRING, "t_play_s": TYPE_INT},
	## A pixel scene (pixel_scene.gd): `how` shown, skipped or done, and how long it was up (F, 2026-12-31: do new
	## players watch who they are?).
	"film": {"id": TYPE_STRING, "how": TYPE_STRING, "ms": TYPE_INT},
	"hint": {"id": TYPE_STRING, "how": TYPE_STRING, "t_play_s": TYPE_INT},
	"session_start": {"fresh_save": TYPE_BOOL, "resumed": TYPE_BOOL, "zl": TYPE_INT, "load_ms": TYPE_INT,
			"title_ms": TYPE_INT, "quality": TYPE_STRING, "crashed_before": TYPE_BOOL},
	## A `how=lost` end (a session killed or crashed in the foreground, `_recover`) also carries the
	## crumbs of its last checkpoint (CRUMBS, slugs only) and `hang` (the streamer's wait word, when
	## the main thread was held by the worker: `worker_stuck`), and `exit`, Android's own reason (exit_reason.gd).
	"session_end": {"minutes_played": TYPE_FLOAT, "km_driven": TYPE_FLOAT, "zl_earned": TYPE_INT, "runs_done": TYPE_INT,
			"heli_pct": TYPE_INT, "how": TYPE_STRING, "activity": TYPE_STRING, "district": TYPE_STRING,
			"vehicle": TYPE_STRING, "sector": TYPE_STRING, "worker": TYPE_STRING, "venue": TYPE_STRING, "hang": TYPE_STRING,
			"crashes": TYPE_INT, "tows": TYPE_INT, "steer": TYPE_STRING, "handling": TYPE_INT, "first_turn_s": TYPE_INT, "first_m": TYPE_INT,
			"zoom_15_s": TYPE_INT, "zoom_20_s": TYPE_INT, "zoom_28_s": TYPE_INT, "zoom_35_s": TYPE_INT, "zoom_40_s": TYPE_INT, "zoom_50_s": TYPE_INT, "zoom_65_s": TYPE_INT, "zoom_80_s": TYPE_INT, 
			"zoom_moves": TYPE_INT, "zoom_wants": TYPE_INT,
			"camera_high_s": TYPE_INT, "camera_cabin_s": TYPE_INT, "camera_borrowed_s": TYPE_INT,
			"exit": TYPE_STRING},
	## A wait for the streamer's worker that held the main thread STUCK_MS or more and then ended
	## (`why` quit or jump, the worker's `sector`, `seconds` the whole wait).
	"stall": {"why": TYPE_STRING, "sector": TYPE_STRING, "seconds": TYPE_INT, "t_play_s": TYPE_INT},
	## Fix 3e (2026-12-10): with the governor's CPU work per frame (`cpu_ms`), its levels (`governor`,
	## "g2_c2", "_held" when a manual level or a test holds it) and the frame's triangles (`tris`).
## Where it was read (the A36 slowdown, 2026-12-25): PLACE from crumbs(), slugs only.
	"fps_sample": {"avg_fps": TYPE_FLOAT, "low_fps": TYPE_FLOAT, "draw_calls": TYPE_INT, "frame_cap": TYPE_INT,
			"minute": TYPE_INT, "quality": TYPE_STRING, "scale": TYPE_INT, "flying": TYPE_BOOL, "choice": TYPE_STRING,
			"t_play_s": TYPE_INT, "cpu_ms": TYPE_FLOAT, "governor": TYPE_STRING, "tris": TYPE_INT,
			"camera": TYPE_STRING, "camera_source": TYPE_STRING, "lens_lean": TYPE_BOOL,
			"worst_ms": TYPE_INT, "hitches": TYPE_INT, "heat": TYPE_INT, "vehicle": TYPE_STRING, "activity": TYPE_STRING,
			"district": TYPE_STRING, "sector": TYPE_STRING, "venue": TYPE_STRING},
	## Quality audit 2026-12-04 (the 200-player test): what each launch plays on, not only what was
	## changed (`setting`). `angle` and `zoom` are the stored overhead values (90 for the saved top view), `choice` auto or the level the
	## player picked, `quality` the level drawn, `camera` the view (camera rework 2026-12-05: CAMERAS), `auto_drop` Auto's saved steps down (quality_keep.gd).
	"settings_now": {"angle": TYPE_INT, "zoom": TYPE_INT, "camera": TYPE_STRING, "choice": TYPE_STRING, "quality": TYPE_STRING, "auto_drop": TYPE_INT, "auto_rise": TYPE_INT,
			"fps": TYPE_INT, "controls": TYPE_STRING, "pads": TYPE_INT, "handling": TYPE_INT, "grade": TYPE_INT,
			"traffic": TYPE_INT, "image_full": TYPE_BOOL, "text_large": TYPE_BOOL, "collide": TYPE_INT,
			"lane_assist": TYPE_BOOL, "calm": TYPE_BOOL},
	## The level drawn changed during play (`from` → `to`), by Auto (`choice` auto: a resume after a
	## struggling session, or the live steps) or by the player (`choice` the level picked). `why`
	## (build 20 T5): live_down / live_up (quality_keep.gd's live steps), rise_down (it could not hold the level above its own), view_back (a race's own camera is gone), resume, player.
	"quality_change": {"from": TYPE_STRING, "to": TYPE_STRING, "choice": TYPE_STRING, "t_play_s": TYPE_INT, "why": TYPE_STRING},
	"guide_beat": {"beat": TYPE_STRING, "how": TYPE_STRING, "t_play_s": TYPE_INT, "origin": TYPE_STRING},
	## First 10 minutes plan row 10 (2026-12-10): the session is still being played at `minute` 2, 5
	## and 10 of play (once each per launch), so "still playing 2 min after the title" needs no
	## session_end, which a killed app sends only at its next launch.
	"still_playing": {"minute": TYPE_INT, "t_play_s": TYPE_INT},
	## The funnel's bookends (stats thread 2026-11-21): the first job's start and its end (stage
	## start / end, once per install; `how` as activity_end), so a drop between the beats and the first job shows.
	"first_job": {"stage": TYPE_STRING, "activity": TYPE_STRING, "how": TYPE_STRING, "t_play_s": TYPE_INT},
	"activity_start": {"activity": TYPE_STRING, "job": TYPE_BOOL, "t_play_s": TYPE_INT},
	"activity_end": {"activity": TYPE_STRING, "job": TYPE_BOOL, "how": TYPE_STRING, "duration_s": TYPE_INT, "t_play_s": TYPE_INT},
	## Fun-drives sprint lane E (2026-12-10): one drive between two activities. `from` the activity
	## that ended it before (its tag, "start" for the session's first leg), `to` the one that began,
	## `how` started (a run began) or left (the app went away on the way; only legs of 10 s or more),
	## `seconds` of play on the way, `km` driven by car, `fly_s` seconds spent in the heli.
	"leg_end": {"from": TYPE_STRING, "to": TYPE_STRING, "how": TYPE_STRING, "seconds": TYPE_INT, "km": TYPE_FLOAT,
			"fly_s": TYPE_INT, "t_play_s": TYPE_INT, "eligible_s": TYPE_FLOAT, "candidate_n": TYPE_INT,
			"shown_n": TYPE_INT, "completed_n": TYPE_INT, "repeat_n": TYPE_INT, "suppressed_n": TYPE_INT,
			"max_gap_s": TYPE_FLOAT, "raw_max_gap_s": TYPE_FLOAT, "variant": TYPE_STRING},
	"street_result": {"kind": TYPE_STRING, "pb": TYPE_BOOL, "repeat": TYPE_BOOL, "band": TYPE_STRING, "shown": TYPE_BOOL},
	"chase_end": {"how": TYPE_STRING, "level": TYPE_INT, "seconds": TYPE_INT, "why": TYPE_STRING, "t_play_s": TYPE_INT},
	## The story funnel (plan v3 H, fix-plan v2 PR 2; median session 1.8 min): every answer to a
	## ringing call (`id` the questline it invites to, or the activity's tag for a plain job; `choice`
	## taken, declined, rang_out), and each chapter's start and result (`n` its number, `order` the
	## chapters done before it, `result` silver or gold). A run that ends with no result (bounced,
	## out, quit) shows in activity_end only, so the friend's next call is the retry.
	"call": {"id": TYPE_STRING, "activity": TYPE_STRING, "choice": TYPE_STRING, "t_play_s": TYPE_INT},
	"chapter_start": {"id": TYPE_STRING, "n": TYPE_INT, "order": TYPE_INT, "replay": TYPE_BOOL, "t_play_s": TYPE_INT,
			"previously_skipped": TYPE_BOOL, "earned": TYPE_INT},
	"chapter_done": {"id": TYPE_STRING, "n": TYPE_INT, "order": TYPE_INT, "result": TYPE_STRING, "replay": TYPE_BOOL,
			"duration_s": TYPE_INT, "t_play_s": TYPE_INT, "previously_skipped": TYPE_BOOL, "earned": TYPE_INT},
	"chapter_attempt_failed": {"id": TYPE_STRING, "phase": TYPE_STRING, "reason": TYPE_STRING, "failures": TYPE_INT, "active_s": TYPE_INT},
	"chapter_skip_offered": {"id": TYPE_STRING, "reason": TYPE_STRING, "failures": TYPE_INT, "stalled_s": TYPE_INT},
	"chapter_skip_decision": {"id": TYPE_STRING, "decision": TYPE_STRING, "surface": TYPE_STRING},
	"chapter_skipped": {"id": TYPE_STRING, "successor": TYPE_STRING, "cleared": TYPE_INT},
	"discover": {"kind": TYPE_STRING, "id": TYPE_STRING, "t_play_s": TYPE_INT},
	"garage": {"mode": TYPE_STRING, "action": TYPE_STRING, "id": TYPE_STRING, "price": TYPE_INT},
	## The player set off the trick of the load on the roof (roof_tricks.gd): `id` the load.
	"roof_trick": {"id": TYPE_STRING, "t_play_s": TYPE_INT},
	## Build 20 T5 (A4): the heli's outings. `heli_takeoff` where it went up (`district`, the
	## `activity` running, "" for free flight); `heli_landed` where it came down (`district`, `spot`
	## roof or ground) and the flight's `seconds`; `heli_end` a flight that ended any other way
	## (`how`: relocated, the car came back without a landing, e.g. a tow, a mission's swap) with
	## its `seconds`, so landings alone don't undercount flights.
	"heli_takeoff": {"district": TYPE_STRING, "activity": TYPE_STRING, "t_play_s": TYPE_INT},
	"heli_landed": {"t_play_s": TYPE_INT, "district": TYPE_STRING, "spot": TYPE_STRING, "seconds": TYPE_INT},
	"heli_end": {"how": TYPE_STRING, "district": TYPE_STRING, "seconds": TYPE_INT, "t_play_s": TYPE_INT},
	"radio": {"station": TYPE_STRING},
	"setting": {"key": TYPE_STRING, "value": TYPE_STRING, "camera": TYPE_STRING, "source": TYPE_STRING, "view_s": TYPE_INT},
	"save_problem": {"kind": TYPE_STRING},
}
## The settings whose changes are counted (`setting`): the choices, never a slider's every step.
const SETTING_KEYS := ["controls", "pads", "quality", "traffic", "lang", "fps", "collide", "soft_fences",
		"handling", "angle", "grade", "text_large", "calm", "color_safe", "vibration", "stop_assist",
		"left_handed", "lane_assist", "chatter", "zones", "time", "weather"]
## The SDK's default properties that stay on the phone.
const STRIPPED := ["$locale"]
## iPhone model code -> readable name (slug), for the `device_name` super property. A code that is
## not here (a new phone, an iPad, an Android phone) is sent as its own slug: Android's code is
## Build.MODEL (e.g. sm-s918b); Godot has no call for the maker, so the model alone is what there is.
const IPHONES := {
	"iPhone10,1": "iphone_8", "iPhone10,4": "iphone_8", "iPhone10,2": "iphone_8_plus", "iPhone10,5": "iphone_8_plus",
	"iPhone10,3": "iphone_x", "iPhone10,6": "iphone_x", "iPhone11,2": "iphone_xs", "iPhone11,4": "iphone_xs_max",
	"iPhone11,6": "iphone_xs_max", "iPhone11,8": "iphone_xr", "iPhone12,1": "iphone_11", "iPhone12,3": "iphone_11_pro",
	"iPhone12,5": "iphone_11_pro_max", "iPhone12,8": "iphone_se_2", "iPhone13,1": "iphone_12_mini", "iPhone13,2": "iphone_12",
	"iPhone13,3": "iphone_12_pro", "iPhone13,4": "iphone_12_pro_max", "iPhone14,2": "iphone_13_pro", "iPhone14,3": "iphone_13_pro_max",
	"iPhone14,4": "iphone_13_mini", "iPhone14,5": "iphone_13", "iPhone14,6": "iphone_se_3", "iPhone14,7": "iphone_14",
	"iPhone14,8": "iphone_14_plus", "iPhone15,2": "iphone_14_pro", "iPhone15,3": "iphone_14_pro_max", "iPhone15,4": "iphone_15",
	"iPhone15,5": "iphone_15_plus", "iPhone16,1": "iphone_15_pro", "iPhone16,2": "iphone_15_pro_max", "iPhone17,1": "iphone_16_pro",
	"iPhone17,2": "iphone_16_pro_max", "iPhone17,3": "iphone_16", "iPhone17,4": "iphone_16_plus", "iPhone17,5": "iphone_16e",
	"iPhone18,1": "iphone_17_pro", "iPhone18,2": "iphone_17_pro_max", "iPhone18,3": "iphone_17", "iPhone18,4": "iphone_air",
}
## Where the iOS app runs on a Mac (Apple silicon "iPhone app on Mac"): macOS presents it as an iPad
## (F's M4 Pro sent iPad8,6) with a Mac GPU, read by MacMode.detect; these prefixes are the ids that
## are a Mac whatever the GPU says. Both are tagged `platform=mac_ios_app`.
const MAC_PREFIXES := ["iphone99,", "ipad99,", "mac", "macbook", "imac"]
## Written every CHECKPOINT seconds while a session runs, deleted when it ends in order (`pause`): a file
## still there at the next launch is a session that was killed or crashed in the foreground.
const CHECKPOINT_PATH := "user://play_stats_session.json"
const CHECKPOINT := 15.0
## The crash and hang crumbs (architecture audit C1, 2026-11-30): where the player was at the last
## checkpoint, written into it and sent with a lost session's end. Slugs only, never a position.
const CRUMBS := ["activity", "district", "vehicle", "sector", "worker", "venue"]
## The crumbs an `fps_sample` carries, so a slow phone names its place (the sector is a 512 m map cell).
const PLACE := ["activity", "district", "vehicle", "sector", "venue"]
## The settings flag file for F's own devices: the DEV page's "test device" toggle sets
## settings `test_device`; PostHog's filter drops events with `test_device = true`.
## A string property: a short slug, so no free text (a name, a sentence) can leave by mistake.
const SLUG_MAX := 32

var mode: int = Mode.OFF
## What was tracked, newest last (the last LOG_KEEP), for the checks.
var tracked: Array = []
const LOG_KEEP := 200

## Handed in by main.gd (`watch`).
var wallet: Node
var car: Node3D
## True while the player flies (main.gd's `flying`).
var is_flying: Callable = func() -> bool: return false
## Perf thread (2026-11-19), from main.gd's `look`: the level drawn now ("High", "Experimental"),
## the image's screen pixels per image pixel, the frame cap (60 on an iPhone, where Engine.max_fps
## is 0); and the launch's milliseconds from the engine's start to the start's sectors in (0: none).
var quality_now: Callable = func() -> String: return ""
var image_scale: Callable = func() -> int: return 0
var frame_cap: Callable = func() -> int: return Engine.max_fps
## The picture main actually placed: [camera slug, owner slug, lean street shaders].
var camera_now: Callable = func() -> Array: return ["classic", "player", false]
## main.gd's Settings (`watch`), for the launch's snapshot (`settings_now`) and Auto vs the player's pick.
var settings: Object
## The frame governor (governor.gd, main.gd's), for fps_sample's cpu_ms and levels; null in a check.
var governor: Object
## The level drawn at the last second (`_second`), to see it change.
var _quality_was := ""
var load_ms := 0
var _launch: Launch
var _hud: Object
var _pinned: Callable
var _opening_pending := false
var _fresh_save := false
## Monotonic time includes reading paused screens. Only app backgrounding stops this clock.
var _foreground_start := -1
var _control_pos := Vector3.INF
var _moving_start := 0
var _leg_moving_start := 0

var _sdk: Node
var _setting_on := true
## The city was entered, even if the player chose to keep stats off.
var _in_game := false
var _begun := false
var _ended := true
var _play := 0.0
var _tick := 0.0
var _last_pos := Vector3.INF
var _km := 0.0
var _fly_s := 0.0
## `_play` when this stretch began (begin): the launch, or the last resume from the background.
var _play0 := 0.0
var _zl0 := 0
var _runs := 0
var _fps: Array[float] = []
## Build 20 T5 (hunt B-07): per second of the fps window, its longest frame (ms) and its hitches
## (frames over HITCH_MS), from the real frame times, so a sample names the stalls its 1 s averages hide.
var _worst: Array[int] = []
var _hitch: Array[int] = []
var _sec_worst := 0.0
var _sec_hitch := 0
## The quality, flight state and effective camera of the current FPS window.
var _fps_state: Array = []
var _fps_camera_cut := false
var _view_seconds := 0
## Why the next level change happens (quality_keep.gd, main.gd set it just before; "" = the player).
var change_why := ""
## The heli's flight: when it went up (play seconds, -1 on the ground) and whether it landed.
var _fly_t0 := -1.0
var _landed_now := false
var _heli: Node3D = null
var _fps_sent := 0
## The play minutes `still_playing` reports, and how many of them this launch has sent.
const PLAYING_AT := [2, 5, 10]
var _playing_sent := 0
## The guide (first10.gd), for the `opening` super property at `begin`.
var _first10: Object = null
var _opening := ""
var _supers: Dictionary = {}
var _key: Dictionary = {}
var _checkpoint_t := 0.0
## The DRIVING counts of this stretch, and the launch's first turn.
var _crashes := 0
var _tows := 0
var _crash_at := -INF
var _first_turn_s := -1
## This stretch's zoom: seconds driven by view step (VIEWS' order), changes, asks past the closest.
var _zoom_s: Array[int] = []
var _zoom_moves := 0
var _zoom_wants := 0
var _zoom_at := -INF
var _camera_high_s := 0
var _camera_cabin_s := 0
var _camera_borrowed_s := 0
var _headings := PackedFloat32Array()
var _heading_m := PackedFloat32Array()
## A session found unfinished at launch (`_recover`): the next `begin` says so.
var _crashed_before := false
var _test_device := false
## Handed in by main.gd (`watch`) for the crumbs; any of them may be missing.
var _activities: Object
var _districts: Object
var _boats: Object
var _venues: Object
var _streamer: Object
## The streamer's wait word while its worker holds the main thread (`_on_worker_stuck`), else "".
var _hang := ""
## The leg being driven (`leg_end`): open between one activity's end (or the session's start) and the
## next one's start; its source tag, play seconds, metres by car and seconds in the heli.
var _leg_open := false
var _leg_paused := false
var _leg_from := "start"
var _leg_s := 0.0
var _leg_m := 0.0
var _leg_fly := 0.0
var _road_variant := "off"
var _exposure := {}
var _eligible_gap := 0.0
var _raw_gap := 0.0


func _init(launch := Launch.new()) -> void:
	name = "PlayStats"
	_launch = launch


## The rule for this run (pure: check_stats tests it). `flag`: --stats= ("", "log", "send", "off").
static func mode_for(debug: bool, persistent: bool, setting_on: bool, flag: String, has_key: bool) -> int:
	if flag == "off" or not setting_on:
		return Mode.OFF
	if flag == "log":
		return Mode.LOG
	if flag == "send":
		return Mode.SEND if has_key else Mode.LOG
	if debug or not persistent or not has_key:
		return Mode.OFF
	return Mode.SEND


## A short lower-case slug (Polish letters folded, spaces to "_"), or "" when it would not be one.
static func slug(text: String) -> String:
	var s := text.to_lower().strip_edges()
	var fold := {"ą": "a", "ć": "c", "ę": "e", "ł": "l", "ń": "n", "ó": "o", "ś": "s", "ź": "z", "ż": "z", " ": "_"}
	for k: String in fold:
		s = s.replace(k, fold[k])
	if s.is_empty() or s.length() > SLUG_MAX:
		return ""
	for c in s:
		if not (c >= "a" and c <= "z") and not (c >= "0" and c <= "9") and not c in ["_", "-", "."]:
			return ""
	return s


## The readable name of a model code (pure): IPHONES, else the code as a slug ("." for ","), else "".
static func device_name(model: String) -> String:
	if IPHONES.has(model):
		return str(IPHONES[model])
	return slug(model.replace(",", "."))


## True when the model code is a Mac running the iPhone/iPad app (pure).
static func is_mac_model(model: String) -> bool:
	var m := model.to_lower()
	for p: String in MAC_PREFIXES:
		if m.begins_with(p):
			return true
	return false


## The `platform` super property (pure): "ios", "android", "mac_ios_app" (an iOS app on a Mac), or the
## engine's name lower-cased.
## The GPU as a short slug: family, model and (Mali) cores from Tiers.gpu_id, else the adapter's name
## without Godot's bracketed suffix ("Apple A18 Pro GPU (Apple9)" is apple_a18_pro_gpu; with the
## brackets the slug was refused, so every iOS event went without a gpu until 2026-12-20).
static func gpu_slug(adapter: String) -> String:
	var g := Tiers.gpu_id(adapter)
	if str(g["family"]) == "":
		return slug(MacMode.chip(adapter).replace(" ", "_"))
	var s := "%s_%s" % [g["family"], g["model"]]
	if int(g["cores"]) > 0:
		s += "_mc%d" % int(g["cores"])
	return slug(s)


## "auto" while Auto chooses, else the level the player picked (a slug), "" with no settings.
func choice_name() -> String:
	if settings == null:
		return ""
	var q := int(settings.quality)
	return "auto" if q == Tiers.AUTO else "blocks" if q == Tiers.BLOCKS else slug(Tiers.NAMES[q]) if q >= 0 and q < Tiers.NAMES.size() else str(q)


## The camera views' names (follow_camera.gd VIEW_*) for `settings_now`.
const CAMERAS := ["classic", "top", "aerial", "rising", "top_follow", "chase", "cabin", "high"]


static func camera_name(view: int) -> String:
	return CAMERAS[view] if view >= 0 and view < CAMERAS.size() else str(view)


## The launch's snapshot of the settings played on (`settings_now`).
func snapshot() -> Dictionary:
	if settings == null:
		return {}
	var s: Object = settings
	var top := int(s.camera_view) == FollowCamera.VIEW_TOP_DOWN
	return {"angle": 90 if top else roundi(float(s.pitch)), "zoom": roundi(float(s.view)), "camera": camera_name(int(s.camera_view)), "choice": choice_name(), "quality": str(quality_now.call()),
			"auto_drop": int(s.auto_drop), "auto_rise": int(s.auto_rise), "fps": int(s.fps), "controls": str(s.controls), "pads": int(s.pads),
			"handling": int(s.handling), "grade": int(s.grade), "traffic": int(s.traffic), "image_full": bool(s.image_full),
			"text_large": bool(s.text_large), "collide": int(s.collide), "lane_assist": bool(s.lane_assist), "calm": bool(s.calm)}


static func platform_for(os_name: String, model: String, adapter := "") -> String:
	var n := os_name.to_lower()
	if n == "ios" and (is_mac_model(model) or MacMode.detect(os_name, model, adapter)):
		return "mac_ios_app"
	return n


## The white list applied (pure): {} with "event" missing when the event is not on it.
static func clean(event: String, props: Dictionary) -> Dictionary:
	if not EVENTS.has(event):
		return {}
	if event == "street_result":
		var bands := {"radar": ["slow", "mid", "fast"], "street": ["short", "medium", "long"]}
		if props.get("band") not in bands.get(props.get("kind"), []):
			return {}
	if event == "leg_end" and props.has("variant") and props.variant not in ["off", "roads", "roads_radio", "slice1"]:
		return {}
	if event == "offer_decision" and props.get("decision") not in ["shown", "accepted", "refused", "expired", "displaced", "blocked"]:
		return {}
	if event == "handoff" and props.get("action") not in ["shown", "play", "later", "expired", "blocked", "started", "interrupted"]:
		return {}
	if event in ["chapter_attempt_failed", "chapter_skip_offered", "chapter_skip_decision", "chapter_skipped"] \
			and StoryArc.number(str(props.get("id", ""))) == 0:
		return {}
	if event == "chapter_attempt_failed" and props.get("reason") != "eliminated":
		return {}
	if event == "chapter_skip_offered" and props.get("reason") not in ["failures", "stalled"]:
		return {}
	if event == "chapter_skip_decision" and (props.get("decision") not in ["retry", "cancel", "confirm", "blocked"] \
			or props.get("surface") not in ["phone", "result"]):
		return {}
	if event == "chapter_skipped" and str(props.get("successor", "")) != "none" \
			and StoryArc.number(str(props.get("successor"))) == 0:
		return {}
	if event == "stand_approach" and props.get("outcome") not in ["entered", "passed", "turned"]:
		return {}
	if event == "first_drop" and props.get("reason") not in ["x", "stuck", "not_now", "drove_off", "expired"]:
		return {}
	if event == "run_bank" and props.get("outcome") not in ["done", "won", "lost"]:
		return {}
	if event == "launch_stage" and not props.get("stage") in STAGES:
		return {}
	var allowed: Dictionary = EVENTS[event]
	var out := {}
	for k: String in props:
		var kind: int = allowed.get(k, CLOCK.get(k, TYPE_NIL))
		if kind == TYPE_NIL and event in DRIVE_ROWS:
			kind = DRIVE.get(k, TYPE_NIL)
		if kind == TYPE_NIL:
			continue
		var v: Variant = props[k]
		match kind:
			TYPE_BOOL:
				out[k] = bool(v)
			TYPE_INT:
				out[k] = clampi(int(v), 0, 2147483647) if k == "ms" or CLOCK.has(k) or event in ATTEMPT_ROWS else int(v)
			TYPE_FLOAT:
				out[k] = snappedf(float(v), 0.1)
			TYPE_STRING:
				var s := slug(str(v))
				if not s.is_empty():
					out[k] = s
	return {"event": event, "props": out}


## Reads the token file; {} without one.
## "0.1 (14, 839dfd2)": the version, the build and its commit (PostHog's app_build, the feedback
## card's `build`); `commit` false gives "0.1 (14)" (Settings' subtitle, fix 3a 2026-12-10).
static func build_name(path := BUILD_STAMP, commit := true) -> String:
	var version := str(ProjectSettings.get_setting("application/config/version", ""))
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if not d is Dictionary:
		return version + " (dev)"
	var sha := str((d as Dictionary).get("commit", "")) if commit else ""
	return "%s (%s%s)" % [version, str((d as Dictionary).get("build", "dev")), ", " + sha if sha != "" else ""]


static func read_key(path := KEY_PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()  # not JSON.parse_string: a broken file is no token, not an engine error
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		return {}
	var d: Variant = json.data
	if not d is Dictionary or not str(d.get("api_key", "")).begins_with("phc_"):
		return {}
	return d


## Start for this run. Return the effective stats preference so Settings agrees with the SDK.
## `supers`: platform, lang, quality_tier, controls.
func setup(debug: bool, persistent: bool, setting_on: bool, flag: String, supers: Dictionary) -> bool:
	_key = read_key()
	_setting_on = setting_on
	mode = mode_for(debug, persistent, setting_on, flag, not _key.is_empty())
	if mode == Mode.LOG and state_path == STATE_PATH:
		state_path = ""  # Debug logs must not advance the install's real launch counter.
	_supers = {}
	var model := OS.get_model_name()
	var dn := device_name(model)
	if not dn.is_empty():
		_supers["device_name"] = dn
	# Stats thread 2026-11-21: the model and OS version are always set (the SDK's `$device_model` was
	# empty before 18 Nov and on the lifecycle events), as plain slugs beside the SDK's own.
	var ms := slug(model.replace(",", "."))
	if not ms.is_empty():
		_supers["device_model"] = ms
	var osv := slug(OS.get_version().replace(" ", "_"))
	if not osv.is_empty():
		_supers["os_version"] = osv
	var os_name := OS.get_name()
	var adapter := RenderingServer.get_video_adapter_name()
	_supers["platform"] = platform_for(os_name, model, adapter)
	# Quality audit 2026-12-04: the GPU (Tiers.gpu_id: mali_g52_mc2, adreno_610) and the RAM, so fps
	# and the Auto level split by the thing that decides them, not only by phone model.
	var gpu := gpu_slug(adapter)
	if not gpu.is_empty():
		_supers["gpu"] = gpu
	_supers["ram_gb"] = str(roundi(Tiers.ram_gib()))
	for k: String in supers:
		if supers[k] is bool:
			_test_device = bool(supers[k]) if k == "test_device" else _test_device
			continue
		var s := slug(str(supers[k]))
		if not s.is_empty() and k != "platform":
			_supers[k] = s
	if _supers["platform"] == "mac_ios_app":
		_supers["device_name"] = "mac_ios_app"
	_supers["test_device"] = _test_device
	if mode == Mode.SEND:
		_start_sdk()
	set_process(mode != Mode.OFF)
	return _setting_on


## Start the SDK. Only an explicit ON press can reverse a stored opt-out.
func _start_sdk(explicit_opt_in := false) -> void:
	if _sdk != null or _key.is_empty():
		return
	var c: Resource = PostHogConfigScript.new()
	c.api_key = str(_key["api_key"])
	c.host = str(_key.get("host", HOST))
	c.person_profiles = 2  # PostHogConfig.PersonProfiles.NEVER
	c.capture_exceptions = false
	c.capture_exceptions_in_editor = false
	c.preload_feature_flags = false
	c.send_feature_flag_event = false
	c.send_default_person_properties_for_flags = false
	c.flush_on_quit = false  # main.gd's _notification flushes; the SDK must not own the quit
	c.capture_application_lifecycle_events = true
	c.app_build = build_name()
	c.before_send = _before_send
	_sdk = PostHogScript.new()
	_sdk.name = "PostHog"
	add_child(_sdk)
	if not _sdk.setup(c):
		push_warning("play_stats.gd: PostHog setup failed; no stats this run")
		_sdk.queue_free()
		_sdk = null
		mode = Mode.OFF
		return
	if _sdk.is_opted_out:
		# Astra bug hunt 2026-12-07 A17: a stale settings file must not reverse an opt-out.
		if not explicit_opt_in:
			_setting_on = false
			mode = Mode.OFF
			return
		_sdk.opt_in()
	for k: String in _supers:
		_sdk.register(k, _supers[k])


## DEV → "Test device (stats)": F's own devices, so PostHog can filter them out.
func set_test_device(on: bool) -> void:
	_test_device = on
	_supers["test_device"] = on
	if _sdk != null:
		_sdk.register("test_device", on)


func _before_send(event: Dictionary) -> Variant:
	if mode != Mode.SEND:
		return null  # No new SDK lifecycle events during the opt-out flush grace period.
	var p: Dictionary = event.get("properties", {})
	for k: String in STRIPPED:
		p.erase(k)
	# The SDK's own startup events (Application Installed / Opened) are captured before `register`:
	# the supers go on every event from here, so the model and platform are never missing.
	for k: String in _supers:
		if not p.has(k):
			p[k] = _supers[k]
	event["properties"] = p
	return event


## The game's systems, once they are built: each one that is there is listened to.
func watch(ctx: Dictionary) -> void:
	wallet = ctx.get("wallet")
	car = ctx.get("car")
	_hud = ctx.get("hud")
	if car != null and car.has_signal("bumped"):
		car.bumped.connect(_on_bumped)
	if car != null and car.has_signal("towed"):
		car.towed.connect(func() -> void: _tows += 1)
	_pinned = ctx.get("pinned", Callable())
	var roads: Object = ctx.get("street_records")
	if roads != null:
		_road_variant = "roads"
		roads.exposure.connect(_road_exposure)
		roads.measuring = func() -> bool: return mode != Mode.OFF and _begun and not _ended and _leg_open
	var stories: Object = ctx.get("stories")
	if stories != null:
		stories.track = track
	if _hud != null:
		_hud.first_drive_input.connect(_on_drive_input)
		for sig: String in UI_TAPS:
			if _hud.has_signal(sig):
				_hud.connect(sig, _ui_tap.bind(str(UI_TAPS[sig]), false))
		if _hud.has_signal("heli_refused"):
			_hud.heli_refused.connect(_ui_tap.bind("heli", true))
	var hints: Object = ctx.get("hints")
	if hints != null and hints.has_signal("changed"):
		hints.changed.connect(_on_hint)
	var title: Object = ctx.get("title")
	if title != null:
		title.prompt_ready.connect(_on_prompt_ready)
		title.dismissed.connect(_on_dismissed.bind(title))
	if mode != Mode.OFF:
		_count_launch()
		_stage("boot_ready", int(ctx.get("boot_ms", -1)))
		_launches_lost()
	else:
		LaunchMark.settled()  # nobody to tell
	settings = ctx.get("settings")
	var fcam: Object = ctx.get("fcam")
	if fcam != null:
		fcam.zoomed.connect(_on_zoomed)
	governor = ctx.get("governor")
	if ctx.get("is_flying") is Callable:
		is_flying = ctx["is_flying"]
	if ctx.get("camera_now") is Callable:
		camera_now = ctx["camera_now"]
	if ctx.get("look") is Callable:  # main.gd: [the level's name, the image's scale, the frame cap]
		var look: Callable = ctx["look"]
		quality_now = func() -> String: return str(look.call()[0])
		image_scale = func() -> int: return int(look.call()[1])
		frame_cap = func() -> int: return int(look.call()[2])
	var activities: Object = ctx.get("activities")
	_activities = activities
	_districts = ctx.get("districts")
	_boats = ctx.get("boat_race")
	_venues = ctx.get("venues")
	_streamer = ctx.get("streamer")
	if _streamer != null and _streamer.has_signal("worker_stuck"):
		_streamer.worker_stuck.connect(_on_worker_stuck)
	if activities != null and activities.has_signal("run_started"):
		activities.run_started.connect(_on_run_started)
		if activities.has_signal("attempt"):
			activities.attempt.connect(_attempt)
		if wallet != null and wallet.has_signal("race_paid"):
			wallet.race_paid.connect(_race_paid)
		activities.run_ended.connect(_on_run_ended)
		if activities.has_signal("call_answered"):
			activities.call_answered.connect(_on_call)
	var police: Object = ctx.get("police")
	if police != null:
		police.chase_ended.connect(func(how: String) -> void:
			var c: Dictionary = police.last_chase
			track("chase_end", {"how": how, "level": c["level"], "seconds": c["secs"], "why": c["why"], "t_play_s": _play}))
	var first10: Object = ctx.get("first10")
	_first10 = first10
	if first10 != null:
		if first10.has_signal("lesson_hint"):
			first10.lesson_hint.connect(_on_hint)
		if first10.has_signal("stand_approach"):
			first10.stand_approach.connect(func(facts: Dictionary) -> void:
				facts["assist"] = settings != null and bool(settings.stop_assist)
				track("stand_approach", facts))
			first10.race_choice.connect(_race_choice)
		first10.beat.connect(func(id: String, how: String, at: float) -> void:
			track("guide_beat", {"beat": id, "how": how, "t_play_s": at}))
	var tajny: Object = ctx.get("tajny")  # the Tajny klient opening's beats ("tk_*"), in the guide's funnel
	if tajny != null:
		tajny.beat.connect(func(id: String, how: String, at: float) -> void:
			var fields := {"beat": id, "how": how, "t_play_s": at}
			if id in ["tk_call", "tk_declined"]:
				fields["origin"] = str(Messages.CallOrigin.keys()[tajny.call_origin]).to_lower()
			track("guide_beat", fields))
	var districts: Object = ctx.get("districts")
	if districts != null:
		districts.discovered.connect(func(id: String, _card: bool) -> void:
			track("discover", {"kind": "district", "id": id, "t_play_s": _play}))
	var eggs: Object = ctx.get("egg_book")
	if eggs != null:
		eggs.found.connect(func(id: String) -> void: track("discover", {"kind": "egg", "id": id, "t_play_s": _play}))
	var napkin: Object = ctx.get("napkin")
	if napkin != null:
		napkin.ticked.connect(func(id: String) -> void: track("discover", {"kind": "napkin", "id": id, "t_play_s": _play}))
	var garage: Object = ctx.get("garage")
	if garage != null:
		garage.opened.connect(func() -> void:
			var place: String = garage.mode
			track("garage", {"mode": place, "action": "visit" if place == "garage" else "open", "price": 0}))
		garage.shop_action.connect(func(action: String, id: String, price: int) -> void:
			track("garage", {"mode": garage.mode, "action": action, "id": id, "price": price}))
	var roof_tricks: Object = ctx.get("roof_tricks")
	if roof_tricks != null:
		roof_tricks.tricked.connect(func(id: String) -> void: track("roof_trick", {"id": id, "t_play_s": _play}))
	var heli: Object = ctx.get("heli")
	if heli != null:
		_heli = heli as Node3D
		heli.landed.connect(_on_landed)
	var radio: Object = ctx.get("radio")
	if radio != null:
		radio.station_changed.connect(func(_i: int, info: Dictionary) -> void:
			if _begun:
				track("radio", {"station": str(info.get("id", "off"))}))
	var panel: Object = ctx.get("panel")
	if panel != null:
		panel.changed.connect(_on_setting)
	if wallet != null and wallet.has_signal("save_failed"):
		wallet.save_failed.connect(func(_e: int) -> void: track("save_problem", {"kind": "failed"}))
	var note: String = str(ctx.get("save_note", ""))
	if note != "":
		_pending_note = note

var _pending_note := ""


## The launches that never got to the game, sent as soon as this one has the statistics up (before
## the title is ready). Android's reason is the last process's, so only the newest can carry it.
func _launches_lost() -> void:
	var rows := LaunchMark.owed
	for i in rows.size():
		var props := {"stage": rows[i]["stage"], "seconds": rows[i]["seconds"], "how": rows[i]["how"]}
		if i == rows.size() - 1:
			_exit_told = true
			props["exit"] = ExitReason.last(int(rows[i]["at"]))
		track("launch_lost", props)
	if not rows.is_empty():
		flush()
	LaunchMark.settled()


## The last process's reason went out with a lost launch: an older lost session must not carry it too.
var _exit_told := false


## Boot already recorded its tick before any analytics code loaded. Missing stages (test
## flags) are skipped. Never replay earlier stamps on a resume, opt-in or scene reload.
func _stage(stage: String, ms: int, cap_hit := false) -> void:
	var index := STAGES.find(stage)
	if mode == Mode.OFF or _launch.controlled or ms < 0 or index <= _launch.stage:
		return
	_launch.stage = index
	track("launch_stage", {"stage": stage, "ms": ms, "cap_hit": cap_hit})


func _on_prompt_ready(ms: int, cap_hit: bool) -> void:
	_stage("title_ready", ms, cap_hit)


func _on_dismissed(title: Object) -> void:
	_stage("title_dismissed", title.dismissed_ms)


## A pixel scene went up or ended (pixel_scene.gd `report`).
func film(id: String, how: String, ms: int) -> void:
	track("film", {"id": id, "how": how, "ms": ms})


## Both playing the opening through and skipping it return control here.
func opening_ended() -> void:
	if not _opening_pending:
		return
	_opening_pending = false
	var now := Time.get_ticks_msec()
	_stage("opening_ended", now)
	_control_ready(now)


func _control_ready(now: int) -> void:
	if mode == Mode.OFF or _ended:
		return
	_foreground_start = now
	if is_instance_valid(car) and car.is_inside_tree() and not is_flying.call():
		_control_pos = car.global_position
	if not _launch.controlled:
		_launch.controlled = true
		_launch.input_pending = true
		track("control_ready", {"fresh_save": _fresh_save})
	if _hud != null:
		_hud.await_drive_input = _launch.input_pending


func _on_hint(id: String, how: String) -> void:
	if _begun:
		track("hint", {"id": id, "how": how, "t_play_s": int(_play)})


func _on_drive_input() -> void:
	if mode == Mode.OFF or _ended or not _launch.input_pending:
		return
	_launch.input_pending = false
	track("first_input", {"ms": _foreground_ms(), "kind": str(_hud.input_kind) if _hud != null and "input_kind" in _hud else ""})


## `ui_tap`'s presses so far this run, by name.
var _taps := {}


func _ui_tap(what: String, locked: bool) -> void:
	if not _begun or _play >= UI_TAP_S or int(_taps.get(what, 0)) >= UI_TAP_MAX:
		return
	_taps[what] = int(_taps.get(what, 0)) + 1
	track("ui_tap", {"what": what, "locked": locked, "t_play_s": int(_play)})


## full_map.gd `play_noted` (play_start.gd joins it): PLAY NOW shown or used.
func play_now(how: String, offer: Dictionary) -> void:
	if _begun:
		track("play_now", {"how": how, "id": str(offer.get("id", "")), "slot": str(offer.get("slot", "")), "t_play_s": int(_play)})


func _foreground_ms() -> int:
	return _launch.foreground_ms + (Time.get_ticks_msec() - _foreground_start if _foreground_start >= 0 else 0)


func _stop_clock() -> void:
	_launch.foreground_ms = _foreground_ms()
	_foreground_start = -1
	_control_pos = Vector3.INF
	if _hud != null:
		_hud.await_drive_input = false


## The player is in the game (the title went, or there was none).
func begin(resumed := false, opening := false) -> void:
	# The guide may finish before a mid-drive opt-in. Remember the launch locally even when off.
	if not resumed and not _in_game and _first10 != null and _first10.has_method("opening_path"):
		_opening = str(_first10.call("opening_path"))
	_in_game = true
	if mode == Mode.OFF or not _ended:
		return
	var now := Time.get_ticks_msec()
	_count_launch()
	_launch.stretch += 1
	_moving_start = _launch.moving_s
	if not resumed:
		_opening_pending = opening
	_begun = true
	_ended = false
	PixelScene.report = film
	_km = 0.0
	_fly_s = 0.0
	_runs = 0
	_crashes = 0
	_tows = 0
	_zoom_s.assign(FollowCamera.VIEWS.map(func(_v: float) -> int: return 0))
	_zoom_moves = 0
	_zoom_wants = 0
	_view_seconds = 0
	_camera_high_s = 0
	_camera_cabin_s = 0
	_camera_borrowed_s = 0
	_fps_state.clear()
	_fps_camera_cut = false
	_headings.clear()
	_heading_m.clear()
	_last_pos = Vector3.INF
	if not resumed:
		_leg_reset("start")
	elif _leg_paused:
		_leg_reset("resume")
	_leg_paused = false
	_zl0 = int(wallet.zl) if wallet != null else 0
	if not resumed:
		_play = 0.0
		_playing_sent = 0
		_crash_at = -INF
		_zoom_at = -INF
		_first_turn_s = -1
	if _opening != "":
		set_super("opening", _opening)
	_play0 = _play  # this stretch's start: session_end counts from here, not from the launch
	var fresh: bool = wallet != null and wallet.has_method("has_progress") and not wallet.has_progress()
	if not resumed:
		_fresh_save = fresh
	_recover()
	# title_ms: engine start to the tap on "tap to drive" (a launch only; 0 after a resume).
	track("session_start", {"fresh_save": fresh, "resumed": resumed, "zl": _zl0, "load_ms": load_ms,
			"title_ms": 0 if resumed else Time.get_ticks_msec(), "quality": str(quality_now.call()),
			"crashed_before": _crashed_before})
	_crashed_before = false
	if not _opening_pending and (not resumed or _launch.controlled):
		_control_ready(now)
	# Hunt B-21: a resume keeps the level from before the background, so a step Auto took on the way
	# back (quality_keep.gd `resumed`) is a quality_change, not the new starting point.
	if not resumed or _quality_was == "":
		_quality_was = str(quality_now.call())
	if not resumed and settings != null:
		track("settings_now", snapshot())
	_checkpoint_t = 0.0
	_write_checkpoint()
	load_ms = 0  # a resume after the background is not a launch
	if _pending_note != "":
		track("save_problem", {"kind": _pending_note})
		_pending_note = ""


## The app goes to the background or closes: the session's summary, then everything queued is sent.
func pause(zl_before_reset: Variant = null) -> void:
	if mode == Mode.OFF:
		return
	if not _begun:
		flush()  # Leaving while the title is up still has boot and possibly title_ready.
		return
	if _ended:
		return
	_stop_clock()
	_ended = true
	_leg_paused = _leg_open
	_leg_close("left", "", 10.0)
	_drop_checkpoint()  # ended in order: the session_end below is queued on the disk
	var minutes := _stretch() / 60.0
	var zl := int(zl_before_reset) if zl_before_reset != null else (int(wallet.zl) if wallet != null else 0)
	track("session_end", {"minutes_played": minutes, "km_driven": _km / 1000.0,
			"zl_earned": zl - _zl0, "runs_done": _runs,
			"heli_pct": int(round(100.0 * _fly_s / maxf(_stretch(), 1.0))), "how": "end"})
	flush()


## This stretch of play in seconds (since the launch or the last resume): what one session_end
## counts, so the stretches of one launch add up to its play and never count a minute twice.
func _stretch() -> float:
	return maxf(_play - _play0, 0.0)


## Back from the background: a new stretch of play (the play clock goes on).
func resume() -> void:
	if _begun and _ended:
		begin(true)


## A session file from an earlier run, still there: that run was killed or crashed in the foreground
## (an end in order deletes it, `pause`). Its play time so far is sent as a session_end `how=lost`, so
## play length is not missing for the sessions that never reached a pause.
func _recover() -> void:
	if not FileAccess.file_exists(CHECKPOINT_PATH):
		return
	var json := JSON.new()
	var ok := json.parse(FileAccess.get_file_as_string(CHECKPOINT_PATH)) == OK
	_drop_checkpoint()
	if not ok or not json.data is Dictionary:
		return
	var d: Dictionary = json.data
	_crashed_before = true
	var props := {"minutes_played": float(d.get("play", 0.0)) / 60.0, "km_driven": float(d.get("km", 0.0)) / 1000.0,
			"zl_earned": int(d.get("zl", 0)), "runs_done": int(d.get("runs", 0)),
			"heli_pct": int(d.get("heli_pct", 0)), "how": "lost"}
	var c: Variant = d.get("crumbs", {})
	if c is Dictionary:
		for k: String in CRUMBS:
			if (c as Dictionary).has(k):
				props[k] = (c as Dictionary)[k]
	if not _exit_told:
		props["exit"] = ExitReason.last()
	if str(d.get("hang", "")) != "":
		props["hang"] = d["hang"]
	if d.get("context") is Dictionary:
		for k: String in d["context"]:
			if CLOCK.has(k) or DRIVE.has(k) or DRIVING.has(k):
				props[k] = d["context"][k]
	track("session_end", props)


func _write_checkpoint() -> void:
	if mode == Mode.OFF:
		return
	var f := FileAccess.open(CHECKPOINT_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"play": _stretch(), "km": _km, "runs": _runs, "context": _context("session_end"),
			"zl": (int(wallet.zl) - _zl0) if wallet != null else 0,
			"heli_pct": int(round(100.0 * _fly_s / maxf(_stretch(), 1.0))), "crumbs": crumbs(), "hang": _hang}))
	f.close()


## Where the player is now (CRUMBS; a key whose system is missing or says nothing is left out). Every
## 15 s and at a hang: a few reads, no search.
func crumbs() -> Dictionary:
	var c := {"vehicle": "heli" if bool(is_flying.call()) else ("boat" if _boats != null and bool(_boats.call("boating")) else "car")}
	if _activities != null:
		c["activity"] = str(_activities.call("busy_tag"))
	if _districts != null:
		c["district"] = str(_districts.get("current"))
	if _venues != null:
		c["venue"] = str(_venues.call("inside_name"))
	if _streamer != null:
		var at: Array = _streamer.call("crumb_sectors")
		c["sector"] = str(at[0])
		c["worker"] = str(at[1])
	for k: String in c.keys():
		if str(c[k]) == "":
			c.erase(k)
	return c


## The streamer's worker holds the main thread (sector_streamer.gd `worker_stuck`). At the hang
## (`done` false) the checkpoint is written at once with `hang`, so a phone killed by its watchdog
## (or a player who gives up) says so at the next launch; a wait that ends after all is one `stall`
## and the checkpoint loses its `hang` again. Nothing at a quit after the session ended in order.
func _on_worker_stuck(why: String, sector: String, ms: int, done: bool) -> void:
	if not done:
		_hang = why
	else:
		_hang = ""
		track("stall", {"why": why, "sector": sector, "seconds": ms / 1000, "t_play_s": _play})
	if _begun and not _ended:
		_write_checkpoint()


func _drop_checkpoint() -> void:
	if FileAccess.file_exists(CHECKPOINT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(CHECKPOINT_PATH))


func flush() -> void:
	if _sdk != null and mode == Mode.SEND:
		_sdk.flush()


## Settings → OGÓLNE, "Anonimowa statystyka": off stops at once and drops what is queued, not even saying
## so (docs/privacy.md: "from then on nothing is sent"); on starts again (a new session). The SDK keeps its
## own opt-out, so a Settings file that could not be saved cannot turn it on again.
func set_enabled(on: bool) -> void:
	if on == _setting_on:
		return
	_setting_on = on
	if not on:
		if mode == Mode.OFF:
			return
		_attempts.clear()
		_handoff.clear()
		_rival = null
		_stop_clock()
		LaunchMark.stop()
		_drop_checkpoint()  # A later opt-in must not report the discarded stretch as a crash.
		_launch.input_pending = false
		_opening_pending = false
		mode = Mode.OFF
		set_process(false)
		if _sdk != null:
			_sdk.opt_out()
		return
	if _key.is_empty() or OS.is_debug_build():
		return
	mode = Mode.SEND
	_start_sdk(true)
	if _sdk != null and _sdk.is_opted_out:
		_sdk.opt_in()
	set_process(true)
	_ended = true
	# Astra bug hunt 2026-12-07 A25: an opt-in can begin the first stats session mid-drive.
	if _in_game:
		_launch.controlled = true  # Start the clock now without replaying the handoff or arming input.
		begin(true)


## Measured only on events and checkpoints. Retain the previous launch's own context on recovery.
func _context(event: String) -> Dictionary:
	var fields := {"schema": SCHEMA, "launch": _launch.ordinal, "stretch": _launch.stretch,
			"foreground_ms": _foreground_ms()}
	if event in DRIVE_ROWS:
		var base := _leg_moving_start if event == "leg_end" else _moving_start
		fields["moving_s"] = _launch.moving_s if event == "still_playing" else _launch.moving_s - base
		fields["first_move_ms"] = _launch.first_move_ms
		fields["pin"] = _pinned.is_valid() and bool(_pinned.call())
		fields["offer"] = (_hud != null and _hud.call_showing()) or (_activities != null \
				and _activities.has_method("offering") and _activities.offering())
	if event == "session_end":
		fields.merge({"crashes": _crashes, "tows": _tows, "steer": steer_name(), "first_turn_s": _first_turn_s,
				"handling": int(settings.handling) if settings != null and "handling" in settings else 0,
				"zoom_moves": _zoom_moves, "zoom_wants": _zoom_wants, "camera_high_s": _camera_high_s,
				"camera_cabin_s": _camera_cabin_s, "camera_borrowed_s": _camera_borrowed_s})
		# The player left during the first delivery: how far the customer still was (absent otherwise).
		var first_jobs: Variant = _first10.get("jobs") if is_instance_valid(_first10) else null
		var left := int(first_jobs.first_left()) if is_instance_valid(first_jobs) and first_jobs.has_method("first_left") else -1
		if left >= 0:
			fields["first_m"] = left
		for i in _zoom_s.size():
			fields["zoom_%d_s" % int(FollowCamera.VIEWS[i])] = _zoom_s[i]
	return fields


func _on_zoomed(from: float, to: float, steps: int) -> void:
	var picture: Array = camera_now.call()
	if picture[1] != "player" or picture[0] not in ["classic", "rising"]:
		return
	if not is_equal_approx(from, to):
		_zoom_moves += 1
	elif steps < 0 and _play - _zoom_at >= WANT_GAP:
		_zoom_wants += 1
	_zoom_at = _play


## Attribute a moving car second to the camera that owned the picture.
func _camera_second(picture: Array) -> void:
	if picture[1] != "player":
		_camera_borrowed_s += 1
		return
	match picture[0]:
		"high": _camera_high_s += 1
		"cabin": _camera_cabin_s += 1
		"classic", "rising":
			if settings != null:
				var k := FollowCamera.VIEWS.find(FollowCamera.view_step(float(settings.view), 0))
				if k >= 0 and k < _zoom_s.size():
					_zoom_s[k] += 1


func _on_bumped(_collider: Object, lost: float) -> void:
	if lost < CRASH_MS:
		return
	if _play - _crash_at >= CRASH_GAP:
		_crashes += 1
	_crash_at = _play  # leaning on the same wall stays one crash


## What steers the car now, by name ("" without a HUD).
func steer_name() -> String:
	if _hud == null or not "scheme" in _hud:
		return ""
	if bool(_hud.pad_mode):
		return "pad"
	if bool(_hud.touch_off):
		return "keys"
	if int(_hud.scheme) == DriveControls.CLASSIC:
		return "arrows" if bool(_hud.arrows_layout) else "slider"
	return "point" if int(_hud.scheme) == DriveControls.POINT else "fixed"


## Once a second on the ground: `moved` m since the last sample. The first real turn is kept once a launch.
func _turn_second(yaw: float, moved: float) -> void:
	if _first_turn_s >= 0:
		return
	if moved >= JUMP:  # a tow or a jump, not driving
		_headings.clear()
		_heading_m.clear()
	_headings.append(yaw)
	_heading_m.append(moved)
	if _headings.size() < TURN_WINDOW:
		return
	var way := 0.0
	for i in range(1, _heading_m.size()):
		way += _heading_m[i]
	if way >= TURN_MIN_M and absf(angle_difference(_headings[0], yaw)) >= deg_to_rad(TURN_DEG):
		_first_turn_s = int(_play)
	_headings.remove_at(0)
	_heading_m.remove_at(0)


## One event, through the white list.
func track(event: String, props: Dictionary) -> void:
	if mode == Mode.OFF:
		return
	if _launch.ordinal > 0 and not (event == "session_end" and props.get("how") == "lost"):
		props = props.merged(_context(event), true)
	var e := clean(event, props)
	if e.is_empty():
		push_warning("play_stats.gd: '%s' is not on the white list" % event)
		return
	tracked.append(e)
	if tracked.size() > LOG_KEEP:
		tracked.pop_front()
	if mode == Mode.LOG:
		print("play_stats: %s %s" % [e["event"], JSON.stringify(e["props"])])
	elif _sdk != null:
		_sdk.capture(e["event"], e["props"])


## The launch counter and first-job marks share the install's analytics file.
const STATE_PATH := "user://play_stats_state.json"
var state_path := STATE_PATH
var _memory_state := {}


func _state() -> Dictionary:
	if state_path == "":
		return _memory_state
	if not FileAccess.file_exists(state_path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(state_path)) == OK and json.data is Dictionary:
		return json.data
	return {}


func _save_state(d: Dictionary) -> void:
	if state_path == "":
		_memory_state = d
		return
	var f := FileAccess.open(state_path, FileAccess.WRITE)
	if f == null:
		push_warning("play_stats.gd: could not save analytics state")
		return
	f.store_string(JSON.stringify(d))
	f.close()


func _count_launch() -> void:
	if _launch.ordinal != 0:
		return
	var d := _state()
	_launch.ordinal = clampi(int(d.get("launch", 0)), 0, 2147483646) + 1
	d["launch"] = _launch.ordinal
	_save_state(d)


## True the first time `mark` is asked for (and remembers it).
func _first_time(mark: String) -> bool:
	if mode == Mode.OFF:
		return false
	var d := _state()
	if d.has(mark):
		return false
	d[mark] = true
	_save_state(d)
	return true


## A visible offer reserves its ordinal. A direct start allocates one at entry.
## An unanswered card can therefore leave a gap between committed runs.
var _attempts := {}
var _handoff := {}
var _rival: Object
var _prize := {}


func _new_attempt(a: Object) -> Dictionary:
	_launch.run += 1
	var activity := str(a.attempt_name()) if a.has_method("attempt_name") else str(a.tag)
	var row := {"activity": activity, "run": _launch.run}
	if a.has_method("first_on") and bool(a.call("first_on")):
		row["guided"] = true  # onboarding phase 2: the first-win path's guided order, its own funnel
	_attempts[a] = row
	return row


func _attempt(step: String, facts: Dictionary, a: Object) -> void:
	if mode == Mode.OFF:
		return
	var row: Dictionary = _attempts.get(a, {})
	var source := str(facts.get("source", ""))
	var deliberate := source in ["tap", "phone", "quests", "play_now", "inbox", "meet", "retry", "handoff", "replay", "craft", "courier", "heli"]
	match step:
		"offer":
			var decision: String = facts.decision
			# A blocked inbox request must leave the currently running attempt intact.
			if row.has("committed"):
				if decision == "blocked":
					_launch.run += 1
					track("offer_decision", facts.merged({"run": _launch.run, "activity": a.tag, "deliberate": deliberate}))
				return
			if row.is_empty():
				row = _new_attempt(a)
			facts["deliberate"] = deliberate and decision in ["accepted", "refused", "blocked"]
			track("offer_decision", row.merged(facts))
			if source == "handoff" and facts.phase == "pin" and decision == "accepted":
				_handoff = {}  # directions only, no run to join
			if decision not in ["shown", "accepted"] or (facts.phase == "pin" and decision == "accepted"):
				_attempts.erase(a)
		"commit":
			if row.is_empty():
				row = _new_attempt(a)
			if row.has("committed"):
				return
			row["committed"] = true
			var chapter: String = facts.chapter
			if StoryArc.number(chapter) > 0 and wallet != null and wallet.has_method("run_origin"):
				if source == "restore":
					row.merge(wallet.run_origin(chapter))
				if not row.has("origin_run"):
					wallet.set_run_origin(chapter, _launch.ordinal, row.run)
			facts["deliberate"] = deliberate
			if chapter == "":
				facts.chapter = "none"
			track("run_commit", row.merged(facts))
			# Another fare is a direct handoff within the same activity, with no story chapter.
			var ride: bool = chapter == "" and _handoff.get("chapter") == "ride" and _handoff.get("activity") == row.activity
			if source == "handoff" and (_handoff.get("chapter") == chapter or ride):
				track("handoff", _handoff.merged({"action": "started", "next_run": row.run}, true))
				_handoff = {}
		"rerun":
			# One activity's run driven again from its result card (closed_race.gd): a run of its own.
			_attempts.erase(a)
		"rebank":
			# A rematch inside one activity run (the drag's REWANŻ): its next verified result banks again.
			row.erase("banked")
		"bank":
			if not row.has("committed") or row.has("banked"):
				return
			row["banked"] = true
			facts.medal = result_name(facts.medal)
			track("run_bank", row.merged(facts))
		"handoff":
			if row.is_empty() and _handoff.get("chapter") == facts.chapter:
				row = _handoff
			if row.is_empty():
				return
			if facts.action == "play":
				_handoff = row.merged(facts)
			elif facts.action == "blocked":
				_handoff = {}
			track("handoff", row.merged(facts, true))
		"drop":
			if not row.is_empty():
				track("first_drop", row.merged(facts))


## The countdown is abortable and race_over(false) includes quits. A saved prize
## proves a win at the receipt. Only run_ended distinguishes a real loss from quit.
func _race_choice(a: Object, decision: String, source: String) -> void:
	if a != null and "tag" in a:
		_attempt("offer", {"phase": "choice", "decision": decision, "source": source}, a)


func _race_paid(zl: int, bonus: int) -> void:
	if _rival != null:
		_prize = {"zl": zl, "bonus": bonus}


func _race_over(_who: String, won: bool) -> void:
	if won and _rival != null and not _prize.is_empty():
		_verified_race("won", _prize.zl, _prize.bonus)


func _verified_race(outcome: String, zl: int, bonus: int) -> void:
	_attempt("commit", {"chapter": "", "source": "verified"}, _rival)
	_attempt("bank", {"outcome": outcome, "zl": zl, "bonus": bonus, "medal": 0}, _rival)


func _on_run_started(a: Object) -> void:
	if mode != Mode.OFF and a.has_signal("race_over"):
		_rival = a
		_prize = {}
		if not a.race_over.is_connected(_race_over):
			a.race_over.connect(_race_over)
	_leg_close("started", str(a.get("tag")), 3.0)
	if bool(a.get("is_job")) and _first_time("job_start"):
		track("first_job", {"stage": "start", "activity": str(a.get("tag")), "t_play_s": _play})
	track("activity_start", {"activity": str(a.get("tag")), "job": bool(a.get("is_job")), "t_play_s": _play})
	var id := str(a.get("run_story"))
	if id == "" and a.has_method("stats_chapter"):  # the opening keeps its own save (tajny_klient.gd)
		id = str(a.call("stats_chapter"))
	var n := StoryArc.number(id)
	if n > 0:
		_chapter_was_skipped = wallet != null and StoryArc.is_skipped(id, wallet.intro)
		_chapter_replay = bool(a.get("replay_run")) or _chapter_done(id) or _chapter_was_skipped
		var earned := _chapters_done()
		track("chapter_start", {"id": id, "n": n, "order": earned, "replay": _chapter_replay, "t_play_s": _play,
				"previously_skipped": _chapter_was_skipped, "earned": earned})


func _on_run_ended(a: Object, how: String, seconds: float) -> void:
	if a == _rival:
		if how == "lost":
			_verified_race("lost", 0, 0)
		_rival = null
	_attempts.erase(a)
	_leg_reset(str(a.get("tag")))
	if bool(a.get("is_job")) and how == "done" and _first_time("job_done"):
		track("first_job", {"stage": "end", "activity": str(a.get("tag")), "how": how, "t_play_s": _play})
	if how in ["done", "won", "lost"]:  # a race's end says who won (rivals.gd)
		_runs += 1
	track("activity_end", {"activity": str(a.get("tag")), "job": bool(a.get("is_job")), "how": how,
			"duration_s": seconds, "t_play_s": _play})
	var id := str(a.get("ended_story"))
	var res := int(a.get("ended_result")) if a.get("ended_result") != null else 0
	if id == "" and a.has_method("stats_chapter"):  # the opening: its result stays on the run
		id = str(a.call("stats_chapter"))
		res = int(a.get("result")) if a.get("result") != null else 0
	var n := StoryArc.number(id)
	if how == "done" and n > 0 and res > 0:
		# `order`: the chapters done before this one (it is already counted in the save by now).
		var earned := _chapters_done()
		var new_finish := not _chapter_replay or _chapter_was_skipped
		track("chapter_done", {"id": id, "n": n, "order": maxi(0, earned - int(new_finish)),
				"result": result_name(res), "replay": _chapter_replay, "duration_s": seconds, "t_play_s": _play,
				"previously_skipped": _chapter_was_skipped, "earned": earned})


## A new leg starts, coming from `from`.
func _leg_reset(from: String) -> void:
	_leg_open = true
	_leg_moving_start = _launch.moving_s
	_leg_from = from
	_leg_s = 0.0
	_leg_m = 0.0
	_leg_fly = 0.0
	_exposure = {"eligible_s": 0.0, "candidate_n": 0, "shown_n": 0, "completed_n": 0, "repeat_n": 0,
			"suppressed_n": 0, "max_gap_s": 0.0, "raw_max_gap_s": 0.0, "variant": _road_variant}
	_eligible_gap = 0.0
	_raw_gap = 0.0


func _road_exposure(stage: String, row: Dictionary) -> void:
	if mode == Mode.OFF or not _begun or _ended or not _leg_open:
		return
	match stage:
		"moving":
			if row.eligible:
				_exposure.eligible_s += row.dt
				_eligible_gap += row.dt
		"shown":
			_exposure.shown_n += 1
			_close_exposure_gaps()
		"completed":
			_exposure.completed_n += 1
			_exposure.repeat_n += int(row.repeat)
			track("street_result", row)
		"candidate":
			_exposure.candidate_n += 1
		"suppressed":
			_exposure.suppressed_n += 1


func _close_exposure_gaps() -> void:
	_exposure.max_gap_s = maxf(_exposure.max_gap_s, _eligible_gap)
	_exposure.raw_max_gap_s = maxf(_exposure.raw_max_gap_s, _raw_gap)
	_eligible_gap = 0.0
	_raw_gap = 0.0


## The open leg ends: `leg_end` when it was `min_s` seconds or more, then nothing is open.
func _leg_close(how: String, to: String, min_s: float) -> void:
	if not _leg_open:
		return
	_leg_open = false
	if _leg_s < min_s:
		return
	_close_exposure_gaps()
	var props := {"from": _leg_from, "to": to, "how": how, "seconds": int(_leg_s), "km": _leg_m / 1000.0,
			"fly_s": int(_leg_fly), "t_play_s": _play}
	props.merge(_exposure)
	track("leg_end", props)


## activity.gd's Result as the stats' word: 0 none, 1 silver, 2 gold.
static func result_name(res: int) -> String:
	return ["none", "silver", "gold"][clampi(res, 0, 2)]


## The answer to a ringing call (activities.gd `call_answered`).
func _on_call(a: Object, choice: String) -> void:
	var id := str(a.call("invite_id")) if a.has_method("invite_id") else ""
	track("call", {"id": id if id != "" else str(a.get("tag")), "activity": str(a.get("tag")), "choice": choice, "t_play_s": _play})


## The chapter under way was done before it started (a replay by the player's choice).
var _chapter_replay := false
var _chapter_was_skipped := false


func _chapter_done(id: String) -> bool:
	return wallet != null and StoryArc.is_done(id, wallet.intro, wallet.jobs)


func _chapters_done() -> int:
	return StoryArc.done_count(wallet.intro, wallet.jobs) if wallet != null else 0


## Each setting's last counted value: a repeat of the same value is not counted again (fix 3b).
var _setting_was: Dictionary = {}


## One event per intentional public selection, including a retarget while
## moving. A DEV view, a loan or restoring defaults is not a selection.
func choose_view(view: int, source: String) -> void:
	var row := FollowCamera.CAMERA_CHOICES.find(view)
	if row < 0 or source not in ["hud", "settings", "camera_offer"]:
		return
	track("setting", {"key": "angle", "value": str(row), "camera": camera_name(view),
			"source": source, "view_s": _view_seconds})
	_view_seconds = 0
	camera_cut()


func _on_setting(key: String, value: Variant) -> void:
	if key in ["stats", "angle"]:
		return  # set_enabled and choose_view answer these
	if key in SETTING_KEYS:
		var v := str(value)
		if _setting_was.get(key, null) == v:
			return
		_setting_was[key] = v
		track("setting", {"key": key, "value": v})


## Fix 3e (2026-12-10): a super property set again (the SDK's register), e.g. `quality_tier` when
## the level drawn changes; the same value is left alone. Not sent when it is not a slug.
func set_super(key: String, value: String) -> void:
	var s := slug(value)
	if s.is_empty() or _supers.get(key, "") == s:
		return
	_supers[key] = s
	if _sdk != null:
		_sdk.register(key, s)


## The governor's levels as a slug: "g2_c2", "_held" while it is held; "" without one.
func governor_name() -> String:
	if governor == null:
		return ""
	return "g%d_c%d%s" % [int(governor.get("gpu")), int(governor.get("cpu")), "_held" if bool(governor.get("held")) else ""]


## A camera can change and return between two one-second samples. Discard that partial second.
func camera_cut() -> void:
	_fps_camera_cut = true


func _process(dt: float) -> void:
	if not _begun or _ended:
		return
	_play += dt
	if _leg_open and _foreground_start >= 0 and car != null and "vel" in car and not is_flying.call() and not car.get("in_water"):
		var v: Vector3 = car.vel
		if Vector2(v.x, v.z).length_squared() > pow(3.0 / 3.6, 2.0):
			_raw_gap += dt
	_tick += dt
	var ms := dt * 1000.0
	_sec_worst = maxf(_sec_worst, ms)
	if ms > HITCH_MS:
		_sec_hitch += 1
	if _tick < TICK:
		return
	_tick -= TICK
	_second()
	_checkpoint_t += TICK
	if _checkpoint_t >= CHECKPOINT:
		_checkpoint_t = 0.0
		_write_checkpoint()
		flush()  # what is queued leaves now, not only at the SDK's 30 s timer or a pause


## Once a second: the distance, the time in the air, the frame-rate sample.
func _second() -> void:
	var flying: bool = is_flying.call()
	var picture: Array = camera_now.call()
	if not _fps_camera_cut and picture[1] == "player" and picture[0] in ["classic", "rising", "high", "cabin"]:
		_view_seconds += 1
	_heli_second(flying)
	if _leg_open:
		_leg_s += TICK
	if flying:
		_fly_s += TICK
		if _leg_open:
			_leg_fly += TICK
	if car != null and is_instance_valid(car) and not flying:
		var p := car.global_position
		var d := 0.0
		if _last_pos != Vector3.INF:
			d = Vector2(p.x - _last_pos.x, p.z - _last_pos.z).length()
			if d < JUMP:
				_km += d
				if _leg_open:
					_leg_m += d
			_turn_second(car.global_rotation.y, d)
			if d >= MOVING_M and d < JUMP and not _fps_camera_cut:
				_camera_second(picture)
		# Start the first movement sample at control, even if the last km sample was mid-flight.
		if _control_pos != Vector3.INF:
			d = Vector2(p.x - _control_pos.x, p.z - _control_pos.z).length()
		if _foreground_start >= 0 and d >= MOVING_M and d < JUMP:
			if _launch.first_move_ms < 0:
				_launch.first_move_ms = _foreground_ms()
			_launch.moving_s += 1
		_last_pos = p
	else:
		_last_pos = Vector3.INF
		_headings.clear()
		_heading_m.clear()
	_control_pos = Vector3.INF
	var q := str(quality_now.call())
	if q != _quality_was:
		if _quality_was != "":
			var why := change_why if change_why != "" else ("player" if choice_name() != "auto" else "auto")
			track("quality_change", {"from": _quality_was, "to": q, "choice": choice_name(), "t_play_s": _play, "why": why})
			set_super("quality_tier", q)  # fix 3e: was only the launch's level
		_quality_was = q
	change_why = ""
	var worst := roundi(_sec_worst)
	var hitches := _sec_hitch
	_sec_worst = 0.0
	_sec_hitch = 0
	if _playing_sent < PLAYING_AT.size() and _play >= 60.0 * float(PLAYING_AT[_playing_sent]):
		track("still_playing", {"minute": PLAYING_AT[_playing_sent], "t_play_s": _play})
		_playing_sent += 1
	if _fps_sent >= FPS_AT.size():
		_fps_camera_cut = false
		return
	# A change of quality, vehicle or camera starts a new window.
	var state := [q, flying, picture[0], picture[1], picture[2], image_scale.call(), frame_cap.call(),
			get_viewport().get_visible_rect().size if is_inside_tree() else Vector2.ZERO]
	if state != _fps_state or _fps_camera_cut:
		_fps_state = state
		_fps.clear()
		_worst.clear()
		_hitch.clear()
		if _fps_camera_cut:
			_fps_camera_cut = false
			return
	_fps.append(Engine.get_frames_per_second())
	_worst.append(worst)
	_hitch.append(hitches)
	if _fps.size() > FPS_WINDOW:
		_fps.pop_front()
		_worst.pop_front()
		_hitch.pop_front()
	if _play >= float(FPS_AT[_fps_sent]) and _fps.size() >= FPS_WINDOW:
		_fps_sent += 1
		var total := 0.0
		for f in _fps:
			total += f
		var sample := {"avg_fps": total / _fps.size(), "low_fps": _fps.min(),
				"draw_calls": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
				"frame_cap": int(frame_cap.call()), "minute": int(_play / 60.0), "quality": str(quality_now.call()),
				"scale": int(image_scale.call()), "flying": flying, "choice": choice_name(), "t_play_s": _play,
				"camera": picture[0], "camera_source": picture[1], "lens_lean": picture[2],
				"cpu_ms": float(governor.get("cpu_ms")) if governor != null else 0.0, "governor": governor_name(),
				"tris": int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
				"worst_ms": _worst.max(), "hitches": _hitch.reduce(func(a: int, b: int) -> int: return a + b, 0),
				"heat": Thermal.status()}
		var at := crumbs()
		for k: String in PLACE:
			if at.has(k):
				sample[k] = at[k]
		track("fps_sample", sample)


## The heli's landing: where (district, roof or ground) and how long the flight was.
func _on_landed() -> void:
	_landed_now = true
	var roof := _heli != null and is_instance_valid(_heli) and float(_heli.get("above_ground")) > ROOF_M
	track("heli_landed", {"t_play_s": _play, "district": _district(), "spot": "roof" if roof else "ground",
			"seconds": int(_play - _fly_t0) if _fly_t0 >= 0.0 else 0})


## A landing this high over the ground is on a roof (m).
const ROOF_M := 3.0


## Once a second: the heli's takeoff and a flight that ended without a landing (hunt B-28).
func _heli_second(flying: bool) -> void:
	if flying and _fly_t0 < 0.0:
		_fly_t0 = _play
		_landed_now = false
		var act := str(_activities.call("busy_tag")) if _activities != null else ""
		track("heli_takeoff", {"district": _district(), "activity": act, "t_play_s": _play})
	elif not flying and _fly_t0 >= 0.0:
		if not _landed_now:
			track("heli_end", {"how": "no_landing", "district": _district(), "seconds": int(_play - _fly_t0), "t_play_s": _play})
		_fly_t0 = -1.0
		_landed_now = false


func _district() -> String:
	return str(_districts.get("current")) if _districts != null else ""
