- Once you take a race, nothing else starts on the way to it: the kebab rings go dark, a line at the top says who is waiting and how far, and the ✕ calls it off.
- After you order a kebab on the phone, only the place you ordered from is lit.

## Backlog
- fixed: on the way to a rival's ring (called from QUESTS, by the win card's NEXT, or by START with no free lane) the kebab stands and słoiki stations glowed and took the car, with no line, no ✕ and, after NEXT, no arrow (F, 27 December)
- fixed: with a GŁODNO order taken, another stand on the way could start its own order
- found: in free drive a kebab ring says nothing about itself until the car stops in it

## Evidence
- Cause: a called-out rival is no run yet, so `activities.gd` counted nothing as on, and `jobs.gd` has its own test (`_free`) that never asked about a start still ahead.
- Owner: the director (`activities.gd` `awaited`, `automatic_offers_held`), with one question to an activity (`activity.gd` `awaits_player`, `let_go`); `rivals.gd` answers it.
- Guards: `check_quest_lines.gd` (stands dark and dead on the way, back after the ✕; only the ordered stand works), `check_rivals.gd` (others held, own race allowed, status line, in the air, ✕, another run), `check_phone_hub.gd`.
