---
name: still-reel
description: Turns a Promo Mode screenshot into a "still-shot" reel of Around Warsaw (one fixed camera, the city lives inside it) - lists every house and yard in the frame, decides what to build, and leads the repeated passes (place-match, reel-life) up to the film (shoot-video). Use when F sends screenshots for city reels, asks to analyse a frame, or asks for "one more reel like that".
---

# Still-shot reel: from a screenshot to a finished video

The frame is F's and never changes, to the pixel. We change what is in it. One place per thread.

## The seven stages

| Stage | What | Where | Done when |
| --- | --- | --- | --- |
| 1. Frame read | houses, ground, what lives there, summer and winter | steps 1 to 3 here | `shots.md` and the two first pictures exist |
| 2. Houses and ground built | two pull requests, see step 4 | step 4, `model-from-photos` | no generic house in the near half of the joined picture |
| 3. Houses and small things checked again | every house beside the real one, then roads, stops, lamps, trees, parked cars | `place-match` A and B | `--marked` passes, `passes.md` written |
| 4. Moving draft | street card, plan, rough video, what is boring, again | `reel-life` | its "good enough" line, `life.md` written |
| 5. In the game | every branch of the place is on main | `still_place.py check` | it says so |
| 6. Summer reel filmed | Max on the Mac, from main | `shoot-video` | F's yes |
| 7. Winter reel filmed | same camera, own cast and light | step 5 here | F's yes |

- **Don't stop after stage 2 and don't wait for F between stages.** By 24 December 2026 ten places had stopped after their first before/after picture: none
  had run stage 3 or started stage 4. F gets the picture after stage 3 and the draft after stage 4; the next stage starts the same hour, and F's
  notes go in when they come. Waits only for F: the filmed reel, money, a real person, another frame.
- Before F sees the draft or a film: skill `reel-check`. The film is made at Max after F's yes to the draft.
- Two rounds a stage at most. Load a stage's skill when it starts, not all at once.
- Stage 4's plan and rough video start during stage 2, on today's map. They don't wait for merges.
- One place per thread. When a stage starts after a long build, ask the coordinator for a fresh thread; the ledger folder is its brief.

**The state file** says how far a place is: for the next thread, for F's reels page and for the film check. Make it first, change it in the same hour as the fact:

```zsh
python3 -I tools/still_place.py new /mnt/project-files/place-reels/SLUG/state.md SHOT.png --name="Plac Zamkowy"
python3 -I tools/still_place.py check /mnt/project-files/place-reels/*/state.md      # after git fetch origin main
```

Its Parts table gets a row the hour a branch starts, small fixes, gardens and other threads' branches too. Karowa was filmed from a joined branch and called
finished while its park, garden and small fixes were on branches nobody had merged; F found it in the game. Beside it in the same folder: `shots.md`
(what is in the frame, jobs, F's words), `passes.md`, `life.md`.

## 1. Read the frame

```zsh
python3 -I tools/reel_frame.py SHOT.png --sites=build/models/sites.json --zones=build/models/zones.json --out=DIR
```

`frame.md` lists houses by share (READY / CHECK / MODEL), ground, streets, stops; `labels.png` has the numbers. It misses Old Town houses, new
blocks inside one site, trees and river bridges, so name what is behind every number yourself and list what looks wrong. Add `--camview=0` to every
game run. Has the place been in a reel already? Is there an open pull request on its houses?

**Summer and winter, on the first day.** F wants both reels of every place, so look at both before deciding anything:

```zsh
python3 -I tools/bake_sectors.py && python3 -I tools/still_place.py bake STATE.md     # every sector the game loads for the frame: 5 minutes, not 20
python3 -I tools/still_place.py shot STATE.md /tmp/SLUG                                # summer/ and winter/, about 2 minutes each
```

A fresh cloud container first needs Godot 4.7.2 (`GODOT=`), `python3 -I tools/map_pack.py fetch` and one `--headless --path game --import`.
F's stamp is often a December date: the summer picture is taken on a Friday in August, since at weekends the office windows are dark.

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

- **Hero**: one thing, readable at phone size in a second. What hides it? Choose it with `ideas.md` beside this file: a real event of this place stretched a little, never a giant object from nowhere.
- **Houses**: 2 % of the frame or next to the action = full model; 0.5 to 2 % = real shape and photo fronts; less = right height, roof, colour.
  In the near half nothing generic stays, whatever its share.
- **Yards**: what is it, who uses it, what stands there. Every wall starts and ends at something.
- **Event**: a big shape (vehicle, group, light). Pixels per metre = 1920 / frame height; a person is 6 to 21 px, so a gesture is invisible.
- **Loop**: spacing = speed x loop length, and the last frame flows into the first. Test it in grey boxes before modelling.
- **Traffic**: which vehicles may use each street, and which way: the street card of `reel-life` 1b, checked by `tools/reel_traffic.py`.
- **Season**: two columns, summer and winter, for everything that isn't a building: what stands there, who is there, what the hero does. Green trees need `--season=summer`. See step 5.
- Tone: skill `warsaw-tone`; nothing funny at a memorial or about a church.

## 4. Build, join, show

- Into the game, never film-only. Opus: hero and hard shapes. Sonnet: the rest, with coordinates and a photo per side.
- **Two pull requests, not one** (24 December 2026). Every map change (`centrum.json`) makes all other open map PRs join, bake and run CI again, one after the
  other. St Florian, MDM and Hotel Warszawa mixed houses with ground, stood in that queue and took 27 to 33 hours to merge; three more places still stood in it.
  1. **Houses and life**: sites, fronts, the place script. No `centrum.json`, no other baked file. It waits for nobody: merge it as soon as it is green.
  2. **Ground**: roads, paths, trees, parked cars of the map, all in one pass file `tools/SLUG_ground.py`. Try it on your own bake, then hand the
     branch to the coordinator for the next map batch. Don't open a map PR of your own while others are in the queue.
- Before either push: `traps.md` beside this file. Each line cost some place a CI round.
- **Join before judging**: merge the ready branches into a local build, `still_place.py bake` and `shot`. Never show F one branch: that cost an evening of pins on
  houses that were already rebuilt. A joined branch is for looking and for the draft, never for the film.
- F gets exactly two pictures, made again after every fix:

```zsh
python3 -I tools/reel_frame.py --numbered=/mnt/project-files/place-reels/numbered/NAME.jpg --shot=F_SHOT.png --frame=NEW.png --key=KEY.txt --title="..."
python3 -I tools/reel_frame.py --triple=/mnt/project-files/place-reels/real-view/NAME.jpg --before=OLD.png --after=NEW.png --real=VIEW.png --title="..." --note="..."
```

  The first has the same numbers on his screenshot and on the new frame (`KEY.txt`: `0.52 0.24 Name`, ` @ U V` when it sits elsewhere on the old one,
  ` @ -` when it wasn't there). The second is before, after, real; `--note` says what is out of date in the real view. It holds Google imagery: for F only.
- F pins something: say what it is and whether it is fixed, give it to its owner the same minute, and look for the same fault in the other places.

## 5. Film, summer and winter

- `python3 -I tools/still_place.py film STATE.md` must say `OK to film` on the checkout that films: a commit of main, every part merged. No exception for "only a
  few bushes": what F posts has to be what a player finds.
- One command films every place; no film script of your own:

```zsh
python3 -I tools/still_place.py take STATE.md NAME OUT --rough                     # the draft, cloud, any branch, a minute or two
python3 -I tools/still_place.py take STATE.md NAME_winter OUT --season=winter      # the film, on the Mac: Max, lossless master, one encode
```

  It refuses a take with a layout fault, a bay that isn't free, a wrong size, repeated pictures, or a start (`--open`, 1.5 if you leave it out) that runs past the cast's `take` seconds. Name and music come after it: `reel-life` 5.
- **Winter is a second reel, not a filter**: same camera, its own cast file (`NAME_winter.json`), its own hero moment and small finds.
  - Leaves the frame: parasols, café gardens, open cars, mopeds, road bikes, summer clothes, leaves the hero was hidden behind.
  - Comes: coats and hats (`look`), what people here really do in the cold, cleared paths, steam, lit windows, Christmas lights only from December to February.
  - Clock: in December the sun is low from 14:00 and gone at 15:30. For a clear day try 10:45 first (sunnier on Karowa than 11:32), up to 12:30; 15:30 to
    16:30 on purpose for blue hour. Weather `clear`: F likes the sun, no falling snow.
  - The season flag does roofs, lawns, roads, parked cars, benches and bare trees by itself. The work is the cast (Karowa: about an hour, most of it looking);
    `still_reel_winter.gd`, once it is on main, has Karowa's plough, sledges, snowman and tree on a car.
  - Judge winter only at Max: at High and Low the snow is flat and grey. Max also renders in the cloud (a still in a minute, 8 seconds in about six), so drafts need no Mac.
  - White on white vanishes: put every pale prop (snowman, doves) in a patch of sun, or take a dark one (rooks). Snow half hides railings, so check that skis
    and sledges start on the right side of them.
- **Always name the season** (`--season=summer` or `winter`, never only a date): summer has no Christmas things, winter always has them; without the flag they
  follow the date (1 December to 14 February). A place's own summer things go through `pour_summer`, its Christmas pieces through `pour_xmas` and `part_xmas` (`place.gd`).
