---
name: pixel-scene
description: The one pixel-art style of Around Warsaw, and how to make things in it - quest scenes (cut-scenes, intros, endings, a character who talks and asks), pixel mini-games (the club, padel) and their characters - with the palette, sizes, line, movement, the drawing kit (tools/pixel_scenes/), the style check, packing and the calls from an activity (pixel_scene.gd). Use before drawing or changing ANY pixel art or pixel animation for the game, when asked for a pixel scene, character or mini-game look, and to change one of the cow's scenes.
---

# Pixel scene: a quest's short film

F, 2026-12-23: quests get short pixel scenes; they must look good, not crooked, and the place must be recognisable.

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
7. **Big simple faces**: hair, skin, one mark that names the person. The head is a quarter to a third of the height up to 40 points, about a fifth on
   taller figures. No lone pixels but an eye, a glint, a spark.
8. **The place in 3-5 shapes** that name it, darker or flatter than the actors.

Figures are drawn by script from joints, never made from our 3D models. The exception is the cow's film, and the cow herself keeps her look in any scene
(F, 2026-12-24).

Measure it: `python3 tools/pixel_scenes/style_check.py FILE.png|FRAMES.npz` (one grid, flat colours, lone pixels, the ink line round a clear PNG).
Games import `Sprite`, the palette and the letters from `draw.py`; those names stay.

An option F hasn't picked yet: places, close-ups and pose sheets drawn by Codex with a picture of ours as the style, then forced onto our grid and one palette
by a script (tested 2026-12-24). The movement is still code. Rules 1 to 8 hold for those too.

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

- One joke per quest, told in 5-12 s: the problem before the mission, the punchline after it. Someone wants something, and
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

## 3a. Draw it by hand (new scenes)

`tools/pixel_scenes/draw.py` has the parts (figure, ball, letters, word, confetti, save); `oskar.py` is the pattern.

- The place first: take a game shot or a photo from the real spot, and keep only the 3-5 shapes that name it. The Palace needs its spire,
  its side turrets and about 20 rows of sky, or it is a blob.
- A figure is joints and angles, not separate drawings: a stride is a sine over about 5 pictures. Try each figure alone at 8x first.
- Arms up in side view cover the face, so people who cheer face us. A thing that is missed must be missed by a clear hand's width.
- Letters of 3 x 5 mix up M and N, K and H; a G needs an open gap or it reads as C. A ball of radius 3 or 4 needs its own simple drawing.
- Look at a sheet with a picture from every shot, then at the moving film. A shot where nothing moves for half a second gets something.
- `pack.py --fps=12` takes the pictures as they are saved; about 130 of them take 0.3 MB. Go on with step 4 from there.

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

## 5. Done means

- `python3 $P/style_check.py $W/frames.npz` passes.

- `tools/verify.sh --only=pixelscenes`, plus the activity's own step.
- An agent that didn't build it looks at stills of every beat at phone size (2532 x 1170 and 1334 x 750) and says what happens in them
  without being told. If it can't, fix the story, not the pixels.
- Played in the real game, once to the end and once skipped. F gets the scenes as one short video.
