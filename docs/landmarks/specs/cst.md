# Centrum Systemów Telekomunikacyjnych

## 1. Identity

Nowogrodzka 47 has a long post-war telephone exchange between the old
Telegraph Office and the modernized offices to the west. The low street
slab has a glass grid, a tall red end pier and a setback upper band.
The block's second volume is the late twentieth-century technical tower
behind it. The brown panel shaft, cool grey service face and stepped
roof plant define the tower from a distance.
[Nowogrodzka 47 photo and height record](https://www.urbanity.pl/mazowieckie/warszawa/centrum-systemow-telekomunikacyjnych,b2772)

## 2. Massing

The map's landmark list names both the street slab and technical tower
Centrum Systemów Telekomunikacyjnych. Select both by position and keep
the narrow bridge between them. In the old office's local axes the slab
runs from u −47 to 0 and v 0 to 15.8. The tower occupies u −53 to −22 and
v 34.2 to 71. Preserve the gap on both sides of the bridge. The modern
tower is independent of the historic tower at the south end of Poznańska.

3D check: refs/cst/3dtiles/cst_top.png 2026-12-01

Map survey uses `python3 -I tools/massing_parts.py -1070,640,-996,747 --heights`.
The dated source manifest records the supplied tiles as 2026-12-03.
The tower extends outside this top image. The southern orbit is obscured
by the shaft. Oblique views, the separate tower outline, its published
height and LoD2 survey resolve its footprint and main roof.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Nowogrodzka slab at −1024, 681 | 21 corners, 746 m², h 17.5 m, LoD2 front level about 25 m | Seven visible glass rows behind the end pier, with a long charcoal terrace over the front | fixed: raise the slab to 25 m and preserve its 47 m run and red pier |
| Upper slab | Same outline, LoD2 upper bands about 30 m | One broad quiet band and a flat, warm-grey roof on the courtyard half; recessed about half the slab depth from the street | match |
| Slab terrace riser and roof plant | Pier jog in the outline, plant only in LoD2 | Red end shaft projects at the east seam with a dark square lid; the upper roof has a small box near its east half, lower terrace has scattered equipment | fixed: distinguish the end pier and retain grouped plant silhouette |
| Rear technical tower at −1021, 727 | Second named landmark, roughly 31 × 37 m. The OSM roof part at −1021, 726 starts at 73 m | Over twenty levels of reddish brown panels and a plainer grey face; the flat dark deck falls outside the top crop | match |
| Technical tower plant cap | OSM part at −1021, 726 tagged 73–78 m. The LoD2 bands measure a roughly 5 m step | The supplied tiles show the shaft below this level. The map and height record place a broad, flat setback cap above it | match |
| West bridge at −1038, 700 | 8-corner bridge, 58 m², tagged 4.3 m | Thin enclosed link runs south of the slab beside the far west court edge; the taller tower conceals part of it | match |
| West/southwest part at −1064, 716 | 39 corners, 1987 m², tagged 27.4 m, LoD2 stepped roofs | Wide stepped pale block with dark inset panels at the slab's west end | not ours: separate Roma Office Center frontage |
| Northwest part at −1062, 649 | h 17.5 m, 1048 m², LoD2 roof about 23 m | Older street building beyond Nowogrodzka | not ours: across the street |
| South part at −1005, 745 | 88 m² part tagged 17.5 m, LoD2 sample near grade | Small outlying court fragment | not ours: outside the named tower outline |
| Telegraph Office on the east | Adjacent named outline with an older southern tower | Pale stepped plaster over sandstone, against the east seam of CST | not ours: the separate Nowogrodzka 45 site |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north | Nowogrodzka | 180 | refs/a_now/street/map_184327303988493.jpg, refs/a_now/street/map_1015803205778903.jpg | yes | the grey-blue curtain wall with fine uprights west of the broad red-brown pier, seen along the street |
| east | shared yard with the telecom offices | 90 | none (a closed yard; the panel face of the tower is read in the oblique 3D view) | no | ten window columns between pale mullions, ochre band under each row |
| south | Żurawia yards | 0 | none (houses on Żurawia hide it from the street; read in the oblique 3D view) | no | concrete face with one strip of small dark panes and vertical seams |
| west | Roma Office Center yard | 270 | none (the neighbouring office hides it; read in the oblique 3D view) | no | brown panel face like the east one, window grid from top to bottom |


Nowogrodzka from west to east has a slim end margin, a tightly repeated
glass field and the solid broad eastern red pier. Treat the 37 fine
vertical columns as one curtain wall with a separate wider blind end,
in `kit_rhythm` groups
`[-0.5, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -4.5]`.
Use seven glass rows on Nowogrodzka and the fine, pale vertical ribs on
the courtyard side. Put one narrow-window ribbon on the setback floor,
with a blind end after the run. The closest orbit gives the finer spacing.
The tree and street-wall occlusion make the street bay count provisional.

On the tower shaft (redone 2026-12-26 from the oblique view), the two brown
faces carry nineteen upper window rows over two base levels, ten columns wide,
with an ochre band under each row and eleven pale mullions from top to bottom.
The two concrete faces have one tall strip of small dark panes about a third of
the way in, then five vertical seams between the cast panels. A pale band closes
the top. The tower's high windows use one quad per pane so they follow the same
office schedule as the glass slab. At the base, the larger fields use
`[-1, 1, 1, 1, 1, -1]`. Put the warm lobby at the sheltered
tower door facing the yard.

## 4. Roof

Read `refs/cst/3dtiles/cst_top.png` for the two slab surfaces. Use dark
slate-grey on the Nowogrodzka terrace and warm pale grey on the inner
upper deck. Keep the red pier's separate charcoal cap, one box on the
upper run and three grouped equipment banks on the lower terrace. The
tower's flat darker service deck and broad inset plant room follow the
LoD2 step visible in the map survey. The antenna cluster is a later detail.

## 5. Colour and material

Use pale concrete wall `#c5c4bd`, muted red-brown accents `#925d4f`
and light cool-grey frames `#e0e3e5`. The glass is blue-grey.
Use brown `#96664f` with ochre bands `#b5835c` on the tower panel faces and
concrete `#999ea1` on the two tall service faces. Roofs are `#565a63` and `#97938a`.
Use M_STONE for the shell and M_PANE for both the slab and tower glazing.

## 6. Ground

Leave the court and route between the street slab and the tower
open around the narrow bridge. The slab meets the Nowogrodzka pavement
without arcade or forecourt. On the tower use the sheltered yard entrance,
with street-height collision along the building walls.

## 7. Night and hours

Night check: no night photo (building-name, street and former operator searches found no identifiable lit view), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | yard-side entrance to the technical tower | warm cream | all night | kit_lobby |
| aviation | opposite rim points on the technical tower | steady red | all night | kit_aviation |

By day and in rain: The west and south tower faces take warm low sun while the long north glass grid reflects cool sky. The wet court catches a small pool of warm light at the tower entrance.

## 8. Detail level and budget

L2, triangle budget 2450. The 2026-12-26 refit of the tower measures 2,366: the ten-column panel
faces, the four-pane strips, seams and roof units add 600 to the first build. In the first build,
counting both end mullions gives 259 panes and 38 mullions, for 1624
triangles. The base allowance covers the shell, tower panes, bridge, roof volumes and
two aviation lights and lobby glass. Use the massing turntable and
reference sheet first. After sign-off, use day, dusk, night and
dead-of-night facade closeups.

```sh
python3 -I tools/facade_budget.py curtain:1:297 ribbon:1:38 lesenes:1:37 casement:32 shade:6 --base=670 --budget=2450
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | flat prism | 47 × 15.8 m, roof 25 m | Nowogrodzka 47 | M_STONE pale concrete | Low glazed street slab |
| upper band | setback prism | 47 × 8.4 m, roof 30.4 m | Courtyard side over the slab | M_STONE pale concrete | Two long roof levels |
| end pier | projecting prism | 7.2 m at the seam, cap 26 m | East end toward Nowogrodzka 45 | M_STONE red brown | Distinguishes the adjoining sites |
| bridge | suspended flat prism | 3.3 × 19 m | West side of the gap | M_STONE grey | Links slab and tower |
| shaft | flat prism with kit_panes | 31 × 37 m, roof 73 m | South technical tower | M_STONE and M_PANE | Tall panel shaft behind the slab |
| plant | stepped boxes | Plant roof up to 78 m | Tower roof and slab roof levels | M_STONE grey | Raised tower cap and drainage terrace |
| frontage | kit_curtain, kit_ribbon and kit_lesenes | Seven rows and one setback ribbon | Nowogrodzka and courtyard | M_PANE and M_STONE | Thin grey-blue lattice |
| entrance and lights | kit_lobby and kit_aviation | One recess and two rim lamps | Tower yard and roof | M_PAVILION and M_LAMP | Small warm threshold and red markers |
