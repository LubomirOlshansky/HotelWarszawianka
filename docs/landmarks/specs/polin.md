# POLIN Museum and the Ghetto Heroes Monument: spec

Site keys `polin` and `getto` in `game/scripts/landmarks/muranow.gd` (`_find_polin`, `_build_polin`
and the `_polin_*` helpers, `_build_getto`, `_menorah`). First written 2026-11-02 from 25 Commons
photos (c00-c26 the museum, d00-d12 the monument; `refs/polin/SOURCES.md`), the GUGiK orthophoto
(10 px/m, x -2210..-1990, z -1790..-1600) and `REPORT.md` in game coordinates. Second build
2026-12-24, for the view from above (the POLIN reel's frame): roof, edge, lens, trench, corner and
platform measured on the 3D view laid over the plan point by point, and the same photos read again.

## 1. Identity

POLIN, the Museum of the History of Polish Jews (Lahdelma & Mahlamäki, opened 2013), Muranów.
What makes it read:

1. **A plain 68 m square box of grey-green glass fins**, turned ~30 degrees, the roof 18.6 m and
   the glass edge round it 20 m over the ground.
2. **One curved cut through it**: on the east front the canyon, a tall wedge of warm sand concrete
   15 m wide at the foot and 3.5 m at the top (north wall curved and flaring, south wall straight
   and leaning back), deep-set dark glazing; across the roof the glazed slot with its south lip
   lifted; on the west front the big glazed lens.
3. Before it, **Pomnik Bohaterów Getta** (Natan Rapaport, 1948): a dark labradorite wall on a
   stepped platform, the fighters' bronze towards the museum, the deportation relief on the back,
   menorahs.

## 2. Massing

3D check: refs/polin_area/3dtiles/polin_area_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Museum box | OSM outline, LoD2 roof 18 m | a true square, 67.4 x 68 m; roof 18.7 m, glass edge 20 m | fixed: the notched outline replaced by the square, the edge added |
| Hump behind the lens | LoD2 shows it, the first spec called it an artefact | smooth swell from the west corner, steep to the north-east, 3.8 m over the roof | fixed: built |
| Crevice and its lip | first build: a straight wedge | S-shaped, its south lip up to 1.3 m, falling back over 10 m | fixed: nine measured pairs |
| Cooling trench | first build: a plant room 13 x 7 m standing on the roof | sunk 24 x 9 m trench with two rows of fans and a duct box | fixed: sunk |
| Corner wedge and dock | not in the first build | glass triangle at the west corner over a sunk court, a concrete dock box and a stepped terrace on the north-west | fixed: built |
| Monument's platform | 30 x 16 m, sunk into the slope | black slab standing clear of the setts, steps on the west | fixed: laid 0.95 m over its highest corner |
| Monument's wall | 9.5 x 3 x 11 m | the same | match |

| Part | Where | Size / height above ground |
| --- | --- | --- |
| Box | frame from the north corner (-2092.7, -1745.3): s (-0.861, 0.508), t (0.508, 0.861) | 67.4 x 68 m, roof 18.6 m, crest 20 m |
| Canyon | centre (-2068.1, -1703.6) on the east front, u (0.508, 0.861) south along it, +v into the box | foot u -7.5..7.5 at the front to -2.5..2.5 at v 6; top -1.6..1.9 to -1.2..1.2 |
| Crevice | s 7.5..60, t 40..51 | up to 6 m wide and 2.4 m deep |
| Lens | west front, 10.4 to 60.8 m from the west corner | 50 m wide, 2.2 to 18.2 m |
| Trench, pit | s 5..29, t 2.7..11.9; s 18..29, t 35..39 | sunk below the roof |
| Monument | platform centre (-2031, -1741), long axis (0.457, 0.889) | platform 30 x 16 m, wall 9.5 x 3 x 11 m |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| East front | the plaza and the monument | 45 | refs/polin/c20_east_front_canyon_wide.jpg | yes | fins, the canyon's sand-coloured wedge in its southern third |
| South front | Anielewicza and the car park | 135 | refs/polin/c06_south_front_fins_sun.jpg | no | plain fins from corner to corner |
| West front | the big lawn | 225 | refs/polin/c00_west_front_lens_day.jpg | yes | the lens, planters and a terrace at its foot |
| North front | Lewartowskiego and the dock drive | 315 | refs/polin/c02_north_corner_fins_plinth.jpg | no | plain fins, the terrace, the dock box, the glass wedge at the west corner |

- Fins: strips 1.7 m apart proud of a darker skin (grey-green #829798 over #6d8386); the real ones are
  0.3 m laminated glass with a speckled frit of letters that never reads as a word, so no lettering is drawn.
- North-west foot: board-marked concrete #b4b3ad; the terrace, the dock box and the planters are the same.
- Canyon: leaning walls #a39378 (alternate panels a shade darker), bronze-dark glass 6 m in (warm at
  night), a pale travertine floor #d6cfbf in its mouth flush with the plaza.
- Lens: yellow-green glass #8b9a5c, which has the lawn in it, in a pale frame with posts and three bars.

## 4. Roof

Pale membrane #aeb3b6 inside a sunk walkway and the glass edge; the smooth hump; the crevice with its
lifted lip; the sunk trench with two rows of fans; the small pit, the lift box, two blue skylights.

## 5. Colour and material

As above; existing materials only (M_STONE, M_PAVILION, M_LAMP): no new draw call. Monument:
labradorite #5a5e5d, black basalt platform and steps, dark bronze fighters, a stone relief on the back. Cards "POLIN Muzeum Historii Żydów
Polskich" and "Pomnik Bohaterów Getta"; no humour on either.

## 6. Ground

One field of pale setts from the museum to Zamenhofa with a dark line inlaid across it, two mulch beds
by the monument, a car park and a dock drive in the same setts (`tools/polin_ground.py`). The car stops
at the outline, at the terrace and at the monument's steps.

## 7. Night and hours

Night check: refs/polin/c19_west_front_lens_night.jpg and c12_east_front_dusk_lit.jpg, read 2026-12-24

Family: edge and crown

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the canyon's glass and the lens | warm white | dusk to late evening | M_PAVILION glass, own geometry |

By day and in rain: low sun picks out the fins one by one and warms the hump's west side; the wet roof goes a shade darker than the setts.

## 8. Detail level and budget

L2, triangle budget 2400 for `polin` (built 1870) and 900 for `getto` (built 541)
(`check_mesh_quality.gd` BUDGET). The museum's rise is the hump, the crevice and the fins: the frame is
seen from above, so the roof is its main face.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| box | walls, fins, roof cap, glass edge | 67.4 x 68 m, 18.6 m, crest 20 m | the square | M_STONE #6d8386, #829798 | glass-fin box |
| canyon | leaning quads | 15 m foot, 3.5 m top, 6 m deep | east front | M_STONE #a39378 | the wedge |
| glazing | quad | across at v 6 | canyon | M_PAVILION #4a3f33 | entrance |
| crevice | quads along nine pairs | 53 m long | roof | M_STONE, dark glass | the cut, its lip lifted |
| hump | grid of quads | 30 m long, 4.0 m | behind the lens | M_STONE #abb3b9 | the swell |
| lens | fan, frame, bars | 50 x 16 m | west front | M_PAVILION #8b9a5c | the west window |
| wedge | glass triangle, sunk court | 14 m | west corner | M_STONE, dark glass | the corner entrance |
| roof_kit | trench, fans, pit, lift, skylights | trench 24 x 9 m | roof | M_STONE | plant |
| terrace and dock | boxes | 25 m, 7 m | north-west front | M_STONE #b4b3ad | the foot of the box |
| platform | box + cap | 30 x 16 m, 0.95 m | (-2031, -1741) | black basalt | the slab |
| steps | 5 boxes | 15 m wide, 0.16 m risers | west face | #25272a | black steps |
| wall | frustum | 9.5 x 3 to 9 x 2.6, 11 m | platform | #5a5e5d | labradorite wall |
| fighters | frame + recess + 5 figures | 3.8 x 7.5 m | west face | #a8a8a2, #3a3a36 | bronze relief |
| deportation | frame + panel | 6.4 x 4 m | east face | #a8a8a2, #8f8a80 | stone relief |
| menorahs | blocks + beams | 1.5 m blocks, 2 m | steps' ends; one at the wall with a flame | #25272a, #3a3a36, M_LAMP | candlesticks |
