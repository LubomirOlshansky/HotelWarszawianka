"""The first kebab (jobs.gd, the guided first order): the museum orders a kebab as an exhibit, to be taped to its wall.
The player brings it; it hangs, a hungry man eats it, nobody minds, and the curator orders another.

usage: python3 first.py FRAMES.npz [scene ...]   (then pack.py FRAMES.npz NAME DIR --fps=12, and pack.gd)

The places are real: the Palace and the Złota towers over the park as seen from Świętokrzyska, and the Museum of Modern
Art and the Palace across Marszałkowska from the first stand. The people are invented; art/first/ holds the sheets as they
come out of snap.py.
"""

import pathlib
import sys

from PIL import Image, ImageDraw

from chairs import lay, write
from draw import *

ART = pathlib.Path(__file__).parent / "art" / "first"
## The wide gallery: where feet stand, and the middle of the kebab on the wall.
FEET, WORK = 85, (78, 40)
WALL, WALL2, POOL, LABEL = (244, 234, 218), (226, 214, 206), (255, 243, 208), (128, 116, 132)
TAPE, TAPE_LIT, TAPE_LOW = (164, 166, 184), (196, 198, 212), (128, 128, 156)
SKY, ROAD, ROAD2 = (92, 160, 246), (88, 86, 116), (76, 74, 104)


def cells(name, cols, rows):
    """The poses of a sheet, each cut to what is drawn of it."""
    a = Image.open(ART / f"{name}.png").convert("RGBA")
    w, h = a.width // cols, a.height // rows
    out = [a.crop((c * w, r * h, c * w + w, r * h + h)) for r in range(rows) for c in range(cols)]
    return [c.crop(c.getbbox()) for c in out]


VISIT, EATER, CURATOR = cells("visitors", 4, 2), cells("eater", 4, 2), cells("curator", 4, 1)
FACE, EAT, SEEN = cells("face", 3, 2), cells("eatface", 3, 2), cells("visface", 3, 2)
WRAP, MINI, ZDZICH, CAR = cells("wrap", 3, 2), cells("wrap_small", 3, 2), cells("zdzich", 4, 1), cells("car", 1, 1)[0]
## The park in the gallery's window came out in summer; the stand's trees are in autumn, so these are too.
AUTUMN = {(79, 111, 83): (183, 104, 67), (74, 98, 86): (142, 78, 79), (106, 134, 81): (223, 123, 62), (132, 155, 71): (234, 148, 61), (159, 177, 61): (248, 180, 67)}


def autumn(name):
    im = Image.open(ART / f"{name}.png").convert("RGBA")
    p = im.load()
    for y in range(im.height):
        for x in range(im.width):
            p[x, y] = (*AUTUMN.get(p[x, y][:3], p[x, y][:3]), p[x, y][3])
    return im


ROOM = autumn("gallery").crop((0, 32, W, 32 + H))
NEAR = autumn("gallery_near")
STREET = Image.open(ART / "street.png").convert("RGBA")


def stand(im, a, x, y=FEET, flip=False):
    """`a` with its feet at `y`, its middle at `x`."""
    if flip:
        a = a.transpose(Image.FLIP_LEFT_RIGHT)
    lay(im, a, x - a.width // 2, y - a.height)


def under(im, x, w=6):
    ImageDraw.Draw(im).rectangle((x - w, FEET - 1, x + w, FEET), (116, 108, 128))


# --- the gallery, wide ----------------------------------------------------------------------------


def room(work=True):
    """The gallery, with the kebab on its wall, or only the tape that held it."""
    im = ROOM.copy()
    write(im, 98, 21, "KEBAB", LABEL)
    write(im, 98, 31, "2026", LABEL)
    hang(im, *WORK, work)
    return im


def hang(im, x, y, work=True):
    """The work from afar: the tape is drawn here, on the sheet it melts into the foil."""
    if work:
        lay(im, MINI[2], x - MINI[2].width // 2, y - MINI[2].height // 2)
    d = ImageDraw.Draw(im)
    for i in range(-10, 11):  # flat on the wall, so no ink line: with one it read as a wing
        top = y + i // 2 - 2
        d.line((x + i, top, x + i, top + 4), TAPE)
        d.point((x + i, top), TAPE_LIT), d.point((x + i, top + 4), TAPE_LOW)


def crowd(im, f, nod=False):
    """Four people in black look at art. One thing moves at a time."""
    for x in (17, 36, 118, 138):
        under(im, x)
    stand(im, VISIT[1 if 8 <= f % 30 < 17 else 0], 17)
    stand(im, VISIT[3 if f % 34 >= 20 else 2], 36)
    stand(im, VISIT[5 if 12 <= f % 38 < 22 else 4], 118)
    stand(im, VISIT[7 if nod and f % 12 < 6 else 6], 138)


def g_empty():
    """The exhibition is open; the exhibit is on its way."""
    for f in range(17):
        im = room(False)
        crowd(im, f + 6)
        yield im


def g_bare():
    """Only the tape is left. They look at it as they looked at the kebab; he stands among them and chews."""
    for f in range(11):
        im = room(False)
        crowd(im, f + 4, nod=f >= 8)
        under(im, 62)
        stand(im, EATER[5 if f < 4 else 4 if f // 3 % 2 else 6], 62)
        yield im


# --- the work, close ------------------------------------------------------------------------------


def wall(shake=0):
    im = Image.new("RGBA", (W, H), WALL2)
    d = ImageDraw.Draw(im)
    for r, c in ((104, WALL), (72, POOL)):
        d.ellipse((96 - r, 34 - r * 0.6 + shake, 96 + r, 34 + r * 0.6 + shake), c)
    return im


def rip(im, x, y, n):
    """Three short lines and a few threads where the tape lets go."""
    d = ImageDraw.Draw(im)
    for i, (dx, dy) in enumerate(((-1, -1), (0, -1), (1, -1), (-1, 0), (1, 0))):
        a, b = 4 + n * 3, 8 + n * 4
        d.line((x + dx * a, y + dy * a, x + dx * b, y + dy * b), GOLD if i % 2 else WHITE)


def at(im, a, x, y):
    lay(im, a, x - a.width // 2, y - a.height // 2)


def c_kebab():
    """The kebab on Zdzich's counter, as big as a painting. The light goes over the foil."""
    for f in range(15):
        im = Image.new("RGBA", (W, H), (44, 26, 62))
        d = ImageDraw.Draw(im)
        d.rectangle((0, 50, W, H), (150, 152, 178)), d.rectangle((0, 50, W, 51), (206, 208, 222)), d.rectangle((0, 80, W, H), (116, 108, 142))
        d.polygon(((30, 80), (58, 56), (170, 56), (150, 80)), (250, 240, 224)), d.line(((30, 80), (150, 80)), (206, 190, 190))
        at(im, WRAP[2], 98, 43)
        g = f - 6
        if 0 <= g < 4:  # a glint of four pictures, on the foil only
            x, y = 76 + g * 5, 74 - g * 5
            d.line((x - 2, y, x + 2, y), WHITE), d.line((x, y - 2, x, y + 2), WHITE)
        yield im


def c_take():
    """A hand comes in, takes hold, and the kebab is off the wall. The tape stays."""
    for f in range(17):
        im = wall()
        if f < 8:
            at(im, WRAP[0], 98, 44 + (1 if f == 7 else 0))
            lay(im, WRAP[3], (-84, -58, -32, -8, 6, 12, 14, 15)[f], 22)
        else:
            n = f - 8
            at(im, WRAP[1], 98, 44)
            if n < 3:
                rip(im, 118, 22, n)
            lay(im, WRAP[4], 58 - (0, 5, 8, 10, 14, 24, 42, 66, 96)[n], 4 + (0, 0, 1, 1, 2, 4, 7, 11, 16)[n])
        yield im


def c_tape():
    """The next one goes on: two thumbs press the tape down."""
    for f in range(13):
        down = 5 <= f < 8
        im = wall()
        at(im, WRAP[2] if f < 4 else WRAP[0], 98, 40 + (1 if down else 0))
        if f == 5 or f == 6:
            rip(im, 98, 38, f - 5)
        y = 78 - f * 6 if f < 4 else 48 if down else 53 if f < 9 else 53 + (f - 8) * 9
        lay(im, WRAP[5], 98 - WRAP[5].width // 2, y)
        yield im


# --- faces ----------------------------------------------------------------------------------------


def near(x, y):
    return NEAR.crop((x, y, x + W, y + H))


def bust(im, a, x, up=0):
    lay(im, a, x, H - a.height + 1 - up)


def f_eat():
    """He eats. The man beside him has thought about it."""
    for f in range(24):
        im = near(92, 98)
        man = 1 if f < 5 else 4 if 15 <= f < 21 else 2 if f // 3 % 2 else 3
        bust(im, EAT[man], 22, f // 3 % 2)
        bust(im, SEEN[1 if 4 <= f < 9 else 2 if 11 <= f < 16 and f // 2 % 2 else 0], 106)
        yield im


def phone(im, f, talk):
    a = 4 if f % 30 in (26, 27) else 3 if f in talk and f // 2 % 2 == 0 else 2
    bust(im, FACE[a], 24)


def f_order():
    """The curator rings the stand. The Palace looks in."""
    for f in range(17):
        im = near(214, 86)
        phone(im, f + 15, range(15, 27))
        yield im


# --- the stand on Marszałkowska -------------------------------------------------------------------


def street_parts():
    """The stand in front, and what is across the road: that stands higher here, so a car has room below it."""
    top = 5
    back = Image.new("RGBA", (W, H), SKY)
    back.paste(STREET.crop((84, 18, W, 128)), (84, 18 - top - 13))
    d = ImageDraw.Draw(back)
    d.rectangle((84, 0, 91, 43 - 18), SKY)  # the awning's corner came along
    d.rectangle((84, 79, W, H), ROAD), d.rectangle((84, 84, W, H), ROAD2)
    front = STREET.crop((0, top, 92, top + H))
    p = front.load()
    for y in range(H):
        for x in range(83, 92):
            r, g, b, _ = p[x, y]
            if y + top > 43 or y + top < 18 or b > r + 40:
                p[x, y] = CLEAR
    write(front, 24, 4, "KEBAB", GOLD)
    return back, front


BACK, STAND = street_parts()
## His open mouth, from the pose that has one, for the pose with the phone.
MOUTH, MOUTH_AT = ZDZICH[2].crop((21, 14, 29, 20)), (21, 14)


def driver(im, x, y, back):
    """The player at the wheel: the orange sleeve is the one from Kemal's counter. `back`: looks at the stand."""
    d = ImageDraw.Draw(im)
    d.rectangle((x, y + 6, x + 8, y + 8), ORANGE)
    d.rectangle((x + 1, y, x + 6, y + 5), SKIN)
    d.rectangle((x + 1, y, x + 6, y + 1), HAIR)
    d.rectangle((x + 5, y, x + 6, y + 3) if back else (x + 1, y, x + 2, y + 3), HAIR)
    d.point((x + 2 if back else x + 5, y + 3), INK)


def arm(im, x, y, n):
    """The driver's arm out of the window, `n` points long."""
    s = Sprite()
    s.limb((x, y), (x - n // 2, y), 3, ORANGE)
    s.limb((x - n // 2, y), (x - n, y - 1), 3, SKIN)
    s.put(im)


def roll(im, x, y):
    """The kebab in the driver's hand."""
    s = Sprite()
    s.box(x, y + 3, 5, 7, GREY), s.box(x + 3, y + 3, 2, 7, WHITE)
    s.box(x - 1, y, 7, 4, (240, 190, 130)), s.box(x, y - 1, 5, 2, (186, 72, 52)), s.box(x, y - 1, 2, 1, (150, 170, 60))
    s.put(im)


def stall(im, x, y, z, back=True):
    """The car at `x`, the stand before it with Zdzich `z` behind its counter."""
    lay(im, CAR, x, y)
    driver(im, x + 35, y + 7, back)
    lay(im, STAND, 0, 0)
    lay(im, z, 44, 83 - ZDZICH[0].height)
    im.paste(STAND.crop((0, 82, 83, H)), (0, 82))


def k_phone():
    """An order like any other: Zdzich asks what he always asks. The red car waits."""
    talking = ZDZICH[3].copy()
    talking.paste(MOUTH, MOUTH_AT)
    for f in range(31):
        im = BACK.copy()
        stall(im, 74, H - CAR.height + 1, talking if 3 <= f < 25 and f // 2 % 2 else ZDZICH[3])
        yield im


def k_hand():
    """The red car stands at the window, Zdzich gives, the driver takes it in, the car goes."""
    for f in (*range(8, 12), *range(14, 28)):
        im = BACK.copy()
        x = 74 + (0 if f < 22 else (2, 6, 15, 32, 60, 100)[f - 22])
        y = H - CAR.height + 1 + (1 if f in (22, 23) else 0)
        given = f >= 15
        stall(im, x, y, ZDZICH[0 if given else 1], f < 20)
        n = {8: 8, 9: 15, 15: 20, 16: 17, 17: 13, 18: 9, 19: 5}.get(f, 20 if 10 <= f < 15 else 0)
        if n:
            if given:
                roll(im, x + 34 - n - 2, y + 3)
            arm(im, x + 36, y + 13, n)
        yield im


# --- after the delivery ---------------------------------------------------------------------------


def g_again():
    """It hangs again, and he is still hungry."""
    for f in range(24):
        im = room()
        crowd(im, f)
        cx = 78 if f < 4 else min(98, 78 + (f - 3) * 4)
        under(im, cx)
        stand(im, CURATOR[2 if f < 4 else 0 if cx < 98 else 3], cx)
        if f < 4:
            hang(im, *WORK)
        if f >= 7:
            x = min(60, -10 + (f - 7) * 5)
            under(im, x)
            stand(im, EATER[(1, 0, 2, 0)[f // 2 % 4]] if x < 60 else EATER[3 if f >= 22 else 0], x + (4 if f >= 22 else 0))
        yield im


def f_again():
    """He is on the phone already."""
    for f in range(20):
        im = near(214, 86)
        if f < 5:
            bust(im, FACE[5 if f < 3 else 1], 24)
        else:
            phone(im, f, range(6, 15))
        yield im


FILMS = {"first_order": [c_kebab, f_order, k_phone, g_empty, k_hand], "first_eaten": [c_tape, g_again, c_take, f_eat, g_bare, f_again]}

if __name__ == "__main__":
    save(sys.argv[1], {k: v for k, v in FILMS.items() if len(sys.argv) < 3 or k in sys.argv[2:]})
