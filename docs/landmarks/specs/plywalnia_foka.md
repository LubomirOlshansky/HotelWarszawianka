# Pływalnia Foka

## 1. Identity

The municipal pool at Esperanto 5 is a long blue building behind the
street trees beside the school pitch. A low slate roof gives way to a
higher curved middle with square rooflights and pale end bands. The
entrance projects toward the park-side approach. [OSiR Wola venue page](https://sites.google.com/osirwola.pl/www/obiekty/p%C5%82ywalnia-foka)

## 2. Massing

3D check: refs/plywalnia_foka/3dtiles/plywalnia_foka_top.png 2026-12-01

Survey `python3 -I tools/massing_parts.py -3110,-1160,-2935,-1015 --heights`.
The capture manifest in `3dtiles/SOURCES.md` dates the supplied images December 4.
Use the named outline along the axis `(0.961, −0.277)`. The low east deck
and link are continuous with the existing school LoD2 run, which ends at
the side of the pool's raised bay. The model follows that seam.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Pływalnia Foka west hall | Named 14-corner outline, 1160 m², 65 × 25 m, tag 7.6 m. LoD2 lower roof band about 11 m from the lowest model vertex | Long, low blue hall with a double-height swimming space and dark flat lid | fixed: 30 × 21 m main hall, eave 6.3 m over local terrain |
| Raised pool bay | Middle of same outline, LoD2 band 13 m from the lowest model vertex | Shallow grey barrel across the long axis, square rooflights and pale bands on the two sloping shoulders | fixed: 20 × 23 m curved bay, 6.8–7.0 m at the shoulders and 8.8 m at the crown |
| Entrance projection | Small porch not independently named in the outline | Shallow blue projection below the southwest edge with a dark canopy line | fixed: low attached volume at the public approach |
| North edge service strip | Narrow extension of the named ring at the east seam | Blue low strip beside the pitch, with pale coping at the school connection | fixed: keep the thin named strip along the north edge |
| East roof and school link | Part of school outline −2982, −1123, 1291 m², tag 10.9 m, LoD2 8–17 m from its lowest vertex | Flat deck below the barrel, then lower connector with a pale equipment cap toward the school | not ours: the retained school LoD2 run supplies this deck and connector |
| School teaching slab | Same −2982, −1123 outline and GUGiK run | Long four-row institutional slab, 4 × 3.7 m, with a grey roof beside the pitch | not ours: keep the school and its link together |
| −2989, −1019 | 744 m², tag 30.7 m, LoD2 bands around 8 and 16 m | Construction at the southwest end of the housing court | not ours: separate development |
| Kamienica Muranów | −2940, −1043, 1012 m², tag 24.1 m, OSM only | Taller white curved apartment block visible behind the court | not ours: separate row 84 site |
| −2956, −1015 | 240 m², tag 14.2 m, LoD2 17 m | Pale older house beside the new apartment block | not ours: Dzielna 74 |
| −2971, −1061 | 258 m², tag 14.2 m, LoD2 17 m | Grey pitched roof across Pawia | not ours: separate Pawia 69 house |
| −2996, −1054 | 368 m², tag 14.2 m, LoD2 16 m | Longer adjoining grey-roof range across Pawia | not ours: separate Pawia 71 house |
| −2951, −1023 | 26 m², tag 4.3 m, LoD2 ground only | Small structure obscured by the southern court edge | not ours: court across Pawia |
| −2960, −1036 | 16 m², tag 4.3 m, OSM only | Low red roof inside the housing court | not ours: small court shed |
| −2976, −1035 | 23 m², tag 4.3 m, OSM only | Another small red roof by the housing court path | not ours: small court shed |

## 3. Facade

Use `kit_rhythm` `[2,2,2,1,-0.7,1,1,1,1,1,1,1,1,1]` on the public
side for the broad double-height pool panels, a blind joint, and
narrow upper slots at the curved bay. At the Esperanto end use
`[-0.8,2,2,1,-0.8]`. The pitch side has a long blind blue plinth, then
small pale-rimmed slots under the barrel in `[1,1,1,1,1,1,1,1,1]`.
Counts along the tree-screened southwest approach are estimates from
the obliques `h000`, `h180` and `face164`. The local Mapillary frames
show the approach or the adjacent school. The web exterior photograph
shows the blue wall and high windows. [Exterior reference](https://infobasen.pl/basen/mazowieckie/Warszawa/P%C5%82ywalnia_Foka_Wola.html)

Use `kit_curtain` for the broader west glass, slim casements with dark
mullions under the pale roof edge, and simple ribbon segments for the
longer windows. The public door is under a modest blue canopy.

## 4. Roof

`plywalnia_foka_top.png` shows a dark, flat west deck and a higher grey
barrel with two pale sloping shoulder bands. There are two banks of
roughly eight square rooflights on the barrel and several dark vents
between them. The east deck and connector remain part of the retained
school geometry.

## 5. Colour and material

Wall `#a5bdc6` is pale blue-grey, accent `#3d6989` is the deeper ocean
blue of the long pitch-side base, and frames `#323e48` are charcoal.
The roof is slate `#555b63` with pale shoulder bands `#b9c0c2`. Use
M_STONE for walls and roof, M_PANE for the clerestory, and M_PAVILION
for the doors.

## 6. Ground

The public approach turns in from Esperanto beside the car park. Keep
the pitch, fences, school access and parking independent. Collision
follows the solid hall and entrance projection. Use plain `PŁYWALNIA`
lettering with a simple seal motif at the entrance.

## 7. Night and hours

Night check: no night photo (venue and address searches found daylight exteriors or indoor events, and the approach imagery obscures the pool), family default

Family: screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | public doors on the Esperanto approach | soft warm white | dusk to 22:00 | kit_lobby with closing profile |
| lobby | double-height glass on the public side of the west hall | subdued neutral-cool interior | dusk to 22:00 | closing-hour pool glass to be added to kit |

By day and in rain: Low sun catches the pale end of the barrel and breaks across the west glazing. Wet paving near the door reflects a small warm patch during opening hours.

## 8. Detail level and budget

L2 triangle budget 570. The estimate is 500, including 220 for the
shells, curved roof and rooftop equipment. Use turntable and roof compare
first, then closeups at the four lighting times for the entrance and hall.

```sh
python3 -I tools/facade_budget.py curtain:2:12 casement:20 ribbon:2:8 shopfront:3 canopy:1 shade:8 stair_strip:1:3 --base=220 --budget=570
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hall | flat rectangular prism | 30 × 21 m, 6.3 m high | west end | M_STONE pale blue and dark roof | Long double-height pool hall |
| bay | stepped shell and shallow barrel cap | 20 × 23 m, 8.8 m ridge | middle | M_STONE slate and pale bands | Signature raised curved roof |
| strip | low wall and flat cap | narrow 15 m strip | beside pitch at east seam | M_STONE blue | Pool boundary beside the school connector |
| entrance | low prism, kit_shopfront, kit_canopy and kit_lobby | approximately 16 m return | park approach | M_STONE and M_PAVILION | Sheltered public access |
| windows | kit_curtain, kit_casement and kit_ribbon | paired broad panes and nine high slots | park side and below the barrel | M_PANE | Double-height glass and clerestory |
