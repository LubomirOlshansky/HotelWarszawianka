# Hotel Europejski: spec

Site key `europejski` in `game/scripts/landmarks/plac.gd` (`_build_europejski`, helpers `_euro_*`). Written 2026-11-03 in a cloud thread from F's photos (online photos, reference only, never shipped: the Krakowskie Przedmieście front square on at dusk, the north-east corner close up, a three-quarter street view and two aerials), with `refs/krakowskie/` photos 28-29 (report `docs/landmarks/photo-reports/krakowskie.md`), the OSM outline and the GUGiK LoD2 heights from the CI map pack. Courtyard and roof deck refit 2026-12-11 against Google 3D Tiles (`refs/europejski/3dtiles/europejski_top.png`, `h000..h300`, `face000..face270`).

## 1. Identity

Enrico Marconi's Hotel Europejski (1857-1877), Krakowskie Przedmieście 13, restored and reopened in 2018 as it stands today: a cream four-storey neo-Renaissance block with rounded Corinthian corner pavilions around a glazed central atrium courtyard, topped by a dark-green-grey louvred and glazed modern roof storey, between Krakowskie Przedmieście (east), Ossolińskich (north), Plac Piłsudskiego's side (west) and the south lane. Card "Hotel Europejski". The hotel operator's brand is never shown; the front's own HOTEL EUROPEJSKI plaque is.

## 2. Massing

Plan: the outline's four straight fronts (OSM lines, corners where they meet: NE (-615.39, -913.99), SE (-587.82, -854.59), SW (-673.81, -833.85), NW (-688.95, -895.68)); fronts 65.5 m (Krakowskie), 88.5 m (south), 63.6 m (west), 75.8 m (north). Every outer corner is rounded at 6.5 m in five facets; the bow sits up to 1.2 m inside the mapped corner. Heights from LoD2 (eaves ~20 m over ground, roof storey ~25 m) and the 3D views: ground floor to 7.2 m, first floor to 12.4 m, second balcony 13.4 m, cornice 19.4-20.0 m, attic to 21.5 m, roof storey to 25.0 m, inner coping rim to 25.45 m.

Courtyard frame rooted at NW corner `EURO_CORNERS[3]`, `+u` east along Ossolińskich, `+v` south perpendicular to it: the real courtyard is an orthogonal rounded rectangle (`u = 16.0..58.0`, `v = 16.0..48.0`, 42 x 32 m, inner corner radius 3.5 m), giving wings ~16 m deep on N/S/W and ~17 m (NE) to ~29 m (SE) on the slanted Krakowskie side. The 2-storey glazed courtyard roof storey sets back 0.7 m outward (`u = 15.3..58.7`, `v = 15.3..48.7`). Inside, the courtyard atrium is roofed at 8.5 m with multi-bay E-W pitched dark blue-grey glass skylights (ridges to 10.05-10.75 m), a central glazed lantern (to 11.25 m) and a raised inner pavilion along the east courtyard wall (to 11.3 m, skylight ridge to 12.15 m).

3D check: refs/europejski/3dtiles/europejski_top.png 2026-12-11, checked with the six orbit views (`europejski_h000.png`..`h300.png`), four face views (`europejski_face000.png`..`face270.png`) and `tools/massing_parts.py -695,-920,-582,-828`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main perimeter block (Hotel Europejski at -643, -872) | h 14.2 m (OSM tag only), 64 corners, 87 x 65 m, 5206 m2 | 4-storey cream block (20 m eaves, 21.5 m balustrade attic) + 2-storey curved louvred roof storey (25 m) around an orthogonal 42 x 32 m rounded courtyard | fixed: replaced collapsed 5.9 m `_euro_ring(14.0)` courtyard hole with the true 42 x 32 m orthogonal rounded courtyard (`u 16..58, v 16..48`, r 3.5 m) |
| Courtyard-side roof storey | inside main block outline | 2-storey blue-green glazed curtain wall with vertical mullions and horizontal spandrel band stepping back 0.7 m above the cream inner stone cornice, crowned by a patinated green-grey coping rim | fixed: rebuilt as 2-floor `kit_curtain` on all four straight inner sides plus `M_GLASS` rounded corners and a 0.45 m coping rim |
| Courtyard atrium glass roof | inside main block outline | multi-bay E-W pitched dark blue-grey glass skylight ridges (prominent south double ridge, central narrow ridge, north glazed bay and central raised lantern) with lighter steel frame grids over a dark slate terrace deck | fixed: replaced flat beige slab (#a39d92) with dark slate terrace, four E-W pitched glass skylight ridges (`M_GLASS_ROOF + 0.5`), 3D steel frame grids and central warm-lit lantern |
| East inner courtyard pavilion (part at -641, -876) | h 14.0 m (OSM tag only), 4 corners, 12 x 9 m, 110 m2 | raised rectangular inner wing/pavilion along the east side of the courtyard (~7 x 19 m) stepping ~2.8 m above the courtyard roof with a pale coping rim and N-S skylight strip | fixed: added raised east courtyard pavilion (y 8.5..11.3 m) with west `kit_ribbon` windows and N-S pitched skylight |
| Roof-deck mechanical plant | not mapped separately | pale sheet-metal HVAC housings, chiller banks with dark louvered tops, and duct spines on all four wing roof decks at 25 m | fixed: added low-poly HVAC chiller rows and duct runs on all four wing roof decks |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| east | Krakowskie Przedmieście | 90 | refs/krakowskie/29.jpg, refs/krakowskie/28.jpg | yes | four-storey cream neo-Renaissance front, rusticated ground-floor arches, 11 pedimented first-floor bays, second-floor capped windows, small third-floor windows, rounded Corinthian corner pavilions with curved balconies, HOTEL EUROPEJSKI gold plaque, balustrade attic and curved dark roof storey |
| north | ul. Ossolińskich and NE bow | 180 | refs/krakowskie/28.jpg | yes | matching 4-storey rusticated base and three upper tiers continuing around the rounded Corinthian NE corner pavilion with curved balconies and balustrade attic |
| south | south lane | 0 | none (outer front unchanged from 2026-11-03 build; 3D Tiles face000 confirms matching 4-storey rhythm, arches, pediments and corner pavilions) | no | 4-storey cream front matching the east elevation between the SE and SW rounded corner pavilions |
| west | Plac Piłsudskiego | 270 | none (outer front unchanged from 2026-11-03 build; 3D Tiles face270 confirms matching 4-storey rhythm, arches, pediments and corner pavilions) | no | 4-storey cream front matching the east elevation between the SW and NW rounded corner pavilions |
| courtyard | inner atrium | 0 | none (private enclosed hotel courtyard; inward walls, 2-storey glazed roof storey and pitched atrium skylight read from 3D Tiles top and orbit views h000..h300) | no | 3 rows of regular dark-framed casements on cream stone inner walls (10 bays N/S, 7 bays E/W, ledges and cornice), 2-storey blue-green glazed roof storey (`kit_curtain`), raised east pavilion and pitched glass skylight bays |

- Outer ground floor: six rusticated courses; tall round-arched shop windows (2.3 m wide, to 5.6 m) on every other bay with a door and a small window over it between them; one arch in each pavilion and in each bow's middle facet.
- Outer string course at 7.2 m. First floor: a balustrade panel under each window, the window, a cap and a triangular pediment (11 bays on Krakowskie, 3.6 m). The plaque band with HOTEL EUROPEJSKI in warm gold letters over the middle bays of the Krakowskie front only.
- Outer second floor: windows with flat caps; third floor: small square windows under the cornice.
- Outer corner pavilions: each bow has six Corinthian columns per tier (hexagonal shafts, flared capitals) standing 0.55 m off the wall, arched windows between them, a curved balcony with a balustrade at 7.2 m and another at 12.45 m; the straight part of each pavilion has a pair of columns at its inner end and an arched window per storey.
- Outer string course at 12.4 m, frieze under the cornice, cornice 0.7 m proud.
- Courtyard inward stone walls (`g + 8.5..20.0 m`): cream plaster (`EUROPEJSKI_WALL`, `M_STONE`) with a pale plinth curb (`kit_ledge`), 1st-floor string course at 12.4 m (`kit_ledge`), top cornice band with shadow (`kit_ledge`, `kit_shade`), and three rows of facade-kit windows (`kit_casements`, `Bars.MULLION`, `PAL_DARK_STEEL` frames, `EUROPEJSKI_GLASS`, 10 bays on N/S walls and 7 bays on E/W walls, skipping the lower 5 middle east bays behind the raised east pavilion).
- East courtyard pavilion west face: `kit_ribbon` gallery windows in `PAL_DARK_STEEL` and `EUROPEJSKI_GLASS`.

## 4. Roof

Read from `refs/europejski/3dtiles/europejski_top.png` and orbit views `h000..h300`:
- Outer perimeter: balustrade attic (plinth, shaded baluster field, rail, dies at bay joints) on the cornice. Behind it, 1.7 m back, the dark louvred glass roof storey curving in over 1.3 m to the flat mechanical roof deck at 25.0 m.
- Flat roof deck (`EUROPEJSKI_ROOF_DECK` `#88908e`, between `louvre1` and `inner`): carries organized sheet-metal HVAC housings, chiller rows with medium-dark louvered fan tops and connecting duct runs across all four wings.
- Courtyard-side roof storey (`y = 20.0..25.0 m`, set back 0.7 m behind the stone courtyard cornice): 2-storey blue-green glazed curtain wall (`kit_curtain`, `EUROPEJSKI_COURT_CURTAIN` glass, `EUROPEJSKI_ROOF_SPANDREL` spandrel, `EUROPEJSKI_MULLION` vertical mullions) with rounded `M_GLASS` corner arcs and a 0.45 m raised patinated green-grey coping rim (`EUROPEJSKI_RIM`).
- Courtyard atrium roof (`y = 8.5 m` base deck, `EUROPEJSKI_COURT_DECK` `#545b60`):
  - South double-ridge pitched glass skylight bank (`u = 18.4..49.0`, two parallel 5.15 m pitched ridges separated by a 0.3 m valley gutter, eaves 8.9 m, ridges 10.75 m, 7 bays, mid-slope purlins).
  - Central narrow pitched skylight ridge (`u = 19.2..48.2`, `v = 29.2..33.4`, eaves 8.9 m, ridge 10.25 m, 6 bays).
  - North glazed skylight bay (`u = 18.6..48.8`, `v = 18.2..27.4`, eaves 8.85 m, ridge 10.05 m, 7 bays, mid-slope purlins) crowned by a central raised glass lantern (`u = 24.5..33.5`, `v = 21.0..24.6`, warm clerestory walls to 10.55 m, pitched glass cap to 11.25 m, 3 bays).
  - Raised east inner pavilion (`u = 50.8..57.9`, `v = 22.5..41.5`, roof 11.3 m with coping parapet and N-S pitched skylight strip to 12.15 m, 4 bays).
  - Every skylight uses dark blue-grey glass (`M_GLASS_ROOF + 0.5` with interior UVs so the sky reflects cleanly without diagonal shader bars) framed by a visible 3D lighter steel ridge, eave, purlin and transverse rib grid (`EUROPEJSKI_ATRIUM_FRAME` `#bcc4ca`).

## 5. Colour and material

Three main contrast groups kept cleanly apart: pale cream stone walls (`#eeeae0`), green-grey/slate roof and skylight glass (`#334c62` / `#4e6d70` / `#5d7872`), and dark steel / pale aluminium window and skylight frames (`#4a4e52` / `#bcc4ca`).

| Part | Colour | Material code |
| --- | --- | --- |
| Outer & courtyard stone walls | #eeeae0 (`EUROPEJSKI_WALL`) | M_STONE (floodlit) |
| Rusticated courses | #e4dfd2 (`EUROPEJSKI_BASE`), alternate darkened | M_STONE (floodlit) |
| Trim, columns, balconies, inner ledges | #f6f3ea (`EUROPEJSKI_TRIM`) | M_STONE (floodlit) |
| Balusters' shade | #cfc8b8 (`EUROPEJSKI_SHADE`) | M_STONE |
| Outer & courtyard window glass | #3a3f47 (`EUROPEJSKI_GLASS`) | M_GLASS (outer), M_PANE (courtyard) |
| Courtyard window frames | #4a4e52 (`PAL_DARK_STEEL`) | M_STONE |
| Shop windows | #4a4036 (`EUROPEJSKI_SHOP`) | M_GLASS |
| Outer roof storey | #262b2b (`EUROPEJSKI_ROOF`) | M_GLASS, curve M_STONE |
| Inner roof storey curtain glass / spandrel / mullions | #4e6d70 / #3b4e50 / #9ab0aa | M_PANE (`kit_curtain`), M_GLASS (corners), M_STONE |
| Roof deck / inner rim / HVAC / chiller tops | #88908e / #5d7872 / #b6bcbd / #4b5358 | M_STONE |
| Courtyard terrace deck | #545b60 (`EUROPEJSKI_COURT_DECK`) | M_STONE |
| Atrium skylight glass & lantern clerestory | #334c62 (`EUROPEJSKI_ATRIUM_GLASS`) | M_GLASS_ROOF + 0.5 (slopes), M_PAVILION (lantern sides) |
| Atrium steel frame grid (ridges, ribs, purlins) | #bcc4ca (`EUROPEJSKI_ATRIUM_FRAME`) | M_STONE (roof UVs, no night flood) |
| Plaque letters | gold (1.0, 0.8, 0.45) | landmark sign (`Neon`) |

## 6. Ground

The pavements, lamps and bus stop are the map's. Car collision uses `_collide(raw)` so the car meets the mapped outline where the pavement ends.

## Night and hours

Night check: refs/krakowskie/15.jpg 2026-11-26 (Krakowskie Przedmieście night set cited in `facade_kit.gd` `FLOODLIT_SITES`; Hotel Europejski stands cream-white floodlit beside Hotel Bristol with warm lit ground-floor shop arches, gold plaque and warm atrium skylight glow).
Family: floodlit stone, neon and letters
Profile: hotel_grid (guest rooms across the courtyard walls use `kit_night("hotel_grid")` + `kit_flat(6.2)` for an even warm spread; courtyard roof-storey offices use `kit_night("office_rows")`)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | all four historic stone fronts and inward courtyard stone walls | warm cream-white | dusk to dead of night | `FLOODLIT_SITES` (`M_STONE_FLOOD`) |
| letters | `HOTEL EUROPEJSKI` plaque over middle Krakowskie Przedmieście bays | warm gold | all night | `signs` (`Neon`, `EUROPEJSKI_GOLD`) |
| lobby | ground-floor arched shop windows, glazed courtyard atrium skylight ridges and central lantern | soft warm amber-cream | dusk to dead of night | `M_GLASS`, `M_GLASS_ROOF + 0.5`, `M_PAVILION` |

By day and in rain: late afternoon sun warms the cream Plac Piłsudskiego front and picks out the pitched blue-grey glass skylight ridges and pale steel frame grid inside the courtyard; in rain at night the wet Krakowskie Przedmieście granite mirrors the cream floodlit colonnade, gold HOTEL EUROPEJSKI letters and warm shop arches while the glazed courtyard atrium glows softly warm amber beneath its dark steel frame.

## 7. Detail level and budget

L3, triangle budget 9900 (built 9724; exception over the 8000 L3 cap by +1900 for the 2026-12-11 full courtyard refit: multi-bay pitched glass skylights with 3D steel frame grids, 3-storey facade-kit courtyard windows, 2-storey glazed courtyard roof storey, raised east courtyard pavilion and roof-deck HVAC plant; +0 draw calls).

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| courses | ring prisms | 6 x 1.3 m | 0-7.2 m | M_STONE #e4dfd2 | rusticated ground floor |
| walls | ring prism | 7.2-19.4 m | plan | M_STONE #eeeae0 | stone fronts |
| shop_arches | arch panels | 2.3 x 5.6 m | every other bay, pavilions, bows | M_GLASS #4a4036 | arched shop windows |
| windows | panes with surrounds | 1.0-1.25 m wide | every bay, three floors | M_GLASS #3a3f47 | the floors' windows |
| pediments | triangles, ledges | 1.9 x 0.6 m | first floor | M_STONE #f6f3ea | pedimented windows |
| columns | hex shafts, flared capitals | r 0.32-0.34 m | bows, pavilion ends | M_STONE #f6f3ea | Corinthian tiers |
| balconies | slabs, balustrades | 1.0 / 0.8 m deep | pavilions at 7.2 and 12.45 m | M_STONE | curved balconies |
| plaque | panel, sign | 8.4 x 0.9 m | Krakowskie front, middle | M_STONE, sign | HOTEL EUROPEJSKI |
| cornice | ring prism | 0.7 m proud | 19.4-20 m | M_STONE | main cornice |
| attic | parapets, dies | 1.5 m | on the cornice | M_STONE | balustrade attic |
| roof_storey | ring prism, two frustums, roof deck | 5 m, 1.7 m back | over the attic, y 20..25 m | M_GLASS #262b2b, M_STONE #88908e | louvred glass roof storey and mechanical deck |
| court_walls | rounded-rect inner walls, kit_ledge, kit_shade, kit_casements MULLION | 42 x 32 m, y 8.5..20 m, 3 rows | u 16..58, v 16..48 | M_STONE #eeeae0, PAL_DARK_STEEL, M_PANE | historic inward courtyard walls with window rows |
| court_roof_storey | kit_curtain (2 floors), M_GLASS corners, coping rim | 43.4 x 33.4 m, y 20..25.45 m | set back 0.7 m round courtyard | M_PANE #4e6d70, M_STONE #3b4e50/#9ab0aa/#5d7872 | glazed 2-storey courtyard roof storey and green-grey rim |
| court_skylights | dark deck, 4 E-W pitched glass ridges, 3D steel frame ribs/purlins, central lantern | 31 x 28 m, y 8.5..11.25 m | inside courtyard west of east pavilion | M_GLASS_ROOF + 0.5 #334c62, M_PAVILION, M_STONE #bcc4ca | glazed hotel atrium skylight roof with steel frame grid and warm night glow |
| court_east_pavilion | stone box, parapet, kit_ribbon, N-S pitched skylight | 7.1 x 19 m, y 8.5..12.15 m | east courtyard side u 50.8..57.9 | M_STONE, M_PANE, M_GLASS_ROOF + 0.5 | raised east inner courtyard wing/pavilion |
| roof_hvac | 11 low-poly chiller banks and duct boxes | 1.1..1.35 m tall | four wing roof decks at y 25 m | M_STONE #b6bcbd / #4b5358 | mechanical plant and ductwork matching top view |
