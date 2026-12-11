- During a job the minimap shows only that job: the gold main-story star steps off it until the job ends, and the KASETA button no longer pops up mid-delivery.

## Backlog
- fixed (one offer model PR 4, F's playtest 10 Dec): the main star stayed on the minimap (dimmed) and the time-tape KASETA button could come up during a job; stand rings, walk-up buttons (marina, tapczan, chair race) and the what-next arrow were already held by the director's `free_now` and the guide's `free` fact
- found: the full map keeps the star, dimmed, on purpose (a look at the whole plan)

## Roadmap
- added: "One way in: every job offered in one slot, one job at a time, CO TERAZ? phone" (PR 4 of 6)
- fixed (Codex review of PR 4): the first guided delivery's destination vanished from the minimap in focus (the star stood for it and focus hid the star); MapMarkers `target_pin` keeps the pin in focus, check_map_markers guards it
