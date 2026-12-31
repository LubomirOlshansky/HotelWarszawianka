"""The first kebab (jobs.gd, the guided first order): the museum orders a kebab as an exhibit, to be taped to its wall.
The player brings it, it is taped to the wall, and everybody looks at it as at any other work (F 2026-12-31: nobody takes it
down to eat it any more).

usage: python3 first.py FRAMES.npz [scene ...]   (then pack.py FRAMES.npz NAME DIR --fps=12, and pack.gd)

The Palace is seen across Marszałkowska from the stand and from the museum. The people are invented; art/first/ holds the
sheets as they come out of snap.py. How the movement is made: act.py.
"""

from act import *
from act import cells as cut
from chairs import write

A = ART / "first"
LABEL = (128, 116, 132)


def cells(name, cols, rows=2):
    return cut(A / f"{name}.png", cols, rows)


ROLL = cells("roll", 3)
ZDZICH, BORYS = cells("zdzich", 4), cells("borys", 4)
FORK, VISIT = cells("fork", 4), [pin(c) for c in cells("visit", 4)]
TAPE, WORK, SMALL = [mend(tidy(c, 60, 90)) for c in cells("tape", 4)], tidy(cells("tape_mid", 4)[7]), tidy(cells("tape_small", 4)[7])
DRIP = cells("drop_small", 4, 1)
STAND, ROOM = (Image.open(A / f"{n}.png").convert("RGBA") for n in ("stand", "museum"))


def recoat(pose, k):
    """The same cut of coat in another cloth, and other hair."""
    a = np.array(pose[0])
    v = a[..., :3].astype(int)
    cloth = (v.sum(-1) > 90) & (v.sum(-1) < 260)
    a[cloth, :3] = (v[cloth] * k).clip(0, 255)
    return Image.fromarray(a), pose[1], pose[2]


OTHERS = [recoat(p, (0.62, 1.15, 1.2)) for p in VISIT]


def leaves(im, f, x0=0, n=6, top=0, low=90):
    """The autumn passes through the picture."""
    d = ImageDraw.Draw(im)
    for i in range(n):
        x = x0 + (i * 47 - f * (3 + i % 3)) % (W + 20 - x0)
        y = top + (i * 31 + f * (2 + i % 2)) % (low - top)
        d.rectangle((x, y, x + 1 + (f + i) // 2 % 2, y + 1), GOLD if i % 2 else (222, 122, 52))


def empty_hand():
    """Zdzich's stretched arm when the kebab is no longer in it."""
    a = np.array(ZDZICH[7])
    _, y0, x1, _ = ZDZICH[7].getbbox()
    ys = np.where(a[:, x1 - 16 :, 3].any(1))[0]
    a[ys.min() : ys.min() + 17, x1 - 20 :] = 0
    grip = a[:, x1 - 20 :]  # what is left of the paper between his fingers
    v = grip[..., :3].astype(int)
    grip[(grip[..., 3] > 0) & (v.min(2) > 150) & (v.max(2) - v.min(2) < 40)] = (244, 178, 132, 255)
    return tidy(Image.fromarray(a))


SERVED = empty_hand()


TAKES = cells("takes", 3)
_b = TAKES[3].getbbox()
## Where the kebab is in his stretched hand.
HAND_X, HAND_Y = _b[0] + 5, _b[1] + 47


# --- the order ------------------------------------------------------------------------------------


def spit(im, f):
    """The meat turns: its light and dark slices wander round the cone."""
    a = np.array(im)
    part = a[68:120, 10:41]
    v = part.astype(int)
    meat = (v[..., 0] > 150) & (v[..., 1] > 60) & (v[..., 2] < 90)
    for y in range(part.shape[0]):
        xs = np.where(meat[y])[0]
        if len(xs) > 6:
            part[y, xs] = np.roll(part[y, xs], f + y // 5 * 2, 0)
    return Image.fromarray(a)


def o_order():
    """Zdzich wraps without looking and asks what he always asks. The answer stops his hands. Then he shrugs and serves."""
    wrap = ((0, 0), (4, 1), (7, 2), (10, 3), (12, 2), (14, 3), (16, 2))  # one kebab, then he only turns it in his hands
    for g in range(48):
        f = g * 18 // 22 if g < 22 else g - 4  # the question needs its time
        cam = 4 + 26 * ease((f - 26) / 12) if f > 26 else 4 * f / 26
        back = spit(STAND, f)
        im = back.crop((round(cam), 34, round(cam) + W, 34 + H))
        glow(im, ((30 - cam, 0), (52 - cam, 0), (74 - cam, 97), (12 - cam, 97)), (255, 190, 90, 26 + 8 * (f // 2 % 2)))
        pose = at(wrap, f) if f < 19 else at(((19, 4), (31, 5), (34, 6), (36, 7)), f)
        up = 1 if f < 19 and f % 4 < 2 else 2 if 31 <= f < 34 else 0
        z = SERVED if f >= 38 else ZDZICH[pose]
        b = z.getbbox()
        x = 108 - cam + (-1 if f == 35 else 3 if f >= 36 else 0)
        lay(im, z, x - 56, 97 - b[3] - up + {36: 1, 37: 3, 38: 3, 39: 2, 40: 1}.get(f, 0))
        im.alpha_composite(back.crop((round(cam), 130, round(cam) + W, 145)), (0, 96))  # the counter before him
        d = ImageDraw.Draw(im)
        for i in range(4):  # steam from the grill
            h = (f * 2 + i * 9) % 36
            d.point((44 - cam + i * 4 + 2 * math.sin(h / 4 + i), 80 - h), (226, 210, 220))
        leaves(im, f, 205 - round(cam), 4, 10, 84)
        if f >= 30:  # the driver steps up to the window
            n = at(((30, 0), (35, 1), (36, 2), (38, 3), (40, 4), (42, 5)), f)
            dx = at(((30, 104), (31, 82), (32, 58), (33, 36), (34, 18), (35, 6), (36, 6), (37, 7), (39, 4), (38, 14), (39, 11), (40, 8), (41, 6), (43, 7)), f)
            lay(im, TAKES[n], 152 - cam + dx - HAND_X, 53 - HAND_Y + {31: 1, 33: 1, 35: 1, 38: -3, 39: -2, 40: -1}.get(f, 0))
        if 18 <= f < 33:  # who ordered it
            edge = 116 + at(((18, 90), (19, 40), (20, 10), (21, 0), (30, 6), (31, 40), (32, 90)), f)
            d = ImageDraw.Draw(im)
            d.polygon(((edge + 14, 0), (W, 0), (W, H), (edge, H)), (232, 222, 214))
            glow(im, ((edge + 40, 0), (W, 0), (W, 60), (edge + 30, 70)), (255, 243, 208, 150))
            d = ImageDraw.Draw(im)
            d.line((edge + 14, 0, edge, H), INK, 2), d.line((edge + 16, 0, edge + 2, H), PAPER, 1)
            write(im, edge + 46, 3, "KEBAB 2026", LABEL)  # the title hangs already, the work does not
            p = ROLL[at(((18, 0), (21, 1), (22, 2), (24, 3), (27, 4), (30, 5)), f)]
            b = p.getbbox()
            lay(im, p, edge + 66 - (b[0] + b[2]) // 2, H - b[3] + (0 if f % 6 < 3 else 1))
        yield close(im)


# --- after the delivery ---------------------------------------------------------------------------


def plaster(cx=120, cy=52):
    im = Image.new("RGBA", (W, H), (226, 214, 206))
    d = ImageDraw.Draw(im)
    for r, c in ((134, (244, 234, 218)), (88, (255, 243, 208))):
        d.ellipse((cx - r, cy - r * 0.6, cx + r, cy + r * 0.6), c)
    return im


def c_tape():
    """White gloves, as for a Vermeer. One strip of tape."""
    for f in range(15):
        n = at(((0, 0), (2, 1), (4, 2), (6, 3), (7, 4), (9, 5), (12, 6), (13, 7)), f)
        im = plaster(120 - f, 52)
        im.alpha_composite(Image.new("RGBA", im.size, (90, 60, 110, 26)))
        press = 1 if f in (7, 9, 10) else 0
        a = TAPE[n]
        x = 120 - a.width // 2 + (0, 0, 2, 1, 0, 0, -1, 0, 0, 1, 0, 0, 0, 0, 0)[f]
        hands = (26, 8, 0)[f] if f < 3 else 0
        low = 111 - a.height + 14 + hands + press + (2 if f == 13 else 1 if f == 14 else 0)
        cast(im, TAPE[7], x + 6, low + 5)
        lay(im, a, x, 111 - a.height + 14 + hands + press + (2 if f == 13 else 1 if f == 14 else 0))
        if f >= 12:  # a drop gathers
            q = TAPE[7].getbbox()
            ImageDraw.Draw(im).rectangle((x + q[0] + 14, low + q[3] - 3, x + q[0] + 17, low + q[3] + f - 11), PAPER, INK)
        if f in (7, 8, 9, 10):  # the tape holds
            d = ImageDraw.Draw(im)
            r = 8 + (f - 7) * 6
            for deg in range(20, 380, 45):
                c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
                d.line((120 + c * (40 + r), 50 + s * (30 + r), 120 + c * (46 + r), 50 + s * (35 + r)), GOLD if deg % 2 else PAPER)
        yield close(im)


def o_drop():
    """Four people in black put their heads on one side. The work loses a drop, and the drop is the better work."""
    who = ((34, 0, 0), (66, 4, 1), (146, 0, 4), (178, 4, 0))
    for f in range(26):
        cam = 12 * ease(f / 24)
        im = ROOM.crop((round(cam), 60, round(cam) + W, 60 + H))
        write(im, round(136 - cam), 20, "KEBAB", LABEL), write(im, round(136 - cam), 30, "2026", LABEL)
        wx = 118 - cam
        b = SMALL.getbbox()
        cast(im, SMALL, wx - (b[0] + b[2]) // 2 + 2, 29 - (b[1] + b[3]) // 2)
        lay(im, SMALL, wx - (b[0] + b[2]) // 2, 27 - (b[1] + b[3]) // 2 + (1 if f == 9 else 0))
        ground = 96
        if f < 10:  # it swells
            ImageDraw.Draw(im).rectangle((wx - 7, 38, wx - 6, 39 + f // 3), PAPER)
        elif 10 <= f < 13:
            d, x, y = ImageDraw.Draw(im), round(wx - 6), (47, 60, 80)[f - 10]
            d.polygon(((x, y - 8), (x - 4, y + 1), (x - 3, y + 4), (x + 3, y + 4), (x + 4, y + 1)), PAPER, INK)
        elif f >= 13:
            a = DRIP[1 if f == 13 else 2 if f == 14 else 3]
            q = a.getbbox()
            lay(im, a, wx - 6 - (q[0] + q[2]) // 2, ground - q[3])
        for i, (x, kind, late) in enumerate(who):
            t = f - late
            if t < 11:
                n = at(((-9, 0), (2, 1), (4, 2)), t)
            elif i == 1:
                n = 3 if t >= 14 else 0
            elif kind == 0:
                n = 3 if t >= 13 else 0
            else:
                n = at(((11, 1), (13, 0)), t)
            if i == 3:  # one of them is still with the work
                n = 1 if f > 14 else 0
            pose = (OTHERS if i > 1 else VISIT)[kind + n]
            step = 0
            if i == 1 and t >= 13:
                step = min(12, (t - 12) * 6)
            put(im, pose, x - cam + step, 108 + (i % 2) * 2 + (1 if n == 2 and t % 6 < 3 else 0))
            if i == 1 and f in (18, 19, 22):  # a picture of the drop
                fx, fy, r = x - cam + step + 15, 74, 7 if f != 19 else 3
                d = ImageDraw.Draw(im)
                d.line((fx - r, fy, fx + r, fy), PAPER), d.line((fx, fy - r, fx, fy + r), PAPER)
                d.rectangle((fx - 2, fy - 2, fx + 2, fy + 2), PAPER)
                glow(im, ((fx, fy), (wx - 26, ground + 3), (wx + 16, ground + 3)), (255, 250, 230, 90))
        yield close(im)


def haired(im):
    """The grey at his temple went with the sheet's background: it is put back."""
    a = np.array(im)
    top = im.getbbox()[1]
    ys, lo, hi = [], [], []
    for y in range(top, top + 34):
        xs = np.where(a[y, :, 3] > 0)[0]
        gap = np.zeros(im.width, bool)
        gap[xs.min() : xs.max()] = True
        hole = np.where(gap & (a[y, :, 3] == 0))[0]
        if len(hole):
            ys.append(y), lo.append(hole.min()), hi.append(hole.max())
    if ys:  # with the dark ring that the line drew round it
        part = a[min(ys) - 2 : max(ys) + 3, min(lo) - 1 : max(hi) + 3]
        gone = (part[..., 3] == 0) | (part[..., :3].astype(int).sum(2) < 130)
        part[gone] = (128, 96, 130, 255)
    return Image.fromarray(a)


HALT = [haired(c) for c in cells("halt", 4)]


def f_rule():
    """The curator has one rule. He has met people, so he needn't look."""
    for f in range(27):
        drift = f / 9
        im = plaster(70 - round(drift), 44)
        b = WORK.getbbox()
        cast(im, WORK, 50 - drift - (b[0] + b[2]) // 2, 48 - (b[1] + b[3]) // 2)
        lay(im, WORK, 46 - drift - (b[0] + b[2]) // 2, 44 - (b[1] + b[3]) // 2)
        n = at(((0, 0), (3, 1), (6, 2), (12, 3), (14, 4), (18, 5), (20, 6), (23, 7)), f)
        x = at(((0, 74), (1, 52), (2, 34), (3, 22), (4, 14), (5, 8), (6, 4), (7, 0), (12, 12), (13, 12), (14, 18), (15, 24), (16, 25), (18, 26), (20, 27), (22, 28), (24, 30), (25, 40), (26, 54)), f)
        man = FORK[n]
        q = man.getbbox()
        lay(im, man, 252 + x - q[2], H - q[3] + (1 if f % 4 < 2 else 0))
        face, q = BORYS[5 if f in (2, 3, 6, 7) else 4], BORYS[4].getbbox()
        if f >= 9:  # he needn't look to know; now he does
            face, q = HALT[at(((9, 0), (11, 1), (12, 2), (13, 3), (14, 4), (16, 5), (18, 4), (20, 5), (21, 4), (23, 6)), f)], HALT[0].getbbox()
        lay(im, face, 116 - (q[0] + q[2]) // 2 - (1 if f in (14, 15) else 0), H - face.getbbox()[3] + (1 if f in (15,) else 0))
        yield close(im)


FILMS = {"first_order": [o_order], "first_hung": [c_tape, o_drop, f_rule]}

if __name__ == "__main__":
    film(FILMS)
