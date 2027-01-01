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
- First drive, westbound on Aleje at 15–40 m (j2–j4), sees the two Śródmieście pavilions with limestone courses, deep glazed bays, heavier cornices and standing roof letters.
  Round 1 measured 2,594 triangles in the shared building mesh, with the cap raised from 780 to 2,600.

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

## Facades: the views, and what each batch taught

The loop is section 4. Shared drawing: `building.gdshader` with its copy for old Adrenos, `house_entrances.gd`.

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
| 9 | windows in one endless grid (`facade_sections.gd`, `house_relief.gd`) | bays and balconies alone changed 3 views of 16: the camera sees 3 to 10 m of wall. Cutting a 60 m wall into houses with their own plaster, axes and doors changed the street |
| 10 | empty side walls (`blank_walls.gd`, 15 murals) | they belong to modelled blocks, and only rays from the chase camera find them; a line that ends in mid-air reads as a broken texture, so every joint, flue and pipe ends on something |
| 11 | what 12 untuned streets still missed: post-war blocks, lost balconies | a balcony needs rails on its sides, a door and a window axis; hand-made houses keep their own colours and fronts |

Blind scores, mean of 20 pairs: the 16 views after batch 5, 6.0 to 7.9; 12 streets picked at random after batch 7, 5.6 to 7.5, all 20 pairs
better. What is left, by reach: windows stamped in a perfect grid, big blank walls at eye level, thin openings on modelled blocks, era
told by colour more than by form. Those need geometry or data, not this shader, which is at 383 of 386.

Batches 9 to 11, one blind round over 35 views (16 tuned, 12 picked at random, 7 along blank walls): 15 changed by more than
1.2 % of their pixels, 6.7 to 8.3 on those, 12 better, 3 equal, none worse. The other 20 hold only
modelled buildings or parks, which these batches leave alone. What is left, by reach: window size, spacing and cornice height
run on from house to house although the colour changes; painted detail on blank walls has no shadow edge; shops share one dark glass.

### Marszałkowska 140, round 2

In the opening drive (`r590`, `r553`, `r520`) the view along the street compressed the tall shop bays into a grey-blue band.
The pavement views (`h1`–`h3`) showed the long gap between signed shops in the north run and how little the portico posts stood out.
The Mapillary views at s556 and s576 show yellow, green and red window dressing between the sandstone piers.
The refit gives each shop a full fascia and a pair of poster colours. Eight recessed cases use the ground kit's lit back and trade goods.
Three cloth awnings and four square signs give the west front colour and depth at an oblique angle. Two tenants occupy the north run,
and 0.90 m portico posts, sandstone courses and a dark granite foot bring the base closer to the photos.

The next visual check reprises the six supplied views with the new mesh, including the 40–60 m approach in Behind, day and night.
Check that the projecting signs read southbound and that the cloth hems clear the pavement.

### Aleje Jerozolimskie westbound, round 2

Both east arcades gain pale panes and door frames, yellow departures and white arrivals, two posters, and 0.90 m station names.
The east LUZIK fascia has a clear sightline in j4. Across the tracks, Nos. 53, 55 and 57 gain seven lit shop units and three
awnings. FROGS at No. 53 and the KEBAB FM hoarding at No. 59 remain landmarks on the drive.
The pavilion site uses 2,894 of 3,000 triangles and Luzik uses 130 of 135, in the shared building mesh.
Reshoot j1–j4 in Behind by day and night on both city paths, checking the station at 35 m and the shops at 45 m.

### Blank side walls

Run the headless survey on the prebuilt sectors with
`godot --headless --path game --quit-after 600 --script res://tools/find_blank_walls.gd -- --nosave`.
Then run `godot --headless --path game --quit-after 600 --script res://tools/finish_blank_walls.gd -- --nosave`
to survey the plinth runs and recheck the reviewed mural sites. Rebake the city with
a renderer to pour the resulting data into its wall meshes. The guard checks
the data against the base walls with or without the dressing already baked. Use
`tools/verify.sh --only=blankwalls` or pass `--fixtures` to the guard to exercise the three kinds
without sectors.

Each compact row in `game/data/blank_walls.json` gives the midpoint X/Z, horizontal outward
normal, width, pavement Y, top Y, up to three safe rectangles, bottom and top vertex colours,
exposure, kind, seed, best view (car X/Z and heading), the OSM name if present, and whether the
wall is close enough to a level road for service doors. A rectangle uses metres along the wall's
tangent (-normal Z, normal X) from the midpoint and absolute Y. The finish field contains the separately backed plinth runs and, where present,
the mural motif and reserved paint rectangle. A missing run means the strip could not be
proved clear there. An override such as `"12.34,-56.78": {"skip": true}` or
`"12.34,-56.78": {"kind": "block"}` stays in the file when the finder refreshes the rows.
An `include` override keeps an owner-reviewed reference through the site and exposure filters.
Its visible hits, clear rectangles and backing are still checked. A `mural` entry fixes the motif
at a reviewed site. A `paint` entry fixes the rectangle that was visible from the chase camera.
An `art_skip` entry keeps a wall out of mural selection, including heritage
addresses with incomplete tags in the baked map.
For parallel runs, give each disjoint `--sectors=s_X_Z,s_X_Z` list a separate `--out=FILE`.
Run the finder with `--merge=FILE,FILE` to publish the combined rows with the city budget.
For an unfinished local bake, the finder and guard accept `--exclude=s_X_Z` for a known bad sector file.

Capture the top-ranked places first from behind the car, day and night, on both city paths. Use
`SCAR_TONE`, `PLINTH`, `STOREY`, `PANEL_BAY`, `PANEL_JOINT`, `HALL_RIB` and
`WINDOW_SHARE` in `blank_walls.gd` to tune the dressing. The finder samples both headings every
10 m along carriageways and casts a 24 × 10 fan up to 60 m from the chase camera. The baked
triangles become temporary, two-sided collision meshes. The nearest face decides whether a ray
counts. A typed face can count where its window coordinates stay within a pier or a plain band
above the ground floor. Exposure is the number of first hits inside the clear rectangles in the first 10 m above
the pavement. The city publishes rows with at least 150 hits and keeps the owner-reviewed
references that passed the geometry checks. One wall can spend up to 120 triangles below 200 m²
and up to 260 otherwise, within
30,000 for the city.

Preview the six motifs with
`godot --headless --path game --quit-after 600 --script res://tools/preview_blank_wall_murals.gd -- --nosave`.
The contact sheet rasterizes the same four paint levels onto a flat orthographic view. The paint
stays in the reserved wall rectangle, with its bottom at least 2.5 m over the pavement. The site
survey keeps murals at least 120 m apart and screens known heritage and sacred outlines, hand
exclusions and baked sign geometry.


### Pasaż Wiecha and Marszałkowska, Round 2

The eight Behind views in `refs/round2/` show where continuous blue glass, small
words and the corner wall hid the ground-floor leases. The shops follow the
mapped recessed wall. Signs fit the ink, including Polish accents, inside their
boards. The clinker corner has a display on each face. Low planting uses the
first-scene mesh so the building fade leaves it solid. The building-wall check
covers the six-metre passage and the Sawa–Junior crossing.

Compare the same approaches in Behind by day and night. At 20 m, read
SŁOICZEK, PIEROŻKARNIA and BLISKI ZACHÓD and check that their blades face the
approach. From the south, check that the Wars return sits square, the two
coffee windows read on the corner and the planters stay opaque as the car
passes. On Marszałkowska, check the west run in both directions and the shop
ends at the crossings. Repeat the views with the prebuilt sectors after the
city bake.

### Pasaż Wiecha and Marszałkowska, Round 3

The 16 Behind views in `refs/round3/` show flat upper glazing and blank posters
from Marszałkowska. Two rows of lit figures (taken out again: from the car they read as a tile chart; 15 campaign posters hang there now), the shoe stack, pale green UNIKAT,
red sale run, two emblems and the blue picture on Wars's existing LED wall
give the three stores distinct upper fronts.

The passage views show unsigned corner fascias and link glass, sparse ivy
against bright mesh, teeth below the pavilion ribbon, the blank Scena Relax
foyer facing Junior's blue glass and an unlit dog board. The refit fills those
fascias and the link, thickens the vine curtains, fits the gallery glazing
flush, gives KADR two windows facing lit MANGUSTA glazing and lights HOP DO
MISKI and the glass beneath. Repeat the views on both city paths by day and
night after the city bake, checking the soffit edge and corner lettering.

### Pasaż Wiecha, Round 4

The ten Behind views in `refs/round4/` show a toothed daylight shadow along
the gallery ledge. The pavilion now has a flush 0.40 m charcoal fascia.
The longest blank stretches in these views are the Scena Relax foyer near the
north mouth (about 30 m before the old KADR bays) and the north side of the
Złota 11 kebab hatch (about 13 m). The first gains shop bays and a poster
case. The second gains a warm display. Check both from Behind with the lit
Widok and Chmielna fascia words, HOP DO MISKI and the windows below it.
Flat-ground counts are 24,738 of 27,500 triangles for DTC and 7,161 of
7,500 for Wiecha. Scena Relax uses 364 of 600.

### Marszałkowska and Pasaż Wiecha, Round 5

The Behind views in `refs/round5/` get solid lettering on the low west banners,
three different Sawa sale panels, a signed shopfront on the Wars–Sawa link and
DOKŁADKA beside POPIEL. MANGUSTA's end bays and two TAK MAKS bays glow at night.
Widok 26 has two café windows and a door. No. 140's three cloth awnings clear the fascia boards.

At r345 the tiled block at (−1072.5, −103.8) is the taller Świętokrzyska M2 air
intake and exhaust shaft. Its street-facing louvres fit under the existing cap.
The 6 m radius around the kebab pitch (−1124.5, −272) excludes trees, benches,
parked cars, bollards and pedestrians.

Flat-ground counts are 25,782 of 27,500 triangles for DTC, 6,685 of 7,500 for
Wiecha and 10,857 of 11,399 for Marszałkowska 140.
