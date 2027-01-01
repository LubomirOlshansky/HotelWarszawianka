---
name: pixel-scene
description: The one pixel-art style of Around Warsaw, and how to make things in it - quest scenes (cut-scenes, intros, endings, a character who talks and asks), pixel mini-games (the club, padel) and their characters - with the palette, sizes, line, movement, the drawing kit (tools/pixel_scenes/), the style check, packing and the calls from an activity (pixel_scene.gd, pixel_talk.gd). Use before drawing or changing ANY pixel art or pixel animation for the game, when asked for a pixel scene, character or mini-game look, and to change one of the cow's scenes.
---

# Pixel scene: a quest's short film

F, 2026-12-23: quests get short pixel scenes; they must look good, not crooked, and the place must be recognisable.

**Tone first.** What happens in a scene, and how people behave in it, follows "The tone of our stories" in the core design document:
https://claude.ai/artifact/KyiGE7BN8eZNBhmxe5g2G3. Read it before the story; the rules live there and are not repeated here. F turned down the first Smolna door
(2026-12-24) as a cardboard thing for children: laughing grannies, punks, a bouncer pulling faces, garlic jokes. The second one is the example to follow.

## One style (scenes, mini-games, characters)

F, 2026-12-24: all the pixel animation in one style. These eight rules hold for everything drawn in pixels; a picture that needs to break one
changes the rule here first.

1. **One pixel size in a picture.** Films 192 x 88, or 480 x 222 when a whole place and its small things are the joke (the cow's film; its close-ups are 240 x 111 at twice the size), playable games 216 rows high (they must show more at once). Nothing is rotated, scaled or
   smoothed after it is drawn, letters included: a close-up is drawn big from the start, not enlarged. (Quarter turns are fine.)
2. **One line.** INK (22, 24, 40), one point thick, all the way round everything that moves or can be hit. Nothing in the background gets it, the
   far crowd neither. That is what makes the actors stand out. Light rims go inside the line.
3. **One palette.** The colours of `draw.py`, plus about ten of the place. Two tones a surface; a third, as light or rim, only on figures over
   48 points. A shadow shifts towards blue or violet, a light towards yellow; it is not the same colour made darker.
4. **Flat bands.** Sky and big glows are bands of flat colour with a dithered seam (one row in a film, two in a game). No other dithering, no
   gradients, no half-clear pixels but a flat shadow under the feet.
5. **One light.** At most one warm and one cold light in a picture, from the same sides in the whole shot.
6. **12 pictures a second**, sprites too. Every action has a wind-up, the hit and a follow-through; the hit gets flat speed lines, sparks or dust in 2-3 colours.
   A run is 8 pictures: the body 1-2 points lower on each footfall, arms opposite the legs, head and shoulders one picture later.
7. **Real people.** In drawn scenes true proportions, about seven heads tall, ordinary clothes, calm faces; a feeling is a blink, a look aside, a pause. In a game,
   where a figure has to be read at 30 points, the head may be a quarter of the height. Hair, skin, one mark that names the person. No lone pixels but an eye, a glint, a spark.
8. **The place in 3-5 shapes** that name it, darker or flatter than the actors.

**Look A** (F picked it on 2026-12-24, "but real places must be the reference"): places, faces and pose sheets are drawn by Codex, put on our grid by a script,
and moved by code (step 3). Never from our 3D models. The cow herself keeps her look in any scene (F, 2026-12-24).

Measure it: `python3 tools/pixel_scenes/style_check.py FILE.png|FRAMES.npz` (one grid, flat colours, lone pixels, the ink line round a clear PNG).
Games import `Sprite`, the palette and the letters from `draw.py`; those names stay.

## What makes a scene good

**New scenes are drawn, in big pixels, like Oskar's goal film.** F on it (2026-12-24): "much better, and we can write it down, to make
scenes in more or less this style". His first Oskar scenes, made from our 3D figures, F called cringe and turned down.
The cow's film (`cow_roof`, `cow_beach`, `cow_clip`) was made that way too, until F had it redrawn in look A (2026-12-26, `cow.py`): richer places,
and a joke that is seen before anyone speaks (a boar with paper horns taped on stands in for the cow, and nobody but the rapper minds).

What makes the goal film work:

- **Real pixels.** Rules 1 to 4 above; each point is 4 x 4 in the player's 768 x 352. A sky of 5 bands with a dithered row between them.
- **Something happens in every shot.** Seven shots of 0.8 to 2.8 s with hard cuts, one action each: he comes down on the sofa, runs, jumps a tackle, the boot hits the ball,
  the keeper dives too late, the stand goes wild, he slides on his knees. The action is shown, not talked about.
- **Shots change size.** Wide, wide, a boot that fills the screen, the goal, the crowd with GOOOL! across it, wide again.
- **It moves all the time.** 12 pictures a second: speed lines, grass kicked up, fans that jump, confetti, a ball that spins.
- **The place in a few shapes.** The Palace as a dark outline on a sunset in bands, the stadium's white wavy roof, green stands, parody
  boards round the pitch (BIEDRONIX, KEBAB FM, FROGS). The same place stays behind every wide shot.
- **Hardly any words.** The scoreboard and one shout tell it. The joke is in the picture (a striker delivered on his sofa).
- **Faces of 6-8 pixels:** hair, skin, one mark that names the person (Oskar's orange hair and yellow glasses).

## 1. The story, before any picture

- One strange thing per scene, told in 5-12 s with a straight face: the problem before the mission, the punchline after it. Someone wants something, and
  the player's job is why it happens. "What is this scene for?" was F's first question about a draft without words.
- City lore, not a type. A milk inspector was "too generic"; a rapper from Praga filming a cow on a roof was "so cringe I like it".
- The picture tells it. Words only where it can't: one short line per beat (under 40 letters), who says it in colour, or an icon in a bubble.
  Words follow skill `warsaw-tone`: Polish and English, parody only, no real person's likeness.
- Write the beats as a table (second, who, what is seen, the line) before building.

## 2. The place

- Pick a real spot whose silhouette names it (the Palace, the Mermaid, a bridge), and check the camera's line: from the roof of
  Chałubińskiego 8 a tower's mast stands in front of the Palace unless the camera is on the west side.
- Low view, figures over half the picture's height in close shots, the landmark clear between them. Keep the bottom fifth free of
  faces: the words stand there. Keep faces out of the top and bottom 6 % as well, a wide phone crops them.

## 3. Draw it (look A)

The pattern is `tools/pixel_scenes/hero.py` (`first.py`, `quests.py`) with its sheets in `art/hero/`: people who move and act, a camera that
moves, close and wide shots. `act.py` is the kit for that (`cells`, `pin`, `put`, `lay`, `lean`, `ease`, `at`, `settle`, `glow`, `shadow`, `cast`, `calm`, `mend`, `film`);
`draw.py` has the grid, palette, letters, `Sprite` and `save`. (`smola.py` is the older way: good places, but only a few poses.)

1. **The real place is required.** Get a photo of the spot (`python3 -I tools/street_photos.py X Z --r=45 --slug=NAME`; Mapillary's `thumb_original_url` is
   far sharper than the 1024 px the tool saves) or a game shot from it. Photos stay in `refs/`, never in the repo. No photo, no game shot: no picture.
2. **The place.** `ask_codex.sh OUT.png "Draw THIS house faithfully, not a generic one: ..." art/smola/gate_open.png PHOTO.jpg`, with its 8 to 10 features in words, and
   "no people, no cars, no letters, no digits". Something that opens: a second call that edits only that part; take just its rectangle, so the rest stays the same pixel
   for pixel. Signs and digits are drawn in code. Draw it wider than one picture (288 points), then two shots can frame it differently.
3. **People.** Pose sheets: "equal cells, the SAME man in every cell, feet on one line, background flat pure magenta #FF00FF", 6 to 10 poses. A face: a bust of about 90
   points, 6 moods in 3 x 2 cells. Always attach the first sheet of that person to the next one, or the face changes. The words that gave real people:
   "real, ordinary people in Warsaw, true adult proportions, about seven heads tall, sober documentary mood, calm neutral faces. NOT cartoon: no big heads, no big
   noses, no exaggerated muscles, no grimaces". Say that the first attached picture gives only the pixel size, the light and the palette, or its faces come along.
4. **On the grid.** `snap.py RAW.png art/QUEST/NAME.png --scale=PX --cells=4x2` (`--scale` = the height of a figure in the raw picture / the points you want: people 36-40, a giant
   56, a face 90; `--cut` for busts; `--night` for a night street). View it at 8x: count the poses, a sheet can come with one too many or repeat itself.
5. **Movement: a full sheet for every person who acts.** This step is not optional. F turned down five films on 2026-12-31 ("weak", "jerky") that swapped two or three poses
   on the beat. They had passed the style check and looked fine as stills: neither shows movement.
   - One sheet is **one movement of one person in 8 neighbouring pictures**. The prompt that works: "ANIMATION sheet: consecutive frames of ONE movement, the same
     person at exactly the same size and place in every cell, only what is named moves", then each cell by number: "1 the hand near the chin; 2 the forearm goes down, the hand
     opens; ...". A walk is spelled out too: contact, down, passing, up, then the other leg.
   - Name what must not happen: an arm that is one straight bar, a hand without an arm, a second prop. A person who stands goes down to the knees, not to the ribs.
   - Attach the last sheet of the same person **and** the picture of the prop they hold. One prop has one drawing in all shots.
   - Keep the sheet uncropped and `pin` it by the point on the ground, or the body jumps with every raised arm. View it at 8x first.
   - The timing is a hand-made table, `at(((0, 0), (3, 1), (4, 2), ...), f)`: slow wind-up, one or two pictures for the act, a long settle. A gesture somebody has to
     read stays 6 to 8 pictures; two pictures read as a twitch.
   - The ground moves as fast as the feet: a step of 40 points in 4 pictures is 10 points a picture. Otherwise he skates.
6. **Acting.** Each shot has one person who wants something and one who answers: he looks, stops, then acts. The eyes go first, then the head, then the hand. Whoever isn't
   acting breathes, blinks or goes on with a small job.
7. **The camera and the room.** Every shot has a slow push, pan or drift (`ease`), layers at their own speed, and something alive behind: steam, leaves, lights, water, a plant.
   Figures fill at least half the height; show the hand, not the crowd. Nothing black goes past right before the camera: a post that sweeps by reads as a broken picture.
   Two places at once (a call, a phone's screen) are a slanted split, not a cut.
8. **Words.** A line stays at least 1.5 s, one of over 30 letters about 2, and never across a cut that changes who speaks. If the line covers what happens, move it (`"top"`, `"left"`, `"right"`).
9. A shot where nothing moves for half a second gets something. How many pictures repeat the one before (`film` prints it) is **a hint where to look, never a limit**: the cow's films,
   which F likes best, repeat 50 to 81 %. Keep the raw pictures in `/mnt/project-files/pixel-scenes/QUEST/raw/`; the snapped sheets go in the repo.

Small things (a ball, a badge, sparks, a sticker) are quicker in code: `Sprite` draws the line round them. Letters of 3 x 5 mix up M and N, K and H.
`pack.py --fps=12` takes the pictures as they are saved; about 100 of them take 0.3 MB. Go on with step 4 from there.

**A quest's invite** (invite_card.gd) is a film of about four seconds, 128 x 176, round and round: the mission's wide picture
with a slow camera, then the best moments of its scenes. `unpack.gd` writes a packed scene back out as pictures and
`invites.py` cuts the films from them. In a brief for the wide picture ask for "one continuous scene": "the subject in the middle
third" makes Codex draw three upright panels with visible seams.

## 4. Into the game

```zsh
P=tools/pixel_scenes; W=/tmp/pixel
python3 $P/QUEST.py $W/frames.npz
python3 $P/pack.py $W/frames.npz NAME $W/pack/NAME --fps=12
godot --headless --path game --script $PWD/$P/pack.gd -- --nosave --in=$W/pack/NAME --out=res://art/scenes/NAME.res
```

- Titles in IBM Plex, not Pixelify Sans: its Z reads as an 8. Only names are drawn into a picture; anything that is said or read comes in two languages.
- Then a row in `game/data/pixel_scenes.json` (when each line starts; `side` moves the words off what lies in the middle, for the scene or one line; `notes` are a time card and comments under a video), the words in `dialogue.json` group `pixel_scenes` (a new speaker
  also needs `who_NAME` there and a colour in `pixel_scene.gd` TINTS), and `play_scenes(["NAME"], then)` in the activity.
- Call it only when nobody is steering: after a call is taken, after the pay. The game stands still under it and `then` always comes.
- The scene goes beside the HUD (`activity.gd` `_raise` does it). Under an activity that lives in the city's viewport it is drawn where nobody sees it: a grey screen.

## 5. Someone who talks and asks (pixel_talk.gd)

A big face on the left, the question and up to three answers on the right (Smoła's bouncer, `rave.gd` `_open_face`). Draw four loops that all start and end near the
same picture: NAME_wait (breathes, blinks, looks you over), NAME_ask, NAME_good, NAME_bad, with the right half of the picture calm and dark (x over 100).
The activity makes a `PixelTalk`, shows it with `show_talk(talk, then)` and calls `talk.ask(...)`; `answered` comes when the face has reacted. The card stays as the
way for the autopilot and the checks.

## 6. Before F sees it, and before the merge

The five films of the new opening went to F with the style check green and nobody had laid them beside a film he likes. So, in this order:

1. **Look at every picture yourself**, at 2x, in the order they play: hands and props first (who holds what, where does it go), then feet, then edges.
2. **Beside the drawn cow.** An agent that didn't build it (`critic`) gets the finished clips with words, F's own words, and `cow_roof` and `cow_clip` (drawn, F's pick of
   2026-12-31), and looks at full speed, then picture by picture. It gives each film a mark next to the cow's and **names its weakest second**. Weaker than the cow: fix that second and
   ask again, two rounds at most. A big or doubtful film goes to Astra as well, with our own pictures only.
3. **`crooked-check`** on the final clip, without telling it what changed. Then fix what it calls a 1, and the 2s that are quick.
4. Both verdicts, and what was left on purpose, go on the pull request (docs/QUALITY-GATES.md). F gets one short video, the old film above the new one when there was an old one.

## 7. Done means

- `python3 $P/style_check.py $W/frames.npz` passes.
- `tools/verify.sh --only=pixelscenes`, plus the activity's own step.
- An agent that didn't build it looks at every beat at phone size (2532 x 1170 and 1334 x 750) and says what happens in it
  without being told. If it can't, fix the story, not the pixels.
- Section 6 is done and its verdicts are on the pull request.
- Played in the real game, once to the end and once skipped.
