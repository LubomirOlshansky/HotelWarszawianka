# The riverside bar pavilions on Bulwar Grzymały-Siedleckiego

Site key `bulwary_pawilony` (`_build_bulwar_pavilions` in `game/scripts/landmarks/river.gd`),
redone 2026-12-24 from the 3D view and June 2026 street photos. Six mapped `pavilion` outlines,
from (-233, -1478) to (-48, -1286), on the left bank between Wybrzeże Kościuszkowskie and the
Vistula. The older `bulwary.md` covers the containers and the decks; its pavilion rows (concrete
with lawn roofs) no longer hold.

## 1. Identity

1. Long low dark boxes by the water: charred-timber walls, warm timber posts in a close row.
2. Dark flat roofs with a thin rail.
3. At one end an open terrace under a pergola of white slats.
4. A graphite plinth that lifts the floor above the promenade.

## 2. Massing

3D check: refs/kl_low8/3dtiles/kl_low8_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Six pavilions, 24.6 to 57 m long | 4.3 m pavilion outlines | Low dark boxes, one storey on a plinth, a white slatted end | fixed: 3.6 m, a quarter (at most 9 m) is the pergola |
| Stage gazebo between the third and fourth | not mapped | A small white-roofed stage | not ours: a temporary event stage |
| Grey umbrella row on the river side | not mapped | Summer furniture | not ours: seasonal, the terraces already carry umbrellas |

Pergola ends, north-west to south-east, from the 3D view: south-east, north-west, south-east,
north-west, north-west, south-east. The three north-western pavilions are small in the views, so
their ends are less sure.

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South-west | the embankment and the reel | 45 | refs/kl_pawil2/street/map_2870322776668391.jpg, refs/kl_pawil2/street/map_27016917951250709.jpg | yes | graphite plinth, timber posts every 2 m, slatted panels, the open pergola end |
| North-east | the Vistula | 225 | refs/kl_pawil2/street/map_2870322776668391.jpg | no | the same posts before dark glass |
| North-west | the next pavilion | 135 | refs/kl_pawil2/street/map_2870322776668391.jpg | no | the pergola's posts and rail round the deck |
| South-east | the next pavilion | 315 | refs/kl_pawil2/street/map_27016917951250709.jpg | no | a dark end wall or the pergola |

## 4. Roof

Dark flat roof with a low rim; white slats across the open end, on timber beams.

## 5. Colour and material

Charred timber #2b2623, posts #a86a36, plinth #45484d, roof #2e3238, slats #e4e2db, deck timber,
glass #6f8c96. All in the city's one building surface: no new material or draw call.

## 6. Ground

Each pavilion stands on the lowest ground under its box. Car collision round the whole outline.
Terrace decks, umbrellas, deck chairs, festoons and the neon words stay as they were.

## Night and hours

Night check: no night photo (none in the reference packs), family default
Family: screens and shop glass
Profile: retail_podium

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the river glass of the open pavilions | warm | evening | M_PAVILION |
| letters | the bar names on the roof edge | neon | evening | _bulwar_sign |

By day and in rain: the white slats read against the brown water; the dark roofs shine when wet.

## 7. Detail level and budget

L2, six buildings in one site: 3940 triangles (2910 before), budget 4200.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| plinth | prism | the outline's box, 1.0 m | each outline | M_STONE graphite | 4 plinth |
| house | prism, flat roof, rim | to 3.6 m | all but the pergola end | M_STONE charred | 1 boxes, 2 roofs |
| posts | quads | 0.22 m every 2.2 m | both long faces | M_STONE timber | 1 posts |
| glass | quad | plinth to 3.2 m | river face | M_PAVILION | bar fronts |
| panel | quad and door | 3.8 m | embankment face | M_STONE timber | 1 slatted panel |
| pergola | posts, beams, slats, rail | up to 9 m long | one end | M_STONE timber and white | 3 pergola |
