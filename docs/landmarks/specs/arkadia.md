# Arkadka · Westfield Arkadia, al. Jana Pawła II 82 · centre (−2692, −2555), east of the avenue, facing southwest to Rondo Radosława · sign in refs/arkadia/street/map_281224327038866.jpg

## Identity

Site `arkadia` lives in `game/scripts/landmarks/arkadia.gd`. The neon names are parodies.

1. The silver hall rises above a long glass street, dark planted roofs and rows of mechanical equipment.
2. Six gables fan out from three curved entrance bays on the fountain circle.
3. The tower carries shop names, a lit diamond, the screen and the red and white name box.
4. The avenue bends twice under projecting square caps. A striped brown café drum ends the red brick return.
5. The office glass and the glazed roof drum meet the fan on the west. Two big sheds step down to a working yard on the railway side.

## Massing

3D check: refs/arkadia/3dtiles/arkadia_top.png 2026-12-26

Read h000 through h315 at 45° intervals, north up on the top view. Heading means where the camera looks.
The sides table uses game yaw. The plan below uses x east, z south, in metres. The one-metre
`roof_grid` and `levels` in `tools/massing_parts.py` read `game/map/lod2.bin` over
(-2880,-2760) to (-2520,-2380). The seven large bands average 8.8, 17.0, 20.5,
23.2, 25.0, 28.6 and 33.9 m above the lowest ground. Coordinates are rounded at the changes
in level. Where the laser merges equipment with its deck, the top and obliques separate them.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Whole mall | One OSM outline, 158 points, 10.9 m tag | Many steps, service lane down west side, open plaza terrace | fixed with separate roof plates and street collision |
| Yard | 9 m along z -2728 to -2692, 10 m western return | Open apron with two sheds, garden stock and loading bays | fixed with low perimeter and ramp cut |
| Garden centre | x -2796 to -2731, z -2715 to -2698 | White lantern and narrower west leg | fixed at 17.5 m with long blue inset |
| Northwest hall | x -2826 to -2732, z -2698 to -2650, two steps south to -2627 | Grey sheet hall and rows of vents | fixed at 17 m |
| North link | x -2732 to -2699, z -2706 to -2650 | Offset link and high head | fixed in steps of 19, 21.3, 22 and 24.8 m |
| Northeast hall | x -2715 to -2539, z -2692 to -2650 | Long pale hall with deeper east end | fixed at 17.2 m with 34 × 14 m return to 18.2 m |
| Planted strip | z -2650 to -2604, 21 m, two 25 m heads | Brown-green beds and aligned vents | fixed at 20.7 m with raised walks |
| Glass street | x -2748 to -2587 at z -2595, two peaks near -2703 and -2631 | Long gallery with two pointed cross bays | fixed with 23 m curb, 25.4 m vaults and 27.2 m peaks |
| West shell | quarter circle round (-2755,-2578), r 22 | Green glass sweeps up to outer rim | fixed in three courses to 26.8 m |
| East folds | x -2587 to -2565, z -2590 to -2549 | Four paired folds between round ends in h270 and top | fixed with alternating glass and pale facets |
| Central hall | x -2748 to -2635, z -2579 to -2531, 5461 m² in high band | Single silver box with four ranks of plant | fixed at 34 m with raised coping |
| South plant | Between z -2531 and -2503 | Triangular setbacks behind fan | fixed at 25.1 and 28.2 m |
| Entrance | 29.5 m radius around (-2761,-2443) | Three bays, six pitched strips on a wider fan | fixed to the 28.6 m level, arc retained |
| West wing | Office front near z -2478, plant deck west of -2789 | Four storeys, dense plant, sedum square, raised service head | fixed with 21 m deck, 23.7 m walks and 28/31 m head |
| West drum | (-2769,-2534) with lenses to north | Two small ovals and longer framed light to south | fixed with a 12.2 m radius drum and glazed shoulder |
| Southeast | 21 m deck cut by 23–25 m strips | Four white-framed vaults and branching service corridors | fixed on the two avenue bearings |
| Turrets | (-2693,-2405), (-2653,-2428), (-2607,-2455), (-2556,-2499) | Four projecting cap roofs | fixed at 24.6, 25, 26.8 and 26.5 m |
| Café | Rounded OSM return at (-2720,-2429) | Brown striped drum with thin silver rim | fixed with r 9.2 m and roof at 20.9 m |
| Sign tower | Tall isolated return by plaza | Louvred shaft and name box on posts | fixed to charcoal at the existing place (-2779,-2466), 49.4 m, to keep moving screen aligned |
| Lawn sign | Beyond main footprint | Low plinth on walk to rondo | match (-2797,-2361) and expanded site box |
| South of road | Separate high roof near (-2545,-2400) | Flats across the avenue | not ours, outside the mall outline |

## Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Entrance | SW plaza | 315 | refs/arkadia/street/map_281224327038866.jpg refs/arkadia/street/map_414058913360175.jpg | yes | Pale piers, glazed arc, low canopies and screen under tower signs |
| Café | S plaza | 0 | refs/arkadia/street/map_1174006579713118.jpg refs/arkadia/street/map_185356240124179.jpg refs/arkadia/street/map_414058913360175.jpg | yes | Brown brick with fine stripes, straight window heads, square lights and yellow summer awnings |
| Brick return | SW | 315 | refs/arkadia/street/map_6295352300490972.jpg refs/arkadia/street/map_904915823403018.jpg | yes | Dark red steps towards tall three-column glazing under silver overhang |
| Avenue | SE | 45 | refs/slominskiego_s/street/map_956632480697790.jpg refs/slominskiego_s/street/map_3098738193651877.jpg refs/arkadia/street/map_385854922661565.jpg | yes | Caps, cream sign bands, brick piers and tall dark bays. Intermediate counts are a guess from h315 |
| Back | E | 90 | refs/slominskiego_n/street/map_477762213446899.jpg refs/slominskiego_n/street/map_176080337807068.jpg | yes | Pale stripes, large signs, dark grille groups and railings |
| Service | N | 180 | refs/arkadia/street/map_1869155927597466.jpg | no | Ramp, rail and dark opening. Exact stair layout and the rest of the pier spacing are a guess from h180 |
| Office | S | 0 | refs/arkadia/street/map_138455138276498.jpg refs/arkadia/street/map_281224327038866.jpg | yes | Dark horizontal office glass to the left of the screen |
| Service lane | W | 270 | none (no close west street view in the supplied pack) | no | Guess continuing the brick sign bays above a low grille run, with the west setback from h090 |

The avenue rhythm from the café eastward is turret, four bays, turret, five bays, turret,
six bays, turret. Each has three panes across, two glazed levels and a cream sign field.
The west return groups five, seven and six bays. The office front has seventeen bays across
four floors. At the drum the roof and band curve, while the upper windows have straight
transoms in the close photos. The ramp photo looks east from (-2806,-2722).
The descending strip at x -2633 to -2603 follows the laser on the north edge.

## Roof

The large fields carry the silhouette. The central hall has four banks divided into three groups
each, with silver feeds, intake tops and dark bases. Five beds behind the gallery carry rows of
small vents. The northern halls have aligned skylights, with taller exhausts towards the planted
strip. The apron holds sheds, timber, blue covers and three lorries. The east wing has raised
stair heads. The western square and the three southeast fields leave sedum visible between
pipe runs. The fan ends at the curved edge of the high mechanical terrace. There is no roof parking.

## Colour and material

The daylight photos give warm pink brick #bd806b, cream #e2cfaa and blue-black frames #2d3a44.
Sedum starts at #776c50 and zinc at #bbbcb9. Metal, walls and plant use M_STONE.
Glass roofs use M_GLASS_ROOF with actual ribs, folds and curbs for contrast. Shop and office panes
use M_PANE. The tower retains the M_SKIN fins. In-game words are ZACHODNIE POLE, ARKADKA,
KARFUREK, GEOBENT and NOSE AGENCY. The moving screen plays the existing game promo.

## Ground and collision

Collision follows the main wall with the plaza circle removed, the service apron and access,
turrets, drum, tower and letter plinth. The square owns paving, court and shrubs.
The fountain ground is about 7.4 m above the low edge. The entrance doors, planted canopies,
café awnings, office floor cuts and plaza shop glazing follow the high side. The four
turret doors sample the terrain at their own feet.
Nine jets stand on the mapped fountain. The sign box samples ground at the screen centre,
tower plus (1.2,6.85), independently of the lowest terrain under the mall.

## Night and hours

Night check: no night photo (the local street pack shows daylight and low sun only), family default

Family: screens and shop glass, neon and letters

Profile: glass_lantern (roof family), with retail panes on shops, office_rows on the office, lobby on stair strips and service on blind walls.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| crown | Gallery, folds, fan, dome, shell and roof lights | Soft warm | Night through dawn | kit_glass_vault and M_GLASS_ROOF |
| lobby | Plaza arc, café, shops and turret glass | Warm pale | Evening, closed from Late | kit_night("retail"), kit_curtain_grid and pack_pane(PANE_RETAIL) |
| lobby | Office return | Cool with some warm rooms | Weekday office schedule | kit_night("office_rows") and kit_curtain |
| stairwells | East service heads | Pale | Lobby share by phase | kit_night("lobby") and kit_stair_strip |
| letters | Hall ends, railway, brick signs, tower, entrance and lawn | Red, white and tenant colours | All night | kit_letters with M_LAMP and existing neon words |
| screen | South tower base and upper diamond | Existing promo, orange and blue | Day and night | arkadia_screen.gd and M_LAMP |

The shop share drops from 0.80 in Evening to 0.50 in Late and 0.30 in Dead. All closing
panes use ranks strictly between 0.50 and 0.80. The service equipment stays dark.

By day and in rain: Low western sun catches the silver drum and cream cap edges. Wet plaza paving picks up the warm entrance and red letters.

## Detail level and budget

L2, triangle budget 30000. Large-site exception for the 300 m mall with its stepped roofs,
working yard and four fronts. The headless mesh measures 23,265 triangles. One shared
building surface, existing screen and sign systems.
Renderer review still needs the overhead silhouette and the day, dusk, Evening and Dead facade rows.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hall | silver prism | 113 × 48 m | centre | M_STONE | 1 high roof |
| gallery | ribbed vaults and folds | 161 m plus elbow | north of hall | M_GLASS_ROOF | 1 glass street |
| fan | six ridges | 108° | entrance | M_GLASS_ROOF | 2 fan |
| plaza | three bays, four piers | r 29.5 m | fountain | M_PANE, M_STONE | 2 entrance |
| tower | shaft and box | 12 m base, 15.2 m cap | west of arc | M_SKIN, M_LAMP | 3 signs |
| café | drum and awnings | r 9.2 m | east of arc | M_STONE, M_PANE | 4 brick |
| avenue | three runs and four turrets | 24.6–26.8 m | southeast | M_STONE, M_PANE | 4 caps |
| office | four floors | 51 m face | west | M_PANE | 5 office |
| yard | apron and sheds | 9 m deck | north | M_STONE | 5 working edge |
| stores | stepped halls | 17–18 m | north | M_STONE | 5 stores |
| sign | plinth and letters | 10.4 × 2 m | lawn | M_STONE, neon | 3 signs |
| jets | eight plus one | 1.8 and 3.2 m | fountain | M_STONE | 2 plaza |
