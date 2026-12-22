# Hotel Bristol (`bristol`): spec v3

Rebuilt 2026-12-14 from Google Photorealistic 3D Tiles (`refs/bristol13/3dtiles/bristol13_top.png`,
`bristol13_h000..h300.png`, `refs/kp_d/3dtiles/kp_d_h045.png`) and Street View
(`refs/bristol13/streetview/zk44meif-*`, `CAoSF0NJSE0wb2dLRUlDQWdJRHE1OTZhOEFF_*`,
`CAoSF0NJSE0wb2dLRUlDQWdJRHBpdC1HdEFF_*`, `Up4M1ec4GyPgiGYLdc3OIw_*`, `PpLMSTs_*`).
Replaces v2 (7,489 tris), fixing four faults flagged on 2026-12-13: the needle-like corner
belvedere (rebuilt wide and squat directly on the main cornice), the wrong segmental gable on
Krakowskie (replaced by a triangular pediment over a projecting central risalit, plus the matching
low triangular pediment on Karowa), the flat cream-slab mansard (rebuilt as a steep
lower mansard slope (read as dark slate then, corrected to light zinc on 22 Dec) under a silver-grey upper zinc roof with regular dormers and rooftop boxes),
and flat window stamps (rebuilt with lean facade-kit casements and tenement windows with dark
frames, reveals, glazing bars, alternating heads, rusticated base, iron balconies, awnings, and
arched mahogany entrances).

Site key `bristol` in `game/scripts/landmarks/old_town.gd` (`_build_bristol`). Keeps `model: true`
in `SKINS`, `COURT_SITES`, `FLOODLIT_SITES`, `_collide(outline)`, and the gold neon `BRISTOL` board
over the Krakowskie entrance.

## 1. Identity

1. **Wide, squat circular corner belvedere** sitting directly on the main cornice of the full-height
   rounded south-west corner (Krakowskie Przedmieście / Karowa): curved lower balustrade, open ring
   of eight classical columns round a recessed shaded core (deep royal blue at night), circular
   entablature, crown balustrade ring, low shallow dome-cap and gilt finial.
2. **Triangular pediments** crowning the slightly projecting central risalits on both Krakowskie
   Przedmieście (3-bay risalit with giant pilasters and entrance canopy) and Karowa (2-bay risalit
   over twin arched mahogany doorways).
3. **Two-tone zinc mansard roof** round a large rectangular open court: steep light blue-grey zinc
   lower slope with a regular row of zinc dormers, breaking at a curb
   into a broad silver-grey upper zinc roof with rooftop skylight/mechanical boxes (reads silver-grey
   from the air).
4. **Articulated neo-Renaissance / Secession street fronts**: tall dark café and shopfront glazing
   with cream sloped awnings and mezzanine band along Krakowskie; rusticated stone base with
   round-arched mahogany doorways under bracketed iron-and-glass canopies along Karowa; giant
   pilasters grouping tall deeply framed windows (gabled/hooded middle storeys, round-arched 4th
   storey, attic frieze) with black iron balconies and the corner's curved stone balustrade.

## 2. Massing

Closed rectangular courtyard block on the mapped `Hotel Bristol` outline (`_simplify(outline, 1.3)`),
split at `BRISTOL_KAROWA_END` (`-504.6, -918.8`) and the garden edge (`lerp(..., 0.8)`) into the
tall main courtyard block (main cornice `25.2 m`, mansard curb `28.5 m`, flat roof `30.3 m`) and the
lower north-east service annex (`18.4 m`). The rounded south-west corner retains its three curved
facets centred on `BRISTOL_TOWER` (`-557.3, -894.3`, radius ~4.4 m), carrying the wide belvedere
stage directly above the main cornice (`25.2–34.6 m`, finial `35.6 m`, ~4.3 m above the mansard flat
roof). The central rectangular court (`courts.json`) stays open to the sky with a roof coping rim.

3D check: refs/bristol13/3dtiles/bristol13_top.png 2026-12-14, with orbit views bristol13_h000..h300.png and kp_d_h045.png.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| main courtyard block | Hotel Bristol at -543, -917, h 27.4 m (LoD2 35 m band), 55 corners, 95 x 51 m, 3324 m2 | 6-storey closed block around rectangular E-W court, cornice ~25 m, mansard to ~30 m | match: built on outline split to BRISTOL_KAROWA_END, cornice 25.2 m, mansard 25.2-30.3 m |
| corner belvedere | inside Hotel Bristol SW corner (-557.3, -894.3), LoD2 peak ~35 m | wide squat circular open colonnade sitting directly on the rounded corner cornice, balustrade crown, low cap | fixed: dropped v2's 7.2 m drum; wide r 4.44 m colonnade sits directly at 25.2-34.6 m (finial 35.6 m) |
| NE service annex | inside Hotel Bristol NE tail, LoD2 22 m band round -508, -960 | lower flat-roofed service wing stepped behind main block along NE courtyard | match: kept annex volume at 18.4 m with dark flat roof and rooftop plant boxes |
| rooftop boxes | not mapped | SW skylight box, NW stair box, NE mechanical penthouse on the silver-zinc flat roof | fixed: added three plain zinc/cream rooftop boxes and Krakowskie pediment roof well |
| part at -491, -945 | h 20.8 m (LoD2), 18 corners, 32 x 31 m, 670 m2 | Karowa 18A neighbour east of Bristol along Karowa | not ours: separate mapped neighbour east of BRISTOL_KAROWA_END (dressed by map/karowa18a) |
| part at -465, -953 | h 30.7 m (LoD2), 27 corners, 44 x 13 m, 537 m2 | residential block further east on Karowa | not ours: separate neighbour block outside Bristol's zone |
| part at -546, -955 | h 7.6 m (OSM tag only), 12 corners, 95 x 15 m, 1222 m2 | low 2-storey south wing of Presidential Palace along north edge | not ours: Presidential Palace south wing (separate site `prezydencki`) |
| part at -475, -963 | h 4.3 m (LoD2), 8 corners, 29 x 20 m, 504 m2 | low garden/service structure north-east of Karowa 18A | not ours: separate neighbour structure behind the annex |

## 3. Facade, base to top

Storeys on the street fronts:
- Ground floor (`0.0–4.6 m`): stone plinth (`0.0–0.55 m`), tall dark shopfront and café glazing with
  dark iron frames and sloped cream canvas awnings on Krakowskie; arched north passage gateway
  (`kit_gateway`) and central projecting arched entrance with iron-and-glass canopy and gold neon
  `BRISTOL` board; rusticated stone piers (`kit_bands`), tall dark restaurant windows, and two
  round-arched mahogany doorways (`kit_door`) under bracketed iron-and-glass canopies on Karowa.
- Mezzanine (`4.75–6.8 m`): continuous horizontal dark glazing band above the Krakowskie shopfronts
  and corner café (with curved black iron balcony rail and canopy at the corner), under a moulded
  belt ledge (`6.65–6.95 m`).
- 1st upper storey (`6.95–10.8 m`): rusticated stone base (`kit_bands`) with tall dark-framed
  casements (`kit_casement`, `Bars.CROSS`), bay-wide black iron balconies (`kit_balcony_run`
  `Rail.SCREEN`) along Krakowskie, paired round-arched windows (`Head.ARCH`) on Karowa's east flank,
  and a prominent belt cornice (`10.65–11.15 m`) wrapping into the corner's curved stone balustrade
  balcony.
- Giant-order storeys (`11.15–22.2 m`): giant cream pilasters (`kit_pilaster`) grouping the bays
  across three storeys: 2nd floor piano nobile (`11.55 m` sill) with `kit_tenement_window`
  (`Head.GABLE` / `Head.HOOD`) and black iron balconies (`kit_balcony_run` `Rail.SCREEN`); 3rd floor
  (`15.25 m` sill) with alternating `Head.HOOD` / `Head.GABLE` windows; 4th floor (`18.85 m` sill)
  with round-arched `Head.ARCH` windows under the entablature ledge (`22.2 m`).
- Attic frieze (`22.55–24.6 m`): small dark-framed attic casements below the projecting main
  cornice (`24.6–25.2 m`, `kit_cornice_ring`) and `kit_shade` shadow band.
- Central risalits: Krakowskie (`u 18.6–26.6 m`, `kit_rhythm` `[1, 1, 1, 1, 2, 1, 1, 1, -1]` grouped
  as north end bay + 3 flank bays + central 3-bay risalit + 3 flank bays + corner pier) and Karowa
  (`u 22.1–31.5 m`, corner pier + 4 west bays + central 2-bay risalit + 4 east bays + east end bay)
  each project slightly and end in a triangular pediment (`kit_pediment`) over the main cornice.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | Krakowskie Przedmieście | 315 | refs/bristol13/streetview/zk44meif-eXAqhiQ0lrB5w_h030.jpg, refs/bristol13/streetview/CAoSF0NJSE0wb2dLRUlDQWdJRHBpdC1HdEFF_h120.jpg | yes | north arched gateway, tall dark shop/café glass with cream awnings and mezzanine band, rusticated 1st floor with iron balconies, giant pilasters framing 3+risalit+3 bays (hooded/gabled 2nd-3rd floors, arched 4th floor, attic frieze), central triangular pediment, zinc mansard with 8 dormers |
| south-west corner | Krakowskie / Karowa intersection | 0 | refs/bristol13/streetview/zk44meif-eXAqhiQ0lrB5w_h075.jpg, refs/bristol13/streetview/CAoSF0NJSE0wb2dLRUlDQWdJRHE1OTZhOEFF_h040.jpg | yes | full-height 3-bay rounded bay with dark café canopy/mezzanine rail, rusticated 1st floor, curved stone balustrade balcony, 4 giant pilasters framing arched/hooded windows, wide squat 8-column open belvedere directly on main cornice with balustrade crown and shallow dome-cap |
| south | Karowa | 45 | refs/bristol13/streetview/Up4M1ec4GyPgiGYLdc3OIw_h300.jpg, refs/bristol13/streetview/Up4M1ec4GyPgiGYLdc3OIw_h345.jpg, refs/bristol13/streetview/Up4M1ec4GyPgiGYLdc3OIw_h030.jpg, refs/bristol13/streetview/PpLMSTs_xB2Ea9xXEE_U4w_h330.jpg | yes | rusticated ground floor with dark restaurant windows and two round-arched mahogany doors under bracketed iron-and-glass canopies, alternating rectangular and paired arched 1st-floor windows, 4+risalit+4+1 bays between giant pilasters with iron balconies, low central triangular pediment, zinc mansard with 10 dormers |
| north | Presidential Palace south wing / garden | 225 | none (blocked at street level by the closed Presidential Palace courtyard and its 2-storey south wing; read from bristol13_h120.png and bristol13_h180.png) | no | plain cream wall with flanking pedimented end bays, 8-bay window grid, main cornice, zinc mansard with 6 dormers |
| east | service annex / Karowa 18A rear | 135 | none (private rear service yard behind Karowa 18A; read from bristol13_h240.png and bristol13_top.png) | no | plain cream upper wall over the 18.4 m flat-roofed service annex with simple window grid |

## 4. Roof

Read from `bristol13_top.png`, `bristol13_h000.png`, `bristol13_h060.png`:
- Steep lower mansard slope (`25.2–28.5 m`, inset `1.15 m`, light blue-grey zinc `#8e9aa6`), ringed by a
  paler zinc curb (`28.5–28.75 m`).
- Regular rows of zinc dormers set into the lower slope: 8 on Krakowskie (4 north, 4 south of
  the central pediment), 10 on Karowa (5 west, 5 east of the central pediment), and 6 on the north
  slope.
- Broad gently pitched upper zinc roof (`28.75–30.3 m`, inset `5.0 m`, silver-grey `#b6bcc0`)
  meeting a flat mid-silver zinc deck (`#9ea4a9`) around the open rectangular court (`30.3 m`, low
  coping rim to `30.65 m`).
- Three rooftop skylight/mechanical boxes on the flat roof (SW skylight penthouse, NW stair box, NE
  mechanical penthouse) and the annex's dark-grey flat roof (`#495056`) (`18.4 m`) with rooftop plant boxes.

## 5. Colour and material

All geometry merges into the single city building surface (no new materials, lights, or draw calls).

| Part | Colour | Material code | Source |
| --- | --- | --- | --- |
| Upper plaster walls | `#ebe4d2` (`BRISTOL_WALL`) | `M_MONUMENT` / `M_STONE` (floodlit) | `zk44meif_h030.jpg`, `CAoSF0NJ..._h040.jpg` |
| Rusticated base & plinth | `#d8d0bc` (`BRISTOL_BASE`) | `M_STONE` (floodlit) | `Up4M1ec_h300.jpg` |
| Pilasters, trim, cornices, belvedere | `#f7f3e8` (`BRISTOL_TRIM`) | `M_STONE` (floodlit) | `zk44meif_h075.jpg` |
| Window frames (dark wood) | `#3a2b22` (`BRISTOL_FRAME`) | `M_STONE` | `Up4M1ec_h300.jpg` |
| Window glass | `#2a3238` (`BRISTOL_GLASS`) | `M_PANE` (`hotel_grid`) / `M_PAVILION` | `zk44meif_h030.jpg` |
| Karowa arched doors (mahogany) | `#521f18` (`BRISTOL_DOOR`) | `M_STONE` | `Up4M1ec_h345.jpg` |
| Café awnings (Krakowskie) | `#d6cab0` (`BRISTOL_AWNING`) | `M_STONE` | `bristol13_h060.png` |
| Balconies, canopies, shop frames | `#2a2c2f` (`PAL_IRON`) | `M_STONE` | `Up4M1ec_h345.jpg` |
| Lower mansard, dormers, pediment roofs (light zinc) | `#8e9aa6` (`BRISTOL_SLATE`) | `M_STONE` (unfloodlit) | 3D view `bristol13_h000.png`; Mapillary `4222642424413570` (2009, daylight) |
| Upper mansard zinc (silver-grey) | `#b6bcc0` (`BRISTOL_ZINC`) | `M_STONE` (unfloodlit) | `bristol13_top.png` |
| Flat roof deck & annex roof | `#9ea4a9` / `#495056` | `M_STONE` (unfloodlit) | `bristol13_top.png` |
| Belvedere inner core | `#9b9380` (day) / royal blue (night) | `M_LAMP + 0.5` | `zk44meif_h075.jpg` / F's night photos |
| Entrance neon board `BRISTOL` | `#ffd173` on `#2a2420` | `M_LAMP` | v1/v2 kept board |
| Belvedere finial | `#c9a24c` (`PAL_GOLD`) | `M_STONE` | `zk44meif_h075.jpg` |

## 6. Ground

The building rests solidly on `_ground_under(outline)` with a darker granite-stone plinth band
(`0.0–0.55 m`) round the base. `_collide(outline)` keeps the entire building solid to cars from
street to roof. The inner court stays open to the sky with unfloodlit cream courtyard walls.

## 7. Night and hours

Night check: refs/bristol13/streetview/CAoSF0NJSE0wb2dLRUlDQWdJRHBpdC1HdEFF_h120.jpg 2026-12-14, Krakowskie Przedmieście front floodlit from the north-west.
Family: floodlit stone, neon and letters
Profile: hotel_grid (even spread of warm pale guestroom windows across all upper storeys, never outshone by the wall wash)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | Krakowskie, corner, belvedere columns, Karowa and north walls (mansard, dormers, court and annex unfloodlit) | warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) |
| lobby | Krakowskie café/shopfront bays, north arched gateway, main entrance, corner café, Karowa restaurant bays | warm amber-gold | dusk to dawn | kit_lobby / M_PAVILION |
| crown | recessed inner cylinder of the corner belvedere behind the 8 floodlit cream columns | deep royal blue (shaded stone by day) | dusk to dawn | M_LAMP + 0.5 |
| letters | small dark signboard over the Krakowskie entrance canopy (`BRISTOL`) | warm gold neon | dusk to dawn | kit_letters("BRISTOL", ..., M_LAMP) |

By day and in rain: low late-afternoon sun from the west turns the Krakowskie plaster, giant
pilasters and rounded belvedere warm gold while the recessed window reveals and zinc mansard
hold crisp shadow; at night in rain, the warm cream floodlight, amber café shopfronts, gold
`BRISTOL` sign and blue-lit belvedere reflect cleanly along wet Krakowskie Przedmieście and Karowa.

## 8. Detail level and budget

L3 hero landmark, triangle budget 8500 (exception: L3 limit 8000; raised within the brief's 9000 cap
to model both 45 m + 56 m hero neo-Renaissance street fronts with dressed `kit_tenement_window` bays,
iron balconies, two triangular pediments, 24 mansard dormers, and the 8-column rounded corner
belvedere). Target build ~7,500–8,400 triangles; `check_mesh_quality.gd` BUDGET `"bristol": 8500`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| mass | closed courtyard shell on `ring`, plinth + ledges + `kit_cornice_ring` | 44.6 x 56.3 x 25.2 m | mapped outline to `BRISTOL_KAROWA_END` | `M_STONE` / `M_MONUMENT` (floodlit) | main block mass |
| court | inner courtyard walls + roof coping rim | ~19 x 15 x 30.3 m | `courts.json` open court | `M_MONUMENT` (unfloodlit) | open rectangular court |
| annex | stepped service wing + dark flat roof + plant boxes + `kit_panes` | ~22 x 18 x 18.4 m | NE tail behind main block | `M_STONE` (unfloodlit) | lower service annex |
| mansard | steep light-zinc lower slope, curb, silver-zinc upper slope, flat roof, 3 rooftop boxes | 25.2–30.3 m (+2.3 m boxes) | full main block ring around court | `M_STONE` `#8e9aa6` / `#b6bcc0` (unfloodlit) | two-tone zinc mansard |
| dormers | 24 zinc mansard dormers with dark casement panes | 1.5 x 1.9 m | 8 Krakowskie, 10 Karowa, 6 north | `M_STONE` `#8e9aa6`, `M_PANE` | regular dormer row |
| krakowskie_gf | café shopfronts (`M_PAVILION`), cream awnings, mezzanine band, `kit_gateway` north, projecting entrance + canopy + `kit_letters` `BRISTOL` | 44.6 x 6.8 m | west front | `M_PAVILION`, `M_STONE`, `M_LAMP` | Krakowskie ground floor & sign |
| krakowskie_upper | rusticated 1st floor (`kit_bands`), giant `kit_pilaster`, dressed `kit_tenement_window` (`GABLE`/`HOOD`/`ARCH`), `kit_balcony_run` (`SCREEN`), projecting risalit + `kit_pediment` | 44.6 x 18.4 m + 2.8 m pediment | west front (`6.95–28.0 m`) | `M_STONE`, `M_PANE` (`hotel_grid`) | Krakowskie hero facade & triangular pediment |
| corner_bay | 3 curved facets with café canopy/rail, rusticated 1st floor, curved stone balustrade, 4 giant pilasters, 3 stacks of arched/hooded windows | r ~4.5 m, 0–25.2 m | SW corner (`BRISTOL_TOWER`) | `M_PAVILION`, `M_STONE`, `M_PANE` | rounded full-height corner bay |
| belvedere | wide curved balustrade base, 8 `kit_column` (`TUSCAN`) round recessed `M_LAMP + 0.5` core, circular entablature, crown balustrade ring, low dome-cap + gilt finial | dia 8.9 m, 25.2–35.5 m | directly on corner cornice (`BRISTOL_TOWER`) | `M_STONE` (floodlit), `M_LAMP + 0.5`, `PAL_GOLD` | squat wide circular belvedere |
| karowa_gf | rusticated piers (`kit_bands`), restaurant glazing, twin + east arched mahogany `kit_door` under bracketed iron-and-glass `kit_canopy` | 56.3 x 6.8 m | south front | `M_PAVILION`, `M_STONE` `#521f18`, `PAL_IRON` | Karowa ground floor & canopies |
| karowa_upper | rusticated 1st floor (rect + paired arched), giant `kit_pilaster`, dressed `kit_tenement_window`, `kit_balcony_run` (`SCREEN`), central risalit + `kit_pediment` | 56.3 x 18.4 m + 2.4 m pediment | south front (`6.95–27.6 m`) | `M_STONE`, `M_PANE` (`hotel_grid`) | Karowa hero facade & pediment |
| north_east | plain `kit_casements` window grids + north end bays with low pediments | 61.2 m north, 43.6 m east | north & east faces | `M_STONE`, `M_PANE` | secondary facades |
