---
name: pixel-scene
description: Makes a short pixel-art scene for a quest of Around Warsaw out of the game's own 3D city, characters and props - story and words, camera on a recognisable place, posed figures, the conversion to pixels, packing and the call from the activity (pixel_scene.gd, tools/pixel_scenes/). Use when asked for a cut-scene, pixel scene, intro or ending of a quest, or to change one of the cow's scenes.
---

# Pixel scene: a quest's short film from our own models

F, 2026-12-23: quests get short pixel scenes; they must look good, not crooked, and the place must be recognisable. The
cow's three (`cow_roof`, `cow_beach`, `cow_clip`) are the pattern: `tools/pixel_scenes/scenes/`, `cow.py`.

## 1. The story, before any picture

- One joke per quest, told in 5-6 s scenes: the problem before the mission, the punchline after it. Someone wants something, and
  the player's job is why it happens. "What is this scene for?" was F's first question about a draft without words.
- City lore, not a type. A milk inspector was "too generic"; a rapper from Praga filming a cow on a roof was "so cringe I like it".
- One short line per beat (under 40 letters), who says it in colour; the picture carries the rest, with an icon in a bubble where it helps.
  Words follow skill `warsaw-tone`: Polish and English, parody only, no real person's likeness.
- Write the beats as a table (second, who, what is seen, the line) before building.

## 2. The place

- Pick a real spot whose silhouette names it (the Palace, the Mermaid, a bridge), and check the camera's line: from the roof of
  Chałubińskiego 8 a tower's mast stands in front of the Palace unless the camera is on the west side.
- Low camera, long lens (15-26°), figures over half the picture's height, the landmark clear between them. Keep the bottom fifth free of
  faces: the words stand there. Keep faces out of the top and bottom 6 % as well, a wide phone crops them.

## 3. Draw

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

- The look is fixed: 768 x 352 ("finer pixels", F's pick over 384 x 176), about 130 colours, ink line round figures, painted sky in bands.
  Titles in IBM Plex, not Pixelify Sans: its Z reads as an 8.
- Then a row in `game/data/pixel_scenes.json` (when each line starts; `side` moves the words off what lies in the middle), the words in `dialogue.json` group `pixel_scenes` (a new speaker
  also needs `who_NAME` there and a colour in `pixel_scene.gd` TINTS), and `play_scenes(["NAME"], then)` in the activity.
- Call it only when nobody is steering: after a call is taken, after the pay. The game stands still under it and `then` always comes.

## 5. Done means

- `tools/verify.sh --only=pixelscenes`, plus the activity's own step.
- An agent that didn't build it looks at stills of every beat at phone size (2532 x 1170 and 1334 x 750) and says what happens in them
  without being told. If it can't, fix the story, not the pixels.
- Played in the real game, once to the end and once skipped. F gets the scenes as one short video.
