---
name: reel-check
description: The gate every Around Warsaw reel passes before F sees it, draft or final - tools/reel_check.py finds things that vanish or pop up, a wrong length, a quiet or dead first second, frozen and soft pictures; then a viewer who doesn't know the story says what they see; then F's own words are ticked off one by one with the second in the video. Use before sending F any reel, clip, draft or new version of one, and when F asks why a video keeps coming back.
---

# Reel check: what F would send back, found first

Fifteen reel threads came back for the same few reasons (`docs/research/2026-12-26-reel-rounds.md`), and most of them were in the file we sent. Ten minutes here
save a round. Fix what you find, then send one version, not a version and a list of its faults.

## 1. The tool

```zsh
python3 -I tools/reel_check.py CUT.mp4 --type=place|event|night|gameplay|before-after [--draft] [--no-song]
```

Give it the cut **without words on it**: captions pop up too. A FAIL is fixed. A length outside the type is fine only when F asked for it.
Then open the three sheets in `build/reel/check/NAME/`:

- **suspects.jpg**, a row for each thing that came or went in one step. For each row write what it is: a lamp, a firework, a reflection, or a fault. A car,
  a person or an animal that goes while in the picture is a fault: another take or an earlier cut, and the rig's cause is fixed (`shoot-video`).
- **first.jpg**, the first two seconds: does something move, is the hero there, is it Warsaw?
- **shots.jpg**, the middle of every shot: two neighbours that look alike, one far too dark, a shot in which you must search for the car.

It misses slow fades, small things in a fast shot, a car that drives through another one, and anything wrong with the idea. So:

## 2. Your own eyes, once per question

Watch it whole once per line, at phone size with sound. Close things and models at full size.

1. **Does anything go through anything?** Follow each car from where it comes in to where it leaves: other cars, tram, fence, road, people.
2. **Close to the lens**: everything taller than a tenth of the picture, beside a photo of the real thing. Boxes? Wheels on the road?
3. **Street sense**: right side, right way, vehicles that may be there, people on pavements (`tools/reel_traffic.py` for a posed cast).
4. **Stray marks**: mission circles, quest givers, HUD, a sky full of stars, an unlit hero house, old square people, a model already replaced on main.
5. **Words**: read each aloud while it is up; right place and size, inside x 60-960 and y 250-1500; 5, B, C and Z readable.
6. **Sound**: something in the first second, no engine mess, the shout or joke heard over the music, a hard end.
7. **The build**: an up-to-date main with every part of the place merged? Summer and winter side by side where both exist.

## 3. A viewer who doesn't know

Agent `critic`, one run. Give it the video, the three sheets and only this: "You are scrolling Instagram and know nothing about this. What is it? Where? What happens, second by
second? Does that happen there in real life? Where would you scroll on? What looks broken or ugly?" Not your story, not F's words, not your worries.
If the answer isn't the idea's one sentence, the reel doesn't tell it: change the picture, don't add a caption. For a small fix of a version F has already seen, skip this step.

## 4. F's words, ticked off

In the ledger, one row per thing F asked for, in F's words:

| F said | Where in this version | Done |
| --- | --- | --- |

- A row without a second in the video is not done.
- Lay this version's `shots.jpg` beside that of the version F liked. Everything that differs must be a row above; put the rest back.
- F asked for a feeling ("dirty", "smooth", "more fun")? Write what you changed for it, and compare with the reference F sent.

## 5. Send

One video, attached, and two or three lines: what is new, what F should decide, and what is still weak if something is. Ask for a yes to the draft before
filming at Max. When F corrects something this skill could have caught, add it here (or to the tool) in the same thread, and take out a line that never finds anything.
