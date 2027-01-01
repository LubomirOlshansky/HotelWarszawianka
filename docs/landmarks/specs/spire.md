# Warsaw Spire & Plac Europejski: spec

Plac Europejski 1, Wola (Ghelamco, 2016), game footprint x `-2743..-2698`, z `171..232` (tower),
site box `-2784.. -2632`, z `54..260` (east side of ul. Towarowa, north side of ul. Łucka; main
entrance faces south-south-west toward Towarowa / Łucka, `refs/spire/streetview/WriVKoastzZ_e8RFtiiFSw_h031.jpg`,
`refs/spire/3.jpg`). Site key `spire` in `game/scripts/landmarks.gd` and
`game/scripts/landmarks/skyline.gd` (`_spire`, `_spire_fins`, `_spire_crown`, `_spire_columns`,
`_spire_canopy`, `_spire_wing`, `_spire_wing_canopy`, `_spire_plaza`, `_spire_water`), with moving
lights and fountain jets in `game/scripts/spire_motion.gd` (`spire_ticker.gdshader`,
`fountain_jets.gd`). Rebuilt 2026-12-19 from Google 3D Tiles (`refs/spire_area/3dtiles/`,
`refs/spire/3dtiles/`), orthophoto (`refs/spire/ortho.jpg`), Wikimedia Commons (`refs/spire/1.jpg`–`4.jpg`),
F's crown photos (`IMG_7351.jpg`, `IMG_7352.webp`), and Street View panos around all sides.

## 1. Identity

The Warsaw Spire (Plac Europejski 1, 2016): a 180 m concave-flaring glass tower (220 m with its two
masts) flanked by two 55 m curved glass office wings — Spire B (east) and Spire C (north-west) —
opening north onto landscaped Plac Europejski. What makes a passer-by name it at once:

1. **The concave flaring shaft & rotated egg plan**: slim above the lobby, sides flaring out to full width at 180 m, long axis rotated ~26° east of north (NNE–SSW).
2. **The SSW mirrored entrance canopy**: a sculptural swept-wing polished steel bow (~13 m at the glass flaring to ~26 m at sharp upswept tips, ~15 m reach) on angled V chrome steel columns over a curved glass entrance vestibule at the south-south-west beak facing Towarowa/Łucka — with **no canopy** on the north plaza end.
3. **The Λ steel columns & open saddle crown**: pairs of polished steel columns round the set-back lobby, and an open steel ring rising to horns over a two-tier pale ribbed roof drum and two aviation masts.
4. **Spire B and Spire C**: dark blue-steel curved glass wings over recessed chrome-column ground floors with plaza glass canopies, a pale stone top storey and thin white projecting roof eave.
5. **Plac Europejski**: continuous pale grey-beige granite slab paving across the forecourt and plaza, cut by low sinuous clipped-shrub beds, dark-granite wave ribbons, three kerbed fountain pools with planted islands, pebble water channel, curved and red benches, the white pitched-roof glass pavilion, the big round grass mound, tree rows, and the north-east round green garden.

## 2. Massing

World plan (x east, z south). Tower outline x `-2743.3..-2698.5`, z `171.1..232.1`, centre
`(-2721.3, 201.9)`, long axis rotated 26.4° E of N (`+axis` NNE toward Plac Europejski, `-axis` SSW
toward Towarowa/Łucka forecourt).

3D check: refs/europejski/3dtiles/europejski_top.png 2027-01-01; the tower, the two curved wings, the tent pavilion and the round garden agree.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Warsaw Spire shaft & lobby (-2721, 202) | 45 x 61 m egg outline rotated ~26 deg E of N, h 180 m, crown part h 190 m | concave flaring vase tower, recessed glass lobby on Λ chrome columns, open saddle crown to ~198 m, two-tier ribbed drum | match |
| Masts at (-2721, 185) and (-2709, 189) | two 2 x 2 m OSM parts, mh 190 m, h 220 m | two slim white-and-red aviation masts rising from the roof drum to 220 m | match |
| SSW entrance canopy & vestibule | not mapped | swept-wing mirrored steel bow (~26 x 15 m, tips to 17.8 m) on V chrome columns over 1-storey curved glass vestibule at SSW beak; north end has no canopy | fixed: moved canopy from north end to SSW (-axis) with vestibule and bollards; NNE fin runs down to 10 m |
| Spire B (-2672, 195) | 48-corner east crescent, h 55.0 m | 55 m curved blue glass wing, recessed chrome-column ground floor + plaza glass canopy, pale top storey, white eave, dark deck + plant screen | fixed: added recessed chrome columns, plaza glass canopy and darker roof deck |
| Spire C (-2740, 153) | 48-corner NW crescent, h 55.0 m | 55 m curved blue glass wing matching Spire B | fixed: added recessed chrome columns, plaza glass canopy and darker roof deck |
| Plac Europejski white glass pavilion (-2685.5, 106.5) | not mapped (covered by OSM construction surface) | 18.5 x 11.5 m rotated (~44 deg) glazed pavilion with white shallow-pitched overhanging roof (~5.5 m) | fixed: added glazed pavilion with white gable canopy and collider |
| Plac Europejski round mound (-2701.5, 117.5) & NE round garden (-2651, 70) | not mapped (OSM construction patches) | r 8.5 m granite-kerbed grass mound SW of pavilion; r 10 m kerbed circular tree garden in a circular granite walk at NE end | fixed: added terrain-draped paving over construction patches, kerbed mound and NE round garden |
| East office neighbour (-2627, 193) | 38-corner curved office, h 50.5 m | curved glass office with green roof terrace east of Spire B | not ours: neighbouring office block outside site zone, dressed by map_builder |
| Bar a Boo (-2644, 146) | 39-corner pavilion, h 4.3 m | perforated white organic restaurant pavilion NE of Spire B | not ours: separate mapped building outside spire zone, paving wraps cleanly up to its front |
| The Bridge (-2761, 91) & Bellona (-2779, 122) | 174 m tower & 20.8 m historic block | modern skyscraper and 1950s office NW of Spire C | not ours: separate landmark sites (`bridge` and `bellona`), kept clear of paving and beds |
| Kamienica Gawłowiczów (-2714, 68) & courtyard sheds (-2718, 84; -2701, 80) | 17.5 m tenement and 4.3 m rear sheds | older tenement row framing the north edge of Plac Europejski | not ours: separate buildings north of the plaza tree row, untouched |

## 3. Facade, base to top

- **Tower lobby** (0–10 m): set-back dark glass (`#2c4656`, `M_PAVILION + 0.5`) behind ~18 Λ pairs of polished chrome steel columns (`M_STEEL`). At the SSW beak: curved 1-storey glass entrance vestibule (6.4 m) with revolving door portals and 5 silver bollards beneath the mirrored steel canopy (10.5–17.8 m) with cool-lit soffit panels.
- **Tower shaft** (10–180 m): concave-flaring dark blue-grey mirror glass (`#2f4562`, `M_SKIN + S_MIRROR`), glass fins on both narrow ends (SSW from 19 m over canopy to 196 m; NNE from 10 m to 196 m), LED ticker band 148–165.5 m (`spire_motion.gd`).
- **Spire B & C** (0–58.2 m): double-height dark blue lobby glass (`#28404e`, 0–7 m), 0.9 m chrome columns at 7 m intervals and a steel ledge under the mirror curtain wall (`#355679`, 7–51 m). B has four revolving drums under its plaza canopy and two pale 4.5 × 3.6 m south shutters with red discs; pale stone finned top storey (`#c4b69c`, 51–55 m, `S_FINS`); 1 m projecting white eave (`#dfe4e7`, 55–55.45 m); ribbed roof plant screen (55.45–58.2 m).
- **White glass pavilion**: granite plinth (0.25 m), cool-lit glazed walls (0.25–4.1 m) framed by crisp white steel posts, white overhanging fascia and shallow-pitched gable roof (4.1–5.45 m).

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south-south-west | ul. Łucka & ul. Towarowa forecourt | 0 | refs/spire/streetview/WriVKoastzZ_e8RFtiiFSw_h031.jpg, refs/spire/streetview/WriVKoastzZ_e8RFtiiFSw_h071.jpg, refs/spire_north/streetview/efkRyOR-RMn-5p9wvwJWTg_h000.jpg, refs/spire/1.jpg, refs/spire/3.jpg | yes | wide granite forecourt, black bollards, swept-wing mirrored steel canopy on V chrome columns over curved glass entrance vestibule, fin starting above canopy, Spire B and C flanking |
| west | ul. Towarowa | 270 | refs/spire_area/streetview/phgXMDNP5bkFbuT6xQe2nQ_h000.jpg, refs/spire_area/streetview/phgXMDNP5bkFbuT6xQe2nQ_h090.jpg, refs/spire_area/streetview/phgXMDNP5bkFbuT6xQe2nQ_h180.jpg | yes | pale granite promenade, sinuous clipped dark-green shrub beds hugging tower and Spire C, Λ chrome lobby columns, SSW canopy projecting to the right, street trees along Towarowa |
| north | Plac Europejski | 180 | refs/spire_south/streetview/CAoSFkNJSE0wb2dLRUlDQWdJQzZ3OE9iYlE._h090.jpg, refs/spire_area/streetview/b2YgpvCahELf0S-XBr8wiw_h000.jpg, refs/spire/2.jpg | yes | tower NNE end with NO canopy, vertical fin down to 10 m, Λ lobby columns, low shrub beds, kerbed fountain pools with islands and jets, curved bench, trees, white pavilion, round grass mound and NE round garden |
| east | passage between Tower & Spire B | 90 | refs/spire/streetview/fW_5LJhjJ3niQpHdZl3RDw_h268.jpg, refs/spire/streetview/fW_5LJhjJ3niQpHdZl3RDw_h308.jpg, refs/spire_plaza/streetview/Ox0rdEGsur-okOz89WE_LQ_h000.jpg, refs/spire_plaza/streetview/Ox0rdEGsur-okOz89WE_LQ_h180.jpg | yes | pale granite passage, sinuous low clipped shrub beds along tower base, pebble water channel, Spire B recessed chrome columns and cantilevered glass entrance canopy |

## 4. Roof

- **Tower**: flat gravel walk at 180 m (`#b9c4cc`) inside the open steel saddle crown (186 m at wide sides, horns to 198 m), two-tier pale ribbed drum (`#d9dcdc`, 187 m & 191 m, `S_FINS`), two plant boxes, two 40 m red-and-white masts to 220 m with red aviation lamps (verified from `IMG_7351.jpg`, `spire_top.png`, `ortho.jpg`).
- **Spire B & C**: darker grey membrane deck (`#788087`) inside the thin white eave (`#dfe4e7`), recessed pale ribbed mechanical screen to 58.2 m (`spire_area_top.png`).
- **White glass pavilion**: shallow-pitched white gable canopy (`#eceee9`) to 5.45 m.

## 5. Colour and material

All static geometry merges into the city's single shared building mesh (+0 draw calls).

| Part | Colour | Material code |
| --- | --- | --- |
| Tower shaft | `#2f4562` | `M_SKIN + S_MIRROR` |
| Tower lobby, vestibule, pavilion glazing | `#2c4656` | `M_PAVILION + 0.5` |
| Columns, canopy skins, wing columns | `#c3ccd3` / `#d3dde4` / `#8e9aa3` | `M_STEEL` (`M_GOLD + 0.5`) |
| Canopy underside glow strip | `#7ca2bd` | `M_PAVILION + 0.5` |
| Canopy rim, wing eave, pavilion roof | `#f0f3f4`, `#dfe4e7`, `#eceee9` | `M_STONE` |
| Fins | `#9fbfd8` glass, `#c3ccd3` steel edge | `M_PAVILION + 0.5`, `M_STONE` |
| Spire B & C shaft / top / deck | `#355679` / `#c4b69c` / `#788087` | `M_SKIN + S_MIRROR`, `M_SKIN + S_FINS`, `M_STONE` |
| Granite paving / dark wave ribbons / kerbs | `#cfcdc6` / `#8d8b85` / `#a2a09a` | `M_STONE` |
| Pool water / pebble channel | `#4f8498` / `#6f8f95` | `M_STONE` |
| Shrubs / lawn mounds / locusts / cypresses | `#3d612d` / `#5d8139` / `#8daa48` / `#5f7f36` | `M_STONE` |
| Red benches / black bollards | `PAL_SIGNAL_RED` / `PAL_IRON` | `M_STONE` |
| Ticker & night lines / fountain jets | shader | `spire_ticker.gdshader`, `fountain_jets.gd` (+2 existing draw calls) |

## 6. Ground

Continuous terrain-draped pale grey-beige granite slab paving (`#cfcdc6`, vertices sampled every ≤20 m at `terrain_height + 0.155 m` so it hugs the 0.7 m plaza slope cleanly above OSM `construction` patches and below streets) fills the SSW forecourt (out to Towarowa and Łucka kerbs), west promenade, east passage, central fountain plaza, north Plac Europejski, and north-east round garden apron without touching or blocking any road. Layered onto it, each grounded to its own terrain sample: sinuous darker granite wave ribbons (`+0.185 m`), low clipped dark-green shrub beds around the tower and plaza, terrain-draped turquoise-blue water pools (`+0.185 m`, central fountain basin `+0.22 m`) and pebble channel (`+0.19 m`) inside terrain-following granite kerbs (with colliders), three planted pool islands, curved granite pool bench, seven red benches, 17 black street-edge bollards, 5 silver entrance bollards, bike stands, rows of honey locusts and 5 swamp cypresses, the big round granite-kerbed grass mound (`r 8.5 m`, with collider), the white glass pavilion (with collider), and the north-east round green garden (`r 9.8 m` kerbed lawn and tree ring, with collider). Flat paving has no collider so street traffic is never blocked.

The east service lane has a lit stone arch at its upper end, with glass-topped sand-coloured
walls and a planted eastern strip. The paired southern shutter spurs end at their existing
building line. The fixed beds by the wings use rust foliage (#a5562f), with the two bicycles
in the existing southwest rack pocket.

## 7. Night and hours

Night check: refs/spire/4.jpg 2026-12-19 (dusk silhouette) and F's night photos IMG_7975-7979 2026-11-14 (blue slab & mullion lines, fin lines, pink roof rim, violet drum ring, bright LED ticker, lit lobby and jets).
Family: office tower, edge and crown
Profile: skin (mirror glass shaft with shader office lights; spire_motion.gd adds the night lines and scrolling LED band)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | tower lobby, SSW entrance vestibule, canopy soffit strip, Spire B/C ground floors & canopies, white glass pavilion | cool blue-white (`#2c4656`, `#7ca2bd`) | dusk to dawn | `M_PAVILION + 0.5` |
| edges | every 3.8 m slab edge from 25 m, vertical mullions every 5 m, NNE fin from 10 m and SSW fin from 19 m | cyan (`#4cd9ff`) and deep blue (`#146bff`) | dusk to dawn | `spire_motion.gd` (`MODE_LINE`) |
| crown | roof rim 179–179.7 m and ribbed drum ring 185.6–186.6 m | pink-red (`#ff4073`) and violet (`#8c59ff`) | dusk to dawn | `spire_motion.gd` (`MODE_LINE`) |
| screen | upper shaft LED ticker band 148–165.5 m (GeoBent + KOCHAM WARSZAWĘ) | navy, orange, white, violet, cyan | dusk to dawn (dim LEDs by day) | `spire_motion.gd` (`spire_ticker.gdshader`) |
| aviation | two 220 m mast tips and crown rim dusk loop | steady red (`DUSK_RED`) | dusk to dawn | `_red_lamp` / `_aviation` |

By day and in rain: at golden hour the west face and mirrored SSW canopy catch warm sky reflections while the concave glass mirrors the sky; at night and in rain the wet pale granite forecourt and plaza pools reflect the cool lobby, glowing canopy underside, fountain jets and cyan/pink tower lines.

## 8. Detail level and budget

L3. Mesh budget 12,900 triangles, an exception for the tower, both crescent wings, full plaza
and service approach in one site. The new faces use the site's existing material and light codes.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| lobby | set-back egg prism | 29 x 40 x 10 m | (-2721.3, 201.9) | `M_PAVILION + 0.5` | cool-lit recessed lobby |
| shaft | 14 lofted concave rings | 45 x 61 x 170 m | (-2721.3, 201.9) | `M_SKIN + S_MIRROR` | concave flaring glass shaft |
| crown | two-sided saddle ring & two-tier ribbed drum | 45 x 61 x 6–18 m | roof 180–198 m | `M_SKIN + S_FRAME`, `S_FINS`, `M_STONE` | open steel crown & drum |
| fins | two lofted glass blades | 1.6 x 0.6 x 177–186 m | SSW (19–196 m) & NNE (10–196 m) | `M_PAVILION + 0.5`, `M_STONE` | vertical glass fins |
| columns | ~18 Λ pairs of leaning beams | 0.75 x 10 m | perimeter of lobby | `M_STEEL` | polished steel Λ columns |
| canopy | swept-wing bow + cool soffit + 4 V legs + glass vestibule | 26 x 15 x 7.3 m; vestibule 15 x 6 x 6.4 m | SSW beak (-axis), 0–17.8 m | `M_STEEL`, `M_PAVILION + 0.5`, `M_STONE` | mirrored entrance canopy & doors |
| masts | two striped aviation posts | 1 x 1 x 40 m | (-2721, 185), (-2709, 189) | `M_STONE`, `M_LAMP` | 220 m red/white masts |
| wings | two 55 m crescents with 7 m ground floors, chrome columns and glazed canopies | 50 x 67 x 58 m, 46 x 70 x 58 m | Spire B (-2672, 195), Spire C (-2740, 153) | `M_SKIN + S_MIRROR`, `S_FINS`, `M_STEEL`, `M_PAVILION + 0.5` | Spire B and Spire C |
| paving | terrain-draped granite grid & dark wave ribbons | ~145 x 198 m | Plac Europejski & forecourt | `M_STONE` | pale granite ground with no grey voids |
| pools | 3 draped water pools, raised basin, pebble channel, terrain kerbs, 3 islands | 24 x 18 m big pool, 35 m channel | (-2694, 150), (-2686, 198) | `M_STONE` | fountain pools & pebble channel |
| beds | ~25 sinuous clipped dark-green shrub beds | 4–12 m organic mounds, 0.9 m high | tower flanks, west promenade, plaza | `M_STONE` | clipped shrub planting beds |
| pavilion | rotated glazed pavilion with white gable canopy | 18.5 x 11.5 x 5.45 m | (-2685.5, 106.5) | `M_PAVILION + 0.5`, `M_STONE` | white glass plaza pavilion |
| round_mound | circular granite-kerbed grass mound | r 8.5 m, h 1.42 m | (-2701.5, 117.5) | `M_STONE` | round plaza lawn mound |
| round_garden | circular granite-kerbed tree garden & ring walk | r 9.8 m kerb, r 13.5 m walk | (-2651.0, 70.0) | `M_STONE` | north-east round green garden |
| furniture | 17 black bollards, 5 silver bollards, 4 bike hoops, curved bench, 7 red benches | 0.5–14 m | street edges & plaza | `M_STONE` | plaza & forecourt street furniture |
| trees | honey locusts & 5 slim swamp cypresses | 6.8–11 m | plaza beds, north row, Towarowa, round garden | `M_STONE` | plaza trees & cypresses |
