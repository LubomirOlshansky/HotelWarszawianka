# Błękitny Wieżowiec (Plac Bankowy 2) — Ground Level & Podium (`blekitny`)

## Identity

- Site key: `blekitny` (`TOWERS` entry in `game/scripts/landmarks/skyline.gd`: `_blekitny_base`, `_blekitny_vault`, `_blekitny_roof`, `_blekitny_mast`).
- Address: Plac Bankowy 2 / ul. Tłomackie / Al. Solidarności, Śródmieście, Warsaw.
- Scope of 2026-12-15 ground-level remodel: podium ground floor (`0..5.2 m`), white stone colonnade arcades, monumental 2.5-storey white entrance portals on both Plac Bankowy and ul. Tłomackie, glazed barrel-vault hall ends (`_blekitny_vault`), recessed warm-lit base cafés/shops (parody/unbranded signs only per `game/data/brand_denylist.json`), and the 30 m plaza-to-metro zone (`game/scripts/blekitny_plaza.gd`: NW white concrete stairs/ramps, railings, raised white planter walls, bike racks, café seating, and M1 Ratusz-Arsenał metro approach). Upper tower shaft (> 30 m), `_blekitny_roof`, and `_blekitny_mast` remain untouched (owned by another thread).

## Detail level

- **Level**: L3 (hero Plac Bankowy landmark at driving zoom 30–40 m and tram reel zoom 60–90 m).
- **Triangle budget**: 4200 triangles (priced before building: existing tower/podium/vault/roof/masts ~1,520 tris + white colonnade arcades, 2 monumental white entrance portals, vault end mullions, and recessed warm-lit ground cafés/shops ~1,900 tris → ~3,400 tris actual, budget 4200).

## Massing

Local podium frame: `O = (-1505.9, -1140.0)` (NW corner), along-axis `A = (0.454, 0.891)` (NNW → SSE along Plac Bankowy, `92.2 m`), outward WSW `B = (-0.891, 0.454)` facing Plac Bankowy, tram tracks, and M1 Ratusz-Arsenał metro entrances.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| main glass tower shaft (`b[3600]`, `b[3614]`) | `mh=16.5..100 m`, crown `92.4..110 m` | matches `bankowy_area_top.png`, `h000`, `h270`, `h315` (kept untouched above 30 m) | match (110.0 m) |
| north & south stepped glass podium (`b[3606]`, `b[11572]`, `b[3601..3605]`) | `u=-1.3..71.0` and `77.3..92.2`, stepped `10.9..30.7 m` | matches `VpgRst64tw3Wf7RmuCnb7w_h026.jpg`, `h045`, `h270`, `top` | match (17.5–30.7 m) |
| ground-floor white colonnade & portals (added on `b[3606]`/`b[11572]` base) | `u=0..91.5, y=0..4.8 m`, portals `u=71.0..77.3, y=0..10.8 m` | crisp white square-column ground arcades + 2.5-storey white portals on both Plac Bankowy & Tłomackie (`VpgRst..._h026.jpg`, `GSjQn..._h259.jpg`) | fixed (4.8 / 10.8 m) |
| arched glass barrel-vaulted hall (`b[3607..3609, 3615, 11097, 11570, 11571]`) | `u=71.0..77.3, v=-33.9..-1.2`, h 27.4 m | continuous half-cylinder glass vault with light ribs and gridded arched ends (`VpgRst..._h026.jpg`, `GSjQn..._h259.jpg`) | match (27.4 m) |
| stepped west glass bay boxes (`b[3616]`, `b[3617]`) | `u=11.9..34.7` & `42.0..64.5`, `mh=3.3..10.9 m` | protruding reflective blue-glass podium bays over ground cafés (`21Q77j..._h113.jpg`) | match (10.9 m) |
| roof plant box, steel screen & antennas | atop `110 m` crown | owned by another thread (`_blekitny_roof`, `_blekitny_mast` untouched) | match (136.0 m) |

3D check: 2026-12-15 against `refs/bankowy_area/3dtiles/bankowy_area_top.png`, `h000.png`, `h045.png`, `h135.png`, `h270.png`, `h315.png`.

## Colour

- Tower & stepped podium glass: `#2f6cbf` (`S_GRID` reflective blue panel grid).
- Barrel-vault glass & ribs: `#3d5f80` (`M_GLASS`) with aluminium mullions/ribs `#c9d2d8`.
- Ground-floor colonnade, 2.5-storey portals, and NW stairs/planters: crisp white architectural stone/concrete `PAL_WHITE_STONE` (`#ebe8df`).
- Recessed ground café/shop frames & horizontal canopy overhang: dark charcoal aluminium `PAL_IRON` (`#262a2f`).
- Warm café/lobby interiors: `M_PAVILION` (`#ffe0a3` / `#fff2d6`); unbranded/parody fascia accents in warm amber (`#e0a43b`) and muted teal/red (zero real brand names per `game/data/brand_denylist.json`).

## Facades

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | Plac Bankowy & M1 metro | 270 | `refs/blekitny_base/streetview/VpgRst64tw3Wf7RmuCnb7w_h026.jpg`, `refs/blekitny_base/streetview/21Q77j-r2iB5GKJxFSOCJw_h113.jpg`, `refs/blekitny_base/streetview/WI19WmC1Ckf2YA54aBV9XA_h351.jpg` | yes | stepped blue-glass podium above crisp white colonnade piers/frames, monumental 2.5-storey white entrance portal framing the gridded glass barrel vault, recessed dark-framed cafés/shops (unbranded/parody only), white raised planter walls, bike racks, and broad plaza to M1 metro |
| north | Al. Solidarności & NW corner | 180 | `refs/blekitny_base/streetview/iWll_TciCrl7pnF9Lqsu_Q_h176.jpg`, `refs/blekitny_base/streetview/fJcCxE2Cm1qCEXv9zFpRYA_h146.jpg` | yes | dark-framed ground restaurant/grill frontage under dark horizontal transom overhang and blue-glass podium, fronted by white concrete stairs, accessibility ramp, dark metal railings, and planted shrubs |
| east | ul. Tłomackie | 90 | `refs/blekitny_base/streetview/GSjQnPeOsURKUPaqosEXiA_h259.jpg` | yes | matching 2.5-storey white entrance portal framing the east arched glass barrel-vault end, recessed ground shopfronts under blue-glass podium |
| south | passage to Plac Bankowy 4 | 0 | `refs/bankowy_east/streetview/_SZUqtl8msEvK5Yr93h-Ag_h167.jpg` | no | stepped blue-glass south podium return with white corner colonnade bay meeting the pedestrian link to `bankowy_east` |

## Roof

- Stepped podium flat grey roofs (`#a99c99`) at 10.9, 17.5, 24.1 and 30.7 m; barrel vault arched glass half-cylinder to 27.4 m with light ribs every ~3 m.
- Tower roof at 110 m (`_blekitny_roof` and `_blekitny_mast`: screen, white helipad plant box, red-and-white masts, grey pole) untouched.

## Ground

- **Colonnade & portals (`skyline.gd` `_blekitny_base` & `_blekitny_vault`)**:
  - Monumental 2.5-storey white entrance portals (`y = 0..10.8 m`, side piers `1.2 m` wide, deep white lintel `8.6..10.8 m`) at both ends of the barrel vault (Plac Bankowy west face & ul. Tłomackie east face), framing tall warm-lit recessed lobby glazing & dark-framed revolving entrance doors (`M_PAVILION`).
  - Crisp white square-column ground colonnade (`y = 0..4.6 m`) along the south podium wing (4 bays), white framed double-bay arcade portals & round/square white columns north of the portal (`u = 28..70 m`), and recessed dark-framed warm-lit cafés, grill bar & shops around the west, NW, and east podium bases (no real brands: no Sphinx, no Rossmann, no Costa).
- **30 m plaza-to-metro zone (`game/scripts/blekitny_plaza.gd`, `Places.TABLE` key `blekitny_plaza`)**:
  - NW corner white concrete terrace retaining wall, stairs, sloped accessibility ramp, dark steel handrails, and corner bollards (`iWll_TciCrl7pnF9Lqsu_Q_h176.jpg`).
  - White concrete raised planter walls overflowing with green shrubs along the west podium & plaza islands, 6 U-shaped bike racks with parked bicycles (`21Q77j..._h113.jpg`), outdoor café terrace tables/chairs/umbrellas, plaza benches, warm bollard lamps (`LIT_SIGN`), dark pedestrian guide railings along the tram/metro approach, and commuters connecting cleanly to `Props.add_metro_entrance`'s M1 Ratusz-Arsenał entrances (`ref 3` & `ref 4`).

## Night and hours

- Family: office tower, screens and shop glass
- Profile: `office_rows` (tower & stepped glass podium `S_GRID`) + warm `M_PAVILION` ground cafés/shops and entrance vault lobbies + `M_LAMP` unbranded/parody café fascia accents.
- By day and in rain: reflective blue-glass podium boxes mirror sky and dusk clouds above crisp white stone colonnades and portals; in rain the warm-lit ground cafés and towering white portal glow reflect across the wet plaza toward the metro entrances.
- Night check: 2026-12-15 against `refs/bankowy_wp/night/bankowy_night_1.jpg` and `bankowy_night_3.jpg` (bright warm ground-floor cafés, glowing vaulted lobby entrance, lit M1 Ratusz-Arsenał metro entrances/canopies, and scattered office bands up the glass shaft).

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | west & east 2.5-storey white portal entrances and ground cafés/shops | warm interior glow (`#ffe0a3` / `#fff2d6`) | evening & night | `kit_shop_band` / `M_PAVILION` |
| letters | unbranded/parody café fascia accents (`GRILL`, `KAWIARNIA`) | warm amber (`#f2b244`, `M_LAMP`) | evening bright | `kit_letters` (`M_LAMP`) |
| aviation | roof antennas atop 110 m shaft | red (`DUSK_RED`, untouched in `_blekitny_mast`) | dusk & night | `_blekitny_mast` |

## Parts

| part | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| tower shaft & stepped podium | prisms | mapped, 10.9–110 m | `b[3600..3617]`, `b[11572]` | `S_GRID` `#2f6cbf` | reflective blue glass shaft & stepped podium |
| glass barrel vault & gridded ends | cylinder + mullions | `6.3 × 33 × 27.4 m` | `u=71.0..77.3, v=-33.9..-1.2` | `M_GLASS` `#3d5f80` / `#c9d2d8` | arched hall & gridded glass ends (`_blekitny_vault`) |
| white entrance portals (west & east) | 2.5-storey stone frame | `7.4 × 1.4 × 10.8 m` | both vault ends (`v=+0.2`, `v=-34.2`) | `M_STONE` `PAL_WHITE_STONE` / `M_PAVILION` | monumental white entrance portals & warm lobbies |
| ground colonnade & white arcade frames | columns + lintel beams | `91 × 1.3 × 4.6 m` | west & east podium ground | `M_STONE` `PAL_WHITE_STONE` | white square/round columns & arcade beams |
| recessed base cafés, grill & shops | recessed glazed bays | `0.15..4.1 m` | west, north & east podium ground | `M_PAVILION` / `PAL_IRON` / `M_LAMP` | warm-lit unbranded/parody base retail (`kit_shop_band`, `kit_letters`) |
| roof plant box, screen & antennas | prisms + frustum | 110–136 m | tower roof | `S_FRAME` / `#e6e8e6` / `#c8322b` | untouched (`_blekitny_roof`, `_blekitny_mast`) |
