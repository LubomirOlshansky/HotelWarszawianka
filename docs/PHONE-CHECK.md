# The phone check: one list for the next build

Everything that only the iPhone can show, in the order of one sitting of about twenty minutes.
It replaces the phone lines scattered over `QUESTIONS.md`, the plans and the threads' notes
(plans review of 2026-11-15, `docs/design/tech-plans-review-2.md` section 8).

**Rules.**

- A pull request whose change note says "only the phone can show" adds **one file**
  `docs/phone-check/<id>.md` (format in `docs/phone-check/README.md`), not a line here: the weekly
  fold (`tools/changelog.py --fold`) moves it into the part it names, and keeps ids unique (since
  2026-12-03; before it every PR appended here and conflicted). A question with a default still goes
  to `docs/questions/`; a look goes there.
- F answers each line "fine", "wrong: ..." or "skip". An answered line leaves the page in the
  next bookkeeping pull request; a "wrong" becomes a backlog item for the line's thread.
- A build is cut when this page reaches 15 open lines or three days pass (`docs/WORKFLOW.md`
  "The build train"). The build's commit and its Mac gate results are named at the top.

**Build:** 11, commit `1d063882`, archived 2026-11-15; the upload waits for F's go. Last uploaded: TestFlight build 10 (2026-11-14).
**Mac gate at the build's commit:** run 2026-11-15, see `docs/builds/build-11.md`: no red step beyond the known `pois` Q3, `streaming` (step limit) and a flaky `police soak`.

## Next sitting: F's top 20 (reset 2026-12-10)

F chose on 2026-12-10 to keep the 20 rows the architecture audit ranked highest (launch, the save,
streaming hitches, the Adreno shader, the night frame, the first minutes) and to mark every other
open row accepted unseen. Those rows are in `docs/archive/phone-check-2026-12-10.md`; a thread that
needs one back adds it again as a new file in `docs/phone-check/`. New rows: at most one per pull
request, only for a named risk only the phone can show (CLAUDE.md).

## 1. Launch and the first minutes (3 min)

| # | Do | Look for | From |
| --- | --- | --- | --- |
| 1 | Delete the app, install, launch | the title comes up at once and nothing freezes; once before, a first launch froze and was not reproduced | TD-15, boot scene |
| 1a | Fresh save (or Settings → NOWA GRA), sound on: tap the title and watch the whole 12 s flight; then NOWA GRA again and tap at about 3 s | the city at night through "Dzień dobry, Warszawo!", the windows going dark, the sunrise with long shadows over Plac Defilad, full day as you get the car; **no hitch** on the first night frame (neon, lamp halos) or on the first frame with the sunrise shadows; **no grey far-away blocks or models popping in during the first seconds of the flight** (the title may wait 1-2 s longer on a fresh save); does 12 s feel right with her voice, and do the dog, church bell, birds and tram bell sit under her or cover her; the tap at 3 s drops to the car and the day comes in within a second | the morning opening #911 |
| 2 | Update over the old build | settings and the save are as they were | #666 |
| 3 | Play the first ten minutes on a fresh save, taking what is offered | do the calls and offers crowd each other, or leave you with nothing to do | #774, the kit ports |
| 3a | Launch twice (cold after an install, then warm) and time from the tap to the city | the city comes up no more than about half a second later than in build 10, behind the title (the landmark code is now 17 files in one chain; its cold load in the cloud's debug engine went from 1.9 s to 2.35 s) | TD-10, the landmarks split |
| 3b | Drive a little, swipe home, then close the game from the app switcher and launch it again | the car is where you left it and the money as it was; no "ZAPIS NIEUDANY / SAVE FAILED" note at any time (it shows only when a write fails) | saves when the app leaves |
| 14z | On a fresh save: (a) pull in at the first kebab stand, press GO, then drive away from the door for a minute; (b) new save again, ignore the stand and drive elsewhere past 1:30; (c) take the first order and press ✕ | (a) after about 45 s with no step closer the order goes back with one toast "The kebab goes back to the stand", no red card, and the stand gives the same short order again; (b) the yellow arrow to the stand goes with one toast at 1:30 and Pani Halina rolls up a little later; (c) the same quiet toast, no red card; does the 45 s feel fair, or too short for a lost player | First hour step 1, quiet first kebab |
| 3e | Play two minutes, swipe home, wait a minute, come back; then Settings → Dźwięk → "Anonimowa statystyka" → Wył. | in PostHog (EU, project Around Warsaw → Activity) the session's `session_start`, `fps_sample` and `session_end` arrive within a minute or two, one person, no IP; after Wył. only `stats_off` comes and nothing more; the game never stutters when it sends | play stats (PostHog's Godot SDK is unverified on real phones) |
| 3tm | The phone button (right of the gear; on a Tajny klient save it appears after the first quest): tap it in landscape on the iPhone | the compact portrait handset sits on the right inside the safe area (notch and home bar clear), the four icons ŁUBER, GŁODNO, ZADANIA and COTAM each read at a glance and are easy to hit with a thumb (at least 44 pt), the grey home bar at the bottom closes it, a tap outside closes it, the game is paused under it; the four pixel-art icons (taxi, kebab, flag, speech bubble) read clearly at thumb size and are not blurry | phone v2, #1138 |

## 2. Driving feel: Settings → Świat (6 min)

| # | Do | Look for | From |
| --- | --- | --- | --- |
| 6 | The same switch **off** (what testers get): drive fast along Marszałkowska and over a bridge | a hitch each time new streets come in (the fences' colliders are rebuilt at sector load, about 3.3 ms per sector in the cloud) | #780, #732 |

## 3. Races and police (4 min)

| # | Do | Look for | From |
| --- | --- | --- | --- |

## 4. Places (4 min)

| # | Do | Look for | From |
| --- | --- | --- | --- |

## 5. The frame (3 min)

| # | Do | Look for | From |
| --- | --- | --- | --- |
| 16 | Settings → BENCH, run it | the numbers against the last build's | budgets |
| 17 | Drive across the map for three minutes without stopping | streets that come in late, a hole in the ground, heat | #732 |
| 15zm | Graphics levels: iPhone 11 at Ultra; Nothing Phone on Auto; iPhone 16 Pro Max at Max; then Settings → Obraz → Pełny on the 16 Pro Max (Low Power Mode off, charged) | the iPhone 11 at Ultra is the sharp 2x picture with smooth edges (MSAA) and holds 60 (it was about 42 at the full picture); the Nothing Phone starts on Low and runs a steady 30 without stutter; Max reads sharper than Ultra (finer shadows, crisp roads at a slant, the rounder trees) and holds near 60 on the 16 Pro Max; Pełny is the full-resolution picture (expect 30-37 fps there) and Piksel brings back 60. Still owed: the 16 Pro Max bench of Ultra, Max and Max + Pełny in normal power mode (the 2026-11-21 run was at 60 Hz in Low Power Mode) | graphics levels PR #996 |
| 15zu | On the Android phone: in play press back; open the full map and press back; on the settings card press back | back in play opens the settings card (the game pauses), on the map back closes the map, nothing ever closes the game; relaunch shows no "lost session" | beta bug sweep |
| 15zzsgn | Look at three other lit signs from the street and from the opposite side or above (a Nowy Świat neon, a sign at Rondo Dmowskiego, a Złote Tarasy or Varso word), by night and by day | every word reads left to right from both sides, none reads backwards or flipped, and the plate and glow behind a sign look the same as before | Hotel MDM sign, PR #1104 (neon shader flips back faces) |
| 15zzopen | Fresh save (Settings → NOWA GRA) on a normal launch, no DEV switch: drive; turn Kebabulo down once; drive on; then take him; after the whole opening drive on | Kebabulo rings about 30 s in (the Tajny klient is on without DEV); while he waits for an answer no other friend, rival or ŁUBER call rings (stands and cards you drive up to still work); after the opening Kuba (always Kuba) calls about padel within about 40 s of driving; winning the Porsza race shows gold on HISTORIA, losing it silver | story PR 2 |
| 15zznhouse | On the iPhone 16 Pro Max, the Samsung A56 and the Nothing: on the game clock at about 20:00 and 03:00, drive through Muranów (Nowolipki) and then along the office blocks of Wola | Muranów's flats glow warm at 20:00 (more than before) and keep a scattered few at 03:00; the grey office blocks are lit in the evening and nearly dark at 03:00; nothing flickers as the hour moves; the frame as before | night houses, B3 |
| 15zznrank | On the iPhone 16 Pro Max, the Samsung A56 and the Nothing: at about 20:00 and 23:30 on the game clock, drive Grzybowska past Unique Tower and fly the HELI round it for 20 s; then drive Krakowskie Przedmieście past Hotel Bristol | Unique Tower lights in whole floors with a few runs of bays breaking out, cool white, fewer floors at 23:30; Bristol and the photo fronts show more warm windows than before at 20:00 but nothing reads blown out; by day the glass looks as before; the Android phones show the same lit floors as the iPhone (no flicker or speckle: the pane data needs full precision); the frame as before | night ranks, B1 |
| 15zzdrift2 | Settings → DEV → BOKIEM / DRIFT at night, then by day (the clock), at Graphics High and then Low; drive two runs each, kick into ZONA on both loops, flick at both crossovers, then WIDOK Z GÓRY | the Narodowy stands rise at the corners of the iso view with a crowd (phones lit at night, a wave round the bowl when you bank or hit a ZONA), the LED boards read TURBO TUR, KEBAB FM 87,3, PUCHAR BOKIEM ...; flame jets fire on the island by the zone you hit; the green wedge, the ring, the gold pile and the top strip read over the floor on every heading; at night the floor and car are floodlit, the stands dark; WIDOK Z GÓRY hides the spire's screen cube; **BENCH in the stadium at High and Low: fps and 1 % low with two loops of smoke** (goal 60, 1 % low ≥ 55 at High); **the first visit's build hitch**: the stadium is built on the first entry (about 75-100 ms on the Mac for its meshes and atlas), so say whether the tap on BOKIEM / DRIFT stalls before the floor shows, and how long | drift stadium PR 2 (drift_venue.gd) |
| 15zzsky | At night and at 03:00, drive Rondo ONZ and the Palace, then fly the HELI over the centre; once more at dusk | towers keep a faint outline against the sky, lit windows still lead, no grey haze over the low houses and the blacks stay deep on the OLED screen; dusk looks as before; buildings still draw on the Nothing (lite shader); the frame as before | Sky glow on walls (night plan C3) |

## Answers F owes that are not looks

These wait in `QUESTIONS.md` and block something: the opening's "go" (drop the ignored first
kebab, then Mati's call); the Powiśle bar names; the Android build's go. (The walls' four
defaults were answered on 2026-11-15.)
