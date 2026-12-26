# Cepelia and Zodiak (the pavilions by the Palace): spec

Site keys `cepelia` and `zodiak` in `game/scripts/landmarks.gd` (`_build_cepelia`, `_build_zodiak`,
helpers `_pav_frame`, `_ubox`, `_urect`, `_usign`). Rebuilt 2026-11-08 from F's photo set
(`warsaw-needed-photos/pkin-surroundings`, folders S3-cepelia and E1-zodiak; shared copy in the
project files under `pkin-surroundings/photos/`). Photos are references only and never shipped.

## 1. Identity

Two low modernist pavilions on the Palace's edge. **Cepelia** (Marszałkowska 99/101, 1960s,
now the bookshop, ours EMPIRYK): a long two-storey box on a granite plinth, its upper storey a
ribbon of dark teal glass between ribbed silver bands, the ground floor set back, a white stair
core with fins at the south end and a teal mosaic on the parking side. **Zodiak** (Pasaż Wiecha,
Skwer Janusza Grabiańskiego, game −799, 279): a white-framed glass pavilion with a green roof terrace, a slatted pergola and its name
in cool white neon, facing the square to the west.

## 2. Massing

| Volume | Plan | Heights | Source |
| --- | --- | --- | --- |
| Cepelia plinth | outline grown 0.6 m, two steps | 0 to 0.45 m | photos |
| Cepelia ground floor | outline set back 1.6 m | 0.45 to 3.6 m | photos |
| Cepelia upper storey | the outline | 3.6 to 8.0 m (band 4.9, glass to 7.1) | photos, OSM h 8 |
| Cepelia stair core | 5.5 m at the south end | 0 to 8.6 m | photos |
| Zodiak ground glass | the outline | 0 to 3.4 m | photos |
| Zodiak slab | outline, proud at the front | 3.4 to 4.2 m | photos |
| Zodiak glass room | set back 3.2 m from the front | 4.2 to 7.1 m | photos |

3D check: refs/cepelia/3dtiles/cepelia_top.png 2026-12-01 (the top and orbit views and F's aerial photos were read on the Mac on 2026-12-01 per the build commits; this table is from tools/massing_parts.py and the code of PR #1264. game/map/lod2.bin was not present when it was written, so LoD2 roof levels are not measured here).

3D check: refs/p1_marsz/3dtiles/p1_marsz_top.png, p1_marsz_h000.png and refs/p1_block/3dtiles/p1_block_h045.png 2026-12-26 (Zodiak roof, checked against the GUGiK dt_pawilony orthophoto).

The Cepelia rows follow the 2026-12-01 remodel (F's dusk photo of the reopened pavilion, PR #1264,
centre.gd `_build_cepelia`): one long box, no stair core, the floor flush with the square's paving
(CEP_PLINTH 0.26 m, no steps); where the table above says steps or a core, the rows below win.
Zodiak's roof was refit on 2026-12-26.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Cepelia box | part at -846, 561: h 8.0 m (OSM tag only), 20 corners, 33 x 18 m, 571 m2 | one long two-storey box, the upper storey overhanging a glazed ground floor | fixed: ground floor set back 1.6 m to 3.6 m, silver band to 5.4 m, glass to 7.75 m, fascia to 8.0 m (the map's 8.0 m) |
| Cepelia plinth and core | part at -844, 561: h 3.5 m (OSM tag only), 32 corners, 29 x 17 m, 406 m2 | no steps and no stair core in the reopened pavilion; the paving runs to the glass | fixed: the plinth steps and the core dropped, floor at 0.26 m over the ground (the older rows above are out of date) |
| Zodiak | Zodiak at -799, 279: h 7.6 m (OSM tag only), 10 corners, 30 x 11 m, 317 m2 | a white-framed glass pavilion with a terrace and a glass room on the roof | match: ground glass 3.4 m, slab to 4.2 m, glass room to 7.1 m |
| Zodiak roof edge, glazing and plant | No separate roof fittings | Thin pale surround, a darker deck with a repeating blue-grey field, pale plant at the north end | fixed: pale upstand around the upper room, four low rooflights and a northern equipment box |
| square and passage | not a building part (SQ_RING, `_build_square`) | the paved square, lawn island and tree beds beside the pavilion | not ours: a ground site (the Empik square), not a volume of these pavilions |

## 3. Facade, base to top

Cepelia: granite steps, a dark recessed shop front with mullions every 2.4 m, a soffit, the
ribbed silver band, the teal glass ribbon (mullions every 1.6 m), a ribbed fascia. Zodiak:
floor-to-ceiling glass in a white frame (mullions every 1.7 m), a white slab edge, a glass rail
and grass strip on the west terrace, the set-back glass room, and a light roof edge. The roof
refit uses overhead references. The square-level photo is an oblique glimpse of the ground-floor
glass. The earlier street set named above was unavailable for a new side-by-side here.

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| Zodiak square side | Skwer Janusza Grabiańskiego | 270 | refs/ch_c/street/map_530208727990625.jpg | yes | The white-framed glazing and pale slab edge at the square corner |
| Zodiak north and south ends | Passage and Widok 26 return | 0 | none (the local street shots miss the short elevations) | no | The roof outline and set-back room read in plan |
| Zodiak rear | Inner block | 90 | none (screened by adjoining buildings) | no | The narrow deck behind the glass room |

## 4. Roof

Both flat. Cepelia's grey roof sits behind the fascia. Zodiak has a pale parapet around
the grey upper deck, with four blue-grey rooflights and a pale plant cabinet to the north.
Its white pergola (a beam and slats about every 0.8 m) covers the planted west terrace.

## 5. Colour and material

Cepelia: glass #3f5866 and frames #33383d (M_PAVILION, lit at night), silver #c3c7cb, ribs
#a9aeb3, edges #e8e8e4, roof #80858a, core #e7e3da, granite #b9b6ae, mosaic #2b7a86.
Zodiak: white frame, concrete slab, glass #5f7782 (M_PAVILION), rail, grass, felt #747779,
and steel-blue glazing (M_GLASS_ROOF).

## 6. Ground and night

Both shop floors glow at night (M_PAVILION). Signs: EMPIRYK in white on Cepelia's north end
and east front (parody of the bookshop chain); ZODIAK in cool white over Zodiak's terrace,
facing the square.

## Night and hours

Night check: refs/cepelia/night/ (F's dusk photo of the reopened pavilion, 2026-12-01; file name not recorded here) 2026-12-01

Family: screens and shop glass, neon and letters

Profile: retail_podium

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Cepelia's glazed ground floor and the upper glass storey, lantern downlights in the overhang; Zodiak's lower and upper glass | warm (#ffd89a downlights), shop light behind the glass | shop hours to late | M_PAVILION lit glass |
| letters | EMPIRYK (parody) in warm bulb letters on posts on Cepelia's roof edge; ZODIAK in cool white neon over the terrace | warm (1.0, 0.9, 0.7); cool white | all night | neon atlas (LandmarkSigns) |

By day and in rain: the ribbed silver bands and Zodiak's pale roof edge catch the sun. The wet square mirrors the lit glass and the letters. Zodiak's upper deck and plant remain dark at night.

## 7. Detail level and budget

L1, triangle budget 1100 for Cepelia (built 970) and 1467 for Zodiak (built 1222 on 2026-12-26), in
`game/tools/check_mesh_quality.gd`.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| cep_plinth | two prisms | outline +0.6 m, 0.45 m | the outline | M_STONE #b9b6ae | granite steps |
| cep_shop | prism and mullions | outline -1.6 m, 3.15 m | ground floor | M_PAVILION #3f5866 | recessed glazing |
| cep_mosaic | box | 7 m x 2.6 m | west front | M_STONE #2b7a86 | teal mosaic |
| cep_core | box and fins | 5.5 m x 8.6 m | south end | M_STONE #e7e3da | stair core |
| cep_band | box | outline, 1.3 m | 3.6-4.9 m | M_STONE #c3c7cb | ribbed silver band |
| cep_ribbon | prism and mullions | outline, 2.2 m | 4.9-7.1 m | M_PAVILION #3f5866 | glass ribbon |
| cep_fascia | box | outline, 0.9 m | 7.1-8.0 m | M_STONE #a9aeb3 | ribbed fascia |
| cep_signs | 2 neon words | 1.2 m letters | north end, east front | sign | EMPIRYK |
| zod_glass | prism and mullions | outline, 3.4 m | ground floor | M_PAVILION #5f7782 | glass front |
| zod_slab | box | outline, 0.8 m | 3.4-4.2 m | M_STONE white | slab edge |
| zod_terrace | strip and rail | 3.2 m deep | front of the roof | M_STONE green, glass | roof terrace |
| zod_room | prism | set back 3.2 m | 4.2-7.1 m | M_PAVILION | glass room |
| zod_pergola | beam and slats | 0.8 m pitch | over the terrace | M_STONE white | pergola |
| zod_roof | flat deck, `kit_roof_parapet_ring` and rooflights | 0.28 m upstand, 0.34 m high lights | over the set-back room | M_STONE and M_GLASS_ROOF | grey deck under the white rim |
| zod_plant | equipment cabinet | 2.5 × 2.45 × 0.70 m | northern part of the upper deck | M_STONE and aluminium colour | roof service equipment |
| zod_sign | neon word | 1.0 m letters | back of the terrace | sign | ZODIAK |
