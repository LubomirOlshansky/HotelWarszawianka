"""Draws a reel's subtitles: the game's pixel font, white with a soft shadow, hard in and out,
as 1080 px wide transparent strips (text/NN.png) and text/index.json ([file, first frame, end frame, y]),
the files cut.py and burn_words.py lay over the picture.
usage: python3 make_subs.py PixelifySans.ttf LINES.json [size] [middle y]
LINES.json: [[from s, to s, "first line", "second line"], ...], with a middle y as third item where one
shot needs another height. It stays outside the repo (a song's words), and so do the drawn strips.
Not in capitals: in this font a capital Z reads as 2, B as G and C as O."""
import json, os, sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont
H = os.path.dirname(os.path.abspath(__file__)); D = H + "/text"
size = int(sys.argv[3]) if len(sys.argv) > 3 else 64
mid = int(sys.argv[4]) if len(sys.argv) > 4 else 1500
font = ImageFont.truetype(sys.argv[1], size)
try:
    font.set_variation_by_axes([600])
except OSError:
    pass
STEP, PAD, WIDE = round(size * 1.12), 40, 800
os.makedirs(D, exist_ok=True)
out = []
for i, (a, b, *lines) in enumerate(json.load(open(sys.argv[2], encoding="utf-8"))):
    y = lines.pop(0) if isinstance(lines[0], int) else mid
    for s in lines:
        assert font.getlength(s) <= WIDE, f"line {i}: {font.getlength(s):.0f} px wide, {WIDE} fit"
    h = STEP * len(lines) + 2 * PAD
    ink, shade = Image.new("RGBA", (1080, h)), Image.new("RGBA", (1080, h))
    for k, s in enumerate(lines):
        at = (round(540 - font.getlength(s) / 2), PAD + STEP * k)
        ImageDraw.Draw(shade).text((at[0], at[1] + 3), s, font=font, fill=(0, 0, 0, 235))
        ImageDraw.Draw(ink).text(at, s, font=font, fill=(255, 255, 255, 255))
    im = shade.filter(ImageFilter.GaussianBlur(9))
    im.alpha_composite(shade.filter(ImageFilter.GaussianBlur(3)))
    im.alpha_composite(ink)
    im.save(f"{D}/{i:02d}.png")
    out.append([f"{i:02d}.png", round(a * 30), round(b * 30), y - h // 2])
json.dump(out, open(D + "/index.json", "w"))
print("make_subs:", len(out), "strips")
