"""The door of Smoła (rave.gd): the way in past the bouncer, his face while he asks, the kebab, the sticker on the
phone, and the photo after the club.

usage: python3 smola.py FRAMES.npz [scene ...]   (then pack.py FRAMES.npz NAME DIR --fps=12, and pack.gd)

The house is the real Smolna 38 (drawn from street photos), the people are invented; art/smola/ holds both as they come
out of snap.py, one point a pixel. Here they get their places, their timing and what flies about.
"""

import math
import pathlib
import sys

import numpy as np
from PIL import Image, ImageDraw

from draw import *

ART = pathlib.Path(__file__).parent / "art" / "smola"
STICKER = (92, 240, 60)
STEAM = (186, 224, 128)
DARK = (14, 13, 26)


def beat(f):
    """The bass through the wall: 1 on the kick, falling off (about 144 kicks a minute)."""
    return [1.0, 0.7, 0.4, 0.15, 0.0][f % 5]


def cells(name, cols, rows):
    a = Image.open(ART / f"{name}.png").convert("RGBA")
    w, h = a.width // cols, a.height // rows
    return [a.crop((c * w, r * h, c * w + w, r * h + h)) for r in range(rows) for c in range(cols)]


def place(name):
    return Image.open(ART / f"{name}.png").convert("RGBA")


BOUNCER, QUEUE, HEROES, COMICS = cells("bouncer", 4, 2), cells("queue", 5, 2), cells("heroes", 4, 3), cells("comics", 4, 2)
KOLEK, FACE, FACE_B, MATI = cells("kolek", 4, 2), cells("face_a", 3, 2), cells("face_b", 3, 2), cells("mati", 3, 2)
KEBAB, PHONE = cells("kebab", 3, 2), cells("phone", 2, 2)
FRONT, FRONT_OPEN, CLOSE, CLOSE_OPEN, GATE, HALL = (place(n) for n in ("front_shut", "front_open", "close_shut", "close_open", "gate_open", "hall"))
IDLE, BREATH, WIND, FLICK, BOW, BOW2, LEAN, SNEEZE = BOUNCER
STAND, STEP, STEP2, _, MATI_STAND, MATI_PHOTO, MATI_BACK, MATI_SELFIE, HUNTER, HUNTER_V, HERO_GO, MATI_GO = HEROES
BORED, SAY, BROW, ANGRY, BLINK, BITE = FACE
JOY, GRIN, AMAZED, SICK, BURST, CHEW = FACE_B


def put(im, pose, x, y, flip=False):
    """A pose with its feet at `y`, the middle of its cell at `x`."""
    if flip:
        pose = pose.transpose(Image.FLIP_LEFT_RIGHT)
    foot = pose.getbbox()[3]
    lay(im, pose, round(x) - pose.width // 2, round(y) - foot)


def lay(im, a, x, y):
    """Any picture at any place, also partly outside."""
    x, y = round(x), round(y)
    box = (max(0, -x), max(0, -y), min(a.width, W - x), min(a.height, H - y))
    if box[2] > box[0] and box[3] > box[1]:
        im.alpha_composite(a.crop(box), (max(0, x), max(0, y)))


def pulse(im, f, low=0.72):
    """The red of the gate breathes with the bass; stone and lamps stay."""
    a = np.array(im)
    r, g, b = (a[..., i].astype(int) for i in range(3))
    red = (r > 60) & (r > 1.7 * g) & (r > 1.5 * b)
    k = low + (1.12 - low) * beat(f)
    a[red, :3] = np.minimum(255, a[red, :3] * k).astype(np.uint8)
    return Image.fromarray(a)


def street(f, gate, open_=True):
    """Smolna 38 with the middle of its gate at `gate`; the pavement starts at row 74."""
    x = min(max(148 - gate, 0), 288 - W)
    return pulse((FRONT_OPEN if open_ else FRONT).crop((x, 16, x + W, 16 + H)), f)


def rays(d, x, y, r0, r1, n=14, colours=(GOLD, WHITE)):
    for i in range(n):
        a = i * math.tau / n + 0.2
        for q in range(round(r0), round(r1)):
            px, py = round(x + q * math.cos(a)), round(y + q * math.sin(a))
            d.rectangle((px, py, px + 1, py + 1), colours[i % len(colours)])


def rope(im, x0, x1, y, up=0.0):
    """The velvet rope between two gold posts; `up` 0-1: unhooked at its left end."""
    d = ImageDraw.Draw(im)
    for x in (x0, x1):
        d.rectangle((x - 2, y - 17, x + 2, y + 1), INK), d.rectangle((x - 1, y - 16, x + 1, y), GOLD), d.rectangle((x + 1, y - 13, x + 1, y), (186, 116, 50))
        d.rectangle((x - 4, y - 1, x + 4, y + 2), INK), d.rectangle((x - 3, y, x + 3, y + 1), (186, 116, 50))
    n = x1 - x0 - 4
    pts = []
    for i in range(n + 1):
        k = i / n
        if up <= 0:
            pts.append((x0 + 2 + i, y - 13 + 8 * math.sin(k * math.pi)))
        else:
            pts.append((x1 - 2 - n * k * (1 - 0.86 * up), y - 13 + k * 13 * up + 7 * math.sin(k * math.pi) * (1 - up)))
    for px, py in pts:
        d.rectangle((round(px), round(py) - 2, round(px) + 1, round(py) + 2), INK)
    for px, py in pts:
        d.rectangle((round(px), round(py) - 1, round(px) + 1, round(py) + 1), RED2), d.point((round(px), round(py) - 1), RED)


def fence(im, x0, x1, y):
    s = Sprite()
    for yy in (y - 15, y - 3):
        s.box(x0, yy, x1 - x0, 2, GREY2), s.box(x0, yy, x1 - x0, 1, GREY)
    for x in range(x0, x1 + 1, 5):
        s.box(x, y - 13, 1, 10, GREY2)
    s.box(x0 + 16, y - 14, 48, 11, INK)
    s.put(im)
    small(ImageDraw.Draw(im), x0 + 20, y - 11, "GUEST LIST", WHITE)


# --- 1. the way to the door ------------------------------------------------------------------------


def d_queue():
    """The street, the queue, and him. They all nod with the bass."""
    for f in range(26):
        im = street(f, 128)
        put(im, BREATH if beat(f) > 0.5 else IDLE, 128, 83)
        for i in range(5):
            put(im, QUEUE[i], 12 + i * 20, 82 - round(1.6 * beat(f + i % 2)))
        fence(im, 0, 92, 88)
        x = 214 - f * 1.5  # you and Mati come along the pavement
        put(im, [STAND, STEP, STEP2, STEP][f // 2 % 4], x, 87, True), put(im, MATI_STAND, x + 19, 87 - f // 2 % 2, True)
        yield im


def d_flick():
    """A cheerful one in a flower shirt. One finger is enough."""
    hit = 13
    for f in range(27):
        im = street(f, 128)
        put(im, IDLE if f < 7 or f > 22 else WIND if f < hit else FLICK, 134, 84)
        d = ImageDraw.Draw(im)
        n = f - hit
        if n < 0:
            put(im, COMICS[f // 3 % 2], 84 if f > 3 else 68 + f * 4, 85 - round(3 * abs(math.sin(f * 0.8))), f // 3 % 2)
        elif n < 2:
            put(im, COMICS[2], 80 - n * 3, 85)
        else:
            fly = COMICS[3].rotate(90 * (n // 2 % 4), Image.NEAREST, expand=True)
            x, y = 80 - (n - 1) * 15, 60 - 26 * math.sin(min(1.0, n / 7) * 2.6)
            lay(im, fly, x - fly.width / 2, y - fly.height / 2)
            for i in range(4 if n < 9 else 0):
                d.line((x + 20 + i * 5, y - 9 + i * 6, x + 38 + i * 7, y - 9 + i * 6), WHITE)
        if 0 <= n < 3:
            rays(d, 97, 44, 4 + n * 4, 9 + n * 6)
        yield im


def d_granny():
    """A lady in a mohair beret. He bows, the rope is gone, in she goes."""
    for f in range(33):
        im = street(f, 118)
        x = -14 + f * 4.9
        inside = x > 116
        if inside:
            put(im, COMICS[7], 118, 80 - f % 2)
        rope(im, 92, 144, 82, min(1.0, max(0.0, (f - 9) / 4)))
        put(im, IDLE if f < 7 or f > 30 else BOW if f in (7, 8, 29, 30) else BOW2, 166, 85)
        if not inside:
            put(im, COMICS[6] if f > 20 else COMICS[4 + f // 3 % 2], x, 86 - f // 2 % 2)
        elif f % 2:
            d = ImageDraw.Draw(im)
            for i in range(14):
                a = i * 2.4 + f
                px, py = round(118 + 20 * math.cos(a)), round(54 + 12 * math.sin(a))
                d.rectangle((px, py, px + 1, py), [GOLD, WHITE, PINK][i % 3])
        yield im


# --- his face --------------------------------------------------------------------------------------


def widen(a, n=26, edges=None):
    """A bust with its shoulders drawn on past the edges of its cell, going down as shoulders do, and its chest going on
    below. `edges`: another widened face of the same person to take all that from, so that it never flickers."""
    b = np.array(a)
    ys, xs = np.where(b[..., 3] > 0)
    x0, x1, y1 = xs.min() + 2, xs.max() - 2, ys.max()
    out = np.zeros((b.shape[0], b.shape[1] + 2 * n, 4), np.uint8)
    out[:, n:-n] = b
    for side, col, step in ((0, x0, -1), (1, x1, 1)):
        for i in range(1, n + x0 if side == 0 else n + b.shape[1] - x1):
            down = i // 2
            c = np.zeros((b.shape[0], 4), np.uint8)
            c[down:] = b[: b.shape[0] - down, col]
            out[:, n + col + step * i] = c
    out = np.vstack([out[: y1 - 1], np.repeat(out[y1 - 2 : y1 - 1], 110, 0)])
    if edges is not None:
        e = np.array(edges)
        for part in (np.s_[:, : n + x0], np.s_[:, n + x1 :], np.s_[y1 - 2 :]):
            out[part] = e[part]
    return Image.fromarray(out)


WIDE = widen(BORED)
FACES = {k: widen(v, edges=WIDE) for k, v in {"bored": BORED, "say": SAY, "brow": BROW, "angry": ANGRY, "blink": BLINK, "bite": BITE, "joy": JOY, "grin": GRIN,
                                  "amazed": AMAZED, "sick": SICK, "burst": BURST, "chew": CHEW}.items()}  # fmt: skip


def behind(f, gate=48):
    """Behind a face: the same house, dark, the red gate at `gate`, a calm wall where the words stand."""
    x = min(max(148 - gate, 0), 288 - W)
    a = np.array(FRONT_OPEN.crop((x, 16, x + W, 16 + H)))
    lamp = (a[..., 0] > 190) & (a[..., 1] > 130)
    a[..., :3] = (a[..., :3] * np.where(lamp, 0.62, 0.5)[..., None]).astype(np.uint8)
    return pulse(Image.fromarray(a), f, 0.8)


def face(im, name, x=48, y=0):
    """The bouncer, close: the middle of his face at `x`, the top of his head 2 points in at `y` 0."""
    a = FACES[name]
    lay(im, a, x - a.width / 2, y - 11)


def d_up():
    """Up along his jacket, and there he is, looking down at us. Ends on the picture the questions start from."""
    for f in range(20):
        im = behind(f)
        k = 1 - (1 - min(1.0, f / 11)) ** 3
        face(im, "blink" if f in (14, 15) else "bored", y=round(-92 + 92 * k))
        yield im


def f_wait():
    """He waits: breathes, blinks, chews his gum."""
    for f in range(40):
        im = behind(f)
        name = "blink" if f in (12, 13, 30) else "chew" if f in (20, 21, 24, 25) else "bored"
        face(im, name, y=1 if 8 <= f % 20 < 18 else 0)
        yield im


def f_ask():
    for f in range(14):
        im = behind(f)
        face(im, "say" if f < 11 and f // 2 % 2 == 0 else "bored", y=-(f // 3 % 2) if f < 11 else 0)
        yield im


def f_good():
    """One brow goes up. A nod. That is a lot, from him."""
    for f in range(17):
        im = behind(f)
        face(im, "brow" if 1 < f < 15 else "bored", y=[0, 0, 0, 0, 0, 0, 3, 5, 3, 0, 0, 2, 3, 1, 0, 0, 0][f])
        yield im


def f_bad():
    """He comes nearer, shakes his head, and breathes out like a horse."""
    for f in range(20):
        im = behind(f)
        side = [0, 0, 0, -4, -5, -3, 3, 5, 4, -3, -5, -2, 0, 0, 0, 0, 0, 0, 0, 0][f]
        face(im, "angry" if 0 < f < 18 else "bored", x=48 + side, y=0)
        d = ImageDraw.Draw(im)
        for q in (-1, 1):
            for i in range(3):
                n = f - 11 - i
                if 0 <= n < 7:
                    r = 1 + n // 2
                    px, py = 46 + q * (6 + n * 6), 38 + n * 2
                    d.ellipse((px - r - 1, py - r - 1, px + r + 1, py + r + 1), INK), d.ellipse((px - r, py - r, px + r, py + r), WHITE if n < 4 else GREY)
        yield im


# --- the kebab -------------------------------------------------------------------------------------


def bites(garlic):
    """The kebab comes up, a sniff, the first bite, and he chews. Up to here both sauces look alike to him."""
    roll = KEBAB[3:] if garlic else KEBAB[:3]
    for f in range(20):
        im = behind(f)
        up = 1 - (1 - min(1.0, f / 5)) ** 2
        eat = f in (9, 10, 11)
        face(im, "bite" if 6 < f < 12 else "bored" if f < 7 else ["chew", "bored"][f // 2 % 2])
        x, y = (66, 30) if eat else (104, 98 - 88 * up)
        lay(im, roll[0 if f < 11 else 1], x - 57, y - 12)
        if garlic and f < 9:  # the smell can be seen
            d = ImageDraw.Draw(im)
            for i in range(3):
                for q in range(8):
                    d.rectangle((x - 9 + i * 9 + round(2 * math.sin(q * 0.8 + f * 0.7 + i)), y - 3 - q, x - 9 + i * 9 + round(2 * math.sin(q * 0.8 + f * 0.7 + i)), y - 3 - q), STEAM)
        yield im


def k_bite():
    yield from bites(False)


def k_love():
    """No garlic: the hardest man in Śródmieście melts."""
    for f in range(28):
        im = behind(f)
        d = ImageDraw.Draw(im)
        if f >= 4:
            for i in range(14):  # a warm halo turns behind him
                a = i * math.tau / 14 + f * 0.05
                d.polygon([(48, 34)] + [(48 + 260 * math.cos(b), 34 + 260 * math.sin(b)) for b in (a, a + 0.2)], (150, 40, 84))
        face(im, "chew" if f < 4 else "amazed" if f < 9 else "joy", y=-(f // 3 % 2) if f > 8 else 0)
        lay(im, KEBAB[1 if f < 9 else 2], 104 - 57, -2)
        for i in range(6 if f > 8 else 0):
            n = (f * 2 + i * 9) % 54
            x, y = round(128 + i * 11 + 3 * math.sin(f * 0.5 + i)), round(84 - n * 1.5)
            s = Sprite()
            for dx, dy, w in ((0, 0, 2), (3, 0, 2), (-1, 1, 7), (-1, 2, 7), (0, 3, 5), (1, 4, 3), (2, 5, 1)):
                s.box(x + dx, y + dy, w, 1, PINK if i % 2 else RED)
            s.put(im)
        yield im


def k_bite_g():
    yield from bites(True)


def k_green():
    """Garlic: it goes up him like a tide."""
    skin, sick = np.array(FACES["amazed"]), np.array(FACES["sick"])
    for f in range(22):
        im = behind(f)
        shake = [0, 1, 0, -1][f % 4] if f > 5 else 0
        a = skin.copy()
        line = round(88 - 80 * min(1.0, max(0, f - 2) / 9))
        a[line:] = sick[line:]
        big = FACES["burst"] if f > 14 else Image.fromarray(a)
        lay(im, big, 48 + shake - big.width / 2, -11)
        lay(im, KEBAB[4], 104 - 57 + max(0, f - 10) * 2, -2 + max(0, f - 9) ** 2)
        if f > 9:  # steam out of his ears
            for q in (-1, 1):
                for i in range(6):
                    n = (f * 3 + i * 5) % 24
                    r = 2 + n // 7
                    px, py = round(48 + q * (32 + n)), round(32 - n * 0.8 + 3 * math.sin(i))
                    d = ImageDraw.Draw(im)
                    d.ellipse((px - r, py - r, px + r, py + r), (120, 170, 96)), d.ellipse((px - r, py - r, px + r - 1, py + r - 2), STEAM)
        yield im


def k_sneeze():
    """And out. The queue goes with it, and the way in is free."""
    for f in range(24):
        im = street(f, 150)
        go = max(0, f - 6)
        for i in range(5):
            n = max(0, go - (4 - i) * 0.6)
            x, y = 12 + i * 20 - n * n * 1.6, 83
            if n:
                fly = QUEUE[5 + i].rotate(90 * (int(n * 0.6) % 4), Image.NEAREST, expand=True)
                lay(im, fly, x - fly.width / 2, y - 24 - 8 * min(n, 3) - fly.height / 2)
            else:
                put(im, QUEUE[i], x, y - round(1.6 * beat(f + i % 2)))
        put(im, LEAN if f < 6 else SNEEZE if f < 19 else IDLE, 146 if f < 6 else 140 if f < 19 else 146, 84)
        d = ImageDraw.Draw(im)
        if go:
            for i in range(26):
                n = (go * 13 + i * 29) % 150
                y = 48 + (i * 7) % 26 - 13 + (i % 5 - 2) * n * 0.09
                if go < 13 or i % 3 == 0:
                    d.line((112 - n, y, 121 - n + i % 5, y), [WHITE, STEAM, GREY][i % 3])
            if go < 11:
                word_small(im, 14, 8, "A PSIK!", go)
        yield im


FAT = {
    "A": ["0110", "1001", "1111", "1001", "1001"], "P": ["1110", "1001", "1110", "1000", "1000"], "S": ["0111", "1000", "0110", "0001", "1110"],
    "I": ["111", "010", "010", "010", "111"], "K": ["1001", "1010", "1100", "1010", "1001"], "!": ["1", "1", "1", "0", "1"], " ": ["00"] * 5,
    "?": ["1110", "0001", "0110", "0000", "0100"], "1": ["01", "11", "01", "01", "01"], "2": ["1110", "0001", "0110", "1000", "1111"],
    "3": ["1110", "0001", "0110", "0001", "1110"],
}  # fmt: skip


def word_small(im, x, y, text, n, col=STEAM):
    s = Sprite()
    k = 3
    for i, ch in enumerate(text):
        dy = round(2 * math.sin(n * 1.7 + i)) if len(text) > 1 else 0
        for r, line in enumerate(FAT[ch]):
            for c, bit in enumerate(line):
                if bit == "1":
                    s.box(x + c * k, y + dy + r * k, k, k, col)
                    if r == 0:
                        s.box(x + c * k, y + dy + r * k, k, 1, WHITE)
        x += (len(FAT[ch][0]) + 1) * k
    s.put(im)


# --- the sticker, the door, the coat ---------------------------------------------------------------


def i_photo():
    """Mati wants a photo of the door. Nobody has told him."""
    for f in range(17):
        im = street(f, 128)
        put(im, BREATH if beat(f) > 0.5 else IDLE, 128, 83)
        put(im, STAND, 40, 86 - round(1.5 * beat(f)))
        put(im, MATI_STAND if f < 5 else MATI_PHOTO, 72, 87)
        if f in (9, 10, 13, 14):
            d = ImageDraw.Draw(im)
            rays(d, 85, 57, 3, 6 + f % 2 * 2, 8, (WHITE,)), d.rectangle((83, 55, 87, 59), WHITE)
        yield im


def i_slap():
    """A thumb like a loaf of bread, and a sticker."""
    hit = 6
    for f in range(18):
        im = behind(f, 30)
        n = f - hit
        j = [5, -3, 2, -1][n] if 0 <= n < 4 else 0
        lay(im, PHONE[1 if n >= 0 else 0], 14, -8 + j)
        k = (f / hit) ** 2 if n <= 0 else max(0.0, 1 - (n - 3) / 5) if n > 3 else 1.0
        lay(im, PHONE[2 if n < 0 else 3], 190 - 139 * k, (-33 if n < 0 else -40) + j)
        if 0 <= n < 5:
            rays(ImageDraw.Draw(im), 60, 20, 22 + n * 6, 30 + n * 9)
        yield im


def i_door():
    """The gate opens on red and bass, and two of them walk in."""
    for f in range(24):
        shut, wide = CLOSE.copy(), pulse(CLOSE_OPEN, f, 0.8)
        half = round(38 * min(1.0, max(0.0, (f - 3) / 6)))
        im = shut
        if half:
            im.paste(wide.crop((96 - half, 0, 96 + half, H)), (96 - half, 0))
        if half >= 38:
            im = wide
        elif half:
            d = ImageDraw.Draw(im)
            d.line((96 - half, 26, 96 - half, 80), HOT), d.line((96 + half, 26, 96 + half, 80), HOT)
        walk = max(0, f - 9)
        y = 92 - walk * 0.8
        for x, still, go, ph in ((82, HEROES[3], HERO_GO, 0), (108, MATI_BACK, MATI_GO, 1)):
            put(im, go if walk and (f // 2 + ph) % 2 else still, x + (96 - x) * walk * 0.02, y - (round(beat(f)) if not walk else 0))
        yield im


HOT = (255, 72, 72)


def i_coat():
    """Pan Kołek, in a hurry: hold this. The coat takes the whole picture, and it is dark."""
    coat = Image.open(ART / "coat_big.png").convert("RGBA")
    for f in range(32):
        im = pulse(HALL.crop((0, 26, W, 26 + H)), f, 0.8)
        if f < 12:
            put(im, KOLEK[f // 2 % 2], 96, 68 + f * 1.6 - f // 2 % 2)
        elif f < 17:
            put(im, KOLEK[2], 96, 88)
        else:
            put(im, KOLEK[3], 96, 88)
        n = f - 17
        if n >= 0:
            if n < 6:
                a = KOLEK[[4, 4, 5, 5, 6, 6][n]]
                lay(im, a, [92, 88, 84, 82, 82, 80][n] - a.width / 2, [24, 16, 8, 4, 2, 0][n] - 14 + 6)
            elif n < 10:
                lay(im, coat, 88 - coat.width / 2, -8 - (n - 6) * 5)
        if n >= 10:
            ImageDraw.Draw(im).rectangle((0, 0, W, H), INK if n < 12 else (0, 0, 0))
        yield im


# --- after the club -------------------------------------------------------------------------------


def nobody_far():
    """His jacket and boots with their arms crossed, and nobody in them."""
    a = np.array(IDLE)
    wire = a[25:28, 30].copy()
    a[:28, 27:44] = 0
    r, g = a[..., 0].astype(int), a[..., 1].astype(int)
    a[(r > 150) & (g > 90) & (a[..., 3] > 0)] = (62, 36, 56, 255)
    a[28, 31:41] = (*INK, 255)
    a[29:31, 31:41] = (*DARK, 255)
    a[22:28, 30] = (*WHITE, 255)
    del wire
    return Image.fromarray(a)


def nobody_near():
    """The same, close: the collar, a hole where the neck should be, the wire of his earpiece in the air."""
    a = np.array(BORED)
    yy, xx = np.indices(a.shape[:2])
    light = a[..., :3].astype(int).min(-1) > 140
    wire = light & (xx >= 79) & (yy >= 43) & (yy <= 67)
    collar = (yy >= 57) & ((xx < 33) | (xx > 80))
    gone = (yy < 64) & ~collar & ~wire
    a[gone] = 0
    hole = Image.new("L", (a.shape[1], a.shape[0]), 0)
    d = ImageDraw.Draw(hole)
    d.polygon([(33, 63), (80, 63), (79, 72), (67, 82), (64, 84), (50, 84), (47, 80), (35, 72)], 255)
    a[np.array(hole) > 0] = (*DARK, 255)
    for y, c in ((61, INK), (62, (88, 62, 92)), (63, (88, 62, 92)), (64, (62, 40, 68)), (65, (62, 40, 68)), (66, INK)):  # the back of the collar
        a[y, 34:80] = (*c, 255)
    return widen(Image.fromarray(a))


def o_pose():
    """Outside again. The sticker comes off, and the three of them stand for one photo."""
    for f in range(28):
        im = street(f, 128)
        put(im, BREATH if beat(f) > 0.5 else IDLE, 128, 83), put(im, HUNTER if f < 10 else HUNTER_V, 88, 86), put(im, MATI_SELFIE, 54, 87)
        d = ImageDraw.Draw(im)
        if f < 12:  # the sticker flutters off
            n = max(0, f - 3)
            x, y = round(43 - n * 1.5 + 4 * math.sin(n * 0.8)), round(52 + n * 3)
            d.rectangle((x - 1, y - 1, x + 3, y + 3), INK), d.rectangle((x, y, x + 2, y + 2), STICKER)
        if 12 <= f < 21:
            word_small(im, 38, 28, str(3 - (f - 12) // 3), 0, GOLD)
        if f in (21, 22):
            d.rectangle((0, 0, W, H), WHITE)
        yield im


def o_photo():
    """The photo on the screen: Mati, you, and a jacket that stands by itself."""
    far, near = nobody_far(), nobody_near()
    for f in range(34):
        im = behind(f)
        s = Sprite()
        s.box(18, 2, 156, 84, (64, 68, 104)), s.box(21, 5, 150, 78, INK)
        s.put(im)
        if f < 12:
            shot = street(1, 104)
            put(shot, far, 124, 79), put(shot, HUNTER_V, 80, 80), put(shot, MATI_SELFIE, 48, 81)
        else:  # his fingers spread: the same photo, near (drawn again, so that the pixels stay one size)
            shot = CLOSE_OPEN.copy()
            lay(shot, near, 100 - near.width / 2, -4 + max(0, 14 - f) * 3)
        im.paste(shot.crop((21, 5, 171, 83)), (21, 5))
        if f > 17:  # a ring round where the head should be, and the question
            d = ImageDraw.Draw(im)
            r = 17 if f % 6 < 3 else 19
            d.ellipse((100 - r, 29 - r, 100 + r, 29 + r), outline=GOLD, width=2), word_small(im, 95, 21, "?", 0, GOLD)
        s = Sprite()
        for i in range(4):
            x, y = 11 + [1, 0, 0, 2][i], 30 + i * 12
            s.box(x - 11, y, 23, 10, (240, 160, 130)), s.box(x + 12, y + 1, 1, 8, (240, 160, 130)), s.box(x - 11, y + 7, 23, 3, (176, 92, 110))
            s.box(x + 7, y + 2, 5, 4, (255, 214, 190))
        s.put(im)
        yield im


def o_turn():
    """He reads it twice. Then he looks round. There is a lot behind him, and it smiles."""
    for f in range(40):
        im = behind(f, 120)
        if f >= 18:
            k = 1 - (1 - min(1.0, (f - 18) / 5)) ** 2
            face(im, "grin" if f > 26 else "bored", x=134, y=round(96 - 94 * k))
        m = MATI[0 if f < 5 or 7 <= f < 10 else 1 if f < 7 else 2 if f < 24 else 3 if f < 30 else 4]
        m = widen(m)
        lay(im, m, 44 + (f % 2 if f >= 30 else 0) - m.width / 2, 0)
        if 30 <= f < 37:  # the gleam on a tooth
            d = ImageDraw.Draw(im)
            r = [2, 5, 8, 6, 4, 2, 1][f - 30]
            d.line((122 - r, 49, 122 + r, 49), WHITE), d.line((122, 49 - r, 122, 49 + r), WHITE), d.rectangle((121, 48, 123, 50), WHITE)
        yield im


FILMS = {
    "smola_door": [d_queue, d_flick, d_granny, d_up],
    "smola_wait": [f_wait],
    "smola_ask": [f_ask],
    "smola_good": [f_good],
    "smola_bad": [f_bad],
    "smola_kebab": [k_bite, k_love],
    "smola_garlic": [k_bite_g, k_green, k_sneeze],
    "smola_in": [i_photo, i_slap, i_door, i_coat],
    "smola_out": [o_pose, o_photo, o_turn],
}

if __name__ == "__main__":
    save(sys.argv[1], {k: v for k, v in FILMS.items() if len(sys.argv) < 3 or k in sys.argv[2:]})
