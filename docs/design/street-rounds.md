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

## Facades: the loop, and what each batch taught

F, 2026-12-31: in batches, each one better than the last. Any thread can run the next one.

1. **The same views every time**: the 16 below, behind the car, day and night, no HUD, High. Keep the last accepted set.
2. **One cause a batch**, taken from the top of the last critique, fixed in the shared drawing (`building.gdshader` and its
   copy for old Adrenos, `house_entrances.gd`), never on one house.
3. **Look at two or three views first**, then shoot the full set.
4. **A blind critic** (agent `critic`, new each time) gets old and new side by side with the sides mixed, scores six points
   from 0 to 2 (pavement contact, opening depth, ground-floor unity, era, rhythm between neighbours, light) and ranks what
   is left. Questions from others go in as questions.
5. **Keep it** when the mean rises by 0.5 of 12 or more, at least half the views gain, nothing serious is new, and
   `shaderbudget` passes. Otherwise take it back.
6. After an accepted critique, 12 places nobody has looked at. Stop after two batches in a row that gain nothing.
7. The phones before the merge: +0.07 ms (A56) and +0.25 ms (Nothing) at the 95th percentile is the room.

Views as x, z, heading of the picture script: zabk 1523.9,-2292.9,-75; nowol -2602.5,-990.1,118; stal 912.5,-2746.5,117;
wilcza -448.2,969.4,109; hoza -623.1,842.4,-71; kosz -868,1113,-88; filtr -1976.9,1658.7,87; marsz -617.9,1082.5,-160;
nowog -552.1,491.8,109; anders -1767.6,-2000,-172; wola -1377,-386,-274; targ 1452.5,-1630.9,62; solec 1205.9,501.6,-167;
okrz 814.9,-1935,-53; zura -308.9,527.8,-72; mok -261,1700,-1.

| Batch | Cause | What it taught |
|---|---|---|
| 1 | one wall colour down to the pavement | a ground floor in its own heavy material does more than any detail above it |
| 2 | openings without shadow | shade at the lintel and one jamb; frames thin and muted |
| 3 | awnings at chest height, cold white shops at night | measure clearance over the real pavement; light is brightest under a shop's ceiling |
| 4 | modelled shop glass flat blue by day, white by night | the largest gain, from one function: dark low, sky high, goods, posts |
| 5 | clean upper windows, one endless shop | a shop's edges must follow the pane, or its board looks cut |
| 6 | the critic's list after 1 to 5 (6.0 to 7.9 of 12) | blocks of paint for letters look like a fault: real short words or nothing |
| 7 | display windows two floors tall were white sheets at night | glass that leaves the function early misses the fix: look at every early `return` for the same material |
| 8 | the second critic's list: flat upper windows, the same goods in every pane, one clean wall | a cut at a fixed height splits some window in two; decide by the pane's own top edge |

Blind scores, mean of 20 pairs: the 16 views after batch 5, 6.0 to 7.9; 12 streets picked at random after batch 7, 5.6 to 7.5, all 20 pairs
better. What is left, by reach: windows stamped in a perfect grid, big blank walls at eye level, thin openings on modelled blocks, era
told by colour more than by form. Those need geometry or data, not this shader, which is at 383 of 386.
