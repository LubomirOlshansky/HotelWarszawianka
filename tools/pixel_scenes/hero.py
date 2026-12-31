"""Who the player is (F 2026-12-31): an office man from the 45th floor of the Spire whose job went to a laptop, and who
drives deliveries from the next morning on. Plays once, before the first flight in (camera_shots.gd).

usage: python3 hero.py FRAMES.npz [scene ...]   (then pack.py FRAMES.npz NAME DIR --fps=12, and pack.gd)

The places are real: the skyline from the Spire to the east, and the canopy and pool at its foot. The company is
invented, and so are the people: the director and Kasia from HR are the chair race's (chairs.py), the driver's brown
hair and orange jacket were already at Kemal's counter. A wide shot is 480 x 222 points, a close-up 240 x 111 at twice
the size; art/hero/ holds the sheets as they come out of snap.py. What is said is the player's (data/pixel_scenes.json).
"""

import sys

import numpy as np
from PIL import Image, ImageDraw

from quests import ART, GOLD, H, PAPER, W, bust, close, fewer, lay, sheet, stand

A = ART / "hero"
MAN, BOSS, FACE = sheet(A / "office.png", 4, 2), sheet(A / "boss.png", 4, 2), sheet(A / "face.png", 3, 2)
LAPTOP = sheet(A / "laptop.png", 1, 1)[0]
OFFICE, PLAZA, CAR = (Image.open(A / f"{n}.png").convert("RGBA") for n in ("openspace", "plaza", "car"))
DIRECTOR, KASIA = BOSS[:4], BOSS[4:]
## The monitor of the desk on the left, for his.
SET = OFFICE.crop((42, 168, 73, 195))
SCREEN = (143, 190, 236)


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


def o_told():
    """He types. The director has come over himself, Kasia has brought the box."""
    for f in range(32):
        im = OFFICE.copy()
        lay(im, SET, 184, 163)
        talk = 2 <= f < 25 and f // 3 % 2
        stand(im, KASIA[1 if f in (12, 13) else 2 if f >= 20 else 0], 42, 270)
        stand(im, DIRECTOR[2 if f >= 27 else 1 if talk else 0], 96, 264)
        stand(im, MAN[f // 2 % 2 if f < 6 else 2], 162, 246)
        yield im.crop((0, 60, W, 60 + H))


def o_laptop():
    """His chair is taken. It wears his badge."""
    back = OFFICE.crop((120, 60, 360, 171))
    back.alpha_composite(Image.new("RGBA", back.size, (40, 26, 70, 90)))
    x, y = 120 - LAPTOP.width // 2, 6
    for f in range(24):
        im = back.copy()
        lay(im, LAPTOP, x, y)
        d = ImageDraw.Draw(im)
        if f in (8, 9, 18, 19):  # it blinks, as somebody told it people do
            for ex in (54, 67):
                d.rectangle((x + ex, y + 51, x + ex + 3, y + 52), SCREEN), d.rectangle((x + ex, y + 54, x + ex + 3, y + 54), SCREEN)
        yield close(im)


def o_out():
    """Out through the door with the box; the telephone has an offer before he is across the square."""
    for f in range(17):
        im = EVENING.copy()
        x = min(262, 237 + f * 5)
        walking = x < 262
        stand(im, MAN[4 + f // 3 % 2] if walking else MAN[6], x, 284 - (1 if walking and f % 6 < 3 else 0))
        if 5 <= f < 9:  # it rings
            d = ImageDraw.Draw(im)
            for i, (dx, dy) in enumerate(((-3, -8), (4, -9), (9, -4))):
                d.line((x + 20 + dx, 222 + dy, x + 20 + dx * 1.6, 222 + dy * 1.6), GOLD if (f + i) % 2 else PAPER)
        yield im.crop((0, 78, W, 78 + H))


def wheel():
    """The steering wheel and what is below it, to lay over the man behind it."""
    im = CAR.copy()
    m = Image.new("L", im.size, 0)
    d = ImageDraw.Draw(m)
    d.ellipse((141, 87, 214, 160), fill=255), d.ellipse((149, 95, 206, 152), fill=0)
    d.polygon(((158, 126), (164, 111), (191, 111), (198, 126)), fill=255), d.rectangle((0, 126, 240, 160), fill=255)
    out = Image.new("RGBA", im.size)
    out.paste(im, (0, 0), m)
    return out


WHEEL = wheel()


def o_car():
    """The next morning. The ficus has its belt on."""
    for f in range(23):
        im = CAR.copy()
        talk = 3 <= f < 17 and f // 2 % 2
        face = FACE[5 if f >= 19 else 4 if talk else 3]
        lay(im, face, 178 - face.width // 2, 40 + (1 if f in (6, 7) else 0))
        im.alpha_composite(WHEEL)
        yield close(im.crop((0, 28, 240, 139)))


FILMS = {"hero_fired": [o_told, o_laptop, o_out, o_car]}

if __name__ == "__main__":
    out = {}
    for name, shots in FILMS.items():
        if len(sys.argv) < 3 or name in sys.argv[2:]:
            out[name] = np.concatenate([fewer(s()) for s in shots])
            print(name, out[name].shape, [round(sum(1 for _ in s()) / 12, 2) for s in shots])
    np.savez_compressed(sys.argv[1], **out)
