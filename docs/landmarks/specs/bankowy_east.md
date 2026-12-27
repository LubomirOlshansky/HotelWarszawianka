# Plac Bankowy 4 — East Block (`bankowy_east`)

## Identity

- Site key: `bankowy_east` (unnamed OSM outline `b[3986]` at `(-1399, -1017)`, `lod2[3684]` midpoint `(-1397.60, -1019.00)`).
- Address: Plac Bankowy 4 / ul. Senatorska, Śródmieście, Warsaw (1960s modernist residential *galeriowiec* slab over continuous ground-floor retail shops).

## Detail level

- **Level**: L2
- **Triangle budget**: 4500 triangles (priced via `tools/facade_budget.py` before building; **Exception**: 121.4 m long 7-storey slab + 26 m south Senatorska return wing + two 27.4 m stair towers + 216 dressed west-front windows + lit `kit_letters` for the Kerfik Express supermarket sign).

## Massing

Local frame: `O = (-1444.60, -1065.10)`, along-axis `A = (0.5001, 0.8660)` (NNW → SSE, `121.4 m`), outward WSW `B = (-0.8660, 0.5001)` facing the tram track and Plac Bankowy.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| main 7-storey slab (`b[3986]`) | `u=0..121.4, v=-12.5..0`, h 24.1 m (LoD2) | matches `h045`, `h090`, `h270`, `top`; flat roof with pale coping and dark ground overhang | match (24.1 m) |
| west ground overhang (`b[3987]`) | `u=0..121.4, v=0..0.66`, h 4.3 m (OSM) | continuous dark canopy/fascia over recessed shops in `YC9Ng5stU3s5szrBHOX5uw_h359.jpg` | match (4.3 m) |
| north stair/lift tower (`b[3990]`) | `u=2.3..11.5, v=-11.8..-7.0`, h 27.4 m (OSM) | white/cream tower rising 3.3 m above main slab roof in `top`, `h090`, `h135` | match (27.4 m) |
| south stair/lift tower (`b[3991]`) | `u=108.9..116.4, v=-12.9..-6.9`, h 27.4 m (OSM) | matching white/cream tower rising 3.3 m above south end in `top`, `h045`, `h090` | match (27.4 m) |
| south Senatorska 4-storey wing (`b[3984]`) | `u=109.1..121.4, v=-38.6..-12.5`, h 14.2 m (OSM) | 4-storey loggia wing along Senatorska in `Wk8p6lljyKMTKp6t-aJBjA_h350.jpg`, `h000`, `h045` | match (14.2 m) |
| south wing penthouse setback (`b[3989]`) | `u=109.1..117.1, v=-38.6..-12.9`, h 17.5 m (OSM) | recessed attic block atop south wing in `h000`, `h045`, `top` | match (17.5 m) |
| courtyard low utility shed (`b[7092]`) | `u=85.3..91.3, v=-27.3..-21.3`, h 2.5 m (OSM) | small low grey service box in courtyard (`top`, `h090`) | match (2.5 m) |

3D check: 2026-12-15 against `refs/bankowy_area/3dtiles/bankowy_area_top.png`, `h045.png`, `h090.png`, `h270.png` and `h315.png`; adjacent named wing `lod2[3322]` (`Urząd Miasta Stołecznego Warszawy`, `u=11.3..40.6, v=-38.4..-8.2`) stays separate and untouched.

## Colour

- Main plaster: warm pale beige-ochre `#dfd4b6`.
- Trim / stair towers / concrete coping / loggia parapets: pale off-white stone `#e6e0d2` (`PAL_WHITE_STONE`).
- Ground-floor overhang & shopfront frames: dark charcoal steel `#262a2f` (`PAL_IRON`), red accent fascia/frames `#c8322e` (`PAL_SIGNAL_RED`) on the central-south café, and red/blue/white parody supermarket fascia (`#d22b2b`, `#1d52a8`, `#ebe8df`) for **Kerfik Express**.
- Roof: flat grey-brown tar/gravel `#6a655e` with pale concrete perimeter coping.
- Window glass: `PAL_GLASS_DARK` (`#323a40`) with crisp white sashes (`PAL_WHITE_STONE`) and dark thin steel French-balcony railings (`PAL_IRON`) on the wide living-room bays.

## Facades

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | Plac Bankowy / tram track | 270 | `refs/bankowy_east/streetview/YC9Ng5stU3s5szrBHOX5uw_h359.jpg`, `refs/bankowy_east/streetview/CAoSFkNJSE0wb2dLRUlDQWdJREUyUGU0RGc._h130.jpg`, `refs/bankowy_east/streetview/5hOm0A5okHgV8T0CyEna9A_h059.jpg` | yes | recessed dark-framed ground shops (north pub, central shops, red café, Kerfik Express with lit red/blue/white fascia & blade sign), 6 residential floors in beige-ochre plaster with 18 repeating `[2, 1]` French-balcony + small-window pairs, pale roof coping |
| south | ul. Senatorska | 0 | `refs/bankowy_east/streetview/Wk8p6lljyKMTKp6t-aJBjA_h350.jpg` | yes | blank beige-ochre slab gable with ground corner shopfront (no real billboard); 4-storey return wing with ground shops and 3 floors of continuous recessed loggia balconies |
| east | inner courtyard | 90 | none (closed interior courtyard; massing read from 3D Tiles top & h090) | no | 6 continuous horizontal open access gallery bands (galeriowiec) flanked by two 27.4 m white stair/lift towers with vertical stair slots; low courtyard shed |
| north | passage to Błękitny Wieżowiec | 180 | `refs/bankowy_east/streetview/_SZUqtl8msEvK5Yr93h-Ag_h167.jpg` | no | blank beige-ochre slab end wall with north corner pub shopfront; adjacent `lod2[3322]` wing left separate |

## Roof

- Flat grey-brown tar/gravel roof (`#6a655e`) at `24.1 m` with pale concrete perimeter coping (`23.6..24.2 m`), low rooftop vent boxes, and two protruding white-plaster stair/lift towers (`27.4 m`) capped with dark roofing along the east edge.
- South Senatorska return wing has a flat grey-brown roof at `14.2 m` with its recessed upper penthouse core at `17.5 m` and pale coping.

## Ground

- Continuous ground-floor retail band (`0..4.3 m`) recessed `0.85 m` beneath the continuous dark fascia overhang (`3.45..4.30 m`):
  - `u = 1.0..24.5`: north pub/café dark-framed warm-lit shopfront (unbranded, no THAISTY).
  - `u = 25.0..66.5`: central retail & bookshop bays (dark & pale aluminium shopfronts).
  - `u = 67.0..77.5`: signal-red café/bistro shopfront (unbranded).
  - `u = 78.0..94.5`: **Kerfik Express** parody supermarket (bright warm-white illuminated shopfront, white/red/blue fascia with original split geometric emblem, lit `"KERFIK"` and `"EXPRESS"` `kit_letters`, and projecting lit blade sign — strictly compliant with `game/data/brand_denylist.json`).
  - `u = 95.0..120.4`: south dark-framed shops + corner shop bay on the south gable + Senatorska ground shops.
- Street-level wooden slatted benches on concrete blocks, planted green strip hedges/grass beds, and north pub terrace (white umbrellas, tables, red chairs, patrons) are built in Place script `game/scripts/bankowy_east_strip.gd` (`Places.TABLE` key `bankowy_east_strip`).

## Night and hours

- Family: residential grid, screens and shop glass
- Profile: `flats_warm` (`kit_flat(6.0)` + `kit_night("flats_warm")`)
- By day and in rain: warm beige-ochre plaster catches late-day dusk gold on the west face while dark-framed recessed shopfronts stay shaded under the overhang; in rain the bright Kerfik Express and red café windows reflect onto the wet promenade paving.
- Night check: 2026-12-15 against `refs/bankowy_east/streetview/CAoSFkNJSE0wb2dLRUlDQWdJREUyUGU0RGc._h130.jpg` and `refs/bankowy_wp/night/bankowy_night_4.jpg` (bright illuminated ground-floor shopfronts — supermarket brightest, red café warm, adjacent shops glowing — beneath scattered warm lit residential flat windows above).

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | west front ground shops `u=1..120`, south corner, Senatorska ground | warm interior glow (`#ffdfa0` / `#fff4dc`) | evening bright, late shops warm | `kit_shop_band` / `M_PAVILION` |
| letters | Kerfik Express fascia & blade sign (`u=78..94.5, y=3.5..4.35`) | bright white/red/blue (`M_LAMP`) | lit all evening & night | `kit_letters` (`M_LAMP`) |
| stairwells | north & south stair/lift towers east slots | soft warm glass | evening & night | `kit_stair_strip` |

## Parts

| part | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| main slab & overhang | prism | `121.4 × 12.5 × 24.1 m` | `u=0..121.4, v=-12.5..0` | `M_STONE` `#dfd4b6` / `#6a655e` | 7-storey modernist slab (`kit_prism`) |
| north & south stair towers | prism | `9 × 5 × 27.4 m` | east edge `u=2..11`, `u=109..116` | `M_STONE` `#e6e0d2` | protruding lift/stair cores + `kit_stair_strip` |
| south Senatorska wing & setback | prism | `26.1 × 12.3 × 14.2/17.5 m` | `u=109.1..121.4, v=-38.6..-12.5` | `M_STONE` `#dfd4b6` | 4-storey loggia return wing (`kit_balcony_run`) |
| west French-balcony windows (6 × 18) | recessed casement + rail | `2.24 × 2.05 m` | west front floors 2–7 | `M_GLASS` / `PAL_WHITE_STONE` / `PAL_IRON` | `kit_french_balcony` + `flats_warm` |
| west small square windows (6 × 18) | recessed casement | `1.04 × 1.22 m` | west front floors 2–7 | `M_GLASS` / `PAL_WHITE_STONE` | `kit_casement` + `flats_warm` |
| ground retail & Kerfik Express fascia | shopfront + lit letters | `120 × 4.3 m` (Kerfik `16.5 m`) | west ground `0..4.3 m` | `M_PAVILION` / `M_LAMP` / `M_STONE` | `kit_shop_band` + `kit_letters` + blade sign |
| east courtyard galleries & shed | recessed bands + box | `121.4 m` (6 bands) + `6 × 6 × 2.5 m` | east courtyard face | `M_STONE` / `M_GLASS` | 6 *galeriowiec* gallery parapets |
