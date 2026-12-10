# Policealna Warszawska Szkoła Medyczna

## 1. Identity

The map's school outline stands in the green behind Kawęczyńska, at (1656, −2242). The squat pale cube above a charcoal base, two broad classroom bands and small central stair lights are the main cues. The nearby street photos in `refs/medyczna/photos/` show the recessed foot and light checkerboard cladding. The street plate in frame 1294871839472854 reads 42 and the [school timetable](https://pwsm.edu.pl/rozklad-sal) identifies Ząbkowska 42 among the school's locations.

## 2. Massing

3D check: refs/medyczna/3dtiles/medyczna_top.png 2026-12-01

Surveyed with `python3 -I tools/massing_parts.py 1620,-2285,1744,-2202 --heights`. Use the named four-corner outline and the broad stair and paving as the orientation cue.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| School at 1656, −2242 | 7.6 m tag, four corners, 24 × 21 m, 500 m² | Two broad 3.7 m levels with a dark exposed foot, pale box, flat charcoal roof and low pale rim | fixed: set the deck to 8.25 m, rim at 8.59 m |
| Recessed lower band | Included in the main footprint | Charcoal base line sits behind the pale shell and reads differently across the sloping paths | fixed: inset the first 1.25 m by 0.27 m |
| Roof stack clusters | No separate parts | Two main groups of rectangular vents and smaller units near the edge | fixed: use the distinct roof groups up to about 9.1 m |
| Part at 1734, −2241 | 37.3 m, 1,617 m² | Tall buff estate slab beyond the trees, about eleven levels | not ours: apartment block |
| Part at 1640, −2282 | 17.5 m, 233 m² | Five-storey pink masonry range toward Kawęczyńska | not ours: separate residence |
| Part at 1662, −2282 | 4.3 m, 17 m² | Low structure beyond the school forecourt | not ours: detached shed |
| Part at 1741, −2239 | 4.3 m, 26 m² | Minor volume at the tall slab's base | not ours: outbuilding belonging to the estate |
| Steps and paved terrace | Outside the building footprint | Broad straight exterior stairs rise to a reddish landing on the southeast | not ours: adjacent ground and circulation |

## 3. Facade

The two long sides use four broad classroom groups, `[1.3, 1.3, -0.55, 1.3, 1.3]`, on the two upper window levels. The landing-side band steps across the entry, as visible through the trees in face335 and h300. The short west end (face065) reads `[-1.2, 1, -1.1, 1, 1, 0.8]`, with a tall central stair strip occupying the blind bay. The opposite end (face245) uses `[-1, 0.9, -1.1, 0.9, 0.8, -1]` with the same stair-and-door order.

## 4. Roof

Use a charcoal flat deck with a pale enclosing rim. The top view shows the densest vent line just southwest of centre and a smaller group near the east edge. Scatter the remaining low stacks off the rim and preserve the clean rectangle.

## 5. Colour and material

Wall pale off-white `#d0cdc0`, accent charcoal `#505359` at the inset foot, window frames slate `#697480`. Use roof grey `#656a74`. Use M_STONE and M_PANE with smaller divided lights on the staircase.

## 6. Ground

The broad southeastern stair and paved landing belong to the open estate grounds. Keep the low canopy over the door, with a restrained `SZKOŁA MEDYCZNA` label at the entrance in Phase 2.

## 7. Night and hours

Night check: no night photo (school and address searches showed schedules and daylight material), family default

Family: office tower

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | entrance beneath the small canopy | muted warm-white | dusk to 01:00 | kit_lobby |

By day and in rain: Warm afternoon light catches the pale paving-side face. Wet entry paving reflects a short band of warm glass under the canopy.

## 8. Detail level and budget

L2 triangle budget 950 from 852 planned triangles. Keep glazing in groups and use the reserve for the roof and threshold.

```sh
python3 -I tools/facade_budget.py ribbon:8:22 casement:16 panes:12 stair_strip:2:2 canopy:2 shade:4 --base=300 --budget=950
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hall | rectangular prism with inset footing | 24 × 21 m, 8.59 m to rim | freestanding in the estate | M_STONE pale and charcoal | Two-storey cube |
| vents | grouped low boxes | highest at approximately 9.1 m | inner roof and east line | M_STONE zinc | Utility rooftop |
| classrooms | kit_ribbon and kit_casement | two bands | four sides | M_PANE slate frame | Wide grouped windows |
| entry | kit_canopy and kit_lobby | one public entry | landing side | M_PAVILION warm white | Sheltered access |
