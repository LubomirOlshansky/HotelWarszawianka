# ADR-0027: A fresh player's first minute is one kebab delivery; HELI, the phone and the story call come after it

- Status: proposed (lands with #1434)
- Date: 2026-12-07
- PRs: #1434
- Area: gameplay
- Owner: game/scripts/first10.gd (`first_win`, `first_win_decide`, `first_win_result`, `later_choice`); tajny_klient.gd waits through `wait_first` and asks `on_later`, `play_next`
- Guards: check_first10 (`_first_win`: due only on a save with no job, the stand beat at 2 s, the lure, paid or skipped ends it, saved once), check_tajny (`next_button`: GRAJ 2/6, QUESTS when none)

## Context
Build 18's 16 fresh installs (PostHog, 7 Dec): Kebabulo's chapter 1 call came after a median 39 s
of driving with nothing to do; 8 of the 11 who got it said "not now" at least once, 3 finished
the chapter, 3 tried two kinds of activity. HELI and the phone were on screen from the start, so
the first thing many did was fly off. Plan: https://claude.ai/artifact/SfQR1YQgBgAmcbRL7nmBLu (rows
2-6); F said go on 2026-12-07 and picked "Opening steps 2-6 + HELI".

## Decision
- On a fresh save with Tajny klient on, first10 runs a short "first win" track even without the
  full guide: the Świętokrzyska kebab stand is pinned and named 2 s after control, the finger and
  the lure fire as in the guide. It ends when the first order is paid (or let go); the result is
  saved in `intro.first_win` and never runs again.
- HELI and the phone appear with that first payout, not at launch (tajny hides them only while
  the save has no job).
- Kebabulo's call waits for the first win, then comes `tajny.after_win` s (8) of free driving later,
  billed "Story 1/6".
- The first "not now" to Kebabulo brings the what-next choice card (first10's `choice`).
- CO DALEJ's first button is "GRAJ 2/6": the next chapter's friend phones at once (story_quests
  `start`); QUESTS opens when it can't.

## Consequences
- A new player earns money before any story text; the story call comes when the player knows the
  car and the phone.
- Old saves (any job done) see no change. The guide (`--first10`) path is unchanged.

## Revisit when
Build 20's fresh-install funnel (first_win beat, tk_call accept rate) is in, or the flyover and
cold-load rows of the plan land.

## History
- 2026-12-07: written (F's go on the first-10-minutes plan).
- 2026-12-10: the first win reads the guided order itself (`Jobs.first_on`), not "any order offered": a NOT NOW at another stand or station left the lure, the skip and Kebabulo's call waiting forever. HELI and the phone also open on the first paid job of any counted kind after a skipped first win. check_first10 `_first_win_runs`.
