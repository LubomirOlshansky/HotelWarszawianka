# Modelling the city from behind the car: what first, the loop, the gates

The page every modelling skill starts from. The skills hold the steps of their own kind of work; what they share stands here once.

## 1. What we build for

The player starts behind the car. F, 2026-12-31: concentrate on what is seen, rework more of the city, don't model every house in
depth, make the ordinary houses good from below, keep the low-poly look. This replaces "the whole city is built for the view from above" (23 December).

- **Near houses: the ground floor and the first 3 to 10 m of wall.** 28,000 triangles of bays and balconies higher up changed nothing in 14 of 16
  views. On an ordinary house nothing is modelled above 10 m; there the shared drawing gives the right colour, number of floors and windows.
- **Above 10 m only** what is known from afar: landmarks, towers, a roof's measured shape, a reel's own frame.
- Walls are seen aslant. Depth, things over the pavement and big blocks of colour read; flat boards don't (`shopfronts.md`).
- The view from above and the helicopter stay in the game: outline and roofs may not get worse there.

## 2. Choose the cheapest means that reaches

In the order of what they gave per hour on 31 December and 1 January. Start at the top; go down only when the row above can't do it.

| | Means | Example |
|---|---|---|
| 1 | One rule in the code that places or draws the thing | 248 sunken houses raised by one 36-minute build |
| 2 | The shared wall drawing (`building.gdshader`, `house_entrances.gd`) | 12 streets never tuned for: 5.6 to 7.5 of 12 |
| 3 | A shared model or kit: cars, shop fronts, props | `ground_kit.gd`, `models.gd` |
| 4 | Data along the most driven streets: ground floors, shops, signs | rows of openings per wall, about ten streets at a time |
| 5 | A house by hand: 3 to 5 hours for 6 to 28 of them | only the first route, stops and turns, famous places, a reel's place |

## 3. A stretch or a square starts with a plan from above (F, 2026-12-31)

1. Take the 3D view from above and the map, and draw the plan by squares: which street is where, what stands between the houses, monuments, stops.
2. Mark every entrance, gate and shop on it, from street photos.
3. For each house one word: **leave**, **type** (rows 1 to 4) or **model** (row 5), with the reason.
4. List what the street lacks: shops, signs, billboards, trees, stops.

Write it as text, wall by wall, left to right in metres: opening, trade, sign, awning, colours, year of the photo. Then a builder who may not see the pictures
can work from it. Tools: `area_pass.py --map`, `front_needs.py`.

## 4. The loop

1. **Spots.** 12 to 16 places the car really drives: junctions, a slope, a tenement row, a panel block, an office, a corner, a yard, both banks. From the
   lane, no HUD, day and night (`--camview=7`; `--time=` knows day, dusk and night, a number silently gives day). Keep them for every batch.
2. **The real place** from the same metre and heading: Mapillary first, then Street View (who may see it: section 5).
3. **Name the fault, then its cause**: which code or data draws it, and how many metres of driven street have it. Rank by those metres, not by how ugly one spot is.
4. **One cause a batch**, fixed in its owner. A list of exceptions is a leftover with a date, not a fix. Look at two or three views before shooting all.
5. **A blind score.** A new `critic` each time gets old and new side by side, sides mixed, our pictures only, and gives 0 to 2 for six things: contact with the
   pavement, depth of openings, one ground floor, the age of the house, rhythm between neighbours, light.
6. **Keep it** when the mean rises by 0.5 of 12 or more, half the views gain and nothing serious is new. Otherwise take it back. Two such batches in a row: stop.
7. **A second sample**, 12 places never tuned for. Only then the whole city: count the fault again, and two looks at our own pictures: Astra (F, 2026-12-31,
   before anything goes city-wide) and the `crooked-check` (docs/QUALITY-GATES.md).

## 5. Who does what

- **Codex builds** closed jobs: meshes, kits and rows of data, each with its check (CLAUDE.md "Model routing"). Sol first, then Astra; what both fail goes to Opus.
- **Claude** chooses by reach, looks at the real place, writes the spec, joins and accepts. It looks at the pictures itself and reads the builder's test: one
  report said "no overlaps" while its test had the zeros written in.
- **Gemini** ranks our pictures blind and finds repeats.
- **Google's pictures (3D Tiles, Street View) are for Claude's eyes only**: never to Codex or Gemini, the repo, a PR, a post or `/mnt/project-files`. The others
  get what they show as text and measures, beside our own pictures, F's, and open photos (Mapillary, Panoramax, Commons).
  One exception: a reel place's real view, for F only, in `/mnt/project-files/place-reels/real-view/` (skill `still-reel`).
- One owner at a time for the wall shader, for each shared kit and for the bake. Others send that owner the line they need.

## 6. What it may cost

- Phones measure a map batch, not a single PR: one app, **a switch for every part**. A batch may add 0.25 ms (A56, median) and 1.0 ms (Nothing Phone, 95th percentile).
- Every PR says what it adds to start memory; over 2 MB needs an equal cut. House data in JSON costs nothing there, a script loaded at the start about 5 KB a line.
- No new material, light or draw call for a house.

## 7. Cars, people, animals, props

- **Real ones first**: photos of the type seen in Warsaw (its trams, buses, bins), then the shape, low-poly and with our own names.
- Lay all kinds on one sheet from Behind at 3, 10 and 40 m, day and night, and start with the worst. Cars are seen from the **rear**: silhouette, wheels,
  glass, lamps, plate. People differ by what they wear and do. Everything stands on its shadow.
- One shared mesh a kind, the same draw calls and instance data as before; more detail only for the few nearest. Hide the node of an empty MultiMesh, it still costs a draw.
- A light painted on the road near the car needs 0.26 m of height, or the lifted ground hides it. What is seen only later (a car's interior) loads when it opens.
- Parked cars are baked, so their mesh goes in with a map batch.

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
