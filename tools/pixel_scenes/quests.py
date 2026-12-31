"""What a quest is about, told in a few seconds before it begins (activity.gd `play_intro`, F 2026-12-31): who it is, what
is funny about them, what the player has to do. Then the drive.

usage: python3 quests.py FRAMES.npz [scene ...]   (then pack.py FRAMES.npz NAME DIR --fps=12, and pack.gd)

tajny_intro: Kebabulo goes to Kemal's in disguise and the whole pavement knows him, so he needs somebody nobody knows.
boars_intro: the boars have their morning by the Palace, yoga and a coffee rave, and the zoo would like them back.
The places are real: KEBAB U KEMALA in Aleje Jerozolimskie and the Palm (the game's own pictures of them), the square
before the Palace from a street photo. The people are invented. A wide shot is 480 x 222 points, a close-up 240 x 111 at
twice the size; art/quests/ holds the sheets as they come out of snap.py. What is said is the player's
(data/pixel_scenes.json), in two languages.
"""

import pathlib
import sys
from itertools import islice

import numpy as np
from PIL import Image, ImageDraw

HERE = pathlib.Path(__file__).parent
ART, GAME = HERE / "art", HERE.parents[1] / "game" / "art"
W, H = 480, 222
PAPER, GOLD = (250, 246, 236), (255, 205, 60)


def sheet(path, cols, rows):
    """The poses of a sheet, each cut to what is drawn of it."""
    a = Image.open(path).convert("RGBA")
    w, h = a.width // cols, a.height // rows
    out = []
    for r in range(rows):
        for c in range(cols):
            p = np.array(a.crop((c * w, r * h, c * w + w, r * h + h)))
            v = p.astype(int)
            p[(v[..., 0] > 150) & (v[..., 2] > 150) & (v[..., 1] < 70)] = 0  # what is left of the magenta
            im = Image.fromarray(p)
            out.append(im.crop(im.getbbox()))
    return out


Q = ART / "quests"
FANS, HIDDEN, MASK, HELI = sheet(Q / "fans.png", 4, 2), sheet(Q / "disguise.png", 4, 1), sheet(Q / "discbust.png", 3, 1), sheet(Q / "heli.png", 1, 1)[0]
YOGA, RAVE, PEOPLE = sheet(Q / "yoga.png", 4, 2), sheet(Q / "rave.png", 4, 2), sheet(Q / "people.png", 4, 2)
KEEPER, TOW, JUMP = sheet(Q / "keeper.png", 3, 2), sheet(Q / "trailer.png", 2, 2), sheet(Q / "jump.png", 3, 1)
DRIVER = PEOPLE[2].crop((0, 0, 32, 29))
KEBABULO = sheet(ART / "kebabulo" / "body.png", 4, 1)
KEMAL, PALM, SQUARE = (Image.open(p).convert("RGBA") for p in (GAME / "kemal" / "outside.png", GAME / "tasting2" / "place.png", Q / "square.png"))


def flip(im):
    return im.transpose(Image.FLIP_LEFT_RIGHT)


def lay(im, a, x, y):
    """Any picture at any place, also partly outside."""
    x, y = round(x), round(y)
    box = (max(0, -x), max(0, -y), min(a.width, im.width - x), min(a.height, im.height - y))
    if box[2] > box[0] and box[3] > box[1]:
        im.alpha_composite(a.crop(box), (max(0, x), max(0, y)))


def stand(im, a, x, y, shadow=True, him=False):
    """`a` with its feet at `y`, its middle at `x`."""
    if shadow:
        flat = Image.new("RGBA", im.size)
        r = a.width * 0.42
        ImageDraw.Draw(flat).ellipse((x - r, y - 5, x + r + 6, y + 3), fill=(40, 20, 70, 90))
        im.alpha_composite(flat)
    if him:  # the driver, seen through the car's open window
        lay(im, DRIVER, x - a.width // 2 + 70, y - a.height + 10)
    lay(im, a, x - a.width // 2, y - a.height)


def close(im):
    return im.resize((W, H), Image.NEAREST)


def bust(im, a, x, up=0):
    lay(im, a, x - a.width // 2, H // 2 - a.height + 2 - up)


# --- Kebabulo ------------------------------------------------------------------------------------


def flash(im, x, y, n):
    """A phone's flash in three pictures."""
    d = ImageDraw.Draw(im)
    r = (9, 5, 2)[n]
    d.line((x - r, y, x + r, y), PAPER), d.line((x, y - r, x, y + r), PAPER)
    if n == 0:
        d.rectangle((x - 2, y - 2, x + 2, y + 2), PAPER)


def k_door():
    """He walks to Kemal's door in his disguise. Four strangers look, then four phones go up."""
    crowd = ((222, 296, 1, 21), (290, 306, 0, 25), (356, 297, 3, 28), (424, 308, 2, 32))
    for f in range(52):
        im = KEMAL.copy()
        x = min(142, -30 + f * 9)
        walking = x < 142
        for i, (cx, cy, who, up) in enumerate(crowd):
            stand(im, FANS[who + (4 if f >= up else 0)], cx, cy)
        him = HIDDEN[f // 4 % 2] if walking else HIDDEN[3 if 26 <= f < 42 else 2]
        stand(im, him, x, 302 - (1 if walking and f % 4 < 2 else 0))
        for i, (cx, cy, who, up) in enumerate(crowd):
            for again in (up + 2, up + 13, up + 22):
                if 0 <= f - again < 3:
                    a = FANS[who + 4]
                    flash(im, cx - a.width // 2 + 3, cy - a.height + (14 if who != 3 else 12), f - again)
        yield im.crop((0, 98, W, 98 + H))


def k_mask():
    """Close: the false moustache gives up first, then he does."""
    back = KEMAL.crop((240, 150, 480, 261)).convert("RGB").convert("RGBA")
    shade = Image.new("RGBA", back.size, (30, 18, 60, 120))
    back.alpha_composite(shade)
    for f in range(64):
        im = back.copy()
        pose = 0 if f < 9 else 1 if f < 20 else 2
        talks = 26 <= f < 58 and f % 6 < 2
        bust(im, MASK[pose], 120, 1 if f in (9, 10, 20, 21) or talks else 0)
        for at, x, y in ((2, 34, 30), (13, 206, 24), (30, 28, 44), (44, 212, 40)):
            if 0 <= f - at < 3:
                flash(im, x, y, f - at)
        yield close(im)


def rotor(im, x, y, f, half=112):
    """The blades turn slowly: a long pair, a short pair, a thin pair."""
    d = ImageDraw.Draw(im)
    r = (half, round(half * 0.62), round(half * 0.2), round(half * 0.62))[f // 2 % 4]
    d.rectangle((x - r, y - 1, x + r, y + 2), (22, 24, 40)), d.rectangle((x - r + 1, y, x + r - 1, y + 1), (92, 84, 130))


def k_palm():
    """The Palm, his helicopter, and he himself, who waits for the kebab and looks at the time."""
    heli = HELI
    for f in range(44):
        im = PALM.copy()
        x, y = 334, 244
        stand(im, heli, x, y)
        rotor(im, x - 28, y - heli.height + 3, f)
        stand(im, KEBABULO[0 if f < 12 else 3 if f < 30 else 0], 132, 254)
        yield im.crop((0, 36, W, 36 + H))


# --- the boars -----------------------------------------------------------------------------------


def water(im, f):
    """The fountain's jets move: every column of white slides by a point or two."""
    x0, y0, x1, y1 = 338, 118, 442, 186
    a = np.array(im)
    part = a[y0:y1, x0:x1].copy()
    white = (part[..., 2] > 225) & (part[..., 1] > 185) & (part[..., 0] > 150)
    hide = (np.indices(white.shape).sum(0) * 7 + f // 4 * 5) % 11 < 3
    part[white & hide] = (176, 214, 255, 255)
    a[y0:y1, x0:x1] = part
    return Image.fromarray(a)


def b_yoga():
    """From the spire down to the square: a yoga class, half of it boars. The piglet has a bad day."""
    for f in range(54):
        im = water(SQUARE, f)
        breath = f // 14 % 2
        stand(im, PEOPLE[1 if breath else 0], 420, 256)
        stand(im, YOGA[breath], 92, 278)
        stand(im, YOGA[2 + breath], 206, 290)
        low = 4 if f < 30 else 5 if f < 35 else 6 if f < 44 else 7
        stand(im, YOGA[low], 318, 286 - (3 if f == 35 else 0))
        top = 0 if f < 7 else min(98, round((f - 6) ** 1.7 * 2.2))
        yield im.crop((0, top, W, top + H))


def b_rave():
    """The coffee rave: two of the dancers are people, and nobody minds."""
    for f in range(42):
        im = water(SQUARE, f + 3)
        b = f // 3 % 2
        o = (f + 2) // 3 % 2
        stand(im, PEOPLE[2 + o], 54, 258), stand(im, PEOPLE[4 + b], 404, 256)
        stand(im, RAVE[b], 232, 256)
        stand(im, RAVE[2 + b], 130, 286), stand(im, RAVE[4 + o], 330, 288)
        stand(im, RAVE[6 + b], 238, 295 - (5 if b else 0))
        d = ImageDraw.Draw(im)
        for i in range(5):  # what the music sends up
            y = 236 - (f * 3 + i * 17) % 70
            x = 170 + i * 31 + (f + i) // 4 % 2 * 3
            d.rectangle((x, y, x + 2, y + 2), ((255, 108, 168), GOLD, (92, 206, 240))[i % 3])
        yield im.crop((0, 98, W, 98 + H))


def b_keeper():
    """The zoo keeper has seen worse."""
    back = SQUARE.crop((100, 60, 340, 171))
    for f in range(40):
        im = back.copy()
        talk = 8 <= f < 30 and f // 2 % 2
        pose = 3 if f < 8 else 2 if f in (31, 32) else 1 if talk else 0 if f < 33 else 5
        bust(im, KEEPER[pose], 120)
        yield close(im)


def b_tow():
    """The trailer is on. They know the car: it smells of kebab."""
    sit = JUMP[1].resize((JUMP[1].width, JUMP[1].height))
    jumps = ((6, 0, 178, 0), (16, 2, 128, 0), (26, 0, 98, 0))
    for f in range(48):
        im = water(SQUARE, f)
        car, tow = TOW[1], TOW[0]
        go = 0 if f < 40 else (f - 39) ** 2 * 3
        y = 288
        shake = 1 if f in (18, 19, 28, 29) else 0
        stand(im, PEOPLE[6 if f < 14 else 7], 440, 252)
        bed = 148 + go
        for at, kind, x, _ in jumps:
            t = (f - at) / 12
            if t >= 1:
                a = sit if kind == 0 else YOGA[4].crop((0, 0, YOGA[4].width, 46))
                lay(im, a, x + go - a.width // 2, y - tow.height - a.height + (30 if kind == 0 else 12) + shake)
        stand(im, tow, bed, y + shake), stand(im, car, 334 + go, y, him=True)
        for at, kind, x, _ in jumps:
            t = (f - at) / 12
            if 0 <= t < 1:
                a = JUMP[kind]
                lay(im, a, -70 + (x + 40) * t, y - 60 - 110 * (1 - (2 * t - 1) ** 2) * 0.8 - 30 * t)
        yield im.crop((0, 98, W, 98 + H))


def fewer(shot, most=104):
    """The sheets came from many drawings, each with its own browns: a shot's rarest colours become their nearest
    neighbour until `most` are left, the same for all its pictures, so nothing flickers."""
    a = np.stack([np.array(im.convert("RGB")) for im in shot]).astype(np.int64)
    key = a[..., 0] << 16 | a[..., 1] << 8 | a[..., 2]
    known, back, count = np.unique(key, return_inverse=True, return_counts=True)
    rgb = np.stack([known >> 16, known >> 8 & 255, known & 255], 1).astype(float)
    to, alive = np.arange(len(known)), np.ones(len(known), bool)
    for _ in range(len(known) - most):
        # the cheapest to lose: few points, and a neighbour close by
        far = ((rgb[:, None] - rgb[None]) ** 2).sum(2)
        far[~alive] = far[:, ~alive] = np.inf
        np.fill_diagonal(far, np.inf)
        cost = far.min(1) * np.maximum(count, 40)
        i = int(np.argmin(np.where(alive, cost, np.inf)))
        j = int(far[i].argmin())
        to[to == i], alive[i] = j, False
        count[j] += count[i]
    return rgb[to][back.reshape(key.shape)].astype(np.uint8)


def part(shot, start, end):
    """The pictures `start` to `end` of a shot: an intro stands between a tap and the drive, so it keeps the joke only."""
    cut = lambda: islice(shot(), start, end)
    return cut


FILMS = {"tajny_intro": [part(k_door, 11, 29), part(k_mask, 16, 42), part(k_palm, 10, 32)],
         "boars_intro": [part(b_yoga, 18, 42), part(b_rave, 0, 16), part(b_tow, 4, 32)]}

if __name__ == "__main__":
    want = sys.argv[2:]
    out = {}
    for name, shots in FILMS.items():
        if want and name not in want:
            continue
        out[name] = np.concatenate([fewer(s()) for s in shots])
        print(name, out[name].shape, [round(sum(1 for _ in s()) / 12, 2) for s in shots])
    np.savez_compressed(sys.argv[1], **out)
