#!/usr/bin/env python3
"""Rasterize the ten fixed DESKA and PALETY signs (Pillow, no graphics context)."""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

GAME = Path(__file__).resolve().parents[1] / "game"
OUT = GAME / "art/padel3d/signs"
FONT = GAME / "fonts/ui/IBMPlexSans-SemiBold.ttf"
SCALE = 4


def text(draw, words, x, y, size, ink, bold=0, align="center"):
    font = ImageFont.truetype(FONT, size * SCALE)
    anchor = "ms" if align == "center" else "ls"
    draw.text((round(x * SCALE), round(y * SCALE)), words, font=font, fill=ink,
              anchor=anchor, stroke_width=round(bold * SCALE))


def baseline(size):
    ascent, descent = ImageFont.truetype(FONT, size * SCALE).getmetrics()
    return (ascent - descent) / (2 * SCALE)


def save(img, name):
    size = tuple(d // SCALE for d in img.size)
    img.resize(size, Image.Resampling.LANCZOS).save(OUT / f"{name}.png", optimize=True)


def court(name, words, accent):
    img = Image.new("RGB", (1024 * SCALE, 64 * SCALE), "#10171f")
    draw = ImageDraw.Draw(img)
    for half in range(2):
        for i in range(4):
            x = half * 512 + 40 + i * 12
            draw.rectangle((x * SCALE, 17 * SCALE, (x + 7) * SCALE - 1, 47 * SCALE - 1),
                           fill=accent)
        asc = ImageFont.truetype(FONT, 38 * SCALE).getmetrics()[0] / SCALE
        text(draw, words, half * 512 + 120, 8 + asc, 38, "#eef1ec", align="left")
    save(img, name)


def sign(name, size, back, ink, words, small="", weight=800, slanted=False):
    w, h = size
    embolden = (weight - 600) / 300 * 0.9
    img = Image.new("RGB", (w * SCALE, h * SCALE), back)
    draw = ImageDraw.Draw(img)
    if slanted:
        parts = [(words, .62, .35), (small, .15, .85)]
    elif small:
        parts = [(words, .42, .33), (small, .17, .75)]
    else:
        parts = [(words, .50, .50)]
    for line, fraction, center_y in parts:
        wide = ImageFont.truetype(FONT, 32 * SCALE).getlength(line) / (32 * SCALE)
        fs = min(int(h * fraction), int(w * (.80 if slanted else .88) / wide))
        y = h * center_y + baseline(fs)
        if slanted:
            # Same -0.2 shear around the baseline as the hanging sign's FontVariation.
            layer = Image.new("L", img.size)
            text(ImageDraw.Draw(layer), line, w * .5, y, fs, 255, embolden)
            layer = layer.transform(layer.size, Image.Transform.AFFINE,
                                    (1, .2, -.2 * y * SCALE, 0, 1, 0),
                                    Image.Resampling.BICUBIC)
            img.paste(ink, (0, 0, *img.size), layer)
        else:
            text(draw, line, w * .5, y, fs, ink, embolden)
    save(img, name)


def main():
    OUT.mkdir(exist_ok=True)
    court("deska_court", "WTS DESKA", "#f0653a")
    court("palety_court", "PALETY PADEL", "#e9b04a")
    sign("deska_club", (512, 135), "#2b1f18", "#f2e3bd", "DESKA", "KLUB NAD WISŁĄ")
    sign("deska_cloth", (407, 512), "#d8c49a", "#5a3d28", "DESKA")
    sign("palety_hanging", (1024, 327), "#0c1630", "#f1e6c8",
         "PALETY", "KORT 01 / BŁONIA", 900, slanted=True)
    sign("palety_gallery", (512, 51), "#080d17", "#ffd391", "PALETY PADEL · BŁONIA · KORT 01")
    sign("palety_banner", (512, 199), "#101d3c", "#f4f1e8", "PALETY", weight=900)
    for name, back, label in [
        ("palety_sponsor", "#101c34", "PALETY PADEL"),
        ("palety_kebab", "#661620", "KEBAB FM 87,3"),
        ("palety_pierogi", "#0f3a2c", "PIEROGI NARODOWE"),
    ]:
        sign(name, (512, 136), back, "#f1e6c8", label, weight=900)


if __name__ == "__main__":
    main()
