# Bursa Salezjańska

## 1. Identity

The dormitory at Wiślana 6 in Powiśle occupies the former Salesian printing school. The cream block has four storeys on Gęsta, a three-storey front and long roof terrace on Wiślana, and a deep rectangular court within the stepped roof. Square window reveals, decorated ground-floor grilles and a recessed brown gate distinguish the street fronts. [Bursa Salezjańska](https://bursa.salezjanie.waw.pl/), [Fundacja Warszawa 1939](https://www.warszawa1939.pl/obiekt/siemca-6)

## 2. Massing

3D check: refs/bursa_salezjanska/3dtiles/bursa_salezjanska_top.png 2026-12-01

The local views were recovered on 2026-12-04. The map survey used `python3 -I tools/massing_parts.py -188,-961,-29,-834 --heights`. Use the named Wiślana 6 outline at (−117, −896) as the replacement zone. From its southwest corner (−126.8, −874.6), take u east-northeast along Wiślana (0.890, −0.455) and negative v inward. Align the 36.2 × 30.1 m envelope with Wiślana and Gęsta. School proportions give four × 3.7 m and three × 3.7 m. The model uses 14.5 m and 10.8 m deck heights to fit the visible one-floor step.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Bursa main outline and high U (−117, −896) | Named seven-corner outline, 36 × 30 m, 1,082 m², OSM 10.9 m. No dedicated LoD2 run | Gęsta range and two returns carry four full window rows. The dark slate-grey decks run continuously around three sides and end 6.6 m behind the Wiślana curb face | fixed: build the three high ranges as a 14.5 m U with a low pale roof edge |
| Wiślana range | Same outline and 10.9 m tag | Three storeys, 36 m wide, under a long dark flat deck with iron railing, one storey below the U | match: use 10.8 m for the continuous 6.6 m-deep lower strip |
| Interior court | Included as solid area in the named ring | Open rectangular well with punched cream walls. The top view shows a silvery low cover over the back portion and a dark open area toward the low range | fixed: cut a 13.9 × 15.1 m void and retain the small low court cover |
| Main roof access and vents | Unmapped as parts | One cream rectangular house near the Gęsta end of the west wing, with a dark lid, and several pale vent groups over the U. Two slender antenna arrays break the skyline in the street photos | fixed: add the roof access box and group the vents. Reserve the thin antenna arrays for phase 2 |
| West-side light canopy | Unmapped | A low silver-grey roof at the base of the west return, visible in the gap from the south and northwest. Gęsta separately shows a dark parking ramp canopy farther back in the gap | fixed: include the short light canopy against the Bursa. Leave the ramp with the adjacent property |
| Wiślana 4 gate range (−94, −898) | Separate 13 × 6 m, 82 m² outline, h 4.3 m and LoD2 roof around 4 m | One-storey cream range with a dark shallow roof and its own No. 4 gate, flush against Wiślana 6 | not ours: keep its OSM and LoD2 geometry outside the replacement zone |
| Wiślana 8 (−153, −882) | 22 × 21 m, 444 m², h 17.5 m. LoD2 roof bands around 13 and 16 m | Separate taller block with a light grey deck, terrace, green patch and round roof structure | not ours: keep its existing city geometry across the gap |
| Opposite Wiślana (−115, −837) | 23 × 14 m, 306 m², OSM h 14.2 m | Detached narrow block with a brown-grey roof in the open plot across Wiślana | not ours: across the street |
| Dobra end block (−30, −933) | 41 × 31 m, 709 m², h 20.8 m. LoD2 roof groups around 11, 23 and 26 m | Taller buff block behind the trees at the far end, with stepped pale flat roofs | not ours: separate Dobra property |
| Dobra edge outline (−52, −923) | 17 × 8 m, 129 m², h 14.2 m. Height raster lacks a usable wall base | Tree-obscured return at the Dobra end of the block | not ours: outside Wiślana 6 |
| Dobra edge junction (−57, −924) | 3 × 2 m, 6 m², h 10.9 m | Small joint by the tree-obscured return, without a clean separate skyline in the orbits | not ours: part of the Dobra cluster |
| Dobra outbuilding (−32, −925) | 10 × 6 m, 50 m², h 4.3 m, LoD2 about 3 m | Low part within the Dobra cluster, screened by trees in several views | not ours: separate from the Bursa |
| Wiślana garden outbuilding (−58, −916) | 12 × 4 m, 46 m², h 4.3 m. Separate LoD2 run | Low roof in the trees short of the Dobra corner | not ours: separate garden structure |
| Gęsta garden outbuilding (−68, −933) | 10 × 4 m, 37 m², OSM h 4.3 m | Low mapped part in the north tree belt. Individual edges are obscured | not ours: east of the Bursa's return |

## 3. Facade

Use shallow square reveals, white cross sashes and short sills in `kit_casements` with `Bars.CROSS` on the street fronts. Horizontal joints and taller barred openings differentiate the ground floor. The high wings have a narrow shade line below the pale roof edge. The lower Wiślana terrace has an open dark iron guard.

- **Wiślana**, west to east. Use `kit_rhythm` `[1.10, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0.95]` for the two upper rows. At the ground use two tall barred windows, a narrow pedestrian door and a wider square carriage gate in the western third, then small barred openings flanking the longer bank of low windows. Use `kit_gateway` with `arched = false` for the brown gate and `kit_shade` under its head and the terrace edge. A narrow dark rail closes the terrace along the street and the two short returns.
- **Gęsta**, east to west. Use `kit_rhythm` `[0.9, 1, 1, 1, 1, -0.65, 1, 1, 1, 1, 1, 1, 1, 1, 1.10]` for three upper rows, with a wider blind panel near the east end. Tall barred windows run along the foot. Ground joints stop where the grille groups start.
- **West return**, Gęsta to Wiślana. Use `[1.0, 1, 1, 1, 1, 1, 1, 1, 1, -0.9, 1.35]`. The top row stops at the ninth opening where the roof falls to the terrace. The two rows below extend to the tenth. Slim mullions and a framed ground row distinguish the courtyard-side return.
- **East return**, Wiślana to Gęsta. Use the provisional `[0.85, 1, -0.5, 1, 1, 1, 1, 1, 1, 1]` for the lower two rows. The first bay is under the low terrace and the part nearest Wiślana 4 is screened. Use bare casements here and regular simple panes on the courtyard walls. The tree-obscured ends are open for review.

## 4. Roof

`refs/bursa_salezjanska/3dtiles/bursa_salezjanska_top.png` shows a shallow U-shaped membrane roof with minor falls, a straight lower terrace, and the deep gap of the court between them. Read the primary roof planes as flat at driving scale, edged by 0.38 m of pale coping along the high U. Place a cream 4 × 3.5 m roof house near u 8, v −25, rising about 2 m. Group 10 small pale stacks and two larger banks along the three high wings. The low cover in the court reads as a pale grey shed below the surrounding upper walls. Keep the uncovered part of the court open to the sky over dark paving.

## 5. Colour and material

- Use warm cream plaster `#d7ccba` in `M_STONE` for the wall. The court is slightly warmer.
- Use charcoal-brown iron `#535049` as the accent on the terrace and ground rails.
- Use chalk white frames `#f9f6ee` with muted grey-blue glazing in `M_PANE`.
- Use slate grey `#606474` on the U, a darker charcoal `#555864` on the low terrace, pale coping `#dbd8d0` and silver-grey `#969fa3` for the small court and west covers. Roof planes use `M_STONE`.

## 6. Ground

Run collision along the paved street footprint, including the two ends at the clear paved gaps. Leave the separate Wiślana 4 gate and Wiślana 8 driveway approach. Set the brown carriage gate slightly back from the Wiślana wall and keep the pavement level with the approach. For any added identification use generic bilingual wording, `BURSA / STUDENT HOUSE`, with plain lettering and no seal. Street references are in `refs/bursa_salezjanska/photos/`, including the two Wiślana angles and the Gęsta corner. [Wiślana west](https://fotopolska.eu/808824,foto.html), [Wiślana east](https://fotopolska.eu/808825,foto.html), [Gęsta](https://fotopolska.eu/1761477,foto.html)

## 7. Night and hours

Night check: no night photo (name, address and illumination searches found daylight exteriors), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Small glazed panel within the recessed Wiślana passage | warm cream | dusk to dawn | `kit_lobby` |
| stairwells | Small landing panes at the west end of the inner Gęsta range | subdued amber | all night | `kit_crown_band` in `M_PAVILION` on each landing |

By day and in rain: Low sun picks up the Wiślana cream wall and the west return. White casements frame muted sky reflections. At night the entrance leaves a small warm reflection on the wet pavement. Sparse warm rooms fade through the night. In phase 2 set `kit_night("flats_warm")` beside `kit_flat(0.0)` so individual dorm rooms can go dark independently.

## 8. Detail level and budget

L2 triangle budget 2420. The pre-build estimate is 2191 triangles. The base allowance includes the shell, roof edges, rail, cover volumes, gate glass, antenna and simple grilles. Phase 1 uses the turntable and reference compare. Phase 2 uses the driving closeups by day, dusk, night and dead of night.

```sh
python3 -I tools/facade_budget.py casement_dressed:99 casement:44 panes:68 gateway:1 shade:10 lesenes:1:36 chimney:12 --base=355 --budget=2420
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | continuous low outer walls and U-shaped upper storey | 36.2 × 30.1 m, 14.5 m high | named Wiślana 6 footprint | `M_STONE` cream | Three tall wings facing Gęsta and the side gaps |
| terrace | low flat strip | 36.2 × 6.6 m at 10.8 m | Wiślana face | `M_STONE` charcoal membrane | Three-storey entrance front and straight terrace |
| court | rectangular void with low roof section | 13.9 × 15.1 m with a low cover across part | between high wings and terrace | `M_STONE` cream and grey | Deep open court seen from above |
| roof_plant | access box and grouped vents | 4 × 3.5 m main housing, smaller vents below 0.8 m | higher west, north and east roofs | `M_STONE` cream and slate grey | Distinct roof house over the west wing |
| west_cover | small shallow canopy volume | about 2.4 × 5.6 m | base of west return | `M_STONE` silver-grey | Light roof in the west gap |
| upper_bays | `kit_casements` with cross bars | about 1.3 × 1.7 m (smaller in court) | Wiślana, Gęsta, both returns and court | `M_PANE` and white frame | Repeated square-headed reveals |
| base | `kit_gateway`, barred windows and shade | gate about 2.9 × 3.0 m | western third and foot of Wiślana, grilles on Gęsta | `M_STONE`, `M_PANE`, `M_PAVILION` | Brown square gate and barred ground floor |
| guard | open uprights and rails using `kit_lesenes` and `kit_shade` | about 1.0 m tall | outer edge of Wiślana terrace and both short returns | `M_STONE` dark iron | Pencil-thin rail along the street roof |
