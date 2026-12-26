- Western Wola round the Uprising Museum is built house by house: the 19. Dzielnica estate, the stepped blocks by NOHO, the streets round Okopowa, Chłodna, Karolkowa and Przyokopowa, and the Towarowa Towers.
- The Uprising Museum has its white court side and a quiet evening light on the old brick; the Warsaw Trade Tower stands on its stone foot with the glass atrium.

## Backlog
- fixed: site `d19` took the 19. Dzielnica estate by a polygon that missed houses and took a pavilion; the houses are listed part by part, in two sites (`d19`, `d19_east`)
- fixed: the NOHO strip's frames were out of date; three finished stepped blocks stand there, the third one was missing from the map
- fixed: NOHO's unfinished blocks had lit windows at night
- fixed: 3D Tiles reference views stayed coarse where Google's fine tiles are missing (tools/tiles3d/page.html)

## Evidence
Survey: docs/areas/d19-noho-survey.md. Footprints: `python3 -I tools/d19_footprints.py --check`.
The ground of the same squares (parked cars, trees, lawns, lamps) comes with the shared map batch.
