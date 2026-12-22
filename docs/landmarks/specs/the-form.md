# The Form (Pańska 97): spec

**Identity pin (F, 2026-12-18 rule).** The Form, Pańska 97 (also Pańska 11), Wola, 00-834 Warszawa; Kuryłowicz & Associates (apaka.com.pl) for Lincoln Property Company, built by PORR, finished about 2022-23 (Eurobuild Awards 2025 entry). Game footprint centre about `x -2368, z 420` (OSM relation 16059022 centres at -2371, 417); the real ground outline spans x `-2410..-2324`, z `379..454` (read from the GUGiK orthophoto `refs/the_form/ortho.jpg`, 7.14 px per metre, centre pixel = (-2368, 420), corrected for the raw aerial parallax of `+15.0 m E, -5.8 m N` at 32.8 m roof height and verified against OSM kerbs and ground cores `[11740..11758]`). It stands on the **south side of ul. Pańska** (game z grows south; Pańska runs along its north-west edge, opposite the 6-storey green-roofed block), with **ul. Miedziana** on its east side and the Towarowa 22 plot to the south. Street photo with the building in frame: `refs/the_form/streetview/sPoT4sLjr4LXJMOmJS4kLw_h207.jpg` (the NE corner at the Pańska x Miedziana crossing, from 2026-05).

The game's map has it only as scattered construction-site cores and slabs (19 OSM parts `[11740..11758]`, mostly tagged 30.7 m) and, in `skyline.gd`, as Towarowa 22's pale octagon ring (`T22_OCT`, 31 m). Both go: this site replaces them.

## 1. Identity

What a passer-by names it by (`refs/the_form/streetview/sPoT4sLjr4LXJMOmJS4kLw_h207.jpg`, `zNb4..._h182`, `mPip..._h133`, `refs/the_form/photos/jll15.jpg`, `jll11.jpg`, `jll12.jpg`, `euro1.jpg`, `jll16.jpg`):

1. **Stacked rounded tiers with pale grey-bronze bands**: every floor group is framed by a slim pale grey-bronze rounded spandrel band (`#a5afb2`) with rounded corners (`R ≈ 3 m`), never sharp edges.
2. **Dark glass curtain wall with bold vertical mullions**: dark teal-grey glass (`#354e58`) with fine dark vertical metal fins/mullions (`#30373b`) about every 1.5 m, curving smoothly around the corners.
3. **Asymmetric 7-sided ring**: a squashed, multi-sided polygon hugging Pańska (north), the chamfered Pańska × Miedziana corner (NE), Miedziana (east), two obtuse south faces, and a folded west plaza edge.
4. **Cascading stepped terraces on NW, N, and NE**: the block steps up from 3 levels (`12.3 m`) along Pańska/NW, to 5 levels (`20.4 m`) at the NE corner and west patio terrace, to 6 levels (`24.4 m`), to 8 occupied levels (`32.8 m`) + recessed dark plant screen (`36.43 m`), with glass balustrades along every terrace while the east and south faces rise flush to the top.
5. **Open planted 6-sided inner court**: an irregular rounded 6-sided glazed atrium open to the sky, with planted beds and two large suspended warm-white light rings glowing at night (`euro1.jpg`, `jll9.jpg`, `jll16.jpg`).
6. **Glazed retail ground floor, double-height NE lobby, and two through-passages**: recessed clear retail glazing along Pańska and W (no brands), a bright double-height NE entrance lobby (`jll15.jpg`), and wide through-passages on the west (`jll14.jpg`) and south into the court.

## 2. Massing

3D check: refs/the_form/ortho.jpg 2026-12-20, no 3D view: Google's 3D Tiles (`refs/the_form/3dtiles/the_form_top.png`, 2026-12-20) still show the old Simply warehouse that stood here, not the finished building, so the shape was read from the 2026 orthophoto (parallax-corrected against OSM kerbs and cores), the Street View shots, and the JLL/Eurobuild photos.

Volumes (heights over the Pańska pavement; ground 4.4 m, typical floors 3.9–4.2 m; 8 occupied levels to 32.8 m + mechanical plant screen to 36.43 m = 9 levels):

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Tier 1 lower ring, floors 0 to 2, 0 to 12.3 m | 19 scattered OSM parts `[11740..11758]` (cores and Y-passages, mostly 30.7 m) | ortho: continuous 7-sided ring spanning x `-2410..-2324`, z `379..454` with dark membrane roof along Pańska/NW | fixed: replaces all 19 construction-site OSM parts with the real rounded ring |
| Tier 2 mid ring, floors 3 to 4, 12.3 to 20.4 m | none | ortho + `jll11`/`jll12`/`jll15`: steps in ~5.5 m from NW/Pańska, stays flush on NE, E, S, SW; white-paved terrace on W/NW | fixed: new stepped volume with glass balustrade |
| Tier 3 transition tier, floor 5, 20.4 to 24.4 m | none | ortho + `jll15`: steps in ~2.5 m on NE chamfer and ~3–4 m on NW/W, stays flush on E, S, SW | fixed: new stepped volume with glass balustrade |
| Tier 4 upper ring, floors 6 to 7, 24.4 to 32.8 m | none | ortho + `jll15`: top two office levels stepped in on NW/N/NE, flush on E, S, SW | fixed: new volume to 32.8 m |
| Roof plant screen, level 8, 32.8 to 36.43 m | none | ortho + `jll15`: recessed dark perimeter louvre screen around chillers, ducts, and south solar strip | fixed: new recessed rooftop plant deck |
| Inner court, ~37 x 31 m, open to the sky | none (T22 had a 16 m square court) | ortho + `euro1`/`jll16`: rounded 6-sided glazed well with planted floor and two suspended light rings | fixed: new open court |
| T22 octagon ring (`T22_OCT`, 31 m) | skyline.gd's pale ring | not real | fixed: removed with its suppression; `the_form` takes over its footprint, tree exclusion, paving and collision |
| Old Simply warehouse | not mapped any more | 3D Tiles only | not ours: no longer standing |
| Neighbours: 6-storey block north of Pańska, tenement `[1995]` west, tenements east of Miedziana, Towarowa 22 pavilion and park south | separate OSM parts / T22 | street photos & 3D Tiles | not ours: stay as they are |

## 3. Facade, base to top

Ground-truth outer 7-gon vertices (game metres, parallax-corrected from `ortho.jpg` and OSM `[11740..11758]`, corners rounded with `R ≈ 3 m`): NW `(-2400.5, 391.5)`, N `(-2362.5, 379.5)`, NE-E `(-2334.5, 395.0)`, SE `(-2324.2, 443.2)`, S `(-2361.6, 453.5)`, SW `(-2398.2, 446.8)`, W `(-2409.5, 412.5)`.

- **Ground floor** (0 to 4.4 m): recessed glazed retail along Pańska and W (no brands), dark metal overhang soffit on W/NW, bright double-height (`0..8.3 m`) recessed white-framed lobby at the centre of the NE chamfer, and two open glazed through-passages (west and south) into the inner court.
- **Lower & mid tiers** (4.4 to 20.4 m): pale grey-bronze rounded spandrel bands (`#a5afb2`) dividing Floor 1 (`4.4..8.3 m`), Floor 2 (`8.3..12.3 m`), and the paired 2-storey band Floors 3–4 (`12.3..20.4 m`), dark glass (`#354e58`) with bold vertical dark mullions (`#30373b`) every ~1.5–2.0 m, and pale glass balustrades on the `12.3 m` and `20.4 m` terrace edges.
- **Upper tiers** (20.4 to 36.43 m): Floor 5 (`20.4..24.4 m`) stepped back on NW/N/NE with glass balustrade; Floors 6–7 (`24.4..32.8 m`) paired behind dark vertical mullions; dark recessed roof plant screen (`32.8..36.43 m`).

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north | ul. Pańska and the parking street | 180 | refs/the_form/streetview/zNb4QmUg7juauF4YE5m2wQ_h182.jpg, refs/the_form/photos/jll11.jpg | yes | recessed retail ground floor (no brands), 3-level street edge with rounded corners, dark vertical mullions, pale horizontal bands, glass balustrade and stepped upper tiers behind |
| north-east | Pańska x Miedziana crossing | 225 | refs/the_form/streetview/sPoT4sLjr4LXJMOmJS4kLw_h207.jpg, refs/the_form/photos/jll15.jpg, refs/the_form/photos/jll11.jpg | yes | chamfered corner, bright double-height NE lobby, 5-level street block stepping back at floor 5 and floors 6–7, rounded corners, dark recessed roof plant screen |
| west | Pańska west end and the small plaza | 90 | refs/the_form/streetview/mPip923IEdYHZwzxs1tvEQ_h133.jpg, refs/the_form/photos/jll12.jpg, refs/the_form/photos/jll14.jpg | yes | 3 cascading glass-balustrade terraces, rounded corners, deep dark overhang over the west through-passage into the court, dark NW service portal |
| east | ul. Miedziana | 270 | refs/the_form/photos/jll15.jpg, refs/the_form/streetview/EN8lvOu7zHRQFh8zWGbnnw_h262.jpg | no | full-height straight curtain-wall run rising to 32.8 m + plant screen with pale floor bands and dark vertical mullions (2020 Street View predates build; skin from `jll15.jpg`) |
| south | Towarowa 22 plot, the pavilion and the park | 0 | refs/the_form/streetview/pJB0d4IuahY9q5ZZAJQARA_h297.jpg, refs/the_form/photos/jll12.jpg | no | full-height obtuse two-segment south front rising flush to 32.8 m with south-edge solar strip and ground-floor passage into court (2024 Street View under scaffold mesh) |

## 4. Roof

From `ortho.jpg`: the Tier 1 NW terrace (`12.3 m`) is dark grey membrane (`#3c4044`) with glass balustrade; the Tier 2 W/NW terrace (`20.4 m`) is pale stone/white patio paving (`#d4d0c6`) with glass balustrade; the Tier 4 top roof (`32.8 m`) is a grey plant deck (`#8d9396`) packed with chiller blocks, silver HVAC ducts, a south-edge solar panel strip, and a recessed dark perimeter louvre screen (`#30373b`) rising to `36.43 m`. The 6-sided inner court is open to the sky with glazed walls running down to a paved, planted courtyard floor.

## 5. Colour and material

Three clear colours (facade kit section 9): glass `#354e58`, metal frames/mullions/plant screen `#30373b`, pale grey-bronze spandrel bands `#a5afb2`. All geometry merges into the shared building mesh; no new material, light or MultiMesh.

| Part | Colour | Material code |
| --- | --- | --- |
| Curtain-wall glass, outer rings and inner court | `#354e58` | `M_PANE` (`office_rows`) / `M_SKIN` |
| Pale spandrel bands, coping edges | `#a5afb2` | `M_STONE` |
| Mullions, overhang soffits, plant screen, service bay | `#30373b` | `M_STONE` |
| Ground-floor retail glass and NE double-height lobby | `#4a6670` / `#d8e4ea` | `M_PAVILION` (`kit_lobby`, `kit_shop_band`) |
| Roof membrane, plant deck, white W terrace | `#3c4044`, `#8d9396`, `#d4d0c6` | `M_STONE` |
| Suspended inner-court light rings | `#ffe6b5` | `M_LAMP` |

## 6. Ground

Pale grey paved forecourt surrounding the Pańska, NE crossing, Miedziana, and west plaza edges, plus planted courtyard beds inside the open 6-sided inner court. Tree exclusion (`tree_free.append`), paving, and collision move from `T22_OCT` to this site: collide only the occupied building ring polygons (leaving the inner court floor uncollided), and keep Towarowa 22's pergola, Office House pavilion, and Park Słowa untouched.

## 7. Night and hours

Night check: refs/the_form/photos/jll15.jpg 2026-12-20, NE corner at dusk/night, and refs/the_form/photos/jll16.jpg 2026-12-20, inner court at night showing the suspended warm-white rings.

Family: office tower, screens and shop glass
Profile: office_rows

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| edges | every floor's glass run on outer tiers and inner court | warm and cool white (`#ffe9b8` / `#c7e5ff`) | dusk to midnight, thinning toward dawn | `kit_night("office_rows")` + `kit_panes` |
| lobby | double-height NE entrance lobby and ground-floor retail along Pańska/NE/W | warm white (`#ffd9a0`) and crisp lobby white (`#eef4fa`) | dusk to dawn | `kit_lobby`, `kit_shop_band` |
| crown | bright top office band (Floor 7) and two suspended circular light rings in the inner court | warm white (`#ffe6b5`) / cool white (`#cfe4ff`) | dusk to dawn | `kit_crown_band`, `M_LAMP` court rings (`kit_aviation` not needed at 36 m) |

By day and in rain: the dark teal-grey glass mirrors the sky and neighbouring blocks while the pale grey-bronze spandrel bands catch the low sun in crisp rounded horizontal ribbons; at night the wet Pańska and Miedziana pavements double the bright NE lobby and ground-floor retail glow.

## 8. Detail level and budget

L2, triangle budget 4200 (exception to the L2 ceiling of 3000: a nine-level rounded multi-sided block with stepped terraces, an open inner court, and rooftop plant, F's coordinator plan §27; `BUDGET` entry in `game/tools/check_mesh_quality.gd`, set to measured + 20 % and never raised above 4200), +0 draw calls, no new material.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| tier1 | rounded 7-sided street ring with 6-sided court cutout | ~85 x 74 m, 0 to 12.3 m | outer 7-gon, centre (-2368, 420) | `M_STONE`, `M_PANE` (`office_rows`) | stacked slabs & dark glass (Identity 1, 2, 3) |
| tier2 | rounded 7-sided mid ring, stepped in on NW/N/W | floors 3–4, 12.3 to 20.4 m | inset 5.5 m NW/W, flush NE/E/S | `M_STONE`, `M_PANE` (`office_rows`) | cascading terraces (Identity 4) |
| tier3 | rounded 7-sided transition ring | floor 5, 20.4 to 24.4 m | inset 2.5 m NE, 3–4 m NW/W | `M_STONE`, `M_PANE` (`office_rows`) | cascading terraces (Identity 4) |
| tier4 | rounded 7-sided upper ring | floors 6–7, 24.4 to 32.8 m | inset on NW/N/NE, flush E/S/SW | `M_STONE`, `M_PANE` (`office_rows`) | upper volume & lit top floor (Identity 4) |
| bands | pale grey-bronze spandrel bands with rounded corners | 0.65 m tall per floor group | all outer tiers | `M_STONE` `#a5afb2` | layered rounded bands (Identity 1) |
| ground | recessed glazed retail, double-height NE lobby, W & S passages | 0 to 4.4 m (NE lobby to 8.3 m) | perimeter & passages | `M_PAVILION`, `M_STONE` | retail & passages (Identity 6) |
| court | rounded 6-sided glazed atrium, planted beds, 2 suspended LED rings | ~37 x 31 m, 0 to 32.8 m | centre of the ring | `M_PANE`, `M_STONE`, `M_LAMP` | open inner court (Identity 5) |
| roof | membrane/patio terraces, glass balustrades, plant screen, ducts, chillers, solar | 12.3, 20.4, 24.4, 32.8..36.43 m | roof levels | `M_STONE`, `M_GLASS` | roof & balustrades (section 4) |
