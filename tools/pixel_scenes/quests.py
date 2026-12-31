"""What a quest is about, told in five seconds before it begins (activity.gd `_intro_film`, F 2026-12-31): who it is, what
is funny about them, what the player has to do. Then the drive.

usage: python3 quests.py FRAMES.npz [scene ...]   (then pack.py FRAMES.npz NAME DIR --fps=12, and pack.gd)

tajny_intro: Kebabulo sneaks past Kemal's in disguise with half the pavement filming him, so he needs somebody nobody knows.
boars_intro: a yoga class and a coffee rave of boars by the Palace, and the zoo would like them back.
The places are real: KEBAB U KEMALA in Aleje Jerozolimskie, the Palm, and the square before the Palace from a street photo.
The people are invented. art/quests/ holds the sheets as they come out of snap.py. How the movement is made: act.py.
"""

from act import *
from act import cells as cut
from chairs import write

Q = ART / "quests"


def cells(name, cols, rows=2):
    return cut(Q / f"{name}.png", cols, rows)


def place(name):
    return Image.open(Q / f"{name}.png").convert("RGBA")


WALK, FANS = [level([pin(c, "head") for c in cells(n, 4)]) for n in ("kwalk", "fans")]
STANDS = [pin(c) for c in cells("disguise", 4, 1)]
MASK, WAITS = [tidy(c) for c in cells("kface", 4)], [pin(c) for c in cells("waits", 4)]
HELI = cells("heli", 1, 1)[0]
HELI = HELI.crop(HELI.getbbox())
FALL, PIGLET, DJ = [level([pin(c) for c in cells(n, 4)]) for n in ("fall", "fall_small", "dj")]
LEAP, HOP = [[pin(c) for c in cells(n, 4)] for n in ("leap", "leap_small")]
PEOPLE, TOW = [pin(tidy(c, 80)) for c in cells("people", 4)], [c.crop(c.getbbox()) for c in cells("trailer", 2)]
SMALL = tidy(cut(ART / "first" / "tape_small.png", 4)[7])
KEMAL, PALM, SQUARE = place("kemal"), place("palm"), calm(calm(place("palace"), 1))
FLOOR = 105
write(KEMAL, 70, 133, "KEBAB U KEMALA", (246, 214, 120), 2)


def flash(im, x, y, n):
    """A phone's flash in three pictures."""
    if 0 <= n < 3:
        d = ImageDraw.Draw(im)
        r = (9, 5, 2)[n]
        d.line((x - r, y, x + r, y), PAPER), d.line((x, y - r, x, y + r), PAPER)
        if n == 0:
            d.rectangle((x - 2, y - 2, x + 2, y + 2), PAPER)


# --- Kebabulo ------------------------------------------------------------------------------------


def k_walk():
    """He sneaks. Everybody sneaks with him, in step. He stops, they run into each other's backs."""
    for f in range(21):
        go = min(f, 13)
        cam = go * 10 + (0 if f < 13 else round(6 * ease((f - 13) / 4)))
        im = KEMAL.crop((min(160, cam), 124, min(160, cam) + W, 124 + H))
        for i, (kind, x) in enumerate(((4, -14), (0, 38), (4, 96))):
            if i == 0:
                kind = 0
            over = 0 if f < 13 else round(7 * ease((f - 13) / 2) - 3 * ease((f - 16) / 3)) + i
            n = (f + (1 if i == 1 else 0)) % 8 if f < 14 else 3 if f < 15 else 0
            a, ax, ay = FANS[kind + n % 4]
            put(im, (a, ax, ay), x + over, FLOOR)
            flash(im, x + over + 27, FLOOR - 74, f - (3, 8, 14)[i]), flash(im, x + over + 27, FLOOR - 74, f - (16, 17, 18)[i])
        if f < 13:
            put(im, WALK[f % 8], 166, FLOOR)
        else:
            put(im, STANDS[2 if f < 16 else 3], 168, FLOOR)
        yield close(im)


def shut():
    """His speaking picture with the mouth of the silent one."""
    im = MASK[6].copy()
    x0, y0, _, _ = MASK[6].getbbox()
    im.paste(MASK[7].crop((x0 + 40, y0 + 53, x0 + 62, y0 + 59)), (x0 + 40, y0 + 53))
    return im


SHUT = shut()


def k_mask():
    """Close: the false moustache gives up first, then he does. Then he looks at who is holding the telephone: you."""
    for f in range(23):
        im = KEMAL.crop((65, 116, 65 + W, 116 + H))
        im.alpha_composite(Image.new("RGBA", im.size, (34, 18, 66, 132)))
        for i, (when, x, y) in enumerate(((1, 26, 34), (4, 214, 28), (9, 60, 60), (13, 226, 48), (18, 22, 40), (22, 230, 36))):
            flash(im, x, y, f - when)
        n = at(((0, 0), (3, 1), (4, 2), (6, 3), (8, 4), (10, 5), (12, 6), (19, 7)), f)
        a = MASK[n]
        if n == 7:  # the same hand points
            a = flip(a)
        elif n == 6 and f % 4 >= 2:
            a = SHUT
        q = MASK[0].getbbox()
        dy = {6: 1, 8: -2, 9: -1, 10: 1, 19: 3, 20: 1}.get(f, 0) + (1 if f % 8 < 4 else 0)
        lay(im, a, 188 - (q[0] + q[2]) // 2 + (1 if f in (8, 9) else 0), H - a.getbbox()[3] + 2 + dy)
        yield close(im)


def rolled(im, by):
    """The Palm stands beside the rotor, not on it."""
    return Image.fromarray(np.roll(np.array(im), by, 1))


PALM = rolled(PALM, 50)
TASH = np.array(MASK[0].crop((46, 78, 88, 95)))
TASH[TASH[..., :3].astype(int).sum(-1) > 130] = 0
TASH = tidy(Image.fromarray(TASH), 12)


def fronds(im, f):
    """The Palm in the wind of the rotor."""
    a = np.array(im)
    for y in range(2, 52):
        d = round(2.4 * math.sin(f * 1.1 + y * 0.32) * (1 - y / 70))
        row = a[y, 128:216].copy()
        a[y, 128:216] = np.roll(row, d, 0) if d else row
    return Image.fromarray(a)


def hatted(pose):
    """The coat is off, the hat stays: he is still nobody."""
    im, x, y = pose
    im = im.copy()
    b = im.getbbox()
    head = im.crop((0, b[1], im.width, b[1] + 5)).getbbox()
    hat = STANDS[2][0]
    q = hat.getbbox()
    hat = hat.crop((q[0], q[1], q[2], q[1] + 9))
    q = hat.getbbox()
    lay(im, hat, (head[0] + head[2]) // 2 - (q[0] + q[2]) // 2, b[1] - 3)
    return im, x, y


WAITS = [hatted(w) for w in WAITS]


def k_waits():
    """Under the Palm the table is laid: himself, a napkin, a helicopter."""
    n_at = ((0, 0), (2, 1), (4, 2), (7, 3), (10, 4), (12, 5), (20, 6), (22, 7))
    for f in range(27):
        top = round(2 + 22 * ease(f / 12))
        im = fronds(PALM, f).crop((0, top, W, top + H))
        shake = f % 2
        x, y = 10, 130 - top - HELI.height
        shadow(im, x + 4, x + HELI.width - 60, 131 - top)
        lay(im, HELI, x, y + shake)
        tail = im.crop((x + 171, y + 43 + shake, x + 194, y + 66 + shake))
        im.paste(tail.rotate(90 * (f % 4)), (x + 171, y + 43 + shake))
        d = ImageDraw.Draw(im)
        d.rectangle((x + 70, y + 40 + shake, x + 112, y + 84 + shake), (40, 26, 56)), d.rectangle((x + 70, y + 84 + shake, x + 114, y + 87 + shake), (92, 84, 130))
        lay(im, TASH, x + 4, y + 66 + shake)  # nobody will know the helicopter
        put(im, WAITS[at(n_at, f)], x + 92, 130 - top, dark=False)
        r = (112, 74, 26, 74)[f % 4]  # the blades: long, shorter, end on
        hx, hy = x + 88, y + 2
        d.rectangle((hx - r, hy - 1, hx + r, hy + 1), INK), d.line((hx - r + 1, hy, hx + r - 1, hy), (146, 132, 168))
        if f >= 9:  # what he thinks of
            k = min(3, f - 8)
            d.ellipse((74, 34 + 0, 78, 38), PAPER, INK), d.ellipse((66, 27, 72, 33), PAPER, INK)
            d.rounded_rectangle((44 - 9 * k, 16 - 5 * k + (f // 4 % 2), 44 + 6 * k, 18 + 4 * k + (f // 4 % 2)), 5, PAPER, INK)
            if k == 3:
                b = SMALL.getbbox()
                lay(im, SMALL, 40 - (b[0] + b[2]) // 2, 16 - (b[1] + b[3]) // 2 + (f // 4 % 2))
        for i in range(9):  # what the wind takes along
            px = (i * 41 + f * (9 + i % 4)) % 270 - 15
            py = 40 + (i * 23 + f * 3) % 66
            d.rectangle((px, py, px + 2, py), (96, 132, 62) if i % 2 else PAPER)
        yield close(im)


# --- the boars -----------------------------------------------------------------------------------


def water(im, f):
    """The fountain's jets move: every column of white slides by a point or two."""
    a = np.array(im)
    part = a[64:112, 196:262].copy()
    white = (part[..., 2] > 225) & (part[..., 1] > 185) & (part[..., 0] > 150)
    hide = (np.indices(white.shape).sum(0) * 7 + f * 3) % 11 < 3
    part[white & hide] = (176, 214, 255, 255)
    a[64:112, 196:262] = part
    return Image.fromarray(a)


def dust(im, x, y, t):
    if 0 <= t < 5:
        d = ImageDraw.Draw(im)
        for i in range(7):
            px, py = x + (i - 3) * (4 + t * 3), y - (3 - abs(i - 3)) * t * 0.8
            d.rectangle((px, py, px + 2 - t // 2, py + 1), (186, 160, 160))


def teacher():
    """She has a face, and nothing lies beside her mat."""
    out = []
    for (im, x, y), (ex, ey) in zip(PEOPLE[:2], ((51, 34), (49, 34))):
        im = im.copy()
        a = np.array(im)
        a[96:107, 20:34] = 0
        im = Image.fromarray(a)
        d = ImageDraw.Draw(im)
        d.rectangle((ex + 1, ey + 2, ex + 5, ey + 6), im.getpixel((ex + 2, ey + 1)))
        for dx in (0, 5):
            d.line((ex + dx, ey, ex + dx, ey + 1), INK)
        d.line((ex + 2, ey + 5, ex + 4, ey + 5), (176, 84, 84))
        out.append((im, x, y))
    return out


TEACHER = teacher()


def b_yoga():
    """The tree pose. The piglet can't, and so nobody can."""
    seq = ((-99, 0), (0, 3), (2, 4), (4, 5), (6, 6), (9, 7))
    for f in range(25):
        top = round(6 + 36 * ease(f / 10))
        im = water(SQUARE, f).crop((22, top, 22 + W, top + H))
        out = f >= 6
        put(im, TEACHER[1 if 12 <= f < 22 else 0], 218, FLOOR - 4)
        for i, (x, start) in reversed(list(enumerate(((26, 6), (66, 9), (112, 12), (158, 15))))):
            t = f - start
            who = PIGLET if i == 0 else FALL
            n = at(seq, t) if t >= 0 else (0, 1, 1, 0, 2, 2)[(f // 2 + i) % 6]
            if i == 0 and 2 <= f < 6:
                n = (2, 1, 2, 3)[f - 2]
            y = FLOOR + (3 if i % 2 else 0) - (3 if t == 5 else 1 if t == 6 else 0)
            dust(im, x + 14, y - 3, t - 4)
            put(im, who[n], x + (min(8, t * 2) if t > 0 else 0), y)
        yield close(im)


def turned(pose):
    a, x, y = pose
    return flip(a), a.width - x, y


def no_mat(pose):
    a = np.array(pose[0])
    a[pose[2] - 6 :] = 0
    return Image.fromarray(a), pose[1], pose[2] - 6


HOPS = [no_mat(p) for p in PIGLET[:3]]


def b_rave():
    """The coffee rave, eight in the morning. The piglet has found its balance."""
    colours = ((255, 108, 168), (255, 205, 60), (92, 206, 240))
    for f in range(15):
        im = water(SQUARE, f + 30).crop((30, 42, 30 + W, 42 + H))
        im.alpha_composite(Image.new("RGBA", im.size, (60, 24, 110, 96)))
        for i, c in enumerate(colours):  # lights
            a = math.sin(f * 0.55 + i * 2.1) * 80
            glow(im, ((120 + (i - 1) * 60, -4), (120 + (i - 1) * 60 + a + 24, H), (120 + (i - 1) * 60 + a - 24, H)), (*c, 58))
        d = ImageDraw.Draw(im)
        for i in range(12):
            x, y = (i * 53 + f * 2) % W, (i * 37 + f * 6) % H
            d.rectangle((x, y, x + 1, y + 1 + (f + i) % 2), colours[i % 3])
        beat = (0, 1, 2, 2, 3, 0)[f % 6]
        put(im, DJ[beat], 120, 88 + (1 if beat == 2 else 0))
        put(im, DJ[4 + beat], 50, FLOOR + 2), put(im, turned(DJ[4 + (0, 1, 2, 2, 3, 0)[(f + 3) % 6]]), 194, FLOOR + 2)
        ImageDraw.Draw(im).rectangle((104, FLOOR - 4, 136, FLOOR - 1), (92, 206, 240), INK)  # its mat stays where it is
        put(im, HOPS[(0, 1, 1, 0, 2, 2)[f % 6]], 120, FLOOR + 3 - (0, 6, 9, 9, 6, 1)[f % 6], dark=False)
        yield close(im)


def b_tow():
    """The trailer is on. They queue. The zoo keeper counts."""
    kinds = ((LEAP, 0, 98), (LEAP, 6, 58), (HOP, 12, 78), (LEAP, 17, 22))
    trailer, car = TOW[0], TOW[1]
    for f in range(30):
        im = water(SQUARE, f).crop((14 + f // 4, 42, 14 + f // 4 + W, 42 + H))
        sink = sum(1.5 * ease((f - s - 9) / 2) + settle(f - s - 9, 3, 1.6, 2) for _, s, _ in kinds if f >= s + 9)
        sink = round(sink)
        ticks = any(s + 9 <= f < s + 12 for _, s, _ in kinds)
        put(im, PEOPLE[7 if ticks or f % 9 < 4 else 6], 170, FLOOR - 8 + (1 if ticks and f % 2 else 0))
        bed = FLOOR + 3 - trailer.height + 6
        for who, s, x in kinds:  # who sits already
            t = f - s
            if t >= 9:
                a, ax, ay = who[7]
                n = who[6] if t < 11 else who[7]
                lay(im, n[0], x - n[1], bed + (3 if who is HOP else 13) - n[2] + sink + (2 if t < 11 else 0))
        shadow(im, -6, 176, FLOOR + 4), shadow(im, 180, 260, FLOOR + 4)
        lay(im, trailer, -8, FLOOR + 3 - trailer.height + min(4, sink)), lay(im, car, 170, FLOOR + 3 - car.height + (1 if sink > 3 and f % 4 == 0 else 0))
        for who, s, x in kinds:
            t = f - s
            if -1 <= t < 9:
                u = max(0, t - 1) / 8
                px = -46 + (x + 46) * u if t >= 0 else -56
                py = FLOOR - 2 - (FLOOR - 15 - bed) * u - 40 * 4 * u * (1 - u)
                n = (1, 1, 2, 3, 3, 4, 4, 5, 5, 6)[t + 1]
                put(im, who[n], px, py, dark=False)
        yield close(im)


FILMS = {"tajny_intro": [k_walk, k_mask, k_waits], "boars_intro": [b_yoga, b_rave, b_tow]}

if __name__ == "__main__":
    film(FILMS)
