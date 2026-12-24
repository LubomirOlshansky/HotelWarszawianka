# Rynek Starego Miasta: area truth map

Claim: the Old Town Market Square, centre (-806, -1745), house front to house front.
F asked 2026-12-22 (a reel frame of the square: identify every house, make it alive, then one
before/after picture). Evidence (local only, never committed): refs/rynek_reel (3D view), refs/rynek_sp
(street photos 2007 to 2025), the city's photos of the 2026 Christmas market.
Camera: `--cam=-808.28,3.89,-1758.88 --yaw=9.41 --pitch=-39.75 --size=117.37 --camview=0
--game-clock --clock=11:29 --date=20261218 --weather=clear --nohud`.

## What the game drew, and why it read wrong
- 38 houses in six pastel colours, several neighbours alike, simple gable roofs with random dormers.
- One dark grey floor: the paving's layers were clipped away. Green Syrenka on a round plinth.
- Summer parasols round a Christmas market; blue ice with a dozen skaters; white boxes for stall backs.

## Truth by layer
**(c) Surfaces.** Grey setts with pale stone bands and half circles, a dark border along the houses.
**(d) Structures.** Houses: docs/landmarks/specs/rynek_houses.md. Neighbours' colours: `RYNEK_ROUND` in map_builder.gd.
**(e) Furniture.** Market and rink: rynek_swieta.md. Six benches.
**(f) Life.** Skaters, onlookers, the skate hire's queue, high tables, families at the tree, strollers, a horse cab, a barrel organ.
**(g) Night.** The light net, the light trees and the tree carry it; shops and rooms glow warm.

## Build
- Houses: `game/scripts/landmarks/rynek_houses.gd`. Paving and Syrenka: `old_town.gd`. Market: `old_town_xmas.gd`.
- People: `game/scripts/rynek_square.gd`, a row of `Places.TABLE`.

## Done
Built 2026-12-23. F's words on the picture: pending.
