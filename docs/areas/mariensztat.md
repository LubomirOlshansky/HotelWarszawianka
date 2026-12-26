# Mariensztat and Bednarska: area truth map

Claim: the estate under the escarpment (square G4 of the plan by squares), x -580 to -190, z -1445 to -1180: Rynek
Mariensztacki, Mariensztat, Garbarska, Sowia, Boczna, Bednarska below Krakowskie's houses, the slope under St Anne's,
the yards, the riverside plot of the old baths and Dom Schichta. F, 2026-12-26: "і марікнштат", every place whole "as on
Karowa": houses, yards, roads, small things. Neighbours: Nowy Zjazd and the castle (Old Town), Krakowskie's fronts, Dobra south
of Bednarska and Furmańska (Powiśle), Wybrzeże Kościuszkowskie (Boulevards). Evidence (local only, never committed):
refs/mariensztat/ (street photos 2015 to May 2026, sharp panoramas of November 2025, a 3D view). Camera of the whole
place: `--camview=0 --cam=-440,-16,-1325 --yaw=0 --pitch=-35 --size=230`.

## What the game drew before
The houses in random bright colours with one pattern of windows. The square as a cream lattice on grey, every street in
black asphalt, bare grey yards, a brown building site by the river road, five parked cars, invented relief panels.

## Truth by layer
**(a) Levels and stairs.** The ground falls about 5 m from the west wing to Dobra; the square is a level terrace over
Garbarska with a balustrade; stairs of brick and cobbles climb to Krakowskie; Bednarska's gardens end at a wall.
**(b) Edges.** A turned stone balustrade with urns on the Garbarska side, low hedges on the lane side of the south row, a
brick wall behind the convent's garden, black iron bollards at every corner.
**(c) Surfaces.** The square: grey granite setts in a fine brick-red grid of about 2.35 m, a slate terrace on the west, cobbles with red
bands before the south row, brick on its lane side. Mariensztat, Garbarska, Sowia: dark blocks with white dashed bays;
Bednarska: pale setts; walks: grey slabs. The car park behind Bednarska: pale slabs under a red lattice laid diagonally, a low
pale wall on the street and school sides; the open galleries of Furmańska's long white house look onto it. Dom Schichta's car park is paved throughout.
**(d) Structures.** docs/landmarks/specs/mariensztat.md (fountain, Przekupka, balustrade), dom_schichta.md, dziennikarstwa.md,
mariensztat_houses.md (six sites, rows in game/scripts/mariensztat_rows.gd).
**(e) Furniture.** Black twin lanterns, square planters with a bench of brown boards round the rim, a flat stone pool with two boys on it, long stone benches, parking meters, bike stands.
**(f) Life.** Tour coaches of the Old Town's visitors wait in the park under the viaduct, seven of them in the 3D view. Cars stand nose-in on both sides of Garbarska and Sowia and along Bednarska; the kindergarten's garden; the café.
**(g) Night.** The map had no street lamp here at all: 40 lanterns stand in mariensztat_life.gd, their pools of light in
game/data/garden_lights.json (with the map batch). Lit windows, the arcade's shops.

## Build
`tools/mariensztat_ground.py` (a post-pass, joined in a map batch), `game/scripts/mariensztat_life.gd` (place script),
`landmarks/mariensztat_square.gd`, `landmarks/dom_schichta.gd`.
