# Street rounds: finding what sticks out, and fixing it for the whole city

F, 2026-12-31: take different places in a couple of rounds, hold them against Street View or Mapillary, see what
sticks out, let Astra review, have rules and gates before anything goes city-wide. A round looks for causes: a fault
that one rule ends everywhere is worth more than a spot made perfect.

## Steps

1. **Spots.** 12 to 16 places the car really drives: junctions, a slope, a tenement row, a panel block, a modern
   office, a corner house, a fenced yard, both river banks. Take the picture behind the car, no HUD, day; night for
   the ones with shops.
2. **The real place.** Mapillary from the same metre and heading first (its pictures may go to Codex); Street View when
   Mapillary has nothing (Claude only: never to Codex, the repo, a PR or a post).
3. **Name the fault, then its cause.** For each: what is wrong, which code or data draws it, how many metres of
   street in the whole map have it. Count before fixing.
4. **Rank by metres of driven street changed**, not by how ugly one spot is.
5. **Fix the cause** in the owner that places the thing. A list of exceptions is a leftover with a date, not a fix.
6. **Review.** Our pictures only: Astra, and the `crooked-check` agent, which is not told what changed.
7. **Round 2 on other spots.** The same rules must hold there. Then the count for the whole city, then the merge.

## Gates that are measured

| Gate | Limit | Check |
|---|---|---|
| A drawn ground floor starts at the pavement | see the shares in the check | `floorlevel` |
| A door, window or shop with its own mesh is not under its pavement | none | `siteground`, `entrances` |
| A hand-built house stands on its pavement | `stand_sites.json` is chosen by measuring both ways | `entrances --dump`, `tools/pick_stand_sites.py` |
| Benches, bollards and kerbside cars clear of doors' drives, crossings, stops, lamps and trees | none in the way | `pois` (`bake_street_seats.py --check`) |
| A photo front is not behind its own house's wall | none | `pois` (`photo_fronts_party.py --check`) |
| Lamps, benches, bins, stops outside the houses | none | `pois` |
| Draws and time from behind the car | the frame budget in the archive's "Performance budgets" | bench, the A56 |

## Judged by eye, beside the real place

Does the street read as the same kind of street (shops or not, trees, cars at the kerb, how close the houses are)?
Is a sign readable at 30 m? Does one colour or shape shout that is quiet in reality? Is anything half inside
something else? Is it still low poly?
