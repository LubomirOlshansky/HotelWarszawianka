"""Packs a pixel scene's finished frames for pack.gd: the first picture and what each next one changes.

usage: python3 pack.py FRAMES.npz KEY OUTDIR [--fps=10]
FRAMES.npz holds uint8 arrays (frames, height, width, 3), one per scene (clip.py writes it).
Needs numpy and Pillow (a tool for making art, never run by the game or by CI).
"""

import json
import pathlib
import sys

import numpy as np
from PIL import Image


def main() -> None:
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    fps = next((float(a[6:]) for a in sys.argv if a.startswith("--fps=")), 10.0)
    frames = np.load(args[0])[args[1]]
    out = pathlib.Path(args[2])
    out.mkdir(parents=True, exist_ok=True)
    f = frames.astype(np.uint32)
    code = (f[..., 0] << 16) | (f[..., 1] << 8) | f[..., 2]
    for old in out.glob("[0-9][0-9][0-9].webp"):  # a frame that changed last time and not now would come back
        old.unlink()
    Image.fromarray(frames[0]).save(out / "first.webp", lossless=True, quality=100, method=6)
    at = [[0, 0]]
    for i in range(1, len(code)):
        diff = code[i] != code[i - 1]
        if not diff.any():
            at.append([0, 0])
            continue
        ys, xs = np.where(diff.any(1))[0], np.where(diff.any(0))[0]
        box = np.s_[ys[0] : ys[-1] + 1, xs[0] : xs[-1] + 1]
        rgba = np.dstack([frames[i], np.where(diff, 255, 0).astype(np.uint8)])[box].copy()
        rgba[rgba[..., 3] == 0] = 0
        Image.fromarray(rgba).save(out / f"{i:03d}.webp", lossless=True, quality=100, method=6)
        at.append([int(xs[0]), int(ys[0])])
    h, w = code[0].shape
    (out / "scene.json").write_text(json.dumps({"w": w, "h": h, "fps": fps, "at": at}))


main()
