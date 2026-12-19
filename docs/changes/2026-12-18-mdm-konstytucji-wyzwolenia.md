- Plac Konstytucji looks like the real MDM square: paired-window hotel and gate fronts with iron balconies, full arcades on both long blocks, the warm orange MDM sign, the vertical HOTEL neon, three candelabras that glow green, the green and white pub on the corner (U Szwagra) and a full car park on the square.
- The MDM blocks along Aleja Wyzwolenia are brick red over cream, under red roofs, instead of grey boxes at night.

## Backlog
- fixed: the MDM roof neon was red in game, it is warm orange in the real night photo (colour taken from the brief; F's photo itself was not available to the build)
- fixed: Plac Konstytucji's car park was a bare slab with a handful of cars
- found: the corner pub "U Szwejka" stands on the south-west corner of the square, not the south-east one; the NE block's square front has a full arcade
- found: pass B's own turntable and closeup sheets show only sky for `mdm_wyzwolenia` (the site is 249 m wide, the camera range is wrong); looked at in the city instead
- found: F's night photo was not on the Mac, so the night colours beyond the written ones are unchecked

## Roadmap
- added: "MDM: compare the roof neon, HOTEL neon and candelabra green with F's night photo; phone bench at the square and Wyzwolenia"

## Decisions

- ADR-0040 (applied: the new site replaces only its own zone: the 18 mapped buildings and 10 LoD2 runs of Osiedle Latawiec, proved by listing everything in its 255 x 115 m SITE_AREAS box)
- ADR-0041 (applied: the new site key `mdm_wyzwolenia` is kept in the sector data through SITE_AREAS)
- own choices, not a record: the pub, bollards and car park live in the place script `mdm_square.gd` (owner `Places.TABLE`), not in the `mdm` site, because the site budget (8,000) was full
