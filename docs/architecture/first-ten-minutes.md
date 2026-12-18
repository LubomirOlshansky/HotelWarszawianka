# The first ten minutes

The opening teaches driving through an optional short delivery. Payment or lesson exit opens the phone. The seven main chapters advance in fixed order by earned finish or confirmed chapter skip. Chapter 1 clearance opens flight and LISTA. Career facts and the running activity determine the opening state.

## States and restart

| State | Entry and next action | Restart |
| --- | --- | --- |
| Controls | A new career owes chapter one. Choose GO or SKIP TOUR. Phone and flight are locked. | Show the controls again. |
| Controls lesson | After the controls card and before the first order, four steps teach GAS, STEER (slide anywhere on the screen), BRAKE and REVERSE (brake again while stopped). Each completed action shows a 1.2 s success hold before the next step. A tap outside the lit control also advances. The overlay never times out. | Restart at GAS until the lesson ends. A finished or retired lesson never returns. |
| Driving, pickup, unpaid delivery | Follow the current guided objective. Skip or abandon to open the phone. | Restart the unpaid lesson at its approach. |
| First receipt | Credit the delivery once and open the phone. Read or dismiss the receipt. | Preserve the wallet credit and pending invitation. |
| Skipped or receipt closed | Call Kebabulo manually or wait for his invitation. Flight is locked. | Preserve phone access and the pending call. |
| Unseen invitation | Wait for eligible presentation or call manually. | Restore remaining eligible delay. |
| Ring or answered offer | Answer and choose whether to accept. STORY keeps the invitation after it has been shown. | Restore the invitation as a manual callback in STORY. |
| Missed ring | Show one silent SMS in STORY and one live missed-call badge. | Recover the original five-minute expiry. The SMS stays. |
| Decline, expired offer or interrupted ring | Show the same SMS without a missed-call badge. The player can call back and accept at any time the start is available. | Keep the chapter available manually. |
| DALEJ or PÓŹNIEJ | A shown result introduces its successor. DALEJ starts it and PÓŹNIEJ or JUST DRIVE leaves its SMS. | Preserve the successor and manual access. An unseen successor may still receive one initial call. |
| Chapter accepted or checkpoint saved | Follow the chapter objective. The advance pays once. Leaving the chapter keeps a manual RESUME action in STORY. | Resume the checkpoint before considering any guide spawn. |
| Failed or stalled | Retry, resume or confirm an eligible chapter skip. | Restore failure count and eligibility. |
| Chapter cleared | Resolve the next uncleared friend. Chapter 1 opens HELI and LISTA. | Preserve clearance and invitation state. |
| Replay | Temporarily run a cleared chapter. | Preserve career progression and earned rewards. |
| Historical career | Preserve established story completion and earned flight. | Keep the migrated facts on subsequent loads. |

An automatic story call waits for a free offer slot, ground play and readable attention. The receipt-close event starts Kebabulo’s ten eligible seconds. A skip starts them directly. A successor without a shown handoff can get one call after six eligible seconds. Its priority expires after 300 eligible seconds. The current chapter stays first in the phone, including during another job or with a selected destination.

## Owners and ordering

| Owner | Decision |
| --- | --- |
| `first10.gd` | Establishes the opening obligation before any first payment. Owns lesson phases and derives phone and flight eligibility from Wallet and StoryArc. |
| `first10.gd` lesson (steps GAS, STEER, BRAKE, REVERSE) and `hud.lesson_coach` | `first10.gd` detects each action from the car and the drive controls and owns the hold, the step order and the exits. The HUD only draws the overlay, its done state and the swipe glyph, and passes taps on the real controls through. Words are in `tips.json` `lesson_*`. The first win, SKIP TOUR and tips off end the lesson in the same save. A race hides it and it returns afterwards (known gap, build 22). |
| `story_arc.gd` | Distinguishes earned completion from clearance and resolves the earliest uncleared chapter. |
| `story_quests.gd` | Owns invitation policy, first-clear admission, skip eligibility, replay identity and successor handoffs. |
| `activities.gd`, `offer_slot.gd` | Admit automatic callers and competing activities. Kebabulo first. Bartek requires chapter 1 clearance. Automatic 112 also requires 600 foreground seconds. |
| `tajny_klient.gd` | Owns opening gameplay, advance consumption, checkpoints, earned settlement and replay cleanup. |
| `phone.gd`, `phone_rules.gd`, `phone_hub.gd` | Render the first STORY ticket and dispatch its action, followed by the current side job, chosen destination and optional work. The first free takeoff can offer one optional Old Town pin. |
| `jobs.gd` | Owns guided order arrival, payment and receipt lifetime. The end of the job closes the receipt on button press, timeout or drive-off. |
| `messages.gd` | Owns reading admission, phase cleanup and automatic broadcast quiet. |
| `hints.gd` and the HUD | Choose eligible teaching cues and record actual display. Route, distance, heat and cancellation remain usable while a caption holds the explanatory line. |
| `wallet.gd` | Serializes career facts and commits payments, progress and migrations. |
| `main.gd` | Wires the owners and routes driver inputs through the flight rule. Landing remains available. |

One reading slot covers onboarding at rest and in motion. Safety can interrupt a decision. The current decision has priority over a driving cue, followed by the objective or reaction, optional teaching and flavour. The delivery phase withdraws pickup directions before Jobs publishes the destination. A decision temporarily hides persistent objectives and eligible discoveries. An activity withdraws its own objective when the leg changes. Automatic track captions and host speech stay quiet for the first 20 playable seconds across launches and throughout the guided lesson and receipt. Time on the controls card is excluded from the radio and Dispatch clocks, and time parked after gaining control counts. The existing longer host hold still applies. Music, cinematic narration and deliberate station changes continue to use their own paths.

First10 supplies independent phone and flight eligibility. HUD, input, hints and activity starts consume those facts. QuestBook supplies the shared STORY row. Jobs owns the automatic kiosk pickup and authored left-turn delivery. Janusz remains optional.

## Flow

The states above as one picture. Every arrow is an owner's decision (`first10.gd`, `story_quests.gd`, `activity.gd`, `story_arc.gd`); a guard in the last table protects it.

```mermaid
flowchart TD
    A[New career: controls shown] -->|GO| B[Drive, pick up, deliver]
    A -->|SKIP TOUR| P
    B -->|paid or abandoned| P[Phone opens, flight still locked]
    P --> K{Kebabulo: 10 eligible seconds}
    K -->|rings| R[Ring and offer]
    K -->|calls manually from STORY| R
    R -->|accept| C[Chapter run, checkpoint saved]
    R -->|decline, expire, interrupt| S[One silent SMS in STORY, manual callback]
    S --> R
    C -->|win| D[Chapter cleared, result card]
    C -->|leave| RES[RESUME in STORY]
    RES --> C
    C -->|failed or stalled| F{Skip offered after 3 tries or a stall}
    F -->|retry| C
    F -->|confirm skip, no credit| D
    D -->|chapter 1| H[HELI and LISTA open]
    D -->|DALEJ| N[Next friend starts]
    D -->|PÓŹNIEJ or JUST DRIVE| S2[Successor SMS, one initial call allowed]
    H --> N
    N --> R
    S2 --> R
    D -->|from QUESTS| RP[Replay, no new credit]
```

## Keeping this document true

- A pull request that changes a state, an owner, a saved key or an ordering rule in the tables or the diagram edits this file in the same change. The reviewer checks the diff against the code, not against memory.
- A new guard goes into the last table with its check name; a removed or renamed check is removed here too. `check_first10`, `check_story_arc`, `check_story_quests` and `check_tajny` are the guards that fail first when this document and the code drift apart.
- The daily review reads this file when a merged change touches `first10.gd`, `story_quests.gd`, `story_arc.gd`, `tajny_klient.gd` or the phone's STORY row, and logs a finding if the file was not updated.
- When the order of chapters, the opening rules or the skip rule change, the PR also updates `docs/design/story-structure.md` and says so in its change note.

## Persistence

The lesson end is `intro.lesson_done`. It counts as career progress.

The opening contract lives in `intro.opening_rules`. The lesson result is `intro.first_win`, with `1` for paid and `2` for skipped. Migration resolves ambiguous historical result markers using payment facts, preserves chapter credit and records `intro.legacy_flight` for earned flight. First payout and its pending invitation share a transaction, as do chapter settlement and its payment.

Wallet keeps exposed chapters in `intro.qinvite_<id>`, attempts in `intro.qtried_<id>` and the once-only Old Town suggestion in `intro.heli_old_town_seen`. The remaining eligible delay travels with normal saves under `keep.tajny_win_call` and `keep.qowed_time`. Inherited refusals, unfinished run marks and saved PÓŹNIEJ states migrate to manual access. A legacy `keep.tajny_invitation` can supply an original miss timestamp. `keep.story_miss` carries the chapter ID and wall time for the live badge. It expires after five minutes and is cleared by callback, start or inbox eviction. The SMS keeps its own lifetime as part of the current chapter. `keep.opening_foreground_s` caps at 600 and falls back to zero for malformed values. It seeds radio grace and rescue admission after restart and is written with normal saves and background flushes. HUD widgets and caption timers are session-local.

Wallet v4 persists chapter skips in `intro.qskip_<id>` and keeps attempt eligibility, consumed advances and replay identity. Historical job counts supply completion credit during migration only.

## Regression guards

| Invariant | Check |
| --- | --- |
| New production careers owe chapter one before payment, including after resetting with a retained DEV setting | `check_first10`, `check_story_arc`, `check_tajny` |
| The controls lesson runs four steps in order, holds 1.2 s after each success, advances on an outside tap and never hides on a timer. It ends with the first win, a skip or tips off | `check_first10`, `check_hud`, `check_ui_kit`, `check_save` |
| Phone opens on lesson exit or payment. Flight opens on chapter 1 clearance or preserved historical entitlement | `check_first10`, `check_save`, `check_heli_switch` |
| Older careers retain chapter credit, earned flight and unfinished lessons where applicable | `check_save` |
| Kebabulo has priority when automatic callers compete. Bartek and Dispatch wait for their milestones. Voluntary work uses the manual gate | `check_activity`, `check_ev_tow`, `check_rescue_play` |
| The first payout and refusals keep Kebabulo next. A stale Bartek tap cannot start the tow | `check_story_quests`, `check_phone_hub` |
| A long receipt holds the initial invitation. A manual return resumes an unfinished checkpoint. Restart preserves manual access and genuine miss expiry. Invalid or incomplete legacy invitation records fall back to ordinary timing | `check_tajny` |
| Unseen calls retain their delay. Skips survive reload, replay preserves the successor and first-time awards remain unique | `check_story_quests`, `check_save`, `check_stats` |
| The destination caption survives pickup. The first result announces the phone unlock and releases reading attention once | `check_job_play` |
| Decisions pause discovery captions. Safety can interrupt, stale phases clear, and host and track quiet survive a quick restart | `check_messages`, `check_first10` |

## Opening and story rules

**Adopt F’s retained spawn, Astra’s seven-chapter order, the later call-plus-SMS proposal and F’s 15 Dec skip/replay requirement.** The architecture document becomes the normative contract. The other documents describe content, implementation or historical diagnosis.

1. **Opening.** GO or SKIP TOUR. Keep `First10.START`, heading 339.8°, kiosk approximately 35 m ahead and ticketless slow pickup. Left at the crossing, no reversal. Świętokrzyska 30 is a candidate pending lane validation. Target payment in 50–75 seconds. One receipt with actual credit and PHONE UNLOCKED.
2. **Access.** Payment, explicit lesson skip or abandonment opens PHONE. Unpaid exits grant nothing. Chapter 1 remains due. HELI and LISTA open on chapter 1 clearance, including an eligible confirmed chapter skip. Landing always works.
3. **Order.** Kebabulo → Bartek → Kuba → Aga → Mati → Darek → Szymek. Chapters 1–7 have fixed first-clear order. Optional jobs, exploration and hidden stories remain independent. Calls, QUESTS, map, walk-ups, greetings, PLAY and handoffs share eligibility.
4. **Invitations.** Kebabulo owns the first automatic invitation after ten eligible seconds, including eligible parked time. Retain his 20-second ring. A visible successor handoff consumes that friend’s invitation. Without a handoff, allow one call after six eligible seconds. Release an undeliverable successor’s priority after 300 free seconds into manual access.
5. **Deferral.** Decline, unanswered ring, answered-offer expiry, PÓŹNIEJ, JUST DRIVE or interruption after presentation leaves one silent SMS. No rerings or refusal-triggered Janusz. Only genuine missed rings contribute to the existing five-entry, 300-wall-second inbox. SMS survives badge expiry.
6. **Admission.** Automatic calls wait for ground, free play, a free offer slot and readable attention. No clocks catching up from pause, flight, chase, competing activity or background. Story priority precedes friend, rescue, request and rival. Manual rescue follows chapter 1 clearance and ordinary gates. Automatic 112 additionally requires 600 accumulated foreground seconds.
7. **Phone and navigation.** STORY first, active commitment and cancellation second, voluntary destination next, optional work below. CALL opens the offer directly. ACCEPT commits. DALEJ starts directly after validation. Only successful affirmative story starts change authored time. Chapter 1 retains current time. Story boat time is 06:30, ordinary opening 07:00. One current gold star and one active navigation arrow.
8. **Attention.** Safety → decision/receipt → necessary driving cue → objective/reaction → optional teaching → flavour. Apply while moving and stopped. Remove obsolete phase messages. Keep distance, heat and cancellation accessible. Suppress automatic host speech and track captions for the first 20 playable seconds across launches and through the lesson and receipt. Preserve the longer 30 driven-second host hold. Music, pre-control narration and deliberate station changes remain available.
9. **Collection.** LISTA holds experiences separately from seven earned friend inscriptions. First uncommitted flight offers Starówka z góry once. Retire cassette acquisition and guidance together while preserving historical rewards.
