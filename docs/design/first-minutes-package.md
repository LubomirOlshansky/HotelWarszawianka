# First-minutes package plan (Astra 6.3, 15 Dec 2026)

Sorted F feedback, target flow and PR order behind docs/architecture/first-ten-minutes.md.

# A. Plain answers for F

Bartek can ring first when the game mistakes the paid tutorial for completed chapter one, although we still need to confirm why that happened on your phone.  
The automatic kebab pickup is intentional in #1617, and Kemal’s minigame belongs to a separate story mission.  
The current delivery address really does send you right and then back around.  
The phone currently prioritizes an existing destination, so tapping the kebab row can simply close the phone and reveal the same route.  
I would make the first delivery a short job at Kemal’s, followed by Kebabulo, with the helicopter unlocking only when his chapter finishes.  
The phone would keep its badge, put the main story first and offer other work underneath.

## Critical sorting of F’s requests

Severity represents the impact on the proposed build 21 experience. Design disagreements are identified separately from confirmed implementation defects.

| ID | Severity | File:line | Trigger / critical verdict | Fix |
|---|---|---|---|---|
| 1a | S2 | `story_arc.gd:86–95`, `story_quests.gd:417–453` | **REAL PROBLEM.** An unmarked opening can advance to Bartek on the first ordinary payment. Conditional reproduction, not confirmed on F’s device. | Protect opening progression at career creation and dispatch. |
| 1b | S2 | `first10.gd:1530–1539`, `main.gd:3211` | **REAL PROBLEM.** First success currently unlocks HELI by design. This conflicts with F’s latest direction. | Separate phone and flight eligibility. |
| 2a | S2 | `jobs.gd:1422–1424,1474–1480`, `tajny_klient.gd:822–843` | **REAL PROBLEM.** The guided order deliberately bypasses Kemal. The resulting opening barely introduces the game’s personality. | Give the opening one short Kemal interaction. |
| 2b | S2 | `jobs.gd:87–89,2171–2183` | **REAL PROBLEM.** The selected door requires a right turn and reversal. | Author and test a short leftward delivery route. |
| 3 | S2 | `first10.gd:831–833,1234–1256`, `target_route.gd:234–252,487–519` | **ALREADY PART OF A BIGGER PLAN.** Navigation rethink. Stale tutorial targets and mismatched activity routes are credible mechanisms. | Fix target ownership and route identity. |
| 4a | S2 | `messages.gd:596–649`, `jobs.gd:1789–1819` | **ALREADY PART OF A BIGGER PLAN.** HUD messages and onboarding. Independent surfaces still compete while stopped. | One readable instruction or decision at a time. |
| 4b | S3 | `hud.gd:2204–2241,5234–5241`, `full_map.gd:392–399` | **ALREADY PART OF A BIGGER PLAN.** Night ticket and map hub. | Finish migration on the shared v3 interfaces. |
| 5 | S2 | `jobs.gd:1758–1819`, `first_steps.gd:24` | **ALREADY PART OF A BIGGER PLAN.** Engagement and first-money plans. The reward exists, but reaching and recognizing it takes too long. | Shorten the playable loop and emphasize the actual credit. |
| 6a | S2 | `first10.gd:1358–1380,1738–1758` | **REAL PROBLEM.** Declining one invitation produces another blocking decision. | Optional Janusz challenge, no modal or forced route. |
| 6b | S3 | `first10.gd:1662–1671`, `main.gd:2940–2942` | **REAL PROBLEM.** Collecting a tape is a weak flight lesson. It belongs to the legacy guide. | Teach flight through useful work. Keep tapes collectible. |
| 6c | S4 | `rides.gd:637–649`, `missions.gd:304–321` | **NOT WORTH DOING.** Creating airborne ŁUBER for build 21 duplicates playable helicopter work. | Reuse rescue and TESŁO. |
| 7 | S3 | `messages.gd:135,282–283,607–614`, `main.gd:4264–4286` | **ALREADY PART OF A BIGGER PLAN.** Host suppression already exists for 30 driven seconds. Track captions and greeting audio have separate paths. | Unify automatic broadcast admission. |
| 8 | S2 | `pacing.json:40–42`, `missions.gd:384–398,537–557` | **REAL PROBLEM.** Dispatch becomes due after 60 eligible seconds and can introduce unfamiliar work too early. | Suppress unsolicited rescue during onboarding. |
| 9a | S3 | `offer_slot.gd:49–73`, `phone.gd:49–52` | **ALREADY PART OF A BIGGER PLAN.** The inbox badge communicates something useful. | Keep it accurate across restart and expiry. |
| 9b | S2 | `phone.gd:58–81,335–364`, `phone_rules.gd:96–123` | **REAL PROBLEM.** Pins displace story guidance and their action can appear inert. | Separate the story recommendation from the tracked route. |
| 9c | S3 | `story_quests.gd:770–776`, `check_phone_hub.gd:518` | **REAL PROBLEM.** After two refusals the game deliberately promotes Bartek. | Remove that exception. Keep manual Kebabulo access. |
| 9d | S4 | `phone_rules.gd:79–94` | **NOT WORTH DOING.** Banning voluntary ŁUBER until chapter completion would undermine free exploration. | Demote side work and suppress unsolicited offers. |

No supported S1. Script references are relative to `game/scripts/`, checks to `game/tools/`.

# B. One opening for build 21

**Keep the quick win before the story. Give that win a memorable interaction. Make Kebabulo the first automatic invitation and HELI the reward for finishing his chapter.**

The December 13 sample recorded 22 stand introductions, 12 orders and nine paid first wins. Seven first wins were skipped. The mixed-build figures are directional. They support improving the journey to the first payment before adding more activities.

### The route decision

I independently reconstructed the following routes from `game/map/centrum.json` using the directed graph, lane offsets and road distances.

| Route | Approx. road distance | Decision |
|---|---:|---|
| Current stand → Marszałkowska 136 | 326 m | Reject. Right, then U-turn. |
| Current stand → Świętokrzyska 30 | 450 m | Reject as a one-line fix. Left connection exists, but approach edge 4965 has `T,T,R` markings. |
| Current start → actual Kemal | 2,321 m | Reject for a quick first win. |
| Actual Kemal → Biedronix on Aleja Jana Pawła II | 308 m | **Preferred candidate.** Leftward movement through Rondo Czterdziestolatka, no reversal. |

The proposed delivery uses edges `107 → 2745 → 2085 → 1771 → 1750 → 3724 → 1751`. The destination is the existing shop POI `w288935501`. Its net roundabout bend is approximately −113°. It needs a real delivery ring and driving verification.

**This requires revisiting F’s December 14 decision to keep the Marszałkowska spawn.** I recommend moving the final car position to the approach just west of Kemal, retaining the Palace flyover and adjusting its landing. Keep the Marszałkowska kiosk as ordinary work.

The alternative of silently renaming the existing kiosk Kemal would leave his actual shop, queue, window and story in another part of Warsaw.

### Target experience

Times start at control handover. These are pacing targets, never mandatory waits.

| Minute | What the player experiences |
|---|---|
| 0–1 | One controls card. GO or SKIP TOUR. Stationary help after three seconds. Approach Kemal, slow down, perform one sauce pour, deliver to a nearby customer. |
| 1–2 | Immediate wallet feedback and one receipt. Phone unlocks. Kebabulo rings approximately ten free seconds after dismissal. |
| 2–3 | Accept his offer, receive the existing 50 zł advance once, return to Kemal for the full story order. |
| 3–4 | Full dish, sauce and customer choices. Leave with the warm kebab. |
| 4–5 | Drive to the Palm, with the existing story decision and only the relevant driving instruction. |
| 5–6 | Tasting and the race invitation. |
| 6–7 | Race back to Kemal. Losing still allows story completion. |
| 7–8 | Window payoff, chapter settlement, HELI unlock. One clear next-story action for Bartek. |
| 8–9 | Choose TESŁO, a voluntary rescue or free flight. Teach only the current flight action. |
| 9–10 | Continue the chosen activity. No additional compulsory tutorial or checklist interruption. |

A slower player stays in their current state. Minute seven never unlocks HELI by itself.

**Kemal twice is a deliberate compromise.** The opening job uses a prepaid express version of `kebab_stand.gd`, with the dish already selected, one pour and no wallet deduction. Chapter one retains the complete minigame, identity choice and grading. The second visit needs a returning-courier greeting.

Target the first payment within **50–75 seconds**, with immediate feedback on the pour and collection. Preserve the fare, tip, existing First Step bonus and cold-order payout.

### Phone and restart state table

| State | Build 21 today | Target phone and next action | Target after restart |
|---|---|---|---|
| Fresh, controls | Hidden on normal opening | Hidden. HELI grey. | Controls again. |
| Driving, pickup, unpaid delivery | Hidden | Hidden. One guided objective. | Restart unpaid lesson without paying. |
| SKIP TOUR or abandoned lesson | Usually hidden until success | Phone opens immediately. **Kebabulo · Call**. HELI locked. | Same access and pending invitation. |
| First receipt | Both unlock | Phone only. Receipt owns attention. | Paid once, no replay, Kebabulo pending. |
| After receipt | Pin may win | **Story 1/7 · Kebabulo · Call now**. Optional work below. | Same, one pending call. |
| Incoming call | Ring then offer | Answer / Not now. No parallel phone action. | Restore an unresolved invitation safely, without recording a refusal. |
| Missed ring | Inbox and retry are session-sensitive | Badge **1**, Kebabulo · Call back. One retry after 60 eligible driving seconds. | Restore remaining inbox life and retry entitlement. |
| Answered offer expires | Retry | Call manually. No missed badge or Janusz. | Preserve retry entitlement. |
| First explicit refusal | Janusz modal follows | Kebabulo · Call. Optional Janusz after 25 s. Retry after 180 driven seconds. | Preserve refusal and unspent retry. |
| Second refusal | May recommend TESŁO | Kebabulo · Call. No more automatic Kebabulo calls. | Same. |
| Kebabulo accepted | Busy hides recommendation | **Now · current objective**, with Show on map. No competing starts. | Resume saved chapter checkpoint. No repeated advance. |
| Side job active or food reserved | Busy or pickup row | Current commitment and cancellation first. Story remains visible with a reason it must wait. | Restore supported runs and permanent pins. Session-only food holds expire. |
| Explicit destination | Pin replaces story | Story remains first. Separate **Your route · Show** opens the selected map sheet. | Restore only valid keepable pins. |
| Chapter one settled | HELI already available | HELI unlocks. **Story 2/7 · Bartek · Play**. Optional rescue below. | Restore completion, flight access and valid next-chapter debt. |
| Historical career | Legacy completion rules | Preserve established progression and earned access through migration. | No forced tutorial or repeated reward. |

### Calls and presentation

- **Bartek.** The ordinary EV timer is 300–480 seconds. The next-chapter scheduler can dispatch after six free seconds. An absent `tajny_owed` explains an early chapter-two call through the legacy completion rule. Investigate the persisted DEV opening switch first. The default enabled opening correctly writes the marker.
- **Janusz.** Reuse `rivals.gd:1943–1993` challenge behavior. A compact invitation appears once, driving continues, ignoring it clears it quietly. Only explicit acceptance starts navigation or a race.
- **Dispatch 112.** No unsolicited rescue during the first ten minutes or before chapter one settles. After the unlock, a player can request rescue immediately. Later incoming calls use a right-side ticket with dispatcher icon, pickup, vehicle, destination and time. Answer opens the ordinary TAKE / NOT NOW offer. Start the rescue clock on acceptance.
- **Radio.** Keep music and the cinematic opening. Protect at least 20 seconds after control handover, including stationary learning and skip. Retain the longer existing host quiet while driving and the guided hold through the receipt. Discard stale automatic broadcasts.
- **Night ticket.** Dark readable surfaces, ink titles and money, one solid gold action, 18 pt driving instructions, 14 pt reading floor, 44 pt hit minimum. Ticket rail and clipped corner only for mission, offer, call and reward surfaces. Navigation keeps amber. Map coaching attaches to #1615 tabs and disappears behind sheets.

# C. PR-sized build order for Sol

Estimates include focused regression checks. Filenames omit `.gd` where clear.

| PR | Owner and scope | Main files | Extend checks | `hud.gd` | Days |
|---|---|---|---|---|---:|
| 1 | Progression owner. Fresh-career facts, distinct unlock rules, legacy migration | `first10`, `story_arc`, `wallet`, `tajny_klient`, `main` | `check_first10`, `check_story_arc`, `check_save` | No | 1 |
| 2 | Activity director. Enforce call sequence, remove refusal promotion, restore missed retries | `activities`, `story_quests`, `tajny_klient`, `ev_tow`, `missions`, `pacing.json` | `check_activity`, `check_tajny`, `check_story_quests`, `check_ev_tow`, `check_rescue_play` | No | 1.5 |
| 3 | Opening and roads. Kemal approach, flyover landing, authored left route | `first10`, `jobs`, `camera_shots`, `main`, delivery data | `check_opening`, `check_delivery`, `check_road_arrow` | No | 1.5 |
| 4 | Delivery owner. Express stand mode, handover, reward and interruption recovery | `jobs`, `kebab_stand`, `kebab_stand_ui`, `dialogue.json` | `check_kebab_stand`, `check_job_play`, `check_first10` | No | 1.5 |
| 5 | Message director. Exclusive reading, phase cleanup, quiet and receipt-close event | `messages`, `first10`, `hints`, `jobs`, `dialogue`, `main` | `check_messages`, `check_hints`, `check_radio`, `check_tajny` | No | 1.25 |
| 6 | HUD owner. Split phone/HELI controls, receipt, cues, hints and unlock copy | `hud`, `ui_kit`, `first10`, `jobs`, `tips.json` | `check_hud`, `check_heli_switch`, `check_call_cards`, `check_ui_kit.py` | **Yes** | 1.25 |
| 7 | Phone and hub owner. Story first, active objective, meaningful route action, optional apps | `phone`, `phone_rules`, `phone_hub`, `quest_book`, `full_map`, `quests_screen`, `main` | `check_phone_hub`, `check_quest_book`, `check_map_track`, `check_hud` | No | 1.25 |
| 8 | Invitation owner. Nonblocking Janusz and useful rescue introduction | `first10`, `rivals`, `missions`, `hud`, `dialogue.json` | `check_rivals`, `check_rescue_play`, `check_call_cards` | **Yes** | 1 |
| 9 | Navigation owner. Route generation, departure, level-aware snapping and stale targets | `target_route`, `route_line`, `hud`, `main`, `rides` | `check_target_route`, `check_road_arrow`, `check_ride_play`, `check_hud` | **Yes** | 1.25 |
| 10 | Integration owner. State-table regression, architecture record, engagement validation | `check_first10`, `fakes`, `check_stats`, architecture docs | `check_save`, `check_stats`, `check_decisions.py`, architecture guard | No | 0.75 |
| | **Total** | | | | **12.25** |

**Landing order:** 1 → 2, then 3 → 4. Develop 5 alongside the route work. Land 6–9 sequentially on #1620, with 7 also requiring #1615. Finish with 10. Coordinate shared `main.gd` and `jobs.gd` edits with the active fix branches.

AS01–09 remain with `wt-first10`. Consume their fixes in integration tests. Reconcile PT-88 work before changing distance presentation.

If the package must be divided, prioritize progression, call order, phone access and exclusive instructions. Keep the Kemal route and express interaction together. A half-migrated opening would create another inconsistent state.

# D. Left for Claude

Only actual device testing can establish the following.

1. Whether F’s early Bartek call came from the legacy opening. Compare clean installation and New Game with retained settings. Check existing `opening`, `first_win`, `tk_call`, chapter and offer events.
2. Whether the Kemal approach, roundabout exit, customer stop and camera landing read naturally at driving speed.
3. Whether the intermittent arrow failure occurs after a missed turn, a changed destination, a viaduct or flight.
4. Whether the reward feels immediate and the next action is obvious without explanation.
5. Whether controls, call tickets and hints survive notch, thumb occlusion, large text, Polish and English, Classic and Point controls.
6. Whether backgrounding during payment, ringing, refusal and chapter settlement restores exactly the intended state.

Run renderer shots and any necessary city bake outside this sandbox.

**Verification limitation.** The checkout was reviewed at `80b6ed0626c6`. GitHub API and read-only fetch attempts were network-blocked, and escalation requests failed. Neither PR head was available locally. I reviewed the supplied #1620 mock-ups, real-screen fixture and Autopilot rows, plus #1615’s hub plan and the repository UI kit. Exact integration with both unmerged diffs remains unverified. No files changed, Git writes, Godot runs or renderer steps.

# E. Open questions with safe defaults

| Decision | Recommended default |
|---|---|
| Preserve the December 14 spawn or prioritize the actual Kemal? | Prioritize Kemal and relocate the final touchdown, subject to the opening-camera check. |
| Full minigame twice? | Express pour first, full story order later. |
| Does SKIP TOUR unlock the phone? | Yes. A player who skips needs a working recovery path. |
| Can players bypass Kebabulo through QUESTS? | Preserve voluntary accessible activities. Flight-dependent jobs explicitly wait for chapter one. |
| When can rescue ring? | After chapter settlement and ten accumulated foreground minutes, subject to ordinary pacing. |
| What proves improvement? | Among the next 28 fresh players reaching control, target 14 guided payouts by 90 seconds and eight deliberate second activities within ten minutes. These are targets, not forecasts. |

# F. Proposed repository document

**`docs/architecture/first-ten-minutes.md`**

---

# The first ten minutes

The opening teaches driving, delivers a first payment, introduces Kebabulo and earns flight. The player can decline work and find it again through the phone or QUESTS.

This contract applies to normal new careers. Explicit developer fixtures and historical saves have separate compatibility rules.

See [extending.md](extending.md), [systems.md](systems.md), ADR-0037 and the opening progression decision.

## States

The opening is derived from saved facts and the running activity. No second persistent state machine mirrors the activity kit.

| State | Enter | Leave |
|---|---|---|
| Controls | Fresh eligible career | GO or SKIP TOUR |
| Drive | GO | Driving threshold or early approach |
| Pickup | Kemal becomes available | Collect, abandon or explicitly skip |
| Counter | Enter the guided stand | Finish the express order or cancel |
| Deliver | Receive the order | Pay or abandon |
| Receipt | Successful payment | Acknowledge, timeout or drive away |
| Invitation pending | Paid or skipped opening | Kebabulo rings or the player starts him |
| Invitation | Ring or offer | Accept, refuse, miss, expire or withdraw |
| Chapter one | First acceptance or saved checkpoint | Settle or leave with a recoverable checkpoint |
| Open city | Chapter one settled | Ordinary activity and story rules |

A voluntary side activity temporarily owns play. It does not advance the opening chapter.

## Owners

| Decision | Single owner | Contract |
|---|---|---|
| Opening phases and eligibility | `first10.gd` | Provides opening facts, lesson availability, skip and completion. |
| Chapter completion and canonical next ID | `story_arc.gd` | Pure rules over Wallet facts and `story_arc.json`. |
| Next mission presentation | `story_quests.gd` | `next_guidance()` supplies the same recommendation to phone, map and receipts. Resolves starts and handoffs. |
| Call order and admission | `activities.gd` | Applies the opening restriction and existing `offer_slot.gd` priorities to all eligible sources. |
| Opening invitation and checkpoint | `tajny_klient.gd` | Owns invitation due time, retry entitlement, refusal count, stage, advance and settlement. |
| Delivery | `jobs.gd` | Owns the guided order, arrival, payment and receipt lifecycle. |
| Counter interaction | `kebab_stand.gd` | Owns dish, sauce, pour and payment rules. Express mode is prepaid. |
| Phone list | `phone_rules.gd` | Builds the pure home model. `phone.gd` gathers facts and revalidates actions. `phone_hub.gd` renders it. |
| Hint eligibility and completion | `hints.gd` | Owns contextual hint rules, dismissal, replay and learned actions. |
| Visible instruction and radio quiet | `messages.gd` | Owns attention, admission, interruption, expiration and broadcast suppression. |
| Destination | `activities.gd` | The active activity supplies its target. `map_track.gd` owns voluntary pins and food reservations. |
| Route and direction | `target_route.gd` | Uses the active marker generation and one displayed route for guidance. |
| Persistence | `wallet.gd` | Saves career facts and transactions. |
| Assembly | `main.gd` | Connects owners and supplies world facts. |

The HUD renders these decisions. It never establishes story completion, flight eligibility or call order.

## Progression

1. Mark chapter one owed before any normal new-career payment. A retained development preference must not silently select the old guide in production.
2. The phone opens after the guided result or explicit skip. HELI opens only when chapter one settles.
3. Use the same eligibility facts for HUD visibility, keyboard, controller, QUESTS, callers, hints and activity starts. Always retain the ability to land an airborne vehicle.
4. Finish the guided order through the existing Wallet transaction. Save the result and pending invitation alongside the payment.
5. The receipt owns presentation until it closes. Closing the receipt starts the ten-second invitation delay. Skip starts that delay directly.
6. Kebabulo has the first automatic invitation. An automatic caller cannot bypass the director through an owed chapter, a special world gate or a roadside offer.
7. Reject every Bartek invitation and flight-dependent start before chapter one settles, including manual requests. Two refusals do not complete a chapter.
8. At settlement, save completion and payment together. Release flight and let StoryQuests resolve the next unfinished chapter. Preserve ordinary later-chapter handoffs.

Historical careers retain earned access through an explicit migration. Keep `StoryArc.settle_old()` compatibility. Never use a new ordinary payment as proof of chapter completion.

## Invitations and recovery

Use `data/pacing.json` for offer timing and the existing message gates for attention. The opening invitation may bypass ordinary post-job quiet through its existing special rule. It still requires a free slot and readable moment.

| Outcome | Automatic behavior | Manual recovery |
|---|---|---|
| Accepted | Consume invitation and cancel superseded retries | Resume checkpoint |
| First explicit refusal | Retry after 180 eligible driving seconds. Janusz may challenge once after 25 seconds | Call Kebabulo |
| Second explicit refusal | Stop automatic opening calls | Call Kebabulo |
| Missed ring | One retry after 60 eligible driving seconds. Add inbox entry | Call back while live |
| Answered offer expired | Retry within remaining entitlement. No missed entry | Call Kebabulo |
| Displaced | Release the old presentation without spending a refusal | Re-evaluate eligibility |

Save pending and spent retry facts at transitions. Restore missed invitations with their original real-time expiry using the existing activity inbox restoration hook. Loading must never refresh the five-minute inbox lifetime.

The player may ignore Janusz without stopping, paying, changing route or accepting an activity. A failed placement creates no blocking fallback.

Automatic rescue calls require chapter one completion and at least 600 seconds of foreground play in the career. Store capped elapsed progress through existing Wallet save opportunities. Manual rescue is available once its vehicle and ordinary start rules permit it. The tape remains an optional collectible.

## Phone and map

The phone presents the running objective or reservation first when committed. Otherwise it presents the main story first. An explicit map destination has its own labelled action. Optional work and other live missed calls follow.

A story invitation has one visible action appropriate to its state. Call, call back, resume, play and show on map execute the displayed operation. A blocked action explains its restriction.

The badge counts live missed invitations. A missed main-story invitation is represented once in the list. Opening the phone does not accept a job, renew a reservation or fabricate a missed call.

`StoryQuests.next_guidance()` supplies the recommendation even when temporarily blocked. Call-only chapters need no invented coordinates. The map retains the selected route and uses one marker per activity owner.

## Presentation

One onboarding instruction or decision is readable at a time, including when stationary.

Priority is immediate safety, current decision, necessary driving cue, current objective or reaction, optional teaching, then flavour. Safety may interrupt. Obsolete instructions are withdrawn when their phase ends.

Route, metres, heat and cancellation remain usable. Their explanatory text participates in the reading rule. Confirm a hint only after it becomes visible. A covered map coach consumes no viewing time.

Automatic radio messages and host speech remain quiet for at least the first 20 playable seconds after control, and throughout the guided lesson and receipt. Preserve longer existing quiet rules. Music, cinematic narration before control and deliberate station changes are separate.

Use the shared Night ticket components and UI-kit typography. The map hub owns its safe-area layout and coach anchors. New dialogue belongs in the paired language data.

## Persistence and restart

Unpaid lessons restart at their authored approach. A saved chapter checkpoint takes precedence over lesson eligibility and forced spawn. A paid result never replays its reward. An unresolved invitation never becomes a refusal merely because the application closed.

Wallet currently serializes `intro` values as integers. Use the existing marker’s presence and validated payment facts, or explicitly migrate to stable integer outcome values. Do not depend on persisted `"paid"` and `"skipped"` strings.

Save the opening obligation, chapter checkpoint, refusal count, retry entitlement and settlement through their existing owners. Do not persist HUD widgets, timers for visible captions or a duplicate phone model.

## Invariants and regression checks

| Invariant | Guard |
|---|---|
| Every fresh production career owes chapter one before payment | `check_story_arc`, `check_tajny`, `check_save` |
| One order, one charge, one payout, one pending invitation | `check_job_play`, `check_kebab_stand`, `check_first10` |
| First delivery has a permitted leftward manoeuvre and no reversal | `check_delivery`, `check_road_arrow` |
| Kebabulo wins simultaneous automatic offers | `check_activity`, `check_story_quests`, `check_ev_tow`, `check_rescue_play` |
| Flight stays locked through payment, skip, refusal and advance | `check_heli_switch`, `check_tajny`, `check_hints` |
| Phone and map agree on the chapter and every action has an effect | `check_phone_hub`, `check_quest_book`, `check_map_track` |
| One instruction at rest and moving, no invisible hint consumption | `check_messages`, `check_hints`, `check_hud` |
| Broadcast quiet survives skip, pause and slow control learning | `check_radio`, `check_messages` |
| Old route generations cannot guide a new objective | `check_target_route`, `check_ride_play` |
| Restart preserves invitations, checkpoints and settlement | `check_save`, `check_first10`, `check_tajny` |

Extend `check_first10` with a table-driven walk through fresh, skipped, paid, missed, expired, refused twice, accepted, checkpoint and settled careers. At every durable transition, serialize and reload into a new fixture, then compare eligibility, chapter, phone action, badge, reward and pending invitation.

Include simultaneous due callers, a long-open receipt, 600 seconds without accepting, a manually selected objective and a stale phone tap. Exercise the real director with fake activities where production headless flags disable automatic callers.

A new caller or presentation must pass this matrix before joining the opening.

---

## ADR recommendation

**Yes.** This changes the cross-system unlock contract in ADR-0027. ADR-0037 remains in force. Reserve the next available number, currently **0040**, and update the decision index and ADR-0027 status in the implementing PR.

Draft `docs/architecture/decisions/0040-opening-progression.md` below. Replace the PR placeholder with the actual number when opened.

```markdown
# ADR-0040: Opening progression owns phone and flight access across activities

- Status: proposed (lands with #NNNN)
- Date: 2026-12-15
- PRs: #NNNN
- Area: gameplay
- Owner: game/scripts/first10.gd, story_arc.gd and activities.gd
- Guards: check_first10, check_story_arc, check_story_quests, check_activity, check_heli_switch, check_phone_hub, check_save

## Context

Build 21 exposed conflicting assumptions about the first payment,
the first story chapter, helicopter access and telephone invitations.
One HUD flag controlled two capabilities. A missing opening obligation
could also let a payment satisfy the historical completion rule.

## Decision

Replace ADR-0027.

First10 derives opening eligibility from Wallet and StoryArc facts.
The phone becomes available after the opening result or explicit skip.
Flight-dependent work and helicopter access require settled chapter one
on new careers.

Activities enforces invitation order through the existing offer slot.
Kebabulo owns the first automatic invitation. StoryQuests provides the
shared next-chapter recommendation. Messages owns visible attention
and automatic broadcast quiet.

Screen visibility never authorizes an activity. Every start path reads
the same eligibility facts.

The state and regression contract lives in
docs/architecture/first-ten-minutes.md.

## Consequences

Phone and helicopter controls require independent presentation state.
Existing callers and manual entry points must adopt the same rules.
Historical saves retain earned access through tested compatibility.
The opening state matrix becomes part of gameplay regression coverage.

## Revisit when

Fresh-player data shows that withholding flight harms engagement,
or a new opening changes the first story chapter or payment sequence.

## History

- 2026-12-15: proposed following F's build 21 opening playtest.
```

Update the existing `systems.md` rows for First10, Tajny, StoryArc, Activities, Messages and Phone. Add a short cross-reference in `extending.md` under incoming calls, offers, hints and phone actions.

**Architecture decision for Sol:** retain the current activity kit, message director, Wallet and story resolver. The package needs consistent ownership and enforceable transitions. A new global onboarding director would add another place for these systems to disagree.