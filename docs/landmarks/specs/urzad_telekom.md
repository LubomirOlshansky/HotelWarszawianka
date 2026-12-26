# Gmach Urzędu Telekomunikacyjnego i Telegraficznego

## 1. Identity

Julian Puterman-Sadłowski’s interwar exchange at Nowogrodzka 45 wraps around
Poznańska. Pale office walls rise out of a continuous red sandstone base.
The narrow red entrance shaft and two-line inscription mark Nowogrodzka.
The taller square-cornered wing closes the view down Żurawia. From above,
the two stepped street ranges and the short west wing frame an open yard.
[Description and drawings from 1934](https://bcpw.bg.pw.edu.pl/Content/1442/PDF/11arbud34_nr_11.pdf#page=11)

## 2. Massing

Use the named outline and the contiguous southern range on Poznańska.
The local origin is (−1003, 664.4), with u east along Nowogrodzka
(0.947, −0.322) and v south into the block (0.322, 0.947). The east wing
is 15.8 m deep and roughly 96 m long. The building wraps around the service
yard between it and the short west return. Keep the 17.5 m tagged CST
street slab and its rear tower in their own site.

3D check: refs/urzad_telekom/3dtiles/urzad_telekom_top.png 2026-12-01

Map survey uses `python3 -I tools/massing_parts.py -1010,637,-917,752 --heights`.
The dated source manifest records the supplied tiles as 2026-12-03.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named outline at −973, 671 | 33 corners, 1928 m², h 24.1 m, LoD2 bands 28, 34 and 36 m | Street bar steps up one floor behind its north terrace; the pale west return projects into the open yard | fixed: split the main outline into the lower street bars, higher north strip, west return and red shaft |
| North Nowogrodzka bar | North strip on named outline, LoD2 lower band about 28 m | Five occupied rows over the pavement and tall technical floor heights; flat charcoal street-side terrace | fixed: carry the north wall to 27.4 m and leave a 7.4 m deep lower terrace |
| Setback upper strip | LoD2 band about 34 m at the inner edge of the north bar | One pale upper row stands behind the north terrace; long grey roof connects to the west return | match |
| Red entrance shaft and northeast notch | 7.3 m wide jog in the named outline; part of the 34 m band | Red vertical shaft projects toward Nowogrodzka and breaks the roofline; a low dark roof lies between the shaft and the Poznańska side | fixed: bring the shaft to 33.5 m and keep the notch below the adjacent roof |
| West court return | In the named outline, main roof about 34 m with a higher patch | Short pale wing ends in two window bays, with six to seven rows visible; a flat roof and taller grey plant mass at its north end | match |
| North Poznańska bar | Long east leg of the named outline with LoD2 about 28 m | Three pale office rows over the sandstone lower levels; flat dark-grey roof continues south toward the older tower | match |
| South Poznańska extension at −926, 722 | Contiguous 15-corner part, h 27.4 m, LoD2 bands 28 and 45–46 m | Lower charcoal bar continues past the mapped northern range to the historic tower near Świętej Barbary | fixed: extend the low bar to v 71 m |
| Historic tower and plant cap | Southern half of the extension, LoD2 bands 45–46 m with a small higher group | Eight occupied levels near Świętej Barbary and a broad dark-grey cap with light-grey plant masses | fixed: 44.5 m shaft and 47 m plant cap |
| Low inner strip at −939, 718 | Attached 206 m² part, tagged 4.3 m, LoD2 roof about 4 m | Dark, low yard-side service range against the tall east wall, partly hidden by the taller ranges | match |
| Plant in the north service yard | No mapped building in this service pocket | Bank of equipment in the inner corner beside the east bar; dark bases and pale lids below the walls | fixed: show two low grouped volumes and leave the rest of the court open |
| South range at −937, 741 | 276 m² part, h 20.8 m; LoD2 mainly 24 m | Lower roof turns onto Świętej Barbary beyond the old tower | not ours: adjoining range towards Świętej Barbary 2a |
| South part at −960, 744 | 508 m², tagged 17.5 m, LoD2 about 20–22 m | Separate lower roof across the southern service area | not ours: separate south court building |
| Part at −1005, 745 | 88 m², tagged 17.5 m, LoD2 sample near grade | Low fragment south of the modern tower | not ours: beyond the Telegraph Office yard |
| Part at −972, 726 | 37 m² outline, h 4.3 m | Small detached yard structure west of the service strip | not ours: separate yard object |
| Part at −977, 728 | 37 m² outline, h 4.3 m | Second small structure farther west in the same yard | not ours: separate yard object |
| Part at −991, 727 | 320 m², h 4.3 m, OSM tag only | Low service roof toward the modern tower | not ours: detached west yard service block |
| CST slab, tower and west frontage | Separate named and adjoining outlines to the west | Glazed slab faces Nowogrodzka, brown high-rise behind it and a separate stepped office at the west end | not ours: the slab and tower are CST; the west end office is separate |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north | Nowogrodzka | 180 | refs/a_now/street/map_1160574051469599.jpg, refs/a_now/street/map_469653037914940.jpg | yes | red-brown lower floors with grouped windows, pale upper rows of wide panes, the eagle panel by the corner |
| east | Poznańska | 90 | refs/a_pozn_m/street/map_470077591245180.jpg, refs/a_pozn_m/street/map_197580559282369.jpg | yes | the maroon ground floor at the south end with wide dark windows; the pale floors above come from the oblique 3D view |
| south | garden by Żurawia | 0 | none (trees hide the end wall in every street photo found; read in the oblique 3D view) | no | white blank end wall with one maroon stair strip of small dark panes |
| west | inner yard | 270 | none (a closed yard; read in the oblique 3D view) | no | evenly spaced plain openings on the long pale wing |


On Nowogrodzka from west to east, use the 11 repeated punched bays, the
wide red entrance shaft and two corner bays. Start with the rhythm
`[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -2.0, 1.1, 1.1]`.
Use three light upper rows and darker windows on the lower levels.
Put the two-line unlit inscription on the corner lintel over the
entrance. Set the Art Deco eagle in the sandstone panel at the foot of
the adjacent stair shaft. Give the shaft seven narrow vertical ribs with dark glazing
between them. Place the setback row on its own front, aligned with
the punched windows below.

On Poznańska from north to south, use the long pale band's repeated
windows and the wider intervals at its ends. The low bar rhythm is
`[1.15, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.15]`.
The stepped tower continues with four wider columns
`[1.0, 1.15, 1.15, 1.0]` along Poznańska. The south end wall is white
and blank but for one maroon stair strip, two rows of small dark panes wide,
over a maroon ground floor. Give the sandstone base a slightly recessed
service door and horizontal shade lines. Use a three-light grid on the main Nowogrodzka rows,
T-bar casements on Poznańska and thin casements on the secondary rows.
Use two to five columns of lean panes on short court fronts, with
evenly spaced openings on the long yard elevations. The narrower base openings follow the same bay centres. The
Poznańska service doorway takes the place of one low window.

## 4. Roof

Read `refs/urzad_telekom/3dtiles/urzad_telekom_top.png` and the
south and southeast orbits together. The roof is flat with a dark
lower north shelf and a continuous grey inset roof behind it. The
westernmost 9.7 m of the inset roof continues the pale roof colour
of No. 47 across the party line.
The east wing is dark to medium charcoal with two visible small
roof boxes. Use one main raised box and one smaller group on the
west return. Keep the historic tower cap broad and flat, with grouped
plant and a low rim toward its south end. The roof equipment in the
inner corner stays below the lower roofline.

## 5. Colour and material

The wall is near-white plaster `#dedad4`, the accent is muted
maroon sandstone `#7c4c46` and frames are dark charcoal brown `#383b40`.
Use charcoal membrane `#535b66` on the main roof, `#494c54` on the
north terrace and a slightly paler `#626b76` on the upper roofs.
Use M_STONE for the shell and M_PANE for the planned glazing.

## 6. Ground

The sandstone rises from the pavement on both streets. Place the main
entrance in the corner bay beside the red shaft on Nowogrodzka, with a separate small
office/service doorway on Poznańska. Keep collision to the outside
edges of the solid ranges and preserve the working yard and its access.

## 7. Night and hours

Night check: no night photo (Polish and English address and illumination searches yielded daylight coverage), family default

Family: office tower

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | Closed former exchange, use the public_dark profile for the lower panes |

By day and in rain: Low western sun warms the red entry and the west court return. After dark the wet stone picks up nearby street lamps at pavement level, with the upper facade mostly dark.

## 8. Detail level and budget

L2, triangle budget 2800. The pre-build estimate is 2552. The base
allowance includes the roof masses and the street inscription. Use
massing turntable and reference pairs first. After sign-off, take
facade closeups in day, dusk, evening and dead of night.

```sh
python3 -I tools/facade_budget.py casement_dressed:99 casement:78 panes:115 lesenes:1:7 shade:14 gateway:2 --base=600 --budget=2800
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street bars | stepped flat prism | 63.4 × 96 m overall, roof 27.4 m | Nowogrodzka and Poznańska | M_STONE plaster and sandstone | Continuous street wall |
| north setback | flat prism | 45 × 8.3 m, roof 33.5 m | Behind the north terrace | M_STONE grey | Raised second roof line |
| entrance shaft | projecting prism and kit_lesenes | 7.3 m wide, top 33.5 m | Nowogrodzka near Poznańska | M_STONE sandstone | Red stair axis and inscription |
| west return | stepped flat prism | 15.6 × 25.4 m, plant to 36.4 m | West yard edge | M_STONE plaster | Keeps the open yard readable |
| historic tower | flat prism and massed roof plant | 15.8 × 25 m, roof 44.5 m | South end of Poznańska | M_STONE plaster and grey membrane | Dominant at Żurawia |
| services | shallow prisms | 4.4 m attached strip and low plant groups | East wall and north service pocket | M_STONE charcoal and grey | Lower edge of the yard |
| window rows | kit_casements, kit_panes and kit_shade | Six street rows, extra tiers at upper volumes | Main fronts and yard | M_PANE and M_STONE | Pale stacked strips and dark openings |
| doors | kit_gateway, square | Two pavement entrances | Nowogrodzka and Poznańska | M_STONE | Vertical entrance recess |
