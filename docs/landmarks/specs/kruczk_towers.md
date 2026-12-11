# Most Poniatowskiego's gate over Kruczkowskiego (site `kruczk_towers`)

Written 2026-12-10 for F's Powiśle reel (and build-20 map row M3), rebuilt 2026-12-11 from F's
Street View and 3D view: four white houses, one at each corner of the arch, the same from both
sides, a storey over the deck and their lower storeys down to the street (F: "no big towers",
"remodel these 4, below and above"). Built in `landmarks/river.gd` (`_build_kruczk_towers`,
`_krt_house`, `_krt_storeys`, `_krt_terrace`, `_krt_bollards`); windows are the kit's
`kit_tenement_window` with an arched head. The concrete arch over the street is map_builder's
viaduct arcade (`_build_powisle`).

## 1. Identity

Part of the Poniatowski viaduct (1904-1914, Stefan Szyller's neo-Renaissance hand), where the
deck crosses Leona Kruczkowskiego / Al. 3 Maja on its big concrete arch, 60 m east of the
Klubokawiarnia's saucer. Four rendered houses, two either side of the arch: a granite plinth,
white walls with arched windows, a band at the deck, one storey over the deck under a cornice and
a parapet of posts with ball finials and scrolls, a curved gable at the ends. The south-west house
has a café in its arched street door with a terrace, umbrellas and a lawn (Street View looking
north-east, the arch on its right); the south-east house has the same arched door without a
terrace. The north houses open on the deck in a three-arch loggia.

## 2. Massing

3D check: refs/poniatowski_kruczk/3dtiles/poniatowski_kruczk_top.png 2026-12-10 (and its 8
orbits at pitch -35; Cesium ion, Google Photorealistic 3D Tiles, reference only); F's 3D aerial
and Street View 2026-12-11.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at 453, 8 (north-west) | h 10.9 m (OSM tag only), 14 x 3 m | a white house from the street to ~5 m over the deck walk, a loggia on the deck, ball parapet | fixed: house street to deck + 5.2 m, loggia on the deck face |
| part at 462, 34 (south-west) | h 10.9 m (LoD2), 14 x 3 m | the same house, no tower; the café in an arched door, terrace, lawn, bollards | fixed: a square block at the arch's end and a wing, one height, café terrace |
| part at 489, -4 (north-east) | h 10.9 m (OSM tag only), 13 x 3 m | as the north-west one | fixed: as the north-west one |
| part at 498, 22 (south-east) | h 10.9 m (LoD2), 13 x 3 m | the same house; an arched door, no terrace | fixed: as the south-west one, no terrace |

## 3. Facade, base to top

- Plinth: grey rusticated granite to 1.5 m over the street.
- Lower storeys (street to deck): a group of four tall narrow arched windows and singles, a row
  of small square windows under the band at the deck.
- Over the deck: three arched windows between pilasters and a single (long faces), the loggia of
  three arches on columns (north houses' deck faces), cornice, parapet with ball posts every ~3 m
  and low scrolls, a curved gable with a ball over each end.
- Café (south-west): a wide segmental arch of warm glass with mullions, two white umbrellas over
  tables, a low dark fence, bushes; black ball-top bollards along the walk between the crossings.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| street (under the arch) | the houses' ends | 90 | refs/krt_sv/a_52.jpg | yes | the concrete arch between the houses, arched windows, the plaque |
| south (Al. 3 Maja) | the south houses' outer faces | 180 | refs/krt_sv/d_35.jpg | yes | white render on granite, the arched café window, umbrellas, lawn, bollards, three arched windows over the deck, ball parapet |
| north (the club's side) | the north houses' outer faces | 0 | refs/krt_sv/b_290.jpg | yes | the same house from the club's side |
| deck walk | the houses' deck faces | 315 | refs/poniatowski_kruczk/street/map_1489651086010589.jpg | no | the loggia arches, the parapet with balls, the curved gable |

## 4. Roof

Flat roofs (#8f8a80) inside the ball parapets.

## 5. Colour and material

White render #eeebe3, trim #e2ddcf, granite #8d8b87, windows #4f5560, loggia shade #2c2a2e,
café glass #d8b45f (M_PAVILION). All M_STONE / M_PAVILION in the one building surface: no new
draw call.

## 6. Ground

The street under the arch and Al. 3 Maja's kerbs are the map's. Car collision round every pier
from the street to the walk (`_collide_span`), and round the arcades and towers on the walk.

## 7. Night and hours

Night check: refs/powisle_club/f_photos/night_aerial.png 2026-12-10 (F's night photo: the gate
stands dark behind the trees, the café lit)
Family: floodlit stone
Profile: public_dark

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| lobby | the café's arched window (south-west house) | warm #d8b45f | dusk to late | `_krt_storeys` café glass (M_PAVILION) |

By day and in rain: the low south-west sun lights the south houses' white faces and leaves the
north pavilions' street faces in shade; the wet street under the arch mirrors the portals.

## 8. Detail level and budget

L2, budget 6600 triangles (exception: four whole houses street to roof in one site, a hero of the Powiśle reel; `check_mesh_quality.gd`; built 6072).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| house | `_krt_house` | the outline + 1.3 m out, street to deck + 5.2 m | each of the four outlines (south: block + wing) | M_STONE #eeebe3 | plinth, deck band, cornice, ball parapet, gables |
| windows | `kit_tenement_window` Head.ARCH | 0.24-0.34 m half wide | every face (`_krt_storeys`) | M_STONE / M_PAVILION | arched heads |
| loggia | three arches on columns | 4.4 m wide | north houses' deck faces | M_STONE #2c2a2e | columns, capitals |
| café | `_krt_terrace` | 6 x 4.3 m | south-west house's street door | M_STONE / M_PAVILION | 2 umbrellas, fence, bushes |
| bollards | `_krt_bollards` | every 1.7 m | the walk between the lower crossings | M_STONE | black, pale tops |
