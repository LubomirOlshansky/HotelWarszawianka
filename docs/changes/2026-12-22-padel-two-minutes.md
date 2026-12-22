- Padel is faster: a match takes about two minutes. Games start at 15:15, the pauses are short and a tap skips them, and the ball flies quicker.
- Rivals (and your partner) now miss some serves, more often at the easier levels.
- A swipe shows where the ball will land and how hard you hit it. The lesson before your first match starts with it, and you can leave it at any time.
- After a match you see what it paid and who is waiting for you in the city.

## Backlog
- fixed: "100%" spilled out of the practice counter (review OP21-E5). Guard: check_padel3d_menus measures it against its box.
- fixed: a flick after a rest was weaker than the same flick at once, because power was measured over the whole touch (review C, 22 Dec, proposal 3); it now reads the last 100 ms. Guard: check_padel3d_controls `_check_wind_up`.
- fixed: a Serve tap in the break was lost (C-1); it now ends the break. Guard: check_padel3d_sim, check_padel3d_flow.
- fixed: the city card told a score nobody played, 2:1 after a 3:2 walk-in match (C-2). Guard: check_padel_door, check_trend_job.
- fixed: the lesson's Leave button started the match instead of leaving. Guard: check_padel_door `_leaves_lesson`.
- fixed: a player still cheering at a change of ends raised the arm into the next point's first swing. Guard: check_padel3d_athletes (the story skeletons' overhead).
- open, for parts 3 and 4 of the plan: rally mistakes with a reason, the right-side lob (OP21-E1), the partner's net balls (OP21-E2; on Elite the partner puts out 0.9 % of easy balls against 0.3 % on Club), the "Po szybie" glass shot.

## Decisions
- none: padel's own numbers and screens, inside its own scripts. Plan and trials: docs/research/2026-12-22-padel-rethink.md.

## Evidence
A scripted steady hand, `check_padel3d_balance.gd --extended`, 1,000 points a row:

| level | points won | hits a rally | seconds a point |
| --- | --- | --- | --- |
| Club | 76 to 78 % | 9.9 | 8.9 |
| Tour | 65 to 66 % | 12.9 | 11.5 |
| Elite | 61 % | 15.8 | 14.2 |
