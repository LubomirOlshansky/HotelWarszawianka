# Muzeum Niepodległości (Pałac Przebendowskich)

## 1. Identity

Site `muzeum_niepodleglosci` covers the whole palace at al. Solidarności 62. Built for
Jan Jerzy Przebendowski in the 1720s and rebuilt after the Second World War, it now stands
on an island between the two carriageways of the Trasa W-Z. The southwest entrance bow
contains the oval vestibule and first-floor salon. The northeast elevation faces the garden.
[Museum history](https://archiwum.muzeum-niepodleglosci.pl/palac-dane/historia-muzeum/)

## 2. Massing

The plan uses the named outline in `centrum.json`, GUGiK footprint 3634 in `lod2.json`, and
the eight local `refs/muzeum_niepodleglosci/3dtiles/` obliques and `face051`.
Use game origin `(-1345.6, -1259.5)`, with `u` pointing southeast `(0.624, 0.781)` along
the entrance facade and `v` pointing southwest `(-0.781, 0.624)` out toward the entrance.
Use entrance terrain (around game y 9.3 m) as the height datum and sink the walls below
the lowest terrain under the outline. GUGiK vertices put the ridge near game y 31.1 m,
the corner eaves near y 20.4 m and the low side links near y 14.8 m.

| Block | Plan in metres | Height over entrance grade |
| --- | --- | --- |
| Two-storey main range | u ±15.4, v −10.1 to +9.6 | 11.2 eave, 18.1 side ridges, 21.8 main ridge |
| Southwest salon bow | u ±7.5 at v +9.6, curved out to v +16.5 | 14.7 cornice, 18.1 roof break, shared high ridge |
| Northeast garden projection | u ±6.5 out to v −14.3 with central gable at v −15.7 | 14.7 cornice, 17.4 pediment |
| Four corner pavilions | u ±15.3 to ±20.9, v +4.6 to +12.1 and −12.2 to −4.7 | 11.1 eave, 15.5 roof crest and 15.9 finial |
| Recessed side links | u ±15.3 to ±20.2, v −4.7 to +4.6 | 5.5 eave, low red cap |


3D check: refs/muzeum_niepodleglosci/3dtiles/muzeum_niepodleglosci_top.png 2026-11-28

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| main range and mansard | GUGiK footprint 45.3 x 47.5 m; model 45.9 x 48.7 x 23.0 m | 3D mesh height p50 15.6, p90 20.8, max 22.2 m (sampled on the outline); green mansard with a central ridge | match |
| oval salon bow, south-west | bow with its own rolled hip | bow with a domed copper hip and four columns | match |
| garden centre, north-east | gabled three-axis centre | gabled centre with pediment | match |
| four corner pavilions | pointed hips at the corners | four hipped pavilions, higher than the links | match |
| two low links | flat red-brown link roofs | low links between the pavilions | match |
| neighbours | the site is the whole outline | the office blocks and towers around stand apart | not ours: separate buildings |

## 3. Facade, base to top

- The dark grey kit plinth carries white plaster. Shade below the frieze and above the lower
  windows, with a grey string course around the ground floor.
- Lower windows start around 1.28 m and are about 2.6 m tall. Upper windows start around 5.5 m,
  with small clerestory lights above the tall windows on the two projections. Use layered
  casements with a grey surround, a shaded jamb and head, and cross bars in pale frame paint.
- On the southwest bow, four pale columns flank the dark timber door and carry an iron
  balcony. The ledge continues around the curve. Set tall window bays around the curve and
  continue the cornice into the roof.
- The northeast projection has a central garden door, tall windows and a triangular pediment.
  Both street ends show blind pavilion bays and a low three-part link with a centre door.

The following lists give the inputs to `kit_rhythm` by floor, in local face order. Negative
widths are margins, pilasters or a door gap. For the bow, each entry represents one facet in
sequence along the curve. The clearest positions come from `h045`, `h225`, `h135`, and `h315`.
Trees obscure several lower and oblique return bays, so their corresponding pairs are inferred.

| Front or projection | Ground floor | First floor | Clerestory |
| --- | --- | --- | --- |
| SW straight shoulder, each wing | `[-0.5, 1.55, 1.48, -0.47]` | `[-0.41, 1.55, 1.57, -0.47]` | none |
| SW bow | `[-1, 1, -1, 1, -1, -1, -1, 1, -1, 1, -1]`, centre door | `[-1, 1, -1, 1, -1, 1, -1, 1, -1, 1, -1]` | `[-1, -1, -1, 1, -1, 1, -1, 1, -1, -1, -1]` |
| NE straight shoulder, each wing | `[-0.5, 1.57, 1.48, -0.45]` | `[-0.45, 1.55, 1.55, -0.45]` | none |
| NE gabled middle | `[-0.44, 1.65, -2, 1.65, -0.44]`, centre door | `[-0.44, 1.65, 2, 1.65, -0.44]` | same three axes |
| NE projection return, each side | `[-0.75, 1.6, -0.4]`, mirrored | `[-0.75, 1.5, -0.45]`, mirrored | one on the same axis |
| SW and NE pavilion faces | `[-0.7, 1.45, -0.7]` | `[-0.7, 1.45, -0.7]` | none |
| NW and SE ends | blind pavilion bays, link `[1, -1.55, 1]` with blind fields and centre door | blind pavilion bays, two glazed over the link `[-0.75, 1.25, 1.3, -0.7]` | none |

## 4. Roof

A tall hipped mansard with a ridge along `v` and lower roofs running out along `u`.
Roll the southwest hip over a narrow copper fold to a finial at the end of the ridge and keep the garden
pediment distinct. Give the four corner pavilions steep two-pitch hips with pointed finials.
Model 37 rounded copper hoods, with seven small ones along each upper slope, three over
the bow, a pair on each of the three visible faces of each transverse roof, and two on each
pavilion. The remaining small vents and texture marks on the lower mansard are below L3 detail.
The renovation drawings identify the roof finish as standing-seam copper.
[Museum east elevation drawing](https://muzn.pl/wp-content/uploads/2022/01/6b3f3a5a-aw-16-mn-pw_elewacje-elewacja-wschodnia1.pdf)

## 5. Colour and material

White plaster (#f3f2ee), light grey stone trim (#bfc6c4), and pale grey-green frames
(#d5dfce) over dark glass. Set the mansard to pale verdigris (#c2d1c3), with its upper
slopes slightly lighter. The low side roofs are red-brown as seen in `h000` and `h315`.
Use `M_STONE` and the kit's lit pane mode.

## 6. Ground and night

Collide the named outline ring. Group night windows by floor within each straight range
or curved bay and light the entrance transom with the existing pavilion material.

## 7. Detail level and budget

L3, triangle budget 5000. Keep the geometry on the site mesh and use shared facade kit
parts for the two-storey window rhythm, trim and entrances.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | plaster walls and plinth | 31 × 20 m main body | inside the corner pavilions | M_STONE, white and granite | continuous main range |
| elevations | kit openings and trim | two rows of framed windows | main range and pavilions | M_STONE, M_PANE | pilasters, sash and string courses |
| glazing | flat kit casements with cross bars | two storeys plus clerestory lights | across the five bay groups and returns | M_STONE, M_PANE | layered frames and lips |
| heads | small kit pediments | 0.27 m high | principal first-floor and blind bays | M_STONE | projecting grey window hoods |
| blind | grey surrounds and plaster fields | two storeys and low links | northwest and southeast ends | M_STONE | blind window axes |
| weathering | narrow kit shade bands | 0.15–0.18 m tall | under cornices and above ground-floor bays | M_STONE | horizontal shadows |
| salon | faceted oval bow and entrance | 15 m wide, 7 m projection | southwest front | M_STONE, M_PANE | four columns and iron balcony |
| garden | projecting plaster block and kit pediment | 13 m wide, 5.6 m projection | northeast rear | M_STONE, M_PANE | tall garden bays and pediment |
| pavilions | four steep hips, recessed links | 5.6 × 7.4 m typical | four corners of the palace | M_STONE, M_PANE | separate lower roof silhouettes |
| roofs | joined mansard, chimneys and finials | main ridge about 21.8 m above grade | main range, bow and rear projection | M_STONE | copper shoulders and rounded front hip |
| dormers | barrel copper hoods and kit casements | 0.65–1.36 m across | 37 across the mansard, bow, wings and pavilions | M_STONE, M_PANE | round hood silhouettes |

## 9. Omitted details

Interior rooms, garden works, pavement, freestanding busts, signage, decorative reliefs,
balcony scrollwork and standing seams. Small under-roof vents and fine wall jogs stay below
the detail level. Window dimensions, roof curvature between survey breaks, and trim profiles
are inferred from the obliques where photogrammetry and foliage blur the edges.
