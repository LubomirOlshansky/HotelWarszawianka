- The night meet now counts as finished only after the drag on Zieleniecka, and on an older save a friend no longer phones about a chapter the STORY list already shows as done.

## Backlog
- fixed: Astra critique #9, the night meet counted as done after its middle race: story_arc.json's old-save `old_job` was `meet_race` (paid at meet 2); it is now `meet_drag`, the meet's end
- fixed: Astra critique #10, on saves older than the `qdone_` marks STORY counted a chapter done from its job count while the call gate read only `qdone_<id>`, so Darek and Szymek phoned about chapters STORY showed done; wallet.gd `load_save` now writes the marks once from the counts (story_arc.gd `settle_old`) and `StoryArc.is_done` reads only the marks, one truth for both
- found: on an old save a boat race finished in last place with no tins paid 0 zł and was never counted (boat_race.gd pays only when cash > 0), so that finish stays not done; the chapter can be replayed from QUESTS
