# Hotel Saski (Plac Bankowy 1 / Otto Pizzieri)

Site `hotel_saski` covers the mapped building `b12827` at Plac Bankowy 1, together with its
stepped north Plac Bankowy apron and the summer terrace of the ground-floor Italian restaurant
(parody name **OTTO PIZZIERI**). The outer plan comes from the named ring in `centrum.json`,
checked volume by volume against the 2026-12-10 3D Tiles views, Street View, Mapillary, and
Fotopolska day/night/aerial photography.

> **Source conflict note (photos vs earlier spec/brief):** The 3D Tiles north-up top view
> (`refs/hotel_saski/3dtiles/hotel_saski_top.png`), Street View panos, Mapillary frames, and
> Fotopolska photos all confirm that the **north** facade faces **Plac Bankowy** (with the curved
> stepped granite apron, the Otto Pizzieri summer terrace on its east half, the central pediment
> with circular oculus, three first-floor stone balconies, and 17 symmetrical bays), the **west**
> facade faces **ul. Przechodnia / Elektoralna** and the green-domed Bank Polski rotunda (narrow
> sidewalk, no terrace), the **east** facade faces **ul. Marszałkowska** (with a second restaurant
> sign near the NE corner), and the **south** wall is the party wall adjoining the larger
> vertical-finned modern neighbour block to the **south** (not east). This spec and the model
> follow the photos.

## 1. Identity

The former Kossecka house gained its classicist fronts on Plac Bankowy in the 1820s, was rebuilt
as Hotel Saski after the war, and was later restored as offices over a lively ground-floor retail
and restaurant plinth. Its five signature features are:

1. The **rounded northwest corner** and rusticated arched ground-floor arcade curving from
   ul. Przechodnia/Elektoralna onto Plac Bankowy.
2. The **17-bay north Plac Bankowy front** with three Corinthian giant-pilaster risalits, a
   central **triangular pediment with circular oculus**, three first-floor stone balconies, and
   zinc-grey hipped mansard roof lined with dormers.
3. The **curved 4-step granite Plac Bankowy apron** carrying four classic Warsaw multi-globe lamp
   posts and a long low hedge planter.
4. The **Otto Pizzieri summer terrace** on the east half of the north apron: three cream pitched
   awnings against the wall, three white octagonal umbrellas, four white square tree planters, two
   rows of wooden tables and chairs, a low timber barrier planter, and **warm festoon string
   lights** strung on five slim black poles.
5. The **evening architectural lighting** (2019 Allan Starski / MAAS Projekt scheme): warm
   amber-cream uplighting on the Corinthian pilaster risalits and cornice line, bright warm
   ground-floor restaurant and boutique windows, wall lanterns at the central entrance arches,
   glowing multi-globe street lamps, festoon bulbs, and warm gold **OTTO PIZZIERI** channel
   letters above the restaurant bays.

References:
- [Bankowy 1, Fotopolska](https://fotopolska.eu/Warszawa/b83004,Bankowy_1.html)
- [Warsaw Architecture Award, Hotel Saski](https://www.nagroda-architektoniczna.pl/nominations/hotel-saski/)
- [Plac Bankowy 1 renovation](https://builder4future.pl/2018/05/09/metamorfoza-placu-bankowego-1/)

## 2. Massing

Plan coordinates are game metres east (`+x`) and south (`+z`, so `-z` is north). The outer ring
starts at the southwest corner `(-1457.3, -846.4)` and runs clockwise in plan (west, rounded NW
curve, north, short NE bevel, east, south). Grade is sampled once on the building front and walls
sink 0.6 m below the lowest terrain on the ring. Heights below are above that grade.

| Block | Plan in metres | Height |
| --- | --- | --- |
| West range (ul. Przechodnia / Elektoralna) | 22.2 m straight facade + 18 m rounded 4-facet NW corner return | 16.1 m eave, 20.2 m roof deck |
| North range (Plac Bankowy hero) | 46.1 m straight front, 3 shallow risalits, central pediment | 16.1 m eave, 18.6 m pediment peak, 20.2 m roof deck |
| East range (ul. Marszałkowska) | 3.0 m NE bevel + 42.1 m straight facade | 16.1 m eave, 20.2 m roof deck |
| South range (party wall) | 59.0 m skewed wall shared with the south neighbour block | 16.1 m eave, 20.2 m roof deck |
| Inner court | open skewed void ~38 × 16 m | open to grade, court walls to 20.2 m |
| North apron & terrace | curved 4-step granite plinth 5.5–11.5 m north of the north wall (within `SITE_REACH = 24 m`) | +0.60 m apron deck above lower street pavement |

The mapped outline spans `x = -1457.3..-1396.2` and `z = -889.1..-844.1`. With the north apron
and terrace (`z` to `-901.5`), all geometry stays within `site["box"].grow(SITE_REACH)` (`24 m`)
and inside a single 512 m sector `(-3, -2)`, so the terrace is built directly as part of the
`hotel_saski` site (zero extra draw calls, visible in both city and `--solo=hotel_saski`
renders).

3D check: refs/hotel_saski/3dtiles/hotel_saski_top.png 2026-12-10, with all eight orbit views (`h000`..`h315`).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Hotel Saski perimeter block at -1425, -875 | OSM outline 60 x 45 m, 29 corners, 2314 m2, LoD2 h 10.9 m | 3 masonry storeys + dormer mansard roof, eave ~16.1 m, roof deck ~20.2 m, rounded NW corner | match (existing 16.1 / 20.2 m heights match 3D Tiles p50 16.8 / max 20.8 m) |
| North central pediment & roof plant | not mapped in OSM | triangular gable pediment with oculus over the 5-bay central north risalit; chiller/plant box on north deck and two stairhead bulkheads | fixed: added north central pediment with oculus and rooftop plant/bulkheads |
| Inner court | open void inside ring | open court ~38 x 16 m with classical north/west and red-brick south/east walls | match |
| North Plac Bankowy apron & summer terrace | OSM steps/paving north of edge 5 | curved 4-stepped granite apron bulging ~11 m on east half for the Otto Pizzieri terrace, narrowing to ~5.5 m west | fixed: added stepped granite apron, terrace furniture, umbrellas, canopies, planters, festoons, hedge and lamps |
| Bank Polski / Giełda rotunda parts at -1468, -893 (and 6 column parts -1465..-1468) | h 14.2 m / 7.6 m (OSM tag only) | green-copper domed rotunda across ul. Przechodnia/Elektoralna to the west | not ours: separate landmark `gielda` west across the street |
| South neighbour block (south of z = -844) | outside Hotel Saski outline | larger 4-storey flat-roof vertical-finned office block with gridded courtyard skylight | not ours: separate neighbour block adjoining the south party wall |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north | Plac Bankowy (main square & Otto Pizzieri terrace) | 180 | refs/hotel_saski/streetview/eCsG99hMcSZYkkcUXaGdTA_h161.jpg, refs/hotel_saski/streetview/eCsG99hMcSZYkkcUXaGdTA_h191.jpg, refs/hotel_saski/night/hotel_saski_night_3.jpg | yes | 17 symmetrical bays (1+5+5+5+1) in 3 storeys, 3 Corinthian pilaster risalits (4+6+4 pilasters), central pediment with oculus, 3 first-floor stone balconies, arched-recess ground floor with gold restaurant sign over the 5 east bays, 10 roof dormers, stepped apron with summer terrace on east half, hedge planter on west half, 4 multi-globe lamp posts |
| northwest | Plac Bankowy / ul. Przechodnia rounded corner | 225 | refs/hotel_saski/street/map_184097646986390.jpg, refs/hotel_saski/streetview/lJv_dKkkmEQnWtev5_GzhQ_h056.jpg | yes | 4-facet curved corner with round-headed ground-floor arches and engaged Corinthian half-columns, 2 upper storeys of rectangular casements, zinc-grey mansard roof with 3 dormers, granite steps tapering into sidewalk |
| west | ul. Przechodnia / Elektoralna (facing Bank Polski rotunda) | 270 | refs/hotel_saski/streetview/lJv_dKkkmEQnWtev5_GzhQ_h086.jpg, refs/hotel_saski/street/map_3880770758637778.jpg | yes | 10 bays alternating 5 wide round-headed brown-framed arches and 5 narrow rectangular openings between engaged Corinthian half-columns on ground floor, 1st-floor tall casements with triangular pediments over wide bays, 2nd-floor shorter casements, 5 roof dormers, narrow flat pavement without terrace |
| east | ul. Marszałkowska | 90 | refs/hotel_saski/streetview/UiHuDt055BKEJs56XnAVMg_h276.jpg, refs/hotel_saski/streetview/UiHuDt055BKEJs56XnAVMg_h306.jpg | yes | 13 bays (3+7+3) in 3 storeys, central 7-bay pilaster risalit with arched courtyard gateway and 1st-floor stone balcony, rectangular ground glazing with gold restaurant sign over the 3 north-east bays, 13 roof dormers, lawn and low hedge along sidewalk |
| south | party wall adjoining south neighbour block | 0 | none (party wall adjoining the south neighbour block; end returns verified from 3D Tiles top and orbit views) | no | mostly blind party wall behind the south neighbour block, 3 glazed return axes at each end on 3 storeys, plain zinc-grey roof slope without dormers |
| court | inner courtyard (seen through east gateway and from above) | 180 | refs/hotel_saski/photos/hotel_saski_court_1.jpg, refs/hotel_saski/photos/hotel_saski_court_2.jpg | no | open rectangular-trapezoidal court, cream-white classical north/west ranges and red-brick/stone south/east ranges with aligned flat panes, arched east passage, courtyard seating and overhead festoon cables |

- **Base (0.0–4.8 m)**: Dark grey granite plinth, shallow rusticated plaster bands, string course
  at 4.8 m with shade under it. On the west and rounded NW corner, alternate large round-headed
  arches and narrow rectangular windows. On the north Plac Bankowy front, 17 blind-arched
  rectangular glazed openings (5 warm-lit Otto Pizzieri bays on the east wing, 3 central arched
  entrances flanked by 2 glazed bays under the central balcony, 5 bright boutique bays on the west
  wing, 1 door bay on each end risalit). On the east Marszałkowska front, rectangular shop glazing
  around the central arched gateway.
- **Middle (4.8–15.7 m)**: Two masonry office storeys with sills at 5.96 m (tall 3.48 m casements,
  `Bars.CROSS`) and 11.55 m (2.63 m casements, `Bars.CROSS`). On the north front: 14 two-storey
  Corinthian pilasters framing the east risalit (4), central 5-bay risalit (6), and west risalit
  (4), plus three first-floor stone balustrade balconies (1-bay east, 3-bay central, 1-bay west).
  On the west front: alternating triangular pediments over the five wide first-floor bays. On the
  east front: central 7-bay risalit with pilasters and central 3-bay first-floor balcony.
- **Top (15.7–16.1 m)**: Continuous projecting main cornice ring with shade underneath, crowned on
  the north central risalit by a triangular classical pediment (`16.1–18.6 m`) pierced by a dark
  circular oculus.

Bay rhythms (`kit_rhythm`, read in each face's `kit_front_out` direction):

| Face | Ground floor | Upper masonry storeys (1st and 2nd) |
| --- | --- | --- |
| West, north to south (edge 0) | Same list with slot 4 negative for door; even slots arched, odd slots narrow rectangular | `[1.12, 0.89, 1.14, 0.88, 1.15, 0.88, 1.14, 0.89, 1.12, 0.99]` |
| Rounded NW corner (edges 1–4) | `[1]` arched per facet | `[1]` per facet |
| North, east to west (edge 5, 17 bays) | Same list with central slot 10 as arched entrance; east 5 bays + central 3 bays + west 5 bays bright warm glazed | `[1.10, -0.35, 1, 1, 1, 1, 1, -0.35, 0.94, 0.94, 1.04, 0.94, 0.94, -0.35, 1, 1, 1, 1, 1, -0.35, 1.10]` |
| East, south to north (edge 7, 13 bays) | Same list with central slot 7 negative for arched carriageway | `[1, 1, 1, -0.28, 0.94, 0.94, 0.94, 1.12, 0.94, 0.94, 0.94, -0.28, 1, 1, 1]` |
| South party wall (edge 8) | `[1, 1, 1, -10.2, 1, 1, 1]` flat panes | Same |
| Inner court | `[-1, 1, 1]` on passage face; others repeat upper | `[1, 1, 1]`, `[1.05, 1, 1, 1.05]`, `[]`, `[1, 1, 1]`, `[1, 1]`, `[1, 1, 1, 1]`, `[1, 1, 1, 1, 1, 1, 1, 1, 1]` |

## 4. Roof

Read from `refs/hotel_saski/3dtiles/hotel_saski_top.png` (2026-12-10) and
`refs/hotel_saski/photos/hotel_saski_aerial_terrace.jpg`. Zinc-grey hipped mansard slopes rise
from 16.1 m eave to a broad flat upper deck at 20.2 m around the open court. Raised hipped
dormers line every street slope (31 total: 5 west, 3 rounded NW, 10 north in groups of 1-4-4-1
flanking the central pediment, 13 east; none on the south party slope). A rectangular pale-grey
HVAC/chiller plant unit (~10 × 3.5 × 1.3 m) sits on the north roof deck behind the pediment, plus
two compact grey stairhead bulkheads on the north-west and north-east roof decks.

## 5. Colour and material

Three main colours kept clearly apart (sampled from daylight Street View and Fotopolska photos,
calmed to the game palette):
- **Wall**: cool white-cream plaster `#f0f0ec` (`M_STONE`), ground floor slightly warmer
  `lerp(#b6b2a9, 0.24)`.
- **Accent**: medium grey stone trim, plinth, balconies and zinc-grey roof (`#b6b2a9` trim,
  `#8e8b83` granite plinth and apron steps, `#a9b3bf` zinc roof; `M_STONE`).
- **Window frames**: muted grey-green/bronze sash `#a0a7a2` (`M_STONE`) with dark glass
  `PAL_GLASS_DARK` (`M_PANE`, warm `M_PAVILION` on active ground-floor bays).
- **Terrace & ground accents**: cream-off-white awnings/umbrellas (`#ece7dc` / `#f2f0ea`), warm
  timber table tops and low barrier (`#9c6e44` / `#8f4634`), white square planters (`#e8e6e0`)
  with deep green foliage (`#46643a`), charcoal-black lamp posts and festoon poles (`PAL_IRON`),
  warm gold sign letters (`#f0c258`), warm-amber lighting (`#ffdca0` / `#fff1d4`, `M_LAMP`).

## 6. Ground

Collide the mapped outer building ring and inner court ring (leave the stepped apron and terrace
non-colliding or low kerb so cars on Plac Bankowy don't snag, with the building walls stopping
traffic cleanly). Along the north Plac Bankowy front, lay the curved 4-step granite apron
(`+0.60 m` deck, bulging ~11.5 m out on the east half and tapering to ~5.5 m along the west wing
and NW corner), four classic black multi-globe Warsaw lamp posts, and the long low green hedge
planter along the west half's outer edge. On the east half of the apron, build the **Otto
Pizzieri** summer terrace directly from the photos: a low timber/terracotta inner barrier planter,
three cream pitched canopies against the north facade, two neat rows of 14 wooden tables and 28
light-wood chairs, three white hexagonal umbrellas, four white square planters with leafy trees,
and five black perimeter stanchion poles carrying draped festoon string lights.

## 7. Night and hours

Night check: refs/hotel_saski/night/hotel_saski_night_1.jpg 2026-12-10 (also `hotel_saski_night_2.jpg`, `hotel_saski_night_3.jpg`, `hotel_saski_night_4.jpg`, Fotopolska 2023–2024, evening 20:00–23:00).
Family: floodlit stone, screens and shop glass
Profile: office_rows (two upper office storeys lit by work floors in evening and emptying at dead of night; active ground-floor restaurant, entrance and boutique bays glow warm)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | street masonry walls, strongest on the 3 north Corinthian pilaster risalits and cornice | warm cream-amber (#ede8dc / #ffd9a0) | dusk to 01:00 | kit_flood(FLOOD_SOFT) + M_LAMP pilaster uplight & cornice strips |
| lobby | ground-floor glazing: 5 north east-wing Otto Pizzieri bays, 3 central north entry arches, 5 north west-wing boutique bays, 2 end-bay doors, 3 east NE restaurant bays | warm golden-amber (#f2c478) | 17:00 to 24:00 (closing schedule) | kit_lobby(..., closes := true) / M_PAVILION warm ground panes |
| letters | parody sign OTTO PIZZIERI centred above the 5 east-wing north bays and the 3 north-east east bays | warm gold (#f0c258) | 17:00 to 24:00 | signs.append(["OTTO PIZZIERI", ...]) (neon_signs.gd LANDMARK_WORDS) |
| edges | terrace perimeter festoon string lights on 5 black poles, warm under-canopy strips, 4 central entry wall lanterns, 4 classic multi-globe apron lamp posts | warm white-amber (#ffe2a8 / #fff2d6) | 17:00 to 24:00 (lamp posts all night) | M_LAMP festoon bulbs, wall lanterns and lamp-post globes |

By day and in rain: at golden hour the west Elektoralna arcade and rounded northwest corner turn
warm gold while the zinc-grey mansard cools to slate; in rain at night the wet Plac Bankowy
asphalt reflects the warm amber pilaster uplighting, the terrace festoon bulbs, the white
multi-globe street lamps, and the glowing golden restaurant arches.

## 8. Detail level and budget

L3, triangle budget 7200. Raised from the pre-terrace budget of 5000 (measured 3859 tris) with
explicit allowance for the new north Plac Bankowy curved 4-step apron, Otto Pizzieri summer
terrace (canopies, umbrellas, tables, chairs, tree planters, festoon poles and string lights),
four multi-globe lamp posts, hedge planter, north central pediment with oculus, end balconies,
14 Corinthian pilasters, rooftop plant, and architectural uplight strips — well within the L3 cap
of 8000 triangles and zero extra draw calls.

Shots to take: `tools/turntable.sh hotel_saski` (all looks incl. night) and
`tools/closeups.sh hotel_saski --rain` (day, dusk, night, dead, rain).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | masonry wall ring + plinth + cornice | 61 x 45 m, eaves 16.1 m | mapped outer footprint | M_STONE, `#f0f0ec` / `#b6b2a9` / `#8e8b83` | rounded NW corner, rusticated base, continuous cornice |
| elevations | kit_casements, kit_round_window, kit_pilaster, kit_balcony_run, kit_pediment | 3 masonry storeys, 17 north / 10 west / 13 east bays | all street faces and south returns | M_STONE, M_PANE, M_PAVILION, M_LAMP | 14 uplit north Corinthian pilasters, central pediment with oculus, 3 north balconies, glowing restaurant & shop arches |
| signs | neon_signs LANDMARK_WORDS (`OTTO PIZZIERI`) | 3.6 m wide, 0.55 m tall | above 5 north east-wing bays & 3 east NE bays | Neon MultiMesh, `#f0c258` | glowing gold parody restaurant sign |
| court | inner walls with kit_panes & arched east passage | ~38 x 16 m, top 20.2 m | inside roof opening | M_STONE, M_PANE | open-air court with classical and brick inner ranges |
| roof | hipped mansard frustum, upper deck & 3 rooftop plant boxes | 4.1 m rise + 1.3 m plant | eaves 16.1 m to deck 20.2 m | M_STONE, `#a9b3bf` | zinc-grey hipped roof & north chiller/stairhead boxes |
| dormers | 31 compact hipped roof dormers (`kit_casements` + `_hip`) | 1.4 m wide | west (5), NW (3), north (10), east (13) slopes | M_STONE, M_PANE | dark attic dormer rhythm around all street slopes |
| apron | curved 4-step granite terrace plinth, long green hedge planter, 4 classic multi-globe lamp posts | 46 x 5.5–11.5 m apron, 16 m hedge, 4.2 m lamp posts | north Plac Bankowy front & NW taper | M_STONE (`#8e8b83`, `#46643a`, `PAL_IRON`), M_LAMP (`#fff2d6`) | raised stepped square apron, hedge and glowing Warsaw street lamps |
| terrace | 3 cream wall canopies, 3 white umbrellas, 4 white tree planters, low barrier, 14 tables & 28 chairs, 5 festoon poles & draped warm string lights | ~18 x 8.5 m seating zone | east half of north apron in front of Otto Pizzieri | M_STONE (`#ece7dc`, `#f2f0ea`, `#9c6e44`, `#46643a`, `PAL_IRON`), M_LAMP (`#ffe2a8`) | summer restaurant terrace with umbrellas, trees and glowing festoons |
