# Willa Antoniny i Jana Żabińskich

## 1. Identity

The white 1931 modernist villa has a garden frontage with a setback upper floor and flat roof. The Żabińskis sheltered people escaping the Warsaw Ghetto here during the German occupation. [Zoo history](https://zoo.waw.pl/o-nas/95-lecie-warszawskiego-zoo/willa) · [Exterior photos](https://fotopolska.eu/Miejski-Ogrod-Zoologiczny-Willa-Zabinskich)

## 2. Massing

Use the nearly square house outline. The garden-side corner stays flush across both levels and the upper wall draws back farther along the front.

3D check: refs/zoo_zabinscy/3dtiles/zoo_zabinscy_top.png 2026-12-01

The capture metadata is dated 2026-12-05. Survey `python3 -I tools/massing_parts.py -58,-2425,56,-2325 --heights` found OSM tags only in this zone.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Villa base at −3, −2377 | 14 × 14 m, 5 corners, 192 m², OSM 7.6 m | Pale square one-level base with a wider garden terrace overhead | fixed: lower roof at 3.5 m, one roughly 3.2 m level above plinth |
| Upper villa and terrace | Same named outline | White upper level with full-height west corner and L-shaped garden and side setbacks | fixed: upper roof at 6.8 m, setbacks about 2.6 m toward garden and 1.8 m at side |
| Roof chimney | Within upper roof | Small pale stack near centre | fixed: joined stack up to 7.7 m |
| Dział hodowlany at 20, −2406 | 23 × 11 m, 240 m², OSM 14.0 m | Independent long building northeast of villa | not ours: breeding department |
| Sowy at −57, −2358 | 31 × 8 m, 258 m², OSM 14.0 m | Separate enclosure screened by trees | not ours: owl exhibit |
| Part at 6, −2352 | 31 × 3 m, 99 m², OSM 6.6 m | Narrow detached shape south of garden | not ours: cage range |
| Papugi at 12, −2345 | 36 × 6 m, 173 m², OSM 4.3 m | Long low neighbouring enclosure farther south | not ours: parrot aviary |

## 3. Facade

Garden photos 2467976 and 2911802 show a narrow corner sash, a recessed entrance and three broad multi-pane groups `[0.7, 1.1, 1.6, 1.6, 1.6]`. The flush upper corner has one sash and the setback wall has two `[0.8, -1.2, 1.1, 0.9, -0.8]`. The return in 2467977 has three ground openings `[1.0, 0.9, 0.8, -1.3]`. Use casements with simple bars and shallow shade, and dark timber at the recessed door.

## 4. Roof

Read `refs/zoo_zabinscy/3dtiles/zoo_zabinscy_top.png` with the orbit views. The top shows a graphite flat roof, a lower pale L-shaped terrace and one pale roof stack.

## 5. Colour and material

Wall white plaster `#e2dfd3`, accent brown-grey plinth `#81746a`, frame grey-green `#9da99f`. Graphite roof `#595c62` and terrace `#a3a297`. M_STONE and M_PANE.

## 6. Ground

Fit the collision to the lower villa. Keep the garden clear and reserve short stairs and an unlit memorial plaque for the facade pass.

## 7. Night and hours

Night check: no night photo (the Night of Museums listing uses a daytime garden photo and exterior galleries show daylight), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed garden door | low warm cream | dusk to dawn | kit_lobby |

By day and in rain: Low sun washes the white corner and shallow terrace rim. The wet path catches a small warm reflection by the garden door.

Keep any lamps and lettering brightest, followed by lit glazing, the wall wash and wet ground.

## 8. Detail level and budget

L2 triangle budget 450. Pre-build estimate 392, including the shape and planned detail. Phase 1 uses the top and orbit comparison. Phase 2 uses the facade sheet by day, at dusk, in the evening and late at night.

```sh
python3 -I tools/facade_budget.py casement_dressed:16 casement:6 shade:14 chimney:1 --base=124 --budget=450
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | square lower prism | 14 × 14 m, 3.5 m high | named footprint | M_STONE plaster | Broad garden floor |
| upper | stepped prism | 6.8 m high | over base | M_STONE plaster and graphite | Flush corner and L-shaped terrace |
| stack | pale prism | 7.7 m high | roof centre | M_STONE cement | Small roof stack |
| sashes | barred casements and door | five ground bays | garden face | M_PANE and M_PAVILION | Villa and museum entry |
