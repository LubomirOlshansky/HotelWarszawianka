# Polska Wytwórnia Papierów Wartościowych

## 1. Identity

Antoni Dygat's printing works at Sanguszki 1 opened in 1929. A pale,
long industrial complex climbs the escarpment in three ranges. The
north elevation steps forward in the centre between long banks of
vertical bays. A low, detached reception pavilion stands behind the
Sanguszki boundary wall. From above, the two open courts, the lower
plant-filled west court, and the east hall's dark barrel roof identify
the works. The exterior carries no game sign.
[National Archives history](https://wytworniawartosci.aan.gov.pl/historia/).

## 2. Massing

3D check: refs/pwpw/3dtiles/pwpw_top.png 2026-12-04

Survey: `python3 -I tools/massing_parts.py -1250,-2490,-1047,-2355 --heights`.
The surveyed works run roughly 192 m along an east-northeast axis. The
north front is on Sanguszki. Konwiktorska reaches the west end at
Zakroczymska, which borders the west return, and Wójtowska runs along the
long south back. The map has individual unnamed outlines. Use their
outside corners, simplify small pilaster notches and preserve the court
edges. Height readings use 3.7 m per full industrial or office floor as
a first estimate. Tall bays, raised plinths and roof plant explain the
difference between that estimate and the LoD2 roof bands. Roof datums
are shared on the connected ranges so each street sees the actual grade
change. The eastern base sits roughly 6 m below the west street corner.

The supplied tile camera was over Park Traugutta. A second render at
52.256012 N, 21.007161 E supplied the top view used here. The tile loader
timed out before the wider background fully settled. The factory roofs
and court boundaries were visible, and the street photos and the survey
were used to corroborate the outline.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| North inner range at −1153, −2450 | Industrial, 43 × 18 m, h 17.5 m; LoD2 bands 11 and 28 m | Projecting five-level block, 18.5 m of storeys plus a tall plinth on the low side. Broad flat ash-grey deck with pale roof boxes and narrow side projections | fixed: raise the main range and keep the court-side drops |
| North east range at −1101, −2458 | Industrial, 56 × 13 m, h 17.5 m; measured roof 23–24 m | Long five-level Sanguszki wall between projecting centre and river end. Grey roof with a broad shallow ridge set down from the centre | fixed: set the deck below the middle block and give it a shallow ridge |
| Northwest short attachment at −1176, −2437 | Industrial, 12 × 7 m, h 17.5 m; roof band 22 m | Short grey-roofed attachment where the long west range meets the taller inner range. Four principal levels over the slope | fixed: keep the small projecting plan at the lower roof datum |
| West north range at −1213, −2412 | Industrial, 84 × 14 m, h 17.5 m; LoD2 23–24 m above run base | Long four- to five-level range steps back from the diagonal road. Grey roof and a shallow rise over the middle. The escarpment-side base is exposed at the east end | fixed: keep the setback and break the roof level from the inner range |
| West return at −1236, −2384 | Industrial, 17 × 20 m, h 17.5 m; LoD2 25 and 28 m | Four main window rows with a raised end facing Zakroczymska and the Konwiktorska approach. Grey deck above the west end of the plant court | fixed: keep the raised west end and fit to the street grade |
| Southwest range at −1203, −2364 | Industrial, 80 × 26 m, h 17.5 m; LoD2 21 and 27 m | Long five-level Wójtowska range, flat dark grey with a lower southwest projection outside the long wall line | fixed: split the low corner from the main roof |
| West service hall at −1188, −2396 | Industrial, 62 × 20 m, h 7.6 m; its separate LoD2 run reaches about 16 m from its low base | Former court is roofed well below the enclosing wings. A broad grey plant deck fills it, with silver and muted blue equipment reaching into the roofline | fixed: keep the lower hall and group the plant as a few volumes |
| West spine at −1161, −2427 | Industrial, 34 × 14 m, h 17.5 m; LoD2 7 and 28 m | Five tall levels along the central light court, plus roof parapets and plant. Grey roof sits above the west range | fixed: raise the spine and keep the open court edge |
| Southwest court link at −1153, −2403 | Industrial, 11 × 13 m, h 17.5 m; LoD2 11 and 27 m | Short upper link continues the west spine. Low grey court-side shoulder meets the south range | fixed: split the upper link from the shoulder |
| Centre east spine at −1132, −2426 | Industrial, 34 × 14 m, h 17.5 m; LoD2 28 m | Tall narrow five-level block separates the centre and east courts. Flat grey roof, close to the west spine's roofline | fixed: give it the upper crosswing datum |
| South end of east spine at −1126, −2410 | Industrial, 10 × 11 m, h 17.5 m; LoD2 27 and 31 m | Short continuation of the centre spine with a small raised headhouse toward the back | fixed: continue the spine deck and add the headhouse |
| South middle range at −1136, −2390 | Industrial, 24 × 43 m, h 17.5 m; LoD2 11 and 27 m | Five-level pale range on Wójtowska. Flat grey roof closes the middle court with a lower shelf at the western inner corner | fixed: split the inner shelf from the street block |
| Narrow south stair at −1112, −2393 | Industrial, 8 × 6 m, h 17.5 m; LoD2 24 and 31 m | Slender straight-sided stair head stands above the adjoining roof. Its wall turns right down to the low street side | fixed: build the narrow tower and its short lower shoulder |
| Southeast connector at −1108, −2404 | Industrial, 19 × 19 m, h 17.5 m; LoD2 12 and 25 m | Set-back grey connector drops beside the east hall, with a low deck against the tall centre range | fixed: step down from the south range and keep a low court shoulder |
| Southeast hall at −1083, −2410 | Industrial, 28 × 36 m, h 17.5 m; LoD2 25, 28 and 30 m | Four broad horizontal window tiers above the ground level. Pale flat base, a darker longitudinal barrel roof, flanking pale strips and a few rectangular roof boxes | fixed: place the shallow barrel and plant on a stepped hall |
| East south return at −1062, −2427 | Industrial, 39 × 12 m, h 17.5 m; LoD2 20 m | Lower four- to five-level court edge, simple grey cap running toward Wójtowska; the street level falls below the rest of the works | fixed: make its roof continuous with the northern return at the lower datum |
| East north return at −1071, −2464 | Industrial, 27 × 12 m, h 17.5 m; measured roof band 20 m | Same narrow lower range, extending past the north block as a short raised end; flat grey roof | fixed: extend the lower return to the north tip |
| East court north stair and service arm at −1112, −2439 | Industrial, 23 × 18 m, h 17.5 m; LoD2 12 and 21 m | Small projection from the north range, two low grey and tan levels below the surrounding wings. The open court continues east and south | fixed: separate the low deck and taller inner attachment |
| Inner lean-to at −1121, −2423 | Industrial, 10 × 8 m, h 4.3 m; patchy LoD2 | Flat low apron at the foot of the centre spine inside the east court; reads as one storey beside the tall wall | match: a low attached volume |
| Sanguszki reception at −1121, −2477 | Office, 36 × 16 m, h 7.6 m; LoD2 roof band 7 m | Detached, one principal street level over the street grade, with a dark flat roof and angular rear projection | fixed: pavilion roof about 6.4 m over local grade, retaining the detached footprint |
| Low east shed at −1055, −2422 | Outbuilding, 11 × 6 m, h 4.3 m; LoD2 5 m | Small low grey roof in the gap beside the factory return, below the neighbouring flats | match: retain the low shed silhouette |
| Central light court | Open gap in map between both spines | Narrow rectangular void, shaded, with a small low piece across part of its southern edge | match: keep it open above the low edge |
| East service court | Open gap between east arms on the map | Wider mostly open yard, with compact blue-grey roofed equipment along the north edge | fixed: add the low group and leave the centre open |
| West roof plant and southeast barrel | Embedded in LoD2 runs, no separate OSM outlines | Several ranks of pale rectangular equipment in the west, and a wide blue-grey arch on the southeast hall. No dome or spire on the factories | fixed: group the boxes and build the barrel as a curved volume |
| Sanguszki wall and forecourt | Street and verge are mapped; low boundary plinth has no building outline | Pink-grey stone foot runs behind the pavement under dark railings. It turns at the west end and follows the forecourt curve | fixed: add a stepped low plinth and simple rails |
| Rybaki housing at −1032, −2436 | Separate apartment outline beyond the east survey edge, h 17.5 m | Long cream residential block under red pitched tile, east of the plant | not ours: the former employees' homes have their own roof and frontage |
| Konwiktorska approach block at −1266, −2353 | Separate outline immediately west of the survey, h 14 m | Pale wing across Zakroczymska, with a separate red-roofed block next to it | not ours: across the road |
| School-side wing at −1108, −2333 | Separate outline south of Wójtowska, h 14.2 m | Grey L-shaped block against its own sports court | not ours: independent south-side site |
| House at −1050, −2362 | House, 14 × 6 m, h 10.9 m | Small pitched-roof unit of the eastern row below Wójtowska | not ours: independent residence across Wójtowska |
| House at −1053, −2374 | House, 14 × 6 m, h 10.9 m | Pitched-roof unit at the north end of the eastern row | not ours: independent residence across Wójtowska |
| House at −1054, −2367 | House, 14 × 6 m, h 10.9 m | Another small pitched roof in the eastern row | not ours: independent residence across Wójtowska |
| House at −1057, −2378 | House, 14 × 6 m, h 10.9 m | Nearest eastern-row roof to the street bend | not ours: independent residence across Wójtowska |
| House at −1081, −2368 | House, 12 × 6 m, h 10.9 m | Pitched roof in the inner row below the works | not ours: independent residence across Wójtowska |
| House at −1076, −2362 | House, 15 × 6 m, h 7.6 m | Short adjoining unit in the inner pitched-roof row | not ours: independent residence across Wójtowska |
| House at −1077, −2357 | House, 12 × 6 m, h 7.6 m | Lower unit farther down the inner row | not ours: independent residence across Wójtowska |
| House at −1079, −2374 | House, 14 × 7 m, h 7.6 m | Pitched roof at the top of the inner residential row | not ours: independent residence across Wójtowska |

## 3. Facade

Use the pale, regular factory elevations visible in the Sanguszki and
Zakroczymska street photos and the corrected north, southeast and west
tile views. Set each public face on the corresponding surveyed wall
edge. The rhythms below run left to right when facing the wall. A
negative width reserves a blind pier. Three to four tall ranks use
2.46 m casements, with shorter clerestory openings where the reference
shows them. The north faces and the west return have crossed glazing
bars and sills. The plainer Wójtowska runs use a single mullion.

| street face | kit_rhythm widths | rows and base |
| --- | --- | --- |
| Sanguszki west range | Main `[-0.6, 1, 1, 1, 1, 1, 1, -0.38, 1, 1, 1, 1, 1, 1, -0.7]`, stepped end `[-0.65, 1, -0.45]` | Twelve tall principal bays and one in the stepped end, three full rows and a small top row. The corner stair has a separate narrow slot in its taller pier |
| Sanguszki centre projection | Main `[-0.3, 1, 1, 1, 1, -0.3]`, flanks `[-1.35, 0.65, -0.55]`, `[-1]` and `[-0.25, 0.6, -0.25]` | Four regular central axes, small high openings, narrower flank slots and small lower lights to either side of the recessed entrance |
| Sanguszki east range | `[-0.4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.48]` | Eleven regular bays with four casement ranks and a short attic row |
| Zakroczymska corner and west return | `[-0.5, 1, 1, 1, 1, 1, -0.65]` | Five full bays, three tall ranks under the clerestory. The corner entrance is the accent, with brown-grey end piers and a shallow canopy |
| Wójtowska west and centre | West `[1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1, 1]`, low toe `[-1.2, 0.8, -0.7]`, centre `[1, 1, 1, 1, 1, 1, 1, 1, -0.4]` | Four ranks to each main run, with a short lower row at the centre. An independent stair slot rises beside the two short connector bays |
| Wójtowska southeast hall | `[-0.18, 1, -0.18]`, `[-0.12, 1, -0.12]`, `[-0.15, 1, -0.3]` | Three fields of horizontal ribbons under the barrel hall. On the court return the grouping is `[-0.32, 1.2, 1, 1.15, -0.35]` |
| Rybaki return | South `[-0.34, 1, 1, 1, 1, 1, 1, -0.45]`, north `[-0.45, 1, 1, 1, 1, -0.28]`, end `[-0.54, 0.48, -1]` | Six and four tall bays over the falling street, and a narrow corner axis. The short clerestory follows the principal bays |
| Reception pavilion | `[1, 1, 1]` on the short plain faces and `[1, 1, 1.25, 1.25, 1]` on the long backs | One low glazed row under the fascia. The angled corner carries the glazed entrance on both faces |

Use narrow `kit_lesenes` between principal axes, a darker `kit_shade`
base band, and a shallow brown-grey `kit_ledge` with shade below the
roofline. Use square `kit_gateway` recesses and shallow canopies on the
accent corners. Court walls use plain `kit_panes`, kept clear of the
roofed-over joins. The facade has no residential balconies or loggias.

## 4. Roof

The corrected `refs/pwpw/3dtiles/pwpw_top.png` shows predominantly grey
membrane with pale parapet edges. Keep the long west and northeast
ranges shallow, with the inner crossing roofs higher and the east
return lower. Read the southeast roof as a low box with one blue-grey
barrel mask, a pair of pale long shoulders and two grouped roof rooms.
The west service hall supports grouped grey ducts and a muted blue
equipment band. Keep a sparse set of higher stair and lift boxes around
the centre court and small blue-grey volumes where equipment occupies
the north end of the larger east court. The crane in the tile survey is
temporary. The red roofs belong to surrounding housing.

## 5. Colour and material

The [Sanguszki Mapillary view](https://www.mapillary.com/app/?pKey=147580044024285)
shows the pale limestone-toned wall, brown base panels and dark metal
frames in the same light. In game use pale warm stone `#d4ccba`, deep
brown-grey base accent `#8d7e6d`, and charcoal frames `#434947`. Use
blue-grey reflecting panes in M_PANE. Main roof membrane is `#626870`
with a slightly lighter ridge, plant boxes are `#92958e` and the barrel
is zinc blue-grey `#46545e`. Use M_STONE for all massing and M_PAVILION
for the reception glass. The boundary plinth reads muted pink-grey
stone beneath a dark grille.

## 6. Ground

The raised west end follows Zakroczymska. The Sanguszki forecourt steps
down toward Rybaki, with the detached reception under the factory
front. Use a shallow stone plinth along the public boundary, with two dark
rails, plain spaced uprights and a gap at the forecourt entrance. Keep the road and
pavements clear and the two open courts open to sky. The Wójtowska back
stands above the separate school and residential rows. Use no on-screen
name or logo.

## 7. Night and hours

Night check: no night photo (Sanguszki address, factory name and illumination searches found daylight views or one-off event coverage), family default

Family: office tower

Profile: industrial

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Outer glazing of the detached Sanguszki reception | warm cream #e5c996 | dusk to dawn | kit_lobby |
| stairwells | Narrow glazed slots in the west corner and Wójtowska stair block | soft warm white #e6dac2 | dusk and evening, west landing stays lit after midnight | kit_stair_strip with kit_night industrial and existing M_PANE work ranks on the low landings |

By day and in rain: Low west sun warms the Zakroczymska corner and
the upper west roof edges while the larger north panes take on cool
sky tones. In rain the warm reception glazing stands out above the
dark forecourt. The street lamp lights a small area of wet pavement.
The plant reads mainly dark between scattered low windows. The lamp
is brightest, followed by the reception glazing and stair landings,
then the light on the pavement.

## 8. Detail level and budget

L2 triangle budget 5650. The budget exception covers a single merged
model for an entire multi-wing factory block and its public fronts.
The lean pre-build estimate is 5222 triangles, including 1050 for
massing and allowances for the simple roof plant and boundary. The
budget includes the facade plan and the signed massing. Review the top
and eight orbits, then use street closeups at day, dusk, evening, dead
of night and in the rain.

```sh
python3 -I tools/facade_budget.py casement:284 casement_dressed:130 panes:230 lesenes:1:72 ribbon:12:6 shade:24 gateway:3 canopy:2 --base=1050 --budget=5650
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| west-ranges | stepped prisms and shallow deck | 84 m and 80 m long, four to five street levels | Sanguszki approach, Zakroczymska and south back | M_STONE limestone-tone and grey membrane | Long range of the works seen from Konwiktorska |
| center-ranges | projecting north block, two narrow spines, southern range and stair prisms | roof group about 20–24 m above west datum | around the centre court | M_STONE stone and grey membrane | Projecting centre and open light court |
| east-ranges | lower return, stepped hall, two roof shoulders and barrel | 66 m return, 36 m long hall, barrel about 12 m across | beside Rybaki and southwest of the wider open court | M_STONE and blue-grey barrel | Drop toward the river and distinctive roof |
| west-hall | low roof with grouped plant boxes | about 62 × 20 m | between west street ranges | M_STONE muted dark roof and light grey plant | Lower busy roof below the old wings |
| reception | low polygon prism and roof | roughly 36 × 16 m | across the Sanguszki forecourt | M_STONE and M_PAVILION | Detached flat-roofed entry pavilion |
| wall-foot | sloping stone plinth and plain rails | 0.8 m plinth and 1.1 m grille | Sanguszki public boundary | M_STONE pink-grey stone and charcoal | Low, fenced perimeter |
| street-bays | kit_rhythm, kit_casements, kit_ribbon and kit_lesenes | four or five levels, following the rhythm table | all street elevations | M_STONE and M_PANE | Industrial openings and pale vertical piers |
| court-bays | kit_panes | rows by the volume's visible storeys | inner court elevations | M_PANE | Quiet walls around the voids |
| base | square kit_gateway, kit_canopy and kit_shade | shallow entrance recesses and canopies | reception and public faces | M_STONE and M_PAVILION | Recessed entrances and dark base band |
| night | kit_lobby, kit_stair_strip and ranked low panes | reception and narrow slots | Sanguszki and Wójtowska | M_PAVILION and M_PANE | Warm local light and dark factory silhouette |
