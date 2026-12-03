- After Kebabulo's quest, Kuba (chapter 2, padel) is now the first to call, and the CO DALEJ card names the next chapter instead of three side quests.

## Backlog
- fixed: after the Tajny klient opening Wiktor's cinema call (or any side call already due) rang before Kuba's chapter 2 call (F 2026-12-03). Root cause: the padel call rings from trend_job's own look, outside the kit's call queue, so PT-68's "earlier chapter first" rule never saw it (no `call_waits`, no `invite_id` before an order). Now `story_first` (activity.gd, trend_job.gd) holds every other caller (activities.gd `my_turn`) after the chapter before padel ends, until Kuba rings, for at most 240 s on the ground, inside the deck's hours
- fixed: a padel call refused by the deck (within 250 m) burned the whole 20-minute DESKI_COOL; while Kuba is owed first it retries in 20 s
- fixed: CO DALEJ listed the night meet, Rave na Smolnej and TESŁO while the story's chapter 2 is Padel na Desce; it now names the next chapter and its friend from story_arc.json
- found: only padel pulls its call in after the chapter before it; chapters 3-6 (TESŁO, Nocny spot, Smoła, Szprotka) have no "next friend calls first" owner yet
- found: outside 8-22 the hold is off (padel rings only then), so after a late finish a side call can still ring first

## Roadmap
- added: "Story: every chapter's end makes the next chapter's friend the first call (chapters 3-6 still to wire)"
