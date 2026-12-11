- The bare pale wall standing in the courtyard behind Wilcza 31 (by Marszałkowska) is gone: the low yard building there is drawn as itself again.

## Backlog
- fixed: an old photo-front row (b9071, labelled "Wilcza 31") put a 27.8 m street facade on the yard side of a 9 m yard building, so a lone slab stood between Wilcza 31's yard and Wilcza 29's light well (F's pin on the Wilcza study, 11 Dec). Row removed; `photo_fronts_party.py --check` (verify step `photofronts`) now also fails a photo-front whose facade faces another building's wall (one at least 0.6 of its height within 14 m) before any road
- found: 17 older photo-front rows meet the same rule and are listed in its `YARD_REVIEW` for review (the list may only shrink): Marszałkowska 56, 78/80, Al. Jerozolimskie 93, 121/123, 125/127, Krakowskie Przedmieście 37, 59, 61, Senatorska 2, Długa 19, Al. Jana Pawła II 18, Twarda 6, Oboźna 6, Zielna 49, Dom Dysydentów, Opera Kameralna, Świętej Barbary
