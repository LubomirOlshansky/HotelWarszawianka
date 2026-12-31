"""Who the player is (F 2026-12-31): an office man from the 45th floor of the Spire whose job went to a laptop, and who
drives deliveries from the next morning on. Plays once, before the first drive (camera_shots.gd).

usage: python3 hero.py FRAMES.npz [scene ...]   (then pack.py FRAMES.npz NAME DIR --fps=12, and pack.gd)

Everything is drawn at 240 x 111 and shown at twice the size, so that people fill the picture. A person's sheet holds eight
pictures of ONE movement, set on the same spot by `pin`; the chair, the badge, the camera and the city move in between in
every picture, so nothing jumps from pose to pose. The places are real: the skyline from the Spire to the east and the
square at its foot. The company and the people are invented; the director is the chair race's (chairs.py). What is said is
the player's (data/pixel_scenes.json).
"""

from act import *
from act import cells as cut

A = ART / "hero"
SCREEN, TEAL = (143, 190, 236), (40, 190, 150)
FLOOR = 101


def cells(name, cols, rows=2):
    return cut(A / f"{name}.png", cols, rows)


def brown(im):
    """His hair is the same in the car as in the office."""
    a = np.array(im)
    y0 = im.getbbox()[1]
    v = a[..., :3].astype(int)
    hair = (v[..., 0] > v[..., 1] * 1.5) & (v[..., 0] < 200) & (v[..., 0] > 70)
    hair[y0 + 40 :] = False
    a[hair, :3] = (v[hair] * (0.78, 0.98, 0.86)).clip(0, 255)
    return Image.fromarray(a)


MAN = [pin(c, "castor") for c in cells("type", 4)]
BOSS = [pin(c) for c in cells("boss", 4)]
WALK = [pin(c, "head") for c in cells("walk", 4)]
CALL = pin(cells("call", 4)[6])
STEP = max(y for _, _, y in WALK)
PHONE, HAND, DRIVE = cells("phone", 3, 1), cells("hand", 3, 1), [brown(c) for c in cells("drive", 4)]
DESK, ROW, SEAT = pin(cells("desk", 3, 1)[0]), pin(cells("row", 3, 1)[1]), cells("seat", 3, 1)[1]
HALL, PLAZA, CAR = (Image.open(A / f"{n}.png").convert("RGBA") for n in ("hall", "plaza", "car"))


def plant():
    """The ficus out of its box, and the car's seat without it."""
    a = np.array(CAR)
    v = a.astype(int)
    m = np.zeros(a.shape[:2], bool)
    m[60:99, 60:98] = True
    green = (v[..., 1] > v[..., 2] + 24) & (v[..., 1] > v[..., 0] * 0.82)
    trunk = np.zeros_like(m)
    trunk[80:98, 75:81] = True
    m &= green | trunk
    leaf = np.zeros_like(a)
    leaf[m] = a[m]
    bare = a.copy()
    for y, x in zip(*np.where(m)):
        bare[y, x] = a[y, 239 - x] if tuple(a[y, 239 - x, :3]) != INK else (92, 64, 92, 255)
    im = Image.fromarray(leaf)
    return im.crop((56, 58, 102, 99)), Image.fromarray(bare)


FICUS, SEATS = plant()


# --- the forty-fifth floor -----------------------------------------------------------------------


def skyline():
    """The city without the window frames (they move at their own speed), once more mirrored at the right."""
    a = np.array(HALL)
    for x in (26, 27, 59, 89, 90, 119, 120, 149, 150, 180, 213, 239):
        a[:126, x] = a[:126, x - 2 if x != 27 else 24]
    a[:126, 0] = a[:126, 1]
    for x in range(3, 237):  # what was left of the frames in the sky
        speck = a[:64, x, :3].astype(int).sum(1) < 230
        a[:64, x][speck] = a[:64, x - 3][speck]
    im = Image.fromarray(a)
    for x in (0, 214):  # the plants stand on the floor, not in the sky
        lay(im, im.crop((38, 84, 64, 160)), x, 84)
    wide = Image.new("RGBA", (720, 160))
    for i, p in enumerate((im, flip(im), im)):
        wide.paste(p, (i * 240, 0))
    return wide.crop((0, 37, 720, 37 + H))


def swept(im):
    """No lone dark dots in the sky."""
    a = np.array(im)
    v = a[..., :3].astype(int).sum(2)
    for y in range(1, 60):
        for x in range(1, a.shape[1] - 2):
            if v[y, x] + 90 < min(v[y - 1, x], v[y, x - 1], v[y, x + 1]):
                a[y, x] = a[y, x - 1]
    return Image.fromarray(a)


CITY = swept(skyline())


def hall(cam, t):
    """The office for a camera at `cam`: the city slowest, the frames faster, the floor with the desks."""
    im = CITY.crop((round(10 + cam * 0.16), 0, round(10 + cam * 0.16) + W, H))
    far = round(cam * 0.45)
    d = ImageDraw.Draw(im)
    for x in range(-(far % 62), W, 62):  # the evening in the glass, then the frame
        glow(im, ((x + 34, 0), (x + 48, 0), (x + 30, 88), (x + 16, 88)), (255, 210, 190, 34))
        d.rectangle((x, 0, x + 2, 88), fill=INK), d.line((x + 3, 0, x + 3, 88), fill=(92, 84, 130))
    floor = CITY.crop((round(cam) % 240, 89, round(cam) % 240 + W, H))
    im.paste(floor, (0, 89))
    return im


def tick(t):
    """The whole row types to one beat: 0 1 2 1."""
    return (0, 1, 2, 1)[int(t) // 2 % 4]


def face(d, x, y, w, h, mood="calm", look=(0, 0), shut=False):
    """The laptop's face on a screen of `w` x `h`."""
    d.rectangle((x, y, x + w, y + h), SCREEN)
    s = max(1, w // 14)
    for ex in (0.3, 0.68):
        px, py = x + round(w * ex) + look[0], y + round(h * 0.34) + look[1]
        d.rectangle((px, py + (s if shut else 0), px + s - 1, py + (s if shut else 2 * s) - 1 + (1 if shut else 0)), INK)
    mx, my = x + round(w * 0.38) + look[0] // 2, y + round(h * 0.7) + look[1] // 2
    if mood == "talk":
        d.rectangle((mx + s, my - s // 2, mx + round(w * 0.2), my + s), INK)
    else:
        d.line((mx, my, mx + round(w * 0.26), my), INK, max(1, s // 2 + 1) if s > 1 else 1)
        if mood == "smile":
            for sx in (mx - s, mx + round(w * 0.26) + 1):
                d.rectangle((sx, my - s, sx + s - 1, my - 1), INK)


def seated(t, on=True):
    """A colleague: the laptop in the chair, its keys going up and down with everybody else's. A new one has no mug yet."""
    im = ROW[0].copy()
    if not on:
        rail = flip(im.crop((60, 58, 72, 80)))
        im.paste(Image.new("RGBA", (12, 22)), (20, 58)), im.paste(rail, (20, 58))
    d = ImageDraw.Draw(im)
    k = tick(t)
    if on:
        face(d, 38, 57, 17, 10, shut=int(t) % 14 in (8, 9))
    for i in range(6):
        d.point((38 + i * 3 + k, 82 + i % 2), PAPER if (i + k) % 3 == 0 else (92, 84, 130))
    return im, ROW[1], ROW[2]


def desk(im, x, t):
    put(im, DESK, x, FLOOR)
    k = tick(t)  # the light of the screen on the keys
    top = FLOOR - DESK[2] + DESK[0].getbbox()[1]
    glow(im, ((x - 17, top + 4), (x - 17, top + 25), (x - 36 - k, top + 36), (x - 36 - k, top + 16)), (150, 200, 255, 46 + 16 * k))


MUG = ROW[0].crop((20, 58, 31, 70))
SPOTS = (54, 196, 338)
HOME, DESKS = 338, 57


def office(cam, t, chair, boss, sits=None, swing=0, mug=True):
    """The row from behind the camera: two laptops at work, then his place. `sits`: who is in the chair, and where."""
    im = hall(cam, t)
    for x in SPOTS[:2]:
        if -90 < x - cam < W + 90:
            put(im, seated(t), x - cam, FLOOR), desk(im, x - cam + DESKS + 14, t)
    who = [(BOSS[boss], HOME - cam - 38 + swing, FLOOR - 3)]
    if sits is not None:  # on its way out the chair rolls behind him
        who.insert(0 if chair < HOME - 14 else 1, (sits, chair - cam, FLOOR))
    for w in who:
        put(im, *w)
    desk(im, HOME - cam + DESKS, t)
    if mug:
        lay(im, MUG, HOME - cam + DESKS + 12, FLOOR - 41 - MUG.height)
    return im


LAST = 252


def o_row():
    """Along the desks: a laptop in every chair, all typing to one beat. The last one in the row is a man, on the same beat,
    until he hears what the director says: his hands stop, then he looks up."""
    for f in range(22):
        cam = LAST * ease(f / 19)
        talk = f >= 11 and f // 2 % 2 == 0
        im = office(cam, f, HOME - 14, 1 if talk else 0, MAN[(0, 1, 2, 1)[f // 2 % 4] if f < 15 else 1 if f < 17 else 3])
        yield close(im)


def o_swap():
    """The director takes the chair away with him in it, still typing, and stops the next one with one hand."""
    out = (0, 1, 2, 1, -4, -14, -32, -58, -92, -134, -180)
    back = (-190, -128, -78, -42, -18, -4, 5, 2, -1, 0, 0)
    for f in range(18):
        t = 22 + f
        pan = (0, 0, 0, 0, 0, -1, -3, -6, -9, -11, -11, -9, -6, -3, -1, 0, 0, 0, 0, 0)[f]
        boss = 2 if f < 5 else 4 if f < 9 else 5 if f < 11 else 6 if f < 16 else 7
        if f < 11:
            pose = (3, 3, 3, 1, 4, 5, 4, 5, 6, 6, 7)[f]
            sits, x = MAN[pose], out[f]
        else:
            sits, x = seated(t, on=False), back[f - 9]
            tilt = (6, 5, 4, 2, -3, -2, 1, 0, 0)[f - 11]
            sits = (lean(sits[0], tilt, sits[2]), sits[1], sits[2])
        im = office(LAST + pan, t, HOME - 14 + x, boss, sits, (0, 0, 1, -1, -3, -5, -5, -4, -2, -4, -7, -10, -12, -12, -11, -10, -10, -10)[f], f < 13)
        if f in (5, 6, 7, 8, 12, 13, 14):  # speed on the floor
            d = ImageDraw.Draw(im)
            for i, y in enumerate((FLOOR - 6, FLOOR - 1, FLOOR + 3)):
                x0 = HOME - LAST + x + (48 if f < 11 else -44) + i * 7
                d.line((x0, y, x0 + 22, y), (146, 132, 168))
        yield close(im)


def bare_seat():
    """The seat without mug, badge and face: those move by themselves."""
    im = SEAT.copy()
    mid = (34 + 166) // 2
    w = im.width
    right = im.crop((mid + 32, 140, w, 230))  # the right arm-rest, mirrored over the one with the mug
    a = np.array(im)
    a[140:230, : mid - 32] = 0
    for x in (90, 111):  # stray sticks on the laptop's edge
        a[203:217, x : x + 4] = a[203:217, x - 2 : x - 1]
    im = Image.fromarray(a)
    lay(im, flip(right), mid - 32 - right.width + 1, 140)
    keys = im.crop((111, 200, 132, 219))
    im.paste(keys, (90, 200)), im.paste(im.crop((74, 200, 80, 219)), (84, 200))
    a = np.array(im)[150:192, 72:132].astype(int)
    glass = Image.new("L", im.size, 0)
    glass.paste(Image.fromarray(((a[..., 2] > 200) & (a[..., 0] < 190)).astype(np.uint8) * 255), (72, 150))
    return im, glass


BARE, GLASS = bare_seat()


def o_boots():
    """Close: his mug is put beside it. It wakes up, looks at the mug, then at us."""
    ox, oy = 21, -110
    mug = HAND[0]
    b = mug.getbbox()
    cup = mug.crop((b[2] - 27, b[1], b[2], b[3]))
    for g in range(24):
        f = g if g < 13 else max(13, g - 4)  # the line needs its time
        t = 40 + g
        push = min(8, f // 2)
        cam = LAST + 30 + push
        im = CITY.crop((round(10 + cam * 0.16) + push, 0, round(10 + cam * 0.16) + push + W, H))
        im.alpha_composite(Image.new("RGBA", im.size, (40, 26, 70, 80)))
        d = ImageDraw.Draw(im)
        for x in range(-(push * 2 + 30), W, 118):
            d.rectangle((x, 0, x + 5, H), INK), d.line((x + 6, 0, x + 6, H), (92, 84, 130))
        dy = (5, -2, 2, 0, 0, 0, 2, 1)[f] if f < 8 else 0
        shown = BARE.copy()
        s = ImageDraw.Draw(shown)
        if f < 5:
            s.rectangle((74, 153, 130, 190), (30, 34, 58))
            if f >= 2:
                y = 155 + (f - 2) * 12
                s.rectangle((74, y, 130, y + 3), (92, 130, 190))
        elif f < 7:
            s.rectangle((74, 153, 130, 190), SCREEN)
            s.rectangle((84, 167, 84 + (f - 4) * 16, 169), PAPER)
        else:
            look = (-7, 2) if 14 <= f < 18 else (-3, 1) if f in (13, 18) else (0, 0)
            mood = "smile" if f >= 15 else "talk" if 8 <= f < 13 and f % 2 == 0 else "calm"
            face(s, 80, 156, 42, 30, mood, look, shut=f == 7)
        seat = BARE.copy()
        seat.paste(shown, (0, 0), GLASS)  # the strap hangs before the screen
        lay(im, seat, ox, oy + dy)
        swing = 9 * math.exp(-f / 9) * math.sin(f * 0.95 + 0.6)  # the badge has not stopped yet
        d = ImageDraw.Draw(im)
        bx, by = ox + 102 + swing, oy + dy + 201 - abs(swing) / 4
        d.line((ox + 102, oy + dy + 197, bx, by), INK, 3)
        d.rectangle((bx - 9, by, bx + 9, by + 13), INK), d.rectangle((bx - 8, by + 1, bx + 8, by + 12), PAPER)
        d.rectangle((bx - 6, by + 3, bx - 2, by + 8), (222, 150, 110)), d.line((bx, by + 4, bx + 6, by + 4), (92, 84, 130))
        d.line((bx, by + 7, bx + 4, by + 7), (92, 84, 130))
        # the arm-rest is at x 58, its top at y 84
        rest = oy + dy + 180
        if f < 5:
            x = (-66, -30, -8, 0, 0)[f]
            y = (-8, -8, -7, -4, 0)[f]
            lay(im, mug, 80 - b[2] + x, rest - b[3] + y)
        else:
            hx, hy = 80 - cup.width + 1, rest - cup.height + 5
            d.rounded_rectangle((hx - 9, hy, hx + 2, hy + 13), 3, None, INK, 5), d.rounded_rectangle((hx - 8, hy + 1, hx + 2, hy + 12), 3, None, PAPER, 3)
            lay(im, cup, 80 - cup.width, rest - cup.height)
            if f < 10:
                g = HAND[1]
                gb = g.getbbox()
                lay(im, g, 60 - gb[2] - (0, 4, 14, 34, 62)[f - 5], rest - gb[3] - 2)
            for i in range(3):  # steam
                h = (f * 1.5 + i * 7) % 20
                if f > 5:
                    d.point((64 + i * 3 + math.sin(h / 3 + i) * 2, rest - cup.height - h), (214, 206, 226))
        yield close(im)


# --- outside, and the next morning ---------------------------------------------------------------


def dusk(im):
    """The same afternoon as upstairs: the sky's blue goes to violet and the sun leaves the stone."""
    a = np.array(im).astype(float)
    blue = np.clip((a[..., 2] - a[..., 0]) / 160, 0, 1)[..., None]
    low = np.linspace(0, 1, im.height)[:, None, None]
    sky = np.array((92, 70, 150)) * (1 - low) + np.array((246, 138, 104)) * low
    out = a[..., :3] * (0.86, 0.72, 0.84)
    out = out * (1 - 0.62 * blue) + sky * 0.62 * blue
    a[..., :3] = np.round(out / 8) * 8
    return Image.fromarray(a.clip(0, 255).astype(np.uint8))


EVENING = dusk(PLAZA)
TREE = PLAZA.crop((335, 138, 382, 216))


def tree():
    """One golden tree of the square, cut out."""
    a = np.array(TREE)
    v = a.astype(int)
    leaf = (v[..., 0] > v[..., 2] + 40) & (v[..., 0] > 90)
    a[~leaf] = 0
    im = Image.fromarray(a)
    return im.crop(im.getbbox())


GOLDEN = tree()


def o_out():
    """Across the square with the box, the camera beside him; the telephone has an offer before he is past the pool."""
    for g in range(20):
        f = g if g < 9 else 9 + (g - 9) * 8 // 11  # the offer needs its time
        go = min(f, 6)
        im = EVENING.crop((60 + go * 10, 152, 60 + go * 10 + W, 152 + H))  # a step of 40 points in 4 pictures: the feet hold
        d = ImageDraw.Draw(im)
        for i in range(7):  # jets, and leaves in the wind
            x, y = (i * 53 - g * 9) % 260 - 10, 30 + (i * 29 + g * 3) % 70
            d.rectangle((x, y, x + 1 + (f + i) % 2, y + 1), (246, 170, 60) if i % 2 else (214, 110, 50))
        x = 74
        flat = Image.new("RGBA", im.size)
        ImageDraw.Draw(flat).ellipse((x - 26, 102, x + 24, 109), fill=(30, 18, 60, 110))
        im.alpha_composite(flat)
        if f < 6:
            a, ax, _ = WALK[f % 8]
            lay(im, a, x - ax, 107 - STEP)
        else:  # he stops, the box under one arm
            lay(im, CALL[0], x - CALL[1], 107 - CALL[2] + (2 if f == 6 else 1 if f == 7 else 0))
        d = ImageDraw.Draw(im)
        if f >= 4:  # what he sees: the phone, and his thumb
            slide = (70, 26, 6, 0)[min(3, f - 4)]
            edge = 142 + slide
            d.polygon(((edge + 12, 0), (W, 0), (W, H), (edge, H)), (44, 32, 78))
            d.line((edge + 12, 0, edge, H), PAPER, 2)
            n = 0 if f < 8 else 1 if f < 10 else 2 if f < 13 else 0
            p = PHONE[n].copy()
            bare = np.array(p)
            pd = ImageDraw.Draw(p)
            took = f >= 11
            x0, y0 = 38 + (1 if n == 2 else 0), 60 + ((0, -4, 0, -2)[f % 4] if not took else 0)
            pd.rounded_rectangle((x0 + 3, y0, x0 + 37, y0 + 29), 6, INK)  # the app: a small red car
            pd.rectangle((x0 + 7, y0 + 14, x0 + 33, y0 + 21), (226, 62, 58)), pd.rectangle((x0 + 12, y0 + 7, x0 + 27, y0 + 14), (226, 62, 58))
            pd.rectangle((x0 + 14, y0 + 9, x0 + 19, y0 + 13), SCREEN), pd.rectangle((x0 + 21, y0 + 9, x0 + 25, y0 + 13), SCREEN)
            pd.rectangle((x0 + 31, y0 + 15, x0 + 33, y0 + 17), GOLD)
            for wx in (10, 25):
                pd.rectangle((x0 + wx, y0 + 19, x0 + wx + 5, y0 + 24), PAPER), pd.rectangle((x0 + wx + 2, y0 + 21, x0 + wx + 3, y0 + 22), INK)
            if took:
                pd.line((x0 + 12, 101, x0 + 18, 107), TEAL, 4), pd.line((x0 + 18, 107, x0 + 30, 94), TEAL, 4)
            elif n < 2:
                pd.rounded_rectangle((x0 + 6, 98, x0 + 36, 110), 3, TEAL)
            now = np.array(p)  # his thumb lies on the button
            glass = np.abs(bare[..., :3].astype(int) - bare[96, x0 + 30, :3].astype(int)).sum(2) < 60
            now[92:][~glass[92:]] = bare[92:][~glass[92:]]
            p = Image.fromarray(now)
            shake = (0, 2, -2, 1)[f % 4] if f < 9 else 0
            lay(im, p, edge - 4 + shake, -26 + (2 if n == 2 else 0) + f % 2)
        yield close(im)


def panes():
    """The car's windows, to see the street through."""
    m = Image.new("L", CAR.size, 0)
    d = ImageDraw.Draw(m)
    d.polygon(((66, 33), (174, 33), (178, 40), (178, 63), (62, 63), (62, 40)), fill=255)
    for flip_ in (0, 1):
        side = [(18, 22), (33, 25), (22, 80), (2, 86), (9, 54)]
        small = [(42, 31), (48, 33), (44, 58), (39, 70)]
        for p in (side, small):
            d.polygon([(239 - x, y) if flip_ else (x, y) for x, y in p], fill=255)
    for x in (55, 144):
        d.rounded_rectangle((x, 47, x + 43, 70), 4, fill=0)
    d.rectangle((97, 10, 142, 38), fill=0)
    return m


PANES = panes()


def street(t):
    """What the car leaves behind it: trees and houses come in at the sides and grow small."""
    im = Image.new("RGBA", (W, 160))
    d = ImageDraw.Draw(im)
    for i, c in enumerate(((236, 150, 108), (246, 174, 116), (252, 198, 130), (255, 222, 160))):
        d.rectangle((0, i * 15, W, 60), c)
    d.rectangle((0, 56, W, 160), (120, 92, 122))
    d.ellipse((114, 37, 130, 53), (255, 246, 214))
    for z0 in range(6):  # white dashes
        z = 0.5 + (z0 * 0.8 + t * 0.13) % 4.8
        d.polygon([(120 + s / q, 56 + 26 / q) for q, s in ((z, -3), (z, 3), (z + 0.35, 3), (z + 0.35, -3))], PAPER)
    things = [(0.5 + (k * 0.55 + t * 0.13) % 5.5, k, True) for k in range(10)] + [(0.4 + (k * 0.42 + 0.2 + t * 0.13) % 5.04, k, False) for k in range(12)]
    for z, k, house in sorted(things, reverse=True):
        side = -1 if k % 2 else 1
        if house:  # its front along the street, nearer end higher
            c = ((170, 104, 112), (138, 92, 128), (196, 126, 110), (124, 84, 122), (156, 98, 120))[k % 5]
            z2, tall = z + 1.0, 88 + k * 37 % 40
            near, far = 120 + side * 84 / z, 120 + side * 84 / z2
            d.polygon(((near, 56 - tall / z), (far, 56 - tall / z2), (far, 56 + 12 / z2), (near, 56 + 12 / z)), c)
            for i in range(5):
                for j in range(6):
                    q, q2 = z + 0.1 + i * 0.18, z + 0.19 + i * 0.18
                    top, low = tall * (0.92 - j * 0.16), tall * (0.84 - j * 0.16)
                    if 84 / q - 84 / q2 > 1.2 and (i * 5 + j * 3 + k) % 4:
                        lit = (255, 214, 130) if (i + j * 2 + k) % 3 == 0 else (92, 66, 108)
                        xa, xb = 120 + side * 84 / q, 120 + side * 84 / q2
                        d.polygon(((xa, 56 - top / q), (xb, 56 - top / q2), (xb, 56 - low / q2), (xa, 56 - low / q)), lit)
        else:
            s = 0.8 / z
            g = GOLDEN.resize((max(1, round(GOLDEN.width * s)), max(1, round(GOLDEN.height * s))), Image.NEAREST)
            d.rectangle((120 + side * 58 / z - s, 56 - 8 / z, 120 + side * 58 / z + s, 56 + 14 / z), (72, 46, 70))
            lay(im, g, 120 + side * 58 / z - g.width / 2, 56 + 2 / z - g.height)
    return im


def wheel():
    im = CAR.copy()
    m = Image.new("L", im.size, 0)
    d = ImageDraw.Draw(m)
    d.ellipse((141, 87, 214, 160), fill=255), d.ellipse((149, 95, 206, 152), fill=0)
    d.polygon(((158, 126), (164, 111), (191, 111), (198, 126)), fill=255), d.rectangle((0, 126, 240, 160), fill=255)
    out = Image.new("RGBA", im.size)
    out.paste(im, (0, 0), m)
    return out


WHEEL = wheel()


def hands(p):
    """His fists and cuffs, to lie on the wheel."""
    a = np.array(p)
    v = a[..., :3].astype(int)
    ys, xs = np.where(a[..., 3] > 0)
    keep = np.zeros(a.shape[:2], bool)
    y1, x0, x1 = ys.max(), xs.min(), xs.max()
    keep[y1 - 17 : y1 + 1, x0 : x0 + 25] = keep[y1 - 17 : y1 + 1, x1 - 24 : x1 + 1] = True
    a[~keep] = 0
    return Image.fromarray(a)


def o_car():
    """The next morning. His new colleague has its belt on, and agrees."""
    bob, was = 0.0, 0.0
    looks = (0, 0, 0, 1, 0, 0, 2, 3, 2, 0, 2, 3, 2, 0, 1, 4, 5, 6, 6, 6, 6, 6, 5, 7, 7)
    push = (0, 0, 0, 0, 0, 0, 0, 2, 0, 0, -2, 0, 0, 0, 0, 0, 0, -1, 8, 2, 0, 0, 0, 0, 0)
    for f in range(25):
        was += push[f] - 0.55 * bob - 0.22 * was
        bob += was
        jolt = 1 if f in (3, 8, 18) else 0
        im = SEATS.copy()
        out = street(f * 1.5)
        im.paste(out, (0, -jolt), PANES)
        lay(im, lean(FICUS, bob, 41), 56, 58 + jolt)
        im.alpha_composite(belt)
        p = DRIVE[looks[f]]
        b = p.getbbox()
        turn = (0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, -1, -1, -1, 0, 0, 0, 0, 1, 1, 0, 0, -1, -1, 0)[f]
        x, y = 178 - (b[0] + b[2]) // 2, 124 - b[3] + jolt + (f % 4 == 1)
        lay(im, p, x, y)
        im.alpha_composite(HIS_BELT)
        im.alpha_composite(WHEEL)
        fists = hands(p)
        half = p.width // 2
        lay(im, fists.crop((0, 0, half, p.height)), x, y - turn), lay(im, fists.crop((half, 0, p.width, p.height)), x + half, y + turn)
        yield close(im.crop((0, 28 - jolt, 240, 139 - jolt)))


def strap():
    """The belt goes over the leaves."""
    m = Image.new("L", CAR.size, 0)
    ImageDraw.Draw(m).polygon(((33, 50), (40, 50), (62, 86), (100, 122), (92, 130), (56, 96)), fill=255)
    out = Image.new("RGBA", CAR.size)
    out.paste(SEATS, (0, 0), m)
    return out


belt = strap()


def his_belt():
    out = Image.new("RGBA", CAR.size)
    d = ImageDraw.Draw(out)
    d.polygon(((203, 70), (208, 74), (160, 128), (152, 128)), (72, 54, 88), INK)
    return out


HIS_BELT = his_belt()

FILMS = {"hero_fired": [o_row, o_swap, o_boots, o_out, o_car]}

if __name__ == "__main__":
    film(FILMS)
