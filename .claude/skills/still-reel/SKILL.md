---
name: still-reel
description: Turns a Promo Mode screenshot into a "still-shot" reel of Around Warsaw (one fixed camera, the city lives inside it) - lists every house and yard in the frame, decides what to build, and leads the repeated passes (place-match, reel-life) up to the film (shoot-video). Use when F sends screenshots for city reels, asks to analyse a frame, or asks for "one more reel like that".
---

# Still-shot reel: from a screenshot to a finished video

The frame is F's and never changes, to the pixel. We change what is in it. One place per thread.

## The passes (F, 2026-12-23: step by step, look again after each)

| Pass | What | Where | Ends when |
| --- | --- | --- | --- |
| 1. Remodel | read the frame, decide, build, join | steps 1 to 4 here | one joined picture, no generic house in the near half |
| 2. Houses again | every house beside the real one, marked | `place-match` A | `--marked` passes |
| 3. Roads and small things | road, lines, stops, lamps, benches, trees, parked cars | `place-match` B | every row answered |
| 4. Life | plan, rough video, what is boring, again | `reel-life` | its "good enough" line |
| 5. Film | Max on the Mac, then the winter version | `shoot-video` | F's yes |

- Two rounds a pass at most. F sees the place after pass 3 and the moving draft after pass 4, not before.
- Load a pass's skill when that pass starts, not all at once. A pass that starts after a long build gets a fresh thread; the ledger folder is its brief.
- Pass 4's plan and rough video start during pass 1, on today's map. They don't wait for merges.
- Ledger folder `/mnt/project-files/place-reels/<slug>/`: `shots.md` (place, x, z, owner, sha, F's words the same hour), `passes.md`, `life.md`.
- Ask F only about money, a real person or another frame. What is missing gets built without asking.

## 1. Read the frame

```zsh
python3 -I tools/reel_frame.py SHOT.png --sites=build/models/sites.json --zones=build/models/zones.json --out=DIR
```

`frame.md` lists houses by share (READY / CHECK / MODEL), ground, streets, stops; `labels.png` has the numbers. It misses Old Town houses, new
blocks inside one site, trees and river bridges, so name what is behind every number yourself and list what looks wrong. Add `--camview=0` to every
game run. Has the place been in a reel already? Is there an open pull request on its houses?

## 2. The real place through F's camera

```zsh
node tools/tiles3d/render.mjs --slug=NAME --frame="FLAGS"      # only if no saved view exists: skill place-match, "Reuse the real view"
python3 -I tools/reel_frame.py SHOT.png --real=refs/NAME/3dtiles/NAME_frame.png --out=refs/NAME/pairs
```

Look at all five sheets, cell by cell (cells, because what is missing is on no list: yard houses, a tower behind a roof, a high wall drawn as lawn).
Write every cell that is not right into `shots.md` with its job; "READY" and "looks right" are not proof.
The view can be years old: ground, building sites and new houses are judged on street photos of the last two years. Google pictures stay in `refs/`.
For each thing to build, make the pack of `model-from-photos` and note what the place really is and who uses it.

## 3. Decide, one page

- **Hero**: one thing, readable at phone size in a second. What hides it?
- **Houses**: 2 % of the frame or next to the action = full model; 0.5 to 2 % = real shape and photo fronts; less = right height, roof, colour.
  In the near half nothing generic stays, whatever its share.
- **Yards**: what is it, who uses it, what stands there. Every wall starts and ends at something.
- **Event**: a big shape (vehicle, group, light). Pixels per metre = 1920 / frame height; a person is 6 to 21 px, so a gesture is invisible.
- **Loop**: spacing = speed x loop length, and the last frame flows into the first. Test it in grey boxes before modelling.
- **Traffic**: which vehicles may use each street, and which way: the street card of `reel-life` 1b, checked by `tools/reel_traffic.py`.
- **Season**: the shot's time; green trees need `--season=summer`; the winter script lists what leaves the frame (parasols) and what comes.
- Tone: skill `warsaw-tone`; nothing funny at a memorial or about a church.

## 4. Build, join, show

- One job = one owner = one PR into the game, never film-only. Opus: hero and hard shapes. Sonnet: the rest, with coordinates and a photo per side.
- All road, path, ground and tree changes of the frame go into **one** map job: each centrum.json job waits for the one before. Widths first, trees after.
- **Join before judging**: merge the ready branches into a local build, bake only the sectors round the frame (4 minutes, not 20), shoot with `--prebuilt`.
  Never show F one branch: he spent an evening pinning houses that were already rebuilt.
- F gets exactly two pictures, made again after every fix:

```zsh
python3 -I tools/reel_frame.py --numbered=/mnt/project-files/place-reels/numbered/NAME.jpg --shot=F_SHOT.png --frame=NEW.png --key=KEY.txt --title="..."
python3 -I tools/reel_frame.py --triple=/mnt/project-files/place-reels/real-view/NAME.jpg --before=OLD.png --after=NEW.png --real=VIEW.png --title="..." --note="..."
```

  The first has the same numbers on his screenshot and on the new frame (`KEY.txt`: `0.52 0.24 Name`, ` @ U V` when it sits elsewhere on the old one,
  ` @ -` when it wasn't there). The second is before, after, real; `--note` says what is out of date in the real view. It holds Google imagery: for F only.
- F pins something: say what it is and whether it is fixed, give it to its owner the same minute, and look for the same fault in the other places.
