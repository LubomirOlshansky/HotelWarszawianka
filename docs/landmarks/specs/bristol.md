# Hotel Bristol (`bristol`): spec v5

Hotel Bristol, Krakowskie Przedmieście 42/44, corner of Karowa, game x,z (-543, -917).

v5 (2026-12-26, for the boar reel): the ground floor can be seen. The model stood on the outline's lowest
corner, down Karowa, so the Krakowskie front was 3.6 m under its own pavement. Now everything below the
belt ledge is squeezed to start at the street (`FacadeKit._squeeze`), and the roof stays at its measured
height. The ground floor is redrawn from Street View of June 2022 (`refs/bristol_gf/streetview/`).

v4 (2026-12-22, for the Karowa reel): the back and every roof rebuilt from the 3D view seen through the
game's own camera, without perspective (`tools/tiles3d/render.mjs --frame`: `refs/bo_top/3dtiles/bo_top_frame.png`,
`refs/bo_e/3dtiles/bo_e_frame.png`, `refs/bo_n/3dtiles/bo_n_frame.png`), eight orbits
(`refs/bristol22/3dtiles/bristol22_h000.png` to `h315.png`) and the LoD2 roof heights. v3 had a flat slab
for a roof, no lift block, a court a third too short, a straight north wall and one flat dark annex.

The two street fronts, the corner and the belvedere are v3 (2026-12-14), read from
`refs/bristol13/3dtiles/bristol13_*.png` and Street View (`refs/bristol13/streetview/`).

Site key `bristol` in `game/scripts/landmarks/old_town.gd` (`_build_bristol`). Keeps `model: true`
in `SKINS`, `FLOODLIT_SITES`, `_collide(outline)`, and the gold neon `BRISTOL` board over the
Krakowskie entrance. Its court is its own (`BRISTOL_COURT`), no longer the one in `courts.json`.

## 1. Identity

1. **Wide, squat circular corner belvedere** sitting directly on the main cornice of the full-height
   rounded south-west corner (Krakowskie Przedmieście / Karowa): curved lower balustrade, open ring
   of eight classical columns round a recessed shaded core (deep royal blue at night), circular
   entablature, crown balustrade ring, low shallow dome-cap and gilt finial.
2. **Triangular pediments** crowning the slightly projecting central risalits on both Krakowskie
   Przedmieście (3-bay risalit with giant pilasters and entrance canopy) and Karowa (2-bay risalit
   over twin arched mahogany doorways).
3. **Low hipped roofs in pale silver-blue zinc** over a set-back blue-grey zinc attic with small flush
   windows (no dormers), meeting at a stepped seam round a long open court; from the back, two wings with
   pediments and blind arches, and the **tall plain white lift block** over the low machine roofs.
4. **Articulated neo-Renaissance / Secession street fronts**: tall dark café and shopfront glazing
   with clipped hedges in white planters, iron-and-glass canopies and a mezzanine band along Krakowskie; rusticated stone base with
   round-arched mahogany doorways under bracketed iron-and-glass canopies along Karowa; giant
   pilasters grouping tall deeply framed windows (gabled/hooded middle storeys, round-arched 4th
   storey, attic frieze) with black iron balconies and the corner's curved stone balustrade.

## 2. Massing

The plan is laid out on the hotel's own axes: `u` metres along Karowa from (-553.6, -891.0), `d` metres
back from it. Read off the top view with the map outline laid over it, the back is square to these axes and
every corner of the outline behind Karowa 20 lands on a corner of a real volume. Heights are over the foot
of the walls; LoD2 (GUGiK) and heights worked out of the two oblique views agree within 0.5 m.

3D check: refs/bristol22/3dtiles/bristol22_top.png 2026-12-22, measured on bo_top_frame.png, with bo_e_frame.png, bo_n_frame.png and bristol22_h000..h315.png.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| main block | Hotel Bristol at -543, -917, h 27.4 m, LoD2 35 m level | cornice 25.2 m, attic eaves 28.9 m set back 1.6 to 2 m, seam 30.0 m | fixed: v3's flat 30.3 m slab is now hipped roofs, 1.1 m from eaves to seam |
| court | courts.json, u 16 to 35 | u 16.0 to 44.7, d 17.1 to 30.4, two cut corners; low glazed hall in the east part | fixed: 9 m longer, hall at 3.6 m |
| north-west wing | inside the outline | u -4.7 to 11.75, out to the Palace wing, pediment and blind arch | fixed: was one straight wall |
| recess | inside the outline, LoD2 ground level | u 11.75 to 40, front at d 44.0 then 41.8 | fixed: was solid |
| north-east wing and side bay | inside the outline | u 40.0 to 52.6 and 52.6 to 57.2 | fixed: was solid |
| lift block | inside the outline, LoD2 39.4 m level | u 52.4 to 61.2, d 23.7 to 32.0, 30.7 m, no storey bands; beside it a shaft to u 63.4, 29.7 m, open plant well | fixed: was missing |
| low machine wing | inside Hotel Bristol NE tail, LoD2 25 m level | u 52.6 to 81.3, d 31 to 44, 15.5 m, two banks of cooling machines | fixed: was 18.4 m, bare |
| box at its east end | LoD2 28 m level | u 81.3 to 88.2, 18.5 m, pale metal lid | fixed: was missing |
| yard deck | LoD2 17 m level | u 61.2 to 70.2, d 23.6 to 31, 7.6 m | fixed: was 18.4 m |
| corner belvedere | inside Hotel Bristol SW corner (-557.3, -894.3) | wide squat open colonnade, top at 33.4 m | match: v3's 33.55 m kept |
| roof boxes | not mapped | big one at the corner end of the court, a twin at its north-west, a fin at its south-east | fixed: moved to their real places |
| part at -491, -945 | h 20.8 m (LoD2), 18 corners | Karowa 20 | not ours: `karowa_20` |
| part at -465, -953 | h 30.7 m (LoD2), 27 corners | Karowa 18a | not ours: `karowa18a` |
| part at -546, -955 | h 7.6 m (OSM tag only), 12 corners | the Presidential Palace's south wing | not ours: `prezydencki` |
| part at -475, -963 | h 4.3 m (LoD2), 8 corners | flat garage deck behind Karowa 18a | not ours: left to the city |

## 3. Facade, base to top

Storeys on the street fronts:
- Ground floor (`0.0–4.6 m`): stone plinth (`0.0–0.55 m`), tall dark shopfront and café glazing with
  dark iron frames behind clipped hedges on Krakowskie; arched north passage gateway (`kit_gateway`);
  central arched entrance with a fanlight, an iron-and-glass canopy on columns, gold `BRISTOL` letters on
  the canopy, two lanterns, clipped trees, the Polish and a navy flag and a navy carpet; corner café with
  its own doors, `CAFE` sign, stone columns and an iron balcony with gilt medallions; rusticated stone piers (`kit_bands`), tall dark restaurant windows, and two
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
| west | Krakowskie Przedmieście | 315 | refs/bristol13/streetview/zk44meif-eXAqhiQ0lrB5w_h030.jpg, refs/bristol13/streetview/CAoSF0NJSE0wb2dLRUlDQWdJRHBpdC1HdEFF_h120.jpg | yes | north arched gateway, tall dark shop/café glass with cream awnings and mezzanine band, rusticated 1st floor with iron balconies, giant pilasters framing 3+risalit+3 bays (hooded/gabled 2nd-3rd floors, arched 4th floor, attic frieze), central triangular pediment, zinc attic with 9 flush windows |
| south-west corner | Krakowskie / Karowa intersection | 0 | refs/bristol13/streetview/zk44meif-eXAqhiQ0lrB5w_h075.jpg, refs/bristol13/streetview/CAoSF0NJSE0wb2dLRUlDQWdJRHE1OTZhOEFF_h040.jpg | yes | full-height 3-bay rounded bay with dark café canopy/mezzanine rail, rusticated 1st floor, curved stone balustrade balcony, 4 giant pilasters framing arched/hooded windows, wide squat 8-column open belvedere directly on main cornice with balustrade crown and shallow dome-cap |
| south | Karowa | 45 | refs/bristol13/streetview/Up4M1ec4GyPgiGYLdc3OIw_h300.jpg, refs/bristol13/streetview/Up4M1ec4GyPgiGYLdc3OIw_h345.jpg, refs/bristol13/streetview/Up4M1ec4GyPgiGYLdc3OIw_h030.jpg, refs/bristol13/streetview/PpLMSTs_xB2Ea9xXEE_U4w_h330.jpg | yes | rusticated ground floor with dark restaurant windows and two round-arched mahogany doors under bracketed iron-and-glass canopies, alternating rectangular and paired arched 1st-floor windows, 4+risalit+4+1 bays between giant pilasters with iron balconies, low central triangular pediment, zinc attic with 12 flush windows |
| north | Presidential Palace court | 180 | none (closed Palace court; read from bo_n_frame.png, bristol22_h135.png and h180.png) | no | two end wings, each a blind round arch between double giant pilasters under a pediment; between them a front 5 m back with six bays, the western one double, five floors: arched top floor, three of plain sashes, small frieze windows; attic windows over it; a side bay of paired arched windows |
| east | Karowa 20's yard | 90 | none (closed yard, no street sees it; read from bo_e_frame.png and bristol22_h270.png) | no | blank white party wall over Karowa 20, a two-bay strip of small windows in the corner, the plain white lift block with one stack of small windows at the joint of its two shafts, the low wing with machines; this is the side the Karowa reel sees |

## 4. Roof

Read from bo_top_frame.png (plan), bo_e_frame.png and bo_n_frame.png (heights):
- Attic: vertical blue-grey zinc, 25.2 to 28.9 m, set back 1.6 m (2.0 m on Krakowskie), small square
  flush windows: 12 on Karowa, 9 on Krakowskie, 7 in the recess. White plaster on the party walls.
- Outer slopes in pale zinc, eaves 28.9 m to the seam at 30.0 m, 8 m wide on both streets, with standing
  seams every 1.3 m; hips at the north-west wing, the north-east wing and the Karowa end.
- Inner slopes start 0.3 m under the seam (a dark line from above) and fall to the court rim at 29.1 m.
- A darker blue fan behind the belvedere; a roof terrace slot, 2 by 7 m, in Krakowskie's slope.
- Three boxes in the same zinc: 7.0 x 6.4 m (31.3 m), 5.0 x 5.0 m (31.1 m), a fin 1.6 x 4.8 m (30.9 m).
- Low wing: dark membrane, white parapet, 12 cooling machines with two fans each, a green tank, a duct.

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
| Hedges and planters (Krakowskie) | `BRISTOL_HEDGE`, `BRISTOL_PLANTER` | `M_STONE` | `refs/bristol_gf/streetview/` |
| Balconies, canopies, shop frames | `#2a2c2f` (`PAL_IRON`) | `M_STONE` | `Up4M1ec_h345.jpg` |
| Attic (blue-grey zinc) | `#a3b1be` (`BRISTOL_ATTIC`) | `M_STONE` (unfloodlit) | `bristol22_h315.png` |
| Pediment roofs, fan behind the belvedere | `#8e9aa6` (`BRISTOL_SLATE`) | `M_STONE` (unfloodlit) | `bristol13_h000.png`; Mapillary `4222642424413570` (2009, daylight) |
| Upper roofs (pale silver-blue zinc) | `#b8c3cf` (`BRISTOL_ZINC`) | `M_STONE` (unfloodlit) | `bo_top_frame.png` |
| Roof step, ledge behind the cornice | `#9ea4a9` (`BRISTOL_ROOF_FLAT`) | `M_STONE` (unfloodlit) | `bo_top_frame.png` |
| Low roofs | `#495056` (`BRISTOL_ANNEX_ROOF`) | `M_STONE` (unfloodlit) | `bo_e_frame.png` |
| Lift block, low wing, party walls | `#e9e6dc` (`BRISTOL_REAR`) | `M_STONE` (unfloodlit) | `bo_e_frame.png` |
| Belvedere inner core | `#9b9380` (day) / royal blue (night) | `M_LAMP + 0.5` | `zk44meif_h075.jpg` / F's night photos |
| Entrance neon board `BRISTOL` | `#ffd173` on `#2a2420` | `M_LAMP` | v1/v2 kept board |
| Belvedere finial | `#c9a24c` (`PAL_GOLD`) | `M_STONE` | `zk44meif_h075.jpg` |

## 6. Ground

The building rests solidly on `_ground_under(outline)` (the lowest corner, down Karowa); the fronts are squeezed to start at Krakowskie's pavement, and the Karowa doors stand on the slope. It has
a darker granite-stone plinth band
(`0.0–0.55 m`) round the base. `_collide(outline)` keeps the entire building solid to cars from
street to roof. The inner court stays open to the sky with unfloodlit cream courtyard walls.

## 7. Night and hours

Night check: refs/bristol13/streetview/CAoSF0NJSE0wb2dLRUlDQWdJRHBpdC1HdEFF_h120.jpg 2026-12-14, Krakowskie Przedmieście front floodlit from the north-west.
Family: floodlit stone, neon and letters
Profile: hotel_grid (even spread of warm pale guestroom windows across all upper storeys, never outshone by the wall wash)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | Krakowskie, corner, belvedere columns, Karowa and north walls (attic, roofs, court, lift block, party walls and low wing unfloodlit) | warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) |
| lobby | Krakowskie café/shopfront bays, north arched gateway, main entrance, corner café, Karowa restaurant bays | warm amber-gold | dusk to dawn | kit_lobby / M_PAVILION |
| crown | recessed inner cylinder of the corner belvedere behind the 8 floodlit cream columns | deep royal blue (shaded stone by day) | dusk to dawn | M_LAMP + 0.5 |
| letters | small dark signboard over the Krakowskie entrance canopy (`BRISTOL`) | warm gold neon | dusk to dawn | kit_letters("BRISTOL", ..., M_LAMP) |

By day and in rain: low late-afternoon sun from the west turns the Krakowskie plaster, giant
pilasters and rounded belvedere warm gold while the recessed window reveals
hold crisp shadow under the pale zinc roof; at night in rain, the warm cream floodlight, amber café shopfronts, gold
`BRISTOL` sign and blue-lit belvedere reflect cleanly along wet Krakowskie Przedmieście and Karowa.

## 8. Detail level and budget

L3 hero landmark, triangle budget 10,500 (exception over the L3 limit of 8000: v3's two dressed street fronts
stay as they were, and the block is now modelled on all four sides with its court, because the reels and
the helicopter see its back). Built at 10,444: v5 adds 900 for the
Krakowskie ground floor, which could not be seen before (v4: 9,368, v3: 8,354). All of it is in the city's one
building surface, so no draw call is added. `check_mesh_quality.gd` BUDGET `"bristol": 10500`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| mass | closed shell on the street outline and `BRISTOL_BACK`, plinth + ledges on the streets, `kit_cornice_ring` all round | 61 x 56 x 25.2 m | mapped outline and the hotel's axes | `M_STONE` / `M_MONUMENT` (floodlit) | main block mass |
| court | walls, zinc top storey, `kit_panes`, arched `kit_tenement_window` on the side the camera sees, low hall roof | 28.7 x 13.3 x 29.1 m | u 16.0 to 44.7, d 17.1 to 30.4 | `M_STONE` (unfloodlit) | long open court |
| low_wing | white walls, dark roof, parapets, 12 machines with fans, tank, east box, yard deck | 36 x 13 x 15.5 m (box 18.5, deck 7.6) | behind Karowa 20 | `M_STONE` (unfloodlit) | low roofs with machines |
| lift_block | two plain shafts, zinc lid, open plant well, one stack of `kit_casements` | 11 x 12.8 x 30.7 m | u 52.4 to 63.4, d 23.7 to 36.5 | `M_STONE` `#e9e6dc` (unfloodlit) | tall white rear block |
| attic | set-back vertical zinc storey with flush `kit_casements` | 25.2 to 28.9 m | `_bristol_eaves`, 1.6 to 2.0 m behind the walls | `M_STONE` `#a3b1be`, `M_PANE` | zinc attic |
| roof | hipped slopes, stepped seam, court slopes, standing seams, terrace slot, three boxes | 28.9 to 30.0 m (boxes to 31.3 m) | over the attic, round the court | `M_STONE` `#b8c3cf` (unfloodlit) | light hipped zinc roof |
| krakowskie_gf | café shopfronts (`M_PAVILION`), hedges, mezzanine band, `kit_gateway` north, arched entrance (`_bristol_entrance`) + canopy (`_bristol_canopy`) + `kit_letters` `BRISTOL` | 44.6 x 6.8 m | west front | `M_PAVILION`, `M_STONE`, `M_LAMP` | Krakowskie ground floor & sign |
| krakowskie_upper | rusticated 1st floor (`kit_bands`), giant `kit_pilaster`, dressed `kit_tenement_window` (`GABLE`/`HOOD`/`ARCH`), `kit_balcony_run` (`SCREEN`), projecting risalit + `kit_pediment` | 44.6 x 18.4 m + 2.8 m pediment | west front (`6.95–28.0 m`) | `M_STONE`, `M_PANE` (`hotel_grid`) | Krakowskie hero facade & triangular pediment |
| corner_bay | 3 curved facets with café canopy/rail, rusticated 1st floor, curved stone balustrade, 4 giant pilasters, 3 stacks of arched/hooded windows | r ~4.5 m, 0–25.2 m | SW corner (`BRISTOL_TOWER`) | `M_PAVILION`, `M_STONE`, `M_PANE` | rounded full-height corner bay |
| belvedere | wide curved balustrade base, 8 `kit_column` (`TUSCAN`) round recessed `M_LAMP + 0.5` core, circular entablature, crown balustrade ring, low dome-cap + gilt finial | dia 8.9 m, 25.2–35.5 m | directly on corner cornice (`BRISTOL_TOWER`) | `M_STONE` (floodlit), `M_LAMP + 0.5`, `PAL_GOLD` | squat wide circular belvedere |
| karowa_gf | rusticated piers (`kit_bands`), restaurant glazing, twin + east arched mahogany `kit_door` under bracketed iron-and-glass `kit_canopy` | 56.3 x 6.8 m | south front | `M_PAVILION`, `M_STONE` `#521f18`, `PAL_IRON` | Karowa ground floor & canopies |
| karowa_upper | rusticated 1st floor (rect + paired arched), giant `kit_pilaster`, dressed `kit_tenement_window`, `kit_balcony_run` (`SCREEN`), central risalit + `kit_pediment` | 56.3 x 18.4 m + 2.4 m pediment | south front (`6.95–27.6 m`) | `M_STONE`, `M_PANE` (`hotel_grid`) | Karowa hero facade & pediment |
| north | two gabled wings with `_bristol_blind_arch` and `kit_pilaster`, recessed front with `kit_casements`, side bay, strip by the lift block | 62 m north, 20 m east | Palace and Karowa 20 sides | `M_STONE`, `M_PANE` | back towards the Palace |
