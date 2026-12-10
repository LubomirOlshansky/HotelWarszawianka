# Wydział Neofilologii, Oboźna 8

## 1. Identity

Use the former Faculty of Modern Languages in Dom Kupców, the Tekla Rapacka
house at Oboźna 8. Its long cream wall descends with the street. Three
plastered levels sit under a long terracotta attic crowded with
green-grey dormers. Two small offsets interrupt the street wall and its
eaves. The mapped name and the inventory identify this building. The
faculty's current address is Dobra 55. [Heritage register](https://zabytek.pl/pl/obiekty/g-60364),
[UW faculty](https://neofilologia.uw.edu.pl/siedziba/).

## 2. Massing

3D check: refs/neofilologii/3dtiles/neofilologii_top.png 2026-12-01

The line uses the queue reference date. The source set was rendered live on
2026-12-04. The baseline is `python3 -I tools/massing_parts.py -374,-631,-221,-514 --heights`.
Use the named ring and its 63 m ridge axis from (−327.9, −564.9) ENE.
The terrain at the Oboźna ends falls from about 8.6 to 5.8 m in game
coordinates. Three visible teaching levels give 11.1 m before the attic.
Use level eaves 11.8 m above the lowest footprint grade and a ridge close
to 17.9 m above that datum. Carry the front depths of about 11.8, 12.5
and 10.2 m through the walls and eaves at 18 and 47 m along the range.
The LoD2 run's absolute y range is 4.75–23.96 m. The height summary's
negative bands use a roof vertex as their local ground where the mesh has
no sampled foot, so the absolute run and the visible rows guide the height.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Oboźna 8, main wing at −299, −569 | Named 18-point shell, 63 × 13 m, 734 m², h 10.9 m | Three plaster levels under a hipped red attic, a long north eave and a broad centre toward the street | fixed: use a 11.8 m eave, terracotta hip and three street depths |
| Downhill east shoulder | Last 16 m of same outline, roughly 2.2 m shallower on Oboźna | Narrower east end under the same roof ridge with a visible break on the south slope | fixed: keep the step through the eave and tie the hip to the ridge |
| Western street shoulder | First 18 m of named outline, roughly 0.6 m shallower than the centre | Small eave jog halfway through the uphill window run | match: preserve the shallow west jog |
| Attic | Same single LoD2 run | Long orange-red hip with a narrow ridge, grey-green dormers on both long slopes and short pale vents | fixed: give the roof its full 6.1 m rise and add the dormer rows and pale stacks |
| Apartments near −261, −542 | h 24.1 m, LoD2 roof 23–28 m, 62 × 27 m | Higher rounded-corner building across Oboźna with a grey roof and raised plant | not ours: separate Oboźna apartments |
| Collegium Iuridicum III at −248, −601 | h 14.2 m, LoD2 14–16 m, 31 × 10 m | Lower red hip downhill across an open break | not ours: Oboźna 6 and its photo front |
| Unnamed part at −365, −518 | h 14.2 m, LoD2 17–19 m, 78 × 49 m | Separate roof range across the street and southwest of the survey centre, partly out of shot | not ours: opposite-side block |
| Wydział Archeologii UW at −277, −618 | h 10.9 m, LoD2 17–19 m, 56 × 22 m | Broad grey roof behind Oboźna 8, with pale wall bands and a distinct yard gap | not ours: Szkoła Główna keeps its campus model |
| Wydział Historii UW at −366, −610 | h 10.9 m, LoD2 17–19 m, 68 × 15 m | Grey-roofed wing along the west edge of the campus parking court | not ours: Gmach Pomuzealny keeps its campus model |
| Guardhouse at −222, −612 | h 4.3 m, 11 m², OSM only | Small separate entry feature beyond Oboźna 6 | not ours: east edge of the survey |
| Outbuilding at −335, −573 | h 4.3 m, 81 m², OSM only | Low structure under trees beyond the west hip, partly obscured | not ours: separated from the street wing |
| Part at −368, −593 | h 4.3 m, 11 m², LoD2 | Tiny bridge or passage feature at the campus edge | not ours: across the west yard |
| Part at −370, −560 | h 4.3 m, 34 m², OSM only | Low separate structure near the uphill property, partly obscured | not ours: outside Oboźna 8 |
| Uphill red roof across the lane | Outside the survey box on its west side | Independent steep terracotta roof with its own gable under trees | not ours: separate Oboźna frontage |

## 3. Facade

On Oboźna, read the upper windows in three groups W to E, five, eight and
four. Start with `kit_rhythm` groups `[1, 1, 1, 1, 1]`,
`[1, 1, 1, 1, 1, 1, 1, 1]` and `[1, 1, 1, 1]` in the spans
separated by the small steps. A July panorama and the August street
sequence show a scored lower storey, a darker foot and paired light
casements above the dressed lower heads. Use taller sashes in the
principal row and smaller heads above. The end faces use two bays
each. The sheltered campus side uses a plain pane grid. The street
gate and its shallow iron balcony sit in the middle run. Tree cover
limits the reading of the secondary ground openings.

## 4. Roof

The top and south orbit show an orange-red clay hip with two eave jogs
on the street side. The north slope reads darker in shade. The street
slope carries three runs of approximately five, seven and four
small green-grey hipped dormers. A similar long row faces the campus.
Four pale stacks break the ridge above the glazed dormers.

## 5. Colour and material

Use pale warm grey plaster `#dad4c5` (M_STONE), a grey-brown foot
`#8d8272` as the accent, and white sash `#f7f7ef` (M_STONE around
M_PANE). Tiled slopes use `#ba694e` (M_STONE), and the dormer caps
are muted grey-green `#747b6d`.

## 6. Ground

The pavement falls toward Oboźna 6. Carry a solid plinth into the grade
and keep the existing lane and the campus-side parking court clear.
If an identification plate is placed in Phase 2, use the plain text
`Języki świata / World languages` in place of university branding.

## 7. Night and hours

Night check: refs/neofilologii/night/neofilologii_night_1.jpg 2026-07-07

Family: office tower

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | The twilight panorama shows street lamps and a few lit panes, with no discernible architectural lighting on this frontage. Use the profile alone. |

By day and in rain: Low sun warms the uphill end and terracotta slope. The street glass mirrors the sky, and wet paving picks up the amber street lamps and the occasional lit pane.

## 8. Detail level and budget

L2 triangle budget 1900. The pre-build estimate is 1722, including
allowance for the main shell, roof and dormer bodies. Compare model top
first, then the eight low orbits. Phase 1 builds massing only.

```sh
python3 -I tools/facade_budget.py casement_dressed:63 panes:54 shade:12 gateway:3 chimney:4 --base=750 --budget=1900
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | long stepped prism | 63 × 10–13 m, eave 11.8 m from the lower grade | parallel to Oboźna | M_STONE pale plaster | Long frontage on slope |
| hip | four pitched slopes and two eave jogs | ridge 17.9 m above low grade | along the body | M_STONE terracotta | Long red attic |
| dormers | grouped small hipped caps and casements | approximately 1 m wide | two main roof slopes | M_STONE and M_PANE | Small grey-green attic openings |
| street | dressed casements and shallow shade courses | three wall levels with 17 principal axes | Oboźna | M_STONE and M_PANE | Pale sashes and scored lower storey |
| ends and rear | light sashes and simple rear panes | two axes each end and about 18 rear | campus and both ends | M_STONE and M_PANE | Plain window rhythm off the street |
| entry | dark inset door and muted plinth | typical 1.5–2 m doorway | ground level | M_STONE | Stone foot follows the grade |
