"""The door of Smoła (rave.gd): the queue, tourists who don't get in, the bouncer's face while he asks, the second try
after a lap round the palm, the sticker on the phone, and the photo after the club. Nobody here shows a feeling.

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
HOT = (255, 72, 72)
PAPER = (238, 228, 222)
HAIR = (206, 170, 112)


def beat(f):
    """The bass through the wall: 1 on the kick, falling off (about 144 kicks a minute)."""
    return [1.0, 0.7, 0.4, 0.15, 0.0][f % 5]


def cells(name, cols, rows):
    a = Image.open(ART / f"{name}.png").convert("RGBA")
    w, h = a.width // cols, a.height // rows
    return [a.crop((c * w, r * h, c * w + w, r * h + h)) for r in range(rows) for c in range(cols)]


def place(name):
    return Image.open(ART / f"{name}.png").convert("RGBA")


def dress(a, colours):
    """The same figure in other clothes: every colour near a key gets the value's hue, its own light kept."""
    b = np.array(a)
    c = b[..., :3].astype(int)
    for (test, new) in colours:
        m = test(c[..., 0], c[..., 1], c[..., 2]) & (b[..., 3] > 0)
        light = c.sum(-1, keepdims=True) / max(1, c[m].sum(-1).max() if m.any() else 1)
        b[m, :3] = (np.array(new) * light)[m].clip(0, 255)
    return Image.fromarray(b)


def blond(a):
    """The player's hair in an ordinary colour (the sheet drew it white, as his shoes are)."""
    top = a.getbbox()[1]
    head = dress(a.crop((0, 0, a.width, top + 11)), [(lambda r, g, b: (r > 150) & (abs(r - b) < 60) & (g > 140), HAIR)])
    a = a.copy()
    a.paste(head, (0, 0))
    return a


def regular(a):
    """A walking figure of the player's, all in black and dark-haired: somebody who is here every week."""
    return dress(a, [(lambda r, g, b: (r > 200) & (g > 90) & (g < 160) & (b < 80), (44, 42, 54)), (lambda r, g, b: (b > r + 25) & (b > 90), (50, 47, 62)),
                     (lambda r, g, b: (abs(r - HAIR[0]) < 60) & (r - b > 50) & (r - b < 110) & (g > 110) & (r - g < 48), (70, 48, 44)),
                     (lambda r, g, b: (r > 190) & (b > 190), (60, 56, 70))])  # fmt: skip


BOUNCER, QUEUE, TOURISTS, HEROES = cells("bouncer", 4, 2), cells("queue", 5, 2), cells("tourists", 4, 2), cells("heroes", 4, 3)
KOLEK, FACE, MATI, HANDS = cells("kolek", 4, 2), cells("face", 3, 2), cells("mati", 3, 2), cells("hands", 2, 2)
FRONT, FRONT_OPEN, CLOSE, CLOSE_OPEN, GATE, HALL = (place(n) for n in ("front_shut", "front_open", "close_shut", "close_open", "gate_open", "hall"))
IDLE, SHIFT, HEAD, STOP, _, _, _, _ = BOUNCER
STAND, STEP, STEP2, BACK = (blond(a) for a in HEROES[:4])
MATI_STAND, MATI_PHOTO, MATI_BACK, MATI_SELFIE = HEROES[4:8]
HUNTER, MATI_GO = blond(HEROES[8]), HEROES[11]
BACK_GO = blond(HEROES[10])  # drawn in a black jacket: right for the regular, and for the player in his own colours below


def own_clothes(a):
    """Orange T-shirt and blue jeans on the figure in black."""
    a, (x0, y0, x1, y1) = a.copy(), a.getbbox()
    dark = lambda r, g, b: (r + g + b > 96) & (r + g + b < 300) & (abs(r - b) < 40)
    for top, end, colour in ((y0 + 9, y0 + 24, (246, 136, 30)), (y0 + 24, y1 - 4, (92, 92, 176))):
        a.paste(dress(a.crop((0, top, a.width, end)), [(dark, colour)]), (0, top))
    return a


HERO_GO = own_clothes(BACK_GO)
SOLE = [(lambda r, g, b: (b > 90) & (r > 70) & (g < 60), (176, 172, 188))]  # a lifted shoe shows its sole, and it isn't purple
HERO_GO, MATI_GO = dress(HERO_GO, SOLE), dress(MATI_GO, SOLE)
WALK = [regular(a) for a in (STAND, STEP, STEP2, STEP)]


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


def waiting(im, f, x0=12, step=20):
    """The queue: black clothes, no talk. Now and then somebody moves an arm."""
    for i in range(5):
        put(im, QUEUE[i + (5 if (f + i * 11) // 26 % 2 else 0)], x0 + i * step, 82)
    fence(im, 0, x0 + 4 * step, 88)


def d_queue():
    """The street, the queue, and him. You and Mati come along the pavement."""
    for f in range(30):
        im = street(f, 128)
        put(im, IDLE if f < 18 else SHIFT, 128, 83)
        waiting(im, f)
        x = 214 - f * 1.4
        put(im, [STAND, STEP, STEP2, STEP][f // 3 % 4], x, 87, True), put(im, MATI_STAND, x + 19, 87 - f // 3 % 2, True)
        yield im


def d_tourists():
    """Four lads with a suitcase. He lets them finish. Then one hand, low, and they go."""
    for f in range(58):
        im = street(f, 128)
        put(im, HEAD if f < 20 else STOP, 132, 84)
        go = max(0, f - 36)
        for i in range(4):
            n = max(0, go - (3 - i))
            pose = TOURISTS[i] if not n else TOURISTS[4 + i] if n // 3 % 2 == 0 else TOURISTS[i].transpose(Image.FLIP_LEFT_RIGHT)
            put(im, pose, 26 + i * 21 - n * 3, 86 - (1 if n and n // 3 % 2 else 0))
        yield im


def d_regular():
    """A regular. Nobody says a word; the bouncer gives him half a step."""
    for f in range(46):
        im = street(f, 118)
        x = min(118, -12 + f * 4.2)
        inside = max(0, f - 32)
        side = min(1.0, max(0, f - 15) / 4) * (1 - min(1.0, max(0, f - 38) / 4))
        if inside:
            if inside < 9:
                put(im, regular(BACK_GO) if inside // 2 % 2 else regular(BACK), 118, 85 - inside * 0.6)
        put(im, HEAD if 8 < f < 30 else IDLE, 124 + 20 * side, 84)
        if not inside:
            put(im, WALK[f // 3 % 4], x, 86)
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
            if i > 8:  # the light on the shoulder ends there; only the dark line goes on
                c[(c[..., :3].max(-1) > 110) & (c[..., 3] > 0), :3] = (42, 28, 66)
            out[:, n + col + step * i] = c
    out = np.vstack([out[: y1 - 3], np.repeat(out[y1 - 4 : y1 - 3], 110, 0)])
    if edges is not None:
        e = np.array(edges)
        for part in (np.s_[:, : n + x0], np.s_[:, n + x1 :], np.s_[y1 - 4 :]):
            out[part] = e[part]
    return Image.fromarray(out)


WIDE = widen(FACE[0])
MATI_CALM = [Image.fromarray((np.array(a) * (0.86, 0.86, 0.94, 1)).astype(np.uint8)) for a in MATI]  # the same night on both faces
FACES = {k: widen(a, edges=WIDE) for k, a in zip(("still", "blink", "say", "down", "nod", "past"), FACE)}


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
    lay(im, a, x - a.width / 2, y - 10)


def d_up():
    """And there he is, looking past you, then at you. Ends on the picture the questions start from."""
    for f in range(20):
        im = behind(f)
        face(im, "past" if f < 9 else "blink" if f < 11 else "still")
        yield im


def f_wait():
    """He waits: breathes, blinks, once looks you over."""
    for f in range(48):
        im = behind(f)
        name = "blink" if f in (12, 13, 40) else "down" if 22 <= f < 34 else "still"
        face(im, name, y=1 if 8 <= f % 24 < 20 else 0)
        yield im


def f_ask():
    for f in range(14):
        im = behind(f)
        face(im, "say" if f < 12 and f // 2 % 2 == 0 else "still")
        yield im


def f_good():
    """One nod, a small one."""
    for f in range(18):
        im = behind(f)
        face(im, "nod" if 4 < f < 12 else "still")
        yield im


def f_bad():
    """He looks past you. You are not here any more."""
    for f in range(20):
        im = behind(f)
        face(im, "still" if f < 4 else "blink" if f in (4, 5) else "past")
        yield im


# --- the second try --------------------------------------------------------------------------------


def a_back():
    """The same two people in the same clothes, half a street later."""
    for f in range(20):
        im = street(f, 128)
        put(im, IDLE, 134, 84)
        x = 60 + min(f, 11) * 2
        put(im, STAND if f > 11 else [STAND, STEP, STEP2, STEP][f // 3 % 4], x, 87), put(im, MATI_STAND, x - 20, 87 - (f // 3 % 2 if f < 12 else 0))
        yield im


def a_look():
    """He looks them over for a long time."""
    for f in range(58):
        im = behind(f)
        name = "still" if f < 5 else "down" if f < 18 else "say" if 20 <= f < 27 and f // 2 % 2 == 0 else "past" if 31 <= f < 40 else "nod" if 42 <= f < 47 else "still"
        face(im, "say" if 47 <= f < 52 and f // 2 % 2 else name)
        yield im


# --- the sticker, the door, the coat ---------------------------------------------------------------


def i_photo():
    """Mati wants a photo of the door. Nobody has told him."""
    for f in range(20):
        im = street(f, 128)
        put(im, IDLE if f < 12 else HEAD, 134, 84)
        put(im, STAND, 40, 87), put(im, MATI_STAND if f < 5 else MATI_PHOTO, 76, 87)
        yield im


def blob(a):
    """The middle of the white sticker in a picture of a hand."""
    b = np.array(a).astype(int)
    ys, xs = np.where((b[..., :3].min(-1) > 205) & (b[..., 3] > 0))
    return round(np.median(xs)), round(np.median(ys))


def i_sticker():
    """A white sticker on the camera. It takes him a second; he does it four hundred times a night."""
    (px, py), (hx, hy) = blob(HANDS[1]), blob(HANDS[2])
    hit, off = 10, 16
    hands = [Image.fromarray(np.pad(np.array(a)[:, :137], ((0, 0), (0, 60), (0, 0)), "edge")) for a in HANDS[2:]]  # the sleeve goes on
    for f in range(28):
        im = behind(f, 30)
        lay(im, HANDS[1 if f >= hit else 0], -14, -8)
        k = (1 - min(1.0, f / hit)) ** 2 if f <= hit else 0.0 if f < off else ((f - off) / (28 - off)) ** 1.5
        lay(im, hands[0 if f < hit else 1], px - hx - 14 + 150 * k, -8 + py - hy + 14 * k)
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
        for x, still, go, ph in ((82, BACK, HERO_GO, 0), (108, MATI_BACK, MATI_GO, 1)):
            put(im, go if walk and (f // 2 + ph) % 2 else still, x + (96 - x) * walk * 0.02, y)
        yield im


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


def o_pose():
    """Outside again. The three of them stand for one photo; he doesn't mind."""
    for f in range(26):
        im = street(f, 128)
        put(im, IDLE if f < 14 else SHIFT, 128, 84), put(im, HUNTER, 90, 86), put(im, MATI_SELFIE, 56, 87)
        if f == 20:
            ImageDraw.Draw(im).rectangle((0, 0, W, H), PAPER)
        yield im


def o_photo():
    """The photo on the phone: Mati, you, the open gate. Nobody stands in it."""
    shot = street(1, 128)
    put(shot, HUNTER, 90, 86), put(shot, MATI_SELFIE, 56, 87)
    for f in range(34):
        im = behind(f)
        s = Sprite()
        s.box(16, 2, 160, 84, (64, 68, 104)), s.box(19, 5, 154, 78, INK)
        s.put(im)
        im.paste(shot.crop((19, 10, 173, 88)), (19, 5))
        yield im


def o_beside():
    """Mati reads it twice. The bouncer has been beside him all the time."""
    for f in range(62):
        im = behind(f, 120)
        a = FACES["say" if 40 <= f < 50 and f // 2 % 2 == 0 else "blink" if f in (12, 13, 55) else "past" if 34 <= f < 38 else "still"]
        lay(im, a, 138 - a.width / 2, -6)
        m = widen(MATI_CALM[0 if f < 8 else 1 if f < 10 else 5 if f < 18 else 3 if f < 21 else 4 if f < 30 and f // 2 % 2 else 3 if f < 52 else 2])
        lay(im, m, 46 - m.width / 2, -16)
        yield im


FILMS = {
    "smola_door": [d_queue, d_tourists, d_regular, d_up],
    "smola_wait": [f_wait],
    "smola_ask": [f_ask],
    "smola_good": [f_good],
    "smola_bad": [f_bad],
    "smola_again": [a_back, a_look],
    "smola_in": [i_photo, i_sticker, i_door, i_coat],
    "smola_out": [o_pose, o_photo, o_beside],
}

if __name__ == "__main__":
    save(sys.argv[1], {k: v for k, v in FILMS.items() if len(sys.argv) < 3 or k in sys.argv[2:]})
