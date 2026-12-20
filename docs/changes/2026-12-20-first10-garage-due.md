## Backlog
- fixed: nightly `first10-run` red since 18 Dec ("garage never triggered"). Not a regression: since #1617 Mirek's garage waits until the wallet pays for a car (300 zł), and the replay ends its ten minutes on 280-291 zł, so the garage intro was never due; it also yields to a waiting story chapter (`story_due`), and the replay never plays chapters. The replay's judge now times the garage from the second it became due (`DUE_ON`, `DUE_GRACE` 120 s) instead of the clock alone; check_first10 `_judge` guards both sides (never due: fine; due and missing or late: a problem).
- found: the replay no longer reaches the garage intro at all (under 300 zł for ten minutes, and a story chapter always waits, so `can_buy` stays false); only the unit toys cover it. Whether Mirek should appear inside the first ten minutes is a design question for the first-minutes owner.

- fixed: the nightly's known-red line for first10-run (it described the old "race could not be made in 15 tries"); proof run of first10-run on this branch PASS.

## Roadmap
- added: "Nightly first10-run green again (garage judged from when it is due)"
