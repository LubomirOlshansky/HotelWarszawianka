# Centrum Handlowe Arkada

## 1. Identity

The shopping centre at Solec 81B occupies the arch bays of the Poniatowski
viaduct between Kruczkowskiego and Solec. Green steel closures with dark
glass sit between the concrete ribs, with a taller central panel where
an arch rises above the shop level. The avenue and tram tracks pass
overhead. [Road authority construction report, p. 29](https://zdm.waw.pl/wp-content/uploads/2018/07/2014-09-05_DZP_72_PN_68_14_01_Poniatowski___Projekt_budowlany.pdf#page=29)

## 2. Massing

3D check: refs/arkada/3dtiles/arkada_top.png 2026-12-01

The dated survey path above identifies the requested reference. The local
capture used here was regenerated on 2026-12-05. Survey with
`python3 -I tools/massing_parts.py 487,-91,682,48 --heights`. The named
outline takes the envelope of the retail installation. Its LoD2 run is
centred at (577.69, −19.37). The bridge's concrete structure, deck and
street traffic remain with the city bridge system.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Arkada at 577, −19 | Named 159 × 23 m strip, tag 7.6 m, LoD2 14 m across the bulk of the run | The deck covers it top-down. The side views show one retail level and its partial mezzanine inside repeated concrete arches | fixed: replace the generic mapped shell with retail bays bounded by the piers |
| West-end shop enclosure | West end of the same map polygon | Green steel fills the first opening after the west gate pier. Its top rises behind the concrete rib | fixed: shorten this bay at the west portal |
| Repeated central closures | Inside the same map polygon | Ground shop level and upper infill read as a low slab with a shallow arched crown in each bay. Gaps are the bridge piers | fixed: restore the pier intervals and set the green surfaces behind the arch faces |
| Solec-side termination | East end of the same polygon | Final enclosed arch finishes before the open road crossing and its tall stone portal | fixed: end the closures at the inner face of the gate pier |
| Viaduct deck and arch ribs | Separate road, tram and bridge support data. The 14 m LoD2 band reads the deck level | Shallow pitched roadway with tracks and a continuous parapet. The concrete ribs and gates are seen on both sides | not ours: the existing viaduct, including the exposed road deck |
| 489, −4 | 33 m², tag 10.9 m | Small masonry pier building at the west crossing, north side | not ours: viaduct support |
| 498, 22 | 38 m², tag 10.9 m, adjacent LoD2 roof near 19 m | Masonry pier building across the deck from its north twin | not ours: viaduct support |
| 656, −59 | 37 m², tag 4.0 m | North gate at the Solec end | not ours: viaduct support |
| 664, −34 | 35 m², tag 4.0 m | South gate at the Solec end | not ours: viaduct support |
| 595, −85 | 659 m², LoD2 31–33 m | Long rose-coloured flat-roofed housing slab north of the arcade | not ours: independent flats |
| 533, −57 | 1454 m², LoD2 23–25 m | Pale urban range and grey court roofs north of the deck, next to the brick-and-glass office | not ours: north street block |
| 543, −74 | 633 m², LoD2 23–25 m | Grey back range on the rail side of the north block | not ours: north court return |
| 621, −77 | 257 m², tag 4.3 m, ground-level LoD2 | Low flat-edged apron beside the pink slab and the approach to Solec | not ours: detached pavement or low service part |
| 587, 21 | 632 m², LoD2 28–30 m | Taller white return with flat roof east of the trees on the south side | not ours: south housing block |
| 594, 43 | 580 m², LoD2 26–28 m | Pale rear return along the same south court, with flat roof | not ours: south housing block |
| 636, 2 | 992 m², LoD2 22–29 m | Long stepped cream range along the south road, with grey roof | not ours: south street frontage |
| 662, 27 | 816 m², LoD2 terraces between 7 and 21 m | Stepped low terraces and pale block southeast of the arcade | not ours: separate courtyard buildings |
| Curved red brick and glass office | LoD2 centre at 491, −54 | Curved dark glass, brick wings and grey roof to the northwest | not ours: office next to the Kruczkowskiego sector |

## 3. Facade

The retail rhythm follows the arches. A negative bay in the sequence
marks a bridge pier. From Kruczkowskiego toward Solec, the south front
uses `[1, -0.18, 1, -0.18, 1, -0.18, 1, -0.18, 1, -0.18, 1, -0.18, 1, -0.18, 1, -0.18, 1]`.
The north has the same structural divisions. Within each opening start
with `[1, 1, 1.4, 1]` on the shop-heavy south face. On the shaded north
face use `[1, -0.75, 1]` for solid intervals between smaller interfaces.
Use `kit_shopfront`, `kit_curtain`, `kit_lesenes` and `kit_shade` with the
existing rib continuing across the top. Short end faces are blind. The
street captures from the deck establish the roadway above. The lower
street and entrance photos establish the green shop fronts. Use generic
`ARCADE MARKET` lettering in the existing fascia position.
[Entrance photograph](https://www.officelist.pl/en/offer/solec-81b-biura-serwisowane)

## 4. Roof

The `arkada_top.png` capture shows the bridge deck spanning the entire
outline. The shop shell follows the arched intrados underneath it. Cap
the enclosed bays in charcoal-grey sheet, with the shoulders lower than
the crown. The shop caps sit below the road and parapets.

## 5. Colour and material

Use subdued deep sage `#476c63` for the steel closures (M_STONE), warm
red `#b55143` as the fascia accent, lit orange `#ff8248` for the lettering, pale grey-green `#98aaa3` for the
frames, dark blue-green `#435653` for glass (M_PANE), and graphite
`#4b5351` for the concealed caps (M_STONE).

## 6. Ground

The linear parking and pedestrian approaches run outside the front.
Keep the west and east road arches clear, use the existing viaduct's
collision at the ribs, and place the shop shells on grade inside the
retail strip. Doors and panels belong to the facade pass.

## 7. Night and hours

Night check: no night photo (night road captures look along the bridge deck and do not show the shop fronts), family default

Family: screens and shop glass, neon and letters

Profile: retail_podium

The main arch uses the retail profile. The secondary shop fronts thin out on the
industrial schedule, and the mezzanine clerestory stays dark with public_dark.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | main south portal above the entrance | red-orange | dusk to dawn with current kit | kit_letters with M_LAMP |
| screen | fascia-side tenant panel at the portal | warm neutral | dusk to dawn with current kit | kit_crown_band with lit glass |
| lobby | main passage entry on south face | warm neutral | dusk and evening, dark late | kit_lobby with closes enabled |

By day and in rain: Low sun glances across the south bridge ribs and pale mullions while the panes reflect parked cars. Wet paving below the deck catches the red fascia and the shop glass. The
letters and fascia panel use constant night materials. The late-evening
cutoff and changing panel content need a future kit part.

## 8. Detail level and budget

L2 triangle budget 1480. The pre-build plan totals 1343, with 465 for the
retail shell and cap. Review the top and side pairs plus a city view with
the bridge in place. Use the closeup hours rows when the shop fronts are
built.

```sh
python3 -I tools/facade_budget.py shopfront:36 curtain:9:12 lesenes:9:8 shade:18 letters:1:52 --base=465 --budget=1480
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| retail | arched solid envelopes | nine bays inside 159 × 23 m outline | below the viaduct and beside the existing generic bridge wall | M_STONE dark green | Independent retail enclosure within the arch openings |
| cap | shallow arched sections | about 5.9 m at shoulders and 10 m at crowns | under the intrados | M_STONE grey sheet | Continuous transverse enclosure under the bridge |
| infill | kit_shopfront and kit_curtain | two levels at the tall portions | behind the concrete ribs | M_PANE and M_STONE steel | Shopfront scale and a partial upper level |
| entry | kit_lobby and kit_letters | single paired-door and fascia group | south portal | M_PAVILION and M_LAMP | Warm passage entry and parody-safe retail name |
