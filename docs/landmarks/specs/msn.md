# Muzeum Sztuki Nowoczesnej (MSN)

## 1. Identity

Marszałkowska 103, game centre (-1022.4, 100.15), on the west side of Marszałkowska. The museum faces the street to the east and Plac Defilad to the west. The museum's `msn-corner-and-base.jpg` shows the entrance marked MSN. Site `msn` in `game/scripts/landmarks/centre.gd`.

Thomas Phifer's museum opened in October 2024. Read the long white box above a short row of deep piers, the shadow seam with thin ribbon windows, the large recessed city room, and the pale roof with distinct fields of glazing and two dark light wells. The numbered photos, orthophoto and museum photographs are in the mounted reference pack. The street capture and 3D Tiles are in the working reference tree.

## 2. Massing

3D check: refs/p1_marsz/3dtiles/p1_marsz_top.png and refs/p1_marsz/3dtiles/p1_marsz_h090.png, refs/msn/ortho.jpg 2026-12-26. No 3D view of the completed museum in the saved Tiles. The top and orbit show the earlier car park. The GUGiK ortho shows the completed roof. Finished street photos 3 and 4 establish the elevation and the east photo with the galleries lit checks the seam.

Local u points along the building toward Złota, along (0.3445, 0.9388) in game x,z. Positive v faces Plac Defilad. The upper outline is 103.7 × 39.8 m.

| Volume | Map | 3D view and finished photo evidence | Verdict |
| --- | --- | --- | --- |
| Glazed ground floor | h 5 m, mapped 92 × 28 m, centre (-1019, 103) | Finished photos show a low glazed core behind the piers | match with the 3.5 m soffit from street scale |
| 29 ground piers | 1 × 3 m parts tagged h 5 m | Deep fins under the overhang, turned at the ends | match in plan and shortened to the soffit |
| Lower gallery box | h 12.5 m, mapped outline 104 × 40 m | Edge sits about 0.4 m in from the upper box | match with lower wall inset and top at 12.5 m |
| Seam | h 13.8 m, inset 103 × 38 m part | Recessed at the gallery break, glazing in four runs | match with y 12.5–13.6 m and 0.8 m inset |
| Upper gallery box | h 26 m, mapped outline 104 × 40 m | Plain white box with a raised edge over the south-west end | match at 26 m with edge rising to 27.1 m on the west and south |
| Proud south-east panel | Within the mapped outline | Photos 3 and 4 show the panel higher and in front | match with 0.4 m projection and 27.4 m top |
| North-west corner block | h 8 m base and h 26 m upper parts at (-1062, 54) | Standalone-looking projection with pale glazed top, seen from the Palace and in the ortho | match as a joined block up to 25 m |
| Roof construction | Upper outline only | Pale service routes amongst glazing banks, two dark wells and paired circular fan heads in the ortho | fixed by giving the glazing its separate footprints and modelling the fan heads |

## 3. Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| East (-v) | Marszałkowska | 90 | refs/msn/street/map_1059372212356439.jpg, refs/msn/4.jpg | yes | Long shadowed seam with ribbon windows, deep city room and a small upper window toward Świętokrzyska |
| West (+v) | Plac Defilad | 270 | refs/msn/3.jpg, refs/msn/1.jpg | yes | Broad upper window, entrance cut, two thin seam ribbons and a glazed base behind piers |
| South (+u) | Złota | 0 | refs/msn/4.jpg, refs/msn/3.jpg | yes | Proud corner panel and paired big upper and narrow lower windows |
| North (-u) | Świętokrzyska | 180 | none (no usable finished street photo of this elevation in the reference pack) | no | Upper and lower openings retain the placement from the November 2026 study |

Most gallery walls are blank. Tall openings keep a 0.4 m recess. The city room and the Plac Defilad entrance recess 3 m. Straight mullions of dark metal are built with `kit_curtain_grid`. Each bay count below is a modelling count at driving scale. Both north-end openings retain the existing single glazed surfaces.

| Face | Opening | Along (m) | Height (m) | Bays |
| --- | --- | --- | --- | --- |
| East | City room, upper north | u -4.2…9.8, -33.4…-30.3 | 15.7–20.9, 15.5–19.5 | 6, 2 |
| East | Lower central, southern, northern | u -7.7…-0.3, 16…23.4, -32.4…-30.3 | 6.8–9.7, 6.8–9.7, 6.8–9 | 3, 3, 1 |
| East | Southern and northern ribbon runs | u 18…51, -45.5…-0.5 | 12.6–13.5 | 10, 14 |
| West | Wide gallery window and entrance cut | u -9…9, 14…23 | 15.2–20.8, 3.5–10.5 | 7, 4 |
| West | Lower central and northern | u -9…3, -27…-24.5 | 6.8–9.7, 7.3–9.5 | 5, 1 |
| West | Northern and southern ribbon runs | u -43…-31, 20…49 | 12.6–13.5 | 4, 9 |
| South | Upper and lower pair | v -7.5…-1.5, -3.3…-1.5 | 15.3–20.5, 6.3–10.4 | 4, 1 |
| North | Upper and lower pair | v -15…-9, -14…-11.5 | 15.6–22, 6.8–9.3 | 1, 1 |

## 4. Roof

The concrete deck reads as one flat plane at 26 m with a stepped south-west edge. Eight shallow glass fields show the north bank, the two sides above the centre, and the broken southern banks. Pale lanes and the broad central service area remain visible between them. The dark wells are approximately 8 × 8 m at (u 5, v 5.3) and 6.8 × 6.8 m at (u 31.5, v 0.7), just above the deck. The two fan heads sit north of the first well on a low just-visible housing at (u -12.2, v 2.2) with a duct on its plaza side. The roof has a clean east edge.

## 5. Colour and material

| Part | Colour | Material |
| --- | --- | --- |
| White concrete, fins and soffit | #ebe9e3, shaded inside the cuts | M_MEMBRANE + 0.5 on washed walls, M_STONE on ledges and trims |
| Seam, ribbons and frames | #c9c8c2 seam, #526872 ribbons, #4f5e61 frames | M_STONE and M_PAVILION |
| Main glazing | #8fa9b6 windows, #a9c3cd lobby | M_PAVILION |
| Roof and light wells | #d9d8d2 deck, #b8c7cb banks, #4d7387 wells | M_STONE, M_GLASS_ROOF + 0.75, M_MEMBRANE |
| Plant | pale aluminium and grey with dark fan heads | M_STONE |

## 6. Ground

White fins at the mapped pier positions face Marszałkowska, Plac Defilad and both ends. They stand in front of the 91.6 × 27.9 m glazed core under a white soffit. The museum footprint provides the collision edge. The paving and planting are the square's.

## 7. Night and hours

Night check: refs/_f/warsaw-needed-photos/pkin-surroundings/P2-msn/msn-elevated-facade.jpg 2026-12-26. The museum's twilight elevation shows warm galleries behind the ribbons and glazing. The dark roof and wall wash follow the prior night study documented in `docs/landmarks/msn.md`.
Family: floodlit stone
Profile: palace_warm

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| flood | White gallery walls, white piers and soffit | Soft pale white | Game night cycle | Shared M_MEMBRANE + 0.5 wall wash |
| lobby | Ground glazing, recessed windows and thin seam ribbons | Warm interior behind neutral daytime glass | Dusk through game night | M_PAVILION and `kit_curtain_grid` |
| crown | Glass banks and wells across the deck | Banks dark with faint cool panes, dim cool wells | Game night cycle | M_GLASS_ROOF + 0.75 banks and M_MEMBRANE wells |

By day and in rain: Low afternoon sun catches the white panels above the square. The darker ribbons stay legible. Warm lobby glass and pale concrete wash reflect in the wet paving.

## 8. Detail level and budget

L3. Triangle budget 956 (796 measured, rounded up with 20% headroom for the window frames and roof). Geometry is merged into the shared building surface.

## 9. Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| core | Glass walls | 91.6 × 27.9 × 3.9 m | Centre at grade | M_PAVILION | Recessed ground floor |
| soffit | Four downward planes | 102.9 × 39 m outer plan | y 3.5 m | White concrete | Floating box |
| fins | 29 boxes | 1 × 3 × 3.9 m | Mapped pier rows | White concrete | Pilotis |
| lower | Cut wall box | 102.9 × 39 m | y 3.5–12.5 m | White concrete | Stacked volumes |
| seam | Inset wall and ribbons | 102.1 × 38.2 × 1.1 m | y 12.5–13.6 m | M_STONE, M_PAVILION | Long thin glazing |
| upper | Cut wall box | 103.7 × 39.8 m | y 13.6–26 m | White concrete | White upper volume |
| south_panel | Projecting box | 0.4 × 12 m plan | u 51.85…52.25, v -19.9…-7.9 | White concrete | South-east step |
| upstands | Two edge boxes | 0.4 m thick, 1.1 m high | West edge u 8…51.85 and south end | White concrete | Raised south edge |
| openings | Reveals and glazed frames | 1.8–18 m wide | Facade table above | White concrete and M_PAVILION | Deliberate gallery apertures |
| corner | Box, glazed top | 12.45 × 10.5 m plan | u -64.3…-51.85, v 16.5…27 | White concrete and M_GLASS_ROOF | North-west projection |
| banks | Eight gridded fields | 8.1–21.5 m along u | Roof y 26.06 m | M_GLASS_ROOF + 0.75 | Glazing interrupted by pale lanes |
| wells | Two square rooflights | 8 m and 6.8 m wide | Roof y 26.36 m | M_MEMBRANE and aluminium | Two dark wells |
| plant | Fan housing, two round heads and duct | 6.2 × 3.3 m housing | u -12.2, v 2.2 | M_STONE | Roof plant |
