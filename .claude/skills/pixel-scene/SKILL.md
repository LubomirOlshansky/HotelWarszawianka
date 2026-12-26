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

1. **One pixel size in a picture.** Films 192 x 88, playable games 216 rows high (they must show more at once). Nothing is rotated, scaled or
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
and moved by code (step 3a). Never from our 3D models; the exception is the cow's film, and the cow herself keeps her look in any scene (F, 2026-12-24).

Measure it: `python3 tools/pixel_scenes/style_check.py FILE.png|FRAMES.npz` (one grid, flat colours, lone pixels, the ink line round a clear PNG).
Games import `Sprite`, the palette and the letters from `draw.py`; those names stay.

## What makes a scene good

**New scenes are drawn, in big pixels, like Oskar's goal film.** F on it (2026-12-24): "much better, and we can write it down, to make
scenes in more or less this style". His first Oskar scenes, made from our 3D figures the way the cow's are, F called cringe and turned down.
The cow's film (`cow_roof`, `cow_beach`, `cow_clip`) is the exception: F likes it as it is, so it stays; steps 3b and 4 are for changing it.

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
- From our 3D: low camera, long lens (15-26°), figures over half the picture's height, the landmark clear between them. Keep the bottom fifth free of
  faces: the words stand there. Keep faces out of the top and bottom 6 % as well, a wide phone crops them.

## 3a. Draw it (new scenes, look A)

The pattern is `tools/pixel_scenes/smola.py` with its sheets in `art/smola/`; `draw.py` has the grid, palette, letters, `Sprite` and `save`.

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
5. **The movement is code**: swap poses on the beat, lift the body a point, fly, shake, open. An action needs the wind-up pose, the hit pose and what follows. Don't slide parts
   of a background: what stands behind them tears.
6. Look at a sheet with a picture from every shot, then at the moving film. A shot where nothing moves for half a second gets something. Keep the raw pictures in
   `/mnt/project-files/pixel-scenes/QUEST/raw/`; the snapped sheets go in the repo.

Small things (a ball, a badge, sparks, a sticker) are quicker in code: `Sprite` draws the line round them. Letters of 3 x 5 mix up M and N, K and H.
`pack.py --fps=12` takes the pictures as they are saved; about 100 of them take 0.3 MB. Go on with step 4 from there.

**A quest's invite** (invite_card.gd) is a film of about four seconds, 128 x 176, round and round: the mission's wide picture
with a slow camera, then the best moments of its scenes. `unpack.gd` writes a packed scene back out as pictures and
`invites.py` cuts the films from them. In a brief for the wide picture ask for "one continuous scene": "the subject in the middle
third" makes Codex draw three upright panels with visible seams.

## 3b. Draw it from our 3D (the cow's film)

```zsh
W=/tmp/pixel; P=tools/pixel_scenes
$P/run.sh start $W "X,Z,R;X,Z,R"                      # only the sectors in the picture, 1-3 min, once
$P/run.sh draw $W $P/scenes/NAME.gd - $W/NAME test    # every tenth picture, seconds; look at them
$P/run.sh draw $W $P/scenes/NAME.gd - $W/NAME         # all of them
$P/run.sh quit $W
```

- A scene script has `static func go(tree, stage)`: `kit.gd` gives the city and the actors the same camera, `background` draws the city
  with the actors' shadows only, `shoot` the actors alone. `cast.gd` has jointed people (big heads, few colours) and the parts to dress more.
- 10 pictures a second, 50-60 pictures. Move whole poses (`K.key`), hold them, and give each beat one clear gesture.
- Redraw the background only when shadows really move: that is what makes a file big.
- Glasses, ropes and hands thinner than about 0.05 m at 8 m from the camera break up: make them thicker than life.
- The actors are drawn alone, so the ground can't hide what sinks into it: `K.mask_below(act, 0.05)` under anyone who lies or kneels.
- Hands must touch what they hold and shoes must be inside the picture; both slipped through the cow's first version.
- What is wrong with a figure is fixed on the 3D figure, not on the pixels: one change reaches every picture. Aseprite was tried
  (2026-12-23) and only won on single faces.

## 4. To pixels, and into the game

```zsh
python3 $P/cow.py $W $W/frames.npz                    # your own copy of it: sky, bubbles, titles for this scene
python3 $P/pack.py $W/frames.npz NAME $W/pack/NAME
godot --headless --path game --script $PWD/$P/pack.gd -- --nosave --in=$W/pack/NAME --out=res://art/scenes/NAME.res
```

- Made from our 3D, the look is fixed: 768 x 352 ("finer pixels", F's pick over 384 x 176), about 130 colours, ink line round figures, painted sky in bands.
  Titles in IBM Plex, not Pixelify Sans: its Z reads as an 8.
- Then a row in `game/data/pixel_scenes.json` (when each line starts; `side` moves the words off what lies in the middle), the words in `dialogue.json` group `pixel_scenes` (a new speaker
  also needs `who_NAME` there and a colour in `pixel_scene.gd` TINTS), and `play_scenes(["NAME"], then)` in the activity.
- Call it only when nobody is steering: after a call is taken, after the pay. The game stands still under it and `then` always comes.
- The scene goes beside the HUD (`activity.gd` `_raise` does it). Under an activity that lives in the city's viewport it is drawn where nobody sees it: a grey screen.

## 5. Someone who talks and asks (pixel_talk.gd)

A big face on the left, the question and up to three answers on the right (Smoła's bouncer, `rave.gd` `_open_face`). Draw four loops that all start and end near the
same picture: NAME_wait (breathes, blinks, looks you over), NAME_ask, NAME_good, NAME_bad, with the right half of the picture calm and dark (x over 100).
The activity makes a `PixelTalk`, shows it with `show_talk(talk, then)` and calls `talk.ask(...)`; `answered` comes when the face has reacted. The card stays as the
way for the autopilot and the checks.

## 6. Done means

- `python3 $P/style_check.py $W/frames.npz` passes.
- `tools/verify.sh --only=pixelscenes`, plus the activity's own step.
- An agent that didn't build it looks at stills of every beat at phone size (2532 x 1170 and 1334 x 750) and says what happens in them
  without being told. If it can't, fix the story, not the pixels.
- Played in the real game, once to the end and once skipped. F gets the scenes as one short video.
