# Plac Zamkowy: area truth map

Claim: the castle square and the mouth of Krakowskie Przedmieście as one reel frame, from the gate of
the Old Town (-745, -1540) south to Kozia (-720, -1190).
F asked 2026-12-24 (from the screenshot to a summer and a winter reel). Evidence (local only, never
committed): refs/plac_zamkowy (the 3D view through the frame's camera), refs/pz_fronts, refs/pz_row, refs/pz_kp.
Camera: `--cam=-703.30,2.87,-1513.83 --yaw=356.11 --pitch=-16.63 --size=199.40 --camview=0
--game-clock --clock=14:36 --date=20261219`; for summer add `--season=summer` (pull request 2032).

## What the game drew, and why it read wrong
- The houses by the column and the double row to Kozia were painted map blocks with one even roof.
- The cathedral was dark brick with a grey-green roof; its white bell tower was drawn as brick, its chapel as a box.
- Summer had a bare oak, no café garden and no stalls: only the winter half of the square existed.
- One grey floor, where the square has four pavings and brick lines.

## Truth by layer
**(c) Surfaces.** Worn setts on the upper square, granite in the middle, red setts before the castle, tan slabs along Krakowskie.
**(d) Structures.** 33 houses: docs/landmarks/specs/zamkowy_houses.md. Cathedral: archikatedra.md. Castle, column, St Anne's: their own specs.
**(e) Furniture.** Summer: the big café garden under two awnings, hedges, tents by the lime house and by St Anne's, an ice-cream cart, a flower stall, trees in tubs along the arcade of no. 66.
**(f) Life.** Guests in the gardens; the walkers are the city's. The reels bring their own cast.
**(g) Night.** The column and the castle carry it; shops and rooms glow warm.

## Build
- Houses: rows in `game/scripts/zamkowy_rows.gd`, drawn by `rynek_houses.gd`.
- Summer: `game/scripts/zamkowy_summer.gd`, a row of `Places.TABLE`. Winter: `old_town_xmas.gd`, `zamkowy_christmas.gd`.
- Cathedral, tower tops (second look, 2026-12-24): `churches.gd` (cathedral, Jesuit tower, St Anne's canopy), `old_town.gd` (castle clock tower).
- Colours of three plain map blocks: `PAINT_ZONES` in `landmarks/shared.gd`.
- Paving: a pass over `centrum.json`, in its own pull request.

## Known differences
- The ochre house looks dull in the afternoon shade; at 11:00 the row's fronts have the sun.
- The castle clock tower's helm is one pear with four dormers and a beaded spire (3D view, night photo); `zamek.md` still describes a lantern and a second onion.
- Not right yet: the castle's corner turret, the houses on Piwna, the end wall of Krakowskie 45-55, two asphalt strips on the promenade (map roads).
- The 3D view still shows scaffolds that are gone.

## Done
Houses and summer built 2026-12-24. F's words on the picture: pending.
