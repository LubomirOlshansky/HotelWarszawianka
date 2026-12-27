# Resort Warszawa (Bielańska 1) — site key `resort`

> **Photo vs brief notes (from reference inspection 2026-12-10):**
> - The dark rectangular corner roof sign box sits directly on Resort's own roof at the ESE corner (confirmed in `dYsPq2zhpNcCkwwn8F0BJw_h270.jpg`, `18sFrk6nri-IN1pNtdJM6w_h292.jpg`, `map_1362622235142366.jpg`, `resort_top.png`, `resort_h000.png`, `resort_h270.png`), not on the taller apartment block behind it.
> - The pale concrete roof edge is a pleated/folded-plate triangular-wave fascia (straight sloping planes meeting at sharp peaks and troughs: corner peak + 3 folds on ENE, 2 folds on SSE), rather than a smooth sinusoid.
> - The mapped neighbour at `-1170, -1099` (`idx 2141`, h 14.0 m) is the 4-storey green-roofed modernist residential block with red-and-white horizontal balcony bands (not a mansard building); it is `not ours` and untouched.

## 1. Identity

A low single-storey PRL modernist bar/café pavilion on the acute corner of Bielańska and Senatorska (Bielańska 1), facing Plac Teatralny across the road. Five features identify it at a glance:

1. **Folded-plate pale concrete roof fascia** crowning both street fronts with a sharp triangular peak at the ESE corner, three pleated bays along Bielańska (ENE) and two along the Senatorska terrace (SSE).
2. **Dark charcoal rooftop corner sign pylon** rising right behind the ESE corner peak, carrying the lit white parody sign **RESORTO** on both street-facing sides.
3. **Continuous black sloped awnings** wrapping both street fronts — a wide projecting terrace pergola/awning extending over the SSE paved forecourt and a sloped sidewalk awning along ENE on slender dark posts.
4. **Full-height dark-framed glass front** recessed under the awnings, glowing warm amber at dusk and night like a lively bar lantern.
5. **Lively paved terrace forecourt** (`resort_terrace` place script) with outdoor tables, chairs, wooden planters, patio heaters, warm string lights, seated groups and standing smokers near the corner door.

## 2. Massing

3D check: refs/resort/3dtiles/resort_top.png 2026-12-10

Footprint is OSM building index 3364 (`kind: retail`, 7 vertices, 285 m²), a clean rotated rectangle 20.5 m (NNW–SSE long axis) × 14.0 m (WSW–ENE short axis):

- ESE hero corner: `(-1139.6, -1089.9)`
- NNW-ENE corner: `(-1148.8, -1108.2)` (`e0` ENE face: 20.48 m, outward normal `(0.89, -0.45)`, bearing 63°)
- SSW corner: `(-1152.0, -1083.7)` (`e1+e2` SSE face: 13.86 m, outward normal `(0.45, 0.89)`, bearing 154°)
- WNW corner: `(-1161.3, -1101.9)` (`e3+e4+e5` WSW rear: 20.44 m; `e6` NNW rear: 14.00 m)

Heights measured from Street View (`dYsPq2zhpNcCkwwn8F0BJw_h270.jpg`, `18sFrk6nri-IN1pNtdJM6w_h292.jpg`, ~1.7 m pedestrians at the corner) and 3D Tiles (`resort_h000.png`, `resort_h270.png`):

- Ground-floor glazed walls / concrete corner piers: `0.0 m` to `3.05 m`
- Recessed flat bitumen roof deck: `4.05 m` (inside the perimeter parapet)
- Folded-plate pale concrete parapet fascia: bottom `3.05 m`, top undulating between `4.18 m` (troughs) and `4.86 m` (interior peaks, highest at the ESE corner peak `5.05 m`)
- Rooftop corner sign pylon (ESE corner, 2.7 × 2.7 m): pedestal `4.05–4.75 m`, dark box `4.75–6.60 m` with recessed rim to `6.76 m`
- Black sloped awnings: ENE sidewalk awning projecting 2.0 m from `y = 3.00 m` down to `2.35 m`; SSE corner awning projecting 2.2 m; SSE terrace pergola/awning extending 4.6 m over the SW 9.6 m of the forecourt from `y = 3.00 m` down to `2.55 m`

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| pavilion main body (`-1151, -1094`, idx 3364) | h 4.3 m (LoD2), 7 corners, 21 x 14 m, 285 m2 | 1 storey, ~4.1 m deck, folded pale concrete fascia peaking at ~4.7 m on ENE/SSE, recessed glass base under black awnings | match: footprint kept; real folded parapet and recessed deck replace flat 4.3 m box |
| ESE rooftop corner sign pylon | not mapped | dark charcoal ~2.7 x 2.7 m box rising ~2.0 m above roof deck behind ESE corner peak, carrying white lettering | fixed: added as 3D corner sign box with lit RESORTO neon signs |
| SSE terrace pergola and ENE black awnings | not mapped | projecting black awning/pergola ~4.6 m over SSE forecourt and ~2.0 m sloped awning along ENE Bielańska side | fixed: added as sloped black awnings with valance and slender dark posts |
| 4-storey green-roofed flats (`-1170, -1099`, idx 2141) | h 14.0 m (LoD2), 6 corners, 38 x 13 m, 481 m2 | 4-storey modernist block with green roof and terracotta-red/white horizontal bands ~5 m behind pavilion | not ours: neighbouring apartment block left completely untouched to the city |
| low long pavilion further north-east across Bielańska | outside query box | separate long grey-roofed 1-storey building across Bielańska north-east of site | not ours: across the street and outside this site's zone |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| east-north-east | Bielańska | 90 | refs/resort/streetview/dYsPq2zhpNcCkwwn8F0BJw_h270.jpg | yes | 20.5 m front: pale concrete corner pier, 6 full-height dark-framed glass bays over low raised brick/stone kerb behind 16 m sloped black awning on slim dark posts, NW 4 m solid plaster bay with high strip window, topped by 3-fold pleated pale concrete parapet peaking at ESE corner and dark corner roof sign box |
| south-south-east | Senatorska / terrace forecourt | 45 | refs/resort/streetview/18sFrk6nri-IN1pNtdJM6w_h292.jpg, refs/resort/street/map_1362622235142366.jpg | yes | 13.9 m front: ESE corner concrete pier and stepped entrance under black corner awning, 4 full-height glazed bar bays behind 9.6 m wide x 4.6 m deep black terrace pergola/awning over paved outdoor seating, topped by 2-fold pleated pale concrete parapet peaking at ESE corner and dark roof sign box |
| west-south-west | rear alley beside Bielańska flats | 270 | none (narrow rear service alley behind building; 3D Tiles only) | no | plain pale concrete/plaster rear service wall with dark base plinth, flat parapet coping and one rear service door |
| north-north-west | green strip and mature trees | 180 | none (obscured by mature tree canopy and passing bus in Street View; 3D Tiles only) | no | plain pale concrete/plaster end wall with dark base plinth and flat parapet coping, no street openings |

- **Base (0.0–0.45 m)**: low warm-brick/stone raised kerb/planter ledge along the ENE glass front (`0.45 m` high, `0.45 m` deep), stepped wooden/concrete entry stairs at the ESE corner entrance, dark granite plinth band on rear walls.
- **Middle (0.45–3.05 m)**:
  - **ENE hero front (`20.5 m`)**: `kit_rhythm` `[-0.35, 1, 1, 1, 1, 1, 1, -0.4, 1.1, -0.45]` — pale concrete ESE corner pier (`0.6 m`), 6 full-height dark-framed glazed bays (`kit_lobby` warm interior glow behind dark mullions and `kit_casements` with `Bars.MULLION`, `PAL_IRON` frames) spanning `u = 0.7..16.3 m`, then solid pale concrete pier with a wide horizontal strip window (`y = 1.9..2.85 m`) at `u = 16.9..19.5 m`. Sloped black fabric awning (`u = 0.4..16.5 m`, depth `2.0 m`, eaves at `2.35 m` with `0.28 m` valance and 5 slim dark steel support posts).
  - **SSE hero front (`13.9 m`)**: `kit_rhythm` `[-0.35, 1.1, 1.0, 1.0, 1.0, -0.35]` — ESE corner pier (`0.6 m`), corner glazed entrance (`u = 0.7..3.9 m`) under sloped black awning (`2.2 m` deep) with low two-step entry threshold, and 3 tall glazed terrace bays (`u = 4.0..13.2 m`) behind the deep black terrace pergola/awning (`u = 3.9..13.7 m`, depth `4.6 m`, height `3.00 -> 2.55 m` on slim dark steel posts with valance).
  - **WSW & NNW non-hero rear faces**: plain pale concrete walls (`PAL_PALE_CONCRETE`), dark base plinth (`0.4 m`), `kit_panes` service glazing and one dark rear door on WSW (`PAL_DARK_DOOR`).
- **Top (3.05–5.05 m)**: pleated/folded pale concrete fascia overhanging `0.16 m` proud of the wall line with a `kit_shade` underside drip shadow, capped with dark zinc coping (`PAL_ROOF_DARK`).

## 4. Roof

Read from `refs/resort/3dtiles/resort_top.png`, `resort_h000.png`, `resort_h180.png`, and `resort_h270.png`:

- **Deck**: recessed dark weathered bitumen/tar flat roof (`y = 4.05 m`, inside the perimeter parapet so top-down views read as a framed roof with real depth, never a bare flat lid), in `PAL_ROOF_DARK` (`#4d5256`) with slightly lighter weathered grey-brown central panels (`#5b5c5a`).
- **Folded structural grid ribs**: low longitudinal and transverse seam ridges (`0.14 m` high, `0.45 m` wide) dividing the deck into the visible **3 × 2 bay grid** matching the exterior pleated parapet folds.
- **Perimeter parapet & coping**: pale concrete inner parapet walls and thin dark metal coping around all four edges (folded peaks on ENE and SSE, straight parapet at `4.35 m` on WSW and NNW).
- **Corner rooftop sign pylon**: dark charcoal square box (`2.7 × 2.7 m`, `y = 4.05–6.45 m`) perched just inside the ESE corner peak with a recessed dark roof rim (visible as a hollow-rimmed square in `resort_top.png` and `resort_h270.png`).
- **Rooftop plant & vents**: 4 small pale-grey rectangular HVAC/vent cowls (`0.9–1.2 m × 0.7–0.9 m × 0.55 m`) in the NW half of the roof (two along the NNW-WSW quadrant, two near NNW-ENE), plus 1 low dark rectangular roof hatch/exhaust box (`1.4 × 1.0 × 0.35 m`) near the center of the SE half.

## 5. Colour and material

Three clearly separated colours sampled from `dYsPq2zhpNcCkwwn8F0BJw_h270.jpg`, `18sFrk6nri-IN1pNtdJM6w_h292.jpg`, and `resort_top.png`, calmed to the game palette:

- **Wall (pale warm concrete / weathered plaster)**: `RESORT_WALL = Color("#cfc8ba")` (warm off-white concrete, close to `PAL_PALE_CONCRETE`, lightness ~78%; `M_STONE`).
- **Accent (matte black awnings, roof sign pylon & coping)**: `RESORT_AWNING = Color("#242629")` (charcoal-black fabric & sign box, lightness ~15%; `M_STONE`).
- **Window frames & mullions (dark charcoal steel)**: `PAL_IRON` (`#2a2c2f`, `M_STONE`) with warm-tinted dark bar glass `RESORT_GLASS = Color("#3a3630")` (`M_PANE` / `M_PAVILION`).
- **Supporting materials**:
  - Raised kerb / low planter ledge & timber steps: `PAL_WARM_GRANITE` (`#b9b2a2`) and `PAL_TIMBER` (`#a37a52`), `M_STONE`.
  - Roof membrane: `PAL_ROOF_DARK` (`#4d5256`) and weathered panel tone `#5a5c5b`, `M_STONE`; rooftop vent cowls `PAL_ALUMINIUM` (`#c3c7ca`).
  - Under-awning warm glow strips: `Color("#ffcf86")`, `M_LAMP`.
  - Rooftop neon letters (`RESORTO`): warm bright white `Color("#fff6e4")` in `LandmarkSigns` (`neon_signs.gd`).

## 6. Ground

The pavilion stands on the wide paved pedestrian forecourt between Bielańska and Senatorska, clear of both carriageways (~7–9 m to Bielańska kerb on ENE, ~9.5–16.5 m to Senatorska kerb on SSE). Ground dressing is built by a dedicated **place script** `game/scripts/resort_terrace.gd` (`extends "res://scripts/place.gd"`, one row `"resort_terrace"` in `Places.TABLE` with `"solo": ["resort"]`, `own: 0`, poured into the sector mesh for zero extra draw calls):

- **8 outdoor café table sets with chairs** arranged across the SSE paved forecourt under and in front of the black terrace awning (plus 2 small bistro tables along the ENE corner),
- **2 gas patio heaters** (`Props.add_patio_heater`) flanking the terrace seating,
- **5 timber planter boxes with greenery** framing the forecourt edge (as seen in `dYsPq2zhpNcCkwwn8F0BJw_h270.jpg` and `18sFrk6nri_h292.jpg`),
- **Terrace crowd (~18–22 low-poly people via `Props.person`)**: groups seated at the tables plus 5 standing guests (including 2 smokers using `Props.person(..., smoking=true)`) conversing by the corner entrance and terrace edge,
- **Warm terrace string lights** (`Models.LIT_SIGN`) strung under the pergola eaves so the terrace reads warmly at night with zero extra draw calls.

## 7. Night and hours

Night check: no night photo (only daylight Street View and dusk Mapillary photos in refs/resort/), family default
Family: neon and letters, screens and shop glass
Profile: glass_lantern

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | ESE corner rooftop sign pylon, both ENE and SSE faces (`RESORTO`, parody) | warm white `#fff6e4` | all night | `_usign("RESORTO", ...)` via `neon_signs.gd` `LANDMARK_WORDS` |
| lobby | ENE (6 bays) and SSE (4 bays) full-height bar glass behind awnings | warm amber `#e8b874` | all night | `kit_lobby` (`M_PAVILION`) + `kit_night("glass_lantern")` on `kit_casements` |
| edges | underside of ENE and SSE awning eaves (warm bar strip lighting) | warm gold `#ffcf86` | all night | `kit_edge_line` (`M_LAMP`) |

Ladder: **RESORTO** neon letters and `M_LAMP` awning light strips brightest, then warm amber `M_PAVILION` / `glass_lantern` bar windows, then warm-lit terrace string lights and ground bounce (no stone floodlight so the concrete fascia stays subdued below the glass and neon).

By day and in rain: at golden hour the low western sun catches the pale concrete folded corner peak and the ENE/SSE glass mirrors the sky and passing yellow-red buses; in rain at night the wet Bielańska/Senatorska paving reflects the white RESORTO sign and warm amber bar glass.

## 8. Detail level and budget

- **Pavilion site (`resort`)**: **L2, triangle budget 2200** (pre-build estimate via `tools/facade_budget.py`: ~1,470 triangles for massing, folded parapet, roof ribs/vents, corner sign box, awnings, dressed bays and lighting strips; budget set at 2200 for clean folded-wave geometry headroom, well below L2 ceiling of 3,000).
- **Terrace and crowd (`resort_terrace` place script)**: **triangle budget 4800**, `own: 0` (all static furniture, planters, heaters, string lights and `Props.person` guests poured into the shared sector mesh).
- **Shots to take**: `tools/turntable.sh resort` (lit, flat, sil, night, top), `tools/closeups.sh resort` (day, dusk, night, dead), and `python3 -I tools/refs_compare.py resort` (kept in `refs/` only).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| `resort_core` | `_prism` recessed main box + dark roof deck | 20.5 x 14.0 m, y 0.0..4.05 m | OSM 3364 footprint (`-1151, -1094`) | `RESORT_WALL`, `PAL_ROOF_DARK` (`M_STONE`) | Pavilion massing and recessed roof deck |
| `resort_folded_parapet` | Custom folded-plate pleated concrete fascia + dark metal coping | 3 folds ENE (20.5 m), 2 folds SSE (13.9 m), y 3.05..4.15/4.75 m | Perimeter top of ENE/SSE/WSW/NNW walls | `RESORT_WALL`, `RESORT_AWNING` (`M_STONE`) | Signature folded-plate concrete roof wave |
| `resort_roof_detail` | `_lbox` 3x2 roof seam ribs + 4 vent cowls + 1 roof hatch | ribs 0.45 x 0.14 m; cowls ~1.0 x 0.8 x 0.55 m | Roof deck `y = 4.05 m` | `PAL_ROOF_DARK`, `PAL_ALUMINIUM` (`M_STONE`) | Readable roof surface from top-down view |
| `resort_sign_pylon` | `_lbox` corner roof sign box + recessed rim + `_usign("RESORTO")` x2 | 2.7 x 2.7 m, y 4.05..6.45 m | ESE roof corner behind corner peak | `RESORT_AWNING` (`M_STONE`), `#fff6e4` (`LandmarkSigns`) | Dark rooftop corner sign box and lit RESORTO sign |
| `resort_ene_front` | `kit_lobby` + `kit_casements` (`Bars.MULLION`) + `kit_ledge` kerb + `kit_shade` + `kit_edge_line` | 6 glazed bays (16 m) + 1 NW strip bay, y 0.45..3.00 m | ENE Bielańska face (`e0`) | `PAL_IRON`, `RESORT_GLASS`, `PAL_WARM_GRANITE`, `#ffcf86` (`M_PAVILION`, `M_PANE`, `M_LAMP`) | Glazed Bielańska bar front and warm night glow |
| `resort_sse_front` | `kit_lobby` + `kit_casements` (`Bars.MULLION`) + corner steps + `kit_shade` + `kit_edge_line` | 4 glazed bays (13.9 m), corner door + steps | SSE Senatorska terrace face (`e1+e2`) | `PAL_IRON`, `RESORT_GLASS`, `PAL_TIMBER`, `#ffcf86` (`M_PAVILION`, `M_PANE`, `M_LAMP`) | Glazed terrace front, corner entrance and night glow |
| `resort_awnings` | Sloped black awnings + valances + slim dark steel posts | ENE 16.1 x 2.0 m; SSE corner 3.5 x 2.2 m; SSE pergola 9.8 x 4.6 m | Projecting from ENE and SSE faces, y 2.35..3.00 m | `RESORT_AWNING`, `PAL_IRON` (`M_STONE`) | Continuous black awnings and terrace pergola |
| `resort_rear` | `kit_ledge` dark plinth + `kit_door` + `kit_panes` | WSW 20.4 m, NNW 14.0 m | Rear non-hero faces (`e3..e6`) | `PAL_DARK_GRANITE`, `PAL_DARK_DOOR`, `PAL_GLASS_DARK` (`M_STONE`, `M_PANE`) | Clean non-hero rear service facades |
| `resort_terrace` | Place script (`resort_terrace.gd`, `pour`): 8 table sets, 2 heaters, 5 planters, string lights, ~20 `Props.person` guests/smokers | ~15 x 7 m forecourt zone | SSE forecourt and ESE corner sidewalk | `Models.material()` (`FIXED`, `LIT_SIGN`) | Lively outdoor terrace and crowd |
