# Play stats (the beta's anonymous analytics)

F, 2026-11-15: "a switch to turn analytics off in Settings, but no consent card for the beta; an
anonymous user ID so I see who comes back, who is online, how long they play; PostHog." Plan
doc: https://claude.ai/artifact/429FNJDfrpt6PRypbTaor3 (Ukrainian). F moved it into the beta
(2026-11-15 21:54 UTC) instead of the last step of the first-hour plan.

## How it works

- `game/scripts/play_stats.gd` is the one owner. `main.gd` builds it after the guide
  (`_build_play_stats`), hands it the systems once (`watch`) and calls `begin` (title gone),
  `opening_ended` (after the full flight or its skip), `pause` (background, close or New Game)
  and `resume`. Boot keeps its original title timestamp. PlayStats reads it at `watch`, after
  setup checks the setting and SDK opt-out, then listens to the title and HUD. Exits before
  setup remain invisible. Compare observed cold starts with `boot_ready` counts on each platform.
- The SDK is PostHog's official GDScript one (`game/addons/posthog`, v0.1.4, MIT, docs/ADDONS.md),
  EU Cloud (`https://eu.i.posthog.com`, Frankfurt), project "Around Warsaw".
  `person_profiles = NEVER`, no exception capture, no feature flags, the SDK's own
  `$app_opened`/`$app_backgrounded` lifecycle events on, `$locale` stripped in
  `before_send`; `$device_model` (the model code, e.g. `iPhone17,2`) is sent, plus the super property
  `device_name` (`iphone_16_pro_max`; an unknown code goes as its own slug). The project discards the client IP.
- **The anonymous ID** is the SDK's random `distinct_id`, kept in `user://posthog`; reinstalling
  makes a new one. Returning players, DAU and "online now" come from it.
- **Offline**: the SDK keeps up to 1000 events on disk and sends them when the network is back.

## When it sends

| Build / run | Sends |
| --- | --- |
| Release build (TestFlight, Play), setting on, a save, token file present | yes |
| Any debug build (editor, CI, `tools/verify.sh`, benches, Autopilot) | no |
| `--nosave` (every test run) | no |
| Settings → Ogólne (General) → "Anonimowa statystyka · Anonymous stats" off | no; the queue is dropped |
| `--stats=log` | prints `play_stats: <event> <json>`, sends nothing (check `stats`) |
| `--stats=send` | sends from a debug build with the token and stats enabled (a device test). Neither debug flag overrides an opt-out |
| `--stats=off` | no |

The token lives in `game/data/stats_key.json` (`{"api_key": "phc_…", "host":
"https://eu.i.posthog.com"}`), **gitignored**, written on the Mac only. `data/*.json` is in the
export's include filter, so builds made on the Mac carry it; a build without it sends nothing.
A PostHog project token is public by design (it can only send events), but it still stays out
of git (CLAUDE.md: no keys in tracked files).

## Events (the white list, `play_stats.gd` EVENTS)

| Event | Properties | Answers |
| --- | --- | --- |
| `launch_lost` | stage (how far the loading had got: `boot`, `scripts`, `files`, `build1` to `build8`, `sectors`, `ready` = the title waited for the tap), seconds (from the start to the last step written), how (`left`: the app was in the background when it ended, so a swipe-away, another app or the system; `lost`: it ended on screen, a crash or a quit during a very long frame), exit (Android 11 and newer: the system's own reason, as on `session_end`; only on the newest one) | an earlier launch that never got to the game (from 2026-12-22, launch_mark.gd), sent at the next launch before its title is ready; at most 5 wait. Call it a crash only when exit says `crash`, `crash_native` or `anr`. A player who never comes back sends nothing: Play vitals counts those |
| `launch_stage` | stage (`boot_ready`, `title_ready`, `title_dismissed`, then `opening_ended` only after the opening: its film and the shot of the car), ms (milliseconds from engine start, including waits), cap_hit (true only if the title offered play with sectors still pending at the wait limit) | where people leave before control. Subtract dismissal from opening end for elapsed flyover time, including a shortened flight after a skip |
| `control_ready` | fresh_save (boolean from the initial session) | first chance to drive, once per launch at the guide clock's start, after any opening |
| `first_input` | ms (foreground milliseconds since control_ready), kind (`touch`, `key`, `pad`; from build 21) | first steering or throttle action on touch, keyboard or gamepad. Menu choices and the skip tap do not count |
| `film` | id (the pixel scene: `hero_fired` the opening, `first_order`, `first_hung`, `tajny_intro`, `boars_intro` ...), how (`shown`, then `skipped` by a tap or `done`), ms (how long it was up) | do players watch the short films (31 Dec 2026)? Skipped against shown, per film, and how soon. The opening: `hero_fired`, then `control_ready` and `first_input` |
| `play_now` | how (`shown` once an opening of the map, `start`, `drive`), id (the mission's QUESTS row), slot (`near`, `other`, `untried`), t_play_s | does the map lead to a mission (F 2026-12-25)? The measure: of the players who open the map (`shown`), how many get an `activity_start` within two minutes; 12 of 24 before it (build 23, 25 Dec). From the build after 24 START opens a friend's offer with no ring: its `offer_decision` has source `play_now` |
| `ui_tap` | what (`map`, `phone`, `settings`, `heli`), locked (a HELI press refused before the first paid job, chip, H key or pad), t_play_s | which HUD buttons new players find (from build 21): only in the first 10 minutes of play of a run, at most 3 times a button |
| `hint` | id (hints.gd: `stop`, `reverse`, `minimap`, `heli`, `tesla`, `climb`, `land`), how (`shown`, `done`, `timeout` after 7 s, `cut` by a chase or focus; `lesson_steer` also `arrows` / `slider`, the picture picked in the lesson; the build after 22 teaches BRAKE and STEER on the first delivery: `lesson_brake` `done` is the player's own braking and `unneeded` the order taken without it, `lesson_steer` `shown` / `done` the cue before the turn and `known` a player who steered already (`lesson_gas` `known`: drove off while another line had the ticket's place); `lesson_reverse` is gone), t_play_s | whether the in-play tips are followed or ignored (from build 21) |
| `session_start` | launch, stretch, first_move_ms, moving_s, pin, offer, fresh_save, resumed (back from the background; a focus loss alone, such as Control Center, no longer ends a session from 2026-11-23), zl, load_ms (a launch: milliseconds from the engine's start to the start's sectors in; 0 after a resume), title_ms (engine start to the tap on "tap to drive"; 0 after a resume), quality (graphics level), crashed_before (the last session never ended in order) | sessions, new vs returning, load time by phone, graphics level, crash rate |
| `session_end` | launch, stretch, first_move_ms, moving_s, pin, offer, minutes_played (this stretch only: since the launch or the last return from the background, so a launch's stretches add up; from 2026-11-23), km_driven, zl_earned, runs_done, heli_pct, crashes (hits that took 18 km/h or more of the car's speed, one per 2 s), tows (roadside assistance, from a wall or the water), steer (the control in use at the end: `slider`, `arrows`, `point`, `fixed`, `keys`, `pad`), handling (the car feel, as in `settings_now`), first_turn_s (the play second of the launch's first turn of 60 degrees or more, -1 before it), first_m (only when the player left during the first delivery: metres still left to the customer) (these five from the build after 22), zoom_15_s (from the build after 23), zoom_20_s, zoom_28_s, zoom_35_s, zoom_40_s, zoom_50_s, zoom_65_s, zoom_80_s (the seconds the car moved with the camera's view that many metres tall, 15 the closest and 28 the start, 20 and 40 in build 23; only in player-owned Classic or Rising), zoom_moves (times the player changed the zoom), zoom_wants (times they asked for closer with no closer step left; the end of a pinch does not count) (the zoom from build 23), camera_high_s, camera_cabin_s, camera_borrowed_s (build 26: moving seconds in the player's Behind or Inside and moving seconds with borrowed camera ownership, including in recovered ends), how (`end` in order; `lost`: the session was killed or crashed in the foreground, sent at the next launch from a checkpoint file written every 15 s). A `lost` end also carries the crash crumbs of its last checkpoint (from 2026-11-30, slugs only, never a position): activity (the run on), district, vehicle (car/heli/boat), sector (the camera's, `s_x_z`: a coarse map cell of 512 x 512 m, not a coordinate), worker (the sector the streamer was loading or building), venue (drift stadium and the like), and hang (`jump`/`quit`: the main thread was held by the streamer's worker for 30 s, written at once), and on Android 11 and newer exit (the system's own reason for the last process's end: `crash`, `crash_native`, `anr`, `low_memory`, `user_requested`, `signaled`...; from 2026-12-22) | play time, what a session holds, where and why release builds crash or hang |
| `stall` | why (jump/quit), sector, seconds, t_play_s | the main thread waited 30 s or more for the streamer's worker and then went on (from 2026-11-30) |
| (every event) | `$app_build` "0.1 (14, 839dfd2)": the version, the build number or Android version code and the commit, from data/build_stamp.json that tools/export_ios.sh and export_android.sh write ("0.1 (dev)" in a run from the editor) | which build a phone runs |
| `fps_sample` | avg_fps, low_fps, draw_calls, frame_cap (60 on an iPhone), minute, quality (the level drawn, a slug), scale (image pixels: 1 full, 2 half), flying, choice (`auto` or the level the player picked, from 2026-12-04), t_play_s, cpu_ms (the governor's CPU ms per frame), governor (its levels, `g2_c2`, `_held` when held), tris (the frame's triangles; the last three from 2026-12-10), worst_ms (the window's longest frame, ms), hitches (frames over 100 ms in the window), heat (Android's thermal level, -1 unknown, e.g. iOS; the last three from build 21; a level, vehicle, effective camera, camera owner or lens shader mode change starts a new window), and from the build after 23 where it was read: vehicle (car/heli/boat), activity (the run on), district, sector (a 512 x 512 m map cell, `s_x_z`, not a coordinate), venue. Build 26 adds camera (the effective view), camera_source (`player`, `race`, `mission`, `vehicle` or `venue`) and lens_lean (whether the prepared street shaders are in use) | the phone's frame rate in the wild (at 0.5, 2, 5, 10 and 20 minutes of play from 2026-12-04; before: 2 and 10), so a phone that slows as it warms shows |
| `settings_now` | angle and zoom (the stored overhead pitch in degrees, 90 for Top, and height in metres), camera (the stored selection: `classic`, `rising`, `high`, `cabin`, `top`, `aerial`, `top_follow` or `chase`), choice (`auto` or the picked level), quality (the level drawn), auto_drop (Auto's saved steps down), auto_rise (1: Auto one level above the phone's own, from the build after 23), fps, controls, pads, handling, grade, traffic, image_full, text_large, collide, lane_assist, calm | what each launch plays on, not only what was changed (once per launch, not after a resume; from 2026-12-04) |
| `quality_change` | from, to, choice (`auto`: Auto moved, e.g. its step on a resume; else the level the player picked), t_play_s, why (`live_down` / `live_up`: Auto's live steps, `view_back`: a step taken in a race's own camera given back, `resume`, `player`, `auto`; from build 21) | when and why the level drawn changes during play (from 2026-12-04) |
| `guide_beat` | beat, how, t_play_s, origin | the first-hour funnel (seconds of play). `tk_call` labels `after_win`, `retry` and `list` calls. `tk_declined` distinguishes `missed` rings, `expired` offers and `button` refusals (`receipt`: LATER on the first receipt). `tk_receipt` is the first receipt: `shown`, then `map` (the map with three missions opened), `blocked` (it could not) or `expired` (drove off); `later` after `map` = another mission or none; which one is `play_now` `start`. A player who starts his job there has no `tk_call`, so count `tk_accepted` per first delivery when comparing with build 23. Both Kebabulo events carry `origin` as `auto`, `retry` or `player`. `janusz` records `started` from a standing start, `routed` to a ring, `reached` when the ring starts the race, `failed` placement, `exit` or `expired`. `first_lost` is the lost player's help on the first delivery: `way` (the line) or `closer` (the customer moved). `later` is the card after LATER to Kebabulo's call: `shown`, then `race`, `order`, `exit`, `expired`, `displaced` or `failed`. `stand_slow` fired = the lift-off/brake cue on the real control (onboarding phase 2), `tips_off` met = the player tapped SKIP TIPS; `tips_on` / `tips_off` / `tips_replay` met = Pause → HOW TO PLAY; `welcome_back` armed (t_play_s holds the days away) and fired = the 72 h refresher |
| `still_playing` | first_move_ms, moving_s, pin, offer, minute (2, 5, 10: minutes of play this launch), t_play_s | who is still playing 2, 5 and 10 minutes after the title, without waiting for the next launch's `session_end` (from build 21) |
| `activity_start` / `activity_end` | activity, job, how (jobs and rescues report `done`/`failed`/`quit`/`timeout` from build 22; other activities may say `ended`; a street race says won/lost/quit from 2026-11-23), duration_s, t_play_s | which jobs and quests are played and finished |
| `leg_end` | first_move_ms, moving_s, pin, offer, from (the activity tag the leg began after, `start` for a session's first, `resume` for a free leg that reopens after backgrounding from build 22), to (the activity that began), how (`started`; `left` for a leg of at least 10 s when the app went away), seconds, km (by car), fly_s (seconds in the heli), t_play_s, eligible_s, candidate_n, shown_n, completed_n, repeat_n, suppressed_n, max_gap_s, raw_max_gap_s, variant (off, roads, roads_radio, slice1) | how long the drives between places take, and how many are flown. Eligible time requires free, safe ground control and reading room. Gaps include the opening and trailing intervals. Raw gaps include blocked moving time. An entry and its response count once when confirmed. |
| `street_result` | kind (radar or street), pb, repeat, band (slow, mid, fast for radar; short, medium, long for street), shown when known | Verified passive finishes. No street names, speeds or coordinates. |
| `offer_decision` | activity, run, phase (ring, offer, order, meet, phone, pin, inbox, choice or retry), decision (shown, accepted, refused, expired, displaced or blocked), deliberate, source, guided, chapter (the story chapter the offer belongs to, or none), origin (the launch and run the chapter attempt began in) | visible requests and their answers. Taking a call can open a separate offer on the same attempt. A phone food choice only pins a place. A garage directions call ends without a commitment |
| `run_commit` | activity, run, chapter (id or none), source, deliberate, origin_launch, origin_run | actual starts. Food (kebab or sloik) and round-up start at GO. Automatic chapter restores have source restore. Every attempt row (offer_decision, run_commit, run_bank, handoff, first_drop) of the first-win path's guided order carries `guided: true` |
| `chapter_attempt_failed` | id (the story chapter), phase (the run's phase when it failed), reason, failures (this chapter's count so far), active_s (seconds played in the attempt) | a story chapter's run ended without a win or stalled; feeds the skip offer after three tries |
| `chapter_skip_offered` | id, reason (failures or stall), failures, stalled_s (seconds without progress) | the skip offer was shown for a chapter the player cannot beat |
| `chapter_skip_decision` | id, decision (skip, retry or cancel), surface (where the player answered: result card or phone STORY page) | the player's answer to the skip offer |
| `chapter_skipped` | id, successor (the chapter opened next, or none), cleared (1 when the skip cleared a run mark) | a chapter was skipped from the phone's STORY page; it earns no credit and stays replayable |
| `run_bank` | activity, run, outcome (done, won or lost), zl (whole złoty paid by the result), bonus (additional whole złoty from First Steps), medal (none, silver or gold), origin_launch, origin_run, guided | first confirmed terminal result per attempt (a closed street race, `closed_race_COURSE` or `closed_race_COURSE_above`, is a new attempt for each lap taken again from its result card, with source retry), including a verified unpaid loss. Receipt dismissal adds nothing |
| `handoff` | activity, run, chapter (destination id), action (shown, play, later, expired, blocked or started), next_run (ordinal on started), guided, origin (the launch and run the chapter attempt began in) | the closing attempt’s next chapter or trip through confirmed entry. A ride links to its new run. A kebab route ends with a pin decision |
| `stand_approach` | distance_band (under_7, 7_11, 11_30 metres), speed_band (under_8, 8_12, 12_plus m/s), assist (stop assist enabled), seen (guide arrow presented), outcome (entered, passed or turned) | closest sampled approach to the guided stand, once per pass. A return on the approach side counts as turned. Leaving the 70 m radius rearms it |
| `first_drop` | activity, run, reason (not_now, drove_off, x, stuck or expired: the first ticket ran out unanswered), door_m (after GO: metres in a straight line still left to the customer), helps (after GO: how often the lost player was helped) | the guided order returned to the stand before or after GO, and whether the player was lost (far, helped) or bored (near) |
| `first_job` | stage (start / end), activity, how, t_play_s (once per install each) | the drop between the guide's beats, the first job and its completion |
| `chase_end` | how, level (the highest reached; 0 = a stop with no chase, such as a speed trap), seconds, why (what started it), t_play_s | police chases; level, seconds and why from build 23 |
| `call` | id, activity, choice, t_play_s | each answer to a ringing call: taken, declined, rang_out (`id` the questline it invites to) |
| `chapter_start` | id, n, order, replay, t_play_s, previously_skipped (the chapter was skipped before and is now replayed), earned (whether this run can still earn credit) | a story chapter's run starts (`order`: chapters done before it) |
| `chapter_done` | id, n, order, result, replay, duration_s, t_play_s, previously_skipped (the chapter was skipped before and is now replayed), earned (whether the win earned credit) | a chapter's run ends with a result: silver (finished) or gold (won) |
| `discover` | kind (district/egg/napkin), id, t_play_s | exploration (napkin: a LISTA line ticked, napkin.gd) |
| `garage` | mode (garage/mine/remote/lot), action (visit/open/paint/upgrade/switch/take_off/goal/goal_off/invite/invite_yes/invite_later/gift), id, price | workshop visit, other garage-card open, or selection with its charge in zł; a roof load (`roof_*`) or the dashboard boar (`dashboard_boar`) put on is a `switch`, taken off a `take_off`, both free. The boar logs once on acceptance in either garage or mine mode. Preview and failed writes log nothing; `goal` / `goal_off` = a thing pinned to save for, or unpinned, with its full price (nothing is charged); `invite` = Mirek's card is up, `invite_yes` / `invite_later` its answer (later also when it ran out unread twice), `gift` = the free roof load taken, id says which; `remote` = the roof screen opened from the street |
| `roof_trick` | id (`roof_taxi`, `roof_tree`, `roof_kebab`, `roof_sofa`), t_play_s | the player set off the trick of the load on the roof (from the build after 24) |
| `heli_takeoff` | district, activity (the run going on, none for free flight), t_play_s | the helicopter's outings (build 21) |
| `heli_landed` | t_play_s, district, spot (`roof` or `ground`), seconds (the flight's; district, spot and seconds from build 21) | the helicopter |
| `heli_end` | how (`no_landing`: relocated, towed, swapped back without a landing), district, seconds, t_play_s | flights that ended without a landing, so landings alone don't undercount (build 21) |
| `radio` | station | the radio |
| `setting` | key, value. For `key=angle`, value stays a numeric string: `0` Classic, `1` Rising, `2` Behind, `3` Inside. Camera choices give camera (`classic`, `rising`, `high`, `cabin`), source (`hud` or `settings`) and view_s (whole seconds in a player-owned view since the last choice or stretch start, including time stopped). A rapid retarget counts once per tap. Defaults and temporary views generate no choice. | which settings people change (choices only, no sliders) |
| `save_problem` | kind | damaged or failed saves |

PlayStats adds `schema` (2), `launch` (one-based eligible process launch in the install's
`play_stats_state.json`, shared across New Game reloads), `stretch` (0 before the first session,
then one-based within the launch) and `foreground_ms` (milliseconds since control, zero before
it, including reading paused screens and excluding time in the background). A recovered end
uses the saved fields from the last checkpoint. Older checkpoints lack these fields. Opting
in during play starts timing at opt-in and does not replay earlier milestones. The original `load_ms`, `title_ms`,
`t_play_s` and play minutes keep their old clocks, including any flight after the title.

Join offers, commitments and results by anonymous install, `launch` and `run`. The one-based
run ordinal is reserved at the first offer or direct entry and continues across stretches
and New Game. Refusals can leave gaps. Restores get a new run and also carry the original
`origin_launch` and `origin_run` when the checkpoint has them. Wallet keeps the pair under
`keep.run_origin` by checkpoint and clears it with settlement. Old saves can lack this pair.
Sources distinguish a tap, craft choice, courier challenge, phone, inbox, QUESTS, meeting,
retry or handoff from auto, drive_off, world and restore. Only explicit choices are deliberate.
For another run chosen within ten minutes, look for a different deliberate commitment after
a bank in the same launch with a foreground_ms difference of 0 to 600000 ms. Exclude restores
of that same origin. Rivals lack a GO signal. Their verified starts are recorded late, with
source verified and deliberate false, at a paid win or a confirmed loss on dismissal.
A quit can also fire the rival loss signal. Chase ends remain separate.

On session, leg and retention rows, `first_move_ms` is the launch's first observed car movement
in foreground milliseconds from control (−1 until seen). `moving_s` counts one-second car
samples with 1 to under 80 metres of horizontal travel after control, for the stretch, leg or
whole launch respectively. `pin` means a quest pin is set and `offer` means a call card or
free-driving request is up at sampling time. Both are booleans. No control values or positions
are sent.

Every event also carries `platform` (`ios`, `android`, or `mac_ios_app` for the iPhone app on a Mac: macOS presents it as an iPad (F's M4 Pro sent `iPad8,6`) with a Mac GPU, read by `MacMode.detect`, or an `iPhone99,x` / `iPad99,x` code; before 2026-12-20 Macs came in as `ios` with an iPad's model), `device_model`, `device_name` (`mac_ios_app` on a Mac), `os_version`, `test_device`, `lang`, `quality_tier` (set again when the level drawn changes, from 2026-12-10), `controls`, `gpu` (a slug from the GPU's name, `mali_g52_mc2`, `adreno_610`, `apple_a18_pro_gpu`; from 2026-12-04, on iOS only from 2026-12-20: Godot's "(Apple9)" suffix made the slug empty), `ram_gb` (the phone's memory, whole GiB), `opening` (the launch's opening, set at the title's tap: `first_win` a fresh save that starts at the kebab stand, `guide` the old guide, `none` any later launch; from build 21) (put on every event by `before_send`, so the SDK's own Installed/Opened events carry them too; before 2026-11-21 they and `$device_model` were missing on those and on builds before 18 Nov) and the
SDK's `$os`, `$os_version`, `$app_version`, `$session_id`. A string property must be a short slug
(`[a-z0-9_.-]`, at most 32 characters) or it is dropped, so no free text can leave.

A new event: a line in `EVENTS` and a listener in `play_stats.gd`, a row here and in
docs/privacy.md if it is a new kind of data, and the store answers checked.

## Privacy and the stores

docs/privacy.md (and the site's /privacy/), docs/store/app-store-connect.md section 4 (three data
types, not linked, not tracking, Analytics; the iOS preset's `privacy/collected_data/*`), and
docs/store/play-console.md "Data safety". Android has `permissions/internet=true` since this change.

## Reading the numbers

PostHog web app (EU), project "Around Warsaw" (id 351865): the dashboard "Around Warsaw: beta"
has DAU, sessions (new vs resumed), minutes per session, the first-hour funnel (fresh start → stand → choice
card → activity started → finished → guide done), D1/D7 retention, activities by kind and outcome, and
fps by quality tier. The project filters internal and test accounts by default, session replay is off,
IP discard is on, timezone Europe/Warsaw. The device model is sent since 2026-11-16 (`$device_model`, `device_name`): break fps and sessions down by `device_name` to count phones; `quality_tier` stays the main fps split.
The store forms for this are in docs/store/ (App Privacy: app-store-connect.md section 4; Data safety:
play-console.md section 3). The project can also be read with its free MCP server (`https://mcp.posthog.com/mcp`, only if F connects
it). Useful insights: DAU/WAU from `session_start`, retention (first `session_start` → any
`session_start` on day 1/7), average `session_end.minutes_played`, a funnel over `guide_beat`,
`activity_end` by `activity` and `how`, `fps_sample.avg_fps` by `quality_tier`.

For build 26, use `settings_now.camera` for adoption and order `setting` events with `key=angle`
to measure switches to and from each view. Sum `session_end.camera_high_s` and
`camera_cabin_s` for voluntary play and `camera_borrowed_s` for overrides. These counters use
the moving car sample, including vehicles the game lends to the player. Samples crossing a camera
transition are excluded. Resolution, scale, frame cap and camera changes restart the FPS window.
Helicopter flight has its own counters.
Break down `fps_sample` by quality, camera, camera_source and lens_lean. Compare voluntary use
(`player`) and borrowed race views (`race`) separately. Dedicated pictures use `heli`, `boat`,
`cinematic`, `venue` or `photo` as the effective camera where appropriate. A tunnel uses the
overhead cutaway and has `vehicle` ownership outside a race.

## Test devices and Macs (2026-11-21)

DEV page → "Urządzenie testowe (statystyki) · Test device (stats)" sets `test_device=true` on every
event from that device. In PostHog use the project's test-account filter, or a filter on
`test_device = false` (events from builds before this change have no value: treat null as real).
A Mac running the iOS app reports `platform=mac_ios_app`; filter it out of the phone counts the same way.

## Gaps this closed

- `session_end` missing for killed sessions: a session file is written every 15 s and a leftover
  one at the next launch becomes `session_end how=lost` plus `crashed_before` on `session_start`.
  (Backgrounding already sent `session_end` and flushed; the queue is on disk, so it left at the next launch.)
- The queue is flushed every 15 s of play, not only on the SDK's 30 s timer and on pause.
- Gameplay events stopped after 20 Nov 13:41 because nobody played in that time: 21 Nov has one
  `session_start` at 10:19 and the app was backgrounded or killed within a minute, with no activity
  (no bug found in the sending path; the 20 Nov device and 18 Nov tester sessions arrive).
