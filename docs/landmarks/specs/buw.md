# Biblioteka Uniwersytecka (BUW): spec

Site key `buw` in `game/scripts/landmarks/powisle.gd` (`_find_buw`, `_build_buw`, `_buw_front`,
`_buw_roof`). Written 2026-10-31 in a cloud thread from OpenStreetMap alone: the library's
outline (101 points, its Dobra front traced panel by panel), its eleven building parts with
heights, and the roof garden, which OpenStreetMap maps as 60 park and lawn areas inside the
outline, with the bare roof between them (the glass roofs). Until now the library was a skin:
LoD2's massing in one green. There is no usable free photo (`refs/` holds interiors only), and
the cloud reaches neither Commons nor GUGiK: the values marked *(photo check)* wait for the
Mac (or the user's own photo). **Pass 2, 2026-11-01**: the roof redone from GUGiK's
orthophoto (fetched on the Mac, georeferenced on the game grid in the cloud): the OSM band
between the lawns is the glass field, OSM's 6 m part is the glass pyramid on the mound, its
14 m strip the glass strip on the north-west edge. **Pass 3, 2026-11-01** (the Mac's GUGiK
LoD2 check): the deck at 15 m (64 % of the roof), the glass ridges about 17 m; LoD2's lower
10 m part is the court in the south notch, Collegium Iuridicum II's roof, now part of the
site; the four mapped round parts on the north-east band are the ventilators.
**Pass 4, 2026-11-13** (F's twenty photos, street level, Street View and the air): the
copper screen is a frieze from 10.8 m to over the roof with BIBLIOTEKA UNIWERSYTECKA across its
top and twelve narrower pages under it, a pair of round copper columns in each gap; the band is
a curved green glass vault with dark ribs; the other fronts are off-white concrete with three
storeys of teal windows behind the trellis and ivy; the tall blue glass hall past the copper's
south end; the magenta steel lattice tower (OSM's 15 pink parts) by Lipowa; the round "vents"
are concrete drums to 3 m over the roof with slit tops (four more outside the north front),
the one by the round east corner a lookout with people; the oculus is a ribbed silver-green
glass dome; railings on the walkways, benches, more flower colours; Collegium Iuridicum IV
(Wybrzeże Kościuszkowskie 47) is the grey villa with white stone trim and the glass spire,
built in the same site; a cascade, a pool, three steel trees and beds in the lower garden;
the roof's mapped footways carry walkers 15 m up.

## 1. Identity

Marek Budzyński's and Zbigniew Badowski's library (1999) on Dobra in Powiśle, by the
boulevards. What makes a passer-by say its name:

1. **The copper pages on Dobra**: the front is a row of tall green-patina copper plates
   standing before the glass, covered in lines of old text (Greek, Hebrew, Arabic, Sanskrit,
   old Polish, music, mathematics).
2. **The four philosophers**: four slim columns before the entrance, a statue on each
   (Twardowski, Łukasiewicz, Tarski, Leśniewski) *(photo check: which front they stand at;
   built on Dobra, before the copper pages)*.
3. **The roof garden** (2002): lawns and beds in the mapped shapes over the whole roof, paths
   between them, 15 m up; what the helicopter and the cassette land on.
4. **The glass roofs in the garden**. Ribbed barrels over both halls with a curved arm
   parallel to Dobra, a narrow glazed spine and an open circular oculus in a paved ring.
5. **The green band**. Sloped patina-green glazing around the roof's edge over the street
   fronts, with a ribbed turn at the lookout.
6. **The two gardens**. A square upper parterre with a round centre, low clipped hedges, a
   red mound and a raised glazed pavilion. The lower garden has sloped lawn strips, two
   green approaches under glass and a ribbed grey dome.

## 2. Massing

3D check: refs/buw/3dtiles/buw_top.png 2026-11-29

The Dobra frame starts at (-15.1, -965.9) and follows (0.667, 0.745) to the south-east.
Heights are above the library's lowest ground unless noted. The map survey used
`python3 -I tools/massing_parts.py -35,-1050,225,-875 --heights` for the complex,
`-29,-1085,165,-980 --heights` for the lower garden and `55,-944,110,-898 --heights` for
the notch. BUW itself is a named 101-point landmark outline, 10,958 m². The current
LoD2 grid has no samples inside it. The 15 m datum comes from the earlier LoD2 survey.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main block and Dobra screen | Named footprint, 10,958 m², with the 76.5 m screen along the straight Dobra front | Broad low block, cutouts around the atrium and court, continuous copper screen | Match. Keep the outline, 15 m deck, and street-level facade. |
| Hall vaults | Combined hall and arm 1,876 m² at (39,-948); secondary hall 24 × 19 m at (104,-977) | Two raised green-glass barrels with regular ribbing | Fixed by fitting the two barrels separately to the mapped roof bays. |
| Curved glass arm | The Dobra leg of the 1,876 m² roof polygon, bending near (24,-943) | Glazed arm curves around the end of the central vault and tapers toward Lipowa | Fixed by following the mapped bend and joining the hall at its eave. |
| Edge glazing | 34 × 6 m strip at (74,-1007), 57 × 20 m L-shaped part at (47,-997), plus street-edge strips | Slender ribbed glazing along the edges and a narrow glazed spine beside the parterre | Fixed by giving the spine a shallow continuous profile and retaining the street-edge glazing. |
| Upper parterre | Mapped 7 m footway grid and roof lawn polygons north of the hall | Rectangular garden with a round paved centre, lawn, flower quadrants, low clipped edges and taller planted groups | Fixed by aligning the beds to the path grid and establishing a graduated planting height. |
| Raised glass pavilion and roof heads | Notch edge runs from (59.8,-921.1) to (93.3,-938); several small heads lack separate mapped parts | Long glazed garden pavilion on the library's inner shoulder with a planted lid; small pale heads along the paths | Fixed by adding the glazed volume on the library footprint and keeping the small pale heads. |
| Oculus and ring | 16 × 16 m mapped round at (124,-947) with surrounding paths | Blue-grey glass funnel open below the roof with a pale ring path | Fixed by opening the raised rim above the existing funnel. |
| Red mound and planted rise | 8 × 8 m round at (93,-970); 6 × 6 m light at (102,-952) | Red planted dome with a dark crown beside the smaller vault; low green rise with a separate square light | Fixed by moving the tall dome to the round part and reinstating the separate square light. |
| Rotunda and lookout | Radius ~4.5 m at (158,-945), with the roof path ending behind it | Glazed rounded corner and circular lookout | Match. Retain the lookout height, stairs, access and crowd deck. |
| Court and notch | Separate 32 × 18 m Collegium Iuridicum II footprint, map height 10.9 m | Deep recess between the library shoulders, with a lower building toward Lipowa | Fixed by keeping the notch open and leaving the law faculty footprint to the map. |
| Lower garden slope and ramps | Mapped lawn strips and parallel paths north of the library; no separate LoD2 slope volume | Long sloped lawns, two raised green approaches and glazed entrance canopies | Fixed by fitting the strips and their canopies to the mapped path grid. |
| Lower garden dome | 8 × 8 m round at (20,-1004), tagged 4.3 m | Ribbed grey-glass half dome on a low curb with an entrance link | Fixed by replacing the generic map part with the domed skylight. |
| Concrete drums | Two rows of four 3 m round parts at x 97–106 and x 140–153 | North row: pale service drums with dark tops; river row (x 140–153): four round louvred shaft towers about 3.3 m across, 4.5 m over the roof, steel mesh trellis and ivy (F's Street View, 2026-12-11) | Fixed by selecting the two service rows from the map and keeping the lookout separate; the river row refitted 2026-12-11 as round louvred towers (`_buw_shaft`). |
| Collegium Iuridicum IV villa | 27 × 16 m footprint at (99,-1018) | Grey 19th-century villa with white stone trim, hipped metal roof and the square tower with its glass spire towards the river | Match. Kept as the site's own villa model from F's photos (2026-11-13), `_buw_ci4`. |
| Law faculty, flats and Kopernik | Separate footprints round the library | Independent street buildings around the library | Not ours. The map and their own sites supply these volumes; Collegium Iuridicum II is passed to `_add_site` as a neighbour, so the map builds it. |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| River front (Wybrzeże Kościuszkowskie) | NE | 135 | refs/buw/f_photos/wybrzeze_face_sv_2020.png | yes | three storeys of copper-green framed windows (4.4 m bays, one mullion) in pale concrete, ivy over half the piers, a copper eave fascia, a green ribbed vault above, four round louvred concrete shaft towers 3.3 m across with steel mesh trellis and climbing plants, a low railing and bollards on the pavement |
| Dobra front | SW | 315 | refs/buw/photos/buw_dobra_street_1.jpg | yes | the copper screen: twelve tall pages of text 4.4 m wide on a 6.4 m pitch with paired round copper columns in the gaps, glazed dark green wall behind, a frieze above, parked cars along the kerb, the blue glass hall past the south end |
| Lipowa end and rotunda | SE | 45 | refs/buw/photos/buw_lipowa_street_1.jpg | no | the round glazed corner and the ivy-covered east wall seen along the cobbled Lipowa street, trees and a low wall on the left |
| Lower garden and Wybrzeże end | NW | 225 | none (garden face behind the lawns, no street sees it; only the roof photos in refs/pawilon_scene/buw) | no | pale concrete with teal windows under ivy and trellis, green glass vault above |
| Court and notch | S, inner | 0 | none (the recess between the shoulders, only the roof-level photos and 3D Tiles) | no | open recess with the lower Collegium Iuridicum II beyond and the glazed roof pavilion on the shoulder |

- **Dobra.** The copper frieze spans 76.5 m, from 10.8 m to 17.6 m above the base, with
  BIBLIOTEKA UNIWERSYTECKA across the top and text strokes below. Twelve 4.4 m pages sit
  under it on a 6.375 m pitch, with paired copper columns in the gaps. Pages six and
  seven start at 4.5 m above the entrance. Four philosophers stand out on columns.
- **River front (Wybrzeże Kościuszkowskie, hero side).** Photo: refs/buw/f_photos/wybrzeze_face_sv_2020.png. Three storeys of copper-green framed windows (one mullion each, 4.4 m bays) in pale concrete under a copper eave fascia, the piers and some bays under summer ivy; in front four round louvred concrete shaft towers 3.3 m across rising 4.5 m over the roof, each with a dark cap ring and a steel mesh trellis with climbing plants. No trellis posts on this side. Bollards and the low railing along the pavement are not built.
- **Atrium and other fronts.** Dark green glass stands behind the copper, with a taller
  blue glass recess beyond it. The other fronts use pale concrete with teal-framed
  windows on three levels, climbing ivy and trellis posts approximately every 6 m.
- **Crown.** The ribbed edge vault rises from 12.5 m to 15.6 m. It narrows along the
  recess. The rotunda carries its own glazed dome and lookout.

## 4. Roof and gardens

- **Hall roofs.** The main barrel follows the large mapped footprint and rises to 17.88 m.
  The shallower curved arm follows Dobra and meets the main vault at its eave. A second
  barrel covers the separate 450 m² roof bay. Both halls retain the stone-based glazing,
  ribs and longitudinal bars. The two railed walks cross the glazing and the narrow spine
  behind the parterre sits low on its own curb.
- **Upper garden.** The 15 m deck carries the 7.1 m parterre grid and round plaza. Raised
  flower quadrants and clipped planting groups distinguish it from the winding south beds.
  A one-storey glazed pavilion with a planted cap is set on the library shoulder at the notch.
  Small pale roof heads and benches sit alongside the paths.
- **Oculus and mound.** The 16 m mapped opening retains the ribbed blue-grey funnel, railing
  and 4 m ring path. The adjacent red dome rises 5.1 m over the roof and has a dark crown.
  The low planted rise beside the oculus has its own small square skylight.
- **Court and lookout.** The recess remains open between the library shoulders. Collegium
  Iuridicum II sits lower on its separate map footprint. The library's rotunda, steel stair,
  crowd deck and 18.3 m lookout floor remain in the Lipowa corner.
- **Lower garden.** Three terraced lawn strips follow the mapped footway grid. Two green
  approaches lead to glazed entrance covers. The 8.3 m grey dome has pale meridian ribs,
  a planted surround and a small covered entrance link.

- **East lawn (F, v4 pin 3, 2026-12-11).** The lawn between the oculus ring and the lookout's stair, bare green before, is planted as the 3D Tiles top view shows it: `_buw_east_planting` puts shrub clumps, clipped drum bushes and up to nine small trees on a jittered 2.1 m grid inside the roof's inner edge, kept off the oculus ring, the stair's line, the drum and the paths; three new 2.5 m paved paths (BUW_PATHS 4 to 6) run from the stair's foot to the ring, a loop north of it and a spur south. No mapped footway reaches the deck there (the stair's footway ends in the vault band, `garden_lift` gives 0), so the city's walkers never walk it; the Pawilon reel rig (promo_reel_pawilon.gd) walks seven posed strollers on those paths.
- **Ivy by the rotunda (F, v4 pin 1, "some hole here", 2026-12-11).** The walls were whole; the pier's ivy ran to the eave and the sill-high cover of a bay stood on it, one flat near-black slab from the ground to the vault between the rotunda glass and the first shaft. Within BUW_IVY_CLEAR (12 m) of the rotunda's centre the pier's ivy is now a lower ragged climb with a lighter tuft, and no bay is covered.

Roof footways continue to use `garden_lift` at 15 m. The cassette `c01_buw` still uses
the roof-grid flat-spot search. The raised glass surfaces and the oculus stay off the grid.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Dobra and atrium glass | #4f7f74 and #6b9fb0 | M_GLASS |
| Other fronts | #dad8cf concrete, #2f7a6c frames, #3c5f60 panes | M_STONE, M_GLASS |
| Copper plates | #5a9a80, plates vary ±5 % | M_STONE |
| Text strokes | #3e6252 | M_STONE |
| Trellis and curbs | #557f6b | M_STONE |
| Service drums | #bcb9b0 with dark recessed tops | M_STONE |
| River front (Wybrzeże) | #bcb9b0 shaft towers with #3b3e3d louvre slots and #8e989a-dark mesh; copper frames #3f8a72 and eave #5a9a80; summer ivy greens | M_STONE |
| Perimeter glazing | #5f9f86 with dark green ribs | M_STONE |
| Hall glazing | #7da5a7, modelled transverse ribs and pale glazing bars | M_STONE |
| Lower dome | Cool grey glazing with pale meridian ribs | M_STONE |
| Paths and plaza | #c9c4b4 and #a9a799 | M_STONE |
| Low planting | Lawn greens, ochre flowers and purple-brown heather | M_STONE |
| Red dome | #932f3e with shaded planted facets | M_STONE |
| Roof heads | #e2e0d6 | M_STONE |
| Square skylight | #7fae9c | M_GLASS_ROOF |
| Doors | #34423f | M_GLASS |
| Columns | #cfc9b8 | M_STONE |
| Statues | #4a4239 | M_STONE |

The shared landmark material handles all of these surfaces in the city mesh.

## 6. Ground

The Dobra pavement and the lower garden's path grid come from the map. The car
collides with the library outline, copper plates, four columns, service drums, lower dome
and gate pier. At night the shared glass material lights individual facade bays. Card: "Biblioteka Uniwersytecka", PL
"Otwarta w 1999 roku. Miedziane strony z tekstami, ogród na dachu.", EN "Opened in 1999.
Copper pages of text out front, a garden on the roof."

## 6a. Night and hours

Night check: refs/buw/night/buw_night_1.jpg 2026-12-11

Family: screens and shop glass

Profile: public_dark

The night photo (Mapillary dashcam, Dobra street) shows the copper pages and the glass ground floor only by the street lamps, a pale blue shop light at the south end, and no lit windows in the library: the building is a dark mass. Today the model lights nothing of its own: the shared M_GLASS material lights some glass bays at night (the Dobra glass, the blue hall, the rotunda), and the street lamps come from the map. BUW's code has no `kit_night` call yet (the profile is named here for Part B).

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | no lamps built; the shared M_GLASS bays light by themselves, a dark library as in the night photo |

By day and in rain: green patina and ivy against pale concrete, the copper pages darken when wet; the glass vaults read as a green band.

## 7. Detail level and budget

L2 named landmark with a roof-garden objective. The triangle budget for the 3D refit
is **10,600**, set before editing geometry. The baseline is 10,383 measured triangles.
The prebuild estimate is 10,454 triangles, including four lean pavilion curtain walls
(104 triangles) and a 10,350-triangle allowance for the retained mesh and custom massing.
Removing the court mesh and consolidating the old flat roofs and garden props pays for the
ribbed vaults and the lower garden. The Collegium Iuridicum IV villa from F's photos stays (review
2026-11-29: the first refit dropped it, 10,378 triangles without it). To keep it inside the same
10,600, the glass barrels' ribs are 3.8 m apart (the halls' and the arm) and 3.4 m (the second hall
and the spine), and the green edge vaults' ribs 3.6 m: 10,495 triangles measured. Keep a single shared
landmark mesh with the existing materials.

```sh
python3 -I tools/facade_budget.py curtain:4:12 --base=10350 --budget=10600
```

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| block | outlined prism and roof deck | 10,958 m², deck at 15 m | named library outline | M_STONE, M_GLASS | main mass |
| copper | frieze, letters, twelve pages and paired columns | 76.5 m front | Dobra | M_STONE | copper screen |
| band | mitred quarter barrels | 6 m wide with a 3 m notch band | library edges | M_STONE | ribbed green crown |
| hall | barrel on paired eaves | 56 × 24 m, 2.65 m rise | central hall | M_STONE | curved glazed roof |
| arm | tapered barrel with paired stations | about 68 m, 1.8 m rise | Dobra leg | M_STONE | curved glass arm |
| second hall | barrel on paired eaves | 24 × 19 m, 2.45 m rise | mapped bay at (104,-977) | M_STONE | secondary vault |
| spine | shallow ribbed barrel | 34 × 6 m | north edge | M_STONE | narrow glazing |
| parterre | clipped beds and circular plaza | 7.1 m grid | north of the hall | M_STONE | formal garden |
| pavilion | four curtain walls and a planted cap | 26.6 × 5.6 × 3 m | inside library's court shoulder | M_STONE, shared lit panes | raised glass volume |
| oculus | annular rim, ribbed funnel and ring | 8.2 m radius, 5.5 m deep | (124,-947) | M_STONE | circular opening |
| mound | round planted dome with dark crown | 5.1 m rise | (93,-970) | M_STONE | red mound |
| square light | glass hip above a low planted rise | 5.6 × 5.6 m | (102,-952) | M_STONE, M_GLASS_ROOF | skylight |
| lower garden | lawn strips, green approaches and glazed covers | 43 m across the lawn strips | beyond the northern wall | M_STONE | garden slope and entries |
| lower dome | ribbed half dome with planted surround | 8.3 m diameter, 3.05 m rise | (20,-1004) | M_STONE | grey dome |
| drums | concrete shells with open tops | north row of four, about 3 m diameter | service walls | M_STONE | concrete drums |
| river shafts | 14-sided cylinders, louvre slots in the top 3 m, dark cap ring, mesh rings and bars, ivy | r 1.65 m, 4.5 m over the roof, four at x 140-153 (mapped round parts) | 2.7 m outside the river front's wall | M_STONE #bcb9b0, slots #3b3e3d | the louvred ventilation towers before the ivy front |

## Pass 5 (F, 2026-11-20): the lookout corner, the oculus, the mound, Boskajola

Sources: F's two game shots and four photos (the corner from Wybrzeże with people on the drum, the
drone view over the drum façade, the view from the platform to the stadium, the skyline view over
the garden), image-search sheets read in the Mac's browser (the platform's mesh floor and stair,
the coin binocular, the oculus funnel, the round corner from Lipowa), the street photos of the
Wisłostrada tunnel's mouth and of the MUZEUM pavilion with Paloma. Photos stay in
/mnt/project-files/refs/buw/photos/, never in git.

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| rotunda walls | pale grey concrete wall (v7, F's Street View photos), two rows of big square windows (2.6 m) in 0.22 m green frames above a dark shopfront, a trellis of thin bars and rails, ivy in 0.5 m ragged columns (green, red, brown) with tufts | the arc's edges | the outline's round corner (`BUW_ROUND_C`, r 4.5 m) | M_STONE #bdbab1, frames #2c7a63, panes #3c5f60, trellis #2f4a36 | the corner's concrete bays under ivy |
| band chamfer | the band's ring | the arc to one chord | `_buw_chamfer` | as the band | no hole at the corner |
| rotunda dome | an open cage (v7): one solid copper-green band frustum at the foot (the first of 5 steps of a quarter ellipse), 12 meridian ribs 0.24 m, 24 thin bars between them, a ring at every step, a dark floor 3.5 m down so the sky is not seen through; no solid panels above the band | r 6 m at the walls' top to r 3 m, 1 m over the deck | centre 1.5 m in from the arc's (`BUW_LOOKOUT`) | M_STONE #5d8f79 band, ribs #2f6250 | the open steel-mesh dome |
| drum | prism from the cage's floor to the lookout floor + rim band + 10 seams | r 3 m, 1 to 3.3 m over the deck | on the dome | M_STONE #bcb9b0 (pale concrete, v7), floor #5d6466 | the concrete drum |
| railing | a post per 18 degrees, two thin rails, tube handrail, seen from both sides (a mesh, v7), open at the stair | 1.05 m | the floor's edge | #a9c9b4, tube #6f8fae | the platform's railing |
| binocular | post + orange head | 1.4 m | the river side of the floor | #e0782e | the coin telescope |
| stair | 13 grating treads, 2 stringers, mesh rails, a post | 1.5 m wide, 6.4 m run, 3.2 m rise | into the garden along OSM's footway | #5d6466, #8e989a | the steel stair |
| oculus | paving ring, copper rim, 3-ring glass funnel with 16 ribs, dark floor, mesh railing | r 8.2 m, 5.5 m deep, foot 0.42 r | the mapped round (the deck open over it) | M_STONE #5d7fa3 / #b9cad6, ribs #2e5c4a | the funnel skylight |
| mound | 5 rings of a dome over the hill's ellipse, ivy facets, a dark opening on top | 22 x 34 m, 6.5 m | `BUW_MOUND` | ivy greens, red patches | the ivy hill |
| Boskajola | paving, black rail, 11 open white square umbrellas over tables with chairs (6 on Lipowa, 3 on Wybrzeże, one each side of the portal), sign BOSKAJOLA | 14 x 4.4 m | Lipowa pavement by the corner | #f1eee6, #b8b1a3 | the pizzeria (parody of Boscaiola; the real one is "Pizza & Vino") |
| corner portal | two square pillars of 7 rusticated courses (1.2 m), a lintel, a mossy cornice, an attic with a raised band of the dates 1886-1936 (blocks, no text), an arched glass door in a stone surround (14 slices), 3 semicircular steps (r 2.2, 1.8, 1.4), the dark infill | 5.2 m wide, 5.4 m high, 2 m deep | the arc's middle (`BUW_PORTAL_DIR`), 4.5 m from `BUW_ROUND_C` | M_STONE #bcb8aa, joints #a6a294, moss #7f8a68 | the stone portal (F's photos, 2026-12-11) |
| corner planters | 5 concrete troughs with lime and green foliage and flowers along the wall either side of the portal, a red barrel with a terracotta pot and fern, a black bin | 1.4 x 0.6 m, barrel 0.95 m | `_buw_corner_planters` | #a9a699, #b3302a | the flower beds and the red barrel |
| gate pier | stone box, cornice, attic, arched niches both sides | 2.4 x 1.7 x 4 m | the corner, 3 m out | #ddd3bd, niche #5b5348 | the old gate pier |

Elsewhere in the same change: the Wisłostrada tunnel's north mouth (map_builder `_wislostrada_portal`:
one beige portal over both carriageways, the pier between, a fascia, green lane signs, a grass lid
under the ground over the first 14 m where the terrain's cells fell away), the MUZEUM pavilion 10.5 m
tall (was 8) with its murals stretched up. The house "with the green front" F named is not
changed: which one is unclear (docs/QUESTIONS.md).


## Rotunda rebuilt (F, 2026-12-11, Street View of the corner, v7)

F's three photos of the corner (refs/buw/f_photos, reference only): the walls are pale grey concrete with big square
windows in thick green frames in two rows over the ground floor, grown over with ivy (green, red-brown in autumn) on a
trellis grid; the dome is an open cage of green steel ribs with a mesh between them, only its foot a solid copper-green
band; on it a pale concrete drum with a mesh railing ring; at the corner a stone portal (two rusticated pillars, a
heavy lintel carved 1886-1936, an arched glass door, three semicircular steps), and the pizzeria's tables under
umbrellas, flower troughs and a red barrel either side. `_buw_rotunda_wall`, `_buw_rotunda` (dome, drum, railing),
`_buw_portal`, `_buw_corner_planters` and the two portal tables in `boskajola_tables` (shared.gd) build it. The sign stays
BOSKAJOLA (not in game/data/brand_denylist.json). The dome's rise stays at 3.5 m (the lookout deck and crowds.gd
`buw_lookout` fix the floor), so it is flatter than the real one. The lintel's dates are raised blocks, not text. One
tree thinned: `BUW_TREES_FREE` keeps three scanned trees (a plane and two conifers) off the camera's line to the portal.
