---
name: race-street
description: Draws the streets of an Around Warsaw race for the camera behind the car - real houses known at a glance, ground floors first, built from Street View as rows of data (game/data/street_level), with the race street kit, a low-poly wow and a fixed budget. Use for any house, shop front or pavement on a closed race course, for a new course of the race series, and when a race street looks dull. Not for ordinary city streets (street-fronts) or landmarks (model-from-photos).
---

# A race street from behind the car

F, 2026-12-24: "real places must be recognised", "the ground floors nice", "a balance between detail, our
performance and the pixel look", "the main thing is a wow effect if I put this in a reel".
The city's own streets are built for the same camera but by cheaper means (`docs/design/street-rounds.md`); this skill is for closed race courses, where every house is drawn.

## What this camera sees

11.5 m behind the car, 6.5 m up, looking 17 degrees down, 50 degrees wide. So:

- **The first two storeys on both sides fill the picture.** The ground floor gets half of the work, the next floor a
  quarter. Above the third floor only the rhythm, the colour and the top edge count.
- Walls are seen **aslant, at 60 km/h**: what stands out of the wall (bays, balconies, awnings, blade signs, piers,
  arcades, steps) reads; what is painted flat on it is lost. Give every house one thing that stands out.
- **Far ahead** each house is a colour and a top edge: next-door houses must differ in wall colour as they really do.
- A sign faces along the street or it is not read. Blade signs and awnings beat flat boards.

## The rounds

1. `tools/race_street.py shoot COURSE --name=before`, then `photos COURSE`, then `sheets`. Open **every** sheet of your
   stretch. The photos are the truth: Street View first, 3D Tiles for tops and what trees hide.
2. **Inventory, before any row**: every house on both sides in order, its number, storeys, colours, its ground floor unit by
   unit, and *the one thing a local would name it by*. A side of a house with no clear photo gets one square-on photo
   (`tools/streetview_fetch.py X Z --slug=race_COURSE --headings=H --pitch=8`; the project shares 300 a day).
3. Write the rows (`game/data/street_level/COURSE/STRETCH.json`, format below). `from` and `to` are the ends of the
   city's own wall (`buildings` in `game/map/centrum.json`): left end first, seen from the street.
4. `game/tools/race_house.gd` draws your houses alone in seconds: put each beside its photo and correct it until
   a stranger could match them. Only then `race_street.py shoot --name=round1 --from= --to=` and `sheets`.
5. The `street-critic` agent judges the sheets; fix; once more. Two rounds, then stop.
6. The `race-tester` agent drives it: a front must not stand in the road, hide a turn sign or trap the lens.

## Known at a glance (the test for every house)

- Its **real order of ground-floor openings**, real widths, real kind of shop. A pharmacy is a pharmacy.
- Its **real colours**: sample them from the photo in daylight, not from memory; keep wall, base and trim apart.
- Its **one thing** (the round corner, the green lattice window, the white balconies, the mural) a size too big rather than
  too small.
- **Nothing that isn't there.** No generic cornice, no balcony, no shop the photos don't show. What a building site or a
  parked van hides comes from an older photo or stays plain.
- Shops keep their kind and place with **names of our own** (skill `warsaw-tone`; real brands are in `brand_denylist.json`).
  No people.

## Wow, at our size

- **Depth before detail**: an arcade, a passage with light at its end, glass set back behind piers.
- **Light in the ground floor**: `goods` and a lit room behind every shop's glass, day and night. It is the cheapest life there is.
- **Colour comes from things**: awnings, parasols, signs, scooters, plants, goods. The walls stay the city's own.
- **Something near the lens** every 15 to 20 m: a planter, a lamp, a parasol, a tree. It is what makes speed.
- One hero every 100 m or so (Hala Koszyki's gate) gets a part of its own in `street_parts.gd`.
- Low-poly and flat colours: no textures, no gradients, no thing under 4 cm, no more than five colours a house.

## The data

A house: `street` (words), `from`, `to`, `wall`, `base`, `base_h`, `trim`, `gf` (ground floor height), `h` (to the top of
the wall), `ground`: units left to right `{k, w, ...}`, then the floors, then `signs`.

| Unit `k` | What | Also takes |
| --- | --- | --- |
| `win` `shop` `door` `gate` `garage` `arcade` `wall` | window, shop window, house door, gateway, garage, glass behind columns, plain wall | `open` `foot` `head` (the opening), `fill`, `frame`, `wall`, `pier`, `poster`, `bars` |
| `glass` | an office's or new shop's full-height front | `entry` (m from its middle), `pitch` |
| `passage` | a way through with the yard's light at its end | |
| any | | `arch: true` with `rise`, `stone`; `top`: hood / pediment / round / key; `awning: [colours]`, `reach` |
| `shop` `glass` `arcade` | | `goods`: cafe, clothes, books, plants, bottles, beauty, office, art, food |

House options: `rustic` (stone courses on the piers; true or a colour), `quoins` (colour), `cornice` (m deep), `roof`
`{h, paint, dormers}`. Floors, one look: `floors`, `cols`, `win_w`, `win_h`, `frame`, `heads`, `heads_on`, `bays`, `rails`,
`balconies: [{at, on, w, deep, front, paint}]`, `rustic_up`. Floors that change on the way up: `zones`, each `{n, storey, look}` with
`look` windows (all of the above), `curtain` (`cols`, `rows`, `glass`, `bar`, `fin`), `grid` (`rib`), `long` (`panel`,
`deep`, `front`), `blind`. Signs: `{at, y, w, h, paint, ink, deep, bands, mark, text: [[words, x, y, room, letter]]}`.

`stands`: `[kind, metre, side (-1 left, 1 right), metres past the rail, length, colour]`: terrace, planters, hedge,
railing, pergola, containers, hoarding, lamp, scooters, tree, column, bollard, bins, board.

Offices, 1950s blocks, colonnades (Poznańska): unit `open` draws no ground floor, so an upper front stands on `posts` and a second
row behind it is the real, deep shop front. Zone looks `strips` (tall glass between light piers: `fields` [[middle, width]] or `cols` +
`pier`, `foot`, `cap`, `split`, `glass`) and `pairs` (framed twin windows on a ruled wall: `cols`, `skip`). On a house, in metres along
the wall: `posts` [[x, low, high, r, out, colour, "stone"]], `bows` (round bays), `gable`, `gallery`, `ledges`, `eave`, `ends`, `discs`,
`flags`. Unit `win` with `poster` takes `face` (hair colour). A sign with `blade: true` is square to the wall. Stands `crook` (the old
Warsaw lamp), `tables`, `deck`, `shrubs`. The city's own windows stand up to 0.4 m out of its wall: move `from`/`to` 0.4 m to the street
when they show in your panes.

Hala Koszyki and walls with pictures (Koszykowa): house option `hero: "koszyki"` (the 1908 gate whole, 13.2 m, with `shops`: two of
`{goods, paint}`), `rustic_bands` [[low, high, course]] (stone courses the wall's whole length). Balcony fronts `panels` (bars with a white
panel) and `stone` (balustrade). Unit `garage` with `lamps`: the lit way down. Sign `mark`: portrait, doodles, recline, rubble, limits (a
garage's round signs). Stands `bollards` (a row), `pots`, `heightbars`, `noentry`, `nostop`, `bench`, `bikes`, `umbrellas`, `canopy`.

Things on one house's wall (Wilcza): house option `extras`, a list of `{k, at, y, w, h, deep, paint, ink}` (`at`: its middle along the
wall in m, `y`: its foot): `box` `baywindow` `steps` (`n`) `glassblocks` `lattice` `balustrade` `bow` (round balcony) `rubble` `oriel` (`n`
floors) `loggia` `column` `flag` `ivy` `slats` `cellars` (`n`) `pilaster` `shell` `tiled` (villa roof) `aircon`, and `blade` (`text`, `see`
left/right: a sign across the pavement). Zone look `loggias` (`cols`, `deep`). `level: true`: the foot keeps one height under all windows.
Stands `scaffold` (a house in net), `plane` (old tree, crown above 5 m), `matfence`, `hut`, `rustgate`, `bistro`, `siteoffice`, `drum`.

More `extras` (the hairpin): `block` (a free-standing house's sides, back and hipped roof: `deep`, `up`, `eave`; `ink` the roof),
`swell` (1910 plaster bay over `n` floors), `temple` (pilasters and gable), `rays` (stones round an arch, `w` its opening, `y` its spring),
`oval`, `mirror`, `rings`, `bricks`, `dish`, `ramp` (steps with rails), `ledge` (grass on a terrace) and `wires` (gold lines), both at
`deep` m from the wall line, `bulbs`, `tags`. Sign `mark`: bolonez (car in the sand, sign `deep` 0.5), mural, laurel. Stands `topiary`,
`porch`, `ticketbox`.

Further options (2026-12-24):

- House `masonry`: a list of `{low, high, course, tints, len, fill, gap, out, pad, joint, skip}`, stones laid on the wall round its
  openings (without `len`, one long stone a course).
- `extras` `kos_balcony` (`flowers`), `kos_flowers`, `kos_leaf` (`up`), `kos_panes` (`at_y`, `cols`, `rows`), `kos_lantern`,
  `kos_basket`: Koszykowa's carved balconies, doors and window bars.
- `extras` `carved` (a rich window's stone: `top`, `garland`), `consoles` (under a balcony), `panes` (`rows`, `cols`, `skip`: cheap
  far windows), `revolving` (a drum door), `glasshood` (a glass canopy: `ml`, `mr`).
- Zone look `pairs`: `plain` (no ruled squares), `single` (one window a field).
- `goods` also `dark` (quiet black glass) and `painting` (the same with one lit canvas).
- Stands `lime` (slim street tree), `bush`, `baretree`, `tarp` (a building site's white sheet).

A part that is missing goes into `street_parts.gd` with a line here, never into a house's own code. Add at the end; don't change
what other houses use.

## Budget

- A house: 2,000 to 5,000 triangles, a hero 8,000. A 100 m stretch, both sides: 45,000. `race_house.gd` prints them.
- No new material, light, shadow caster or per-frame script. Pieces are merged by `closed_course_scene.gd`; the
  lap's draw calls (`--closed-race=bot:course:ID`, "the finished piece") may not rise by more than 15.
- Iron bars cost most (12 triangles each): use them on two floors, not on six.

## Traps

- The city's own wall does not stand where the map outline says: many stand 0.25 to 0.75 m **proud** of it, so **measure first**
  (the city's wall against the outline) before you set `from`, `to` or a recess. Depth is faked with darkness.
- The town's trees within 13 m of the road vanish during the race (`closed_course_scene.gd` `TREE_REACH`): a tree the photo
  shows must be one of your `stands`.
- A landmark site (`landmarks.gd`) already draws its house: don't lay a front over it.
- Flat paint on the road in the models' material disappears under the ground: closed_course_scene.gd `_paint` has the right one.
- Google's pictures and the pair sheets stay in `refs/`.
- Later options, all in `street_parts.gd` with a comment each: extras `kos_balusters`, `kos_rails`, `kos_patch`, `kos_mirror`, `picture`;
  stands `oldplane` (an old leaning street tree, `lean`) and `yardfence`; `pairs` with `gone`, `flat_from` and `single`; `panes` with `sills`.
- A wall that faces north stands in blue shade all day here and turns grey: paint it one step warmer than the photo's sample, and give
  it extras `surrounds` (stone frames round `cols` by `rows` windows) and `masonry` with a low `fill` (some slabs a tone off).
- A wide 1930s window: `lights` 3 in its zone (uprights, no crossbar) with `surrounds` `wide` 0.12, nearly the wall's colour.
- A tree in front of a shop sign hides it from the car long before it is passed: look at every new tree from 40 m back.
- Trees: stand `archtree` (`long` across) reaches over the road, no leaf under 7.6 m. One every 15 to 20 m a side, sides taking turns.
- The street level goes in runs of 125 m, houses and stands in one mesh, and a run is not drawn past `STREET_SEEN`: with the runs at
  60 and 200 m the lap cost 20 draw calls more than bare, so now 12 (closed_course_scene.gd).
- Parked cars: a list `parked` of `[car id, metres, side, from the rail to its middle, turn off the way driven, paint]` (show_cars.gd ids; the four wheels stand on
  the ground by themselves). Put them where Street View shows them, slanted where the bays are slanted, and move lamps, trees and
  bollards behind them. They share the street's mesh, so they cost triangles (about 800 each), not draw calls.
- `cloths`: the parody sponsors on the concrete barriers, `[words, cloth, ink]`. Concrete on straights; red and white is a signal and
  stands only where the driver brakes or turns, so never paint it elsewhere.
- `road`: town paint that reads broken from behind the car, drawn again: `["arrow", x, z, dir x, dir z, "L"|"T"]` and
  `["zebra", from metre, to metre, stripes]`. A patch and the paint on it share one plane, stripe by stripe, or a bumpy road hides half.
- `tree_reach`: within how many metres of the road the town's own trees are taken out for the race; the kit's stand in their place.
- Shoot a lap in pieces of at most 12 places a run, each with its own `--name`; two runs of one name overwrite each other.
