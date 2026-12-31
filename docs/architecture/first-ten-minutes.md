# The first ten minutes

The opening teaches driving through an optional short delivery. Payment or lesson exit opens the phone. The seven main chapters advance in fixed order by earned finish or confirmed chapter skip. Chapter 1 clearance opens flight and LISTA. Career facts and the running activity determine the opening state.

## States and restart

| State | Entry and next action | Restart |
| --- | --- | --- |
| Controls | A new career owes chapter one. GO is the only button: it leads to the stand and the short first delivery, and nobody skips the controls lesson (F 2026-12-26; it had SKIP LESSON). Its cues carry no SKIP TIPS and take no tap as an answer (`hud.lesson_must`). On Classic touch the card also holds two pictures, ARROWS and SLIDER (slider preselected), picked while the car is held. Phone and flight are locked. | Show the controls again. |
| Controls lesson | Three controls, each where the road first needs it (F 22 Dec; on build 21 the lesson hid while the order ran and 0 of 7 new players finished STEER or BRAKE). GAS has a ticket right after the controls card. BRAKE has none on the first delivery: the stand's own cue shows the real button to a car that comes in too fast, and braking or taking the order ends the step. STEER comes up on the delivery about 5 s before the order's next turn (75 to 120 m to the middle of the crossing), says which way, lights that side of the control in use, and ends after 0.3 s of steering that way; it stays for the next turn when this one was missed, and never comes up for a player who has already held a turn. It has no pictures and takes no taps, hides in the last 45 m before the door, and holds the vendor's own line about the turn. Reversing is no step: `hints.gd` says it to a player who is stuck. Nothing greys the city and nothing stops the car. HOW TO PLAY replays GAS, BRAKE and STEER in a row, each with a visible confirmation (GAS 0.5 s, BRAKE 0.9 s, STEER 0.7 s) or an outside tap; that STEER also shows the ARROWS and SLIDER pictures on Classic touch. The first win or a skip ends whatever is left. A committed race retires the lesson. | Restart at the next unfinished step. A finished or retired lesson returns only on an explicit HOW TO PLAY replay. |
| Driving, pickup, unpaid delivery | GO lights the stand pin or edge pointer and minimap route. Pickup text follows during the approach. Driving 400 m from the ring, driving 90 eligible seconds before pickup (counted once GAS is done), or cancelling or stalling the delivery ends the tour. On the delivery a player who stands still for 10 s or gets 100 m farther from the door than before reads one line that sends them back to the arrow; after 25 s or 200 m the customer walks to the car's own road, 80 to 190 m straight ahead, twice at most (to the car itself when it stands within 40 m of the door). 45 s more without progress ends the order. So do 45 s spent 200 m or more away with two turns back driven past: that player wants something else. | An unfinished opening tour restarts at the stand approach. |
| First receipt | Credit the delivery once and open the phone. CHOOSE A MISSION, or standing still until the receipt goes, opens the full map with its three mission posters, Kebabulo's the big one (F 2026-12-26). START begins a mission. Another mission, or the map closed for a free drive, counts as LATER to his call: he rings after 90 s, with no second choice card. A player who drives off the receipt gets his call ten seconds later. | Preserve the wallet credit and pending invitation. |
| Skipped or receipt closed | Call Kebabulo manually or wait for his invitation. Flight is locked. A let-go tour (400 m, 90 s, cancel or stall) retires the guided short order and leaves the regular stand open for normal orders. | Preserve phone access and the pending call. A skipped save has no first-stand objective. |
| Unseen invitation | Wait for eligible presentation or call manually. | Restore remaining eligible delay. |
| Ring or answered offer | Answer and choose whether to accept. STORY keeps the invitation after it has been shown. | Keep CALL BACK in STORY and resume any saved re-ring delay. A ring already shown consumes its attempt. |
| Missed ring | Keep the SMS and CALL BACK at the top of STORY, with one live missed-call badge for the chapter. | Restore the badge with its original five-minute expiry and resume the remaining re-ring delay. |
| Decline, expired offer or interrupted ring | Keep CALL BACK available and resume counting eligible time for any remaining re-ring. | Restore the remaining delay and the same SMS. |
| Player-placed ring | ANSWER opens the offer. After six seconds the card stays actionable and the ringtone stops. | Keep the exposed SMS and any existing re-ring delay. |
| LATER or NOT NOW pressed | About 7 s later, once per save, a side card offers two things close by: a short race with Janusz (600 to 1,400 m, to the nearest finish) and a short kebab order from the nearest stand (door within 550 m of the car). When one of them can't be had the card offers the other. Kebabulo's re-rings each open with new words. | A shown card is not offered again. |
| Re-rings exhausted | The SMS and CALL BACK stay at the top of STORY. | Keep manual access. |
| DALEJ or PÓŹNIEJ | A shown result introduces its successor. DALEJ starts it and PÓŹNIEJ or JUST DRIVE leaves its SMS. | Preserve the successor and manual access. An unseen successor may still receive one initial call. |
| Chapter accepted or checkpoint saved | Follow the chapter objective. The advance pays once. Leaving the chapter keeps a manual RESUME action in STORY. | Resume the checkpoint before considering any guide spawn. |
| Failed or stalled | Retry, resume or confirm an eligible chapter skip. | Restore failure count and eligibility. |
| Chapter 1's route | By car to Kemal's and to the Palm. Kebabulo lends his helicopter for the way home. It appears at take-off after LET'S FLY!, steers itself and leans with the thumb. A replay races his Porsza home instead. | A game closed after the tasting comes back with the LET'S FLY! card where the car stands. |
| Chapter cleared | Resolve the next uncleared friend. Chapter 1 opens HELI and LISTA; the first clear's card is headed HELICOPTER UNLOCKED and answers FLY NOW (takes off at once, the successor waits in STORY), PLAY 2/7, ALL QUESTS or ✕ (just drive). | Preserve clearance and invitation state. |
| Replay | Temporarily run a cleared chapter. | Preserve career progression and earned rewards. |
| Historical career | Preserve established story completion and earned flight. | Keep the migrated facts on subsequent loads. |

An automatic story call waits for ground play, a free offer slot and ring admission. The receipt-close event starts Kebabulo’s ten eligible seconds. After a skip, the delay can count once the first 20 playable seconds have elapsed. A successor without a shown handoff can get one call after six eligible seconds. That owed call is the story's handoff, so it asks only the ringing card's gate (`ring_ok`), never the friends' call pacing (`call_ok`: the 45 s quiet after a run, settle, card spacing, the call gap; F 2026-12-21, build 21: out of Smoła's room Darek waited past half a minute). A handoff card that says the next chapter cannot start from here (padel ends in the air) presents nothing, so that call stays armed. Its priority expires after 300 eligible seconds. The current chapter stays first in the phone, including during another job or with a selected destination.

## Owners and ordering

| Owner | Decision |
| --- | --- |
| `first10.gd` | Establishes the opening obligation before any first payment. Owns lesson phases and derives phone and flight eligibility from Wallet and StoryArc. |
| `first10.gd`, `lesson_steps.gd` and `hud.lesson_coach` | `lesson_steps.gd` owns the shared step indices. `first10.gd` `_road_lesson` decides what the first delivery teaches and when, from the order's own route (`jobs.gd` `first_turn`, `target_route.gd` `next_turn`), and detects one held turn in Classic (towards the turn on the road) and distinct requested headings in Point and Fixed. The HUD draws the ticket and the cue for the active controls, including the two real arrow buttons in Arrows, and reports when the confirmation is visible. Words are in `tips.json` `lesson_*`. The first win, tips off and a committed race all retire the lesson. A race that interrupts the opening tour records the skipped first win in the same save. |
| `story_arc.gd` | Distinguishes earned completion from clearance and resolves the earliest uncleared chapter. |
| `story_quests.gd` | Owns invitation policy, the eligible re-ring clock, first-clear admission, skip eligibility, replay identity and successor handoffs. |
| `activities.gd`, `offer_slot.gd` | Admit automatic callers and competing activities. Kebabulo’s due re-ring keeps STORY priority over waiting friends and rivals. Bartek requires chapter 1 clearance. Automatic 112 also requires 600 foreground seconds. |
| `tajny_klient.gd` | Owns opening gameplay, advance consumption, checkpoints, earned settlement and replay cleanup. |
| `phone.gd`, `phone_rules.gd`, `phone_hub.gd` | Render the first STORY ticket and dispatch its action, followed by the current side job, chosen destination and optional work. The first free takeoff can offer one optional Old Town pin. |
| `jobs.gd` | Owns guided order arrival, the lost player's help (`_first_help`, `closer_spot`), the short order (`short_offer`, `take_short`), retirement, payment and receipt lifetime. The end of the job closes the receipt on button press, timeout or drive-off. While Kebabulo's opening call is owed and unrung (`tajny_klient.gd` `win_call_pending`, wired as `jobs.call_first` by `first10.gd`), no stand or station starts an ordinary order, for at most 90 s of play. |
| `activity.gd`, HUD, `messages.gd` | Carry call origin from the caller through the card and message director. Messages owns ring and reading admission, phase cleanup and automatic broadcast quiet. |
| `hints.gd` and the HUD | Choose eligible teaching cues and record actual display. Route, distance, heat and cancellation remain usable while a caption holds the explanatory line. |
| `wallet.gd` | Serializes career facts and commits payments, progress and migrations. |
| `main.gd` | Wires the owners and routes driver inputs through the flight rule. Landing remains available. |

One reading slot covers onboarding at rest and in motion. Safety can interrupt a decision. The current decision has priority over a driving cue, followed by the objective or reaction, optional teaching and flavour. The delivery phase withdraws pickup directions before Jobs publishes the destination. A decision temporarily hides persistent objectives and eligible discoveries. An activity withdraws its own objective when the leg changes. Automatic track captions and host speech stay quiet for the first 20 playable seconds across launches and throughout the guided lesson and receipt. Time on the controls card is excluded from the radio and Dispatch clocks, and time parked after gaining control counts. The existing longer host hold still applies. Music, cinematic narration and deliberate station changes continue to use their own paths.

First10 supplies independent phone and flight eligibility. HUD, input, hints and activity starts consume those facts. QuestBook supplies the shared STORY row. Jobs owns the automatic kiosk pickup and authored left-turn delivery. Janusz remains optional: `first10.gd` `later_choice` offers his short race beside a short order after LATER.

## Flow

The states above as one picture. Every arrow is an owner's decision (`first10.gd`, `story_quests.gd`, `activity.gd`, `story_arc.gd`); a guard in the last table protects it.

```mermaid
flowchart TD
    A[New career: controls shown] -->|GO| B[Stand objective, pickup, delivery]
    B -->|paid or guided order retired| P[Phone opens, flight still locked]
    P --> K{Kebabulo: 10 eligible seconds}
    P -->|tap on the locked HELI| T[Toast points to Kebabulo's job on the map]
    K -->|rings| R[Ring and offer]
    K -->|calls manually from STORY| R
    R -->|accept| C[Chapter run, checkpoint saved]
    R -->|decline, miss, expire, interrupt| S[SMS and CALL BACK at the top of STORY]
    S -->|CALL BACK or QUESTS CALL| R
    S -->|LATER pressed, once per save| L[Side card: short race or short order]
    S -->|Kebabulo after 90 eligible seconds, up to two re-rings| R
    C -->|win| D[Chapter cleared, result card]
    C -->|leave| RES[RESUME in STORY]
    RES --> C
    C -->|failed or stalled| F{Skip offered after 3 tries or a stall}
    F -->|retry| C
    F -->|confirm skip, no credit| D
    D -->|chapter 1| H[HELI and LISTA open]
    D -->|DALEJ| N[Next friend starts]
    D -->|FLY NOW, first clear of chapter 1| S2
    D -->|PÓŹNIEJ or JUST DRIVE| S2[Successor SMS, one initial call allowed]
    H --> N
    N --> R
    S2 -->|CALL BACK| R
    D -->|from QUESTS| RP[Replay, no new credit]
```

## Keeping this document true

- A pull request that changes a state, an owner, a saved key or an ordering rule in the tables or the diagram edits this file in the same change. The reviewer checks the diff against the code, not against memory.
- A new guard goes into the last table with its check name; a removed or renamed check is removed here too. `check_first10`, `check_story_arc`, `check_story_quests` and `check_tajny` are the guards that fail first when this document and the code drift apart.
- The daily review reads this file when a merged change touches `first10.gd`, `story_quests.gd`, `story_arc.gd`, `tajny_klient.gd` or the phone's STORY row, and logs a finding if the file was not updated.
- When the order of chapters, the opening rules or the skip rule change, the PR also updates `docs/design/story-structure.md` and says so in its change note.

## Persistence

The next unfinished controls step is `intro.lesson_next`. The older `intro.lesson_step` (GAS, STEER, BRAKE, REVERSE) moves over on load (`lesson_steps.gd` `migrate`): STEER or BRAKE next goes on at BRAKE, REVERSE next is finished. The step is saved after the visible confirmation finishes or an outside tap advances it. A launch with no step starts at GAS when the lesson is due. Finishing or retiring the lesson removes the step and sets `intro.lesson_done`. HOW TO PLAY replay replaces that mark with a new GAS step. Both fields belong to opening setup for Wallet's progress check, and New Game clears the entire `intro` section.

The opening contract lives in `intro.opening_rules`. The lesson result is `intro.first_win`, with `1` for paid and `2` for skipped. Migration resolves ambiguous historical result markers using payment facts, preserves chapter credit and records `intro.legacy_flight` for earned flight. First payout and its pending invitation share a transaction, as do chapter settlement and its payment.

Wallet keeps exposed chapters in `intro.qinvite_<id>`, attempts in `intro.qtried_<id>` and the once-only Old Town suggestion in `intro.heli_old_town_seen`. The initial eligible delay travels with normal saves under `keep.tajny_win_call` and `keep.qowed_time`. The first visible automatic Kebabulo ring saves exposure and `keep.qrering_<id>` together. Its `left` is the remaining eligible seconds and its `n` counts visible re-rings. Normal saves and background flushes carry the remaining time. Each visible re-ring advances the count. The second re-ring, chapter acceptance, clearance or confirmed skip erase the record. The scheduler discards invalid records and records for chapters already started or no longer current. Existing exposure without a retry record retains manual access.

Call origin is session-local. Activity passes AUTO, RETRY or PLAYER to the HUD and message director; the 112 dispatcher (missions.gd) rings as LINE. RETRY, PLAYER and LINE closures preserve the ordinary decline streak, so an unanswered dispatcher call spaces the next call but never slows the friends (guards: check_hud `_check_call_origin`, check_rescue_play C, verify `calls-soak`). Only a genuine unanswered timed ring creates a miss; a police chase that cuts the next chapter's unanswered automatic ring counts as one (activities.gd `chase_started`), an answered or player-placed call does not.

Inherited refusals, unfinished run marks and saved PÓŹNIEJ states migrate to manual access. A legacy `keep.tajny_invitation` can supply an original miss timestamp. `keep.story_miss` carries the chapter ID and wall time for the live badge. A live miss replaces any restored miss with the same chapter ID. It expires after five minutes and is cleared on visible callback, start or inbox eviction. The SMS keeps its own lifetime as part of the current chapter. `keep.opening_foreground_s` caps at 600 and falls back to zero for malformed values. It seeds radio grace and rescue admission after restart and is written with normal saves and background flushes. HUD widgets and caption timers are session-local.

Wallet v4 persists chapter skips in `intro.qskip_<id>` and keeps attempt eligibility, consumed advances and replay identity. Historical job counts supply completion credit during migration only.

## Regression guards

| Invariant | Check |
| --- | --- |
| New production careers owe chapter one before payment, including after resetting with a retained DEV setting | `check_first10`, `check_story_arc`, `check_tajny` |
| HOW TO PLAY runs GAS, BRAKE and STEER in order and advances after each visible success hold or an outside tap. An alert preserves the remaining hold | `check_first10`, `check_hud` |
| On the first delivery BRAKE has no ticket, STEER comes up before the order's turn while the job is on and the turn's arrow is up, says the side, ignores the other side, takes no taps, and is skipped for a player who steers already. | `check_first10` (`_road_lesson`) |
| A save from the older order goes on without skipping a control it owed | `check_save` (`_old_lesson_steps`) |
| STEER completes from wheel input alone, at rest too, and greys nothing. Arrows lights the real buttons and names them in Polish and English. Point and Fixed accept distinct requested headings | `check_first10`, `check_hud`, `check_ui_kit` |
| The next unfinished step survives restart and New Game clears it. A first win, skip, tips off or committed race retires the lesson, including a HOW TO PLAY replay at race start | `check_first10`, `check_save`, `check_rivals` |
| Phone opens on lesson exit or payment. Flight opens on chapter 1 clearance or preserved historical entitlement | `check_first10`, `check_save`, `check_heli_switch` |
| Older careers retain chapter credit, earned flight and unfinished lessons where applicable | `check_save` |
| A governed save containing a kebab payment but missing the first-win result still has its phone locked when it has no chapter progress or flight entitlement | `check_save` |
| GO publishes the stand objective in four headings and while parked. Pickup text arrives with the pickup phase | `check_first10` |
| Reaching 400 m during the lesson or driving 90 seconds while the lesson is inactive retires the order and queues Kebabulo. A skipped save keeps the objective retired on restart | `check_first10` |
| After a paid or let-go first order, no ordinary order starts before Kebabulo's opening call rings; the hold ends at the ring or after 90 s of play (F 21 Dec) | `check_tajny`, `check_job_play` |
| The first delivery's lesson has no way out: one button on the controls card, no SKIP TIPS, no tap past a step; a HOW TO PLAY replay has both (F 2026-12-26) | `check_first10` |
| The first receipt opens the map; his START, another mission, a closed map, a drive-off, a chase and a closed app each use his invitation once | `check_tajny` (`_receipt_job`) |
| Production cancellation and stall retire the guided order without a wait toast. Revisiting the vendor gives a normal order | `check_job_play` |
| A player who stands still or drives away on the first delivery gets the line, then the customer on the car's own road (open ground, straight ahead, nearer than before), twice at most; a police stop does not count. A dropped order reports the metres left and the helps | `check_job_play` (`_first_helps`) |
| LATER brings the two things once: each button starts only its own, a missing one leaves the other, and the short order is short once | `check_first10` (`_later_two_things`), `check_job_play` (`_short_order`), `check_tajny` |
| Kebabulo's two re-rings open with their own words and keep the promise of the helicopter | `check_tajny` |
| Kebabulo has priority when automatic callers compete. Bartek and Dispatch wait for their milestones. Voluntary work uses the manual gate | `check_activity`, `check_ev_tow`, `check_rescue_play` |
| The first payout and refusals keep Kebabulo next. A stale Bartek tap cannot start the tow | `check_story_quests`, `check_phone_hub` |
| Declines and misses allow two re-rings at 90 eligible seconds each. A restart during the wait or on a visible card preserves the remaining entitlement | `check_tajny`, `check_call_cards` |
| Runs, orders and background pause the retry clock. A waiting friend or rival yields to a due re-ring. Accepting the offer clears the retry with the opening checkpoint | `check_story_quests` |
| A live chapter miss replaces its restored entry before inbox eviction | `check_activity`, `check_tajny` |
| QUESTS CALL and STORY CALL BACK show the same ringing card. The tone stops after six seconds, the card survives the ordinary timeout, and ANSWER opens the offer with its chapter-time hook. RETRY and PLAYER preserve the refusal streak | `check_call_cards`, `check_hud`, `check_story_quests` |
| A long receipt holds the initial invitation. A manual return resumes an unfinished checkpoint. Restart preserves manual access and genuine miss expiry. Invalid or incomplete legacy invitation records fall back to ordinary timing | `check_tajny` |
| After the paid receipt closes, Kebabulo rings with a visible card and saves presentation while the HUD measures 50 km/h or more; the map tip waits for him | `check_tajny`, `opening-drive` (production opening on the prebuilt city) |
| A spent reading budget and an active caption allow an otherwise eligible call. The live turn, opening grace, guided lesson, receipt and decision holds still apply | `check_messages`, `check_first10` |
| Chapter 1's first clear says the helicopter is open on CO DALEJ; a replay or an older save's earned flight does not | `check_tajny` |
| Kebabulo's ring and offer promise the helicopter to a save that can't fly yet. A locked HELI tap shows one bilingual explanation and points to the job on the map once PHONE opens | `check_tajny` (`_helicopter_promise`), `check_hud`, `check_first10` |
| The first delivery and receipt add no helicopter to the world. The chapter takes off after Kebabulo offers the flight home | `check_tajny` (`_receipt_job`, `_way_home`), `check_first_flight` |
| The way home from the Palm lands at Kemal's from the Palm's kerb with the thumb off, held up, down, left or right, and never touches a wall; the window follows | `check_first_flight`, `check_tajny` (`_way_home`) |
| FLY NOW ends the chapter first, leaves the successor's SMS and takes off once | `check_tajny` (`_helicopter_promise`) |
| The guided first kebab never cools (F 19 Dec): its delivery always pays three stars and its hint does not count down; every other order cools as before | `check_job_play` |
| Unseen calls retain their delay. Skips survive reload, replay preserves the successor and first-time awards remain unique | `check_story_quests`, `check_save`, `check_stats` |
| The destination caption survives pickup. The first result announces the phone unlock and releases reading attention once | `check_job_play` |
| Decisions pause discovery captions. Safety can interrupt, stale phases clear, and host and track quiet survive a quick restart | `check_messages`, `check_first10` |

## Opening and story rules

**Adopt F’s retained spawn, Astra’s seven-chapter order, the later call-plus-SMS proposal and F’s 15 Dec skip/replay requirement.** The architecture document becomes the normative contract. The other documents describe content, implementation or historical diagnosis.

1. **Opening.** GO (F 2026-12-26: nobody skips the controls lesson). Keep `First10.START`, heading 339.8°, kiosk approximately 35 m ahead and ticketless slow pickup. GO makes the stand ring, pin or edge pointer, and minimap route live in any heading, respecting the edge-arrow setting. The objective stays while parked and the pickup text waits for the pickup phase. Left at the crossing, no reversal. Świętokrzyska 30 is a candidate pending lane validation. Target payment in 50–75 seconds. One receipt with actual credit and PHONE UNLOCKED.
2. **Access.** Payment or abandonment opens PHONE and queues Kebabulo’s invitation. Before pickup, reaching 400 m from the stand ring ends the tour even during the controls lesson. The 90-second driving timeout counts only while the live lesson is inactive. Cancellation or a stall after pickup also ends the tour. Each unpaid exit saves SKIPPED, retires the guided order without a wait toast, leaves the stand open for ordinary orders and prevents the objective from returning on restart. Unpaid exits grant nothing. Chapter 1 remains due. HELI and LISTA open on chapter 1 clearance, including an eligible confirmed chapter skip. Landing always works.
3. **Order.** Kebabulo → Bartek → Kuba → Aga → Mati → Darek → Szymek. Chapters 1–7 have fixed first-clear order. Optional jobs, exploration and hidden stories remain independent. Calls, QUESTS, map, walk-ups, greetings, PLAY and handoffs share eligibility.
4. **Invitations.** Kebabulo owns the first automatic invitation after ten eligible seconds, including eligible parked time. His automatic rings each wait up to 20 seconds for an answer. A visible successor handoff with PLAY consumes that friend’s invitation; a blocked one (OK only) does not. Without a handoff, allow one call after six eligible seconds, outside the friends' call pacing. Release an undeliverable successor’s priority after 300 free seconds into manual access.
5. **Deferral.** Decline, unanswered ring, answered-offer expiry, PÓŹNIEJ, JUST DRIVE or interruption after presentation leaves one SMS in STORY. After the first visible automatic invitation, Kebabulo re-rings at most twice, after 90 eligible seconds each. The clock requires ground play, ring admission and a free slot, and pauses for runs and order holds. Due re-rings keep STORY priority and use their own pacing. A pressed LATER or NOT NOW brings the card with a short race and a short order once per save (F 24 Dec, idea 3 of the first ten minutes); an unanswered call brings none. Genuine missed rings share the five-entry, 300-wall-second inbox, with one badge entry per chapter. The SMS stays after badge expiry and after both re-rings.
6. **Admission.** Ring admission requires free play and at least 20 playable seconds. It holds during a live navigation turn (up to six seconds), a decision, the guided lesson and the first receipt. Speed, the reading budget and active captions leave ring eligibility unchanged. Callers apply their own ground and offer rules. Kebabulo's first call alone may ring over a taken GŁODNO order that is still on its way to the counter, because the stands wait for that call. Kebabulo counts ten eligible seconds after the receipt closes or the tour is let go, subject to the opening grace. Other automatic calls using the shared offer gate also wait for settle, spacing, post-finish quiet and the call gap. Clocks do not catch up from pause, flight, chase, competing activity or background. Story priority precedes friend, rescue, request and rival. Manual rescue follows chapter 1 clearance and ordinary gates. Automatic 112 additionally requires 600 accumulated foreground seconds.
7. **Phone and navigation.** STORY first, active commitment and cancellation second, voluntary destination next, optional work below. The locked HELI chip shows one toast about earning Kebabulo's helicopter. QUESTS CALL and STORY CALL BACK show the ringing phone with ANSWER and DECLINE. The player-placed ringtone stops after six seconds and the card stays available while it owns the slot. These calls leave the decline streak and missed-call inbox alone, except that a visible callback clears its matching miss. ANSWER opens the offer and ACCEPT commits. RETRY, RESUME and replay keep their existing entry paths. DALEJ starts directly after validation. Only successful affirmative story starts change authored time. Chapter 1 retains current time. Story boat time is 06:30, ordinary opening 07:00. One current gold star and one active navigation arrow.
8. **Attention.** Safety → decision/receipt → necessary driving cue → objective/reaction → optional teaching → flavour. Apply while moving and stopped. The speed-based reading budget applies to captions. A visible ringing card takes decision priority and retires non-safety reading during chapter 1. Remove obsolete phase messages. Keep distance, heat and cancellation accessible. Suppress automatic host speech and track captions for the first 20 playable seconds across launches and through the lesson and receipt. Preserve the longer 30 driven-second host hold. Music, pre-control narration and deliberate station changes remain available.
9. **Collection.** LISTA holds experiences separately from seven earned friend inscriptions. First uncommitted flight offers Starówka z góry once. Retire cassette acquisition and guidance together while preserving historical rewards.
