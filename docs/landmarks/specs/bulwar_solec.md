# The Solec steps and moorings (`bulwar_solec` and `barki_solec`)

## 1. Identity

Six pale rows follow the Vistula for 320 m between the railway and Poniatowski bridges.
Nine narrow stairs interrupt them. Two work barges lie end to end at the landing stages,
with a red tug alongside. From above, the long seats and the short, closely spaced
walking treads give the two ways down different rhythms.

## 2. Massing

3D check: refs/blvd/plan_E.png 2026-12-26 (orthographic plan, no 3D view supplied. The plan, terrain samples in refs/blvd/osm_E.txt and evening panoramas on sheets 17 and 18 are the available survey.)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| terraces | paths 3233, 14080 and 3774 on a blurred slope | six seat rows specified between paths | fixed with four straight runs following the bends |
| walking stairs | 670, 669, 663, 668, 1045, 1297, 1298, 1299, 1158 | concrete, 17 or 18 steps where counted | match the flight axes and infer 17 where uncounted |
| landings | shore 266 turns inland twice | lengths follow the shore returns | fixed with four pale aprons and a vertical face |
| stone foot | shores 204, 265 and 264 | rough stone on the two outer reaches | fixed with two broken courses |
| working vessels | no mapped hull footprints here | low lights offshore on sheet 18 | differs because sizes and liveries come from the brief and berth positions are estimates |
| small craft | no outlines | open boat and raft specified | fixed with a grey skiff and timber float upstream of the railway |
| bridges | railway deck and Poniatowski approach | existing spans and piers | not ours, retained by their bridge builders |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| promenade | lane and cycle path | 225 | refs/blvd/sheet_18.jpg | yes | grass between walks, broad pale openings and low rows of lights on the river |
| north end | railway | 315 | refs/blvd/sheet_17.jpg | no | the paths under the span and the open verge beyond it |
| south end | Poniatowski approach | 135 | refs/blvd/sheet_18.jpg | no | the bank curving towards the bridge |
| quay face | river | 45 | none (the supplied cameras are on land) | no | dark risers, stone foot and iron fittings inferred from the brief |

## 4. Roof

The flat white cabin roofs have broad red panels and small grey vents. The wheelhouse
stands above the tug's machinery casing, beside a banded stack and a short radar mast.
One barge carries timber bundles and the other has a row of ribbed steel hatch covers.

## 5. Colour and material

Seat tops `#bdb7a8`, risers `#98938a`, landing slabs `#c9c5ba`, deck steel `#9aafb3`,
green bows `#204b40` and tug hull `#812e28`. Charcoal joints, occasional grass and sand,
oxide on the windlasses and black rubber fenders break up the broad areas of colour.

## 6. Ground

Plan E uses origin (797, -455), u upstream (0.5592, 0.8290), v inland (-0.8290, 0.5592).
The upper walk is at -17.40 m and the lower at -20.45 m. Six rises of 0.508 m span the
drop. The car follows the half-tread offset of the existing ride surface. The 1.72–1.9 m
walking stairs rise by 0.17 to 0.18 m. The original lawn polygons remain above the walk.

`map_builder.gd` holds the verge and supplies these SUNKEN rings in plan E metres.
Each row ring follows the shore upstream and returns on the inland edge of path 3774.

| key | u | edge or section |
| --- | --- | --- |
| solec_join_low | 0.46–6 | 2.2 m walk centred at v 13.38 to 13.22, graded from -18.99 |
| solec_join_high | 0.46–6 | 2.2 m walk centred at v 21.23 to 21.10, graded from -17.12 |
| solec_rows_0 | 6–207 | shore to v 22.20–16.90 |
| solec_rows_1 | 207–243 | shore to v 16.90–16.70 |
| solec_rows_2 | 243–287 | shore to v 16.70–18.05 |
| solec_rows_3 | 287–326.1 | shore to v 18.05–21.35, including the last cheek |
| quay_water_solec | 30–318 | from the wall out to v -18, level -23.13 |

The shallow overhang at area 13561 keeps the water under the wall. Its two recessed edges
at u 142.56–171.90 and 194.24–221.07 leave a narrow walk. The spur 1470 runs into the
water below the wall and receives no painted stair. Three former timber decks occupied
the new rows. Crowd seats use the same nine gaps as the mesh.

## 7. Night and hours

Night check: refs/blvd/sheet_18.jpg 2026-08-26 (dusk, river views at x 863 and 885)
Family: bridge and river
Profile: public_dark

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| edges | two sagging strings along the tug | warm amber | dusk to dawn | M_LAMP |
| screen | cabin windows on all three vessels | warm white | dusk to dawn | M_PAVILION |

By day and in rain: low sun picks out the pale seat edges and the wet decks catch the window light. The bank has no added lights.

## 8. Detail level and budget

L3. Triangle budget 8000 for `bulwar_solec` and 6000 for `barki_solec`.
Each site emits into the existing city surface with no extra material or light nodes.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| rows | treads and riser faces | 6 by 0.9 m | u 6–326 | M_STONE | cast joints about 12 m apart |
| flights | treads and sloping cheeks | 1.72–1.9 m clear | nine mapped crossings | M_STONE | low pale sides |
| stages | slab panels and facing | 19–35 m long | u 108–142.56, 171.9–194, 221.07–242.35, 243–266 | M_STONE | two bollards and ring rails per apron |
| blocks | staggered stone courses | 1.1–2.3 m pieces | u 30–130 and 240–318 | M_STONE | wet foot |
| barges | raked hulls | 34 by 7 m each | u 182 and 218, v -3.1 | M_STONE, M_PAVILION | separate hatches and timber loads |
| tug | narrow bow and raised wheelhouse | 22 by 6 m | u 199, v -10.28 | M_STONE, M_LAMP | striped funnel and warm bulbs |
| floats | green steel boxes | 10.6 by 2.32 m | u 173 and 215 | M_STONE | cross ribs and lines |
| access | ramps with rails | 1.46 m wide | u 182 and 230.5 | M_STONE | timber decking |
| skiff | open shell and raft | 6.8 m and 9.36 m | u 101–119 | M_STONE | thwarts, outboard and wooden planks |
