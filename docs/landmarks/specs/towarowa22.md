# Towarowa 22: the Wola superblock, built as finished (site `towarowa22`)

F, 2026-11-03: "not a construction site, already built"; 2026-12-24 (translated): find all the new documents and pictures of the houses being built there, look at photos of the site, and make everything look as close to the architects' pictures as possible, the parks included.

**Identity pin.** The block between Towarowa, Pańska, Miedziana and Srebrna on the old Dom Słowa Polskiego printing works, Wola. Game footprint x `-2650..-2270`, z `420..740`. Built by `_build_towarowa22` in `game/scripts/landmarks/towarowa.gd`; people, café tables, benches and lamps by `game/scripts/towarowa22_life.gd`.

**The frame.** Everything stands on the quarter's own street grid: `s` metres from Pańska to Srebrna along (0.3200, 0.9474), `t` metres from Towarowa to Miedziana along (0.9474, -0.3200), from (-2635.5, 470). Towarowa itself runs 9.5 degrees askew to it. The first version (November) stood along Towarowa, so its towers were askew to every real house round them.

## Sources

Reference pictures stay in the gitignored `refs/towarowa22/` and are never shipped. All read 2026-12-24:

- the architects' labelled aerial of the whole block (`masterplan_aerial_labelled.webp`): positions and roofs, measured against the Office House and the houses by Miedziana, which stand and are on the map;
- the newest aerial, November 2026 (`web/w1.jpg`), with the offices on Towarowa, the crowns and the solar roofs as last drawn;
- the developers' street pictures: office tower (`web/afi1.jpg`, `web/b_afiB.jpg`), white tower (`web/m_motA.jpg`, `web/m_motF.jpg`), offices on Towarowa (`web/b_duo1.jpg`), Gutenberga (`web/gut1.jpg`), Wronia (`web/wronia01.jpg` to `05`), hall and park (`web/i_park1.jpg` to `6`, `web/b_dsp1.jpg`, `web/inv_a.jpg`), the house by Miedziana (`web/m7/`);
- photos of what already stands: the Office House and its gallery (`office_house_photo.jpg`, `office_house_pergola.webp`, `web/w4.jpg`), the hall's yellow steel on the site (`web/afi3.jpg`).

Brand rule: no developer's, tower's or bank's name appears on screen. The signs say the address, the printing works' own name and one joke.

## 1. Identity

1. **The row of towers** falling from 150 m at Pańska: glass behind pale sliding slabs, white with four cubes on top, terracotta with a scalloped crown, pale stone with creepers.
2. **Two dark offices on Towarowa** with solar roofs inside a pale and a turquoise screen and a garden terrace at the Srebrna end.
3. **The printing hall's steel**, half yellow and half white, over a garden, and the long pavilion with four glass cones on a green roof.
4. **The park**: a lawn with stone seats, sand paths that wind, a pink and mint playground, a blue canopy, a pond.
5. **The green terraces with six white drums**; the white flats with copper crowns; the beige flats round a court; the Office House with its garden gallery of round openings.

## 2. Massing

3D check: no 3D view, the quarter is a building site there; read instead from the GUGiK outlines of the standing houses and ortho.jpg's date (2025), with the architects' aerial fitted to them, 2026-12-24.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Office tower, s 0..29, t 15..57, and its lower half, s 1..31, t 57..95 | not mapped | building site | fixed: 37 floors on a 9 m lobby (150 m) and 20 floors (85 m), from the published heights |
| White tower, s 43..74, t 50..82 | not mapped | building site | fixed: 31 floors, 116 m and cubes to 125 m |
| Terracotta tower, s 91..116, t 66..99 | not mapped | building site | fixed: 29 floors, 104 m and the crown |
| Stone tower, s 131..154, t 77..103 | not mapped | building site | fixed: 23 floors, 82 m |
| Offices on Towarowa, s 99..160, t 31..56 and s 177..238, t 43..68 | car park at the Srebrna end | building site | fixed: eight floors, three fewer over the last 12 m |
| Terraces with drums, s 91..154, t 126..160 | not mapped | building site | fixed: seven floors |
| White flats by Srebrna, s 173..243, t 84..119 | not mapped | building site | fixed: 13 floors between arms of 5 to 8 |
| Gutenberga, s 171..243, t 150..205 | not mapped | building site | fixed: towers of 16 and 13 floors, wings of 5 and 8 |
| Hall and pavilion, s 72..167, t 178..235 | one closed hall | roofless frame | fixed: open frame at 12 m, pavilion 9.4 m |
| Office House, s 2..70.7, t 118.5..184.4 | one block, 34 m | not built yet in the capture | match: the mapped outline and height, a ledge one floor lower along Pańska |
| Garden gallery, s 44.5..66.7, t 180..219 | block, 7.6 m | not built yet in the capture | fixed: open deck and roof on columns at 4.8 and 9 m |
| Flats round a court, s 173..240, t 229..302 | nine blocks, 17.5 to 30.7 m | not built yet in the capture | match: the mapped outlines and heights |
| The polygonal office block at Pańska and Miedziana | own site | stands | not ours: site `the_form` |

## 3. Facade, base to top

- **Office tower**: glass from floor to floor; slabs 1 m proud, every fifth deeper, each group of floors slid a little; planted edges on the lowest groups; a lit lobby.
- **White tower**: a slot in the middle of every side; glazed bays and open terraces trade places floor by floor over copper undersides.
- **Terracotta and stone towers**: one frame of slabs and uprights with a wide pane in every bay; creepers on the stone one's lowest eight floors.
- **Offices on Towarowa**: a bronze and a grey frame round glass over an open ground floor.
- **Flats**: bands of balcony slabs with panes between; two-storey copper window frames on Gutenberga; beige bands on the house by Miedziana.
- **Office House**: white slab edges and big teal panes, two slatted stair towers in the notches.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | Towarowa | 270 | refs/towarowa22/web/b_duo1.jpg, refs/towarowa22/web/b_afiB.jpg | yes | two dark offices with solar roofs and screens, the towers behind, the office tower's slabs |
| north | Pańska | 180 | refs/towarowa22/web/afi1.jpg, refs/towarowa22/office_house_pergola.webp | yes | lobby and slid slabs of the office tower, Office House glass and white edges |
| east | the park and Miedziana | 90 | refs/towarowa22/web/i_park1.jpg, refs/towarowa22/web/b_dsp1.jpg | yes | the pavilion's long window, cones on its roof, stone seats on the lawn, towers over it |
| south | Srebrna | 0 | refs/towarowa22/web/gut1.jpg, refs/towarowa22/web/w1.jpg | yes | stepped white flats, copper crowns and window frames, green roofs |

## 4. Roof

A garden on both halves of the office tower and in the terracotta crown; a flat cap and dark plant box on the stone tower; solar panels inside screens on the two offices; six drums on the terraces; green roofs with white boxes on the flats; four glass cones on the pavilion; deck, beds and white slatted plant on the Office House.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Slabs and white houses | `#dcdedd`, `#ece9e2` | `M_STONE` |
| Terracotta frame | `#bd6152` | `M_STONE` |
| Stone frame | `#c9c0b2` | `M_STONE` |
| Dark offices | `#4a4540`, `#7d7a73`, turquoise screen `#6fb3b5` | `M_STONE` |
| Copper | `#9a5b45` | `M_STONE` |
| Beige flats | `#ddd2c0` | `M_STONE` |
| Glass | towers `#8fb0c4`, office tower `#5b7482`, Office House `#5f8f9c` | `skin_use(S_DARK, Use.OFFICE)`, `M_PANE` (`kit_panes`) |
| Hall steel | yellow `#e9c21c`, white | `M_STONE` |

All of it merges into the shared building mesh.

## 6. Ground

Pale paving laid along Towarowa, red brick walking streets on the grid (Nowa Wronia and its lanes), lawns, beds, sand paths and the playground as sheets that follow the terrain: a cell is cut again where the ground bends, or the layer below shows through in patches. The trees join the city's own (`map.data["trees3d"]`, from the plan in `TQ_TREES`), so they change with the seasons; `tree_free` keeps the 2023 scan's trees out of the new houses.

## 7. Night and hours

Night check: refs/towarowa22/web/b_afiB.jpg 2026-12-24 (the towers at dusk from Towarowa), with refs/towarowa22/web/wronia01.jpg (drums) and refs/towarowa22/web/inv_a.jpg (round lamps under the hall's steel); pictures by the architects, as nothing but the Office House stands.

Family: office tower, residential grid
Profile: office_rows for the offices, flats_warm for the flats

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | windows of every house | warm in flats, neutral in offices | dusk to midnight, a few late | `kit_panes` after `kit_use` |
| lobby | office tower, white tower, pavilion, gallery café | warm (`#fff0d4`, `#ffe3b4`) | dusk to dawn | `M_PAVILION`, `kit_lobby` |
| crown | six drums and four cones | soft cream (`#e6c79a`) between white slats | dusk to dawn | `M_LAMP` |
| flood | round lamps hung under the hall's steel | warm (`#ffe2ae`) | dusk to dawn | `M_LAMP` |
| letters | TOWAROWA 22 on the office tower, OSTATNI ŻURAW WOLI on the crane | warm neon | all night | `signs` |
| aviation | the four towers | red | all night | `kit_aviation` |

By day and in rain: the low sun lights the slabs' edges and leaves the glass blue; the wet brick of Nowa Wronia takes the cafés' and the pavilion's warm light.

## 8. Detail level and budget

L3 exception, a whole quarter of sixteen buildings and a park, not one building: budget 46500 triangles (44,800 built), +0 draw calls (one shared mesh per sector).

## 9. Parts table

| id | shape | size | position (s, t) | material | feature |
| --- | --- | --- | --- | --- | --- |
| office tower | two glass blocks, 38 floors of slabs, roof gardens | 29 x 42 m, 150 m; 30 x 38 m, 85 m | 0..31, 15..95 | `S_DARK`, `M_STONE` | 1 |
| white tower | slotted square, bays, terraces, four cubes | 31 x 32 m, 125 m | 43..74, 50..82 | `M_STONE`, `M_PANE` | 1 |
| terracotta tower | framed block, wavy crown | 25 x 33 m, 109 m | 91..116, 66..99 | `M_STONE`, `M_PANE` | 1 |
| stone tower | framed block, creepers, flat cap | 23 x 26 m, 91 m | 131..154, 77..103 | `M_STONE`, `M_PANE` | 1 |
| two offices | framed blocks with a terrace, screen, solar panels | 61 x 25 m, 35 m | 99..238, 31..68 | `M_STONE`, `M_PANE` | 2 |
| terraces | block in planted slabs, six drums | 63 x 34 m, 26 m | 91..154, 126..160 | `M_STONE`, `M_LAMP` | 5 |
| flats | stepped volumes in one outline per step | 70 x 35 m, 42 m; 72 x 55 m, 63 m; 67 x 74 m, 31 m | 171..243, 84..302 | `M_STONE`, `M_PANE` | 5 |
| Office House and gallery | glass block with ledge, deck and roof with round openings | 69 x 66 m, 34 m; 22 x 39 m, 9 m | 2..71, 118..219 | `M_STONE`, `M_PANE` | 5 |
| hall and pavilion | steel bars, columns, lamps; long hall with cones and steps | 78 x 41 m, 12 m; 68 x 15 m, 13 m | 72..167, 178..241 | `M_STONE`, `M_LAMP`, `M_PAVILION` | 3 |
| park | lawns, paths, seats, playground, canopy, pond | 93 x 70 m | 73..166, 236..306 | `M_STONE` | 4 |

## Jokes

**Ostatni żuraw Woli**: Wola is the city's crane forest, so the park keeps the last one as a monument, a small gilded tower crane on a plinth. The drone port of the first version is gone: it hid the roof garden, which the pictures show. The info card says the quarter is finished in the game and still being built in the real Warsaw.
