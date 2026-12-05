# Wojewódzki Sąd Administracyjny — Pankiewicza 4

## 1. Identity

The Pankiewicza courthouse has a pale street range, a shallow three-sided projection left of centre, and a dark rounded roof over a recessed top floor. Behind the street range, flat-roofed wings form a square lightwell with low glazing. The court adapted the building in 2017. [Court history, p. 21](https://bip.warszawa.wsa.gov.pl/download/attachment/5005/dwuinstancyjne-sadownictwo-administracyjne.pdf#page=23)

## 2. Massing

Select the 11-corner Pankiewicza outline near `(-1069, 613)`. The map also has a same-named outline by Jasna. Use the northwest street corner `(-1088.9, 605.6)` as the origin. Local u runs east into the block and v runs south down Pankiewicza. The main roof ridge follows v.

3D check: refs/wsa/3dtiles/wsa_top.png 2026-12-01

The reference manifest dates the captures to December 4. Map query: `python3 -I tools/massing_parts.py -1126,539,-993,659 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Pankiewicza 4 street range and site outline | 33 × 28 m, 899 m², h 24.1 m, LoD2 run 5600 | Six principal levels at about 3.7 m, plus recessed glazed top level below a charcoal barrel roof. Street wall has a shallow faceted projection | fixed: 22.2 m street wall, 24.8 m roof spring, 28.0 m ridge |
| North and south cross ranges | Included in run 5600 | Low grey decks close the ends of the courtyard. Top plant dominates the south deck | fixed: 22.2 m decks, about 7 m deep, with grouped rooftop plant |
| East rear range | Included in run 5600 | Flat slate-grey strip down the east side of the well, slightly taller than the deck on its southern approach | fixed: rear bar 8 m deep, flat top at 23.3 m |
| Central lightwell | Single solid OSM outline | Deep square well with pale walls over dark, low glazed cover | fixed: 10.8 × 12.5 m opening above a 7.4 m atrium cover |
| East tenement at −1015, 591 | 1269 m², h 27.4 m, LoD2 29–34 m | Deep block with its own courts and green-grey roof | not ours: separate Jerozolimskie frontage |
| East wing at −1006, 565 | 141 m², h 27 m | Narrow range beside the tall tenement | not ours: attached to the east tenement |
| Far east part at −995, 571 | 131 m², h 27 m, little raised LoD2 geometry | East edge of the reference, partly obscured | not ours: separate east parcel |
| Far east part at −999, 556 | 35 m², h 26 m | Small roof return in the east context | not ours: outside the court lot |
| East rear court at −1040, 597 | 552 m², h 20.8 m, LoD2 21–27 m | Grey and red roof wings around an open court with a separate north crossbar | not ours: adjoining parcel east of the court |
| North infill at −1066, 586 | 117 m², h 20.8 m, LoD2 25–28 m | Narrow infill beside a glazed well north of the court | not ours: part of the block fronting Jerozolimskie |
| North corner house at −1079, 583 | 700 m², h 20.8 m, LoD2 26–28 m | Pale frontage, grey and burgundy roof, glazed well | not ours: existing corner model |
| Small far east part at −1000, 541 | 6 m², h 20 m | Far corner of the reference, unreadable at overview scale | not ours: separate east context |
| Kamienica Hoserów | 667 m², h 17.5 m, LoD2 26–28 m | Red street pitch, zinc wings and deep open court to the northeast | not ours: separate row 78 site |
| Southeast part at −1002, 623 | 413 m², h 17.5 m, LoD2 23–25 m | Roof ranges at the far southeast | not ours: separate perimeter building |
| Southeast part at −1006, 610 | 264 m², h 17.5 m, LoD2 23–24 m | Irregular court-side roof beyond the rear ranges | not ours: separate southeast parcel |
| Small part at −1012, 600 | 38 m², h 17.5 m | Small court infill partly hidden by the east tenement | not ours: inside the east lot |
| Southeast part at −1026, 638 | 456 m², h 17.5 m, LoD2 19–23 m | Grey pitched range farther south | not ours: south block context |
| Southeast part at −1033, 622 | 371 m², h 17.5 m, LoD2 about 23 m | Grouped grey roofs across the next court | not ours: southeast tenement |
| South adjoining house at −1062, 649 | 1048 m², h 17.5 m, LoD2 about 23 m | Lower grey roof around a deep open court | not ours: independent southern house |
| Southwest at −1108, 646 | 291 m², h 17.5 m, LoD2 24–28 m | Green pitched roof across Pankiewicza | not ours: opposite side of the street |
| West at −1113, 622 | 426 m², h 17.5 m, LoD2 26–28 m | Long grey street roof across Pankiewicza | not ours: opposite side of the street |
| Low southwest part at −1117, 651 | 32 m², h 4.3 m | Behind southwest frontage, obscured | not ours: opposite block |
| Low west part at −1124, 612 | 3 m², h 4.3 m | Below readable scale beside the opposite frontage | not ours: opposite block |

## 3. Facade

Read the Pankiewicza front north to south. The punched rows in h060 show three pairs, a faceted three-light bay and a further three pairs. Frame the five wall planes independently. The north rhythm is `[1, 1, -0.48, 1, 1, -0.48, 1, 1]`, each of the three projection facets has one light, and the south rhythm is `[1, 1, -0.95, 1, 1, -0.95, 1, 1]`. Use five rows of 15 dressed casements and smaller windows at the south end of the base. The north door has a short granite cap, following the entrance photo. The recessed attic has 12 panes in a dark ribbon. The lightwell has 54 plain panes in three rows above its cover. Use `kit_night("public_dark", top)` with `kit_flat(0.0)`. [Court entrance photo](https://bip.warszawa.wsa.gov.pl/916/1008/galeria-zdjec-wojewodzkiego-sadu-administracyjnego-w-warszawie.html)

## 4. Roof

The top and h060 views show a shallow charcoal barrel with straight trimmed ends and a recessed top floor. The west roof covers roughly 13 m across the plan. The grey northeast deck and south plant deck surround the low dark atrium glazing. Group the plant as two low masses. Check `refs/wsa/3dtiles/wsa_top.png` and h060.

## 5. Colour and material

Pale limestone-grey wall `#d1cbc0`, slate accent `#69747b`, graphite frames `#353d41`. Use shared stone for the masses and `M_STONE` roofs in muted charcoal `#56565a` and slate `#71777d`. Use kit panes in blue-grey for the later glazing.

## 6. Ground

Keep the narrow Pankiewicza sidewalk clear. Set the door and a shallow canopy in the street line. The court name can be conveyed by its card and the entrance treatment.

## 7. Night and hours

Night check: no night photo (official gallery and address searches yielded daylight views), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Pankiewicza entry glazing | soft warm white | all night | kit_lobby |
| flood | a short wash above the entrance | muted cream | dusk to 01:00 | kit_flood(CREAM) |

By day and in rain: low western sun warms the Pankiewicza stone. At night the lobby leaves a short warm reflection on the wet pavement. Keep the cream wall below the few lit windows and the entry light.

## 8. Detail level and budget

L2, triangle budget 1550. `facade_budget.py casement_dressed:75 ribbon:1:12 panes:54 canopy:1 shade:3 --base=320 --budget=1550` estimates 1376 triangles. The allowance above that count covers roof and light treatment. Review the top and orbits in Phase 1, then day, dusk, night and dead-of-night closeups in Phase 2.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street_range | prism with faceted front | 13 × 27.5 × 22.2 m | along Pankiewicza | M_STONE | silhouette and bowed axis |
| street_attic | recessed prism and barrel | about 12 × 27 × 5.8 m | above street range | M_STONE | recessed strip and rounded roof |
| rear_ranges | three decks around a lightwell | 8 m rear band, 7 m end bands | east of street range | M_STONE | courtyard section |
| lightwell | low flat glazing | 10.8 × 12.5 m at 7.4 m | inside ring | slate M_STONE in Phase 1 | atrium |
| roof_plant | two low boxes | 5 × 3 m and 5 × 3 m | opposite ends of the well | M_STONE | grouped services |
| court_windows | kit_panes | 54 understated openings | court and rear | M_PANE | depth of the well |
| street_windows | kit_casement with sill and bars | 75 openings, 5 rows | Pankiewicza | M_PANE | twin rhythm |
| attic_glass | kit_ribbon | 12 bays | recessed attic | M_PANE | horizontal glazed strip |
| entrance | kit_canopy, kit_shade, kit_lobby | one bay and 3 shade lines | Pankiewicza | M_STONE / M_PAVILION | public entry |
| entry_wash | kit_flood(CREAM) | short wash | stone above entry | flood stone | warm entry after dark |
