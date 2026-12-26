# The Old Town's lanes, Podwale and Miodowa: area truth map

Claim: everything between the market square, the castle square and the Barbican, with the slope to the
river, Podwale's moat and Miodowa: x -1110 to -560, z -1920 to -1190. Mariensztat, east of x -555 and south of
Nowy Zjazd, is its own place. The market and the castle square: rynek.md, plac_zamkowy.md.
F asked 2026-12-26 for whole squares of the city at reel quality: houses, yards, roads and small things.
Evidence (local only, never committed): refs/ot_* (the 3D view and dated street photos), refs/sq_barbakan, refs/sq_mury.

## What the game drew, and why it read wrong
- Streets of painted blocks under one even roof, so whole lanes looked like one long house.
- The Barbican was a closed brick drum; the street ended at its wall.
- The town wall was one even line, without its towers' ruin or the gate and footbridge on Podwale.
- Miodowa's palaces were painted boxes, and only Branickich had a front.
- Yards and lanes had one grey floor; the walls' walk had no grass or path.

## Truth by layer
**(c) Surfaces.** Worn setts in the lanes, slabs in Kanonia with its grid, brick walk on the wall, grass in the moat, cobbled yards.
**(d) Structures.** 208 houses: docs/landmarks/specs/stare_miasto_houses.md. Barbican and walls: barbakan.md. Miodowa: miodowa.md.
**(e) Furniture.** Kanonia's bell, garden walls on Brzozowa, kerbs, a planter and a stone rosette on Gnojna Góra, shrub rows by the walls.
**(f) Life.** Painters in the Barbican all year; in summer umbrellas on Szeroki Dunaj and awnings on Zapiecek. Walkers go through the Barbican and over the footbridge.
**(g) Night.** Rooms and street lamps; the fronts stay dark, as in the photos.

## Build
- Houses: `starowka_rows.gd`, `dunaj_rows.gd`, `kanonia_rows.gd`, `podwale_rows.gd`, `mariensztat_rows.gd`, drawn by `rynek_houses.gd`.
- Barbican: `landmarks/old_town.gd`. Walls: `city_barriers.gd`. Miodowa: `landmarks/miodowa_wschod.gd`, `miodowa_zachod.gd`.
- Small things: `stare_miasto_things.gd`, a row of `Places.TABLE`.
- Ground: `tools/stare_miasto_ground.py`, in the joint map pull request, not here.

## Known differences
- Brzozowa has no open street photo; its fronts are read from the 3D view.
- The archbishops' palace, Collegium Nobilium, the bell tower, St Martin's, the Jesuits' and the archive on Długa keep their older models.
- The night wash on the Barbican and Miodowa waits for a night photo.
- The 3D view still shows scaffolds that are gone.

## Done
Houses, Barbican, walls, Miodowa and small things built 2026-12-26. F's words on the picture: pending.
