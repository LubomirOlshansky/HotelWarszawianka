# Moxy Warsaw City

## 1. Identity

AGK Architekci's eight-storey hotel at Towarowa 36 opened in 2025. A long
charcoal slab follows Towarowa, with a two-floor copper-orange grid,
continuous corner glazing at Kotlarska and a recessed dark lobby below.
The short north head broadens inland. The near-blind south end carries
a high sign. [Marriott](https://www.marriott.com/en-us/hotels/wawow-moxy-warsaw-city/overview/),
[STRABAG](https://www.strabag.pl/databases/internet/_public/content.nsf/web/A57E184677642C6AC1258AEB003A0551),
[Roto project gallery](https://ftt.roto-frank.com/pl-pl/o-firmie/obiekty-referencyjne/szczegoly/moxy-hotel-warsaw/)

## 2. Massing

Use the named 20-corner OSM outline. From the Kotlarska corner at
(−2869.7, −73.4), the Towarowa front runs south-southeast for 71.6 m
along (0.320, 0.947). The wing is 20 m deep at the north head, pinches
to 11–12 m through the middle, and steps out to 14 m on the inner
side before tapering south in small steps. Keep its continuous 27.4 m
top line. Seven guest floors at about 3.2 m plus a taller ground
floor and parapet fit the tag and the September 2026 street views.
Set the ground floor 0.55 m in from the street wall to 4.3 m.

3D check: refs/moxy_city/3dtiles/moxy_city_top.png 2026-12-01

The supplied image manifest records a 2026-12-03 render of older scene
data. The top and all six orbits show the former low compound at the
hotel site. Use them to identify the pre-hotel context. The current
hotel proportions come from the OSM plan, the street photographs and
the contractor's storey count. A current overhead photo is still needed
to confirm the roof finish and any raised equipment.

Map measurements use `python3 -I tools/massing_parts.py -2900,-120,-2795,28 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Hotel at −2845, −38 | Named footprint, 72 × 20 m, 1002 m², h 27.4 m. No contemporary LoD2 volume | The older capture shows low roofs and paving along this plot. Current street views show a single eight-storey slab with a broad Kotlarska head, a straight Towarowa top line and a narrow south end | differs: build the completed hotel at the mapped 27.4 m |
| Recessed street base | Included in the hotel outline | Missing in the older capture. The current street views show a tall dark lobby storey set back behind the slab at Towarowa | fixed: 4.3 m street base with a shallow undercut |
| Flat hotel roof and rim | No current roof survey | Street and construction references show a straight rim. The old top view shows flat warehouse roofs in its place | differs: provisionally use a flat slate-grey deck at 26.9 m with a 0.5 m rim |
| Office head at −2838, −77 | h 7.6 m, 191 m². Old LoD2 roof 5–9 m, run centred at −2843.27, −75.05 | Two pale storeys and a stepped flat grey roof east of Kotlarska. The old run extends under the new hotel head | not ours: keep the visible east neighbour and let the hotel head cover the part of the old run within its walls |
| Workshop at −2835, −57 | h 7.6 m, 463 m², about 10 m LoD2 roof | Two-storey pale service range under a grey flat roof, inland of the hotel's narrow middle | not ours: retain the inland service range |
| Low part at −2829, −37 | h 4.3 m, 154 m², about 6 m LoD2 roof | One-storey dark-roofed appendage on the inner court | not ours: the courtyard appendage outside the hotel plan |
| East range at −2798, −78 | h 7.6 m, 684 m², about 10 m LoD2 roof | Two storeys under the long grey flat roof continuing east | not ours: rear warehouse across the plot boundary |
| East range at −2798, −51 | h 7.6 m, 1300 m², 6–10 m LoD2 roof | Low, broad patched flat roof and loading yard east of the narrow Towarowa strip | not ours: rear warehouse and workshops |
| Kotlarska booth at −2877, −83 | h 2.6 m, 15 m², OSM only | Small flat-roofed booth off the north corner. A small parking booth is visible in the 2026 street view | not ours: a separate car-park booth |
| Kolmex and Warsaw Trade Tower | Distinct sites beyond the survey box | Kolmex rises immediately south. The visible tall blocks sit beyond the hotel and service court | not ours: separate offices on adjoining plots |

## 3. Facade

Towarowa has seven guest rows above a tall glazed lobby. Count the
wide wrapped corner window at the north end and roughly ten paired
fields along the main front. Use the north-to-south room rhythm
`[2.15, 1, 1, 1, 0.95, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0.9]`.
The oblique street photos obscure the last pair behind the tree, so
confirm the count at the south end. Pair the narrow windows between
orange uprights, with broad horizontal bands at two-floor intervals.
Use `kit_casements` with `Bars.NONE` on the ordinary room bays and
`kit_ribbon` at the glazed wrap. The apparent subdivisions of the
corner glass come from dark mullions. Use slightly brighter blue-grey
glass at the wrap.

Across the short Kotlarska head use `[2.4, -1.15, 0.65, -1.15, 0.65]`
from the street corner, with glazed ribbons at the wrap and narrow
slots among blind panels. The south end is mostly a dark field
`[-3.5, 0.75, -0.85]` with the high letters. Treat the banner seen in
September 2026 as temporary. Keep the recessed and stepped east
returns quieter, with simple lit panes by the room grid. The base
gets a dark lintel, shopfront glass and the hotel entrance in the
northern portion of Towarowa.

## 4. Roof

The rim is level along Towarowa in Mapillary
`map_1880523509992686.jpg` and in STRABAG's topped-out photos. Its
plan follows the notched OSM footprint. The older
`refs/moxy_city/3dtiles/moxy_city_top.png` locates the predecessor roofs.
Use a dark flat membrane and a shallow parapet. The top equipment
layout remains open until a current overhead view is accessible.

## 5. Colour and material

Use charcoal wall panels `#4b5055`, copper-orange accent `#bf7654`
and dark graphite aluminium frames `#242a31`. Reflecting glass is
muted blue-grey `#5e7986`. The base is deeper charcoal and the
provisional flat membrane is dark slate `#42464c`. Use M_STONE,
M_PANE and M_PAVILION.

## 6. Ground

Keep the collision ring at the recessed base. Leave the cycle path
and the paved entrance apron clear. Place revolving-door glazing
and magenta parody letters above the north-half Towarowa entrance.
The Kotlarska pavement wraps the glass corner.

## 7. Night and hours

Night check: no night photo (Marriott lists a matching dusk exterior but the image host blocked the local download), family default

Family: neon and letters, screens and shop glass

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | above the Towarowa lobby door | magenta pink | all night | kit_crown_band with lamp enabled and shared glyphs spelling MOKSI |
| letters | high on the short ends | magenta pink | all night | kit_crown_band with lamp enabled and shared glyphs spelling MOKSI |
| lobby | recessed Towarowa entry and glazed north corner | warm neutral | all night | kit_lobby |

By day and in rain: Low western sun catches the copper lattice and the
north corner reflects cool sky. Rain catches the pink letters and the
warm lobby glow near the entrance.

## 8. Detail level and budget

L2 triangle budget 2125. The full facade plan estimates 1918 triangles.
The base allowance includes the roof, structural recess, grouped
orange bands and lettering. Review the massing turntable before the
day, dusk and night facade sheets.

```sh
python3 -I tools/facade_budget.py casement:154 panes:126 ribbon:14:5 lesenes:1:21 shade:12 shopfront:9 --base=390 --budget=2125
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | stepped prism | 72 × 20 m envelope, 27.4 m parapet | along Towarowa | M_STONE charcoal | Straight slab with the wide north head and stepped back |
| base | recessed prism and kit_shopfront | 4.3 m high, 0.55 m undercut | west foot and north entrance | M_STONE and M_PAVILION | Dark plinth and open lobby |
| roof | flat deck and rim | 26.9 m deck, 0.5 m rim | body outline | M_STONE slate | Straight top line |
| lattice | kit_lesenes and kit_shade | paired room bays over seven rows | Towarowa and Kotlarska | M_STONE copper orange | Two-storey orange grid |
| rooms | kit_casements and kit_ribbon | seven guest rows | long west front and north glass wrap | M_PANE and M_STONE | Paired windows beside the wide corner bands |
| entry | kit_lobby and neon letters | tall ground glazing | Towarowa door and north wrap | M_PAVILION and M_LAMP | Warm lobby and magenta sign |
