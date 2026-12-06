# Rezydencja Warecka

## 1. Identity

The apartment and office building at Baczyńskiego 1 is a compact cream
block with an entrance court, shallow bowed window stacks, stepped
terraces and a pale flat upper roof. It shares a queue row with
[Kamienica Lilpopów](lilpopow_warecka.md), which is at the Chmielna junction
roughly 240 m away. [Building photographs and terrace description](https://www.woodlark.pl/index.php/oferta-biur/item/2565-rezydencja-warecka)

## 2. Massing

3D check: refs/lilpopow_warecka/warecka/3dtiles/rezydencja_warecka_top.png 2026-12-05

Survey with `python3 -I tools/massing_parts.py -622,-114,-510,8 --heights`.
Use the named outline only. Its replacement zone owns the LoD2 run with
bounds centre (−574.26, −47.42). The block to the north with the large
central roof light and the south block with the deep green court have
separate outlines.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Rezydencja Warecka at −575, −53 | Named octagon, 30 × 23 m, 661 m², height tag 27.4 m | Cream rectangular block with eight main levels plus a recessed upper level, a dark terrace across the south and lower offsets at the entry | fixed: split the 30 × 23 m footprint into podium, main block and ninth level |
| Low entrance podium and south terrace | LoD2 5 m over 178 m² and 8 m over 72 m² | Nearly full-width dark strip below the tall south front. Ground and balcony level form a shallow perimeter step | fixed: 6.4 m podium with an exposed southern deck |
| Apartment and office block | LoD2 26 m band under the upper roof | Eight visible levels in the exposed return including the ground base (8 × 3.2 m), with the side terrace cut in and the southwest front set back from the podium | fixed: 25.6 m main body, with two small plan breaks on the south and east |
| Ninth level and service housings | LoD2 29 m band covers 305 m² | Broad beige-grey flat roof, inset glazing on the raised level and a stepped cluster along the northeast roof edge | match: roof at 28.8 m with two grey service groups up to about 30 m |
| −547, −85 | 618 m², tag 37.3 m, LoD2 29–35 m | Tall flat-roofed residential range at the east side of the north block, over a stepped base | not ours: older residential range |
| Restaura Górskiego | 1716 m², tag 27.4 m, LoD2 22–26 m | Large separate block to the south with a deep green court and setbacks toward the west | not ours: existing `restaura_gorskiego` landmark |
| −599, −67 | 308 m², tag 27.4 m, LoD2 24–26 m | Narrow range beside the tall west block, across the driveway | not ours: western range |
| −591, −83 | 657 m², tag 24.1 m, LoD2 26–30 m | The pale western side of the north court, with a dark flat top | not ours: north courtyard block |
| −565, −86 | 743 m², tag 17.5 m, LoD2 29–30 m | Roof and wings around the large glazed top north of the residence | not ours: the north courtyard's other range |
| −555, −62 | 18 m², tag 4.3 m | Tiny patio footprint in the north-east lane, indistinct in the tree shade | not ours: outside the named boundary |
| −557, −61 | 16 m², tag 4.3 m | Next tiny patio footprint in the same shaded lane | not ours: outside the named boundary |
| −560, −60 | 18 m², tag 4.3 m | Innermost of the three small mapped patio parts by the neighbouring wall | not ours: outside the named boundary |

## 3. Facade

On the terrace front use the three paired vertical groups and the blind
margin seen in the oblique views, with `kit_rhythm` weights
`[1, 1.25, 1, 1.25, 1, 1.25, -0.55]`. On the exposed Baczyńskiego return
use `[1.1, 1, -0.7, 1.25, 1]`, with a blind panel by the terrace recess
and the balcony stacks towards the ends. Recheck the joints hidden by
the neighbouring street block before placing frames. Use dressed
casements with a mullion, `kit_loggia` in the recessed axes and
`kit_balcony_run` with dark thin rails on projecting slabs. Use bare
panes on the yard face. Keep the ground level stone and recessed glass
visually separate from the cream upper floors.

## 4. Roof

The top view shows the broad pale flat deck framed by a rusty terrace
strip along the south lip, a smaller east terrace and a narrow roof
service cluster towards the northeast. Preserve the wide unbroken deck.
A shallow shaft near the west edge sits below the northeast services.

## 5. Colour and material

Use cream limestone `#d4c8b1` (M_STONE), by contrast with muted terracotta
terrace flooring `#8f6759` and charcoal-bronze frames `#4f5550`. Use soft
blue-grey window glass `#68757b` (M_PANE) and neutral grey membrane
`#a2a09a` (M_STONE).

## 6. Ground

The building rises from the recessed Baczyńskiego approach. Use a
solid shell perimeter and a clear pedestrian approach to the entry
and garage threshold. The public lane between this block and Restaura
Górskiego remains open.

## 7. Night and hours

Night check: no night photo (street and listing photographs show daylight or overcast street views), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed entrance off Baczyńskiego | warm cream | dusk to dawn | kit_lobby |
| stairwells | inset end axis next to the terrace | soft neutral white | evenings, fewer panes late | kit_stair_strip with flats_warm |

By day and in rain: Low sun catches the cream ledges at the south terrace. Street-facing panes reflect the pale sky. Wet paving picks up the compact warm pool from the entrance.

## 8. Detail level and budget

L2 triangle budget 1800. The pre-build estimate is 1634, including
300 for the mass and the allowance for plant and entrance details.
Use the top-first reference comparison in Phase 1 and a facade sheet
with the hours rows during detailing.

```sh
python3 -I tools/facade_budget.py casement_dressed:66 balcony_run:16 loggia:8 panes:30 shopfront:3 shade:8 lesenes:2:9 --base=300 --budget=1800
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| podium | shallow polygonal prism | 30 × 23 m outer limit, 6.4 m tall | ground and entrance terrace | M_STONE cream with charcoal deck | Low terrace along the south |
| block | stepped prism | to 25.6 m | behind south terrace | M_STONE cream limestone | Eight-level upper block |
| attic | inset flat prism | to 28.8 m | inset behind terracotta ledges | M_STONE cream and grey | Recessed ninth level |
| plant | paired shallow housings | up to 30 m | west shaft and northeast cluster | M_STONE grey metal | Roofline offsets |
| bays | kit_casements, kit_loggia and kit_balcony_run | grouped punched windows | courtyard and street elevations | M_PANE and M_STONE | Repeated small balconies and pale piers |
| entry | kit_shopfront and kit_lobby | one ground-floor group | Baczyńskiego approach | M_PAVILION and M_STONE | Recessed glass beneath upper floors |
