"""Measures pixel art against the one style of Around Warsaw (skill pixel-scene, "One style"): scenes, sheets, game art.

usage: python3 style_check.py FILE [FILE ...] [--point=N] [--colours=N] [--no-line]
FILE is a PNG, or a film (.npz of draw.py's `save`: every fifth picture of each scene is measured).
A PNG with clear parts is a sprite: its edge must be the ink line. `--point`: the size of one art pixel in the
file (found by itself when left out). `--colours`: the most colours one picture may have. `--no-line`: a sprite that is
part of the background. Prints one line a picture that fails and exits 1. Needs numpy and Pillow (never run by CI).

What is measured: one pixel size all over the picture, flat colours, few lone pixels, the ink line round a sprite.
What it can't see, look for yourself: whether a figure reads, whether it is one light, whether the hit has weight.
"""

import sys

import numpy as np
from PIL import Image

INK = np.array((22, 24, 40))
## Oskar's goal has up to 85 (shaded copies of a few base colours count too), a crowd before a real house about 100.
COLOURS = 112
## A lone pixel is one whose eight neighbours all have other colours. Dithered seams, glints and the
## eyes, hands and buckles of figures under 60 points are some of them (a sheet of small people has 4 to 5 %).
LONE = 0.055


def point_of(a):
    """The biggest square the whole picture is made of (1 when it has none)."""
    h, w = a.shape[:2]
    for n in range(16, 1, -1):
        if h % n or w % n:
            continue
        if (np.repeat(np.repeat(a[::n, ::n], n, 0), n, 1) == a).all():
            return n
    return 1


def off_grid(a, n):
    """The share of `n` x `n` squares with more than one colour in them."""
    h, w = a.shape[0] // n * n, a.shape[1] // n * n
    b = a[:h, :w]
    whole = np.repeat(np.repeat(b[::n, ::n], n, 0), n, 1)
    bad = (b != whole).any(-1).reshape(h // n, n, w // n, n).any((1, 3))
    return bad.mean()


def measure(a, point, most, line):
    """What is wrong with one picture (height, width, 3 or 4), as words; an empty list when nothing is."""
    out = []
    n = point or point_of(a)
    if off_grid(a, n) > 0:
        out.append(f"not on one grid of {n} px ({off_grid(a, n):.1%} of the squares are mixed)")
    if n == 1 and min(a.shape[:2]) > 300:
        out.append("one art pixel is one file pixel: scaled, smoothed or turned after drawing? (say --point=N)")
    small = a[n // 2 :: n, n // 2 :: n]
    clear = small[..., 3] < 128 if small.shape[-1] == 4 else np.zeros(small.shape[:2], bool)
    if small.shape[-1] == 4 and ((small[..., 3] > 0) & (small[..., 3] < 255)).any():
        out.append("half-clear pixels: a pixel is there or it isn't")
    code = (small[..., 0].astype(int) << 16) | (small[..., 1].astype(int) << 8) | small[..., 2]
    code[clear] = -1
    count = len(np.unique(code[code >= 0]))
    if count > most:
        out.append(f"{count} colours (at most {most})")
    pad = np.pad(code, 1, constant_values=-2)
    same = np.zeros(code.shape, bool)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if dy or dx:
                same |= pad[1 + dy : pad.shape[0] - 1 + dy, 1 + dx : pad.shape[1] - 1 + dx] == code
    lone = (~same & (code >= 0)).sum() / max(1, (code >= 0).sum())
    if lone > LONE:
        out.append(f"{lone:.1%} lone pixels (at most {LONE:.1%})")
    if line and clear.any():
        solid = np.pad(~clear, 1)
        edge = ~clear & ~(solid[:-2, 1:-1] & solid[2:, 1:-1] & solid[1:-1, :-2] & solid[1:-1, 2:])
        inked = (np.abs(small[..., :3].astype(int) - INK).max(-1) <= 2) & edge
        share = inked.sum() / max(1, edge.sum())
        if share < 0.97:
            out.append(f"the ink line {tuple(int(v) for v in INK)} is round {share:.0%} of the edge")
    return out


def pictures(path):
    if path.endswith(".npz"):
        films = np.load(path)
        for name in films.files:
            for i in range(0, len(films[name]), 5):
                yield f"{name} {i}", films[name][i]
        return
    im = Image.open(path)
    yield path, np.array(im.convert("RGBA" if im.mode in ("RGBA", "LA", "P") else "RGB"))


def main():
    files = [a for a in sys.argv[1:] if not a.startswith("--")]
    given = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--") and "=" in a)
    if not files:
        sys.exit(__doc__)
    bad = seen = 0
    for path in files:
        for name, a in pictures(path):
            seen += 1
            wrong = measure(a, int(given.get("point", 0)), int(given.get("colours", COLOURS)), "--no-line" not in sys.argv)
            if wrong:
                bad += 1
                print(f"{name}: {'; '.join(wrong)}")
    print(f"style_check: {'OK' if not bad else f'{bad} fail'} ({seen} pictures)")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
