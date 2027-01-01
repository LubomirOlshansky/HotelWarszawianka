"""The museum's banner: the player's first kebab as an exhibit, hung on the museum's north wall (museum_banner.gd).

usage: python3 banner.py [OUT.png]   (default: game/art/scenes/museum_banner.png)

A point is about 13 cm of cloth. Under the cloth's own picture lies a strip with the digits 0 to 9 and the colon, in the
letters of the banner: the game writes the time of the player's own delivery with them.
"""

from first import *
from chairs import LETTERS

CLOTH = (104, 144)
SUN = (255, 205, 60)
DARK = (34, 24, 52)
DIGITS = "0123456789:"


def middle(im, y, text, c, k):
    wide = sum(4 * k if ch == " " else (len(LETTERS[ch][0]) + 1) * k for ch in text) - k
    write(im, (CLOTH[0] - wide) // 2, y, text, c, k)


def banner():
    im = Image.new("RGBA", (CLOTH[0], CLOTH[1] + 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, CLOTH[0] - 1, CLOTH[1] - 1), SUN)
    d.ellipse((10, 2, 94, 86), (255, 224, 120))
    a = TAPE[7].crop(TAPE[7].getbbox())
    im.alpha_composite(a, ((CLOTH[0] - a.width) // 2, 1))
    middle(im, 92, "KEBAB", DARK, 3)
    middle(im, 117, "2026", DARK, 1)
    d.rectangle((0, 127, CLOTH[0] - 1, CLOTH[1] - 1), DARK)
    write(im, 15, 133, "DOWOZ", SUN, 1)
    d.line((36, 131, 37, 130), SUN)  # the letters have no Ó
    for i, ch in enumerate(DIGITS):
        write(im, i * 8, CLOTH[1] + 4, ch, SUN, 1)
    return im


if __name__ == "__main__":
    out = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else HERE.parents[1] / "game/art/scenes/museum_banner.png"
    banner().save(out)
    print(out.name, out.stat().st_size)
