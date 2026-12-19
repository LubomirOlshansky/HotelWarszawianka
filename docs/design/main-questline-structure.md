# Main questline structure (Astra 6.3 plan, 15 Dec 2026)

Source of the chain, timings and phone rules. The enforced rules live in docs/architecture/first-ten-minutes.md.

Historical baseline — superseded by the 15 December clearance and invitation contract.
| ID | Severity | File:line | Trigger | Fix |
|---|---|---|---|---|
| Q01 | S2 | `first10.gd:1530–39`, `main.gd:3211`, `hud.gd:5571–79` | First successful job enables HELI before Kebabulo finishes. | Separate phone access from flight entitlement. Unlock HELI at Tajny stage 3. |
| Q02 | S2 | `story_quests.gd:770–76` | After two refusals and a paid job, guidance promotes Bartek while the canonical next chapter remains Kebabulo. | Keep Kebabulo pinned until completion. End automatic reminders. |
| Q03 | S2 | `phone.gd:58–81`, `phone_rules.gd:93–119` | A chosen pin takes precedence over story. Busy play removes the story suggestion. | Give the main quest its own permanent first row. |
| Q04 | S2 | `story_quests.gd:642–68,672–708`, `chair_race.gd:560–70` | Direct PLAY and in-person starts allow later chapters first, consistent with today's free-order design. | Apply one beta eligibility rule to every entry point. |
| Q05 | S2 | `jobs.gd:2171–84`, `lane_graph.gd:712–20` | The introductory picker prefers Marszałkowska. The proposed left turn from edge 4965 has through/through/right lane codes. | Author the left-turn delivery and reconcile lane permissions, markings and navigation. |
| Q06 | S2 | `rides.gd:816–36,910–12`, `tools/bake_osm.py:1643–71` | Ordinary ŁUBER filters out Praga-tagged addresses. Of 1,026 doors inside the Praga district, 286 carry the Powiśle tag. | Separate river-bank classification from district identity. Admit reachable Praga rides. |
| Q07 | S3 | `story_quests.gd:778–85`, `main_line.gd:103–10` | Early chapter previews can have no physical destination, leaving a text-only recommendation. | Supply validated meeting locations and distinguish callback from navigation. |
| Q08 | S2 | `sol-partial-2026-12-15.patch:263,477–87,512–18` | The supplied onboarding patch requires a paid job, retains early flight and promotes Bartek after refusal. A skipped lesson can leave the directory unavailable. | Replace those conditions before integration. |

Script paths are relative to `game/scripts`. Severities reflect impact on the proposed beta.

# Recommendation — one story, an open Warsaw

Ship seven chapters in fixed first-clear order. An earned silver or gold finish and an eligible confirmed skip both release the next chapter. Keep Warsaw open for voluntary work and exploration. Every cleared chapter is available for explicit replay.

The existing content supports approximately **41–65 minutes of main play, with a planning midpoint of 53 minutes**. There is enough material for the hour-long ambition. The priority is connecting it and getting people through it.

## 1. The chain and its duration

| # | Chapter · friend | Est. min | Measured content and proposed handoff |
|---|---|---:|---|
| 0 | First win · delivery | 1–2 | Keep spawn and the stand ~35 m ahead. Drive to the crossing, turn left, deliver. Receipt opens phone and Kebabulo's invitation. |
| 1 | 12:00 · Tajny klient · Kebabulo | 7–11 | Full Kemal order, Palm, tasting, choice and race. Clearance opens HELI, LISTA and Bartek. Earned settlement grants the sticker, inscription and chapter rewards. |
| 2 | 14:00 · Stanęło TESŁO · Bartek | 3–5 | ~1.23 km approach to MDM, ~1.76 km carrying the car, hook and release. The charger is beside DESKA. Bartek introduces Kuba. |
| 3 | 16:00 · Padel na Desce · Kuba | 3–5 | Court ~431 m away. Warm-up ≤25 s, roughly 8–19 points at ~10 s each. Kuba challenges you to try Aga's competition. |
| 4 | 18:00 · Wyścig krzeseł · Aga | 8–12 | ~6 km road approach, Spire lobby, three ~139 m laps, 120 s race limit. After work, Mati knows where to go. |
| 5 | 22:00 · Smoła · Mati | 5–8 | Sampled journeys ~3.4–5.1 km, meeting and three bouncer questions. Getting inside completes the chapter. The next bass comes from engines. |
| 6 | 23:30 · Nocny spot · Darek | 8–12 | Plac Defilad, two meets, raids, stadium route and 402 m drag. Darek introduces the dawn race. |
| 7 | 06:30 · Wiślana Szprotka · Szymek | 6–10 | ~4.3–5.3 km approach, ~3.15 km river course, 30 ordinary rings plus bonuses and finish. Seven friends trigger the dedication and +150 respect once. |
| | **Critical path including first win** | **41–65** | No optional jobs, grinding, lengthy diversions or retries required. |
| Side | Bitok po 200 · Staś, hookah | 5–8 | Hidden night quest, 17:00–02:00. Browary–Senatorek return ~3.3 km, mixing, balcony conversation. Keep optional. |

The repository now has **seven** chapters in `data/story_arc.json`. Astra's v3 five-chapter outline and the six-chapter analytics describe earlier builds. Retain their useful principles, including silver finishes, friend inscriptions and a single shared list.

### How I estimated it

I used the baked directed road graph, mission destinations, dialogue and minigame rules. Estimates include getting from the preceding chapter to the next, ordinary reading and interaction. Assumed effective driving speed 10–16 m/s, flight 20–32 m/s, faster racing. Road distances approximate accessible approach points.

- `check_tajny.gd:63–85` and `dialogue.json` give about 357 Polish or 444 English words on the ordinary successful path. Some reading overlaps driving. The 180 s warmth window covers only part of the mission.
- `ev_tow.gd:63–120` includes the 150 s bonus, `padel_sim.gd:50–79,338` supplies match structure, and `chair_race.json` supplies the course.
- `rave.gd:1063–80,1246–76`, `street_meet.gd:151–199,2789–2835` and the boat course supply the remaining interactions. The meet alone includes 9 s conversation, 4.5 s pin and 8 s searchlight beats.
- The 12 December onboarding data reports first win at 67 s, median Tajny activity 278 s, meet 273 s and boat 155 s. Samples were small and included different outcomes and builds. Nobody had completed the recorded campaign.

**The hour remains an estimate.** The approach to Aga is the largest obvious pacing risk. Offer the distance before commitment and measure it before adding more content.

## 2. Opening, refusal and uninterrupted freedom

### Keep the spawn

Keep `First10.START` and heading 339.8°. Use the existing nearby kiosk. Save Kemal's full ordering interaction for chapter 1.

Today's picker produces approximately 326 m to Marszałkowska 136 in my static reconstruction, involving a reversal. A candidate for F's route is **Świętokrzyska 30, approximately 450 m**, via the left exit at the crossing.

The graph contains the connection `4965 → 2884`, but the incoming lane codes are `T,T,R`. Do not ship an arrow promising that turn until the road owner verifies the permitted movement and what the player actually sees. Choose a closer suitable address on the same left-hand exit if necessary.

### If Kebabulo is ignored

After receipt dismissal or lesson exit, allow one Kebabulo call after ten eligible seconds. A missed, declined, interrupted or expired invitation leaves a persistent silent SMS in ★ HISTORIA. CALL opens the offer directly. Only a genuine missed ring carries a temporary badge. No automatic retries or refusal-triggered Janusz. Chapter 1 clearance opens HELI and LISTA. Preserve existing earned flight.

### If the player takes the helicopter

On the first uncommitted takeoff, offer one dismissible chip:

> Starówka na wynos? Leć nad Rynek Starego Miasta. · **POKAŻ**

Accepting sets an optional aerial destination. Ignoring it leaves the helicopter completely free. No compulsory tour, redirect, ring or recurring prompt. When Bartek's mission is available, his permanent story row remains visible. Respect the existing airborne start restriction until his activity supports starting in flight.

Use the already modelled Old Town as the helicopter introduction and the first new experience.

## 3. Phone, map and HUD

| Surface | Proposed behavior |
|---|---|
| Phone home | **First row always ★ HISTORIA**, chapter, friend, current objective, action and progress. While busy, show the blocking reason and retain the active job controls immediately below. |
| Below story | Active commitment, voluntary destination and optional work. Garage, map and other apps remain accessible. |
| Story detail | Seven ordered friends. Expand the current chapter. Show earned medals, skipped chapters with REPLAY, and locked chapters with prerequisites. |
| Full map | One gold star for the current chapter at its actual start or active destination. Optional stories use `!`, jobs retain their icons. A callback-only stage can show a meeting preview without pretending a route has started. |
| Driving HUD | Compact gold objective with one verb, distance and existing navigation arrow. During a chosen side job, its active target owns navigation. Keep the main story identifiable without a second competing arrow. |
| Completion | Earned finish or confirmed skip releases one successor. DALEJ starts directly. PÓŹNIEJ leaves the successor SMS. Replay produces no handoff. |

### Skip and replay design

#### Progression contract

Each chapter has three durable outcomes.

| Outcome | Saved fact | Advances order | Earned finish |
|---|---|---|---|
| Unresolved | Neither mark | No | No |
| Skipped | `intro.qskip_<id> = 1` | Yes | No |
| Finished | Existing completion fact | Yes | Yes |

Keep `StoryArc.is_done()` and `done_count()` for earned completion. Add `is_skipped()`, `is_cleared()` and `cleared_count()`. `next_id()` returns the earliest uncleared chapter. A real finish replaces the skipped state. Existing gold remains gold.

Use clearance for eligibility, guidance, flight, LISTA access, invitation suppression and opening release. Use earned completion for medals, inscriptions, friend appearances, completion rewards and the dedication.

**Never implement SKIP by calling ordinary `finish("done")`, setting Tajny stage 3 or synthesizing a payment.**

#### When to offer

Proposed beta tuning, adjustable in pacing data by F.

| Mission type | Eligible after | Counted failure |
|---|---|---|
| Race, including Szprotka and chairs | 3 failures or 180 s stuck | Elimination, invalid run or unfinished timeout |
| Minigame, ordering, club | 2 failures or 180 s stuck | Rejected entry or unsuccessful required interaction |
| Story delivery or tow | 2 failures or 240 s stuck | Failed mandatory delivery, drop or mission timeout |
| Chase or escape | 2 failures or 180 s stuck | Failed required escape or forced mission reset |

- Count once per unsuccessful attempt within the current chapter. Count Szprotka’s third missed ring as **one** elimination. AGAIN begins another attempt.
- Valid silver advances immediately, including a completed losing match or race. A valid drag loss remains eligible for its existing settlement. No skip offer over a banked result.
- Stuck time measures controllable foreground play since meaningful mission progress. Reset on checkpoint, required interaction, lap or objective advancement. Suspend during pause, background, unrelated pursuits and noninteractive sequences. A mission-owned chase counts.
- Preserve eligibility through retry, cancellation and reload. A voluntary quit, refusal or interrupted call alone contributes no failure.
- For build 21 testers, expose **STORY → Having trouble? → Skip chapter** after two rejected starts caused by an unavailable mission objective, or through an explicit tester override. This covers failures before the gameplay clock can begin.
- Show the offer once at a safe result or pause point. Retain it on STORY afterwards. Never interrupt steering or replace a live decision.
- SKIP TOUR remains immediately available outside the seven chapters. Allow eligible skips of both Tajny and the finale. No currency, respect requirement or campaign-wide skip quota.

#### Ticket copy

Use existing Night ticket components, one gold primary action, 14 pt minimum reading text and 44 pt minimum targets. Display one language.

| Surface | PL | EN |
|---|---|---|
| Failure title | Jeszcze jedna próba? | One more try? |
| Body | Możesz pominąć ten rozdział i wrócić do niego później. | You can skip this chapter and come back later. |
| Primary | SPRÓBUJ PONOWNIE | RETRY |
| Secondary | POMIŃ | SKIP |
| Confirmation | Pominąć rozdział? Bez nagrody i respektu. Zagrasz ponownie w telefonie. | Skip chapter? No reward or respect. Replay it from your phone. |
| Confirm / cancel | POMIŃ ROZDZIAŁ / WRÓĆ | SKIP CHAPTER / BACK |
| Chapter 1 extra line | Odblokujesz HELI i LISTĘ. | HELI and THE LIST will unlock. |
| Skipped row | POMINIĘTO · ZAGRAJ PONOWNIE | SKIPPED · REPLAY |
| Final skipped | Koniec historii · Ukończono %d/7 | Story ended · Finished %d/7 |
| Return action | WRÓĆ DO HISTORII | BACK TO STORY |

Keep the existing quit action available. Confirmation requires an explicit selection, with BACK as the safe default. Timeout never confirms.

#### Settlement, rewards and next friend

`StoryQuests.skip_current(id, attempt)` revalidates the current chapter, eligibility, attempt and presentation ownership. The activity owner safely ends the run, removes its checkpoint, restores vehicles and world state, and releases its own targets and cards.

Within one Wallet settlement, record skip, clear matching run and invitation debt, preserve unrelated pins and compute the successor. Commit before presenting success. A failed write must leave a recoverable chapter.

- Skip grants **0 zł, 0 respect**, no job tick, medal, inscription, sticker, record, victory prize or completion achievement.
- Preserve money and intermediate rewards already legitimately banked. Do not refund purchases or pay the advance again. Retain a distinct durable Tajny advance-consumed fact when retiring its checkpoint.
- Chapter 1 skip opens HELI and the LISTA interface. Kebabulo’s inscription and Kemal’s sticker await a real finish.
- Present a neutral successor handoff using the actual next friend. Example **Następny kontakt · Bartek / Next contact · Bartek**, with DALEJ / PÓŹNIEJ. Avoid dialogue claiming a successful delivery, win or meeting.
- If no handoff was shown, use the ordinary single-call rule. LATER leaves the successor SMS. No automatic route or clock jump.
- Seven cleared chapters end the itinerary. Show **Ekipa w komplecie** and grant the existing +150 dedication once only after seven earned finishes.

#### Replay, restart and migration

**PHONE → ★ STORY → Chapters** lists all seven friends, their earned medal, skipped label or prerequisite. An optional collection shortcut opens this same list. REPLAY is available for cleared chapters whenever ordinary activity admission permits.

Replay owns gameplay and its navigation temporarily. Preserve canonical next ID, deferred SMS, invitation timing and unrelated destination. REPLAY starts explicitly, without a ring. No successor handoff or automatic recommendation reset on replay exit.

A skipped chapter’s first genuine finish earns its normal result and remaining first-time awards once. Subsequent replays retain existing repeatable activity payments and allow medal improvement. Never duplicate a one-time grant. Tajny requires a replay-specific run state separate from its durable career stage.

Persist per-chapter failure count, eligible flag and remaining stuck progress using existing Wallet facts. Save at transitions and normal background flushes. Restore supported checkpoints before spawning the guide. A restored replay keeps its replay identity. Where resume is unsupported, return to the replay row with prior credit intact.

Migrate missing skip facts as zero. Preserve established completion, gold, flight, valid out-of-order runs and existing payouts. Convert historical presented invitations and refusals to deferred SMS. Keep only genuinely unseen calls pending. Restrict `settle_old()` job inference to eligible historical saves. A modern skipped chapter must survive repeated loads without gaining completion.

#### Analytics

Extend `play_stats.gd`’s event allowlist and validators.

| Event | Record |
|---|---|
| `chapter_attempt_failed` | Chapter, phase, reason, attempt count, active seconds |
| `chapter_skip_offered` | Chapter, threshold reason, failures, stalled seconds |
| `chapter_skip_decision` | Retry, cancel, confirm or blocked, entry surface |
| `chapter_skipped` | Confirmed save, chapter, successor, clearance count |
| `chapter_start`, `chapter_done` | Replay mode, previously skipped, earned count, result |
| `handoff`, `offer_decision` | Origin finish/skip, shown, accepted, deferred, interrupted |

Emit confirmed progression once after successful persistence. Keep `run_bank` restricted to genuine results. Measure skip rate, recovery by retry, later earned finishes, time stuck and campaign reach separately from seven-finish completion.

### Edge cases

| Trigger | Required result |
|---|---|
| Skip → replay → win | One ordinary earned result. Remove skip, grant outstanding first-time rewards, preserve successor. |
| Win → replay → win | Existing repeatable payout only. No duplicate inscription, dedication or unlock. |
| Skip Tajny after receiving 50 zł | Preserve advance consumption. Open HELI/LISTA. No sticker or settlement money. |
| Skip Tajny before acceptance through tester override | No advance. A later accepted real run may receive it once. |
| Skip during a call or offer | Reject concurrent action. Finish or dismiss that decision first. Revalidate the chapter afterwards. |
| Two consecutive skips | Each chapter qualifies independently. Clear old invitation debt. Only the latest successor remains current. |
| Skip chapter 7 | End itinerary, show earned count and replay. No fabricated dawn dedication. |
| Replay last outstanding skipped chapter | Seven real finishes trigger dedication once at the next eligible moment. |
| Third boat miss → AGAIN repeatedly | Increment once per elimination. Offer at the third elimination even within one activity. |
| Valid result and SKIP race each other | Already banked result wins. Reject stale skip. |
| Quit during confirmation | No clearance. Restore prior eligibility and checkpoint. |
| Crash after committed skip, before handoff | Restore successor pending. Never resurrect skipped run or repay. |
| Replayed friend while another SMS is deferred | Preserve that SMS and badge expiry. No new handoff. |
| Story skip with side destination selected | Clear only mission-owned targets. Restore valid voluntary destination. |
| Legacy out-of-order completion | Retain earned credit. Return to earliest uncleared friend. |
| Failed save or repeated confirmation tap | No success presentation before persistence. One logical transition and no duplicate award. |

Keep coffee tour, cinema, Dekalog, secret rave and hidden hookah as optional lines. Deliveries, ŁUBER, rescues and trend jobs provide repeatable earnings. Rivals retain their own ending. No money, respect or collectible threshold blocks the story.

## 4. Does discovery actually send players somewhere new?

**Yes, as a preference. There is no guarantee of an unvisited destination.**

I traced the implementation corresponding to #1489, #1497, #1502 and #1504 in `docs/design/discover-jobs.md`, `jobs.gd:1297–1390` and `job_places.gd:26–46,252–264`.

| Current factor | Weight |
|---|---:|
| Route alongside modelled streets | 35% |
| Unvisited route cells, fading as good areas are explored | Up to 45% |
| Detail around destination | 10% |
| Undiscovered notebook place within 150 m | 10% |

The picker examines up to 80 shuffled candidates, scores up to 12 fitting doors and randomly selects among the best five. It can revisit a familiar door. The introductory delivery and słoiki use separate rules. Missing site data falls back to first fit. ŁUBER preview additionally requests a new destination area.

The 100 m visited grid covers the current expanded map, including NE and west. Driving and low flight contribute to seen cells. Built-street scoring uses loaded landmark information. **New areas are counted**, but availability still depends on stands, road connectivity, address tags and route bands.

PR5 remains useful. `jobs.gd:1184–1219` already prefers unexplored stands, then recorded challenges and familiar stands. It does not apply the full destination score. Complete that integration as an optional job recommendation underneath the main story.

### District inventory

Static recount from `game/map/centrum.json`, `districts.json`, `kebab_stands.json` and `zaglebie.gd`. Districts use the game's geographic polygon priority.

| District | Commerce | Food / kebab cuisine | Doors in play | Baked / configured pickups | Reachable delivery doors ≈ |
|---|---:|---:|---:|---:|---:|
| Praga | 317 | 179 / 12 | 894 | 11 / 1 | 310 |
| Stare Miasto | 54 | 47 / 1 | 211 | 1 / 1 | 53 |
| Muranów | 300 | 135 / 11 | 450 | 4 / 6 | 392 |
| Śródmieście | 520 | 286 / 17 | 357 | 12 / 14 | 335 |
| Trakt | 166 | 128 / 3 | 240 | 4 / 4 | 155 |
| Powiśle | 186 | 128 / 4 | 293 | 3 / 1 | 266 |
| Wola | 536 | 275 / 15 | 471 | 11 / 4 | 439 |
| Południe | 335 | 223 / 5 | 361 | 4 / 4 | 341 |
| Łazienki | 60 | 33 / 1 | 261 | 1 / 1 | 220 |
| **Total** | **2,474** | **1,434 / 69** | **3,538** | **51 / 36** | **2,511** |

Commerce includes shops, food, money, fuel and lockers. There are 3,774 baked address doors before the playable-edge exclusion. Configured pickups include authored openings and Zagłębie replacements after 23 closures. Three Trakt candidates failed my approximate ground-road snap, so actual placed counts require runtime checks.

Reach estimates count unique doors with a plausible direct road trip from at least one pickup using a 30 m snap and the ordinary 600–1,800 m band, up to 2,200 m across the river. They exclude the disconnected-road fallback and precede random scoring. These are supply estimates, not observed job frequencies.

Additional overlapping geographic samples:

| Expansion area | In-play doors | Baked / configured pickups | Reach ≈ |
|---|---:|---:|---:|
| NE, x ≥ 0 and z ≤ −1500 | 432 | 7 / 1 | 298 |
| Far west, x < −2300 | 472 | 6 / 1 | 438 |
| Far north, z < −2300 | 212 | 3 / 0 | 154 |

**Distribution is uneven.** West has substantial destination coverage despite sparse pickups. Praga and Old Town have much weaker coverage.

Old Town has 47 food businesses, one tagged kebab cuisine and one configured pickup near Jana Kilińskiego. It lost no stand to the closure list. The bake selects specific kebab businesses and applies spacing and road-access rules (`bake_osm.py:1673–1716`). Restaurants do not automatically become job stands. Senatorska falls in Śródmieście. The short-trip minimum further limits nearby customers.

**Recommendation:** retain quality weighting. Pilot one accessible Old Town perimeter pickup, reopen one suitable Praga/NE location and assess one northern or western candidate. Validate reachable trips before opening each. Keep vehicles off pedestrian-only interiors. Use the aerial experience to expose the beautiful centre immediately.

## 5. Replace kasety early with experiences

Astra v3 already contains the right foundation. `napkin.gd` and `napkin.json` implement 14 experiences, date recording, friend appearances, optional purchases, hours and +5 respect once.

Use **MOJA WARSZAWA → LISTA** as the collection screen. The phone's KOLEKCJA entry opens it directly.

- Headline shows collected experiences and the next accessible suggestion.
- Each row shows an action, location, hours, route button and earned date or friend remark.
- Start with existing Kawowy rave, Schodki o zachodzie, Karowa and other small moments. Kawowy rave already supports five locations, 08:00–15:00 and a three-second stop.
- Add **Starówka z góry** as line 15 using `rynek_starego_miasta` and the existing `EggBook.step` hover trigger. Proposed tuning is 80 m radius, ≥40 m altitude and three seconds hovering.
- Keep the seven story inscriptions distinct from the optional experience count. Keep the longer Kawowy rajd quest independent.

Remove roof cassette spawning, pickup hints, map discovery entries, guide directions and collection rows together. Preserve existing cassette save facts, respect and unlocked music. Use the existing `Napkin._give` track mechanism for selected unique experiences, with migration guards against duplicate rewards. Preserve the separate historical then-and-now cards.

This needs one data line, reuse of existing UI and triggers, plus retirement of old references. No new currency, collection engine or dedicated screen.

## 6. Reconcile the onboarding thread

The 13 December `out-B.md:139–159` P3 plan and 14 December any-order brief favor free order with a recommended next friend. `docs/design/story-structure.md:39–45` explicitly permits it.

**Supersede that first-completion policy for the beta.** Fixed order makes the HELI reward meaningful, maintains the afternoon-to-dawn progression, supports believable handoffs and reduces the number of prerequisite combinations requiring testing.

For `claude/project-thread-6w8uc9`:

1. Keep the pure `QuestBook.open_lines()` work, per-line step metadata, typed activity ownership and shared marker registration. Register each definition once.
2. Add `state`, `can_start`, `block_reason`, `replayable` and `can_skip`. `StoryArc.next_id()` supplies the earliest uncleared chapter. Every automatic and manual entry uses the shared eligibility check.
3. Remove the paid-job prerequisite after a skipped lesson, the Bartek refusal override and flight based on `first_success`. Preserve hidden hookah discovery.
4. Preserve all earned chapters and entitlements on old saves. Let a persisted out-of-order run finish, then return to the earliest uncleared friend. Establish fresh Tajny debt before the first payment.
5. Replace the proposed test asserting a late chapter starts first with tests asserting it is blocked everywhere. Verify explicit replay, side access and consistent phone/map identity.

Keep P3's useful handoff wording, fractional story-hour display and finite invitation hold. A blocked friend remains visible. Release unrelated requests when the hold expires. Only affirmative PLAY advances the clock.

I reviewed the supplied partial patch, not a live branch head.

## 7. What studios do that applies here

- Guerrilla's [Horizon GDC presentation](https://www.guerrilla-games.com/media/News/Files/GDC2017_Szczepanski_BuildingNonLinearNarrativesInHorizonZeroDawn.pdf) describes discrete quest phases, visible objectives and rewards. Use centrally defined progression with activity-owned gameplay.
- CD Projekt Red describes a short paper proposal followed by a detailed quest design document in its [quest-design interview](https://en.gamespark.jp/article/2026/11/22/2574.html). Keep this chain as the durable overview. Give each chapter one short specification covering entry, objective, interruption, completion, reward and handoff.
- The [Witcher 3 manual](https://cdn-l-thewitcher.cdprojektred.com/media/TW3/Pdf/Manuals/PC/The_Witcher_3_Wild_Hunt_Game_Manual_PC_EN.pdf) connects the tracked quest and objectives to HUD and minimap. Warsaw should use the same selected identity across phone, map and driving.
- The [Deus Ex Prague retrospective](https://www.gamedeveloper.com/design/level-design-lessons-learned-building-i-deus-ex-mankind-divided-i-s-prague) describes optional discoveries alongside the critical path. DESKA beside the charger and the Old Town flight invitation are particularly good applications.

These sources support the structure. Fixed order is a Warsaw-specific beta decision.

## 8. Build 21 implementation plan

Retain the first-minutes package numbering and ownership boundaries from `docs/architecture/extending.md`. Estimates are Sol agent-days including focused checks.

| PR | Owner and revised scope | Days |
|---|---|---:|
| 1 | Progression — `StoryArc`, wallet, First10. Fresh/legacy facts, phone and HELI split, canonical order. | 1.5 |
| 2 | Activity director — `Activities`, `StoryQuests`, Tajny, pacing. Shared admission, single invitation, persisted refusal. | 2 |
| 3 | Roads — First10, Jobs, lane graph. Existing spawn and authored left delivery. | 1.5 |
| 4 | Delivery — Jobs and stand UI. Simple pickup, receipt, interruption recovery. Keep full Kemal interaction in chapter 1. | 1 |
| 5 | Messages — exclusive instructions, receipt-close event and quiet period. | 1.25 |
| 6 | HUD — separate flight controls, receipt, guidance and unlock copy using UI kit. | 1.25 |
| 7 | Phone/hub — QuestBook, PhoneRules, MainLine, marker registry. Story first, shared rows, replay separation and navigation. | 2 |
| 8 | Invitations — optional Janusz, rescue introduction and manual free-play access. | 1 |
| 9 | Navigation — TargetRoute, route freshness, road level and destination changes. | 1.25 |
| 10 | Integration — seven-chapter regression, telemetry, architecture and decision record. | 1 |
| 11 | Experiences — Napkin, EggBook, First10, QuestBook and radio. Replace cassette introduction and collection with LISTA and Old Town hover. | 1.5–2 |
| 12 | Discovery — Jobs, Rides, JobPlaces and stand data. PR5 scoring, bank correction, district probes and pilot pickups. | 1.5–2.5 |

Original PR1–10 estimate was 12.25 days. Revised core is **13.75 days**, approximately **16.75–18.25 days** with both additions. These are planning estimates, without device iteration.

Build 21 priority is progression, reliable invitation recovery, chapter skip and replay, then the remaining opening and LISTA work. Defer broad stand redistribution, unrestricted chapter selection, new experience sets and boat balance assistance.

Keep the planned dependency sequence and coordinate PR6–9 with #1620 and PR7 with #1615. Avoid implementing a competing phone model in the onboarding branch.

### Checks before acceptance

- `check_first10`, `check_save`, `check_tajny`, `check_story_arc`, `check_story_quests` — paid, skipped, declined, missed, resumed, migrated and out-of-order saves.
- `check_quest_book`, `check_phone_hub`, `check_main_line`, `check_map_track` — exactly one current main friend across surfaces, including during side work. No bypass through a door.
- `check_delivery`, `check_road_arrow`, `check_target_route`, `check_ride_play` — left turn, edge exclusions, both banks, new-area coverage, random-order novelty. Retain the existing fresh-route improvement guard.
- `check_napkin`, `check_eggs`, `check_cassettes`, `check_heli_switch` — hover, dismissal, music migration, no obsolete pickup guidance.
- Extend `play_stats.gd:1170–1201` with chapter approach versus activity duration, first clear versus replay, refusal-to-manual-return and district of pickup/drop. Measure campaign median and abandonment by chapter.

### Open decisions and safe defaults

| Question | Default |
|---|---|
| Can a player skip the first delivery? | Yes. Phone and free driving open, chapter 1 remains due. |
| When does HELI open? | Chapter 1 clearance or preserved historical entitlement. |
| Does dawn start at 06:30 or 07:00? | Authored story PLAY at 06:30, ordinary public opening at 07:00. |
| Does three missed boat rings end the campaign? | One elimination counts as one failure. Offer skip after three failed attempts or the stuck threshold. |
| When does LISTA open? | Chapter 1 clearance. Friend inscriptions require earned completion. |

## 9. Repository contract

The canonical opening and invitation contract lives in `docs/architecture/first-ten-minutes.md`. The seven-chapter clearance, skip, replay, rewards and persistence contract lives in this document’s Skip and replay design section. All implementation and extension documents must use these definitions. LISTA replaces cassette acquisition while preserving earned tracks. Ordinary job discovery remains a weighted preference.

## Left for Claude

- Verify the left turn, pavement, customer stop and road markings on the rendered city. Run `bake_city` if road data changes.
- Capture phone, map, HUD, Old Town hover and collection shots in Polish and English. Check both control modes and device safe areas.
- Confirm actual spawned pickup counts, especially Trakt, Praga and the proposed perimeter stands.
- Play through the seven-chapter campaign, including decline, restart, free flight and a side-job detour. Measure elapsed time and Aga's approach.

Read-only review at `80b6ed0626c6`. Static data and route calculations completed. Web sources checked. No repository changes, Godot runs or renderer steps performed.
