- After every story chapter, the next chapter's friend is now the first to call (after Kebabulo: Kuba and padel), and the CO DALEJ card names the next chapter instead of three side quests.

## Backlog
- fixed: after the Tajny klient opening Wiktor's cinema call (or any side call already due) rang before Kuba's chapter 2 call (F 2026-12-03). Root cause: the padel call rings from trend_job's own look, outside the kit's call queue, so PT-68's "earlier chapter first" rule never saw it (no `call_waits`, no `invite_id` before an order). Now story_quests.gd `owed_tick`: after any chapter's first finish the next chapter's friend phones (the list's call, any hour) 6 s into free ground time, and `owes` holds every other caller (activities.gd `my_turn`) until then, at most 300 s of free ground time
- fixed: a padel call refused by the deck (within 250 m) burned the whole 20-minute DESKI_COOL; while padel is the next chapter it retries in 20 s
- fixed: CO DALEJ listed the night meet, Rave na Smolnej and TESŁO while the story's chapter 2 is Padel na Desce; it now names the next chapter and its friend from story_arc.json
- found: a day chapter's call at night (padel after 22:00) starts the chapter at the hour it is; no clock jump for day friends yet (the night friends' yes already jumps)

## Roadmap
- added: "Story: every chapter's end makes the next chapter's friend the first call" (ticked by this change)
