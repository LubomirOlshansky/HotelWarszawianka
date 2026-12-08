# Kolumny z krzyżami

## Identity

The paired granite columns on the planted island south of St Alexander's Church, Plac Trzech Krzyży. Both have a slender shaft on a square plinth and a gilt cross on an orb. They mark the former Ujazdów Calvary route and predate Aigner's church. [Warsaw State Archives](https://warszawa.ap.gov.pl/wp-content/uploads/2021/07/KW-2-2015.pdf#page=75)

## Massing

3D check: refs/plac3krzyzy/ortho.jpg 2026-12-08, no 3D view straight down (Cesium tileset request failed). The church ortho establishes the axis. The monument island lies outside that crop and was read from the h000, h045, h090 and h180 orbits. The opposite views put the feet near (-96.6, 632.7) and (-82.5, 630.1), west and east respectively. The west point agrees within 2 m with the 3D estimate and uses the published Column I coordinates. [Column I coordinates](https://www.wikidata.org/wiki/Q33600280)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| west column | no column in game map | stepped red plinth, slender shaft, small cross above | fixed: individual 1.5 m square plinth, ~6.9 m total height |
| east column | no column in game map | same stack across the north edge of the island | fixed: about 6.7 m above its own ground |
| south island | map greenery and paths | separate pedestal behind the columns | not ours: existing landscaping and Nepomuk |

## Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north | church and crossing | 180 | refs/plac3krzyzy/streetview/CAoSFkNJSE0wb2dLRUlDQWdJRDRnTVBMUUE._h180.jpg | yes | two thin matching shafts with square bases and crossbars |
| west | northbound bypass | 270 | refs/plac3krzyzy/streetview/CAoSF0NJSE0wb2dLRUlDQWdJRGMwS0RVdVFF_h090.jpg | yes | rose shaft with a slight taper, proud cap, round finial |
| south | Hoża approach | 0 | refs/plac3krzyzy/streetview/_ArE7ltRLqM76SZhiP_53g_h000.jpg | no | matching monuments beyond the planting |
| east | Prusa side | 90 | refs/plac3krzyzy/streetview/cQGkjxuzvCGUJ95CBZmtig_h180.jpg | no | silhouettes beyond the median planting |

## Roof

Gilt orb and straight Latin cross on each capital. The crossbars lie along the line of the plinths.

## Colour and material

Muted pink granite, dark rose trim, gilt orb and cross.

## Ground

Separate ground sample and 1.5 m square stone footprint at each foot. The map supplies the surrounding grass and paths.

## Night and hours

Night check: no night photo (image downloads blocked and indexed views do not resolve the fixtures), family default
Family: floodlit stone
Profile: public_dark

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| flood | granite shafts with restrained uplight | warm cream over pink granite | dusk through dead of night | kit_flood with soft wash |
| crown | gold orbs and crosses | muted gold | dusk through dead of night | M_GOLD |

By day and in rain: The west shafts catch low sun. At night the stone and small gilt marks read above the wet crossing.

## Detail level and budget

L2, triangle budget 520 for the pair. Allow about 150 triangles per shaft, plinth and small gilt finial.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| plinth | stacked square stone and bevels | 1.5 m wide, 1.45 m tall | separate foot at each anchor | M_STONE | granite pedestal |
| shaft | kit_column Tuscan | 0.29 m radius, 4.45 m high | above each plinth | M_STONE | tapered shaft and capital |
| crown | faceted orb and two cross members | 1.04 m above the capital | each column | M_GOLD | double gold silhouette |
