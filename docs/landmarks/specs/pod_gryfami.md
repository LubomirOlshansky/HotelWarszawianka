# Kamienica pod Gryfami

## 1. Identity

Józef Huss's Renaissance Revival tenement at Plac Trzech Krzyży 18
turns onto Bracka. Three zinc-domed belvederes punctuate its silhouette.
A tall rusticated base, narrow arched shops, upper stone pilasters and
the griffins on the roofline distinguish the street fronts. Read the
corner and griffin facade photos in `refs/pod_gryfami/photos/`.
[Fundacja Hereditas facade survey](https://lapidarium.fundacja-hereditas.pl/index.php/2021/08/29/kamienica-pl-trzech-krzyzy-18/)

## 2. Massing

3D check: refs/pod_gryfami/3dtiles/pod_gryfami_top.png 2026-12-01

The supplied source manifest dates this capture 2026-12-04.
Survey: `python3 -I tools/massing_parts.py -252,434,-132,494 --heights`.
Use the named outline at the Bracka corner (−206.0, 487.8), with u east
along the 39.2 m square frontage. The short Bracka range runs 26.5 m
northwest, swinging away from the square range at an obtuse angle. The
rear angle opens into the shared yard. The two ranges share their eave
and roof, with the ridge turning at the elbow. Floor-to-floor allowance
starts at 3.7 m for the present offices. The tall shop storey and tall
historic upper rows bring the measured main eave to about 20 m.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Plac Trzech Krzyży range | Named 37-corner L, 937 m², OSM 17.5 m. One LoD2 run centred at −197.14, 472.76, with bands at 20, 24 and 26 m | Four full levels including the arcade base. Long silver-grey roof with steep lower skirt, shallow upper slopes and dormers, about 17.7 m deep | fixed: keep the street line, use a 20.1 m eave and 24.5 m upper ridge |
| Bracka return | Northwest leg of the same mapped L | Four matching levels under a shorter silver-grey range, turning into the long roof with a valley at the inside angle | fixed: keep the skewed rear end and join the pitched roofs at the elbow |
| Three belvederes | No separate map parts. Highest LoD2 vertices about 27 m above grade | One above the street corner and one at each end of the L. Pale drums and cool grey segmented domes rise roughly 7 m over the eave | fixed: three inset twelve-sided drums and tapered caps to 27.6 m |
| Northwest part at −230, 452 | OSM 14.2 m, LoD2 bands at 17–19 m | Long tan office frontage with flat dark roof and plant beyond the Bracka belvedere | not ours: the adjoining Bracka range belongs to the city |
| East part at −169, 462 | OSM 10.9 m, 127 m², LoD2 17 m | Lower dark zinc roof against the square-end drum | not ours: the first adjoining square frontage |
| East part at −153, 455 | OSM 10.9 m, 485 m², LoD2 15–17 m | Pale three-level frontage with a dark sloped roof continuing along the square | not ours: Plac Trzech Krzyży 16 keeps its existing photo front |
| Northeast part at −156, 435 | OSM 10.9 m, 321 m², LoD2 12–16 m | Further courtyard tenement beyond the east street range | not ours: retain its city roof and walls |
| Garden part at −172, 447 | OSM 7.6 m, 99 m², LoD2 survey returns near grade | Low structure along the far side of the yard; trees obscure the full section | not ours: preserve the yard edge |
| Garden part at −177, 452 | OSM 7.6 m, 46 m², LoD2 about 4 m | Low link at the inside of the east tenement | not ours: separate from the two Pod Gryfami ranges |

## 3. Facade

Count eleven upper axes from the corner towards the far end of the square
front in the 313° view and seven on Bracka in the 043° view. Use
`kit_rhythm` weights `[1.24, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 1.24]`
on the square and `[1.18, 0.88, 0.94, 0.94, 0.94, 0.88, 1.18]` on Bracka.
At the corner read the broad stone pier between the two distinct front
rhythms. Use arched shopheads at street level and darker ashlar across
the base. Three upper rows take cross-bar casements, with gabled and
hooded stone heads concentrated on the main floor and line shade under the
eave. The square's end axes have stacked stone balconies and narrow
pilasters. Bracka has short balconies under the end and centre axes.
The court elevations have two regular, lightly
glazed runs and blind party walls. Small bronze griffin silhouettes sit
by the eave at the street ends. The attic openings read as part of the
uninterrupted zinc skirt at driving distance.

## 4. Roof

`refs/pod_gryfami/3dtiles/pod_gryfami_top.png` shows a continuous zinc
roof with broad light facets, a shallow upper ridge and a darker rear
skirt. The three domes are cool, darker zinc with broad rounded shoulders.
Keep a short run of pale masonry below each dome. The upper slopes have
scattered vents and approximately six roof penetrations large enough
to show at game scale. The landmark takes the named run from the existing
street block so its complete roof and the new form draw once.

## 5. Colour and material

Warm limestone plaster `#ded7c7`, ashlar accent `#a5937c`, pale window
frames `#faf8f2` and smoke-blue glass `#536172`. Zinc uses `#88919c`
on the upper slopes, `#697582` on the skirt and `#626f7e` on the domes.
Use M_STONE for masonry and metal, M_PANE for ordinary sashes,
M_PAVILION for the lit door glass.

## 6. Ground

The stone foot continues at grade on both sidewalks. The arched gate
and shop openings sit at the building line and leave the pavement clear
at the bend. The roof and shopfronts carry no lettering.

## 7. Night and hours

Night check: no night photo (name and address searches found daylight views and an archival scene), family default

Family: office tower, screens and shop glass

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | main arched entrance along the square | warm cream | dusk to dawn | kit_lobby with M_PAVILION |

By day and in rain: Low sun warms the Bracka stone and catches the dome shoulders. The always-lit entrance and a few shop bays provide warm accents by the wet square. Fewer shops and office rows stay lit late.

## 8. Detail level and budget

L2 triangle budget 1900. The full plan estimates 1842 triangles before
the build. Inspect the top and orbit pairs first, then the two street
fronts and all four hours on the facade sheet after shape review.

```sh
python3 -I tools/facade_budget.py tenement_window:16 casement_dressed:38 panes:44 balcony_run:7 shopfront:14 gateway:2 shade:11 chimney:6 --base=580 --budget=1900
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | joined masonry prism | 39.2 m and 26.5 m fronts, 20.1 m eave | square and Bracka | M_STONE limestone | Deep angled plan around the shared yard |
| roof | two-slope zinc roof | 24.5 m ridge | both ranges | M_STONE zinc | Continuous roof with a valley at the return |
| belvederes | round drums and segmented domes | about 5 m diameter, up to 27.6 m | street elbow and both ends | M_STONE limestone and dark zinc | Three domes above the square |
| street | kit_tenement_window, kit_casements, kit_balcony_run and kit_shade | eleven and seven axes across three upper rows | two street fronts | M_STONE and M_PANE | Stone-head ornaments and the two facade rhythms |
| base | kit_gateway, arched kit_tenement_window and kit_lobby | one tall level | street fronts | M_STONE, M_PANE and M_PAVILION | Arched base and late entrance light |
