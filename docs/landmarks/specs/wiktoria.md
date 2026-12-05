# Hotel Wiktoria

## 1. Identity

The 1976 hotel at Królewska 11 appears in game as Hotel Wiktoria, site
`wiktoria`. The square-facing slab has five visible rows of square guest-room
windows, a deep glazed base with an entrance canopy, and a raised sign block.
Two parallel white ranges and a taller cross wing make an H above the lower
podium. [Museum of Warsaw](https://kolekcje.muzeumwarszawy.pl/en/objects/10717/),
[Polish Chamber of Hotel Industry](https://www.ighp.pl/katalog/szczegoly-obiektu?RecordID=23037)

## 2. Massing

Use the named OSM landmark ring in `centrum.json`. The 37-vertex outline
covers 5,633 m² including the canopy. The local origin is (−777.2, −648.5)
at the west end of the Królewska wall. The street axis points east along
(0.9706, −0.2407), and plan depths run south into the block.

3D check: refs/wiktoria/3dtiles/wiktoria_top.png 2026-12-01

The survey used `python3 -I tools/massing_parts.py -820,-735,-630,-535 --heights`.
The hotel shell is in the landmark layer. The available LoD2 triangles give
height bands for neighbouring buildings, with no usable elevated roof band
inside the hotel's outline. Hotel heights are estimates from the square-on
faces and the proportions of the measured plan.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Królewska slab | North edge of named ring, 101 m straight run, canopy part excluded from shaft | Five punched room rows above a recessed two-level base, blind gables at both ends | fixed: upper slab 101 × 10.4 m from 6.8 to 23.4 m, with an undercut and white stone end supports |
| Królewska canopy at −725, −663 | Separate 49 × 7 m roof, h 4.3 m, inside the hotel ring | Broad dark canopy in three sections below the glass mezzanine | match: a 49 m canopy over the recessed glazing |
| Rear slab and projecting end cores | Stepped south edge of same ring, from u −5 to 105, v 32–51 | Parallel white range with five room rows, deeper than the front, with blank end cores and inset stair strips | fixed: 110 × 19 m envelope to 25.0 m, with the bent ends brought to grade |
| Raised cross wing | Interior of same ring | Narrow flat-roofed connector between the slabs, single stair column west and four window columns east, with sign panel above the street roof | fixed: 16.2 × 36.8 m spine to 29.3 m |
| West podium and lightwell | Interior of named ring between both slabs | Low deck under the open court, long patterned skylight by the north wing and layered dark glazing on the west | fixed: deck to 7.75 m, with a slender divided rooflight and a pale slab edge |
| East ballroom and service end | Interior and east step of the named ring | High inner deck drops to three dark glazed steps and a lower blind service face by the street | fixed: roof descends from 7.75 to 5.1 m over the eastern 26 m |
| Rear terrace, canopy and glazed projection | Outbuilding at −722, −601, h 4.3 m, 21 × 3 m, sampled roof band 0 m | Low canopy and short glazed projection behind rear slab | fixed: 4.3 m canopy and adjacent glazed roof over the hotel terrace |
| Roof plant | No separate mapped parts | Two rectangular plant houses joined by a low band on the rear deck, rooflights and vents on both slabs and cross wing | fixed: plant wings at 27.3 m, twin openings in each, chimneys and grouped vents |
| Kamienica Krasińskich at −751, −549 | OSM h 20.8 m, LoD2 roof samples 23 and 31 m; separate named model replaces street block 2055160 | Ornate building across Traugutta behind the hotel | not ours: keep the existing Kamienica Krasińskich model |
| Parts at −714, −541, −763, −546 and −715, −539 | Separate 20.8, 20.8 and 4.3 m tags near the tenement | Small parts of the block behind the hotel | not ours: south of Traugutta |
| Parts near −766, −734/−735 | Six small 2.5 m tags | Features by the square | not ours: beyond Królewska |
| Metropolitan and historic ranges | Separate named outlines | Office across the square and neighbouring masonry blocks | not ours: separate sites, including the 1930 reel replacements |

## 3. Facade

Królewska has 26 equal bays in one uninterrupted `kit_rhythm` run
of 26 ones. Five rows at roughly 3 m pitch carry square bronze-grey
sashes with a white panel surround, shaded top and left edges and a fine
vertical glazing bar. A narrow crown strip caps the panel grid.
The two short ends are blind except for the lettering and panel joints.

The rear has 31 equal bays across the long face and five rows. Its recessed
end strips mark the stair cores. On the court side the spine divides the
front range into 10 and 12 bays, and the rear range into 12 and 14 bays.
Use lean panes on the interior faces. The west spine has a single five-pane
column. The east spine has four columns of five panes.

The base has dark, tall glass below the slab with pale end supports,
a transom, and the tripartite projecting canopy. Warm lobby panes show
through the shaded glass. The west podium has its continuous shaded
window band. The hotel has no room balconies.

## 4. Roof

The 3D Tiles top view shows dark grey flat membranes with pale edge strips.
The narrower north range and the wider rear one are joined by the central
roof. Two plant houses sit on the rear deck, with two light wells each and
a lower service band running along their back. The narrow west rooflight
has transverse glazing divisions. Three broad dark ridges step down over
the east ballroom. Add the most legible low vents, grouped ducts and
central rooftop equipment.

## 5. Colour and material

Use warm off-white panel walls `#dedbd2`, charcoal base and canopy
`#41474b`, and light ivory frames `#faf8f0`. The square panes are
bronze-grey `#655b54`. Slate-grey membrane `#5f6269` and dark blue-grey
skylights `#414b58` distinguish the roof surfaces. Use M_STONE, M_PANE,
M_PAVILION, M_GLASS_ROOF and M_LAMP from the facade kit.

## 6. Ground

The forecourt and adjoining streets use city geometry. The main entrance
is set well under the upper slab with a dark projecting canopy. Keep the
west podium's service opening and rear terrace legible at street level.

## 7. Night and hours

Night check: refs/wiktoria/night/wiktoria_night_1.jpg 2026-12-05

The hotel family uses its warm lobby and room grid.

Family: neon and letters, screens and shop glass

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | raised block facing Królewska and short street ends | warm white | dusk to dawn | kit_letters with M_LAMP |
| lobby | recessed glass below the Królewska slab and canopy | warm cream | dusk to dawn | kit_lobby |
| edges | four vertical accents above the Królewska canopy | amber | dusk to dawn | kit_edge_line |
| lobby | west podium glazing and rear terrace doors | warm neutral | dusk to dawn | kit_crown_band |

By day and in rain: The west end panel and the white grid warm in low sun, while the upper lobby glass keeps a grey sky tint. Wet paving at the entrance catches the warm glow beneath the canopy.

## 8. Detail level and budget

L2 triangle budget 4400, rounded from the pre-build estimate of 4053.
This is an L2 exception for the two roughly 100 m guest-room fronts,
both courtyard faces, the stepped podium roofs and the raised cross wing.

```sh
python3 -I tools/facade_budget.py casement_dressed:130 casement:155 panes:265 shade:6 canopy:4 lesenes:1:30 joints:1:60 letters:1:105 --base=575 --budget=4400
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| north range | slab and soffit | 101 × 10.4 m, top 23.4 m | Królewska | M_STONE walls and roof | White slab above recessed glazing |
| rear range | stepped prism and end cores | 110 × 19 m, top 25.0 m | Traugutta side | M_STONE walls and roof | Parallel white wing and stepped gables |
| spine | raised flat prism | 16.2 × 36.8 m, top 29.3 m | between the long ranges | M_STONE and M_PANE | Raised central bridge and name panel |
| courts | one deck and three stepped roof bands | 5.1–7.75 m | west and east of spine | M_STONE and M_GLASS_ROOF | Lower ballroom and roof glazing |
| plant | two housings, link, light wells and vents | top 27.3 m on rear slab | rear roof and central spine | M_STONE and M_GLASS_ROOF | Roof silhouette and mechanical deck |
| grid | kit_casements and kit_panes | five rows, 26 and 31 outer bays | both range fronts and courts | M_STONE and M_PANE | Square windows and white surrounds |
| entrance | kit_lobby and kit_canopy | 49 m canopy, three sections | recessed Królewska frontage | M_STONE and M_PAVILION | Warm base and dark overhang |
| hotel name | kit_letters | 2.06 m central letters | central block and north-slab ends | M_LAMP | Warm white WIKTORIA sign |
