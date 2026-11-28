- Story chapters now end in gold when you win and silver when you lose. Getting turned away at Smoła's door, dropping out of the boat race or just taking a free boat ride no longer closes the chapter: the friend calls again.

## Backlog
- fixed: a failed or left run closed its questline for good (fix-plan v2 F3: the boat's ODPADASZ, a free boat ride, the marina left, Smoła's "NIE DZIŚ", a padel order that sold out)
- fixed: no record of whether a call was taken, declined or rang out, and no chapter funnel (plan v3 H: `call`, `chapter_start`, `chapter_done` in the play stats)
- found: Tajny klient's result (gold for winning the Porsza race) waits for #1105 to land, since it changes tajny_klient.gd
- found: Smoła's gold is a perfect door (three of three); the fix plan's "gold on leaving the club after a dance" needs the club room's signal

## Roadmap
- added: "Story: done means done, gold and silver per chapter, call and chapter stats (story PR 1 of 6)"
