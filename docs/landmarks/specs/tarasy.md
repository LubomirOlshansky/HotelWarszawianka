# Złote Tarasy

## 1. Identity

Złote Tarasy, ul. Złota 59, Warsaw (game -1434, 370, site `tarasy`). The mall occupies the
south side of Złota between Emilii Plater, Al. Jana Pawła II and Warszawa Centralna. Its main
glass frontage faces the station plaza. The Jerde Partnership complex opened in 2007. The
Emilii Plater night photo `refs/tarasy_e/street/map_1203634073428722.jpg` shows the mall sign
above the entry.

The glass canopy falls between the two curved Lumen wings and the tower. Skylight rises
105 m at the east edge. A white ring around the drum's blue oculus, the teal cinema roof and
the small white oval pavilion mark the station side.

## 2. Massing

3D check: `refs/p1_zt/3dtiles/p1_zt_top.png` and `p1_zt_h000.png`, `p1_zt_h045.png`, `p1_zt_h090.png`, `p1_zt_h135.png`, `p1_zt_h180.png`, `p1_zt_h225.png`, `p1_zt_h270.png`, `p1_zt_h315.png`, 2026-12-26.

Game x is east and z is south. The heights are relative to the median ground around the complex.
The north and west office wings keep their mapped plans. The roof footprint follows the hall,
drum and office edges visible from above, with the atrium floor as the mapped reference.

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Canopy | Eight overlapping 22–35 m parts, over a 3 m atrium floor | One roughly 107 by 109 m sheet with nine rounded lobes, soft creases and a low sweep toward the station | Fixed with a continuous height field about 6–32 m above grade, with the broadest crests in the centre and beside Skylight |
| Lumen north | 25-point arc, 17–55 m, around (-1434, 370) | Dark windows between grey bands, recessed upper floor and a long plant shed | Match the arc and the 2.2 m roof setback |
| Lumen west | 36-point arc, 17–55 m, around (-1524, 412) | Longer crescent, solid end cores, a row of plant on the roof | Match the arc, with plant spaced along its outside curve |
| Skylight | 21-point 105 m footprint, around (-1385, 430) | Flat high east roof, narrow low glazed west end with an oval hood, curved south face and straighter north and east faces | Fixed the roof split and glazing on the west face |
| Podium | Mostly 14–18 m with two 27 m plates on the Skylight side | Pink-brown corner returns among pale stone panels, dark lower glazing and dark terraces | Match the volumes and make the solid cladding and openings legible |
| Drum and lift box | Drum 30.5 m at (-1459, 476), lift box 28 m beside it | White ring and dark blue oculus, square lift roof behind it | Match the south edge landmarks |
| Cinema and station wing | Hall 35–36 m, teal roof volume at 40 m, small oval at 41 m | Low teal hip and a pale oval pavilion with gravel and vents in between | Match the roof volumes and add the duct and plant row on the flat plate |
| Station canopy and Złota 44 | Separate mapped volumes south and north of the site | Visible beside the mall in the top and orbit views | Not ours because they belong to independent sites |

## 3. Facade

The podium has grey-beige panel fields, pink-brown corner stone, dark storefront glass and
three coping levels. Deep-set glass in framed door bays and a light strip mark each entrance.
Emilii Plater's louvres read as light horizontal bars across a darker field. The station front
pairs the low glass sweep with a striped drum, a rose stone base and dark parking mouths.

Both Lumen arcs repeat a 3.2 m floor pitch, with 1.76 m dark glazing between grey stone spandrels.
The upper glazing sits behind the 0.8 m parapet. At Skylight, punched windows sit in horizontal
grey rows on the outer faces and narrow vertical slits mark three rows in the base. A blue-green
belt projects slightly between 20 m and 33 m. Glazing continues up the atrium-facing west flank
below the hood. The existing screen occupies the street-side corner.

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| North | Złota | 180 | refs/tarasy_n/street/map_290725636116407.jpg, refs/_f/warsaw-needed-photos/pkin-surroundings/W3-tarasy/lumen-curved-front.jpg | yes | Outer Lumen ribbons and stepped cap, pink corner and dark corner entry |
| East | Emilii Plater and the Palace | 90 | refs/skylight/photos/01.jpg, refs/tarasy_n/street/map_2909087812705418.jpg | yes | Narrow window rows, grey stone, dark ground glass, louvres by the north corner |
| South | Warszawa Centralna and station plaza | 0 | refs/tarasy/2.jpg, refs/_f/warsaw-needed-photos/pkin-surroundings/W3-tarasy/glass-wave-street-level.jpg | yes | Low triangular glass sweep, drum rings and contrasting pink and beige podium |
| West | Al. Jana Pawła II | 270 | none (available street photos miss the outer west face) | no | West Lumen curve, teal side wing and masonry read in the h045 and h090 aerials |

The Skylight, Tarasy and photo-pack files in this table are also in the project-files reference library.

## 4. Roof

Nine rounded caps blend with a smooth maximum into soft creases. Normals follow the height
field. The roof meets the walls at the existing eave line and shares its perimeter vertices
with the glazed skirt, which reaches the floor. Toward the plaza the eave falls from 18.2 m
to 6.4 m. The triangular lattice follows the 3 m mesh, drawn at half strength, independently
of the mesh triangles.

Estimated crest centres and radii from `p1_zt_top.png`, in game metres.

| Lobe | Centre x | Centre z | Radius |
| --- | ---: | ---: | ---: |
| North | -1458 | 389 | 11.0 |
| North-west shoulder | -1479 | 399 | 9.5 |
| West | -1498 | 416 | 10.8 |
| Cinema side | -1491 | 439 | 11.4 |
| Beside the drum | -1471 | 455 | 8.8 |
| Centre | -1461 | 427 | 12.5 |
| Beside Skylight | -1435 | 405 | 12.2 |
| East shoulder | -1426 | 430 | 10.5 |
| Station sweep | -1433 | 452 | 10.0 |

The flat roofs use subdued gravel or membrane colours. Lumen carries a pale service shed,
dark skylights and a line of air-handling boxes. Skylight's east deck sits behind the parapet
and holds a bank of cooling units, a low duct and two slender masts. Its silver oval hood
sits over a glazed collar in the west scoop. The cinema plate has a short plant row and vents.
Raised skylights punctuate the lower terraces.

## 5. Colour and material

| Part | Colour | Shared material |
| --- | --- | --- |
| Wave and glazed skirt | Vertex colours from slate #4a5d78 in the creases to #6a7f9c on the crests. Daylight lattice about 12% brighter than the glass. Skirt #41596a | M_GLASS_ROOF + 0.5 and M_PAVILION |
| Podium | Grey-beige #b5ad9f, rose #a9756c, dark glass #364652 | M_STONE and the retail glass codes |
| Lumen | Stone #9c9f9d, glazing #3d5260, gravel #6c6c65 | M_STONE and M_GLASS |
| Skylight | Panel grey #95999a, blue-green #4c6b76, gravel #686b69 | S_PUNCHED, SKYLIGHT_BELT, M_STONE |
| South roofs | Teal hip, white drum ring, navy oculus, grey-brown flat roofs | M_STONE and M_GLASS_ROOF |

The refit uses the merged city building surface and its shared material. The frozen older
Adreno shader draws the wave as continuous glass with amber interior light.

## 6. Ground

The existing mall and atrium collision follows the main footprints and the glass perimeter.
The station-side parking portals follow the grade under the two P boards. The short visible
aprons meet the mapped pavement. Vehicle routing and the separate plaza site follow the map.

## 7. Night and hours

Night check: `refs/tarasy_e/street/map_1203634073428722.jpg` and `refs/_f/warsaw-needed-photos/photos/008-zlote-tarasy-night-3.jpg`, 2026-12-26.

Family: screens and shop glass + office tower

Profile: retail_podium (office_rows in the tower base and office glass on the upper levels)

The photos show bright entrances and signs below scattered warm office groups. The upper
Skylight parapet and plant read as a dark silhouette. The established amber interior effect
remains in the wave material.

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| Lobby | The four mall doors and their glazed transoms | Warm neutral white | Dusk and evening, dimmer after closing | `kit_lobby` with closing hours |
| Edges | Entrance canopy fascia | Warm white | Dusk to dawn | M_LAMP strip 5 cm proud of the front |
| Crown | Atrium canopy and lattice under the office wings | Amber glass and gold lattice | From dusk while the shared night lights are on | M_GLASS_ROOF + 0.5 |
| Stairwells | Three low rows under Skylight's glass belt | Warm to neutral | Office occupancy schedule | `kit_night("office_rows")` and `kit_panes` |
| Letters | Mall name and parody shop signs | Gold and the existing sign colours | Dusk to dawn | Existing merged letters and lightboxes |
| Screen | Skylight's Emilii Plater corner | Changing hues | The existing screen loop | Existing corner screen |

The shop glass uses `kit_shop_band` with `Use.RETAIL`. The two Lumen wings and Skylight
upper glass use the shared office hours.

By day and in rain: Low sun catches the grey bands and the curved roof in blue-grey patches. Wet pavement picks up the warm entrances and the street-side screen.

## 8. Detail level and budget

L3 with a complex-wide triangle budget exception for the two office wings, tower, mall and
atrium canopy. At 60–260 m across, prioritise the canopy silhouette, roof equipment, glazing
rhythm and stone colours. The finished mesh measures **13409** triangles, including **2574**
for the wave and skirt. The site budget is **16091**, the measured mesh plus 20% rounded up.
Round 1 measured **12614** site triangles.

## 9. Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| Canopy | Continuous height field with nine rounded caps | About 107 × 109 m | Atrium to the station plaza | M_GLASS_ROOF + 0.5 | Slate crests, soft creases and fine 2.5 m triangular lattice |
| Skirt | Welded perimeter glazing | From pavement to the eave | Canopy perimeter | M_PAVILION | Glazed transition to the stone base |
| Lumen | Two arcs with mitred glazed ribbons | 17–55 m | North and west | M_GLASS and M_STONE | Grey spandrels, stepped top and plant |
| Skylight | Tower shaft and projected belt | 105 m to high deck | Emilii Plater | S_PUNCHED and SKYLIGHT_BELT | Grey window rows, glass west flank |
| Skylight hood | Oval cap and short glazed collar | About 10 × 7 m | West roof scoop | M_STONE and SKYLIGHT_BELT | Silver hood below the east parapet |
| Podium | Stepped solid and glazed volumes | 14–18 m | Street perimeter | M_STONE and retail glass | Mixed stone, shop bays and canopies |
| Parking | Two portals and graded aprons | 5.8 m per portal | Under the station-side P boards | M_STONE | Dark mouths in stone frames |
| Roof equipment | Parapets, skylights, boxes and ducts | 0.32 m and larger | Terraces, Lumen, Skylight and cinema | M_STONE, M_GLASS_ROOF | Breaks up the visible roof planes |
| Drum and cinema | Ring, teal hip and small oval | 30–41 m | Station and west side | M_STONE and M_GLASS_ROOF | White oculus rim and two distinct cinema roofs |

Historical passes follow. The sections above describe the current model.

## Update 2026-11-05 (F's photos + the Mac gather, refs/skylight/REPORT.md)

- **Skylight** (`_tarasy_skylight`): light silver-grey cladding with a dark window dash per floor (not
  a blue-green curtain wall); 26 floors of about 3.3 m, 105 m as mapped; dark lobby glass with a 5 m
  canopy; a 4-floor glazed belt at 20-33 m. The lit glass frustum crown is gone: the east half
  of the roof stays at 105 m, the west half is scooped to 100 m with an oval glass cap.
- **The screen block**: the mapped plate over the entrance (x -1409..-1368, z 437..449) is a graphite
  box 17 to 38 m; the 3D LED screen (`tarasy_screen.gd`) hangs on its south face and curved west
  return, an L in plan, 44 x 20 m.

## Update 2026-11-11 (F: "it's actually blue glass", the screen is an L on the corner)

From F's 19 photos and an aerial view (reference only, never in the repo) and the orthophoto:

- **The wave** (`_tarasy_wave`): blue-grey glass, not gold. Its lattice is now equilateral triangles of
  about 3.2 m (rows offset half a pane), each pane flat with its own normal and a little colour of its
  own (a few in sky-pale glass), white steel bars along the pane edges (building.gdshader `glass_roof`'s
  pane mode, branchless: the budget stays at 502 of 505). The eight domes stand at different heights
  (21-36 m) so the silhouette is asymmetric, highest over the middle and falling to the south sweep.
  At night the bars glow pale blue and the panes warm.
- **The screen** (`tarasy_screen.gd`): moved from the plate's west end, where it curved, to Skylight's
  south-east corner over the street entrance: an L of two flat faces, the wide one (17 m) facing the
  station and the crossing, the return (10 m) facing Emilii Plater, 11.5 to 25 m up. The loop
  (`led_screen.gdshader`) is the tabby cat leaning out (its tail round the corner), the game's own
  promo (AROUND WARSAW over a striped sunset and a skyline with the Palace on the return) and the
  NOSE. agency's blue blocky mark popping out of a light box (F asked for it by name). The flowers are
  gone. The plate under it is a plain grey box again, with the mall's gold name on it as a parody
  (ZŁOTE big, TARASKI small).
- **The sunken plaza** on the station side (looked like a hole: the 10 m terrain grid had a pit there):
  a SUNKEN ring (`map_builder.gd` "tarasy_plaza", style `shops`) 6 m under the street, brick retaining
  walls with lit shopfronts along their foot, railings round the top, umbrellas on the floor; the grand
  stair from Emilii Plater down its east side ("tarasy_stair"); the grid nodes round it held up to the
  street (`GRID_HOLD`) so the terraces and pavements stay level.
- **The guitar** (`_tarasy_guitar`) at the Emilii Plater corner: a red guitar sign about 11 m tall on a
  black foot, cream badge "HARD BLOK CAFE" (parody), and the café's own sign over its terrace along the
  podium's south face with four white umbrellas (`_tarasy_cafe`).

## Update 2026-11-11 (2): the whole complex (F: "not only the roof")

- **Ground level.** The site's height is the median ground of its zone (`_median_ground`), not the lowest
  point: the car park ramp dips the zone to about 11 m while the streets are 14-16 m, and the shop floor sat
  under the pavement.
- **The podium** (`_tarasy_podium`): a 4.6 m glass shop floor over each part's mean ground (pavilion glass,
  lit warm at night), then sand stone (#dccaa2) to the terrace in the re-clad skin (S_PUNCHED: pale bands
  with punched windows, so the mass is not a blank block by day and has lit windows at night). Planted terraces get a 1.1 m glass rail.
- **Ledges** (`_tarasy_ledges`, `_tarasy_ledge`): the podium parts that span a level are merged into one ring,
  simplified (short and near-straight edges dropped, so no slivers fight) and drawn as a top and a front
  only: a 1.5 m canopy over the shops whose front is a warm lit strip (#f6e7c2) under a dark top, a pale
  ledge at 9.8 m and a cornice at 15.9 m.
- **Lumen** (`_tarasy_lumen`): ribbon glass (#7ea3c0) to 3.6 m under the top, a 1 m white parapet, the top
  floor stepped back 2.2 m, a plant box stepped back 6 m.
- **The drum**: blue-grey pavilion glass (#7f9fb4), warm from inside at night, with the deck roof.
- **Shop boards** (`_tarasy_shops`, `TARASY_BOARDS`): lit boards over the canopy with parody names: ZARAZA
  (black) and H·M·M (red) by the Emilii Plater entrance, MULTIKINKO (pink) on the Złota side, a red
  WYPRZEDAŻ banner on the station side. The mall's name is bigger (ZŁOTE at 1.2, TARASKI at 0.7).
- Budget: 9400 triangles for the site (7781 measured on the flat stub map).

## Update 2026-11-26 (3D Tiles + Street View pass)

Written by the Opus spec pass for a Sonnet builder with no photos: every observation is a value
below. Sources (reference only, gitignored, never copied, attached or committed):
`refs/tarasy_area/3dtiles/tarasy_area_top.png` (top-down, north up: the roof source) and the
eight orbit views `tarasy_area_h000..h315.png` (pitch -35, range 377 m; the towers' tops are cut
off by the frame), Street View `refs/tarasy/streetview/` (JD_1pya h000/h045: the station side;
p0yx h225/h270: the Emilii Plater entrance; vEkL2 h180: the Złota entrance; XGgOr h090 is the
car-park tunnel, ignored), `refs/skylight/streetview/` (Y9zv: Skylight and the screen from
Emilii Plater; ySX: inside the wave, the white triangle lattice).

**Top view scale (measured, use it to place anything else).** The top view is centred on game
(-1468, 412) and spans about 520 m across its 1600 px, not +-145 m: ground scale 3.07 px/m at
full size, and a thing at height h is pushed out from the centre by 434 / (434 - h). Checked on
four known plans: the drum's centre (-1459, 476), the teal box's four corners against its mapped
part (within 2 m), the white egg (-1510, 517) and Skylight's roof outline.

**What the first reading got right and wrong.** (a) Right: two teal (verdigris) roofs, but they
are the mapped parts coloured #6EBE9F: the big one is a box on the cinema hall's roof (35-40 m,
about 40 x 48 m, a very low hip, not 40 x 30 m), the "sliver" is a curved roof over the
Jana Pawła II wing on the WEST edge (not Emilii Plater, which is the east). Both are now drawn as
planted green terraces with a glass rail. (b) There is one white egg (the mapped #dddddd part on
the hall's roof, 11 x 16 m), not two domes; the other white oval is the drum's white ring, and the
third white thing is Skylight's roof cap. (c) Right: the drum's top is a white ring round a blue
glass oculus. (d) The wave shows 8 to 9 high points: the model's 8 domes match, no change.
(e) Right: two Lumen arcs; the striped band seen along their inner edges in the top view is their
courtyard facade foreshortened by the camera's perspective, not a roof element. (f) Right: the
hall's roofs are dark brown-grey with small vents. (g) Skylight's scooped roof and cap exist
already (see questions). (h) Złota 44: in its own spec.

### Keep (do not change, do not remove, do not re-colour)

- The 3D LED screen (`tarasy_screen.gd`, `led_screen.gdshader`) and its graphite block with the gold
  ZŁOTE / TARASKI names (`_tarasy_screen_block`, `_tarasy_signs`).
- The sunken plaza and the grand stair (`map_builder.gd` "tarasy_plaza", "tarasy_stair",
  `GRID_HOLD`, `_tarasy_plaza_dress` umbrellas).
- The guitar sign and the café with its umbrellas (`_tarasy_guitar`, `_tarasy_cafe`).
- The lit shop boards and their words (`TARASY_BOARDS`, `_tarasy_shops`).
- The wave: 8 domes, `TARASY_DOME_H`, the triangle-lattice pane mode (M_GLASS_ROOF + 0.5), its
  rim walls and the glass floor of the south sweep (`_tarasy_wave`).
- The podium's shop band (`_tarasy_podium` shop floor, TARASY_SHOP_H 4.6) and the three ledges
  (`TARASY_LEDGES`, `_tarasy_ledges`): every podium part stays in the `podium` array.
- Lumen's stepped top (`_tarasy_lumen`: parapet, 2.2 m setback, plant screen), Skylight
  (`_tarasy_skylight`, its cap and plant), the drum's walls, deck and rim (the oculus crown below
  is added on top of them), the red entrance boxes, the inner courtyard garden.
- Triangle budgets only go up.

### Gaps, ranked by how visible they are (helicopter, then the street iso camera)

| rank | gap | reference | now |
| --- | --- | --- | --- |
| 1 | the teal box on the hall (1876 m2 at 35-40 m, the biggest single colour field after the wave) | top, h000-h315: verdigris metal box, plain teal walls, a very low hip roof with faint fold lines, no rail | sandstone S_PUNCHED walls, green flat roof, glass rail |
| 2 | the drum's top | top, h000, h090: white ring of 20 panels, blue glass oculus with 16 white ribs and a small white hub | flat deck #a49d90 and a sandstone disc |
| 3 | the white egg on the hall's south-west roof | top, h000, h045: white half-ellipsoid, 11 x 16 m, about 6 m high | a 6 m sandstone box |
| 4 | the station-side glass band (14-35 m strip along the south curve) | JD h000/h045, h000: curved blue-grey glass with white floor bands, cantilevered about 3.5 m over the sandstone base on a white rounded soffit; two big blue parking "P" panels | sandstone S_PUNCHED, no soffit |
| 5 | the Jana Pawła II wing (west, 0-17 m) | h090, h045, top: teal glass walls, a teal roof that rolls down to a rounded eave on the street | sandstone walls, green flat roof, rail |
| 6 | the hall's flat roofs | top, h045: dark brown-grey membrane, 10 small dark vents | pale #a49d90 |
| 7 | Lumen's roofs | top: west arc 8 plant units in a row plus a lift overrun at its north end and 2 small boxes at its south end; north arc a long pale plant shed at its west end with 6 dark panels east of it | only the setback and parapet |
| 8 | the entrances' brick panels | vEkL2 h180 (Złota): a recessed red-brick panel with the mall's gold name; p0yx h225/h270 (Emilii Plater): a brick panel behind the shop names | sandstone only |
| 9 | the cinema name high on the hall's west face | h045, h090: big pink letters about 27 m up, facing Jana Pawła II | only the low MULTIKINKO board on the south |
| 10 | the lift box's open steel grid on top (south-east of the hall) | top, h000 | a plain roof |

### Additions, with values

All parts go into the site's one building surface through the existing material codes (M_STONE,
M_PAVILION, M_SKIN, M_GLASS_ROOF, M_LAMP) and the existing helpers of `facade_kit.gd`
(`_prism`, `_frustum`, `_pyramid`, `_soffit`, `_beam`, `_quad`, `kit_ledge_ring`); signs through
the existing `signs` list (words already in `neon_signs.gd`: P, ZŁOTE, TARASKI, MULTIKINKO).
No new material, light, MultiMesh, helper of the landmark's own or draw call. Colours are the
photo's mapped to the calmer palette (PAL_* where one fits, else the hex given).

1. **t26_teal_box** (the mapped part #6EBE9F, mh 35, h 40, 13 points, x -1544..-1485, z 461..512;
   match it by colour and mh 35). Walls from g + 35 to g + 40 in PAL_PATINA_COPPER #6f9a8a, M_STONE
   (plain metal, no skin). A fascia: `kit_ledge_ring(outline, g + 39.4, 0.6, #8cc0b2, 0.15)`.
   The roof: `_pyramid(outline, g + 40, g + 41.8, #82b8aa)` (13 facets: the fold lines of the low
   hip read as in the top view). No glass rail on this part (question 1). It stays in `podium`.
2. **t26_drum_crown** on the drum (centre (-1459, 476), radius 12.9). A white ring: `_frustum` from
   a 20-gon of radius 12.9 at g + 30.0 to a 20-gon of radius 7.2 at g + 31.4, colour PAL_WHITE_STONE
   #ebe8df, M_STONE, every second facet 6 % darker (the 20 panels). The oculus: a shallow 16-sided
   cone from radius 7.2 at g + 31.4 to the centre at g + 32.4 in TARASY_WAVE #4a74a6, M_GLASS_ROOF
   (plain, not the pane mode); 16 white ribs (`_beam`, 0.35 m, #ebe8df) from the ring's inner
   edge to the centre, 0.15 m over the glass; a white hub, a 10-gon of radius 1.0 at g + 32.55.
   The drum's own deck and rim stay in the mesh under it.
3. **t26_egg** (the mapped part #dddddd, mh 35, h 41, centre (-1509.5, 517), x -1515..-1504,
   z 509..525): instead of its prism, a half-ellipsoid with semi-axes 5.5 m (x) and 8.0 m (z),
   6.0 m high from g + 35: 20 sides, bands at height fractions 0, 0.35, 0.62, 0.82, 0.95 with the
   radius scaled by sqrt(1 - t^2) (1.0, 0.937, 0.785, 0.572, 0.312), then a cone to the apex at
   g + 41 (stacked `_frustum` calls of a scaled `_circle`). Colour #eceeed, each band 3 % darker
   towards the foot, M_STONE. Not in `podium` (it spans no ledge level).
4. **t26_south_band** (the mapped part #669999, mh 14, h 35, 29 points, the 3.3 m strip along the
   south curve z 512..532). Walls TARASY_DRUM_GLASS #7f9fb4 in M_SKIN + S_RIBBON / 16 (Lumen's
   ribbon skin: white floor bands between glass), roof #6b625a (as t26_roofs). Under it a white
   soffit `_soffit(outline, g + 14.0, #e6e8e6)` and a rounded fascia
   `kit_ledge_ring(outline, g + 13.0, 1.0, #e9ebea, 0.3)` (question 2).
   Two parking boards, M_LAMP, colour #2f5d9e, 7.0 m wide, 6.0 m tall, bottom at g + 22.0, 0.3 m
   out from the glass: P1 centre (-1507.5, 529.3) facing (-0.27, 0.96), P2 centre (-1488.5, 531.6)
   facing (0.20, 0.98); on each a sign "P", white, sized so the letter is about 4.5 m tall
   (compare ZŁOTE at 1.2 on the screen block), centred on the board.
5. **t26_wing** (the mapped part #6EBE9F, mh 0, h 17, 23 points, x -1581..-1552, z 406..453,
   along Jana Pawła II). The shop floor and the three ledges stay. Over the shop floor, walls to
   g + 16.2 in teal glass #6f9a8a, M_PAVILION (+0, warm at night) instead of the sandstone skin.
   The roof rolls over the 15.9 m cornice (which becomes its eave lip): `_frustum` from the outline
   at g + 16.2 to the outline offset -1.5 m at g + 17.4 (#7aaea0), then to the outline offset
   -3.0 m (fall back to -2.0 if the offset is empty) at g + 18.0 (#82b8aa), capped in #82b8aa,
   M_STONE. No rail on it (question 1). The two small #6EBE9F entrance parts by the red boxes
   (mh 4 and mh 9) keep their look.
6. **t26_roofs and t26_vents**: the hall's roof (the part kind "hall", mh 14, h 35) and the plate on
   it (mh 35, h 36, x -1528..-1453, z 489..528) get roof colour #6b625a (dark brown-grey membrane)
   instead of TARASY_DECK. On them 10 vents, boxes 1.2 x 1.2 x 0.9 m in PAL_DARK_STEEL #4a4e52,
   M_STONE, on the roof under each point: plate (-1485.9, 502.3), (-1474.0, 509.8),
   (-1459.8, 506.0), (-1493.4, 516.5), (-1465.8, 521.7), (-1484.4, 526.9); hall roof
   (-1478.4, 481.4), (-1475.5, 485.1), (-1468.7, 488.9), (-1483.0, 486.0). Skip a point that falls
   inside the teal box or the egg.
7. **t26_lumen_plant** on the two Lumen roofs (g + 55, on the inset top floor, never on the
   2.2 m step). West arc: 8 units 6.5 m along the arc x 4.5 m across x 2.0 m, walls PAL_ALUMINIUM
   #c3c7ca, tops PAL_ROOF_PALE #9a9c9c, M_STONE, centred 5.0 m in from the outer (west) wall,
   their long side along the arc, at 8 m pitch starting 6 m from the arc's north end; a lift
   overrun 9 x 7 x 3.5 m in PAL_PALE_CONCRETE #d4d0c6 at the north end (where the two arcs meet);
   2 boxes 3 x 3 x 1.5 m in #c3c7ca at the south end, 4 m apart. North arc: a plant shed
   26 x 10 x 3.0 m centred (-1449, 364), long side along the arc, walls PAL_ROOF_GRAVEL #b9b7b1,
   top #c3c7ca; east of it 6 panels 4 x 2 m tilted 15 degrees up to the south (their high edge
   0.9 m over the roof), PAL_GLASS_NAVY #3e4d5a, 1 m apart, the first 2 m east of the shed. Clip
   every footprint to the inset top floor; drop one that loses more than half its area.
8. **t26_brick** panels, PLAZA_BRICK #9c5a46, M_STONE, each a quad 0.1 m in front of the wall with a
   0.4 m frame of four quads in TARASY_STONE darkened 0.15 (the recess): Złota entrance, centre
   x -1470 on the podium's north wall (snap: the first podium wall south of (-1470, 330),
   z about 343), facing north (0, -1), 12 m wide, g + 5.0 to g + 13.5; on it the signs "ZŁOTE"
   (1.0) at g + 10.0 and "TARASKI" (0.6) at g + 8.2, TARASY_GOLD. Emilii Plater entrance: centre
   (-1362.0, 448.5), facing (0.94, -0.34), 14 m wide, g + 4.8 to g + 15.0, 0.12 m out from the wall,
   behind the ZARAZA and H·M·M boards (0.25 m out), which stay in front.
9. **t26_cinema_sign**: "MULTIKINKO", pink #e0457b, size 1.6, at (-1535.0, 497.0), g + 27.0,
   facing (-0.94, 0.33) (the hall's west face under the teal box, towards Jana Pawła II).
10. **t26_grid** on the lift box (the mapped part #BAC1C7, mh 14, h 28, x -1460..-1434,
   z 489..512): 3 beams east-west and 3 north-south, `_beam` 0.4 m, PAL_ALUMINIUM #c3c7ca, lying
   at g + 28.6 from edge to edge of its roof at the quarter points.

### Roof from the top view (tarasy_area_top.png, counted)

| element | count | where (game x, z) | height |
| --- | --- | --- | --- |
| wave domes (high points) | 8 (a 9th reading is the south sweep) | as mapped | KEEP |
| teal box, low hip | 1 | corners (-1545, 466), (-1506, 461), (-1486, 498), (-1530, 513) | 35-41.8 m |
| teal wing roof | 1 | x -1581..-1552, z 406..453 | eave 16.2, top 18 m |
| white egg | 1 | (-1509.5, 517) | 35-41 m |
| drum: ring panels, oculus ribs, hub | 20, 16, 1 | centre (-1459, 476); ring outer r 12.9, oculus r 7.2 | 30-32.5 m |
| hall roof vents | 10 | t26_vents | 35-36.9 m |
| Lumen west plant units, overrun, small boxes | 8, 1, 2 | t26_lumen_plant | 55-58.5 m |
| Lumen north shed, dark panels | 1, 6 | t26_lumen_plant | 55-58 m |
| lift box grid beams | 6 | (-1447, 500) | 28.6 m |
| Skylight roof cap | 1 | seen at about (-1404, 430), white; modelled at (-1396, 418) in glass | question 3 |

### Night

The teal wing's glass (M_PAVILION) glows warm floor by floor; the south band's glass lights in
its ribbon skin's share; the two P boards and the high MULTIKINKO glow (board M_LAMP, sign tubes);
the brick panels' gold names glow (signs are night-only, as the existing ones); the drum's oculus
glows warm through M_GLASS_ROOF like the wave. The egg, the teal box, the vents, the plant and the
grid stay unlit. No new light.

### Budget and shots

L3 (exception, named since 2026-11-11: the whole complex is one site). Estimated new triangles:
teal box 65, wing roof 115, egg +130 net, drum crown 215, south band 150, vents 100, Lumen plant
180, brick panels 20, grid 60: about 1035, so about 8820 measured on the flat stub map. Raise
`"tarasy"` in `check_mesh_quality.gd` BUDGET from 9400 to 10600 (the builder writes the measured
number in its comment; never lower). `tarasy_plaza` 2750 is untouched. Draw calls: 0 new (bench
before/after anyway, CLAUDE.md "Performance is a gate").
Shots: `tools/turntable.sh tarasy` (lit, flat, sil, the top: check the teal box, the egg, the
drum's ring from the top tile; the KEEP items unchanged against a before sheet), then city shots
with `tools/shots.sh` at 2532x1170: the helicopter over the complex, the street iso from the
station side (P boards, soffit, drum), from Jana Pawła II (wing, cinema name), from Złota (brick
panel), each by day and night, runtime and `--prebuilt`.

### Questions (defaults built)

1. The teal box and the wing lose their glass rail and green roof (the references show teal metal
   and no rail on both, in all nine 3D views); default: built as written; every other planted part
   keeps its rail. F to confirm it is not "a lost detail".
2. The station-side band changes from sandstone to glass (JD and h000 agree); default: built.
3. Skylight's roof cap: the top view shows it white and opaque at about (-1404, 430), 10 x 6 m,
   8-12 m from where it is modelled in glass; not changed (KEEP).
4. Skylight's shaft: the 2026-08 Street View (Y9zv) reads dark blue glass with a light grid, the
   2026-11-05 update made it silver-grey from the Mac photos; not changed (KEEP).
5. Is the white egg lit at night? Default: unlit.

### Parts table (new parts of this update)

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| t26_teal_box | mapped prism, fascia ring, 13-facet low pyramid | about 40 x 48 m, 35-41.8 m | x -1544..-1485, z 461..512 | M_STONE #6f9a8a walls, #8cc0b2 fascia, #82b8aa roof | 5 south block |
| t26_drum_crown | 20-gon frustum ring, 16-gon cone, 16 beams, 10-gon hub | r 12.9 to 7.2, 30-32.55 m | centre (-1459, 476) | M_STONE #ebe8df, M_GLASS_ROOF #4a74a6 | 5 drum |
| t26_egg | half-ellipsoid, 20 sides, 5 bands and an apex cone | 11 x 16 x 6 m | (-1509.5, 517) on the hall | M_STONE #eceeed | 5 south block |
| t26_south_band | mapped strip re-skinned, soffit, fascia ring | 3.3 m deep, 14-35 m, fascia 1.0 m | the south curve, z 512..532 | M_SKIN S_RIBBON #7f9fb4, M_STONE #e6e8e6 / #e9ebea | 2 terraced mall |
| t26_p_boards | 2 lit boards with a P sign | 7 x 6 m, bottom 22 m | (-1507.5, 529.3), (-1488.5, 531.6) | M_LAMP #2f5d9e, sign white | 2 terraced mall |
| t26_wing | teal glass walls, 2-step frustum roof | 8 m deep, walls to 16.2 m, roof to 18 m | x -1581..-1552, z 406..453 | M_PAVILION #6f9a8a, M_STONE #7aaea0 / #82b8aa | 2 terraced mall |
| t26_roofs | roof colour of two mapped parts | the hall and its plate | x -1548..-1453, z 457..528 | M_STONE #6b625a | 5 south block |
| t26_vents | 10 boxes | 1.2 x 1.2 x 0.9 m | the 10 listed points | M_STONE PAL_DARK_STEEL #4a4e52 | 5 south block |
| t26_lumen_plant | 11 boxes on the west arc, a shed and 6 tilted panels on the north arc | units 6.5 x 4.5 x 2, overrun 9 x 7 x 3.5, shed 26 x 10 x 3, panels 4 x 2 | Lumen roofs at 55 m | M_STONE #c3c7ca / #9a9c9c / #d4d0c6 / #b9b7b1 / #3e4d5a | 3 Lumen |
| t26_brick | 2 recessed quads with frames, gold signs on one | 12 x 8.5 m and 14 x 10.2 m | Złota x -1470; Emilii Plater (-1362, 448.5) | M_STONE #9c5a46, signs TARASY_GOLD | 2 terraced mall |
| t26_cinema_sign | sign MULTIKINKO | size 1.6 | (-1535, 497), 27 m | sign #e0457b | 5 south block |
| t26_grid | 6 beams | 0.4 m, edge to edge | lift box roof, 28.6 m | M_STONE #c3c7ca | 5 south block |

## Update 2026-11-28 (3D Tiles detail and ads pass)

Fidelity, facade rhythm, roof detail and parody advertising pass from Google 3D Tiles views
(`refs/tarasy/3dtiles/tarasy_h000..h315.png`, `tarasy_face071..341.png`, `tarasy_top.png`,
`refs/zlota44/3dtiles/zlota44_h000.png` and `zlota44_h315.png`), keeping the 3D LED cat screen
(`tarasy_screen.gd`, `led_screen.gdshader`), sunken plaza and stair (`tarasy_plaza`), guitar, café,
mall name signs (`ZŁOTE / TARASKI`) and existing shop boards untouched.

### What changed

- **The glass wave (`_tarasy_wave`, `_wave`, `building.gdshader` `glass_roof` pane mode)**: removed
  the speckled white random sky-confetti panes; switched the wave to smooth vertex normals
  (`_tri_smooth`) with calm valley-to-crest steel-slate blue-grey shading (`#465d78` → `#5d7896` →
  `#85a1bc`), softer dome blending (`k = 1.9`), and lower-contrast uniform triangle lattice bars in
  daylight (zero new shader branches; `building.gdshader` 386 of 505 on the PR head). Warm golden glow and bright
  gold lattice bars preserved at night.
  Scope of the shader edit: pane mode (`M_GLASS_ROOF + 0.5`) has one user in the game, this wave
  (`centre.gd` `_tarasy_wave`; grep of every `M_GLASS_ROOF` use, 2026-11-28). Every edited value is
  mixed by `panes`, so the plain glass roofs (param 0: skyline.gd Arkadia and others, plac.gd,
  powisle.gd) and the unlit gallery roof (param 0.75, Muzeum Sztuki Nowoczesnej) render exactly as before.
- **Podium, facades and entrances (`_tarasy_podium`, `_t28_facades`)**: toned the podium from
  sandy-yellow (`#dccaa2`) to warm light grey-beige stone (`#d0cabf`), podium roofs to charcoal
  membrane (`#7d7f80`), and cinema hall upper walls (`mh 14..35`) to solid grey-beige cladding
  (`#c2bcb2`, no office windows) with coping and horizontal reveal band. Added soft reddish-pink
  stone corner bands (`#cc9a92`) on the Emilii Plater/Złota NE corner, SE wave corner, NW Jana Pawła
  II corner and SW hall base; horizontal louvers north of Skylight; dark vertical ground-floor
  shopfront mullions; and four framed glazed entrances with projecting warm-lit steel canopies
  (Złota, Emilii Plater, Jana Pawła II, Station SE).
- **Lumen, Skylight, drum, egg, teal hall, west wing and roofs**:
  - **Lumen**: toned glass to cool steel-slate (`#758d9d`) and added the two solid light-grey
    concrete stair-core piers where the two arcs meet on the north-west.
  - **Skylight**: added east roof perimeter parapet rim, expanded east HVAC plant enclosure with four
    rooftop units, and a sculpted curved white-silver dome hood over the glazed west scoop; east/SE
    LED screen faces left completely clear.
  - **Drum**: re-skinned cylindrical walls in `S_RIBBON` (`#526d82`) for bold white horizontal floor
    rings, added white top collar lip and refined the deep-blue oculus with slimmer `0.24 m` ribs.
  - **Egg**: reshaped into the slanted white oval pavilion rising gently toward the north-east on a
    pale-grey drum base.
  - **Teal hall and west wing**: removed the unreferenced roof rails, brightened to verdigris teal
    (`#74b8a8` / `#88ccbc`), gave the hall a true low NW–SE ridge-hip roof, and clad the west wing in
    solid teal metal with three snapped dark glazed louver slits and shopfront piers.
  - **Podium roofs**: added six framed blue-glass skylights on the NE/NW charcoal terraces and a
    green sedum border behind the egg on the hall roof.
- **Advertising and parody brands (`_t28_ads`, `neon_signs.gd` `LANDMARK_WORDS`)**: added framed
  lit billboards and shop lightboxes (`M_LAMP` + `M_STONE` frames, proud of the `9.8 m` ledge where
  tall, clear of `tarasy_screen.gd`) across all four street faces using affectionate Polish parodies
  (`PLUTON RTV`, `MAKBUŁA`, `KINO 4D`, `STYLÓWKA`, `5F SPORT`, `MEGA RABAT`, `NOWA KOLEKCJA`,
  `GALERIA`, plus existing `ROSZMAN`, `EMPIRYK`, `STARY BAKS`, `KAPCIE`, `BIURA`, `DO WYNAJĘCIA`,
  `PROMOCJA`, `WYPRZEDAŻ`, `MULTIKINKO`, `ZŁOTE`, `TARASKI`).

### Budget and checks

- Triangle count: `8695` → `10320` measured (`+1625` tris, `+0` draw calls). Budget **12380** = the
  measured count plus 20 % (the project's rule), the same number and reason as `"tarasy"` in
  `game/tools/check_mesh_quality.gd` (this supersedes the 10600 planned in the 2026-11-26 section).
- `check_mesh_quality.gd --site=tarasy`: 10320 tris, 0 zfight, 0 degenerate, 0 badnormal, 0 float,
  0 plain (`OK`). `tarasy_plaza`: 2290 tris (`OK`).
- Final turntable: `shots/turntable_tarasy/tarasy_turntable.png` (4 rounds).
- Close-up day & night street shots: `shots/tarasy_close/day/*.png`, `shots/tarasy_close/night/*.png`.
