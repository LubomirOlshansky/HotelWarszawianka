# Dom Polonii (`dom_polonii`): Krakowskie Przedmieście 64, game -649, -1268, east side of the street, front faces west-south-west onto the square; photo CAoSF0NJSE0wb2dLRUlDQWdJQzQwSVRxbUFF_h060.jpg shows the porch and the sculpture group

Identity pinned 2026-12-20: the white palace of the old Resursa Obywatelska (Dom Polonii of the
Senate), OSM way 43281055 ("Dom Polonii" in the map's landmarks), between the Institute of Rural
Culture (`nikidw`, KP 66, north) and the Res Sacra Miser church (`church_niepokalanego`, KP 62,
south; the brief said north: the map, the church's own spec and the 3D views put it south). The
game's storefront `kp_pamiatki` ("PAMIĄTKI Z SYRENKĄ") hangs on its south wing. Street View pano
CAoSF0NJSE0wb2dLRUlDQWdJQzQwSVRxbUFF (2017-07) stands on the square 45 m west of the porch.

Site key `dom_polonii` in `game/scripts/landmarks/churches.gd` (`_find_dom_polonii`,
`_build_dom_polonii`), next to the Institute. It replaces street block 43281055 (fronts.gd
`LM_BLOCKS`), whose front had frames with no glass under the building shader's own window grid
(F, build 21 video: "holes in the facade, the back badly made").

Sources (reference only, gitignored, never shipped): Google Photorealistic 3D Tiles, 2026-12-20
(`refs/dom_polonii/3dtiles/`: eight orbits at pitch -30, four faces, the top); Google Street View
(`refs/dom_polonii/streetview/`: the front from the square, `CAoSF0NJSE0wb2dLRUlDQWdJQzQwSVRxbUFF_h060/h090/h120`;
the `CAoSFkNJ...` courtyard frames are the Institute's yard, not this house, and the
`CAoSF0NJSE0wb2dLRUlDQWdJRHEzWmJONWdF` frames the convent garden behind the church); Mapillary
(`refs/dom_polonii/street/`, frames of 2026 from the square, all facing away from the front).

## 1. Identity

1. **The porch**: four white Tuscan columns on a step before the slightly proud three-bay
   risalit of the middle block, an entablature, and on it a balcony with a white balustrade.
2. **The sculpture group** on a pedestal over the risalit, standing on the main balustrade, with
   urns on the balustrade's corners.
3. **A four-storey middle block between two-storey wings**: the middle block's first floor with
   pedimented windows (taller doors onto the balcony), its second and third floors between
   giant pilasters (hooded windows, then small round-arched ones); the wings' arched shop
   windows on the ground floor and pedimented windows over them, each wing under its own
   balustrade.
4. **White and cream with grey hipped roofs**: cream plaster, white trim, dark brown frames, a
   big grey hip over the middle block, low grey hips over the wings; the yellow café awning by
   the porch.

## 2. Massing

Three volumes on the mapped outline (48 corners, 41.2 m front, 24-25.6 m deep), in a frame from
the outline's north corner (-667.1, -1282.9) to its south corner (-655.8, -1243.3): u along the
front southward, v out to the square. The outline's own jogs set the faces: wings at v -0.42 and
-0.45, the middle block's flanks at 0, its risalit at +0.4; the back at v -24.2 (wings), -24.45
(middle flanks) and -25.6 (the back's risalit, u 16-25.2).

- North wing u 0-9.3, south wing u 31.3-41.2: walls to the cornice 10.95 m over the front's
  ground, a balustrade to 12.0, a low hip to 12.2.
- Middle block u 9.3-31.3: walls to 17.9, the main cornice to 18.0, the balustrade to 19.0, the
  sculpture group to 21.4, a hip of 3.6 m to 21.5 with a skylight box and two chimneys.
- The porch: u 13.2-27.7, v 0.4-4.4, the balcony at 5.7.
- The plot falls to the east: the walls go down to the lowest ground under the outline less
  0.6 m, so the back shows a basement storey where the garden lies low.

3D check: refs/dom_polonii/3dtiles/dom_polonii_top.png 2026-12-20, with the orbits dom_polonii_h000..h315.png and the faces dom_polonii_face090.png and face270.png; the map side from tools/massing_parts.py -675,-1295,-625,-1238 --heights.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Dom Polonii at -649, -1268 (middle block) | h 10.9 m (LoD2), 48 corners, 27 x 42 m, 1020 m2; LoD2 roof levels 22 m (360 m2) and 25 m (441 m2) over the lowest ground (the garden) | a taller block of five bays across the whole depth under a big grey hip, the porch's light terrace before it (top, h090, h270) | fixed: built as its own volume, cornice 18.0 m over the front's ground, hip to 21.5 m (the street block was one flat 10.9 m box) |
| Dom Polonii, north wing (same outline, u 0-9.3) | the outline's 13.5 m eaves at the front corners, LoD2 level 20 m (208 m2) over the garden | a lower wing of three bays to the Institute under a pale low hip (top, h090, h225) | fixed: two storeys, cornice 10.95 m, balustrade, low hip |
| Dom Polonii, south wing (same outline, u 31.3-41.2) | the outline's 11.5-13.5 m eaves | a lower wing of three bays to the church, flat-ish grey roof with a box (top, h090, h000) | fixed: two storeys, cornice 10.95 m, balustrade, low hip and the roof box |
| the porch | not mapped (outside the outline) | a light terrace on columns before the middle block, about 14 x 4 m (top, h045, face090) | fixed: four Tuscan columns, entablature, balcony balustrade, collision on its footprint |
| Kościół Niepokalanego Poczęcia NMP at -649, -1240 | h 14.0 m (OSM tag only), 10 corners, 18 x 9 m; LoD2 levels 20 and 22 m | the pink church south of the south wing, sharing its wall (h090, h120) | not ours: `church_niepokalanego` (churches.gd `_build_niepokalanego`) builds it; its north wall closes our south wing |
| the Institute (Narodowy Instytut Kultury i Dziedzictwa Wsi) north of the outline | its own outline | the long arcade and its grey roof north of the north wing, sharing its wall (top, h090) | not ours: `nikidw` builds it; its south wall closes our north wing |

## 3. Facade, base to top

The front (west), u from the north end (Street View h060, h090, h120; 3D face090):
- Bays: north wing `kit_rhythm` [1, 1, 1] over 9.3 m, middle block [1 | 1, 1, 1 | 1] over 22 m
  (one flank bay each side of the 13.9 m risalit), south wing [1, 1, 1] over 9.9 m.
- Ground floor (0-4.9 m): a darker plinth ledge, rusticated grooves every 0.9 m, a white arched
  archivolt round each bay's shop window (lit shop glass), on the risalit behind the porch the
  entrance's arched dark door and two arched glazed openings; a ledge at 4.9 m.
- First floor: `kit_tenement_window` with a GABLE head on every bay (sill 6.1 m, 2.4 m glass,
  dark brown frames, TEE bars); on the risalit taller doors onto the balcony (sill 5.85 m, 2.9 m).
- The wings end in their cornice ring at 10.45-10.95 m and a balustrade (`kit_attic`).
- Middle block: a ledge at 10.2 m; second floor HOOD windows (sill 11.3 m); third floor small ARCH
  windows (sill 14.7 m); giant `kit_pilaster`s from 10.6 to 17.05 m at the risalit's edges and
  between its bays and at the flanks' outer edges; the main cornice ring 17.05-18.0 m; the
  balustrade (risalit 0.4 m prouder); the pedestal and three figures over the risalit; urns.
- The café's yellow awning over the middle block's south flank bay by the porch at 4.4 m (the
  south wing carries the storefront sign `kp_pamiatki`, which an awning there would cover).

The back (east, 3D face270, h225, h270): plain cream plaster, a basement row where the garden is
low, then the ground and first floors in all three parts and two more in the middle block, three
bays a wing, seven in the middle (2 + 3 on the back's 1 m proud risalit + 2); `kit_casement`
without bars, with sills; a ledge at 4.9 m; the cornice rings. The middle block's side walls over
the wings carry three windows a storey.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | the square and Krakowskie Przedmieście | 270 | refs/dom_polonii/streetview/CAoSF0NJSE0wb2dLRUlDQWdJQzQwSVRxbUFF_h060.jpg, refs/dom_polonii/streetview/CAoSF0NJSE0wb2dLRUlDQWdJQzQwSVRxbUFF_h090.jpg, refs/dom_polonii/streetview/CAoSF0NJSE0wb2dLRUlDQWdJQzQwSVRxbUFF_h120.jpg | yes | four-column porch with the balustraded balcony, 3+1+1 bays of the middle block in four storeys (pedimented, hooded, arched), giant pilasters, main balustrade with the sculpture group and urns; wings of three bays with arched shop windows, pedimented first floor and balustrade; yellow café awning by the porch |
| east | the convent garden and the Institute's yard (no street) | 90 | none (no street or path reaches it: the nearest Street View frames show the convent garden behind the church and the Institute's yard; read from dom_polonii_face270.png, h225.png, h270.png) | no | plain cream plaster, a regular window grid of five storeys in the middle block and four in the wings, a slightly proud middle, cornices, grey hips |
| north | the Institute (shared wall) | 180 | none (shared wall with `nikidw`; only the middle block's side shows over the wing, read from dom_polonii_h225.png) | no | the middle block's side over the north wing's roof with a few windows |
| south | the church (shared wall) | 0 | none (shared wall with `church_niepokalanego`; only the middle block's side shows over the wing, read from dom_polonii_h000.png) | no | the middle block's side over the south wing's roof with a few windows |

## 4. Roof

From dom_polonii_top.png, h090, h270: a big grey zinc hip over the middle block (eaves 17.9 m,
3.6 m rise) with a small skylight box near the ridge and two chimneys; low grey hips (1.3 m) over
the wings behind their balustrades, a box on the south wing's roof; flat grey tops under the
hips' eaves. No dormers.

## 5. Colour and material

| part | colour | material | source |
| --- | --- | --- | --- |
| plaster walls | `#e2d6bf` (`DPL_WALL`) | M_STONE, floodlit (`kit_flood(FLOOD_CREAM)`) | Street View h060 in sun |
| trim: cornices, pilasters, columns, surrounds, balustrades | `#f6f3eb` (`DPL_TRIM`) | M_STONE, floodlit | h060, h090 |
| window frames | `#4b3b2f` (`DPL_FRAME`) | M_STONE | h090 |
| window glass | `PAL_GLASS_DARK` | M_PANE (kit casements, `palace_warm`) | h060 |
| shop glass in the arches | `PAL_GLASS_DARK` | M_PANE closing lobby (`pack_pane(0, 0.25, 0.7)`) | h090, h120 |
| entrance door | `#3b2a21` (`DPL_DOOR`) | M_STONE | h060 |
| roofs | `#a2a8ac` (`DPL_ROOF`) | M_STONE, not floodlit | top view |
| sculpture group and urns | `#c6bfae` (`DPL_STATUE`) | M_STONE | h060 |
| café awning | `#e8b62c` (`DPL_AWNING`) | M_STONE | h090, h120 |
| entrance lanterns | `#ffd58a` (`DPL_LAMP`) | M_LAMP | default (lanterns by the door) |

Three colours: cream wall, white trim (12 % lighter), dark brown frames. One site mesh in the
city's building material: no new material, light or draw call.

## 6. Ground

The front stands on the square's ground at the porch (terrain sampled 3 m in front of the
middle); the walls run down to the lowest ground under the outline less 0.6 m. Car collision on
the three masses' merged faces (so the storefront signs find the front's wall) and on the porch's
footprint. The shared walls stay closed: the neighbours' models end on the same outline points.

## 7. Night and hours

Night check: no night photo (no night Street View, Mapillary or Panoramax frame of the front found on 2026-12-20), family default
Family: floodlit stone
Profile: palace_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | every plaster and trim wall (front, sides, back); roofs not | warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) |
| lobby | the arched shop windows of the wings and flanks and the two arched openings in the porch; the two lanterns by the door | warm amber | dusk to late evening (lanterns all night) | pack_pane(0, 0.25, 0.7) glass, M_LAMP lanterns |

By day and in rain: the low western sun turns the front, the columns and the balustrades gold and
throws the porch's columns as long shadows on the risalit; the back stays in shade. At night the
cream-washed front, the lit shop arches and the lanterns in the porch shine on the wet square's
paving.

## 8. Detail level and budget

L2 (a named palace on Krakowskie Przedmieście, seen from the street and the square), triangle
budget 4000 (exception: L2 limit 3000; the 41 m front with its porch, four-storey middle block,
two wings and the sculpture group, plus a whole dressed back that F asked to be fixed). Built
2,863 triangles on the check's flat ground (more where the garden shows the basement row);
`check_mesh_quality.gd` BUDGET `"dom_polonii": 4000`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| masses | three prisms with flat tops, cornice rings | 9.3 + 22 + 9.9 m x 24-25.6 m, to 10.95 / 17.9 m | the outline, split at u 9.3 and 31.3 | M_STONE `DPL_WALL`, `DPL_TRIM` | 3 |
| wings_front | plinth ledge, kit_bands, ledge, three arched shop windows, three GABLE kit_tenement_windows, kit_attic | 9.3 and 9.9 m x 12 m | west front, u 0-9.3 and 31.3-41.2 | M_STONE, shop M_PANE | 3 |
| mid_front | ledges, flank arches, GABLE / HOOD / ARCH kit_tenement_windows on four storeys, six giant kit_pilasters, kit_attic | 22 m x 19 m | west front, u 9.3-31.3 | M_STONE, M_PANE | 3 |
| porch | step, four kit_column (Tuscan), entablature, kit_attic balcony with side posts, arched kit_door, two arched openings, two lanterns | 14.5 x 4.0 x 6.6 m | before the risalit, u 13.2-27.7 | M_STONE, M_LAMP | 1 |
| sculptures | pedestal, three figures, a staff, four kit_stone_ball urns | 4.1 x 1.1 x 3.4 m | on the main balustrade over the risalit | M_STONE `DPL_STATUE` | 2 |
| awning | yellow slab | 3.4 x 1.6 m | south flank bay, u 27.7-31.1, 4.4 m | M_STONE `DPL_AWNING` | 4 |
| back | basement plinth, ledge, kit_casements grid (no bars) | 41.4 m x 5 storeys | east face, five parts | M_STONE, M_PANE | 3 |
| sides | kit_casements, three a storey | 24.4 m x 2 storeys | the middle block's walls over the wings | M_STONE, M_PANE | 3 |
| roofs | three _hip, skylight box, two kit_chimney, wing roof box | 21.2 x 24 m + 2 x 9 x 23 m | over the masses | M_STONE `DPL_ROOF`, unlit | 4 |
| collision | the merged masses' ring and the porch's rectangle | full height | outline faces, porch | (collider) | 1 |
