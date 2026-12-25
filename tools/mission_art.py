#!/usr/bin/env python3
"""The pictures on the map's PLAY NOW cards (game/scripts/play_now_panel.gd): a character cut out of
their portrait, and the real places behind them as coarse pixels in two colours.

    python3 -I tools/mission_art.py faces                 # game/art/portraits/*.png -> game/art/mission_cards/face_*.png
    python3 -I tools/mission_art.py places DIR            # DIR/<place>.png, frames of the game -> place_*.png
    python3 -I tools/mission_art.py sheet OUT.png         # every picture on one sheet, to look at

DIR comes from the game itself (PLACES has each camera), with a renderer and the prebuilt city:
    godot --path game --resolution 1024x640 -- --stops=FILE.json --shots=6000 --out=DIR --nohud
        --no-ghost --time=day --quality=ultra --prebuilt --nosave --notitle
where `python3 -I tools/mission_art.py stops` prints FILE.json. Needs Pillow.
"""
import json
import os
import sys

from PIL import Image, ImageDraw, ImageOps

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PORTRAITS = os.path.join(ROOT, "game/art/portraits")
OUT = os.path.join(ROOT, "game/art/mission_cards")
# The faces on a card (play_now.gd); FACES have a flat ground, SCENES one of their own, which stays and
# only fades out at the sides.
FACES = ["barman_kuba", "bartek_padel", "claire", "darek", "halina", "janusz", "kamil", "klaudia",
         "kuba_padel", "magda", "michal", "mordor_mike", "mrozulo", "nikola", "ola", "pan_hubert",
         "pani_krysia", "seba", "sloik", "stas", "tadek", "taksiarz_zbyszek", "bulwar_bartek",
         "wiktor", "zuzia", "fabian", "krzychu", "mlody_pyza"]
SCENES = ["mati", "szymek"]
# Missions nobody gives: their QUESTS icon (game/art/quest_icons) cut out the same way.
ICONS = ["bus", "chair", "scooter"]
# What the flood leaves behind: points inside a closed-in patch of ground, and boxes to clear.
MORE = {"nikola": [(183, 148), (200, 150)], "krzychu": [(172, 130)], "mrozulo": [(152, 150)]}
# How far (0-255) from the ground's colour still counts as ground; less where a dark thing stands on a dark ground.
REACH = {"bus": 7, "chair": 10, "scooter": 14, "barman_kuba": 16, "wiktor": 16}
CLEAR = {"janusz": [(204, 0, 256, 92)], "mrozulo": [(170, 0, 256, 48)]}
# name: (camera [x, z, yaw, pitch, size], crop in the 1024x640 frame, dark colour, light colour)
PLACES = {
    "palm": ([-214, 239, 76, 26, 34], (440, 0, 1024, 438), "#3a1036", "#ffb35c"),
    "palace": ([-1400, -60, 45, 12, 320], (20, 0, 660, 480), "#1d1450", "#ff9ec0"),
    "stadium": ([1480, -605, -30, 28, 260], (120, 20, 853, 570), "#0f2a4a", "#ffd98a"),
    "square": ([-150, 400, 20, 28, 70], (170, 60, 970, 640), "#241a4e", "#ffc59a"),
    "centralna": ([-1440, 560, -30, 24, 130], (0, 0, 853, 640), "#10264f", "#8fe0ff"),
    "powisle": ([285, -806, -40, 30, 45], (330, 0, 1024, 520), "#3b1420", "#ffc27a"),
    "river": ([1000, -900, 150, 10, 330], (384, 0, 1024, 480), "#0c2f52", "#9be8dc"),
    # The same frame in the colours of Mati's club and of Szymek's river, behind portraits that keep theirs.
    "river_night": ([1000, -900, 150, 10, 330], (384, 0, 1024, 480), "#0d0838", "#4a35d8"),
    "river_day": ([1000, -900, 150, 10, 330], (384, 0, 1024, 480), "#164a78", "#a5dcf5"),
}
SIZE = (192, 144)
FADE = 22  # px at a portrait's sides that fade out: its frame cuts a sleeve or a kebab straight off
LEVELS = 12  # shades between the two colours


def cut(name, folder=PORTRAITS):
    """The portrait with its flat ground flooded away from the edges (a soft shade of it goes too)."""
    im = Image.open(os.path.join(folder, name + ".png")).convert("RGB")
    w, h = im.size
    if name in SCENES:
        alpha = Image.new("L", im.size)
        alpha.putdata([min(255, 255 * min(x, w - 1 - x) // (FADE * 2)) for _ in range(h) for x in range(w)])
        im.putalpha(alpha)
        return im
    work = im.copy()
    reach = REACH.get(name, 46)
    key = (1, 254, 3)
    for x in range(0, w, 4):
        for at in [(x, 0), (0, x), (w - 1, x)]:
            if at[1] < h * 0.8 and work.getpixel(at) != key:
                near = [abs(a - b) for a, b in zip(im.getpixel(at), im.getpixel((3, 3)))]
                if max(near) < 40:
                    ImageDraw.floodfill(work, at, key, thresh=reach)
    for at in MORE.get(name, []):
        ImageDraw.floodfill(work, at, key, thresh=46)
    for box in CLEAR.get(name, []):
        work.paste(key, box)
    alpha = Image.new("L", im.size)
    soft = lambda x: min(255, 255 * min(x, w - 1 - x) // FADE)
    alpha.putdata([0 if work.getpixel((x, y)) == key else soft(x) for y in range(h) for x in range(w)])
    im.putalpha(alpha)
    return im


def place(src, name):
    _, box, dark, light = PLACES[name]
    g = ImageOps.autocontrast(Image.open(src).convert("L").crop(box).resize(SIZE, Image.BOX), cutoff=1)
    g = g.point(lambda v: round(round(v / 255 * (LEVELS - 1)) * 255 / (LEVELS - 1)))
    return ImageOps.colorize(g, dark, light).quantize(LEVELS + 2)


def main():
    todo = sys.argv[1] if len(sys.argv) > 1 else ""
    os.makedirs(OUT, exist_ok=True)
    if todo == "faces":
        for n in FACES + SCENES:
            cut(n).quantize(128, method=Image.Quantize.FASTOCTREE).save(os.path.join(OUT, "face_%s.png" % n))
        for n in ICONS:
            im = cut(n, os.path.join(ROOT, "game/art/quest_icons"))
            box = im.getchannel("A").getbbox()  # as large as it goes, on its own square
            side = round(max(box[2] - box[0], box[3] - box[1]) * 1.06)
            whole = Image.new("RGBA", (side, side))
            whole.paste(im.crop(box), ((side - box[2] + box[0]) // 2, (side - box[3] + box[1]) // 2))
            whole.quantize(64, method=Image.Quantize.FASTOCTREE).save(os.path.join(OUT, "icon_%s.png" % n))
    elif todo == "places" and len(sys.argv) > 2:
        for n in PLACES:
            place(os.path.join(sys.argv[2], n + ".png"), n).save(os.path.join(OUT, "place_%s.png" % n))
    elif todo == "stops":
        print(json.dumps([v[0] + [k] for k, v in PLACES.items()]))
    elif todo == "sheet" and len(sys.argv) > 2:
        files = sorted(f for f in os.listdir(OUT) if f.endswith(".png"))
        s = Image.new("RGB", (8 * 200, (len(files) + 7) // 8 * 216), "#5a7d6a")
        for i, f in enumerate(files):
            p = Image.open(os.path.join(OUT, f)).convert("RGBA")
            p.thumbnail((196, 196))
            s.paste(p, (i % 8 * 200, i // 8 * 216), p)
            ImageDraw.Draw(s).text((i % 8 * 200 + 4, i // 8 * 216 + 198), f[:-4], fill="white")
        s.save(sys.argv[2])
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
