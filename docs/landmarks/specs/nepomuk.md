# Figura św. Jana Nepomucena

## Identity

The Rococo sandstone figure on Plac Trzech Krzyży commemorates the work of the paving commission in 1752. The saint cradles the square's third cross. A halo of five stars, a sweep of stone robes and a tall, moulded pedestal distinguish the monument. [Warsaw State Archives](https://warszawa.ap.gov.pl/wp-content/uploads/2021/07/KW-2-2015.pdf#page=75)

## Massing

3D check: refs/plac3krzyzy/ortho.jpg 2026-12-08, no 3D view straight down (Cesium tileset request failed). The church ortho establishes the axis and ends north of the monument. Read the statue plan from opposite h000 and h180 orbits. Use OSM artwork node 11519953554 for the base at (-87.81, 641.86). The massing parts tool reports zero mapped building parts on the island.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| tall pedestal | generic statue point in monuments.json | pale taper above a broad stepped base | fixed: 2.2 m footing, cap at 2.9 m |
| figure | same artwork node | narrower figure, one shoulder higher, diagonal cross | fixed: about 2.0 m to head and halo above the cap |
| north pair | no map pieces at the feet | two pink columns closer to the church | not ours: plac3krzyzy_crosses |

## Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north | church | 180 | refs/plac3krzyzy/streetview/CAoSFkNJSE0wb2dLRUlDQWdJRDRnTVBMUUE._h180.jpg | yes | narrow pale figure on taller plinth behind planting |
| west | Hoża side | 270 | refs/plac3krzyzy/streetview/CAoSF0NJSE0wb2dLRUlDQWdJRGMwS0RVdVFF_h090.jpg | no | pale base and upright silhouette behind the near shaft |
| south | square mouth | 0 | refs/plac3krzyzy/streetview/_ArE7ltRLqM76SZhiP_53g_h000.jpg | no | planted island with figure behind the twin shafts |
| east | Prusa side | 90 | none (planting hides the detail at street level) | no | side volume checked in the aerial views |

The Warsaw conservator's photograph shows the five-star aureole and clerical robes. The front has a carved armorial panel. [City conservation photographs](https://um.warszawa.pl/-/konserwacja-pomnika-sw-jana-nepomucena-na-pl-trzech-krzyzy)

## Roof

The head and small open aureole crown the figure. The held crucifix tilts across the body.

## Colour and material

Cream sandstone figure, greyer warm stone base, subdued gold halo. The crucifix is stone.

## Ground

One 2.2 m square footing on the existing planted island. Retire the prior baked generic statue entry for this location only.

## Night and hours

Night check: no night photo (the statue image is indexed but the workspace cannot download it), family default
Family: floodlit stone
Profile: public_dark

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| flood | sandstone figure and subdued pedestal | warm cream, figure brighter than its foot | dusk through dead of night | kit_flood |
| crown | thin halo and five stars | muted gold | dusk through dead of night | M_GOLD |

By day and in rain: Low light picks out the brow and the stone folds. The statue stays legible from the wet crossing.

## Detail level and budget

L2, triangle budget 1100. Use faceted silhouettes, bevelled profiles and short beam parts for the two arms and crucifix. Reserve about 200 triangles for the head and halo.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | stacked blocks, bevels and tapered tall pedestal | 2.2 m at ground, 2.9 m high | OSM artwork point | M_STONE | sandstone pedestal |
| arms | embossed heraldic silhouette | four shallow cartouches | pedestal faces | M_STONE | carved arms |
| robe | offset faceted lofts | roughly 1.1 m wide, 1.55 m tall | above the cap | M_STONE | turned, robed figure |
| figure | head, sleeves and diagonal crucifix | 2.0 m total above pedestal | step and turn at the shoulders | M_STONE | saint holding the third cross |
| halo | fine curved frame with five stars | 0.6 m wide | behind head | M_GOLD | halo of five stars |
