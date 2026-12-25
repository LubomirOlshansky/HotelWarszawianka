"""Draws a reel's subtitles: the game's pixel font, white with a soft shadow, hard in and out,
as 1080 px wide transparent strips (text/NN.png) and text/index.json ([file, first frame, end frame, y]),
the files cut.py and burn_words.py lay over the picture.
usage: python3 make_subs.py PixelifySans.ttf LINES.json [size] [middle y]
LINES.json: [[from s, to s, "first line", "second line"], ...]; a third item {"y": middle y, "size": 90 or
[90, 170] for each line} where one needs another height or size; an empty line keeps its room. It stays
outside the repo (a song's words), and so do the drawn strips.
Not in capitals: in this font a capital Z reads as 2, B as G and C as O."""
import json, os, sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont
H = os.path.dirname(os.path.abspath(__file__)); D = H + "/text"
size = int(sys.argv[3]) if len(sys.argv) > 3 else 46
mid = int(sys.argv[4]) if len(sys.argv) > 4 else 1500
PAD, WIDE = 40, 800


def font_of(px):
    f = ImageFont.truetype(sys.argv[1], px)
    try:
        f.set_variation_by_axes([600])
    except OSError:
        pass  # a copy with one fixed weight
    return f


os.makedirs(D, exist_ok=True)
out = []
for i, (a, b, *lines) in enumerate(json.load(open(sys.argv[2], encoding="utf-8"))):
    own = lines.pop(0) if isinstance(lines[0], dict) else {}
    px = own.get("size", size)
    px = px if isinstance(px, list) else [px] * len(lines)
    steps = [round(p * 1.12) for p in px]
    h = sum(steps) + 2 * PAD
    ink, shade = Image.new("RGBA", (1080, h)), Image.new("RGBA", (1080, h))
    y = PAD
    for s, p, step in zip(lines, px, steps):
        font = font_of(p)
        w = font.getlength(s)
        assert w <= WIDE, f"line {i}: {w:.0f} px wide, {WIDE} fit"
        x = round(540 - w / 2)
        ImageDraw.Draw(shade).text((x, y + max(2, p // 24)), s, font=font, fill=(0, 0, 0, 235))
        ImageDraw.Draw(ink).text((x, y), s, font=font, fill=(255, 255, 255, 255))
        y += step
    im = shade.filter(ImageFilter.GaussianBlur(9))
    im.alpha_composite(shade.filter(ImageFilter.GaussianBlur(3)))
    im.alpha_composite(ink)
    im.save(f"{D}/{i:02d}.png")
    out.append([f"{i:02d}.png", round(a * 30), round(b * 30), own.get("y", mid) - h // 2])
json.dump(out, open(D + "/index.json", "w"))
print("make_subs:", len(out), "strips")
