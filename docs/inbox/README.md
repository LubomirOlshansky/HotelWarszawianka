# Inbox: what the change notes found, by lane

A change note's `## Backlog` lines that say `found:` (and `open:`, `note:`, `added:`) are new
problems nobody has fixed yet. The bookkeeping pull request that folds the notes
(`python3 -I tools/changelog.py --fold`) moves them here, one file per lane, instead of into
`docs/BACKLOG.md` (566 KB, too big for an agent to read whole):

| File | Lane |
| --- | --- |
| `driving.md` | driving, traffic, races, police, the helicopter and boats |
| `map.md` | roads, lanes, heights, bridges, trees, water, sectors and bakes |
| `visuals.md` | buildings, landmarks, facades, night and the look |
| `content.md` | quests, story, jobs, calls, text, sound and the HUD (and whatever no keyword placed) |
| `performance.md` | frame time, draw calls, memory, budgets, benches |
| `landing.md` | the site, the wiki, promo and social |
| `store.md` | TestFlight, the App Store and Google Play |
| `tools.md` | checks, CI, verify steps, Autopilot |

Each line is `- DATE (#PR): text`, the date and pull request of the note it came from. Lines were
sorted by keyword, so some sit in the wrong lane: move them.

**Working an inbox.** A thread starting work in a lane reads its inbox first. For each line it
touches, it does one of three things, in the same pull request as its work:

- fixes it, and its change note says `fixed:` with the line's text; the line is deleted here;
- promotes it to `docs/BACKLOG.md` as a real item (a heading or a line under its lane), and deletes it here;
- strikes it as stale: `~~line~~ stale, YYYY-MM-DD, why` (the next fold deletes struck lines).

An inbox is the one exception to "a pull request does not edit the big files": it may delete or
strike lines here, never add them (new finds go in the pull request's own change note).

**The fold.** `tools/changelog.py --fold` prints the notes' Backlog and Roadmap lines. The
bookkeeping pull request appends the `found:` lines to these files, ticks the ROADMAP lines that
`ticked:` names, adds the `added:` lines to ROADMAP, and keeps the full record of the notes'
Backlog and Roadmap lines in `docs/archive/fold-YYYY-MM-DD.md`.
