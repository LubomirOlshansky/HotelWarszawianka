# Plac Defilad, its park and Plac Młynarskiego: area truth map

Claim: the first of four stretches of the first quests' route (F, 2026-12-25: the whole way must be as recognisable
as in the reels). Around the Palace: Park Świętokrzyski, the skatepark corner, the south forecourt and its lawns, the
museum's side of Marszałkowska, and Sienkiewicza with Plac Młynarskiego by the Filharmonia; x -1300..-850, z -120..560.
Jerozolimskie, Rotunda to the Palm and the race streets are other stretches. Evidence (local only, never committed):
refs/pkin_area (3D view, about 2021), refs/*/street (Mapillary), refs/pkin_news and refs/mlynarskiego (press photos of
August to December 2026).

Cameras: `ne:-1100,,-10,45,-45,70+z12:-868,,28,225,-45,80+gard:-885,,28,240,-40,60+for1:-1170,,370,0,-40,130+for2:-1120,,440,0,-40,130+mz:-1010,,60,45,-45,70`.

## What the game drew, and why it read wrong
- Three building sites as brown earth. Sienkiewicza opened on 30 November 2026, Plac Młynarskiego has its garden.
- The outline of the round pergola as a 14 m house.
- An empty lawn where the skatepark stands (its rebuild starts in 2027 at the earliest).
- The Palace's south court empty: no vents, no red slabs, no flower carpets, no parked cars.
- Cream walks across the square's grey slabs, so it read as a street map.
- Zgoda 12 without its white balconies; the pink stone block on Sienkiewicza in dark brick.

## Truth by layer
**(c) Surfaces.** Sienkiewicza: pale setts and slabs, beds along the kerbs. The square: one field of pale slabs. The
court between the vents: dusty red slabs with pale lines.
**(d) Structures.** Deck 78 x 18 m with a slab, two quarter pipes, three pits, four domes; a painted wall 2.7 m high;
white cabins in two storeys behind the pits. Timber pergola on eight pairs of leaning legs. Metro: two smooth granite cubes.
**(e) Furniture.** Benches, chess tables, play logs, the black board with four lamps, the painted hut.
**(f) Life.** Skaters and people who watch, musicians and people on the benches (Lato).
**(b) Kept on purpose.** The elms and the green strips by the tram track are the real rebuild of 2025-26
(docs/roads/marsz_defilad.json), though older photos show none.

## Build
- Ground: `tools/pkin_ground.py`, a stamped map pass in `bake_osm.py`, `check_post_passes` and `check_map_data`.
- Places: `skatepark.gd`, `music_garden.gd`, `museum_strip.gd`, `palace_forecourt.gd` (rows of `Places.TABLE`), helpers in `place_kit.gd`.
- House: the bank block on Sienkiewicza (`pko_branch` in landmarks/centre.gd): pink stone, granite ground floor, glass to the garden.
- The Palace: the deep porches on the south ends of its two front wings, six tall columns each (`_palace_south_porch`, same file).
- The Filharmonia: seven tall round-headed openings on its Sienkiewicza side (`_fil_side_arches`, landmarks/old_town.gd).

## The fountains (F, 2026-12-26: "rebuild the fountains and what is round them from the 3D view")
Cameras: `ne:-1210,,68,0,-45,40+se:-1095.3,,379.3,0,-45,40+park:-1298.8,,24,0,-45,75+pond:-1070,,156,0,-45,60`.
- **Four iron ones** at the Palace's corners (unveiled 22 July 1955): granite basin 9.1 m across with a fat round rim, an
  apron ring, a two-tier pedestal, four dolphins under a ribbed bowl 3 m across, a slim stem with drooping leaves to 5 m.
- **The park basin**, 25 m across: pale rim 1.7 m wide, eight stone frogs in four pairs, a middle jet, a band of dusky brick
  round it, then pale setts right up to the lawns and down to a flight of steps 30 m wide. The two
  north corners have 11 m flights with a paved avenue on into the park. Their treads are painted finer than they are built.
- **The pond by the museum** (June 2025): shallow rainwater flush with its slabs, no rim. The slab border is a guess at its width.
- **Not there**: the two small rings by the main entrance and the ring inside the park basin (September 2024 photos).
- Larger than life on purpose: the frogs by a third, and the spouts' thickness, so they show from above.
- Not checked: whether the water is turned off in winter; it runs all year in the game.

## Left open
- The stone house with the long attic opposite the Filharmonia's north side is a grey slab in the game; the dark stone corners of Jasna and Sienkiewicza.
- The theatre by the museum grows floor by floor; look again when its glass is on.

## Done
Built 2026-12-25. F's words on the pictures: pending.
