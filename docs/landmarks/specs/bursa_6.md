# Bursa nr 6, Okopowa 55A

## 1. Identity

The former municipal preschool on the Wola side of Muranów is now
a dormitory. The Okopowa wing has a rounded concave corner and a
higher southern range. The shorter northern arm and a low west link
turn the corner around an open yard. [City renovation record](https://szrm.pl/inwestycjebrkubaturowe/zakonczone/modernizacja-obiektu-bursy-nr-6-przy-ul-okopowej-55a-1542/)
and [operator photos](https://bursa6.edu.pl/oferta-ul-okopowa-55a).

## 2. Massing

Use the named 29-corner ring at Okopowa 55A and the low connector
measured in the northern LoD2 run. The south axis from (−3084.3, −1600.2)
is (−0.266, 0.964). The Okopowa wall steps sideways at the roof break
and follows the concave curve into the north lane. The west connector
stops at the Konarski school party wall. The dormitory ends at its own
south chamfer. Keep the centre court open.

3D check: refs/bursa_6/3dtiles/bursa_6_top.png 2026-12-01

The available 3D Tiles capture metadata dates to 2026-12-04.
Map survey used `python3 -I tools/massing_parts.py -3190,-1690,-3020,-1520 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| North corner and westward arm | Northern part of 61 × 29 m, 837 m² named outline, OSM 10.9 m. LoD2 north roof around 12–13 m with a high utility stack | Three residential levels at about 3.2 m and an exposed base. Dark grey flat deck bends around the concave Okopowa corner and turns west along the school lane | fixed: 12.0 m deck tracking the curved ring and its narrow side step |
| Southern Okopowa range | Southern part of the same outline. Separate LoD2 run about 13–14 m to the broad roof | Three main residential levels above a higher exposed base. Deck steps about a metre above north, with a chamfer at the far south end | fixed: 13.2 m dark grey deck and mapped south chamfer |
| Low west connector | No separate OSM ring. Northern LoD2 run includes a roughly 11 × 10 m lower rectangle to −3119, −1626 | Two rows of openings under a green-grey roof at the west tip of the northern arm | fixed: low 7.7 m link to the party wall |
| Roof stacks | Three tall groups on north LoD2 roof and one on the south run | Dark vents in groups with a taller bank near the west end and shallow banks along the street axis | match: sparse rooftop blocks, keeping the main decks continuous |
| South building and link at −3111, −1542 | 894 m² h 14.2 m, LoD2 roof at about 17 m. Its run includes the low piece immediately south of the dormitory | Taller pale civic block across the south seam with a grey link down from its roofline | not ours: south link is in the adjoining building's LoD2 run |
| Konarski school west and further north | West mass beyond the surveyed OSM ring and game map edge | Higher beige school ranges with a white inset plant deck, around a separate court. The football pitch is behind the north lane | not ours: separate school beyond the north connector |

## 3. Facade

The visible south Okopowa range reads from the south chamfer as
`[1,1,1,1,-0.4,1,1.45]`, with a broad north sash beside the roof
step and a narrow circulation bay between the groups. The visible
northern face reads `[1,1,1,1.15,1,1]` through the short preceding
segment. The curved turn takes `[1,1.2,1]`, one opening to each
facet. Along the north lane the taller arm reads from the curve as
`[1,1,1.15,1,1,1.15]`, followed by the link at `[1,1,-0.65,1,1]`.
Keep the narrower south chamfer to `[1,1]`. The tree covers the
junction of two northern groups in the east face view.

Three rows of four-light casements stand above the darker street
base. The low link has two rows and a small circulation strip.
Put the low warm entrance in the first south ground bay. The
stepped inner court has smaller simple panes over a warmer foot.

## 4. Roof

`bursa_6_top.png` shows a north slate-grey deck wrapping the corner,
a slightly higher charcoal-grey south deck and a small green-grey
deck on the west connector. Place three larger vents on the north
arm, five small groups along the street leg and one taller cap on
the southern deck close to the roof step. Keep the shallow falls
within the membrane profile and the open courtyard visible.

## 5. Colour and material

Use pale warm plaster `#d7cbb5`, terracotta-brown base and courtyard
accent `#a2816a` and white window frames `#f8f5ed`. Use M_STONE for
plaster and roof levels, M_PANE for muted grey-brown glass. The
north deck is `#747981`, south `#6a7078` and low link `#717e72`.
The city renovation photographs show the light finish. Older
Mapillary views under `refs/bursa_6/photos/` show a darker finish
and establish grade and bay spacing.

## 6. Ground

Preserve the north access lane between the dormitory and the pitch.
Keep the open inner yard and the Okopowa sidewalk clear. The small
entry group uses the shallow steps and the glass doors. Use a plain
`BURSA 6` plaque without the operator's emblem. Collision follows
the dormitory's solid perimeter and link.

## 7. Night and hours

Night check: no night photo (Okopowa address and operator searches showed daylight and interior images), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | main approach on the Okopowa range | warm cream | dusk to dawn | kit_lobby |
| stairwells | north link and south circulation slots | muted warm white | all night, dimmer after midnight | kit_stair_strip |

By day and in rain: The Okopowa plaster takes morning light and the yard wall picks up low western sun. Wet paving reflects the door and a few warm rooms.

## 8. Detail level and budget

L2 triangle budget 1700. Pre-build estimate 1548 triangles. Use the
top and surrounding obliques for the L and its deck levels, and the
four-sided day-through-night sheet when facades are built.

```sh
python3 -I tools/facade_budget.py casement_dressed:72 casement:48 panes:36 shade:12 canopy:1 stair_strip:2:3 --base=270 --budget=1700
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| corner | curved L prism with flat roof | 29 m north range, 12.0 m high | Okopowa and north lane | M_STONE warm plaster and slate-grey roof | Concave corner and west return |
| south | chamfered prism | 31.5 m long, 13.2 m high | Okopowa south of the roof step | M_STONE warm plaster and charcoal roof | Higher range ends on its own angled wall |
| link | low tapered prism | about 11 × 10 × 7.7 m | west end of the north arm | M_STONE plaster and green-grey deck | Two-storey bridge to the party wall |
| exhaust | rectangular banks | 0.5–1.8 m tall | staggered over both upper decks | M_STONE grey roof metal | Roof skyline above the curve |
| rooms | kit_casements, kit_rhythm and kit_panes | three rows plus two in low link | street, lane and court | M_STONE white frames and M_PANE | Punched windows over an exposed base |
| entry | kit_canopy, kit_lobby and kit_stair_strip | one lobby and two stair groups | Okopowa entry, north link and south range | M_STONE, M_PAVILION and M_PANE | Warm low entrance and narrow circulation lights |
