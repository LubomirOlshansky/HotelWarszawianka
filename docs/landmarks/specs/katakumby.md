# Katakumby, Stare Powązki

## 1. Identity

A single long burial gallery inside Stare Powązki. The low dark grey ridge runs across the old cemetery, behind a cream colonnaded arcade and a dense wall of niches. The green-domed Church of St Charles Borromeo is a separate building toward Powązkowska. [National Heritage Institute inventory](https://zabytek.pl/pl/obiekty/wola-katakumby) · [Modern south elevation](https://fotopolska.eu/2762245,foto.html)

## 2. Massing

3D check: refs/katakumby/3dtiles/katakumby_top.png 2026-12-01

The supplied capture log dates the images to 2026-12-05. Survey `python3 -I tools/massing_parts.py -3290,-2100,-3010,-1985 --heights`. The named four-point polygon runs from x −3273.5 to −3051.8 and is about 223 × 7.3 m along its axis. Its western two-thirds sit beyond the current terrain grid. The full length fits the existing streamed sector grid and the northeast/east end gives the elevation datum.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Continuous burial gallery at −3163, −2039 | Named four-corner polygon. No baked building shell or LoD2 run in the survey | One tall gallery level, about 3.7 m to the eaves, long and nearly straight. Grey shallow two-slope roof. Trees hide portions of the roof in every orbit | fixed: add the full low roof and recessed body on the named axis |
| South arcade and inner monument wall | Included in that one narrow outline | Light open arches facing Aleja Zasłużonych and continuous niche wall inside, under the same roof | fixed: keep the 2.5 m under-roof recess for Phase 2 arcade geometry |
| Church of St Charles Borromeo and gates | North of the survey box, separate outline | Apparent tall green dome and pale masonry in the northern faces | not ours: church and original cemetery entrance |
| School courts and buildings along Spokojna | South of the survey box | Separate blocky school ranges and playing fields | not ours: buildings across Spokojna |
| Tomb groups and tree canopy | Cemetery landscape around the narrow outline | Brief gaps in the roof's visibility coincide with tall trees and nearby stones | not ours: cemetery context around the open gallery |

## 3. Facade

The south arcade has 64 equally spaced openings and solid cream end piers. The count is a planning estimate from the pitch visible on Fotopolska and the mapped length. The shared open arch profile leaves the view through to three bands of anonymous stone plaques. The rear wall stays plain and the whole gallery is unlit.

## 4. Roof

The top in `refs/katakumby/3dtiles/katakumby_top.png` shows a narrow straight roof with a pale south pitch and a darker north pitch. Use grey metal over a 7.3 m span, a shallow 1.1 m rise, square ends and a straight ridge. Continue the roof where the orbits lose it briefly to foliage.

## 5. Colour and material

Wall warm off-white `#dfd7c4`, shaded backing in warm grey, and a muted brown accent `#8a775d` in the three plaque bands. Roof slate grey `#777c82`. The open gallery uses M_STONE.

## 6. Ground

Preserve the south promenade and keep grave markers or the cemetery church outside the site. The roof projects over the shaded walkway. The niches read as anonymous stone fields behind the arches.

## 7. Night and hours

Night check: no night photo (cemetery-night sources show individual graves or historic views without the full gallery and its permanent lighting), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | Open-air memorial gallery. Keep it dark between external path lamps. |

By day and in rain: Low light from the southwest grazes the cream arcade. Path lamps outside the site can reflect on wet paving and leave the narrow gallery dark.

## 8. Detail level and budget

L1 triangle budget 800, planned at 726 for the measured mass and the simplified arch rhythm. Review the full roof from above and along its axis before judging the arcade.

```sh
python3 -I tools/facade_budget.py arcade:8:8 lesenes:3:9 shade:8 --base=240 --budget=800
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| gallery | recessed masonry prism | 223 m long, 4.8 m deep, one tall level | north of the south arcade line | M_STONE warm off-white | continuous burial wall |
| roof | shallow gable | 223 × 7.3 m, ridge at 4.8 m | entire named strip | M_STONE grey metal | uninterrupted narrow ridge |
| arcade | kit_rhythm, shared open arch and kit_shade | 64 openings | south promenade side | M_STONE plaster | long sequence of shaded arches |
| niches | grouped recessed fields | three horizontal zones | inside arcade | M_STONE warm grey | burial wall without individual inscriptions |
