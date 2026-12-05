# Mercure Warszawa Grand

## 1. Identity

The postwar Grand at Krucza 28 has a tall pale-stone slab along Krucza,
a glazed crown tucked under a flared dark eave, and two low wings around
an east-facing service court. The ribbed entrance canopy projects
from the middle of the tall street front. [Hotel address and exterior](https://all.accor.com/hotel/3384/index.en.shtml)

## 2. Massing

Use the named 41-point OSM outline for replacement. The building frame
starts at the northwest corner `(-388.2, 681.0)`, with u pointing
east-northeast `(0.955, -0.296)` and v pointing south along Krucza.
Preserve the 25 m gap between wings above the court floor and the
6 m recess of the service front between their outer ends.

3D check: refs/mercure_grand/3dtiles/mercure_grand_top.png 2026-12-01

Map survey: `python3 -I tools/massing_parts.py -455,645,-295,778 --heights`.
The supplied renders' source log dates the captures December 4.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Krucza slab at −370, 719 | OSM 37.3 m, 52 × 18 m, 842 m². LoD2 reaches about 46 m | Tall ground storey, six lower guest rows and four upper rows, then the glazed crown. Pale stone, with a shallow upper setback at the wing roof line | fixed: split at 27.2 m, then carry the setback stone shaft to 42.0 m |
| North wing at −373, 679 | OSM 24.1 m, 56 × 15 m mapped including a short cross-piece, 660 m². LoD2 about 28 m | Ground storey plus six window rows, pale walls and a flat silver roof, seen from the northeast and the court | fixed: continue the lower slab into the north wing at 27.2 m, with its deck east of the high block |
| South wing at −338, 714 | OSM 24.1 m, 41 × 15 m, 609 m². LoD2 about 29 m | Ground storey plus six rows. Matches the north wing's parapet line, with a pale flat roof and darker plant | fixed: use the common 27.2 m roof level |
| Service hall at −349, 698 | OSM 4.3 m, 35 × 25 m, 874 m². LoD2 roof band about 5 m | One tall low volume between the wings at the back of the east drive, with flat weathered grey roof and raised centre | fixed: roof at 5.6 m and shallow plant/skylight structures over the deck |
| Flared crown | Included in slab's high LoD2 run | One tall dark continuous level. Nearly vertical lower face, flares outward at the top to a flat slate-grey lid | fixed: model the two slopes from 42.0 to 46.5 m with an opaque charcoal mass for Phase 1 |
| Enclosed rooftop plant | No separate OSM outline | Long pale open enclosure on the southern half of the crown, with grouped equipment and dark floor inside | fixed: one 10 × 24 m open enclosure with the major equipment banks inside |
| Round vent | No separate OSM outline | Short pale cylindrical stack on the north end of the high roof | fixed: model the cylinder and dark lid to 49.8 m |
| North wing plant | Within the wing LoD2 run | Low clusters on the flat pale roof, with a light rectangular shed at the east end | fixed: show the three longest roof masses up to 29.1 m |
| South wing plant | Within the wing LoD2 run | Long low central run of equipment and shorter end rooms on the light roof | fixed: show three roof masses up to 29.3 m |
| Entrance canopy | Small projection on the Krucza outline | Broad, striped, shallow curved canopy on heavy square supports at mid-front | differs: reserve the projection and supports for Phase 2 frontage |
| Apartment slab at −441, 724 | OSM 27.4 m, 65 × 10 m | Long residential block west across Krucza, seen in the orbit context | not ours: opposite side of Krucza |
| Apartment retail strip at −447, 726 | OSM 4.3 m, 65 × 2 m | Low strip on the apartment side, partly obscured by roadside trees | not ours: apartments' base |
| School at −313, 756 | OSM 10.9 m, 69 × 15 m. LoD2 about 14 m | Low school block south across Hoża, with pale walls and a grey roof | not ours: street neighbour |
| School annex at −301, 777 | OSM 4.3 m; low LoD2 steps at 4 and 8 m | Smaller school-yard elements behind the Hoża block | not ours: school grounds |
| Service shed at −307, 709 | OSM 4.3 m, 8 × 7 m | Small flat dark-roofed shed beyond the gap and the hotel parking aisle | not ours: separate service outline beside the ministry |
| Small cut part at −315, 654 | OSM 3.0 m, 4 × 3 m | Street-edge object beyond the hotel's north wing; no distinct hotel roof here | not ours: north street context |
| Ministry east of the service court | Named outline east of survey, around −261, 674 | Darker square-window building beyond the drive, with a high rectangular roof | not ours: Ministry of Science, existing city geometry |
| Ministry across Wspólna | Named outline north of survey, around −380, 614 | Pale office perimeter with a separate internal court | not ours: state-assets ministry landmark |

## 3. Facade

Krucza has fifteen guest axes in the face render. Use
`kit_rhythm` weights `[-0.48, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.48]`
on the lower slab and the same pattern compressed into the upper setback.
Use six lower and four upper rows of bare `kit_casements`, one room per
axis with `kit_flat` and `kit_night("hotel_grid")`. A narrow sill on
the bottom Krucza row and horizontal stone joints distinguish the wall
at driving distance. Put the ground openings in tall framed stone bays
around the central lobby, with the flanking arcade glass mostly dark.

On Wspólna use `[-0.7, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.7]`.
On Hoża use `[-0.45, 1, 0.70, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.45]`,
with the narrow near-Krucza stair axis distinguished from the ordinary
rooms. Six upper rows on the long wings. Turn each short upper shaft
end with `[-0.65, 1, 1, 1, -0.65]` across four rows. The two east
wing ends have three stacked window axes between broad blind sides,
`[-1.0, 1, 1, 1, -1.0]`. Use plain panes on sheltered court faces.
The shared `M_GLASS` curtain glazing gives the crown pale structural
bars following the two signed slopes. The square-on north and east reference cameras are
occluded, so the orbit views carry the corresponding bay counts.

## 4. Roof

From `mercure_grand_top.png`: the dark high roof reads as a long
rectangle with the pale screened plant yard on its south half and a
round vent on the north end. Keep the plant in grouped solids and one
open screen instead of tracing ducts. The wing roofs have pale silver
decks with low grey plant, and the rectangular court holds a darker
service roof with a broad raised lid and a short skylight. All roofs
are flat above their outer silhouette.

## 5. Colour and material

Pale warm stone wall `#d7d2c8`, deep taupe accent at the street base
`#8c8277`, dark window frames `#474a4a`. Use blue-grey guest glass and
graphite `#343b43` for the crown mass. The high flat roof is charcoal
`#525258`, the wings are silver-grey `#aaa9a5`, and the service deck
is `#6c6965`. Use M_STONE for shape, M_PANE for guest panes and M_PAVILION
for the lobby glazing. The street sources under `refs/mercure_grand/photos/`
show the pale stone and the approach in daylight.

## 6. Ground

The canopy covers the central Krucza entrance, behind the parking lane.
Keep the pale stone piers, steps, and clear drop-off. The small enclosed
vestibule in the OSM outline stays in the base profile. The projecting ribbed canopy stands above the two broad stone
doorway piers. Use **Meridian Grand**
for the card and signing.

## 7. Night and hours

Night check: no night photo (the exterior dusk photo hosts refused download), family default

Family: neon and letters

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | high on Krucza front and the two short crown ends | muted raspberry | dusk to dawn, cutoff unverified | kit_letters in M_LAMP |
| lobby | recessed glass at the Krucza canopy | warm cream | dusk to dawn | kit_lobby |

By day and in rain: Low western sun warms the Krucza stone and the canopy shades the entrance. The crown mirrors the sky. Wet paving at the drop-off catches the cream lobby light under the brighter letters.

## 8. Detail level and budget

L2 triangle budget 3800, pre-build estimate 3432. The L2 exception
covers three long street faces and the crown on a single 55 m block.
The base allowance covers massing, roof plant and small light strips.
Review the top and orbits in Phase 1 and the day, dusk, night and
dead-of-night driving-zoom sheet in Phase 2.

```sh
python3 -I tools/facade_budget.py casement:336 panes:178 curtain:4:25 shopfront:16 shade:10 canopy:1 letters:3:33 --base=460 --budget=3800
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | low stepped prism | 57 × 55 m envelope, 5.6 m high | street and court footprint | M_STONE taupe | Hotel plinth and east service hall |
| guest wings | U-plan prism | 57 × 55 m envelope, 27.2 m high | Wspólna, Krucza and Hoża | M_STONE pale stone | Two pale low roofs and open court |
| shaft | setback bar | about 15 × 52 m, 42 m high | above Krucza | M_STONE pale stone | Taller street slab and deep roof shoulders |
| crown | flared loft | 4.5 m tall | above shaft | M_STONE charcoal, M_PANE in Phase 2 | Sloping glazed crown profile |
| plant | open screen, boxes and drum | up to 49.8 m | high roof, wing roofs and service deck | M_STONE silver and dark grey | Pale plant enclosure and round vent |
| rooms | dressed casements and flat panes | six lower, four upper rows | outward fronts and courtyard | M_STONE, M_PANE | Tall gridded hotel elevations |
| entrance | ribbed canopy, piers and glass | about 10 m wide | central Krucza axis | M_STONE, M_PAVILION | Covered drop-off and luminous lobby |
| signs | lettering | three short lockups | west, north and south high walls | M_LAMP raspberry | Meridian Grand name |
