---
name: place-match
description: The second look at a rebuilt place of Around Warsaw - compares every house again with the real place from the same camera and with dated photos, marks each one, fixes what differs, then does the same for roads, stops, lamps, benches and other small things, for two rounds at most. Use after the first remodel of a reel place or an area, before anyone calls it done or shows F the picture, and when F asks how well the houses match.
---

# Place match: look again after building

A place is built once and then believed. On Karowa the Sociology house was "right" by eye for two days; the second look
found its windows a third too large. MDM and Rondo Radosława were handed over with houses still plain, written in the
ledger but not fixed. This pass is the look that F had to do himself.

It judges and hands out fixes. The building is `model-from-photos`, roads `road-design`, one street block `street-pass`,
a square's ground `area-pass`. Do it on the **joined** picture (all branches of the place together), never on one branch.

## Pass A: every house

```zsh
python3 -I tools/reel_frame.py --match=refs/NAME/match --key=KEY.txt --frame=NEW.png --real=refs/NAME/3dtiles/NAME_frame.png
```

KEY.txt is the file behind F's numbered picture (still-reel step 4), so the numbers are the same everywhere. **Before the first run
add what it leaves out**: every house over 0.5 % of the frame, yard houses, walls, towers behind roofs. The sheets show each
thing twice at the same spot, magnified: real left, game right.

**Reuse the real view.** Each run of `tools/tiles3d/render.mjs` opens a paid 3D Tiles session. F pays for what the work needs (2026-12-23), so render when
a view is missing, but not the same view twice.

- First look for a saved view: `refs/NAME/3dtiles/NAME_frame.png`, then the third panel of `/mnt/project-files/place-reels/real-view/NAME.jpg`
  (full size, 1080 x 1920). `--match`, `--real` and `--triple` only read a picture, they open no session. To cut the panel out:
  `ffmpeg -i real-view/NAME.jpg -vf crop=1080:1920:2208:130 refs/NAME/3dtiles/NAME_frame.png`
- F's camera never moves, so one session per place is enough for all passes and rounds. A second one only when the frame itself changes.
- No saved view and the run is refused: say so in the thread, work from dated street photos and the city's aerial photo, and say so under "Evidence".

1. Open every sheet (six things on each). Fill in every row of `match.md`: shape, front (count windows a floor and floors), roof, colour, what stands
   beside it. 0 wrong, 1 differs, 2 right. A row without a mark is not looked at. "Right by eye" from an earlier day is no mark.
2. Judge light apart from colour: the 3D view has its own sun and its own season. A colour is settled by a dated street photo in dull light.
3. The view can be years old. Before a house gets a 0, check its newest photo. Newer than the view: photos only, and say so in "Evidence".
4. No photo of a side: write "guess", go on, tell F in the end. Don't mark a guess 2.
5. Fix: every 0; every 1 in the hero, in the near half of the frame, or beside the action. Other 1s when they cost minutes (a roof
   colour, a wall's tone), otherwise they go into the ledger as "still plain" with the share of the frame.
6. New picture, same command. `match.md` is kept: add a new row for each fixed thing with round 2.
7. `python3 -I tools/reel_frame.py --marked=refs/NAME/match/match.md` must pass. (Karowa's first cell table was made and never filled in: 15 of 15 open.)

## Pass B: roads and small things

Houses get names and numbers, so they get looked at. A lamp does not. Go through this list for the frame, street by street; one row each
in the same file, or "none here, really".

| Look at | Ask |
| --- | --- |
| Road surface | asphalt, cobbles, setts? how light when dry? patches, rails, covers |
| Width and lines | lanes, single or double line, edge lines, how worn; hatching, arrows, zebras, cycle path |
| Kerbs and pavements | material, a smooth curve or a jagged edge, islands, steps, ramps |
| Stops | shelter or only a post, side of the road, bench, timetable, who waits there |
| Lamps, signs, signals | the type of post in this street, not our usual one; spacing; road signs at the junction |
| Edges | guard rail, bollards, wall, hedge, fence; where each one starts and ends |
| Parks and squares | benches (how many, facing what), bins, beds, paths where people really walk, playground, statue, bikes to rent |
| Trees | one, a row or a wood; do crowns touch; what they hide |
| Parked cars | where they really stand, how many, colours |
| Roofs | huts, aerials, dishes, skylights, plant |

- From above most of these are under 20 px. Evidence is **street photos of the last two years** (`tools/street_photos.py`), F's own photos and the map's
  objects (`python3 -I tools/area_pass.py --at=X,Z --r=R --dump`), not the 3D view.
- **A finding is checked on a street photo before it becomes a job.** On Karowa three of the first findings from the 3D view were wrong: the bridge's stone
  is really that yellow, the centre line is really double, and the "dark retaining wall" is a grass bank with a creeper wall on top.
- What is in the photo and not in the frame is added; what is in the frame and not in the photo is moved or goes.
- Put all road, path and tree changes of one place into one map job.
- A vehicle that the place's script stands in a street goes into its `static func standing()` (pattern: `plac_powstancow.gd`), so that
  `check_place_scripts.gd` can see that it points the way its lane runs. A long car at Hotel Warszawa stood against its one-way street.
- **People who belong to the game, not the place**: a quest client waits on the road on purpose (Fabian in the middle of Nowy Świat, 2.5 m tall and waving).
  Look for them in every still and take; they may not be in the picture.
- Something smaller than about 8 px and not next to the action is skipped, and the row says so.

## Pass C: the driver's look

Passes A and B judge one still camera. A place that players drive through also gets rows 2 to 8 of
`docs/design/street-level-checklist.md`. A reel place nobody drives past skips this pass and says so.

## When to stop

When this is done the place goes on to the moving draft (`reel-life`) in the same hour; F's notes on the picture go in when they come.

Two rounds a pass. Done = no 0, no 1 in the near half or beside the action, every row of the table answered. What is left after round 2
goes to F in one line under the picture, not into a third round. Round 2 is marked by someone who did not build it (agent `art-director`, given the
sheets and not your marks), as CLAUDE.md asks for a new model.

The result is a table in the place's ledger folder, `passes.md`: number, mark before, mark after, what is left. **Words only**: the sheets hold Google
imagery and stay in `refs/`. Example: `/mnt/project-files/karowa-reel/passes.md`.
