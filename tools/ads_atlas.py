#!/usr/bin/env python3
"""The street ads' one texture (game/art/ads/posters.png): six parody posters for wall sheets and lit cases.

    python3 -I tools/ads_atlas.py --src=DIR [--out=game/art/ads/posters.png]

The pictures are Codex image generation, one per poster, with no lettering (palma, syrenka, dzik, sloik,
metraz .png in DIR; the project's files, aw-72h/ads/source, with the prompt beside them). The words are set here
so the Polish letters are exact, low on the poster: from behind the car the foot of a wall sheet is what shows.
The red sheet is type alone. 1024x1024: cells of 336x504 (2:3), three across and two down. The order is street_ads.gd's POSTERS. Needs Pillow.
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONTS = os.path.join(ROOT, "game", "fonts", "ui")
W, H, SIZE = 336, 504, 1024
SS = 3  # drawn this many times larger, then scaled down

# name, headline lines, small lines, headline ink, small ink
POSTERS = [
    ("korek", ["Nowy wygląd.", "Ten sam", "korek."], ["Marszałkowska 16:45"], "#ffffff", "#ffd9d6"),
    ("syrenka", ["SIŁOWNIA", "SYRENKA"], ["Karnet bez dnia nóg."], "#ffffff", "#ffe08a"),
    ("dzik", ["SZKOŁA JAZDY", "DZIK"], ["Pierwszeństwo? Bierzemy."], "#2a1a12", "#2a1a12"),
    ("sloik", ["BIGOS", "OD MAMY"], ["Abonament. Dowóz w niedzielę."], "#ffd56a", "#ffffff"),
    ("metraz", ["9 M² Z WIDOKIEM", "NA PAŁAC"], ["METRAŻ · jak się wychylisz"], "#ffffff", "#0d3a52"),
    ("palma", ["PALMA LECI", "NA URLOP"], ["A ty? Dalej na rondzie."], "#ffffff", "#3a1400"),
]


def font(name, px):
    return ImageFont.truetype(os.path.join(FONTS, name), px)


def fit(draw, lines, name, px, width):
    while px > 8 and max(draw.textlength(t, font=font(name, px)) for t in lines) > width:
        px -= 1
    return font(name, px), px


def centred(draw, lines, f, y, step, ink, stroke=0):
    for t in lines:
        draw.text((W * SS / 2, y), t, font=f, fill=ink, anchor="ma", stroke_width=stroke, stroke_fill=ink)
        y += step
    return y


def red_sheet(spec):
    _, head, small, ink, ink2 = spec
    im = Image.new("RGB", (W * SS, H * SS), "#d5232a")
    d = ImageDraw.Draw(im)
    f, px = fit(d, head, "IBMPlexSerif-Bold.ttf", 66 * SS, W * SS * 0.88)
    centred(d, head, f, H * SS * 0.42, int(px * 1.22), ink)
    f2, _ = fit(d, small, "IBMPlexSans-Medium.ttf", 20 * SS, W * SS * 0.85)
    centred(d, small, f2, H * SS * 0.90, 0, ink2)
    return im


def picture_sheet(spec, src):
    name, head, small, ink, ink2 = spec
    art = Image.open(os.path.join(src, name + ".png")).convert("RGB")
    bg = art.getpixel((art.width // 2, art.height // 10))
    # the object's part of the picture, set in the upper two thirds; its edges fade into the flat ground
    top, bottom = int(art.height * 0.22), int(art.height * 0.88)
    part = art.crop((int(art.width * 0.05), top, int(art.width * 0.95), bottom))
    box_w, box_h = W * SS, int(H * SS * 0.66)
    k = min(box_w / part.width, box_h / part.height)
    part = part.resize((int(part.width * k), int(part.height * k)), Image.LANCZOS)
    im = Image.new("RGB", (W * SS, H * SS), bg)
    mask = Image.new("L", part.size, 0)
    edge = 14 * SS
    ImageDraw.Draw(mask).rectangle((edge, edge, part.width - edge, part.height - edge), fill=255)
    im.paste(part, ((W * SS - part.width) // 2, (box_h - part.height) // 2 + 6 * SS), mask.filter(ImageFilter.GaussianBlur(edge / 2)))
    d = ImageDraw.Draw(im)
    f, px = fit(d, head, "IBMPlexSans-SemiBold.ttf", 52 * SS, W * SS * 0.90)
    y = centred(d, head, f, H * SS * 0.655, int(px * 1.08), ink, stroke=SS)
    f2, _ = fit(d, small, "IBMPlexSans-SemiBold.ttf", 25 * SS, W * SS * 0.90)
    centred(d, small, f2, min(y + 16 * SS, H * SS * 0.915), 0, ink2)
    if name == "dzik":  # the learner plate on the roof
        d.text((176 * SS, 93 * SS), "L", font=font("IBMPlexSans-SemiBold.ttf", 44 * SS), fill="#d5232a", anchor="mm",
               stroke_width=SS, stroke_fill="#d5232a")
    return im


def main():
    args = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--") and "=" in a)
    if "src" not in args:
        sys.exit(__doc__)
    out = args.get("out", os.path.join(ROOT, "game", "art", "ads", "posters.png"))
    atlas = Image.new("RGB", (SIZE, SIZE), "#2b2e33")
    for i, spec in enumerate(POSTERS):
        im = red_sheet(spec) if spec[0] == "korek" else picture_sheet(spec, args["src"])
        atlas.paste(im.resize((W, H), Image.LANCZOS), ((i % 3) * W, (i // 3) * H))
    os.makedirs(os.path.dirname(out), exist_ok=True)
    atlas.save(out, optimize=True)
    print("ads_atlas: %d posters -> %s" % (len(POSTERS), os.path.relpath(out, ROOT)))


if __name__ == "__main__":
    main()
