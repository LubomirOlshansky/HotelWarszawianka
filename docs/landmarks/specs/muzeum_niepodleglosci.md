# Muzeum Niepodległości (Pałac Przebendowskich)

## 1. Identity

Site `muzeum_niepodleglosci` covers the whole palace at al. Solidarności 62. Built for
Jan Jerzy Przebendowski in the 1720s and rebuilt after the Second World War, it now stands
on an island between the two carriageways of the Trasa W-Z. The southwest entrance bow
contains the oval vestibule and first-floor salon. The northeast elevation faces the garden.
[Museum history](https://archiwum.muzeum-niepodleglosci.pl/palac-dane/historia-muzeum/)

## 2. Massing

The plan uses the named outline in `centrum.json` and GUGiK footprint 3634 in `lod2.json`.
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
| Four corner pavilions | u ±15.3 to ±20.9, v +4.6 to +12.1 and −12.2 to −4.7 | 11.1 eave, about 15.2 roof crest |
| Recessed side links | u ±15.3 to ±20.2, v −4.7 to +4.6 | 5.5 eave, low copper cap |

## 3. Facade, base to top

- A grey stone plinth carries pale sand plaster. Use fine rustication on the principal
  ground-floor faces and a shallow string course around the two storeys.
- Ground-floor windows sit around 1.4 m and are about 2.3 m tall. Tall piano nobile
  windows start around 6.0 m and use larger surrounds, sills and pale sash. Use slimmer
  trim on the returns and giant pilasters around the prominent bays.
- On the southwest bow, four pale columns flank the dark timber door and carry an iron
  balcony. Set tall window bays around the curve and continue the cornice into the roof.
- The northeast projection has a central garden door, an upper window group and a
  triangular pediment. Give the corner pavilions windows on the long elevations and
  returns, with smaller windows or doors on the low links between them.
- Set the glass face 0.15 m into the plaster and close the four returns in shadowed
  stone. Use off-white cross sashes and vary glass value by about 6 percent across bays.
  Shade the lowest metre of plaster, the cornice shadows and the sills in vertex colours.

The newer restoration views and east elevation establish the bay groupings. The table
records the modelled layout, with counts estimated where the web views obscure a face
or return. Cesium did not produce the face views.

| Front | Ground floor | First floor |
| --- | --- | --- |
| Southwest entrance | 10 windows and 1 door | 11 windows, including 5 on the bow |
| Northeast garden | 8 windows and 1 door | 9 windows, including the 3 gabled bays |
| Garden projection returns | 1 window per return | 1 window per return |
| Northwest and southeast ends | 4 windows and 1 door each | 4 windows each, 2 above the recessed link |

## 4. Roof

A tall hipped mansard with a ridge along `v` and lower roofs running out along `u`.
Round the southwest end of the mansard over the salon and keep the garden pediment
distinct on the opposite end. The four corner pavilions have short, steep hips with
flattened crests. Small dormers, pale chimney stacks and metal finials break the silhouette.
The renovation drawings identify the roof finish as standing-seam copper.
[Museum east elevation drawing](https://muzn.pl/wp-content/uploads/2022/01/6b3f3a5a-aw-16-mn-pw_elewacje-elewacja-wschodnia1.pdf)

## 5. Colour and material

Warm sand plaster (#e8dcc4), ivory trim (#f6ebd4), grey granite plinth and brown
copper (#88786f), with the upper slopes slightly paler. The palette uses the recent
renovation photos and compensates for the game's dark roof shading. Use `M_STONE`
and the kit's lit pane mode.
[Restoration portfolio](https://renewalart.pl/en/portfolio/the-museum-of-independence-in-warsaw/)

## 6. Ground and night

Collide the named outline ring. Keep standard kit night windows and use no floodlights.

## 7. Detail level and budget

L3, triangle budget 5000. Keep the geometry on the site mesh and use shared facade kit
parts for the two-storey window rhythm, trim and entrances.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | plaster walls and plinth | 31 × 20 m main body | inside the corner pavilions | M_STONE, sand and granite | continuous main range |
| elevations | kit openings and trim | two rows of framed windows | main range and pavilions | M_STONE, M_PANE | pilasters, sash and string courses |
| reveals | four shadowed returns on each opening | 0.15 m deep | around every pane | M_STONE | recessed glazing |
| weathering | tonal plaster bands | base up to 1.05 m, narrow bands under cornices | around the exterior | M_STONE | lower wall and trim shadows |
| salon | faceted oval bow and entrance | 15 m wide, 7 m projection | southwest front | M_STONE, M_PANE | four columns and iron balcony |
| garden | projecting plaster block and kit pediment | 13 m wide, 5.6 m projection | northeast rear | M_STONE, M_PANE | tall garden bays and pediment |
| pavilions | four steep hips, recessed links | 5.6 × 7.4 m typical | four corners of the palace | M_STONE, M_PANE | separate lower roof silhouettes |
| roofs | joined mansard, chimneys and finials | main ridge about 21.8 m above grade | main range, bow and rear projection | M_STONE | copper shoulders and rounded front hip |
| dormers | small hips and recessed kit panes | about 1.35 m across | 3 on the bow, 2 along each long elevation | M_STONE, M_PANE | copper dormer hoods |

## 9. Omitted details

Interior rooms, garden works, pavement, freestanding busts, signage, decorative reliefs,
balcony scrollwork and standing seams. Window dimensions, roof curvature between survey
breaks, trim profiles and the palette are approximated from the drawings and web photos.
Cesium ion failed on both attempts, so the web references supplement the GUGiK data.
