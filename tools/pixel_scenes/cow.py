"""The cow's film (cow_lift.gd, F 2026-12-26): the roof where a taped-up boar stands in for Mućka, her day off on the
Poniatówka beach, and the music video that ends with the boar on her towel. Everybody keeps a straight face.

usage: python3 cow.py FRAMES.npz [scene ...]   (then pack.py FRAMES.npz NAME DIR --fps=12, and pack.gd)

The places are real: the Palace from the roof of Chałubińskiego 8, the Old Town over the Vistula from the beach. The
people are invented; art/cow/ holds the sheets as they come out of snap.py. A wide shot is 480 x 222 points, a close-up
240 x 111 at twice the size. What is said, the comments and the time card are the player's (data/pixel_scenes.json):
they come in two languages. Only the video's titles are drawn here, they are names.
"""

import math
import pathlib
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = pathlib.Path(__file__).parent
ART = HERE / "art" / "cow"
PLEX = str(HERE.parents[1] / "game" / "fonts" / "ui" / "IBMPlexSans-SemiBold.ttf")
W, H, FPS = 480, 222, 12
INK, PAPER, GOLD, RED = (22, 24, 40), (250, 246, 236), (255, 205, 60), (228, 50, 60)
## The roof: its picture's top row in a wide shot, where feet stand, where the canteen board's name goes.
ROOF_Y, ROOF_FEET, BOARD = 64, 268, (446, 193)
## The beach: the top row, where the towel, the box, the windbreak and the neighbour stand.
BEACH_Y, TOWEL, BOX, BREAK, NEIGHBOUR = 32, (186, 246), (64, 238), ((92, 220), (214, 220)), (404, 246)


# --- the sheets -----------------------------------------------------------------------------------


def sheet(name, cols, rows):
    """The poses of a sheet, each cut to what is drawn of it."""
    a = Image.open(ART / f"{name}.png").convert("RGBA")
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


def place(name):
    return Image.open(ART / f"{name}.png").convert("RGBA")


def flip(im):
    return im.transpose(Image.FLIP_LEFT_RIGHT)


PYZA, WALK, PYZA_FACE, PYZA_MINI = sheet("pyza", 4, 2), sheet("walk", 4, 1), sheet("pyzabust", 3, 2), sheet("pyzamini", 4, 2)
VIKA = sheet("vika", 4, 1)
COW, COW_LIES, COW_FACE, COW_MINI = sheet("cowstand", 2, 2), sheet("cowlie", 2, 2), sheet("cowface", 2, 1), sheet("cowmini", 2, 2)
BOAR, BOAR_HORNS, BOAR_FACE = sheet("boar", 2, 2), sheet("boars", 2, 2), sheet("boarface", 3, 1)
MAN, PROPS, COOL_BOX = sheet("neigh", 2, 2), sheet("props", 3, 2), sheet("propsm", 3, 2)[5]
PLACES = {n: place(n) for n in ("roof", "roof_dusk", "beach", "beach_dusk", "phone", "mini")}


def put(im, a, x, y):
    im.paste(a, (int(x), int(y)), a)


def stand(im, a, x, y, shadow=True):
    """`a` with its feet at `y`, its middle at `x`."""
    if shadow:
        flat = Image.new("RGBA", im.size)
        r = a.width * 0.46
        ImageDraw.Draw(flat).ellipse((x - r, y - 5, x + r + 6, y + 3), fill=(40, 20, 70, 90))
        im.alpha_composite(flat)
    put(im, a, x - a.width // 2, y - a.height)


def word(text, size, colour, line=0):
    """A word in hard pixels, with an ink line `line` points thick."""
    m = Image.new("L", (400, size * 2 + 8))
    d = ImageDraw.Draw(m)
    d.fontmode = "1"
    d.text((6, 4), text, 255, font=ImageFont.truetype(PLEX, size))
    a = np.array(m) > 0
    out = np.zeros((*a.shape, 4), np.uint8)
    edge = a.copy()
    for _ in range(line):
        edge = edge | np.roll(edge, 1, 0) | np.roll(edge, -1, 0) | np.roll(edge, 1, 1) | np.roll(edge, -1, 1)
    out[edge] = (*INK, 255)
    out[a] = (*colour, 255)
    im = Image.fromarray(out)
    return im.crop(im.getbbox())


for _n in ("roof", "roof_dusk"):
    _w = word("MUĆKA", 11, PAPER)
    put(PLACES[_n], _w, BOARD[0] - _w.width // 2, BOARD[1])


def wide(im, y):
    return im.crop((0, y, W, y + H))


def near(im, x=0, y=0):
    return im.crop((x, y, x + W // 2, y + H // 2)).resize((W, H), Image.NEAREST)


def titles(im, first, second, t, x=None):
    """The video's names, in the middle or from `x` on, and the camera's REC."""
    for text, size, colour, y in ((first, 25, GOLD, 32), (second, 14, PAPER, 51)):
        w = word(text, size, colour, 2)
        put(im, w, 188 - w.width // 2 if x is None else x, y - w.height)
    put(im, word("REC", 12, PAPER, 2), 444, 12)
    if int(t * 2) % 2 == 0:
        ImageDraw.Draw(im).ellipse((431, 13, 439, 21), fill=RED, outline=INK)
    return im


def beat(t, a=2.0, on=0.5):
    """1 in the first part of every beat, `a` beats a second."""
    return 1 if (t * a) % 1 < on else 0


def rap(t):
    return (0, 1, 0, 2)[int(t * 3.4) % 4]


# --- the roof -------------------------------------------------------------------------------------


def roof(pyza, at, vika, star, dusk=False):
    im = PLACES["roof_dusk" if dusk else "roof"].copy()
    low = 7 if dusk else 0
    stand(im, star, 256, ROOF_FEET + (4 if dusk else 0))
    stand(im, pyza, at, ROOF_FEET + low)
    if vika is not None:
        stand(im, vika, 386, ROOF_FEET + 2)
    return im


def r_action(t):
    """He raps beside the star. Then he looks at the star."""
    pose = 0 if t < 1.3 else rap(t) if t < 3.3 else 3
    star = BOAR_HORNS[0] if t < 3.3 or t % 0.9 < 0.1 else BOAR_HORNS[1]
    return wide(roof(PYZA[pose], 150, VIKA[0 if t < 3.3 else 1], star), ROOF_Y)


def talks(t, start, stop, still=0):
    """His face while he says something: a blink, then the mouth."""
    if start <= t < start + 0.12:
        return PYZA_FACE[2]
    return PYZA_FACE[1 if start < t < stop and int(t * 7) % 2 else still]


def r_boar(t):
    im = PLACES["roof"].crop((100, 62, 340, 173))
    stand(im, flip(PYZA_FACE[3]) if t < 0.8 else talks(t, 0.8, 2.0, 4 if t >= 2 else 0), 120, 111, False)
    return near(im)


def r_star(t):
    """The boar blinks twice. A horn slips."""
    im = PLACES["roof"].crop((20, 72, 260, 183))
    a = BOAR_FACE[1 if 0.5 < t < 0.65 or 1.45 < t < 1.6 else 0 if t < 1.6 else 2]
    put(im, a, 120 - a.width // 2 + (1 if 1.6 < t < 1.75 else 0), 118 - a.height)
    return near(im)


def r_where(t):
    return wide(roof(PYZA[4 if t < 1.3 else 3], 150, VIKA[1 if t < 1.3 else 2], BOAR_HORNS[2]), ROOF_Y)


# --- the beach ------------------------------------------------------------------------------------

GRAINS = np.random.default_rng(3).random((90, 4))
WIND, HOOK = 2.5, 3.1
RING = TOWEL[1] - COW_LIES[0].height + 6


def shadow_over(im, t):
    """The helicopter's shadow runs over the sand before anyone hears it."""
    flat = Image.new("RGBA", im.size)
    d = ImageDraw.Draw(flat)
    x, y, c = 560 - (t - 1.6) * 330, 236, (50, 30, 80, 105)
    d.ellipse((x - 44, y - 9, x + 40, y + 9), fill=c)
    d.rectangle((x + 30, y - 2, x + 100, y + 2), fill=c)
    d.ellipse((x + 92, y - 7, x + 108, y + 7), fill=c)
    a = 5 if int(t * 12) % 2 else -5
    d.polygon([(x - 92, y - a), (x - 92, y - a + 4), (x + 88, y + a), (x + 88, y + a - 4)], fill=c)
    im.alpha_composite(flat)


def sand(im, t, gone):
    """The rotor's wind, and somebody's newspaper."""
    d = ImageDraw.Draw(im)
    for a, b, s, z in GRAINS:
        x, y = (a * 560 + t * (420 + 500 * s)) % 560 - 40, 140 + b * 110
        d.rectangle((x, y, x + (2 if z > 0.6 else 0), y), fill=(206, 150, 96) if z > 0.5 else (255, 226, 160))
    if 0.2 < gone < 1.5:
        k = gone - 0.2
        leaf = ((0, 0), (13, -4), (24, 1), (11, 5)) if int(t * 8) % 2 else ((0, 2), (12, 3), (20, -7), (8, -8))
        d.polygon([(372 + k * 150 + x, 168 - k * 90 + y) for x, y in leaf], fill=(244, 238, 226), outline=INK)


def hook(im, low):
    a = PROPS[4]
    x, y = 202, low - a.height
    put(im, a, x - 2 - a.width // 2, y)
    d = ImageDraw.Draw(im)
    for i in range(max(0, int(y))):
        d.line((x - 1, i, x + 1, i), INK)
        d.point((x, i), (222, 170, 80) if i // 2 % 2 else (176, 120, 50))


def beach(t, cow, low=None, blown=True):
    """Her day off, `t` seconds in. `low`: how far the hook has come down; `blown`: the sand is in the picture."""
    im = PLACES["beach"].copy()
    gone = max(0.0, t - WIND)
    for x, y in BREAK:
        stand(im, PROPS[1 if gone > 0.1 else 0], x + (int(gone * 3) % 2 if gone else 0), y, False)
    if 1.6 < t < 3.6 and blown:
        shadow_over(im, t)
    if gone < 0.9:  # the umbrella goes first
        k = max(0.0, gone - 0.25)
        a = PROPS[2 if gone < 0.25 else 3]
        put(im, a, 268 + k * 330, 226 - a.height - k * 170)
    stand(im, COOL_BOX, *BOX)
    stand(im, COW_LIES[cow], *TOWEL)
    stand(im, MAN[1 if gone > 0.2 else 0], *NEIGHBOUR)
    if gone and blown:
        sand(im, t, gone)
    if low is not None:
        hook(im, low)
    return im


def b_off(t):
    """She chews. A shadow, the wind, a hook. She looks up."""
    chews = beat(t, 2.2, 0.45)
    return wide(beach(t, chews if t < 3 else 2, None if t < HOOK else min(RING, 32 + (t - HOOK) * 95)), BEACH_Y)


def b_look(t):
    return near(beach(4.5 + t, 3, RING, False), 66, 137)


# --- the music video ------------------------------------------------------------------------------


def v_clip(t):
    """She steals it by standing there. He is asked to move, moves, and the title changes places too."""
    star = COW[beat(t)]
    if t < 3.2:
        im = roof(PYZA[rap(t)], 188, None, star, True)
    elif t < 4.5:
        im = roof(flip(WALK[int(t * 7) % 4]), 188 - (t - 3.2) * 66, None, star, True)
    else:
        im = roof(flip(PYZA[6]), 102, None, star, True)
    im = wide(im, ROOF_Y)
    return titles(im, "MŁODY PYZA", "feat. Mućka", t) if t < 4.5 else titles(im, "MUĆKA", "feat. Młody Pyza", t)


def v_muu(t):
    im = PLACES["roof_dusk"].crop((100, 62, 340, 173))
    a = COW_FACE[beat(t)]
    put(im, a, 112 - a.width // 2, 124 - a.height + 2 * beat(t))
    return titles(near(im), "MUĆKA", "feat. Młody Pyza", t, 13)


def green_of(im):
    """Where the phone's screen is, and its corner."""
    v = np.array(im).astype(int)
    on = (v[..., 1] > 150) & (v[..., 0] < 110) & (v[..., 2] < 110)
    y, x = np.nonzero(on)
    return on, (x.min(), y.min(), x.max() + 1, y.max() + 1)


SCREEN, (SX, SY, SX2, SY2) = green_of(PLACES["phone"])


def v_phone(t):
    """The video on somebody's phone, in the tram."""
    film = PLACES["mini"].crop((0, 18, 160, 106))
    stand(film, COW_MINI[beat(t)], 82, 78)
    stand(film, flip(PYZA_MINI[6]), 38, 78)
    w, h = SX2 - SX, SY2 - SY
    lay = Image.new("RGBA", PLACES["phone"].size)
    lay.paste(film.crop((80 - w // 2, 2, 80 - w // 2 + w, 2 + h)), (SX, SY))
    d = ImageDraw.Draw(lay)
    d.rectangle((SX + 5, SY2 - 4, SX2 - 6, SY2 - 3), (90, 80, 110))
    d.rectangle((SX + 5, SY2 - 4, SX + 20 + int(t * 14), SY2 - 3), RED)
    a = np.array(PLACES["phone"])
    a[SCREEN] = np.array(lay)[SCREEN]
    return near(Image.fromarray(a), 0, 36 + int(t * 1.5) % 2)


def v_guy(t):
    im = PLACES["roof_dusk"].crop((100, 62, 340, 173))
    stand(im, PYZA_FACE[5] if t < 0.6 else talks(t, 0.63, 1.6), 120, 111, False)
    return near(im)


def v_towel(t):
    """Evening on the beach. Somebody lies on her towel."""
    im = PLACES["beach_dusk"].copy()
    for x, y in BREAK:
        stand(im, PROPS[0], x, y, False)
    put(im, PROPS[2], 268, 226 - PROPS[2].height)
    stand(im, COOL_BOX, *BOX)
    stand(im, BOAR[3], *TOWEL)
    stand(im, MAN[3 if 0.6 <= t <= 2.3 else 2], *NEIGHBOUR)
    return wide(im, BEACH_Y)


## Scene: (shot, seconds). data/pixel_scenes.json times the words to these.
FILMS = {
    "cow_roof": ((r_action, 4.0), (r_boar, 2.6), (r_star, 2.9), (r_where, 3.0)),
    "cow_beach": ((b_off, 4.5), (b_look, 1.9)),
    "cow_clip": ((v_clip, 5.6), (v_muu, 1.7), (v_phone, 4.2), (v_guy, 2.3), (v_towel, 4.6)),
}


def few(shot, most=112):
    """A shot with at most `most` colours in a picture (style_check.py): the closest two become one, until it has."""
    a = np.array(shot)
    code = (a[..., 0].astype(np.int32) << 16) | (a[..., 1].astype(np.int32) << 8) | a[..., 2]
    names, which, count = np.unique(code, return_inverse=True, return_counts=True)
    which = which.reshape(code.shape)
    rgb = np.stack([names >> 16, names >> 8 & 255, names & 255], 1).astype(int)
    now = np.arange(len(names))
    far = ((rgb[:, None] - rgb[None]) ** 2).sum(-1) + np.eye(len(names), dtype=int) * 10**9
    has = [np.bincount(w.ravel(), minlength=len(names)) > 0 for w in which]
    while max(len(np.unique(now[h])) for h in has) > most:
        x, y = np.unravel_index(far.argmin(), far.shape)
        x, y = (x, y) if count[x] >= count[y] else (y, x)
        now[now == y] = x
        far[y], far[:, y] = 10**9, 10**9
    return rgb[now[which]].astype(np.uint8)


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    out = {}
    for name in sys.argv[2:] or FILMS:
        shots = [[np.asarray(shot(i / FPS).convert("RGB")) for i in range(round(s * FPS))] for shot, s in FILMS[name]]
        out[name] = np.concatenate([few(s) for s in shots])
        print(f"{name}: {len(out[name])} pictures, shots of {[len(s) for s in shots]}")
    np.savez(sys.argv[1], **out)


if __name__ == "__main__":
    main()
