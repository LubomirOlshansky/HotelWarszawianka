# ADR-0021: The living city has no director; each happening's owner keeps its hours on the game clock

- Status: proposed (lands with #1379)
- Date: 2026-12-05
- PRs: #1379 (Wawa-life steps 0 and 1)
- Area: city
- Owner: docs/design/wawa-life.md; game/scripts/city_now.gd (asks the owners), game/scripts/dialogue.gd (the host's slot)
- Guards: game/tools/check_city_now.gd (verify step `citynow`, quick): facts on synthetic game clocks, the host's memory rule, every tag has its lines

## Context
F (2026-12-05) asked for a city that feels alive "like A-Life, but cozy": road works, closures,
gatherings, queues, the radio saying what is on. Most happenings already existed, each with its own
owner and hours (packs.gd coffee raves and run clubs, fans.gd match evenings, rave.gd, crowds.gd
office rush and queues, city_life.gd Fat Thursday, event_day.gd 11 listopada), but nothing told
the player about them. Plan v1 proposed a city director with a moments catalogue; the Fable and
Codex Astra critiques both found it would fight the owners' own schedules and the offer pacer
(pacing.json), and that off-screen agents (A-Life's offline simulation) buy nothing a player sees
on a phone.

## Decision
- No city director, no moments catalogue, no off-screen agents. Each happening's owner keeps its
  hours as a pure rule on the game clock (ADR-0007: hour and weekday); the real date is used only
  for holidays.
- `city_now.gd` only asks the owners what is on now and returns facts with a tag; it schedules
  nothing. Whoever tells the player (today the KEBAB FM host, in his own gap) decides when.
- A new happening the radio should name adds its rule to its owner, a tag in `city_now.gd` and
  lines in `data/dialogue.json` `radio_city` (extending.md row).

## Consequences
- Two happenings can overlap on one street; the closure helper (Wawa-life step 6) is where that
  gets resolved, not a scheduler.
- Timing of offers stays in pacing.json; Wawa-life never adds its own timers for the player.

## Revisit when
Two owners need to agree on one street at one time and the closure helper cannot do it, or a
happening needs to persist across sessions.

## History
- 2026-12-05: plan v1, Fable and Astra critique, plan v2; F's go; step 1 written.
- 2026-12-06: record written (the decision records arrived on main while #1379 was open).
