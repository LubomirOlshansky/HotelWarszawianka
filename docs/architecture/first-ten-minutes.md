# The first ten minutes

The opening teaches driving, pays for a short delivery, introduces Kebabulo and earns flight. A player can skip the delivery, decline work or take a voluntary ground job. The opening is derived from saved facts and the running activity. [System owners](systems.md) and [extension points](extending.md) describe the rest of the game.

## States and restart

| State | Entry and next action | Restart |
| --- | --- | --- |
| Controls | A new career owes chapter one. Choose GO or SKIP TOUR. Phone and flight are locked. | Show the controls again. |
| Driving, pickup, unpaid delivery | Follow the current guided objective. Skip or abandon to open the phone. | Restart the unpaid lesson at its approach. |
| First receipt | Credit the delivery once and open the phone. Read or dismiss the receipt. | Preserve the wallet credit and pending invitation. |
| Skipped or receipt closed | Call Kebabulo manually or wait for his invitation. Flight is locked. | Preserve phone access and the pending call. |
| Ring or answered offer | Answer and choose whether to accept. STORY keeps the invitation after it has been shown. | Restore the invitation as a manual callback in STORY. |
| Missed ring | Show one silent SMS in STORY and one live missed-call badge. | Recover the original five-minute expiry. The SMS stays. |
| Decline, expired offer or interrupted ring | Show the same SMS without a missed-call badge. The player can call back and accept at any time the start is available. | Keep the chapter available manually. |
| DALEJ or PÓŹNIEJ | A shown result introduces its successor. DALEJ starts it and PÓŹNIEJ or JUST DRIVE leaves its SMS. | Preserve the successor and manual access. An unseen successor may still receive one initial call. |
| Chapter accepted or checkpoint saved | Follow the chapter objective. The advance pays once. Leaving the chapter keeps a manual RESUME action in STORY. | Resume the checkpoint before considering any guide spawn. |
| Chapter settled | Open flight and recommend the next unfinished chapter. | Restore the settlement, flight and any valid next-chapter call debt. |
| Historical career | Preserve established story completion and earned flight. | Keep the migrated facts on subsequent loads. |

An automatic story call waits for a free offer slot, ground play and readable attention. The receipt-close event starts Kebabulo’s ten eligible seconds. A skip starts them directly. A successor without a shown handoff can get one call after six eligible seconds. Its priority expires after 300 eligible seconds. The current chapter stays first in the phone, including during another job or with a selected destination.

## Owners and ordering

| Owner | Decision |
| --- | --- |
| `first10.gd` | Establishes the opening obligation before any first payment. Owns lesson phases and derives phone and flight eligibility from Wallet and StoryArc. |
| `story_arc.gd` | Resolves completion, stable chapter IDs and bilingual hooks. An ordinary payment cannot settle chapter one on an opening career. |
| `story_quests.gd` | Owns successor priority, manual callbacks, the current chapter and its start restriction. An empty offer releases priority. The chapter clock changes on acceptance. |
| `activities.gd`, `offer_slot.gd` | Own admission and order for timed calls, owed-story calls and automatic roadside offers. Kebabulo gets the first automatic invitation. Bartek requires a settled opening, and automatic Dispatch 112 additionally requires 600 foreground seconds. Voluntary rescue can start after settlement through its ordinary gates. |
| `tajny_klient.gd` | Owns Kebabulo’s initial invitation, advance, checkpoints and settlement. |
| `phone.gd`, `phone_rules.gd`, `phone_hub.gd` | Render the first STORY ticket and dispatch its action, followed by the current side job, chosen destination and optional work. The first free takeoff can offer one optional Old Town pin. |
| `jobs.gd` | Owns guided order arrival, payment and receipt lifetime. The end of the job closes the receipt on button press, timeout or drive-off. |
| `messages.gd` | Owns reading admission, phase cleanup and automatic broadcast quiet. |
| `hints.gd` and the HUD | Choose eligible teaching cues and record actual display. Route, distance, heat and cancellation remain usable while a caption holds the explanatory line. |
| `wallet.gd` | Serializes career facts and commits payments, progress and migrations. |
| `main.gd` | Wires the owners and routes driver inputs through the flight rule. Landing remains available. |

One reading slot covers onboarding at rest and in motion. Safety can interrupt a decision. The current decision has priority over a driving cue, followed by the objective or reaction, optional teaching and flavour. The delivery phase withdraws pickup directions before Jobs publishes the destination. A decision temporarily hides persistent objectives and eligible discoveries. An activity withdraws its own objective when the leg changes. Automatic track captions and host speech stay quiet for the first 20 playable seconds across launches and throughout the guided lesson and receipt. Time on the controls card is excluded from the radio and Dispatch clocks, and time parked after gaining control counts. The existing longer host hold still applies. Music, cinematic narration and deliberate station changes continue to use their own paths.

The shared HUD flag currently follows phone eligibility. The gameplay flight gate controls takeoff, flight-dependent starts and coaching. Separate HELI styling and lock copy belong to the HUD package. The phone keeps the active chapter objective on the STORY ticket and retains the chosen destination. Janusz remains available through his own offer path.

## Persistence

Save version 3 records the opening contract in `intro.opening_rules` and encodes `intro.first_win` as `1` for paid or `2` for skipped. Migration resolves ambiguous old result markers from available payment facts. A historical refusal before any payment counts as a skip for phone access. Migration freezes historical chapter credit and records `intro.legacy_flight` for earned flight on unfinished historical openings. The existing chapter checkpoint and settlement fields remain authoritative. First payout and its pending invitation share a transaction, as do the chapter settlement and chapter payment.

Wallet keeps exposed chapters in `intro.qinvite_<id>`, attempts in `intro.qtried_<id>` and the once-only Old Town suggestion in `intro.heli_old_town_seen`. The remaining eligible delay travels with normal saves under `keep.tajny_win_call` and `keep.qowed_time`. Inherited refusals, unfinished run marks and saved PÓŹNIEJ states migrate to manual access. A legacy `keep.tajny_invitation` can supply an original miss timestamp. `keep.story_miss` carries the chapter ID and wall time for the live badge. It expires after five minutes and is cleared by callback, start or inbox eviction. The SMS keeps its own lifetime as part of the current chapter. `keep.opening_foreground_s` caps at 600 and falls back to zero for malformed values. It seeds radio grace and rescue admission after restart and is written with normal saves and background flushes. HUD widgets and caption timers are session-local.

## Regression guards

| Invariant | Check |
| --- | --- |
| New production careers owe chapter one before payment, including after resetting with a retained DEV setting | `check_first10`, `check_story_arc`, `check_tajny` |
| Phone unlocks on skip or payout. Flight waits through refusals and checkpoints, then opens on settlement | `check_first10`, `check_save` |
| Older careers retain chapter credit, earned flight and unfinished lessons where applicable | `check_save` |
| Kebabulo has priority when automatic callers compete. Bartek and Dispatch wait for their milestones. Voluntary work uses the manual gate | `check_activity`, `check_ev_tow`, `check_rescue_play` |
| The first payout and refusals keep Kebabulo next. A stale Bartek tap cannot start the tow | `check_story_quests`, `check_phone_hub` |
| A long receipt holds the initial invitation. A manual return resumes an unfinished checkpoint. Restart preserves manual access and genuine miss expiry. Invalid or incomplete legacy invitation records fall back to ordinary timing | `check_tajny` |
| The destination caption survives pickup. The first result announces the phone unlock and releases reading attention once | `check_job_play` |
| Decisions pause discovery captions. Safety can interrupt, stale phases clear, and host and track quiet survive a quick restart | `check_messages`, `check_first10` |
