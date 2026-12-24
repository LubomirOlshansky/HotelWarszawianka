# Narodowy Bank Polski, Centrala

## 1. Identity

Bohdan Pniewski's postwar headquarters at Świętokrzyska 11/21 stands south of
Świętokrzyska and north of Warecka. Four arches punctuate the low grey stone
front. A pale U of offices rises behind it, with a lower crosswing dividing
the two open courts. The east perimeter range is low and linked across a
long service slot. The separate dark regional branch occupies the square frontage.
[NBP's Bankoteka, issue 9](https://nbp.pl/wp-content/uploads/2022/11/bankoteka-9.pdf)

## 2. Massing

3D check: refs/nbp_hq/3dtiles/nbp_hq_top.png 2026-12-22

Map survey: `python3 -I tools/massing_parts.py -720,-290,-485,-65 --heights`.
The 41-vertex named office polygon has vertex mean (-602.8, -176.9), axis-aligned
bounds 146.8 × 152.7 m and a street-aligned envelope of about 109 × 134 m.
Local u runs east-northeast from (-674.9, -234.3) along Świętokrzyska and v runs
south-southeast. Heights below are above the north frontage grade.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main Narodowy Bank Polski outline at -603, -177 | 30.7 m tag, 41 corners, 134 × 109 m, 10,587 m². LoD2 levels near 17 and 39 m | A high U within a low, open perimeter. Both court floors are visible | fixed: build the distinct ranges and open courts |
| North stone front and high north crossbar | Part of the named outline. LoD2 front near 16 m and office deck near 37 m above local grade | Four portals across a three-level stone base, five visible office rows above a setback. Square corners | fixed: 15.1 m stone front, high north bar set back 4.3 m |
| Main west and east office ranges | Part of the named outline. LoD2 bars at u 12.4–26.8 and 67.1–81.5 m | Eight main office rows with a small service band under the flat coping. Ends stay high above Warecka | fixed: two 14 m deep ranges at 36.5 m around the courts |
| Middle crosswing and two open courts | Crosswing LoD2 run at -605.55, -178.72, roof about 27 m. No separate OSM outlines for the courts | Tall long court on the north, secondary court on the south. Six office levels on the dividing wing | fixed: crosswing at v 69.8–81.2 m and 27 m tall |
| Roof lights in the south court and low canopy on the north side of the divider | Two LoD2 runs within the named outline, at -600.58, -165.68 and -609.15, -187.05 | Low hall with three circular roof lights in the smaller court, low canopy in the larger one | fixed: two stepped low volumes and three round roof lights |
| East perimeter range and links | Part of the named outline. 17 m LoD2 band to the east; narrow links across the side slots | Three storeys and a pale roof over the long garden-side range. Glazed bridge on its inner side and a short link towards the square | fixed: 15.2 m low east range and elevated links, with open slots below |
| Warecka part at -593, -129 | Unnamed office, 14.2 m tag, 25 corners, 72 × 11 m, 549 m². LoD2 around 16–19 m | Low roof and glazed bands link the two high ends at Warecka. Court stays open above it | fixed: rebuild the three linked LoD2 runs at the Warecka base |
| NBP Oddział Okręgowy at -667, -158 | 14.0 m OSM tag, 29 corners, 133 × 35 m, 4,179 m² | Low dark hall with sawtooth roof along Plac Powstańców | not ours: existing regional branch site nbp |
| Parts at -547, -85 and -565, -86 | 37.3 and 17.5 m tags. LoD2 roofs near 29–35 m | Separate Warecka and Kubusia Puchatka apartment ranges | not ours: city buildings south of Warecka |
| Parts at -647, -68, -599, -67 and -591, -83 | 30.7, 27.4 and 24.1 m tags. LoD2 roofs near 24–30 m | Hotel and commercial buildings south of Warecka | not ours: separate Warecka street front |
| Parts at -509, -205 and -499, -128 | 14.0 and 10.9 m tags. LoD2 roofs near 14–19 m | Residential perimeter beyond the eastern garden | not ours: city buildings east of the bank |
| Parts at -530, -197, -542, -286 and -698, -74 | 4.3 m outbuilding or service tags | Small garden and street structures outside the bank fabric | not ours: separate outbuildings and service structures |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| North | Świętokrzyska | 180 | refs/nbp_hq/street/map_1334207991718152.jpg | yes | the low grey stone base with its arch, the pale offices set back |
| South | Warecka | 0 | refs/nbp_hq/street/map_735617414800926.jpg | yes | the tall stone-slab end and the low glazed link |
| East | the garden | 270 | none (no street sees it; 3D view h270) | no | the low annex |
| West | the regional branch's slot | 90 | none (no street sees it; 3D view h090) | no | the long office range over the branch's roof |

The Świętokrzyska stone base has seven groups of three bays. Four arches
occupy the centres of alternating groups, with small side doors. The two
centre arches have lit glazing, including the Money Centre entrance at the
second arch from the west. A cornice separates the stone base from the set-back
offices. The long office ranges have eight regular storeys below the small
attic lights. The west service slot falls below the street frontage and exposes
a further course of low windows.

The west office front faces the open slot beside the separate regional branch.
The east office front faces the garden annex across its own slot. Both have
glazing down to their bases. The west service link ends against the regional
branch at the one blank junction with a neighbouring building. The south
office end walls themselves have five stair lights each.

| Face | Rhythm and vertical order |
| --- | --- |
| Świętokrzyska stone front, east to west | Seven triples of `[1,1,1]`. Main arches in triples 1, 3, 5 and 7. Small openings on the two lower levels and taller T-bar sashes on the upper stone level |
| Świętokrzyska set-back office front, east to west | `[-0.8,1,-1.15,1,1,1,-0.65,1,1,1,-0.65,1,1,1,-1.15,1,-0.8]`. Five office rows and slim attic lights |
| West tall range, north to south | Eleven triples of `[1,1,1]`, separated by `-0.46` pier gaps, with blind margins. Eight office rows, attic lights and a low service course across the middle nine triples |
| East tall range, south to north | Three end bays, 32 closely spaced bays and three end bays, with wider piers between groups. `[-0.45,1,1,1,-0.65]`, 32 repeats of `1`, then `[-0.8,1,1,1,-0.65]`. Eight office rows and attic lights |
| East garden annex | 38 even axes along the garden, 35 along the shorter slot front and five at each end. Two tall punched rows flank a shallower middle row under the string course. Low basement lights mark the garden face and ends |
| Warecka | Five stair lights in a single stack at each tall end. Three rows of eight-plus-eight lights across the low street base, with a central pier. The court side of the low base has three rows of ten |
| Long court sides | Eight rows and attic lights. Both north court sides have 17 evenly spaced bays. The west side of the south court has one isolated bay and 11 regular bays, and the east side has 11 regular bays and a group of three. A short stack sits above the divider on each side |
| Court crossbars | Three triples on the north wall of the north court, with two ground-floor arches and a thin attic row. Six rows of 14 across both elevations of the divider, with lower bays partly masked by the low canopy and hall. Three tall lights face south on the hall |

## 4. Roof

The light grey flat decks and narrow darker coping follow the north-up view.
Rows of plant boxes stand on the two high ranges (twelve added on 2026-12-22,
the reel camera looks straight down on the west one) with two low service runs. The compact south-court hall retains three round
grey-glass roof lights. The shallow links sit below the parapets.

## 5. Colour and material

The sunlit Warecka ends in h000 set the off-white upper wall colour
`#f4f5f5`. The base takes the light grey stone of the Świętokrzyska frontage
and slot walls, `#cccdcb`. Office glass uses dark slate `#575f66`. Frames and
trim use the two masonry colours. The daylight renderer adds warmth to the
sunlit walls. The pale grey deck and darker coping remain, with the existing
grey glass `#52636b` on the south-court roof lights. The shared material uses
M_STONE, M_PANE and M_PAVILION. Repeating strips use the shared punched-window
skin in the courts, in the east service slot and at the attic.

## 6. Ground

Use terrain grade at the north doorway and extend the solid ranges below the local grade. Collision
follows the individual solid blocks and the elevated links at their actual heights. Leave the courts
and side slots open.

## Night and hours

Night check: no night photo (none found on Commons or Mapillary), family default
Family: floodlit stone
Profile: skin

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the two centre arches on Świętokrzyska | warm white | all night | M_PAVILION |

By day and in rain: the pale ends on Warecka catch the noon sun; in rain the grey base darkens.

## 7. Detail level and budget

L2. Triangle budget 6200 (exception, 2026-12-22, one of the largest buildings of the start area: the courts' windows are now pairs of leaves with
sills, and the roof has its plant; 3000 before). The mesh check measures 5,972 triangles; the
table is the first build's. The Świętokrzyska portals and upper stone sashes use the
dressed kit parts. Closely spaced office bays use flat panes on the main
ranges and shared punched-window strips on the more repetitive court and
attic runs. Simplified roof plant helps pay for the new lower rows, and
the original solid envelopes and collision remain in place.

| Mesh | Triangles |
| --- | ---: |
| Solid ranges, coping, plant and roof lights | 288 |
| Świętokrzyska and the north returns | 674 |
| Long exterior ranges, garden annex and links | 1604 |
| Warecka ends and low return | 184 |
| Courts and divider | 234 |
| Total | 2984 |

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| offices | U-shaped prism | 69 × 123 m envelope, 36.5 m | u 12.5–81.5, v 4.3–127.5 | M_STONE limestone | Two high wings and setback |
| north_base | masonry prism and kit cornice | 93 × 12 m envelope, 15.1 m | Świętokrzyska | M_STONE grey cladding | Four-arch stone base |
| entrances | kit_gateway, kit_lesenes, kit_joints, kit_tenement_window | four portals and seven triples | Świętokrzyska | M_STONE, M_PANE, M_PAVILION | Alternating portal and sill groups |
| yard | masonry boxes, kit_panes and punched strips | 41 × 11.4 m crosswing, 27 m tall | between the courts | M_STONE, M_PANE | Two open roof voids |
| annex | low range, kit_panes and punched strips | 15 × 134 m, 15.2 m tall | east perimeter | M_STONE, M_PANE | Low garden edge |
| links | elevated boxes and kit_ribbon | 4–5 m deep | side slots | M_STONE, M_PANE | Glazed internal bridges |
| warecka | stepped masonry boxes and kit_panes | 72 × 11 m, 15.6 m | south end | M_STONE, M_PANE | Low glazed connection between tall ends |
| roof | plant boxes and circular prisms | 2–15 m long, low relief | both tall decks and south hall | M_STONE, grey metal and glass | Varied decks and three round lights |
