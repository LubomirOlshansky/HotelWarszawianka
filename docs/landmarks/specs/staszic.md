# Pałac Staszica and the Copernicus monument

Krakowskie Przedmieście / Nowy Świat 72, x −422…−345 and z −446…−353. The palace stands east of Nowy Świat and faces north-northwest onto Copernicus Square. The street elevation and institution are visible in Commons `Pałac Staszica Warszawa 01.jpg`. Site `staszic` is built by `landmarks/kp_staszic.gd`.

## 1. Identity

Antonio Corazzi's palace for the Society of Friends of Learning (1820–1823), now occupied by the Polish Academy of Sciences. The ivory north wall has thirteen round arches, a five-bay Corinthian center and a fanlight flanked by sculpted stone. Its shallow green dome rises in a square well. Long copper roofs wrap a paved court. Thorvaldsen's seated Copernicus stands across the forecourt on granite steps.

## 2. Massing

3D check: refs/kp_south/3dtiles/kp_south_top.png 2026-12-26, compared with the GUGiK orthophoto, all eight area headings and the closer h080 and h350 views.

Plan origin at (−421.7, −431.6), with u east along the front and depth south-southeast perpendicular to it. Heights are metres over the palace ground. The north front is 40.34 m wide. The plan widens to the south and keeps the projecting corners and setbacks on Świętokrzyska.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Palace ring | `centrum.json` 12771, same perimeter as the named landmark, nominal height 14.2 m | Stepped trapezium with wings, north front and higher corners | fixed. Standalone mass follows the mapped street walls, with eaves at 18.65–19.35 m. |
| North risalits and attic | Twin projections about 1.4 m, no height parts | Paired projections under a broad square attic and well | match. 16.24 m attic with deep cornice, recessed deck at 23.7 m and rim to 24.18 m. |
| Coppered dome | Inside the main mapped volume | Shallow cap aligned with the attic on the front half of the well | fixed. About 10.8 m diameter, upper pin at 28.84 m. Registered top view places it near (−400, −431). |
| Court and rear terrace | Courtyard hole omitted | One skewed opening, four pale inner margins and a terrace behind the well | fixed. Open to the paved floor, 19 m at the north and 28 m at the south, about 34 m deep. |
| South attic and roof rooms | Projections mapped, roof rooms absent | Low green central cap between flat grey roof rooms | fixed. Main ridge 21.25 m, flat corner rooms about 22 m. |
| Copernicus | On the forecourt north of the palace | Steps south of the orbit plaza's center | fixed. Monument at (−413, −462), with its footprint and terrain datum separate from the palace. |
| East neighbors | Separate mapped buildings | Smaller hipped and flat roofs beside the east wing | not ours. The model ends at the palace walls. |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| North | Copernicus Square | 180 | Commons `Pałac Staszica Warszawa 01.jpg` and `03.jpg`, refs/photos/staszic/1.jpg and refs/photos/staszic/2.jpg | yes | 3D view h180. Thirteen open arches, 4 + 5 + 4 upper bays and six engaged Corinthian shafts in the middle. Three arched glazed bays between two blind niches. Fanlight, the two-line inscription and two sets of attic reliefs. |
| West | Nowy Świat | 270 | Street View, 2021-08, refs/kp_sv/streetview/x426_z417_h070_2021-08.jpg and refs/kp_sv/streetview/x417_z356_h060_2021-08.jpg | yes | 3D view h090 and h080. Six arcade bays and seven pilasters at the north end, thirteen window axes in the four-row middle, five arches and a grey roof room at the south end. |
| South | Świętokrzyska | 0 | Commons `Pałac Staszica od strony ul. Świętokrzyskiej.jpg`, Street View, 2021-08, refs/kp_sv/streetview/x417_z356_h060_2021-08.jpg | yes | 3D view h350. Five Tuscan shafts carry a stone balcony. Upper rhythm is three at each end, four in each recessed field and five over the porch. The end arcades turn into the narrow returns. |
| East | Osterwy and adjacent yards | 90 | Street View, 2024-08, refs/kp_sv/streetview/x396_z477_h180_2024-08.jpg | no | 3D view h270. Coppered long flank with regular window rows and pavilions. The partially obscured rhythm uses the nearest photographed palace return. |
| Court | Inner court | 0 | none (enclosed court, interpreted from the ortho and 3D view h350) | no | Five northern bays with an upper order and the rear attic arch. Simple window rows and light pavement throughout. |

The carved inscription reads `SOCIETAS SCIENTIARVM VARSAVIENSIS`, with `SOCIETAS` centered on the first line. Ivory bands, thin joints, recessed arch glass and projecting cornices articulate the street walls in daylight.

## 4. Roof

Green standing-seam copper on both sides of the long ridges. Pale service strips above the court, a light terrace behind the dome stage, dark grey flat corner rooms with raised skylights, and a smaller green hip at the south center. Vents and skylights break up the copper north shoulders and longer wings. The dome has raised meridian seams and a slender spike.

## 5. Colour and material

| part | colour | material |
| --- | --- | --- |
| walls and trim | ivory #ece2cc, white-ivory #f5efdf | M_STONE, M_STONE_FLOOD |
| plinth and arcade joinery | warm grey #c8bca5, brown #584539 | M_STONE |
| panes and surrounds | blue-grey #525c61, pale joinery #d3d0c5 | M_PANE and M_GLASS, M_STONE |
| copper and service strips | green #829e90, dome #70ab9d, pale warm grey #b8b5a9 | M_STONE |
| granite and bronze | red-grey #806967, die #4e4342, patinated bronze #4a5045 | M_STONE and M_STATUE_LIT |

## 6. Ground

The street walls, court and monument are collidable. Copernicus faces north-northwest. The sculpted bronze has a visible head, shoulders, seated knees and draped robe, with an open armillary in the right hand. Three low steps and the pedestal sit on the local terrain. The round plaza and its orbits belong to the place ground pass. The court has its own paving and a small circular lawn.

## Night and hours

Night check: `285972.jpg`, Polska Niezwykła gallery, 2026-12-26. The reference shows warm stone, softly lit arches and a darker statue silhouette. [Gallery photograph](https://images.polskaniezwykla.pl/user/original/285972.jpg)
Family: floodlit stone
Profile: palace_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | north front, attic stone and exterior walls | cream-white | dusk to dawn | `kit_flood(FLOOD_CREAM)` and `FLOODLIT_SITES` |
| edges | short uplight accents at the foot of the north engaged columns | warm ivory | dusk to dawn | `kit_edge_line`, M_LAMP |
| lobby | recessed north center arcade and south entrance | warm amber | dusk to dawn | `kit_crown_band`, M_PAVILION |

By day and in rain: low sun rakes the ivory order and the arcade joints. Wet paving reflects the warm arcade glazing and the washed stone above it.

## 7. Detail level and budget

L3, triangle budget 9500 (2026-12-26). The exception covers the complete palace, roof and court, two detailed street fronts and the separate bronze monument in one surface. Ordinary east and court glazing use fewer triangles than the north order and entrances.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| walls | skirt around pitched ring | 18.65–19.35 m eaves | mapped street lines | M_STONE_FLOOD | four complete wings |
| arcade | `kit_arch_wall` and open piers | 13 north openings, 6 and 5 on Nowy Świat | ground floor | M_STONE_FLOOD, M_PAVILION | rusticated base |
| orders | engaged columns and pilasters | 2 upper floors | north front and north returns | M_STONE_FLOOD | Corinthian rhythm |
| fan | `kit_fanlight` | 4.04 m glazed width | center of attic | M_GLASS, M_STONE | radial window |
| dome | profiled copper shell | diameter 10.76 m | north well | M_STONE | ribbed silhouette |
| wings | `kit_seamed_pitch` and roof fittings | ridge at 21.25 m | around court | M_STONE | roofs and pale margins |
| south porch | Tuscan columns and stone balcony | five columns | Świętokrzyska center | M_STONE_FLOOD, M_PAVILION | rear entrance |
| courtyard | inward walls, `kit_panes`, paved floor | about 34 m long | center of the palace | M_STONE, M_PANE | open courtyard |
| monument | stepped granite and cast bronze | about 6.9 m total | (−413, −462) | M_STONE, M_STATUE_LIT | seated figure and armillary |
