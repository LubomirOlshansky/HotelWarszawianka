# The first ten minutes

The opening teaches driving through an optional short delivery. Payment or lesson exit opens the phone. The seven main chapters advance in fixed order by earned finish or confirmed chapter skip. Chapter 1 clearance opens flight and LISTA. Career facts and the running activity determine the opening state.

## States and restart

| State | Entry and next action | Restart |
| --- | --- | --- |
| Controls | A new career owes chapter one. Choose GO or SKIP TOUR. Phone and flight are locked. | Show the controls again. |
| Driving, pickup, unpaid delivery | Follow the current guided objective. Skip or abandon to open the phone. | Restart the unpaid lesson at its approach. |
| First receipt | Credit the delivery once and open the phone. Read or dismiss the receipt. | Preserve the wallet credit and pending invitation. |
| Skipped or receipt closed | Call Kebabulo manually or wait for his invitation. Flight is locked. | Preserve phone access and the pending call. |
| Unseen invitation | Wait for eligible presentation or call manually. | Restore remaining eligible delay. |
| Presented ring, offer or handoff | Accept or defer. | Recover an interrupted presentation as manual SMS. |
| Genuine missed ring | Persistent STORY SMS and one live missed badge. | Restore original wall-time expiry. |
| Declined, expired or postponed | Manual STORY callback. No automatic retry. | Restore deferred state. |
| Accepted or checkpoint saved | Resume the objective. Advance pays once. | Restore checkpoint before guide spawn. |
| Failed or stalled | Retry, resume or confirm an eligible chapter skip. | Restore failure count and eligibility. |
| Chapter cleared | Resolve the next uncleared friend. Chapter 1 opens HELI and LISTA. | Preserve clearance and invitation state. |
| Replay | Temporarily run a cleared chapter. | Preserve career progression and earned rewards. |

An automatic story call waits for a free offer slot, ground play and readable attention. The receipt-close event starts Kebabulo’s ten eligible seconds. A skip starts them directly. A successor without a shown handoff can get one call after six eligible seconds. Its priority expires after 300 eligible seconds. The current chapter stays first in the phone, including during another job or with a selected destination.

## Owners and ordering

| Owner | Decision |
| --- | --- |
| `first10.gd` | Establishes the opening obligation before any first payment. Owns lesson phases and derives phone and flight eligibility from Wallet and StoryArc. |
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

One reading slot covers onboarding at rest and in motion. Safety can interrupt a decision. The current decision has priority over a driving cue, followed by the objective or reaction, optional teaching and flavour. The delivery phase withdraws pickup directions before Jobs publishes the destination. A decision takes discoveries off screen. They can return after dismissal if their original deadline still allows it. Automatic track captions and host speech stay quiet for the first 20 playable seconds across launches, including after a quick skip, and throughout the guided lesson and receipt. The existing longer host hold still applies. Music, cinematic narration and deliberate station changes continue to use their own paths.

First10 supplies independent phone and flight eligibility. HUD, input, hints and activity starts consume those facts. QuestBook supplies the shared STORY row. Jobs owns the automatic kiosk pickup and authored left-turn delivery. Janusz remains optional.

## Persistence

The opening contract lives in `intro.opening_rules`. The lesson result is `intro.first_win`, with `1` for paid and `2` for skipped. Migration resolves ambiguous historical result markers using payment facts, preserves chapter credit and records `intro.legacy_flight` for earned flight. First payout and its pending invitation share a transaction, as do chapter settlement and its payment.

Wallet persists chapter skips, attempt eligibility, consumed advances, replay identity and the current invitation’s chapter, exposure, outcome, remaining eligible delay and genuine-miss timestamp. The opening foreground counter caps at 600 seconds and seeds broadcast quiet on reload. Visible presentation timers remain session-local. Historical completion inference runs during compatible migration only.

## Regression guards

| Invariant | Check |
| --- | --- |
| New production careers owe chapter one before payment, including after resetting with a retained DEV setting | `check_first10`, `check_story_arc`, `check_tajny` |
| Phone opens on lesson exit or payment. Flight opens on chapter 1 clearance or preserved historical entitlement | `check_first10`, `check_save`, `check_heli_switch` |
| Older careers retain chapter credit, earned flight and unfinished lessons where applicable | `check_save` |
| Kebabulo has priority when automatic callers compete. Bartek and Dispatch wait for their milestones. Voluntary work uses the manual gate | `check_activity`, `check_ev_tow`, `check_rescue_play` |
| The first payout and refusals keep Kebabulo next. A stale Bartek tap cannot start the tow | `check_story_quests`, `check_phone_hub` |
| Unseen calls retain their delay. Presented calls recover as SMS. Skips survive reload, replay preserves successor and first-time awards remain unique | `check_tajny`, `check_story_quests`, `check_save`, `check_stats` |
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
