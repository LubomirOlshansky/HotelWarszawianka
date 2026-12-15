# The first ten minutes

The opening teaches driving, pays for a short delivery, introduces Kebabulo and earns flight. A player can skip the delivery, decline work or take a voluntary ground job. The opening is derived from saved facts and the running activity. [System owners](systems.md) and [extension points](extending.md) describe the rest of the game.

## States and restart

| State | Entry and next action | Restart |
| --- | --- | --- |
| Controls | A new career owes chapter one. Choose GO or SKIP TOUR. Phone and flight are locked. | Show the controls again. |
| Driving, pickup, unpaid delivery | Follow the current guided objective. Skip or abandon to open the phone. | Restart the unpaid lesson at its approach. |
| First receipt | Credit the delivery once and open the phone. Read or dismiss the receipt. | Preserve the wallet credit and pending invitation. |
| Skipped or receipt closed | Call Kebabulo manually or wait for his invitation. Flight is locked. | Preserve phone access and the pending call. |
| Ring or answered offer | Answer, accept, decline or let it expire. | Present the unresolved invitation again. |
| Missed ring | Call back from the inbox. One retry after 60 eligible driving seconds. | Recover the original inbox expiry and remaining retry time. |
| Expired offer | Call manually. Apply any remaining retry entitlement. | No missed badge. Preserve whether the retry was spent. |
| First explicit refusal | Kebabulo remains callable. Retry after 180 eligible driving seconds. | Preserve the refusal and remaining retry time. |
| Second explicit refusal | Call Kebabulo manually. Automatic invitations stop. | Preserve the recommendation and refusal count. An unresolved manual invitation can still be presented again. |
| Chapter accepted or checkpoint saved | Follow the chapter objective. The advance pays once. A missed call after quitting can return to the checkpoint. | Resume the checkpoint before considering any guide spawn. |
| Chapter settled | Open flight and recommend the next unfinished chapter. | Restore the settlement, flight and any valid next-chapter call debt. |
| Historical career | Preserve established story completion and earned flight. | Keep the migrated facts on subsequent loads. |

A voluntary activity, accepted reservation or selected destination can hold a call while it owns play. An automatic call waits for the offer slot and readable attention. The receipt-close event starts Kebabulo’s ten free seconds. A skip starts them directly.

## Owners and ordering

| Owner | Decision |
| --- | --- |
| `first10.gd` | Establishes the opening obligation before any first payment. Owns lesson phases and derives phone and flight eligibility from Wallet and StoryArc. |
| `story_arc.gd` | Resolves completion and the canonical next chapter. An ordinary payment cannot settle chapter one on an opening career. |
| `story_quests.gd` | Owns the shared next-chapter recommendation and the owed-story call. Refusals leave the chapter and recommendation in place. |
| `activities.gd`, `offer_slot.gd` | Own admission and order for timed calls, owed-story calls and automatic roadside offers. Kebabulo gets the first automatic invitation. Bartek requires a settled opening, and automatic Dispatch 112 additionally requires 600 foreground seconds. Voluntary rescue can start after settlement through its ordinary gates. |
| `tajny_klient.gd` | Owns Kebabulo’s invite, rerings, refusal count, expiry timestamp, advance, checkpoints and settlement. Displacement leaves the refusal count alone. |
| `jobs.gd` | Owns guided order arrival, payment and receipt lifetime. The end of the job closes the receipt on button press, timeout or drive-off. |
| `messages.gd` | Owns reading admission, phase cleanup and automatic broadcast quiet. |
| `hints.gd` and the HUD | Choose eligible teaching cues and record actual display. Route, distance, heat and cancellation remain usable while a caption holds the explanatory line. |
| `wallet.gd` | Serializes career facts and commits payments, progress and migrations. |
| `main.gd` | Wires the owners and routes driver inputs through the flight rule. Landing remains available. |

One reading slot covers onboarding at rest and in motion. Safety can interrupt a decision. The current decision has priority over a driving cue, followed by the objective or reaction, optional teaching and flavour. The delivery phase withdraws pickup directions before Jobs publishes the destination. A decision temporarily hides persistent objectives and eligible discoveries. An activity withdraws its own objective when the leg changes. Automatic track captions and host speech stay quiet for the first 20 playable seconds across launches and throughout the guided lesson and receipt. Time on the controls card is excluded from the radio and Dispatch clocks, and time parked after gaining control counts. The existing longer host hold still applies. Music, cinematic narration and deliberate station changes continue to use their own paths.

The shared HUD flag currently follows phone eligibility. The gameplay flight gate controls takeoff, flight-dependent starts and coaching. Separate HELI styling and lock copy belong to the HUD package. The phone and map package owns the ordering and display of the active objective, story recommendation, selected destination and optional work. The delivery and invitation packages own the revised approach, express counter interaction and optional nonblocking Janusz challenge.

## Persistence

Save version 3 records the opening contract in `intro.opening_rules` and encodes `intro.first_win` as `1` for paid or `2` for skipped. Migration resolves ambiguous old result markers from available payment facts. A historical refusal before any payment counts as a skip for phone access. Migration freezes historical chapter credit and records `intro.legacy_flight` for earned flight on unfinished historical openings. The existing chapter checkpoint and settlement fields remain authoritative. First payout and its pending invitation share a transaction, as do the chapter settlement and chapter payment.

`keep.tajny_invitation` carries unresolved presentation, remaining eligible driving time, consumed entitlement and the original wall-time miss timestamp. Loading restores the remaining life of a missed call. Invalid or incomplete invitation records fall back to normal timing. `keep.opening_foreground_s` caps at 600, falls back to zero for malformed values, seeds the radio grace period on restart and is written with normal saves, including a background flush. HUD widgets and caption timers are session-local.

## Regression guards

| Invariant | Check |
| --- | --- |
| New production careers owe chapter one before payment, including after resetting with a retained DEV setting | `check_first10`, `check_story_arc`, `check_tajny` |
| Phone unlocks on skip or payout. Flight waits through refusals and checkpoints, then opens on settlement | `check_first10`, `check_save` |
| Older careers retain chapter credit, earned flight and unfinished lessons where applicable | `check_save` |
| Kebabulo has priority when automatic callers compete. Bartek and Dispatch wait for their milestones. Voluntary work uses the manual gate | `check_activity`, `check_ev_tow`, `check_rescue_play` |
| The first payout and refusals keep Kebabulo next. A stale Bartek tap cannot start the tow | `check_story_quests`, `check_phone_hub` |
| A long receipt holds the initial invitation. A restart restores unresolved manual calls, real inbox expiry and retry entitlement. Invalid invitation records fall back to ordinary timing | `check_tajny` |
| The destination caption survives pickup. The first result announces the phone unlock and releases reading attention once | `check_job_play` |
| Decisions pause discovery captions. Safety can interrupt, stale phases clear, and host and track quiet survive a quick restart | `check_messages`, `check_first10` |
