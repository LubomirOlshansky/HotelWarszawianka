# ibis Styles Warszawa City

## 1. Identity

The hotel occupies the dark glass slab at Grzybowska 43, on the
Waliców corner. Long teal window bands and a charcoal frame sit above
a low L-shaped terrace and a broad mid-height shoulder. A recessed
equipment screen crowns the flat roof. MDJZ designed both the
mixed-use building and its hotel fit-out. [MDJZ Architekci](https://mdjz.pl/),
[Hotel project entry](https://eurobuildawards.com/projects/projekt-konkursowy-559/),
[Accor](https://all.accor.com/hotel/B0R2/index.en.shtml)

## 2. Massing

Use the named OSM outline's 44 × 28 m envelope. From
(−2181.7, −75.7), the west wall runs south-southeast along
(0.274, 0.962). Keep the short dogleg at the Grzybowska corner.
The shaft holds the east Waliców line and the projecting north line,
steps in 5.8 m from the west side and ends about 7.7 m short of
the south party wall. The west shoulder starts about 6 m south of
the Grzybowska corner and meets the south party wall. A lower south
deck wraps the southeast corner.

3D check: refs/ibis_styles_city/3dtiles/ibis_styles_city_top.png 2026-12-01

The supplied image manifest records a 2026-12-03 render. The surrounding
construction in the capture is older than the April 2025 street
photographs. Map measurements use
`python3 -I tools/massing_parts.py -2225,-115,-2109,-13 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Grzybowska 43 shaft at −2167, −63 | Named shell, 7 corners, 44 × 28 m, 1165 m², h 46.0 m, OSM only | Dark main slab, ground plus roughly 12 upper rows. Four-storey and seven-storey steps occupy the south and west | fixed: 42.6 m shaft roof, allowing a 3.2 m room rhythm and a taller base |
| Entrance terrace | Inside the named plan | One low level at the northwest corner before the higher west shoulder begins, visible in orbit 180 | fixed: 4.3 m plinth with the north corner dogleg |
| South podium | Inside the named plan | Four levels and a flat pale south terrace on the Waliców side, about one third of the main height | fixed: 13.2 m podium with a terrace at the southeast corner |
| West shoulder | Inside the named plan | Seven levels with a flat dark-grey west ledge and a broad pale south party wall, shown by orbits 000 and 300 | fixed: 22.6 m shoulder, full depth at the west wall with a south roof return |
| Shoulder plant | Unmapped separately | Light service block behind the south wall and a short cluster inside the grey deck, visible from the south | fixed: two low grey plant blocks behind the shoulder rim |
| Shaft crown | Included in 46.0 m tag | Dark flat membrane and an inset rectangular screen. The top view shows silver ducts and two dark fan banks inside | match: 45.8 m screen top with an open interior and grouped plant |
| Housing at −2153, −20 | h 50.5 m, 59 × 30 m, 1300 m², OSM only | Adjacent plot south of the party wall is under construction in the older capture | not ours: leave the newer housing on its own outline |
| Apartments at −2200, −17 | h 40.6 m, 146 × 59 m envelope, 4046 m², LoD2 roofs around 10 and 26–29 m | Broad apartment development west of the hotel, scaffolded in the reference | not ours: Mennica Residence, separate across the west access lane |
| North and east street context | Outside the survey box | Low old street roofs north of Grzybowska and tenement backs across Waliców with clear streets in between | not ours: the hotel stops at the corner plot |

## 3. Facade

Stack deep-blue glass ribbons between dark spandrels. Along Waliców
from south to north, count the narrow glass wrap, eight broad glazed
groups and a blind corner panel as
`[0.8, 2, 2, 2, 2, 2, 2, 2, 2, -1.5]`. Use two mullion cells
per broad group. The south end changes to the blind return of the
shoulder and the lower terrace roof. Carry the bottom dark shop and
garage band under the podium. Mapillary `map_1815124621999500.jpg`
shows the Grzybowska 43 address and the ground-floor glass. The
opening photos show the lower corner letters. [Opening photos](https://nowawarszawa.pl/ibis-styles-po-raz-pierwszy-w-warszawie/)

On Grzybowska, the broad face bands break into six visible groups
with a narrow corner wrap and a blind shoulder return. Use
`[0.7, 2, 2, 2, 2, 2, 2, -1.2]` from Waliców toward the west.
Use `kit_curtain` or `kit_ribbon` for the coloured panels and dark
mullions, with `kit_shopfront` at street level. Group the repeat as
one opening per room for `hotel_grid`; use closer mullions within
the panes. The lower mixed-use bands can use office hours for the
offices. Use plainer wrapping ribbons at the west access lane and
on the south shaft return. Keep the pale south party wall blind.

## 4. Roof

In `refs/ibis_styles_city/3dtiles/ibis_styles_city_top.png`, the dark
flat roof has a clear walkable rim around a second, screened
rectangle. Group the silver duct runs into three raised units and
the repeated dark openings into two rectangular fan banks. The
screen is about 3.2 m above the main deck. The exposed west and
south terraces are flat, lighter grey than the shaft roof. Put two
small plant masses directly behind the pale south wall on the
taller shoulder.

## 5. Colour and material

Use dark slate-blue wall and spandrels `#3b4653`, muted teal accent
glass `#64818a` and charcoal mullions `#222b34`. The exposed
south party wall is pale grey `#aaa9a2`. Main roof membrane reads
blue-grey `#525963` with pale galvanized plant. Use M_STONE,
M_PANE and M_PAVILION.

## 6. Ground

Set the glass lobby and ground-floor shops along Grzybowska, with
small grille and door bays extending down Waliców. The garage ramp
is behind the dark signage on the southeast side. Place the solid
collision ring behind the pavement edge. Leave the west access lane
open.

## 7. Night and hours

Night check: no night photo (searches returned daylight exteriors at Grzybowska 43 and night views of other ibis hotels), family default

Family: neon and letters, screens and shop glass

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | above the entrance and on the low corner address band | white with a muted lime hotel panel | all night | kit_crown_band with lamp enabled and shared glyphs spelling IBIK and 43 |
| lobby | street-level glass lobby along Grzybowska | warm neutral | all night | kit_lobby |

By day and in rain: The west returns pick up low sun and the Waliców glass
mirrors the sky. At night the wet junction catches the low lobby glow
and small highlights from the letters.

## 8. Detail level and budget

L2 triangle budget 1550. Pre-build estimate 1394 triangles for the
grouped curtain wall, lower ribbons, glazing and shades. The base
allowance covers the shell, terraces, plant and letters. Confirm the
setbacks in the turntable before the day and night facade sheets.

```sh
python3 -I tools/facade_budget.py curtain:1:320 ribbon:12:8 shopfront:10 lesenes:1:26 shade:30 --base=300 --budget=1550
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| entrance base | dogleg prism and kit_shopfront | 44 × 28 m envelope, 4.3 m high | Grzybowska and Waliców corner | M_STONE and M_PAVILION | Low entrance terrace |
| podium | stepped prism | four levels to 13.2 m | lower south and east | M_STONE slate-blue | Exposed southeast terrace |
| shoulder | stepped prism | seven levels to 22.6 m | west flank and south party wall | M_STONE slate and concrete | Broad shoulder and pale wall |
| shaft | prism and kit_curtain | approximately 36 × 22 m, deck at 42.6 m | flush toward Waliców | M_STONE and M_PANE | Tall glazed slab and dark frame |
| crown | screen and flat plant blocks | 30 × 15 m screen, top at 45.8 m | set in on the shaft roof | M_STONE membrane and galvanized grey | Nested dark rim with silver plant |
| lobby and letters | kit_lobby and neon letters | one storey | Grzybowska | M_PAVILION and M_LAMP | Warm entrance with low lettering |
