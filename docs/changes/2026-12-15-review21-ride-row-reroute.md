- QUESTS no longer offers the Łuber ride while the phone is still locked, and missing the first kebab door and taking the long loop no longer drops the guided first order.

## Backlog
- fixed: build 21 final review S2s A21-04/B21-02/C05 (ride row gated on `hud.vehicle_shown`, main `_quest_entries`) and C12/A21-06 (jobs `_progress`: the road left jumping 40 m above the best twice in a row rebases the baseline). Guards: check_quest_book (no ride row while locked) and check_job_play (a long loop after a missed turn keeps the guided order); both fail on the old code.
- found: the remaining ~45 S3/S4 rows of the 15 Dec range review, and S2 A21-01 (manual Kebabulo call over the controls card), stay open for build 22 in the review log.

## Decisions
- none: two bug fixes inside existing owners (jobs progress, QUESTS entries), no global pattern.

## Roadmap
- ticked: none
