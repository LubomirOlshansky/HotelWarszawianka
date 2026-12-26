# Kemal's sheets (the counter and the sticker at his window, game/art/kemal)

Drawn by Codex with `tools/pixel_scenes/ask_codex.sh`, put on the grid with `snap.py`, then joined by a
small script (signs, prices, sticker letters, sleeve colours, TV frames). The raw pictures, the snapped
sheets and both scripts (`film.py` the parts, `bake.py` the sheets) are in the project's files:
`/mnt/project-files/pixel-scenes/kemal/`. `game/scripts/kemal_scene.gd` is the one owner of the sheets and
holds their cell sizes.

- `inside.png` the shop: the meat is the Palace of Culture, the gold-framed boar, the board. The prices are
  painted: change one in `data/kebab_stand.json` and the picture has to follow (`check_kebab_stand` says so).
- `parts.png` what changes in it: the meat eaten down to the spire, the crossed-out note, the glow, the tip jar,
  the sticker. `tv.png` 32 frames from our own cow scene, for the screen on the wall.
- `kemal.png` eight poses, `carve.png` four at the spit, `bust.png` six faces, `far.png` him from the street.
- `outside.png`, `street.png`, `riders.png`, `queue_far.png`, `boar.png` the street and the queue.
- `glass.png`, `hand.png` the window from outside; row 2 of the hands is Kebabulo's.
- `pour.png`, `dish.png`, `bottle.png`, `sleeve.png` the sauce close up; the sauce itself is drawn in code.

An invented man of about 45: short grey-black hair, stubble, black T-shirt, navy apron, a towel on the shoulder.
Letters are IBM Plex Sans, the big sign Pixelify Sans with a redrawn B (in the normal one KEBAB reads KEGAG).
