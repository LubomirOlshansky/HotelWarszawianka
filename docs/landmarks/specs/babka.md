# Babka Tower (Rondo Zgrupowania AK "Radosław"): spec

Site key `babka` (`_babka`, `_babka_block`, `_babka_office`, `_babka_flats` in `game/scripts/landmarks/skyline.gd`). Version 3, 2026-11-28 (facade-recipe thread): the block round the tower's foot is now four buildings, as it stands, instead of one grey skin. Reference only, never shipped: the 3D view (tools/tiles3d/render.mjs, 2026-11-28) and Street View stills in the working copy's gitignored `refs/babka/`. F's earlier photos (`refs/_f/`, 2026-11-15) still hold for the tower. Built by the facade recipe (docs/design/facade-kit.md section 9): lean kit parts on the faces the player sees, the tower skin elsewhere.

## 1. Identity

1. The north's tallest flats tower (2000): pale grey stone, small punched windows, and a column of glazed loggias down each long face.
2. At its foot four different buildings in one ring: a grey office front with coffered window panels and a green shop fascia, a cream block of flats with loggias, a white block of flats, and the yard behind.
3. The cable firm's parody name WEKTRA on the top floor and a red mast on the roof.

## 2. Massing (the mapped parts against the 3D view)

The tower: one part, 0 to 96 m, fifteen corners, long faces 28 m. The block: one 60-corner outline, 0 to 34 m, round a yard; its walls are sorted by where they stand: within 16 m of the tower and west of its centre is the office, faces looking west are the cream flats, the rest white flats, faces into the yard keep the skin.

3D check: refs/babka/3dtiles/babka_top.png 2026-11-28, with the eight orbit views and the LoD2 roof levels (`tools/massing_parts.py -2760,-2290,-2650,-2170 --heights`).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| tower | Babka Tower at -2718, -2258, h 96 m (OSM tag), 39 x 29 m | one shaft of 28 storeys, flat top with a mast; LoD2 roofs at 92 to 97 m | match |
| block round the yard | part at -2707, -2219, h 34 m (LoD2), 102 x 67 m | a ring of 10 to 11 storeys round a yard, one height; LoD2 roofs at 35 to 37 m, a 27 m corner of 184 m2 | match |
| two fences of the yard | parts at -2668, -2219 and -2736, -2200, 3 m wide | thin walls by the yard, not buildings | not ours: under 10 m wide, the city draws them |

## 3. Facade, base to top

- **Tower**: S_PUNCHED skin in stone; on each face of 20 m or more three `kit_loggia` stacks (glass rail) per floor; a string course at the block's roof; a 6.4 m crown band; a parapet.
- **Office**: `kit_shop_band` at the pavement, a green fascia ledge, nine floors of `kit_casements` with a coffer trim.
- **Flats**: bays in the rhythm 1.5, 1, 1 every 10.2 m; loggias on the wide bays, casements with a mullion (cream) or bare (white); the two top floors white behind a ledge.
- **Yard faces**: S_PUNCHED skin, no parts.

## 4. Roof

Tower: flat roof, a plant room, four cooling units, the red mast on the plant room. Block: flat roof with a parapet.

## 5. Colour and material

Office #b3b6b5, coffer #878c8f, cream #e3d3ad, white #ecebe5, shop fascia #2f9a4a, tower stone #d9d8d3, mast #c8322b. Materials: M_STONE, M_PANE, M_SKIN S_PUNCHED.

## 6. Ground and night

The roundabout and tram tracks are the map's. Car collision round every part (`_collide`). Night: each pane and each shop bay lights by its own chance (M_PANE); skin faces light as the punched skin does. No lamp, no new material, no draw call, no shader change. The mast's red lamp and the name stay.

## 7. Detail level and budget

L3. 7619 triangles, budget 8000 (check_mesh_quality BUDGET `babka`), set from the plan: four buildings in one site (tower 1900, office 1500, cream flats 2200, white flats 1700, roof 300). The earlier 800 was for two skins. 0 z-fights.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| B1 | prism + skin | 24 x 40 x 96 m | tower part | M_SKIN S_PUNCHED | the tower shaft |
| B2 | kit_loggia stacks | 3 per floor, 3 m wide | tower faces of 20 m or more | glass rail, stone | the glazed loggia columns |
| B3 | kit_shop_band + ledge | 4.6 m tall | office faces at the pavement | M_PANE, #2f9a4a | shops and the green fascia |
| B4 | kit_casements | 9 floors, 3.2 m floor | office faces | frame #b3b6b5, trim #878c8f | the coffered office windows |
| B5 | kit_loggia + kit_casements | unit 10.2 m | cream and white flats faces | #e3d3ad / #ecebe5 | flats with loggias |
| B6 | boxes | plant room, 4 units, mast 12 m | tower roof | M_STONE, #c8322b | roof plant and the red mast |
