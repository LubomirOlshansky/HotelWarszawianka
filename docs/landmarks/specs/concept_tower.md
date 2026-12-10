# Concept Tower and Karolkowa Business Park

## 1. Identity

Two adjoining offices at the west edge of the game map. Concept Tower
marks the Grzybowska corner with glass that leans out over the street
and stacks of pale ribbons at its ends. The office park carries the
old brick factory gables at pavement level, a long green terrace above
its lower offices, and two raised glass wings. Concept has 15 above-ground
levels. The business park reaches 12 including its ground level and
setback apartment floor. [Concept Tower architect](https://www.fsparcus.pl/en/concept-tower),
[Business Park architect](https://www.fsparcus.pl/karolkowa-business-park),
[Architects' two-building description and photographs](https://architektura.muratorplus.pl/realizacje/dwa-biurowce-karolkowa-i-concept-tower-aa-7Ky2-y6YH-5jpj.html)

## 2. Massing

3D check: refs/concept_tower/3dtiles/concept_tower_top.png 2026-12-01

Use the named outlines at (−3130, 181) and (−3124, 258). The model's
local axes start at (−3157.3, 178.4), with u pointing east along the
corner frontage and v south along the block. The file above is the
requested spec convention. Its source log dates the supplied render
2026-12-05. The top view frames only the corner tower and the north
end of the adjoining garden. The 060, 120 and 300 orbits and the
architect's volume description establish the lower roof and brick
envelope. The far terrace subdivisions are approximate.

Map survey: `python3 -I tools/massing_parts.py -3170,152,-3040,310 --heights`.
The named outlines survive west of the sector boundary, where neither
office has a building part or usable LoD2. Keep both full footprints in
the landmark; the sector path can draw the part that reaches its tiles.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Concept Tower street base | Named 28-vertex outline, about 39 × 22 m | Dark recessed entrance and one tall ground storey, narrow margins below the glass | fixed: simplify to the street footprint with a 4.3 m recessed base |
| Concept Tower shaft | Same outline; no height mesh | 15 total levels, approximately 55.5 m. The central Grzybowska field leans toward the street; the west and east ends stay vertical | fixed: carry the main roof to 55.5 m, with the central field projecting an additional 1.9 m at the roof |
| Concept Tower roof plant | No mapped part | Flat dark grey-green roof, pale rim, long pale plant house west of centre, an interior well and a second slim plant rib | fixed: add the pale bulkheads and flat recessed plant zone; maximum 59.8 m |
| Karolkowa lower office park | Named outline about 43 × 117 m. South end has a narrow projecting annex | Seven base levels, about 25.9 m, plus low annex. Long green terrace runs along the glazed mass | fixed: seven-level base to 25.9 m with a lower south annex |
| Karolkowa north upper wing | Inside the office park outline | Five levels including setback top; glass wing rises behind the planted ledge | fixed: raise to 40.7 m, then step back to the 44.4 m top |
| Karolkowa south upper wing | Inside the office park outline | Second glass wing and planted gap, confirmed by architects' photo and description; full rear edge outside the Tiles framing | fixed: carry the second wing to 40.7 m with the setback floor to 44.4 m; offsets approximate |
| Philips factory gables | Within the office park footprint | Retained reddish brick peaks, low against the glass, repeated down the street | fixed: build the contiguous two-storey sawtooth silhouette with roughly 8 m peaks |
| Apartment arm at −3062, 172 | 34 m tag; 1891 m²; no LoD2 | Separate white and glass residential frontage east of the tower passage | not ours: east-side apartments |
| Apartment arm at −3047, 217 | 30.7 m tag; 1469 m²; no LoD2 | Separate long housing frontage, with courtyard notches east of the park | not ours: east-side apartments |
| Wola Center west tower at −3061, 289 | 55 m tag; 751 m²; no LoD2 | Separate tower to the south-east, outside the tight orbits | not ours: existing `wola_center` model |
| Remaining Wola Center volumes and buildings north | Beyond the survey box | Blue glass background offices and separate blocks across Grzybowska; several cuts through a foreground shell | not ours: different plots |

## 3. Facade

Concept Tower on Grzybowska has a narrow glazed end bay, a central
outward-leaning pane field and a second narrow end bay. Group its
apparent structural bays with `kit_rhythm` weights
`[0.75, 1, 1, 1, 1, 1, 1, 0.75]` in the front field and
`[1, 1, 1, 1, 1, 1, -0.5]` on the Karolkowa ribbon return. Give the
opposite short return six subdivisions with a narrow blind service
margin. The south glass front uses `[1, 1, 0.8, -0.65, 0.8, 1, 1]`,
with the pale verticals concentrated in the centre. Use a skin on
the upper shaft, pale shadowed `kit_ribbon` rows on the ends and
`kit_curtain` on the lower tilted street field. The end ribbons have a
continuous 0.79 m silver band above the vision glass.

Karolkowa's street glass is grouped by three low brick gable fields.
Use front groups of `[1, 1, 1, 1, -0.35, 1, 1, 1, 1, -0.35, 1, 1, 1, 1]`
above the retained walls. The east street-facing edge groups the open
bays as `[1, 1, 1, 1, 1, -0.5, 1, 1, 1, 1, 1]`. Treat group breaks
as structure and carry the darker vertical strips through the setback
wings. Confirm subdivisions on wider street photographs before facade
review. Glass is mullioned with occasional dark spandrels. At ground
level use separate shopfront glass under the gables and glass in the
recessed office entrances. Keep the courtyard glazing regular.

## 4. Roof

The Concept top view shows muted grey-green membrane, pale perimeter
edges, a long pale west plant block with a stepped end, a darker
rectangular plant well beside it, a central pale line and compact
mechanical boxes toward the east. The south elevation exposes the
first green deck at Karolkowa. Use muted olive for the visible planted
areas, a grey margin around the garden and flat grey roofs at the
tops of the wings.

## 5. Colour and material

Concept Tower uses blue-grey glass wall `#4b606e`, pale silver
ribbon accents `#c0c9cc` and dark mullions `#343c42`.
Karolkowa uses cool glass wall `#526b72`, red-brown brick accents
`#8b5140` and pale neutral frames `#bbc4c4`. Roofs use subdued
grey `#757974` and olive terrace fields `#687148`. Use M_STONE
for the shells in phase 1, M_SKIN, M_PANE and M_PAVILION for glazing
in the facade pass.

## 6. Ground

Set the office entrances back below the glass and preserve the
pavement on the Grzybowska corner. Put the business park's shop bays
in the factory gable line. Use low wall colliders along the occupied
ground rings. Business lettering can read CONTOUR and BRICK YARD.

## 7. Night and hours

Night check: no night photo (the Concept evening gallery and Karolkowa dusk image could be located but their image hosts blocked the downloads), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Concept's corner entrance and Karolkowa's brick-framed doors | warm neutral white | all night | kit_lobby |
| aviation | Concept roof bulkhead | red | all night | kit_aviation |
| flood | Karolkowa's ground-level brick gables | warm amber | dusk to 01:00 | kit_flood(FLOOD_WARM), local wash only |

By day and in rain: Low evening sun warms the west brick and paints the blue glass with reflected sky. Rain picks up the entrance light and a short band of amber at the gables. Keep the wall wash below the lit office rows in brightness.

The current flood preset follows the shared night switch. The 01:00
cutoff needs a timed flood mode. Limit the wash to the retained brick.

## 8. Detail level and budget

L2 triangle budget 2775. The pre-build plan uses 2512 triangles
including the shell, roof machinery and lighting allowance.

```sh
python3 -I tools/facade_budget.py curtain:8:68 ribbon:21:12 shopfront:18 lesenes:2:19 shade:22 --base=520 --budget=2775
```

Render the top and orbits for massing review. Review the four street
sides from day through late night in the facade pass.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| corner_base | recessed prism | 4.3 m high | Grzybowska corner | M_STONE dark blue-grey | Dark foot below the overhanging glass |
| corner_shaft | prism with leaning front | 55.5 m roof | north end of block | M_STONE, later M_SKIN | The tilted front between vertical ends |
| corner_plant | flat deck, bulkheads and plant well | up to 59.8 m | tower roof | M_STONE silver and slate | Pale plant on a dark flat roof |
| park_deck | stepped prism and low annex | 25.9 m and 11.1 m | south of Concept | M_STONE glass grey and olive | Broad garden terrace |
| park_wings | two pairs of setback prisms | 40.7 m and 44.4 m | above the long deck | M_STONE, later M_PANE | Two glass wings above the garden |
| brick_gables | shallow brick shells with peaked ends | 8 m at the apex | Karolkowa pavement | M_STONE brick | Old factory silhouette |
| office_fronts | kit_curtain, kit_ribbon and kit_lesenes | stacked by office row | both street fronts and tower ends | M_PANE, M_STONE | Fine ribbons and vertical bands |
| entrances | kit_shopfront and kit_lobby | one tall ground level | corner and brick fronts | M_PAVILION | Warm entrance bays |
