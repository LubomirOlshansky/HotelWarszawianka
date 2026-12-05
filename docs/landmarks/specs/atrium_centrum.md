# Atrium Centrum

## 1. Identity

At Aleja Jana Pawła II 27, the long rose-beige office block has a rounded
south avenue corner, dark projecting glass along the avenue, three main roof lights and a
smaller glazed hood at the north end. The north end looks onto the square opposite Atrium
Plaza. Kazimierski & Ryba lists the building in its 2001 portfolio.
[Owner’s property page](https://www.cpipg.pl/en/properties/atrium-centrum),
[Architect’s portfolio](https://kir-architekci.com/)

## 2. Massing

Use the named Atrium Centrum ring, about 95 × 37 m. In the model frame, the
origin is (−1940, −429), east is (0.968, −0.251), and north is negative v. Keep the slightly
wider southern half and its rounded avenue corner. Ground-to-eave heights follow the
apparent seven levels (7 × 3.7 ≈ 26 m), cross-checked against the GUGiK roof bands.

3D check: refs/atrium_centrum/3dtiles/atrium_centrum_top.png 2026-12-01

The block survey uses `python3 -I tools/massing_parts.py -1998,-497,-1895,-367 --heights`.
The supplied image metadata dates the render to 2026-12-04.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Part at -1995, -407 | h 54.0 m (LoD2), 8 corners, 43 x 12 m, 532 m² | Tall pale housing slab west of the office; the raised roof section belongs to the slab | not ours: west housing |
| Part at -1995, -407 | h 51.0 m (LoD2), 18 corners, 86 x 15 m, 1277 m² | Tall pale housing slab west of the office; the raised roof section belongs to the slab | not ours: west housing |
| Part at -1943, -430 | h 28.0 m (LoD2), 4 corners, 18 x 11 m, 185 m² | Broad blue barrel above the middle seam, with its short axis visibly curved from the south | fixed: model its 17.6 m span with a north–south ridge to 32.2 m |
| Part at -1949, -454 | h 28.0 m (OSM tag only), 4 corners, 17 x 15 m, 252 m² | 17.5 m span blue barrel behind the separate curved north end | fixed: set spring at 26.1 m and crown at 32.0 m |
| Part at -1926, -433 | h 27.5 m (OSM tag only), 4 corners, 8 x 0 m, 1 m² | No independent building volume in the view | fixed: represented by its parent mass |
| Part at -1954, -473 | h 27.5 m (OSM tag only), 4 corners, 17 x 0 m, 0 m² | No independent building volume in the view | fixed: represented by its parent mass |
| Part at -1959, -424 | h 27.5 m (OSM tag only), 4 corners, 9 x 0 m, 1 m² | No independent building volume in the view | fixed: represented by its parent mass |
| Part at -1931, -455 | h 25.0 m (OSM tag only), 4 corners, 30 x 2 m, 45 m² | The north avenue glass volume projects slightly from the stone | match: shallow footprint projection kept in the shell |
| Part at -1934, -384 | h 25.0 m (OSM tag only), 4 corners, 8 x 0 m, 2 m² | No independent building volume in the view | fixed: represented by its parent mass |
| Part at -1935, -388 | h 25.0 m (OSM tag only), 4 corners, 8 x 8 m, 66 m² | South roof plant near the rounded avenue corner, on the side nearer the service street | fixed: raised above the deck instead of a separate shell |
| Part at -1935, -401 | h 25.0 m (OSM tag only), 4 corners, 16 x 12 m, 191 m² | Shallow blue south roof light, 16 × 12 m | fixed: rooftop light to 28.3 m |
| Part at -1946, -448 | h 25.0 m (OSM tag only), 16 corners, 51 x 35 m, 1711 m² | North range, seven levels, dark flat deck behind pale-red edge; LoD2 main band 26 m | fixed: continuous shell at 25.9 m |
| Part at -1914, -387 | h 21.0 m (OSM tag only), 20 corners, 7 x 4 m, 1 m² | No independent building volume in the view | fixed: represented by its parent mass |
| Part at -1922, -396 | h 21.0 m (OSM tag only), 22 corners, 45 x 25 m, 1055 m² | Southern avenueside office, seven levels; the round corner continues into the wider south half | fixed: stone cornice at 23.7 m, rounded shoulder and dark setback to 26.5 m |
| Part at -1946, -399 | h 18.0 m (OSM tag only), 7 corners, 44 x 11 m, 495 m² | West side of the same south roof, behind its paved service road, no step down to 18 m | fixed: same 26.5 m deck as the avenue side |
| Part at -1995, -471 | h 13.0 m (OSM tag only), 4 corners, 1 x 1 m, 2 m² | Fine feature within the red-roof building | not ours: separate complex |
| Part at -1995, -471 | h 12.0 m (OSM tag only), 10 corners, 15 x 15 m, 220 m² | Low hipped red roof on the west side of the square | not ours: separate low block |
| Part at -1933, -383 | h 4.2 m (OSM tag only), 5 corners, 8 x 3 m, 24 m² | Subordinate south end element below the main office volume | fixed: contained by the continuous south base |
| Part at -1914, -393 | h 4.0 m (OSM tag only), 4 corners, 1 x 1 m, 0 m² | Small freestanding pavement element below the survey scale | not ours: outside the office envelope |
| Part at -1916, -401 | h 4.0 m (OSM tag only), 4 corners, 1 x 1 m, 0 m² | Small freestanding pavement element below the survey scale | not ours: outside the office envelope |
| Part at -1917, -385 | h 4.0 m (OSM tag only), 4 corners, 1 x 1 m, 0 m² | Small freestanding pavement element below the survey scale | not ours: outside the office envelope |
| Part at -1918, -408 | h 4.0 m (OSM tag only), 4 corners, 1 x 1 m, 0 m² | Small freestanding pavement element below the survey scale | not ours: outside the office envelope |
| Part at -1920, -415 | h 4.0 m (OSM tag only), 4 corners, 1 x 1 m, 0 m² | Small freestanding pavement element below the survey scale | not ours: outside the office envelope |
| Part at -1921, -422 | h 4.0 m (OSM tag only), 4 corners, 1 x 1 m, 0 m² | Small freestanding pavement element below the survey scale | not ours: outside the office envelope |
| Part at -1923, -384 | h 4.0 m (OSM tag only), 4 corners, 1 x 1 m, 0 m² | Small freestanding pavement element below the survey scale | not ours: outside the office envelope |
| Part at -1923, -429 | h 4.0 m (OSM tag only), 4 corners, 1 x 1 m, 0 m² | Small freestanding pavement element below the survey scale | not ours: outside the office envelope |
| Part at -1926, -400 | h 4.0 m (OSM tag only), 13 corners, 43 x 23 m, 912 m² | Low polygon under south office floors | fixed: kept under the full upper range |
| Part at -1929, -382 | h 4.0 m (OSM tag only), 4 corners, 1 x 1 m, 0 m² | Small freestanding pavement element below the survey scale | not ours: outside the office envelope |
| Part at -1994, -490 | h 3.6 m (LoD2), 6 corners, 17 x 0 m, 4 m² | Thin piece at the red-roof block | not ours: west of the square |
| Part at -1935, -494 | h 3.0 m (OSM tag only), 4 corners, 2 x 2 m, 3 m² | Small freestanding pavement element below the survey scale | not ours: outside the office envelope |
| North atrium and hood | Within named ring | Shallow projecting dark atrium and short curved roof facing the square | fixed: model the projection and the hood to 30.6 m |
| South atrium | On the named outline's south wall | Narrow dark full-height core, flanked by the setback and raised plant room | fixed: retain the south projection and group the crown in the plant room |
| Rooftop plant and condenser deck | Parts of the LoD2 29–32 m bands | Grey flat service masses between the roof lights and a long lower equipment bank on the south-east deck | fixed: retain the main plant masses and group the equipment |
| LIFE Building, south of the side street | Separate building across the side street | Taller attached-looking office in the south-facing shots, with its own flat crown | not ours: preserve the gap and the neighbour |
| Atrium Plaza | Separate named site beyond the north square | Angled tan block with its own rose base and vaulted roof | not ours: registered under atrium_plaza |
| Market halls and stalls | Across the avenue | Low hall roofs and green stalls beyond the tram tracks | not ours: east of the avenue |

## 3. Facade

On the avenue, read the south curve as eight narrow apertures through the turn, then roughly
ten punched bays, one tall glazed atrium bay and four very wide glazed groups before a pair of
end bays. Set `kit_rhythm` on those runs with `[1,1,1,1,1,1,1,1]`,
`[1,1,1,1,1,1,1,1,1,1]`, and `[2,2,2,2,1,1]`, respectively. Continue the seven-level
rhythm through the changes in glazing: the tall shop level, five office rows and the short
upper row. Use `kit_casements` on punched bays, `kit_curtain` on the atrium and projecting glass,
and shallow `kit_shade` under the top. At the north square the dark atrium splits two groups
of four punched openings (`[1,1,1,1,2.6,1,1,1,1]`). Use three-to-five bay runs around the
south side with a blind core `[1,1,1,-1.2,1,1]` and an even plain pane grid along the west service
street. A few lower bays are obscured by trees in the July 2026 Mapillary photos. The southern return count and a few low bays remain estimates where the photos are occluded. Use dark aluminium with `Bars.NONE` in stone,
blue-grey glazing and a dark rose shop fascia.

## 4. Roof

`atrium_centrum_top.png` shows charcoal flat decks, a short arch at the north edge, a longer
blue barrel immediately behind it, a wider, shorter blue barrel near the middle, and a shallow glazed
light in the south deck. Keep the two northern pieces distinct. Pale plant rooms stand
between the skylights and near the south-west corner, and a low condenser run goes beside the
south-east light. Phase 1 groups the condensers by their outer envelope.

## 5. Colour and material

Warm buff-pink wall stone `#b6a295`, deep red-brown accent `#815b54` and dark blue-grey
aluminium frames `#3f464e`. Use `#475a71` on the glazed roof forms, `#565354` on the membrane
and `#96918c` on the roof service rooms. Shared M_STONE for the Phase 1 masses. Use M_PANE and
M_PAVILION for the office and lobby glazing in the facade pass.

## 6. Ground

Recess the retail entrances at the avenue and mark the north atrium door with its own glazed
head. Use the existing street grade and perimeter collision. The passage and square north of the
building and the service road to its west stay open. Use fictional sign lettering if needed.

## 7. Night and hours

Night check: no night photo (name and address searches returned this building in daylight and night images of the former Atrium International), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | avenue atrium entrance and north square door | warm neutral | dusk to dawn | kit_lobby |

By day and in rain: Low sun warms the west and south stone. The east curtain wall takes the cooler sky, and the wet avenue pavement catches the light at the atrium door.

## 8. Detail level and budget

L2 triangle budget 2100. Pre-build estimate 1892, including the massing and roof allowance.
Take the isolated turntable and the volume comparison first. For the facade pass, take the day,
dusk, night and dead-of-night closeups.

```sh
python3 -I tools/facade_budget.py casement:110 panes:115 curtain:8:19 ribbon:5:12 shopfront:10 shade:12 canopy:2 --base=390 --budget=2100
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | stepped stone prism and dark base | 95 × 37 m, 25.9–26.5 m | named ring | M_STONE | Rounded south corner and longer avenue face |
| vaults | three curved roof lights and a shallow south light | 10.6–17.5 m spans | north, middle and south roof | M_STONE blue-grey | Distinct roof silhouette |
| plant | flat prisms | up to 30.5 m overall | between vaults and at south end | M_STONE | Visible blocks and long equipment bank |
| fronts | kit_curtain, kit_casements and kit_panes | seven levels | avenue, north square, south side and service street | M_PANE and M_STONE | Dark atrium and the narrow punched rows |
| base | kit_shopfront, kit_canopy, kit_lobby | one deep street level | avenue and north door | M_PAVILION and M_STONE | Openings along the pavement |
