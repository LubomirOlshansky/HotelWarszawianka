# Arkadka to Dworzec Gdański: area truth map

Claim: Słomińskiego from Arkadka to the viaduct with both sides of it: the mall, the estate opposite, the
allotments, the building site and its field, the car wash, the station and its forecourt, Gdański Business
Center, the estate south of it and the Inflancka pools (x -2760..-1880, z -2790..-2230). F asked 2026-12-26
(whole squares at the level of Karowa: houses, yards, roads, trees, parked cars, small things).
Evidence (local only, never committed): 3D Tiles and open street photos in refs/arkadia, refs/slominskiego_s,
refs/slominskiego57, refs/gbc, refs/inflancka_pools, refs/inflancka_estate, refs/carwash, refs/dworzec_gdanski.
The 3D Tiles are older than the building site east of Arkadka: that one comes from photos of November 2026.

Cameras, all with `--camview=0 --nohud --prebuilt --game-clock --clock=14:12 --date=20260821 --weather=clear`:
- the whole: `--at=-2510,-2490 --yaw=0 --pitch=-36 --size=300`
- Arkadka: `--at=-2690,-2500 --yaw=0 --pitch=-38 --size=330`
- the station: `--at=-2015,-2690 --yaw=0 --pitch=-36 --size=200`
- the offices and the estate: `--at=-2060,-2440 --yaw=0 --pitch=-34 --size=280`

## What the game drew, and why it read wrong
- The land along Słomińskiego was grey paving with a few trees; it is allotments and closed thicket.
- The station's forecourt was track gravel. The car parks were empty.
- The side road at Słomińskiego 17 was 22 m wide and hid the tree islands that the map has.
- An estate of white houses was one flat grey slab: the map has only its garage.

## Truth by layer
**(b) Edges.** A hoarding round the building site, overgrown hedges on the avenue, chain-link by the allotments.
**(c) Surfaces.** Grey blocks before the station, rough grass by the tracks, meadow behind the unfinished houses,
vegetable beds in seven open plots.
**(d) Structures.** docs/landmarks/specs/ arkadia, slominskiego17, slominskiego19, slominskiego5, slominskiego7,
gbc, central_garden, dworzec_gdanski, inflancka_pools, inflancka_estate, gdanska_small.
**(e) Furniture.** Benches, bins, bike racks, bus shelters and kiosks on the forecourt and Arkadka's plaza.
**(f) Life.** People before the station and on the plaza, gardeners' huts, 162 more parked cars, 567 trees.
**(g) Night.** Shop fronts, the sign tower's screen, office floors by chance, the station's row of lit shops.

## Build
- Ground: `tools/gdanska_ground.py`, a stamped map pass. Owner: the map bake.
- Small things and people: `game/scripts/gdanska_life.gd`, a row of `Places.TABLE`.
- Houses: `game/scripts/landmarks/` arkadia, slominskiego, inflancka, inflancka_estate, gdanska, gdanska_small,
  central_garden.

## Left alone
- The viaduct: grass on its deck, no red foot and cycle strips. Its deck belongs to the bridge meshes.
- North of the tracks: an empty field; another square.
