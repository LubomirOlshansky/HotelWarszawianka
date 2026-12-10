# Gmach Nowy Lotniczy

## Identity

The 1956–59 extension on Aleja Niepodległości 222 continues the aviation frontage northward. Its warm-grey teaching bar, recessed shared gateway and low, wide hangar make an L around the campus court. The deep street windows in the base differ from the shorter teaching rows above. [PW campus profile](https://www.pw.edu.pl/kampus/gmach-nowy-lotniczy)

## Massing

3D check: refs/pw_nowy_lotniczy/3dtiles/pw_nowy_lotniczy_top.png 2026-12-01

Survey box `-1300,1335,-1239,1427`. The tileset loses the western half of the block to a blurred tile. It shows the east side of the court and the separate roofs of Elektrotechniki. Use the GUGiK height levels and PW's division into teaching space and hangar for the obscured part, then the street photos for the height of the street wing and the recessed gateway.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Gmach Nowy Lotniczy at −1262, 1382 | 20 corners, 58 × 34 m envelope, 1667 m² total, tag 14.2 m, LoD2 bands about 11 and 19 m | The named L occupies the blurred strip west of the visible campus court. The street frames show the higher bar above a tall base | fixed: split into teaching bar, hangar and recessed gateway |
| Teaching bar and north head | Approx. 17 × 45 m, with a 33 m-wide north head in the LoD2 upper band | Four rows including tall ground openings on the avenue, approximately 4 × 3.7 m plus the tall base and roof. Roof unseen under the seam | fixed: keep the north head, 16.8 m eaves, low 17.8 m charcoal hip |
| East hangar | Approx. 18 × 30 m, within the 11 m LoD2 band | Campus side under the seam. PW identifies a separate hall with two main levels, and the LoD2 shows two raised transverse rooflights | fixed: lower 9.5 m dark deck with two rooflight housings up to 11 m |
| Gateway to Lotniczy | Recessed 13 × 14 m appendage within the named outline | Tree cover in the street frame masks part of the stone surround. The bar steps back at the dark entrance | fixed: keep the recessed lower 16.0 m link and leave a deep entry throat beneath it |
| Part at −1284, 1336 | 6 corners, 3 × 3 m, 8 m², tag 3 m | Small separate corner object under the seam, no visible connection to the school | not ours: street-side structure |
| Gmach Elektrotechniki east of the court | Named slab and west laboratory wing, separate LoD2 runs and Row 79 model | Dark flat roofs with equipment visible east of the tile seam, across the alley | not ours: retain the electrical engineering landmark and the gap |
| Gmach Lotniczy south of the gateway | Separate named outline, same LoD2 run | Continuation of the avenue frontage on the opposite side of the recess | not ours: separate `pw_lotniczy` model |

The named outline supplies the OSM replacement. The campus cut removes the Nowy Lotniczy portion of the LoD2 run without reaching Elektrotechniki.

## Facade

Read the avenue front in `map_4748182702078065.jpg`, `map_1263358664201794.jpg` and Fotopolska photo 996865. From the north corner to the gateway use the following provisional rhythm through the tree cover `[1,1,1,1,1,1,1,1,1,1,1.15,1.15,-0.7]`. The north end reads as a shorter range `[-0.8,1,1,1,1,-0.8]` in partial obliques. The upper courses take pale `Bars.CROSS` sashes. At grade draw tall paired casements with a transom in the same axes. The viewpoint towards the gateway shows the opening and one narrow teaching stack, `[-0.5,1.1,-0.65]` above the entry. Use `kit_gateway` for the tall rectangular opening with a stone head and plinth, and a dark plain glazed closure set inside. Court faces can use an even grid of tall panes with a broad blank lab wall and four larger hangar openings.

## Roof

In `refs/pw_nowy_lotniczy/3dtiles/pw_nowy_lotniczy_top.png` the missing west tiles also hide the hangar. The open-data height plan shows the tiny rise over the tall teaching bar and two raised blocks across the middle of the lower hangar. Keep a low charcoal ridge and a pair of low, grey rectangular rooflight volumes. Keep the stone gateway top just below both street cornices. Avoid roof furniture beyond these visible mass breaks.

## Colour and material

Warm grey brick wall `#a29684`, brown-grey gateway recess `#665c53` and cream sash `#e1dfd5` with cool grey glass `#788d94`. Roofs use charcoal `#545962` and the two low housings use subdued blue grey `#68717a`. Use `M_STONE` on roof and masonry and `M_PANE` on window fields.

## Ground

Keep the west setback as a grass and pavement strip. The entrance is the common passage under the recessed stone gateway off Aleja Niepodległości. Preserve its setback behind the long street line. Use a plain original “Pracownie Lotu” plaque only if Phase 2 needs a direction cue.

## Night and hours

Night check: no night photo (address and building-name searches found day exteriors and institutional notices), family default

Family: office tower

Profile: public_dark

Weekday hours are 06:00–22:00. Teaching weekends use 07:00–20:00. The ordinary teaching windows are sparse by evening and fall dark after classes. The entrance below the gateway carries the evening cue.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | glazed doors set inside the gateway on the avenue | warm cream | dusk until closing | kit_lobby with closing rank |

By day and in rain: Late sun warms the street cornice and catches the taller base glazing. The brown stone of the gateway shades the door, with a small warm patch on wet paving at dusk.

## Detail level and budget

L2 triangle budget 1250. The signed massing used 93 triangles. The Phase 1 estimate was 1105 triangles and the Phase 2 mesh uses 995.

```sh
python3 -I tools/facade_budget.py casement_dressed:62 panes:35 curtain:1:18 gateway:1 shade:14 chimney:4 --base=165 --budget=1250
```

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| teaching | L-shaped prism and shallow hip | 45 m long, 33 m at the north head, 17.8 m ridge | avenue and north edge | M_STONE warm grey and charcoal | higher avenue mass |
| hangar | lower flat prism | about 18 × 30 m, 9.5 m eave | east side against the school bar | M_STONE grey and charcoal | low volume facing the court |
| rooflights | paired shallow housings | two 12 × 4 m groups to 11 m overall | hangar roof | M_STONE blue grey | lower roof silhouette |
| gate | raised prism over recess and kit_gateway dressing | 13 × 14 m, 16.0 m high | south connection | M_STONE brown-grey stone | link behind avenue plane |
| teaching_sash | kit_casements CROSS and kit_shade | three shorter upper rows, taller ground row | avenue and north end | M_PANE cream sash and M_STONE | stacked classroom bays |
| court_glass | kit_panes and kit_lobby | ordinary lab openings and recessed gateway glass | inner court and gate | M_PANE and closing-rank M_PANE | transparent teaching and workshop base |
