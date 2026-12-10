- Kuba's padel chapter is now finished only by the real match at the Deck: a roadside fare near the padel club no longer ticks it off, and walking off the court mid-match pays nothing and lets Kuba call again.

## Backlog
- fixed: Astra critique S1 #6. trend_job `_invite` turned any "Czwarty" order into Kuba's padel chapter, so the roadside fare by PADELNIA took `run_story` "padel" and finished the chapter with no match; only the DESKA call is the chapter now.
- fixed: Astra critique S1 #7. padel_match `leave()` ended the match like a finished one, and `arcade_done` paid and finished the chapter; leaving now sends `stats.quit` and `arcade_done` fails the run (PADEL_LEFT, nothing paid, the chapter stays open).

## Decisions
- none: applies the existing activity-kit rules (a story chapter is started only by its own call; a run left before its end is a fail, never a pay); no new owner, pattern or default
