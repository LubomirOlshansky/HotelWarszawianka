# First-minutes package plan (Astra 6.3, 15 Dec 2026)

Sorted F feedback, target flow and PR order behind docs/architecture/first-ten-minutes.md.

# A. Plain answers for F

Bartek can ring first when the game mistakes the paid tutorial for completed chapter one, although we still need to confirm why that happened on your phone.  
The automatic kebab pickup is intentional in #1617, and Kemal’s minigame belongs to a separate story mission.  
The current delivery address really does send you right and then back around.  
The phone currently prioritizes an existing destination, so tapping the kebab row can simply close the phone and reveal the same route.  
Keep the existing spawn and automatic nearby pickup. Deliver left at the crossing. Target 50–75 seconds to first payment. Reserve Kemal’s full interaction for Tajny klient. Payment or lesson exit opens PHONE. Chapter 1 clearance opens HELI and LISTA.

## Critical sorting of F’s requests

Historical baseline — superseded by the 15 December clearance and invitation contract.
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

Keep the existing spawn and automatic nearby pickup. Deliver left at the crossing. Target 50–75 seconds to first payment. Reserve Kemal’s full interaction for Tajny klient. Payment or lesson exit opens PHONE. Chapter 1 clearance opens HELI and LISTA.

The December 13 sample recorded 22 stand introductions, 12 orders and nine paid first wins. Seven first wins were skipped. The mixed-build figures are directional. They support improving the journey to the first payment before adding more activities.

### The route decision

I independently reconstructed the following routes from `game/map/centrum.json` using the directed graph, lane offsets and road distances.

| Route | Approx. road distance | Decision |
|---|---:|---|
| Current stand → Marszałkowska 136 | 326 m | Reject. Right, then U-turn. |
| Current stand → Świętokrzyska 30 | 450 m | Reject as a one-line fix. Left connection exists, but approach edge 4965 has `T,T,R` markings. |
| Current start → actual Kemal | 2,321 m | Reject for a quick first win. |
| Actual Kemal → Biedronix | 308 m | Rejected. Requires changing the retained spawn. |

Validate a customer on the existing kiosk’s left exit. Świętokrzyska 30 is the current candidate. Resolve edge 4965 lane permissions, markings and guidance before enabling the turn instruction.

### Target experience

Times start at control handover. These are pacing targets, never mandatory waits.

| Minute | What the player experiences |
|---|---|
| 0–1 | Controls, GO or SKIP TOUR, brief drive, automatic kiosk pickup and left turn at the crossing. |
| 1–2 | One receipt and PHONE unlock. Kebabulo may ring ten eligible seconds after dismissal. |
| 2–3 | Accept, receive the one-time advance and drive to Kemal for the first full order. |
| 3–4 | Full dish, sauce and customer choices. Leave with the warm kebab. |
| 4–5 | Drive to the Palm, with the existing story decision and only the relevant driving instruction. |
| 5–6 | Tasting and the race invitation. |
| 6–7 | Race back to Kemal. Losing still allows story completion. |
| 7–8 | Window payoff, chapter settlement, HELI unlock. One clear next-story action for Bartek. |
| 8–9 | Choose TESŁO, a voluntary rescue or free flight. Teach only the current flight action. |
| 9–10 | Continue the chosen activity. No additional compulsory tutorial or checklist interruption. |

A slower player stays in their current state. Minute seven never unlocks HELI by itself.

Keep the existing spawn and automatic nearby pickup. Deliver left at the crossing. Target 50–75 seconds to first payment. Reserve Kemal’s full interaction for Tajny klient. Payment or lesson exit opens PHONE. Chapter 1 clearance opens HELI and LISTA.

### Phone and restart state table

| State | Build 21 today | Target phone and next action | Target after restart |
|---|---|---|---|
| Fresh, controls | Hidden on normal opening | Hidden. HELI grey. | Controls again. |
| Driving, pickup, unpaid delivery | Hidden | Hidden. One guided objective. | Restart unpaid lesson without paying. |
| SKIP TOUR or abandoned lesson | Usually hidden until success | Phone opens immediately. **Kebabulo · Call**. HELI locked. | Same access and pending invitation. |
| First receipt | Both unlock | Phone only. Receipt owns attention. | Paid once, no replay, Kebabulo pending. |
| After receipt | Pin may win | **Story 1/7 · Kebabulo · Call now**. Optional work below. | Same, one pending call. |
| Incoming call | Ring then offer | Answer or defer. | Recover exposed invitations through SMS. |
| Missed ring | Temporary inbox | Persistent STORY SMS and one live badge. | Preserve original badge expiry. |
| Refused, expired or postponed | Earlier plans scheduled retries | Persistent manual callback. No Janusz trigger. | Restore deferral. |
| Kebabulo accepted | Busy hides recommendation | STORY shows the current objective and route action. | Resume the saved checkpoint and keep the original advance. |
| Side job or reservation | Busy or pickup row | STORY first with blocking reason. Active controls immediately below. | Restore supported runs and valid pins. |
| Explicit destination | Pin replaces story | Story remains first. Separate **Your route · Show** opens the selected map sheet. | Restore only valid keepable pins. |
| Chapter one cleared | HELI already available | HELI and LISTA open. **Story 2/7 · Bartek**. Optional rescue below. | Restore clearance, flight and any unseen successor invitation. |
| Historical career | Legacy completion rules | Preserve established progression and earned access through migration. | No forced tutorial or repeated reward. |

### Calls and presentation

- **Bartek.** Chapter 1 clearance makes Bartek current. An unseen successor can ring after six eligible seconds.
- **Janusz.** Independent optional challenge. Only explicit acceptance changes navigation or starts a race.
- **Dispatch 112.** Automatic rescue requires chapter 1 clearance and 600 accumulated foreground seconds. Voluntary rescue uses its ordinary gates.
- **Radio.** Keep music and the cinematic opening. Protect at least 20 seconds after control handover, including stationary learning and lesson skip. Retain the longer existing host quiet while driving and the guided hold through the receipt. Discard stale automatic broadcasts.
- **Night ticket.** Dark readable surfaces, ink titles and money, one solid gold action, 18 pt driving instructions, 14 pt reading floor, 44 pt hit minimum. Ticket rail and clipped corner only for mission, offer, call and reward surfaces. Navigation keeps amber. Map coaching attaches to #1615 tabs and disappears behind sheets.

# C. Build order

Use the consolidated PR sequence in `main-questline-structure.md` and its skip/replay additions. Retain shared ownership boundaries, #1620 and #1615 dependencies, AS01–09 coordination and PT-88 integration. The historical 12.25-day estimate is superseded.

# D. Left for Claude

Only actual device testing can establish the following.

1. Whether F’s early Bartek call came from the legacy opening. Compare clean installation and New Game with retained settings. Check existing `opening`, `first_win`, `tk_call`, chapter and offer events.
2. Verify the retained approach, automatic kiosk pickup, left-turn lane, customer stop and recovery after an overshoot.
3. Whether the intermittent arrow failure occurs after a missed turn, a changed destination, a viaduct or flight.
4. Whether the reward feels immediate and the next action is obvious without explanation.
5. Whether controls, call tickets and hints survive notch, thumb occlusion, large text, Polish and English, Classic and Point controls.
6. Whether backgrounding during payment, ringing, refusal and chapter settlement restores exactly the intended state.

Run renderer shots and any necessary city bake outside this sandbox.

**Verification limitation.** The checkout was reviewed at `80b6ed0626c6`. GitHub API and read-only fetch attempts were network-blocked, and escalation requests failed. Neither PR head was available locally. I reviewed the supplied #1620 mock-ups, real-screen fixture and Autopilot rows, plus #1615’s hub plan and the repository UI kit. Exact integration with both unmerged diffs remains unverified. No files changed, Git writes, Godot runs or renderer steps.

# E. Open questions with safe defaults

| Decision | Recommended default |
|---|---|
| Spawn and order | Existing spawn, automatic kiosk, left turn. Kemal in chapter 1 only. |
| Lesson exit | Opens PHONE without payment or chapter clearance. |
| Chapter eligibility | Fixed first-clear order, explicit replay and eligible chapter skip. |
| When can rescue ring? | After chapter 1 clearance and ten accumulated foreground minutes, subject to ordinary pacing. |
| What proves improvement? | Among the next 28 fresh players reaching control, target 14 guided payouts by 90 seconds and eight deliberate second activities within ten minutes. These are targets, not forecasts. |

# F. Repository contract

`docs/architecture/first-ten-minutes.md` owns opening eligibility, presentation, invitation and restart rules. `docs/design/main-questline-structure.md` owns chapter clearance, skip, replay and reward semantics. Use their regression matrices directly.

Historical baseline — superseded by the 15 December clearance and invitation contract.

Draft decision below.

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
Flight-dependent work and helicopter access require chapter 1 clearance on new careers. An earned finish or confirmed chapter skip supplies clearance. Only an earned finish grants chapter rewards.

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
