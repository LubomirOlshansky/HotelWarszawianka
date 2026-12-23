"""Draws the reel's text as 1080x200 transparent strips (text/NN.png) and text/index.json
([file, first frame, end frame, y]). usage: python3 -I make_text.py PixelifySans.ttf [edit.json]"""
import json, os, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
H = os.path.dirname(os.path.abspath(__file__)); E = json.load(open(H + "/" + (sys.argv[2] if len(sys.argv) > 2 else "edit.json")))
font = lambda s: ImageFont.truetype(sys.argv[1], s)
out = []
def strip(pl, en, full):
    im = Image.new("RGBA", (1080, 200)); big, small = font(68), font(40)
    while big.getlength(full) > 790: big = font(big.size - 2)
    x = 540 - big.getlength(full) / 2; ex = 540 - small.getlength(en) / 2
    sh = Image.new("RGBA", im.size); s = ImageDraw.Draw(sh); d = ImageDraw.Draw(im)
    for dr, dx, dy, c, e in ((s, 0, 3, (0, 0, 0, 230), (0, 0, 0, 230)), (d, 0, 0, (255, 255, 255, 255), (255, 255, 255, 215))):
        dr.text((x + dx, 40 + dy), pl, font=big, fill=c)
        dr.text((ex + dx, 124 + dy), en, font=small, fill=e)
    base = sh.filter(ImageFilter.GaussianBlur(7)); base.alpha_composite(sh.filter(ImageFilter.GaussianBlur(2))); base.alpha_composite(im)
    return base
os.makedirs(H + "/text", exist_ok=True)
def add(im, a, b, y):
    n = f"{len(out):02d}.png"; im.save(f"{H}/text/{n}"); out.append([n, a, b, y])
for t in E["text"]:
    a, b = round(t["from"] * 30), round(t["to"] * 30); y = t.get("y", 1310)
    if t.get("type"):
        for k in range(1, len(t["pl"])):
            add(strip(t["pl"][:k], "", t["pl"]), a, a + 2, y); a += 2
    add(strip(t["pl"], t["en"], t["pl"]), a, b, y)
json.dump(out, open(H + "/text/index.json", "w"))
