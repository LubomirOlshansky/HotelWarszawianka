"""The little upright films on the quest invites (hud.gd `show_invite`): the mission's picture with a slow camera, then the
best moments of its films, about four seconds, round and round.

usage: python3 invites.py UNPACKED_DIR OUT.npz
UNPACKED_DIR is what unpack.gd wrote (oskar_pickup cow_beach smola_door smola_ask chairs_out). art/invites/ holds the
pictures: drawn by Codex (ask_codex.sh), put on the grid with `snap.py RAW OUT --scale=5.3333 --colours=48`.
OUT holds one film a mission for pack.py (--fps=12). Needs numpy and Pillow (never run by the game or by CI).
"""

import itertools
import json
import pathlib
import sys

import numpy as np
from PIL import Image

HERE = pathlib.Path(__file__).parent
W, H = 128, 176
## Mission: the picture's window (left edge, top edge) at the first and at the last of its frames, then the shots
## (film, first frame, last frame, left edge in the film's own points, points a square). A film drawn four to a point is shown two to a
## point here; the cow's fine pixels as they are.
FILMS = {
    "striker": ((84, 0), (74, 16), [("oskar_pickup", 47, 63, 51, 4), ("oskar_pickup", 98, 121, 50, 4)]),
    "cow": ((82, 44), (100, 46), [("cow_beach", 54, 76, 78, 1)]),
    "tajny": ((70, 0), (80, 16), []),
    "smola": ((80, 16), (80, 0), [("smola_door", 54, 74, 86, 4), ("smola_ask", 0, 13, 16, 4)]),
    "chairs": ((60, 0), (84, 16), [("chairs_out", 82, 114, 100, 4)]),
}
HOLD = 30  # pictures


def read_film(raw, sizes, film):
    return np.memmap(raw / f"{film}.rgb", np.uint8, "r", shape=tuple(sizes[film]) + (3,))


def picture(name, a, b, raw, sizes):
    if name == "cow":
        # Pan across the beach while she rests. The first lift belongs to the flown pickup.
        frames = read_film(raw, sizes, "cow_beach")[:HOLD]
    else:
        im = np.asarray(Image.open(HERE / "art/invites" / f"{name}.png").convert("RGB"))
        frames = itertools.repeat(im, HOLD)
    for i, im in enumerate(frames):
        k = i / (HOLD - 1)
        k = k * k * (3 - 2 * k)
        x, y = (round(p + (q - p) * k) for p, q in zip(a, b))
        yield im[y : y + H, x : x + W]


def shot(raw, sizes, film, first, last, left, point):
    a = read_film(raw, sizes, film)
    count, h, _ = sizes[film]
    for i in range(first, min(last, count - 1) + 1):
        if point == 4:
            yield a[i, ::4, ::4][:, left : left + W // 2].repeat(2, 0).repeat(2, 1)
        else:
            top = h - H - 24
            yield a[i, top : top + H, left : left + W]


def kebabulo():
    """Close up, before the Palm: his six faces from the tasting (art/kebabulo); he looks, puts the glasses on, bites, nods."""
    art = HERE / "../../game/art/tasting2"
    place = Image.open(art / "place.png").convert("RGB").crop((210, 0, 274, 88))
    faces = Image.open(art / "bust.png").convert("RGBA")
    beats = [(0, 5), (1, 8), (2, 18), (5, 6)]  # (face, pictures)
    for face, n in beats:
        cell = faces.crop((face % 3 * 88, face // 3 * 88, face % 3 * 88 + 88, face // 3 * 88 + 88))
        for i in range(n):
            im = place.copy()
            nod = (i // 2) % 2 if face == 2 else int(i == 0)
            im.paste(cell, (-12, 14 + nod), cell)
            yield np.asarray(im).repeat(2, 0).repeat(2, 1)


def main():
    raw = pathlib.Path(sys.argv[1])
    sizes = json.loads((raw / "sizes.json").read_text())
    out = {}
    for name, (a, b, shots) in FILMS.items():
        frames = list(picture(name, a, b, raw, sizes))
        for s in shots:
            frames += list(shot(raw, sizes, *s))
        if name == "tajny":
            frames += list(kebabulo())
        out[name] = np.array(frames)
        print(f"{name}: {len(frames)} pictures, {len(frames) / 12:.1f} s")
    np.savez(sys.argv[2], **out)


main()
