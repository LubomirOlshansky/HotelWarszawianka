# Bonifraterska 10B

## 1. Identity

The five-level 1968 L south of St John of God has a charcoal stair and balcony stack looking down Bonifraterska. The September 2026 street view shows pale cream render and a darker service base. [Warsaw planning inventory](https://bip.warszawa.pl/documents/53790/1552420/885_uch%2Bzal_3_2025_.pdf#page=18)

## 2. Massing

3D check: refs/bonifraterska_east/3dtiles/bonifraterska_east_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py -1596,-2167,-1536,-2119 --heights`.
Keep the open angle toward the church and the offset at the elbow. The independent chapel wing stays separate.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| 10B south bar, −1562, −2138 | 637 m² L, 42 × 30 m, OSM 14 m, LoD2 17–18 m | Ground service level and four residential rows. Long grey low roof | fixed: 16.3 m deck over five levels |
| Northern arm | Same footprint bends toward the courtyard | Shorter arm and small setback at the hinge, same storey count, flat grey deck | match: keep hinge and roof level |
| Roof vents | Same LoD2 roof band | Squat grey vents in two rows on the deck | fixed: groups 0.4–0.7 m above the deck |
| Church | Named 653 m² part at −1596, −2155 | Pale church with pitched green roofs | not ours: Jana Bożego site |
| Church yard wing | 100 m² detached part at −1588, −2135 | Low terracotta roof next to the church | not ours: detached church yard wing |
| Garage at −1565, −2163 | 27 m² independent shell | Low structure behind the church foliage | not ours: yard garage |

## 3. Facade

South outside uses `[1, 1, 1, 1.15, 1, 1, 1, 0.85]`; the visible Bonifraterska end uses `[0.8, -0.95, 1.2]`. On the oblique west wing use `[1, 1, -0.8, 1, 1]`. The east return uses `[1, 1, 1, 1, 1]`. Four upper rows of mullioned windows above the render band. Charcoal render spans the upper short west end around the two pale balcony stacks. September 2026 Street View shows this darker face beyond the church. Cream solid rails appear on the inside wing. Two wider ground openings stand at the south foot, with restaurant and grocery glass.

## 4. Roof

Flat blue-grey membrane with a pale rim. Group the small flues along both arms and keep the elbow visible.

## 5. Colour and material

Cream wall `#d6cebc`, charcoal render and balcony accent `#625f5d`, white frames `#f3efe6`. Muted grey-blue glass in M_PANE, dark grey membrane in M_STONE.

## 6. Ground

Keep the grass and walk from the church clear. Put the two shop bays along the street-facing base and leave the open court approach at the end.

## 7. Night and hours

Night check: no night photo (address searches showed daylight or promotional renderings), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | charcoal end stair column and court turn | warm white | dusk to dawn | kit_stair_strip |
| lobby | south foot entrance | warm cream | dusk to dawn | kit_lobby |

By day and in rain: The southwest end catches warm light on the solid rails. Lit entrances and shop panes reflect softly on the wet paving.

## 8. Detail level and budget

L2 triangle budget 2240. Use the lean parts below. Review the
north-up and orbit views, then the day, dusk, night and late-night rows.

```sh
python3 -I tools/facade_budget.py casement:83 casement_dressed:42 panes:48 balcony_run:12 shopfront:2 shade:12 stair_strip:2:4 chimney:6 --base=460 --budget=2240
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | two joined bars | 16.3 m deck | the church-side L | M_STONE | open angle to the church |
| roof | flat slab and vents | six groups | both arms | M_STONE | grey roofline |
| bays | casements and sliced balcony runs | four upper rows | south, west and sheltered returns | M_PANE and M_STONE | charcoal stair and balconies |
| base | shops and door | two service bays | south foot | M_PAVILION and M_PANE | service activity at ground |
