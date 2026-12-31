# Shopfronts and ground floors

One set of ground floors for the views from behind the car and from inside it. Code: `game/scripts/ground_kit.gd` (the rows)
and `game/scripts/shop_dress.gd` (goods, signs, night). Words, colours and trades: `game/data/shopfronts.json`.

## Why

From above, a ground floor is a stripe. From behind a car it is half of the picture, and ordinary streets showed flat dark
rectangles, no doors, empty sign boxes, and signs flat on the wall that the driver sees edge-on. What did look good (Hotel
Warszawa's entrance, the Koszyki race street) had three things in common: deep openings, things that stand out over the
pavement, and big clear colours. The kit is built from those three, in this order of worth:

1. depth: openings 0.3 to 0.5 m deep, shop doors set back further, arched gates you can see into;
2. things over the pavement: awnings, canopies, and a hanging craft sign (pretzel, boot, cup, scissors) that reads both ways;
3. colour in large blocks: wall, painted shopfront, awning;
4. at night, a lit window with dark goods standing in it.

Bars thinner than 6 cm are left out: they only flicker at 600 x 270.

## The kinds

| `kit` | Real houses | What makes it that kind |
|---|---|---|
| `kamienica` | tenements 1880-1914 | jointed piers, granite plinth, painted timber shopfronts, arched gate, panelled house door |
| `kamienica` with `at` | the same, and most of Nowy Świat | a plain wall with separate openings at measured places, flat, segment or arched heads |
| `mdm` | 1950-55 | sandstone piers with capitals, tall deep openings, bronze grid, letters on granite panels; `"arcade": true` |
| `pawilon` | low retail 1958-75 | one glass strip, thin roof slab, a coloured band for each shop; `"slab": false` under someone else's roof |
| `interwar` | functionalist, 1928-39 | one polished dark slab, display glass that turns in to the door, thin canopy, ribbed door surround |
| `blok` | slab and panel blocks, 1960-85 | low, steps with a rail, light boxes, grilles and shutters, a mosaic by the stairwell door |
| `biuro` | offices and flats from 1995 | full-height glass with dark fins, a stone portal with a revolving door and a lit lobby |

`kit_ground_kind(year, floors, use)` names the kind for a house. A kind is chosen by what the house is. Don't mix kinds in one house, and don't use one as decoration on another.

## Calling it

```gdscript
const GroundKit := preload("res://scripts/ground_kit.gd")

kit_front_out(a, b, out)            # a = the left end as seen from the street, so u grows to the right
var kit := GroundKit.on(self)       # shares the mesh, the picking grid and the wall list; one for each front
var units: Array[Dictionary] = kit.kit_ground_units(width, spec)
var records: Array[Dictionary] = kit.kit_ground_row(0.0, width, bottom, top, levels, spec.merged({"units": units}, true))
```

- `bottom` lies under the ground, `top` is the first floor's line. The row is the whole wall between them, so leave that wall out.
- `levels` holds the pavement's height for each unit. Doors and windows stand on their own level; signs and the wall's top keep one line.
- The records tell where each opening is: `u`, `kind`, `threshold`, `sill`, `head`, `clear_head` (a door has at least 2.05 m).
- `spec`: `{"kit", "units", "stone", "plinth", "frame", "seed"}`. Units: `{"k": shop | door | gate | window | blank | garage, "w", "trade",
  "name", "sign", "blade", "awning", "paint", "ink", "number"}`. Without `units` the row is dealt from `seed`. The same spec gives the same mesh.
- Measured houses give each unit its centre `at` (metres from the left party wall) and may add `head`, `courses`, `white_frames`,
  `signs` (`over` or `blade`), `awnings` (`span`, `color`, `text`, `short`), and for a unit `band`, `neon`, `poster`, `closed`, `garland`.

## Rules

- No node, light, material or draw call of its own: all goes into the shared building mesh.
- No `load()` or file reads after the script has loaded, because rows are also built on a worker thread.
- Neighbours never share a paint, an awning colour or a sign style. Give each house its own seed.
- Names are plain Polish words or our own jokes, never a real shop.
- Don't use `kit_paving_spill` for shop light: it paints an opaque dark patch on pale pavement.

Names are fitted to their board: a word without Polish accents or tails uses the full height, and letters may be a third
wider than tall because a wall is seen at an angle from the car. A measured house gives a board up to 0.7 m,
and an awning's valance is as deep as 2.1 m of headroom allows (up to 0.46 m). `bulbs: true` on a measured opening strings warm bulbs
round it; `garland: COLOUR` is a balloon arch in two shades, or greenery when the colour is a green. A sign's `over: [from, to]` is its width; two equal numbers mark only the middle.

## Cost and check

Triangles for 20 m with goods and signs: `kamienica` 810 to 1,350, `mdm` up to 1,320, `interwar` about 980, `blok` 840, `pawilon` 800,
`biuro` 800; a measured plain-wall house up to 26 m wide 330 to 1,160. On Mokotowska at Low from behind the car, 120 m of fronts stood before
the present houses took the frame from 296,600 to 302,600 triangles and left it at 68 draw calls (31 December 2026, cloud run).
A phone's frame time has not been measured.

`check_fronts.gd` builds 40 rows (every kind, three seeds, flat and on 8 %) through `ground_row_probe.gd`; `-- --kit` runs only those, in about
15 seconds. A new trade is one row in shopfronts.json plus, if it needs them, its goods and its hanging sign in shop_dress.gd.
