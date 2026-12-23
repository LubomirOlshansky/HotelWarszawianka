---
name: still-reel
description: Turns a Promo Mode screenshot into a "still-shot" reel of Around Warsaw (one fixed camera, the city lives inside it) - lists every house and yard in the frame, writes the one-page script with life, loop, season and winter version, splits the modelling into jobs, runs the repeated passes (place-match, reel-life), and hands over to shoot-video. Use when F sends screenshots for city reels, asks to analyse a frame, or asks for "one more reel like that".
---

# Still-shot reel, from a screenshot to a finished video

The frame is F's and never changes: same camera, same height, same tilt, to the pixel. We change
what is in it. One place per thread. Filming itself is skill `shoot-video`; models are skills
`model-from-photos` and `street-fronts`; the order "place first, then shoot" is docs/WORKFLOW.md.

## The passes (F, 2026-12-23: step by step, look again after each)

A place is not built once. Each pass ends with a new picture or video, a look at it, and fixes. **Two rounds a pass at most.**

| Pass | What | Skill | Ends when |
| --- | --- | --- | --- |
| 1. Remodel | read the frame, decide, build and join everything | this one, steps 1 to 3 | one joined picture, no generic house in the near half |
| 2. Houses again | every house beside the real one, marked | `place-match` A | no 0, no 1 near the action |
| 3. Roads and small things | road, lines, stops, lamps, benches, trees, parked cars | `place-match` B | every row of its list answered |
| 4. Life | plan, first rough video, what is boring, second video | `reel-life` | its "good enough" line |
| 5. Film | F's yes, Max on the Mac, winter version | `shoot-video` | |

- Passes 2 and 3 run on the joined picture, before F sees it. F is shown the place after pass 3, and moving after pass 4.
- Pass 4's plan and first rough video start during pass 1 (step 2's grey-box loop). It must not wait for merges.
- A model that a later pass finds missing is built without asking.
- Each pass is a fresh thread when the place is big; the ledger folder holds `shots.md`, `passes.md` and `life.md`, so the next one starts from files.
- F's pins come on top: they are fixed first, and what he pinned is looked for in the other places too.

## 1. Read the frame (cloud, minutes)

```zsh
python3 -I tools/reel_frame.py SHOT.png --sites=build/models/sites.json --zones=build/models/zones.json --out=DIR
```

It reads the code strip in the shot and writes `frame.md` (houses by share with READY / CHECK /
MODEL, open ground A, B, C.., streets and tracks in sight, stops, doors) and `labels.png`. Known gaps: Old Town houses
show as MODEL (they have their own painter), new blocks inside one site (Towarowa 22) are not
listed, trees and river bridges are not in the depth picture. So **look at the picture**: name what
is behind every number and letter, and list what looks wrong (cut signs, black windows, blank
walls and roofs, fences that enclose nothing, crowns that hide the hero).
Check the reel map and earlier reels: has this place been shown, and what happened there?

## 1b. The real place through F's camera, before any idea

```zsh
node tools/tiles3d/render.mjs --slug=NAME --frame="FLAGS OF THE SHOT"      # ~1 min, refs/NAME/3dtiles/NAME_frame.png
python3 -I tools/reel_frame.py SHOT.png --real=refs/NAME/3dtiles/NAME_frame.png --out=refs/NAME/pairs
```

**Reuse a saved view first; one 3D Tiles session per place** (1,000 a month for the whole project, none left before 1 January 2027; skill `place-match`
says where saved views are). The first line renders the real place with the game's own camera; it lies over the shot house by house.
The second cuts both into 15 cells, side by side, and writes `compare.md`. **Look at all five sheets and fill
in every verdict**: right, or what differs and whose job it is. Cells, not houses: what a frame misses is
what no list names (yard houses, a tower behind a roof, a high wall drawn as lawn, a wood drawn as four trees).

- **READY, a photo-built site or "looks right" is not proof; only a filled-in cell is.** On Karowa the
  viaduct's road was half its width, and the Bristol passed by eye without its tall rear block.
- **Ground and trees are judged like houses**: height steps, walls, what the ground is made of, how much of it crowns hide.
- 3D views can be years old: Fabryka Norblina is still a ruin in them and Forest does not exist. A house newer than the view,
  or anything that looks like building work, is judged on dated photos only.
- Ground comes from street photos of the last two years (Mapillary works in the cloud), never from the 3D view alone:
  Plac Trzech Krzyzy still had its old car park there.
- Then the pack for each cell that is not right, in `refs/<slug>/`: 3D Tiles from four sides and the top,
  street photos (`tools/street_photos.py`), measured widths, what the place really is and who uses it
  (Karowa's "private garden with laundry" was a convent's). Note each photo's camera point and heading.
- A detail F asks for "as in reality" (tyre marks) is searched for first. Not in the photos: say so, call it a design choice.
- Look for an open pull request on the frame's houses before writing a job.
- Google pictures and the pair sheets stay in `refs/` (only step 3's three-panel picture for F leaves it); Mapillary photos go to `/mnt/project-files/refs/` with their SOURCES.md.
- F's season comes from the shot's date; green trees need `--season=summer`.

## 2. Decide, and write it on one page (no stop for F here)

**F's order of work (2026-12-22):** you identify every building, decide yourself what to model and what to add
so the place lives, build and join it all, then show F ONE before/after of the frame. F pins the exact fixes on it.
No approvals and no partial pictures before that. Only money, a real person or a changed frame is asked first.

The picture: a low-quality scout still of the event's key moment in the base season and in winter,
side by side, with the Instagram buttons drawn over it. It is for you: does the event read?
With it goes a grey-box loop: 7 to 12 s at low quality on today's map, unfinished houses and all. It shows
whether the event reads and the loop closes, which no still can, and it costs minutes, not modelling days.

- **Hero**: one thing, readable at phone size in one second. What hides it?
- **Houses**: first the hero, its outline and the action's ground, then what looks wrong; the rest by
  size: 2 % of the frame or next to the action = full model from the 3D Tiles with a night
  check; 0.5 to 2 % = real shape and photo fronts; less = right height, roof, colour, no black windows.
  The share is no excuse in the near half of the frame: no generic block, garage door or bare lawn stays there (F pinned each one).
- **Yards**: every patch gets an answer to "what is this, who uses it, what stands here".
  Every wall and fence starts and ends at something.
- **Life**: trams, buses, cyclists on the bike path, walkers not on it, dogs, groups who sit.
  Something is already moving inside the frame at 0.0.
- **One main event, and it is a big shape**: a vehicle, a group moving together, a light, something
  large. Pixels per metre = 1920 / frame height; people are 6 to 21 px, so a gesture or a dropped
  thing is invisible. A small joke is a bonus, never the story. Can the camera see it (roofs, trees)?
- **Loop**: spacing = speed x loop length (50 km/h, 7 s = 97 m), so the last frame flows
  into the first; the followers look identical, a unique thing leaves or returns. Sample time from the
  frame number and compare frame N with frame 0 (not exported twice). Test it before modelling.
- **Season and time**: the shot's time; summer or autumn as F chose; a winter version of the same
  script (bare trees, snow on roofs, coats, no parasols, what the place really does in winter).
- **Sound**: one track per source, no fades.
- Tone: affectionate, original brands, nothing funny at a memorial or about a church.

## 3. Split the work

One job = one owner thread = one PR into the game, never a film-only model. Hero and hard shapes: Opus.
Ordinary houses, yards, dressing: Sonnet from a written task with coordinates and a photo per side.
Gemini may model when F has said so for the reel: a short test run first, one house per run, the same pack and brief.

- Jobs come from the filled-in `compare.md`, all at once. A job names its cells, the site ids it may touch, and "done when".
- **Few map jobs.** Each job that edits centrum.json waits for the one before it (Karowa: three in a row, hours of
  queue). Put roads, paths and tree changes of one frame into one job where one owner can do it; new house sites need no queue.
- Road widths go first; trees and parked cars follow, because kerbs move.
- An owner's before/after is taken with F's flags and compared with `NAME_frame.png` again, not only with the old model.

Ledger: `/mnt/project-files/<reel>/shots.md` (place, x, z, cells, status, owner, sha, F's words the same hour).

**What F is shown: always these two pictures of a place** (F, 2026-12-23), also when a fix is shown again.

1. *What is what*: F's own screenshot and the new frame, **both with the same numbers** (F, 2026-12-23: "why not on the old one?"),
   and the names, so F can say "number 9". Positions come from `frame.json` (`px`), names from the ledger; check each tag sits on its house in both (` @ U V` moves it on the screenshot, ` @ -` leaves it out). About 15 to 20 rows.
2. *Before, after, real*: before, after and the real place from the same camera ("so that I see how it looks in life").

```zsh
python3 -I tools/reel_frame.py --numbered=/mnt/project-files/place-reels/numbered/NAME.jpg --shot=F_SHOT.png --frame=NEW.png \
  --key=/mnt/project-files/place-reels/numbered/NAME.txt --title="Plac Trzech Krzyży"      # rows: 0.52 0.24 Nowy Świat 2
python3 -I tools/reel_frame.py --triple=/mnt/project-files/place-reels/real-view/NAME.jpg --before=OLD.png --after=NEW.png \
  --real=refs/NAME/3dtiles/NAME_frame.png --title="Plac Trzech Krzyży" --note="the ground is OUT OF DATE, before the rebuild"
```

`--note` says what in the real view is old or another season, checked on dated photos. The picture holds Google imagery with its
credit line: it goes to F in this private project and to nobody else, never into the repo, a PR, the before/after gallery or a post.

One joined picture, never one branch's. Each job's branch lacks the others' work, and F
spent an evening pinning houses that were already rebuilt. Merge the ready branches into a local build (never
pushed), bake (a scratch copy of `bake_city.gd` with only the sectors round the frame: 4 minutes, not 20), shoot F's frame, and list under the picture what is still old in it. When F pins something: say what
the house is, whether it is fixed, and show that; a new fault goes to its owner with F's words the same minute.

## 4. Still, rough, final

1. One still on merged code: F's exact flags, `--camview=0`, `--prebuilt` (the runtime city can leave holes at the frame's edge), clock frozen, weather clear. Passes 2 and 3 are done on it, or F knows what is not right.
2. Rough video at low quality, at least twice (pass 4, skill `reel-life`). It may come earlier, from the joined local build: don't wait for the last merge to show motion. Check every frame for overlaps, for sun, for things that vanish.
3. F's one before/after, F's pins fixed; F says yes to the rough video, then Max on the Mac (skill `shoot-video`). Only the takes F named.
4. The winter version: still first, then video.

## What went wrong before

| Problem | Guard |
| --- | --- |
| Missing models found by filming | step 1 before any render |
| Wrong houses passed as "ready", F found them | 1b: same camera, every cell judged |
| F pinned houses that were already fixed | step 3: one joined picture |
| F could not tell from before and after what is true | step 3: the real place as the third panel |
| No motion for hours while models queue | step 2's grey-box loop, few map jobs |
| Place built once, never looked at again | passes 2 and 3 before F sees it |
| Lively on paper, empty on video | pass 4: the first video is for finding what is boring |
| Film-only models | step 3, merged first |
| Shadows creeping, clouds | frozen clock, locked weather, sun checked on the still |
| Cars through each other, buses and trams too | set paths; also buses, trams, couriers |
| Tables and parasols in snow | the winter script lists what leaves the frame |
| Unasked clips | only F's frame |
