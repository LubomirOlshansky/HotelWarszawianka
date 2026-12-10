# Around Warsaw: technical backlog

The one prioritised list of technical work, written 2026-12-03 from every architecture plan and
audit (see [TECHNICAL_DESIGN.md](TECHNICAL_DESIGN.md) section 14; its risks are section 12). It ranks; the detail of each item
stays in its TD row (`docs/architecture/tech-debt.md`) or its plan. Content, models and gameplay
ideas are not here: they live in ROADMAP and the lane inboxes (`docs/inbox/`).

Ranking rule: first what can lose a player's progress or crash a tester's build unseen, then what
keeps causing bugs, then what slows the work, then clean-up. Effort is one cloud thread including
CI and audit. "F" marks what needs F's time or yes.

## Now: before the next build

| # | Item | Why | Effort | F |
| --- | --- | --- | --- | --- |
| 1 | Make `gate` a required check on `main` (TD-43) | today nothing forces green CI before a merge | 5 min | F's click |
| 2 | Cut a build and run the phone top 20 (`docs/PHONE-CHECK.md`, F's yes 2026-12-10) | the rest were accepted unseen 2026-12-10; the last build named is build 11 of 2026-11-15; a regression found later cannot be traced | 0.5 day + 1-2 h | F's phone |
| 3 | In that sitting: Adreno shader link and night bench on the Nothing Phone and A56 (TD-44); benches owed by house types, night plan, traffic cull box | a shader that fails to link draws no buildings; budgets are 40 and 60 fps | in item 2 | F's phones |
| 4 | Worker check for every site that reads a file (TD-41) | the hang class is guarded by lint, but the run-time check knows one site | 0.5 day | no |
| 5 | Read the crash crumbs after the build's first week and fix the top places | first real data on where release builds die | ongoing | no |

## Next: structure that keeps causing bugs

| # | Item | Why | Effort | F |
| --- | --- | --- | --- | --- |
| 6 | Save store (TD-17): sections with `get`, `set`, `bump`, one section per PR; old TestFlight saves as test fixtures | 110 writes from outside the owner; story progress in free-form keys | 2-3 days | old save files |
| 7 | One busy test and the priority table (TD-1's end) | four private tests in `main.gd`; `main.gd` sits at its limit, 7,448 of 7,448 | 2-3 days | no |
| 8 | Heights owner (TD-31): a spec PR first, then the pass and the 0.5 m walk check | most frequent bug class: falls through viaducts, holes over tunnels | 1 + 3-5 days | F's yes (given 2026-11-30, on hold) |
| 9 | Places baked into the prebuilt city (TD-32); NOWA GRA keeps the city | 6.1 s of launch on the Nothing Phone, 2.3 s on the iPhone | 1-2 days each | no |
| 9a | First launch: shader baker test, then ~115 -> ~50 shader pipelines (TD-48) | first launch 50 s iPhone 11 (~20 s shaders), 45 s A56, 75 s Nothing (7 Dec) | 0.5 + 2-3 days | parked by F (7 Dec) |
| 9b | Traffic, police, crowds, buses, trams built after the tap, during the opening flight (TD-49) | ~5-10 s of every launch | ~2 days | parked by F (7 Dec) |
| 10 | Decide the walls look default (`barrier_look`: classic, typed or panels) | W2 to W9 are built and unseen by players | A/B on the phone | F's pick |
| 11 | Sites registry `sites.json` with per-site budgets (TD-35) | every building PR edits the same four tables; an OSM rename breaks a site silently | 1-2 days, in a pause of the building lanes | no |

## Then: speed of work and performance

| # | Item | Why | Effort | F |
| --- | --- | --- | --- | --- |
| 12 | Graphics and performance plan, items 1, 4, 6, 8 (governor advises only, Android Auto tier, stall log and warm-up, script rates) | the A56 and the Nothing Phone are script-bound; plan of 2026-11-19 mostly not started | 1-2 days each | device runs |
| 13 | Venues owner for the four scenes off the map (TD-39) | ten hand-written tests in `main.gd` | 1 day | no |
| 14 | Split `hud.gd` along card owners (TD-45) | 5,505 lines, in most gameplay PRs | 2 days | no |
| 15 | Split `map_builder.gd` by layer (TD-36), after item 8 | 13,969 lines; any edit rebakes every sector | 1-2 days | no |
| 16 | Protected road places (TD-34), then the road quick wins (TD-33) | a road fix can break an approved place unseen | 1 day + 3-5 days | F unparks |
| 17 | BACKLOG, ROADMAP, QUESTIONS split per lane; `--fold` files the `found:` lines itself (TD-47) | too big for any thread to read | 1 day | no |
| 18 | Population budget (TD-6, TD-7) | each crowd system keeps its own limit | 2-3 days | no |

## Later: after the demo or the beta

| # | Item | When |
| --- | --- | --- |
| 19 | Map re-stamp from fresh data (TD-25), with RT-3 turn restrictions | after the demo |
| 20 | Traffic on long links, lane-change pass, roundabouts, kinks (TD-27, TD-28, RT-5, RT-6) | after the beta; needs the Mac race bench |
| 21 | Race AI: step 5b, race meets, difficulty option (TD-12) | F's pick |
| 22 | City objects: yards, small things, ratchets and sweeps (steps 13 to 16, W10) | after item 10 |
| 23 | House types PR 4: levels in the bake | needs the Mac |

## Small clean-ups, any time

TD-29 dead quest list code · TD-30 padel on `pixel_kit` · TD-37 street palettes into
`house_types.json` · TD-38 castle windows as a shader style · TD-22 load tokens at exit ·
TD-46 memory warning · TD-11 the last 26 private fakes · TD-19 spoken lines to `dialogue.json` ·
stale drafts #1065, #655, #640.

## Done and closed (do not re-open without a new fact)

TD-2, 3, 5, 8, 10, 13, 14, 15, 16, 18, 20, 24, 26, 42; TD-4 (a) and (b); TD-40 spike;
TD-21 decided (release engine for testers); night system audit; audit waves 1 and 2.

## Waiting on F

1. The `gate` setting (item 1).
2. ~~Yes or no to the phone top 20~~ answered 2026-12-10: yes, the other lines are accepted unseen (`docs/archive/phone-check-2026-12-10.md`).
3. Whether items 6 to 9 and 11 may start (on hold since 2026-11-30).
4. The walls look default after an A/B on the phone (item 10).
