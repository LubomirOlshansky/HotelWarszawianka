# Małpy człekokształtne

## 1. Identity

The 2008 great ape pavilion has a rectangular spine near Jagiellońska and two lower wings projecting into the zoo, with a planted gap between them. [Municipal project](https://szrm.pl/inwestycjebrdrogowe/zakonczone/pawilon-dla-malp-i-goryli-w-zoo-1592/) · [Zoo-side photos](https://fotopolska.eu/Miejski-Ogrod-Zoologiczny-Pawilon-malp-czlekoksztaltnych)

## 2. Massing

Use the named outline and its long street axis. Separate the spine from two flat wing caps and two lower end vestibules.

3D check: refs/zoo_malpy/3dtiles/zoo_malpy_top.png 2026-12-01

The capture metadata is dated 2026-12-05. Survey `python3 -I tools/massing_parts.py 93,-2680,211,-2550 --heights` found OSM tags only in this zone.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main spine at 149, −2620 | 35 × 42 m, 42 corners, 1187 m², OSM 14.0 m | Two levels, approximately 7.4 m plus roof edge, with a dark flat roof | fixed: 8.1 m high |
| Northwest zoo wing | West projection in main outline | Two levels, square roof with paired rooflights below spine top | fixed: 7.1 m cap |
| Southeast zoo wing | West projection in main outline | Second lower square cap by an open planted gap | fixed: 7.1 m cap |
| End vestibules | Small projections and jogs of the named plan | Two low blue-grey glazed boxes at the short ends of the spine | fixed: 3.6 m and 3.8 m caps |
| Rooflights and roof strips | Inside named footprint | Several light round rooflights and two glazed strips along the wing joins | fixed: seven main rooflights and two strip forms |
| Enclosure returns and pools | Outside building outline | Low walls turn toward the two islands, with planting and water separating them | differs: retain mapped enclosures and water with city data |
| ZOO at 209, −2587 | 5 × 3 m, 14 m², OSM 4.3 m | Independent kiosk-sized structure near street | not ours: separate roadside structure |
| Part at 208, −2579 | 9 × 5 m, 43 m², OSM 4.3 m | Secondary small roadside roof east of boundary | not ours: separate roadside structure |
| Part at 157, −2564 | 7 × 5 m, 35 m², OSM 3.5 m | Detached low shape down the zoo path | not ours: separate shelter |

## 3. Facade

The zoo-side photos 1984480 and 2894822 show one wide dark viewing field and a short return per wing `[0.8, 2.5, 1.2, -0.75]`. The end in face323 has four small upper slots on the wing and two levels of small openings at the join `[0.7, 0.7, 0.7, 0.7, -1.5, 1, 1]`. The street-side orbit has a dark run with red-brown framing `[-1.4, 1, 1, 1, -0.8, 1, 1, 1, -1.4]`. Use `kit_curtain` for the viewing fields, a narrow `kit_ribbon` along the street side, and compact casements on the returns. Road panoramas mainly show trees.

## 4. Roof

Read `refs/zoo_malpy/3dtiles/zoo_malpy_top.png` with the orbit views. The top shows slate flat decks, pale roof edges, three large round features on the spine and two smaller rounds on each wing. Use two blue-grey skylight strips at the zoo-side joins. Small plant can wait for the facade pass.

## 5. Colour and material

Wall off-white `#d7d3c9`, accent red-brown `#934e45`, frames charcoal `#4d5155`. Roof slate `#545860`, strip blue-grey `#8a9ba4` and pale silver rooflights. M_STONE and M_PANE.

## 6. Ground

Keep the tracked visitor entry at path level and the pools and enclosures with city data. Collision stays on the building ring.

## 7. Night and hours

Night check: no night photo (municipal and visitor galleries show daytime exteriors and roadside panoramas show the trees), family default

Family: screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | south entrance vestibule | warm cream | dusk to dawn | kit_lobby |

By day and in rain: Pale wings pick up low west sun and the glazed strips mirror the sky. Wet paths catch the light near the south vestibule.

Keep any lamps and lettering brightest, followed by lit glazing, the wall wash and wet ground.

## 8. Detail level and budget

L2 triangle budget 820. Pre-build estimate 768, including the shape and planned detail. Phase 1 uses the top and orbit comparison. Phase 2 uses the facade sheet by day, at dusk, in the evening and late at night.

```sh
python3 -I tools/facade_budget.py curtain:6:6 casement:26 ribbon:2:6 shade:14 canopy:2 --base=440 --budget=820
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| spine | rectangular flat block | 20 × 36 m, 8.1 m high | street side | M_STONE plaster | Long main body |
| wings | two flat blocks | 11 × 13 m each, 7.1 m high | zoo side | M_STONE plaster | Two lower projections |
| vestibules | shallow boxes | 3.6 and 3.8 m high | ends | M_STONE and M_PANE | Low glazing masses |
| rooflights | seven round caps and two strips | low units | roofs | M_STONE and M_PANE | Pale rounds and seam |
| viewing | ribbons and curtain glazing | one tall row | zoo fronts | M_PANE | Viewing fields |
