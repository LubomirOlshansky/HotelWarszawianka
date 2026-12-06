# Centrum Giełdowe, Książęca 4

## 1. Identity

Finished in 2000 to designs by Stanisław Fiszer and Andrzej M.
Chołdzyński, the exchange has a rectangular main block at the edge
of the park, a lower west entrance wing and a deep central atrium.
Pale stone pilasters flank dark horizontal glazing, with slanted
green-grey glazing around the high crown.
[Project credits and photographs](https://archinea.pl/centrum-gieldowe-w-warszawie-amc-andrzej-m-choldzynski/).

## 2. Massing

3D check: refs/centrum_gieldowe/3dtiles/centrum_gieldowe_top.png 2026-12-01

The survey uses `python3 -I tools/massing_parts.py -101,373,-10,490 --heights`.
The supplied reference manifest dates the actual captures 2026-12-04.
Start at (−62.2, 386.2), with the north front along (0.974, −0.227)
and the park front running perpendicular toward Książęca. The named
outline includes the southwest wing. Two LoD2 bounds centres (−39.60,
402.04 and −41.60, 432.41) fall within it. Use a horizontal roof datum
above the lower park grade. The high street entry exposes fewer levels.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main rectangular envelope | Named 69-vertex outline, 65 × 60 m envelope including the southwest wing, tagged 27.4 m. LoD2 areas at about 37 and 40 m | 37 × 58 m main bar. Tall base, five lower office rows and a two-row glazed cap at the south, about 8 × 3.7 m above the street, with more base exposed toward the park | fixed: a two-tone mass under a sloping glazed belt, with a 34.3 m roof from the lower grade |
| Southwest entrance wing | Same outline, LoD2 around 34 m in the southwest | Shorter 23 m wide rectangular wing, three dark bands under a squat two-row top. Flat roof and its own plant, lower than the main building | fixed: use a separate volume with a 29.4 m roof |
| Atrium light roof | LoD2 low band about 18 m over 358 m² in the middle | Long recessed dark blue-grey rectangle with a shallow ridge and high inner walls | match |
| Main roof plant and enclosures | Upper LoD2 band near 40 m. No separate OSM outline | Pale flat covers north and south and raised enclosures marching down each long side, with two darker fan banks on the park side | fixed: grouped grey masses plus two darker banks inside the outer rim |
| Tenement at −83, 434 | h 24.1 m, LoD2 29–31 m, 572 m² | Pale sloping roof and historic stone across the west boundary of the lower wing | not ours: Książęca 6, its own street frontage |
| Rear tenement range at −90, 409 | h 17.5 m, LoD2 bands 23–28 m | Long rear courtyard walls and pitched roofs just west of the exchange | not ours: the existing row behind Książęca |
| Long west part at −95, 387 | h 17.5 m, OSM only, 871 m² | Modern rounded rear block next to the courtyard row | not ours: the site to the northwest |
| West elevated strip at −99, 386 | h 17.5 m, mh 6.6 m, OSM only, 213 m² | Narrow edge on the same modern rear block | not ours: its projected cladding |
| Part at −63, 402 | h 4.3 m, LoD2 one low roof, 58 m² | Low box in the west-side yard | not ours: beyond the exchange wall |
| Part at −63, 379 | h 4.3 m, OSM only, 2 m² | Small site detail by the northwest corner | not ours: north of the named outline |
| Part at −81, 379 | h 4.3 m, OSM only, 2 m² | Small site detail behind the north row | not ours: beyond the exchange site |
| Part at −97, 383 | h 4.3 m, OSM only, 2 m² | Small detail at the modern west neighbour | not ours: beyond the exchange site |
| Ethos at −68, 487 | Named 63-vertex outline, LoD2 13–28 m in survey | Pale podium and upper office bands on the far side of the street | not ours: already modeled as Ethos |
| Part at −19, 473 | h 17.5 m, LoD2 20–21 m | Independent low range across Książęca beside Ethos | not ours: beyond the street |
| Part at −33, 481 | h 4.3 m, OSM only, 55 m² | Low volume beyond the street, on the Ethos side | not ours: beyond the street |
| Modern rear office and Dom Partii beyond the survey | Separate footprints north and northwest | Rounded roof and glass office beyond the tenement roofs, with the much larger stone courtyard block behind | not ours: north of the exchange |

## 3. Facade

Use the drive-by Mapillary views and the square-on 3D faces. On the
main south front the crown has five tall groups
`[1.1,1,1,1,1.1]`. Each lower row is grouped as
`[1.1,1,1,1,1.1]` with about five small mullioned lights per group.
The park side has seven groups `[1,1,1.2,1.2,1.2,1,1]`, with 38
narrow lights to a middle row. The north return carries six groups
`[1,1,1.2,1.2,1,1]`, with wider lower openings toward the grade drop.
On the lower Książęca wing, four broad crown units `[1,1,1,1]` stand over
three ribbons of about fourteen smaller lights. Along the western
courtyard use shorter glazed runs with broad blind end panels,
`[-1.5,1,1,1,1,-1.5]`. Use `kit_rhythm` to place the main groups,
`kit_ribbon` for the lower runs, `kit_curtain` and `kit_lesenes` for
the upper belt, and shade where the floors step back. There are no
balcony stacks. The street base has glazed doors between tall pale piers.

## 4. Roof

Read `refs/centrum_gieldowe/3dtiles/centrum_gieldowe_top.png`.
A thin grey rim encloses a charcoal roof deck and a deep oblong
blue-black skylight about 14 × 31 m. Put a very low ridge over the
atrium roof. Keep the flat plant blocks around its edges: two to the
west, two dark banks on the park side, and lighter north and south
roof enclosures. The wing has an independent, lower flat lid with
one grouped plant enclosure.

## 5. Colour and material

Cool light grey stone `#bcbab0`, blue-green crown accent `#668785`,
and graphite frames `#313a3c`. Give the lower ribbons a slate glass
tone and the flat decks `#555961`. The atrium glazing reads almost navy
from above. Use M_STONE for the massing, M_PANE for vision glass and
M_PAVILION for lobby glass.

## 6. Ground

The park falls away toward the eastern end of Książęca. Join the shell
to the grade and set the street base against it. Keep the sidewalk and
park access clear of collisions beyond the walls. The glazed entries
sit behind two canopy spans. The ticker reads MARKET 4.

## 7. Night and hours

Night check: no night photo (exterior searches and the available street night frames did not clearly resolve the exchange lighting), family default

Family: office tower, neon and letters

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | tall Książęca entrance below the main body | warm white | dusk to dawn | kit_lobby |
| screen | narrow ticker above the entrance wing doors | amber-green | dusk to 01:00 | kit_letters with M_LAMP for static text, timed ticker strip for motion and cutoff |

By day and in rain: The Książęca stone goes warm in low sun and the
green-grey crown reflects the sky. The entry and ticker catch in wet
paving, with the rows thinning late.

## 8. Detail level and budget

L2 triangle budget 2750. Pre-build estimate 2482, including 570 for
the massing and roof volumes. Compare top and orbits in phase 1. The
facade and its dusk and night close-ups are the phase 2 look gate.

```sh
python3 -I tools/facade_budget.py ribbon:5:25 ribbon:10:38 ribbon:3:14 curtain:1:114 curtain:1:32 panes:95 lesenes:1:55 shade:16 canopy:2 letters:1:45 --base=570 --budget=2750
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| main | rectangular prism and tapered cap | about 37 × 58 m, 34.3 m roof | park edge | M_STONE grey stone and blue-green accent | Tall horizontal frame, slant at crown |
| wing | stepped flat prism | about 23 × 24 m, 29.4 m roof | southwest corner | M_STONE and M_PANE | Shorter glass wing beside the street |
| atrium | deep roof well and low glazed ridge | about 14 × 31 m, roof near 16 m | centre of main deck | M_STONE blue-grey massing | Long dark opening visible from above |
| plant | grouped flat prisms | 1–3 m high | on north and south decks, long sides and wing | M_STONE grey | Rectangular roof enclosures |
| street | ribbons, curtain panels and piers | five main rows and two at the crown | Książęca and the park edge | M_PANE and M_STONE | Pale slab lines and green-grey top |
| lobby | lit glass under the canopy | one tall street level | Książęca doors | M_PAVILION | Warm entrance below the office rows |
| ticker | thin text strip | across the entrance center bays | Książęca wing | M_LAMP amber-green | Invented exchange text |
