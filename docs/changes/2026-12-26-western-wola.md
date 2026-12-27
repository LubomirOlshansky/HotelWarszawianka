- Western Wola round the Uprising Museum is built house by house: the 19. Dzielnica estate, the stepped blocks by NOHO, the streets round Okopowa, Chłodna, Karolkowa and Przyokopowa, and the Towarowa Towers.
- West of Przyokopowa the blocks look like their street photos: a black glass car showroom with flags, a white grid with timber panels, two checkered blocks, a blue workshop and balconies as wide as a room.
- The Uprising Museum has its white court side and a quiet evening light on the old brick; the Warsaw Trade Tower has its stone piers, an open crown and the glass atrium at its foot; the museum's lookout tower is an open stair frame again.

## Backlog
- fixed: site `d19` took the 19. Dzielnica estate by a polygon that missed houses and took a pavilion; the houses are listed part by part, in two sites (`d19`, `d19_east`)
- fixed: the NOHO strip's frames were out of date; three finished stepped blocks stand there, the third one was missing from the map
- fixed: NOHO was built twice, as three stepped blocks and as two big frames on Kasprzaka; a street photo of May 2026 and the developer's text show an open plot there, so the frames are gone
- fixed: a tap on the Old Town's Syrenka under her Christmas rink took its card number from the site's place in the list, so a new house without a card earlier in the list opened a neighbour's card (old_town_xmas.gd, check_landmarks)
- fixed: twelve known places where a car drove into the museum's corner, NOHO's frames and Towarowa Towers (drive_through_known.tsv)
- found: soft dark spots on open ground at NOHO and west of Przyokopowa, probably shading baked for houses that are gone (ao.bin); the next map bake can settle it
- found: the low building east of Grzybowska 71 (map building 3107) is orange brick in the game, pale cream plaster with a window strip in life
- fixed: 3D Tiles reference views stayed coarse where Google's fine tiles are missing (tools/tiles3d/page.html)

## Evidence
Survey: docs/areas/d19-noho-survey.md. Footprints: `python3 -I tools/d19_footprints.py --check`.
The ground of the same squares (parked cars, trees, lawns, lamps) comes with the shared map batch.
