"""The chair race (chair_race.gd): the meeting on the 45th floor of the Spire that three people roll out of on their
chairs, Kasia from HR who looks up once, and the invitation that comes afterwards: whoever was out has got the job. Nobody here shows a feeling.

usage: python3 chairs.py FRAMES.npz [scene ...]   (then pack.py FRAMES.npz NAME DIR --fps=12, and pack.gd)

The window is the real view: the city drawn by the game from 175 m up in the Spire, looking east (Rondo 1's neighbours, the
Mennica tower before the Palace, Złota 44, Varso). The people are invented; art/chairs/ holds the sheets as they come out of snap.py.
Places are points of the room, 274 wide; a shot shows W of them from its own left edge.
"""

import pathlib
import re
import sys

import numpy as np
from PIL import Image, ImageDraw

from draw import *

HERE = pathlib.Path(__file__).parent
ART = HERE / "art" / "chairs"
FLOOR = 66
CARPET, CARPET2, SEAM = (74, 66, 104), (62, 54, 92), (96, 86, 126)
PAGE, LINE, TEAL, AMBER = (226, 240, 246), (150, 176, 200), (40, 128, 150), (240, 160, 60)
TINY = {"0": "111101101101111", "1": "010110010010111", "2": "111001111100111", "4": "101101111001001", "7": "111001010010010", "8": "111101111101111", "9": "111101111001111", "/": "001001010100100"}


def lay(im, a, x, y):
    """Any picture at any place of a picture of any size, also partly outside."""
    x, y = round(x), round(y)
    box = (max(0, -x), max(0, -y), min(a.width, im.width - x), min(a.height, im.height - y))
    if box[2] > box[0] and box[3] > box[1]:
        im.alpha_composite(a.crop(box), (max(0, x), max(0, y)))


def put(im, pose, x, y):
    """A pose with its feet at `y`, the middle of its cell at `x`."""
    lay(im, pose, round(x) - pose.width // 2, round(y) - pose.getbbox()[3])


def glyphs():
    """The game's own 5 x 7 letters (pixel_font.gd): the signs in a picture are the city's signs."""
    text = (HERE / "../../game/scripts/pixel_font.gd").read_text(encoding="utf-8")
    return {m[1]: re.findall(r'"([.#]+)"', m[2]) for m in re.finditer(r'^\t"(.)": \[((?:"[.#]+"(?:, )?)+)\]', text, re.M)}


LETTERS = glyphs()


def write(im, x, y, text, c, k=1):
    """`text` in the 5 x 7 letters, `k` points a dot. Gives the x after it."""
    d = ImageDraw.Draw(im)
    for ch in text:
        if ch == " ":
            x += 4 * k
            continue
        g = LETTERS[ch]
        for r, row in enumerate(g):
            for i, b in enumerate(row):
                if b == "#":
                    d.rectangle((x + i * k, y + r * k, x + i * k + k - 1, y + r * k + k - 1), c)
        x += (len(g[0]) + 1) * k
    return x


def tiny(im, x, y, text, c):
    d = ImageDraw.Draw(im)
    for ch in text:
        for i, b in enumerate(TINY[ch]):
            if b == "1":
                d.point((x + i % 3, y + i // 3), c)
        x += 4


def cells(name, cols, rows):
    a = Image.open(ART / f"{name}.png").convert("RGBA")
    w, h = a.width // cols, a.height // rows
    return [a.crop((c * w, r * h, c * w + w, r * h + h)) for r in range(rows) for c in range(cols)]


def eyes(a, ink, skin=()):
    """Eyes and glasses are smaller than a square of the grid: put back by hand, in points from the figure's top left corner."""
    x0, y0, _, _ = a.getbbox()
    d = ImageDraw.Draw(a)
    for dots, c in ((skin, (248, 176, 138)), (ink, INK)):
        for x, y in dots:
            d.point((x0 + x, y0 + y), c)


ROLL = cells("rollers", 4, 3)
AGA, OLEK, HERO = ROLL[0:4], ROLL[4:8], ROLL[8:12]
TABLE, DIRECTOR = cells("table", 4, 2), cells("director", 4, 1)
FEET, KASIA = cells("feet", 2, 2), cells("kasia", 3, 2)
for n, a in enumerate(ROLL):
    if n % 4 != 3:  # from the side: one eye, a point in from the edge of the face
        x0, y0, _, _ = a.getbbox()
        face_x = next(x for x in range(a.width) if min(a.getpixel((x, y0 + 7))[:3]) > 90)
        a.putpixel((face_x + 1, y0 + 6), (*INK, 255))
GLASSES = ((8, 7), (9, 7), (11, 7), (12, 7))
for n, dots in enumerate((((10, 6), (13, 6)), GLASSES, ((9, 6), (12, 6)), GLASSES, ((12, 6),), (), ((9, 6), (12, 6)), GLASSES)):
    eyes(TABLE[n], dots, {3: ((10, 8), (11, 8)), 7: ((10, 7),)}.get(n, ()))
eyes(TABLE[5], ((9, 7), (10, 7), (12, 7), (13, 7)), ((9, 6), (10, 6), (11, 6), (11, 7), (11, 8), (12, 8), (13, 8)))  # her glasses, not a moustache
eyes(DIRECTOR[0], ((10, 5),)), eyes(DIRECTOR[1], ((11, 5),))
for a in KASIA[:2]:  # a mouth at rest: the grid had pulled it to one side
    x0, y0, _, _ = a.getbbox()
    d = ImageDraw.Draw(a)
    d.rectangle((x0 + 36, y0 + 36, x0 + 45, y0 + 39), (205, 130, 120))
    d.line((x0 + 36, y0 + 37, x0 + 44, y0 + 37), (101, 56, 97)), d.line((x0 + 38, y0 + 36, x0 + 42, y0 + 36), (101, 56, 97))
    d.line((x0 + 38, y0 + 38, x0 + 42, y0 + 38), (180, 92, 106)), d.line((x0 + 39, y0 + 39, x0 + 41, y0 + 39), (153, 91, 105))
ROOM = Image.open(ART / "room.png").convert("RGBA").crop((0, 61, 274, 61 + H))
UNDER = Image.open(ART / "under.png").convert("RGBA").crop((0, 30, W, 30 + H))
STILL, PUSH, GATHER, BACK = 0, 1, 2, 3


def finish_room():
    """Carpet in two flat tones, and the two masts, thinner than the grid, drawn whole."""
    d = ImageDraw.Draw(ROOM)
    d.rectangle((0, FLOOR, 274, H), CARPET)
    d.rectangle((0, FLOOR, 274, FLOOR), SEAM)
    d.rectangle((0, 81, 274, H), CARPET2)
    dither(d, 0, 274, 80, CARPET, CARPET2)
    d.line((125, 5, 125, 11), (214, 170, 96))
    d.line((197, 5, 197, 11), (206, 206, 220))


finish_room()


def slide(im, n, last=False):
    """What is on the screen: the topic, who takes it, how much of it is left; at the end, who got it."""
    d = ImageDraw.Draw(im)
    d.rectangle((9, 18, 58, 46), PAGE)
    if last:
        write(im, 16, 23, "KTO?", LINE), write(im, 22, 33, "WY", TEAL)
    else:
        write(im, 19, 20, "TEMAT" if n < 48 else "KTO?", TEAL)
        for i, h in enumerate((4, 7, 5, 10) if n % 2 else (6, 4, 9, 7)):
            d.rectangle((12 + i * 5, 43 - h, 14 + i * 5, 43), AMBER if i == n % 4 else LINE)
        d.line((36, 33, 53, 33), LINE), d.line((36, 36, 50, 36), LINE)
    tiny(im, 58 - 4 * len(f"{n}/112"), 40, f"{n}/112", INK)


def room(f, n=47, last=False):
    im = ROOM.copy()
    slide(im, n, last)
    d = ImageDraw.Draw(im)
    for i, (x, y) in enumerate(((157, 59), (146, 54), (188, 48), (78, 52))):  # somebody in the city goes home
        if (f + i * 17) // 23 % 2:
            d.rectangle((x, y, x + 1, y), (255, 206, 112))
    return im


def table(im, f, kasia=0):
    """The far side of the table: four people and four laptops, and nobody looks up."""
    for i, x in enumerate((100, 126, 152, 178)):
        other = (f + i * 13) // 30 % 3 == 1 if i < 3 else kasia
        a = TABLE[i + (4 if other else 0)]
        put(im, a, x, 61 - (1 if i == 0 and f // 4 % 3 == 0 else 0))
    d = ImageDraw.Draw(im)
    d.rectangle((84, 60, 200, 60), (238, 232, 236)), d.rectangle((84, 61, 200, 62), (176, 170, 196)), d.rectangle((84, 63, 200, 63), INK)
    for x in (90, 192):
        d.rectangle((x, 64, x + 1, 77), (120, 112, 148)), d.rectangle((x - 2, 78, x + 3, 78), INK)


def chair(im, who, pose, x, y):
    x, y = round(x), round(y)
    ImageDraw.Draw(im).rectangle((x - 10, y - 1, x + 14, y), (48, 40, 74))
    put(im, who[pose], x, y)


def rolled(t, step=26, beats=11):
    """How far a chair has rolled `t` pictures after its first push, and the pose: gather, push, glide."""
    if t < 0:
        return 0.0, STILL
    n, k = divmod(t, beats)
    part = [0, 0.02, 0.05, 0.2, 0.38, 0.54, 0.68, 0.79, 0.88, 0.94, 0.98][k]
    return (n + part) * step, GATHER if k < 3 else PUSH if k < 7 else STILL


def way(at, gone):
    """From a place at the table along the carpet and up to the open door."""
    x = at + gone
    return x, 87 - 13 * min(1.0, max(0.0, (x - 186) / 46))


SEATS = ((112, HERO), (138, AGA), (164, OLEK))  # between the four of the far side, so every face shows


def view(im, x0):
    return im.crop((x0, 0, x0 + W, H))


# --- before the race ---------------------------------------------------------------------------------


def m_meeting():
    """The city at dusk, slide 47 of 112: the topic. The next one asks who takes it, and everybody has something to read."""
    for f in range(34):
        im = room(f, 47 if f < 7 else 48)
        put(im, DIRECTOR[1 if f < 8 else 2 if f < 20 else 3 if f < 27 else 0], 71, 75)
        table(im, f)
        for x, who in SEATS:
            chair(im, who, STILL, x, 86)
        yield view(im, 0)


def m_feet():
    """Under the table a white shoe thinks, and then pushes, very quietly."""
    for f in range(20):
        im = UNDER.copy()
        k = max(0, f - 10)
        x = 112 + (0 if k < 1 else [1, 4, 8, 13, 19, 26, 34, 42, 50, 57][k - 1])
        put(im, FEET[0 if f < 5 else 1 if f < 10 else 2 if f < 17 else 0], x, 83)
        yield im


def m_roll():
    """Three chairs leave, one after the other, faces to the screen. Nobody looks up."""
    for f in range(62):
        im = room(f + 34, 48 if f < 40 else 49)
        put(im, DIRECTOR[0 if f < 30 else 1], 71, 75)
        table(im, f + 34)
        gone = []
        for i, (x0, who) in enumerate(SEATS):
            far, pose = rolled(f - 3 - (2 - i) * 7)
            x, y = way(x0, far)
            gone.append((y, x, who, BACK if i == 0 and f < 9 else pose))
        for y, x, who, pose in sorted(gone, key=lambda g: g[0]):
            chair(im, who, pose, x, y)
        yield view(im, 82)


def bust(a):
    """A head and shoulders whose blazer goes on down past the picture's edge."""
    b = np.array(a)
    end = np.where(b[..., 3] > 0)[0].max() - 2
    return Image.fromarray(np.vstack([b[:end], np.repeat(b[end - 1 : end], 60, 0)]))


FACES = {k: bust(a) for k, a in zip(("still", "blink", "say", "down", "nod", "past"), KASIA)}


def behind(f):
    """Behind her: the same window, dark, the Palace clear between her and the words."""
    a = np.array(view(room(f, 49), 36))
    a[..., :3] = (a[..., :3] * 0.42).astype(np.uint8)
    return Image.fromarray(a)


def face(im, name, x=48, y=0):
    a = FACES[name]
    lay(im, a, x - a.width / 2, y - 14)


def m_kasia():
    """One person did look up."""
    for f in range(26):
        im = behind(f)
        face(im, "down" if f < 13 else "blink" if f < 15 else "still")
        yield im


# --- her face ----------------------------------------------------------------------------------------


def f_wait():
    for f in range(48):
        im = behind(f)
        name = "blink" if f in (10, 11, 41) else "nod" if 22 <= f < 33 else "still"
        face(im, name, y=1 if 8 <= f % 24 < 20 else 0)
        yield im


def f_ask():
    for f in range(14):
        im = behind(f)
        face(im, "say" if f < 12 and f // 2 % 2 == 0 else "still")
        yield im


def f_good():
    """She thinks about it, and goes back to her laptop."""
    for f in range(20):
        im = behind(f)
        face(im, "still" if f < 4 else "past" if f < 10 else "nod" if f < 16 else "still")
        yield im


def f_bad():
    """She has heard this one."""
    for f in range(18):
        im = behind(f)
        face(im, "still" if f < 5 else "blink" if f < 8 else "still")
        yield im


# --- after the race ----------------------------------------------------------------------------------


def a_back():
    """They come back to the same places, and he is just finishing. A leaf has come along."""
    for f in range(56):
        im = room(f, 111 if f < 30 else 112, f >= 30)
        put(im, DIRECTOR[0 if f < 24 else 3 if f < 32 else 1], 71, 75)
        table(im, f + 8)
        gone = []
        for i, (x0, who) in enumerate(SEATS):
            t = 33 + i * 7 - f
            far, pose = rolled(t)
            x, y = way(x0, far)
            gone.append((y, x, who, i, pose))
        for y, x, who, i, pose in sorted(gone, key=lambda g: g[0]):
            chair(im, who, pose, x, y)
            if i == 2:
                s = Sprite()
                s.box(x + 1, y - 35, 2, 1, GREEN), s.box(x + 2, y - 36, 3, 1, GREEN), s.box(x + 1, y - 34, 1, 1, GREEN2)
                s.put(im)
        yield view(im, 60)


def pointer(im, x, y, c=AMBER):
    x, y = round(x), round(y)
    s = Sprite()
    for i, w in enumerate((1, 2, 3, 4, 5, 6, 3)):
        s.box(x, y + i, w, 1, c)
    s.box(x + 3, y + 7, 1, 2, c)
    s.put(im)


def a_invite():
    """The laptop: an invitation comes. NO is grey."""
    for f in range(54):
        im = Image.new("RGBA", (W, H), (30, 26, 48, 255))
        d = ImageDraw.Draw(im)
        d.rectangle((6, 3, 185, H), INK), d.rectangle((9, 6, 182, H), (66, 92, 128))
        d.rectangle((9, 6, 182, 12), (44, 62, 92))
        for i in range(3):
            d.rectangle((12 + i * 5, 8, 14 + i * 5, 10), (120, 146, 178))
        d.rectangle((15, 17, 88, 74), PAGE), write(im, 19, 21, "NOTATKI", TEAL)
        for i in range(6):
            d.rectangle((19, 34 + i * 6, 19 + (58, 44, 62, 36, 54, 48)[i], 35 + i * 6), LINE)
        n = f - 8
        if n >= 0:
            x = 62 + [90, 44, 14, -3, 0][min(n, 4)]
            s = Sprite()
            s.box(x, 15, 112, 54, WHITE), s.box(x, 15, 112, 11, TEAL)
            s.put(im)
            d = ImageDraw.Draw(im)
            if n >= 4:
                write(im, x + 4, 17, "KASIA, HR", WHITE)
                write(im, x + 6, 30, "TEMAT", INK, 2)
                write(im, x + 6, 50, "PN 8:00", TEAL)
                d.rectangle((x + 54, 50, x + 78, 63), LINE), write(im, x + 59, 53, "NIE", (196, 212, 224))
                on = f >= 45
                d.rectangle((x + 82, 50, x + 106, 63), (24, 124, 74) if on else (44, 160, 98)), write(im, x + 86, 53, "TAK", WHITE)
        steps = ((0, 40, 60), (14, 40, 60), (22, 127, 58), (31, 127, 58), (37, 158, 57), (99, 158, 57))
        for (t0, x0, y0), (t1, x1, y1) in zip(steps, steps[1:]):
            if t0 <= f < t1:
                k = (f - t0) / (t1 - t0)
                pointer(im, x0 + (x1 - x0) * k, y0 + (y1 - y0) * k + (1 if f in (25, 28, 45, 46) else 0))
        yield im


def a_kasia():
    """She looks up from the same laptop, says one thing, and works on."""
    for f in range(48):
        im = behind(f)
        name = "down" if f < 8 else "blink" if f < 10 else "say" if 14 <= f < 28 and f // 2 % 2 == 0 else "still" if f < 38 else "down"
        face(im, name)
        yield im


FILMS = {
    "chairs_out": [m_meeting, m_feet, m_roll, m_kasia],
    "kasia_wait": [f_wait],
    "kasia_ask": [f_ask],
    "kasia_good": [f_good],
    "kasia_bad": [f_bad],
    "chairs_back": [a_back, a_invite, a_kasia],
}

if __name__ == "__main__":
    save(sys.argv[1], {k: v for k, v in FILMS.items() if len(sys.argv) < 3 or k in sys.argv[2:]})
