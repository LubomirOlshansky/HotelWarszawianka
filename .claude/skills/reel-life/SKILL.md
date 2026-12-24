---
name: reel-life
description: Brings a still-shot reel of Around Warsaw to life in rounds - writes the life plan, records a rough first video, finds what is boring, repeated or hidden in it with tools/reel_motion.py and a watch list, adds variety (other cars, a big slow thing, life in the dead corners), records again. Use when a reel place gets its moving cast, when a rough video exists, and when F says a video is boring or empty.
---

# Reel life: plan, record, find what is boring, record again

A plan on paper always looks lively. Karowa's had 20 small scenes; the first video showed a red van stealing the show from the
red car, four vans in a row, and 7 of 15 parts of the frame standing still. So the first video is a tool, not a result.

## 1. The plan (before any posing)

One table in the ledger folder, `life.md`. Every cell of the frame (A1 to C5) gets a row, also the quiet ones: "nothing, on purpose" is an answer.

| Cell | Second | What happens | How big (px) | Colour against its ground | Hidden by |
| --- | --- | --- | --- | --- | --- |

- **One hero**, with a colour that nothing else in the frame has, on screen at 0 s and in sight at least two thirds of the loop.
- **One big slow thing** (bus, tram, barge, crane, flock): people are 6 to 21 px, they are texture.
- **Small finds in different corners** (F, 2026-12-23: fun to look around in, so that the eye stops). About one per two cells.
- Cars: no two alike in a row; at least five colours and four shapes. Parked cars count.
- What locals really do here at this hour. Tone: skill `warsaw-tone`; nothing funny at a memorial or about a church.
- A model that is missing gets built (F, 2026-12-23: no need to ask). It goes into the game as a normal model, never film-only.

## 2. Record the first version

The posed rig: one file `game/data/still_reels/NAME.json`, format in the header of `game/scripts/still_reel.gd`, Karowa is the example.
Rough means rough: low quality, 540x960, 6 pictures a second (`--fixed-fps 6`) in the cloud. The log must say `layout OK`: nothing
overlaps, jumps or pops up in sight, and nobody crosses a fence, wall or house (`view` is F's frame; `behind` names what hides an entrance).
Cars park only in real bays: `clear` takes the map's parked car out, and the log says the bay is free. `--fixed-fps 1 --shots=10,12,..` gives a still a second in a minute.
Don't wait for the last house to merge; use the joined local build.
F never gets a rough cloud video as the reel: what he is sent is filmed on the Mac at Max (skill `shoot-video`).

## 3. Find what is boring

```zsh
python3 -I tools/reel_motion.py VIDEO.mp4 --out=DIR      # motion.md, heat.png, look_1.jpg ..
```

Read the table, then **look at every sheet**, then watch it once at phone size (about 7 cm wide). Answer each line in writing, with the second and the cell:

1. First 2 seconds: what moves, and is it the hero?
2. Where is my eye at 5, 10, 15, 20 s? If not on the hero, what took it (bigger, brighter, same colour)?
3. How long is the hero out of sight at a stretch? Over 4 s: move the tree, the way or the timing.
4. Which cells stand still for half the loop? Swaying trees don't count as life.
5. The calmest moment: is it a rest on purpose or a hole?
6. What is there twice: same car, same colour, same walker, same speed, everybody in step?
7. Which joke can't be read? Cut out the spot at full size. Dark on dark, too small, half behind a crown, over in a second.
8. Does anything react to anything (heads turn, a car waits, birds fly up)?
9. What would I show a friend? If nothing, the main event is wrong, not the details.

The first answer to a boring video is not more people. In this order: make the hero win, fix what is hidden, swap repeats, add one big thing, then
fill dead corners. Take out what does not read.

## 4. Record again

Change, record, run the same tool: the two tables side by side show whether it helped. **Two rounds**, then it goes to F with a list of what to look for.
Someone who didn't pose the cast answers the nine questions in round 2 (agent `art-director`, given the sheets and the questions, not your answers).
Good enough: hero in sight two thirds of the loop and never away over 4 s, no more than 4 of 15 cells still for half the loop (unless the plan says so),
no two equal vehicles in a row, every joke readable at full size.
F's own words about a video win over every line here.

Sound comes last and follows what is seen: one track per source, something to hear within the first second.
