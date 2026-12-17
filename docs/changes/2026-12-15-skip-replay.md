- A chapter you cannot beat can be skipped from the phone's STORY page after three tries (Szprotka: three eliminations or three minutes without a checkpoint). A skip pays nothing; a cleared chapter can be replayed from STORY, Chapters.

## Backlog
- fixed: A boat race the tester cannot win blocked the whole main line.
- found: other chapters have no automatic failure or stall hook for the skip offer yet (build 22)
- found: story_miss (the SMS window after a declined story call) follows the wall clock, not the game clock, so it runs while the game is paused or closed (audit note on #1639)

## Roadmap
- added: Chapter skip and replay (wallet v4, skip grants no credit)

## Decisions
- none: skip facts live in wallet intro (qskip_), the phone's STORY page owns the confirmation, no new system.
