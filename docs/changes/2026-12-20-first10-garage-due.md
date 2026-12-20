## Backlog
- fixed: nightly `first10-run` red since 18 Dec ("garage never triggered"). Not a regression: since #1617 Mirek's garage waits until the wallet pays for a car (300 zł), and the replay ends its ten minutes on 280-291 zł, so the garage intro was never due. The replay's judge now times the garage from the second it became due (`DUE_ON`, `DUE_GRACE` 120 s) instead of the clock alone; check_first10 `_judge` guards both sides (never due: fine; due and missing or late: a problem).
- found: the replay no longer reaches the garage intro at all (the economy keeps a ten-minute player under 300 zł); only the unit toys cover it. Whether Mirek should appear inside the first ten minutes is a design question for the first-minutes owner.

## Roadmap
- added: "Nightly first10-run green again (garage judged from when it is due)"
